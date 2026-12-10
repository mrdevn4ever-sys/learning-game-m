"""Explizite Harness-Testdoubles: kein Swift-, Simulator- oder Produktnachweis."""
from collections import Counter
import contextlib
import copy
import io
import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
import xml.etree.ElementTree as ET

from produkt.werkzeuge.ci import phase0_run as driver
from produkt.werkzeuge.ci import phase0_parity

SHA = "a" * 40
UDID = "12345678-1234-1234-1234-123456789abc"


def simulator(name="iPad Pro", kind="iPad-Pro", version="27-0", available=True):
    return {"devices": {"com.apple.CoreSimulator.SimRuntime.iOS-" + version: [{
        "name": name, "udid": UDID, "isAvailable": available,
        "deviceTypeIdentifier": "com.apple.CoreSimulator.SimDeviceType." + kind}]}}


class NativeDouble:
    """Erzeugt ausschliesslich deklarierte synthetische Reporter fuer den Harness."""

    def __init__(self, binding, fault=None):
        self.binding, self.fault, self.calls = binding, fault, []

    def __call__(self, args, **kwargs):
        self.calls.append(args)
        code, out, err = 0, b"synthetic harness stdout\n", b"synthetic harness stderr\n"
        if args == ["xcodebuild", "-version"]:
            out = b"Xcode 27.1\nBuild version synthetic\n"
            if self.fault == "xcode": out = b"Xcode 26.4\nBuild version synthetic\n"
        elif "--show-sdk-version" in args:
            out = b"27.1\n" if self.fault != "sdk" else b"26.4\n"
        elif args == ["xcrun", "swift", "--version"]:
            out = b"Apple Swift version 6.2 (synthetic harness)\n"
        elif args[:3] == ["xcrun", "swift", "test"]:
            if self.fault == "compile":
                code = 17
            elif self.fault == "timeout":
                raise subprocess.TimeoutExpired(args, 3600, output=b"partial stdout", stderr=b"partial stderr")
            elif self.fault == "missing-command":
                raise FileNotFoundError("synthetic missing compiler")
            elif self.fault != "missing-report":
                target = Path(args[args.index("--xunit-output") + 1])
                for framework, path in (("xctest", target), ("swift-testing", target.with_name("swift-swift-testing.xml"))):
                    rows = [r for r in self.binding["tests"]["packages"]["definitions"] if r["framework"] == framework]
                    if self.fault == "empty-report": rows = []
                    if framework == "swift-testing" and self.fault == "duplicate-report": rows[-1] = rows[0]
                    suite = ET.Element("testsuite", tests=str(len(rows)), errors="0", failures="0", skipped="0")
                    for row in rows:
                        ET.SubElement(suite, "testcase", name=row["id"] + "()")
                    if framework == "swift-testing":
                        if self.fault == "skipped-report": ET.SubElement(suite[0], "skipped")
                        if self.fault == "suite-error": suite.set("errors", "1")
                        if self.fault == "missing-counter": suite.attrib.pop("errors")
                    ET.ElementTree(suite).write(path, encoding="utf-8")
                if self.fault == "malformed-report": target.write_bytes(b"<broken")
        elif "simctl" in args:
            doc = simulator()
            if self.fault == "iphone": doc = simulator(name="iPad renamed", kind="iPhone-17")
            out = json.dumps(doc).encode()
        elif args[0] == "xcodebuild" and args[-1] == "test":
            if self.fault != "missing-xcresult":
                Path(args[args.index("-resultBundlePath") + 1]).mkdir()
            if self.fault == "ipad-compile": code = 65
        elif "xcresulttool" in args:
            groups = self.binding["tests"]
            total = sum(groups[lane]["expected"] for lane in ("swiftdata", "ui"))
            if "summary" in args:
                value = {"result": "Passed", "totalTestCount": total, "passedTests": total,
                         "failedTests": 0, "skippedTests": 0, "expectedFailures": 0, "testFailures": []}
                if self.fault == "ipad-skipped": value["skippedTests"] = 1
                if self.fault == "ipad-empty": value["totalTestCount"] = value["passedTests"] = 0
            else:
                bundles = []
                for lane in ("swiftdata", "ui"):
                    rows = groups[lane]["definitions"]
                    cases = [{"nodeType": "Test Case", "name": r["id"] + "()", "result": "Passed"} for r in rows]
                    if lane == "ui" and self.fault == "ipad-missing": cases.pop()
                    if lane == "ui" and self.fault == "ipad-duplicate": cases[-1] = cases[0]
                    bundles.append({"nodeType": "Test Bundle", "name": rows[0]["module"],
                                    "result": "Passed", "children": cases})
                value = {"testNodes": [{"nodeType": "Test Plan", "name": "synthetic harness", "result": "Passed", "children": bundles}]}
                if self.fault == "ipad-suite-error": bundles[0]["result"] = "Failed"
            out = json.dumps(value).encode()
            if self.fault == "extract-error": code = 9
            if self.fault == "duplicate-json": out = b'{"result":"Passed","result":"Passed"}'
        elif args[0] == "xcodebuild" and args[-1] == "build":
            if self.fault == "release": code = 65
        elif args[:3] == ["xcrun", "swift", "build"]:
            directory = Path(args[args.index("--scratch-path") + 1]) / "release"
            directory.mkdir(parents=True, exist_ok=True)
            if "--show-bin-path" in args:
                out = (str(directory) + "\n").encode()
                if self.fault == "foreign-bin-path": out = (str(directory.parent.parent) + "\n").encode()
            else:
                product = args[args.index("--product") + 1]
                (directory / product).write_bytes(b"SYNTHETIC HARNESS FILE - NOT MACH-O")
                (directory / product).chmod(0o755)
                if self.fault == "adapter-compile" and product == "phase0-standards": code = 1
        else:
            raise AssertionError("Nicht erwarteter Harness-Befehl: " + repr(args))
        return subprocess.CompletedProcess(args, code, out, err)


