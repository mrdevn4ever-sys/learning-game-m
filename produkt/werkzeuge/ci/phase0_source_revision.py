"""Strikte S->C-Quellbindung, keine Authentisierung oder Kandidatenfreigabe.

S ist ein vorhandener Payloadcommit ohne Manifest. Sein unmittelbares Kind C
enthaelt ausschliesslich das zusaetzliche Manifest. Dessen Hash und C muessen
extern eingefroren werden. Dieser Kern entdeckt/fuehrt keine Tests aus und
ersetzt weder snapshot.verify noch dessen native Inventur/Archivpruefung.
"""
from __future__ import annotations

from functools import lru_cache
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import stat
import subprocess
import unicodedata

BASE = "8878cd2d3f70d6cb0689d23f397c9f8cc88017af"
ASSEMBLY = "e7950e725f6187a019598a705a3b64635e595919"
CI = "produkt/werkzeuge/ci/"
CONTRACT = CI + "phase0-contract.json"
CONTRACT_SHA256 = "416847885a4e2ee6d3635590476f76698868ba94d59f1807c8e46a7a30eee9f5"
MANIFEST = CI + "phase0-source-revision-01.json"
REGISTRY = CI + "phase0-python-suites.json"
ORIGINS = (
    ("produkt/App", "34fe0d7757404758365ce25ab7bcc76ce1bffd49", "e3bc8a9c490926e187da9806f6ad7e0a7b451b8e"),
    ("produkt/Packages", "34fe0d7757404758365ce25ab7bcc76ce1bffd49", "34d944e9938ee092d466c086e475ec78925e3d91"),
    ("produkt/vertraege", "02ffab7769d622ffd40ccea049f5860f94ab3844", "8bd21e1de451e897bc1f75d5c995efaa47f98d9c"),
    ("produkt/werkzeuge/referenz", "02ffab7769d622ffd40ccea049f5860f94ab3844", "ea3cc768b6b5e80a2f6e5019020b89f16e9c2e9c"),
    ("produkt/werkzeuge/referenz_phase0", "02ffab7769d622ffd40ccea049f5860f94ab3844", "bccac813df4f13e936ad6af18d74ced1ce13f82a"),
    ("produkt/werkzeuge/steuerung", "e4a8f442272b75cfa0e1f7fd46c2d793b1fbd2ca", "15d6592b2918fcaf26a0334f1510285228b81d82"),
)
STATIC_SOURCE = "3dc802f4705566f3e454556fc0bca01d26cf739a"
STATIC_TEST = "produkt/App/Tools/test_phase0_legacy_locations.py"
REQUIRED = {
    "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift": "5b031056a7e86f2755df508d4688ab82dd5abd51",
    "produkt/App/Tools/verify_phase0_static.py": STATIC_SOURCE,
    STATIC_TEST: STATIC_SOURCE,
    "produkt/vertraege/v0/README.original.md": STATIC_SOURCE,
}
TOOLS = frozenset(CI + p for p in (
    "phase0_snapshot.py", "phase0_source_revision.py", "phase0_preflight.py",
    "phase0-python-suites.json", "tests/test_phase0_source_revision.py",
    "tests/test_phase0_revision_wiring.py",
))
NEW_TESTS = frozenset(p for p in TOOLS if "/tests/" in p)
STATIC_UNION_SHA256 = "c2f7579f1cbf2f67b0687e41bf252010a2c54eb3ce095bf187593f7eb16e0113"
ENTRY_KEYS = {"path", "mode", "blob", "sha256", "bytes"}

# Historical lower bound, never a pin to this module's eventual own commit/hash.
COMPATIBILITY_C = "b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2"
COMPATIBILITY_S = "fcdfab2b4afa97cc2fb7848ffc025d52ec2889fd"
PRESERVATION_SHA256 = "57b12cde53e43329ed1b30f45f488e18046a0c69e6ea0ca7c3a2efa136e837b8"
ID_ENCODING = "UTF-8 sorted unique Test.id plus LF per ID"
CORE_TEST = CI + "tests/test_phase0_source_revision.py"
WIRING_TEST = CI + "tests/test_phase0_revision_wiring.py"
CONTEXT_TEST = CI + "tests/test_recovery_runner_context.py"
ROUTING_TEST = CI + "tests/test_phase0_recovery_routing.py"
STORE_SOURCE = "bed86762a5949958350af66b2f31c6dda9afb5f0"
STORE_PINS = {
    "produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift": (
        "f3ec0a723070f2c1b4657b1f47e963bed6ba338f",
        "9aa6d9fd4e362eedec8b8aaa826e5d77d2703a1f3a3fdb763ac0041e2e38aa53", 6813),
    "produkt/App/Chnobel/Phase0Session.swift": (
        "c8156cfbc96b2f971474e58dbc1e8603aa5a692d",
        "c26275a8fbf5beecfc05e9cadab0fb3e9d4b98983e76960db8b1e087063bc1d3", 11669),
    "produkt/App/ChnobelTests/Phase0StoreTests.swift": (
        "2aa19b31a68e44094b980cfbcaa484d796bdb24b",
        "fb5e5217bb30824006b32e1c1dfd991d942f989263e7cc9473156c22fa960bb6", 9336),
}
REPLACEMENT_PATHS = frozenset((CI + "recovery_volume.ps1", CONTEXT_TEST, ROUTING_TEST,
                               CI + "phase0_snapshot.py", CI + "phase0_source_revision.py",
                               CORE_TEST, WIRING_TEST, REGISTRY, *STORE_PINS))
GUARD_SOURCE = "fc400b34980be3c3e14b9715e10c061a892e122e"
GUARD_PINS = {
    CI + "recovery_volume.ps1": ("d3f703198012cdab57f7d57a4e6223b7edcfe4e5",
                                "792a7c66f97d4ae10aa42e38179d1d5c239fed49ffdf316dd50ffb0140f7df25", 19065),
    CONTEXT_TEST: ("9b965fa3c0136a2b730dcd4c70799671c66ca0b3",
                   "e4b3d7cdee5f8ae9756cc223793bdfe205c7c2cb6b964b5ca46c1a4b7cd6b20e", 151105),
    ROUTING_TEST: ("d6c73432d29890db22eaeea1699099c3958bd8cd",
                   "ed1cd38cc16dd4f1cfcdf72abf245d829daebae0ab1c52e52755bed96b5db99e", 5302),
}
# Names are an upper bound, NOT acceptance of yet unimplemented test sources.
PROPOSED_ADDITION_IDS = tuple("test_phase0_revision_wiring.RevisionWiringTests.test_preservation02b_" + name
                             for name in (
    "current_id_deleted", "current_id_duplicate", "current_id_replaced_same_count",
    "current_id_wrong_source_file", "foreign_replacement_blob", "missing_compatibility_receipt",
    "old_helper_rebinding", "unauthorized_registry_replacement", "unbound_added_span", "wrong_context_pin",
))
SOURCE_KEYS = {"sourceCommit", "sourcePath", "mode", "blob", "sha256", "bytes"}
# Only content-addressed immutable objects are cached, never filesystem reads.
_OBJECTS: dict[tuple[str, str], tuple[str, bytes]] = {}


