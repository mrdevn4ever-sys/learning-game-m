"""Fachübergreifende Ergänzungen mit genauer Zuordnung zu den beiden Stufenregistern."""
import argparse
import hashlib
import json
import re
import unicodedata
from urllib.parse import urlsplit
from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

NAMES = ("sprache", "welt", "atelier", "medien")
STUFEN = ROOT / "docs/lehrplan/primarstufe"
REG = "D FS NMG MI sport musik gestalten".split()
REGISTER = "5958c5441af2f4650586f1d0b38835ccec0108c7f41923c7334cff8790bb47fb"
QUELLEN = [PFAD / ("zusatz-" + n + "-v1.json") for n in NAMES]
NACHWEIS = PFAD / "zusatz-quellen-v1.json"
ZIELE = [ROOT / f"produkt/Packages/Sources/TaskEngine/Zusatzinhalt{i}.swift" for i in range(1, 5)]
VORSCHLÄGE = frozenset("""BG.1.A.2.2d BG.2.B.1.1b BG.2.B.1.2a BG.2.B.1.2b BG.2.B.1.4a BG.2.B.1.4b BG.2.C.1.2b
BG.2.C.1.2c BG.2.C.1.3b BG.2.C.1.6b BG.2.D.1.1b BS.4.B.1.4d D.2.A.1.b D.2.B.1.c D.2.B.1.f
D.2.B.1.g D.2.C.1.f D.2.C.1.g D.4.F.1.a D.4.F.1.d D.5.A.1.b D.6.A.1.e FS1E.3.A.1.a
FS1E.3.A.1.b FS1E.3.B.1.b FS1E.3.C.1.a FS1E.4.A.1.a FS1E.5.B.1.a FS1E.5.D.1.a
FS1F.3.B.1.a FS1F.3.B.1.b FS1F.3.C.1.a FS1F.4.A.1.a FS1F.4.A.1.b FS1F.5.B.1.a
FS1F.5.D.1.a FS2E.3.A.1.a FS2E.3.B.1.b FS2E.3.C.1.a FS2E.4.A.1.a FS2E.5.D.1.a
FS2F.3.C.1.a FS2F.4.A.1.a FS2F.4.A.1.b FS2F.5.D.1.a MI.2.1.a MI.2.1.d MI.2.1.f MI.2.2.b
MU.4.C.1.c MU.5.A.1.b MU.5.A.1.d MU.6.A.1.1b MU.6.A.1.2a NMG.1.1.b NMG.10.5.d NMG.11.3.c
NMG.12.5.c NMG.2.1.b NMG.2.3.d NMG.3.3.d NMG.3.4.c NMG.4.1.b NMG.4.3.f NMG.4.4.1c
NMG.4.4.1g NMG.5.1.f NMG.6.2.e NMG.6.3.d NMG.8.2.d NMG.8.3.c NMG.8.4.a NMG.8.4.c
NMG.9.1.a NMG.9.2.d TTG.1.B.2.b TTG.2.A.2.b TTG.2.A.3.a TTG.2.B.1.1a TTG.2.C.1.2a
TTG.2.C.1.2b TTG.2.D.1.2a TTG.2.D.1.3a TTG.2.D.1.3b TTG.2.E.1.1a""".split())
MEDIEN = {"MI.1.2.a", "MI.1.2.c", "MI.1.2.d"}
FELDER_PRO_FACH = {
    "MA": "",
    "D": "impuls", "FS": "impuls wort sinn varianten zielsprache",
    "NMG": "befund impuls vorwissen begriff varianten", "MI": "befund impuls vorwissen begriff varianten",
    "BG": "ideen merkmal begriff varianten", "TTG": "ideen merkmal begriff varianten",
    "MU": "motiv begriff varianten", "BS": "folge begriff varianten",
}


def fassungen():
    return [z for name in REG for z in laden(STUFEN / (name + ".json"))["eintraege"]]


