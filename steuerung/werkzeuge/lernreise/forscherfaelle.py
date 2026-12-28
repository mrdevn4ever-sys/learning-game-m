"""Erstellt den überprüfbaren Teilbezug der 72 Fälle auf beide NMG-Register."""
import csv
import json
from pathlib import Path
import sys

ZIEL = Path(__file__).resolve().parents[3] / 'docs/lehrplan/forscherfaelle.tsv'
KOPF = ["Kanton","Klasse","Bereich","Stufencode","Fall","Titel","Lernziel","Station","Stationstitel","Eigener Auftrag","Grenze des Falls","Aufbau","Ausgabe","PDF-Blatt","Quelle"]


def tabelle(root):
    kat = root / 'produkt/inhalte/lernreise'
    plan = root / 'docs/lehrplan'

    def lesen(p):
        return json.loads(p.read_text(encoding='utf-8'))

    def index(werte, key):
        feld = {w[key]: w for w in werte}
        if len(feld) != len(werte):
            raise ValueError('Doppelte Kennung ' + key)
        return feld

    stationen = index([t for n in range(1, 13) for t in lesen(kat / f'natur-{n:02}-v1.json')], 'code')
    teile = ['umwelt', 'alltag', 'miteinander']
    auswahl = [t for name in teile for t in lesen(kat / f'forscher-{name}-v1.json')]
    fälle = index(auswahl, 'id')
    if len(index(auswahl, 'code')) != 72:
        raise ValueError('72 verschiedene Stufen erwartet')
    if len({stationen[t['code']]['wechsel'] for t in auswahl}) != 72:
        raise ValueError('Eigener Auftrag doppelt')
    register = lesen(plan / 'primarstufe/NMG.json')['eintraege']
    daten = [KOPF]
    for kanton in ('LU', 'BE'):
        with (plan / f'stufen-{kanton}.tsv').open(encoding='utf-8') as datei:
            nachweis = index([r for r in csv.DictReader(datei, delimiter='\t')
                              if r['Stufencode'].startswith('NMG.')], 'Stufencode')
        for nr in range(1, 13):
            for klasse in range(1, 7):
                fall = fälle[f'spur-{nr}-{klasse}-v1']
                code = fall['code']
                station, r = stationen[code], nachweis[code]
                zyklus = 'stufen1' if klasse <= 2 else 'stufen2'
                quellen = [q for q in register if q['kanton'] == kanton and
                           any(code == q['code'] + '.' + str(q.get('strang', '')) + stufe
                               for stufe in q[zyklus])]
                if (len(quellen) != 1 or not code.startswith(f'NMG.{nr}.')
                        or klasse != fall['klasse'] or klasse != station['klasse']
                        or str(klasse) != r['Stationsklasse'] or r['Kanton'] != kanton
                        or r['Station'] != f'station-{code}-v1' or r['Stationstitel'] != station['titel']):
                    raise ValueError(kanton + ' ' + code + ' Zuordnung')
                q = quellen[0]
                if ((q['thema'], q['url'], q['ausgabe'], ' '.join(map(str, q['seiten']))) !=
                        (r['Aufbau'], r['Quelle'], r['Ausgabe'], r['PDF-Blatt'])):
                    raise ValueError(kanton + ' ' + code + ' Fundstelle')
                daten.append([kanton, str(klasse), f'NMG.{nr}', code, fall['id'], fall['titel'],
                              fall['ziel'], r['Station'], r['Stationstitel'], station['wechsel'],
                              fall['grenze'], r['Aufbau'], r['Ausgabe'], r['PDF-Blatt'], r['Quelle']])
    if any(not wert.strip() or any(c in wert for c in '\r\n\t') for zeile in daten for wert in zeile):
        raise ValueError('Leeres oder mehrzeiliges Feld')
    return ''.join('\t'.join(zeile) + '\n' for zeile in daten).encode('utf-8')


if __name__ == '__main__':
    if len(sys.argv) != 3 or sys.argv[2] not in ('--pruefen', '--schreiben'):
        sys.exit('forscherfaelle.py PROJEKT (--pruefen | --schreiben)')
    neu = tabelle(Path(sys.argv[1]))
    if sys.argv[2] == '--schreiben':
        ZIEL.write_bytes(neu)
    elif ZIEL.read_bytes() != neu:
        sys.exit('Forscherfälle stimmen nicht mit der Tabelle überein')
    else:
        print('72 Forscherfälle, 144 Fundstellen und 72 eigene Aufgaben abgeglichen')
