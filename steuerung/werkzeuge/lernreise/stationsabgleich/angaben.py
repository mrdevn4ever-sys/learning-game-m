"""Offene Rückfallprobe für die präzisierten Fragen, Antwortpaare und Hilfen.

Die Regeln prüfen konkrete Textstellen. Eine fachliche Zweitprüfung des
gesamten Inhalts oder der praktischen Ausführung bleibt gesondert nötig.
"""
from pathlib import Path
import sys

from fallwechsel import texte

# Die Spalten sind Frage, passende Wahl, andere Wahl, Tipp und Begründung.
# In jeder Regel zählt die Spalte ab eins, die Kennung steht an Position null.
STELLEN = {
    "BG.1.A.2.2a": {1: "schräg stehende Augen", 4: "vielleicht fühlt"},
    "BG.2.C.1.4d": {1: "weiterhin halb so lang", 2: "Fünf", 5: "Hälfte von zehn"},
    "BG.2.D.1.1b": {2: "Linie ohne Lücken", 5: "Linie ohne Lücken"},
    "TTG.2.B.1.5a": {1: "Lampe wirft", 2: "verschwindet"},
    "TTG.2.C.1.3a": {1: "dieselbe Farbe", 2: "grüne Mütze"},
    "TTG.2.D.1.1a": {4: "nach dem Aufklappen"},
    "MI.1.1.c": {1: "Foto von sich", 5: "wer es geöffnet hat"},
    "NMG.1.5.b": {4: "nicht zur Überschrift"},
    "NMG.2.6.b": {5: "Aufgehängt haben ihn die Kinder"},
    "NMG.3.1.h": {1: "derselben Öse", 2: "Drei Kästchen nach links"},
    "NMG.4.2.c": {1: "spielt Musik"},
    "NMG.4.4.1a": {1: "Wetterkalender", 4: "Beobachtung"},
    "NMG.6.2.e": {4: "am Wortende"},
    "NMG.6.3.a": {1: "strickt Lea", 2: "Schal"},
    "NMG.9.1.b": {1: "Beim Festbeginn am Vormittag", 2: "Herbst um neun Uhr"},
    "NMG.10.1.e": {1: "Klasse hat zehn Kinder", 5: "Acht von zehn"},
    "NMG.10.3.b": {1: "Bei wem", 2: "Beim Werkdienst"},
    "NMG.10.4.b": {1: "Uhu bekommt zwei Minuten", 2: "zwei Minuten"},
    "NMG.12.1.a": {1: "der Stall hat keinen", 2: "mit dem Turm", 4: "am Turm"},
    "NMG.12.2.b": {2: "Sie hört Gott.", 3: "Sie ruft nach einem Busch."},
    "MU.1.B.1.1c": {1: "genau drei Töne", 2: "A", 5: "kein Platz für A"},
    "MU.2.C.1.1b": {1: "Was kann dein Gesicht", 5: "kann Freude zeigen"},
    "MU.3.C.1.b": {1: "jeden Schlag", 2: "Zweimal", 5: "zwei ganze Muster"},
    "MU.4.C.1.e": {1: "reibt für den Wind", 2: "Reiben bleibt"},
    "MU.6.B.1.b": {1: "ohne Vorzeichen", 5: "dritte Ton ist höher"},
    "BS.1.B.1.2a": {1: "Im ersten Bild der Landung", 2: "beiden Füssen"},
    "BS.2.A.1.3c": {2: "vier Taktschlägen", 5: "Nach zwei Taktschlägen"},
    "BS.2.A.1.5c": {1: "nur zugeschaut", 2: "ist offen"},
    "BS.3.B.1.2c": {3: "Band und Tuch", 4: "beim Prellen"},
    "BS.4.A.1.e": {1: "trifft erst nach dem Ton", 2: "gestrichen"},
    "BS.4.B.1.2a": {1: "den Ball vor der Linie stoppen", 2: "Kontrolle"},
    "BS.4.B.1.5b": {1: "nur der Pfiff", 2: "nach dem Pfiff", 4: "hebt den Stopp auf"},
    "BS.4.B.1.5c": {1: "Rot, Blau, Grün und Gelb", 2: "Blau", 5: "Blau fehlt"},
    "BS.5.1.1c": {1: "Kurz darauf", 2: "rollt noch"},
    "BS.5.1.2a": {1: "senkrecht", 5: "bleibt senkrecht"},
    "BS.5.1.3d": {2: "in gleich langen Zeiten", 5: "in derselben Zeit"},
    "BS.6.C.1.2b": {2: "bleibt offen", 5: "ob die Figur gerufen hat"},
}


def prüfen(code, fall):
    if fall[0] != code:
        raise ValueError("Fremde Kennung")
    for feld, stelle in STELLEN[code].items():
        if stelle not in fall[feld]:
            raise ValueError(f"{code} · Angabe in Feld {feld} fehlt")


def main(app):
    grund, wechsel = texte(app, "Falltexte"), texte(app, "Fallwechsel")
    fehlt = tausch = 0
    for code, regeln in STELLEN.items():
        fall = (grund if code == "NMG.12.2.b" else wechsel)[code]
        prüfen(code, fall)
        for feld, stelle in regeln.items():
            probe = fall.copy()
            probe[feld] = fall[feld].replace(stelle, "")
            try:
                prüfen(code, probe)
            except ValueError:
                fehlt += 1
            else:
                raise ValueError("Fehlende Angabe blieb unbemerkt")
        try:
            prüfen(code, wechsel[code] if code == "NMG.12.2.b" else grund[code])
        except ValueError:
            tausch += 1
        else:
            raise ValueError("Andere Situation blieb unbemerkt")
    print("ANGABEN-V1", len(STELLEN), fehlt, tausch)


if __name__ == "__main__":
    main(Path(sys.argv[1]))
