"""Treiber-Selbsttests. Mocks und Python-Referenz sind NIE Swift-/Produktparitaet.

Die volle Mockrunde prueft ausschliesslich Aufruf-, Vergleichs- und Fehlerwege.
Ihre Artefakte tragen HARNESS_SELF_TEST_NO_SWIFT; macOS bleibt NOT_RUN.
"""
from copy import deepcopy
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

from produkt.werkzeuge.ci import phase0_parity as p


def fixture_binding():
    manifest = p.load("manifest.json")
    vectors = p.load("technical-vectors.json")
    return {"coverage": {
        "caseIds": manifest["caseIds"],
        "vectorIds": [v["id"] for g in ("jcs", "pointers", "binding") for v in vectors[g]],
        "coreCases": manifest["coreCases"],
        "deferredTests": {identity: "EvidenceKitTests.Phase0DeferredTests." + identity.replace("-", "_")
                          for identity in manifest["deferredCaseMap"]},
        "deferredCaseMap": manifest["deferredCaseMap"], "policyPrecedence": manifest["policyPrecedence"],
    }}


def mock_export(row):
    """Nur Transportattrappe mit echten Python-Ergebnissen, KEIN Swift."""
    actual = deepcopy(row["reference"])
    code = 0
    if row["mode"] == "jcs":
        if "error" in actual:
            code = 2
            actual = {"namespace": "chnobel.phase0.minimal", "schemaVersion": "p0-1.2.0",
                      "error": {"code": actual["error"], "stage": actual["stage"],
                                "pointer": actual["pointer"], "document": "data"}}
        else:
            actual["sha256"] = hashlib.sha256(bytes.fromhex(actual["canonicalHex"])).hexdigest()
    elif row["mode"] not in {"pointer", "binary64", "evidence"} and "error" in actual:
        code = 2
    elif row["mode"] == "restore":
        actual = {"report": actual, "snapshot": row["snapshot"]}
    raw = json.dumps(actual, ensure_ascii=True, allow_nan=False).encode()
    return subprocess.CompletedProcess(["HARNESS_SELF_TEST_NO_SWIFT"], code,
                                       raw if code == 0 else b"", raw if code == 2 else b"")


class ParityHarnessTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.rows = p.plan()  # real reference execution; no native process
        cls.binding = fixture_binding()

    def row(self, mode):
        return deepcopy(next(r for r in self.rows if r["mode"] == mode))

    def test_full_population_and_nine_core_mappings(self):
        p.check_plan(self.rows, self.binding)
        self.assertEqual(len(self.rows), 365)
        self.assertEqual(sum(r.get("coreId") is not None for r in self.rows), 9)
        self.assertEqual(sum(r["population"] == "deferred" for r in self.rows), 16)

    def test_missing_row_rejected(self):
        with self.assertRaises(ValueError):
            p.check_plan(self.rows[:-1], self.binding)

    def test_duplicate_row_rejected_even_at_correct_count(self):
        rows = deepcopy(self.rows)
        rows[-1] = deepcopy(rows[-2])
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_extra_row_rejected(self):
        with self.assertRaises(ValueError):
            p.check_plan(self.rows + [deepcopy(self.rows[0])], self.binding)

    def test_unknown_population_rejected(self):
        rows = deepcopy(self.rows)
        rows[0]["population"] = "other"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_contract_missing_duplicate_empty_ids_rejected(self):
        for name in ("caseIds", "vectorIds", "deferredTests"):
            for replacement in ([], None, ["duplicate"] * len(self.binding["coverage"][name])):
                with self.subTest(name=name, replacementType=type(replacement).__name__):
                    binding = deepcopy(self.binding)
                    binding["coverage"][name] = replacement
                    with self.assertRaises(ValueError):
                        p.check_plan(self.rows, binding)

    def test_duplicate_deferred_test_definitions_rejected(self):
        binding = deepcopy(self.binding)
        mapping = binding["coverage"]["deferredTests"]
        first, second = list(mapping)[:2]
        mapping[first] = mapping[second]
        with self.assertRaises(ValueError):
            p.check_plan(self.rows, binding)

    def test_unsafe_identity_rejected(self):
        rows, binding = deepcopy(self.rows), deepcopy(self.binding)
        rows[0]["id"] = binding["coverage"]["caseIds"][0] = "../escape"
        with self.assertRaises(ValueError):
            p.check_plan(rows, binding)

    def test_wrong_core_mapping_rejected(self):
        rows = deepcopy(self.rows)
        rows[0]["coreId"] = "K09"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_duplicate_core_contract_rejected(self):
        binding = deepcopy(self.binding)
        binding["coverage"]["coreCases"][0] = deepcopy(binding["coverage"]["coreCases"][1])
        with self.assertRaises(ValueError):
            p.check_plan(self.rows, binding)

    def test_wrong_deferred_mapping_rejected(self):
        rows = deepcopy(self.rows)
        rows[-1]["sourceCaseId"] = "P0-C01"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_wrong_vector_group_rejected(self):
        rows = deepcopy(self.rows)
        next(r for r in rows if r.get("vectorGroup") == "jcs")["vectorGroup"] = "pointers"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_wrong_vector_mode_rejected(self):
        rows = deepcopy(self.rows)
        next(r for r in rows if r["mode"] == "pointer")["mode"] = "jcs"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_missing_expected_rejected(self):
        rows = deepcopy(self.rows)
        rows[0].pop("expected")
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_invalid_hex_rejected(self):
        for value in ("0", "00 00", "FF", None):
            with self.subTest(value=value), self.assertRaises(ValueError):
                p.hex_bytes(value)

    def test_binary64_requires_exactly_eight_bytes(self):
        rows = deepcopy(self.rows)
        next(r for r in rows if r["mode"] == "binary64")["inputHex"] = "00"
        with self.assertRaises(ValueError):
            p.check_plan(rows, self.binding)

    def test_transport_rejects_duplicate_keys_nested_and_escaped(self):
        for raw in (b'{"a":1,"a":1}', br'{"x":{"a":1,"\u0061":2}}'):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                p.strict_json(raw)

    def test_transport_rejects_invalid_json_utf8_and_nonfinite(self):
        for raw in (b"", b"{}{}", b"{", b"\xff", b"\xef\xbb\xbf{}", b"NaN", b"Infinity",
                    b"1e9999", br'{"a":"\ud800"}'):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                p.strict_json(raw)

    def test_transport_preserves_unicode_identity(self):
        self.assertEqual(p.strict_json('{"é":1,"é":2}'.encode()), {"é": 1, "é": 2})

    def test_cli_rejects_wrong_exit_and_channels(self):
        row = self.row("evaluate")
        for code, out, err in ((1, b"{}", b""), (-9, b"", b""), (True, b"{}", b""),
                               (0, b"{}", b" "), (2, b" ", b"{}"), (2, b"", b"{}")):
            with self.subTest(code=code, out=out, err=err), self.assertRaises(ValueError):
                p.decode_cli(row, code, out, err)

    def test_cli_rejects_non_object_and_duplicate_output(self):
        for raw in (b"null", b"[]", b'"text"', b'{"x":1,"x":1}'):
            with self.subTest(raw=raw), self.assertRaises(ValueError):
                p.decode_cli(self.row("evaluate"), 0, raw, b"")

    def test_error_envelope_requires_exact_shape_and_stage(self):
        base = {"namespace": "chnobel.phase0.minimal", "schemaVersion": "p0-1.2.0",
                "error": {"code": "jcs_syntax", "stage": 1, "document": "data", "pointer": ""}}
        for mutation in ("extra", "missing", "booleanStage", "wrongVersion"):
            value = deepcopy(base)
            if mutation == "extra": value["report"] = {}
            if mutation == "missing": value["error"].pop("pointer")
            if mutation == "booleanStage": value["error"]["stage"] = True
            if mutation == "wrongVersion": value["schemaVersion"] = "other"
            with self.subTest(mutation=mutation), self.assertRaises(ValueError):
                p.decode_cli(self.row("jcs"), 2, b"", json.dumps(value).encode())
        with self.assertRaises(ValueError):
            p.decode_cli(self.row("evaluate"), 0, json.dumps(base).encode(), b"")

    def test_jcs_digest_and_hex_fail_closed(self):
        row = self.row("jcs")
        for value in ({"canonicalHex": "30", "sha256": "0" * 64},
                      {"canonicalHex": "30 30", "sha256": "0" * 64},
                      {"canonicalHex": "30"}):
            with self.subTest(value=value), self.assertRaises(ValueError):
                p.decode_cli(row, 0, json.dumps(value).encode(), b"")

    def test_restore_missing_snapshot_or_report_rejected(self):
        for value in ({"report": {}}, {"snapshot": {}, "report": None}, {"snapshot": {}, "report": {}, "extra": 1}):
            with self.subTest(value=value), self.assertRaises(ValueError):
                p.decode_cli(self.row("restore"), 0, json.dumps(value).encode(), b"")

    def test_standards_fail_closed(self):
        for mode, code, out, err in (("pointer", 2, b'{"error":"pointer_syntax"}', b""),
                ("pointer", 0, b'{"value":1,"error":"x"}', b""),
                ("pointer", 0, b'{"value":1}', b"warning"),
                ("binary64", 0, b'{"canonicalHex":" 30"}', b""),
                ("binary64", 0, b'{"error":"x","stage":true,"digest":null,"pointer":""}', b"")):
            with self.subTest(mode=mode, code=code, out=out), self.assertRaises(ValueError):
                p.decode_standard(self.row(mode), code, out, err)

    def test_historical_d08_is_never_historical_pass(self):
        row = next(r for r in self.rows if r["id"] == "P0-D08")
        result = p.validate_pair(row, row["reference"], row["snapshot"])
        self.assertEqual(result["oracleComparison"], "PRESERVED_NOT_ADOPTED")
        self.assertIs(result["historicalOraclePass"], False)
        self.assertEqual(result["prospectiveADR0007"], "PASS")
        self.assertTrue(result["historicalDifferences"])

    def test_historical_d08_recolour_rejected(self):
        row = deepcopy(next(r for r in self.rows if r["id"] == "P0-D08"))
        row["expected"] = deepcopy(row["reference"])
        with self.assertRaises(ValueError):
            p.validate_pair(row, row["reference"], row["snapshot"])

    def test_policy_requires_all_facts_and_narrow_claims(self):
        row = next(r for r in self.rows if r["id"] == "P0-D08")
        for key in row["reference"]["facts"]:
            actual = deepcopy(row["reference"])
            actual["facts"][key] = "unbekannt"
            with self.subTest(key=key), self.assertRaises(ValueError):
                p.check_d08(actual)

    def test_all_deferred_controls_and_false_positive_mutations(self):
        for row in (r for r in self.rows if r["population"] == "deferred"):
            p.check_deferred(row["id"], row["reference"])
            actual = deepcopy(row["reference"])
            actual["decisions"]["attempt.result.correct"] = "undecidable"
            with self.subTest(identity=row["id"]), self.assertRaises(ValueError):
                p.check_deferred(row["id"], actual)

    def test_comparison_rejects_reference_or_oracle_or_snapshot_drift(self):
        row = deepcopy(self.rows[0])
        actual = deepcopy(row["reference"])
        actual["extra"] = True
        with self.assertRaises(ValueError): p.validate_pair(row, actual, row["snapshot"])
        row["expected"]["extra"] = True
        with self.assertRaises(ValueError): p.validate_pair(row, row["reference"], row["snapshot"])
        row = deepcopy(next(r for r in self.rows if r["mode"] == "restore"))
        with self.assertRaises(ValueError): p.validate_pair(row, row["reference"], {"corrupt": True})

    def test_python_and_scripts_are_not_swift(self):
        with tempfile.TemporaryDirectory(prefix="HARNESS_NO_SWIFT-") as tmp:
            a, b = Path(tmp) / "a", Path(tmp) / "b"
            a.write_bytes(b"#!/usr/bin/python\n")
            b.write_bytes(b"#!/bin/sh\n")
            with patch.object(p.sys, "platform", "darwin"), patch.object(p.os, "access", return_value=True):
                with self.assertRaises(ValueError): p.native_binaries(a, b)
                with self.assertRaises(ValueError): p.native_binaries(a, a)
                with self.assertRaises(OSError): p.native_binaries(a, Path(tmp) / "missing")

    def test_non_macos_never_starts_process(self):
        with patch.object(p.sys, "platform", "win32"), patch.object(p.subprocess, "run") as launch:
            with self.assertRaisesRegex(ValueError, "NOT_RUN"):
                p.run(Path("missing"), Path("other"), Path("unused"), self.binding)
            launch.assert_not_called()

    def harness_run(self, tmp, failures=False):
        binaries = [{"path": "HARNESS_SELF_TEST_NO_SWIFT_product", "sha256": "0" * 64},
                    {"path": "HARNESS_SELF_TEST_NO_SWIFT_standards", "sha256": "1" * 64}]
        seen = []
        def launch(args, **kwargs):
            index = len(seen)
            row = self.rows[index]
            seen.append(row["id"])
            self.assertEqual(kwargs["cwd"], p.ROOT)
            if row["mode"] in {"pointer", "binary64"}:
                payload = p.strict_json(kwargs["input"])
                wanted = {"mode", "document", "pointer"} if row["mode"] == "pointer" else {"mode", "inputHex"}
                self.assertEqual(set(payload), wanted)  # no oracle/reference leak
            else:
                self.assertIsNone(kwargs["input"])
                inp = Path(args[args.index("--input") + 1])
                self.assertEqual(inp.read_bytes(), bytes.fromhex(row["inputHex"]))
            if failures:
                if index == 0: raise FileNotFoundError("HARNESS missing executable")
                if index == 1: raise subprocess.TimeoutExpired(args, 30, output=b"partial", stderr=b"timeout")
                if index == 2: return subprocess.CompletedProcess(args, 7, b"", b"crash")
                if index == 3: return subprocess.CompletedProcess(args, 0, b"not json", b"")
            return mock_export(row)
        with patch.object(p, "native_binaries", return_value=binaries), patch.object(p, "plan", return_value=deepcopy(self.rows)), patch.object(p.subprocess, "run", side_effect=launch):
            if failures:
                with self.assertRaises(ValueError):
                    p.run(Path("unused-product"), Path("unused-standards"), Path(tmp) / "run", self.binding)
            else:
                p.run(Path("unused-product"), Path("unused-standards"), Path(tmp) / "run", self.binding)
        self.assertEqual(seen, [r["id"] for r in self.rows])
        return p.strict_json((Path(tmp) / "run/result.json").read_bytes())

    def test_full_mock_transport_round_is_harness_only(self):
        with tempfile.TemporaryDirectory(prefix="HARNESS_SELF_TEST_NO_SWIFT-") as tmp:
            result = self.harness_run(tmp)
            self.assertEqual(result["compared"], 365)
            self.assertEqual(result["processesStarted"], 365)
            self.assertEqual(result["failures"], [])
            self.assertIs(result["releaseAuthorized"], False)
            self.assertEqual(result["historicalD08"], "PRESERVED_NOT_ADOPTED")
            self.assertTrue(all("HARNESS_SELF_TEST_NO_SWIFT" in b["path"] for b in result["binaries"]))

    def test_missing_timeout_exit_parsefail_persist_and_fail(self):
        with tempfile.TemporaryDirectory(prefix="HARNESS_SELF_TEST_NO_SWIFT-") as tmp:
            result = self.harness_run(tmp, failures=True)
            self.assertEqual(result["status"], "FAIL")
            self.assertEqual(len(result["failures"]), 4)
            self.assertEqual(result["processesStarted"], 364)
            self.assertEqual(result["compared"], 361)
            record = p.strict_json((Path(tmp) / "run" / self.rows[1]["id"] / "process.json").read_bytes())
            self.assertEqual(record["status"], "TIMEOUT")
            self.assertIsNone(record["exitCode"])
            self.assertEqual((Path(tmp) / "run" / self.rows[1]["id"] / "stdout").read_bytes(), b"partial")

    def test_no_standalone_empty_gate_success(self):
        result = subprocess.run([sys.executable, "-B", "-m", "produkt.werkzeuge.ci.phase0_parity"],
                                capture_output=True, timeout=30, cwd=p.ROOT)
        self.assertEqual(result.returncode, 1)
        self.assertEqual(result.stdout, b"")
        self.assertIn(b"Kein Standalone-Gate", result.stderr)

    def test_jcs_error_document_is_not_discarded(self):
        value = {"namespace": "chnobel.phase0.minimal", "schemaVersion": "p0-1.2.0",
                 "error": {"code": "jcs_syntax", "stage": 1, "document": "binding", "pointer": ""}}
        with self.assertRaises(ValueError):
            p.decode_cli(self.row("jcs"), 2, b"", json.dumps(value).encode())

    def test_output_inside_product_rejected_before_launch(self):
        with patch.object(p, "native_binaries", return_value=[]), patch.object(p, "plan", return_value=self.rows), patch.object(p.subprocess, "run") as launch:
            with self.assertRaises(ValueError):
                p.run(Path("unused"), Path("unused-other"), p.ROOT / "forbidden-evidence", self.binding)
            launch.assert_not_called()
        self.assertFalse((p.ROOT / "forbidden-evidence").exists())

    def test_swift_adapter_grammar_only(self):
        import tree_sitter
        import tree_sitter_swift
        parser = tree_sitter.Parser(tree_sitter.Language(tree_sitter_swift.language()))
        source = (p.ROOT / "produkt/werkzeuge/ci/Phase0Standards.swift").read_bytes()
        self.assertFalse(parser.parse(source).root_node.has_error)
        self.assertIn(b"import EvidenceKit", source)
        self.assertIn(b"Phase0Pointer.resolve", source)
        self.assertIn(b"Double(bitPattern: bits)", source)
        self.assertIn(b"exit(2)", source)


if __name__ == "__main__":
    unittest.main()
