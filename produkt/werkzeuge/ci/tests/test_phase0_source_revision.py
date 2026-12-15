"""Additive, synthetische S->C-Kerngegenproben. Keine Snapshot-/CI-Verdrahtung.

Die Klone bleiben im expliziten externen Runtimeverzeichnis als Belege erhalten.
Unter Windows muss dieses wirklich auf F: liegen. Keine Plattformmanipulation,
keine Netzabfragen, keine Aenderung an Bestandsdateien im Quellworktree.
"""
import copy
import json
import os
from pathlib import Path
import re
import shutil
import secrets
import stat
import subprocess
import sys
from contextlib import ExitStack
import unittest

from produkt.werkzeuge.ci import phase0_source_revision as core

SOURCE_BASE = "769fcbd10ad9b75808ec74929070425bf2b5dd37"  # Nur historischer Komponentenanker.
SOURCE_ROOT = Path(__file__).resolve().parents[4]
OWN_PATHS = (core.CI + "phase0_source_revision.py", core.CI + "tests/test_phase0_source_revision.py")
REGISTRY_NEGATIVE_IDS = frozenset((
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_wrong_union",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_bool_count",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_wrong_lane",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_old_hash",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_missing_test",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_recovery_drift",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_historical_drift",
    "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_extra_field",
))
REGISTRY_SEMANTIC_ERROR = "Registrydateien/Nenner/uebrige Lanes abweichend"


GIT_OPTIONS = ("-c", "core.autocrlf=false", "-c", "commit.gpgsign=false",
               "-c", "core.hooksPath=/dev/null", "-c", "user.name=Quellrevision-Kernprobe",
               "-c", "user.email=synthetic@invalid.example")


def git(root, *args, data=None):
    return core._git(root, *GIT_OPTIONS, *args, data=data)


def commit(root, message):
    git(root, "add", "-A")
    git(root, "commit", "-m", message)
    return git(root, "rev-parse", "HEAD").decode().strip()


def json_bytes(value):
    return (json.dumps(value, ensure_ascii=True, sort_keys=True, indent=2) + "\n").encode("utf-8")


def source_row(row, source):
    return dict(sourceCommit=source, sourcePath=row["path"],
                **{k: row[k] for k in ("mode", "blob", "sha256", "bytes")})


def _absolute_path_token(value):
    """Prueft nur den Originaltoken, ohne Path, Normalisierung oder Lookup.

    Windows: ASCII-Laufwerk, Doppelpunkt und / oder Rueckstrich als Trenner.
    POSIX: genau ein fuehrender /; Rueckstriche sind bewusst nicht unterstuetzt.
    Die nackten Wurzeln sind zulaessig, sonst keine leeren/Punktkomponenten
    oder Endtrenner. Unicode und innere Leerzeichen bleiben unveraendert.
    Windows verbietet zusaetzlich Win32-Sonderzeichen, Endpunkte/-leerzeichen,
    DOS-Geraetenamen (auch mit Erweiterung, Leerzeichen oder Hochziffern)
    und ~ als konservativen Ausschluss von 8.3-Kurznamensaliasen.
    UNC, Device-/Extended-Praefixe und relative Formen werden nicht umgedeutet.
    """
    core._need(type(value) is str and bool(value), "Externer absoluter Pfad fehlt")
    core._need(not any(ord(c) < 32 or 127 <= ord(c) <= 159 or 0xD800 <= ord(c) <= 0xDFFF
                       for c in value), "Steuerzeichen/Surrogate im externen Pfad")
    if os.name == "nt":
        core._need(len(value) >= 3 and value[0] in "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
                   and value[1] == ":" and value[2] in "/\\", "Absoluter Laufwerkspfad erforderlich")
        separator = value[2]
        core._need((separator == "/" and "\\" not in value)
                   or (separator == "\\" and "/" not in value), "Gemischte Pfadtrenner")
        parts = value[3:].split(separator) if len(value) > 3 else ()
        for part in parts:
            core._need(not any(c in '<>:"|?*~' for c in part) and not part.endswith((".", " ")),
                       "Windows-Pfadalias/Sonderzeichen")
            core._need(re.fullmatch(
                r" *(?:CON|PRN|AUX|NUL|CONIN\$|CONOUT\$|CLOCK\$|(?:COM|LPT)[1-9¹²³]) *(?:\..*)?",
                part, flags=re.IGNORECASE | re.ASCII) is None, "Windows-Geraetename")
    elif os.name == "posix":
        core._need(value.startswith("/") and "\\" not in value, "Absoluter POSIX-Pfad erforderlich")
        parts = value[1:].split("/") if len(value) > 1 else ()
    else:
        raise ValueError("Nicht unterstuetzte Pfadplattform")
    core._need(all(part not in ("", ".", "..") for part in parts), "Leere/Punkt-Pfadkomponente")
    return value


def _external_path(value, source_root):
    value = _absolute_path_token(value)
    path = Path(value)
    core._need(path.is_absolute() and ".." not in path.parts, "Externer absoluter Pfad erforderlich")
    core._need(not path.is_relative_to(source_root), "Fixtureeingabe liegt in der Quellwurzel")
    for part in reversed((path, *path.parents)):
        core._stat(part)
    core._need(not path.resolve().is_relative_to(source_root.resolve()), "Umgeleitete Fixtureeingabe")
    return path


def _receipt_bytes(root, candidate, payload, manifest_raw, authority_pin):
    # Nur synthetische Transportdaten, nie eine Annahme oder Authentisierung.
    import hashlib
    return json_bytes(dict(
        schemaVersion=1, kind="phase0-compatibility-02-candidate",
        authoritySha256=authority_pin, candidateCommit=candidate,
        candidateTree=core._commit_tree(str(root), candidate), payloadCommit=payload,
        payloadTree=core._commit_tree(str(root), payload),
        manifest=dict(path=core.MANIFEST, mode="100644", bytes=len(manifest_raw),
                      sha256=core._hash(manifest_raw),
                      blob=hashlib.sha1(b"blob " + str(len(manifest_raw)).encode("ascii")
                                        + b"\0" + manifest_raw).hexdigest())))


