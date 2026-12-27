"""Eigenständige Sprachstationen für beide kantonalen Sprachfolgen."""
import argparse
import json
import re
import unicodedata

from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

PROFILE = ("FS1E", "FS1F", "FS2E", "FS2F")
QUELLEN = [PFAD / f"sprache-{p.lower()}-v1.json" for p in PROFILE]
STUFEN = ROOT / "docs/lehrplan/primarstufe/FS.json"
ZIELE = {k: ROOT / f"produkt/Packages/Sources/TaskEngine/Sprachinhalt{k}.swift" for k in "EF"}
SEITEN_LU = (52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,69,70,70,71,71,72,73,74,74,75,76,77,78)
SEITEN_BE = (1,2,3,4,1,2,3,4,1,2,3,4,5,1,2,3,4,1,1,2,2,3,3,4,5,6,6,7,1,2,3)
# Bereits durch vorangehende Einträge referenziert. Der Laufzeittest prüft
# zusätzlich die Differenz zum unabhängig erzeugten Werkstattregister.
VORHER = {
    "FS1E": "1.A.1.b 1.A.1.c 1.C.1.a 2.A.1.a 2.A.1.b 3.A.1.a 3.A.1.b 3.B.1.a 3.B.1.b 3.B.1.c 3.C.1.a 4.A.1.a 5.B.1.a 5.D.1.a",
    "FS1F": "1.A.1.b 1.C.1.a 2.A.1.a 2.A.1.b 3.A.1.a 3.A.1.b 3.A.1.c 3.B.1.a 3.B.1.b 3.C.1.a 4.A.1.a 4.A.1.b 5.B.1.a 5.D.1.a",
    "FS2E": "1.A.1.c 1.C.1.a 2.A.1.a 2.A.1.b 3.A.1.a 3.B.1.b 3.B.1.c 3.C.1.a 4.A.1.a 5.D.1.a",
    "FS2F": "1.A.1.b 1.C.1.a 2.A.1.a 2.A.1.b 3.A.1.b 3.C.1.a 4.A.1.a 4.A.1.b 5.D.1.a",
}
FELDER_FS = FELDER | {"impuls", "wort", "sinn", "varianten", "zielsprache"}


def form(s):
    text = " ".join(unicodedata.normalize("NFC", s).replace("’", "'").split())
    return text.replace(" ?", "?").replace(" !", "!")


def stufenindex(profil, stufen):
    lu = profil in {"FS1E", "FS2F"}
    zeilen = sorted((s for s in stufen if s["code"].startswith(profil + ".")), key=lambda x: x["code"])
    prüfe(len(zeilen) == len({z["code"] for z in zeilen}) == 31, profil)
    index = {}
    for z, seite in zip(zeilen, SEITEN_LU if lu else SEITEN_BE, strict=True):
        code = z["code"]
        if lu:
            url = "https://lu.lehrplan.ch/container/LU_DE_Fachbereich_SPR.pdf"
            seite += 28 if profil == "FS2F" else 0
        else:
            fid = 23 if profil == "FS1F" else 34
            url = f"https://be.lehrplan.ch/lehrplan_printout.php?f_id={fid}&fb_id=1&k=1&kb_id={code[5]}"
        prüfe(z["kanton"] == ("LU" if lu else "BE") and z["url"] == url and z["seiten"] == [seite] and
              z["ausgabe"] == ("2016-02-29" if lu else "2022-08-01") and z["stufen1"] == [], code)
        for buchstabe in z["stufen2"]:
            index[code + "." + buchstabe] = z["orientierung"]
    vorher = {profil + "." + c for c in VORHER[profil].split()}
    prüfe(len(index) == 62 and vorher < set(index), profil + " · Register")
    return {c: marke for c, marke in index.items() if c not in vorher}


def prüfen(gruppen, stufen):
    prüfe([len(g) for g in gruppen] == [48, 48, 52, 53], "Umfang")
    eigenständig = set()
    for p, gruppe in zip(PROFILE, gruppen, strict=True):
        index = stufenindex(p, stufen)
        stufenwahl = (3, 4, 5, 6) if p[2] == "1" else (5, 6)
        for t in gruppe:
            prüfe(type(t) is dict and set(t) == FELDER_FS, "Felder")
            c = t["code"]
            prüfe(type(c) is str and c in index, "Stufe " + str(c))
            prüfe(type(t["klasse"]) is int and t["klasse"] in stufenwahl, c)
            if p[2] == "1":
                prüfe((c[-1] <= index[c]) == (t["klasse"] <= 4), c + " · Orientierung")
            prüfe(type(t["zielsprache"]) is bool and type(t["richtig"]) is int and t["richtig"] in (0, 1), c)
            a, v = t["antworten"], t["varianten"]
            prüfe(type(a) is list and len(a) == 2 and type(v) is list and len(v) <= 2, c)
            texte = [(f, t[f]) for f in sorted(set(t) - {"klasse", "richtig", "antworten", "varianten", "zielsprache"})]
            for f, s in texte + [("antworten", x) for x in a + v]:
                ort = c + " · " + f
                prüfe(type(s) is str and s == s.strip() and 0 < len(s) <= 850, ort)
                prüfe(all(x.isprintable() or x in "\u00a0\u202f\u2009" for x in s), ort)
                prüfe(not any(x in s for x in ('"""', "\\#(", "ß", "://", ";", "<", ">", "@")), ort)
                prüfe(bool(re.fullmatch(r"[^«»]*(?:«[^«»]+»[^«»]*)*", s)), ort)
                if f in {"impuls", "wort", "sinn", "antworten"}:
                    prüfe("«" not in s and len(s.encode()) <= 600 and any(x.isalpha() for x in s), ort)
            prüfe(form(t["wort"]).casefold() in form(t["impuls"]).casefold(), c + " · Wortbeleg")
            prüfe(len({form(x) for x in a + v}) == len(a + v), c + " · Widerspruch")
            prüfe(all(isinstance(wert(x), str) for x in a + v), c)
            for f in ("code", "titel", "impuls", "auftrag", "frage", "wechsel"):
                k = (f, form(t[f]).casefold())
                prüfe(k not in eigenständig, c + " · " + f)
                eigenständig.add(k)
            prüfe(len({form(t[f]).casefold() for f in ("wissen", "tipp", "schritt", "beispiel", "warum", "pruefen")}) == 6, c)
        prüfe({x["code"] for x in gruppe} == set(index), p)
        prüfe({x["klasse"] for x in gruppe} == set(stufenwahl), p + " · Klassen")
        prüfe({x["code"][5] for x in gruppe} == set("123456"), p + " · Bereiche")
    return sorted((t for g in gruppen for t in g), key=lambda t: t["code"])


def daten():
    return prüfen([laden(q) for q in QUELLEN], laden(STUFEN)["eintraege"])


def erzeugen(sprache):
    name = {"E": "englisch", "F": "franzoesisch"}[sprache]
    teile = [json.dumps(t, ensure_ascii=False, separators=(",", ":")) for t in daten() if t["code"][3] == sprache]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/sprachstationen.py\n'
            'extension Lernstation {\n    static let ' + name + 'V1 = #"""\n    [\n    '
            + ",\n    ".join(teile) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    schreiben = parser.parse_args().schreiben
    for sprache, ziel in ZIELE.items():
        ausgabe = erzeugen(sprache).encode()
        if schreiben:
            ziel.write_bytes(ausgabe)
        prüfe(ziel.read_bytes() == ausgabe, "Abweichender Sprachinhalt " + sprache)
    print("201 Sprachstationen in vier Profilen und beide eingebetteten Fassungen geprüft.")
