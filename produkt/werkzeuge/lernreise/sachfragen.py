"""Prüft Zahlenrollen, Aufgabentexte und unabhängige Nachrechnungen."""
import argparse
import json
import re
from lernziele import ROOT, eindeutig, fordere

QUELLE = ROOT / "produkt/inhalte/lernreise/sachfragen-v1.json"
ZWEIT = ROOT / "steuerung/werkzeuge/lernreise/sachfragen-zweitantworten.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Sachinhalt.swift"
PLAN = (
    "zusammen weg unterschied fehlen",
    "zusammen unterschied gruppen verteilen",
    "weg fehlen gruppen packen",
    "unterschied gruppen verteilen packen",
    "zusammen fehlen gruppen verteilen",
    "weg unterschied gruppen packen",
)


def laden(p):
    return json.loads(p.read_text(), object_pairs_hook=eindeutig)


def prüfen(daten, zweit):
    fordere(len(daten) == len(zweit) == 48, "48 Sachfragen")
    index = {z["frage"]: z for z in zweit}
    fordere(len(index) == len({z["frage"] for z in daten}) == len({z["id"] for z in daten}) == 48, "Eindeutigkeit")
    werte = {}
    for k, zeile in enumerate(PLAN, 1):
        for n, art in enumerate(zeile.split(), 1):
            for teil in "ab":
                name = f"k{k}-{n}{teil}"
                z = next((w for w in daten if w["id"] == name), None)
                fordere(z and set(z) == {"id", "frage", "klasse", "modell", "a", "b", "einheit", "hinweis", "probe"}
                        and type(z["klasse"]) is int and z["klasse"] == k and z["modell"] == art, name)
                a, b = z["a"], z["b"]
                fordere(all(type(v) is int and 1 <= v <= 9999 for v in (a, b)) and a != b and b > 1, name)
                fordere(sorted(int(w) for w in re.findall("[0-9]+", z["frage"])) == sorted([a, b]), name)
                for feld, start, ende in (("frage", 40, 160), ("einheit", 1, 32), ("hinweis", 25, 160), ("probe", 25, 160)):
                    text = z[feld]
                    fordere(isinstance(text, str) and start <= len(text) <= ende and text == " ".join(text.split())
                            and not any(c in text for c in ("ß", ":", ";", "\\", '"', "\n", "\r"))
                            and (feld == "frage" or not any(c.isdigit() for c in text)), name + feld)
                if art in ("packen", "verteilen"):
                    fordere(a % b == 0, name)
                    wert = a // b
                elif art == "gruppen":
                    wert = a * b
                else:
                    wert = a + b if art == "zusammen" else a - b
                fordere(0 < wert and max(a, b, wert) <= (20, 100, 1000, 99999, 99999, 99999)[k-1], name)
                if teil == "b":
                    alt = werte[name[:-1]]
                    fordere(a != alt[0] and b != alt[1] and wert != alt[2], name + " Transfer")
                werte[name[:-1]] = (a, b, wert)
                probe = index.get(z["frage"])
                fordere(probe and type(probe["soll"]) is int and probe["soll"] == wert and not probe["einwand"]
                        and probe["einheit"] == z["einheit"] and probe["modell"] == art, name + " Gegenprobe")
    for feld in ("hinweis", "probe"):
        fordere(len({z[feld] for z in daten}) == 48, feld)
    return daten


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/sachfragen.py --schreiben\n'
            'extension Sachfrage {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden(QUELLE), laden(ZWEIT)))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Sachfragen")
    print("48 Sachfragen in 24 Paaren mit getrennter Berechnung, Einheit und Modell abgeglichen.")
