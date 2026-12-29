"""Folgeangebote aus den geprüften Stationslisten je Klasse und Kanton zählen."""
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path

FÄCHER = {
    "D": "Deutsch", "MA": "Mathematik", "NMG": "Natur, Mensch, Gesellschaft",
    "BG": "Bildnerisches Gestalten", "TTG": "Textiles und Technisches Gestalten",
    "MI": "Medien und Informatik", "MU": "Musik", "BS": "Bewegung und Sport",
    "FS1E": "Englisch", "FS2E": "Englisch", "FS1F": "Französisch", "FS2F": "Französisch",
}
SPRACHEN = {"LU": {"FS1E", "FS2F"}, "BE": {"FS1F", "FS2E"}}
QUER = "Zusammenleben und Umwelt"


def lesen(root):
    ordner = Path(root) / "docs" / "lehrplan"
    daten = {}
    for name in ("stufen-LU", "stufen-BE", "fallwechsel", "fallproben", "stationsplus"):
        with (ordner / (name + ".tsv")).open(encoding="utf-8", newline="") as datei:
            daten[name] = list(csv.DictReader(datei, delimiter="\t"))
    daten["fachuebersicht"] = (ordner / "fachuebersicht.md").read_text(encoding="utf-8")
    return daten


def prüfen(gültig, schlüssel):
    if not gültig:
        raise ValueError(schlüssel)


def auswerten(daten):
    register = {}
    gruppen = defaultdict(list)
    for ort in SPRACHEN:
        for s in daten["stufen-" + ort]:
            code, klasse = s["Stufencode"], s["Stationsklasse"]
            k = (ort, code)
            fach = code.partition(".")[0]
            prüfen(s["Kanton"] == ort and k not in register and fach in FÄCHER, k)
            prüfen(klasse in list("123456") and ("1" if int(klasse) <= 2 else "2") in s["Zyklen"].split("+"), k)
            if fach.startswith("FS"):
                prüfen(fach in SPRACHEN[ort] and int(klasse) >= (3 if fach.startswith("FS1") else 5), k)
            prüfen(s["Station"] == "station-" + code + "-v1" and s["Stationstitel"].strip(), k)
            prüfen(s["Quelle"].startswith("https://" + ort.lower() + ".lehrplan.ch/"), k)
            register[k] = s
            gruppen[ort, FÄCHER[fach], klasse].append(k)
        prüfen(sum(k[0] == ort for k in register) == 1281, ort)

    paare = {}
    for p in daten["fallwechsel"]:
        code = p["Station"]
        prüfen(code not in paare and p["Ausgangsfrage"].strip() != p["Übertragung"].strip(), code)
        for suffix in ("", " der Übertragung"):
            wahl = {p[t + suffix].strip() for t in ("Passende Wahl", "Andere Wahl")}
            prüfen(len(wahl) == 2 and "" not in wahl, code)
        prüfen(p["Ausgangsfrage"].strip() and p["Übertragung"].strip(), code)
        paare[code] = p

    wege = defaultdict(set)
    for name in ("stationsplus", "fallproben"):
        for z in daten[name]:
            ort, code, ziel = z["Kanton"], z["Station"], z["Weiterüben"]
            k = (ort, code)
            s = register.get(k)
            prüfen(s and ziel not in wege[k], k)
            prüfen((s["Stationsklasse"], s["Stationstitel"], s["PDF-Blatt"], s["Quelle"]) ==
                   (z["Klasse"], z["Titel"], z["Blatt"], z["Quelle"]), k)
            if name == "fallproben":
                p = paare.get(code)
                prüfen(ziel == "fallprobe" and p and not wege[k], k)
                prüfen((p["Klasse"], p["Titel"]) == (z["Klasse"], z["Titel"]), k)
            else:
                prüfen(ziel in ("paar", "wort-schreiben", "wort-verstehen", "satz")
                       or (ziel.startswith(("kurz-", "spur-")) and "-" + z["Klasse"] + "-" in ziel), k)
            wege[k].add(ziel)
    prüfen(len(paare) == 652 and {(o, c) for c in paare for o in SPRACHEN} ==
           {k for k, w in wege.items() if "fallprobe" in w}, "Fragenpaare")
    prüfen(register.keys() == wege.keys(), "Lücke im Register")
    for k, w in wege.items():
        fach = k[1].partition(".")[0]
        prüfen(("paar" in w) == (fach in {"D", "MA"}), k)
        wörter = {"wort-verstehen", "wort-schreiben", "satz"}
        prüfen(wörter <= w if fach.startswith("FS") else w.isdisjoint(wörter), k)
    prüfen(Counter(o for (o, _), w in wege.items() for _ziel in w) == {"LU": 1581, "BE": 1582}, "Angebote")

    ergebnis, gesehen = [], set()
    ort = None
    for zeile in daten["fachuebersicht"].splitlines():
        if zeile.startswith("## "):
            ort = {"## Luzern": "LU", "## Deutschsprachiges Bern": "BE"}.get(zeile)
        teile = [x.strip() for x in zeile.split("|")]
        if not ort or len(teile) != 9 or teile[2] not in list("123456"):
            continue
        _, fach, klasse, lektionen, abschnitte, fragen, stationen, auftrag, _ = teile
        gruppe = (ort, fach, klasse)
        prüfen(gruppe not in gesehen and int(lektionen) > 0 and int(fragen) == 3 * int(abschnitte) > 0, gruppe)
        gesehen.add(gruppe)
        codes = gruppen.get(gruppe, [])
        if fach == QUER:
            prüfen(not codes and stationen == "fachübergreifend" and auftrag, gruppe)
        else:
            prüfen(codes and str(len(codes)) == stationen, gruppe)
        menge = Counter(w.partition("-")[0] for k in codes for w in wege[k])
        einzeln = sum(len(wege[k]) == 1 for k in codes)
        ergebnis.append([ort, fach, klasse, len(codes), einzeln, len(codes) - einzeln] +
                        [menge[x] for x in ("fallprobe", "paar", "kurz", "spur", "wort", "satz")])
    quer = {(o, QUER, i) for o in SPRACHEN for i in "123456"}
    prüfen(gesehen == set(gruppen) | quer and len(gesehen) == 120, "Klassen")
    return ergebnis


def tabellen(zeilen):
    for kanton in SPRACHEN:
        print("## " + ("Luzern" if kanton == "LU" else "Deutschsprachiges Bern") + "\n")
        print("| Fach | Klasse | Stationen | Genau ein Weg | Mehrere | Fall | Paar | Kurz | Forschen | Wort | Satz |")
        print("|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|")
        gesamt = [0] * 9
        for ort, fach, klasse, *werte in zeilen:
            if ort != kanton:
                continue
            gesamt = [a + b for a, b in zip(gesamt, werte)]
            felder = ["–"] * 9 if fach == QUER else list(map(str, werte))
            print("| " + " | ".join([fach, klasse, *felder]) + " |")
        print("| **Gesamt** | 1–6 | " + " | ".join(map(str, gesamt)) + " |\n")


if __name__ == "__main__":
    tabellen(auswerten(lesen(Path(sys.argv[1]))))
