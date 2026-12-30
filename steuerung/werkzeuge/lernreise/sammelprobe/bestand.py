"""Liest das offene Testinventar und vergleicht die Vorgaben der Linux-Jobs."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import re
import sys

import yaml

from buendeln import KERN, LERNPLAN, fordere, lesen, paketlauf, vorlage


ORTE = {"packages": "produkt/Packages/Tests/", "swiftdata": "produkt/App/ChnobelTests/",
        "ui": "produkt/App/ChnobelUITests/"}
# Dieselben einzelnen Namen wie in phase0_evidence.expected_rows.
# Auch bei passender Anzahl und Prüfsumme kann die XML-Zuordnung scheitern.
KENNUNG = re.compile(r"[A-Za-z_][A-Za-z_0-9]*")
ZAHL = re.compile(r"if zahlen != (\{[^\n]+\}):")
QUELLE = re.compile(r'PYTHONPATH=\. python -B "\$q/erhaltung.py" "\$PRODUKT" --inventar "([0-9a-f]{64})" > "\$RUNNER_TEMP/erhaltung.json"')


def eindeutig(paarliste):
    daten = dict(paarliste)
    fordere(len(paarliste) == len(daten), "Doppelter Schlüssel")
    return daten


def prüfe(plan, inventar, produkt):
    """Nur Vorabgleich. Weder Swift-Grammatik noch Apple-Ausführung werden bestätigt."""
    fordere(re.fullmatch("[a-f0-9]{40}", produkt)
            and all(plan["env"][k] == produkt for k in ("PRODUKT", "STAND", "EXPECTED_SOURCE_SHA")),
            "Falscher Produktstand")
    jobs = plan["jobs"]
    fordere(set(jobs) == KERN | LERNPLAN | {"teilprobe_werkstatt"}, "Acht Aufträge erforderlich")
    ergebnis = inventarwerte(jobs, inventar, produkt, ("inventar", "antwortfolgen"))
    werte = [m[1] for l in zeilen_von(jobs, "bereiche") if (m := QUELLE.fullmatch(l))]
    fordere(werte == [ergebnis[1]], "Vorgabe im Bereichsabgleich stimmt nicht mit dem Inventar überein")
    return ergebnis


def prüfe_einzeln(roh, summe, inventar, produkt):
    """Vergleich mit dem einzeln geplanten Paketlauf, ohne Ergebnis für die übrigen Jobs."""
    plan, _ = vorlage(roh, summe, {"inventar"})
    paketlauf(plan)
    fordere(plan["env"]["STAND"] == produkt, "Falscher Produktstand")
    ergebnis = inventarwerte(plan["jobs"], inventar, produkt, ("inventar",))
    # Gleiche Anzahlen bei verändertem Methodeninhalt genügen nicht.
    zeilen = zeilen_von(plan["jobs"], "inventar")
    stelle = 'wert = hashlib.sha256(roh).hexdigest()'
    fordere(zeilen.count(stelle) == 1, "Inventarmessung fehlt oder ist doppelt")
    i = zeilen.index(stelle)
    vorgabe = f'if wert != "{ergebnis[1]}":'
    fordere([z for z in zeilen if z.startswith("if wert !=")] == [vorgabe] and
            zeilen[i + 1:i + 3] == [vorgabe, 'raise SystemExit("Abweichende Testdefinitionen")'],
            "Inventar der Einzelvorlage stimmt nicht mit der Messung überein")
    return ergebnis


def zeilen_von(jobs, name):
    return [l.strip() for s in jobs[name]["steps"] for l in s.get("run", "").splitlines()]


def inventarwerte(jobs, inventar, produkt, namen):
    fordere(set(inventar) == set(ORTE), "Unvollständiges Inventar")
    zahlen = {}
    for art, ordner in ORTE.items():
        ziel = inventar[art]["expected"]
        zeilen = inventar[art]["definitions"]
        fordere(type(ziel) is int and ziel > 0 and isinstance(zeilen, list)
                and len(zeilen) == ziel, "Falsche Anzahl " + art)
        ids = [z["id"] for z in zeilen]
        fordere(ids == sorted(set(ids)), "Kennungen doppelt oder ungeordnet")
        for z in zeilen:
            pfad = z["file"]
            fordere(pfad.startswith(ordner) and pfad.endswith(".swift")
                    and ".." not in Path(pfad).parts and "\\" not in pfad, "Fremde Quelle")
            modul = pfad.split("/")[3] if art == "packages" else ordner.split("/")[2]
            teile = [modul, z["name"]]
            if z["suite"] != "":
                fordere(isinstance(z["suite"], str), "Ungültiger Gruppenname")
                teile.extend(z["suite"].split("."))
            fordere(all(isinstance(w, str) and KENNUNG.fullmatch(w) for w in teile),
                    "Kennung nicht im Berichtsformat in " + pfad + " (" + str(z["id"]) + ")")
            test = ".".join(filter(None, [z["suite"], z["name"]]))
            fordere(z["module"] == modul and z["testId"] == test
                    and z["id"] == modul + "." + test and z["name"]
                    and z["framework"] in ("xctest", "swift-testing")
                    and re.fullmatch("[0-9a-f]{64}", z["definitionSha256"]), "Ungültige Testdefinition")
        zahlen[art] = ziel

    for name in namen:
        soll = [json.loads(m[1], object_pairs_hook=eindeutig) for l in zeilen_von(jobs, name)
                if (m := ZAHL.fullmatch(l))]
        fordere(soll == [zahlen] and all(type(n) is int for n in soll[0].values()),
                "Testanzahl weicht ab in " + name)
        # Beide Jobs rufen den UI-Leser zusätzlich mit einer eigenen Zahl auf.
        # Die Prüfung der beiden JSON-Zeilen allein bemerkt eine alte Zahl hier nicht.
        pfad = "steuerung/werkzeuge/lernreise/test_registered_ui.py"
        aufrufe = [z for z in zeilen_von(jobs, name) if pfad in z]
        fordere(aufrufe == [f"python -I -B {pfad} {zahlen['ui']}"],
                "UI-Registrierung fehlt oder weicht ab in " + name)
    wert = sha256(json.dumps(inventar, sort_keys=True).encode()).hexdigest()
    return [produkt, wert, *(str(zahlen[art]) for art in ORTE)]


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("workflow", type=Path)
    p.add_argument("inventar", type=Path)
    p.add_argument("produkt")
    p.add_argument("--einzel-summe", metavar="SHA256",
                   help="Nur einen Paketlauf gegen die separat geprüfte Vorlage abgleichen")
    a = p.parse_args()
    try:
        inventar = json.loads(a.inventar.read_bytes(), object_pairs_hook=eindeutig)
        if a.einzel_summe is None:
            ergebnis = prüfe(lesen(a.workflow.read_text(encoding="utf-8")), inventar, a.produkt)
            print("TESTBESTAND-V1", *ergebnis)
        else:
            ergebnis = prüfe_einzeln(a.workflow.read_bytes(), a.einzel_summe, inventar, a.produkt)
            print("EINZELBESTAND-V1", *ergebnis)
    except (OSError, ValueError, TypeError, IndexError, KeyError, AttributeError, yaml.YAMLError) as e:
        sys.exit(str(e))
