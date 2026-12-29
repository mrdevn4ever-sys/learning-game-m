"""Abgleich pausierter Hefte nach Fortsetzung und erneutem Lesen im alten Paket."""

import argparse
from collections import Counter
import hashlib
from pathlib import Path

from journal import prüfen
from matrix import (PROFILE, TIPP, datei, daten, erwartete_schritte, hashwert, muss,
                    protokolle, prüfe_beleg, zeile)


def fortsetzung(fall, heft):
    """Die bisherige Fassung bleibt beim Wiederöffnen im ersten Versuch erhalten."""
    nr = fall["nr"]
    muss(fall["pause"] is True and fall["fassung"] in (1, 2), f"Kein pausierter Altfall {nr}")
    gedreht = fall["fassung"] == 2
    platz = heft["richtig"] if gedreht else 1 - heft["richtig"]
    kanton = {"LU": "Luzern", "BE": "Bern"}[fall["kanton"]]
    kennung = {"kanton": kanton, "code": fall["code"], "nummer": 1}
    for zug in (
        {"zurFrageV2": {}} if gedreht else {"zurFrage": {}},
        {"auswahlV2": {"vertauscht": True}} if gedreht else {"auswahl": {}},
        {"abgeben": {"_0": {"wahl": {"_0": platz}}}},
    ):
        yield {"zeit": 1000 + nr, "aktion": {"stationV1": {"_0": kennung, "_1": zug}}}


def _lesen(ziel, fall, protokoll, soll):
    ort = f"{ziel.name} · Fall {fall['nr']}"
    muss(type(protokoll) is dict and set(protokoll) == {"nr", "eingang", "ausgang", "vorher"}
         and type(protokoll["nr"]) is int and protokoll["nr"] == fall["nr"], ort + " Protokoll")
    roh = datei(ziel, fall).read_bytes()
    muss(hashwert(roh) == protokoll["eingang"] == protokoll["ausgang"], ort + " Dateiprüfsumme")
    schritte = prüfen(roh, fall["profil"])
    muss(zeile(schritte) == zeile(soll), ort + " Ereignisfolge")
    return hashlib.sha256(roh).digest()


def _referenz(fall, heft, beleg):
    richtig = heft["richtig"]
    gut, falsch = heft["antworten"][richtig], heft["antworten"][1 - richtig]
    anfang = f"Gewählt wurde «{falsch}». Hier passt «{gut}». "
    # Das alte Druckheft beschreibt V2. Für V1 dient die alte Swift-Ausgabe
    # als Referenz für die damaligen Fragetexte und Hilfen.
    v2 = fall["fassung"] == 2
    tipp = TIPP if v2 else "Erkläre, was an der anderen Antwort nicht zur Frage passt. Vergleiche mit dem Beispiel."
    prüfe_beleg(fall, beleg, 1, "wahl", False, anfang, " " + tipp, heft if v2 else None)


def abgleich(ziel, liste):
    alt = protokolle(ziel, "alt.jsonl")
    neu = protokolle(ziel, "erneut.jsonl")
    original, erneut = ziel / "original", ziel / "erneut"
    erwartet = set()
    fassungen, profile, kantone = Counter(), Counter(), Counter()
    quelle, gelesen = hashlib.sha256(), hashlib.sha256()
    for (fall, heft, _), ausgang in zip(liste, alt, strict=True):
        nr = fall["nr"]
        soll = list(erwartete_schritte(fall, heft, False))
        davor = _lesen(original, fall, ausgang, soll)
        _referenz(fall, heft, ausgang["vorher"])
        if not fall["pause"]:
            continue
        erwartet.add(datei(erneut, fall))
        rückgabe = next(neu, None)
        danach = _lesen(erneut, fall, rückgabe, soll + list(fortsetzung(fall, heft)))
        muss(zeile(ausgang["vorher"]) == zeile(rückgabe["vorher"]), f"Geänderter Beleg {nr}")
        quelle.update(davor)
        gelesen.update(danach)
        fassungen["zurFrageV2" if fall["fassung"] == 2 else "zurFrage"] += 1
        profile[fall["profil"]] += 1
        kantone[fall["kanton"]] += 1

    # Auch eine zusätzliche JSON-Zeile mit dem Wert null ist unzulässig.
    ende = object()
    muss(next(neu, ende) is ende, "Zusätzliche Zeile in erneut.jsonl")
    muss(set(erneut.rglob("*.json")) == erwartet, "Unerwarteter Bestand erneut gelesener Hefte")
    return dict(fälle=len(erwartet), fassungen=fassungen, profile=profile, kantone=kantone,
                pausiert=quelle.hexdigest(), erneut=gelesen.hexdigest())


def prüfen_rückweg(quelle, vorher, ziel):
    ergebnis = abgleich(ziel, daten(quelle, vorher))
    muss(ergebnis["fälle"] == 5124 and ergebnis["fassungen"] == {"zurFrage": 2562, "zurFrageV2": 2562}
         and ergebnis["kantone"] == {"LU": 2562, "BE": 2562}
         and ergebnis["profile"] == {p: 1708 for p in PROFILE}, "Verteilung der pausierten Hefte")
    return ergebnis


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("quelle", "vorher", "ziel"):
        parser.add_argument(name, type=Path, metavar=name.upper())
    args = parser.parse_args()
    print("RUECKWEG-V1", zeile(prüfen_rückweg(args.quelle, args.vorher, args.ziel)))