def stufenindex(zeilen, bindung, zielcodes):
    prüfe(hashlib.sha256(json.dumps(zeilen, ensure_ascii=False, sort_keys=True).encode()).hexdigest() == bindung,
          "Lehrplanfassung, Ausgaben, Seiten und Zuordnungen erneut prüfen")
    result = {}
    for z in zeilen:
        for stufe in set(z["stufen1"] + z["stufen2"]):
            c = z["code"] + "." + z.get("strang", "") + stufe
            if c not in zielcodes:
                continue
            klassen = {1, 2} if stufe in z["stufen1"] else set()
            if stufe in z["stufen2"]:
                punkt = z["orientierung"]
                if c.startswith(("MI.2.", "FS2")):
                    klassen.update((5, 6))
                elif punkt == "fachlich_nicht_vorgesehen":
                    klassen.update((3, 4, 5, 6))
                else:
                    klassen.update((3, 4) if stufe <= punkt else (5, 6))
            gruppe = result.setdefault(c, {})
            prüfe(z["kanton"] not in gruppe, c)
            gruppe[z["kanton"]] = (klassen, z["url"], z["seiten"])
    prüfe(set(result) == zielcodes, "Stufen fehlen")
    for c, gruppe in result.items():
        erwartet = {"LU"} if c.startswith(("FS1E", "FS2F")) else {"BE"} if c.startswith(("FS1F", "FS2E")) else {"LU", "BE"}
        prüfe(set(gruppe) == erwartet, c + " · Kanton")
    return result


def index(zeilen):
    prüfe(len(VORSCHLÄGE) == 85 and len(VORSCHLÄGE | MEDIEN) == 88, "Stufen fehlen")
    return stufenindex(zeilen, REGISTER, VORSCHLÄGE | MEDIEN)


def norm(s):
    return " ".join(unicodedata.normalize("NFC", s).replace("’", "'").split()).replace(" ?", "?").replace(" !", "!")


def text(s, ort):
    prüfe(type(s) is str and s.strip() == s and 0 < len(s) <= 850, ort)
    prüfe(all(ch.isprintable() or ch in "\u00a0\u202f\u2009\n" for ch in s), ort)
    prüfe(not any(x in s for x in ('"""', "\\#(", "ß", "://", ";", "<", ">", "@")), ort)


