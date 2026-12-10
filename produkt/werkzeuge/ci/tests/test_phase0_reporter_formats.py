"""Emittergetreue Synthetik, keine native Ausfuehrung oder Freigabe.

Formen aus Swift-6.3-Releasequellen: SwiftPM XUnitGenerator.generate und
Swift Testing Event.JUnitXMLRecorder._record/_xml. Keine echten Rohreporter
werden umgeschrieben; die Eingaben entstehen unabhaengig vom Parser.
"""
import copy
from pathlib import Path
import os
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

from produkt.werkzeuge.ci import phase0_evidence as evidence
from produkt.werkzeuge.ci import phase0_run as driver
from produkt.werkzeuge.ci.tests import test_phase0_driver as harness


def emitter_xml(rows, framework):
    root = ET.Element("testsuites")
    attrs = dict(name="TestResults", errors="0", tests=str(len(rows)), failures="0", time="0.125")
    if framework == "swift-testing":
        attrs["skipped"] = "0"
    suite = ET.SubElement(root, "testsuite", attrs)
    for row in rows:
        ET.SubElement(suite, "testcase", classname=row["id"].rsplit(".", 1)[0],
                      name=row["name"] + "()", time="1e-05")
    return root


def mixed_group():
    rows = []
    for framework, module in (("xctest", "LegacyTests"), ("swift-testing", "ModernTests")):
        for suite in ("First", "Second"):
            rows.append(dict(framework=framework, module=module, suite=suite, name="same",
                             testId=suite + ".same", id=module + "." + suite + ".same"))
    return dict(expected=len(rows), definitions=rows)


class EmitterDouble(harness.NativeDouble):
    """Nur synthetischer Prozessvertrag; fehlendes --parallel erzeugt kein XCTest-XML."""

    def __call__(self, args, **kwargs):
        result = super().__call__(args, **kwargs)
        if args[:3] == ["xcrun", "swift", "test"] and result.returncode == 0:
            target = Path(args[args.index("--xunit-output") + 1])
            for framework, path in (("xctest", target),
                                    ("swift-testing", target.with_name("swift-swift-testing.xml"))):
                rows = [r for r in self.binding["tests"]["packages"]["definitions"]
                        if r["framework"] == framework]
                ET.ElementTree(emitter_xml(rows, framework)).write(path, encoding="utf-8", xml_declaration=True)
                if (framework == "xctest" and ("--parallel" not in args or self.fault == "omit-xctest")
                        or framework == "swift-testing" and self.fault == "omit-swift-testing"):
                    path.unlink()
        return result


