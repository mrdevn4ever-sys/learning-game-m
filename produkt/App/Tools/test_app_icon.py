"""Abgrenzung des App-Icons vom Datenschutzmanifest."""
import unittest

from generate_project import project
from verify_static import AuditError, check_project


class AppIconTests(unittest.TestCase):
    def test_icon_selection_cannot_be_removed(self):
        model = project()
        config = next(item for item in model["objects"].values() if "ASSETCATALOG_COMPILER_APPICON_NAME" in item.get("buildSettings", {}))
        del config["buildSettings"]["ASSETCATALOG_COMPILER_APPICON_NAME"]
        with self.assertRaises(AuditError):
            check_project(model)

    def test_icon_does_not_replace_privacy_manifest(self):
        model = project()
        objects = model["objects"]
        phase = next(item for item in objects.values() if item["isa"] == "PBXResourcesBuildPhase" and
                     any(objects[objects[key]["fileRef"]]["path"].endswith(".xcassets") for key in item["files"]))
        phase["files"] = [key for key in phase["files"] if objects[objects[key]["fileRef"]]["path"].endswith(".xcassets")]
        with self.assertRaises(AuditError):
            check_project(model)
