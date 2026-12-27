"""Sportplanung, beide Kantone, getrennte Stränge und eingebettete Fassungen prüfen."""
import argparse
import hashlib
import json
import re
import unicodedata
from urllib.parse import urlsplit

from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

STUFEN = ROOT / "docs/lehrplan/primarstufe/sport.json"
# Bindet insbesondere Fassung, Seiten, Orientierungspunkte und beide Stränge.
REGISTER = "de5c155b6ce980d6a0eac06b85b4b9703e0e52cb06556df2f54daaef8c31620f"
BEREICHE = ((1, 2), (3, 4), (5, 6))
ANZAHL = (31, 36, 23, 27, 13, 20)
QUELLEN = [PFAD / f"sport-{i:02d}-v1.json" for i in range(1, 7)]
NACHWEIS = PFAD / "sport-quellen-v1.json"
ZIELE = [ROOT / f"produkt/Packages/Sources/TaskEngine/Sportinhalt{i}.swift" for i in range(1, 4)]
VORHER = """1.A.1.3c 1.A.1.3d 1.A.1.3e 3.B.1.1e 3.C.1.1c 3.C.1.2a 3.C.1.2c 4.A.1.a
4.A.1.b 4.A.1.c 4.A.1.d 4.B.1.2a 4.B.1.4b 4.B.1.4c 4.B.1.4d 4.B.1.5a""".split()
ALLE = FELDER | {"folge", "begriff", "varianten"}


def bereich(code):
    return int(code.split(".")[1])


def index(zeilen):
    prüfe(hashlib.sha256(json.dumps(zeilen, ensure_ascii=False, sort_keys=True).encode()).hexdigest() == REGISTER,
          "Geänderte Lehrplanfassung neu abgleichen")
    karten = []
    for kanton, datum in (("LU", "2016-02-29"), ("BE", "2016-06-23")):
        verweise = {}
        for z in zeilen:
            if z["kanton"] != kanton:
                continue
            code = z["code"]
            prüfe(z["url"] == f"https://{kanton.lower()}.lehrplan.ch/container/{kanton}_DE_Fachbereich_BS.pdf" and
                  z["ausgabe"] == datum, code)
            for stufe in set(z["stufen1"] + z["stufen2"]):
                c = code + "." + z.get("strang", "") + stufe
                prüfe(c not in verweise, c)
                klassen = {1, 2} if stufe in z["stufen1"] else set()
                if stufe in z["stufen2"]:
                    punkt = z["orientierung"]
                    if punkt == "fachlich_nicht_vorgesehen":
                        klassen.update((3, 4, 5, 6))
                    else:
                        klassen.update((3, 4) if stufe <= punkt else (5, 6))
                verweise[c] = klassen
        prüfe(len(verweise) == 166, kanton)
        karten.append(verweise)
    prüfe(karten[0] == karten[1], "Abweichende Bildungsstufen")
    vorher = {"BS." + c for c in VORHER}
    prüfe(len(vorher) == 16 and vorher < karten[0].keys(), "Vorheriger Stand")
    return {c: k for c, k in karten[0].items() if c not in vorher}


def form(s):
    return " ".join(unicodedata.normalize("NFC", s).casefold().replace("’", "'").split())