class _BuildDirectories:
    """Hält die vorhandene Verzeichniskette ab load bis zum letzten Build-Schritt.

    POSIX verwendet relative Zugriffe über offene Verzeichnisdeskriptoren.
    Unter Windows verhindern Handles ohne FILE_SHARE_DELETE das Umbenennen
    der geprüften Verzeichnisse. Das Arbeitsverzeichnis ist pro Lauf privat.
    """

    def __init__(self, runtime, source):
        self.runtime = runtime
        self.source = source
        self.source_info = core._stat(source)
        self.source_dirs = self._source_directories()
        self.stack = ExitStack()
        self.closed = False
        self.dirs = {}
        self.missing = []
        try:
            for part in reversed((runtime, *runtime.parents)):
                try:
                    info = core._stat(part)
                except FileNotFoundError:
                    self.missing.append(part)
                else:
                    core._need(not self.missing, "Runtimevorfahr fehlt")
                    self.pin(part, info)
            self.check()
        except BaseException:
            self.close()
            raise

    def close(self):
        self.closed = True
        self.stack.close()

    def _source_directories(self):
        # Auch ein Alias auf ein Unterverzeichnis der Quelle ist kein Laufziel.
        seen = set()
        pending = [self.source]
        while pending:
            path = pending.pop()
            item = core._stat(path)
            key = (item.st_dev, item.st_ino)
            core._need(stat.S_ISDIR(item.st_mode) and item.st_ino, "Quellverzeichnis nicht identifizierbar")
            if key in seen:
                continue
            seen.add(key)
            with os.scandir(core._fs(path)) as entries:
                for entry in entries:
                    if entry.is_dir(follow_symlinks=False):
                        pending.append(path / entry.name)
        return seen

    @staticmethod
    def _windows_lock(path):
        import ctypes
        from ctypes import wintypes as w
        kernel = ctypes.WinDLL("kernel32", use_last_error=True)
        create = kernel.CreateFileW
        create.argtypes = [w.LPCWSTR, w.DWORD, w.DWORD, w.LPVOID, w.DWORD, w.DWORD, w.HANDLE]
        create.restype = w.HANDLE
        # FILE_READ_ATTRIBUTES, share READ|WRITE, OPEN_EXISTING,
        # FILE_FLAG_BACKUP_SEMANTICS | FILE_FLAG_OPEN_REPARSE_POINT.
        handle = create(str(core._fs(path)), 0x80, 3, None, 3, 0x02200000, None)
        if handle == w.HANDLE(-1).value:
            raise ctypes.WinError(ctypes.get_last_error())
        close = kernel.CloseHandle
        close.argtypes = [w.HANDLE]
        close.restype = w.BOOL
        return close, handle

    def pin(self, path, before):
        core._need(".." not in path.parts and path.is_absolute(), "Kein kanonisches Verzeichnis")
        core._need(stat.S_ISDIR(before.st_mode) and before.st_ino != 0, "Keine Verzeichnisidentitaet")
        core._need((before.st_dev, before.st_ino) not in self.source_dirs, "Verzeichnisalias in die Quelle")
        if os.name == "nt":
            close, handle = self._windows_lock(path)
            self.stack.callback(close, handle)
            fd = None
        else:
            parent = self.dirs[path.parent][1] if path.parent != path else None
            fd = os.open(path.name if parent is not None else path,
                         os.O_RDONLY | os.O_DIRECTORY | os.O_NOFOLLOW, dir_fd=parent)
            self.stack.callback(os.close, fd)
            core._need(os.path.samestat(before, os.fstat(fd)), "Fremdes Verzeichnishandle")
        core._need(os.path.samestat(before, core._stat(path)), "Verzeichnis beim Binden ersetzt")
        self.dirs[path] = before, fd

    def check(self):
        core._need(os.path.samestat(self.source_info, core._stat(self.source)), "Quellwurzel ersetzt")
        for path, (before, _) in self.dirs.items():
            now = core._stat(path)
            core._need((now.st_dev, now.st_ino) not in self.source_dirs, "Umleitung in die Quelle")
            core._need(stat.S_ISDIR(now.st_mode) and os.path.samestat(before, now),
                       "Verzeichnisidentitaet abweichend: " + str(path))
        real = self.runtime.resolve(strict=not self.missing)
        source = self.source.resolve(strict=True)
        core._need(not real.is_relative_to(source) and not source.is_relative_to(real)
                   and (os.name != "nt" or real.drive.upper() == "F:"), "Runtime ausserhalb der Grenze")

    def mkdir(self, path):
        core._need(not self.closed, "Verzeichnishandles geschlossen")
        core._need(".." not in path.parts and
                   (path in self.missing or path.is_relative_to(self.runtime)), "Kein Fixtureverzeichnis")
        self.check()
        parent = self.dirs[path.parent][1]
        if parent is None:
            os.mkdir(core._fs(path), 0o700)
        else:
            os.mkdir(path.name, 0o700, dir_fd=parent)
        self.pin(path, core._stat(path))
        self.check()

    def prepare(self):
        core._need(not self.closed, "Runtime bereits geschlossen")
        self.source_dirs.update(self._source_directories())
        self.check()
        for path in tuple(self.missing):
            self.mkdir(path)  # Auch ein zwischenzeitlich angelegtes Verzeichnis sperrt.
            self.missing.pop(0)
        self.check()
        evidence = self.runtime / ("source-revision-" + secrets.token_hex(16))
        self.mkdir(evidence)
        self.mkdir(evidence / "checkout")
        return evidence

    def run_git(self, directory, *args):
        core._need(not self.closed, "Verzeichnishandles geschlossen")
        core._need(directory.is_relative_to(self.runtime)
                   and ".." not in directory.parts, "Kein Git-Arbeitsverzeichnis")
        self.check()
        fd = self.dirs[directory][1]
        if fd is None:
            git(directory, *args)  # Windows hält die Kette gegen Umbenennen gesperrt.
        else:
            # fchdir nur im Kindprozess. Kein Pfadlookup des Arbeitsverzeichnisses
            # und keine Abhängigkeit von Linux-procfs oder einem globalen chdir.
            env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
            env.update(GIT_OPTIONAL_LOCKS="0", GIT_TERMINAL_PROMPT="0")
            child = ("import os,sys; fd=int(sys.argv[1]); os.fchdir(fd); os.close(fd); "
                     "os.execvp('git',sys.argv[2:])")
            result = subprocess.run(
                [sys.executable, "-I", "-B", "-S", "-c", child, str(fd), "git",
                 "--no-replace-objects", "-c", "core.fsmonitor=false", "-c", "core.untrackedCache=false",
                 *GIT_OPTIONS, *args], env=env, pass_fds=(fd,), capture_output=True, check=False)
            core._need(result.returncode == 0, "Git-Schreiboperation fehlgeschlagen: " + args[0])
        self.check()

    def write(self, path, raw, *, replace=False):
        core._need(not self.closed and path != self.runtime and path.is_relative_to(self.runtime)
                   and ".." not in path.parts, "Kein Fixtureziel")
        self.check()
        for part in reversed(path.parents):
            if part not in self.dirs:
                core._need(part.parent in self.dirs, "Ausserhalb des Fixturebaums")
                self.pin(part, core._stat(part))
        self.check()
        fd = self.dirs[path.parent][1]
        target = core._fs(path) if fd is None else path.name
        if replace:
            core._read(path)  # Nur bestehende regulaere Einzeldateien ersetzen.
        # Niemals ein vorgefundenes Ziel zum Schreiben oeffnen oder kuerzen.
        name = ".revision-" + secrets.token_hex(16)
        tmp = (core._fs(path.parent / name) if fd is None else name) if replace else target
        flags = os.O_WRONLY | os.O_CREAT | os.O_EXCL | getattr(os, "O_BINARY", 0)
        self.check()
        with os.fdopen(os.open(tmp, flags, 0o600, dir_fd=fd), "wb") as stream:
            stream.write(raw)
        if replace:
            self.check()
            os.replace(tmp, target, src_dir_fd=fd, dst_dir_fd=fd)
        self.check()
        core._need(core._read(path) == raw, "Abweichende Fixturedatei")