def stationen(gruppen, plan, belege, namen, anzahl, gruppeFür):
    prüfe(type(belege) is dict and set(belege) == set(plan), "Quellenverzeichnis")
    prüfe([len(g) for g in gruppen] == list(anzahl), "Bestand je Gruppe")
    gesehen, codes, daten = set(), set(), []
    for gruppe, name in zip(gruppen, namen, strict=True):
        for t in gruppe:
            c = t["code"]
            prüfe(type(c) is str and c in plan and c not in codes, "Fremde oder doppelte Stufe " + str(c))
            codes.add(c)
            fach = "FS" if c.startswith("FS") else c.split(".")[0]
            soll = gruppeFür(c, fach)
            prüfe(type(t) is dict and name == soll and set(t) == FELDER | set(FELDER_PRO_FACH[fach].split()), c + " · Felder")
            prüfe(type(t["klasse"]) is int and all(t["klasse"] in k[0] for k in plan[c].values()), c + " · Klasse")
            prüfe(type(t["richtig"]) is int and t["richtig"] in (0, 1), c + " · Lösung")
            a, v = t["antworten"], t.get("varianten", [])
            prüfe(type(a) is list and len(a) == 2 and type(v) is list and len(v) <= 3, c)
            for f, s in t.items():
                if f in ("richtig", "klasse", "zielsprache"):
                    continue
                for wort in s if f in ("ideen", "folge", "antworten", "varianten") else [s]:
                    text(wort, c + " · " + f)
            for s in a + v:
                if fach == "MA":
                    prüfe(len(s.encode()) <= 600, c)
                    continue
                prüfe(len(s.encode()) <= 600 and (isinstance(wert(s), str) or
                      (c == "MI.2.2.b" and s == "5" and s in v and s not in a and a[t["richtig"]] == "Er endet bei 5.")), c + " · Freitext")
            if fach == "MA":
                formen = [wert(x) for x in a]
                prüfe(len(set(formen)) == 2 and all(isinstance(x, str) for x in formen) ==
                      any(isinstance(x, str) for x in formen), c + " · Numerisches Antwortpaar")
            elif fach in ("D", "FS"):
                formen = [norm(x) for x in a + v]
            else:
                prüfe(v and t["begriff"].casefold() in t["wissen"].casefold(), c + " · Begriff oder Kurzform")
                formen = [norm(x).lower().removesuffix(".") for x in a + v]
            prüfe(len(set(formen)) == len(formen) and all(x != "" for x in formen), c + " · Doppeldeutige Antwort")
            if fach == "FS":
                prüfe(type(t["zielsprache"]) is bool and norm(t["wort"]).casefold() in norm(t["impuls"]).casefold(), c + " · Wort")
                for f in ("impuls", "sinn", "wort"):
                    prüfe(len(t[f].encode()) <= 600 and "«" not in t[f], c + " · " + f)
            if fach in ("BG", "TTG"):
                prüfe(t["merkmal"].endswith("?") and type(t["ideen"]) is list and
                      len(t["ideen"]) == len(set(t["ideen"])) == 2 and all(len(x) <= 112 for x in t["ideen"]), c)
            if fach == "BS":
                prüfe(type(t["folge"]) is list and len(t["folge"]) == len(set(t["folge"])) == 3 and
                      all(len(x) <= 64 for x in t["folge"]), c)
            if fach == "MU":
                prüfe(re.fullmatch("[CDEFG-]{8}", t["motiv"]), c)
            for f in ("titel", "auftrag", "frage", "wechsel", "impuls", "befund", "motiv", "merkmal"):
                if f not in t:
                    continue
                schlüssel = f, norm(t[f]).casefold()
                prüfe(schlüssel not in gesehen, c + " · Wiederholung " + f)
                gesehen.add(schlüssel)
            prüfe(len({norm(t[f]).casefold() for f in ("wissen", "tipp", "schritt", "beispiel", "warum", "pruefen")}) == 6, c)
            q = belege[c]
            prüfe(set(q) == {"teil", "grenze", "quellen"} and type(q["quellen"]) is list, c + " · Belege")
            for f in ("teil", "grenze"):
                text(q[f], c + " · " + f)
            for url in q["quellen"]:
                teile = urlsplit(url)
                prüfe(teile.scheme == "https" and teile.hostname and teile.username is None and teile.password is None
                      and not any(ch.isspace() for ch in url), c + " · URL")
            for _, url, seiten in plan[c].values():
                prüfe(any(url + "#page=" + str(n) in q["quellen"] for n in seiten), c + " · Fundstelle " + url)
            daten.append(t)
    prüfe(codes == set(plan), "Unvollständiger Bestand")
    return daten


def prüfen(gruppen, zeilen, belege):
    def gruppeFür(c, fach):
        return "medien" if c in MEDIEN else "welt" if fach in {"NMG", "MI"} else "sprache" if fach in {"D", "FS"} else "atelier"

    daten = stationen(gruppen, index(zeilen), belege, NAMES, (33, 25, 27, 3), gruppeFür)
    prüfe({t["klasse"] for t in daten if t["code"].startswith("MI.")} == set(range(1, 7)), "Medienklassen")
    return daten


def daten():
    return prüfen([laden(q) for q in QUELLEN], fassungen(), laden(NACHWEIS))


def erzeugen(gruppe, i):
    zeilen = [json.dumps(t, ensure_ascii=False, separators=(",", ":")) for t in gruppe]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/zusatzstationen.py\n'
            'extension Lernstation {\n    static let ergänzung' + str(i) + ' = #"""\n    [\n    '
            + ",\n    ".join(zeilen) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    schreiben = parser.parse_args().schreiben
    gruppen = [laden(q) for q in QUELLEN]
    prüfen(gruppen, fassungen(), laden(NACHWEIS))
    for i, (gruppe, ziel) in enumerate(zip(gruppen, ZIELE, strict=True), 1):
        ausgabe = erzeugen(gruppe, i).encode()
        if schreiben:
            ziel.write_bytes(ausgabe)
        prüfe(ziel.read_bytes() == ausgabe, "Abweichende Zusatzstationen " + str(i))
    print("88 Lernstationen mit Klassen, Kantonen, Fundstellen und vier eingebetteten Fassungen geprüft.")
