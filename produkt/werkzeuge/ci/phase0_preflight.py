"""Phase0-Entwicklungspruefung; historische CI-Population separat, keine Abnahme.

Registry-IDs: SHA256 von UTF-8, sortierte eindeutige Test.id(), je eine Zeile
mit abschliessendem LF. Discovery bindet vor Ausfuehrung; Ergebnisse enthalten
zusaetzlich die wirklich gestarteten und erfolgreichen Identitaeten. Historische
Tests laufen unveraendert im echten detached Worktree, nie mit ersetztem ROOT.
"""
from __future__ import annotations
import argparse
import ast
from contextlib import contextmanager
import hashlib
import inspect
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import unittest

from jsonschema import Draft202012Validator

ROOT = Path(__file__).resolve().parents[3]
REGISTRY = Path(__file__).with_name("phase0-python-suites.json")
LEGACY_SHA = "48db40ff163de70a89f584ea97f74f0945612923"
CI_TESTS = "produkt/werkzeuge/ci/tests"
# Names, source and routing are fixed independently of discovered results.
LANES = {
    "reference-phase0": ("produkt/werkzeuge/referenz_phase0/tests", "test_*.py", "candidate", 424),
    "reference-legacy": ("produkt/werkzeuge/referenz/tests", "test_*.py", "candidate", 232),
    "swift-static": ("produkt/App/Tools", "test_*.py", "candidate", 102),
    "phase0-ci": (CI_TESTS, "test_phase0_*.py", "candidate", None),
    "historical-ci": (CI_TESTS, "test_*.py", LEGACY_SHA, None),
    "recovery-volume": (CI_TESTS, "test_recovery_volume.py", "candidate", 8),
    "recovery-context": (CI_TESTS, "test_recovery_runner_context.py", "candidate", 38),
    "recovery-controller": ("produkt/werkzeuge/steuerung/tests", "test_*.py", "candidate", 83),
}
PREFLIGHT = ("reference-phase0", "reference-legacy", "swift-static", "phase0-ci", "historical-ci")
RECOVERY = ("recovery-volume", "recovery-context", "recovery-controller")


def digest(raw: bytes) -> str:
    return hashlib.sha256(raw).hexdigest()


def unique_object(pairs):
    obj = {}
    for key, value in pairs:
        if key in obj:
            raise ValueError("Doppelter JSON-Schluessel: " + key)
        obj[key] = value
    return obj


def git(root: Path, *args: str) -> bytes:
    return subprocess.check_output(["git", *args], cwd=root)


def bind_source(root: Path, expected: str) -> str:
    if not isinstance(expected, str) or re.fullmatch(r"[0-9a-f]{40}", expected) is None:
        raise ValueError("EXPECTED_SOURCE_SHA muss ein exakter Commit sein")
    if Path(git(root, "rev-parse", "--show-toplevel").decode().strip()).resolve() != root.resolve():
        raise ValueError("Quellwurzel ist kein eigenes Worktree")
    actual = git(root, "rev-parse", "HEAD").decode().strip()
    if actual != expected:
        raise ValueError("Fremder Quell-SHA")
    if git(root, "status", "--porcelain", "--untracked-files=all").strip():
        raise ValueError("Ausfuehrung verlangt einen sauberen Commit")
    return actual


def tracked_paths(root: Path = ROOT) -> list[Path]:
    return [root / p.decode("utf-8") for p in git(root, "ls-files", "-z").split(b"\0") if p]


