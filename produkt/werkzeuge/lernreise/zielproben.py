"""Zusatzfragen ohne Veränderung der 588 Übungsaufgaben oder der 294 Modulfragen."""
import argparse
import json
import re
import unicodedata
from lernziele import eindeutig, fordere
import zielwege as basis

BEREICHE = tuple(basis.BEREICHE)
PFADE = [basis.STOFF / f"zielprobe-{f.lower()}-v1.json" for f in BEREICHE]
SWIFT = [basis.ENGINE / f"ZielprobeInhalt{i}.swift" for i in range(1, 4)]


def laden():
    return [json.loads(p.read_text(encoding="utf-8"), object_pairs_hook=eindeutig) for p in PFADE]


def text(s):
    return (isinstance(s, str) and 1 <= len(s) <= 600 and s == s.strip()
            and all(c.isprintable() or c in "\u2009\u202f\u00a0" for c in s)
            and not any(x in s for x in ('"""', "\\#", "://", "@", ";", "ß", "  ")))


def zahl(s):
    if re.fullmatch(r"[-−+]?(?:\d+|\d{1,3}(?:['’ \u2009\u202f\u00a0]\d{3})+)", s, re.ASCII):
        return int(re.sub(r"['’ \u2009\u202f\u00a0]", "", s.replace("−", "-")))
    return None


def prüfen(gruppen):
    fordere(isinstance(gruppen, list) and len(gruppen) == len(BEREICHE), "Aufteilung")
    ids, bekannt = basis.sammle()
    original = basis.laden()
    gesehen = {basis.normal(f[0]) for z in basis.prüfen(original) for f in z["fragen"]} | bekannt
    neu = set()
    for fach, g in zip(BEREICHE, gruppen, strict=True):
        reihenfolge = [z["id"] for z in original[fach]]
        fordere(isinstance(g, list) and len(g) == len(ids[fach]), "Umfang " + fach)
        for nummer, z in enumerate(g):
            fordere(isinstance(z, dict) and set(z) == {"id", "fragen"} and z["id"] == reihenfolge[nummer],
                    "Kennung oder Reihenfolge " + fach)
            fordere(isinstance(z["fragen"], list) and len(z["fragen"]) == 3, "Drei Fragen " + z["id"])
            for i, daten in enumerate(z["fragen"]):
                ort = z["id"] + " · " + str(i + 1)
                fordere(isinstance(daten, list) and len(daten) == 5 and all(text(x) for x in daten), "Felder " + ort)
                frage, korrekt, andere, tipp, grund = daten
                norm = [basis.normal(unicodedata.normalize("NFC", s)) for s in daten]
                fordere(len(set(norm)) == 5 and all(norm), "Mehrfach verwendeter Wortlaut " + ort)
                fordere(norm[0] not in gesehen and norm[0] not in neu, "Frage bereits verwendet " + ort)
                neu.add(norm[0])
                fordere(max(len(korrekt), len(andere)) <= 220, "Option zu lang " + ort)
                a, b = zahl(korrekt), zahl(andere)
                fordere((a is None and b is None) or (a is not None and b is not None and a != b
                        and max(abs(a), abs(b)) < 2**63), "Zahlenpaar " + ort)
                fordere(len(tipp) >= 8 and len(grund) >= 12, "Hilfe " + ort)
    fordere(len(neu) == 441, "Bestand")
    return gruppen


def quelle(i, daten):
    s = json.dumps(daten, ensure_ascii=False, sort_keys=True, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/zielproben.py --schreiben\n'
            'extension Zielprobe {\n    static let inhalt' + str(i) + ' = #"""\n' + s + '\n"""#\n}\n')


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--schreiben", action="store_true")
    schreiben = parser.parse_args().schreiben
    for i, (daten, pfad) in enumerate(zip(prüfen(laden()), SWIFT, strict=True), 1):
        erwartet = quelle(i, daten).encode()
        if schreiben:
            pfad.write_bytes(erwartet)
        fordere(pfad.read_bytes() == erwartet, "Abweichung " + pfad.name)
    print("147 Ziele mit je drei Zusatzfragen und 441 getrennten Aufgaben geprüft.")
