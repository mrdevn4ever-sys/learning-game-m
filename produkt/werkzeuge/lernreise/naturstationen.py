"""NMG beider Kantone, getrennte Stränge und fest eingebettete Aufgaben prüfen."""
import argparse
import hashlib
import json
import re
import unicodedata
from urllib.parse import urlsplit

from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

STUFEN = ROOT / "docs/lehrplan/primarstufe/NMG.json"
# Bindet insbesondere Fassung, Seiten, Orientierungspunkte und beide Stränge.
REGISTER = "e1d9d6450747b518ceb91f674d9d31856114405260982f20dbfae507f3f39c70"
BEREICHE = ((1, 2, 3), (4, 5, 6), (7, 8, 9), (10, 11, 12))
ANZAHL = (34, 32, 19, 29, 22, 28, 26, 29, 24, 25, 15, 21)
QUELLEN = [PFAD / f"natur-{i:02d}-v1.json" for i in range(1, 13)]
NACHWEIS = PFAD / "natur-quellen-v1.json"
ZIELE = [ROOT / f"produkt/Packages/Sources/TaskEngine/Naturinhalt{i}.swift" for i in range(1, 5)]
VORHER = """1.1.b 1.3.a 2.1.b 2.1.d 2.2.e 2.3.d 2.4.b 2.6.a 3.2.b 3.2.e 3.3.a 3.3.d 3.4.c
4.1.b 4.2.a 4.3.b 4.3.f 4.4.1c 4.4.1e 4.4.1g 5.1.f 5.2.2c 6.2.e 6.3.d 6.3.e 6.4.c
6.5.g 7.3.c 8.2.d 8.3.c 8.3.d 8.4.a 8.4.c 9.1.a 9.1.f 9.2.d 10.1.a 10.1.b 10.1.c
10.1.e 10.1.f 10.3.f 10.5.d 11.3.c 11.4.c 12.3.a 12.5.c""".split()
ALLE = FELDER | {"vorwissen", "impuls", "befund", "begriff", "varianten"}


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
            prüfe(z["url"].startswith(f"https://{kanton.lower()}.lehrplan.ch/lehrplan_printout.php?") and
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
        prüfe(len(verweise) == 351, kanton)
        karten.append(verweise)
    prüfe(karten[0] == karten[1], "Abweichende Bildungsstufen")
    vorher = {"NMG." + c for c in VORHER}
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
            texte = [(f, t[f]) for f in sorted(ALLE - {"klasse", "richtig", "antworten", "varianten"})]
            for f, s in texte + [("antworten", x) for x in a + kurz]:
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
            prüfe(len({form(t[f]) for f in ("wissen", "vorwissen", "impuls", "befund", "auftrag", "tipp", "schritt",
                                              "beispiel", "frage", "warum", "wechsel", "pruefen")}) == 12, c)
            for f in ("titel", "impuls", "befund", "frage", "wechsel"):
                k = (f, form(t[f]))
                prüfe(k not in gesehen, c + " · " + f)
                gesehen.add(k)
        prüfe({t["richtig"] for t in gruppe} == {0, 1}, str(nr))
        prüfe({t["klasse"] for t in gruppe} == set(range(1, 7)), "Klassen in NMG." + str(nr))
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
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/naturstationen.py\n'
            'extension Lernstation {\n    static let natur' + str(i) + ' = #"""\n    [\n    '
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
    print("304 NMG-Stationen über zwölf Bereiche, beide Kantone und vier eingebettete Fassungen geprüft.")
