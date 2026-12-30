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
            jobs[name]["steps"].append({
                "run": "python -I -B steuerung/werkzeuge/lernreise/test_registered_ui.py 1"})
        jobs["bereiche"]["steps"].append({
            "run": 'PYTHONPATH=. python -B "$q/erhaltung.py" "$PRODUKT" --inventar "' + self.hash +
                   '" > "$RUNNER_TEMP/erhaltung.json"'})

    def auswerten(self):
        return bestand.prüfe(self.plan, self.daten, self.stand)

    def test_alle_drei_gruppen(self):
        self.assertEqual(self.auswerten(), [self.stand, self.hash, "1", "1", "1"])

    def test_namen_vor_dem_start_mit_dem_berichtsformat_abgleichen(self):
        for art in bestand.ORTE:
            z = self.daten[art]["definitions"][0]
            for gruppe, name, erlaubt in [
                    ("", "_probe2", True), ("Teil.Untergruppe", "testA", True),
                    ("Fall", "einschätzen", False), ("Fall", "behält", False),
                    ("Fall", "2probe", False), ("Fall", "mehr.teile", False),
                    ("Fälle", "testA", False), ("Fall..Gruppe", "testA", False),
                    ("Fall", "testA()", False)]:
                with self.subTest(art=art, gruppe=gruppe, name=name):
                    lokal = ".".join(filter(None, [gruppe, name]))
                    z.update(suite=gruppe, name=name, testId=lokal, id=z["module"] + "." + lokal)
                    if erlaubt:
                        self.assertEqual(bestand.inventarwerte({}, self.daten, self.stand, ())[-3:],
                                         ["1", "1", "1"])
                    else:
                        with self.assertRaisesRegex(ValueError, "Berichtsformat.*Beispiel.swift"):
                            bestand.inventarwerte({}, self.daten, self.stand, ())
            z.update(suite="Fall", name="probe", testId="Fall.probe", id=z["module"] + ".Fall.probe")
        self.assertEqual(self.auswerten()[1], self.hash)

    def test_zwei_getrennte_zaehler(self):
        for name in ("inventar", "antwortfolgen"):
            block = self.plan["jobs"][name]["steps"]
            alt = block[0]["run"]
            for fehler in (alt.replace("1", "2", 1), alt + "\n" + alt, "", alt.replace("1", "true")):
                block[0]["run"] = fehler
                with self.assertRaisesRegex(ValueError, "Testanzahl"):
                    self.auswerten()
            block[0]["run"] = alt

    def test_registrierung_in_beiden_auftraegen(self):
        for name in ("inventar", "antwortfolgen"):
            schritt = self.plan["jobs"][name]["steps"][1]
            alt = schritt["run"]
            for fehler in ("", alt[:-1] + "2", alt + "\n" + alt, alt + " || true",
                           "# " + alt, alt.replace(" -I", "")):
                with self.subTest(auftrag=name, aufruf=fehler):
                    schritt["run"] = fehler
                    with self.assertRaisesRegex(ValueError, "UI-Registrierung.*" + name):
                        self.auswerten()
            schritt["run"] = alt
            self.assertEqual(self.auswerten()[-1], "1")

    def test_unittest_bleibt_ein_eigener_schritt(self):
        self.plan["jobs"]["inventar"]["steps"].append({
            "run": "python -B -m unittest discover -s steuerung/werkzeuge/lernreise -p 'test_registered_ui.py'"})
        self.assertEqual(self.auswerten()[-1], "1")

    def einzelne_vorlage(self):
        from test_buendeln import beispiel
        plan = bestand.lesen(beispiel(bestand.KERN, self.stand).decode())
        job = plan["jobs"]["inventar"]
        plan["jobs"] = {"inventar": job}
        job["steps"].extend(self.plan["jobs"]["inventar"]["steps"])
        job["steps"].append({"run": (
            'wert = hashlib.sha256(roh).hexdigest()\n'
            f'if wert != "{self.hash}":\n'
            '    raise SystemExit("Abweichende Testdefinitionen")\n')})
        return yaml.safe_dump(plan, sort_keys=False).encode()

    def test_einzelvorlage_prueft_anzahl_quelle_und_paketlauf(self):
        roh = self.einzelne_vorlage()
        summe = sha256(roh).hexdigest()
        self.assertEqual(bestand.prüfe_einzeln(roh, summe, self.daten, self.stand), self.auswerten())
        for alt, neu in [(b".py 1", b".py 2"), (b'"ui": 1', b'"ui": 2'),
                         (b".py 1", b".py 1 || true"), (b"--xunit-output", b"--ignorieren")]:
            fremd = roh.replace(alt, neu)
            self.assertNotEqual(roh, fremd)
            with self.subTest(alt=alt, neu=neu), self.assertRaises(ValueError):
                bestand.prüfe_einzeln(fremd, sha256(fremd).hexdigest(), self.daten, self.stand)
        with self.assertRaisesRegex(ValueError, "Produktstand"):
            bestand.prüfe_einzeln(roh, summe, self.daten, "3" * 40)
        with self.assertRaisesRegex(ValueError, "Eingabe"):
            bestand.prüfe_einzeln(roh, "0" * 64, self.daten, self.stand)

    def test_einzelvorlage_bindet_methodeninhalt_und_stoppt_bei_abweichung(self):
        roh = self.einzelne_vorlage()
        for alt, neu in [(self.hash.encode(), b"7" * 64), (b"raise SystemExit", b"print"),
                         (b"if wert !=", b"if wert =="), (b"sha256(roh)", b"sha256(alt)")]:
            falsch = roh.replace(alt, neu)
            self.assertNotEqual(roh, falsch)
            with self.subTest(alt=alt), self.assertRaisesRegex(ValueError, "Inventar"):
                bestand.prüfe_einzeln(falsch, sha256(falsch).hexdigest(), self.daten, self.stand)
        self.daten["packages"]["definitions"][0]["definitionSha256"] = "4" * 64
        with self.assertRaisesRegex(ValueError, "Inventar"):
            bestand.prüfe_einzeln(roh, sha256(roh).hexdigest(), self.daten, self.stand)

    def test_einzelvorlage_liefert_keinen_gesamtbefund(self):
        with TemporaryDirectory() as d:
            plan, daten = Path(d) / "plan.yml", Path(d) / "inventar.json"
            roh = self.einzelne_vorlage()
            plan.write_bytes(roh)
            daten.write_text(json.dumps(self.daten), encoding="utf-8")
            cmd = [sys.executable, "-B", bestand.__file__, str(plan), str(daten), self.stand]
            extra = ["--einzel-summe", sha256(roh).hexdigest()]
            gut = subprocess.run(cmd + extra, check=True, capture_output=True)
            self.assertEqual(gut.stdout.decode(), "EINZELBESTAND-V1 " + " ".join(self.auswerten()) + "\n")
            for parameter in ([], ["--einzel-summe", ""]):
                fehler = subprocess.run(cmd + parameter, capture_output=True)
                self.assertNotEqual(fehler.returncode, 0)
                self.assertEqual(fehler.stdout, b"")
            gesamt = yaml.safe_dump(self.plan).encode()
            plan.write_bytes(gesamt)
            fehler = subprocess.run(cmd + ["--einzel-summe", sha256(gesamt).hexdigest()], capture_output=True)
            self.assertNotEqual(fehler.returncode, 0)
            self.assertEqual(fehler.stdout, b"")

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