def check_repository(root: Path = ROOT) -> dict:
    """Alle Repositorypruefungen des erhaltenen preflight.py, ohne Altvertrag."""
    paths = tracked_paths(root)
    forbidden_suffixes = {".p8", ".p12", ".mobileprovision", ".ipa", ".zip", ".xcarchive", ".sqlite", ".db"}
    credential = re.compile(r"(?:gh[pousr]_[A-Za-z0-9_]{30,}|github_pat_[A-Za-z0-9_]{35,}|-----BEGIN (?:RSA |EC )?PRIVATE KEY-----)")
    counts = {"files": len(paths), "schemas": 0, "json": 0, "python": 0}
    for path in paths:
        rel = path.relative_to(root).as_posix()
        if path.suffix.lower() in forbidden_suffixes or path.name == ".env" or path.name.startswith(".env."):
            raise ValueError(f"Unzulaessiger Repository-Pfad: {rel}")
        if any(part.endswith(".xcarchive") or part in {"DerivedData", ".build"} for part in path.parts):
            raise ValueError(f"Buildartefakt im Repository: {rel}")
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if credential.search(text):
            raise ValueError(f"Credential-Muster gefunden (Wert unterdrueckt): {rel}")
        if path.suffix == ".json":
            document = json.loads(text)
            counts["json"] += 1
            if path.name.endswith(".schema.json"):
                Draft202012Validator.check_schema(document)
                counts["schemas"] += 1
        if path.suffix == ".py":
            ast.parse(text, filename=rel)
            counts["python"] += 1
        if path.suffix == ".swift":
            if "\u00df" in text:
                raise ValueError(f"Schweizer Schreibweise verletzt: {rel}")
            if re.search(r"\b(?:URLSession|NWConnection|WKWebView)\b", text):
                raise ValueError(f"Netzwerkgrenze der App verletzt: {rel}")
            if "RecognitionKit" in path.parts and re.search(r"\bimport\s+(?:TaskEngine|LearningEngine|ContentPacks|CurriculumKit)\b", text):
                raise ValueError(f"Erkennungsabhaengigkeit verletzt: {rel}")
    if counts["schemas"] < 3:
        raise ValueError("Pflichtschemas fehlen")
    rights = (root / "docs/rechteverzeichnis.md").read_text(encoding="utf-8")
    if len([line for line in rights.splitlines() if line.startswith("|")]) <= 2:
        raise ValueError("Rechteinventar ist noch leer")
    if not (root / "produkt/Packages/Package.swift").is_file():
        raise ValueError("Swift-Package fehlt")
    return counts


def load_registry() -> dict:
    document = json.loads(REGISTRY.read_bytes(), object_pairs_hook=unique_object)
    if (set(document) != {"schemaVersion", "idEncoding", "suites"}
            or type(document["schemaVersion"]) is not int or document["schemaVersion"] != 1
            or document["idEncoding"] != "UTF-8 sorted unique Test.id plus LF per ID"
            or set(document["suites"]) != set(LANES)):
        raise ValueError("Unvollstaendige Python-Suite-Registry")
    for name, (directory, pattern, source, fixed_count) in LANES.items():
        row = document["suites"][name]
        if (set(row) != {"directory", "pattern", "source", "expected", "idsSha256", "files"}
                or (row["directory"], row["pattern"], row["source"]) != (directory, pattern, source)
                or type(row["expected"]) is not int or row["expected"] <= 0
                or fixed_count is not None and row["expected"] != fixed_count
                or re.fullmatch(r"[0-9a-f]{64}", row["idsSha256"]) is None
                or not row["files"]):
            raise ValueError("Ungueltige Suite-Bindung: " + name)
        names = []
        for item in row["files"]:
            path = Path(item["path"])
            if (set(item) != {"path", "sha256"} or path.as_posix() != item["path"]
                    or path.is_absolute() or ".." in path.parts or "\\" in item["path"]
                    or path.parent.as_posix() != directory or not path.match(pattern)
                    or re.fullmatch(r"[0-9a-f]{64}", item["sha256"]) is None):
                raise ValueError("Ungueltige Testdateibindung")
            names.append(item["path"])
        if names != sorted(set(names)):
            raise ValueError("Doppelte/ungeordnete Testdateien")
    # No old or new CI test disappears between the two source populations.
    partitions = [document["suites"][name]["files"] for name in ("historical-ci", "phase0-ci", "recovery-volume", "recovery-context")]
    paths = [row["path"] for part in partitions for row in part]
    actual = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / CI_TESTS).glob("test_*.py"))
    if sorted(paths) != actual or len(set(paths)) != len(paths):
        raise ValueError("CI-Gesamtinventar fehlt/doppelt; kein Test darf verschwinden")
    for row in partitions[0]:
        frozen = git(ROOT, "show", LEGACY_SHA + ":" + row["path"])
        if digest(frozen) != row["sha256"] or (ROOT / row["path"]).read_bytes() != frozen:
            raise ValueError("Historische Testbytes wurden veraendert")
    return document


