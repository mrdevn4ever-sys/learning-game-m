"""Prüfe die sechs Zahlenhefte, beide Register und die getrennten Antwortreihen."""
from collections import Counter
from pathlib import Path
import re
import sys


def fordere(ok, ort):
    if not ok:
        raise ValueError(ort)


def register(ordner, kanton):
    inhalt = (ordner / f"stufen-{kanton}.tsv").read_text(encoding="utf-8")
    werte = {}
    for zeile in inhalt.splitlines()[1:]:
        sp = zeile.split("\t")
        if not sp[1].startswith("MA."):
            continue
        fordere(len(sp) == 16 and sp[0] == kanton and sp[1] not in werte, sp[1])
        fordere(sp[4] == "Teilbezug" and sp[13] == f"station-{sp[1]}-v1", sp[1])
        fordere(sp[6] == f"https://{kanton.lower()}.lehrplan.ch/container/{kanton}_DE_Fachbereich_MA.pdf", sp[1])
        fordere(re.fullmatch(r"[1-9]\d*( [1-9]\d*)*", sp[7]), sp[1])
        werte[sp[1]] = sp
    fordere(len(werte) == 181, kanton)
    return werte


def prüfe_block(block, daten, registerdaten):
    code, klasse, station, frage, zahl, tipp, schritt, lösung, zeigen, titel = daten
    links = []
    for register in registerdaten:
        z = register[code]
        fordere([klasse, station] == z[14:], code)
        for blatt in z[7].split():
            links.append(f"[{z[0]} · Blatt {blatt}]" + f"({z[6]}#page={blatt})")
    vorn, *teile = block.strip().split("<details>\n")
    fordere(vorn == f"{code} · {titel}\n\n{frage}\n\n" and len(teile) == 4, code)
    namen = ["Erster Tipp", "Zweiter Schritt", "Zahl und Weg vergleichen", "Jetzt selbst zeigen"]
    inhalte = [tipp, schritt, f"**Meine Vergleichszahl ist {zahl}.**\n\n{lösung}", zeigen]
    for i, (teil, name, inhalt) in enumerate(zip(teile, namen, inhalte)):
        text, ende, rest = teil.partition("</details>")
        fordere(ende and text == f"<summary>{name}</summary>\n\n{inhalt}\n\n", code)
        nachher = "" if i < 3 else f"Zur Station «{station}» · " + " · ".join(links)
        fordere(rest.strip() == nachher, code)


def gegenproben(block, daten, registerdaten):
    code, _, station, frage, zahl, tipp, schritt, lösung, zeigen, titel = daten
    schlüssel = [code, titel, frage, tipp, schritt, f"Vergleichszahl ist {zahl}.",
                  lösung, zeigen, f"«{station}»", "[LU · Blatt", "[BE · Blatt", "<details>"]
    for x in schlüssel:
        fordere(x in block, code)
        try:
            prüfe_block(block.replace(x, "FEHLT", 1), daten, registerdaten)
        except ValueError:
            continue
        raise ValueError(f"Fehler blieb unentdeckt {code} / {x}")
    return len(schlüssel)


def prüfe(basis):
    dok = basis / "docs/lehrplan"
    package = basis / "produkt/Packages"
    lu, be = [register(dok, k) for k in ("LU", "BE")]
    text = (package / "Sources/TaskEngine/Zahlenheft.swift").read_text(encoding="utf-8")
    roh = text.split('static let inhalt = #"""\n', 1)[1].split('\n    """#', 1)[0]
    zeilen = [z.strip().split("|") for z in roh.splitlines()]
    fragen = {z[0]: z for z in zeilen}
    fordere(len(zeilen) == 181 and all(len(z) == 10 for z in zeilen), "Umfang")
    fordere(set(fragen) == set(lu) == set(be), "Register")
    for spalte in (3, 9):
        fordere(len({z[spalte] for z in zeilen}) == 181, "Einmalige Fragen und Titel")
    tests = (package / "Tests/TaskEngineTests/StationsplusTests.swift").read_text(encoding="utf-8")
    blind = re.findall(r"^        (MA\.[^|\s]+)\|([0-9]+)$", tests, re.MULTILINE)
    fordere(len(blind) == 181 and dict(blind) == {z[0]: z[4] for z in zeilen}, "Paketvergleich")
    daten = (dok / "zahlenvergleich.tsv").read_text(encoding="utf-8").splitlines()[1:]
    fordere(len(daten) == len(fragen), "Vergleichstabelle")
    abweichungen, neu = [], 0
    for i, zeile in enumerate(daten):
        code, alt, versuch, ziel, frage, neuversuch = zeile.split("\t")
        fordere(code == zeilen[i][0] and [frage, ziel] == fragen[code][3:5], code)
        fordere(versuch.isascii() and versuch.isdecimal(), code)
        if versuch != ziel:
            abweichungen.append((code, versuch, ziel))
        if alt != frage:
            neu += 1
            fordere(neuversuch == ziel, code)
        else:
            fordere(not neuversuch and versuch == ziel, code)
    fordere(neu == 13 and abweichungen == [("MA.1.B.3.a", "5", "10")], "Erstvergleich")
    gelesen, geändert = set(), 0
    index = (dok / "zahlenaufgaben.md").read_text(encoding="utf-8")
    for klasse, anzahl in enumerate([42, 30, 27, 24, 29, 29], 1):
        datei = f"zahlenaufgaben-{klasse}.md"
        heft = (dok / datei).read_text(encoding="utf-8")
        fordere(heft.startswith(f"# Zahl selbst finden · {klasse}. Klasse\n"), datei)
        zähler = Counter()
        for block in heft.split("\n### ")[1:]:
            block = block.split("\n## ", 1)[0].strip()
            code = block.split(" · ", 1)[0]
            fordere(code in fragen and code not in gelesen and fragen[code][1] == str(klasse), code)
            gelesen.add(code)
            zähler[code.split(".")[1]] += 1
            prüfe_block(block, fragen[code], [lu, be])
            geändert += gegenproben(block, fragen[code], [lu, be])
        fordere(sum(zähler.values()) == anzahl, datei)
        reihe = " | ".join(str(zähler[n]) for n in "123")
        fordere(f"| [{klasse}. Klasse]" + f"({datei}) | {reihe} | {anzahl} |" in index, datei)
    fordere(gelesen == set(fragen) and geändert == 2172, "Vollständigkeit")
    print("ZAHLENAUFGABEN-V1", len(gelesen), len(lu) + len(be),
          len(zeilen) - len(abweichungen), neu, len(blind), geändert)


if __name__ == "__main__":
    prüfe(Path(sys.argv[1]))