class ReporterFormatTests(unittest.TestCase):
    def setUp(self):
        self.group = mixed_group()
        self.documents = {framework: emitter_xml(
            [r for r in self.group["definitions"] if r["framework"] == framework], framework)
            for framework in ("xctest", "swift-testing")}

    def validate(self):
        with tempfile.TemporaryDirectory(prefix="phase0-emitter-synthetic-") as tmp:
            paths = [Path(tmp) / name for name in ("swift.xml", "swift-swift-testing.xml")]
            for path, document in zip(paths, self.documents.values()):
                ET.ElementTree(document).write(path, encoding="utf-8", xml_declaration=True)
            before = [p.read_bytes() for p in paths]
            result = evidence.validate_swiftpm(*paths, self.group)
            self.assertEqual([p.read_bytes() for p in paths], before)
            return result

    def reject_each(self, mutation):
        for framework in self.documents:
            with self.subTest(framework=framework):
                original = copy.deepcopy(self.documents[framework])
                mutation(self.documents[framework])
                try:
                    with self.assertRaises(ValueError):
                        self.validate()
                finally:
                    self.documents[framework] = original

    def test_emitter_shapes_preserve_both_framework_populations_and_raw_bytes(self):
        result = self.validate()
        self.assertEqual(result["frameworks"], {"xctest": 2, "swift-testing": 2})
        self.assertEqual(result["executedTestIds"], sorted(r["id"] for r in self.group["definitions"]))

    def test_frozen_435_swift_testing_cases_with_empty_xctest(self):
        self.group = driver.snapshot.contract()["tests"]["packages"]
        self.documents = {f: emitter_xml([r for r in self.group["definitions"] if r["framework"] == f], f)
                          for f in self.documents}
        result = self.validate()
        self.assertEqual(result["executed"], 435)
        self.assertEqual(result["frameworks"], {"xctest": 0, "swift-testing": 435})
        self.assertEqual(result["executedTestIds"], sorted(r["id"] for r in self.group["definitions"]))

    def test_empty_swift_testing_only_when_prebound_population_is_empty(self):
        self.group["definitions"] = [r for r in self.group["definitions"] if r["framework"] == "xctest"]
        self.group["expected"] = 2
        self.documents["swift-testing"] = emitter_xml([], "swift-testing")
        self.assertEqual(self.validate()["frameworks"], {"xctest": 2, "swift-testing": 0})

    def test_empty_combined_population_never_passes(self):
        self.group = dict(expected=0, definitions=[])
        self.documents = {f: emitter_xml([], f) for f in self.documents}
        with self.assertRaises(ValueError): self.validate()

    def test_missing_reporters_fail_even_for_empty_framework(self):
        group = driver.snapshot.contract()["tests"]["packages"]
        with tempfile.TemporaryDirectory(prefix="phase0-missing-emitter-") as tmp:
            for absent in ("xctest", "swift-testing"):
                with self.subTest(absent=absent):
                    paths = [Path(tmp) / (absent + str(i) + ".xml") for i in range(2)]
                    for f, path in zip(self.documents, paths):
                        if f != absent:
                            rows = [r for r in group["definitions"] if r["framework"] == f]
                            ET.ElementTree(emitter_xml(rows, f)).write(path, encoding="utf-8")
                    with self.assertRaises(OSError): evidence.validate_swiftpm(*paths, group)

    def test_all_emitted_suite_fields_are_mandatory(self):
        for framework, document in self.documents.items():
            for key in tuple(document[0].attrib):
                with self.subTest(framework=framework, key=key):
                    value = document[0].attrib.pop(key)
                    try:
                        with self.assertRaises(ValueError): self.validate()
                    finally:
                        document[0].set(key, value)

    def test_partial_aggregate_counters_are_not_a_bare_root(self):
        for key in ("tests", "errors", "failures", "skipped"):
            with self.subTest(key=key): self.reject_each(lambda root: root.set(key, "0"))

    def test_unknown_aggregate_metadata_fails(self):
        self.reject_each(lambda root: root.set("name", "unrecognised"))

    def test_unknown_or_multiple_suite_shapes_fail(self):
        for mutation in (lambda root: root.clear(),
                         lambda root: root.append(copy.deepcopy(root[0])),
                         lambda root: root[0].set("name", "UnknownEmitter"),
                         lambda root: root[0].set("disabled", "0"),
                         lambda root: ET.SubElement(root[0], "testsuite", root[0].attrib),
                         lambda root: ET.SubElement(root, "system-out"),
                         lambda root: ET.SubElement(root[0], "system-out"),
                         lambda root: root.append(copy.deepcopy(root[0][0]))):
            self.reject_each(mutation)

    def test_swapped_framework_formats_fail(self):
        self.documents["xctest"], self.documents["swift-testing"] = (
            self.documents["swift-testing"], self.documents["xctest"])
        with self.assertRaises(ValueError): self.validate()

    def test_xctest_skip_counter_is_not_silently_normalised(self):
        self.documents["xctest"][0].set("skipped", "0")
        with self.assertRaises(ValueError): self.validate()

    def test_nonzero_suite_errors_failures_and_skips_fail(self):
        for key in ("errors", "failures", "skipped", "disabled"):
            with self.subTest(key=key): self.reject_each(lambda root: root[0].set(key, "1"))

    def test_invalid_or_inconsistent_test_counters_fail(self):
        for value in ("", "-1", "2.0", "02", "+2", "3", "0", "NaN"):
            with self.subTest(value=value): self.reject_each(lambda root: root[0].set("tests", value))

    def test_invalid_error_counter_spellings_fail(self):
        for value in ("", "-0", "0.0", "00", "false"):
            for key in ("errors", "failures"):
                with self.subTest(value=value, key=key):
                    self.reject_each(lambda root: root[0].set(key, value))

    def test_failure_or_skip_elements_fail_at_every_depth(self):
        for tag in ("error", "failure", "skipped"):
            for depth in (0, 1, 2):
                with self.subTest(tag=tag, depth=depth):
                    def mutate(root):
                        node = root if depth == 0 else root[0] if depth == 1 else root[0][0]
                        ET.SubElement(node, tag)
                    self.reject_each(mutate)

    def test_every_emitted_case_attribute_is_required(self):
        for key in ("classname", "name", "time"):
            with self.subTest(key=key): self.reject_each(lambda root: root[0][0].attrib.pop(key))

    def test_unknown_case_attributes_and_nested_content_fail(self):
        for mutation in (lambda root: root[0][0].set("status", "passed"),
                         lambda root: root[0][0].set("errors", "1"),
                         lambda root: ET.SubElement(root[0][0], "unknown"),
                         lambda root: ET.SubElement(root[0][0], "testcase", root[0][0].attrib)):
            self.reject_each(mutation)

    def test_missing_completion_or_invalid_durations_fail(self):
        for value in ("", "NaN", "inf", "Infinity", "-1", "1e999", " 1", "garbage"):
            for depth in (1, 2):
                with self.subTest(value=value, depth=depth):
                    self.reject_each(lambda root: (root[0] if depth == 1 else root[0][0]).set("time", value))

    def test_zero_and_exponent_durations_are_valid(self):
        for document in self.documents.values():
            document[0].set("time", "0.0")
            document[0][0].set("time", "1.25e-07")
        self.assertEqual(self.validate()["executed"], 4)

    def test_population_drift_fails_even_with_consistent_counters(self):
        for mutation in (lambda suite: suite.remove(suite[0]),
                         lambda suite: suite.append(copy.deepcopy(suite[0])),
                         lambda suite: suite.__setitem__(0, copy.deepcopy(suite[1])),
                         lambda suite: suite.clear()):
            def mutate(root):
                mutation(root[0])
                root[0].set("tests", str(len(root[0])))
            self.reject_each(mutate)

    def test_foreign_unqualified_and_contradictory_identities_fail(self):
        for mutation in (lambda case: case.set("classname", "Foreign.First"),
                         lambda case: case.set("name", "foreign()"),
                         lambda case: case.set("classname", "First"),
                         lambda case: case.set("name", "Foreign.First.same()"),
                         lambda case: case.set("classname", "")):
            self.reject_each(lambda root: mutation(root[0][0]))


