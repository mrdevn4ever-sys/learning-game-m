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
             core.CI + "tests/test_phase0_revision_wiring.py", core.CI + "phase0_run.py")


def bind_source(fixture):
    """Nur ein bereits gebundener Kandidat darf die aktuellen Gegenproben liefern."""
    source = fixture.source_root
    core._need(source == SOURCE_ROOT, "Abweichende Wiring-Quellwurzel")
    for path, loaded in zip(OWN_PATHS, (snapshot.__file__, preflight.__file__, __file__, driver.__file__)):
        core._need(Path(loaded).resolve() == source / path
                   and core._read(source / path) == core._blob(str(source), fixture.expected[path]),
                   "Geladene Wiring-Quelle ist nicht gebunden: " + path)
    head = fixture_tools.git(source, "rev-parse", "HEAD").decode().strip()
    # Die echte Abnahmequelle darf hier nur mit dem externen CI-Transport
    # geprueft werden. Keine synthetische Quittung fuer den echten Checkout.
    actual = snapshot.verify(root=source, require_clean=True)
    revision = actual["revision"]
    inventory = core._inventory(str(source), head)
    core._need(head == actual["checkoutSha"] == revision["candidateCommit"]
               and inventory == {**fixture.expected, core.MANIFEST: inventory[core.MANIFEST]}
               and core._inventory(str(source), revision["payloadCommit"]) == fixture.expected,
               "Quelle stimmt nicht mit dem vollstaendigen aktuellen S/C ueberein")
    return head


def build_fixture(add_cleanup):
    with contextlib.closing(fixture_tools.CurrentRevisionFixture.load()) as fixture:
        head = bind_source(fixture)
        fixture.build()
    # build() schliesst seine Handles. Die Gegenproben arbeiten ausschliesslich
    # mit erneut gebundenen Verzeichnissen derselben Identitaet bis tearDown.
    original = fixture.directories
    original.check()
    dirs = fixture_tools._BuildDirectories(fixture.runtime, fixture.source_root)
    add_cleanup(dirs.close)
    for path, (before, _) in original.dirs.items():
        if path not in dirs.dirs:
            dirs.pin(path, before)
    original.check()
    dirs.check()
    fixture.directories = dirs
    frozen = dict(scope="SYNTHETIC_ONLY_NOT_PRODUCT_CANDIDATE", sourceHead=head,
                  payload=fixture.payload, candidate=fixture.candidate,
                  manifestSha256=core._hash(fixture.original_manifest_bytes),
                  inventory=core._inventory(str(fixture.root), fixture.candidate),
                  additions=fixture.additions, authoritySha256=fixture.authority_pin,
                  identitiesByFile={r["path"]: r["ids"] for r in fixture.authority["population"]["files"]},
                  registry=core._json(fixture.replacement_bytes[core.REGISTRY]), native="NOT_RUN",
                  candidateApproved=False, mergeAuthorized=False, releaseAuthorized=False)
    dirs.write(fixture.evidence / "freeze.json", fixture_tools.json_bytes(frozen))
    probes = fixture.evidence / "probes.jsonl"
    dirs.write(probes, b"")
    fixture.probes_identity = core._stat(probes)
    return fixture


def synthetic_inputs(fixture, receipt):
    """Nur fuer den isolierten Klon. Niemals an den echten Driver weiterreichen."""
    return dict(replacement_authority=fixture.authority_raw,
                replacement_authority_sha256=fixture.authority_pin,
                preservation=fixture.preservation_raw,
                candidate_receipt=receipt["raw"], candidate_receipt_sha256=receipt["sha256"])


class RevisionWiringTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.fixture = build_fixture(cls.addClassCleanup)
        cls.root = cls.fixture.root

    def setUp(self):
        self.fixture.directories.run_git(self.root, "reset", "--hard", self.fixture.candidate)
        self.fixture.directories.run_git(self.root, "clean", "-fdx")

    def tearDown(self):
        self.fixture.directories.run_git(self.root, "reset", "--hard", self.fixture.candidate)
        self.fixture.directories.run_git(self.root, "clean", "-fdx")

    def record(self, **data):
        dirs = self.fixture.directories
        dirs.check()
        path = self.fixture.evidence / "probes.jsonl"
        identity = self.fixture.probes_identity
        core._need(os.path.samestat(core._stat(path), identity), "Fremdes Probenziel")
        flags = os.O_APPEND | os.O_WRONLY | getattr(os, "O_NOFOLLOW", 0) | getattr(os, "O_BINARY", 0)
        with os.fdopen(os.open(core._fs(path), flags), "a", encoding="utf-8", newline="\n") as stream:
            opened = os.fstat(stream.fileno())
            core._need(os.path.samestat(opened, identity) and opened.st_nlink == 1, "Umgeleitete Probendatei")
            dirs.check()
            stream.write(json.dumps(dict(id=self.id(), **data), sort_keys=True) + "\n")
        dirs.check()

    def rejected(self, *, payload=None, reason=None):
        # Jede Mutation vor Pruefung extern binden; Rohmanifest nicht ueberschreiben.
        manifest = self.root / core.MANIFEST
        raw = manifest.read_bytes() if manifest.exists() else None
        if raw is not None:
            self.fixture.directories.write(self.fixture.evidence / (self._testMethodName + ".manifest"), raw)
        self.record(event="negative-freeze", head=fixture_tools.git(self.root, "rev-parse", "HEAD").decode().strip(),
                    manifestSha256=core._hash(raw) if raw is not None else None,
                    status=fixture_tools.git(self.root, "status", "--porcelain", "--untracked-files=all").decode())
        receipt = self.fixture.synthetic_receipt(
            candidate=fixture_tools.git(self.root, "rev-parse", "HEAD").decode().strip(),
            payload=self.fixture.payload if payload is None else payload,
            manifest_raw=self.fixture.original_manifest_bytes if raw is None else raw,
            purpose="wiring-negative:" + self.id())
        inputs = synthetic_inputs(self.fixture, receipt)
        with self.assertRaises(ValueError) as caught:
            snapshot.verify(root=self.root, revision_inputs=inputs)
        if reason is not None:
            self.assertEqual(str(caught.exception), reason)
        self.record(event="negative", error=str(caught.exception))

    def manifest_mutation(self, change, *, reason=None):
        manifest = copy.deepcopy(self.fixture.manifest)
        change(manifest)
        self.assertNotEqual(manifest, self.fixture.manifest)
        dirs = self.fixture.directories
        dirs.write(self.root / core.MANIFEST, fixture_tools.json_bytes(manifest), replace=True)
        dirs.run_git(self.root, "add", core.MANIFEST)
        dirs.run_git(self.root, "commit", "--amend", "--no-edit")
        self.rejected(reason=reason)

    def test_positive_current_s_to_c_retains_every_boundary(self):
        inputs = synthetic_inputs(self.fixture, self.fixture.receipt)
        result = snapshot.verify(root=self.root, require_clean=True, revision_inputs=inputs)
        report = core.verify_revision(self.fixture.original, self.root, require_clean=True, **inputs)
        self.assertEqual(result["revision"]["payloadTrackedFiles"], 706)
        self.assertEqual(result["revision"]["currentTrackedFiles"], 707)
        self.assertEqual(result["revision"]["controlFiles"], 1)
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
            snapshot.verify(root=self.root, revision_inputs=synthetic_inputs(self.fixture, self.fixture.receipt))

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


    def population_mutation(self, change):
        # Die Untergrenze umfasst auch alle 31 bisherigen Wiring-IDs.
        target = "test_phase0_revision_wiring.RevisionWiringTests.test_missing_manifest_has_no_fallback"

        def mutate(manifest):
            rows = {row["path"]: row["ids"] for row in manifest["testAdditions"]["phase0-ci"]["files"]}
            wiring, other = rows[core.WIRING_TEST], rows[core.CORE_TEST]
            self.assertEqual(wiring.count(target), 1)
            self.assertNotIn(target, core.PROPOSED_ADDITION_IDS)
            self.assertNotIn(target, other)
            change(wiring, other, target)
            wiring.sort()
            other.sort()

        self.manifest_mutation(mutate, reason="Manifestpopulation abweichend von externer Untergrenze")

    def test_preservation02b_current_id_deleted(self):
        self.population_mutation(lambda ids, other, target: ids.remove(target))

    def test_preservation02b_current_id_duplicate(self):
        self.population_mutation(lambda ids, other, target: ids.append(target))

    def test_preservation02b_current_id_replaced_same_count(self):
        def replace(ids, other, target):
            foreign = target + "_synthetic"
            self.assertNotIn(foreign, ids + other)
            before = len(ids)
            ids[ids.index(target)] = foreign
            self.assertEqual(len(set(ids)), before)
        self.population_mutation(replace)

    def test_preservation02b_current_id_wrong_source_file(self):
        def move(ids, other, target):
            before = sorted(ids + other)
            other.append(ids.pop(ids.index(target)))
            self.assertEqual(sorted(ids + other), before)
        self.population_mutation(move)

    def test_preservation02b_foreign_replacement_blob(self):
        def substitute(manifest):
            rows = {r["path"]: r for r in manifest["deltaFiles"]}
            target = rows[core.WIRING_TEST]["new"]
            foreign = rows[core.CORE_TEST]["new"]["blob"]
            self.assertNotEqual(target["blob"], foreign)
            target["blob"] = foreign
        self.manifest_mutation(substitute, reason="BASE-Delta ohne angenommene Ersatzquelle")

    def test_preservation02b_missing_compatibility_receipt(self):
        inputs = synthetic_inputs(self.fixture, self.fixture.receipt)
        del inputs["candidate_receipt"]
        del inputs["candidate_receipt_sha256"]
        self.record(event="negative-freeze", candidate=self.fixture.candidate,
                    supplied=sorted(inputs), authoritySha256=self.fixture.authority_pin)
        with self.assertRaisesRegex(ValueError, "^Unvollstaendige externe Ersatzautorisierung$"):
            core.verify_revision(self.fixture.original, self.root, require_clean=True, **inputs)
        with self.assertRaises(ValueError):
            snapshot.verify(root=self.root, require_clean=True, revision_inputs=inputs)

    def payload_mutation(self, path, raw, reason):
        # Die Vorabquelle bleibt unveraendert. Nur die negativen Zielbytes
        # aendern sich. Die Quittung bindet genau das mutierte neue S/C-Paar.
        old = self.fixture.replacement_bytes[path]
        self.assertNotEqual(old, raw)
        self.record(event="negative-payload-plan", path=path, before=core._hash(old),
                    after=core._hash(raw), authoritySha256=self.fixture.authority_pin)
        dirs = self.fixture.directories
        dirs.run_git(self.root, "reset", "--hard", self.fixture.payload)
        self.assertEqual(core._read(self.root / path), old)
        dirs.write(self.root / path, raw, replace=True)
        payload = self.fixture._commit(dirs, "Synthetische Wiring-Gegenprobe [skip ci]")
        inventory = core._inventory(str(self.root), payload)
        self.assertEqual(set(inventory), set(self.fixture.expected))
        self.assertEqual([p for p in inventory if inventory[p] != self.fixture.expected[p]], [path])
        self.assertEqual(inventory[path]["sha256"], core._hash(raw))
        manifest = self.fixture.make_manifest(payload)
        dirs.write(self.root / core.MANIFEST, fixture_tools.json_bytes(manifest))
        self.fixture._commit(dirs, "Kontrolldatei der Gegenprobe [skip ci]")
        self.rejected(payload=payload, reason=reason)

    def test_preservation02b_old_helper_rebinding(self):
        path = core.CI + "recovery_volume.ps1"
        old = fixture_tools.git(self.root, "show", core.COMPATIBILITY_C + ":" + path)
        self.payload_mutation(path, old, "C0-Payload->S nicht exakt autorisiert")

    def test_preservation02b_unauthorized_registry_replacement(self):
        raw = self.fixture.replacement_bytes[core.REGISTRY]
        changed = raw + b"\n"
        # Gleiches JSON ohne autorisierte Rohbindung ist unzulaessig.
        self.assertTrue(core._same(core._json(raw), core._json(changed)))
        self.payload_mutation(core.REGISTRY, changed, "Ersatzblob/Modus abweichend")

    def test_preservation02b_unbound_added_span(self):
        path = core.WIRING_TEST
        old = fixture_tools.git(self.root, "show", core.COMPATIBILITY_C + ":" + path)
        raw = self.fixture.replacement_bytes[path]
        edits = self.fixture.replacements[path]["edits"]
        core._edits(old, raw, edits)
        changed = raw + b"\n# Nicht gebundene synthetische Zusatzspanne.\n"
        with self.assertRaisesRegex(ValueError, "^Ungebundene Aenderung nach Ersatzspanne$"):
            core._edits(old, changed, edits)
        self.payload_mutation(path, changed, "Ersatzblob/Modus abweichend")

    def test_preservation02b_wrong_context_pin(self):
        path = core.ROUTING_TEST
        raw = self.fixture.replacement_bytes[path]
        pin = core.GUARD_PINS[core.CONTEXT_TEST][1].encode("ascii")
        self.assertEqual(raw.count(pin), 1)
        changed = raw.replace(pin, b"0" * 64)
        self.payload_mutation(path, changed, "Ersatzblob/Modus abweichend")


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