def file_inventory(root: Path, row: dict) -> list[dict]:
    files = []
    for path in sorted((root / row["directory"]).glob(row["pattern"])):
        if path.is_symlink() or not path.is_file() or path.resolve().parent != (root / row["directory"]).resolve():
            raise ValueError("Umgeleitete Testdatei")
        files.append({"path": path.relative_to(root).as_posix(), "sha256": digest(path.read_bytes())})
    if not files:
        raise ValueError("Leeres Testdateiinventar")
    return files


def flatten(suite):
    for item in suite:
        if isinstance(item, unittest.TestSuite):
            yield from flatten(item)
        else:
            yield item


def identity_digest(ids: list[str]) -> str:
    if not ids or len(set(ids)) != len(ids) or any(not isinstance(i, str) or not i or "\n" in i for i in ids):
        raise ValueError("Leere/doppelte Testidentitaeten")
    return digest(("\n".join(sorted(ids)) + "\n").encode("utf-8"))


def discover(root: Path, row: dict):
    sys.path.insert(0, str(root))
    loader = unittest.TestLoader()
    suite = loader.discover(str(root / row["directory"]), pattern=row["pattern"])
    if loader.errors:
        raise ValueError("Testdiscovery fehlgeschlagen: " + "\n".join(loader.errors))
    cases = list(flatten(suite))
    allowed = {(root / item["path"]).resolve() for item in row["files"]}
    if any(Path(inspect.getfile(type(case))).resolve() not in allowed for case in cases):
        raise ValueError("Testimport aus falscher Quelle")
    ids = [case.id() for case in cases]
    if len(ids) != row["expected"] or identity_digest(ids) != row["idsSha256"]:
        raise ValueError("Vorab gebundene Test-IDs/Fallzahl abweichend")
    return suite, sorted(ids)


class RecordingResult(unittest.TextTestResult):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.started_ids = []
        self.success_ids = []

    def startTest(self, test):
        self.started_ids.append(test.id())
        super().startTest(test)

    def addSuccess(self, test):
        self.success_ids.append(test.id())
        super().addSuccess(test)


def execute_suite(suite, expected_ids: list[str]) -> dict:
    identity_digest(expected_ids)
    result = unittest.TextTestRunner(verbosity=2, resultclass=RecordingResult).run(suite)
    summary = {"expected": len(expected_ids), "executed": result.testsRun,
               "expectedTestIds": expected_ids, "executedTestIds": sorted(result.started_ids),
               "successfulTestIds": sorted(result.success_ids),
               "failures": len(result.failures), "errors": len(result.errors),
               "skipped": len(result.skipped), "expectedFailures": len(result.expectedFailures),
               "unexpectedSuccesses": len(result.unexpectedSuccesses)}
    summary["passed"] = (result.wasSuccessful() and result.testsRun == len(expected_ids)
                         and sorted(result.started_ids) == sorted(expected_ids)
                         and sorted(result.success_ids) == sorted(expected_ids)
                         and not result.skipped and not result.expectedFailures
                         and not result.unexpectedSuccesses)
    return summary


def output_file(path: Path, document: dict) -> None:
    if path.resolve().is_relative_to(ROOT.resolve()):
        raise ValueError("Berichte gehoeren ausserhalb des Repositories")
    path.parent.mkdir(parents=True, exist_ok=True)
    # A failed or previous run is never overwritten by a later result.
    with path.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(document, stream, sort_keys=True, indent=2)
        stream.write("\n")


