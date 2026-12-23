"""Synthetische Gegenproben ohne Mac, Signiermaterial oder echte App."""
import io
from pathlib import Path
import plistlib
import subprocess
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

import geraet


class Geraet(unittest.TestCase):
    def setUp(self):
        temp = TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.app = Path(temp.name) / "Release-iphoneos" / "Chnobel.app"
        self.app.mkdir(parents=True)
        self.binary = self.app / "Chnobel"
        self.binary.write_bytes(b"Test")
        self.binary.chmod(0o755)
        self.icon = self.app / "AppIcon76x76@2x~ipad.png"
        self.icon.write_bytes(b"\x89PNG\r\n\x1a\nTest")
        (self.app / "Assets.car").write_bytes(b"BOMStoreTest")
        self.info = {
            "CFBundleIdentifier": "ch.chnobel.app", "CFBundlePackageType": "APPL",
            "CFBundleName": "Chnobel", "CFBundleDisplayName": "Chnobel", "CFBundleExecutable": "Chnobel",
            "CFBundleShortVersionString": "0.0.1", "CFBundleVersion": "1",
            "CFBundleSupportedPlatforms": ["iPhoneOS"], "DTPlatformName": "iphoneos",
            "UIDeviceFamily": [2], "MinimumOSVersion": "18.0",
            "CFBundleIcons~ipad": {"CFBundlePrimaryIcon": {
                "CFBundleIconName": "AppIcon", "CFBundleIconFiles": ["AppIcon76x76"]}},
            "UISupportedInterfaceOrientations~ipad": ["UIInterfaceOrientation" + r for r in (
                "Portrait", "PortraitUpsideDown", "LandscapeLeft", "LandscapeRight")],
        }
        self.manifest = {"NSPrivacyTracking": False, "NSPrivacyTrackingDomains": [],
                         "NSPrivacyCollectedDataTypes": [], "NSPrivacyAccessedAPITypes": []}
        self.schreibe()
        self.ausgaben = {
            "lipo": "arm64\n",
            "vtool": "Load command 10\n cmd LC_BUILD_VERSION\n platform IOS\n minos 18.0\n sdk 26.3\n",
            "otool": "  cmd LC_BUILD_VERSION\n   cmd LC_MAIN\n",
            "assetutil": '[{"Name":"AppIcon","AssetType":"Icon Image"}]',
        }
        def lauf(args, **kwargs):
            self.assertEqual(args[0], "/usr/bin/xcrun")
            self.assertIs(kwargs["check"], True)
            return subprocess.CompletedProcess(args, 0, stdout=self.ausgaben[args[1]])
        prozess = patch.object(geraet.subprocess, "run", side_effect=lauf)
        self.run_tool = prozess.start()
        self.addCleanup(prozess.stop)

    def schreibe(self, **werte):
        (self.app / "Info.plist").write_bytes(plistlib.dumps(self.info | werte, fmt=plistlib.FMT_BINARY))
        (self.app / "PrivacyInfo.xcprivacy").write_bytes(plistlib.dumps(self.manifest))

    def test_werkzeuge_ohne_freigabe(self):
        self.assertIs(geraet.pruefen(self.app)["freigegeben"], False)
        self.assertEqual([c.args[0][1:] for c in self.run_tool.call_args_list], [
            ["lipo", "-archs", self.binary], ["vtool", "-show-build", self.binary],
            ["otool", "-l", self.binary]])

    def test_cli_version_und_build_mit_exakter_bindung(self):
        self.schreibe(CFBundleShortVersionString="1.2.3", CFBundleVersion="42")
        args = ["geraet.py", str(self.app)]
        with patch("sys.argv", args), patch("sys.stderr", io.StringIO()):
            self.assertEqual(geraet.main(), 1)
        with patch("sys.argv", args + ["--version", "1.2.3", "--build", "42"]), patch("sys.stdout", io.StringIO()):
            self.assertEqual(geraet.main(), 0)

    def test_falsche_oder_fehlende_metadaten(self):
        for feld, wert in {
            "CFBundleIdentifier": "ch.chnobel.app.tests", "CFBundlePackageType": "BNDL",
            "CFBundleDisplayName": "Chnobel Entwicklung", "CFBundleName": "Andere App",
            "CFBundleExecutable": "../Chnobel", "CFBundleShortVersionString": "0.0.2",
            "CFBundleVersion": "2", "CFBundleSupportedPlatforms": ["iPhoneSimulator"],
            "DTPlatformName": "iphonesimulator", "UIDeviceFamily": [1, 2],
            "MinimumOSVersion": "17.0", "UISupportedInterfaceOrientations~ipad": [],
            "CFBundleIcons~ipad": {},
        }.items():
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.schreibe(**{feld: wert})
                geraet.pruefen(self.app)

    def test_abweichendes_manifest(self):
        self.manifest["NSPrivacyTracking"] = True
        self.schreibe()
        with self.assertRaisesRegex(ValueError, "Datenschutzmanifest"):
            geraet.pruefen(self.app)

    def test_ressourcen_leer(self):
        for name in ["Chnobel", "Assets.car", self.icon.name, "PrivacyInfo.xcprivacy", "Info.plist"]:
            pfad = self.app / name
            inhalt = pfad.read_bytes()
            pfad.write_bytes(b"")
            with self.subTest(name=name), self.assertRaises(ValueError):
                geraet.pruefen(self.app)
            pfad.write_bytes(inhalt)

    def test_katalog_ohne_externe_png(self):
        self.icon.unlink()
        with self.assertRaisesRegex(ValueError, "Icondateien"):
            geraet.pruefen(self.app)
        del self.info["CFBundleIcons~ipad"]["CFBundlePrimaryIcon"]["CFBundleIconFiles"]
        self.schreibe()
        geraet.pruefen(self.app)
        self.ausgaben["assetutil"] = '[{"Name":"AppIcon","AssetType":"Image"}]'
        with self.assertRaisesRegex(ValueError, "Assetkatalog"):
            geraet.pruefen(self.app)

    def test_falscher_buildpfad_und_doppelte_app(self):
        andere = self.app.parent / "Andere.app"
        andere.mkdir()
        with self.assertRaises(ValueError):
            geraet.pruefen(self.app)
        andere.rmdir()
        sim = self.app.parent.rename(self.app.parent.with_name("Release-iphonesimulator"))
        with self.assertRaises(ValueError):
            geraet.pruefen(sim / "Chnobel.app")

    def test_signatur_profil_und_tests(self):
        for name in ["_CodeSignature", "embedded.mobileprovision", "App.xctest", "Chnobel.debug.dylib"]:
            pfad = self.app / name
            pfad.touch()
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Bestandteil"):
                geraet.pruefen(self.app)
            pfad.unlink()

    def test_externer_link(self):
        anderes = self.binary.rename(self.app.parent / "Chnobel")
        self.binary.symlink_to(anderes)
        with self.assertRaisesRegex(ValueError, "Bestandteil"):
            geraet.pruefen(self.app)

    def test_falsche_architektur_plattform_signatur_oder_leerer_bericht(self):
        for tool, wert in [
            ("lipo", "x86_64"), ("lipo", "arm64 x86_64"), ("lipo", ""),
            ("vtool", "platform IOSSIMULATOR\nminos 18.0"), ("vtool", "platform IOS\nminos 17.0"),
            ("vtool", self.ausgaben["vtool"] * 2), ("vtool", ""),
            ("otool", self.ausgaben["otool"] + " cmd LC_CODE_SIGNATURE\n"), ("otool", ""),
        ]:
            with self.subTest(tool=tool, wert=wert), patch.dict(self.ausgaben, {tool: wert}):
                with self.assertRaises(ValueError):
                    geraet.pruefen(self.app)

    def test_werkzeugfehler_sperrt(self):
        self.run_tool.side_effect = subprocess.CalledProcessError(1, "lipo")
        with patch("sys.argv", ["geraet.py", str(self.app)]), patch("sys.stderr", io.StringIO()):
            self.assertEqual(geraet.main(), 1)


if __name__ == "__main__":
    unittest.main()
