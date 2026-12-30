"""Echtes Quellinventar, synthetische Ergebnisbäume und lokale Testprozesse."""
from copy import deepcopy
from contextlib import redirect_stdout
from io import StringIO
import json
import os
import subprocess
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

from beleg import TON, ergebnis, lesen, sammeln, tonpruefung, ui_verlauf
from lauf import ausfuehren, befehl, beobachten, stand
from plan import (nachlauf, einzelproben, erweiterung, zeitwerte, ANZAHL, FOLGEN, GRUPPEN, LESETIPP, REGISTRIERT, filterliste,
                  inventory, kennzahlen, verteilen)

IPAD = "00000001-2222-3333-4444-555555555555"
KONTEXT = ("a" * 40, "234", "1")
START = "Test Case '-[ChnobelUITests.ReiseheftUITests testReadingHintReportsTwoPlaybackStarts]' "
TEXT = START + "started.\n" + TON + "\n" + START + "passed (12.0 seconds)."


def probe(folge):
    zeilen = [r for g in GRUPPEN for r in folge[g]["definitions"]]
    summary = {"totalTestCount": len(zeilen), "passedTests": len(zeilen),
               "failedTests": 0, "skippedTests": 0, "expectedFailures": 0,
               "result": "Passed", "testFailures": [],
               "devicesAndConfigurations": [{"device": {"deviceId": IPAD}}]}
    faelle = [{"nodeType": "Test Case", "name": r["id"] + "()",
               "nodeIdentifier": r["id"].replace(".", "/"), "result": "Passed"}
              for r in zeilen]
    protokoll = []
    for r in folge["ui"]["definitions"]:
        kopf = "Test Case '-[" + r["module"] + "." + r["suite"] + " " + r["name"] + "]' "
        protokoll.append(kopf + "started.")
        if r["id"] == LESETIPP:
            protokoll.append(TON)
        protokoll.append(kopf + "passed (0.01 seconds).")
    text = "\n".join(protokoll)
    return [summary, {"testNodes": faelle}, text]


class Prioritaet(unittest.TestCase):
    kette = ("Thread running at User-interactive quality-of-service class waiting on a lower QoS "
             "thread running at Default quality-of-service class. Investigate ways to avoid priority inversions")
    warnung = "Thread Performance Checker: " + kette

    def setUp(self):
        def gruppe(modul, suite, name, art):
            fall = suite + "." + name
            return dict(expected=1, definitions=[dict(module=modul, suite=suite, name=name, framework=art,
                                                      testId=fall, id=modul + "." + fall)])
        self.gruppe = {
            "swiftdata": gruppe("ChnobelTests", "TonpfadTests", "stimmenwahlOhneSynthese", "swift-testing"),
            "ui": gruppe("ChnobelUITests", "ReiseheftUITests", "testReadingHintReportsTwoPlaybackStarts", "xctest"),
        }
        self.summary, self.baum, self.log = probe(self.gruppe)

    def auswerten(self, log):
        return ergebnis(1, self.gruppe, KONTEXT, IPAD, 0, self.summary, self.baum, log)

    def test_nur_im_protokoll_trotz_zweier_starts(self):
        self.assertEqual(self.auswerten(self.log)["ids"]["ui"], [LESETIPP])
        for zeile in (
            self.warnung, self.kette,
            "2026-12-29 07:19:07.618+0100 Chnobel[12:854] [RuntimeIssues] " + self.kette,
            "2026-12-29T07:19:07.618Z Chnobel[12:0xabc] " + self.warnung,
            "\x1b[33mRuntime Warning:\x1b[0m [Thread Performance Checker] " + self.kette,
            "warning: Thread Performance Checker: Priority inversion in /privater/pfad",
            "  [Thread Performance Checker]  PRIORITY INVERSION",
        ):
            with self.subTest(zeile=zeile), redirect_stdout(StringIO()) as ausgabe:
                log = self.log.replace(TON, zeile + "\r\n" + TON)
                with self.assertRaises(ValueError) as fehler:
                    self.auswerten(log)
                self.assertEqual(str(fehler.exception), "Prioritätswarnung im Xcode-Protokoll")
                self.assertEqual(ausgabe.getvalue(), "")

    def test_spaete_warnung_und_reiner_testlauf_ohne_lesetipp(self):
        for log in (self.warnung + "\n" + self.log, self.log + "\n" + self.warnung):
            with self.assertRaisesRegex(ValueError, "Prioritätswarnung"):
                self.auswerten(log)
        self.gruppe["ui"]["definitions"][0].update(
            name="testOhneTon", testId="ReiseheftUITests.testOhneTon",
            id="ChnobelUITests.ReiseheftUITests.testOhneTon")
        self.summary, self.baum, log = probe(self.gruppe)
        self.auswerten(log)
        with self.assertRaisesRegex(ValueError, "Prioritätswarnung"):
            self.auswerten(log + "\n" + self.kette)

    def test_keine_warnung_durch_ui_texte_oder_werkzeugmeldungen(self):
        erwartet = self.auswerten(self.log)
        for zeile in (
            't =  1.25s Type "' + self.warnung + '"',
            't =  2.50s Find the "' + self.kette + '" StaticText',
            't =  3.00s Tap "Runtime Warning: Priority inversion" Button',
            "Chnobel[12:854] Eingabe: " + self.warnung,
            "Thread Performance Checker: enabled", "No priority inversions found",
            "Thread running at Default quality-of-service class", "Priority inversion",
        ):
            with self.subTest(zeile=zeile):
                self.assertEqual(self.auswerten(self.log.replace(TON, zeile + "\n" + TON)), erwartet)


