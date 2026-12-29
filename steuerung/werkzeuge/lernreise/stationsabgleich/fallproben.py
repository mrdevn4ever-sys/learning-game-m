"""Vergleiche die zusätzlichen Fälle mit allen Lehrplanstationen und den bisherigen Wegen."""
from collections import Counter
from pathlib import Path
import sys

from stationen import daten as stationen
from stationsplus import abgleich, erwartet, prüfen, zeilen


def fall(zeile):
    f = zeile.split("|")
    if (len(f) != 6 or not all(v and v.strip() == v for v in f)
            or not 18 <= len(f[1]) <= 250 or "?" not in f[1]
            or f[2].casefold() == f[3].casefold() or max(len(f[2]), len(f[3])) > 115
            or not 10 <= len(f[4]) <= 180 or not 20 <= len(f[5]) <= 260):
        raise ValueError("Felder")
    return f


def main(app, basis):
    alt, offen = erwartet(app)
    pfad = app / "produkt/Packages/Sources/TaskEngine"
    tafeln = stationen(app)
    texte = ("frage", "tipp", "wissen", "warum", "wechsel", "pruefen", "beispiel", "auftrag", "schritt")
    bisher = {tafeln[code][feld].strip().casefold() for _, _, code, *_ in offen for feld in texte}
    fragen, tipps, gruende = set(), set(), set()
    pro_klasse = Counter()
    datei = {}
    fehler = 0
    for name, anzahl in [("Kunst", 164), ("Musik", 116), ("Sport", 189), ("Natur", 183)]:
        p = pfad / ("Falltexte" + name + ".swift")
        kopf, daten, ende = p.read_text(encoding="utf-8").split('"""')
        if not kopf.endswith("static let " + name.lower() + " = #") or ende != "#\n}\n":
            raise ValueError(p)
        liste = daten.strip("\n").splitlines()
        if len(liste) != anzahl:
            raise ValueError((name, len(liste)))
        for row in liste:
            code, frage, ja, nein, tipp, grund = fall(row)
            if code in datei or frage.casefold() in fragen:
                raise ValueError("Fall doppelt " + code)
            if tipp.casefold() in tipps or grund.casefold() in gruende:
                raise ValueError("Identischer Hinweis oder Vergleich " + code)
            if any(text.casefold() in bisher for text in (frage, tipp, grund)):
                raise ValueError("Wiederverwendeter Stationstext " + code)
            pro_klasse[tafeln[code]["klasse"]] += 1
            fragen.add(frage.casefold())
            tipps.add(tipp.casefold())
            gruende.add(grund.casefold())
            datei[code] = p.name
            for probe in [row + "|", row.rsplit("|", 1)[0] + "|", row.replace("?", "."),
                          "|".join((code, frage, ja, ja, tipp, grund))]:
                try:
                    fall(probe)
                except ValueError:
                    fehler += 1
                else:
                    raise ValueError("Ungültige Zeile nicht erkannt")
    if set(datei) != {t[2] for t in offen}:
        raise ValueError("Anderer Stationsbestand")
    soll = {(k, g, c, titel, "fallprobe", b, quelle, datei[c]) for k, g, c, titel, b, quelle in offen}
    kopf, *daten = zeilen(basis, "fallproben")
    if kopf != ["Kanton", "Klasse", "Station", "Titel", "Weiterüben", "Blatt", "Quelle", "Falltexte"]:
        raise ValueError("Spalten")
    abgleich(daten, soll)
    for row in daten:
        for index, wert in [(1, str(int(row[1]) % 6 + 1)), (2, "unbekannt"), (7, "andere.swift")]:
            probe = row.copy()
            probe[index] = wert
            try:
                prüfen(probe, soll)
            except ValueError:
                fehler += 1
            else:
                raise ValueError("Falscher Anschluss nicht erkannt")
    bestand = {t[:3] for t in soll | alt}
    if len(bestand) != 2562 or Counter(t[0] for t in soll | alt) != {"BE": 1582, "LU": 1581}:
        raise ValueError("Bisherige und zusätzliche Wege")
    if pro_klasse != {1: 131, 2: 134, 3: 99, 4: 101, 5: 102, 6: 85}:
        raise ValueError("Jahrgang")
    print("FALLTEXTE-V1", len(fragen), len(tipps), len(gruende), *(pro_klasse[j] for j in range(1, 7)))
    print("FALLPROBEN-V1", len(fragen), len(soll), len(bestand), len(soll | alt), fehler)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(__file__).resolve().parents[4] / "docs/lehrplan")
