"""Die interne Exportvorlage darf nichts an Apple senden."""
from pathlib import Path
import plistlib
import unittest

DATEI = Path(__file__).with_name("ExportOptions.plist")
SOLL = {
    "method": "app-store-connect",
    "destination": "export",
    "testFlightInternalTestingOnly": True,
    "manageAppVersionAndBuildNumber": False,
    "signingStyle": "automatic",
    "uploadSymbols": False,
}


class ExportOptionen(unittest.TestCase):
    def test_nur_lokaler_interner_export_mit_fester_version(self):
        self.assertTrue(DATEI.is_file() and not DATEI.is_symlink())
        optionen = plistlib.loads(DATEI.read_bytes())
        self.assertEqual(set(optionen), set(SOLL))
        for name, wert in SOLL.items():
            with self.subTest(option=name):
                self.assertIs(type(optionen[name]), type(wert))
                self.assertEqual(optionen[name], wert)

    def test_keine_mehrdeutigen_oder_zusaetzlichen_optionen(self):
        # Der XML-Leser allein würde ein vorheriges gleichnamiges Feld verwerfen.
        self.assertEqual(DATEI.read_bytes().replace(b"\r\n", b"\n"), plistlib.dumps(SOLL))


if __name__ == "__main__":
    unittest.main()
