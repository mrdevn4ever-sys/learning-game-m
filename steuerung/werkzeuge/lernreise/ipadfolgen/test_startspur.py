"""Lokale Prozess- und Fehlerproben. Keine Apple-Ausführung."""
from contextlib import redirect_stdout
from io import StringIO
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

import lauf
from startspur import Startspur, fehlerbaum
from test_folgen import IPAD, probe

TEST = "LernmaterialUITests"
NAME = "testBildmengeZaehlenUndSechsmalOhneAntwort"
FILTER = "-only-testing:ChnobelUITests/" + TEST + "/" + NAME
KOPF = f"Test Case '-[ChnobelUITests.{TEST} {NAME}]' "
START = "ChnobelEinstieg1|"


def gruppe():
    def zeilen(modul, suite, methoden):
        tests = [{"module": modul, "suite": suite, "name": m, "testId": suite+"."+m,
                  "id": ".".join((modul, suite, m)), "framework": "xctest"} for m in methoden]
        return {"definitions": tests, "expected": len(tests)}
    return {"swiftdata": zeilen("ChnobelTests", "Store", ["testNativ"]),
            "ui": zeilen("ChnobelUITests", TEST, [NAME, "testWeiter", "testDrei"])}


class EinstiegTests(unittest.TestCase):
    def test_abbruch_nur_bei_angeforderter_methode(self):
        for befehl in [[], [FILTER, FILTER], [FILTER + "X"], ["-only-testing:ChnobelUITests"]]:
            spur = Startspur(befehl)
            spur.lesen(KOPF + "started.")
            spur.lesen(START + "profil")
            self.assertIsNone(spur.bericht("still"))
            self.assertIsNone(spur.lesen(KOPF + "failed."))

    def test_suche_grenze_und_wiederaufnahme(self):
        spur = Startspur([FILTER + "X", FILTER])
        spur.lesen(KOPF + "started.")
        for stufe in ["start", "vordergrund", "profil", "station", "treffer", "bereit",
                      "tap", "klasse", "offen", "vordergrund"]:
            spur.lesen(START + stufe)
        stand = spur.lesen(KOPF + "failed (1.0 seconds).")
        self.assertEqual(stand["position"], 2)
        self.assertEqual(stand["marken"][-2:], ["offen", "vordergrund"])
        self.assertIsNone(spur.bericht("still"))
        spur.lesen(KOPF + "started.")
        self.assertEqual(spur.lesen(KOPF + "skipped.")["marken"], [])

    def test_keine_fremden_marken_oder_werte(self):
        spur = Startspur([FILTER])
        spur.lesen(KOPF + "started.")
        for z in ("Name", START+"profil|Inhalt", START+"Kind", "Eingabe "+START+"bereit"):
            spur.lesen(z)
        self.assertEqual(spur.bericht("still")["marken"], [])
        for _ in range(42):
            spur.lesen(START + "start")
        spur.lesen(START + "profil")
        aus = spur.lesen(KOPF + "failed.")
        self.assertEqual(aus["marken"], ["start"]*35 + ["profil"])
        self.assertTrue(aus["weitere"])

    def test_grenzen_keine_uebernahme_von_vorgaengern(self):
        for zeile in [KOPF+"passed.", KOPF.replace(NAME, "testFremd")+"failed.",
                      "Test Case '-[Unklar", KOPF+"started."]:
            spur = Startspur([FILTER])
            spur.lesen(KOPF + "started.")
            spur.lesen(START + "station")
            self.assertIsNone(spur.lesen(zeile))
            self.assertNotIn("station", json.dumps(spur.bericht("still")))

    def test_unterprozess_ohne_letzten_zeilenumbruch(self):
        beispiel = "\n".join([KOPF+"started.", START+"profil", START+"FREITEXT",
                              "t = 1s Type FREITEXT", KOPF+"failed."])
        with redirect_stdout(StringIO()) as text:
            status, alt = lauf.beobachten([sys.executable, "-c",
                f"import sys;sys.stdout.write({beispiel!r});sys.exit(65)", FILTER], 5)
        self.assertEqual((status, alt), (65, beispiel))
        self.assertNotIn("FREITEXT", text.getvalue())
        (z,) = [z for z in text.getvalue().splitlines() if z.startswith("HEFTSTART-V1 ")]
        self.assertEqual(json.loads(z.split(" ", 1)[1]),
                         dict(position=1, marken=["profil"], weitere=False, anlass="failed"))

    def test_identische_position_auch_bei_anderer_filterfolge(self):
        g = gruppe()
        spur = Startspur([FILTER+"Andere", FILTER+"B", FILTER], g)
        spur.lesen(KOPF+"started.")
        spur.lesen(START+"station")
        s, b, _ = probe(g)
        b["testNodes"][1]["result"] = "Failed"
        stand = fehlerbaum(g, IPAD, s, b, lauf.sollposition)
        nr = spur.lesen(KOPF+"failed.")["position"]
        self.assertEqual(stand["ui"]["Failed"], [nr])
        self.assertEqual(nr, 2)

    def test_unbekannte_methoden_und_dateien_auch_beim_letzten_fragment(self):
        for ende in ("", "\n"):
            meldungen = [KOPF+"started.", "/tmp/LernreiseUITests.swift:458:7: error: PRIVAT",
                         KOPF+"failed.", "/tmp/GEHEIM.swift:9: error: Beispiel",
                         "Test Case '-[ChnobelUITests.Vertraulich testUnbekannt]' failed."]
            zeilen = "\n".join(meldungen) + ende
            with redirect_stdout(StringIO()) as text:
                status, roh = lauf.beobachten([sys.executable, "-c",
                    f"import sys;sys.stdout.write({zeilen!r});sys.exit(65)"], 5, gruppe=gruppe())
            self.assertEqual((status, roh), (65, zeilen))
            for wort in ["PRIVAT", "GEHEIM", "Beispiel", "Vertraulich", "testUnbekannt"]:
                self.assertNotIn(wort, text.getvalue())
            self.assertIn("Xcode-Fehler LernreiseUITests.swift 458", text.getvalue())
            self.assertIn(NAME+" failed", text.getvalue())

    def test_stillstand_letzte_gesicherte_marke(self):
        beispiel = KOPF + "started.\n" + START + "station"
        with redirect_stdout(StringIO()) as text, self.assertRaises(TimeoutError):
            lauf.beobachten([sys.executable, "-c",
                f"import time;print({beispiel!r},flush=True);time.sleep(10)", FILTER], 1)
        (z,) = [z for z in text.getvalue().splitlines() if z.startswith("HEFTSTART-V1 ")]
        self.assertEqual(json.loads(z.split(" ", 1)[1])["marken"], ["station"])


