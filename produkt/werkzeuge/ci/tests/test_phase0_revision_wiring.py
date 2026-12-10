"""Additive S->C-Verdrahtung: reale Git-/Dateiproben, native Prozesse NOT_RUN.

Nur die eigenen synthetischen Klone werden mutiert. Prozess-Nichtausfuehrung
und Env-Routing sind ausdrueckliche unit/synthetic-Proben, keine native Abnahme.
Kein Test startet rekursiv die phase0-ci-Gesamtsuite.
"""
import contextlib
import copy
import io
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch

from produkt.werkzeuge.ci import phase0_preflight as preflight
from produkt.werkzeuge.ci import phase0_run as driver
from produkt.werkzeuge.ci import phase0_snapshot as snapshot
from produkt.werkzeuge.ci import phase0_source_revision as core
from produkt.werkzeuge.ci.tests import test_phase0_source_revision as fixture_tools

SOURCE_ROOT = Path(__file__).resolve().parents[4]
OWN_PATHS = (core.CI + "phase0_snapshot.py", core.CI + "phase0_preflight.py",
             core.CI + "tests/test_phase0_revision_wiring.py")


def build_fixture(source_root, evidence):
    """Aktuelle Quelle, nie historische Testumlenkung; Freeze vor verify/Lauf."""
    evidence.mkdir(parents=True, exist_ok=False)
    root = evidence / "c"
    git = fixture_tools.git
    source_sha = git(source_root, "rev-parse", "HEAD").decode().strip()
    git(source_root, "clone", "--shared", "--no-checkout", str(source_root), str(root))
    git(root, "config", "core.longpaths", "true")
    git(root, "checkout", "--detach", source_sha)
    for path in OWN_PATHS:
        (root / path).write_bytes((source_root / path).read_bytes())
    # Ein aktuelles C darf Quelle sein; das neue S enthaelt kein Manifest.
    (root / core.MANIFEST).unlink(missing_ok=True)
    registry = core._json(git(root, "show", core.BASE + ":" + core.REGISTRY))
    additions, discovered = {}, {}
    for lane, extras in (("swift-static", [core.STATIC_TEST]),
                         ("phase0-ci", sorted(core.NEW_TESTS))):
        row = registry["suites"][lane]
        files = [r["path"] for r in row["files"]] + extras
        found = fixture_tools.identities(root, files)
        discovered.update(found)
        original_ids = sorted(i for r in row["files"] for i in found[r["path"]])
        if len(original_ids) != row["expected"] or core._id_digest(original_ids) != row["idsSha256"]:
            raise ValueError("Originale Testpopulation veraendert")
        added = [dict(path=p, sha256=core._hash((root / p).read_bytes()), ids=found[p]) for p in extras]
        additions[lane] = dict(originalIds=original_ids, files=added)
        ids = sorted(original_ids + [i for r in added for i in r["ids"]])
        row.update(expected=len(ids), idsSha256=core._id_digest(ids),
                   files=sorted(row["files"] + [dict(path=r["path"], sha256=r["sha256"]) for r in added],
                                key=lambda r: r["path"]))
    (root / core.REGISTRY).write_bytes(fixture_tools.json_bytes(registry))
    payload = fixture_tools.commit(root, "Synthetischer aktueller Verdrahtungspayload [skip ci]")
    state = SimpleNamespace(root=root, base=core._inventory(str(root), core.BASE), additions=additions)
    manifest = fixture_tools.SourceRevisionCoreTests.make_manifest.__func__(state, payload)
    manifest_bytes = fixture_tools.json_bytes(manifest)
    (root / core.MANIFEST).write_bytes(manifest_bytes)
    candidate = fixture_tools.commit(root, "Synthetische separate Manifestaddition [skip ci]")
    original = core._json(git(root, "show", core.BASE + ":" + core.CONTRACT))
    frozen = dict(scope="SYNTHETIC_ONLY_NOT_PRODUCT_CANDIDATE", sourceHead=source_sha,
                  payload=payload, candidate=candidate, manifestSha256=core._hash(manifest_bytes),
                  inventory=core._inventory(str(root), candidate), additions=additions,
                  identitiesByFile=discovered, registry=registry, native="NOT_RUN",
                  candidateApproved=False, mergeAuthorized=False, releaseAuthorized=False)
    (evidence / "freeze.json").write_bytes(fixture_tools.json_bytes(frozen))
    return SimpleNamespace(root=root, evidence=evidence, payload=payload, candidate=candidate,
                           manifest=manifest, original=original, frozen=frozen)


class RevisionWiringTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        value = os.environ.get("CHNOBEL_REVISION_RUNTIME")
        if not value:
            raise ValueError("Explizite Preflight-Quellrevisionsruntime fehlt")
        runtime = Path(value).resolve()
        if runtime.is_relative_to(SOURCE_ROOT) or (os.name == "nt" and runtime.drive.upper() != "F:"):
            raise ValueError("Echte externe Quellrevisionsruntime erforderlich")
        parent = Path(tempfile.mkdtemp(prefix="wiring-", dir=runtime))
        cls.fixture = build_fixture(SOURCE_ROOT, parent / "f")
        cls.root = cls.fixture.root

    def setUp(self):
        fixture_tools.git(self.root, "reset", "--hard", self.fixture.candidate)
        fixture_tools.git(self.root, "clean", "-fdx")

    def tearDown(self):
        fixture_tools.git(self.root, "reset", "--hard", self.fixture.candidate)
        fixture_tools.git(self.root, "clean", "-fdx")

    def record(self, **data):
        with (self.fixture.evidence / "probes.jsonl").open("a", encoding="utf-8") as stream:
            stream.write(json.dumps(dict(id=self.id(), **data), sort_keys=True) + "\n")

    def rejected(self):
        # Jede Mutation vor Pruefung extern binden; Rohmanifest nicht ueberschreiben.
        manifest = self.root / core.MANIFEST
        raw = manifest.read_bytes() if manifest.exists() else None
        if raw is not None:
            (self.fixture.evidence / (self._testMethodName + ".manifest")).write_bytes(raw)
        self.record(event="negative-freeze", head=fixture_tools.git(self.root, "rev-parse", "HEAD").decode().strip(),
                    manifestSha256=core._hash(raw) if raw is not None else None,
                    status=fixture_tools.git(self.root, "status", "--porcelain", "--untracked-files=all").decode())
        with self.assertRaises(ValueError) as caught:
            snapshot.verify(root=self.root)
        self.record(event="negative", error=str(caught.exception))

    def manifest_mutation(self, change):
        manifest = copy.deepcopy(self.fixture.manifest)
        change(manifest)
        (self.root / core.MANIFEST).write_bytes(fixture_tools.json_bytes(manifest))
        fixture_tools.git(self.root, "add", core.MANIFEST)
        fixture_tools.git(self.root, "commit", "--amend", "--no-edit")
        self.rejected()

    def test_positive_current_s_to_c_retains_every_boundary(self):
        result = snapshot.verify(root=self.root, require_clean=True)
        report = core.verify_revision(self.fixture.original, self.root, require_clean=True)
        self.assertEqual(result["revision"], report["revision"])
        self.assertEqual(result["rawFilesScope"], "HISTORICAL_ORIGINAL_BINDING_ROWS")
        self.assertEqual(result["rawFiles"], 222)
        self.assertEqual(result["sourceTrees"], report["sources"])
        self.assertEqual(len(result["sourceTrees"]), 6)
        self.assertEqual(result["revision"]["candidateCommit"], self.fixture.candidate)
        self.assertEqual(result["revision"]["payloadCommit"], self.fixture.payload)
        self.assertEqual(result["expected"], {"packages": 435, "swiftdata": 32, "ui": 21})
        self.assertEqual(len(result["historicalFailures"]), 3)
        self.assertTrue(result["integrationBlocked"])
        self.assertFalse(result["mergeAuthorized"] or result["releaseAuthorized"])
        self.assertFalse(result["revision"]["authenticated"])
        self.assertEqual(result["native"], "NOT_RUN")
        self.record(event="positive", report=result)

    def test_missing_manifest_has_no_fallback(self):
        (self.root / core.MANIFEST).unlink()
        self.rejected()

    def test_forged_manifest(self):
        (self.root / core.MANIFEST).write_bytes(b"{}")
        self.rejected()

    def test_duplicate_manifest_key(self):
        raw = fixture_tools.json_bytes(self.fixture.manifest)
        (self.root / core.MANIFEST).write_bytes(raw.replace(b'{', b'{"schemaVersion":1,', 1))
        self.rejected()

    def test_duplicate_nested_manifest_key(self):
        raw = fixture_tools.json_bytes(self.fixture.manifest)
        (self.root / core.MANIFEST).write_bytes(raw.replace(b'"mode": "100644"', b'"mode":"100644","mode":"100644"', 1))
        self.rejected()

    def test_wrong_candidate_parent_even_with_correct_payload_history(self):
        fixture_tools.git(self.root, "commit", "--allow-empty", "-m", "Synthetischer fremder C-Elternknoten [skip ci]")
        self.rejected()

    def test_additional_local_file(self):
        (self.root / "unbound-wiring.txt").write_bytes(b"synthetic")
        self.rejected()

    def test_additional_ignored_file(self):
        path = self.root / "__pycache__/unbound-wiring.pyc"
        path.parent.mkdir(exist_ok=True)
        path.write_bytes(b"synthetic, kein Bytecode")
        self.assertTrue(fixture_tools.git(self.root, "check-ignore", path.relative_to(self.root).as_posix()))
        self.rejected()

    def test_separate_current_mutation_despite_correct_history(self):
        # Unveraenderte C-/S-Objekte legitimieren keine neuen aktuellen Bytes.
        path = self.root / core.CI / "phase0_snapshot.py"
        path.write_bytes(path.read_bytes() + b"\n# synthetic current mutation\n")
        self.assertEqual(fixture_tools.git(self.root, "rev-parse", "HEAD").decode().strip(), self.fixture.candidate)
        self.rejected()

    def test_index_mode_drift(self):
        fixture_tools.git(self.root, "update-index", "--chmod=+x", core.CI + "phase0_snapshot.py")
        self.rejected()

    def test_original_contract_cannot_gain_fields(self):
        original = copy.deepcopy(self.fixture.original)
        original["revision"] = self.fixture.manifest
        with patch.object(snapshot, "contract", return_value=original), self.assertRaises(ValueError):
            snapshot.verify(root=self.root)

    def test_real_driver_binding_failure_precedes_all_native_commands(self):
        (self.root / core.MANIFEST).unlink()
        runtime = self.fixture.evidence / "driver-negative"
        runtime.mkdir()
        out, err = io.StringIO(), io.StringIO()
        env = dict(RUNNER_TEMP=str(runtime), EXPECTED_SOURCE_SHA=self.fixture.candidate,
                   GITHUB_RUN_ID="synthetic", GITHUB_RUN_ATTEMPT="1", GITHUB_JOB="wiring")
        with patch.object(driver, "ROOT", self.root), patch.dict(os.environ, env), \
                patch.object(driver.Commands, "run", side_effect=AssertionError("Native Ausfuehrung verboten")) as native, \
                contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            self.assertEqual(driver.main(), 1)
        native.assert_not_called()
        report = json.loads(next(line.split(" ", 1)[1] for line in out.getvalue().splitlines()
                                 if line.startswith("PHASE0_NATIVE_DIAGNOSIS ")))
        self.assertEqual(report["failure"]["stage"], "binding")
        self.assertEqual(report["commands"], [])
        self.assertTrue(all(report["stages"][s] == "NOT_RUN" for s in driver.STAGES if s != "binding"))
        self.record(event="unit/synthetic-native-nonexecution", report=report, stderr=err.getvalue())

    def test_real_preflight_binding_failure_precedes_children(self):
        path = self.root / core.CI / "phase0_snapshot.py"
        path.write_bytes(path.read_bytes() + b"\n")
        output = self.fixture.evidence / "preflight-negative"
        with patch.object(preflight, "ROOT", self.root), \
                patch.dict(os.environ, {"EXPECTED_SOURCE_SHA": self.fixture.candidate}), \
                patch.object(sys, "argv", ["phase0_preflight.py", "--output", str(output)]), \
                patch.object(preflight, "child_lane", side_effect=AssertionError("Child verboten")) as child:
            with self.assertRaisesRegex(ValueError, "sauberen Commit"):
                preflight.main()
        child.assert_not_called()
        self.record(event="unit/synthetic-preflight-nonexecution", children=0, native="NOT_RUN")


