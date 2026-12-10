"""Source/byte mutations in an isolated clone; never run native code."""
import copy
import json
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import patch
from produkt.werkzeuge.ci import phase0_snapshot as snapshot


class Phase0BindingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix="phase0-binding-")
        cls.addClassCleanup(cls.temp.cleanup)
        cls.root = Path(cls.temp.name) / "checkout"
        subprocess.run(["git", "clone", "--shared", "--no-checkout", str(snapshot.ROOT), str(cls.root)],
                       check=True, capture_output=True)
        cls.source_sha = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=snapshot.ROOT).decode().strip()
        subprocess.run(["git", "-c", "core.autocrlf=false", "checkout", "--detach", cls.source_sha],
                       cwd=cls.root, check=True, capture_output=True)
        cls.binding = snapshot.contract()

    def test_real_snapshot_and_all_qualified_definitions(self):
        result = snapshot.verify(root=self.root, require_clean=True)
        self.assertEqual(result["checkoutSha"], self.source_sha)
        self.assertEqual(result["expected"], {"packages": 435, "swiftdata": 32, "ui": 21})
        self.assertEqual(result["rawFiles"], 222)
        self.assertEqual(len(result["sourceTrees"]), 6)
        self.assertEqual(len(result["historicalFailures"]), 3)
        self.assertTrue(result["integrationBlocked"])
        self.assertEqual(result["native"], "NOT_RUN")
        self.assertFalse(result["mergeAuthorized"])
        self.assertFalse(result["releaseAuthorized"])
        self.assertEqual(snapshot.inventory(self.root), self.binding["tests"])

    def test_normative_populations_not_result_derived(self):
        actual = snapshot.coverage(self.root, snapshot.inventory(self.root))
        self.assertEqual(actual, self.binding["coverage"])
        for key, count in (("coreCases", 9), ("deferredTests", 16), ("caseIds", 110), ("vectorIds", 239)):
            self.assertEqual(len(actual[key]), count)
        self.assertEqual(actual["policyPrecedence"]["historicalExpectedStatus"], "PRESERVED_NOT_ADOPTED_PRODUCT_ORACLE")
        ids = {r["id"] for g in self.binding["tests"].values() for r in g["definitions"]}
        for key in ("caseTests", "vectorTests", "deferredTests"):
            self.assertTrue(set(actual[key].values()) <= ids)

    def test_all_ten_custom_xctest_selectors_are_inventoried(self):
        rows = self.binding["tests"]["ui"]["definitions"]
        custom = [r for r in rows if r["suite"] == "Phase0UITests"]
        self.assertEqual(len(custom), 10)
        self.assertTrue(all(r["framework"] == "xctest" for r in custom))

    def test_contract_duplicate_key_rejected(self):
        with tempfile.TemporaryDirectory(prefix="phase0-json-") as tmp:
            path = Path(tmp) / "contract.json"
            path.write_text('{"tests":{},"tests":{}}', encoding="utf-8")
            with patch.object(snapshot, "CONTRACT", path), self.assertRaises(ValueError):
                snapshot.contract()

    def test_caller_cannot_replace_prebound_contract(self):
        changed = copy.deepcopy(self.binding)
        changed["tests"]["packages"]["expected"] = 1
        with self.assertRaises(ValueError): snapshot.verify(changed, root=self.root)

    def test_dirty_checkout_never_clean_evidence(self):
        path = self.root / "untracked-probe.txt"
        path.write_bytes(b"synthetic mutation")
        try:
            with self.assertRaisesRegex(ValueError, "sauberen Commit"):
                snapshot.verify(root=self.root, require_clean=True)
        finally:
            path.unlink()

    def test_changed_committed_source_tree_rejected(self):
        path = self.root / "produkt/App/.gitkeep"
        path.write_bytes(b"changed tree")
        subprocess.run(["git", "add", str(path)], cwd=self.root, check=True, capture_output=True)
        subprocess.run(["git", "-c", "user.name=Snapshot-Test", "-c", "user.email=synthetic@invalid.example",
                        "-c", "commit.gpgsign=false", "commit", "-m", "Synthetische Baummutation"],
                       cwd=self.root, check=True, capture_output=True)
        try:
            with self.assertRaisesRegex(ValueError, "Snapshot-Tree"):
                snapshot.verify(root=self.root)
        finally:
            subprocess.run(["git", "reset", "--hard", self.source_sha], cwd=self.root,
                           check=True, capture_output=True)

    def mutate_bytes(self, relative, transform):
        path = self.root / relative
        original = path.read_bytes()
        try:
            mutated = transform(original)
            if mutated is None: path.unlink()
            else: path.write_bytes(mutated)
            with self.assertRaises((ValueError, OSError)):
                snapshot.verify(root=self.root)
        finally:
            path.write_bytes(original)

    def test_fixture_raw_line_endings_are_not_normalised(self):
        self.mutate_bytes(snapshot.FIXTURES + "/cases.json", lambda b: b.replace(b"\n", b"\r\n"))

    def test_original_d08_fixture_bytes_cannot_be_rewritten(self):
        self.mutate_bytes(snapshot.FIXTURES + "/cases.json", lambda b: b.replace(b"P0-D08", b"P0-D99"))

    def test_normative_document_drift_rejected(self):
        self.mutate_bytes("docs/adr/0007-minimalmanifest-abschluss.md", lambda b: b + b"\n")

    def test_review_gate_drift_rejected(self):
        self.mutate_bytes("produkt/werkzeuge/ci/review_gate.py", lambda b: b + b"\n")

    def test_preflight_is_now_preserved(self):
        self.mutate_bytes("produkt/werkzeuge/ci/preflight.py", lambda b: b + b"\n")

    def test_historical_contract_drift_rejected(self):
        self.mutate_bytes("produkt/werkzeuge/ci/native-contract.json", lambda b: b + b" ")

    def test_historical_test_drift_rejected(self):
        self.mutate_bytes("produkt/werkzeuge/ci/tests/test_bound_counts.py", lambda b: b + b"\n")


