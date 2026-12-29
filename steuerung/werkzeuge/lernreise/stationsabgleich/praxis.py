"""Gegenprobe zu den 24 Praxiskarten. Nur Python-Standardbibliothek."""
from collections import Counter
from pathlib import Path
import re
import sys

A = r'[^"\n]+'
EXTRA = re.compile(
    r'^        "([^"\n]+)": Zusatz\(\n' +
    ',\n'.join('            "(' + A + ')"' for _ in range(4)) +
    r'\),$', re.M
)
KARTE = re.compile(r'^        "((?:BG|TTG|BS|MU)\.[^"\n]*\|[^"\n]+)",$', re.M)


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def lesen(swift):
    zusatz = EXTRA.findall(swift)
    karten = [text.split("|") for text in KARTE.findall(swift)]
    fordere(len(karten) == len(zusatz) == 24, "Anzahl")
    z = {code: teile for code, *teile in zusatz}
    fordere(len(z) == 24 and set(z) == {k[0] for k in karten}, "Codes")
    gruppen = Counter((k[0].split(".")[0], k[1]) for k in karten)
    soll = Counter((fach, str(n)) for fach in ("MU", "BG", "BS", "TTG") for n in range(1, 7))
    fordere(gruppen == soll, "Fach und Klasse")
    ergebnis = {}
    for k in karten:
        fordere(len(k) == 9, k[0])
        code, klasse, titel, einstieg, hilfe, frage, beispiel, weiter, vergleich = k
        tipp, neu, starthilfe, idee = z[code]
        texte = [titel, einstieg, frage, hilfe, beispiel, weiter, tipp, vergleich, neu, starthilfe, idee]
        fordere(len(set(texte)) == 11 and all(0 < len(t) <= 200 for t in texte), code)
        fordere("?" in frage and "?" in neu, code)
        ergebnis[code] = (klasse, texte)
    return ergebnis


def vergleichen(karten, heft):
    teile = re.split(r"^## (\d)\. Klasse\n", heft, flags=re.M)
    fordere(teile[1::2] == list("123456"), "Klassen im Heft")
    for klasse, seite in zip(teile[1::2], teile[2::2], strict=True):
        kapitel = re.split(r"^### ", seite, flags=re.M)[1:]
        fordere(len(kapitel) == 4, klasse)
        for code, (stufe, texte) in karten.items():
            if klasse != stufe:
                continue
            band = [teil for teil in kapitel if " · " + code + " · " in teil]
            fordere(len(band) == 1 and band[0].startswith(texte[0] + "\n"), code)
            block = band[0]
            for ort in ("LU", "BE"):
                fordere(block.count(f"[{ort}](https://{ort.lower()}.lehrplan.ch/") == 1, code)
            fordere(block.count("<details>") == block.count("</details>") == 7, code)
            i = 0
            for text in texte:
                i = block.find(text, i)
                fordere(i != -1, code + " · " + text[:34])
                i += len(text)
            for anfang, ende, antwort in [(2, 5, 4), (5, 8, 7), (8, 11, 10)]:
                oben = block.index(texte[anfang])
                unten = block.index(texte[ende]) if ende < 11 else len(block)
                feld = block[oben:unten]
                frei = re.sub(r"<details>.*?</details>", "", feld, flags=re.S)
                fordere(texte[antwort] not in frei, "Lösung sichtbar · " + code)


def gegenprobe(karten, heft):
    falsch = 0
    for code, (_, texte) in karten.items():
        for idx, text in enumerate(texte):
            fordere(heft.count(text) == 1, code + " mehrfach · " + text[:40])
            try:
                vergleichen(karten, heft.replace(text, texte[(idx + 1) % len(texte)], 1))
            except ValueError:
                falsch += 1
            else:
                raise ValueError("Nicht erkannt · " + code)
        for i in (4, 7, 10):
            text = texte[i]
            punkt = heft.rindex("<details>", 0, heft.index(text))
            # Die Lösung wird im Klartext zusätzlich vor die eigene Klappe gesetzt.
            try:
                vergleichen(karten, heft[:punkt] + text + "\n" + heft[punkt:])
            except ValueError:
                falsch += 1
            else:
                raise ValueError("Vorzeitige Lösung · " + code)
    return falsch


if __name__ == "__main__":
    wurzel = Path(sys.argv[1])
    quelltext = wurzel / "produkt/Packages/Sources/TaskEngine/Stationsplus.swift"
    pfad = wurzel / "docs/lehrplan/praxiskarten.md"
    karten = lesen(quelltext.read_text(encoding="utf-8"))
    heft = pfad.read_text(encoding="utf-8")
    vergleichen(karten, heft)
    n = gegenprobe(karten, heft)
    fordere(n == 336, "Zahl der Gegenproben")
    print("PRAXISHEFT-V1", len(karten), sum(len(t) for _, t in karten.values()), n)
