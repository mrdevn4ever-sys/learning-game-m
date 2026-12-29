"""Aufgaben und Raster des Hefts mit der App vergleichen und den Kontrast neu zählen."""
from pathlib import Path
import re
import sys


def prüfe(b, meldung):
    if not b:
        raise ValueError(meldung)


def drehen(raster):
    return ["".join(reversed(s)) for s in zip(*raster, strict=True)]


def seiten(raster):
    def treffer(zeile):
        return sum((a in "SE" and b in "NB") or (a in "NB" and b in "SE")
                   for a, b in zip(zeile, zeile[1:]))
    return sum(map(treffer, raster)) + sum(map(treffer, zip(*raster, strict=True)))


def vergleich(block, texte, soll):
    titel, frage, tipp, bild, deutung, weiter, lösung = texte
    prüfe(block.startswith(titel + "\n"), titel)
    prüfe(block.count("<details>") == block.count("</details>") == 3, "Abdeckungen")
    zeilen = re.findall(r"^\| ([1-4]) \| (.*) \|$", block, re.M)
    raster = [s.replace(" | ", "").replace("·", ".") for _, s in zeilen]
    prüfe([n for n, _ in zeilen] == list("1234") and
          all(re.fullmatch(r"[SENB.]{4}", z) for z in raster) and "/".join(raster) == bild, titel)
    teile = block.split("<details>")
    prüfe(frage in teile[0] and tipp in teile[1] and deutung in teile[2].split("</details>")[0]
          and weiter in teile[2].split("</details>")[1] and lösung in teile[3], titel)
    for _ in range(4):
        prüfe(seiten(raster) == soll, titel)
        raster = drehen(raster)
    return raster


def lauf(root):
    quelle = (root / "produkt/Packages/Sources/TaskEngine/Kontrasttafel.swift").read_text(encoding="utf-8")
    heft = (root / "docs/lehrplan/fensterbilder.md").read_text(encoding="utf-8")
    blätter = re.split(r"^## [1-6] · ", heft, flags=re.M)[1:]
    stelle = quelle.split("public var blatt:", 1)[1]
    text = re.findall(r'"([^"\n]+)"', stelle.split("public var auflösung:", 1)[0])
    antwort = re.findall(r'"([^"\n]+)"', stelle.split("public var auflösung:", 1)[1].split("public var beispiel:", 1)[0])
    prüfe(len(blätter) == len(antwort) == 6 and len(text) == 36, "Aufgaben")
    gegen = 0
    bilder = []
    for i, (block, zahl) in enumerate(zip(blätter, [1, 1, 2, 4, 12, 24], strict=True)):
        daten = text[6*i:6*i+6] + [antwort[i]]
        bilder.append(vergleich(block, daten, zahl))
        for treffer in re.finditer(r"(?<=\| )[SENB·](?= \|)", block):
            pos = treffer.start()
            # Nur Bildzeilen verändern, nicht die Kopfzeile mit der Spalte B.
            if not re.match(r"^\| [1-4] \|", block[block.rfind("\n", 0, pos)+1:]):
                continue
            kopie = block[:pos] + ("N" if block[pos] != "N" else "E") + block[pos+1:]
            try:
                vergleich(kopie, daten, zahl)
            except ValueError:
                gegen += 1
            else:
                raise ValueError("Falsches Feld akzeptiert")
    prüfe(gegen == 96, "Gegenproben")
    prüfe(seiten(["S...", ".N..", "....", "...."]) == 0, "Ausgangspunkt")
    for farbe in "SN":
        prüfe(seiten(["S" + farbe + "..", ".N..", "....", "...."]) == 1, "B1")
        prüfe(seiten(["S...", farbe + "N..", "....", "...."]) == 1, "A2")
    prüfe(seiten(["SN..", "N...", "....", "...."]) == 2, "Ecke")
    for r, s in enumerate(bilder[-1]):
        for c, f in enumerate(s):
            neu = bilder[-1].copy()
            neu[r] = s[:c] + ("N" if f == "S" else "S") + s[c+1:]
            prüfe(seiten(neu) == 20 + (r in (0, 3)) + (c in (0, 3)), "Wechsel")
    print("FENSTERBILDER-V1", len(bilder), 4 * len(bilder), gegen, 16)


if __name__ == "__main__":
    lauf(Path(sys.argv[1]))
