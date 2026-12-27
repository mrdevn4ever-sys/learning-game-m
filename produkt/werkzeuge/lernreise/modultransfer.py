"""Anwendungsfragen mit Lernseite, Varianten A/B und verdeckt beantworteter Gegenprobe abgleichen."""
import argparse
import json

from lernziele import ROOT, eindeutig, fordere

QUELLE = ROOT / "produkt/inhalte/lernreise/modultransfer-v1.json"
ZWEIT = ROOT / "steuerung/werkzeuge/lernreise/modultransfer-antworten.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Modulinhalt.swift"
FELDER = "abschnitt basis frage richtig falsch1 falsch2 tipp grund anschluss vergleich beispiel hinweis1 hinweis2".split()


def laden(pfad):
    return json.loads(pfad.read_text(), object_pairs_hook=eindeutig)


def zeilen(name):
    for zeile in DATEI.with_name(name + ".swift").read_text().splitlines():
        if "|" in zeile:
            yield [s.strip() for s in zeile.split("|")]


def prüfen(daten, zweit):
    ausgang = {(r[0], r[1]): r for name in ("SpracheZahl", "Welt", "Praxis")
                for r in zeilen("Modulfragen" + name)}
    beispiele = {r[0]: r for r in zeilen("Modulbeispiele")}
    ziele = sorted({k[0] for k in ausgang})
    fordere(len(ausgang) == len(beispiele) == 294 and len(ziele) == 147, "Grundpaar")
    idx = {z["abschnitt"]: z for z in daten}
    gegen = {z["frage"]: z for z in zweit}
    fordere(len(daten) == len(zweit) == len(gegen) == 147 and sorted(idx) == ziele, "Umfang")
    for key in ("frage", "beispiel", "anschluss", "grund"):
        fordere(len({z[key] for z in daten}) == 147, key + " doppelt")
    bekannt = {r[2] for r in ausgang.values()} | {r[8].split("~")[0].strip() for r in ausgang.values()}
    bekannt.update(r[2] for r in beispiele.values())
    for ziel in ziele:
        z = idx[ziel]
        fordere(set(z) == set(FELDER) and (ziel, z["basis"]) in ausgang, ziel + " Verknüpfung")
        fordere("modul-v1-" + z["basis"] + "-" + ziel in beispiele, ziel + " Hilfe")
        for feld in FELDER[2:]:
            grenze = 240 if feld == "frage" else 105 if feld in FELDER[3:6] else 225
            wert = z[feld]
            fordere(type(wert) is str and 1 <= len(wert) <= grenze and wert == " ".join(wert.split())
                    and wert.isprintable() and not any(c in wert for c in ('"', "ß", "\\", ";", ":", "@", "|", "~")),
                    ziel + " " + feld + " " + str(wert))
        extra = {z[f] for f in FELDER[6:] + ["frage"]}
        fordere(len(extra) == 8 and extra.isdisjoint(bekannt), ziel + " wiederverwendet")
        wahl = [z[k] for k in FELDER[3:6]]
        p = gegen.get(z["frage"])
        fordere(len(set(wahl)) == 3 and p and set(p) == {"frage", "wahl", "antworten"}
                and sorted(p["antworten"]) == sorted(wahl) and z["richtig"] == p["wahl"], ziel + " Zweitantwort")
    return [idx[z] for z in ziele]


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/modultransfer.py --schreiben\n'
            'extension Modultransfer {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden(QUELLE), laden(ZWEIT)))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Anwendungsfragen")
    print("147 Anwendungsfragen mit Zweitantwort, 147 gelöste Beispiele und 294 Prüfschritte abgeglichen.")
