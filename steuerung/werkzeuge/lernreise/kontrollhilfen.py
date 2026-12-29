"""Vergleich der sechs Rechenhefte mit den beiden Stationsquellen und den Registern."""
import csv
import json
from pathlib import Path
import sys


def prüfen(ist, soll, ort):
    if ist != soll:
        raise ValueError(ort)


def daten(text):
    return json.loads(text.split('#"""')[1].split('"""#')[0])


def blatt(quelle, app):
    pfad = app / 'produkt/Packages/Sources/TaskEngine'
    def lese(name):
        return (pfad / (name + '.swift')).read_text(encoding='utf-8')
    stationen = daten(lese('Stationsinhalt')) + daten(lese('Parallelangebot1'))
    prüfen((len(stationen), len({s['code'] for s in stationen})), (181, 181), 'Stationen')
    hilfen = daten(lese('Kontrollfrage'))
    prüfen((len(hilfen), len({t[x] for t in hilfen for x in ('impuls', 'schritt')})), (181, 362), 'Hilfen')
    index = {t['code']: t for t in hilfen}
    prüfen(set(index), {s['code'] for s in stationen}, 'Kennungen')
    gründe = {}
    zeilen = lese('Antwortgruende').splitlines()
    for i, z in enumerate(zeilen):
        if z.strip().startswith('"MA.'):
            code = z.split('"')[1]
            gründe[code] = json.loads('[' + ''.join(zeilen[i+1:i+4]).rsplit(')', 1)[0] + ']')
    prüfen(len(gründe), 6, 'Angepasste Antworten')
    links = {}
    for kanton in ('LU', 'BE'):
        with (app / f'docs/lehrplan/stufen-{kanton}.tsv').open(encoding='utf-8') as f:
            register = [r for r in csv.DictReader(f, delimiter='\t') if r['Stufencode'].startswith('MA.')]
        prüfen(len(register), 181, kanton)
        for r in register:
            code = r['Stufencode']
            s = next(s for s in stationen if s['code'] == code)
            prüfen((r['Kanton'], int(r['Stationsklasse']), r['Stationstitel']), (kanton, s['klasse'], s['titel']), code)
            blätter = r['PDF-Blatt'].split()
            link = f"[{kanton} {', '.join(blätter)}]" + f"({r['Quelle']}#page={blätter[0]})"
            links.setdefault(code, []).append(link)
    n = fehler = 0
    for klasse, anzahl in enumerate([42, 30, 27, 24, 29, 29], 1):
        text = (quelle / f'docs/lehrplan/mathefragen-{klasse}.md').read_text(encoding='utf-8')
        kopf, aufgaben, tipps, schritte, vergleich, quellen = text.split('\n## ')
        prüfen(kopf.startswith(f'# Mathematik · {klasse}. Klasse\n'), True, 'Kopf')
        liste = sorted([s for s in stationen if s['klasse'] == klasse], key=lambda s: s['code'])
        prüfen((len(liste), aufgaben.count('\n### ')), (anzahl, anzahl), 'Klasse')
        for nr, s in enumerate(liste, 1):
            code = s['code']
            t = index[code]
            for feld in ('frage', 'antworten', 'richtig'):
                prüfen(t[feld], s[feld], code)
            antwort = s['antworten'][s['richtig']]
            frage, wortlaut, grund = gründe.get(code, (s['frage'], antwort, s['warum']))
            prüfen((frage, wortlaut), (s['frage'], antwort), code)
            a, b = s['antworten']
            buchstabe = 'AB'[s['richtig']]
            zeile = f"| {nr:02} | {code} | " + " | ".join(links[code]) + " |"
            teile = [
                (aufgaben, f"### {nr:02} · {s['titel']}\n\n{frage}\n\n**A**  {a}\n\n**B**  {b}"),
                (tipps, f"**{nr:02}**  {t['impuls']}"),
                (schritte, f"**{nr:02}**  {t['schritt']}"),
                (vergleich, f"**{nr:02} · {buchstabe}**  {antwort}\n\n{grund}"),
                (quellen, zeile)]
            for abschnitt, stelle in teile:
                prüfen(abschnitt.count(stelle), 1, code)
                defekt = abschnitt.replace(stelle, stelle[1:], 1)
                try:
                    prüfen(defekt.count(stelle), 1, code)
                except ValueError:
                    fehler += 1
                else:
                    raise AssertionError(code)
            n += 1
    prüfen((n, fehler), (181, 905), 'Gegenproben')
    print('KONTROLLHILFEN-V1', 6, n, len(hilfen)*2, sum(map(len, links.values())), fehler)


if __name__ == '__main__':
    blatt(Path(sys.argv[1]), Path(sys.argv[2]))
