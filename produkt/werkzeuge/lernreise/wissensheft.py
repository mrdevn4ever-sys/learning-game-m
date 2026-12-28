"""Prüft drei datierte Bände und erzeugt die dritte Lieferung mit ihren Anwendungsaufgaben."""
import argparse
from collections import Counter
import json
import re
from urllib.parse import urlsplit

import wissen
import wissensband
from lernziele import ROOT, fordere

KARTEN = wissen.ORDNER / "wissen-v3.json"
BELEGE = wissen.ORDNER / "wissen-quellen-v3.json"
DATEI = ROOT / "produkt/Packages/Sources/TaskEngine/WissenDrei.swift"
FALL = "frage passend andere tipp grund".split()
BEREICHE = {
    "rechnen": "zahlen zahlreihe flaeche rund daten",
    "sprache": "wortart zeichen wortbau satz sinn",
    "region": "luzern bern alpen seen alltag",
    "klang": "saiten blasen schlag tanz textil",
}


def bestand():
    alt = wissen.prüfen(wissen.laden(wissen.QUELLE), wissen.laden(wissen.BELEGE))
    return alt + wissensband.prüfen(alt, wissen.laden(wissensband.KARTEN), wissen.laden(wissensband.BELEGE))


def zuordnung(e):
    k = e["karte"]
    return {**{f: k[f] for f in ("stand", "quelle", "url", "beleg")}, "sha256": wissen.prüfsumme(e)}


def prüfen(alt, neu, belege):
    fordere(len(alt) == 60 and type(neu) is list and len(neu) == 60, "Umfang")
    fordere(type(belege) is dict and len(belege) == 60, "Quellen")
    themen = set()
    for i, (bereich, gruppe) in enumerate((b, g) for b, gruppen in BEREICHE.items() for g in gruppen.split()):
        drei = neu[3*i:3*i+3]
        for e in drei:
            fordere(type(e) is dict and set(e) == {"bereich", "thema", "karte", "fall"}, gruppe)
            fordere(e["bereich"] == bereich and e["thema"] == drei[0]["thema"], gruppe)
            k, f = e["karte"], e["fall"]
            fordere(type(k) is dict and set(k) == set(wissen.FELDER + ["begriffe", "weiter"]), "Karte")
            fordere(type(f) is dict and set(f) == set(FALL), "Aufgabenfelder")
            fordere(type(k["begriffe"]) is list and len(k["begriffe"]) >= 5, gruppe)
            fordere(type(k["weiter"]) is list and len(k["weiter"]) == 2, gruppe)
            for feld in [e["thema"]] + [k[n] for n in wissen.FELDER] + k["begriffe"] + k["weiter"] + list(f.values()):
                fordere(type(feld) is str and feld == " ".join(feld.split()) and 2 <= len(feld) <= 300
                        and feld.isprintable(), gruppe + " Text " + str(feld))
                if feld != k["url"]:
                    fordere(not any(c in feld for c in ('"', "\u00df", "\\", ";", ":", "@", "<", ">", "www.")),
                            "Zeichen " + feld)
            name = k["id"]
            fordere(re.fullmatch(gruppe + "-[a-z]+", name), name)
            u = urlsplit(k["url"])
            fordere(u.scheme == "https" and u.netloc == u.hostname and len(u.path) > 1 and not u.query
                    and (not u.fragment or re.fullmatch("page=[1-9][0-9]*", u.fragment)), name + " Adresse")
            fordere(k["stand"] == "28.12.2026" and len(k["beleg"]) > 50 and len(k["kurz"]) <= 110
                    and len(k["warum"]) > len(k["kurz"]) and len({k[n] for n in wissen.FELDER}) == len(wissen.FELDER),
                    name + " Erklärung")
            fordere(all(s.endswith("?") and len(s) <= 160 for s in (k["frage"], k["irrtum"], f["frage"])), name)
            fordere(len(set(k["begriffe"])) == len(k["begriffe"]) and
                    all(len(s) <= 160 and all(c.isalnum() or c in " ?!.,-«»’'/" for c in s)
                        for s in k["begriffe"] + [k["titel"], k["frage"], k["irrtum"]]), name + " Suche")
            fordere(len(set(f.values())) == 5 and f["frage"] not in k.values()
                    and max(len(f[n]) for n in ("passend", "andere")) <= 80, name + " Aufgabe")
            fordere(belege.get(name) == zuordnung(e), name + " Beleg oder Text verändert")
        themen.add(drei[0]["thema"])
        namen = {e["karte"]["id"] for e in drei}
        for e in drei:
            k = e["karte"]
            fordere(set(k["weiter"]) == namen - {k["id"]}, gruppe + " Verweis")
    alle = alt + [e["karte"] for e in neu]
    fordere(len(themen) == 20, "Themen")
    for n in ("id", "titel", "kurz", "anders", "warum", "richtig", "probiere", "probe", "url", "beleg"):
        fordere(len({k[n] for k in alle}) == 120, n)
    fragen = Counter(s for k in alle for s in [k["frage"], k["irrtum"]])
    fragen.update(e["fall"]["frage"] for e in neu)
    fordere(len(fragen) == 300, "Doppelte Frage")
    return neu


def quelle(neu):
    text = json.dumps(neu, ensure_ascii=False, indent=1, sort_keys=True)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/wissensheft.py --schreiben\n'
            'extension Wissensbibliothek {\n    static let bandDrei = #"""\n' + text + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    swift = quelle(prüfen(bestand(), wissen.laden(KARTEN), wissen.laden(BELEGE)))
    if parser.parse_args().schreiben:
        DATEI.write_text(swift)
    fordere(DATEI.read_text() == swift, "Dritter Band weicht vom geprüften Inhalt ab")
