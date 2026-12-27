"""Feste Mathematikstationen, Zuordnung und Kompilat prüfen. Keine Netzabfrage."""
import argparse
import json
import re
import unicodedata
from decimal import Decimal
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
PFAD = ROOT / "produkt/inhalte/lernreise"
QUELLEN = [PFAD / f"stationen-{name}-v1.json" for name in ("zahlen", "formen", "daten")]
STUFEN = ROOT / "docs/lehrplan/primarstufe/MA.json"
ZIEL = ROOT / "produkt/Packages/Sources/TaskEngine/Stationsinhalt.swift"
FELDER = set("code klasse titel ziel wissen auftrag tipp schritt beispiel frage antworten richtig warum wechsel pruefen grenze".split())
SEITEN = (12,13,14,15,17,18,19,20,20,22,23,24,25,26,27,28,29,29,31,32,33,35,36,37,38,39)


def laden(pfad):
    return json.loads(pfad.read_bytes())


def prüfe(ok, info):
    if not ok:
        raise ValueError(info)


def wert(s):
    muster = r"[-−+]?(?:[0-9]{1,12}|[0-9]{1,3}(['’ \u00a0\u202f\u2009])[0-9]{3}(?:\1[0-9]{3}){0,2})(?:[.,][0-9]{1,6})?"
    if re.fullmatch(muster, s):
        sauber = re.sub(r"['’ \u00a0\u202f\u2009]", "", s)
        return Decimal(sauber.replace(",", ".").replace("−", "-"))
    return unicodedata.normalize("NFC", s.casefold().strip())


def prüfen(gruppen, stufen):
    prüfe([len(x) for x in gruppen] == [51, 53, 40], "Anzahl je Bereich")
    index = {}
    for ort, datum in (("LU", "2016-02-29"), ("BE", "2016-06-23")):
        liste = sorted((z for z in stufen if z["kanton"] == ort), key=lambda z: z["code"])
        prüfe(len({z["code"] for z in liste}) == len(liste) == 26, ort)
        for z, seite in zip(liste, SEITEN, strict=True):
            prüfe(z["url"] == f"https://{ort.lower()}.lehrplan.ch/container/{ort}_DE_Fachbereich_MA.pdf" and
                  z["ausgabe"] == datum and seite in z["seiten"], z["code"])
            for zyklus in (1, 2):
                for stufe in z["stufen" + str(zyklus)]:
                    index[ort, z["code"] + "." + stufe, zyklus] = z
    gesehen = set()
    for i, gruppe in enumerate(gruppen, start=1):
        for a in gruppe:
            prüfe(type(a) is dict and type(a.get("code")) is str, "Stationscode")
            c = a["code"]
            prüfe(set(a) == FELDER and c.startswith(f"MA.{i}."), c)
            prüfe(type(a["klasse"]) is int and 1 <= a["klasse"] <= 6, c)
            for ort in ("LU", "BE"):
                prüfe((ort, c, 1 if a["klasse"] < 3 else 2) in index, c + " / " + ort)
            prüfe(type(a["richtig"]) is int and a["richtig"] in (0, 1), c)
            prüfe(type(a["antworten"]) is list and len(a["antworten"]) == 2, c)
            texte = [a[f] for f in sorted(FELDER - {"klasse", "richtig", "antworten"})] + a["antworten"]
            for t in texte:
                prüfe(type(t) is str and t.strip() == t and 0 < len(t) <= 720, c)
                prüfe(all(ch.isprintable() or ch in "\u00a0\u202f\u2009" for ch in t), c)
                prüfe(not any(x in t for x in ("ß", "://", '"""', ";", "\\#(")), c)
            prüfe(all(len(t.encode()) <= 600 for t in a["antworten"]), c)
            prüfe(len(set(map(wert, a["antworten"]))) == 2, c)
            for f in ("code", "titel", "frage", "auftrag", "wechsel"):
                schlüssel = " ".join(a[f].casefold().split())
                prüfe(schlüssel not in gesehen, c + " / " + f)
                gesehen.add(schlüssel)
            hilfen = [a[f].casefold() for f in ("wissen", "tipp", "schritt", "beispiel", "warum", "pruefen")]
            prüfe(len(set(hilfen)) == len(hilfen), c)
    return [a for g in gruppen for a in g]


def erzeugen():
    daten = prüfen([laden(p) for p in QUELLEN], laden(STUFEN)["eintraege"])
    zeilen = [json.dumps(a, ensure_ascii=False, separators=(",", ":")) for a in daten]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/lernstationen.py\n'
            'extension Lernstation {\n    static let mathematikV1 = #"""\n    [\n    '
            + ",\n    ".join(zeilen) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--schreiben", action="store_true")
    if p.parse_args().schreiben:
        ZIEL.write_text(erzeugen(), encoding="utf-8")
    if ZIEL.read_bytes() != erzeugen().encode("utf-8"):
        raise SystemExit("Die gebundenen Lernstationen weichen von der geprüften Quelle ab.")
    print("144 Lernstationen, 288 Stufenverweise in zwei Kantonsprofilen und App-Inhalt geprüft.")