@contextmanager
def revision_runtime(name: str, source_root: Path, report: Path):
    """CI-Kernproben aus dem externen Berichtbereich versorgen, nie aus Erbung."""
    if name != "phase0-ci":
        yield None
        return
    if not report.is_absolute():
        raise ValueError("Quellrevisionsbericht verlangt absoluten externen Pfad")
    runtime = report.parent / (report.name + ".revision-runtime")
    for target in (report, runtime):
        resolved = target.resolve()
        if any(resolved.is_relative_to(root.resolve()) for root in (ROOT, source_root)):
            raise ValueError("Quellrevisionsruntime gehoert ausserhalb der Quellen")
        if os.name == "nt" and resolved.drive.upper() != "F:":
            raise ValueError("Quellrevisionsruntime verlangt echtes F:")
        for part in (target, *target.parents):
            try:
                info = part.lstat()
            except FileNotFoundError:
                continue
            if part.is_symlink() or getattr(info, "st_file_attributes", 0) & 0x400:
                raise ValueError("Umgeleiteter Quellrevisions-Berichtpfad")
    report.parent.mkdir(parents=True, exist_ok=True)
    runtime.mkdir()  # Ein eigener Bereich pro Bericht; alte Belege nie wiederverwenden.
    previous = os.environ.get("CHNOBEL_REVISION_RUNTIME")
    os.environ["CHNOBEL_REVISION_RUNTIME"] = str(runtime)
    try:
        yield runtime
    finally:
        if previous is None:
            os.environ.pop("CHNOBEL_REVISION_RUNTIME", None)
        else:
            os.environ["CHNOBEL_REVISION_RUNTIME"] = previous


def run_lane(name: str, source_root: Path, report: Path, *, bind_only: bool = False) -> int:
    registry = load_registry()
    row = registry["suites"][name]
    candidate = os.environ.get("EXPECTED_SOURCE_SHA", "")
    bind_source(ROOT, candidate)
    expected_source = candidate if row["source"] == "candidate" else LEGACY_SHA
    if row["source"] == "candidate" and source_root.resolve() != ROOT.resolve():
        raise ValueError("Kandidatenlauf aus fremder Wurzel")
    if row["source"] == LEGACY_SHA:
        if source_root.resolve() == ROOT.resolve() or git(source_root, "branch", "--show-current").strip():
            raise ValueError("Historischer Lauf verlangt eigenen detached Worktree")
    bind_source(source_root, expected_source)
    files = file_inventory(source_root, row)
    if files != row["files"]:
        raise ValueError("Testdateien fehlen/veraendert/ungeprueft")
    suite, ids = discover(source_root, row)
    result = {"suite": name, "sourceSha": expected_source, "candidateSha": candidate,
              "scope": "HISTORICAL_SELF_TESTS_NOT_CANDIDATE_VERDICT" if name == "historical-ci" else "CANDIDATE_DEVELOPMENT_ONLY",
              "registrySha256": digest(REGISTRY.read_bytes()), "files": files,
              "idsSha256": identity_digest(ids), "expected": len(ids),
              "expectedTestIds": ids, "native": "NOT_RUN", "mergeAuthorized": False,
              "releaseAuthorized": False, "status": "BOUND_NOT_RUN"}
    if not bind_only:
        with revision_runtime(name, source_root, report) as runtime:
            if runtime is not None:
                result["revisionRuntime"] = str(runtime)
            result.update(execute_suite(suite, ids))
        result["status"] = "PASS" if result["passed"] else "FAIL"
        try:
            bind_source(source_root, expected_source)
            bind_source(ROOT, candidate)
            if file_inventory(source_root, row) != files:
                raise ValueError("Testbytes waehrend Ausfuehrung veraendert")
        except (ValueError, OSError, subprocess.SubprocessError) as error:
            result.update(passed=False, status="FAIL", bindingError=str(error))
    output_file(report, result)
    print(json.dumps(result, sort_keys=True), flush=True)
    return 0 if bind_only or result["passed"] else 1