class FehlerspurTests(unittest.TestCase):
    def setUp(self):
        self.g = gruppe()
        self.s, self.b, self.log = probe(self.g)
        self.k = self.b["testNodes"]

    def bericht(self):
        return fehlerbaum(self.g, IPAD, self.s, self.b, lauf.sollposition)

    def test_ein_fehler_ist_keine_gescheiterte_gesamtzahl(self):
        self.k[1].update(result="Failed", children=[{"nodeType": "Failure Message", "name": "FREITEXT"}])
        self.s.update(result="Failed", failedTests=1, passedTests=3, testFailures=["FREITEXT"])
        t = self.bericht()
        self.assertEqual(t["ui"]["Failed"], [2])
        self.assertEqual(t["ui"]["Passed"], [3, 4])
        self.assertEqual(t["swiftdata"]["Passed"], [1])
        self.assertNotIn("FREITEXT", json.dumps(t))
        self.assertNotIn("beleg", t)

    def test_fehlende_doppelte_und_fremde_faelle(self):
        self.k.pop()
        self.k.append(self.k[1])
        self.k[2]["nodeIdentifier"] = self.k[1]["nodeIdentifier"]
        t = self.bericht()
        self.assertEqual(t["ui"]["mehrfach"], [2])
        self.assertEqual(t["ui"]["fehlt"], [3, 4])
        self.assertEqual(t["nichtZugeordnet"], 1)
        self.assertEqual(t["ui"]["Passed"], [])

    def test_keine_falsche_zuordnung_bei_anderem_geraet(self):
        self.s["devicesAndConfigurations"][0]["device"]["deviceId"] = "fremd"
        self.assertEqual(self.bericht(), {"diagnose": "Simulator unklar"})

    def test_warnung_fehlerzaehler_und_unbekannter_status(self):
        self.k[0]["errors"] = 1
        self.k[1]["children"] = [{"nodeType": "Runtime Warning"}]
        self.k[2]["result"] = "Skipped"
        self.k[3]["result"] = "FREITEXT"
        self.s.update(passedTests=True, failedTests="FREITEXT", totalTestCount=-1)
        t = self.bericht()
        self.assertEqual(t["swiftdata"]["unklar"], [1])
        self.assertEqual(t["ui"]["unklar"], [2, 4])
        self.assertEqual(t["ui"]["Skipped"], [3])
        self.assertEqual(t["zusammenfassung"], {"expectedFailures": 0, "skippedTests": 0})
        self.assertNotIn("FREITEXT", json.dumps(t))

    def test_suiten_und_fremde_kennung(self):
        for art in ["Test Bundle", "UI test bundle", "Unit test bundle"]:
            k = {"nodeType": art, "name": "ChnobelUITests.xctest", "children": self.k[1:]}
            self.b = {"testNodes": [{"nodeType": "Test Plan", "children": [k]}]}
            self.assertEqual(self.bericht()["ui"]["Passed"], [2, 3, 4])
            k["nodeIdentifier"] = "Privat"
            self.assertEqual(self.bericht()["nichtZugeordnet"], 3)

    def test_ausstieg_65_bleibt_auch_mit_positivem_baum_gesperrt(self):
        for antwort in [[json.dumps(self.s), json.dumps(self.b)], [OSError("FREITEXT")],
                         [subprocess.TimeoutExpired("FREITEXT", 30)], ['{"a": 1, "a": 1}'],
                         [json.dumps(self.s), "FREITEXT"]]:
            with tempfile.TemporaryDirectory() as basis:
                pfad = Path(basis)
                (pfad / "DerivedData").mkdir()
                ausgabe = pfad / "ausgabe"
                env = dict(WERKZEUG="a"*40, GITHUB_RUN_ID="11", GITHUB_RUN_ATTEMPT="1",
                           RUNNER_TEMP=basis, IPAD_ID=IPAD, GITHUB_OUTPUT=str(ausgabe))
                with patch.dict(os.environ, env), patch("lauf.stand"), patch("lauf.inventory"), \
                        patch("lauf.verteilen", return_value=[self.g]), \
                        patch("lauf.beobachten", return_value=(65, self.log)), \
                        patch("lauf.subprocess.check_output", side_effect=antwort) as abruf, \
                        patch("lauf.ergebnis") as wertung, redirect_stdout(StringIO()) as text:
                    with self.assertRaisesRegex(ValueError, "Xcode mit Status 65 beendet"):
                        lauf.ausfuehren(1)
                wertung.assert_not_called()
                self.assertFalse(ausgabe.exists())
                self.assertNotIn("FREITEXT", text.getvalue())
                self.assertIn("FEHLERBAUM-V1", text.getvalue())
                for aufruf in abruf.call_args_list:
                    self.assertIs(aufruf.kwargs["stderr"], subprocess.DEVNULL)
                    self.assertEqual(aufruf.kwargs["timeout"], 30)
