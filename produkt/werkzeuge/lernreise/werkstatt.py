"""Versionsgebundene Werkstätten auf Konsistenz mit beiden Primarstufenprofilen prüfen."""
import argparse
from collections import Counter
import json
import re
from lernziele import ROOT, fordere, eindeutig

INHALT = ROOT / "produkt/inhalte/lernreise"
ENGINE = ROOT / "produkt/Packages/Sources/TaskEngine"


def lade(pfad):
    return json.loads(pfad.read_text(encoding="utf-8"), object_pairs_hook=eindeutig)


def index():
    text = (ENGINE / "Primarstufenregister.swift").read_text(encoding="utf-8")
    daten = json.loads(text.split('"""')[1], object_pairs_hook=eindeutig)
    return {ort: {z["code"] + "." + z.get("strang", "") + b: z for z in p["zeilen"]
                  for b in z["stufen1"] + z["stufen2"]} for ort, p in daten.items()}


def sprache(daten, stufen):
    erwartung = {(fach, klasse) for fach in ("englisch", "franzoesisch") for klasse in range(3, 7)}
    gesehen = set()
    for z in daten:
        fach, klasse = z["fach"], z["stufe"]
        fordere((fach, klasse) in erwartung and z["id"] == f"{fach}-{klasse}-post-v1", "Sprachprofil")
        erwartung.remove((fach, klasse))
        plan = {"englisch": {"LU": "FS1E", "BE": "FS2E"},
                "franzoesisch": {"LU": "FS2F", "BE": "FS1F"}}[fach]
        soll = {ort: code + ".1.C.1.a" for ort, code in plan.items() if klasse >= 5 or code.startswith("FS1")}
        fordere(z["codes"] == soll and all(c in stufen[k] for k, c in soll.items()), "Sprachbezug")
        fordere(z["ziel"] and z["vorwissen"] and len(z["meldungen"]) == 2, "Nachrichtenpaar")
        for m in z["meldungen"]:
            fordere(m["ton"].strip() and m["ton"] not in gesehen and m["ton"] not in m["auftrag"],
                    "Doppelte oder vorweggenommene Nachricht")
            gesehen.add(m["ton"])
            fordere(2 <= len(m["teile"]) <= 3 and m["tipp"] and m["ordnung"] and m["beispiel"]
                    and type(m["reihenfolge"]) is bool, "Nachricht")
            rahmen = m.get("rahmen")
            fordere(isinstance(rahmen, list) and rahmen, "Fehlender Satzrahmen")
            paare = set()
            for paar in rahmen:
                fordere(isinstance(paar, dict) and set(paar) == {"anfang", "ende"} and
                        all(isinstance(w, str) for w in paar.values()), "Satzrahmen")
                key = tuple(" ".join(paar[k].casefold().split()) for k in ("anfang", "ende"))
                fordere(any(key) and key not in paare, "Leerer oder mehrdeutiger Satzrahmen")
                paare.add(key)
            formen = set()
            for teil in m["teile"]:
                fordere(len(teil["formen"]) > 1 and teil["verwechselt"] and teil["hilfe"].strip(), "Vergleich")
                for wert in teil["formen"] + teil["verwechselt"]:
                    key = wert.lower().strip()
                    fordere(key and key not in formen, "Mehrdeutiger Abschnitt " + key)
                    formen.add(key)
    fordere(not erwartung, "Unvollständige Auswahl")