def manifest_case(name, change):
    def test(self):
        self.manifest_mutation(change)
    setattr(RevisionWiringTests, "test_manifest_" + name, test)


manifest_case("unexpected_field", lambda m: m.update(unexpected=True))
manifest_case("wrong_s", lambda m: m.update(payloadCommit="0" * 40))
manifest_case("wrong_s_tree_source", lambda m: m["currentTrees"][0].update(sourceCommit=core.BASE))
manifest_case("wrong_original", lambda m: m["originalContract"].update(sha256="0" * 64))
manifest_case("wrong_current", lambda m: m["currentTrees"][0].update(tree="0" * 40))
manifest_case("wrong_hash", lambda m: m["currentFileInventory"][0].update(sha256="0" * 64))
manifest_case("wrong_mode", lambda m: m["currentFileInventory"][0].update(mode="100755"))
manifest_case("missing_control", lambda m: m.update(controlFiles=[]))
manifest_case("duplicate_control", lambda m: m["controlFiles"].append(copy.deepcopy(m["controlFiles"][0])))
manifest_case("wrong_control", lambda m: m["controlFiles"][0].update(path="other-manifest.json"))
manifest_case("wrong_control_mode", lambda m: m["controlFiles"][0].update(mode="100755"))


class RevisionRuntimeRoutingTests(unittest.TestCase):
    def test_explicit_report_route_without_inherited_variable(self):
        with tempfile.TemporaryDirectory(prefix="routing-") as tmp, patch.dict(os.environ):
            os.environ.pop("CHNOBEL_REVISION_RUNTIME", None)
            report = Path(tmp) / "result.json"
            with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, report) as runtime:
                self.assertEqual(runtime, report.parent / (report.name + ".revision-runtime"))
                self.assertEqual(os.environ["CHNOBEL_REVISION_RUNTIME"], str(runtime))
                self.assertTrue(runtime.is_dir())
            self.assertNotIn("CHNOBEL_REVISION_RUNTIME", os.environ)

    def test_inherited_source_path_replaced_and_restored_on_error(self):
        with tempfile.TemporaryDirectory(prefix="routing-") as tmp, \
                patch.dict(os.environ, {"CHNOBEL_REVISION_RUNTIME": str(SOURCE_ROOT)}):
            report = Path(tmp) / "result.json"
            with self.assertRaisesRegex(RuntimeError, "synthetic"):
                with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, report) as runtime:
                    self.assertFalse(runtime.resolve().is_relative_to(SOURCE_ROOT))
                    self.assertEqual(os.environ["CHNOBEL_REVISION_RUNTIME"], str(runtime))
                    raise RuntimeError("synthetic")
            self.assertEqual(os.environ["CHNOBEL_REVISION_RUNTIME"], str(SOURCE_ROOT))

    def test_report_in_sources_rejected_before_directory_creation(self):
        report = SOURCE_ROOT / "forbidden-wiring-report/result.json"
        with self.assertRaises(ValueError):
            with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, report):
                self.fail("Quellpfad angenommen")
        self.assertFalse(report.parent.exists())

    def test_relative_report_rejected(self):
        with self.assertRaises(ValueError):
            with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, Path("relative.json")):
                self.fail("Relativer Pfad angenommen")

    def test_other_lanes_leave_environment_unchanged(self):
        with patch.dict(os.environ, {"CHNOBEL_REVISION_RUNTIME": "synthetic sentinel"}):
            with preflight.revision_runtime("swift-static", SOURCE_ROOT, Path("not-used")) as runtime:
                self.assertIsNone(runtime)
                self.assertEqual(os.environ["CHNOBEL_REVISION_RUNTIME"], "synthetic sentinel")

    def test_previous_runtime_not_reused(self):
        with tempfile.TemporaryDirectory(prefix="routing-") as tmp:
            report = Path(tmp) / "result.json"
            with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, report):
                pass
            with self.assertRaises(FileExistsError):
                with preflight.revision_runtime("phase0-ci", SOURCE_ROOT, report):
                    self.fail("Alter Runtimebereich wiederverwendet")

    def test_normal_child_delegates_to_same_real_suite_cli_unit_only(self):
        # Nur Routingdouble, kein verschachtelter Gesamtsuitenlauf.
        report = Path(tempfile.gettempdir()) / "synthetic-routing-only.json"
        with patch.object(preflight.subprocess, "run", return_value=SimpleNamespace(returncode=19)) as child:
            self.assertEqual(preflight.child_lane("phase0-ci", SOURCE_ROOT, report), 19)
        command = child.call_args.args[0]
        self.assertEqual(command, [sys.executable, "-B", str(Path(preflight.__file__).resolve()),
                                  "--suite", "phase0-ci", "--source-root", str(SOURCE_ROOT), "--output", str(report)])
        self.assertEqual(child.call_args.kwargs, dict(cwd=SOURCE_ROOT))