def prüfen(gruppen, zeilen):
    prüfe(tuple(map(len, gruppen)) == ANZAHL, "Anzahl je Bereich")
    felder = index(zeilen)
    gesehen = set()
    codes = set()
    for nr, gruppe in enumerate(gruppen, 1):
        for t in gruppe:
            prüfe(type(t) is dict and set(t) == ALLE, "Felder")
            c = t["code"]
            prüfe(type(c) is str and c in felder and c not in codes and bereich(c) == nr, str(c))
            codes.add(c)
            prüfe(type(t["klasse"]) is int and t["klasse"] in felder[c], c + " · Klasse")
            prüfe(type(t["richtig"]) is int and t["richtig"] in (0, 1), c + " · Lösung")
            a = t["antworten"]
            prüfe(type(a) is list and len(a) == 2, c)
            kurz = t["varianten"]
            prüfe(type(kurz) is list and 1 <= len(kurz) <= 3, c + " · Varianten")
            folge = t["folge"]
            prüfe(type(folge) is list and len(folge) == 3 and all(type(s) is str and len(s) <= 64 for s in folge)
                  and len({form(s).removesuffix(".") for s in folge}) == 3, c + " · Plan")
            folgenschlüssel = ("folge", tuple(sorted(map(form, folge))))
            prüfe(folgenschlüssel not in gesehen, c + " · gleiche Karten")
            gesehen.add(folgenschlüssel)
            texte = [(f, t[f]) for f in sorted(ALLE - {"klasse", "richtig", "antworten", "varianten", "folge"})]
            for f, s in texte + [("antworten", x) for x in a + kurz + folge]:
                ort = c + " · " + f
                prüfe(type(s) is str and s == s.strip() and 0 < len(s) <= 850, ort)
                prüfe(all(z.isprintable() or z in "\u00a0\u202f\u2009" for z in s), ort)
                prüfe(not any(z in s for z in ('"""', "\\#(", "ß", ":", ";", "<", ">", "@", "*")), ort)
                prüfe(bool(re.fullmatch(r"[^«»]*(?:«[^«»]+»[^«»]*)*", s)), ort)
            prüfe(len({form(s).removesuffix(".") for s in a + kurz}) == 2 + len(kurz) and
                  all(len(s.encode()) <= 600 and form(s).removesuffix(".") for s in kurz) and
                  len({form(s) for s in a}) == 2 and all(isinstance(wert(s), str)
                  and len(s.encode()) <= 600 and any(z.isalpha() for z in s) for s in a), c + " · Auswahl")
            prüfe(form(t["begriff"]) in form(t["wissen"]), c + " · Begriff fehlt")
            prüfe(len({form(t[f]) for f in ("wissen", "auftrag", "tipp", "schritt",
                                              "beispiel", "frage", "warum", "wechsel", "pruefen")}) == 9, c)
            for f in ("titel", "auftrag", "frage", "wechsel"):
                k = (f, form(t[f]))
                prüfe(k not in gesehen, c + " · " + f)
                gesehen.add(k)
        prüfe({t["richtig"] for t in gruppe} == {0, 1}, str(nr))
        prüfe({t["klasse"] for t in gruppe} == set(range(1, 7)), "Klassen in BS." + str(nr))
    prüfe(codes == felder.keys(), "Unvollständiger Stufenabgleich")
    return [t for g in gruppen for t in g]


def fachquellen(links, daten):
    codes = {t["code"] for t in daten}
    prüfe(type(links) is dict and links and links.keys() <= codes, "Quellencodes")
    for c, urls in links.items():
        prüfe(type(urls) is list and urls and len(urls) == len(set(urls)), c)
        for url in urls:
            prüfe(type(url) is str and url.isascii() and not any(ch.isspace() for ch in url), c)
            z = urlsplit(url)
            prüfe(z.scheme == "https" and z.hostname and z.username is None and z.password is None, c)


def daten():
    return prüfen([laden(q) for q in QUELLEN], laden(STUFEN)["eintraege"])


def erzeugen(alle, i):
    teile = [json.dumps(t, ensure_ascii=False, separators=(",", ":")) for t in alle if bereich(t["code"]) in BEREICHE[i-1]]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/sportstationen.py\n'
            'extension Lernstation {\n    static let sport' + str(i) + ' = #"""\n    [\n    '
            + ",\n    ".join(teile) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    schreiben = parser.parse_args().schreiben
    alle = daten()
    fachquellen(laden(NACHWEIS), alle)
    for i, ziel in enumerate(ZIELE, 1):
        ausgabe = erzeugen(alle, i).encode()
        if schreiben:
            ziel.write_bytes(ausgabe)
        prüfe(ziel.read_bytes() == ausgabe, "Abweichender Stationsinhalt " + str(i))
    print("150 Sportstationen über sechs Bereiche, beide Kantone und drei eingebettete Fassungen geprüft.")
