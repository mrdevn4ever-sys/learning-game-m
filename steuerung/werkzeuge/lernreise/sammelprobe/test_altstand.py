import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

import yaml

import altstand as a


class Altstand(unittest.TestCase):
    def setUp(self):
        stand = "a" * 40
        self.job = {"steps": [
            {"uses": "actions/checkout@" + "b" * 40, "with": {"ref": stand}},
            {"run": "python -B produkt/werkzeuge/ci/phase0_preflight.py --suite phase0-ci"}
        ]}
        self.plan = {"env": {"STAND": stand, "EXPECTED_SOURCE_SHA": stand},
                     "permissions": {"contents": "read"}, "jobs": {"probe": self.job}}
        self.baum = {k: dict(basis=v, jetzt=v, gleich=True) for k, v in a.BAEUME.items()}
        self.daten = {"commit": stand, "basis": a.BASIS, "quellbäume": self.baum}

    def pruefen(self):
        return a.abweichungen(yaml.safe_dump(self.plan).encode(), json.dumps(self.daten))

    def test_jeder_baum_einzeln_und_zwei_gleichzeitig(self):
        self.assertEqual(self.pruefen(), [])
        for name in self.baum:
            with self.subTest(name=name):
                alt = self.baum[name]
                self.baum[name] = dict(alt, jetzt="e" * 40, gleich=False)
                self.assertEqual(self.pruefen(), [name])
                self.baum[name] = alt
        for k in ("produkt/App", "produkt/Packages"):
            self.baum[k].update(jetzt="f" * 40, gleich=False)
        self.assertEqual(self.pruefen(), ["produkt/App", "produkt/Packages"])

    def test_kein_direkter_aufruf_hat_eigenes_ergebnis(self):
        self.job["steps"][1]["run"] = "swift test"
        self.assertIsNone(self.pruefen())

    def test_falsche_oder_fehlende_daten(self):
        for feld, wert in (("gleich", False), ("gleich", 1), ("jetzt", "ab"), ("basis", "a" * 40)):
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.baum["produkt/App"][feld] = wert
                self.pruefen()
            self.setUp()
        del self.baum["produkt/App"]
        with self.assertRaises(ValueError):
            self.pruefen()
        with self.assertRaises(ValueError):
            a.abweichungen(yaml.safe_dump(self.plan).encode(), '{"commit":1,"commit":2}')

    def test_kein_urteil_mit_fremdem_bericht_oder_checkout(self):
        self.daten["commit"] = "e" * 40
        with self.assertRaises(ValueError):
            self.pruefen()
        self.daten["commit"] = self.plan["env"]["STAND"]
        self.job["steps"][0]["with"]["ref"] = "b" * 40
        with self.assertRaises(ValueError):
            self.pruefen()

    def test_abweichung_stoppt_lokal(self):
        with tempfile.TemporaryDirectory() as pfad:
            plan, beleg = [Path(pfad) / f for f in ("plan", "beleg")]
            plan.write_text(yaml.safe_dump(self.plan))
            self.baum["produkt/App"].update(jetzt="b" * 40, gleich=False)
            beleg.write_text(json.dumps(self.daten))
            r = subprocess.run([sys.executable, "-B", a.__file__, plan, beleg], capture_output=True)
            self.assertNotEqual(r.returncode, 0)
            self.assertEqual(r.stdout, b"")
            self.assertEqual(r.stderr.strip(), b"ALTSTAND-V1 ABWEICHUNG produkt/App")


if __name__ == "__main__":
    unittest.main()