def contract_mutation(name, mutate):
    def test(self):
        changed = copy.deepcopy(self.binding)
        mutate(changed)
        # Exercise structural checks even if a malformed file itself is loaded.
        with patch.object(snapshot, "contract", return_value=changed), self.assertRaises(ValueError):
            snapshot.verify(root=self.root)
    setattr(Phase0BindingTests, "test_contract_" + name, test)


for field in ("sources", "rawFiles", "normativeFiles", "preservedFiles"):
    contract_mutation("empty_" + field, lambda c, field=field: c.update({field: []}))
    contract_mutation("missing_" + field, lambda c, field=field: c[field].pop())
    contract_mutation("duplicate_" + field, lambda c, field=field: c[field].__setitem__(0, copy.deepcopy(c[field][1])))
    contract_mutation("additional_" + field, lambda c, field=field: c[field].append(copy.deepcopy(c[field][0])))
contract_mutation("foreign_source", lambda c: c["sources"][0].update(source="0" * 40))
contract_mutation("foreign_tree", lambda c: c["sources"][0].update(tree="0" * 40))
contract_mutation("wrong_raw_hash", lambda c: c["rawFiles"][0].update(sha256="0" * 64))
contract_mutation("wrong_raw_count", lambda c: c["rawFiles"][0].update(bytes=True))
contract_mutation("foreign_path", lambda c: c["rawFiles"][0].update(path="../outside"))
contract_mutation("missing_definition", lambda c: c["tests"]["packages"]["definitions"].pop())
contract_mutation("duplicate_definition", lambda c: c["tests"]["ui"]["definitions"].__setitem__(0, copy.deepcopy(c["tests"]["ui"]["definitions"][1])))
contract_mutation("wrong_expected", lambda c: c["tests"]["swiftdata"].update(expected=31))
contract_mutation("changed_case_population", lambda c: c["coverage"]["caseIds"].pop())
contract_mutation("changed_vector_population", lambda c: c["coverage"]["vectorIds"].pop())
contract_mutation("changed_d08_policy", lambda c: c["coverage"]["policyPrecedence"].update(historicalExpectedStatus="ADOPTED"))
for field in ("candidateApproved", "mergeAuthorized", "releaseAuthorized"):
    contract_mutation("forged_" + field, lambda c, field=field: c.update({field: True}))

for index, (prefix, _, _) in enumerate(snapshot.SOURCE_BINDINGS):
    def changed(self, prefix=prefix):
        row = next(r for r in self.binding["rawFiles"] if r["path"].startswith(prefix + "/") and r["bytes"])
        self.mutate_bytes(row["path"], lambda b: b + b"\n")
    def missing(self, prefix=prefix):
        row = next(r for r in self.binding["rawFiles"] if r["path"].startswith(prefix + "/"))
        self.mutate_bytes(row["path"], lambda b: None)
    def extra(self, prefix=prefix):
        path = self.root / prefix / "extra-unbound-file.txt"
        path.write_bytes(b"synthetic mutation")
        try:
            with self.assertRaises(ValueError): snapshot.verify(root=self.root)
        finally:
            path.unlink()
    setattr(Phase0BindingTests, f"test_source_{index}_changed_bytes", changed)
    setattr(Phase0BindingTests, f"test_source_{index}_missing_file", missing)
    setattr(Phase0BindingTests, f"test_source_{index}_additional_file", extra)
