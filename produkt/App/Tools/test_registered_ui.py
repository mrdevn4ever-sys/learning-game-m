"""Gezielte Gegenproben zur statischen UI-Zählung. XCTest muss die Tests noch entdecken."""
import json
import unittest

from verify_static import APP, PACKAGES, AuditError, registered_ui_count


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