@contextmanager
def historical_worktree(runtime: Path):
    runtime.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="historical-ci-", dir=runtime) as temporary:
        source = Path(temporary) / "source"
        subprocess.run(["git", "-c", "core.autocrlf=false", "worktree", "add", "--detach", str(source), LEGACY_SHA],
                       cwd=ROOT, check=True)
        try:
            bind_source(source, LEGACY_SHA)
            yield source
        finally:
            # No force removal: unexpected writes are a failure, not hidden evidence.
            subprocess.run(["git", "worktree", "remove", str(source)], cwd=ROOT, check=True)


def candidate_checks() -> dict:
    bind_source(ROOT, os.environ.get("EXPECTED_SOURCE_SHA", ""))
    sys.path.insert(0, str(ROOT))
    from produkt.werkzeuge.ci.phase0_workflow_security import check_workflows
    from produkt.werkzeuge.ci.phase0_snapshot import verify
    return {"repository": check_repository(), "workflow": check_workflows(ROOT),
            "snapshot": verify(require_clean=True)}


def child_lane(name, root, output, bind_only=False):
    command = [sys.executable, "-B", str(Path(__file__).resolve()), "--suite", name,
               "--source-root", str(root), "--output", str(output)]
    if bind_only:
        command.append("--bind-only")
    return subprocess.run(command, cwd=root).returncode


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--suite", choices=LANES)
    parser.add_argument("--source-root", type=Path, default=ROOT)
    parser.add_argument("--output", type=Path)
    parser.add_argument("--bind-only", action="store_true")
    parser.add_argument("--recovery", action="store_true")
    args = parser.parse_args()
    if args.suite:
        if args.output is None or args.recovery:
            parser.error("Einzellauf verlangt --output; keine --recovery-Kombination")
        return run_lane(args.suite, args.source_root, args.output, bind_only=args.bind_only)
    if args.source_root != ROOT:
        parser.error("Quellwurzel nur fuer gebundenen Einzellauf")
    output = args.output
    if output is None:
        output = Path(os.environ["TEMP" if args.recovery else "RUNNER_TEMP"]) / ("phase0-recovery" if args.recovery else "phase0-preflight")
    if output.resolve().is_relative_to(ROOT.resolve()):
        raise ValueError("Runtime gehoert ausserhalb des Repositories")
    output.mkdir(parents=True, exist_ok=True)
    checks = candidate_checks()
    output_file(output / "source.json", checks)
    lanes = RECOVERY if args.recovery else PREFLIGHT

    def run_all(legacy_root=None):
        sources = {name: legacy_root if name == "historical-ci" else ROOT for name in lanes}
        # Complete binding of every population before the first test runs.
        for name in lanes:
            code = child_lane(name, sources[name], output / (name + "-bound.json"), True)
            if code:
                raise ValueError("Vorabbindung fehlgeschlagen: " + name)
        if args.bind_only:
            return 0
        codes = {name: child_lane(name, sources[name], output / (name + "-result.json")) for name in lanes}
        if not args.recovery:
            for name, command in (
                ("project", ["produkt/App/Tools/generate_project.py", "--check"]),
                ("static", ["produkt/App/Tools/verify_static.py", "--swift-parser"]),
            ):
                codes[name] = subprocess.run([sys.executable, "-B", *command], cwd=ROOT).returncode
        bind_source(ROOT, os.environ["EXPECTED_SOURCE_SHA"])
        output_file(output / "summary.json", {"candidateSha": os.environ["EXPECTED_SOURCE_SHA"],
                    "exitCodes": codes, "passed": not any(codes.values()),
                    "historicalSourceSha": LEGACY_SHA if not args.recovery else None,
                    "scope": "DEVELOPMENT_ONLY_NO_APPROVAL", "native": "NOT_RUN",
                    "integrationBlocked": True, "mergeAuthorized": False, "releaseAuthorized": False})
        return int(any(codes.values()))

    if args.recovery:
        return run_all()
    with historical_worktree(output) as legacy:
        return run_all(legacy)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except (ValueError, OSError, KeyError, TypeError, subprocess.SubprocessError) as error:
        print("Phase0-Preflight FAIL: " + str(error), file=sys.stderr)
        raise SystemExit(1)
