"""Projekt, Info.plist und Archivziel vor dem nativen Build abgleichen."""
import plistlib
import unittest
import xml.etree.ElementTree as ET

from generate_project import APP, identifier, project, scheme
from verify_static import AuditError, check_plists, check_project, check_scheme


class ReleaseSettingsTests(unittest.TestCase):
    def test_generated_release_settings(self):
        check_project(project())
        check_scheme(ET.fromstring(scheme()))
        check_plists(plistlib.loads((APP / "Chnobel/Info.plist").read_bytes()),
                     plistlib.loads((APP / "Chnobel/PrivacyInfo.xcprivacy").read_bytes()))

    def test_release_rejects_debug_at_project_and_target_level(self):
        for scope in ("project", "Chnobel"):
            for key, value in (
                ("SWIFT_ACTIVE_COMPILATION_CONDITIONS", ["$(inherited)", "DEBUG"]),
                ("SWIFT_ACTIVE_COMPILATION_CONDITIONS[sdk=iphoneos*]", "DEBUG"),
                ("OTHER_SWIFT_FLAGS", ["-D", "DEBUG"]),
                ("OTHER_SWIFT_FLAGS[sdk=iphoneos*]", "-DDEBUG"),
            ):
                with self.subTest(scope=scope, key=key):
                    model = project()
                    config = model["objects"][identifier("config:" + scope + "Release")]
                    config["buildSettings"][key] = value
                    with self.assertRaises(AuditError):
                        check_project(model)

    def test_app_requires_both_configurations(self):
        for name in ("Debug", "Release"):
            with self.subTest(name=name):
                model = project()
                configs = model["objects"][identifier("configs:Chnobel")]["buildConfigurations"]
                configs.remove(identifier("config:Chnobel" + name))
                with self.assertRaises(AuditError):
                    check_project(model)

    def test_version_and_app_defaults_cannot_drift(self):
        for name in ("Debug", "Release"):
            for key, value in (
                ("CURRENT_PROJECT_VERSION", "2"), ("MARKETING_VERSION", "1.0.0"),
                ("PRODUCT_NAME", "Chnobel Entwicklung"), ("INFOPLIST_FILE", "Other.plist"),
                ("GENERATE_INFOPLIST_FILE", "YES"), ("PRODUCT_BUNDLE_IDENTIFIER", "invalid.bundle"),
            ):
                for replacement in (None, value):
                    with self.subTest(name=name, key=key, replacement=replacement):
                        model = project()
                        settings = model["objects"][identifier("config:Chnobel" + name)]["buildSettings"]
                        if replacement is None:
                            del settings[key]
                        else:
                            settings[key] = replacement
                        with self.assertRaises(AuditError):
                            check_project(model)

    def test_device_only_identity_overrides_fail(self):
        for key in ("PRODUCT_BUNDLE_IDENTIFIER", "CURRENT_PROJECT_VERSION", "MARKETING_VERSION"):
            with self.subTest(key=key):
                model = project()
                settings = model["objects"][identifier("config:ChnobelRelease")]["buildSettings"]
                settings[key + "[sdk=iphoneos*]"] = "42"
                with self.assertRaises(AuditError):
                    check_project(model)

    def test_info_requires_build_setting_references(self):
        privacy = plistlib.loads((APP / "Chnobel/PrivacyInfo.xcprivacy").read_bytes())
        for key, literal in (
            ("CFBundleIdentifier", "ch.chnobel.app"), ("CFBundleName", "Chnobel"),
            ("CFBundleDisplayName", "Chnobel Entwicklung"),
            ("CFBundleShortVersionString", "0.0.1"), ("CFBundleVersion", "1"),
        ):
            for replacement in (None, literal):
                with self.subTest(key=key, replacement=replacement):
                    info = plistlib.loads((APP / "Chnobel/Info.plist").read_bytes())
                    if replacement is None:
                        del info[key]
                    else:
                        info[key] = replacement
                    with self.assertRaises(AuditError):
                        check_plists(info, privacy)

    def test_archive_action_is_mandatory_and_unique(self):
        for variant in ("missing", "debug", "duplicate"):
            with self.subTest(variant=variant):
                root = ET.fromstring(scheme())
                action = root.find("./ArchiveAction")
                if variant == "missing":
                    root.remove(action)
                elif variant == "debug":
                    action.set("buildConfiguration", "Debug")
                else:
                    root.append(action)
                with self.assertRaises(AuditError):
                    check_scheme(root)

    def test_archive_contains_only_the_app(self):
        for variant in ("no-target", "tests", "wrong-name", "wrong-id", "other-project"):
            with self.subTest(variant=variant):
                root = ET.fromstring(scheme())
                app, tests, _ = root.findall("./BuildAction/BuildActionEntries/BuildActionEntry")
                reference = app.find("./BuildableReference")
                if variant == "no-target":
                    app.set("buildForArchiving", "NO")
                elif variant == "tests":
                    tests.set("buildForArchiving", "YES")
                elif variant == "wrong-name":
                    reference.set("BuildableName", "Other.app")
                elif variant == "wrong-id":
                    reference.set("BlueprintIdentifier", identifier("target:ChnobelTests"))
                else:
                    reference.set("ReferencedContainer", "container:Other.xcodeproj")
                with self.assertRaises(AuditError):
                    check_scheme(root)