def _need(condition: bool, message: str) -> None:
    if not condition:
        raise ValueError(message)


def _hash(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def _shape(value, keys: set[str], label: str) -> None:
    _need(type(value) is dict and set(value) == keys, "Felder: " + label)


def _hex(value, length: int) -> str:
    _need(type(value) is str and re.fullmatch(r"[0-9a-f]{%d}" % length, value) is not None,
          "Nichtkanonischer SHA/Hash")
    return value


def _path(value) -> str:
    _need(type(value) is str and bool(value), "Ungueltiger Pfad")
    _need(not any(ord(c) < 32 or ord(c) == 127 or c in "\\:*?\"<>|" for c in value),
          "Nichtkanonischer Pfad")
    parts = value.split("/")
    reserved = {"con", "prn", "aux", "nul"} | {f"{p}{n}" for p in ("com", "lpt") for n in range(1, 10)}
    _need(all(p not in ("", ".", "..") and p.casefold() != ".git"
              and not p.endswith((" ", ".")) and p.split(".")[0].casefold() not in reserved for p in parts)
          and unicodedata.normalize("NFC", value) == value
          and PurePosixPath(value).as_posix() == value, "Nichtkanonischer Pfad")
    return value


def _same(a, b) -> bool:
    if type(a) is not type(b):
        return False
    if type(a) is dict:
        return a.keys() == b.keys() and all(_same(a[k], b[k]) for k in a)
    if type(a) is list:
        return len(a) == len(b) and all(_same(x, y) for x, y in zip(a, b))
    return a == b


def _json(raw: bytes):
    def pairs(items):
        result = {}
        for key, value in items:
            _need(key not in result, "Doppelter JSON-Schluessel: " + key)
            result[key] = value
        return result

    def invalid(value):
        raise ValueError("Nichtendliche JSON-Zahl: " + value)

    return json.loads(raw.decode("utf-8"), object_pairs_hook=pairs, parse_constant=invalid)


def _git(root: str | Path, *args: str, data: bytes | None = None) -> bytes:
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_OPTIONAL_LOCKS="0", GIT_TERMINAL_PROMPT="0")
    result = subprocess.run(
        ["git", "--no-replace-objects", "-c", "core.fsmonitor=false", "-c", "core.untrackedCache=false", *args],
        cwd=root, env=env, input=data, capture_output=True, check=False,
    )
    _need(result.returncode == 0, "Git-Objekt/Operation fehlt: " + " ".join(args[:2]))
    return result.stdout


def _objects(root: str, oids) -> dict[str, tuple[str, bytes]]:
    ids = tuple(sorted(set(_hex(oid, 40) for oid in oids)))
    missing = [oid for oid in ids if (root, oid) not in _OBJECTS]
    if missing:
        raw = _git(root, "cat-file", "--batch", data=("\n".join(missing) + "\n").encode("ascii"))
        cursor = 0
        for oid in missing:
            end = raw.index(b"\n", cursor)
            header = raw[cursor:end].split()
            _need(len(header) == 3 and header[0].decode() == oid, "Git-Objekt fehlt")
            kind, size = header[1].decode(), int(header[2])
            body = raw[end + 1:end + 1 + size]
            cursor = end + size + 2
            _need(len(body) == size and raw[cursor - 1:cursor] == b"\n", "Git-Batch unvollstaendig")
            _need(hashlib.sha1(header[1] + b" " + str(size).encode() + b"\0" + body).hexdigest() == oid,
                  "Git-Objektinhalt abweichend")
            _OBJECTS[root, oid] = (kind, body)
        _need(cursor == len(raw), "Git-Batch zusaetzlich")
    return {oid: _OBJECTS[root, oid] for oid in ids}


@lru_cache(maxsize=96)
def _tree(root: str, commit: str) -> tuple[tuple[str, str, str, str], ...]:
    _need(_objects(root, [commit])[commit][0] == "commit", "Quell-SHA ist kein Commit")
    rows = []
    for raw in _git(root, "ls-tree", "-rtz", commit).split(b"\0"):
        if raw:
            meta, name = raw.split(b"\t", 1)
            mode, kind, oid = meta.decode("ascii").split()
            path = _path(name.decode("utf-8"))
            _hex(oid, 40)
            _need((kind == "tree" and mode == "040000") or
                  (kind == "blob" and mode in ("100644", "100755")), "Unzulaessiger Git-Modus: " + path)
            rows.append((path, mode, kind, oid))
    _need(len({r[0].casefold() for r in rows}) == len(rows), "Mehrdeutige Git-Pfade")
    return tuple(rows)


def _maps(root: str, commit: str):
    rows = _tree(root, _hex(commit, 40))
    return ({p: (m, oid) for p, m, k, oid in rows if k == "blob"},
            {p: oid for p, m, k, oid in rows if k == "tree"})


def _inventory(root: str, commit: str) -> dict[str, dict]:
    files, _ = _maps(root, commit)
    objects = _objects(root, [oid for _, oid in files.values()])
    result = {}
    for path, (mode, oid) in files.items():
        kind, raw = objects[oid]
        _need(kind == "blob", "Keine Blobdatei: " + path)
        result[path] = dict(path=path, mode=mode, blob=oid, sha256=_hash(raw), bytes=len(raw))
    return result


def _blob(root: str, row: dict) -> bytes:
    kind, raw = _objects(root, [row["blob"]])[row["blob"]]
    _need(kind == "blob", "Keine Blobdatei")
    return raw


def _entry(row) -> None:
    _shape(row, ENTRY_KEYS, "Dateiinventar")
    _path(row["path"])
    _need(row["mode"] in ("100644", "100755"), "Dateimodus")
    _hex(row["blob"], 40)
    _hex(row["sha256"], 64)
    _need(type(row["bytes"]) is int and row["bytes"] >= 0, "Dateibytes muessen int sein")


