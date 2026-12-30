"""Prüft die zusätzliche Bindung, ohne eine GitHub-Ausführung nachzustellen."""
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
import unittest
from unittest.mock import patch

import verlauf as v
from testquellen import kopie
from test_verlauf import SCHRITT, doppel, PRODUKT


class Fortsetzungslauf(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.stand = v.aktuell()
        cls.wurzel = kopie(cls, Path(__file__).resolve().parents[4], cls.stand)
        daten = v.w.laden(cls.wurzel, cls.stand)
        cls.fälle = {r["id"]: r for r in v.lesen(daten["jahresbelege-3a9e342.json"])["gruppen"]}
        cls.job = dict(cls.stand["job"], steps=[SCHRITT])
        zeilen = doppel(cls.stand, cls.fälle).decode().replace(PRODUKT, v.PRODUKT_FORTSETZUNG)
        zeilen = zeilen.replace("2402", "2416").splitlines()
        zeilen[-1:-1] = ["JAHRESHILFEPAUSE-V1 64 124 496 992 496 496 2480",
                        "BERICHTSUMFANG-V1 14 16384", "SATZAUSZUG-V1 3", *v.ZUSATZ]
        cls.zeilen = zeilen

    def probe(self, zeilen, job=None):
        # Nur die Parserprobe erhält eine eigene Testsumme.
        roh = ("\n".join(zeilen) + "\n").encode()
        synthetisch = dict(self.stand, logSHA256=v.sha(roh))
        v.messung(synthetisch, self.fälle, job or self.job, roh)

    def test_fehlende_verdoppelte_veraenderte_und_verspaetete_marken(self):
        self.probe(self.zeilen)
        for marke in v.ZUSATZ:
            for ersatz in [[], [marke, marke], [marke + " 0"], [marke[:-1]]]:
                fall = self.zeilen.copy()
                i = fall.index(marke)
                fall[i:i + 1] = ersatz
                with self.subTest(marke=marke, ersatz=ersatz), self.assertRaises(ValueError):
                    self.probe(fall)
            fall = self.zeilen.copy()
            fall.remove(marke)
            with self.subTest(marke=marke), self.assertRaises(ValueError):
                self.probe(fall + [marke])

    def test_andere_auftraege_andere_tests_und_synthetische_protokolle(self):
        for feld, wert in [("run_attempt", 2), ("head_sha", self.stand["produkt"]),
                           ("run_id", 52753779471), ("conclusion", "failure"),
                           ("steps", [SCHRITT, SCHRITT])]:
            with self.subTest(feld=feld), self.assertRaises(ValueError):
                self.probe(self.zeilen, dict(self.job, **{feld: wert}))
        for alt in ("2406", "2413"):
            with self.subTest(pakete=alt), self.assertRaises(ValueError):
                self.probe([z.replace("2416", alt) for z in self.zeilen])
        with self.assertRaisesRegex(ValueError, "Protokoll"):
            v.messung(self.stand, self.fälle, self.job, "\n".join(self.zeilen).encode())

    def test_gebundene_quellen_und_fassungen(self):
        with self.assertRaises(ValueError):
            v.prüfen(self.wurzel, neu=True, fortsetzen=True)
        with patch.object(Path, "read_bytes", return_value=v.NEU.read_bytes()), self.assertRaises(ValueError):
            v.aktuell()
        original = Path.read_bytes
        for pfad in self.stand["quellen"]:
            def andere(p):
                roh = original(p)
                return roh + b"\n" if p == self.wurzel / pfad else roh
            with self.subTest(pfad=pfad), patch.object(Path, "read_bytes", andere), self.assertRaises(ValueError):
                v.prüfen(self.wurzel, fortsetzen=True)

    def test_jede_stelle_mit_offenen_verwendungen_und_eigener_quelle(self):
        index, roh = v.prüfen(self.wurzel, fortsetzen=True)
        self.assertEqual(index["belegstellen"], 306)
        self.assertEqual(index["belegstatus"], {"passed": 2356, "open": 918})
        self.assertEqual(index["zeilenSHA256"], sha256(roh).hexdigest())
        self.assertFalse(index["protokollErneutGeprüft"] or index["unabhängig"] or index["freigabe"])
        stellen = set()
        offen = Counter()
        for zeile in roh.splitlines():
            eintrag = json.loads(zeile)
            geltung = eintrag["geltungsbereich"]
            self.assertEqual(geltung["kandidat"], self.stand["produkt"])
            ort, ziel = geltung["ziel"].split(" · ", 1)
            if eintrag["ergebnis"] == "passed":
                stellen.add(ort)
                self.assertEqual(eintrag["verfahren"], "regeltest")
            else:
                self.assertEqual(eintrag["verfahren"], "none")
                offen[(ort, ziel)] += 1
        self.assertEqual(len(stellen), 306)
        self.assertEqual(offen, Counter((ort, ziel) for ort in stellen for ziel in v.VERWENDUNG))


if __name__ == "__main__":
    unittest.main()
