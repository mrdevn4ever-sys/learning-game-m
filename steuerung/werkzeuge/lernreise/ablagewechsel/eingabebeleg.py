"""Erwartete Antworten aus Heften und Falllisten neu bilden, ohne Swift-Ergebnisse einzulesen."""
import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path

from eingaben import beispiele, eindeutig, muss, zeile


def erwartung(quelle):
    liste = list(beispiele(quelle))
    plan, ausgabe = sha256(), sha256()
    gruppen, hilfen, hinweise = {}, 0, 0
    for nr, (art, kennung, text, soll, schreibung) in enumerate(liste, 1):
        zeile_in = dict(nr=nr, quelle=art, code=kennung, eingabe=text)
        hilfe = soll == "offen" and art != "heft"
        zeile_aus = dict(nr=nr, urteil=soll, schreibvergleich=schreibung, eingabehilfe=hilfe)
        plan.update((zeile(zeile_in) + "\n").encode())
        ausgabe.update((zeile(zeile_aus) + "\n").encode())
        gruppen.setdefault(art, Counter())[soll + "/" + soll] += 1
        hinweise += int(schreibung)
        hilfen += int(hilfe)
    zähler = dict(anderesUrteil=0, andereSchreibmeldung=0,
                  eingabehilfen=hilfen, schreibvergleiche=hinweise)
    return dict(fälle=len(liste), plan=plan.hexdigest(), soll=sha256(zeile(liste).encode()).hexdigest(),
                nachher=dict(ausgabe=ausgabe.hexdigest(), zähler=zähler, sollIst=gruppen))


def prüfen(soll, beleg):
    messung = beleg["messung"]
    muss(set(messung) == set(soll) | {"vorher"}, "Felder")
    for feld, wert in soll.items():
        muss(zeile(messung[feld]) == zeile(wert), "Abweichung " + feld)
    # Der ältere Lauf wird nicht durch den Erwartungswert ersetzt. Die
    # Vergleichszahlen müssen dieselben Sollgruppen und Zeilenzahlen haben.
    alt = messung["vorher"]
    gruppen = soll["nachher"]["sollIst"]
    muss(set(alt["sollIst"]) == set(gruppen), "Gruppenzahl")
    abweichend = 0
    for gruppe, werte in alt["sollIst"].items():
        n = Counter()
        for paar, anzahl in werte.items():
            ziel, ist = paar.split("/")
            muss(type(anzahl) is int and anzahl > 0 and ist in {"offen", "passt", "weicht"},
                 "Ergebnis " + gruppe)
            n[ziel + "/" + ziel] += anzahl
            if ziel != ist:
                abweichend += anzahl
        muss(zeile(n) == zeile(gruppen[gruppe]), "Nenner " + gruppe)
    muss(zeile(abweichend) == zeile(alt["zähler"]["anderesUrteil"]), "Abweichungen im Vorgänger")
    return soll["nachher"]["ausgabe"]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("projekt", type=Path)
    parser.add_argument("beleg", type=Path)
    args = parser.parse_args()
    daten = json.loads(args.beleg.read_bytes(), object_pairs_hook=eindeutig)
    print(prüfen(erwartung(args.projekt), daten))