def _rows(rows, validator, label: str) -> dict:
    _need(type(rows) is list, "Liste: " + label)
    for row in rows:
        validator(row)
    paths = [r["path"] for r in rows]
    _need(paths == sorted(set(paths)) and len({p.casefold() for p in paths}) == len(paths),
          "Doppelte/ungeordnete Pfade: " + label)
    return {r["path"]: r for r in rows}


def _fs(path: Path) -> Path:
    """Win32-Langpfadzugriff ohne Aufloesung/Umleitung der Pfadkomponenten."""
    if os.name != "nt":
        return path
    value = str(path.absolute())
    if value.startswith("\\\\?\\"):
        return path
    if value.startswith("\\\\"):
        return Path("\\\\?\\UNC\\" + value[2:])
    return Path("\\\\?\\" + value)


def _stat(path: Path):
    value = _fs(path).lstat()
    _need(not stat.S_ISLNK(value.st_mode) and not
          (getattr(value, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT),
          "Umgeleiteter Snapshot-Pfad: " + str(path))
    return value


def _safe_root(root: Path) -> Path:
    root = root.absolute()
    for part in reversed((root, *root.parents)):
        _need(stat.S_ISDIR(_stat(part).st_mode), "Quellwurzel ist kein Verzeichnis")
    top = Path(_git(root, "rev-parse", "--show-toplevel").decode("utf-8").strip())
    _need(top.absolute() == root, "Quellwurzel ist kein eigenes Worktree")
    _stat(root / ".git")
    return root


def _read(path: Path) -> bytes:
    before = _stat(path)
    _need(stat.S_ISREG(before.st_mode) and before.st_nlink == 1, "Keine regulaere Einzeldatei: " + str(path))
    flags = os.O_RDONLY | getattr(os, "O_BINARY", 0) | getattr(os, "O_NOFOLLOW", 0)
    with os.fdopen(os.open(_fs(path), flags), "rb") as stream:
        opened = os.fstat(stream.fileno())
        raw = stream.read()
        after = os.fstat(stream.fileno())
    final = _stat(path)
    # Windows lstat/fstat can expose different ctime semantics (birth/change).
    # Compare identity/size/mtime across APIs, ctime within each API, retaining
    # both drift checks instead of normalising timestamps or caching raw bytes.
    signature = lambda s: (s.st_dev, s.st_ino, s.st_size, s.st_mtime_ns, s.st_nlink)
    _need(signature(before) == signature(opened) == signature(after) == signature(final)
          and before.st_ctime_ns == final.st_ctime_ns and opened.st_ctime_ns == after.st_ctime_ns,
          "Dateidrift beim Lesen: " + str(path))
    return raw


def _live(root: Path, expected: dict[str, dict]) -> None:
    actual = set()
    pending = [root]
    while pending:
        directory = pending.pop()
        for name in os.listdir(_fs(directory)):
            path = directory / name
            if directory == root and path.name == ".git":
                continue
            value = _stat(path)
            relative = _path(path.relative_to(root).as_posix())
            if stat.S_ISDIR(value.st_mode):
                pending.append(path)
                continue
            _need(stat.S_ISREG(value.st_mode) and relative in expected,
                  "Ungebundene Snapshot-Datei: " + relative)
            raw = _read(path)
            row = expected[relative]
            _need(len(raw) == row["bytes"] and _hash(raw) == row["sha256"],
                  "Rohbytebindung abweichend: " + relative)
            if os.name != "nt":
                mode = "100755" if value.st_mode & 0o111 else "100644"
                _need(mode == row["mode"], "Live-Dateimodus abweichend: " + relative)
            actual.add(relative)
    _need(actual == set(expected), "Snapshot-Datei fehlt")


def _origins(root: str, original: dict, base: dict) -> None:
    frozen_raw = _blob(root, base[CONTRACT])
    _need(_hash(frozen_raw) == CONTRACT_SHA256, "Originalvertragsblob abweichend")
    frozen = _json(frozen_raw)
    _need(_same(original, frozen), "Abweichung vom Originalvertrag")
    _need(len(original["rawFiles"]) == 222 and len(original["normativeFiles"]) == 16
          and len(original["preservedFiles"]) == 16, "Originalnenner abweichend")
    _need(original["sources"] == [dict(path=p, source=s, tree=t) for p, s, t in ORIGINS]
          and original["assemblyCommit"] == ASSEMBLY, "Originalurspruenge abweichend")
    assembly = _inventory(root, ASSEMBLY)
    _, assembly_trees = _maps(root, ASSEMBLY)
    raw_rows = {r["path"]: r for r in original["rawFiles"]}
    expected_paths = set()
    for prefix, source, tree in ORIGINS:
        source_files = _inventory(root, source)
        _, source_trees = _maps(root, source)
        _need(source_trees.get(prefix) == assembly_trees.get(prefix) == tree, "Quellprovenienz abweichend")
        paths = {p for p in assembly if p.startswith(prefix + "/")}
        expected_paths.update(paths)
        for p in paths:
            _need(_same(assembly[p], source_files[p]) and _same(base[p], assembly[p]), "Originalblob abweichend: " + p)
            row = raw_rows.get(p)
            _need(row is not None and row["sha256"] == assembly[p]["sha256"]
                  and type(row["bytes"]) is int and row["bytes"] == assembly[p]["bytes"], "Originalrohpin abweichend")
    _need(set(raw_rows) == expected_paths and len(raw_rows) == 222, "Originalpfadmenge abweichend")
    for key in ("normativeFiles", "preservedFiles"):
        for row in original[key]:
            _need(base[row["path"]]["sha256"] == row["sha256"], "Norm-/Helferpin abweichend")
            if key == "preservedFiles":
                _need(assembly[row["path"]]["sha256"] == row["sha256"], "Assembly-Helferpin abweichend")


def _source_row(value, path: str, source: str, inventory: dict) -> None:
    _shape(value, {"sourceCommit", "sourcePath", "mode", "blob", "sha256", "bytes"}, "Deltaquelle")
    _hex(value["sourceCommit"], 40)
    _path(value["sourcePath"])
    _need(value["sourceCommit"] == source and value["sourcePath"] == path, "Falsche Deltaquelle: " + path)
    row = {k: value[k] for k in ("mode", "blob", "sha256", "bytes")}
    row["path"] = path
    _entry(row)
    _need(_same(row, inventory.get(path)), "Deltaquellblob abweichend: " + path)


def _deltas(root: str, manifest: dict, base: dict, payload: dict, original: dict) -> set[str]:
    def shape(row):
        _shape(row, {"path", "operation", "old", "new"}, "Delta")
        _path(row["path"])
    rows = _rows(manifest["deltaFiles"], shape, "Delta")
    changed = {p for p in base.keys() | payload.keys() if base.get(p) != payload.get(p)}
    _need(set(rows) == changed and set(REQUIRED) <= changed and changed <= set(REQUIRED) | TOOLS,
          "Unvollstaendige/unzulaessige Deltaerklaerung")
    protected = {r["path"] for k in ("normativeFiles", "preservedFiles") for r in original[k]}
    protected |= {p for p in base if PurePosixPath(p).name.startswith("test_") or "/Tests/" in p}
    _need(not changed & protected and set(base) <= set(payload), "Alte Norm/Test/Helfer oder Loeschung")
    for path, row in rows.items():
        _need(row["operation"] == ("replace" if path in base else "add"), "Deltaoperation abweichend")
        if path in base:
            _source_row(row["old"], path, BASE, base)
            _need(payload[path]["mode"] == base[path]["mode"], "Deltamodus geaendert")
        else:
            _need(row["old"] is None and payload[path]["mode"] == "100644", "Fehlende explizite Altabsenz")
        source = REQUIRED.get(path, manifest["payloadCommit"])
        source_files = _inventory(root, source)
        _source_row(row["new"], path, source, source_files)
        _need(payload[path] == source_files[path], "Ersatzblob abweichend: " + path)
    return changed


def _ids(value) -> list[str]:
    _need(type(value) is list and bool(value) and all(type(i) is str and
          re.fullmatch(r"[A-Za-z_][A-Za-z_0-9]*\.[A-Za-z_][A-Za-z_0-9]*\.test_[A-Za-z_0-9-]+", i)
          for i in value), "Ungueltige Testidentitaet")
    _need(value == sorted(set(value)), "Doppelte/ungeordnete Testidentitaeten")
    return value


def _id_digest(ids: list[str]) -> str:
    return _hash(("\n".join(sorted(ids)) + "\n").encode("utf-8"))


def _registry(root: str, additions, base: dict, payload: dict) -> None:
    old = _json(_blob(root, base[REGISTRY]))
    current = _json(_blob(root, payload[REGISTRY]))
    expected = _json(_blob(root, base[REGISTRY]))
    _shape(additions, {"swift-static", "phase0-ci"}, "Testadditionen")
    all_ids = set()
    registered = set()
    for lane in ("swift-static", "phase0-ci"):
        addition = additions[lane]
        _shape(addition, {"originalIds", "files"}, "Testadditionslane")
        previous = old["suites"][lane]
        old_ids = _ids(addition["originalIds"])
        _need(len(old_ids) == previous["expected"] and _id_digest(old_ids) == previous["idsSha256"],
              "Alte Testidentitaeten abweichend")
        def file_shape(row):
            _shape(row, {"path", "sha256", "ids"}, "Testaddition")
            _path(row["path"])
            _hex(row["sha256"], 64)
            _ids(row["ids"])
        files = _rows(addition["files"], file_shape, "Testadditionen")
        allowed = {STATIC_TEST} if lane == "swift-static" else NEW_TESTS & set(payload)
        _need(set(files) == allowed, "Falsche Testlane/Dateimenge")
        ids = list(old_ids)
        for path, row in files.items():
            _need(path not in base and path in payload and row["sha256"] == payload[path]["sha256"],
                  "Neue Testdateibindung abweichend")
            prefix = PurePosixPath(path).stem + "."
            _need(all(i.startswith(prefix) for i in row["ids"]), "Testidentitaet an falscher Datei")
            ids.extend(row["ids"])
            registered.add(path)
        _need(len(set(ids)) == len(ids) and not set(ids) & all_ids, "Nichtdisjunkte Testunion")
        all_ids.update(ids)
        if lane == "swift-static":
            _need(len(ids) == 102 and _id_digest(ids) == STATIC_UNION_SHA256, "Statische autorisierte ID-Union abweichend")
        previous_files = previous["files"]
        for row in previous_files:
            _need(payload[row["path"]]["sha256"] == row["sha256"], "Alte Testbytes abweichend")
        new_files = [{"path": p, "sha256": r["sha256"]} for p, r in files.items()]
        expected["suites"][lane].update(expected=len(ids), idsSha256=_id_digest(ids),
                                        files=sorted(previous_files + new_files, key=lambda r: r["path"]))
    new_tests = {p for p in payload.keys() - base.keys() if PurePosixPath(p).name.startswith("test_")}
    _need(new_tests == registered, "Unregistrierte Testdatei")
    _need(_same(current, expected), "Registryunion/Lane/Altbindung abweichend")


def _endpoint_shape(value, path: str) -> None:
    """Validate every token before using a source commit/path in Git."""
    _shape(value, SOURCE_KEYS, "Externer Quellendpunkt")
    _hex(value["sourceCommit"], 40)
    _path(value["sourcePath"])
    _need(value["sourcePath"] == path, "Fremder externer Quellpfad")
    _entry(dict(path=path, **{k: value[k] for k in ("mode", "blob", "sha256", "bytes")}))


def _endpoint(row: dict, commit: str) -> dict:
    return dict(sourceCommit=commit, sourcePath=row["path"],
                **{k: row[k] for k in ("mode", "blob", "sha256", "bytes")})


def _edit_shape(row) -> None:
    _shape(row, {"oldStart", "oldEnd", "newStart", "newEnd", "oldSha256", "newSha256"}, "Ersatzspanne")
    for key in ("oldStart", "oldEnd", "newStart", "newEnd"):
        _need(type(row[key]) is int and row[key] >= 0, "Spannenoffset muss nichtnegativer int sein")
    _hex(row["oldSha256"], 64)
    _hex(row["newSha256"], 64)


def _replacement_shape(row) -> None:
    _shape(row, {"path", "old", "new", "edits"}, "Externer Ersatz")
    path = _path(row["path"])
    _endpoint_shape(row["old"], path)
    _endpoint_shape(row["new"], path)
    _need(type(row["edits"]) is list and bool(row["edits"]), "Exakte akzeptierte Ersatzspannen fehlen")
    for edit in row["edits"]:
        _edit_shape(edit)


def _population_file_shape(row) -> None:
    _shape(row, {"path", "source", "ids"}, "Externe Testquellenpopulation")
    path = _path(row["path"])
    _endpoint_shape(row["source"], path)
    _ids(row["ids"])
    _need(all(i.startswith(PurePosixPath(path).stem + ".") for i in row["ids"]),
          "Identitaet an fremder Quelldatei")


def _trusted_json(raw, pin, label: str) -> dict:
    _need(type(raw) is bytes, "Externe Rohbytes fehlen: " + label)
    _hex(pin, 64)
    _need(_hash(raw) == pin, "Externe Rohbindung abweichend: " + label)
    value = _json(raw)
    _need(type(value) is dict, "Externes Objekt erforderlich: " + label)
    return value


def _external_inputs(authority_raw, authority_pin, preservation_raw, receipt_raw, receipt_pin):
    """No file/env discovery. Pins must come from outside candidate write rights.

    Two independent trust inputs are mandatory: accepted sources before S and a
    later receipt for C. Hash equality checks transport integrity, NOT identity,
    ACLs, approval authenticity or the truth of an external source review.
    """
    values = (authority_raw, authority_pin, preservation_raw, receipt_raw, receipt_pin)
    if all(value is None for value in values):
        return None
    _need(all(value is not None for value in values), "Unvollstaendige externe Ersatzautorisierung")
    authority = _trusted_json(authority_raw, authority_pin, "Ersatzquellen")
    _shape(authority, {"schemaVersion", "kind", "baselineCandidate", "baselinePayload",
                       "preservation", "replacements", "population"}, "Ersatzautorisierung")
    _need(type(authority["schemaVersion"]) is int and authority["schemaVersion"] == 1
          and authority["kind"] == "phase0-compatibility-02-sources", "Fremde Ersatzautorisierung")
    _hex(authority["baselineCandidate"], 40)
    _hex(authority["baselinePayload"], 40)
    _need(authority["baselineCandidate"] == COMPATIBILITY_C
          and authority["baselinePayload"] == COMPATIBILITY_S, "Fremde Erhaltungsbasis")
    _shape(authority["preservation"], {"sha256", "bytes"}, "Erhaltungsrohbindung")
    _hex(authority["preservation"]["sha256"], 64)
    _need(_same(authority["preservation"], dict(sha256=PRESERVATION_SHA256, bytes=354914)),
          "Fremde 554-ID-Untergrenze")
    preservation = _trusted_json(preservation_raw, authority["preservation"]["sha256"], "Erhaltung")
    _need(len(preservation_raw) == authority["preservation"]["bytes"], "Erhaltungslaenge abweichend")
    replacements = _rows(authority["replacements"], _replacement_shape, "Externe Ersatzquellen")
    _need(set(replacements) == REPLACEMENT_PATHS, "Genau die benannten Ersatzquellen erforderlich")
    for path, (blob, sha256, size) in STORE_PINS.items():
        _need(_same(replacements[path]["new"], dict(sourceCommit=STORE_SOURCE, sourcePath=path,
                    mode="100644", blob=blob, sha256=sha256, bytes=size)), "Fremde Speicherquelle: " + path)
    population = authority["population"]
    _shape(population, {"idEncoding", "files", "additionSources"}, "Externe Gesamtpopulation")
    _need(population["idEncoding"] == ID_ENCODING, "Fremde Identitaetsserialisierung")
    _rows(population["files"], _population_file_shape, "Vollstaendige Testquellen")
    additions = _rows(population["additionSources"], _population_file_shape, "Angenommene Zusatzquellen")
    _need(set(additions) == {WIRING_TEST}
          and additions[WIRING_TEST]["ids"] == list(PROPOSED_ADDITION_IDS),
          "Die zehn Zusatzquellen sind nicht vollstaendig separat gebunden")
    receipt = _trusted_json(receipt_raw, receipt_pin, "Kandidatenquittung")
    _shape(receipt, {"schemaVersion", "kind", "authoritySha256", "candidateCommit", "candidateTree",
                     "payloadCommit", "payloadTree", "manifest"}, "Externe Kandidatenquittung")
    _need(type(receipt["schemaVersion"]) is int and receipt["schemaVersion"] == 1
          and receipt["kind"] == "phase0-compatibility-02-candidate", "Fremde Kandidatenquittung")
    _hex(receipt["authoritySha256"], 64)
    _need(receipt["authoritySha256"] == authority_pin, "Quittung bindet fremde Ersatzquellen")
    for key in ("candidateCommit", "candidateTree", "payloadCommit", "payloadTree"):
        _hex(receipt[key], 40)
    _entry(receipt["manifest"])
    _need(receipt["manifest"]["path"] == MANIFEST and receipt["manifest"]["mode"] == "100644",
          "Fremde Kontrolldateiquittung")
    return authority, preservation, receipt


def _edits(old: bytes, new: bytes, edits: list) -> None:
    """Bind the FULL accepted byte/assertion delta, including helper changes.

    Offsets are zero-based, end-exclusive raw bytes; no LF or AST normalisation.
    Review of the semantics of these exact spans remains an external obligation.
    """
    old_cursor = new_cursor = 0
    positions = set()
    for row in edits:
        a, b, c, d = (row[k] for k in ("oldStart", "oldEnd", "newStart", "newEnd"))
        _need(old_cursor <= a <= b <= len(old) and new_cursor <= c <= d <= len(new)
              and (a, b, c, d) not in positions, "Doppelte/ueberlappende/fremde Ersatzspanne")
        positions.add((a, b, c, d))
        _need(old[old_cursor:a] == new[new_cursor:c], "Ungebundene Aenderung vor Ersatzspanne")
        _need(old[a:b] != new[c:d] and _hash(old[a:b]) == row["oldSha256"]
              and _hash(new[c:d]) == row["newSha256"], "Ersatz-/Assertionsspanne abweichend")
        old_cursor, new_cursor = b, d
    _need(old[old_cursor:] == new[new_cursor:], "Ungebundene Aenderung nach Ersatzspanne")


def _bound_historical_file(root: str, value: dict) -> dict:
    _shape(value, ENTRY_KEYS | {"sourceCommit"}, "Historische Erhaltungsquelle")
    row = {k: value[k] for k in ENTRY_KEYS}
    _entry(row)
    _hex(value["sourceCommit"], 40)
    source = _inventory(root, value["sourceCommit"])
    _source_row(_endpoint(row, value["sourceCommit"]), row["path"], value["sourceCommit"], source)
    return row


def _preserved_population(root: str, preservation: dict, baseline: dict, historical: dict) -> dict[str, list[str]]:
    """Use the raw-pinned external appendix, never manifest-derived lower bounds."""
    floor = preservation["immutableInputContract"]
    _need(floor["currentC"] == COMPATIBILITY_C and floor["currentS"] == COMPATIBILITY_S
          and floor["idEncoding"] == ID_ENCODING and type(floor["currentCount"]) is int
          and floor["currentCount"] == 554 and type(floor["originalCount"]) is int
          and floor["originalCount"] == 391, "Erhaltungsnenner/Serialisierung abweichend")
    records = floor["identities"]
    _need(type(records) is list, "Erhaltungsidentitaeten fehlen")
    ids = _ids([row["id"] for row in records])
    _need(len(ids) == 554 and _id_digest(ids) == floor["currentIdsSha256"], "554-ID-Untergrenze verletzt")
    groups = floor["populationGroups"]
    _need(type(groups) is list and len(groups) == 3, "Erhaltungsgruppen abweichend")
    expected_counts = {"BASE_ORIGINAL": 391, "CURRENT_CORE": 132, "CURRENT_WIRING": 31}
    group_ids = {}
    for group in groups:
        key = group["key"]
        _need(type(key) is str and key in expected_counts and key not in group_ids, "Fremde/doppelte Erhaltungsgruppe")
        members = _ids(group["ids"])
        _need(type(group["count"]) is int and group["count"] == len(members) == expected_counts[key]
              and _id_digest(members) == group["idsSha256"], "Erhaltungsgruppe abweichend")
        _bound_historical_file(root, group["independentAnchor"])
        group_ids[key] = members
    flat = sorted(i for members in group_ids.values() for i in members)
    _need(flat == ids and len(set(flat)) == len(flat), "Erhaltungsgruppen nicht vollstaendig disjunkt")
    _need(group_ids["BASE_ORIGINAL"] == historical["testAdditions"]["phase0-ci"]["originalIds"],
          "Urspruengliche 391-Identitaeten abweichend")
    by_file = {p: [] for p in preservation["fileBindings"]}
    for path, binding in preservation["fileBindings"].items():
        _path(path)
        current = _bound_historical_file(root, binding["current"])
        _need(current == baseline.get(path) and current["path"] == path, "Erhaltungsdatei abweichend")
        if binding["original"] is not None:
            _bound_historical_file(root, binding["original"])
    for row in records:
        path = _path(row["path"])
        _need(path in by_file and row["id"] in group_ids[row["population"]]
              and row["id"].startswith(PurePosixPath(path).stem + ".")
              and row["fileBindingRef"] == "/fileBindings/" + path.replace("~", "~0").replace("/", "~1"),
              "Erhaltungsidentitaet an fremder Datei/Quelle")
        by_file[path].append(row["id"])
    for path, members in by_file.items():
        _ids(members)
        count = preservation["fileBindings"][path]["currentIdCount"]
        _need(type(count) is int and count == len(members), "Erhaltungsdateinenner abweichend")
    # The full old sources bind all assertions/factories, not merely method names.
    for path, value in preservation["semanticSourceBindings"].items():
        _need(_bound_historical_file(root, value) == baseline.get(path), "Historische Assertionsquelle abweichend")
    _need(_bound_historical_file(root, preservation["boundRegistry"]) == baseline[REGISTRY]
          and _bound_historical_file(root, preservation["boundManifest"]) == baseline[MANIFEST],
          "Historische Registry/Manifestquelle abweichend")
    old_registry = _json(_blob(root, baseline[REGISTRY]))
    _need(old_registry["idEncoding"] == ID_ENCODING, "Registryserialisierung abweichend")
    lane = old_registry["suites"]["phase0-ci"]
    _need(type(lane["expected"]) is int and lane["expected"] == 554
          and lane["idsSha256"] == _id_digest(ids)
          and lane["files"] == [dict(path=p, sha256=baseline[p]["sha256"]) for p in sorted(by_file)],
          "Historische Registryuntergrenze abweichend")
    return by_file


def _compatibility_registry(root: str, authority: dict, preservation: dict, baseline: dict,
                            historical: dict, manifest: dict, payload: dict, replacements: dict) -> None:
    floor = _preserved_population(root, preservation, baseline, historical)
    population = authority["population"]
    files = _rows(population["files"], _population_file_shape, "Aktuelle Testpopulation")
    additions = _rows(population["additionSources"], _population_file_shape, "Akzeptierte Zusatzpopulation")
    _need(set(files) == set(floor), "Testdateimenge gegen 554-Untergrenze veraendert")
    extra = additions[WIRING_TEST]
    _need(extra["source"] == replacements[WIRING_TEST]["new"]
          and extra["ids"] == preservation["futureAdditions"]["ids"]
          and _id_digest(extra["ids"]) == preservation["futureAdditions"]["idsSha256"],
          "Zusatznamen ohne exakte angenommene Quellbindung")
    current_ids = []
    for path, row in files.items():
        endpoint = replacements[path]["new"] if path in replacements else _endpoint(baseline[path], COMPATIBILITY_C)
        _need(_same(row["source"], endpoint), "Test-/Assertionsquelle nicht separat angenommen")
        _source_row(row["source"], path, endpoint["sourceCommit"], _inventory(root, endpoint["sourceCommit"]))
        _need(payload[path] == dict(path=path, **{k: endpoint[k] for k in ("mode", "blob", "sha256", "bytes")}),
              "Aktuelle Testbytes nicht gebunden")
        expected_ids = sorted(floor[path] + (extra["ids"] if path == WIRING_TEST else []))
        _need(row["ids"] == expected_ids and len(set(expected_ids)) == len(expected_ids),
              "554-ID-Erhaltung/Dateizuordnung/disjunkte Addition verletzt")
        current_ids.extend(row["ids"])
    _need(len(current_ids) == 564 and len(set(current_ids)) == len(current_ids), "Aktuelle Gesamtpopulation abweichend")
    # Preserve the original manifest's meaning of 'testAdditions' (BASE -> S).
    expected_additions = historical["testAdditions"]
    for row in expected_additions["phase0-ci"]["files"]:
        _need(row["path"] in NEW_TESTS, "Fremde historische Zusatzdatei")
        row.update(sha256=payload[row["path"]]["sha256"], ids=files[row["path"]]["ids"])
    _need(_same(manifest["testAdditions"], expected_additions), "Manifestpopulation abweichend von externer Untergrenze")
    expected = _json(_blob(root, baseline[REGISTRY]))
    lane = expected["suites"]["phase0-ci"]
    lane.update(expected=len(current_ids), idsSha256=_id_digest(current_ids),
                files=[dict(path=p, sha256=payload[p]["sha256"]) for p in sorted(files)])
    # Only the accepted context test's hash may change in this other lane.
    context = expected["suites"]["recovery-context"]
    _need(context["files"] == [dict(path=CONTEXT_TEST, sha256=baseline[CONTEXT_TEST]["sha256"])],
          "Historische Kontextdateimenge abweichend")
    context["files"] = [dict(path=CONTEXT_TEST, sha256=payload[CONTEXT_TEST]["sha256"])]
    _need(_same(_json(_blob(root, payload[REGISTRY])), expected), "Registrydateien/Nenner/uebrige Lanes abweichend")


def _commit_tree(root: str, commit: str) -> str:
    kind, raw = _objects(root, [_hex(commit, 40)])[commit]
    _need(kind == "commit", "Quittungsquelle ist kein Commit")
    trees = [line[5:].decode("ascii") for line in raw.split(b"\n\n", 1)[0].splitlines() if line.startswith(b"tree ")]
    _need(len(trees) == 1, "Commitbaum fehlt/doppelt")
    return _hex(trees[0], 40)


def _compatibility(root: str, original: dict, manifest: dict, raw_manifest: bytes,
                   candidate: str, base: dict, payload: dict, external: tuple) -> set[str]:
    authority, preservation, receipt = external
    payload_sha = manifest["payloadCommit"]
    _need(receipt["candidateCommit"] == candidate and receipt["payloadCommit"] == payload_sha,
          "Externe Quittung gehoert nicht zu C/S")
    _need(receipt["candidateTree"] == _commit_tree(root, candidate)
          and receipt["payloadTree"] == _commit_tree(root, payload_sha), "Externe Treequittung abweichend")
    manifest_row = receipt["manifest"]
    _need(manifest_row["sha256"] == _hash(raw_manifest) and manifest_row["bytes"] == len(raw_manifest)
          and manifest_row["blob"] == hashlib.sha1(b"blob " + str(len(raw_manifest)).encode("ascii")
                                                   + b"\0" + raw_manifest).hexdigest(),
          "Externe Manifestrohquittung abweichend")
    baseline = _inventory(root, COMPATIBILITY_C)
    previous = _inventory(root, COMPATIBILITY_S)
    historical = _json(_blob(root, baseline[MANIFEST]))
    _need(historical["payloadCommit"] == COMPATIBILITY_S and MANIFEST not in previous
          and set(baseline) == set(previous) | {MANIFEST}
          and all(baseline[p] == row for p, row in previous.items()), "C0-Payloadbindung abweichend")
    _need(len(previous) == 706 and len(baseline) == 707 and set(payload) == set(previous),
          "Geschlossener 706-Payloadpfadrahmen verletzt")
    _need(_same(_rows(historical["currentFileInventory"], _entry, "C0-Inventar"), previous),
          "Historisches Vollinventar abweichend")
    # Original provenance and old rules remain executable, not broadened TOOLS.
    _deltas(root, historical, base, previous, original)
    _registry(root, historical["testAdditions"], base, previous)
    replacements = _rows(authority["replacements"], _replacement_shape, "Ersatzquellen")
    changes = {p for p in previous if previous[p] != payload[p]}
    _need(changes == set(replacements) == REPLACEMENT_PATHS, "C0-Payload->S nicht exakt autorisiert")
    for path, row in replacements.items():
        _source_row(row["old"], path, COMPATIBILITY_C, baseline)
        source = row["new"]["sourceCommit"]
        _need(source not in (candidate, payload_sha, COMPATIBILITY_C, COMPATIBILITY_S),
              "Ersatzquelle ist keine separat angenommene Vorabquelle")
        source_files = _inventory(root, source)
        _source_row(row["new"], path, source, source_files)
        _need(payload[path] == source_files[path] and payload[path]["mode"] == previous[path]["mode"],
              "Ersatzblob/Modus abweichend")
        if path in GUARD_PINS:
            blob, sha256, size = GUARD_PINS[path]
            _need(_same(row["new"], dict(sourceCommit=GUARD_SOURCE, sourcePath=path, mode="100644",
                                         blob=blob, sha256=sha256, bytes=size)), "Nicht angenommener TeilA-Ersatz")
        _edits(_blob(root, previous[path]), _blob(root, payload[path]), row["edits"])
    def shape(row):
        _shape(row, {"path", "operation", "old", "new"}, "Vollstaendiges BASE-Delta")
        _path(row["path"])
    rows = _rows(manifest["deltaFiles"], shape, "BASE->S-Delta")
    changed = {p for p in base.keys() | payload.keys() if base.get(p) != payload.get(p)}
    _need(set(rows) == changed and set(base) <= set(payload), "BASE->S-Delta unvollstaendig/Loeschung")
    previous_rows = {r["path"]: r for r in historical["deltaFiles"]}
    for path, row in rows.items():
        _need(row["operation"] == ("replace" if path in base else "add"), "Deltaoperation abweichend")
        if path in base:
            _source_row(row["old"], path, BASE, base)
            _need(payload[path]["mode"] == base[path]["mode"], "Deltamodus geaendert")
        else:
            _need(row["old"] is None and payload[path]["mode"] == "100644", "Fehlende explizite Altabsenz")
        if path in replacements:
            _need(_same(row["new"], replacements[path]["new"]), "BASE-Delta ohne angenommene Ersatzquelle")
        else:
            _need(_same(row, previous_rows.get(path)), "Unveraenderte Originaldeltaquelle umgebunden")
    _compatibility_registry(root, authority, preservation, baseline, historical, manifest, payload, replacements)
    return changed


def _verify(original: dict, root: Path, require_clean: bool, external=None) -> dict:
    _need(type(require_clean) is bool, "require_clean muss bool sein")
    root = _safe_root(root)
    repo = str(root)
    status_args = ("status", "--porcelain=v1", "-z", "--untracked-files=all")
    if require_clean:
        _need(not _git(root, *status_args), "Ausfuehrungsbeleg verlangt sauberen Commit")
    candidate = _hex(_git(root, "rev-parse", "HEAD").decode().strip(), 40)
    # Check all ancestors before reading the mandatory manifest.
    for part in (root / MANIFEST).parents:
        if part == root:
            break
        _stat(part)
    raw_manifest = _read(root / MANIFEST)
    manifest = _json(raw_manifest)
    _shape(manifest, {"schemaVersion", "baseCommit", "originalContract", "payloadCommit", "currentTrees",
                      "currentFileInventory", "deltaFiles", "testAdditions", "controlFiles"}, "Manifest")
    _need(type(manifest["schemaVersion"]) is int and manifest["schemaVersion"] in (1, 3), "Unbekannte Manifestversion")
    _need((manifest["schemaVersion"] == 1 and external is None)
          or (manifest["schemaVersion"] == 3 and external is not None),
          "Manifestzweig verlangt genau seine externe Vertrauensversorgung; kein Fallback")
    _need(manifest["baseCommit"] == BASE, "Falscher Basecommit")
    _need(_same(manifest["originalContract"], dict(path=CONTRACT, sourceCommit=BASE, sha256=CONTRACT_SHA256)),
          "Falsche Originalvertragsbindung")
    _need(_same(manifest["controlFiles"], [dict(path=MANIFEST, mode="100644")]), "Genau eine Kontrolldatei erforderlich")
    payload_sha = _hex(manifest["payloadCommit"], 40)
    base = _inventory(repo, BASE)
    _origins(repo, original, base)
    payload = _inventory(repo, payload_sha)
    _, payload_trees = _maps(repo, payload_sha)
    candidate_files, candidate_trees = _maps(repo, candidate)
    trees = manifest["currentTrees"]
    _need(type(trees) is list and len(trees) == 6, "Sechs aktuelle Trees erforderlich")
    for row, (prefix, _, _) in zip(trees, ORIGINS):
        _shape(row, {"path", "sourceCommit", "tree"}, "Aktueller Tree")
        _path(row["path"])
        _hex(row["sourceCommit"], 40)
        _hex(row["tree"], 40)
        _need(row["path"] == prefix and row["sourceCommit"] == payload_sha
              and row["tree"] == payload_trees.get(prefix), "Aktueller Quelltree abweichend")
        # Deliberately precedes full diff/parent checks: old mutation guarantee.
        _need(candidate_trees.get(prefix) == row["tree"], "Snapshot-Tree abweichend: " + prefix)
    inventory = _rows(manifest["currentFileInventory"], _entry, "Payloadinventar")
    _need(_same(inventory, payload) and MANIFEST not in payload, "Payloadinventar/Selbstreferenz abweichend")
    if external is None:
        changed = _deltas(repo, manifest, base, payload, original)
        _registry(repo, manifest["testAdditions"], base, payload)
    else:
        changed = _compatibility(repo, original, manifest, raw_manifest, candidate, base, payload, external)
    _git(repo, "merge-base", "--is-ancestor", BASE, payload_sha)
    commit_raw = _objects(repo, [candidate])[candidate][1]
    parents = [line[7:].decode("ascii") for line in commit_raw.split(b"\n\n", 1)[0].splitlines()
               if line.startswith(b"parent ")]
    _need(parents == [payload_sha], "Kandidat muss unmittelbares einzelnes Kind von S sein")
    _need(set(candidate_files) == set(payload) | {MANIFEST}, "S->C enthaelt fremde Dateien")
    for path, row in payload.items():
        _need(candidate_files[path] == (row["mode"], row["blob"]), "S->C Payloaddrift: " + path)
    current = _inventory(repo, candidate)
    _need(current[MANIFEST]["mode"] == "100644" and _blob(repo, current[MANIFEST]) == raw_manifest,
          "Manifestdrift gegen C")
    index = {}
    for entry in _git(repo, "ls-files", "--stage", "-z").split(b"\0"):
        if entry:
            meta, path_raw = entry.split(b"\t", 1)
            mode, oid, stage = meta.decode("ascii").split()
            path = _path(path_raw.decode("utf-8"))
            _need(stage == "0" and path not in index, "Unaufgeloester Index")
            index[path] = (mode, oid)
    _need(index == candidate_files, "Indexdrift gegen C")
    _live(root, current)
    _need(_git(root, "rev-parse", "HEAD").decode().strip() == candidate
          and _read(root / MANIFEST) == raw_manifest, "Quell-/Manifestdrift waehrend Pruefung")
    if require_clean:
        _need(not _git(root, *status_args), "Ausfuehrungsbeleg verlangt sauberen Commit")
    original_paths = {r["path"] for r in original["rawFiles"]}
    current_roots = {p for p in payload if any(p.startswith(prefix + "/") for prefix, _, _ in ORIGINS)}
    replaced = original_paths & changed
    return {
        "sources": [dict(path=p, source=payload_sha, tree=payload_trees[p],
                         origin=dict(path=p, source=s, tree=t)) for p, s, t in ORIGINS],
        "rawFilesScope": "HISTORICAL_ORIGINAL_BINDING_ROWS",
        "revision": dict(manifestSha256=_hash(raw_manifest), payloadCommit=payload_sha,
                         candidateCommit=candidate, legacyOriginalBindings=len(original_paths),
                         originalPathsUnchanged=len(original_paths - replaced), originalPathsReplaced=len(replaced),
                         originalPathsDeleted=0, newFilesInSixRoots=len(current_roots - original_paths),
                         currentFilesInSixRoots=len(current_roots), payloadTrackedFiles=len(payload),
                         controlFiles=1, currentTrackedFiles=len(current), native="NOT_RUN", authenticated=False),
    }


def verify_revision(original: dict, root: Path, *, require_clean: bool = False,
                    replacement_authority: bytes | None = None,
                    replacement_authority_sha256: str | None = None,
                    preservation: bytes | None = None,
                    candidate_receipt: bytes | None = None,
                    candidate_receipt_sha256: str | None = None) -> dict:
    """Validate the fixed manifest; malformed/missing input raises ValueError.

    The caller's original object is compared type-exactly to the pinned original
    JSON blob. Schema 1 retains the historical API/rules with all five new inputs
    absent. Schema 3 REQUIRES all five keyword arguments: accepted source JSON
    bytes and its externally trusted SHA-256; exact raw preservation.json bytes;
    later candidate-receipt JSON bytes and its separately trusted SHA-256.

    The two pins MUST be supplied by a trusted caller outside candidate write
    authority, not read/computed from candidate metadata, a manifest or results.
    No environment variables, default receipt, file search or network fetch are
    used. Unmodified public callers cannot validate schema 3. Required routing,
    independent source/assertion review and test execution remain integration
    obligations; this API is not proof of their provision. This checker binds
    externally accepted populations to exact full source bytes; it does NOT
    discover/import/execute test files or authenticate an issuing identity.
    Missing/partial trust never falls back to schema 1 or an old green result.
    """
    try:
        external = _external_inputs(replacement_authority, replacement_authority_sha256,
                                    preservation, candidate_receipt, candidate_receipt_sha256)
        return _verify(original, Path(root), require_clean, external)
    except (OSError, KeyError, TypeError, UnicodeError, IndexError, RecursionError,
            subprocess.SubprocessError) as error:
        raise ValueError("Quellrevision ungueltig: " + str(error)) from error
