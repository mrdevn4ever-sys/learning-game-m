"""Überschneidungen im Wortlaut der Sprachmittlung finden.

Von der Swift-Auswertung unabhängiger Datenabgleich. Verglichen werden
vollständige Kombinationen aus den hinterlegten Formen sowie genau eine
vertauschte oder fehlende Angabe. Die Reihenfolge wird bei Wegaufträgen
beachtet. Satzrahmen und frei geschriebene Sätze sind nicht erfasst.
"""
from itertools import permutations, product
from pathlib import Path
import json
import re
import unicodedata


def worte(text):
    t = unicodedata.normalize("NFC", text.lower())
    return " ".join(re.sub(r"[,!;]|(?<!\d)\.|\.(?!\d)", " ", t).split())


def prüfen(meldung):
    teile = meldung["teile"]
    if any(not t["formen"] or any(not worte(w) for w in t["formen"] + t["verwechselt"]) for t in teile):
        raise ValueError("Leere Angabe")
    nr = tuple(range(len(teile)))
    if len(nr) not in (2, 3):
        raise ValueError("Anzahl Angaben")
    wertungen = {}
    for folge in permutations(nr):
        ausgang = "weg" if meldung["reihenfolge"] and folge != nr else "passt"
        for wert, i in [("voll", None)] + [(w, i) for w in ("fehlt", "anders") for i in nr]:
            auswahl = [teile[j]["verwechselt" if wert == "anders" and j == i else "formen"]
                       for j in folge if j != i or wert != "fehlt"]
            befund = ausgang if wert == "voll" else wert + str(i)
            for wahl in product(*auswahl):
                satz = worte(" ".join(wahl))
                if not satz or len(satz) > 200 or len(satz.encode()) > 1024:
                    raise ValueError("Eingabegrenze")
                if wertungen.setdefault(satz, befund) != befund:
                    raise ValueError("Unvereinbare Angaben in derselben Nachricht")
    if "passt" not in wertungen.values():
        raise ValueError("Kein vollständiger Wortlaut")
    return {k: sum(v.startswith(k) for v in wertungen.values())
            for k in ("passt", "weg", "fehlt", "anders")}


def prüfen_alle(datei):
    katalog = json.loads(datei.read_text(encoding="utf-8").split('#"""', 1)[1].split('"""#', 1)[0])
    ergebnis = {}
    for s in katalog:
        if s["id"] in ergebnis or len(s["meldungen"]) != 2:
            raise ValueError("Serien und Positionen")
        ergebnis[s["id"]] = [prüfen(m) for m in s["meldungen"]]
    return ergebnis


def gegenproben():
    gut = {"reihenfolge": True, "teile": [
        {"formen": ["Weg eins"], "verwechselt": ["Weg drei"]},
        {"formen": ["Ziel zwei"], "verwechselt": []},
    ]}
    if prüfen(gut) != {"passt": 1, "weg": 1, "anders": 2, "fehlt": 2}:
        raise ValueError("Reihenfolge oder Auslassung")
    for t in (
        {"formen": ["Weg eins"], "verwechselt": ["weg EINS."]},
        {"formen": ["ZIEL zwei"], "verwechselt": []},
        {"formen": ["..."], "verwechselt": []},
        {"formen": ["a" * 200], "verwechselt": []},
    ):
        probe = {"reihenfolge": True, "teile": [t, gut["teile"][1]]}
        try:
            prüfen(probe)
        except ValueError:
            continue
        raise ValueError("Ungültiger Prüfsatz nicht erkannt")


if __name__ == "__main__":
    gegenproben()
    quelle = Path("produkt/Packages/Sources/TaskEngine/SprachmittlungInhalt.swift")
    print(json.dumps(prüfen_alle(quelle), ensure_ascii=False, sort_keys=True))
