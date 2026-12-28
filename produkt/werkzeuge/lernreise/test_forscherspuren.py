"""Offene Materialprüfungen für die zusätzlichen Forscherfälle in NMG."""
from collections import Counter
import csv
import json
from pathlib import Path
import re
import unittest


P = Path(__file__).resolve().parents[2]
KATALOG = P / 'inhalte/lernreise'
QUELLE = P / 'Packages/Sources/TaskEngine'
PLAN = P.parent / 'docs/lehrplan'
TEILE = ('umwelt', 'alltag', 'miteinander')
WAHL = [('vermutungen', 'passend'), ('gruende', 'grund'), ('folgeideen', 'folgeindex')]
TEXT = set('id code titel ziel vorwissen einstieg frage beobachtung hilfe darstellung erklaerung folgefrage folgegrund grenze'.split())


def eindeutig(paare):
    obj = dict(paare)
    if len(obj) != len(paare):
        raise ValueError('Schlüssel doppelt')
    return obj


def lesen(p):
    return json.loads(p.read_text(encoding='utf-8'), object_pairs_hook=eindeutig)


def gültig(f):
    def text(t):
        return isinstance(t, str) and t and t.strip() == t and not any(c in t for c in '\n\r\t')
    if set(f) != TEXT | {'klasse'} | {k for paar in WAHL for k in paar} or not all(text(f[k]) for k in TEXT):
        raise ValueError('Felder')
    match = re.fullmatch(r'NMG\.([1-9]|1[0-2])\.\d+\.[12]?[a-z]', f['code'])
    if (not match or type(f['klasse']) is not int or not 1 <= f['klasse'] <= 6
            or f['id'] != f"spur-{match[1]}-{f['klasse']}-v1"):
        raise ValueError('Kennung')
    for k, i in WAHL:
        werte = f[k]
        if (not isinstance(werte, list) or len(werte) != 3 or not all(text(t) for t in werte)
                or len({t.casefold().strip(' .!?') for t in werte}) != 3
                or type(f[i]) is not int or not 0 <= f[i] < 3):
            raise ValueError(k)
    if len({f[k] for k in ('hilfe', 'darstellung', 'erklaerung', 'folgegrund')}) != 4:
        raise ValueError('Hilfen')
    if f['frage'] == f['folgefrage'] or f['beobachtung'] in f['einstieg']:
        raise ValueError('Aufdecken')


class Forscherspuren(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.teile = {k: lesen(KATALOG / f'forscher-{k}-v1.json') for k in TEILE}
        cls.neu = [f for teil in cls.teile.values() for f in teil]
        cls.bisher = lesen(KATALOG / 'forschen-v1.json')['familien']
        cls.natur = [f for k in range(1, 13) for f in lesen(KATALOG / f'natur-{k:02}-v1.json')]

    def test_eindeutiges_angebot_ohne_auslassung(self):
        self.assertEqual(len(self.neu), 72)
        self.assertEqual({f['id'] for f in self.neu},
                         {f'spur-{n}-{k}-v1' for k in range(1, 7) for n in range(1, 13)})
        self.assertEqual(len({f['code'] for f in self.neu}), 72)
        for k in ('id', 'folgefrage'):
            self.assertEqual(len({f[k] for f in self.neu+self.bisher}), 108)
        for k in ('titel', 'frage', 'beobachtung', 'erklaerung'):
            self.assertEqual(len({f[k] for f in self.neu}), 72)

    def test_alle_drei_swift_bloecke_entsprechen_der_quelle(self):
        for index, (teil, daten) in enumerate(self.teile.items()):
            self.assertEqual(len(daten), 24)
            self.assertTrue(all((int(f['id'].split('-')[1])-1)//4 == index for f in daten))
            block = (QUELLE / f'Forscher{teil.capitalize()}.swift').read_text(encoding='utf-8')
            fund = re.findall(rf'    static let {teil}V1 = #"""\n(.*?)\n"""#', block, re.S)
            self.assertEqual(len(fund), 1)
            self.assertEqual(json.loads(fund[0], object_pairs_hook=eindeutig), daten)

    def test_felder_und_unterschiedliche_wahlmoeglichkeiten(self):
        for f in self.neu:
            with self.subTest(id=f['id']):
                gültig(f)

    def test_antwortpositionen_pro_teil(self):
        for daten in self.teile.values():
            for _, k in WAHL:
                self.assertEqual(Counter(f[k] for f in daten), {0: 8, 1: 8, 2: 8})
            self.assertEqual(len({tuple(f[k] for _, k in WAHL) for f in daten}), 24)

    def test_beide_register_und_die_eigene_aufgabe(self):
        einträge = lesen(PLAN / 'primarstufe/NMG.json')['eintraege']
        for kanton in ('LU', 'BE'):
            codes = {z['code'] + '.' + z.get('strang', '') + b
                     for z in einträge if z['kanton'] == kanton for b in z['stufen1']+z['stufen2']}
            with (PLAN / f'stufen-{kanton}.tsv').open(encoding='utf-8') as t:
                register = {z['Stufencode']: z for z in csv.DictReader(t, delimiter='\t')}
            for f in self.neu:
                self.assertIn(f['code'], codes)
                station, = [s for s in self.natur if s['code'] == f['code']]
                z = register[f['code']]
                self.assertEqual(z['Kanton'], kanton)
                self.assertEqual(int(z['Stationsklasse']), f['klasse'])
                self.assertEqual(station['klasse'], f['klasse'])
                self.assertEqual(station['titel'], z['Stationstitel'])
                self.assertTrue(station['wechsel'] and station['pruefen'])
                self.assertNotEqual(station['wechsel'], f['folgefrage'])

    def test_fehlerhafte_schluessel_und_doppelte_antworten(self):
        f = self.neu[0]
        for k, i in WAHL:
            for falsch in (-1, 3, True, '1'):
                with self.assertRaises(ValueError):
                    gültig({**f, i: falsch})
            for werte in (f[k][:2], [f[k][0]] * 3, ['', *f[k][1:]]):
                with self.assertRaises(ValueError):
                    gültig({**f, k: werte})

    def test_ungueltige_hilfen_und_verratene_beobachtung(self):
        f = self.neu[0]
        for k, v in [('hilfe', f['darstellung']), ('einstieg', f['beobachtung']),
                     ('folgefrage', f['frage']), ('klasse', True), ('id', 'spur-1-9-v1')]:
            with self.assertRaises(ValueError):
                gültig({**f, k: v})


if __name__ == '__main__':
    unittest.main()
