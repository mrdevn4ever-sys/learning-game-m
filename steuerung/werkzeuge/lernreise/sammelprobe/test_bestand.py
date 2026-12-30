"""Manipulationen ohne echte Zugangsdaten oder Testnamen."""
from hashlib import sha256
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
import unittest

import yaml

import bestand


class Bestand(unittest.TestCase):
    def setUp(self):
        self.stand = "1"*40
        self.daten = {}
        for art, ordner in bestand.ORTE.items():
            modul = "Rechnen" if art == "packages" else ordner.split("/")[2]
            datei = ordner + ("Rechnen/" if art == "packages" else "") + "Beispiel.swift"
            zeile = dict(module=modul, id=modul + ".Fall.probe", testId="Fall.probe",
                         file=datei, suite="Fall", name="probe", definitionSha256="2"*64,
                         framework="swift-testing")
            self.daten[art] = dict(expected=1, definitions=[zeile])
        self.hash = sha256(json.dumps(self.daten, sort_keys=True).encode()).hexdigest()
        env = dict.fromkeys(["PRODUKT", "STAND", "EXPECTED_SOURCE_SHA"], self.stand)
        jobs = {n: {"steps": []} for n in bestand.KERN | bestand.LERNPLAN | {"teilprobe_werkstatt"}}
        self.plan = dict(env=env, jobs=jobs)
        for name in ("inventar", "antwortfolgen"):
            jobs[name]["steps"].append({"run": 'if zahlen != {"packages": 1, "swiftdata": 1, "ui": 1}:'})
        jobs["bereiche"]["steps"].append({
            "run": 'PYTHONPATH=. python -B "$q/erhaltung.py" "$PRODUKT" --inventar "' + self.hash +
                   '" > "$RUNNER_TEMP/erhaltung.json"'})

    def auswerten(self):
        return bestand.prüfe(self.plan, self.daten, self.stand)

    def test_alle_drei_gruppen(self):
        self.assertEqual(self.auswerten(), [self.stand, self.hash, "1", "1", "1"])

    def test_zwei_getrennte_zaehler(self):
        for name in ("inventar", "antwortfolgen"):
            block = self.plan["jobs"][name]["steps"]
            alt = block[0]["run"]
            for fehler in (alt.replace("1", "2", 1), alt + "\n" + alt, "", alt.replace("1", "true")):
                block[0]["run"] = fehler
                with self.assertRaisesRegex(ValueError, "Testanzahl"):
                    self.auswerten()
            block[0]["run"] = alt

    def test_gleiche_anzahl_fremde_definition(self):
        self.daten["ui"]["definitions"][0]["definitionSha256"] = "4"*64
        with self.assertRaisesRegex(ValueError, "Bereichsabgleich"):
            self.auswerten()

    def test_fremde_und_doppelte_kennung(self):
        eintrag = self.daten["packages"]
        eintrag["definitions"][0]["file"] = "produkt/Packages/Tests/Rechnen/../Alt.swift"
        with self.assertRaisesRegex(ValueError, "Quelle"):
            self.auswerten()
        eintrag["definitions"] *= 2
        eintrag["expected"] = 2
        with self.assertRaisesRegex(ValueError, "Kennungen"):
            self.auswerten()
        with self.assertRaisesRegex(ValueError, "Doppelter Schlüssel"):
            json.loads('{"ui": 1, "ui": 1}', object_pairs_hook=bestand.eindeutig)

    def test_keine_teilausgabe(self):
        with TemporaryDirectory() as d:
            plan, daten = Path(d) / "plan.yml", Path(d) / "inventar.json"
            plan.write_text(yaml.safe_dump(self.plan), encoding="utf-8")
            daten.write_text(json.dumps(self.daten), encoding="utf-8")
            cmd = [sys.executable, "-B", bestand.__file__, str(plan), str(daten)]
            gut = subprocess.run(cmd + [self.stand], check=True, capture_output=True)
            self.assertEqual(gut.stdout.decode(), "TESTBESTAND-V1 " + " ".join(self.auswerten()) + "\n")
            schlecht = subprocess.run(cmd + ["3"*40], capture_output=True)
            self.assertNotEqual(schlecht.returncode, 0)
            self.assertEqual(schlecht.stdout, b"")
            self.assertIn(b"Produktstand", schlecht.stderr)
