"""Gezielte Gegenproben zur statischen UI-Zählung. XCTest muss die Tests noch entdecken."""
import json
import re
import unittest

from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
APP = ROOT / "produkt/App"
PACKAGES = ROOT / "produkt/Packages"


class AuditError(ValueError):
    pass


def require(condition, message):
    if not condition:
        raise AuditError(message)


def registered_ui_count(source, manifest):
    """Zusätzliche Phase-0-Methoden ohne test-Präfix, keine Laufzeitaussage."""
    expected = [entry["name"] for entry in manifest["nativeRequiredTests"]["ui"]]
    require(expected and len(set(expected)) == len(expected) and
            not any(name.startswith("test") for name in expected), "UI-Manifest doppelt oder leer")
    names = re.findall(r"@objc\s+func\s+(\w+)\s*\(\s*\)", source)
    require(sorted(names) == sorted(expected), "Registrierte UI-Methoden unvollstaendig")
    require(re.findall(r"#selector\((\w+)\)", source) == expected and
            "override class var defaultTestSuite" in source and
            "suite.addTest(Phase0UITests(selector:selector))" in source,
            "UI-Selectorregistrierung stimmt nicht")
    return len(names)


class RegisteredUITests(unittest.TestCase):
    def setUp(self):
        self.text = (APP / "ChnobelUITests/Phase0UITests.swift").read_text(encoding="utf-8")
        manifest = PACKAGES / "Tests/EvidenceKitTests/Phase0Fixtures/manifest.json"
        self.manifest = json.loads(manifest.read_text(encoding="utf-8"))

    def test_all_explicit_selectors(self):
        self.assertEqual(registered_ui_count(self.text, self.manifest), 10)

    def test_duplicate_selector(self):
        with self.assertRaises(AuditError):
            registered_ui_count(self.text.replace("#selector(phase0Direct14)", "#selector(phase0Direct15)"),
                                self.manifest)

    def test_missing_method(self):
        with self.assertRaises(AuditError):
            registered_ui_count(self.text.replace("@objc func phase0Direct14", "func phase0Direct14"),
                                self.manifest)

    def test_registration_removed(self):
        with self.assertRaises(AuditError):
            registered_ui_count(self.text.replace("suite.addTest", "other.addTest"), self.manifest)

    def test_test_prefix_cannot_count_twice(self):
        self.manifest["nativeRequiredTests"]["ui"][0]["name"] = "testPhase0Direct15"
        with self.assertRaises(AuditError):
            registered_ui_count(self.text.replace("phase0Direct15", "testPhase0Direct15"), self.manifest)


if __name__ == "__main__":
    # Das gebundene verify_static.py bleibt unverändert. Die einfache
    # Präfixzählung dort enthält die zehn registrierten Methoden nicht.
    import sys

    suite = APP / "ChnobelUITests"
    prefix = sum(len(re.findall(r"func test\w+\(", p.read_text(encoding="utf-8")))
                 for p in suite.glob("*.swift"))
    explicit = registered_ui_count(
        (suite / "Phase0UITests.swift").read_text(encoding="utf-8"),
        json.loads((PACKAGES / "Tests/EvidenceKitTests/Phase0Fixtures/manifest.json").read_text(encoding="utf-8")))
    require(len(sys.argv) == 2 and int(sys.argv[1]) == prefix + explicit,
            "Anzahl der UI-Definitionen weicht vom gebundenen Inventar ab")
    print(f"UI-Quellen · {prefix} mit test-Präfix + {explicit} registriert = {prefix + explicit} · Ausführung offen")
