"""Reale Git-Probe und Gegenproben für die lokale Diagnose mit 112 statischen Fällen."""
import json
from pathlib import Path
import subprocess
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
import release_pruefen as r

p = r.p
QUELLE = "2f419ac99bf06232ad1492ab36e2a8d35fc1845a"


class Tests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.bericht = json.loads(subprocess.check_output(
            [sys.executable, "-I", "-B", r.__file__, QUELLE]))
        cls.stats = cls.bericht["statisch"]
        cls.alt = cls.stats["historischeIDs"]
        cls.ids = cls.alt + cls.stats["zusatzIDs"] + cls.stats["releaseIDs"]
        cls.register = dict(expected=102, idsSha256=p.ALTE_IDS)
        cls.basis = p.dateien(p.BASIS)
        cls.vorher = p.dateien(p.STAND)
        cls.neu = p.dateien(QUELLE)

    def test_echte_ausfuehrung_und_gebundene_identitaeten(self):
        s = self.stats
        self.assertEqual((s["ausgeführt"], s["erfolgreich"], s["übersprungen"]), (112, 112, 0))
        self.assertEqual((len(self.alt), len(s["zusatzIDs"]), len(s["releaseIDs"])), (102, 2, 8))
        self.assertEqual(p.id_digest(self.ids[:104]), p.ALLE_IDS)
        self.assertEqual(p.id_digest(self.ids[104:]), r.RELEASE_SHA)
        self.assertEqual(p.id_digest(self.ids), r.GESAMT_SHA)
        self.assertEqual(r.statische_ids(self.ids[::-1], self.register), self.alt)
        self.assertEqual(len(s["dateien"]), 7)

    def test_vollstaendiges_delta_mit_werkzeugen(self):
        d = self.bericht
        self.assertEqual((d["quelle"], d["basis"], d["vorher"]), (QUELLE, p.BASIS, p.STAND))
        self.assertEqual((d["historischeDeltas"], d["abweichendePfade"], d["davonProdukt"],
                          d["seitVorher"]), (10, 131, 79, 83))
        self.assertEqual(len(d["wurzeln"]), 6)
        self.assertEqual([w["pfad"] for w in d["wurzeln"] if w["abweichend"]],
                         ["produkt/App", "produkt/Packages"])
        seit = {z["pfad"]: z["jetzt"]["sha256"] for z in d["differenzen"]
                if z["seitVorher"] and z["pfad"].startswith(p.TOOLS)}
        self.assertEqual(seit, r.WERKZEUGE)
        self.assertEqual(seit, self.stats["werkzeugeSha256"])

    def test_keine_freigabe(self):
        self.assertIs(self.bericht["integrationBlocked"], True)
        for key in ("authenticated", "candidateApproved", "mergeAuthorized",
                    "releaseAuthorized", "uploadAuthorized"):
            self.assertIs(self.bericht[key], False)
        for key in ("phase0CI", "native"):
            self.assertEqual(self.bericht[key], "NOT_RUN")

    def test_historischer_pruefer_bleibt_gesperrt(self):
        with self.assertRaisesRegex(ValueError, "Geänderte Prüfquelle"):
            p.schutz(self.basis, self.vorher, self.neu)
        with self.assertRaises(ValueError):
            p.statische_ids(self.ids, self.register)

    def test_104_ohne_acht_reichen_nicht(self):
        with self.assertRaises(ValueError):
            r.schutz(self.basis, self.vorher, self.vorher)
        with self.assertRaises(ValueError):
            r.statische_ids(self.ids[:104], self.register)

    def test_fremde_doppelte_oder_fehlende_id_in_jeder_gruppe(self):
        for nr in (0, 102, 104):
            for ersatz in ([], ["fremd"], [self.ids[nr+1]], [self.ids[nr]] * 2):
                with self.subTest(nr=nr, ersatz=ersatz), self.assertRaises(ValueError):
                    r.statische_ids(self.ids[:nr] + ersatz + self.ids[nr+1:], self.register)

    def test_historisches_register_darf_nicht_umgebunden_werden(self):
        for register in (dict(expected=112, idsSha256=p.ALTE_IDS),
                         dict(expected=102, idsSha256=r.GESAMT_SHA)):
            with self.assertRaises(ValueError):
                r.statische_ids(self.ids, register)

    def test_keine_auslassungen_oder_falschen_erfolge(self):
        for abweichung in ("skipped", "expectedFailures", "errors", "failures", "erfolgreich"):
            result = p.Ergebnis()
            result.testsRun = len(self.ids)
            result.gestartet = self.ids.copy()
            result.erfolgreich = self.ids.copy()
            if abweichung == "erfolgreich":
                result.erfolgreich[-1] = "fremd"
            else:
                getattr(result, abweichung).append((self.ids[-1], "Fehler"))
            with self.subTest(abweichung=abweichung), self.assertRaises(ValueError):
                p.vollstaendig(result, self.ids)

    def test_falsche_werkzeugbytes_fehlende_datei_oder_modus(self):
        for pfad in r.WERKZEUGE:
            for ersatz in (self.neu[p.ICON], ("100755", self.neu[pfad][1]), None):
                baum = self.neu.copy()
                if ersatz is None:
                    del baum[pfad]
                else:
                    baum[pfad] = ersatz
                with self.subTest(pfad=pfad, ersatz=ersatz), self.assertRaises(ValueError):
                    r.schutz(self.basis, self.vorher, baum)

    def test_erneute_pruefung_vor_dem_import(self):
        daten = p.lesen(self.neu[pfad][1] for pfad in r.WERKZEUGE)
        werkzeuge = {pfad: daten[self.neu[pfad][1]] for pfad in r.WERKZEUGE}
        for pfad in r.WERKZEUGE:
            with self.subTest(pfad=pfad), self.assertRaisesRegex(ValueError, "Werkzeugbindung"):
                r.statisch(werkzeuge | {pfad: werkzeuge[pfad] + b" "})

    def test_keine_weiteren_ausnahmen(self):
        for pfad in (p.ICON, p.TOOLS + "verify_repair.py", p.TOOLS + "test_neu.py",
                     p.TOOLS + "__init__.py", p.REV, p.REG, ".github/workflows/test.yml",
                     "docs/adr/neu.md", "produkt/App/ChnobelTests/Phase0Fixtures/fremd.json"):
            with self.subTest(pfad=pfad), self.assertRaises(ValueError):
                r.schutz(self.basis, self.vorher, self.neu | {pfad: self.neu[r.RELEASE_TEST]})

    def test_gekuerzte_id_und_symbolischer_name_werden_abgewiesen(self):
        for quelle in ("HEAD", QUELLE[:7], QUELLE.upper(), QUELLE + ":produkt"):
            with self.subTest(quelle=quelle), self.assertRaises(ValueError):
                r.bericht(quelle)


    def test_rohbytes_der_revision_einschliesslich_quellen_und_ziele(self):
        roh = p.git("cat-file", "blob", p.BASIS + ":" + p.REV)
        rev = p.revision_lesen(roh)
        self.assertEqual(rev["payloadCommit"], "fcdfab2b4afa97cc2fb7848ffc025d52ec2889fd")
        start = roh.index(b'"deltaFiles":')
        for schluessel in (b'"path"', b'"sourceCommit"', b'"sha256"', b'"sourcePath"', b'"blob"'):
            stelle = roh.index(schluessel + b': "', start) + len(schluessel) + 3
            falsch = b'1' if roh[stelle:stelle+1] == b'0' else b'0'
            veraendert = roh[:stelle] + falsch + roh[stelle+1:]
            self.assertNotEqual(json.loads(veraendert), rev)
            with self.subTest(feld=schluessel), self.assertRaisesRegex(ValueError, "Revisionsdatei"):
                p.revision_lesen(veraendert)
        with self.assertRaises(ValueError):
            p.revision_lesen(roh + b"\n")

    def test_mehrdeutige_eltern_und_datei_statt_verzeichnis(self):
        p.verzeichnisse(["App/A", "App/Unterordner/B", "App/Unterordner/C", "D"])
        for pfade in (["App/A", "app/B"], ["Ordner/Bär/A", "Ordner/Ba\u0308r/B"],
                      ["App", "APP/B"], ["App/X", "App/X/B"], ["x/Straße/A", "x/STRASSE/B"]):
            with self.subTest(pfade=pfade), self.assertRaisesRegex(ValueError, "Verzeichniskollision"):
                p.verzeichnisse(pfade)

    def test_startliste_und_anzahl_unabhaengig_vom_erfolg(self):
        for fall in ("doppelt", "fehlend", "fremd", "anzahl", "unerwartet"):
            result = p.Ergebnis()
            result.testsRun = len(self.ids)
            result.gestartet = self.ids.copy()
            result.erfolgreich = self.ids.copy()
            p.vollstaendig(result, self.ids)
            if fall == "doppelt":
                result.gestartet[0] = result.gestartet[1]
            elif fall == "fehlend":
                result.gestartet.pop()
            elif fall == "fremd":
                result.gestartet[-1] = "fremd"
            elif fall == "anzahl":
                result.testsRun += 1
            else:
                result.unexpectedSuccesses.append(self.ids[0])
            with self.subTest(fall=fall), self.assertRaises(ValueError):
                p.vollstaendig(result, self.ids)

    def test_beide_aenderungslisten_unabhaengig_mit_git_vergleichen(self):
        zeilen = self.bericht["differenzen"]
        gesamt = set()
        for feld, stand in (("seitVorher", p.STAND), ("seitBasis", p.BASIS)):
            roh = p.git("diff-tree", "-r", "--no-renames", "--name-only", "-z", stand, QUELLE)
            pfade = set(roh.decode("utf-8").rstrip("\0").split("\0"))
            self.assertEqual({z["pfad"] for z in zeilen if z[feld]}, pfade)
            gesamt.update(pfade)
        self.assertCountEqual([z["pfad"] for z in zeilen], gesamt)

if __name__ == "__main__":
    unittest.main()