def forschen(daten, stufen):
    fächer = {"deutsch": "D", "nmg": "NMG", "informatik": "MI"}
    auswahl = {"vermutungen": "passend", "gruende": "grund", "folgeideen": "folgeindex"}
    texte = {"id", "code", "titel", "ziel", "vorwissen", "einstieg", "frage", "beobachtung",
             "hilfe", "darstellung", "erklaerung", "folgefrage", "folgegrund", "grenze"}
    felder = texte | {"klasse"} | set(auswahl) | set(auswahl.values())
    klassen = Counter()
    bereiche = set()
    einzeln = {feld: set() for feld in ("id", "titel", "einstieg", "beobachtung", "folgefrage")}

    def lesbar(wert):
        return isinstance(wert, str) and wert and wert.isprintable() and wert == wert.strip()

    for z in daten:
        fordere(set(z) == felder and all(lesbar(z[k]) for k in texte), "Felder oder Text im Forscherfall")
        for feld, gesehen in einzeln.items():
            wert = z[feld].casefold()
            fordere(wert not in gesehen, "Doppelter Eintrag " + feld)
            gesehen.add(wert)
        klasse = z["klasse"]
        fach = z["id"].split("-")[0]
        fordere(type(klasse) is int and klasse in range(1, 7) and fach in fächer and
                re.fullmatch(f"{fach}-{klasse}-[a-z0-9]+-forschen-v1", z["id"]), "Fallprofil")
        klassen[fach, klasse] += 1
        code = z["code"]
        fordere(code.startswith(fächer[fach] + "."), "Fremdes Fach " + code)
        zyklus = "stufen1" if klasse <= 2 else "stufen2"
        for ort in ("LU", "BE"):
            zeile = stufen[ort].get(code)
            fordere(zeile and zeile["kanton"] == ort and code[-1] in zeile[zyklus],
                    f"Stufe oder Zyklus {ort} {code}")
        if fach == "nmg":
            bereiche.add(code.split(".")[1])
        vorgriff = klasse in (3, 4) and code.startswith("MI.2.")
        fordere(vorgriff == z["grenze"].startswith("Vorgriff auf die 5. Klasse."), "Vorgriff " + code)
        for feld, schlüssel in auswahl.items():
            optionen = z[feld]
            fordere(isinstance(optionen, list) and len(optionen) == 3 and all(map(lesbar, optionen)) and
                    len({x.casefold() for x in optionen}) == 3, "Optionen " + feld)
            fordere(type(z[schlüssel]) is int and z[schlüssel] in range(3), "Auswahl " + schlüssel)
        fordere(len({z[k] for k in ("hilfe", "darstellung", "erklaerung")}) == 3,
                "Gleiche Hilfen " + z["id"])
        fordere(z["frage"] != z["folgefrage"] and z["vermutungen"] != z["folgeideen"],
                "Wiederholte Folgeaufgabe " + z["id"])
    fordere(klassen == {(f, k): 2 for f in fächer for k in range(1, 7)}, "Fälle pro Klasse und Fach")
    fordere(bereiche == {str(i) for i in range(1, 13)}, "NMG-Bereiche")


def erzeuge(datei, typ, prüfung, stufen, schreiben):
    quelle = lade(INHALT / (datei + "-v1.json"))
    fordere(quelle["version"] == 1 and quelle["sprache"] == "de-CH" and
            quelle["recht"] == "Eigene Schulbeispiele für Chnobel", "Version oder Herkunft")
    daten = quelle["familien"]
    prüfung(daten, stufen)
    roh = json.dumps(daten, ensure_ascii=False, sort_keys=True, indent=1)
    fordere('"""' not in roh and "\\#" not in roh and "\u00df" not in roh, "Textmarker")
    swift = ('// Erzeugt mit produkt/werkzeuge/lernreise/werkstatt.py --schreiben\n'
             f'extension {typ} {{\n    static let inhalt = #"""\n' + roh + '\n"""#\n}\n')
    ziel = ENGINE / (typ + "Inhalt.swift")
    if schreiben:
        ziel.write_text(swift, encoding="utf-8")
    fordere(ziel.read_bytes() == swift.encode("utf-8"), "Veraltet " + ziel.name)
    print(f"{typ} · {len(daten)} Familien konsistent")


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--schreiben", action="store_true")
    args = cli.parse_args()
    stufen = index()
    erzeuge("sprachmittlung", "Sprachmittlung", sprache, stufen, args.schreiben)
    erzeuge("forschen", "Forscherfall", forschen, stufen, args.schreiben)


if __name__ == "__main__":
    main()
