"""Satzaufgaben über Produkttexte, Heftseiten und das Bildwörterbuch abgleichen."""
from pathlib import Path
import re
import sys
from itertools import permutations
from collections import Counter


def prüfe(bedingung, ort):
    if not bedingung:
        raise ValueError(ort)


def lesen(ordner, datei):
    return (ordner / datei).read_text(encoding="utf-8")


def aufgaben(wurzel):
    quelle = wurzel / "produkt/Packages/Sources/TaskEngine"
    heft = wurzel / "docs/lehrplan"
    bilder = lesen(quelle, "Bildwort.swift")
    bildzeilen = re.findall(
        r'Bildwort\("([^"]+)", (\d), "([^"]+)", "[^"]*",\s*"[^"]+",\s*'
        r'en: "([^"]+)", "[^"]+",\s*fr: "([^"]+)", "[^"]+",\s*merkmal: "([^"]+)"', bilder)
    sätze = lesen(quelle, "Bildsatz.swift").split('beschreibungen = #"""\n', 1)[1].split('\n    """#', 1)[0]
    reihen = [z.strip().split("|") for z in sätze.splitlines()]
    prüfe(len(bildzeilen) == len(reihen) == len(set(r[0] for r in reihen)) == 48, "Wörter")
    prüfe([r[0] for r in reihen] == [b[0] for b in bildzeilen], "Reihenfolge")
    prüfe(len({x for r in reihen for x in r[1:]}) == 288, "Doppelte Vorlage")
    gruppen = ["Tiere", "Essen", "Himmel und Wetter", "Natur", "Schulsachen", "Zu Hause", "Unterwegs", "Spiel und Musik"]
    sprachen = ["Deutsch", "Englisch", "Französisch"]
    gesehen = Counter()
    verglichen = gegen = 0
    for gruppe, titel in enumerate(gruppen):
        datei = f"satzbilder-{gruppe + 1}.md"
        text = lesen(heft, datei)
        prüfe(text.startswith("# " + titel + " ·") and datei in lesen(heft, "satzbilder.md"), titel)
        prüfe(text.count("<details>") == text.count("</details>") == 36, datei)
        abschnitte = text.split("\n## ")[1:]
        for fach, (sprache, abschnitt) in enumerate(zip(sprachen, abschnitte, strict=True)):
            prüfe(abschnitt.startswith(sprache + "\n"), sprache)
            runden = abschnitt.split("\n### ")[1:]
            for zweit, (name, fragen) in enumerate(zip(["Erste Runde", "Zweite Runde"], runden, strict=True)):
                prüfe(fragen.startswith(name + "\n"), (titel, sprache, name))
                paare = re.findall(r"\*\*(\d)\.\*\* (.+?)\n\n<details>\n<summary>Auflösung und Satzteile</summary>\n\n(.*?)\n\n</details>", fragen, re.S)
                prüfe(len(paare) == 6, (titel, sprache, name))
                for nr, (platz, frage, antwort) in enumerate(paare, 1):
                    kandidaten = [i for i, r in enumerate(reihen) if r[1 + fach + zweit * 3].replace("~", " ") == frage]
                    prüfe(len(kandidaten) == 1 and int(platz) == nr, frage)
                    i = kandidaten[0]
                    bild = bildzeilen[i]
                    prüfe(int(bild[1]) == gruppe, frage)
                    ziel = bild[2 + fach]
                    wort = re.sub(r"^(?:der |die |das |the |la |le |l’|les )", "", ziel)
                    prüfe(wort.casefold() not in frage.casefold() and frage.endswith("."), frage)
                    teile = reihen[i][1 + fach + zweit * 3].split("~")
                    deutsch = reihen[i][1 + zweit * 3].replace("~", " ")
                    felder = [f"**{ziel}**"] + ([deutsch] if fach else []) + [bild[5], " · ".join(teile)]
                    prüfe(antwort.split("\n\n") == felder, frage)
                    for feld in felder:
                        kopie = antwort.replace(feld, "?", 1)
                        prüfe(kopie.split("\n\n") != felder, (frage, feld))
                        gegen += 1
                    prüfe(len(set(teile)) == len(teile) == 3, frage)
                    varianten = [" ".join(v) for v in permutations(teile)]
                    prüfe(len(set(varianten)) == 6 and varianten.count(frage) == 1, frage)
                    verglichen += len(varianten)
                    gesehen[i, fach, zweit] += 1
    prüfe(len(gesehen) == 288 and set(gesehen.values()) == {1} and gegen == 1056, "Abdeckung")
    print("SATZBILDER-V1", len(reihen), len(gesehen), verglichen, gegen)


if __name__ == "__main__":
    aufgaben(Path(sys.argv[1]))
