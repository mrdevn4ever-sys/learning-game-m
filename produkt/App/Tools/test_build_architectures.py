"""Regression fuer gleiche Debug-Architektur von App und lokalen Packages."""
import unittest

from generate_project import project
from verify_static import AuditError, check_project


class BuildArchitectureTests(unittest.TestCase):
    def configurations(self, model):
        return [item for item in model["objects"].values()
                if item["isa"] == "XCBuildConfiguration"]

    def test_debug_matches_active_package_architecture_release_keeps_all(self):
        model = project()
        for config in self.configurations(model):
            with self.subTest(configuration=config["name"], settings=config["buildSettings"]):
                expected = "YES" if config["name"] == "Debug" else "NO"
                self.assertEqual(config["buildSettings"].get("ONLY_ACTIVE_ARCH"), expected)
        check_project(model)

    def test_missing_architecture_policy_is_rejected(self):
        model = project()
        for config in self.configurations(model):
            config["buildSettings"].pop("ONLY_ACTIVE_ARCH", None)
        with self.assertRaises(AuditError):
            check_project(model)

    def test_debug_cannot_request_unbuilt_secondary_package_architecture(self):
        model = project()
        config = next(c for c in self.configurations(model) if c["name"] == "Debug")
        config["buildSettings"]["ONLY_ACTIVE_ARCH"] = "NO"
        with self.assertRaises(AuditError):
            check_project(model)

    def test_release_must_not_be_reduced_to_active_architecture(self):
        model = project()
        config = next(c for c in self.configurations(model) if c["name"] == "Release")
        config["buildSettings"]["ONLY_ACTIVE_ARCH"] = "YES"
        with self.assertRaises(AuditError):
            check_project(model)


if __name__ == "__main__":
    unittest.main()
