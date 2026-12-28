"""Prüft beide Lieferungen und die Verweise vor der Einbettung ins Swift-Paket."""
import argparse
import json
import re
from urllib.parse import urlsplit

import wissen
from lernziele import ROOT, fordere

ORDNER = wissen.ORDNER
KARTEN = ORDNER / "wissen-v2.json"
BELEGE = ORDNER / "wissen-quellen-v2.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/Wissensband.swift"
THEMEN = "technik weltall wetter erde schweiz geschichte karte kunst pflanzen wald tierwelt stoffe".split()
STAND = "28.12.2026"


def zuordnung(k):
    return {"stand": k["stand"], "quelle": k["quelle"], "url": k["url"], "sha256": wissen.prüfsumme(k)}


def prüfen(alt, neu, belege):
    fordere(len(alt) == 24 and type(neu) is list and len(neu) == 36, "Zwei Lieferungen erwartet")
    fordere(type(belege) is dict and len(belege) == 36, "36 Belege erwartet")
    for k in neu:
        fordere(type(k) is dict and set(k) == set(wissen.FELDER) | {"begriffe", "weiter"}, "Felder")
        fordere(type(k["begriffe"]) is list and len(k["begriffe"]) >= 5, "Suchformen")
        for feld in [k[f] for f in wissen.FELDER] + k["begriffe"]:
            fordere(type(feld) is str and feld == " ".join(feld.split()) and 2 <= len(feld) <= 300
                    and feld.isprintable(), "Text " + str(feld))
            if feld != k["url"]:
                fordere(not any(c in feld for c in ('"', "ß", "\\", ";", ":", "@", "<", ">", "www.")),
                        "Zeichen " + feld)
        name = k["id"]
        fordere(re.fullmatch("[a-z]+-[a-z]+", name) and name.split("-")[0] in THEMEN, name)
        u = urlsplit(k["url"])
        fordere(u.scheme == "https" and u.netloc == u.hostname and len(u.path) > 1
                and not u.query and not u.fragment and k["stand"] == STAND, name + " Quellenadresse")
        fordere(len({k[f] for f in wissen.FELDER}) == len(wissen.FELDER) and len(k["beleg"]) > 50
                and len(k["kurz"]) <= 110 and len(k["warum"]) > len(k["kurz"]), name + " Erklärung")
        fordere(all(k[f].endswith("?") and len(k[f]) <= 160 for f in ("frage", "irrtum")), name + " Frage")
        fordere(len(set(k["begriffe"])) == len(k["begriffe"]) and all(len(w) <= 160 for w in k["begriffe"]),
                name + " Suchformen")
        fordere(type(k["weiter"]) is list and len(k["weiter"]) == 2
                and all(type(i) is str for i in k["weiter"]), name + " Nachbarn")
        fordere(belege.get(name) == zuordnung(k), name + " Beleg oder Text verändert")
    for feld in ["id", "titel", "frage", "kurz", "anders", "warum", "irrtum", "richtig", "probiere", "probe", "url", "beleg"]:
        fordere(len({k[feld] for k in alt + neu}) == 60, "Doppelt · " + feld)
    for thema in THEMEN:
        gruppe = [k for k in neu if k["id"].startswith(thema + "-")]
        fordere(len(gruppe) == 3, thema)
        namen = {k["id"] for k in gruppe}
        for k in gruppe:
            fordere(set(k["weiter"]) == namen - {k["id"]}, k["id"] + " Themenwechsel")
    return neu


def quelle(neu):
    body = json.dumps(neu, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/wissensband.py --schreiben\n'
            'extension Wissenskarte {\n    static let bandZwei = #"""\n' + body + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    args = parser.parse_args()
    alt = wissen.prüfen(wissen.laden(wissen.QUELLE), wissen.laden(wissen.BELEGE))
    neu = prüfen(alt, wissen.laden(KARTEN), wissen.laden(BELEGE))
    swift = quelle(neu)
    if args.schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Zweiter Wissensband im Paket weicht ab")
    print(f"60 Wissenskarten mit {sum(len(k['begriffe']) for k in alt + neu)} Suchformen und 120 Querverweisen geprüft.")
