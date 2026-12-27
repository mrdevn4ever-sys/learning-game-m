"""Deutsch in beiden Kantonsprofilen prüfen und für den Offlinebetrieb binden."""
import argparse
import json
import unicodedata

from lernstationen import FELDER, PFAD, ROOT, laden, prüfe, wert

QUELLEN = [PFAD / f"deutsch-{name}-v1.json" for name in ("verstehen", "schreiben", "sprechen")]
STUFEN = ROOT / "docs/lehrplan/primarstufe/D.json"
ZIEL = ROOT / "produkt/Packages/Sources/TaskEngine/Deutschinhalt.swift"
SEITEN = (19, 20, 21, 22, 23, 24, 26, 28, 29, 30, 31, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49)
BEREICHE = ("12", "4", "356")


def prüfen(gruppen, stufen):
    prüfe([len(g) for g in gruppen] == [37, 34, 43], "Umfang")
    index = set()
    for k, datum in (("LU", "2016-02-29"), ("BE", "2016-06-23")):
        zeilen = sorted((s for s in stufen if s["kanton"] == k), key=lambda s: s["code"])
        prüfe(len(zeilen) == len({s["code"] for s in zeilen}) == 28, k)
        for z, nr in zip(zeilen, SEITEN, strict=True):
            prüfe(z["url"] == f"https://{k.lower()}.lehrplan.ch/container/{k}_DE_Fachbereich_SPR.pdf" and
                  z["ausgabe"] == datum and z["seiten"] == [nr], z["code"])
            for zyklus in (1, 2):
                for stufe in z["stufen" + str(zyklus)]:
                    index.add((k, z["code"] + "." + stufe, zyklus))
    gesehen = set()
    for g, bereich in zip(gruppen, BEREICHE, strict=True):
        for t in g:
            prüfe(type(t) is dict and set(t) == FELDER | {"impuls"}, "Felder")
            c = t["code"]
            prüfe(type(c) is str and c.startswith(tuple(f"D.{i}." for i in bereich)), "Bereich")
            prüfe(type(t["klasse"]) is int and t["klasse"] in range(1, 7), c)
            for k in ("LU", "BE"):
                prüfe((k, c, 1 if t["klasse"] < 3 else 2) in index, c + " · " + k)
            prüfe(type(t["richtig"]) is int and t["richtig"] in (0, 1), c)
            a = t["antworten"]
            prüfe(type(a) is list and len(a) == 2, c)
            texte = [(f, t[f]) for f in sorted(set(t) - {"klasse", "richtig", "antworten"})]
            for f, text in texte + [("antworten", x) for x in a]:
                prüfe(type(text) is str and text.strip() == text and 0 < len(text) <= 850, c)
                umbruch = f in {"impuls", "beispiel", "pruefen", "frage", "wechsel", "antworten"}
                prüfe(all(x.isprintable() or (x == "\n" and umbruch) or x in "\u00a0\u202f\u2009" for x in text), c)
                prüfe(not any(x in text for x in ('"""', "\\#(", "ß", "://", ";")), c)
            prüfe(all(len(x.encode()) <= 600 for x in a), c)
            prüfe(len({unicodedata.normalize("NFC", x) for x in a}) == 2, c)
            prüfe(any(isinstance(wert(x), str) for x in a), c)
            for feld in ("code", "titel", "impuls", "frage", "auftrag", "wechsel"):
                schlüssel = " ".join(t[feld].casefold().split())
                prüfe(schlüssel not in gesehen, c + " · " + feld)
                gesehen.add(schlüssel)
            prüfe(len({t[f].casefold() for f in ("tipp", "schritt", "beispiel", "warum", "pruefen", "wissen")}) == 6, c)
    alle = [t for g in gruppen for t in g]
    prüfe({(t["code"][2], t["klasse"]) for t in alle} ==
          {(str(i), k) for i in range(1, 7) for k in range(1, 7)}, "Sprache in jeder Klasse")
    return sorted(alle, key=lambda t: t["code"])


def daten():
    return prüfen([laden(q) for q in QUELLEN], laden(STUFEN)["eintraege"])


def erzeugen():
    teile = [json.dumps(t, ensure_ascii=False, separators=(",", ":")) for t in daten()]
    return ('// Erzeugt durch produkt/werkzeuge/lernreise/deutschstationen.py\n'
            'extension Lernstation {\n    static let deutschV1 = #"""\n    [\n    '
            + ",\n    ".join(teile) + '\n    ]\n    """#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--schreiben", action="store_true")
    if parser.parse_args().schreiben:
        ZIEL.write_text(erzeugen(), encoding="utf-8")
    prüfe(ZIEL.read_bytes() == erzeugen().encode(), "Abweichender Deutschinhalt")
    print("114 Deutschstationen, 228 Stufenverweise und eingebettete Fassung geprüft.")