class CurrentRevisionFixture:
    """Gemeinsamer Fixturebau fuer Kern und spaetere Wiringgegenproben.

    load() liest ausschliesslich explizit extern gepinnte Eingaben und lokale
    Gitobjekte. build() erzeugt erst danach den vollstaendigen neuen S/C-Klon.
    Kein Import/Discovery der Zieltests, keine Registryableitung aus Resultaten.
    Der externe Eltern-Freeze muss die sieben Quellen samt neun Dateipopulationen
    und zehn separat gebundenen Wiringadditionen bereits materialisiert haben.
    """

    @classmethod
    def load(cls):
        try:
            # Alle bekannten Originaltokens vor der ersten Lookup-Phase binden.
            runtime_value = os.environ.get("CHNOBEL_REVISION_RUNTIME")
            core._need(bool(runtime_value), "CHNOBEL_REVISION_RUNTIME muss explizit extern gesetzt sein")
            runtime_value = _absolute_path_token(runtime_value)
            config_path = _absolute_path_token(os.environ.get("CHNOBEL_REVISION_FIXTURE_INPUT"))
            config_pin = core._hex(os.environ.get("CHNOBEL_REVISION_FIXTURE_INPUT_SHA256"), 64)
            registry_path = _absolute_path_token(os.environ.get("CHNOBEL_REVISION_REGISTRY_INPUT"))
            registry_pin = core._hex(os.environ.get("CHNOBEL_REVISION_REGISTRY_INPUT_SHA256"), 64)
            value = cls()
            value.source_root = core._safe_root(SOURCE_ROOT)
            runtime = Path(runtime_value)
            core._need(runtime.is_absolute() and ".." not in runtime.parts,
                       "Absolute isolierte Runtime erforderlich")
            core._need(not runtime.is_relative_to(value.source_root)
                       and not runtime.resolve().is_relative_to(value.source_root.resolve())
                       and (os.name != "nt" or runtime.resolve().drive.upper() == "F:"),
                       "Isolierte echte F:-Runtime erforderlich")
            value.runtime = runtime
            value.directories = _BuildDirectories(runtime, value.source_root)
            try:
                value._load_inputs(config_path, config_pin, registry_path, registry_pin)
            except BaseException:
                value.close()
                raise
            return value
        except (OSError, KeyError, TypeError, UnicodeError, IndexError, RecursionError) as error:
            raise ValueError("Ungueltige externe Fixtureversorgung: " + str(error)) from error

    def _load_inputs(self, config_path, config_pin, registry_path, registry_pin):
        config_path = _external_path(config_path, self.source_root)
        config_raw = core._read(config_path)
        config = core._trusted_json(config_raw, config_pin, "Fixture-Elternfreeze")
        core._shape(config, {"schemaVersion", "kind", "replacementAuthority", "preservation"},
                    "Fixture-Elternfreeze")
        core._need(type(config["schemaVersion"]) is int and config["schemaVersion"] == 1
                   and config["kind"] == "phase0-current-core-fixture-input", "Fremder Fixture-Elternfreeze")
        keys = ("replacementAuthority", "preservation")
        for key in keys:
            row = config[key]
            core._shape(row, {"path", "sha256", "bytes"}, "Externe Fixturedatei")
            core._hex(row["sha256"], 64)
            core._need(type(row["bytes"]) is int and row["bytes"] > 0, "Fixturelaenge muss positiv int sein")
            _absolute_path_token(row["path"])
        inputs = {}
        for key in keys:
            row = config[key]
            path = _external_path(row["path"], self.source_root)
            raw = core._read(path)
            core._need(len(raw) == row["bytes"] and core._hash(raw) == row["sha256"],
                       "Externe Fixturedatei abweichend: " + key)
            inputs[key] = raw
        self.authority_raw = inputs["replacementAuthority"]
        self.authority_pin = config["replacementAuthority"]["sha256"]
        self.preservation_raw = inputs["preservation"]
        self.config_raw, self.config_pin = config_raw, config_pin
        self._validate_sources()
        self._load_registry_negatives(registry_path, registry_pin)

    def _validate_sources(self):
        repo = str(self.source_root)
        self.base = core._inventory(repo, core.BASE)
        self.original = core._json(core._blob(repo, self.base[core.CONTRACT]))
        core._origins(repo, self.original, self.base)
        baseline = core._inventory(repo, core.COMPATIBILITY_C)
        previous = core._inventory(repo, core.COMPATIBILITY_S)
        historical_raw = core._blob(repo, baseline[core.MANIFEST])
        self.historical = core._json(historical_raw)
        core._need(len(previous) == 706 and len(baseline) == 707
                   and core.MANIFEST not in previous and set(baseline) == set(previous) | {core.MANIFEST}
                   and all(baseline[p] == row for p, row in previous.items())
                   and self.historical["payloadCommit"] == core.COMPATIBILITY_S
                   and core._same(core._rows(self.historical["currentFileInventory"], core._entry,
                                              "C0-Vollinventar"), previous), "C0/S0-Referenz abweichend")
        core._deltas(repo, self.historical, self.base, previous, self.original)
        core._registry(repo, self.historical["testAdditions"], self.base, previous)
        # Nur die Form der externen Eingaben: kein positiver Lauf auf C0.
        preview = _receipt_bytes(self.source_root, core.COMPATIBILITY_C, core.COMPATIBILITY_S,
                                 historical_raw, self.authority_pin)
        self.authority, preservation, _ = core._external_inputs(
            self.authority_raw, self.authority_pin, self.preservation_raw, preview, core._hash(preview))
        self.replacements = {r["path"]: r for r in self.authority["replacements"]}
        self.expected = copy.deepcopy(previous)
        self.replacement_bytes = {}
        for path, row in self.replacements.items():
            core._source_row(row["old"], path, core.COMPATIBILITY_C, baseline)
            endpoint = row["new"]
            source = endpoint["sourceCommit"]
            core._need(source not in (core.COMPATIBILITY_C, core.COMPATIBILITY_S), "Keine separate Vorabquelle")
            source_files = core._inventory(repo, source)
            core._source_row(endpoint, path, source, source_files)
            new = source_files[path]
            core._need(new != previous[path] and new["mode"] == previous[path]["mode"], "Ersatz fehlt/Modusdrift")
            if path in core.GUARD_PINS:
                blob, sha256, size = core.GUARD_PINS[path]
                core._need(core._same(endpoint, dict(sourceCommit=core.GUARD_SOURCE, sourcePath=path,
                           mode="100644", blob=blob, sha256=sha256, bytes=size)), "Fremde Guardquelle")
            raw = core._blob(repo, new)
            core._edits(core._blob(repo, previous[path]), raw, row["edits"])
            self.expected[path] = new
            self.replacement_bytes[path] = raw
        # Verhindert, dass fremde Fixture-/Kernbytes laufen, obwohl andere gepinnt sind.
        for path, loaded_path in zip(OWN_PATHS, (Path(core.__file__), Path(__file__))):
            core._need(core._read(loaded_path) == core._read(self.source_root / path)
                       == self.replacement_bytes[path],
                       "Ausgefuehrte Fixture-/Kernquelle nicht extern gebunden: " + path)
        self.additions = copy.deepcopy(self.historical["testAdditions"])
        population = {r["path"]: r for r in self.authority["population"]["files"]}
        for row in self.additions["phase0-ci"]["files"]:
            row.update(sha256=self.expected[row["path"]]["sha256"], ids=population[row["path"]]["ids"])
        # Vollstaendige 554-ID-Untergrenze, neun Dateien, zehn disjunkte neue IDs,
        # exakte Registrybytes und alle anderen Lanes; kein erfolgreicher Default.
        core._compatibility_registry(repo, self.authority, preservation, baseline,
                                     copy.deepcopy(self.historical), dict(testAdditions=self.additions),
                                     self.expected, self.replacements)

    def _load_registry_negatives(self, path_value, pin):
        """Vorabquellen fuer genau acht Negativfaelle, keine Quellenannahmen.

        Separater Elternfreeze bindet den positiven Eingabefreeze und je Fall
        eine eigene Registry-Gitquelle samt rohgepinnten Autoritaetsbytes.
        Kein negativer Endpunkt wird aus einem erzeugten Payload abgeleitet.
        Originaltokenpruefung vor Lookup; Runtime-Schreibbindung bleibt offen.
        """
        pin = core._hex(pin, 64)
        path = _external_path(path_value, self.source_root)
        raw = core._read(path)
        config = core._trusted_json(raw, pin, "Registry-Negativfreeze")
        core._shape(config, {"schemaVersion", "kind", "positiveInputSha256", "cases"}, "Registry-Negativfreeze")
        core._need(type(config["schemaVersion"]) is int and config["schemaVersion"] == 1
                   and config["kind"] == "phase0-registry-negative-fixture-input", "Fremder Registry-Negativfreeze")
        core._hex(config["positiveInputSha256"], 64)
        core._need(config["positiveInputSha256"] == self.config_pin, "Fremde positive Fixturebasis")
        core._need(type(config["cases"]) is list, "Registry-Negativliste fehlt")
        for row in config["cases"]:
            core._shape(row, {"id", "registrySource", "replacementAuthority"}, "Registry-Negativfall")
            core._need(type(row["id"]) is str and row["id"] in REGISTRY_NEGATIVE_IDS,
                       "Fremde Registry-Negatividentitaet")
            core._endpoint_shape(row["registrySource"], core.REGISTRY)
            binding = row["replacementAuthority"]
            core._shape(binding, {"path", "sha256", "bytes"}, "Registry-Negativautoritaetsdatei")
            core._hex(binding["sha256"], 64)
            core._need(type(binding["bytes"]) is int and binding["bytes"] > 0,
                       "Registry-Negativautoritaetslaenge muss positiv int sein")
            _absolute_path_token(binding["path"])
        core._need([row["id"] for row in config["cases"]] == sorted(REGISTRY_NEGATIVE_IDS),
                   "Genau acht eindeutige geordnete Registry-Negativfaelle erforderlich")
        repo = str(self.source_root)
        baseline = core._inventory(repo, core.COMPATIBILITY_C)
        baseline_raw = core._blob(repo, baseline[core.REGISTRY])
        historical_raw = core._blob(repo, baseline[core.MANIFEST])
        positive_commits = {row["new"]["sourceCommit"] for row in self.replacements.values()}
        cases, commits, blobs, pins = {}, set(), set(), set()
        for row in config["cases"]:
            endpoint, binding = row["registrySource"], row["replacementAuthority"]
            source = endpoint["sourceCommit"]
            core._need(source not in positive_commits | commits | {core.COMPATIBILITY_C, core.COMPATIBILITY_S},
                       "Registry-Negativquelle fehlt, ist doppelt oder keine eigene Vorabquelle")
            authority_path = _external_path(binding["path"], self.source_root)
            authority_raw = core._read(authority_path)
            core._need(len(authority_raw) == binding["bytes"], "Registry-Negativautoritaetslaenge abweichend")
            preview = _receipt_bytes(self.source_root, core.COMPATIBILITY_C, core.COMPATIBILITY_S,
                                     historical_raw, binding["sha256"])
            authority, _, _ = core._external_inputs(authority_raw, binding["sha256"], self.preservation_raw,
                                                    preview, core._hash(preview))
            core._need(all(core._same(authority[key], self.authority[key])
                           for key in self.authority if key != "replacements"),
                       "Registry-Negativquelle aendert Population/Erhaltung/Autoritaetsrahmen")
            replacements = {r["path"]: r for r in authority["replacements"]}
            for replacement_path, positive in self.replacements.items():
                negative = replacements[replacement_path]
                if replacement_path == core.REGISTRY:
                    core._need(core._same(negative["old"], positive["old"])
                               and core._same(negative["new"], endpoint), "Fremder Registry-Negativendpunkt")
                else:
                    core._need(core._same(negative, positive), "Negativautoritaet aendert andere Ersatzquelle")
            source_files = core._inventory(repo, source)
            core._source_row(endpoint, core.REGISTRY, source, source_files)
            entry = source_files[core.REGISTRY]
            registry_raw = core._blob(repo, entry)
            core._need(entry["mode"] == self.expected[core.REGISTRY]["mode"]
                       and registry_raw != self.replacement_bytes[core.REGISTRY] and registry_raw != baseline_raw,
                       "Keine eigene negative Registrymutation/Modusdrift")
            core._json(registry_raw)
            core._edits(baseline_raw, registry_raw, replacements[core.REGISTRY]["edits"])
            core._need(entry["blob"] not in blobs and binding["sha256"] not in pins
                       and binding["sha256"] != self.authority_pin, "Doppelte Registry-Negativversorgung")
            cases[row["id"]] = dict(authority_raw=authority_raw, authority_pin=binding["sha256"],
                                    replacements=replacements, registry_raw=registry_raw, entry=entry,
                                    source=source)
            commits.add(source)
            blobs.add(entry["blob"])
            pins.add(binding["sha256"])
        self.registry_input_raw, self.registry_input_pin = raw, pin
        self.registry_negatives = cases

    def registry_case(self, case_id):
        """Nur die ausdruecklich gebundene Fall-ID waehlt Testdaten aus."""
        core._need(type(case_id) is str and case_id in REGISTRY_NEGATIVE_IDS
                   and case_id in self.registry_negatives, "Registry-Negativversorgung fehlt/fremd")
        return copy.deepcopy(self.registry_negatives[case_id])

    def close(self):
        self.directories.close()

    def __del__(self):
        if hasattr(self, "directories"):
            self.close()

    def build(self):
        """Erzeugt einen neuen vollstaendigen synthetischen S/C, nie eine Freigabe."""
        core._need(not hasattr(self, "root"), "Fixture bereits materialisiert")
        dirs = self.directories
        core._need(self.runtime == dirs.runtime and self.source_root == dirs.source
                   and not hasattr(self, "_started"), "Fremde oder verbrauchte Runtime")
        self._started = True
        try:
            return self._build(dirs)
        finally:
            self.close()

    def _build(self, dirs):
        self.evidence = dirs.prepare()
        self.root = self.evidence / "checkout"
        dirs.run_git(self.root, "clone", "--shared", "--no-checkout", str(self.source_root), ".")
        dirs.pin(self.root / ".git", core._stat(self.root / ".git"))
        dirs.run_git(self.root, "config", "core.longpaths", "true")
        dirs.run_git(self.root, "checkout", "--detach", core.COMPATIBILITY_S)
        for path, raw in self.replacement_bytes.items():
            core._need(path in core.REPLACEMENT_PATHS, "Unbekannte Ersatzdatei")
            dirs.write(self.root / path, raw, replace=True)
        self.payload = self._commit(dirs, "Synthetischer vollstaendiger aktueller Payload [skip ci]")
        core._need(core._inventory(str(self.root), self.payload) == self.expected,
                   "Vollstaendiger Fixturepayload weicht vom Elternfreeze ab")
        self.manifest = self.make_manifest(self.payload)
        self.original_manifest_bytes = json_bytes(self.manifest)
        dirs.write(self.root / core.MANIFEST, self.original_manifest_bytes)
        self.candidate = self._commit(dirs, "Synthetische einzelne Manifestaddition [skip ci]")
        current = core._inventory(str(self.root), self.candidate)
        core._need(len(current) == 707 and set(current) == set(self.expected) | {core.MANIFEST}
                   and all(current[p] == row for p, row in self.expected.items()), "Fixture-C-Rahmen abweichend")
        for name, raw in (("input.json", self.config_raw), ("sources.json", self.authority_raw),
                          ("preservation.json", self.preservation_raw)):
            dirs.write(self.evidence / name, raw)
        self.receipt = self.synthetic_receipt(candidate=self.candidate, payload=self.payload,
                                             manifest_raw=self.original_manifest_bytes, purpose="positive-fixture",
                                             build_dirs=dirs)
        dirs.check()
        return self

    def _commit(self, dirs, message):
        dirs.run_git(self.root, "add", "-A")
        dirs.run_git(self.root, "commit", "-m", message)
        return git(self.root, "rev-parse", "HEAD").decode().strip()

    def make_manifest(self, payload, *, registry_case_id=None):
        files = core._inventory(str(self.root), payload)
        replacements = self.replacements
        if registry_case_id is not None:
            negative = self.registry_case(registry_case_id)
            core._need(negative["source"] != payload and files[core.REGISTRY] == negative["entry"],
                       "Registry-Negativpayload nicht vorab gebunden")
            replacements = negative["replacements"]
        _, trees = core._maps(str(self.root), payload)
        previous_rows = {r["path"]: r for r in self.historical["deltaFiles"]}
        changed = sorted(p for p in self.base.keys() | files.keys() if self.base.get(p) != files.get(p))
        deltas = []
        for path in changed:
            new = files.get(path)
            # Mutierte Ziele werden NICHT zu neuen autorisierten Quellen. Auch
            # unveraenderte BASE-Deltas behalten ihre historische Herkunft.
            endpoint = (replacements[path]["new"] if path in replacements else
                        previous_rows[path]["new"] if path in previous_rows else
                        source_row(new, payload) if new else None)
            deltas.append(dict(path=path, operation="replace" if path in self.base else "add",
                               old=source_row(self.base[path], core.BASE) if path in self.base else None,
                               new=copy.deepcopy(endpoint) if new else None))
        return dict(schemaVersion=3, baseCommit=core.BASE,
                    originalContract=dict(path=core.CONTRACT, sourceCommit=core.BASE, sha256=core.CONTRACT_SHA256),
                    payloadCommit=payload,
                    currentTrees=[dict(path=p, sourceCommit=payload, tree=trees[p]) for p, _, _ in core.ORIGINS],
                    currentFileInventory=[files[p] for p in sorted(files)], deltaFiles=deltas,
                    testAdditions=copy.deepcopy(self.additions), controlFiles=[dict(path=core.MANIFEST, mode="100644")])

    def synthetic_receipt(self, *, candidate, payload, manifest_raw, purpose, registry_case_id=None, build_dirs=None):
        """Expliziter Testtransport ausserhalb des mutierten Checkouts.

        Die Probe benennt C/S und die vorgesehenen Manifestbytes, damit nicht eine
        alte Transportquittung ihre echte Mutation verdeckt. Quellen, Spannen,
        Population, Registry und Sollassertionen bleiben unveraendert gepinnt.
        Die daraus berechnete Quittung ist KEIN authentischer Elternbeleg fuer
        einen realen Kandidaten und darf niemals in die Produktpipeline gelangen.
        """
        authority_pin = self.authority_pin
        if registry_case_id is not None:
            negative = self.registry_case(registry_case_id)
            core._need(negative["source"] not in (candidate, payload), "S/C ist keine Registry-Vorabquelle")
            authority_pin = negative["authority_pin"]
        raw = _receipt_bytes(self.root, candidate, payload, manifest_raw, authority_pin)
        receipt = dict(raw=raw, sha256=core._hash(raw))
        record = json.dumps(dict(purpose=purpose, synthetic=True, authenticated=False,
                                 receipt=core._json(raw), sha256=receipt["sha256"]), sort_keys=True) + "\n"
        log = self.evidence / "synthetic-receipts.jsonl"
        if build_dirs is not None:
            build_dirs.write(log, record.encode("utf-8"))
            self.receipt_identity = core._stat(log)
        else:
            self.directories.check()
            core._need(os.path.samestat(core._stat(log), self.receipt_identity), "Fremdes Quittungsziel")
            flags = os.O_APPEND | os.O_WRONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_BINARY", 0)
            with os.fdopen(os.open(core._fs(log), flags), "a", encoding="utf-8", newline="\n") as stream:
                opened = os.fstat(stream.fileno())
                core._need(opened.st_nlink == 1 and os.path.samestat(opened, self.receipt_identity),
                           "Umgeleitete Quittungsdatei")
                self.directories.check()
                stream.write(record)
        return receipt


class SourceRevisionCoreTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fixture = CurrentRevisionFixture.load().build()
        for name in ("evidence", "root", "original", "base", "additions", "payload", "manifest",
                     "candidate", "original_manifest_bytes"):
            setattr(cls, name, getattr(cls.fixture, name))
        cls.record("fixture", sourceHead=git(SOURCE_ROOT, "rev-parse", "HEAD").decode().strip(),
                   payload=cls.payload, candidate=cls.candidate,
                   manifestSha256=core._hash(cls.original_manifest_bytes), synthetic=True,
                   ownedFiles={p: core._hash((SOURCE_ROOT / p).read_bytes()) for p in OWN_PATHS},
                   inputSha256=cls.fixture.config_pin, authoritySha256=cls.fixture.authority_pin)

    @classmethod
    def make_manifest(cls, payload, *, registry_case_id=None):
        return cls.fixture.make_manifest(payload, registry_case_id=registry_case_id)

    @classmethod
    def record(cls, event, **data):
        with (cls.evidence / "probes.jsonl").open("a", encoding="utf-8", newline="\n") as stream:
            stream.write(json.dumps(dict(event=event, **data), sort_keys=True) + "\n")

    def setUp(self):
        git(self.root, "reset", "--hard", self.candidate)
        git(self.root, "clean", "-fdx")
        self.probe_payload = self.payload
        self.probe_manifest_raw = self.original_manifest_bytes
        self.probe_registry_case_id = None

    def rejected(self, *, original=None, clean=False, message=None):
        # Nur Transport-C wird ausdruecklich an die eben erzeugte Gegenprobe
        # gebunden. Registryfaelle waehlen ausschliesslich ihre Vorabautoritaet.
        authority_raw, authority_pin = self.fixture.authority_raw, self.fixture.authority_pin
        if self.probe_registry_case_id is not None:
            self.assertEqual(self.id(), self.probe_registry_case_id)
            negative = self.fixture.registry_case(self.probe_registry_case_id)
            authority_raw, authority_pin = negative["authority_raw"], negative["authority_pin"]
        receipt = self.fixture.synthetic_receipt(
            candidate=git(self.root, "rev-parse", "HEAD").decode().strip(),
            payload=self.probe_payload, manifest_raw=self.probe_manifest_raw,
            purpose="negative:" + self.id(), registry_case_id=self.probe_registry_case_id)
        try:
            core.verify_revision(self.original if original is None else original, self.root, require_clean=clean,
                replacement_authority=authority_raw,
                replacement_authority_sha256=authority_pin,
                preservation=self.fixture.preservation_raw,
                candidate_receipt=receipt["raw"], candidate_receipt_sha256=receipt["sha256"])
        except ValueError as error:
            if self.probe_registry_case_id is not None:
                self.assertEqual(str(error), REGISTRY_SEMANTIC_ERROR)
            if message:
                self.assertRegex(str(error), message)
            self.record("negative", id=self.id(), error=str(error), head=git(self.root, "rev-parse", "HEAD").decode().strip())
        else:
            self.fail("Ungueltige Quellrevision wurde angenommen")

    def manifest_mutation(self, transform):
        changed = copy.deepcopy(self.manifest)
        transform(changed)
        self.probe_manifest_raw = json_bytes(changed)
        (self.root / core.MANIFEST).write_bytes(json_bytes(changed))
        git(self.root, "add", core.MANIFEST)
        git(self.root, "commit", "--amend", "--no-edit")
        self.rejected()

    def payload_mutation(self, path, transform):
        git(self.root, "reset", "--hard", self.payload)
        target = self.root / path
        registry_case_id = None
        if path == core.REGISTRY:
            registry_case_id = self.id()
            negative = self.fixture.registry_case(registry_case_id)
            old = self.fixture.replacement_bytes[core.REGISTRY]
            core._need(core._read(target) == old, "Positive Registrybasis abweichend")
        else:
            old = target.read_bytes() if target.is_file() else b""
        new = transform(old)
        if registry_case_id is not None:
            core._need(type(new) is bytes and new == negative["registry_raw"] and new != old,
                       "Geplante Registrymutation stimmt nicht mit externer Negativquelle ueberein")
            self.probe_registry_case_id = registry_case_id
        if new is None:
            target.unlink()
        else:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(new)
        payload = commit(self.root, "Synthetische unzulaessige Payloadmutation [skip ci]")
        self.probe_payload = payload
        self.probe_manifest_raw = json_bytes(self.make_manifest(payload, registry_case_id=registry_case_id))
        (self.root / core.MANIFEST).write_bytes(self.probe_manifest_raw)
        commit(self.root, "Synthetisches Mutationsmanifest [skip ci]")
        self.rejected()

    def test_positive_real_s_to_c_and_all_boundaries(self):
        result = core.verify_revision(self.original, self.root, require_clean=True,
            replacement_authority=self.fixture.authority_raw,
            replacement_authority_sha256=self.fixture.authority_pin,
            preservation=self.fixture.preservation_raw,
            candidate_receipt=self.fixture.receipt["raw"], candidate_receipt_sha256=self.fixture.receipt["sha256"])
        self.assertEqual(set(result), {"sources", "rawFilesScope", "revision"})
        self.assertEqual(result["rawFilesScope"], "HISTORICAL_ORIGINAL_BINDING_ROWS")
        revision = result["revision"]
        original = {row["path"] for row in self.original["rawFiles"]}
        def replaced(payload):
            paths = git(self.root, "diff", "--no-renames", "--name-only", "-z", core.BASE, payload)
            return original.intersection(paths.decode().split("\0"))
        historical = replaced(core.COMPATIBILITY_S)
        self.assertEqual((len(original - historical), len(historical)), (220, 2))
        self.assertEqual(historical, {
            "produkt/App/Tools/verify_phase0_static.py",
            "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift",
        })
        self.assertEqual(replaced(self.payload), historical | {
            "produkt/App/Chnobel/Persistence/Phase0ArchiveStore.swift",
            "produkt/App/Chnobel/Phase0Session.swift",
            "produkt/App/ChnobelTests/Phase0StoreTests.swift",
        })
        self.assertEqual(revision, dict(manifestSha256=core._hash(self.original_manifest_bytes), payloadCommit=self.payload,
            candidateCommit=self.candidate, legacyOriginalBindings=222, originalPathsUnchanged=217,
            originalPathsReplaced=5, originalPathsDeleted=0, newFilesInSixRoots=2, currentFilesInSixRoots=224,
            payloadTrackedFiles=706, controlFiles=1, currentTrackedFiles=707, native="NOT_RUN", authenticated=False))
        self.assertEqual(len(result["sources"]), 6)
        for row, (path, source, tree) in zip(result["sources"], core.ORIGINS):
            self.assertEqual(row["origin"], dict(path=path, source=source, tree=tree))
            self.assertEqual(row["source"], self.payload)
            self.assertEqual(row["tree"], git(self.root, "rev-parse", self.payload + ":" + path).decode().strip())
        self.assertEqual(git(self.root, "diff", "--name-status", self.payload, self.candidate).decode().strip(), "A\t" + core.MANIFEST)
        for path, source in core.REQUIRED.items():
            self.assertEqual((self.root / path).read_bytes(), git(self.root, "show", source + ":" + path))
        self.record("positive", id=self.id(), report=result)

    def test_missing_manifest_never_old_success(self):
        (self.root / core.MANIFEST).unlink()
        self.rejected()

    def test_empty_manifest(self):
        (self.root / core.MANIFEST).write_bytes(b"")
        self.rejected()

    def test_duplicate_manifest_key(self):
        (self.root / core.MANIFEST).write_bytes(b'{"schemaVersion":1,"schemaVersion":1}')
        self.rejected(message="Doppelter JSON")

    def test_duplicate_nested_manifest_key(self):
        raw = self.original_manifest_bytes.replace(b'"mode": "100644"', b'"mode":"100644","mode":"100644"', 1)
        (self.root / core.MANIFEST).write_bytes(raw)
        self.rejected(message="Doppelter JSON")

    def test_invalid_utf8(self):
        (self.root / core.MANIFEST).write_bytes(b"\xff")
        self.rejected()

    def test_nonfinite_manifest_number(self):
        (self.root / core.MANIFEST).write_bytes(b'{"schemaVersion":NaN}')
        self.rejected()

    def test_manifest_raw_drift_even_if_json_equal(self):
        (self.root / core.MANIFEST).write_bytes(self.original_manifest_bytes + b" ")
        # Diese Rohbytes sind absichtliche Testdaten: die Gitbindung muss ablehnen,
        # nicht zuvor eine veraltete synthetische Transportquittung.
        self.probe_manifest_raw = self.original_manifest_bytes + b" "
        self.rejected(message="Manifestdrift")

    def test_require_clean_precedes_full_inventory(self):
        (self.root / "untracked-probe.txt").write_bytes(b"synthetic")
        self.rejected(clean=True, message="sauberen Commit")

    def test_ignored_file_not_invisible(self):
        path = self.root / "__pycache__/probe.pyc"
        path.parent.mkdir()
        path.write_bytes(b"synthetic")
        self.rejected()

    def test_index_mode_drift(self):
        git(self.root, "update-index", "--chmod=+x", OWN_PATHS[0])
        self.rejected(message="Indexdrift")

    def test_outside_file_committed_after_c(self):
        (self.root / "unexplained.txt").write_bytes(b"synthetic")
        commit(self.root, "Synthetischer Fremdpfad [skip ci]")
        self.rejected()

    def test_forged_parent_with_same_tree(self):
        tree = git(self.root, "rev-parse", self.candidate + "^{tree}").decode().strip()
        sha = git(self.root, "commit-tree", tree, "-p", core.BASE, "-m", "Synthetischer Fremdelter").decode().strip()
        git(self.root, "reset", "--hard", sha)
        self.rejected(message="unmittelbares")

    def test_merge_parent_not_single_s(self):
        tree = git(self.root, "rev-parse", self.candidate + "^{tree}").decode().strip()
        sha = git(self.root, "commit-tree", tree, "-p", self.payload, "-p", core.BASE, "-m", "Synthetischer Merge").decode().strip()
        git(self.root, "reset", "--hard", sha)
        self.rejected(message="unmittelbares")

    def test_original_contract_argument_type_exact(self):
        changed = copy.deepcopy(self.original)
        changed["schemaVersion"] = True
        self.rejected(original=changed, message="Originalvertrag")

    def test_original_contract_argument_untrusted_even_when_file_correct(self):
        changed = copy.deepcopy(self.original)
        changed["rawFiles"][0]["bytes"] = True
        self.rejected(original=changed, message="Originalvertrag")

    def test_real_directory_redirection_rejected(self):
        link = self.root / "produkt/werkzeuge/referenz_phase0"
        target = self.evidence / "junction-target"
        if target.exists():
            shutil.rmtree(target)
        link.rename(target)
        try:
            if os.name == "nt":
                import _winapi
                _winapi.CreateJunction(str(target), str(link))
                self.assertTrue(link.lstat().st_file_attributes & 0x400)
            else:
                link.symlink_to(target, target_is_directory=True)
                self.assertTrue(link.is_symlink())
            self.rejected(message="Umgeleiteter")
            self.record("redirection", kind="junction/reparse" if os.name == "nt" else "symlink", exercised=True)
        finally:
            if link.is_symlink():
                link.unlink()
            elif link.exists():
                link.rmdir()
            target.rename(link)

    def test_real_file_symlink_capability_and_rejection(self):
        path = self.root / OWN_PATHS[0]
        target = self.evidence / "symlink-target.py"
        raw = path.read_bytes()
        target.write_bytes(raw)
        path.unlink()
        try:
            try:
                path.symlink_to(target)
            except OSError as error:
                if os.name != "nt" or getattr(error, "winerror", None) != 1314:
                    raise
                # Explicit capability evidence, not a silent unittest skip or a
                # fabricated symlink rejection. Real reparse coverage is above.
                self.record("capability", id=self.id(), fileSymlink="UNAVAILABLE_PRIVILEGE_1314", error=str(error))
                self.assertFalse(path.exists())
                self.rejected()
            else:
                self.assertTrue(path.is_symlink())
                self.rejected(message="Umgeleiteter")
                self.record("capability", id=self.id(), fileSymlink="EXERCISED")
        finally:
            if path.is_symlink():
                path.unlink()
            path.write_bytes(raw)

    def test_git_symlink_mode_rejected(self):
        blob = git(self.root, "hash-object", "-w", "--stdin", data=b"outside").decode().strip()
        git(self.root, "update-index", "--add", "--cacheinfo", "120000," + blob + ",unbound-link")
        git(self.root, "commit", "-m", "Synthetischer Linkmodus [skip ci]")
        self.rejected(message="Git-Modus")

    def test_hardlink_rejected(self):
        path = self.root / OWN_PATHS[0]
        target = self.evidence / "hardlink-target.py"
        raw = path.read_bytes()
        target.write_bytes(raw)
        path.unlink()
        try:
            os.link(target, path)
            self.rejected(message="Einzeldatei")
        finally:
            path.unlink()
            path.write_bytes(raw)

    def test_livebytes_are_never_cached(self):
        core.verify_revision(self.original, self.root,
            replacement_authority=self.fixture.authority_raw,
            replacement_authority_sha256=self.fixture.authority_pin,
            preservation=self.fixture.preservation_raw,
            candidate_receipt=self.fixture.receipt["raw"], candidate_receipt_sha256=self.fixture.receipt["sha256"])
        (self.root / OWN_PATHS[0]).write_bytes((self.root / OWN_PATHS[0]).read_bytes() + b"\n")
        self.rejected(message="Rohbytebindung")

    def test_swift_rollback_payload(self):
        old = git(self.root, "show", core.BASE + ":produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift")
        self.payload_mutation("produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift", lambda _: old)

    def test_outside_payload_file(self):
        self.payload_mutation("unexplained-payload.txt", lambda _: b"synthetic")

    def test_payload_contains_manifest(self):
        def mutate(m):
            m["payloadCommit"] = self.candidate
            for row in m["currentTrees"]:
                row["sourceCommit"] = self.candidate
            files = core._inventory(str(self.root), self.candidate)
            m["currentFileInventory"] = [files[p] for p in sorted(files)]
        self.manifest_mutation(mutate)


