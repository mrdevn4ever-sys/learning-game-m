"""Additive Routinggegenproben; kein PowerShell- oder Volume-Einstieg."""
import copy
import hashlib
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
from produkt.werkzeuge.ci import phase0_preflight as p

BASE = "85821785bda9ca46403906d4e806c52316a18209"
CONTEXT = "recovery-context"
CONTEXT_FILE = p.CI_TESTS + "/test_recovery_runner_context.py"
CONTEXT_SHA256 = "3f047783fc844345275c727f5b7b89af8789cfede4011b64a079cd2758ffe167"


class RecoveryRoutingTests(unittest.TestCase):
    def test_context_has_own_fixed_candidate_lane(self):
        self.assertEqual(p.LANES[CONTEXT], (p.CI_TESTS, "test_recovery_runner_context.py", "candidate", 38))

    def test_context_is_required_only_in_recovery(self):
        self.assertEqual(p.RECOVERY, ("recovery-volume", "recovery-context", "recovery-controller"))
        self.assertNotIn(CONTEXT, p.PREFLIGHT)
        self.assertEqual(set(p.PREFLIGHT) | set(p.RECOVERY), set(p.LANES))
        self.assertFalse(set(p.PREFLIGHT) & set(p.RECOVERY))

    def test_original_fixed_denominators_preserved(self):
        expected = {"reference-phase0": 424, "reference-legacy": 232,
                    "recovery-volume": 8, "recovery-controller": 83}
        for lane, count in expected.items():
            self.assertEqual(p.LANES[lane][3], count)
        # Neue Quellgegenproben duerfen additiv hinzukommen, nie alte ersetzen.
        self.assertGreaterEqual(p.LANES["swift-static"][3], 68)

    def test_complete_ci_file_partition(self):
        registry = p.load_registry()
        names = [f["path"] for lane in ("historical-ci", "phase0-ci", "recovery-volume", CONTEXT)
                 for f in registry["suites"][lane]["files"]]
        actual = sorted(f.relative_to(p.ROOT).as_posix() for f in (p.ROOT / p.CI_TESTS).glob("test_*.py"))
        self.assertEqual(sorted(names), actual)
        self.assertEqual(len(names), len(set(names)))

    def test_exact_worker_context_bytes_are_bound(self):
        registry = p.load_registry()
        lane = registry["suites"][CONTEXT]
        self.assertEqual(lane["files"], [{"path": CONTEXT_FILE, "sha256": CONTEXT_SHA256}])
        self.assertEqual(hashlib.sha256((p.ROOT / CONTEXT_FILE).read_bytes()).hexdigest(), CONTEXT_SHA256)
        self.assertEqual(lane["expected"], 38)
        self.assertEqual(lane["idsSha256"], p.identity_digest(self.context_ids()))

    def context_ids(self):
        # Discovery imports definitions only; setUpClass/PowerShell never runs.
        import importlib.util
        spec = importlib.util.spec_from_file_location("test_recovery_runner_context", p.ROOT / CONTEXT_FILE)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        suite = unittest.TestLoader().loadTestsFromModule(module)
        return sorted(t.id() for t in p.flatten(suite))

    def test_old_registry_rows_retained_without_rebinding(self):
        old = json.loads(p.git(p.ROOT, "show", BASE + ":produkt/werkzeuge/ci/phase0-python-suites.json"))
        current = p.load_registry()
        for name, row in old["suites"].items():
            if name not in {"phase0-ci", "swift-static"}:
                self.assertEqual(current["suites"][name], row)
            else:
                for key in ("directory", "pattern", "source"):
                    self.assertEqual(current["suites"][name][key], row[key])
                self.assertEqual({f["path"]: f for f in row["files"]},
                                 {f["path"]: f for f in current["suites"][name]["files"] if f in row["files"]})
                self.assertGreaterEqual(current["suites"][name]["expected"], row["expected"])
                if name == "phase0-ci":
                    self.assertGreater(current["suites"][name]["expected"], row["expected"])


def rejected(name, mutate):
    def test(self):
        document = json.loads(p.REGISTRY.read_bytes())
        mutate(document)
        with tempfile.TemporaryDirectory(prefix="routing-registry-") as tmp:
            path = Path(tmp) / "registry.json"
            path.write_text(json.dumps(document), encoding="utf-8")
            with patch.object(p, "REGISTRY", path), self.assertRaises((ValueError, KeyError, TypeError)):
                p.load_registry()
    setattr(RecoveryRoutingTests, "test_reject_" + name, test)


rejected("missing_context_lane", lambda d: d["suites"].pop(CONTEXT))
rejected("wrong_fixed_count", lambda d: d["suites"][CONTEXT].update(expected=37))
rejected("boolean_count", lambda d: d["suites"][CONTEXT].update(expected=True))
rejected("foreign_source", lambda d: d["suites"][CONTEXT].update(source=p.LEGACY_SHA))
rejected("wrong_pattern", lambda d: d["suites"][CONTEXT].update(pattern="test_*.py"))
rejected("wrong_directory", lambda d: d["suites"][CONTEXT].update(directory="produkt/App/Tools"))
rejected("empty_context_files", lambda d: d["suites"][CONTEXT].update(files=[]))
rejected("duplicate_context_file", lambda d: d["suites"][CONTEXT]["files"].append(copy.deepcopy(d["suites"][CONTEXT]["files"][0])))
rejected("foreign_context_path", lambda d: d["suites"][CONTEXT]["files"][0].update(path="../outside.py"))
rejected("empty_context_identity_digest", lambda d: d["suites"][CONTEXT].update(idsSha256=""))

if __name__ == "__main__":
    unittest.main()
