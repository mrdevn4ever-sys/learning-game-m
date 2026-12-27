"""Gleicht die eingebetteten Wissenskarten mit dem datierten Quellenregister ab."""
import argparse
import hashlib
import json
import re
from urllib.parse import urlsplit

from lernziele import ROOT, eindeutig, fordere

ORDNER = ROOT / "produkt/inhalte/lernreise"
QUELLE = ORDNER / "wissen-v1.json"
BELEGE = ORDNER / "wissen-quellen-v1.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Wissensinhalt.swift"
FELDER = "id titel frage kurz anders warum irrtum richtig probiere probe quelle url beleg stand".split()


def laden(pfad):
    return json.loads(pfad.read_text(), object_pairs_hook=eindeutig)


def prüfsumme(karte):
    text = json.dumps(karte, ensure_ascii=False, sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(text.encode()).hexdigest()


def prüfen(daten, belege):
    fordere(len(daten) == len(belege) == 24, "24 Karten")
    idx = {k["id"]: k for k in daten}
    fordere(len(idx) == 24 and set(idx) == set(belege), "Zuordnung")
    for feld in ["titel", "frage", "kurz", "anders", "warum", "irrtum", "richtig", "probiere", "probe", "url", "beleg"]:
        fordere(len({k[feld] for k in daten}) == 24, feld)
    for prefix in ("kultur-", "natur-"):
        fordere(sum(i.startswith(prefix) for i in idx) == 12, prefix)
    for name, k in idx.items():
        fordere(re.fullmatch(r"(natur|kultur)-[a-z]+", name) and set(k) == set(FELDER + ["weiter", "begriffe"]), name)
        fordere(type(k["begriffe"]) is list and len(set(k["begriffe"])) == len(k["begriffe"]) >= 2, name)
        for text in [k[f] for f in FELDER] + k["begriffe"]:
            fordere(type(text) is str and text == " ".join(text.split()) and 2 <= len(text) <= 300
                    and (text == k["url"] or not any(c in text for c in ('"', "ß", "\\", ";", ":", "@", "<", ">"))), name + " Text " + str(text))
        fordere(len({k[f] for f in FELDER}) == len(FELDER) and all(k[f].endswith("?") for f in ("frage", "irrtum"))
                and len(k["kurz"]) <= 110 and len(k["warum"]) > len(k["kurz"]), name)
        links = k["weiter"]
        fordere(type(links) is list and len(set(links)) == len(links) == 2 and name not in links, name)
        for i in links:
            fordere(i in idx and set(idx[i]["weiter"]) | {i} == set(links) | {name}, name + " Netz")
        u = urlsplit(k["url"])
        fordere(u.scheme == "https" and u.hostname and u.netloc == u.hostname and len(u.path) > 1
                and not u.query and not u.fragment and k["stand"] == "27.12.2026", name + " Quelle")
        fordere(belege[name] == {"stand": k["stand"], "quelle": k["quelle"], "url": k["url"],
                                 "sha256": prüfsumme(k)}, name + " abweichende Fassung")
    return daten


def quelle(daten):
    body = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/wissen.py --schreiben\n'
            'extension Wissenskarte {\n    static let inhalt = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    daten = prüfen(laden(QUELLE), laden(BELEGE))
    swift = quelle(daten)
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Abweichende Wissenskarten")
    print(f"24 Wissenskarten mit {sum(len(k['begriffe']) for k in daten)} Suchformen und 48 Querverweisen geprüft.")