def add_manifest_test(name, mutate):
    def test(self):
        self.manifest_mutation(mutate)
    setattr(SourceRevisionCoreTests, "test_manifest_" + name, test)


for name, value in (("version_bool", True), ("version_float", 1.0), ("version_unknown", 2), ("version_string", "1")):
    add_manifest_test(name, lambda m, v=value: m.update(schemaVersion=v))
add_manifest_test("unknown_field", lambda m: m.update(candidateApproved=True))
add_manifest_test("missing_field", lambda m: m.pop("baseCommit"))
add_manifest_test("base_foreign", lambda m: m.update(baseCommit="0" * 40))
add_manifest_test("old_contract_hash", lambda m: m["originalContract"].update(sha256="0" * 64))
add_manifest_test("control_extra", lambda m: m["controlFiles"].append(dict(path="extra.json", mode="100644")))
add_manifest_test("control_missing", lambda m: m.update(controlFiles=[]))
add_manifest_test("control_unknown", lambda m: m["controlFiles"][0].update(sha256="0" * 64))
for name, value in (("short_sha", "abc"), ("upper_sha", "A" * 40), ("whitespace_sha", " " + core.BASE),
                    ("absent_sha", "0" * 40), ("bool_sha", True)):
    add_manifest_test(name, lambda m, v=value: m.update(payloadCommit=v))
