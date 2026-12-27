"""Praktische Jahresaufträge, Verweise und getrennt gewählte Antworten abgleichen."""
import argparse
import json
import re

from lernziele import ROOT, eindeutig, fordere

QUELLE = ROOT / "produkt/inhalte/lernreise/jahresaufgaben-v1.json"
ZWEIT = ROOT / "steuerung/werkzeuge/lernreise/jahresantworten-v1.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Jahresinhalt.swift"
GRENZEN = dict(titel=48, auftrag=280, tipp=144, schritt=168, kriterium=160, beispiel=300, frage=210,
               grund=200, wechsel=185, probe=220)


def laden(pfad):
    return json.loads(pfad.read_text(), object_pairs_hook=eindeutig)


def text(wert, länge, stelle):
    fordere(type(wert) is str and 1 <= len(wert) <= länge and wert == " ".join(wert.split())
            and not any(c in wert for c in ('"', "ß", "\\", ";", ":", "@", "<", ">")), stelle + " Text " + str(wert))


def prüfen(daten, zweit):
    muster = r'Transferaufgabe\(id: "([^"]+)", fach: \.(\w+), stufe: (\d),\s+titel: "([^"]+)",\s+frage: "([^"]+)"'
    alt = re.findall(muster, DATEI.with_name("Transferaufgabe.swift").read_text())
    idx = {z["bezug"]: z for z in daten}
    fordere(len(alt) == len(daten) == len(idx) == len(zweit) == 64, "Umfang")
    nachfrage = {z["frage"]: z for z in zweit}
    fordere(len(nachfrage) == 64, "Doppelte Gegenprobe")
    for key in ["titel", "auftrag", "frage", "beispiel", "wechsel", "probe", "grund"]:
        fordere(len({z[key] for z in daten}) == 64, key + " doppelt")
    for id_, fach, stufe, titel, frage in alt:
        z = idx.get(id_, {})
        fordere(set(z) == set(GRENZEN) | {"bezug", "richtig", "antworten"}, id_)
        for key, grenze in GRENZEN.items():
            text(z[key], grenze, id_ + "/" + key)
        fordere(len(set(z[key] for key in GRENZEN)) == len(GRENZEN), id_ + " gleiche Darstellung")
        fordere(titel != z["titel"] and frage not in (z["frage"], z["auftrag"], z["wechsel"]), id_ + " Kapitel")
        if fach in ("englisch", "franzoesisch"):
            fordere(re.match(r"^«[^«»]+» .+", z["auftrag"]), id_ + " Hörtext")
        wahl = z["antworten"]
        fordere(type(wahl) is list and len(wahl) == 2 and wahl[0] != wahl[1] and
                type(z["richtig"]) is int and z["richtig"] in (0, 1), id_ + " Wahl")
        for wert in wahl:
            text(wert, 110, id_)
        p = nachfrage.get(z["frage"])
        fordere(p and set(p) == {"frage", "wahl", "antworten"} and sorted(p["antworten"]) == sorted(wahl)
                and wahl[z["richtig"]] == p["wahl"], id_ + " Zweitantwort")
    return [idx[i] | {"fach": f, "stufe": int(n)} for i, f, n, _, _ in alt]


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/jahresaufgaben.py --schreiben\n'
            'extension Jahresauftrag {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    swift = quelle(prüfen(laden(QUELLE), laden(ZWEIT)))
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Jahresaufgaben")
    print("64 Jahresaufträge, eigene Kontrollfragen mit Zweitantwort und 64 veränderte Aufträge abgeglichen.")
