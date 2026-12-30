"""Verbindet die geprüfte Einstiegsprobe lokal mit allen iPad-Teilen desselben Stands."""
import argparse
from copy import deepcopy
from hashlib import sha256
from pathlib import Path
import re
import sys

import yaml

from buendeln import fordere, lesen

ORDNER = Path(__file__).resolve().parent.parent / "ipadfolgen" / "vorlagen"
QUELLEN = {
    "start": "73b921f958fd07ada89770565e4ed95ea453c452eaed0534257263211e240a20",
    "ipad": "e0f2735c53c3b0b6bcdd3ee76ebca529088fb8e59d0833f3626e3a3603081143",
}
PRODUKT = "d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881"
WERKZEUG = "f5a5f73d8f9411f1157f7f6552ab3e22b04d7e66"
TEILE = [f"folge{nr}" for nr in range(1, 12)]
GRUPPE = "chnobel-lernreise-ipad-zusatzdiagnose-v1"
ZWEIG = "ci/ipad-gemeinsam-"


def eingabe(art, roh):
    fordere(sha256(roh).hexdigest() == QUELLEN[art], "Geprüfte Vorlage weicht ab")
    text = roh.decode()
    daten = lesen(text)
    fordere(daten["permissions"] == {"contents": "read"} and
            daten["env"]["WERKZEUG"] == WERKZEUG, "Rechte oder Werkzeug abweichend")
    for job in daten["jobs"].values():
        refs = {}
        for schritt in job["steps"]:
            if not schritt.get("uses", "").startswith("actions/checkout@"):
                continue
            ziel = schritt["with"]
            fordere(ziel["persist-credentials"] == "false", "Persistente Zugangsdaten")
            refs[ziel.get("path", "app")] = ziel["ref"]
        fordere(refs["app"] == PRODUKT and refs.get("quelle", WERKZEUG) == WERKZEUG,
                "Fremder Quellstand")
    return daten, text.split("\njobs:\n", 1)[1]


def verbinden(start, ipad):
    vor, probe = eingabe("start", start)
    voll, teile = eingabe("ipad", ipad)
    fordere(vor["env"] == voll["env"] and list(vor["jobs"]) == ["einstieg"]
            and list(voll["jobs"]) == ["pakete", *TEILE, "vereinigung"],
            "Unpassende Diagnosen")
    fordere(voll["concurrency"] == {"group": GRUPPE, "cancel-in-progress": "false",
                                   "queue": "max"}, "Abweichende Warteschlange")

    # Nur Abhängigkeiten und Ablaufbedingungen ändern. Testprogramme, Filter,
    # Zeitbudgets, Belegausgaben und der abschliessende Vergleich bleiben identisch.
    soll = deepcopy(voll["jobs"] | vor["jobs"])
    soll["einstieg"]["needs"] = ["pakete"]
    probe = probe.replace("  einstieg:\n", "  einstieg:\n    needs: [pakete]\n", 1)
    alt = "${{ !cancelled() && needs.pakete.result == 'success' }}"
    neu = "${{ !cancelled() && needs.pakete.result == 'success' && needs.einstieg.result == 'success' }}"
    for name in TEILE:
        job = soll[name]
        fordere(job["if"] == alt and job["needs"][0] == "pakete", "Bedingung abweichend")
        job["needs"].insert(1, "einstieg")
        job["if"] = neu
    teile = teile.replace("    needs: [pakete", "    needs: [pakete, einstieg")
    teile = teile.replace("    if: " + alt, "    if: " + neu)
    # Für den Schlussvergleich muss toJSON(needs) genau die elf Folgen enthalten.
    # Auch ein einzelner ausgeführter, fehlgeschlagener Teil wird ausgewertet.
    ende = soll["vereinigung"]
    fordere(ende["needs"] == TEILE, "Fremde Ergebnisse in der Vereinigung")
    mindestens_ein_teil = " || ".join(f"needs.{n}.result != 'skipped'" for n in TEILE)
    bedingung = "${{ !cancelled() && (" + mindestens_ein_teil + ") }}"
    teile = teile.replace("\n    if: " + ende["if"] + "\n", "\n    if: " + bedingung + "\n")
    ende["if"] = bedingung
    kopf = {"name": "Chnobel · iPad · Einstieg und alle elf Teile ohne Freigabe",
            "on": {"push": {"branches": [ZWEIG]}},
            "concurrency": {"group": GRUPPE, "cancel-in-progress": False, "queue": "max"},
            "permissions": voll["permissions"], "env": voll["env"]}
    text = yaml.safe_dump(kopf, allow_unicode=True, sort_keys=False) + "jobs:\n" + probe + teile
    zweig = ZWEIG + sha256(text.encode()).hexdigest()[:20]
    fertig = text.replace(ZWEIG, zweig, 1)
    daten = lesen(fertig)
    fordere(daten["jobs"] == soll and daten["concurrency"] == voll["concurrency"]
            and daten["on"] == {"push": {"branches": [zweig]}}, "Veränderte Diagnose")
    return zweig, fertig


def ausgabe(zweige, offen):
    # Keine laufenden Aufträge verdrängen. Auch eine der getrennten Diagnosen
    # desselben Stands hat Vorrang vor der neuen Kombination.
    fordere(not offen, "Ältere iPad-Aufträge sind noch offen")
    roh = [(ORDNER / f"{art}-{PRODUKT[:7]}.yml").read_bytes() for art in QUELLEN]
    name, text = verbinden(*roh)
    bekannt = {z.strip().removeprefix("refs/heads/") for z in zweige if z.strip()}
    fordere(bekannt and all(re.fullmatch(r"ci/ipad-[a-z0-9-]+", z) for z in bekannt),
            "Liste der Diagnosezweige fehlt oder ist ungültig")
    einzeln = {lesen(r.decode())["on"]["push"]["branches"][0] for r in roh}
    fordere(not (bekannt & (einzeln | {name})), "Diagnose bereits vorhanden oder geplant")
    return text


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--zweige", type=Path, required=True)
    parser.add_argument("--offen", type=Path, required=True)
    args = parser.parse_args()
    try:
        daten = ausgabe(args.zweige.read_text(encoding="utf-8").splitlines(),
                        args.offen.read_text(encoding="utf-8").strip())
        sys.stdout.buffer.write(daten.encode())
    except (KeyError, OSError, ValueError, TypeError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
