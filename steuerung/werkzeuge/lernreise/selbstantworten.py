"""Vergleiche die sechs Selbstlernhefte strukturell mit dem App-Katalog."""
from collections import Counter
from pathlib import Path
import json
import re
import sys


def fordere(erfüllt, ort):
    if not erfüllt:
        raise ValueError(ort)


def prüfe_block(block, daten):
    ziel = daten["abschnitt"]
    anfang, *teile = block.split("<details>")
    fordere(len(teile) == 4 and block.count("</details>") == 4, ziel)
    fordere(daten["frage"] in anfang.splitlines() and daten["format"] in anfang.splitlines(), ziel)
    werte = [daten["tipp"], daten["beispiel"], daten["grund"], daten["vergleich"]]
    titel = ["Erster Tipp", "Ein anderes Beispiel", "Erste Antwort vergleichen", "Den zweiten Weg vergleichen"]
    for i, teil in enumerate(teile):
        inhalt, ende, danach = teil.partition("</details>")
        fordere(ende and inhalt.startswith("\n<summary>" + titel[i] + "</summary>\n"), ziel)
        fordere(werte[i] in inhalt.splitlines(), ziel)
        if i == 2:
            fordere("«" + daten["passend"][0] + "»" in inhalt, ziel)
            fordere(daten["zeigen"] in danach.splitlines() and "**Jetzt anders**" in danach, ziel)
        else:
            fordere(not danach.strip(), ziel)


def auswerten(basis):
    einträge = json.loads((basis / "produkt/inhalte/lernreise/freifragen-v1.json").read_text(encoding="utf-8"))
    fragen = {q["frage"]: q for q in einträge}
    fordere(len(fragen) == len(einträge) == 147, "Fragenzahl")
    ordner = basis / "docs/lehrplan"
    gesehen = set()
    zähler = Counter()
    register = (ordner / "selbst-antworten.md").read_text(encoding="utf-8")
    for klasse in range(1, 7):
        name = f"selbst-antworten-{klasse}.md"
        text = (ordner / name).read_text(encoding="utf-8")
        blöcke = re.split(r"^### ", text, flags=re.MULTILINE)[1:]
        werte = Counter()
        for nr, absatz in enumerate(blöcke, 1):
            block = absatz.split("\n## ")[0].split("\n---\n")[0].rstrip()
            fordere(block.startswith(f"{klasse}.{nr:02d} · "), name)
            auftrag = block.splitlines()[2]
            fordere(auftrag in fragen, auftrag)
            q = fragen[auftrag]
            ziel = q["abschnitt"]
            fach, stufe, _ = ziel.split("-", 2)
            fordere(ziel not in gesehen and int(stufe) == klasse, ziel)
            gesehen.add(ziel)
            werte["lu"] += int(fach != "franzoesisch" or klasse >= 5)
            werte["be"] += int(fach != "englisch" or klasse >= 5)
            werte["zahl" if q["art"] == "zahl" else "wort"] += 1
            prüfe_block(block, q)
            # Jede der acht Stellen einzeln entfernen. Auch ein unbemerkt
            # geöffneter Vergleich darf die Kontrolle nicht passieren.
            for feld in ("frage", "format", "tipp", "beispiel", "grund", "zeigen", "vergleich", None):
                fehler = block.replace(q[feld], "?", 1) if feld else block.replace("<details>", "<details open>", 1)
                try:
                    prüfe_block(fehler, q)
                except ValueError:
                    werte["gegenprobe"] += 1
                else:
                    raise ValueError((ziel, feld))
        reihe = [werte["lu"], werte["be"], werte["wort"], werte["zahl"], len(blöcke)]
        fordere(f"| [{klasse}. Klasse]" + f"({name}) | " + " | ".join(map(str, reihe)) + " |" in register, name)
        zähler.update(werte)
    ausgabe = [len(gesehen), zähler["lu"], zähler["be"], zähler["wort"], zähler["zahl"], zähler["gegenprobe"]]
    fordere(ausgabe == [147, 142, 143, 73, 74, 1176], ausgabe)
    print("SELBSTANTWORTEN-V1", *ausgabe)


if __name__ == "__main__":
    auswerten(Path(sys.argv[1]))
