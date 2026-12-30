"""Lokale Vorprüfung des historischen Baumvergleichs für zusätzliche Chnobel-Diagnosen."""
import argparse
import json
from pathlib import Path
import re
import sys

import yaml

from buendeln import fordere, lesen

BASIS = "b8580c2ef33e2ca7a06c4d4c6a660e9856f7aed2"
BAEUME = {
    "produkt/App": "ddc331fe31b72539118235ffba0e539e957f8667",
    "produkt/Packages": "0b6045113194472a56457f7e3d8a398591926f93",
    "produkt/vertraege": "8d5583e202daea304aa3c4db6ecc239c5d50f305",
    "produkt/werkzeuge/referenz": "ea3cc768b6b5e80a2f6e5019020b89f16e9c2e9c",
    "produkt/werkzeuge/referenz_phase0": "bccac813df4f13e936ad6af18d74ced1ce13f82a",
    "produkt/werkzeuge/steuerung": "15d6592b2918fcaf26a0334f1510285228b81d82"
}


def eindeutig(paare):
    werte = dict(paare)
    fordere(len(werte) == len(paare), "Doppelte Angabe im Bericht")
    return werte


def abweichungen(roh, erhaltung):
    """Liest die bekannten Vorlagen. Führt keine Befehle aus und ändert keine Tests."""
    return vergleichen(lesen(roh.decode("utf-8")), erhaltung)


def vergleichen(daten, erhaltung):
    """Die Datei erst nach einem direkten Aufruf öffnen."""
    env = daten["env"]
    stand = env["STAND"]
    fordere(re.fullmatch("[0-9a-f]{40}", stand) and env["EXPECTED_SOURCE_SHA"] == stand
            and daten["jobs"] and daten["permissions"] == {"contents": "read"},
            "Unbekannter Prüfstand")
    prueft = False
    for job in daten["jobs"].values():
        schritte = job["steps"]
        fordere(isinstance(schritte, list) and schritte, "Fehlende Schritte")
        if not any("phase0-ci" in s.get("run", "") for s in schritte):
            continue
        prueft = True
        lokal = env | job.get("env", {})
        quellen = [s["with"] for s in schritte if s.get("uses", "").startswith("actions/checkout@")]
        fordere(lokal["STAND"] == lokal["EXPECTED_SOURCE_SHA"] == stand and len(quellen) == 1
                and quellen[0]["ref"] == stand and not quellen[0].get("path")
                and "repository" not in quellen[0], "Mehrdeutige Prüfquelle")
    if not prueft:
        return None

    fordere(erhaltung is not None, "ALTSTAND-V1 --erhaltung für phase0-ci erforderlich")
    if isinstance(erhaltung, Path):
        erhaltung = erhaltung.read_bytes()
    bericht = json.loads(erhaltung, object_pairs_hook=eindeutig)
    felder = bericht["quellbäume"]
    fordere(bericht["basis"] == BASIS and bericht["commit"] == stand and felder.keys() == BAEUME.keys(),
            "Erhaltungsbericht passt nicht zum Auftrag")
    anders = []
    for name, basis in BAEUME.items():
        feld = felder[name]
        aktuell = feld["jetzt"]
        fordere(feld["basis"] == basis and re.fullmatch("[a-f0-9]{40}", aktuell)
                and feld["gleich"] is (aktuell == basis), "Unstimmiger Baumvergleich")
        if aktuell != basis:
            anders.append(name)
    return anders


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("vorlage", type=Path)
    parser.add_argument("erhaltung", type=Path)
    args = parser.parse_args()
    try:
        anders = abweichungen(args.vorlage.read_bytes(), args.erhaltung)
    except (OSError, KeyError, AttributeError, TypeError, ValueError, yaml.YAMLError):
        sys.exit("ALTSTAND-V1 ZUORDNUNG OFFEN")
    if anders:
        sys.exit("ALTSTAND-V1 ABWEICHUNG " + " ".join(anders))
    print("ALTSTAND-V1", "KEIN DIREKTER AUFRUF" if anders is None else "BAEUME GLEICH")