add_manifest_test("tree_object_not_commit", lambda m: m.update(payloadCommit=m["currentTrees"][0]["tree"]))
for field in ("deltaFiles", "currentFileInventory", "currentTrees"):
    add_manifest_test(field + "_empty", lambda m, f=field: m.update({f: []}))
    add_manifest_test(field + "_missing", lambda m, f=field: m[f].pop())
    add_manifest_test(field + "_duplicate", lambda m, f=field: m[f].append(copy.deepcopy(m[f][0])))
    add_manifest_test(field + "_unknown", lambda m, f=field: m[f][0].update(unknown=0))
for name, value in (("absolute", "/outside"), ("traversal", "../outside"), ("dot", "produkt/./file"),
                    ("double_slash", "produkt//file"), ("backslash", "produkt\\file"), ("drive", "F:/file"),
                    ("trailing_space", "produkt/file "), ("device", "produkt/NUL"), ("git_metadata", ".git/config")):
    add_manifest_test("path_" + name, lambda m, v=value: m["currentFileInventory"][0].update(path=v))
for key, name, value in (("bytes", "boolean_bytes", True), ("bytes", "negative_bytes", -1), ("bytes", "float_bytes", 1.0),
                         ("sha256", "upper_hash", "A" * 64), ("sha256", "wrong_hash", "0" * 64),
                         ("blob", "short_blob", "a"), ("mode", "symlink_mode", "120000")):
    add_manifest_test(name, lambda m, k=key, v=value: m["currentFileInventory"][0].update({k: v}))