class Folgen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.daten = inventory()
        cls.folgen = verteilen(cls.daten)
        cls.jobs = {}
        for nr, f in enumerate(cls.folgen, 1):
            beleg = ergebnis(nr, f, KONTEXT, IPAD, 0, *probe(f))
            cls.jobs[f"folge{nr}"] = {"result": "success", "outputs": {"beleg": json.dumps(beleg)}}

    def test_diagnose_bei_fehler_ohne_freitext(self):
        name = "testTageszielEigeneAntwortUndFreiwilligeWiederholung"
        kopf = f"Test Case '-[ChnobelUITests.LernmaterialUITests {name}]' "
        beispiel = ("\n".join([kopf+"started.", 't = 12s Tap "tag-wiederholen" Switch',
                              't = 13s Type "Mein Entwurf"', 't = 14s Find the "tag-leer" Any',
                              kopf+"failed (15.0 seconds)."]) + "\n")
        with redirect_stdout(StringIO()) as konsole:
            status, protokoll = beobachten([sys.executable, "-c",
                                            f"import sys;sys.stdout.write({beispiel!r});sys.exit(65)"], 5)
        self.assertEqual((status, protokoll), (65, beispiel))
        text = konsole.getvalue()
        self.assertNotIn("Mein Entwurf", text)
        ausgabe, = [z for z in text.splitlines() if z.startswith("BEDIENUNG-V1 Fehler ")]
        self.assertEqual(json.loads(ausgabe.split(" ", 2)[2]),
                         dict(methode=name, taste="tag-wiederholen", letzteSuche="tag-leer",
                              suchvorgänge=1, wischversuche=0, abstandMS=2000))

    def test_gesamt(self):
        self.assertEqual(sammeln(self.daten, KONTEXT, self.jobs), {g: ANZAHL[g] for g in GRUPPEN})

    def test_last(self):
        zahlen = list(kennzahlen(self.folgen))
        self.assertEqual(len(zahlen), FOLGEN)
        self.assertEqual(sum(z["mitFehler"] for z in zahlen), 11)
        self.assertEqual(sum(z["mitAbbruch"] for z in zahlen), 2)
        self.assertEqual(sum(z["mitZeit"] for z in zahlen), 69)
        self.assertEqual(sum(z["lesetipp"] for z in zahlen), 1)
        self.assertTrue(all(4 <= z["nativ"] <= 13 and 14 <= z["ui"] <= 24 for z in zahlen))
        self.assertTrue(all(z["mitFehler"] <= 2 and z["mitAbbruch"] <= 1 for z in zahlen))

    def test_weitere_zeitquellen_ohne_doppelzaehlung(self):
        neu, auffällig = erweiterung()
        alt, fehler, _ = zeitwerte()
        self.assertEqual((len(alt), len(neu), len(auffällig)), (69, 142, 25))
        self.assertTrue(set(alt) <= set(neu))
        self.assertEqual(len(auffällig | fehler), 26)
        zahlen = list(kennzahlen(self.folgen))
        self.assertEqual(sum(z["mitZusatzfehler"] for z in zahlen), 15)
        self.assertEqual(sum(z["alleFehler"] for z in zahlen), 26)
        self.assertEqual(sum(z["alleZeitwerte"] for z in zahlen), 142)
        self.assertTrue(all(z["mitZusatzfehler"] <= 2 and z["alleFehler"] <= 3 for z in zahlen))

    def test_sechs_weitere_faelle_in_sechs_verschiedenen_gruppen(self):
        zeiten, fehler = einzelproben()
        self.assertEqual((len(zeiten), len(fehler)), (86, 11))
        zahlen = list(kennzahlen(self.folgen))
        self.assertEqual(sum(z["neueFehler"] for z in zahlen), 6)
        self.assertEqual(sum(z["vereinigtFehler"] for z in zahlen), 32)
        self.assertEqual(sum(z["vereinigtZeiten"] for z in zahlen), 156)
        self.assertTrue(all(z["neueFehler"] <= 1 and z["vereinigtFehler"] <= 4 for z in zahlen))

    def test_nachlauf_mit_zwei_zusaetzlichen_faellen(self):
        zahlen = list(kennzahlen(self.folgen))
        namen = [n for z in zahlen for n in z["nachprüfen"]]
        neu = [n for z in zahlen for n in z["nachlauf"]]
        offen = [n for z in zahlen for n in z["unterbrochen"]]
        self.assertEqual((len(namen), len(set(namen))), (34, 34))
        self.assertEqual((len(offen), len(set(offen))), (3, 3))
        self.assertCountEqual(neu, [
            "ChnobelUITests.LernmaterialUITests.testFruehereWortkarteInSechsterKlasseUndVerdeckteRueckseite",
            "ChnobelUITests.LernmaterialUITests.testKurzantwortBleibtNachNeustartImRueckblickGetrennt"])
        self.assertIn("ChnobelUITests.LernmaterialUITests.testSkippingModuleQuestionDoesNotSubmitOrLeakTheTip", offen)
        for z, teil in zip(zahlen, self.folgen, strict=True):
            ids = {r["id"] for r in teil["ui"]["definitions"]}
            self.assertLessEqual(set(z["nachprüfen"]) | set(z["unterbrochen"]), ids)
            self.assertLessEqual(set(z["nachlauf"]), set(z["nachprüfen"]))

    def test_anderer_nachlauf_abgelehnt(self):
        with patch.object(Path, "read_bytes", return_value=b'{"eintraege":[]}'):
            with self.assertRaisesRegex(ValueError, "Anderer Nachlauf"):
                nachlauf()

    def test_andere_einzelproben_abgelehnt(self):
        with patch.object(Path, "read_bytes", return_value=b'{"zeilen":[]}'):
            with self.assertRaisesRegex(ValueError, "Andere Einzelproben"):
                einzelproben()

    def test_manipulierte_zeiten_abgelehnt(self):
        with patch.object(Path, "read_bytes", return_value=b'{"zeilen":[]}'):
            with self.assertRaisesRegex(ValueError, "Andere Zeitquelle"):
                erweiterung()

    def test_filter_unabhaengig_aufloesen(self):
        for f in self.folgen:
            ist = []
            optionen = filterliste(f)
            weg = [o.split(":", 1)[1].replace("/", ".") for o in optionen if o.startswith("-skip-testing:")]
            for opt in optionen:
                if opt.startswith("-skip-testing:"):
                    continue
                self.assertTrue(opt.startswith("-only-testing:"))
                name = opt.split(":", 1)[1].replace("/", ".")
                self.assertEqual(name.startswith("ChnobelTests."), name.endswith("()"))
                for g in GRUPPEN:
                    for r in self.daten[g]["definitions"]:
                        if any(r["id"].startswith(p + ".") for p in weg):
                            continue
                        if (r["id"] == name.removesuffix("()") or r["module"] == name or
                                name == REGISTRIERT and r["suite"] == "Phase0UITests"):
                            ist.append(r["id"])
            self.assertCountEqual(ist, [r["id"] for g in GRUPPEN for r in f[g]["definitions"]])

    def test_aenderung_an_definition_bei_gleicher_anzahl(self):
        for g in ANZAHL:
            falsch = deepcopy(self.daten)
            falsch[g]["definitions"][0]["definitionSha256"] = "0" * 64
            with self.assertRaises(ValueError):
                verteilen(falsch)

    def test_abbruch_und_auslassung(self):
        for art in ("cancelled", "failure", "skipped", None):
            jobs = deepcopy(self.jobs)
            if art:
                jobs["folge1"]["result"] = art
            else:
                del jobs["folge1"]
            with self.assertRaises(ValueError):
                sammeln(self.daten, KONTEXT, jobs)

    def test_zwoelfte_folge_und_jeder_ihrer_faelle_sind_pflicht(self):
        self.assertEqual(FOLGEN, 12)
        self.assertEqual(sammeln(self.daten, KONTEXT, self.jobs), {"swiftdata": 57, "ui": 266})
        jobs = deepcopy(self.jobs)
        del jobs["folge12"]
        with self.assertRaisesRegex(ValueError, "Falsche Jobliste"):
            sammeln(self.daten, KONTEXT, jobs)
        beleg = lesen(self.jobs["folge12"]["outputs"]["beleg"])
        for art in GRUPPEN:
            for i, name in enumerate(beleg["ids"][art]):
                with self.subTest(name=name):
                    jobs = deepcopy(self.jobs)
                    falsch = deepcopy(beleg)
                    falsch["ids"][art].pop(i)
                    jobs["folge12"]["outputs"]["beleg"] = json.dumps(falsch)
                    with self.assertRaisesRegex(ValueError, "Testfall fehlt"):
                        sammeln(self.daten, KONTEXT, jobs)

    def test_fremde_teile(self):
        for position in range(3):
            falsch = list(KONTEXT)
            falsch[position] = ("f" * 40, "888", "3")[position]
            with self.assertRaises(ValueError):
                sammeln(self.daten, falsch, self.jobs)
        with self.assertRaises(ValueError):
            sammeln(self.daten, KONTEXT, {**self.jobs, "folge2": self.jobs["folge1"]})
        with self.assertRaises(ValueError):
            sammeln(self.daten, KONTEXT, {**self.jobs, "folge0": self.jobs["folge1"]})

    def test_einzelvertauschungen(self):
        for g in GRUPPEN:
            for art in ("tausch", "doppelt", "fremd"):
                jobs = deepcopy(self.jobs)
                a, b = [lesen(jobs[k]["outputs"]["beleg"]) for k in ("folge1", "folge2")]
                x, y = a["ids"][g], b["ids"][g]
                if art == "tausch":
                    x[0], y[0] = y[0], x[0]
                else:
                    x[0] = x[1] if art == "doppelt" else "Fremder.Fall"
                for i, teil in enumerate((a, b), 1):
                    jobs[f"folge{i}"]["outputs"]["beleg"] = json.dumps(teil)
                with self.assertRaises(ValueError):
                    sammeln(self.daten, KONTEXT, jobs)

    def test_doppelte_json_felder(self):
        with self.assertRaises(ValueError):
            lesen('{"folge1":{"result":"failure","result":"success"}}')

    def test_falsches_xcode_ergebnis(self):
        f = self.folgen[0]
        for feld, wert in [("failedTests", 1), ("passedTests", True), ("expectedFailures", 1),
                           ("skippedTests", 1), ("warningCount", 1), ("result", "Failed"),
                           ("devicesAndConfigurations", []), ("testFailures", [{}])]:
            s, b, p = probe(f)
            s[feld] = wert
            with self.assertRaises(ValueError):
                ergebnis(1, f, KONTEXT, IPAD, 0, s, b, p)
        with self.assertRaises(ValueError):
            ergebnis(1, f, KONTEXT, "8" + IPAD[1:], 0, *probe(f))
        with self.assertRaises(ValueError):
            ergebnis(1, f, KONTEXT, IPAD, 65, *probe(f))

    def test_baum_und_warnung(self):
        f = self.folgen[0]
        for aenderung in ({"result": "Skipped"}, {"nodeIdentifier": "Fremder.Fall"},
                          {"children": [{"nodeType": "Runtime Warning", "name": "Main Thread"}]}):
            s, b, p = probe(f)
            b["testNodes"][0].update(aenderung)
            with self.assertRaises(ValueError):
                ergebnis(1, f, KONTEXT, IPAD, 0, s, b, p)

    def test_ton_nur_im_richtigen_fall(self):
        tonpruefung(TEXT, True)
        for falsch in ("", TON, TEXT + TEXT, TEXT.replace(TON, "Lesetipp ohne installierte Stimme."),
                       TEXT.replace("passed", "failed"), TEXT.replace("Reports", "Unbekannt")):
            with self.assertRaises(ValueError):
                tonpruefung(falsch, True)
        with self.assertRaises(ValueError):
            tonpruefung(TEXT, False)

    def test_verlauf_ohne_uebergangenen_fehlversuch(self):
        ui_verlauf(TEXT, [LESETIPP])
        for falsch in (TEXT + "\n" + TEXT, TEXT.replace("passed", "failed") + "\n" + TEXT,
                       START + "started.\n" + TEXT, TEXT + "\n" + START + "started.",
                       TEXT.replace("started", "skipped"), "", TEXT.replace("Reports", "Fremd")):
            with self.assertRaises(ValueError):
                ui_verlauf(falsch, [LESETIPP])

    def test_global_und_vier_suiten(self):
        optionen = filterliste(self.folgen[0])
        self.assertIn("-only-testing:ChnobelTests", optionen)
        self.assertEqual(len([s for s in optionen if s.startswith("-skip-testing:")]), 4)
        self.assertEqual(self.folgen[0]["swiftdata"]["expected"], 13)
        for f in self.folgen[1:]:
            self.assertFalse(any(s.startswith("-skip-testing:") for s in filterliste(f)))
            self.assertTrue(all(r["suite"] for r in f["swiftdata"]["definitions"]))

    def test_cli_mit_echten_git_quellen_und_nachgebildetem_xcode(self):
        wurzel = Path(__file__).resolve().parents[4]
        abruf = subprocess.check_output
        sha = abruf(["git", "-C", str(wurzel), "rev-parse", "HEAD"]).decode().strip()
        stand(wurzel, sha)
        with self.assertRaises(ValueError):
            stand(wurzel, "b" * 40)
        with tempfile.TemporaryDirectory() as ordner:
            temp = Path(ordner)
            (temp / "DerivedData").mkdir()
            ausgabe = temp / "jobs"
            env = {"GITHUB_RUN_ID": "1234", "GITHUB_RUN_ATTEMPT": "1", "WERKZEUG": sha,
                   "IPAD_ID": IPAD, "RUNNER_TEMP": ordner, "GITHUB_OUTPUT": str(ausgabe)}
            jobs = {}
            with patch.dict(os.environ, env), redirect_stdout(StringIO()) as bericht:
                for i, f in enumerate(self.folgen, 1):
                    s, b, protokoll = probe(f)
                    def auslesen(cmd, **kw):
                        if cmd[0] == "git":
                            return abruf(cmd, **kw)
                        self.assertEqual(cmd[:4], ["xcrun", "xcresulttool", "get", "test-results"])
                        return json.dumps({"summary": s, "tests": b}[cmd[4]]).encode()
                    with patch("lauf.beobachten", return_value=(0, protokoll)) as start, \
                            patch("lauf.subprocess.check_output", side_effect=auslesen):
                        ausfuehren(i)
                        start.assert_called_once_with(befehl(f, IPAD, temp), gruppe=f)
                    zeilen = ausgabe.read_text().splitlines()
                    self.assertEqual(len(zeilen), i)
                    self.assertTrue(zeilen[-1].startswith("beleg="))
                    jobs[f"folge{i}"] = {"result": "success", "outputs": {"beleg": zeilen[-1][6:]}}
                os.environ["FOLGENBELEGE"] = json.dumps(jobs)
                ausfuehren(0)
                self.assertIn("{'swiftdata': 57, 'ui': 266}", bericht.getvalue())
                os.environ["GITHUB_RUN_ATTEMPT"] = "2"
                with self.assertRaises(ValueError):
                    ausfuehren(0)

    def test_vorhandene_ausgabe_abweisen(self):
        with tempfile.TemporaryDirectory() as pfad:
            t = Path(pfad)
            f = self.folgen[0]
            with self.assertRaises(ValueError):
                befehl(f, IPAD, t)
            (t / "DerivedData").mkdir()
            self.assertEqual(befehl(f, IPAD, t)[-1], "test-without-building")
            (t / "gruppe.xcresult").mkdir()
            with self.assertRaises(ValueError):
                befehl(f, IPAD, t)

    def test_prozessausgang(self):
        self.assertEqual(beobachten([sys.executable, "-c", "print('Zeile');exit(65)"], 5),
                         (65, "Zeile\n"))

    def test_stillstand_stoppt_echten_unterprozess(self):
        with self.assertRaises(TimeoutError):
            beobachten([sys.executable, "-c", "import time;print('Start',flush=True);time.sleep(9)"], 0.5)
