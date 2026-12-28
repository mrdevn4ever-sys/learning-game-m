"""Offene Entwicklungsprobe. Die zweite Übertragung ist kein Lösungsschlüssel."""

import csv
import json
from pathlib import Path
import re
import sys
import unicodedata


def form(text):
    return unicodedata.normalize("NFC", text.strip()).lower().replace("’", "'").rstrip(".!?")


def wortpaare(swift):
    for zeile in swift.split('private static let stoff = """')[1].split('"""')[0].splitlines():
        if zeile.strip():
            seite, *paare = zeile.strip().split("|")
            for paar in paare:
                original, deutsch = paar.split("=")
                yield seite, original, deutsch


def prüfen(swift, datei):
    varianten = {}
    for wort, deutsch, text in re.findall(r'case \("([^"]+)", "([^"]+)"\): (\[.*\])', swift):
        varianten[wort, deutsch] = json.loads(text)
    with datei.open(encoding="utf-8", newline="") as f:
        leser = csv.reader(f, delimiter="\t")
        if next(leser) != ["Nr", "Lernseite", "Ausdruck", "Übertragungen"]:
            raise ValueError("Kopfzeile")
        zeilen = list(leser)
    abweichend, offen = [], []
    seen = set()
    for n, (app, probe) in enumerate(zip(wortpaare(swift), zeilen, strict=True), 1):
        seite, wort, deutsch = app
        nr, bezug, ausdruck, übersetzungen = probe
        if (n, seite, wort) != (int(nr), bezug, ausdruck):
            raise ValueError("Zeilenbindung " + nr)
        vorschläge = {form(s) for s in übersetzungen.split(" | ")}
        if "" in vorschläge or not 1 <= len(vorschläge) <= 3:
            raise ValueError("Übertragung " + nr)
        seen.add((wort, deutsch))
        if form(deutsch) not in vorschläge:
            abweichend.append(n)
            if not vorschläge.intersection(map(form, varianten.get((wort, deutsch), []))):
                offen.append(n)
    if len(zeilen) != 219 or not set(varianten) <= seen:
        raise ValueError("Bestand")
    return len(zeilen), abweichend, offen, len(varianten), sum(map(len, varianten.values()))


if __name__ == "__main__":
    pfad = Path(sys.argv[1]) / "produkt/Packages/Sources/TaskEngine/Wortschatz.swift"
    ergebnis = prüfen(pfad.read_text(encoding="utf-8"), Path(sys.argv[2]))
    print("WORTLESUNG-V1", *ergebnis)
