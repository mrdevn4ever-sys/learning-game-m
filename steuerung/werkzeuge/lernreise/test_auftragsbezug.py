"""Fehlproben mit den Eingaben des separat angegebenen Produktstands."""
import json
import os
import unittest
from pathlib import Path

import auftragsbezug as ab


class Auftrag(unittest.TestCase):
    def setUp(self):
        root = Path(os.environ.get('CHNOBEL_AUFTRAG', Path(__file__).resolve().parents[3]))
        self.alt = json.loads((root / ab.BASIS).read_text(encoding='utf-8'))
        self.quellen = self.alt['quellen']
        self.roh = {p: (root / p).read_text(encoding='utf-8') for p in self.quellen}

    def veraendere(self, pfad, aendern):
        daten = json.loads(self.roh[pfad])
        aendern(daten)
        self.roh[pfad] = json.dumps(daten)
        with self.assertRaises(ValueError):
            ab.pruefen(self.alt, self.roh, 'Fehlprobe', self.quellen)

    def test_grundlage(self):
        ergebnis = ab.pruefen(self.alt, self.roh, 'Probe', self.quellen)
        self.assertEqual(ergebnis['LU']['fachKlasse'], 60)
        self.assertEqual(ergebnis['BE']['aufgaben'], 62)
        self.assertFalse(ergebnis['freigabe'])

    def test_doppeltes_kapitel(self):
        self.veraendere(ab.A, lambda a: a[0].update(bezug=a[1]['bezug']))

    def test_selbstversuch_fehlt(self):
        self.veraendere(ab.D+'ersatz-v2.json', lambda a: a['karten'][0]['varianten'].pop())

    def test_ungueltiges_blatt(self):
        self.veraendere(ab.D+'ersatz-v2.json', lambda a: a['karten'][0]['BE'].update(pdfSeite=9999))

    def test_vertauschte_sprachprofile(self):
        def tauschen(a):
            kapitel = next(x for x in a['aufgaben'] if x['id'] == 'englisch-3-praxis-v1')
            kapitel['LU'], kapitel['BE'] = kapitel['BE'], kapitel['LU']
        self.veraendere(ab.D+'primarstufe/kapitel.json', tauschen)

    def test_thema_als_stufe(self):
        self.veraendere(ab.D+'bne-zusatz-lernziele.json',
                        lambda a: a['anwendungen'][2].update(art='Teilbezug', LU='NMG.2.2.e'))

    def test_falscher_index(self):
        self.veraendere(ab.A, lambda a: a[0].update(richtig=len(a[0]['antworten'])))

    def test_leere_transferhilfe(self):
        self.veraendere(ab.A, lambda a: a[-1].update(probe='   '))


if __name__ == '__main__':
    unittest.main()