class Phase0DriverTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.binding = driver.snapshot.contract()

    def exercise(self, fault=None, source=SHA, platform_name="darwin", binding_error=False):
        binding = copy.deepcopy(self.binding)
        native = NativeDouble(binding, fault)
        bound = {"checkoutSha": SHA, "dirty": False, "expected": {k: v["expected"] for k, v in binding["tests"].items()},
                 "contractSha256": driver.sha256(driver.snapshot.CONTRACT.read_bytes()), "native": "NOT_RUN"}
        with tempfile.TemporaryDirectory(prefix="phase0-driver-harness-") as tmp:
            work = Path(tmp) / "chnobel-phase0-synthetic-1-harness"
            env = {"RUNNER_TEMP": tmp, "GITHUB_RUN_ID": "synthetic", "GITHUB_RUN_ATTEMPT": "1",
                   "GITHUB_JOB": "harness", "EXPECTED_SOURCE_SHA": source, "DEVELOPER_DIR": tmp}
            stdout, stderr = io.StringIO(), io.StringIO()
            def verify(*args, **kwargs):
                self.assertTrue(kwargs["require_clean"])
                self.assertEqual(args[0], binding)
                if not native.calls: self.assertFalse((work / "swift.xml").exists())
                if binding_error or (fault == "source-drift" and native.calls):
                    raise ValueError("synthetic dirty/foreign binding")
                return copy.deepcopy(bound)

            def parity(product, standards, output, supplied):
                self.assertEqual(supplied, binding)
                self.assertTrue(product.is_file() and standards.is_file())
                self.assertEqual(product.name, "phase0-export")
                self.assertEqual(standards.name, "phase0-standards")
                self.assertNotEqual(product, standards)
                self.assertFalse(output.exists())
                adapter = work / "StandardsAdapter"
                self.assertEqual((adapter / "Sources/Phase0Standards/Phase0Standards.swift").read_bytes(),
                                 Path(driver.__file__).with_name("Phase0Standards.swift").read_bytes())
                self.assertFalse((adapter / "Sources/Phase0Standards/main.swift").exists())
                manifest = (adapter / "Package.swift").read_text()
                self.assertIn('name: "ChnobelDevelopment", path:', manifest)
                self.assertIn('.product(name: "EvidenceKit", package: "ChnobelDevelopment")', manifest)
                output.mkdir()
                value = {"status": "FAIL" if fault == "parity" else "PASS_PARITY_POLICY_NOT_HISTORICAL_D08",
                         "historicalD08": "PRESERVED_NOT_ADOPTED", "harnessDouble": True}
                driver.write_json(output / "result.json", value)
                if fault == "parity": raise ValueError("synthetic parity failure")
                return value

            with patch.dict(os.environ, env), patch.object(driver.sys, "platform", platform_name), \
                    patch.object(driver.platform, "system", return_value="Darwin" if platform_name == "darwin" else "Windows"), \
                    patch.object(driver.snapshot, "verify", side_effect=verify) as verifier, \
                    patch.object(driver.subprocess, "run", side_effect=native), \
                    patch.object(phase0_parity, "run", side_effect=parity) as comparer, \
                    contextlib.redirect_stdout(stdout), contextlib.redirect_stderr(stderr):
                code = driver.main()
            report = json.loads((work / "diagnosis.json").read_bytes())
            self.assertIn("PHASE0_NATIVE_DIAGNOSIS ", stdout.getvalue())
            self.assertEqual(code, report["exitCode"])
            self.assertFalse(report["mergeAuthorized"] or report["releaseAuthorized"] or report["candidateApproved"])
            self.assertTrue(report["integrationBlocked"])
            self.assertFalse(report["historicalD08SemanticPass"])
            for record in report["commands"]:
                for channel in ("stdout", "stderr"):
                    self.assertEqual(record[channel]["sha256"], driver.sha256((work / record[channel]["file"]).read_bytes()))
            if code:
                self.assertIn("PHASE0_FAILURE ", stderr.getvalue())
                failed = report["failure"]["stage"]
                self.assertEqual(report["stages"][failed], "FAIL")
                for later in driver.STAGES[driver.STAGES.index(failed) + 1:]:
                    self.assertEqual(report["stages"][later], "NOT_RUN")
            return report, native.calls, verifier.call_count, comparer.call_count

    def test_full_harness_uses_frozen_populations_and_real_reporter_parsers(self):
        report, calls, verifications, comparisons = self.exercise()
        self.assertEqual(report["exitCode"], 0)
        self.assertEqual(set(report["stages"].values()), {"PASS"})
        self.assertEqual(report["nativeCounts"], {"packages": 435, "swiftdata": 32, "ui": 21})
        self.assertEqual(verifications, 2)
        self.assertEqual(comparisons, 1)
        self.assertEqual(report["observedReporters"]["swift.xml"]["observedCases"], 0)
        self.assertEqual(report["observedReporters"]["swift-swift-testing.xml"]["observedCases"], 435)
        self.assertTrue(all("CODE_SIGNING_ALLOWED=NO" in c for c in calls if c[0] == "xcodebuild" and c[-1] in {"test", "build"}))
        self.assertTrue(any("generic/platform=iOS Simulator" in c for c in calls))

    def test_sha_format_rejects_partial_nonhex_whitespace_and_missing(self):
        for value in (None, "", "a" * 39, "a" * 41, "z" * 40, "A" * 40, SHA + "\n", " " + SHA):
            with self.subTest(value=value), self.assertRaises(ValueError): driver.source_sha(value)
        self.assertEqual(driver.source_sha(SHA), SHA)

    def test_invalid_sha_reports_before_any_native_command(self):
        report, calls, verifies, _ = self.exercise(source="z" * 40)
        self.assertEqual(report["failure"]["stage"], "binding")
        self.assertEqual((calls, verifies), ([], 0))

    def test_foreign_full_sha_fails_binding(self):
        report, calls, _, _ = self.exercise(source="b" * 40)
        self.assertEqual(report["failure"]["stage"], "binding")
        self.assertEqual(calls, [])

    def test_dirty_or_changed_snapshot_never_starts_native_tools(self):
        report, calls, _, _ = self.exercise(binding_error=True)
        self.assertEqual(report["failure"]["stage"], "binding")
        self.assertEqual(calls, [])

    def test_non_darwin_is_not_native_execution(self):
        report, calls, _, _ = self.exercise(platform_name="win32")
        self.assertEqual(report["failure"]["stage"], "toolchain")
        self.assertEqual(calls, [])
        self.assertTrue(all(v is None for v in report["nativeCounts"].values()))

    def test_wrong_xcode_or_sdk_stops_before_tests(self):
        for fault in ("xcode", "sdk"):
            with self.subTest(fault=fault):
                report, calls, _, _ = self.exercise(fault)
                self.assertEqual(report["failure"]["stage"], "toolchain")
                self.assertFalse(any("test" in c for c in calls))

    def test_compiler_failure_preserves_both_streams_and_exit(self):
        report, calls, _, compares = self.exercise("compile")
        self.assertEqual(report["failure"]["stage"], "packages")
        record = report["commands"][-1]
        self.assertEqual(record["exitCode"], 17)
        self.assertGreater(record["stdout"]["bytes"], 0)
        self.assertGreater(record["stderr"]["bytes"], 0)
        self.assertEqual(compares, 0)
        self.assertFalse(any("simctl" in c for c in calls))

    def test_timeout_keeps_partial_stdout_stderr_without_success_code(self):
        report, _, _, _ = self.exercise("timeout")
        record = report["commands"][-1]
        self.assertEqual(record["status"], "TIMEOUT")
        self.assertIsNone(record["exitCode"])
        self.assertEqual(record["stdout"]["bytes"], len(b"partial stdout"))
        self.assertEqual(record["stderr"]["bytes"], len(b"partial stderr"))

    def test_missing_compiler_is_not_started(self):
        report, _, _, _ = self.exercise("missing-command")
        self.assertEqual(report["commands"][-1]["status"], "NOT_STARTED")
        self.assertIsNone(report["commands"][-1]["exitCode"])

    def test_bad_package_reporters_fail_closed(self):
        for fault in ("missing-report", "empty-report", "duplicate-report", "skipped-report", "suite-error",
                      "missing-counter", "malformed-report"):
            with self.subTest(fault=fault):
                report, _, _, _ = self.exercise(fault)
                self.assertEqual(report["failure"]["stage"], "packages")
                self.assertIsNone(report["nativeCounts"]["packages"])

    def test_ipad_reporter_failures_do_not_count_definitions(self):
        for fault in ("missing-xcresult", "ipad-skipped", "ipad-empty", "ipad-missing", "ipad-duplicate",
                      "ipad-suite-error", "extract-error", "duplicate-json"):
            with self.subTest(fault=fault):
                report, _, _, _ = self.exercise(fault)
                self.assertEqual(report["failure"]["stage"], "ipad")
                self.assertEqual(report["nativeCounts"], {"packages": 435, "swiftdata": None, "ui": None})

    def test_ipad_compile_error_keeps_extractions_but_no_release(self):
        report, calls, _, _ = self.exercise("ipad-compile")
        self.assertEqual(report["failure"]["stage"], "ipad")
        self.assertEqual(sum("xcresulttool" in c for c in calls), 2)
        self.assertFalse(any(c[-1] == "build" for c in calls))

    def test_iphone_cannot_substitute_for_ipad(self):
        report, calls, _, _ = self.exercise("iphone")
        self.assertEqual(report["failure"]["stage"], "ipad")
        self.assertFalse(any(c[0] == "xcodebuild" and c[-1] == "test" for c in calls))

    def test_release_build_failure_stops_parity_build(self):
        report, calls, _, compares = self.exercise("release")
        self.assertEqual(report["failure"]["stage"], "release")
        self.assertFalse(any("--product" in c for c in calls))
        self.assertEqual(compares, 0)

    def test_adapter_compile_and_foreign_bin_path_stop_parity(self):
        for fault in ("adapter-compile", "foreign-bin-path"):
            with self.subTest(fault=fault):
                report, _, _, compares = self.exercise(fault)
                self.assertEqual(report["failure"]["stage"], "parity_build")
                self.assertEqual(compares, 0)

    def test_parity_failure_keeps_its_raw_result_and_historical_boundary(self):
        report, _, _, _ = self.exercise("parity")
        self.assertEqual(report["failure"]["stage"], "parity")
        self.assertEqual(report["parityResult"]["file"], "parity/result.json")
        self.assertEqual(report["historicalD08"], "PRESERVED_NOT_ADOPTED")

    def test_selector_uses_compatible_ipad_runtime_not_only_name(self):
        self.assertEqual(driver.checked_ipad(simulator(), "27.1"), UDID)
        for doc in (simulator(version="27-2"), simulator(available=False), simulator(name="iPhone", kind="iPhone-17"),
                    simulator(name="iPad renamed", kind="iPhone-17")):
            with self.subTest(doc=doc), self.assertRaises(ValueError): driver.checked_ipad(doc, "27.1")
        duplicate = simulator()
        duplicate["devices"]["com.apple.CoreSimulator.SimRuntime.iOS-27-0"] *= 2
        with self.assertRaises(ValueError): driver.checked_ipad(duplicate, "27.1")

    def test_reporter_json_duplicates_and_non_json_numbers_rejected(self):
        for raw in (b'{"x":1,"x":1}', b'{"x":NaN}', b'{"x":Infinity}', b'{'):
            with self.subTest(raw=raw), self.assertRaises(ValueError): driver.strict_json(raw)

    def test_work_directory_never_reuses_evidence_or_writes_inside_checkout(self):
        with tempfile.TemporaryDirectory(prefix="phase0-runtime-harness-") as tmp:
            env = {"RUNNER_TEMP": tmp}
            created = driver.prepare_work(env)
            self.assertTrue(created.is_dir())
            with self.assertRaises(FileExistsError): driver.prepare_work(env)
        for env in ({"RUNNER_TEMP": str(driver.ROOT)}, {"RUNNER_TEMP": "."}):
            with self.subTest(env=env), self.assertRaises(ValueError): driver.prepare_work(env)

    def test_source_drift_prevents_success_after_native_harness_stages(self):
        report, _, _, _ = self.exercise("source-drift")
        self.assertEqual(report["failure"]["stage"], "source_recheck")
        self.assertEqual(report["exitCode"], 1)

    def test_missing_runtime_still_prints_failure_report(self):
        out, err = io.StringIO(), io.StringIO()
        with patch.dict(os.environ, {}, clear=True), contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            self.assertEqual(driver.main(), 1)
        self.assertIn("PHASE0_NATIVE_DIAGNOSIS ", out.getvalue())
        self.assertIn("PHASE0_FAILURE ", err.getvalue())

    def test_missing_xcode_directory_fails_before_tool_execution(self):
        commands = unittest.mock.Mock()
        with patch.object(driver.sys, "platform", "darwin"), patch.object(driver.platform, "system", return_value="Darwin"), \
                patch.dict(os.environ, {"DEVELOPER_DIR": "relative/not-xcode"}), self.assertRaises(ValueError):
            driver.check_toolchain(commands)
        commands.run.assert_not_called()

    def test_runtime_environment_restored(self):
        original = {k: os.environ.get(k) for k in ("TMP", "TEMP", "TMPDIR", "XDG_CACHE_HOME")}
        with tempfile.TemporaryDirectory(prefix="phase0-env-harness-") as tmp:
            with driver.runtime_environment(Path(tmp)):
                self.assertEqual(Path(os.environ["TMPDIR"]), Path(tmp) / "tmp")
        self.assertEqual({k: os.environ.get(k) for k in original}, original)

    def test_parity_plan_populations_are_reference_only_not_native_counts(self):
        rows = phase0_parity.plan()
        phase0_parity.check_plan(rows, self.binding)
        self.assertEqual(Counter(r["population"] for r in rows), {"cases": 110, "vectors": 239, "deferred": 16})
        self.assertEqual(sum(r.get("coreId") is not None for r in rows), 9)
        d08 = next(r for r in rows if r["id"] == "P0-D08")
        result = phase0_parity.validate_pair(d08, d08["reference"], d08["snapshot"])
        self.assertEqual(result["oracleComparison"], "PRESERVED_NOT_ADOPTED")
        self.assertFalse(result["historicalOraclePass"])


if __name__ == "__main__":
    unittest.main()
