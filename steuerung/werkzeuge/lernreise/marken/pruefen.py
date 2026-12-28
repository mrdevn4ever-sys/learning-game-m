"""Sichtprotokoll mit beiden eingebetteten Kantonsregistern und den Stationslisten abgleichen.

Das Programm lädt keine externen Dokumente. Ob die Notizen das jeweilige
Original korrekt wiedergeben, bleibt getrennt von diesem Abgleich zu prüfen.
"""
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import sys

ORDNER = Path(__file__).resolve().parent
RASTER = ORDNER / "sichtung.tsv"
FÄCHER = ["MA", "MI", "D", "FS", "gestalten", "musik", "sport", "NMG"]
SPALTEN = "Kanton Code Zyklus1 Zyklus2 Grund1 Grund2 Orientierung Ausgabe Blatt Quelle Gegenquelle Gegenblatt".split()


def prüfe(bedingung, ort):
    if not bedingung:
        raise ValueError(ort)


def lese(pfad):
    with pfad.open(encoding="utf-8", newline="") as datei:
        return list(csv.DictReader(datei, delimiter="\t", strict=True))


def packe(zeilen, feld):
    result = {}
    for z in zeilen:
        k = feld(z)
        prüfe(k not in result, f"Doppelt {k}")
        result[k] = z
    return result


def lade(root):
    fach = root / "docs/lehrplan"
    quelle = root / "produkt/Packages/Sources/TaskEngine/Primarstufenregister.swift"
    teile = quelle.read_text(encoding="utf-8").split('"""')
    prüfe(len(teile) == 3, "Rohstring")
    swift = json.loads(teile[1])
    katalog = []
    for f in FÄCHER:
        pfad = fach / "primarstufe" / (f + ".json")
        katalog.extend(json.loads(pfad.read_text(encoding="utf-8"))["eintraege"])
    listen = {k: lese(fach / f"stufen-{k}.tsv") for k in ("LU", "BE")}
    return lese(RASTER), katalog, swift, listen


def aufbau(z):
    return z["kanton"], z["code"] + ("/" + z["strang"] if "strang" in z else "")


def marke(c):
    return "fachlich_nicht_vorgesehen" if c in ("-", ">") else c


def auswertung(sicht, katalog, swift, listen):
    index = packe(sicht, lambda z: (z["Kanton"], z["Code"]))
    lokal = packe(katalog, aufbau)
    prüfe(len(lokal) == 596 and lokal.keys() == index.keys(), "Aufbauten")
    ausgabe = {}
    for k in ("LU", "BE"):
        reg = packe(swift[k]["zeilen"], aufbau)
        prüfe(len(reg) == 298 and all(q[0] == k for q in reg), "Profil " + k)
        tabelle = packe(listen[k], lambda z: z["Stufencode"])
        prüfe(len(tabelle) == 1281, "Stufen " + k)
        belegt = set()
        zahlen, marken, status = Counter(), Counter(), Counter()
        for key, daten in reg.items():
            form = index[key]
            ort = k + " " + key[1]
            prüfe(list(form) == SPALTEN and None not in form.values(), "Spalten " + ort)
            prüfe(daten == lokal[key], "Swift " + ort)
            prüfe(daten["ausgabe"] == form["Ausgabe"], "Ausgabe " + ort)
            prüfe(daten["url"] == form["Quelle"] and daten["url"].startswith("https://" + k.lower() + ".lehrplan.ch/"), "Quelle " + ort)
            prüfe(",".join(map(str, daten["seiten"])) == form["Blatt"], "Blatt " + ort)
            prüfe((">" == form["Orientierung"]) == key[1].startswith("MI.2."), "Pfeil " + ort)
            if form["Gegenquelle"]:
                prüfe(form["Gegenblatt"] and all(url.startswith("https://" + k.lower() + ".lehrplan.ch/")
                      for url in form["Gegenquelle"].split(" ")), "Gegenquelle " + ort)
                status["alternativeFundstelle"] += 1
            else:
                prüfe(not form["Gegenblatt"], "Verwaistes Blatt " + ort)
                status["registerFundstelle"] += 1
            for nr in ("1", "2"):
                prüfe(daten["stufen" + nr] == list(form["Zyklus" + nr]), "Zyklus " + nr + " " + ort)
            for feld in ("Grund1", "Grund2", "Orientierung"):
                prüfe(daten[feld.lower()] == marke(form[feld]), feld + " " + ort)
                if form[feld] not in (">", "-"):
                    marken[feld] += 1
            z1, z2 = form["Zyklus1"], form["Zyklus2"]
            for b in sorted(set(z1 + z2)):
                code = daten["code"] + "." + daten.get("strang", "") + b
                prüfe(code not in belegt and code in tabelle, "Stufencode " + code)
                belegt.add(code)
                row = tabelle[code]
                zyklus = "+".join(str(i) for i, c in enumerate([z1, z2], 1) if b in c)
                prüfe((row["Kanton"], row["Zyklen"], row["Quelle"], row["Ausgabe"], row["PDF-Blatt"]) ==
                      (k, zyklus, form["Quelle"], form["Ausgabe"], form["Blatt"].replace(",", " ")), "Tabelle " + code)
                klasse = int(row["Stationsklasse"])
                prüfe(row["Station"] == "station-" + code + "-v1" and row["Stationstitel"].strip(), "Station " + code)
                prüfe(1 <= klasse <= 6 and b in (z1 if klasse <= 2 else z2), "Klasse " + code)
                if code.startswith("FS"):
                    prüfe(klasse >= (3 if code[2] == "1" else 5), "Sprachbeginn " + code)
                if code.startswith("MI.2."):
                    prüfe(klasse not in (3, 4), "Informatik " + code)
                if form["Orientierung"] in z2 and b in z2 and z2.index(b) <= z2.index(form["Orientierung"]):
                    prüfe(klasse <= 4, "Zeitpunkt " + code)
                zahlen[klasse] += 1
        prüfe(belegt == set(tabelle), "Stufenumfang " + k)
        prüfe(marken == {"Grund1": 216, "Grund2": 281, "Orientierung": 192}, "Marken " + k)
        ausgabe[k] = {"aufbauten": len(reg), "stufen": len(belegt), "klassen": [zahlen[i] for i in range(1, 7)],
                      "marken": dict(marken), "sichtung": dict(status)}
    return ausgabe


if __name__ == "__main__":
    root = Path(sys.argv[1]).resolve() if len(sys.argv) == 2 else ORDNER.parents[3]
    info = {"profile": auswertung(*lade(root)), "fachlicheAbnahme": False,
            "sichtungSha256": hashlib.sha256(RASTER.read_bytes()).hexdigest()}
    print("MARKEN-V1", json.dumps(info, ensure_ascii=False, sort_keys=True))
