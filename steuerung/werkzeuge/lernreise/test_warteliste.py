"""Prüft die Anzeige auch ohne Netz. Keine Aufträge oder Schreibrechte nötig."""
from copy import deepcopy
import json
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parent))
from warteliste import auskunft, OFFEN


def nachbild(einträge):
    daten = {}
    for status in OFFEN:
        liste = [dict(id=r['id'], head_branch=r['ref'], head_sha=r['sha'],
                      status=status, run_attempt=r['versuch'])
                 for r in einträge if r['status'] == status]
        daten[f'runs?status={status}&per_page=100'] = dict(total_count=len(liste), workflow_runs=liste)
    for r in einträge:
        jobs = [dict(id=j['id'], run_id=r['id'], head_sha=r['sha'], run_attempt=r['versuch'],
                     status=j['status'], labels=j['system']) for j in r['jobs']]
        daten[f"runs/{r['id']}/jobs?per_page=100"] = dict(total_count=r['anzahl'], jobs=jobs)
    return daten


class Warteprobe(unittest.TestCase):
    def setUp(self):
        self.auftrag = dict(id=31, ref='ci/ipad-probe', sha='a'*40, status='queued', versuch=1, anzahl=2,
                             jobs=[dict(id=8, status='in_progress', system=['macos-26']),
                                   dict(id=9, status='queued', system=['macos-15-intel'])])
        self.daten = nachbild([self.auftrag])
        self.pfad = 'runs/31/jobs?per_page=100'

    def test_leer(self):
        self.assertEqual(auskunft(nachbild([]).__getitem__)['läufe'], [])

    def test_keine_schritte_ist_auch_offen(self):
        for status in OFFEN:
            daten = nachbild([dict(self.auftrag, status=status, jobs=[], anzahl=0)])
            info = auskunft(daten.__getitem__)
            self.assertEqual((info['läufe'], info['anzahl']), ([31], {'ohneJobs': 1}))

    def test_lauf_und_job_sind_verschieden(self):
        info = auskunft(self.daten.__getitem__)
        self.assertEqual(info['aktiveMacJobs'], [8])
        self.assertEqual(info['anzahl'], {'queued': 1, 'in_progress': 1})

    def test_keine_weiteren_auftraege(self):
        def lesen(pfad):
            self.assertFalse(pfad.endswith('jobs?per_page=100'))
            return daten[pfad]
        daten = nachbild([dict(self.auftrag, ref='ci/lernheft-test')])
        self.assertEqual(auskunft(lesen)['läufe'], [])

    def test_gekuerzte_antwort(self):
        for p in (self.pfad, 'runs?status=pending&per_page=100'):
            daten = deepcopy(self.daten)
            daten[p]['total_count'] += 1
            self.assertRaises(ValueError, auskunft, daten.__getitem__)

    def test_andere_quelle_oder_doppelter_job(self):
        for feld, wert in [('id', 9), ('run_attempt', 2), ('run_id', 32),
                           ('head_sha', 'c'*40), ('status', 'unbekannt')]:
            daten = deepcopy(self.daten)
            daten[self.pfad]['jobs'][0][feld] = wert
            self.assertRaises(ValueError, auskunft, daten.__getitem__)

    def test_wechsel_im_ablauf(self):
        def lesen(pfad):
            if pfad == self.pfad:
                self.daten['runs?status=queued&per_page=100']['workflow_runs'][0]['run_attempt'] = 2
            return self.daten[pfad]
        self.assertRaises(ValueError, auskunft, lesen)


if __name__ == '__main__':
    if len(sys.argv) == 2 and sys.argv[1].endswith('.json'):
        stand = json.loads(Path(sys.argv[1]).read_text(encoding='utf-8'))
        print(json.dumps(auskunft(nachbild(stand['offen']).__getitem__), ensure_ascii=False, sort_keys=True))
    else:
        unittest.main()
