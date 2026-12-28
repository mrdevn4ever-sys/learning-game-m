"""Tagesaufgaben mit registrierten Stationen und den beiden Klassenfolgen verbinden."""
import argparse
import csv
import io
import json

from lernziele import ROOT, eindeutig, fordere

PFAD = ROOT / "produkt/inhalte/lernreise"
QUELLE = PFAD / "tageswege-v1.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Tagesinhalt.swift"
PLAN = ROOT / "docs/lehrplan"
NACHWEIS = PLAN / "tageswege.tsv"
FELDER = "bruecke einstieg vergleich knacknuss weg".split()
PRÄFIX = {"ma": ["MA"], "mathematik": ["MA"], "deutsch": ["D"], "informatik": ["MI"],
          "nmg": ["NMG"], "bne": ["NMG", "MI"], "gestalten": ["BG"], "technik": ["TTG"],
          "musik": ["MU"], "sport": ["BS"], "englisch": ["FS1E", "FS2E"], "franzoesisch": ["FS1F", "FS2F"]}


def laden(pfad):
    return json.loads(pfad.read_bytes(), object_pairs_hook=eindeutig)


def lesen():
    angebote = {}
    for k in ("LU", "BE"):
        with (PLAN / f"stufen-{k}.tsv").open(encoding="utf-8") as f:
            daten = list(csv.DictReader(f, delimiter="\t"))
        angebote[k] = {r["Stufencode"]: r for r in daten}
        fordere(len(daten) == len(angebote[k]) == 1281, "Stufenregister")
    return angebote


def prüfen(daten, angebote, fragen):
    fordere(isinstance(daten, list) and len(daten) == 155, "155 Tageswege")
    ziele = {r["abschnitt"]: r for r in fragen}
    fordere(len(ziele) == len(fragen) == 147, "Kurzaufgaben")
    einmal = set()
    beleg = {}
    codes = set()
    for z in daten:
        fordere(isinstance(z, dict) and set(z) == {"ziel", "code", *FELDER}
                and all(isinstance(t, str) for t in z.values()), "Pflichtfelder")
        ziel, code = z["ziel"], z["code"]
        fordere(ziel in ziele and code not in codes, "Zuordnung " + ziel)
        codes.add(code)
        fach, klasse = ziel.split("-")[:2]
        bereich = code.split(".")[0]
        fordere(bereich in PRÄFIX[fach], "Fach " + ziel)
        for feld in FELDER:
            t = z[feld]
            fordere(t == t.strip() and t.isprintable() and 12 <= len(t) <= 180 and
                    not any(c in t for c in ["@", ":", ";", "ß", "|", "\\", '"""']) and
                    t not in einmal and t not in ziele[ziel].values(), f"{ziel} · {feld}")
            einmal.add(t)
        zahl = 0
        for k, register in angebote.items():
            r = register.get(code)
            if r is None:
                continue
            if bereich.startswith("FS"):
                erlaubt = ("FS1E", "FS2F") if k == "LU" else ("FS1F", "FS2E")
                fordere(bereich in erlaubt, "Sprachfolge " + ziel)
            fordere(r["Kanton"] == k and r["Stationsklasse"] == klasse and r["Quelle"] and r["PDF-Blatt"] and
                    r["Station"] == "station-" + code + "-v1" and r["Zuordnung"] == "Teilbezug", "Station " + ziel)
            fordere((k, ziel) not in beleg, "Doppelter Weg " + ziel)
            beleg[k, ziel] = [k, klasse, fach, ziel, z["bruecke"], r["Stationstitel"], code,
                              r["Aufbau"], r["Quelle"], r["PDF-Blatt"], r["Ausgabe"]]
            zahl += 1
        fordere(zahl == (1 if bereich.startswith("FS") else 2), "Sprachfolge " + ziel)
    for k, früh in (("LU", "englisch"), ("BE", "franzoesisch")):
        soll = {ziel for ziel in ziele if not ziel.startswith(("englisch-", "franzoesisch-"))
                or ziel.startswith(früh + "-") or int(ziel.split("-")[1]) >= 5}
        fordere({ziel for ort, ziel in beleg if ort == k} == soll, "Angebot " + k)
    fordere(len(beleg) == 285, "Kantonszuordnungen")
    return [beleg[key] for key in sorted(beleg)]


def tabelle(zeilen):
    ziel = io.StringIO()
    writer = csv.writer(ziel, delimiter="\t", lineterminator="\n")
    writer.writerow(["Kanton", "Klasse", "Bereich", "Kurzaufgabe", "Verbindung", "Station",
                     "Stufencode der Station", "Aufbau", "Quelle", "PDF-Blatt", "Ausgabe"])
    writer.writerows(zeilen)
    return ziel.getvalue()


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/tageswege.py --schreiben\n'
            'extension Tagesweg {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    wege = laden(QUELLE)
    liste = prüfen(wege, lesen(), laden(PFAD / "freifragen-v1.json"))
    for pfad, wert in ((DATEI, quelle(wege)), (NACHWEIS, tabelle(liste))):
        if args.schreiben:
            pfad.write_bytes(wert.encode())
        fordere(pfad.read_bytes() == wert.encode(), "Abweichung " + pfad.name)
    print("147 Ziele, 155 Aufgabenpaare, 285 kantonale Wege mit Stationsquelle geprüft.")
