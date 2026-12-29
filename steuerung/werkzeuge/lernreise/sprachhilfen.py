"""Kontrollfragen, Hilfen und Rückmeldungen der zwölf Sprachhefte prüfen."""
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

    stationen = [s for name in ('SprachinhaltE', 'SprachinhaltF', 'Zusatzinhalt1', 'Parallelangebot3')
                 for s in daten(lesen(name)) if s['code'].startswith('FS')]
    original = [s for name in ('sprache-fs1e', 'sprache-fs1f', 'sprache-fs2e', 'sprache-fs2f',
                               'zusatz-sprache', 'parallel-fremd')
                for s in json.loads((app / f'produkt/inhalte/lernreise/{name}-v1.json').read_text(encoding='utf-8'))
                if s['code'].startswith('FS')]
    gleich((len(original), len(stationen)), (248, 248), 'Quelldaten')
    nach_code = {s['code']: s for s in stationen}
    gleich(len(nach_code), 248, 'Eindeutigkeit')
    for s in original:
        t = nach_code[s['code']]
        for feld in ('klasse', 'titel', 'frage', 'antworten', 'richtig', 'warum', 'grenze', 'zielsprache'):
            gleich(s[feld], t[feld], s['code'] + ' ' + feld)
    gleich(set(nach_code), {s['code'] for s in original}, 'Originale')
    kontrollfragen = lesen('Kontrollfrage')
    zeilen = kontrollfragen.splitlines()
    neu = set()
    for i, zeile in enumerate(zeilen):
        if zeile.strip().startswith('case ("FS'):
            code, alt = json.loads('[' + zeile.split('(', 1)[1].rsplit(')', 1)[0] + ']')
            gleich(nach_code[code]['frage'], alt, code)
            nach_code[code]['frage'] = json.loads(zeilen[i+1])
            neu.add(code)
    gleich(neu, {'FS1E.4.B.1.b', 'FS1E.5.F.1.b', 'FS1F.1.C.1.a'}, 'Frageänderungen')
    hilfen = daten(kontrollfragen.split('static let sprachhilfen =', 1)[1])
    index = {t['code']: t for t in hilfen}
    gleich((len(hilfen), len(index)), (248, 248), 'Hilfepaare')
    gleich(set(index), set(nach_code), 'Hilfeschlüssel')
    gleich(len({t[k] for t in hilfen for k in ('impuls', 'schritt')}), 496, 'Hilfetexte')
    for t in hilfen:
        for feld in ('impuls', 'schritt'):
            text = t[feld]
            gleich(bool(text.strip()), True, t['code'])
            gleich(''.join(c for c in text if c in '«»'), '«»' * text.count('«'), t['code'])
        gleich(t['impuls'].endswith('?'), True, t['code'])
    gründe = {}
    zeilen = lesen('Antwortgruende').splitlines()
    for i, z in enumerate(zeilen):
        if z.strip().startswith('"FS'):
            code = z.split('"')[1]
            gründe[code] = json.loads('[' + ''.join(zeilen[i+1:i+4]).rsplit(')', 1)[0] + ']')
    gleich(len(gründe), 39, 'Zusätzliche Gründe')
    links = {}
    for kanton, sprachen in [('LU', ('FS1E.', 'FS2F.')), ('BE', ('FS1F.', 'FS2E.'))]:
        with (app / f'docs/lehrplan/stufen-{kanton}.tsv').open(encoding='utf-8') as f:
            register = [r for r in csv.DictReader(f, delimiter='\t') if r['Stufencode'].startswith('FS')]
        gleich(len(register), 124, kanton)
        gleich({r['Stufencode'] for r in register}, {c for c in index if c.startswith(sprachen)}, kanton)
        for r in register:
            code = r['Stufencode']
            s = nach_code[code]
            gleich((r['Kanton'], int(r['Stationsklasse']), r['Stationstitel']), (kanton, s['klasse'], s['titel']), code)
            blätter = r['PDF-Blatt'].split()
            links[code] = f"[{kanton} {', '.join(blätter)}]" + f"({r['Quelle']}#page={blätter[0]})"
    gleich(set(links), set(index), 'Lehrplan')
    n = falsch = 0
    gruppen = [('FS1E', 'Englisch · Luzern', [21, 21, 8, 12]),
               ('FS2F', 'Französisch · Luzern', [36, 26]),
               ('FS1F', 'Französisch · Bern (deutschsprachig)', [20, 22, 10, 10]),
               ('FS2E', 'Englisch · Bern (deutschsprachig)', [34, 28])]
    alle = [(p, titel, k, a) for p, titel, zahlen in gruppen for k, a in enumerate(zahlen, 7-len(zahlen))]
    verzeichnis = (quelle / 'docs/lehrplan/sprachfragen.md').read_text(encoding='utf-8')
    for p, titel, klasse, anzahl in alle:
        name = f'sprachfragen-{p.lower()}-{klasse}.md'
        gleich(verzeichnis.count(f'[{klasse}. Klasse · {anzahl} Fragen]' + f'({name})'), 1, name)
        text = (quelle / 'docs/lehrplan' / name).read_text(encoding='utf-8')
        teile = text.split('\n## ')
        gleich(len(teile), 6, 'Abschnitte')
        kopf, aufgaben, tipps, schritte, vergleich, quellen = teile
        gleich(kopf.startswith(f'# {titel} · {klasse}. Klasse\n'), True, 'Kopf')
        liste = sorted([s for s in stationen if s['klasse'] == klasse and s['code'].startswith(p + '.')],
                       key=lambda s: s['code'])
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
            zeile = f"| {nr:02} | {code} · {s['titel']} | " + links[code] + " |"
            erwartung[0].append(f"### Aufgabe {nr:02}\n\n{druck(frage)}\n\n**A**  {a}\n\n**B**  {b}")
            erwartung[1].append(f"**{nr:02}**  {t['impuls']}")
            erwartung[2].append(f"**{nr:02}**  {t['schritt']}")
            erwartung[3].append(f"**{nr:02} · {buchstabe}**  {druck(antwort)}\n\n{druck(grund)}")
            erwartung[4].append(zeile)
            n += 1
        for i, abschnitt in enumerate((aufgaben, tipps, schritte, vergleich, quellen)):
            trennzeichen = '\n' if i == 4 else '\n\n'
            soll = trennzeichen.join(erwartung[i])
            ort = f'{p}/{klasse}/{i}'
            def prüfen(inhalt):
                if i == 4:
                    zeile = inhalt.split('|---|---|---|\n', 1)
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
    gleich((n, falsch), (248, 1240), 'Gegenproben')
    print('SPRACHHILFEN-V1', len(alle), n, len(hilfen)*2, len(links), falsch)


if __name__ == '__main__':
    hefte(Path(sys.argv[1]), Path(sys.argv[2]))
