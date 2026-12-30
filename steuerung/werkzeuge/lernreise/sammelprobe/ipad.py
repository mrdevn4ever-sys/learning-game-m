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
PRODUKT = "35f1d9d04eacead7839d51073be0e43023eddd5a"
STÄNDE = {
    PRODUKT: ("1a0fea56fe11a7fe40490693d846efdf8bc09dd6",
              {"start": "adf7b85ec9eefd2542734407c6d931dfb2031b5b56ca855fbf188aec62046a76",
               "ipad": "ffd43e986b657964a30bd28fdd9c72812e7290e9b1759f4551e8388da6f4969f"}),
    "f829728fb694be15a6850332557081714458d700": ("95f8a2dfaf8993a96d2032ddc3ed6cd7e90d54d2",
              {"start": "307b1c56e45e18487a2c4ef6550131c1458f55ec75be706eaeaed0f32d365ab8",
               "ipad": "df7ca2ad35d6b60183d08c4a35313c2d8b56d3493d425612ef3c48204e84bbba"}),
    "a3af9aa77acbf4d4545c7fb4367a96de6b8091ea": ("c85ca40a048283fba5f45be8a777ab6eeace3202",
              {"start": "327b6b72bf15ff61bb11fce17e5a0871c7b9fe0ab880ecf6a4458ce59c3b1ebc",
               "ipad": "3490984d9e8b6018cedba139541354031950482ea8ff10d757a2efb68600450a"}),
    "b80cd9f348cbc4855338133341d3cdae556a2119": ("609cfb0729d9323e5eed11cf8b80c499cdacb356",
              {"start": "126f7083a83d7803c491d944e41784f562221e9ed1383a7ec041bf8874e00ac4",
               "ipad": "0ddd31232290a0fcb9ce72f0950790fa5e6dd1f6c4766c0bed943425db6a917d"}),
    "7ad8d38ae41125924b357dac50f223d1d7aa9a64": ("5a1f81037dbe3fa45a48d167d090e59b5bd9ec33",
              {"start": "58dfdbfa631fad18a0a08d8c1e6b2f550814a8b15764457e5153b6aed4399ca5",
               "ipad": "b9dbab8b9d6d7c74d31d3cb3e2872930dcd7496013dd6733a3c38e4880afba99"}),
    "d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881": ("f5a5f73d8f9411f1157f7f6552ab3e22b04d7e66",
              {"start": "73b921f958fd07ada89770565e4ed95ea453c452eaed0534257263211e240a20",
               "ipad": "e0f2735c53c3b0b6bcdd3ee76ebca529088fb8e59d0833f3626e3a3603081143"}),
}
TEILE = [f"folge{nr}" for nr in range(1, 12)]
GRUPPE = "chnobel-lernreise-ipad-zusatzdiagnose-v1"
ZWEIG = "ci/ipad-gemeinsam-"


def eingabe(art, roh, produkt):
    werkzeug, quellen = STÄNDE[produkt]
    fordere(sha256(roh).hexdigest() == quellen[art], "Geprüfte Vorlage weicht ab")
    text = roh.decode()
    daten = lesen(text)
    fordere(daten["permissions"] == {"contents": "read"} and
            daten["env"]["WERKZEUG"] == werkzeug, "Rechte oder Werkzeug abweichend")
    for job in daten["jobs"].values():
        refs = {}
        for schritt in job["steps"]:
            if not schritt.get("uses", "").startswith("actions/checkout@"):
                continue
            ziel = schritt["with"]
            fordere(ziel["persist-credentials"] == "false", "Persistente Zugangsdaten")
            refs[ziel.get("path", "app")] = ziel["ref"]
        fordere(refs["app"] == produkt and refs.get("quelle", werkzeug) == werkzeug,
                "Fremder Quellstand")
    return daten, text.split("\njobs:\n", 1)[1]


def verbinden(start, ipad, produkt=PRODUKT):
    vor, probe = eingabe("start", start, produkt)
    voll, teile = eingabe("ipad", ipad, produkt)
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


def ausgabe(zweige, offen, produkt=PRODUKT):
    # Keine laufenden Aufträge verdrängen. Auch eine der getrennten Diagnosen
    # desselben Stands hat Vorrang vor der neuen Kombination.
    fordere(not offen, "Ältere iPad-Aufträge sind noch offen")
    fordere(produkt in STÄNDE, "Ungeprüfter Produktstand")
    roh = [(ORDNER / f"{art}-{produkt[:7]}.yml").read_bytes() for art in ("start", "ipad")]
    name, text = verbinden(*roh, produkt=produkt)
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
    parser.add_argument("--produkt", choices=STÄNDE, default=PRODUKT)
    args = parser.parse_args()
    try:
        daten = ausgabe(args.zweige.read_text(encoding="utf-8").splitlines(),
                        args.offen.read_text(encoding="utf-8").strip(), args.produkt)
        sys.stdout.buffer.write(daten.encode())
    except (KeyError, OSError, ValueError, TypeError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
