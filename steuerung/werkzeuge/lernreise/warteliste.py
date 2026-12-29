"""Liest die öffentlichen iPad-Diagnosen vor einem weiteren Zusatzlauf.

Kein Start, keine Freigabe und kein Abbruch. Aufträge in einer GitHub-Gruppe
können bereits warten, obwohl ihre Jobliste noch leer ist. Umgekehrt kann
ein Lauf mit Status queued einzelne laufende Mac-Jobs enthalten.
"""
from collections import Counter
import json
import re
import subprocess
import sys

BASIS = 'repos/mrdevn4ever-sys/learning-game-m/actions/'
OFFEN = ('requested', 'waiting', 'pending', 'queued', 'in_progress')


def github(pfad):
    daten = subprocess.check_output(['gh', 'api', '--method', 'GET', BASIS + pfad])
    return json.loads(daten)


def einträge(antwort, name):
    zeilen = antwort[name]
    if not isinstance(zeilen, list) or len(zeilen) != antwort['total_count']:
        raise ValueError('Antwort unvollständig')
    return zeilen


def liste(holen):
    läufe = {}
    for status in OFFEN:
        for r in einträge(holen(f'runs?status={status}&per_page=100'), 'workflow_runs'):
            if not str(r['head_branch']).startswith('ci/ipad-'):
                continue
            n = r['id']
            if (type(n) is not int or n <= 0 or n in läufe or r['status'] != status
                    or not re.fullmatch('[0-9a-f]{40}', r['head_sha'])):
                raise ValueError('Lauf wechselte oder ist unklar')
            läufe[n] = r['head_branch'], status, r['head_sha'], r['run_attempt']
    return läufe


def auskunft(holen):
    läufe = liste(holen)
    jobs = set()
    werte = Counter()
    aktiv = []
    for n, (zweig, status, sha, versuch) in sorted(läufe.items()):
        unterlagen = einträge(holen(f'runs/{n}/jobs?per_page=100'), 'jobs')
        if not unterlagen:
            werte['ohneJobs'] += 1
        for j in unterlagen:
            if (j['run_id'], j['head_sha'], j['run_attempt']) != (n, sha, versuch):
                raise ValueError('Anderer Stand oder Versuch')
            if j['id'] in jobs or j['status'] not in (*OFFEN, 'completed'):
                raise ValueError('Job doppelt oder Status unklar')
            jobs.add(j['id'])
            if j['status'] != 'completed' and any(x.startswith('macos-') for x in j['labels']):
                werte[j['status']] += 1
                if j['status'] == 'in_progress':
                    aktiv.append(j['id'])
    if läufe != liste(holen):
        raise ValueError('Läufe während der Abfrage verändert')
    return dict(läufe=sorted(läufe), aktiveMacJobs=aktiv, anzahl=dict(werte),
                hinweis='Diagnosen bündeln' if läufe else 'Keine offene iPad-Diagnose gesehen')


if __name__ == '__main__':
    try:
        stand = auskunft(github)
    except (OSError, subprocess.CalledProcessError, ValueError, TypeError, KeyError, AttributeError):
        sys.exit('Unklare Momentaufnahme. Keine verlässliche Auskunft.')
    print(json.dumps(stand, ensure_ascii=False, sort_keys=True))