class ReporterDriverRepairTests(unittest.TestCase):
    def exercise(self, fault=None):
        instance = harness.Phase0DriverTests()
        instance.binding = driver.snapshot.contract()
        return instance.exercise(fault)

    def test_swiftpm_requests_parallel_reporter_with_bounded_workers(self):
        _, calls, _, _ = self.exercise()
        command = next(c for c in calls if c[:3] == ["xcrun", "swift", "test"])
        self.assertIn("--parallel", command)
        self.assertEqual(command[command.index("--num-workers") + 1], "1")
        self.assertIn("--xunit-output", command)

    def test_full_driver_accepts_emitter_shapes_without_changing_populations(self):
        with patch.object(harness, "NativeDouble", EmitterDouble):
            report, _, verifications, comparisons = self.exercise()
        self.assertEqual(report["exitCode"], 0)
        self.assertEqual(report["nativeCounts"], {"packages": 435, "swiftdata": 32, "ui": 21})
        self.assertEqual((verifications, comparisons), (2, 1))
        self.assertEqual(set(report["stages"].values()), {"PASS"})

    def test_driver_rejects_each_missing_native_reporter(self):
        for fault in ("omit-xctest", "omit-swift-testing"):
            with self.subTest(fault=fault), patch.object(harness, "NativeDouble", EmitterDouble):
                report, _, _, comparisons = self.exercise(fault)
                self.assertEqual(report["failure"]["stage"], "packages")
                self.assertEqual(report["failure"]["type"], "FileNotFoundError")
                self.assertEqual(report["nativeCounts"], {"packages": None, "swiftdata": None, "ui": None})
                self.assertEqual(comparisons, 0)

    def test_synthetic_binaries_receive_executable_mode(self):
        original = Path.chmod
        touched = []
        def chmod(path, mode, *args, **kwargs):
            original(path, mode, *args, **kwargs)
            touched.append((path.name, mode))
            if os.name == "posix":
                self.assertEqual(path.stat().st_mode & 0o111, 0o111)
                self.assertTrue(os.access(path, os.X_OK))
        with patch.object(Path, "chmod", autospec=True, side_effect=chmod):
            report, _, _, comparisons = self.exercise()
        self.assertEqual(touched, [("phase0-export", 0o755), ("phase0-standards", 0o755)])
        self.assertEqual(report["exitCode"], 0)
        self.assertEqual(comparisons, 1)

    def test_executable_guard_remains_fail_closed(self):
        with patch.object(driver.os, "access", return_value=False) as access:
            report, _, _, comparisons = self.exercise()
        self.assertEqual(report["failure"]["stage"], "parity_build")
        self.assertEqual(comparisons, 0)
        self.assertEqual(access.call_args.args[1], os.X_OK)

    def test_reporter_implementation_remains_hash_bound(self):
        self.assertEqual(driver.tool_hashes()["phase0_evidence.py"],
                         driver.sha256(Path(evidence.__file__).read_bytes()))


if __name__ == "__main__":
    unittest.main()