add_manifest_test("delta_wrong_source", lambda m: m["deltaFiles"][0]["new"].update(sourceCommit=core.BASE))
add_manifest_test("delta_missing_source", lambda m: m["deltaFiles"][0]["new"].pop("sourceCommit"))
add_manifest_test("delta_extra_source", lambda m: m["deltaFiles"][0]["new"].update(issuer="self"))
add_manifest_test("delta_wrong_source_path", lambda m: m["deltaFiles"][0]["new"].update(sourcePath="README.md"))
add_manifest_test("delta_wrong_old", lambda m: next(r for r in m["deltaFiles"] if r["old"] is not None).update(old=None))
add_manifest_test("delta_delete", lambda m: m["deltaFiles"][0].update(operation="delete"))
add_manifest_test("delta_extra", lambda m: m["deltaFiles"].append(dict(path="unbound", operation="add", old=None, new=None)))
add_manifest_test("test_old_id_removed", lambda m: m["testAdditions"]["phase0-ci"]["originalIds"].pop())
add_manifest_test("test_old_id_renamed", lambda m: m["testAdditions"]["phase0-ci"]["originalIds"].__setitem__(0, "test_fake.Fake.test_fake"))
add_manifest_test("test_new_id_duplicate", lambda m: m["testAdditions"]["phase0-ci"]["files"][0]["ids"].append(m["testAdditions"]["phase0-ci"]["files"][0]["ids"][0]))
add_manifest_test("test_new_id_old", lambda m: m["testAdditions"]["phase0-ci"]["files"][0]["ids"].__setitem__(0, m["testAdditions"]["phase0-ci"]["originalIds"][0]))
add_manifest_test("test_wrong_lane", lambda m: m["testAdditions"]["swift-static"].update(files=m["testAdditions"]["phase0-ci"]["files"]))
add_manifest_test("test_missing_file", lambda m: m["testAdditions"]["phase0-ci"].update(files=[]))
add_manifest_test("test_static_unapproved_id", lambda m: m["testAdditions"]["swift-static"]["files"][0]["ids"].__setitem__(0, "test_phase0_legacy_locations.LegacyLocationTests.test_forged"))


