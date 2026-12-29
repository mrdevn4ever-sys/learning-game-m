"""Öffentlicher Abgleich der zweiten Aufträge. Keine Aussage über ein Kind."""
from itertools import product
from pathlib import Path
from statistics import mean
import json
import re
import sys

# Drei getrennte Lesungen von Auftrag, Kontrollfrage, Wahltexten und Wechsel.
# Kein Zugriff auf die Beispiele, Zweitantworten und die richtige Position.
WAHL = ("01011010110010110001"
        "10110010011001011100"
        "011010010101101010100101")


def muss(bedingung, id_):
    if not bedingung:
        raise ValueError(id_)


def lesen(wurzel):
    ordner = wurzel / "produkt"
    quelle = (ordner / "Packages/Sources/TaskEngine/Jahresfrage.swift").read_text(encoding="utf-8")
    daten = json.loads((ordner / "inhalte/lernreise/jahresaufgaben-v1.json").read_text(encoding="utf-8"))
    teile = quelle.split("public struct Jahreshilfe:", 1)[1].split("private static let zeilen = [", 1)[1]
    zeilen = re.findall(r'^        "([^"\n]+)",$', teile.split("\n    ]", 1)[0], re.M)
    return daten, [z.split("|") for z in zeilen]


def prüfen(daten, zeilen):
    muss(len(daten) == len(zeilen) == len(WAHL) == 64, "Zahl")
    verwendet = set()
    for karte, zeile, index in zip(daten, zeilen, WAHL, strict=True):
        code = karte["bezug"]
        muss(zeile[0] == code and len(zeile) == 4, code)
        muss(type(karte["richtig"]) is int and karte["richtig"] == int(index), code + " Wahl")
        for i, text in enumerate(zeile[1:]):
            muss(text.strip() == text and 10 <= len(text) <= [140, 160, 200][i], code)
            muss(text not in verwendet and text not in karte.values(), code + " Wiederholung")
            verwendet.add(text)
            muss(text.count("«") == text.count("»") and chr(223) not in text, code)
        muss(zeile[3] not in zeile[1] + zeile[2], code)
    muss(len(verwendet) == 192, "Texte")


def verändern(daten, zeilen):
    erkannt = 0
    for n in range(64):
        for fall in range(5):
            kopie = [z[:] for z in zeilen]
            karten = [k.copy() for k in daten]
            if fall == 0:
                karten[n]["richtig"] = 1 - karten[n]["richtig"]
            elif fall == 1:
                kopie[n][0] = kopie[n-1][0]
            else:
                kopie[n][fall-1] = kopie[n-1][fall-1]
            try:
                prüfen(karten, kopie)
            except ValueError:
                erkannt += 1
            else:
                raise ValueError((n, fall))
    return erkannt


def rechnen(zeilen):
    def text(n):
        return zeilen[n-1][3]

    reste = {(5-h, 7-d) for h in range(6) for d in range(8) if h+d == 10}
    muss(reste == {(0, 2), (1, 1), (2, 0)} and "4 helle und 6 dunkle" in text(1), "Zehner")
    muss(7 + 9 - 10 == 6 and "16 Punkte" in text(2), "Reihe")
    muss(43 - 7 == 36 and "36 plus 7" in text(3), "Tausch")
    muss(32 // 8 == 4 and "4 Reihen mit je 8" in text(4), "Rechteck")
    muss(701 - 690 - 5 == 701 - 695 and "690" in text(5), "Ausgleich")
    muss(all(n // 10 * 4 == n // 5 * 2 for n in (30, 40)) and "zwei von fünf" in text(6), "Anteile")
    muss(2 * (2 * 4) == 2 * 8 == 4 * 4 and "2 cm mal 8 cm" in text(7), "Zerlegen")
    minuten = [int(n) for n in re.findall(r"\d+", text(8))][:4]
    muss(len(minuten) == 4 and mean(minuten) == 6 and min(minuten) == 1, "Mittelwert")
    muss(mean([1, 3, 4, 0, 7]) == mean([1, 3, 4, 0]) + 1 and "um 1 Grad" in text(14), "Morgen")
    muss([n for n in range(25) if 1 <= 24-n <= 3] == [21, 22, 23] and "auch 22" in text(19), "Saal")
    muss(15/50 == 0.3 and 15/20 == 0.75 and "30 Prozent" in text(20), "Bezugsgruppe")
    muss(9 + 2 + 19 == 30 and "19 fürs Plakat" in text(22), "Zeit")
    muss(70 - (16 * 5 - 12) == 2 and 70 - 16 * 4 == 6 and "6 statt 2" in text(25), "Rabatt")
    lösungen = [s for s in range(1, 6) if abs(s-2) > 1]
    muss(lösungen == [4, 5] and "Spalte 5" in text(63), "Deckung")
    pässe = ["A" + "".join(p) for p in product("ABC", repeat=4)]
    pässe = [p for p in pässe if all(a != b for a, b in zip(p, p[1:])) and set(p) == set("ABC")]
    frei = [p for p in pässe if p.endswith("B")]
    gesperrt = [p for p in pässe if "AC" not in p and "CA" not in p]
    muss("ACBAB" in frei and "A zu C, C zu B, B zu A und A zu B" in text(64), "Pässe")
    muss({p[-1] for p in gesperrt} == {"A", "C"}, "Sperre")
    return len(reste), len(frei), len(gesperrt)


if __name__ == "__main__":
    daten, zeilen = lesen(Path(sys.argv[1]))
    prüfen(daten, zeilen)
    anzahl = verändern(daten, zeilen)
    muss(anzahl == 320, "Gegenproben")
    print("JAHRESHILFE-V1", len(daten), 3 * len(zeilen), anzahl, *rechnen(zeilen))
