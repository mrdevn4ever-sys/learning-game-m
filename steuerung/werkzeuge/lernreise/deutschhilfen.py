"""Kontrollfragen, Hilfen und Rückmeldungen der sechs Deutschhefte prüfen."""
import csv
import json
from pathlib import Path
import sys


def gleich(ist, soll, ort):
    if ist != soll:
        raise ValueError(ort)


def hefte(quelle, app):
    def lesen(name):
        pfad = app / 'produkt/Packages/Sources/TaskEngine' / (name + '.swift')
        return pfad.read_text(encoding='utf-8')

    def daten(text):
        return json.loads(text.split('#"""', 1)[1].split('"""#', 1)[0])

    def druck(text):
        return text.replace('\n', '<br>')

    stationen = [s for name in ('Deutschinhalt', 'Zusatzinhalt1', 'Parallelangebot2')
                 for s in daten(lesen(name)) if s['code'].startswith('D.')]
    original = [s for name in ('deutsch-verstehen', 'deutsch-sprechen', 'deutsch-schreiben',
                               'zusatz-sprache', 'parallel-deutsch')
                for s in json.loads((app / f'produkt/inhalte/lernreise/{name}-v1.json').read_text(encoding='utf-8'))
                if s['code'].startswith('D.')]
    gleich(len(original), 148, 'Quelldaten')
    gleich(len(stationen), 148, 'Stationen')
    nach_code = {s['code']: s for s in stationen}
    gleich(len(nach_code), 148, 'Eindeutigkeit')
    for s in original:
        t = nach_code[s['code']]
        for feld in ('klasse', 'titel', 'frage', 'antworten', 'richtig', 'warum', 'grenze'):
            gleich(s[feld], t[feld], s['code'] + ' ' + feld)
    gleich(set(nach_code), {s['code'] for s in original}, 'Originale')
    hilfen = daten(lesen('Kontrollfrage').split('static let deutschhilfen =', 1)[1])
    index = {t['code']: t for t in hilfen}
    gleich((len(hilfen), len(index)), (148, 148), 'Hilfepaare')
    gleich(set(index), set(nach_code), 'Hilfeschlüssel')
    gleich(len({t[k] for t in hilfen for k in ('impuls', 'schritt')}), 296, 'Hilfetexte')
    gründe = {}
    zeilen = lesen('Antwortgruende').splitlines()
    for i, z in enumerate(zeilen):
        if z.strip().startswith('"D.'):
            code = z.split('"')[1]
            gründe[code] = json.loads('[' + ''.join(zeilen[i+1:i+4]).rsplit(')', 1)[0] + ']')
    gleich(len(gründe), 33, 'Zusätzliche Gründe')
    links = {}
    for kanton in ('LU', 'BE'):
        with (app / f'docs/lehrplan/stufen-{kanton}.tsv').open(encoding='utf-8') as f:
            register = [r for r in csv.DictReader(f, delimiter='\t') if r['Stufencode'].startswith('D.')]
        gleich(len(register), 148, kanton)
        gleich({r['Stufencode'] for r in register}, set(index), kanton)
        for r in register:
            code = r['Stufencode']
            s = nach_code[code]
            gleich((r['Kanton'], int(r['Stationsklasse']), r['Stationstitel']), (kanton, s['klasse'], s['titel']), code)
            blätter = r['PDF-Blatt'].split()
            link = f"[{kanton} {', '.join(blätter)}]" + f"({r['Quelle']}#page={blätter[0]})"
            links.setdefault(code, []).append(link)
    n = falsch = 0
    for klasse, anzahl in enumerate([35, 30, 22, 20, 21, 20], 1):
        text = (quelle / f'docs/lehrplan/deutschfragen-{klasse}.md').read_text(encoding='utf-8')
        teile = text.split('\n## ')
        gleich(len(teile), 6, 'Abschnitte')
        kopf, aufgaben, tipps, schritte, vergleich, quellen = teile
        gleich(kopf.startswith(f'# Deutsch · {klasse}. Klasse\n'), True, 'Kopf')
        liste = sorted([s for s in stationen if s['klasse'] == klasse], key=lambda s: s['code'])
        gleich((len(liste), aufgaben.count('\n### ')), (anzahl, anzahl), 'Klasse')
        erwartung = [[], [], [], [], []]
        for nr, s in enumerate(liste, 1):
            code = s['code']
            t = index[code]
            for feld in ('frage', 'antworten', 'richtig'):
                gleich(t[feld], s[feld], code)
            antwort = s['antworten'][s['richtig']]
            frage, wortlaut, grund = gründe.get(code, (s['frage'], antwort, s['warum']))
            gleich((frage, wortlaut), (s['frage'], antwort), code)
            a, b = map(druck, s['antworten'])
            buchstabe = 'AB'[s['richtig']]
            zeile = f"| {nr:02} | {code} · {s['titel']} | " + " | ".join(links[code]) + " |"
            erwartung[0].append(f"### Aufgabe {nr:02}\n\n{druck(frage)}\n\n**A**  {a}\n\n**B**  {b}")
            erwartung[1].append(f"**{nr:02}**  {t['impuls']}")
            erwartung[2].append(f"**{nr:02}**  {t['schritt']}")
            erwartung[3].append(f"**{nr:02} · {buchstabe}**  {druck(antwort)}\n\n{druck(grund)}")
            erwartung[4].append(zeile)
            n += 1
        for i, abschnitt in enumerate((aufgaben, tipps, schritte, vergleich, quellen)):
            trennzeichen = '\n' if i == 4 else '\n\n'
            soll = trennzeichen.join(erwartung[i])
            ort = f'{klasse}/{i}'
            def prüfen(inhalt):
                if i == 4:
                    zeile = inhalt.split('|---|---|---|---|\n', 1)
                    gleich(len(zeile), 2, ort)
                    rest = zeile[1]
                else:
                    start = '\n\n### ' if i == 0 else '\n\n**'
                    rest = inhalt[inhalt.index(start):]
                gleich(rest.strip(), soll, ort)
            prüfen(abschnitt)
            for stelle in erwartung[i]:
                try:
                    prüfen(abschnitt.replace(stelle, stelle[:-1] + '!', 1) if stelle[-1] != '!'
                           else abschnitt.replace(stelle, stelle[:-1] + '?', 1))
                except ValueError:
                    falsch += 1
                else:
                    raise AssertionError(ort)
    gleich((n, falsch), (148, 740), 'Gegenproben')
    print('DEUTSCHHILFEN-V1', 6, n, len(hilfen)*2, sum(map(len, links.values())), falsch)


if __name__ == '__main__':
    hefte(Path(sys.argv[1]), Path(sys.argv[2]))
