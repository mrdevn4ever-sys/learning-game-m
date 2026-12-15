"""Lokale Einmalsperre vor einer externen Wirkung. Führt keinen Upload aus."""
from contextlib import closing, contextmanager
from dataclasses import asdict, dataclass
from enum import Enum
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import stat
from typing import Callable
import uuid


class Blocked(Exception):
    """Keine gesicherte Fortsetzung möglich. Auch sonstige Fehler sperren."""


class Status(Enum):
    ABSENT = "vollständig gesucht, kein Treffer"
    FOUND = "Buildnummer belegt, Zuordnung noch offen"
    UNKNOWN = "Auskunft fehlt oder ist nicht eindeutig"


class Recovery(Enum):
    PENDING = "Wirkung bleibt ausstehend"
    FOUND_UNVERIFIED = "Buildnummer gefunden, Zuordnung und Quittung offen"


@dataclass(frozen=True)
class Observation:
    app_id: str
    build: str
    status: Status


Lookup = Callable[[str, str], Observation]


def _verify_file(path: Path, expected: str) -> None:
    before = path.lstat()
    if not stat.S_ISREG(before.st_mode) or before.st_size == 0:
        raise Blocked("Reguläre, nicht leere Datei erforderlich")
    with path.open("rb") as stream:
        current = os.fstat(stream.fileno())
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
        after = os.fstat(stream.fileno())
    identity = {(s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns, s.st_ctime_ns)
                for s in (before, current, after, path.lstat())}
    if len(identity) != 1 or digest != expected:
        raise Blocked("Artefakt geändert oder Inhalt weicht ab")


@dataclass(frozen=True)
class Intent:
    app_id: str
    build: str
    team: str
    bundle: str
    version: str
    commit: str
    archive_sha256: str
    ipa_sha256: str
    fence: int

    def verify(self, archive: Path, ipa: Path) -> str:
        # Nur kanonische ganzzahlige Buildnummern. Keine Aliasformen wie 01 oder 1.0.
        rules = [
            (self.app_id, r"[1-9][0-9]{0,19}"),
            (self.build, r"[1-9][0-9]{0,3}"),
            (self.team, r"[A-Z0-9]{10}"),
            (self.bundle, r"[a-zA-Z0-9-]+(?:\.[a-zA-Z0-9-]+)+"),
            (self.version, r"[0-9]+(?:\.[0-9]+){0,2}"),
            (self.commit, r"[a-f0-9]{40}"),
            (self.archive_sha256, r"[a-f0-9]{64}"),
            (self.ipa_sha256, r"[a-f0-9]{64}"),
        ]
        if any(type(s) is not str or not re.fullmatch(pattern, s) for s, pattern in rules):
            raise Blocked("Ungültige Bindung")
        if type(self.fence) is not int or self.fence < 1 or self.archive_sha256 == self.ipa_sha256:
            raise Blocked("Ungültige Berechtigungsnummer oder identische Artefakte")
        _verify_file(archive, self.archive_sha256)
        _verify_file(ipa, self.ipa_sha256)
        return json.dumps(asdict(self), sort_keys=True, separators=(",", ":"))

    def observe(self, lookup: Lookup) -> Status:
        result = lookup(self.app_id, self.build)
        if (type(result) is not Observation or type(result.status) is not Status
                or (result.app_id, result.build) != (self.app_id, self.build)):
            raise Blocked("Auskunft gehört nicht eindeutig zu dieser App und Buildnummer")
        return result.status


@dataclass(frozen=True)
class Journal:
    path: Path
    identity: str

    @classmethod
    def create(cls, path: Path) -> "Journal":
        """Einmalige Einrichtung. Den Rückgabewert unabhängig von der Datei sichern."""
        os.close(os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600))
        journal = cls(path.absolute(), uuid.uuid4().hex)
        with journal._connect("rw", initialize=True) as db:
            db.execute("CREATE TABLE journal_v1 (identity TEXT NOT NULL)")
            db.execute("INSERT INTO journal_v1 VALUES (?)", (journal.identity,))
            db.execute("""CREATE TABLE intent (
                app TEXT NOT NULL, build TEXT NOT NULL, payload TEXT NOT NULL, digest TEXT NOT NULL,
                PRIMARY KEY (app, build)) WITHOUT ROWID""")
        return journal

    @contextmanager
    def _connect(self, mode: str, *, initialize: bool = False):
        info = self.path.lstat()
        if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1:
            raise Blocked("Journal muss eine eigenständige reguläre Datei sein")
        with closing(sqlite3.connect(self.path.as_uri() + "?mode=" + mode, uri=True)) as db, db:
            if db.execute("PRAGMA journal_mode").fetchone() != ("delete",):
                raise Blocked("Unbekannter SQLite-Journalmodus")
            if mode == "rw":
                db.execute("PRAGMA synchronous=EXTRA")
                db.execute("PRAGMA fullfsync=ON")
                db.execute("BEGIN IMMEDIATE")
            else:
                db.execute("BEGIN")
            if not initialize:
                if db.execute("SELECT identity FROM journal_v1").fetchall() != [(self.identity,)]:
                    raise Blocked("Fremdes Journal")
                if db.execute("PRAGMA integrity_check").fetchall() != [("ok",)]:
                    raise Blocked("Beschädigtes Journal")
                for app, build, payload, digest in db.execute("SELECT app, build, payload, digest FROM intent"):
                    if digest != self._checksum(app, build, payload):
                        raise Blocked("Beschädigte Bindung")
            yield db
            if not os.path.samestat(info, self.path.lstat()):
                raise Blocked("Journal während der Prüfung ausgewechselt")

    def _checksum(self, app: str, build: str, payload: str) -> str:
        raw = json.dumps([self.identity, app, build, payload]).encode()
        return hashlib.sha256(raw).hexdigest()

    def reserve(self, intent: Intent, archive: Path, ipa: Path, lookup: Lookup) -> None:
        """Erst nach dauerhaftem Commit erfolgreich. Kein Zurücksetzen, auch nach Abbruch."""
        payload = intent.verify(archive, ipa)
        with self._connect("rw") as db:
            key = intent.app_id, intent.build
            if db.execute("SELECT 1 FROM intent WHERE app=? AND build=?", key).fetchone():
                raise Blocked("Bereits reserviert. Nur lesend abgleichen")
            if intent.observe(lookup) is not Status.ABSENT:
                raise Blocked("Buildnummer belegt oder Auskunft unvollständig")
            if intent.verify(archive, ipa) != payload:
                raise Blocked("Bindung während der Abfrage geändert")
            db.execute("INSERT INTO intent VALUES (?, ?, ?, ?)",
                       (*key, payload, self._checksum(*key, payload)))

    def reconcile(self, intent: Intent, archive: Path, ipa: Path, lookup: Lookup) -> Recovery:
        """Jedes Ergebnis bleibt gesperrt. Auch ein Treffer bestätigt keinen IPA-Digest."""
        payload = intent.verify(archive, ipa)
        with self._connect("ro") as db:
            rows = db.execute("SELECT payload FROM intent WHERE app=? AND build=?",
                              (intent.app_id, intent.build)).fetchall()
            if rows != [(payload,)]:
                raise Blocked("Absicht fehlt oder weicht ab")
        if intent.observe(lookup) is Status.FOUND:
            return Recovery.FOUND_UNVERIFIED
        return Recovery.PENDING
