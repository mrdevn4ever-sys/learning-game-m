"""Vom kantonalen Register zurück zu den tatsächlichen Stationsdaten."""
import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

FELDER = ("titel", "ziel", "wissen", "auftrag", "tipp", "schritt", "beispiel",
          "frage", "warum", "wechsel", "pruefen", "grenze")
MUSTER = ("Deutschinhalt", "Gestaltungsinhalt[1-3]", "Musikinhalt[1-3]",
          "Naturinhalt[1-4]", "Parallelangebot[1-7]", "Sportinhalt[1-3]",
          "Sprachinhalt[EF]", "Stationsinhalt", "Zusatzinhalt[1-4]")


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def daten(app):
    ordner = app / "produkt/Packages/Sources/TaskEngine"
    dateien = sorted(p for m in MUSTER for p in ordner.glob(m + ".swift"))
    fordere(len(dateien) == len(set(dateien)) == 28, "Stationsdateien")
    tafeln = {}
    for p in dateien:
        text = p.read_text(encoding="utf-8")
        teile = re.findall(r'#"""(.*?)"""#', text, re.S)
        fordere(teile and "extension Lernstation {" in text, p.name)
        for teil in teile:
            for station in json.loads(teil):
                code = station["code"]
                fordere(code and code not in tafeln, f"Doppelter Code {code}")
                tafeln[code] = station
    return tafeln


def register(app, ort):
    p = app / f"docs/lehrplan/stufen-{ort}.tsv"
    with p.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f, delimiter="\t", quoting=csv.QUOTE_NONE))


def prüfe(ort, zeilen, tafeln):
    codes = set()
    werte = {key: Counter() for key in FELDER}
    klassen = Counter()
    for z in zeilen:
        code = z["Stufencode"]
        fordere(z["Kanton"] == ort and code not in codes, f"{code} Zuordnung")
        fordere(code in tafeln and z["Station"] == f"station-{code}-v1", f"{code} Verweis")
        codes.add(code)
        s = tafeln[code]
        nr = s["klasse"]
        fordere(type(nr) is int and 1 <= nr <= 6 and str(nr) == z["Stationsklasse"],
                f"{code} Klasse")
        fordere(z["Zyklen"] in ("1", "2", "1+2") and
                ("1" if nr <= 2 else "2") in z["Zyklen"].split("+"), f"{code} Zyklus")
        klassen[nr] += 1
        fordere(s["titel"] == z["Stationstitel"], f"{code} Titel")
        fordere(z["Quelle"].startswith(f"https://{ort.lower()}.lehrplan.ch/") and
                re.fullmatch(r"[1-9][0-9]*( [1-9][0-9]*)*", z["PDF-Blatt"]),
                f"{code} Fundstelle")
        for key in FELDER:
            t = s.get(key)
            fordere(isinstance(t, str) and t.strip(), f"{code} {key}")
            werte[key][t.strip()] += 1
        fordere(s["auftrag"].strip() != s["wechsel"].strip(), f"{code} Wechsel")
        a, index = s.get("antworten"), s.get("richtig")
        fordere(isinstance(a, list) and len(a) >= 2 and
                all(isinstance(x, str) and x.strip() for x in a) and
                len({x.strip() for x in a}) == len(a), f"{code} Antwortmöglichkeiten")
        fordere(type(index) is int and 0 <= index < len(a), f"{code} Lösungsindex")
    fordere(len(codes) == 1281 and set(klassen) == set(range(1, 7)), f"{ort} Umfang")
    return codes, {"zeilen": len(codes), "klassen": dict(klassen),
                   "verschieden": {k: len(v) for k, v in werte.items()}}


def vergleich(app):
    tafeln = daten(app)
    ergebnis = {}
    paare = []
    for ort in ("LU", "BE"):
        codes, ergebnis[ort] = prüfe(ort, register(app, ort), tafeln)
        paare.append(codes)
    fordere(paare[0] | paare[1] == set(tafeln), "Station ohne kantonalen Bezug")
    ergebnis["gemeinsam"] = len(paare[0] & paare[1])
    ergebnis["stationen"] = len(tafeln)
    return ergebnis


if __name__ == "__main__":
    print("STATIONSABGLEICH-V1", json.dumps(vergleich(Path(sys.argv[1])), sort_keys=True))
