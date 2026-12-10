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


def _verify(original: dict, root: Path, require_clean: bool) -> dict:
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
    _need(type(manifest["schemaVersion"]) is int and manifest["schemaVersion"] == 1, "Unbekannte Manifestversion")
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
    changed = _deltas(repo, manifest, base, payload, original)
    _registry(repo, manifest["testAdditions"], base, payload)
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


def verify_revision(original: dict, root: Path, *, require_clean: bool = False) -> dict:
    """Validate the fixed manifest; every malformed/missing input raises ValueError.

    The caller's original object is compared type-exactly to the pinned original
    JSON blob. No caller-selected manifest, discovery-derived oracle or fallback.
    Filesystem/JSON/Git failures are errors, never an old snapshot success path.
    """
    try:
        return _verify(original, Path(root), require_clean)
    except (OSError, KeyError, TypeError, UnicodeError, IndexError, subprocess.SubprocessError) as error:
        raise ValueError("Quellrevision ungueltig: " + str(error)) from error
