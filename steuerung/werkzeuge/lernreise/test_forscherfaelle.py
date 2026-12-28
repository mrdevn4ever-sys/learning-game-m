"""Gegenproben arbeiten nur mit Kopien der für den Abgleich benötigten Dateien."""
import json
import os
from pathlib import Path
from shutil import copyfile
import tempfile
import unittest

from forscherfaelle import tabelle, ZIEL


class Zuordnung(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.pfad = Path(temp.name)
        quelle = Path(os.environ['CHNOBEL_AUFTRAG'])
        self.plan = self.pfad / 'docs/lehrplan'
        self.kat = self.pfad / 'produkt/inhalte/lernreise'
        self.register = self.plan / 'primarstufe/NMG.json'
        self.fälle = self.kat / 'forscher-umwelt-v1.json'
        self.kat.mkdir(parents=True)
        self.register.parent.mkdir(parents=True)
        dateien = [self.register, self.plan / 'stufen-LU.tsv', self.plan / 'stufen-BE.tsv']
        dateien.extend(self.kat / f'natur-{n:02}-v1.json' for n in range(1, 13))
        dateien.extend(self.kat / f'forscher-{name}-v1.json' for name in ('umwelt', 'alltag', 'miteinander'))
        for p in dateien:
            copyfile(quelle / p.relative_to(self.pfad), p)
        self.assertEqual(tabelle(self.pfad), ZIEL.read_bytes())

    def manipulieren(self, pfad, änderung):
        daten = json.loads(pfad.read_text(encoding='utf-8'))
        änderung(daten)
        pfad.write_text(json.dumps(daten, ensure_ascii=False), encoding='utf-8')

    def test_blatt_des_anderen_kantons(self):
        def tauschen(obj):
            aufbau = {r['kanton']: r for r in obj['eintraege'] if r['code'] == 'NMG.1.6'}
            aufbau['BE']['seiten'] = aufbau['LU']['seiten']
        self.manipulieren(self.register, tauschen)
        with self.assertRaisesRegex(ValueError, 'BE NMG.1.6.a Fundstelle'):
            tabelle(self.pfad)

    def test_stufe_nur_im_falschen_zyklus(self):
        def verschieben(obj):
            q, = [v for v in obj['eintraege'] if v['code'] == 'NMG.1.6' and v['kanton'] == 'LU']
            q['stufen1'].remove('a')
            q['stufen2'].append('a')
        self.manipulieren(self.register, verschieben)
        with self.assertRaisesRegex(ValueError, 'LU NMG.1.6.a Zuordnung'):
            tabelle(self.pfad)

    def test_doppelte_fallkennung(self):
        self.manipulieren(self.fälle, lambda t: t.append(t[0]))
        with self.assertRaisesRegex(ValueError, 'Doppelte Kennung id'):
            tabelle(self.pfad)

    def test_station_in_anderer_klasse(self):
        def ändern(daten):
            next(t for t in daten if t['code'] == 'NMG.1.6.a')['klasse'] = 2
        self.manipulieren(self.kat / 'natur-01-v1.json', ändern)
        with self.assertRaisesRegex(ValueError, 'LU NMG.1.6.a Zuordnung'):
            tabelle(self.pfad)

    def test_falsche_fassung_des_eigenen_auftrags(self):
        def ändern(daten):
            next(t for t in daten if t['code'] == 'NMG.1.6.a')['wechsel'] += ' Abweichung'
        self.manipulieren(self.kat / 'natur-01-v1.json', ändern)
        self.assertNotEqual(tabelle(self.pfad), ZIEL.read_bytes())

    def test_grenze_darf_nicht_leer_sein(self):
        self.manipulieren(self.fälle, lambda t: t[0].update(grenze=' '))
        with self.assertRaisesRegex(ValueError, 'Leeres'):
            tabelle(self.pfad)


if __name__ == '__main__':
    unittest.main()
