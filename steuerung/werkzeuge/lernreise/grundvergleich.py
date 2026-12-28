"""Offener Abgleich mit früheren und aktuellen Antworten zur Vorübung.

Die drei KI-Durchgänge erhielten je nur Laufnummer, Frage und zwei
neu angeordnete Antworten. Die Datei dokumentiert den Abgleich nach
Abschluss der jeweiligen Runde. Keine geschützte oder menschliche Abnahme.
"""
import hashlib
import json
from pathlib import Path
import re

HIER = Path(__file__).resolve().parent
QUELLE = HIER.parents[2] / "produkt/Packages/Sources/TaskEngine"
PRÜFUNG = "e364087f2e22a197ad6e41b26ad9391aa3d37d70520fd6de3d86161a4bb32e40"
BLÄTTER = {
    "Sprache": "145338cbe7e79d6d1d0556d662864276a4e39014a6c742a75c24c72c5b1cc1b6",
    "Welt": "12ec7a5db7cecf50ff1c08b81a604455e2732c362b290771f1e559c45405bdc7",
    "Praxis": "b597546f982bcff283257e4b1fd66d9d39557519e98727c3c843450d372680ab"
}


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def laden(pfad, erwartet):
    daten = pfad.read_bytes()
    fordere(hashlib.sha256(daten).hexdigest() == erwartet, "Quelländerung " + pfad.name)
    return daten.decode()


def passen(frage, folge, wahl):
    antworten = frage[1:] if folge == "A" else frage[1:][::-1]
    return wahl in ("A", "B") and antworten["AB".index(wahl)] == frage[1]


def rückvergleich(zeile, vorlage, antwort):
    frage, links, rechts = vorlage
    if frage != zeile[2] or {links, rechts} != set(zeile[3:5]):
        return False
    return {"A": links, "B": rechts}.get(antwort) == zeile[3]


def prüfen(zeilen, daten):
    ziele = daten["ziele"]
    fordere(daten["version"] == 1 and len(set(ziele)) == len(ziele) == 147, "Zielumfang")
    fordere([f[0] for f in zeilen] == ziele, "Zielzuordnung")
    fordere(all(len(f) == 7 and f[3] != f[4] for f in zeilen), "Länge oder Wahl")
    fordere(all(len({f[i] for f in zeilen}) == 147 for i in (1, 2, 5, 6)), "Wiederholter Text")
    for f in zeilen:
        fordere(all(t and t == t.strip() and "\u00df" not in t for t in f), f[0])
    runden = daten["durchgänge"]
    fordere(len(runden) == 3 and not runden[-1]["vorher"], "Schlussrunde")
    for nr, r in enumerate(runden):
        lage, wahl, alt = r["reihenfolge"], r["antworten"], r["vorher"]
        fordere(re.fullmatch("[AB]{147}", lage) and re.fullmatch("[ABX]{147}", wahl), "Wahlformat")
        fordere(set(alt) <= set(ziele) and len(alt) == (25, 3, 0)[nr], "Textgeschichte")
        unklar = []
        for i, f in enumerate(zeilen):
            frage = alt.get(f[0], f[2:5])
            fordere(len(frage) == 3 and frage[1] != frage[2], "Auswahl")
            if not passen(frage, lage[i], wahl[i]):
                fordere(wahl[i] == "X", "Abweichende Antwort " + f[0])
                unklar.append(f[0])
        fordere(unklar == (["musik-4-puls-v1", "sport-2-muster-v1"] if nr == 0 else []), "Offene Antworten")
        print(f"Durchgang {nr+1} · {147-len(unklar)} von 147 stimmen überein · unklar {unklar}")
    # Den aktuellen Produkt-Schlüssel pro Aufgabe einzeln vertauschen.
    # Nur die zuvor vorgelegte Reihenfolge und der Antworttext bleiben fest.
    letzte = runden[-1]
    for i, f in enumerate(zeilen):
        vorlage = daten["vorgelegt"][f[0]]
        antwort = letzte["antworten"][i]
        fordere(rückvergleich(f, vorlage, antwort), "Wortlaut oder Lösung abweichend " + f[0])
        fehler = [*f[:3], f[4], f[3], *f[5:]]
        fordere(not rückvergleich(fehler, vorlage, antwort), "Vertauschung unentdeckt " + f[0])
    print("147 einzeln vertauschte Antwortschlüssel weichen vom gewählten Text ab.")


if __name__ == "__main__":
    inhalt = []
    for name, summe in BLÄTTER.items():
        text = laden(QUELLE / ("Grundkurs" + name + ".swift"), summe)
        inhalt.extend(json.loads(text.split('"""')[1]))
    prüfen(inhalt, json.loads(laden(HIER / "grundantworten-v1.json", PRÜFUNG)))
