"""Zuordnung der zweiten Hilfen lokal vor der Paketprüfung abgleichen."""
import json
import unittest

from lernstationen import FELDER, PFAD, ROOT, laden


def stationen():
    # Das Medienlabor hat eigene Aufträge mit denselben Lehrplancodes.
    # Nur die vollständigen Stationen mit eigenem Schritt gehören zum Eigenweg.
    for pfad in sorted(PFAD.glob("*.json")):
        daten = laden(pfad)
        if isinstance(daten, list):
            for zeile in daten:
                if isinstance(zeile, dict) and FELDER <= zeile.keys():
                    yield zeile


def hilfen():
    text = (ROOT / "produkt/Packages/Sources/TaskEngine/Wechselhilfen.swift").read_text(encoding="utf-8")
    vor, daten = text.split('private static let inhaltV1 = #"""')
    if 'static let register = lesen(inhaltV1) ?? [:]' not in vor:
        raise ValueError("Das Register verwendet einen anderen Inhalt")
    return json.loads(daten.split('"""#', 1)[0])


def abweichungen(aufgaben, paare):
    def ordnen(zeilen):
        index = {}
        for z in zeilen:
            code = z["code"]
            if not code or code in index:
                raise ValueError("Leere oder doppelte Kennung " + code)
            index[code] = z
        return index

    station, hilfe = ordnen(aufgaben), ordnen(paare)
    if station.keys() != hilfe.keys():
        raise ValueError("Andere Kennungen " + repr(sorted(station.keys() ^ hilfe.keys())))
    return sorted(code for code, s in station.items() if s["wechsel"] != hilfe[code]["auftrag"])


class WechselhilfenTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.aufgaben = list(stationen())
        cls.paare = hilfen()

    def test_jeder_zweite_auftrag_hat_sein_hilfenpaar(self):
        self.assertEqual(len(self.aufgaben), 1405)
        self.assertEqual(len(self.paare), 1405)
        self.assertEqual(abweichungen(self.aufgaben, self.paare), [])

    def test_einzelne_auftragswechsel_auch_in_beiden_sprachen_erkennen(self):
        for code in ("MU.1.B.1.2c", "MU.3.B.1.f", "FS1E.5.D.1.b", "FS1E.6.C.1.b", "FS2F.4.C.1.a"):
            with self.subTest(code=code):
                alt = [dict(z, auftrag="Anderer zweiter Auftrag") if z["code"] == code else z for z in self.paare]
                self.assertEqual(abweichungen(self.aufgaben, alt), [code])

    def test_doppelte_oder_fehlende_hilfen_sind_kein_treffer(self):
        with self.assertRaisesRegex(ValueError, "doppelte"):
            abweichungen(self.aufgaben, self.paare[1:] + [self.paare[-1]])
        with self.assertRaisesRegex(ValueError, "Andere Kennungen"):
            abweichungen(self.aufgaben, self.paare[:-1])

    def test_verschiedene_hilfen_ohne_vorgezogenen_vergleich(self):
        aufgaben = {s["code"]: s for s in self.aufgaben}
        paare = set()
        for zeile in self.paare:
            aufgabe = aufgaben[zeile["code"]]
            paar = zeile["blick"], zeile["schritt"]
            with self.subTest(code=zeile["code"]):
                self.assertNotEqual(*paar)
                self.assertNotIn(paar, paare)
                paare.add(paar)
                for tipp in paar:
                    self.assertTrue(13 <= len(tipp) <= 185)
                    self.assertNotIn(aufgabe["pruefen"], tipp)
                    for wort in ("wechsel", "beispiel", "auftrag", "tipp", "schritt"):
                        self.assertNotEqual(tipp, aufgabe[wort])
