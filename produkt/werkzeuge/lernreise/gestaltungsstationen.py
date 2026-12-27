"""Gestaltungsstationen, beide Kantone, getrennte Stränge und eingebettete Fassungen prüfen."""
import argparse
import hashlib
import json
import re
import unicodedata
from urllib.parse import urlsplit

from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

STUFEN = ROOT / "docs/lehrplan/primarstufe/gestalten.json"
# Bindet insbesondere Fassung, Seiten, Orientierungspunkte und beide Stränge.
REGISTER = "877b5f116cd6e3981317bef34274cdef9a2430cd364bd9495fcf0f8ec531c952"
BEREICHE = ((1, 2), (3, 4), (5, 6))
ANZAHL = (14, 32, 8, 3, 28, 10)
QUELLEN = [PFAD / f"gestalten-{i:02d}-v1.json" for i in range(1, 7)]
NACHWEIS = PFAD / "gestalten-quellen-v1.json"
ZIELE = [ROOT / f"produkt/Packages/Sources/TaskEngine/Gestaltungsinhalt{i}.swift" for i in range(1, 4)]
VORHER = """BG.1.A.2.2d BG.2.A.2.1a BG.2.A.2.1c BG.2.A.2.2b BG.2.B.1.1a BG.2.B.1.1b BG.2.B.1.2a
BG.2.B.1.2b BG.2.B.1.3a BG.2.B.1.3b BG.2.B.1.4a BG.2.B.1.4b BG.2.B.1.5b BG.2.C.1.2b
BG.2.C.1.2c BG.2.C.1.3b BG.2.C.1.3c BG.2.C.1.3d BG.2.C.1.6b BG.2.C.2.a BG.2.C.2.c
BG.2.D.1.1b BG.3.B.1.1b BG.3.B.1.2a TTG.1.A.1.a TTG.1.A.1.b TTG.1.B.1.1b TTG.1.B.1.2a
TTG.1.B.2.b TTG.2.A.1.b TTG.2.A.2.b TTG.2.A.3.a TTG.2.A.3.b TTG.2.B.1.1a TTG.2.B.1.3a
TTG.2.B.1.3b TTG.2.B.1.3c TTG.2.B.1.4c TTG.2.C.1.2a TTG.2.C.1.2b TTG.2.D.1.2a TTG.2.D.1.3a
TTG.2.D.1.3b TTG.2.D.1.4b TTG.2.E.1.1a TTG.2.E.1.1b TTG.3.B.1.a""".split()
ALLE = FELDER | {"ideen", "merkmal", "begriff", "varianten"}


def bereich(code):
    return int(code.split(".")[1]) + (3 if code.startswith("TTG.") else 0)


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
            prüfe(z["url"] == f"https://{kanton.lower()}.lehrplan.ch/container/{kanton}_DE_Fachbereich_GES.pdf" and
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
        prüfe(len(verweise) == 142, kanton)
        karten.append(verweise)
    prüfe(karten[0] == karten[1], "Abweichende Bildungsstufen")
    vorher = set(VORHER)
    prüfe(len(vorher) == 47 and vorher < karten[0].keys(), "Vorheriger Stand")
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
            ideen = t["ideen"]
            prüfe(type(ideen) is list and len(ideen) == 2 and
                  all(type(v) is str and len(v) <= 112 for v in ideen) and
                  len({form(v).removesuffix(".") for v in ideen}) == 2, c + " · Entwürfe")
            schlüssel = ("ideen", tuple(sorted(map(form, ideen))))
            prüfe(schlüssel not in gesehen, c + " · gleiche Ideen")
            gesehen.add(schlüssel)
            texte = [(f, t[f]) for f in sorted(ALLE - {"klasse", "richtig", "antworten", "varianten", "ideen"})]
            for f, s in texte + [("antworten", x) for x in a + kurz + ideen]:
                ort = c + " · " + f
                prüfe(type(s) is str and s == s.strip() and 0 < len(s) <= 850, ort)
                prüfe(all(z.isprintable() or z in "\u00a0\u202f\u2009" for z in s), ort)
                prüfe(not any(z in s for z in ('"""', "\\#(", "ß", ":", ";", "<", ">", "@", "*")), ort)
                prüfe(bool(re.fullmatch(r"[^«»]*(?:«[^«»]+»[^«»]*)*", s)), ort)
            prüfe(len({form(s).removesuffix(".") for s in a + kurz}) == 2 + len(kurz) and
                  all(len(s.encode()) <= 600 and form(s).removesuffix(".") for s in kurz) and
                  len({form(s) for s in a}) == 2 and all(isinstance(wert(s), str)
                  and len(s.encode()) <= 600 and any(z.isalpha() for z in s) for s in a), c + " · Auswahl")
            prüfe(t["merkmal"].endswith("?") and t["merkmal"] != t["frage"], c + " · Beobachtungsfrage")
            prüfe(form(t["begriff"]) in form(t["wissen"]), c + " · Begriff fehlt")
            prüfe(len({form(t[f]) for f in ("wissen", "auftrag", "tipp", "schritt",
                                              "beispiel", "frage", "warum", "wechsel", "pruefen")}) == 9, c)
            for f in ("titel", "auftrag", "frage", "wechsel", "merkmal"):
                k = (f, form(t[f]))
                prüfe(k not in gesehen, c + " · " + f)
                gesehen.add(k)
        prüfe({t["richtig"] for t in gruppe} == {0, 1}, str(nr))
    for fach in (gruppen[:3], gruppen[3:]):
        prüfe({t["klasse"] for g in fach for t in g} == set(range(1, 7)), "Klassen je Fach")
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
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/gestaltungsstationen.py\n'
            'extension Lernstation {\n    static let gestalten' + str(i) + ' = #"""\n    [\n    '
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
    print("95 Gestaltungsstationen über sechs Bereiche, beide Kantone und drei eingebettete Fassungen geprüft.")
