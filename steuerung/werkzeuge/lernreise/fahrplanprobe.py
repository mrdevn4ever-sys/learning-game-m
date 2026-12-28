"""Blinde Gegenprobe der 36 Spielaufgaben, ohne Zugriff auf Bildprofile."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
QUELLE = ROOT / "produkt/Packages/Sources/TaskEngine/Fahrplan.swift"
KARTEN = re.compile(
    r'\.init\(ort: ("[^"]+"),\s+frage: ("(?:[^"\\]|\\.)+"),\s+'
    r'antworten: (\[[^\]]+\]), richtig: ([012]),\s+'
    r'tipp: ("[^"]+"),\s+erklärung: ("[^"]+"),\s+fehler: (\[[^\]]+\])\)'
)


def lesen(text):
    karten = [tuple(map(json.loads, match.groups())) for match in KARTEN.finditer(text)]
    if len(karten) != 36 or text.count(".init(ort:") != len(karten):
        raise ValueError("Genau 36 vollständig lesbare Karten erwartet")
    if len({k[1] for k in karten}) != 36:
        raise ValueError("Frage doppelt")
    for i, (_, _, antworten, ziel, tipp, erklärung, hilfen) in enumerate(karten):
        if (len(antworten) != 3 or len(set(antworten)) != 3 or not all(antworten)
                or len(hilfen) != 3 or len(set(hilfen)) != 3 or hilfen[ziel] != ""
                or not tipp or not erklärung):
            raise ValueError(f"Antworten oder Texte bei Karte {i + 1}")
    if len({h for k in karten for h in k[6] if h}) != 72:
        raise ValueError("72 unterschiedliche Korrekturen erwartet")
    return karten


def prüfen(karten, auswahl):
    if not re.fullmatch(r"[012]{36}", auswahl):
        raise ValueError("36 Ziffern aus 0, 1, 2 in der Reihenfolge der Ausgabe erwartet")
    return [i + 1 for i, k in enumerate(karten) if int(auswahl[i]) != k[3]]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wahl", help="36 unabhängige Antworten. Erste Option 0, zweite 1, dritte 2.")
    args = parser.parse_args()
    karten = lesen(QUELLE.read_text(encoding="utf-8"))
    if args.wahl is None:
        print(json.dumps([dict(nr=i + 1, frage=k[1], optionen=k[2]) for i, k in enumerate(karten)],
                         ensure_ascii=False, indent=2))
        return
    try:
        falsch = prüfen(karten, args.wahl)
    except ValueError as fehler:
        parser.error(str(fehler))
    if falsch:
        raise SystemExit(f"Abweichende Karten {falsch}")
    for i, wahl in enumerate(args.wahl):
        for andere in "012":
            if andere == wahl:
                continue
            probe = args.wahl[:i] + andere + args.wahl[i + 1:]
            if prüfen(karten, probe) != [i + 1]:
                raise SystemExit(f"Einzelaustausch bei Karte {i + 1} nicht erkannt")
    print("36 Antworten stimmen. 72 absichtliche Einzelabweichungen erkannt.")


if __name__ == "__main__":
    main()
