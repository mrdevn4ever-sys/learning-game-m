"""Offene Struktur- und Zuordnungsprüfung. Keine fachliche Abnahme."""
import json
import re
import sys
import textwrap
from collections import Counter
from pathlib import Path


def eindeutig(paare):
    if len(dict(paare)) != len(paare):
        raise ValueError("Doppelte Kennung")
    return dict(paare)


def prüfen(katalog, inhalte):
    if set(inhalte) != set(katalog) or len(inhalte) != 108:
        raise ValueError("Andere Auswahl")
    for kennung, eintrag in inhalte.items():
        if type(eintrag) is not list or len(eintrag) != 5 or len(set(eintrag)) != 5:
            raise ValueError(kennung)
        for feld, grenze in zip(eintrag, (210, 100, 100, 130, 240), strict=True):
            if not isinstance(feld, str) or not 5 <= len(feld) <= grenze or feld != feld.strip():
                raise ValueError(kennung)
        if not eintrag[0].endswith("?") or eintrag[0] in katalog[kennung]:
            raise ValueError(kennung)
    if any(len({r[i] for r in inhalte.values()}) != 108 for i in range(5)):
        raise ValueError("Doppelte Texte")



def zahlenprobe(inhalte):
    """Getrennte Rechnung für ausgewählte Zahlen und Formulierungen."""
    def daten(name):
        return [list(map(int, re.findall(r"[0-9]+", z))) for z in inhalte[name]]

    def muss(bedingung):
        if not bedingung:
            raise ValueError("Zahlen in der Forscheraufgabe stimmen nicht überein")

    _, (r, s, b, t), _, _, ergebnis = daten("nmg-4-magnetprobe-forschen-v1")
    muss(r == b and r - s > b - t > 0 and ergebnis == [r - s, b - t])
    (a, b), (umzug,), (wohnort,), _, werte = daten("nmg-4-zeitband-forschen-v1")
    muss(a < umzug < b < wohnort and werte == [umzug, wohnort])
    (a, la, b, lb), wahl, _, _, ergebnis = daten("informatik-6-plakatprobe-forschen-v1")
    muss(a * lb != b * la and b * la % a == 0 and a % la == 0)
    muss(wahl == [b, a, b * la // a] and ergebnis == [a // la, b * la // a, b])
    grenzen, (test,), (falsch,), _, _ = daten("informatik-6-paketband-forschen-v1")
    muss(len(grenzen) == 3 and set(grenzen) == {test} and falsch > test)
    (alt, neu), rechnung, _, _, wortlaut = daten("spur-2-4-v1")
    muss(alt > neu > 0 and rechnung == [alt, neu, alt - neu] and wortlaut == [alt - neu, neu])
    (a, b, c, d), wahl, _, _, _ = daten("spur-3-5-v1")
    muss(b - a > d - c > 0 and wahl == [a, b - a, c, d - c])
    (a, b, c, d), werte, _, _, summen = daten("spur-3-6-v1")
    muss(werte == [a + 2*b, c + 2*d] and werte[0] < werte[1] and summen == [a, b, b, c, d, d])
    _, (a, b), _, _, werte = daten("spur-5-3-v1")
    muss(a > b > 0 and werte == [a, b])
    _, (a, b), _, _, werte = daten("spur-5-4-v1")
    muss(b > a and werte == [b - a])
    _, (neu, alt, nach, vor), _, _, ergebnis = daten("spur-5-6-v1")
    muss(alt > neu and nach > vor and ergebnis == [alt - neu, nach - vor])
    _, (a, b, c, d), _, _, werte = daten("spur-6-5-v1")
    muss(a < c and b - d == 1 and werte == [a, c])
    _, (a, b, c, d), (mehr,), _, (rest,) = daten("spur-6-6-v1")
    muss(b - a == d - c == rest and d - b == mehr)
    (stunde, linie), (nr, std, minute), _, _, _ = daten("spur-7-3-v1")
    muss(linie == nr and (stunde - std) * 60 - minute == 8 and "acht Minuten" in inhalte["spur-7-3-v1"][4])
    (bis, start), (ab, h, m), _, _, _ = daten("spur-7-4-v1")
    muss(bis == ab and (start - h) * 60 - m == 15 and "Viertelstunde" in inhalte["spur-7-4-v1"][4])
    (a, b, c, d), (meter, cm), _, _, begründung = daten("spur-8-4-v1")
    muss(a*cm == b*meter and c*cm == d*meter and begründung == [a, b, c, d, meter, d-1])
    (a, b, c, d), _, _, _, werte = daten("spur-9-4-v1")
    muss(b - a == 5 and d - c == 4 and werte == [a, b, c, d])
    muss("fünf Abstände" in inhalte["spur-9-4-v1"][1] and "Blau vier" in inhalte["spur-9-4-v1"][1])
    (punkte,), _, _, _, _ = daten("spur-10-4-v1")
    muss(punkte - 1 == 7 and "sieben richtige" in inhalte["spur-10-4-v1"][1]
         and "sieben Punkte" in inhalte["spur-10-4-v1"][4])
    frage, gut, andere, _, _ = inhalte["spur-11-5-v1"]
    muss("sechs Kannen" in frage and "drei gleich grosse Beete" in frage and "zwei Kannen" in andere)
    ausdruck = {"eine": 1, "zwei": 2, "drei": 3}
    mengen = [ausdruck[w] for w in re.findall(r"\w+", gut) if w in ausdruck]
    muss(mengen == [3, 2, 1] and sum(mengen) == 6)


def papier(daten, register):
    if len(daten) != 108 or len(register) != 216:
        raise ValueError("Anzahl der Papieraufträge")
    nummern = {f"{k}.{n:02d}" for k in range(1, 7) for n in range(1, 19)}
    for k, nr, klasse, titel, kanton, code in register:
        zeile = daten.get(k)
        if not isinstance(zeile, list) or len(zeile) != 6:
            raise ValueError("Felder des Papierauftrags")
        if zeile[:3] != [nr, code, titel] or nr.split(".")[0] != klasse:
            raise ValueError("Nummer, Stufe oder Titel im Begleitheft")
        if not all(type(w) is str and w.strip() == w and w for w in zeile):
            raise ValueError("Leeres Feld")
        if not all(25 <= len(w) <= n for w, n in zip(zeile[3:], [180, 130, 180], strict=True)):
            raise ValueError("Textlänge im Begleitheft")
        if not zeile[4].endswith("?") or len(set(zeile)) != 6:
            raise ValueError("Rückfrage zur Arbeit")
    if set((kanton, nr) for _, nr, _, _, kanton, _ in register) != {
        (kanton, nr) for kanton in ("LU", "BE") for nr in nummern
    }:
        raise ValueError("Kanton oder Aufgabe fehlt")
    if not all(len({w[i] for w in daten.values()}) == 108 for i in range(6)):
        raise ValueError("Wiederholter Inhalt")
    if {r[0] for r in register} != set(daten):
        raise ValueError("Andere Ausgangsfälle")


def papierproben(root, swift, katalog):
    register = []
    tsv = (root / "docs/lehrplan/forschertransfer.tsv").read_text("utf-8").splitlines()
    for zeile in tsv[1:]:
        nr, stufe, titel, ort, code, k, *_ = zeile.split("\t")
        register.append((k, nr, stufe, titel, ort, code))
    _, rest = swift.split('let papier = #"""')
    roh, _ = rest.split('"""#')
    daten = json.loads(textwrap.dedent(roh), object_pairs_hook=eindeutig)
    if set(daten) != set(katalog):
        raise ValueError("Andere Papieraufträge als Fälle")
    papier(daten, register)
    abgewiesen = 0
    for k, t in daten.items():
        for fehler in [["0.00", *t[1:]], [t[0], "fremd", *t[2:]], t[:2] + ["Vertauscht"] + t[3:],
                       t[:3] + ["", *t[4:]], t[:4] + [t[4][:-1], t[5]], t[:5] + [t[3]]]:
            try:
                papier({**daten, k: fehler}, register)
            except ValueError:
                abgewiesen += 1
            else:
                raise ValueError("Fehler im Papierauftrag blieb unbemerkt")
    print("PAPIERAUFTRAG-V1", len(daten), len(register), abgewiesen)


def haupt(root):
    ordner = root / "produkt/inhalte/lernreise"
    katalog = {}
    klassen = Counter()
    for name in ["forschen", "forscher-umwelt", "forscher-alltag", "forscher-miteinander"]:
        block = json.loads((ordner / (name + "-v1.json")).read_text("utf-8"), object_pairs_hook=eindeutig)
        zeilen = block["familien"] if name == "forschen" else block
        if len(zeilen) != (36 if name == "forschen" else 24):
            raise ValueError(name)
        for f in zeilen:
            if f["id"] in katalog:
                raise ValueError("Doppelter Ausgangsfall")
            katalog[f["id"]] = [f["frage"], f["folgefrage"]]
            klassen[f["klasse"]] += 1
    if klassen != Counter({k: 18 for k in range(1, 7)}):
        raise ValueError("Stufe")
    swift = (root / "produkt/Packages/Sources/TaskEngine/Forscherfall.swift").read_text("utf-8")
    _, teil = swift.split('let text = #"""')
    roh, _ = teil.split('"""#', 1)
    papierproben(root, swift, katalog)
    daten = json.loads(textwrap.dedent(roh), object_pairs_hook=eindeutig)
    prüfen(katalog, daten)
    zahlenprobe(daten)
    print("FORSCHERZAHLEN-V1 18")
    abgewiesen = 0
    for name, r in daten.items():
        for fehler in [r[:-1], [r[0], r[1], r[1], *r[3:]], [katalog[name][1], *r[1:]],
                       r[:3] + ["", r[4]], r[:4] + ["A" * 241], ["Ohne Fragezeichen", *r[1:]]]:
            try:
                prüfen(katalog, {**daten, name: fehler})
            except ValueError:
                abgewiesen += 1
            else:
                raise ValueError("Gegenprobe übersehen")
    print("FORSCHERBELEGE-V1", len(daten), *[klassen[k] for k in range(1, 7)], abgewiesen)


if __name__ == "__main__":
    haupt(Path(sys.argv[1]))
