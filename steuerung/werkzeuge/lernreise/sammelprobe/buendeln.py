"""Erstellt lokal aus zwei geprüften Linux-Diagnosen eine gemeinsame YAML-Datei."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
import sys

import yaml


class Eindeutig(yaml.BaseLoader):
    def construct_mapping(self, node, deep=False):
        werte = super().construct_mapping(node, deep)
        if len(werte) != len(node.value):
            raise ValueError("Doppelter YAML-Schlüssel")
        return werte


def lesen(text):
    return yaml.load(text, Loader=Eindeutig)


def fordere(ok, meldung):
    if not ok:
        raise ValueError(meldung)


KERN = {"inventar", "antwortfolgen", "teilprobe", "schreibprobe", "verlauf"}
LERNPLAN = {"teilprobe", "bereiche", "begriffe"}
ZWEIG = "ci/lernplan-gesamt-"


def vorlage(roh, soll, namen):
    fordere(sha256(roh).hexdigest() == soll, "Datei weicht von der geprüften Eingabe ab")
    text = roh.decode("utf-8")
    d = lesen(text)
    fordere(set(d) == {"name", "on", "permissions", "env", "jobs"}
            and d["permissions"] == {"contents": "read"} and set(d["jobs"]) == namen,
            "Unerwartete Struktur, Rechte oder Jobs")
    fordere(set(d["on"]) == {"push"} and set(d["on"]["push"]) == {"branches"}
            and len(d["on"]["push"]["branches"]) == 1
            and re.fullmatch(r"ci/(lernheft|lernplan)-[a-z0-9-]+", d["on"]["push"]["branches"][0]),
            "Kein einzelner Diagnosezweig")
    fordere(not re.search(r"secrets\.|upload-artifact|git\s+push|github_token|continue-on-error", text, re.I),
            "Nicht für eine Lesediagnose vorgesehen")
    env = d["env"]
    quelle = env["STAND"]
    fordere(re.fullmatch("[a-f0-9]{40}", quelle) and env["EXPECTED_SOURCE_SHA"] == quelle,
            "Ungültiger Quellstand")
    for name, job in d["jobs"].items():
        fordere(not ({"if", "permissions", "needs", "uses", "environment", "secrets"} & set(job))
                and job["runs-on"] == "ubuntu-24.04", "Keine eigenständige Linux-Diagnose")
        lokal = env | job.get("env", {})
        fordere(lokal.get("PRODUKT", quelle) == quelle and lokal["STAND"] == quelle
                and lokal["EXPECTED_SOURCE_SHA"] == quelle, "Job mit anderer Quelle")
        erwartet = lokal["WERKZEUG"] if name == "bereiche" else quelle
        gefunden = False
        for schritt in job["steps"]:
            if "uses" not in schritt:
                continue
            action = schritt["uses"]
            fordere(re.fullmatch(r"actions/(checkout|setup-python)@[a-f0-9]{40}", action),
                    "Unbekannte oder veränderliche Aktion")
            if action.startswith("actions/checkout@"):
                opt = schritt["with"]
                fordere(opt["persist-credentials"] == "false" and re.fullmatch("[a-f0-9]{40}", opt["ref"])
                        and "repository" not in opt, "Checkout nicht fest gebunden")
                pfad = opt.get("path", "")
                if pfad in ("", "app"):
                    fordere(opt["ref"] == erwartet, "Abweichender Checkout")
                    gefunden = True
                if pfad == "quelle":
                    fordere(opt["ref"] == lokal["WERKZEUG"], "Abweichendes Werkzeug")
        fordere(gefunden, "Hauptquelle fehlt")
    fordere(text.count("\njobs:\n") == 1 and text.endswith("\n"), "Jobgrenze fehlt")
    return d, text.split("\njobs:\n")[1]


def buendeln(kern, plan, vorhanden=()):
    a, erste = vorlage(*kern, KERN)
    b, zweite = vorlage(*plan, LERNPLAN)
    env = a["env"] | b["env"]
    fordere(env == b["env"] and all(env[k] == v for k, v in a["env"].items())
            and env["WERKZEUG"] == env["WERKZEUGE"] and env["PRODUKT"] == env["STAND"],
            "Unterschiedliche Quellstände oder Werkzeuge")
    # Der Zweigname hängt von den Inhalten ab, nicht von den Namen der alten Zweige.
    zweite = zweite.replace("  teilprobe:\n", "  teilprobe_werkstatt:\n", 1)
    jobs = a["jobs"] | {("teilprobe_werkstatt" if k == "teilprobe" else k): v
                        for k, v in b["jobs"].items()}
    kopf = {"name": "Chnobel · Acht Linux-Prüfungen ohne Freigabe",
            "on": {"push": {"branches": [ZWEIG]}},
            "permissions": {"contents": "read"}, "env": dict(sorted(env.items()))}
    text = yaml.safe_dump(kopf, allow_unicode=True, sort_keys=False) + "jobs:\n" + erste + zweite
    zweig = ZWEIG + sha256(text.encode()).hexdigest()[:20]
    fertig = text.replace(ZWEIG, zweig, 1)
    fordere(lesen(fertig)["jobs"] == jobs and len(jobs) == 8, "Jobinhalt verändert")
    fordere(zweig not in vorhanden, "Dieser Lauf ist bereits vorgesehen oder vorhanden")
    return fertig


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kern", type=Path)
    parser.add_argument("plan", type=Path)
    parser.add_argument("--geprueft", nargs=2, required=True, metavar=("KERN_SHA256", "PLAN_SHA256"))
    parser.add_argument("--zweige", type=Path, required=True, help="Vorhandene und geplante Zweignamen, einer pro Zeile")
    args = parser.parse_args()
    try:
        a, b = args.geprueft
        sys.stdout.buffer.write(buendeln((args.kern.read_bytes(), a), (args.plan.read_bytes(), b),
                                        args.zweige.read_text(encoding="utf-8").splitlines()).encode())
    except (KeyError, OSError, ValueError, TypeError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
