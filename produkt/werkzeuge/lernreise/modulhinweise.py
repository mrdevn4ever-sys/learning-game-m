"""Bindet die beiden Prüfschritte des Grundpaars an die tatsächlich sichtbaren Antworten."""
import argparse
import json

from lernziele import ROOT, eindeutig, fordere

QUELLE = ROOT / "produkt/inhalte/lernreise/modulhinweise-v1.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Modulhinweistext.swift"


def laden():
    return json.loads(QUELLE.read_bytes(), object_pairs_hook=eindeutig)


def grundpaar():
    for name in ("SpracheZahl", "Welt", "Praxis"):
        for zeile in DATEI.with_name("Modulfragen" + name + ".swift").read_text().splitlines():
            if "|" in zeile:
                f = [s.strip() for s in zeile.split("|")]
                yield "modul-v1-" + f[1] + "-" + f[0], f


def prüfen(daten):
    alt = dict(grundpaar())
    liste = {r["id"]: r for r in daten}
    fordere(len(liste) == len(daten) == len(alt) == 294 and set(liste) == set(alt), "Kennungen")
    texte = set()
    for id_, f in alt.items():
        d = liste[id_]
        fordere(set(d) == {"id", "frage", "wege"} and d["frage"] == f[2], "Frage " + id_)
        fordere(len(d["wege"]) == 2, "Anzahl " + id_)
        for w, option in zip(d["wege"], f[4:6]):
            fordere(set(w) == {"wahl", "text"} and w["wahl"] == option, "Zuordnung " + id_)
            t = w["text"]
            fordere(type(t) is str and 15 <= len(t) <= 185 and t.isprintable()
                    and t == " ".join(t.split()) and not any(c in t for c in ('"', "ß", "\\", ";", ":", "|", "~"))
                    and t not in f and t not in texte, "Hinweis " + id_ + " " + str(t))
            texte.add(t)
    return [liste[k] for k in alt]


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/modulhinweise.py --schreiben\n'
            'extension Modulhinweis {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden()))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Prüfschritte")
    print("294 Grundfragen mit 588 zugeordneten Prüfschritten abgeglichen.")
