"""Offene Gegenprobe zur Reihenfolge von Zügen auf zwei Plättchen.

Die Zugnummern folgen der Reihenfolge beim Anlegen. Jede frühere Nummer
kann auch wiederholt für eine Rücknahme vorkommen. Unmögliche Präfixe
werden mit allen Fortsetzungen geprüft. Orte und Akteure sind kein Teil
dieses Modells. Die Gegenprobe ist kein unabhängiges Freigabeurteil.
"""
import json
import sys

from ruecknahme import moegliche_folge


def zurueck(stapel, nummer):
    """Ein Gruppenzug muss auf allen beteiligten Plättchen oben liegen."""
    if not any(nummer in s for s in stapel):
        return None
    if any(nummer in s and s[-1] != nummer for s in stapel):
        return None
    return tuple(s[:-1] if s and s[-1] == nummer else s for s in stapel)


def schritt(zustaende, aktion):
    if aktion is None:
        # Auch null verdeckte Rücknahmen sind möglich. Von jedem erreichten
        # Zustand aus alle weiteren möglichen Rücknahmen ausprobieren.
        erreicht = set(zustaende)
        offen = list(erreicht)
        while offen:
            stapel = offen.pop()
            for nummer in {s[-1] for s in stapel if s}:
                neu = zurueck(stapel, nummer)
                if neu is not None and neu not in erreicht:
                    erreicht.add(neu)
                    offen.append(neu)
        return erreicht
    nummer, steine = aktion
    if steine:
        return {tuple(s + (nummer,) if i in steine else s
                      for i, s in enumerate(stapel, 1)) for stapel in zustaende}
    return {neu for stapel in zustaende if (neu := zurueck(stapel, nummer)) is not None}


def vergleichen(grenze=7):
    anzahl = [0] * (grenze + 1)
    moeglich = abweichungen = mehrere_luecken = gruppenzuege = 0

    def besuche(folge, zustaende, letzte):
        nonlocal moeglich, abweichungen, mehrere_luecken, gruppenzuege
        anzahl[len(folge)] += 1
        soll = bool(zustaende)
        ist = moegliche_folge(folge)
        moeglich += soll
        mehrere_luecken += folge.count(None) >= 2
        gruppenzuege += any(a is not None and a[1] == (1, 2) for a in folge)
        if ist != soll:
            if not abweichungen:
                print(f"Abweichung bei {folge!r}, Modell {soll}, Prüfer {ist}", file=sys.stderr)
            abweichungen += 1
        if len(folge) == grenze:
            return
        besuche(folge + [None], schritt(zustaende, None), letzte)
        for steine in [(1,), (2,), (1, 2)]:
            zug = (letzte + 1, steine)
            besuche(folge + [zug], schritt(zustaende, zug), letzte + 1)
        for nummer in range(1, letzte + 1):
            undo = (nummer, ())
            besuche(folge + [undo], schritt(zustaende, undo), letzte)

    besuche([], {((), ())}, 0)
    return {"folgen": sum(anzahl), "pro_laenge_ab_null": anzahl,
            "moeglich": moeglich, "unmoeglich": sum(anzahl) - moeglich,
            "mit_mehreren_luecken": mehrere_luecken, "mit_gruppenzug": gruppenzuege,
            "abweichungen": abweichungen}


if __name__ == "__main__":
    ergebnis = vergleichen()
    print("MODELL-V1", json.dumps(ergebnis, sort_keys=True))
    sys.exit(1 if ergebnis["abweichungen"] else 0)
