"""Erzeugt die offene Eingabeprobe aus motor.py und prüft ihren Datenvertrag.

Aufruf mit python3 -B auswertung.py. Auf der Standardausgabe steht genau ein
JSON-Array. Technische Messwerte und Fehler gehen an die Fehlerausgabe.
Die Prüfung betrifft nur die erzeugten Bewegungen.
"""

import json
import math
import statistics
import sys
from collections import Counter
from itertools import product

from motor import SYMBOLE, schreiben


def fordere(ok, meldung):
    if not ok:
        raise ValueError(meldung)


def pruefe_striche(kennung, striche):
    fordere(type(striche) is list and 1 <= len(striche) <= 3, kennung + " Strichzahl")
    zeit = None
    intervalle = []
    pausen = []
    anzahl = 0
    for spur in striche:
        fordere(type(spur) is list and len(spur) >= 2, kennung + " unvollständiger Strich")
        for i, punkt in enumerate(spur):
            fordere(type(punkt) is list and len(punkt) == 3, kennung + " Punktformat")
            fordere(all(type(v) is float and math.isfinite(v) for v in punkt),
                    kennung + " ungültiger Zahlenwert")
            x, y, t = punkt
            fordere(0 <= x <= 220 and 0 <= y <= 200, kennung + " ausserhalb des Feldes")
            if zeit is None:
                fordere(t == 0.0, kennung + " Startzeit")
            else:
                fordere(t > zeit, kennung + " Zeitfolge")
                (pausen if i == 0 else intervalle).append(t - zeit)
            zeit = t
            anzahl += 1
    fordere(anzahl <= 512, kennung + " Punktgrenze")
    return anzahl, zeit, intervalle, pausen


def erzeuge():
    fordere(SYMBOLE == tuple('0123456789+−×=÷'), "Zeichenliste")
    daten = []
    kennungen = set()
    formen = set()
    haeufigkeit = Counter()
    grundzahl = {}
    anzahl, dauer = [], []
    ohne_abheben = mit_abheben = 0
    for nr, zeichen in enumerate(SYMBOLE):
        for stil, geraet, variante in product((0, 1), ('finger', 'stift'), range(16)):
            kennung = f"motor-{nr:02d}-s{stil}-{geraet}-v{variante:02d}"
            fordere(kennung not in kennungen, "Doppelte Kennung " + kennung)
            kennungen.add(kennung)
            striche = schreiben(zeichen, stil, geraet, variante)
            n, t, intervalle, pausen = pruefe_striche(kennung, striche)
            fordere(striche == schreiben(zeichen, stil, geraet, variante),
                    kennung + " nicht reproduzierbar")
            spur = tuple(tuple(tuple(p) for p in s) for s in striche)
            fordere(spur not in formen, kennung + " identische Bewegungsdaten")
            formen.add(spur)
            anzahl.append(n)
            dauer.append(t)
            haeufigkeit[len(striche)] += 1
            gruppe = zeichen, stil, geraet
            if variante == 0:
                grundzahl[gruppe] = len(striche)
            zusaetzlicher_strich = variante >= 14 and grundzahl[gruppe] < 3
            fordere(len(striche) == grundzahl[gruppe] + int(zusaetzlicher_strich),
                    kennung + " Anzahl der Striche nach Unterbrechung")
            if zusaetzlicher_strich:
                fordere(bool(pausen) and max(pausen) >= 0.095, kennung + " fehlende Pause")
                mit_abheben += 1
            elif variante >= 12:
                fordere(max(intervalle) > 2 * statistics.median(intervalle),
                        kennung + " fehlende Abtastlücke")
                ohne_abheben += 1
            daten.append(dict(id=kennung, zeichen=zeichen, stil=stil, geraet=geraet,
                              variante=variante, striche=striche))

    fordere(len(daten) == len(kennungen) == len(formen) == 960, "Umfang der Eingabeprobe")
    fordere((ohne_abheben, mit_abheben) == (128, 112), "Anzahl der Lückenvarianten")
    roh = json.dumps(daten, ensure_ascii=False, allow_nan=False, separators=(',', ':')).encode('utf-8')
    fordere(json.loads(roh) == daten, "JSON-Rückvergleich")
    print("960 verschiedene Kennungen und Bewegungen. Wiedererzeugung und JSON-Rückvergleich bestanden.",
          file=sys.stderr)
    print(f"{sum(anzahl)} Punkte. Je Zeichen {min(anzahl)} bis {max(anzahl)} Punkte. "
          f"{haeufigkeit[1]} mit einem, {haeufigkeit[2]} mit zwei, {haeufigkeit[3]} mit drei Strichen.",
          file=sys.stderr)
    print(f"Feld 220 × 200 eingehalten. Zeiten streng steigend ab null. "
          f"Dauer {min(dauer):.6f} bis {max(dauer):.6f} Sekunden.", file=sys.stderr)
    print(f"{ohne_abheben} Abtastlücken ohne zusätzliches Abheben. "
          f"{mit_abheben} mit zusätzlicher Pause. Keine Erkennungswertung.", file=sys.stderr)
    return roh


if __name__ == '__main__':
    sys.stdout.buffer.write(erzeuge() + b'\n')