def add_live_test(name, path, operation):
    def test(self):
        target = self.root / path
        raw = target.read_bytes()
        if operation == "delete":
            target.unlink()
        elif operation == "crlf":
            self.assertIn(b"\n", raw)
            target.write_bytes(raw.replace(b"\n", b"\r\n"))
        elif operation == "rollback":
            target.write_bytes(git(self.root, "show", core.BASE + ":" + path))
        else:
            target.write_bytes(raw + b"\n")
        if operation == "committed":
            commit(self.root, "Synthetische committed Mutation [skip ci]")
        in_roots = any(path.startswith(p + "/") for p, _, _ in core.ORIGINS)
        self.rejected(message="Snapshot-Tree" if operation == "committed" and in_roots else None)
    setattr(SourceRevisionCoreTests, "test_live_" + name + "_" + operation, test)


for name, path in (("swift", "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift"),
                   ("readme", "produkt/vertraege/v0/README.original.md"), ("static_test", core.STATIC_TEST),
                   ("new_module", OWN_PATHS[0]), ("new_core_test", OWN_PATHS[1])):
    for operation in ("bytes", "delete", "crlf", "committed"):
        add_live_test(name, path, operation)
add_live_test("swift", "produkt/Packages/Sources/EvidenceKit/Phase0JSON.swift", "rollback")
for name, path in (("contract", core.CONTRACT), ("norm", "docs/adr/0008-technische-schliessung-minimalmanifest.md"),
                   ("helper", core.CI + "snapshot.py"), ("old_test", core.CI + "tests/test_phase0_binding.py")):
    add_live_test(name, path, "bytes")
    def test(self, p=path):
        self.payload_mutation(p, lambda raw: raw + b"\n")
    setattr(SourceRevisionCoreTests, "test_protected_payload_" + name, test)
for index, (prefix, _, _) in enumerate(core.ORIGINS):
    for committed in (False, True):
        def test(self, p=prefix, committed=committed):
            (self.root / p / "unbound-probe.txt").write_bytes(b"synthetic")
            if committed:
                commit(self.root, "Synthetischer Rootzusatz [skip ci]")
            self.rejected(message="Snapshot-Tree" if committed else "Ungebundene")
        setattr(SourceRevisionCoreTests, f"test_root_{index}_extra_{'committed' if committed else 'live'}", test)
for name, mutate in (
    ("wrong_union", lambda r: r["suites"]["phase0-ci"].update(idsSha256="0" * 64)),
    ("bool_count", lambda r: r["suites"]["phase0-ci"].update(expected=True)),
    ("wrong_lane", lambda r: r["suites"]["phase0-ci"].update(source=r["suites"]["historical-ci"]["source"])),
    ("old_hash", lambda r: r["suites"]["phase0-ci"]["files"][0].update(sha256="0" * 64)),
    ("missing_test", lambda r: r["suites"]["phase0-ci"]["files"].pop()),
    ("recovery_drift", lambda r: r["suites"]["recovery-context"].update(expected=1)),
    ("historical_drift", lambda r: r["suites"]["historical-ci"].update(source="candidate")),
    ("extra_field", lambda r: r.update(approved=True)),
):
    def test(self, mutate=mutate):
        def change(raw):
            value = core._json(raw)
            mutate(value)
            return json_bytes(value)
        self.payload_mutation(core.REGISTRY, change)
    setattr(SourceRevisionCoreTests, "test_registry_" + name, test)


if __name__ == "__main__":
    unittest.main()
