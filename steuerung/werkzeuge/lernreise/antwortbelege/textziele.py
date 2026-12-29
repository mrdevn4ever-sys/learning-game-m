"""Offene Einzeltexte aus den Heften und dem gespeicherten Kurzbericht nachbilden."""
import argparse
import json
from pathlib import Path
from tempfile import TemporaryDirectory

from jsonschema import Draft202012Validator, FormatChecker

from belege import SCHEMA, digest, offen, regeln, speichern, textziele
from heftdaten import lesen
from vergleich import eindeutig, muss


def herstellen(wurzel, bericht, ziel):
    d = json.loads(bericht.read_bytes(), object_pairs_hook=eindeutig)
    muss(regeln(wurzel) == d["digestRegeln"], "Falscher Werkzeugstand")
    fragen = lesen(wurzel)
    muss(digest(fragen) == d["digestHefteingaben"], "Geänderte Hefte")
    felder = list(textziele(fragen))
    muss(digest(felder) == d["digestTextziele"], "Geänderte Feldzuordnung")
    v = Draft202012Validator(json.loads((wurzel / SCHEMA).read_bytes()), format_checker=FormatChecker())
    muss(not ziel.exists(), "Ziel existiert bereits")
    with TemporaryDirectory(dir=ziel.parent) as tmp:
        neu = Path(tmp) / "texte.jsonl"
        t = speichern(neu, v, (offen(d["kandidat"], d["ursprung"], *x) for x in felder), 8430)
        muss(t == d["digestOffen"], "Veränderte Einzelbelege")
        # Keine bestehende Datei ersetzen, auch wenn sie während der Prüfung angelegt wurde.
        ziel.hardlink_to(neu)
    return t


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("wurzel", type=Path)
    parser.add_argument("bericht", type=Path)
    parser.add_argument("ziel", type=Path)
    args = parser.parse_args()
    print(herstellen(args.wurzel, args.bericht, args.ziel))
