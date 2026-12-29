"""Kontrollfragen, Hilfen und Rückmeldungen der 36 Fachhefte prüfen."""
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

    gruppen = [
        ('BG', 'Bildnerisches Gestalten', [16, 15, 14, 14, 10, 9], 'Bildhilfen'),
        ('TTG', 'Textiles und Technisches Gestalten', [14, 15, 9, 12, 8, 6], 'Werkhilfen'),
        ('BS', 'Bewegung und Sport', [35, 35, 31, 33, 17, 15], 'Bewegungshilfen'),
        ('NMG', 'Natur, Mensch, Gesellschaft', [61, 62, 52, 51, 66, 59], 'Naturhilfen'),
        ('MI', 'Medien und Informatik', [6, 6, 3, 4, 14, 8], 'Medienhilfen'),
        ('MU', 'Musik', [28, 29, 19, 18, 17, 17], 'Musikhilfen')
    ]
    präfixe = tuple(p + '.' for p, *_ in gruppen)
    sammlungen = [('Gestaltungsinhalt', 1, 3), ('Musikinhalt', 1, 3), ('Naturinhalt', 1, 4),
                  ('Sportinhalt', 1, 3), ('Parallelangebot', 4, 7), ('Zusatzinhalt', 2, 4)]
    stationen = [s for name, start, ende in sammlungen for i in range(start, ende + 1)
                 for s in daten(lesen(name + str(i)))]
    dateien = [f'{name}-{i:02}' for name, n in [('gestalten', 6), ('musik', 6), ('natur', 12),
                                                ('sport', 6)] for i in range(1, n+1)]
    dateien += ['parallel-bewegung', 'parallel-gestalten', 'parallel-medien', 'parallel-natur',
                'zusatz-atelier', 'zusatz-medien', 'zusatz-welt']
    original = [s for name in dateien
                for s in json.loads((app / f'produkt/inhalte/lernreise/{name}-v1.json').read_text(encoding='utf-8'))]
    gleich((len(original), len(stationen)), (828, 828), 'Quelldaten')
    nach_code = {s['code']: s for s in stationen}
    gleich(len(nach_code), 828, 'Eindeutigkeit')
    for s in original:
        t = nach_code[s['code']]
        for feld in ('klasse', 'titel', 'frage', 'antworten', 'richtig', 'warum', 'grenze'):
            gleich(s[feld], t[feld], s['code'] + ' ' + feld)
    gleich(set(nach_code), {s['code'] for s in original}, 'Originale')
    zeilen = lesen('Kontrollfrage').splitlines()
    neu = set()
    for i, zeile in enumerate(zeilen):
        if not zeile.strip().startswith('case ("'):
            continue
        code, alt = json.loads('[' + zeile.split('(', 1)[1].rsplit(')', 1)[0] + ']')
        if code in nach_code:
            gleich(nach_code[code]['frage'], alt, code)
            nach_code[code]['frage'] = json.loads(zeilen[i+1])
            neu.add(code)
    gleich(len(neu), 37, 'Frageänderungen')
    hilfen = []
    for p, _, zahlen, name in gruppen:
        hilfe = daten(lesen(name))
        gleich(len(hilfe), sum(zahlen), name)
        gleich(all(t['code'].startswith(p + '.') for t in hilfe), True, name)
        hilfen.extend(hilfe)
    index = {t['code']: t for t in hilfen}
    gleich((len(hilfen), len(index)), (828, 828), 'Hilfepaare')
    gleich(set(index), set(nach_code), 'Hilfeschlüssel')
    gleich(len({t[k] for t in hilfen for k in ('impuls', 'schritt')}), 1656, 'Hilfetexte')
    for t in hilfen:
        for feld in ('impuls', 'schritt'):
            text = t[feld]
            gleich(bool(text.strip()), True, t['code'])
            gleich(''.join(c for c in text if c in '«»'), '«»' * text.count('«'), t['code'])
        gleich(t['impuls'].endswith('?'), True, t['code'])
    gründe = {}
    zeilen = lesen('Antwortgruende').splitlines()
    for i, z in enumerate(zeilen):
        if z.strip().startswith('"') and z.split('"')[1] in nach_code:
            code = z.split('"')[1]
            gründe[code] = json.loads('[' + ''.join(zeilen[i+1:i+4]).rsplit(')', 1)[0] + ']')
    gleich(len(gründe), 84, 'Zusätzliche Gründe')
    links = {}
    for kanton in ('LU', 'BE'):
        with (app / f'docs/lehrplan/stufen-{kanton}.tsv').open(encoding='utf-8') as f:
            register = [r for r in csv.DictReader(f, delimiter='\t') if r['Stufencode'].startswith(präfixe)]
        gleich(len(register), 828, kanton)
        gleich({r['Stufencode'] for r in register}, set(index), kanton)
        for r in register:
            code = r['Stufencode']
            s = nach_code[code]
            gleich((r['Kanton'], int(r['Stationsklasse']), r['Stationstitel']), (kanton, s['klasse'], s['titel']), code)
            blätter = r['PDF-Blatt'].split()
            link = f"[{kanton} {', '.join(blätter)}]" + f"({r['Quelle']}#page={blätter[0]})"
            links.setdefault(code, []).append(link)
    n = falsch = 0
    alle = [(p, titel, k, a) for p, titel, zahlen, _ in gruppen for k, a in enumerate(zahlen, 7-len(zahlen))]
    verzeichnis = (quelle / 'docs/lehrplan/fachfragen.md').read_text(encoding='utf-8')
    for p, titel, klasse, anzahl in alle:
        name = f'fachfragen-{p.lower()}-{klasse}.md'
        gleich(verzeichnis.count(f'[{anzahl}]' + f'({name})'), 1, name)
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
            ort = f'{p}/{klasse}/{i}'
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
    gleich((n, falsch), (828, 4140), 'Gegenproben')
    print('FACHHILFEN-V1', len(alle), n, len(hilfen)*2, sum(map(len, links.values())), falsch)


if __name__ == '__main__':
    hefte(Path(sys.argv[1]), Path(sys.argv[2]))
