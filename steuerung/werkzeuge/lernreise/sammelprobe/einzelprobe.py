"""Vergleicht einen einzelnen Linux-Paketlauf lokal mit bereits bekannten Läufen."""
import argparse
from pathlib import Path
import sys

import yaml

import lesestimmen

from buendeln import erhaltungsprobe, fordere, keine_parallele_probe, ohne_wiederholung, paketlauf, vorlage


def pruefen(roh, summe, zweige, vorher, *, erhaltung=None, sprachquelle=None):
    daten, _ = vorlage(roh, summe, {"inventar"})
    paketlauf(daten)
    erhaltungsprobe(daten, erhaltung)
    zweig, = daten["on"]["push"]["branches"]
    bekannt = {z.strip().removeprefix("refs/heads/") for z in zweige if z.strip()}
    fordere(zweig not in bekannt, "Dieser Lauf ist bereits vorgesehen oder vorhanden")
    fordere(vorher, "Mindestens eine Vergleichsvorlage erforderlich")
    ohne_wiederholung((daten,), vorher)
    stand = daten["env"]["STAND"]
    if sprachquelle is not None:
        lesestimmen.prüfen(sprachquelle, stand=stand)
    return stand


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("datei", type=Path)
    parser.add_argument("--geprueft", required=True, metavar="SHA256")
    parser.add_argument("--zweige", type=Path, required=True)
    parser.add_argument("--vorher", type=Path, action="append", required=True)
    parser.add_argument("--erhaltung", type=Path, help="Erhaltungsbericht zum Produkt bei direktem phase0-ci")
    parser.add_argument("--sprachquelle", type=Path, help="Lokales Git-Projekt für den Abgleich der Sprachlektionen")
    parser.add_argument("--laufstand", type=Path, required=True, help="Lokale GitHub-Antworten zu offenen Läufen")
    args = parser.parse_args()
    try:
        abgeschlossen = keine_parallele_probe(args.laufstand)
        stand = pruefen(args.datei.read_bytes(), args.geprueft,
                        abgeschlossen.union(args.zweige.read_text(encoding="utf-8").splitlines()),
                        [p.read_bytes() for p in args.vorher], erhaltung=args.erhaltung,
                        sprachquelle=args.sprachquelle)
    except (OSError, KeyError, TypeError, ValueError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
    print("EINZELPROBE-V1", stand)
