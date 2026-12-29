"""Abgleich der gedruckten Seiten 3–74 mit App und beiden Registern.

Aufruf im Projektordner mit Python 3 und pdftotext (Poppler).
Leerraum wird vereinheitlicht. Kein Urteil zu Layout oder Fachinhalt.
"""
import csv
import hashlib
import json
import subprocess
import sys
from pathlib import Path


def eindeutig(paare):
    if len(paare) != len(dict(paare)):
        raise ValueError("Doppelte Kennung")
    return dict(paare)


def aufträge():
    swift = Path("produkt/Packages/Sources/TaskEngine/Forscherfall.swift").read_text(encoding="utf-8")
    _, block = swift.split('let papier = #"""')
    daten = json.loads(block.split('"""#', 1)[0], object_pairs_hook=eindeutig)
    with Path("docs/lehrplan/forschertransfer.tsv").open(encoding="utf-8", newline="") as datei:
        tabelle = list(csv.DictReader(datei, delimiter="\t"))
    if len(daten) != 108 or len(tabelle) != 216:
        raise ValueError("Zahl der Einträge")
    register = eindeutig([((r["Fallkennung"], r["Kanton"]), r) for r in tabelle])
    for i, (kennung, zeile) in enumerate(sorted(daten.items(), key=lambda paar: paar[1][0])):
        nummer, code, titel, aufgabe, frage, beobachtung = zeile
        if nummer != f"{1 + i // 18}.{1 + i % 18:02}":
            raise ValueError(f"Nummer {nummer}")
        geschichte = register[kennung, "LU"]["Geschichte"]
        for ort in ("BE", "LU"):
            r = register[kennung, ort]
            if (r["Aufgabe"], r["Klasse"], r["Stufencode"], r["Hefttitel"], r["Geschichte"]) != (
                nummer, nummer[0], code, titel, geschichte
            ):
                raise ValueError(f"Register {ort} {nummer}")
        anfang = f"{nummer} {titel} "
        yield (anfang + aufgabe, anfang + frage, anfang + beobachtung + f" App-Fall / {geschichte} {code}")


def seiten(texte):
    for teil, (art, pro_seite, zusatz, fuss) in enumerate((
        ("AUFGABEN", 3, "", "Zeichne, erzähle oder schreibe."),
        ("RÜCKFRAGEN", 6, "Schau noch einmal hin Suche die Nummer deiner Aufgabe. Du kannst deine Idee noch ändern.", "Eine Frage zu deiner Idee"),
        ("BEOBACHTUNGEN", 6, "Worauf Sie achten können Beispiele für das Gespräch. Andere schlüssige Wege sind möglich.", "Begleitheft für Erwachsene"),
    )):
        for i in range(0, 108, pro_seite):
            kopf = f"Chnobel {i // 18 + 1}. KLASSE / {art} {i % 18 // pro_seite + 1} VON {18 // pro_seite}"
            inhalt = " ".join(row[teil] for row in texte[i:i + pro_seite])
            yield f"{kopf} {zusatz} {inhalt} Zum Inhalt Chnobel / {fuss}"


def prüfen(soll, ist):
    if len(ist) != 74 or len(soll) != 72:
        raise ValueError("Seitenzahl")
    for seite, (erwartet, gelesen) in enumerate(zip(soll, ist[2:]), 3):
        if (erwartet + " " + str(seite)).split() != gelesen.split():
            raise ValueError(f"Abweichender Text auf Seite {seite}")


def main(datei):
    daten = datei.read_bytes()
    text = subprocess.run(
        ["pdftotext", "-enc", "UTF-8", "-raw", "-", "-"], check=True,
        input=daten, stdout=subprocess.PIPE, timeout=30
    ).stdout.decode("utf-8")
    ist = text.rstrip().split("\f")
    texte = list(aufträge())
    soll = list(seiten(texte))
    prüfen(soll, ist)
    # Je Auftrag, Rückfrage und Beobachtung eine absichtlich verfälschte Fassung.
    fehler = 0
    for eintrag in texte:
        for block in eintrag:
            verändert = [text.replace(block, "…") for text in (" ".join(s.split()) for s in ist)]
            try:
                prüfen(soll, verändert)
            except ValueError:
                fehler += 1
            else:
                raise ValueError("Fehlender Text blieb unerkannt oder war nicht auffindbar")
    if fehler != 324:
        raise ValueError("Gegenproben")
    print("FORSCHERHEFT-V1", len(texte), len(soll), fehler, hashlib.sha256(daten).hexdigest())


if __name__ == "__main__":
    main(Path(sys.argv[1]))
