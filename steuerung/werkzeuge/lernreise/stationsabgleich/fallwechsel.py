"""Prüfe neue Situationen, Lösungen und Ablenker getrennt von der Ausführung im Lernheft."""
from collections import Counter
from pathlib import Path
import sys

from fallproben import fall
from stationen import daten
from stationsplus import abgleich, erwartet, prüfen, zeilen


def texte(app, typ):
    root = app / "produkt/Packages/Sources/TaskEngine"
    index = {}
    for name, anzahl in [("Kunst", 164), ("Musik", 116), ("Sport", 189), ("Natur", 183)]:
        pfad = root / (typ + name + ".swift")
        kopf, roh, ende = pfad.read_text(encoding="utf-8").split('"""')
        if kopf != "extension " + typ + " {\n    static let " + name.lower() + " = #" or ende != "#\n}\n":
            raise ValueError(pfad)
        liste = roh.strip("\n").splitlines()
        if len(liste) != anzahl:
            raise ValueError(name)
        for zeile in liste:
            f = fall(zeile)
            if f[0] in index:
                raise ValueError("Doppelter Code")
            index[f[0]] = f
    return index


def paar(alt, neu):
    if alt[0] != neu[0] or any(alt[i].casefold() == neu[i].casefold() for i in (1, 2, 4, 5)):
        raise ValueError("Gleicher Text oder fremde Station")


def main(app, basis):
    _, offen = erwartet(app)
    codes = {t[2] for t in offen}
    alt, neu = texte(app, "Falltexte"), texte(app, "Fallwechsel")
    if set(alt) != codes or set(neu) != codes or Counter(t[2] for t in offen) != {c: 2 for c in codes}:
        raise ValueError("Profile")
    tafel = daten(app)
    wortlaut = ("frage", "tipp", "wissen", "warum", "wechsel", "pruefen", "beispiel", "auftrag", "schritt")
    station = {tafel[c][k].strip().casefold() for c in codes for k in wortlaut}
    for i in (1, 4, 5):
        alle = {x[c][i].casefold() for x in (alt, neu) for c in codes}
        if len(alle) != 1304 or alle & station:
            raise ValueError("Übernommene Frage, Erklärung oder Hilfe")
    soll = set()
    fehler = 0
    for c in sorted(codes):
        a, b = alt[c], neu[c]
        paar(a, b)
        s = tafel[c]
        soll.add((c, str(s["klasse"]), s["titel"], *a[1:4], *b[1:4]))
        for feld in (0, 1, 2, 4, 5):
            falsch = b.copy()
            falsch[feld] = "fremd" if feld == 0 else a[feld]
            try:
                paar(a, falsch)
            except ValueError:
                fehler += 1
            else:
                raise ValueError("Fremde oder gleiche Angabe blieb unbemerkt")
    kopf, *liste = zeilen(basis, "fallwechsel")
    if kopf != ["Station", "Klasse", "Titel", "Ausgangsfrage", "Passende Wahl", "Andere Wahl",
                "Übertragung", "Passende Wahl der Übertragung", "Andere Wahl der Übertragung"]:
        raise ValueError("Tabellenkopf")
    abgleich(liste, soll)
    for i, row in enumerate(liste):
        for links, rechts in [(4, 5), (7, 8), (3, 6)]:
            kopie = row.copy()
            kopie[links], kopie[rechts] = row[rechts], row[links]
            try:
                prüfen(kopie, soll)
            except ValueError:
                fehler += 1
            else:
                raise ValueError("Verwechslung an Position " + str(i))
    for probe in [liste[:-1], liste + [liste[0]], liste[:-1] + [liste[0]]]:
        try:
            abgleich(probe, soll)
        except ValueError:
            fehler += 1
        else:
            raise ValueError("Lücke oder Doppelung")
    print("FALLWECHSEL-V1", len(soll), len(offen), len(alt) + len(neu), fehler)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(__file__).resolve().parents[4] / "docs/lehrplan")
