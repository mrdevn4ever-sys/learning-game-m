"""Bindet die Hilfe an die wirkliche zweite Frage. Kein Urteil über Kinderantworten."""
from itertools import product
import json
from pathlib import Path
import re
import sys


def fordere(gültig, ort):
    if not gültig:
        raise ValueError(ort)


def prüfen(zeilen, fragen, ziele):
    fordere(len(zeilen) == len(fragen) == len(ziele) == 64, "Umfang")
    register = {z["id"]: z for z in ziele}
    daten = {}
    hilfen = set()
    profile = {"LU": set(), "BE": set()}
    for zeile in zeilen:
        spalten = zeile.split("|")
        fordere(len(spalten) == 6, "Felder")
        code, frage, tipp, schritt, beispiel, blick = spalten
        fordere(code in register and code not in daten, code)
        fordere(fragen.get(code) == frage, code)
        fordere(len(set(spalten)) == 6, code)
        for text in spalten[1:]:
            fordere(15 <= len(text) <= 400 and text.strip() == text, code)
            fordere(re.fullmatch(r"(?:[^«»]|«[^«»]+»)+", text), code)
        hilfen.update(spalten[2:])
        daten[code] = beispiel
        fach, klasse, *_ = code.split("-")
        for ort, vorhanden in profile.items():
            fehlt = klasse in ("3", "4") and fach == {"LU": "franzoesisch", "BE": "englisch"}[ort]
            if code == "bne-3-praxis-v1":
                fordere(register[code]["art"] == "thematisch" and register[code][ort] is None, code)
            else:
                fordere(bool(register[code][ort]) != fehlt, code)
            if not fehlt:
                vorhanden.add(code)
    fordere(len(hilfen) == 256 and all(len(x) == 62 for x in profile.values()), "Profile")
    fordere(len(profile["LU"] & profile["BE"]) == 60, "gemeinsame Kapitel")

    # Unabhängig alle Rechtecke bis zur ganzen Zaunlänge aufstellen.
    paare = sorted((x, y) for x, y in product(range(1, 21), repeat=2) if x <= y and 2*x + 2*y == 20)
    garten = daten["mathematik-5-garten-v1"]
    zahlen = [int(s) for s in re.findall(r"\d+", garten)]
    soll = [i for paar in paare for i in paar] + [x*y for x, y in paare] + [6, 4]
    fordere(zahlen == soll and max(paare, key=lambda p: p[0]*p[1]) == (5, 5), "Garten")
    fest = [int(s) for s in re.findall(r"\d+", daten["bne-4-praxis-v1"])]
    fordere(fest == [40, 5, 45, 25, 12, 8, 45] and sum(fest[:2]) == sum(fest[3:6]) == fest[-1], "Fest")
    reihe = [int(s) for s in re.findall(r"\d+", daten["mathematik-6-praxis-v1"])]
    werte = reihe[:4]
    breite = max(werte) - min(werte)
    fordere(sum(werte) == 5*len(werte) == 20 and breite > 14-1, "Mittelwert")
    fordere(reihe[4:] == [20, 5, max(werte), min(werte), breite, 14, 1, 13], "Spannweite")
    fordere(str(62 - 8) in daten["mathematik-2-praxis-v1"], "Entbündeln")
    return len(daten), len(hilfen), sum(map(len, profile.values())), len(paare)


def fallbeispiele(zeilen, fragen):
    zeilen = list(zeilen)
    fordere(zeilen.pop(0).split("\t") == [
        "Aufgabe", "Folgefrage", "Möglicher Beleg", "Gegenbeispiel", "Noch offen"
    ], "Kopfzeile")
    gesehen = set()
    texte = set()
    for zeile in zeilen:
        felder = zeile.split("\t")
        fordere(len(felder) == 5, "Spalten")
        code, frage, *beispiele = felder
        fordere(code not in gesehen and fragen.get(code) == frage, code)
        fordere(all(text.strip() == text and len(text) >= 20 for text in beispiele), code)
        gesehen.add(code)
        texte.update(beispiele)
    fordere(gesehen == fragen.keys() and len(texte) == 192, "Fallbeispiele")
    return len(texte)


def main(root, proben):
    src = root / "produkt/Packages/Sources/TaskEngine"
    roh = (src / "Kapitelfragen.swift").read_text(encoding="utf8").split('"""')[1].strip().splitlines()
    transfer = (src / "Transferaufgabe.swift").read_text(encoding="utf8")
    fragen = dict(re.findall(r'Transferaufgabe\(id: "([^"]+)",.*?weiter: "([^"]+)"', transfer, re.S))
    ziele = json.loads((root / "docs/lehrplan/primarstufe/kapitel.json").read_text(encoding="utf8"))["aufgaben"]
    bne = json.loads((root / "docs/lehrplan/bne-zusatz-lernziele.json").read_text(encoding="utf8"))["anwendungen"]
    fordere(len(ziele) == 58 and len(bne) == 6, "Kapitel und BNE")
    matrix = json.loads((root / "docs/lehrplan/primarstufe/bne_matrix.json").read_text(encoding="utf8"))["eintraege"]
    for z in bne:
        fordere({row["kanton"] for row in matrix if z["id"] in row["ids"]} == {"LU", "BE"}, z["id"])
    ziele.extend(bne)
    stand = prüfen(roh, fragen, ziele)

    def ersetze(alt, neu):
        return [s.replace(alt, neu) for s in roh]

    def tausche(feld):
        a, b = (s.split("|") for s in roh[:2])
        a[feld] = b[feld]
        return ["|".join(a)] + roh[1:]

    fälle = [
        roh[:-1], [roh[0]] + roh[:-1], tausche(0), tausche(1), tausche(2),
        ersetze("25 Quadratmeter", "24 Quadratmeter"),
        ersetze("plus 12 plus 8", "plus 13 plus 8"),
        ersetze("1, 1, 2, 16", "1, 1, 2, 15"),
        ersetze("Es bleiben 54.", "Es bleiben 55."),
        ersetze("«Tisch»", "«Tisch"),
    ]
    for nr, fall in enumerate(fälle):
        try:
            prüfen(fall, fragen, ziele)
        except ValueError:
            continue
        raise RuntimeError(f"Gegenprobe {nr} wurde akzeptiert")
    rows = proben.read_text(encoding="utf8").splitlines()
    anzahl = fallbeispiele(rows, fragen)
    falsch = rows[1].split("\t")
    falsch[1] = rows[2].split("\t")[1]
    testdaten = [
        rows[:-1], rows + [rows[1]], ["Andere Überschrift"] + rows[1:],
        [rows[0], "\t".join(falsch)] + rows[2:], [rows[0], falsch[0]] + rows[2:],
    ]
    for nr, fehler in enumerate(testdaten):
        try:
            fallbeispiele(fehler, fragen)
        except ValueError:
            continue
        raise RuntimeError(f"Fehler in der Tabelle akzeptiert, Fall {nr}")
    print("KAPITELPROBE-V1", *stand, len(fälle), anzahl, len(testdaten))


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(__file__).resolve().parents[4] / "docs/lehrplan/kapitelproben.tsv")
