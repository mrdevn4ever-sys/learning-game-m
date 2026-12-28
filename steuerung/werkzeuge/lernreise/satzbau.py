"""Ordnet alle Satzpaare ihren Wortkarten zu, ohne den Kompetenznachweis vorwegzunehmen."""
import csv
import json
import sys
from pathlib import Path

ZIEL = Path(__file__).resolve().parents[3] / 'docs/lehrplan/satzbau.tsv'
KOPF = ["Kanton","Profil","Klasse","Stufencode der Wortkarte","Station","Ausdruck","Bedeutung","Erstes Beispiel","Zweites Beispiel","Eigener Auftrag","Thema der Ausgangsstation","Ausgabe","PDF-Blatt","Quelle"]


def prüfen(root):
    katalog = root / 'produkt/inhalte/lernreise'
    docs = root / 'docs/lehrplan'

    def lesen(p):
        return json.loads(p.read_text(encoding='utf-8'))

    def index(daten):
        result = {d['code']: d for d in daten}
        if len(daten) != 248 or len(result) != len(daten):
            raise ValueError('Fehlende oder doppelte Kennung')
        return result

    profile = ['fs1e', 'fs1f', 'fs2e', 'fs2f']
    karten = ['sprache-'+p for p in profile] + ['zusatz-sprache', 'parallel-fremd']
    alt = index([s for k in karten for s in lesen(katalog / f'{k}-v1.json') if s['code'].startswith('FS')])
    neu = index([s for p in profile for s in lesen(katalog / f'satzbau-{p}-v1.json')])
    register = lesen(docs / 'primarstufe/FS.json')['eintraege']
    tabelle = [KOPF]
    verarbeitet = set()
    for kanton, angebote in [('LU', ('FS1E', 'FS2F')), ('BE', ('FS1F', 'FS2E'))]:
        with (docs / f'stufen-{kanton}.tsv').open(encoding='utf-8') as f:
            zeilen = [z for z in csv.DictReader(f, delimiter='\t') if z['Stufencode'].startswith('FS')]
        if len(zeilen) != 124:
            raise ValueError(kanton)
        for z in zeilen:
            code = z['Stufencode']
            if code in verarbeitet or z['Kanton'] != kanton or code[:4] not in angebote:
                raise ValueError((kanton, code))
            verarbeitet.add(code)
            a, b = alt[code], neu[code]
            basis, stufe = code.rsplit('.', 1)
            quelle, = [q for q in register if q['kanton'] == kanton and q['code'] == basis]
            seite = ' '.join(str(x) for x in quelle['seiten'])
            if (stufe not in quelle['stufen2'] or z['Station'] != f'station-{code}-v1'
                    or z['Stationsklasse'] != str(a['klasse']) or z['Stationstitel'] != a['titel']
                    or z['PDF-Blatt'] != seite or z['Quelle'] != quelle['url']
                    or z['Ausgabe'] != quelle['ausgabe'] or z['Aufbau'] != quelle['thema']):
                raise ValueError((kanton, 'Quelle oder Wortkarte weicht ab', code))
            tabelle.append([kanton, code[:4], str(a['klasse']), code, a['titel'], a['wort'], a['sinn'],
                            b['erst'].replace('|', ' '), b['dann'].replace('|', ' '), b['frage'],
                            quelle['thema'], quelle['ausgabe'], seite, quelle['url']])
    if verarbeitet != set(alt) or verarbeitet != set(neu):
        raise ValueError('Auslassung')
    if any(not feld or any(x in feld for x in '\n\r\t') or feld[0] in '+-=@'
           for zeile in tabelle for feld in zeile):
        raise ValueError('Unzulässiges Tabellenfeld')
    return ''.join('\t'.join(z) + '\n' for z in tabelle)


if __name__ == '__main__':
    inhalt = prüfen(Path(sys.argv[1]))
    if len(sys.argv) == 3 and sys.argv[2] == '--pruefen':
        if ZIEL.read_bytes() != inhalt.encode('utf-8'):
            raise SystemExit('Die geprüfte Tabelle weicht ab')
        print('248 Wortkarten, 496 Satzbeispiele und 248 Fundstellen abgeglichen')
    else:
        sys.stdout.write(inhalt)
