"""Erstellt lokal aus zwei geprüften Linux-Diagnosen eine gemeinsame YAML-Datei."""
import argparse
import json
from hashlib import sha256
from pathlib import Path
import re
import sys
import subprocess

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


OFFEN = ("queued", "in_progress", "waiting", "requested", "pending")
PROJEKT = "mrdevn4ever-sys/learning-game-m"


def eindeutige_felder(paare):
    werte = dict(paare)
    fordere(len(werte) == len(paare), "Doppelter JSON-Schlüssel in der Laufabfrage")
    return werte


def keine_parallele_probe(ordner):
    """Lies nur lokale GitHub-Antworten. Ein anderer Stand kann bereits in Ausführung sein."""
    gesehen = {}
    laufend = set()
    abgeschlossen = set()
    for status in (*OFFEN, "aktuell"):
        roh = (ordner / (status + ".json")).read_text(encoding="utf-8")
        daten = json.loads(roh, object_pairs_hook=eindeutige_felder)
        fordere(isinstance(daten, dict), "Laufabfrage unlesbar")
        n, zeilen = daten["total_count"], daten["workflow_runs"]
        fordere(type(n) is int and n >= 0 and isinstance(zeilen, list), "Laufabfrage unvollständig")
        # Im Unterschied zu den Statusfiltern ist die letzte Abfrage eine Stichprobe.
        if status == "aktuell":
            fordere(n > 0 and len(zeilen) == min(n, 100), "Aktuelle Vergleichsseite fehlt")
        else:
            fordere(n == len(zeilen), "Statusabfrage unvollständig")
        seite = set()
        for zeile in zeilen:
            fordere(isinstance(zeile, dict) and zeile["repository"]["full_name"] == PROJEKT,
                    "Fremder Lauf oder fehlende Projektangabe")
            nr, zustand, ende = zeile["id"], zeile["status"], zeile["conclusion"]
            fordere(type(nr) is int and nr > 0 and nr not in seite, "Ungültige oder doppelte Laufnummer")
            seite.add(nr)
            fordere(isinstance(zeile["head_branch"], str) and zeile["head_branch"].strip()
                    and zeile["head_branch"].strip() == zeile["head_branch"], "Zweig fehlt")
            zweig = zeile["head_branch"].removeprefix("refs/heads/")
            if status != "aktuell":
                fordere(zustand == status and nr not in gesehen, "Zustandswechsel, Abfragen erneuern")
                gesehen[nr] = (zweig, status)
            elif nr in gesehen:
                fordere(gesehen[nr] == (zweig, zustand), "Widersprüchlicher Laufstand")
            if zustand == "completed":
                fordere(isinstance(ende, str) and ende.strip(), "Abschluss ohne Ergebnis")
                # Auch wenn der Diagnosezweig inzwischen gelöscht wurde,
                # bleibt sein Name auf der jüngsten Ergebnisseite erhalten.
                abgeschlossen.add(zweig)
                continue
            fordere(zustand in OFFEN and ende is None, "Offener Lauf mit unklarem Zustand")
            if zweig.startswith(("ci/lernheft-", "ci/lernplan-")):
                laufend.add(nr)
            elif status == "aktuell":
                fordere(nr in gesehen, "Neuer laufender Auftrag, Abfragen erneuern")
    fordere(not laufend, "Linux-Prüfung noch offen · " + ", ".join(map(str, sorted(laufend))))
    return abgeschlossen


KERN = {"inventar", "antwortfolgen", "teilprobe", "schreibprobe", "verlauf"}
LERNPLAN = {"teilprobe", "bereiche", "begriffe"}
ZWEIG = "ci/lernplan-gesamt-"
PAKETBILD = "swift:6.2.1-noble@sha256:0e4716bd34384d22963a63afbdbc93be3129dfd0753185aa1ded27755abdcae8"
PAKETSTART = f"""set -euo pipefail
test "$(git rev-parse HEAD)" = "$STAND"
docker pull {PAKETBILD}
docker run --rm --network none {PAKETBILD} swift --version
mkdir "$RUNNER_TEMP/ausgabe"
if ! docker run --rm -i --user "$(id -u):$(id -g)" -e HOME=/tmp -e XDG_CACHE_HOME=/tmp/cache -e SWIFTPM_MODULECACHE_OVERRIDE=/tmp/clang -v "$PWD/produkt/Packages:/code:ro" -v "$RUNNER_TEMP/ausgabe:/ausgabe" --workdir /code --network none {PAKETBILD} bash -s -- /ausgabe > "$RUNNER_TEMP/gesamt.log" 2>&1 <<'PAKETLAUF'
"""
PAKETENDE = """PAKETLAUF
then
  tail -n 12 "$RUNNER_TEMP/gesamt.log" | cut -c1-260
  grep -m 50 -E 'error:|✘' "$RUNNER_TEMP/gesamt.log" | cut -c1-280 || true
  exit 1
fi
tail -n 1 "$RUNNER_TEMP/gesamt.log"
"""
PAKETABGLEICH = """python - <<'PY'
import os, json
from pathlib import Path
from produkt.werkzeuge.ci.phase0_evidence import validate_swiftpm
temp = Path(os.environ["RUNNER_TEMP"])
inv = json.loads((temp/"inventar.json").read_text())
for f in (temp/"ausgabe").glob("*.xml"):
    print(f.name, f.stat().st_size, f.open().read(190))
test = validate_swiftpm(temp/"ausgabe/gesamt.xml", temp/"ausgabe/gesamt-swift-testing.xml", inv["packages"])
print("SWIFTPM-V1",test["executed"],test["frameworks"])
"""
BUCHDAUER = """import xml.etree.ElementTree as ET
zeiten = [x.get("time") for x in ET.parse(temp/"ausgabe/gesamt-swift-testing.xml").iter("testcase") if "standabgleichBindetDenBuchzugriffAnDieGanzeRevision" in x.get("name","")]
if len(zeiten)==1: print("BUCHDAUER-V1",zeiten[0])
"""


def paketlauf(kern):
    """Nur den neuen Inventarjob prüfen. Kein Shellprogramm ausführen."""
    job = kern["jobs"]["inventar"]
    fordere(all(isinstance(s.get("run", ""), str) for s in job["steps"]),
            "Paketlauf enthält einen ungültigen Befehl")
    spur = re.compile(r"PAKETLAUF|validate_swiftpm|--xunit-output|\bswift(?:\s+|-)test\b|bash\s+-s\s+--\s+/ausgabe")
    fund = [s for s in job["steps"] if spur.search(s.get("run", "").replace("\\\n", ""))]
    fordere(len(fund) == 1, "Paketlauf fehlt oder ist nicht eindeutig")
    schritt, = fund
    fordere(schritt.get("if") == "always()" and set(schritt) <= {"name", "if", "run"}
            and job.get("defaults", {}) in ({}, {"run": {"shell": "bash"}}),
            "Paketlauf muss vollständig mit Bash ausgeführt werden")
    # Die Liste der ausgegebenen Messmarken darf wachsen. Aufruf, Fehlerweg
    # und Prüfung beider Berichte müssen im selben Schritt erhalten bleiben.
    skript = Path(__file__).with_name("paketlauf.sh").read_bytes().decode("utf-8")
    anfang = PAKETSTART + skript + PAKETENDE
    lauf = schritt["run"]
    fordere(lauf.startswith(anfang), "Paketlauf oder Swift-Container weicht ab")
    marken, _, rest = lauf[len(anfang):].partition("\n")
    schluss = 'PY\ntest -z "$(git status --porcelain)"\n'
    fordere(re.fullmatch(r'''sed -n '/\^[A-Z0-9-]+ /p(?:; /\^[A-Z0-9-]+ /p)*' "\$RUNNER_TEMP/gesamt\.log"''', marken)
            and rest in (PAKETABGLEICH + schluss, PAKETABGLEICH + BUCHDAUER + schluss),
            "Paketlauf ohne eindeutigen XML-Abgleich")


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
        fordere("strategy" not in job, "Keine Matrix für die lokale Diagnosevorlage")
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


def pruefschritte(job):
    # Die fest gebundenen Checkout-Referenzen sind in den Schritten enthalten.
    # Geänderte Beschriftungen und Namen der Jobs ändern die Prüfung nicht.
    fordere(isinstance(job, dict) and job.get("runs-on") and isinstance(job.get("steps"), list)
            and job["steps"], "Früherer Job unvollständig")
    schritte = []
    for schritt in job["steps"]:
        fordere(isinstance(schritt, dict) and ("uses" in schritt) != ("run" in schritt),
                "Prüfschritt unvollständig")
        eintrag = {k: v for k, v in schritt.items() if k != "name"}
        if "run" in eintrag:
            fordere(isinstance(eintrag["run"], str) and eintrag["run"].strip(),
                    "Prüfschritt unvollständig")
            eintrag["run"] = eintrag["run"].strip()
        else:
            fordere(isinstance(eintrag["uses"], str) and eintrag["uses"].strip(),
                    "Prüfschritt unvollständig")
        schritte.append(eintrag)
    return job["runs-on"], schritte


def inventar_aus_gruppe(alt, zuvor, jetzt, neu):
    """Der Gesamtplan ergänzt drei globale Angaben für seine Lernplanjobs."""
    if len(alt["jobs"]) != len(KERN) + len(LERNPLAN):
        return False
    zusatz = {"PRODUKT", "WERKZEUG", "WERKZEUGE"}
    if zusatz & jetzt.keys() or zuvor.keys() - jetzt.keys() != zusatz:
        return False
    if (zuvor["PRODUKT"] != jetzt["STAND"] or zuvor["WERKZEUG"] != zuvor["WERKZEUGE"]
            or not re.fullmatch("[a-f0-9]{40}", str(zuvor["WERKZEUG"]))
            or any(alt["env"].get(k) != zuvor[k] for k in zusatz)):
        return False
    # Nur die bekannte Ergänzung ausblenden. Ein direkter Zugriff auf
    # diese Variablen oder zusätzliche Varianten ändern die Prüfung.
    if re.search(r"\b(?:PRODUKT|WERKZEUGE?)\b", str(pruefschritte(neu))):
        return False
    return {k: v for k, v in zuvor.items() if k not in zusatz} == jetzt


def ohne_wiederholung(aktuell, vorher):
    # Bereits gestartete Vorlagen werden nur gelesen. Kein Schritt wird
    # ausgeführt. Namen und Auslöser können sich bei einer Kopie ändern.
    gemeinsam = {}
    for teil in aktuell:
        gemeinsam.update(teil["env"])
    for roh in vorher:
        alt = lesen(roh.decode("utf-8"))
        fordere(isinstance(alt, dict) and isinstance(alt.get("jobs"), dict)
                and isinstance(alt.get("env"), dict) and alt["jobs"]
                and re.fullmatch("[a-f0-9]{40}", str(alt["env"].get("STAND", ""))),
                "Frühere Vorlage unvollständig")
        for job in alt["jobs"].values():
            fordere(isinstance(job, dict) and isinstance(job.get("env", {}), dict)
                    and isinstance(job.get("steps"), list) and job["steps"],
                    "Früherer Job unvollständig")
            schritte = pruefschritte(job)
            for vorlage in aktuell:
                for neu in vorlage["jobs"].values():
                    if schritte != pruefschritte(neu):
                        continue
                    zuvor = alt["env"] | job.get("env", {})
                    jetzt = vorlage["env"] | neu.get("env", {})
                    # Im Gesamtplan kommen Variablen des anderen Teils hinzu.
                    # Bei abweichenden Quellen ist es eine andere Prüfung.
                    if zuvor.get("STAND") != jetzt["STAND"]:
                        continue
                    gruppe = gemeinsam | neu.get("env", {})
                    if (zuvor == jetzt or zuvor == gruppe
                            or (vorlage["jobs"].keys() == {"inventar"}
                                and inventar_aus_gruppe(alt, zuvor, jetzt, neu))):
                        raise ValueError("Prüfschritte für dieselbe Quelle bereits vorhanden")


def ansichten(plan, app):
    """Lokale Gegenprobe. Keine Befehle aus der Vorlage ausführen."""
    aufruf = ('python -I -B quelle/steuerung/werkzeuge/lernreise/aufgabenansicht.py app '
              '| tee "$RUNNER_TEMP/rueckgabe"')
    muster = re.compile(r"grep -Fx '(AUFGABENANSICHT-V1 [0-9]+ [0-9]+ [0-9]+)' "
                        r'"\$RUNNER_TEMP/rueckgabe"')
    zeilen = [(i, j, zeile.strip())
              for i, schritt in enumerate(plan["jobs"]["teilprobe"]["steps"])
              for j, zeile in enumerate(schritt.get("run", "").splitlines())]
    messung = [(i, j) for i, j, z in zeilen if z == aufruf]
    ziel = [(i, j, m[1]) for i, j, z in zeilen if (m := muster.fullmatch(z))]
    fordere(len(messung) == len(ziel) == 1 and messung[0][0] == ziel[0][0]
            and messung[0][1] < ziel[0][1], "Aufgabenansicht fehlt oder ist nicht eindeutig")
    programm = Path(__file__).resolve().parents[1] / "aufgabenansicht.py"
    probe = subprocess.run([sys.executable, "-I", "-B", programm, app], capture_output=True)
    fordere(probe.returncode == 0, "Lokale Prüfung der Aufgabenansicht fehlgeschlagen")
    ist = probe.stdout.decode("utf-8").splitlines()
    fordere(len(ist) == 1 and re.fullmatch(r"AUFGABENANSICHT-V1 [0-9]+ [0-9]+ [0-9]+", ist[0]),
            "Unvollständige Messung der Aufgabenansicht")
    fordere(ist[0] == ziel[0][2], f"Aufgabenansicht weicht ab. Vorlage {ziel[0][2]}, lokal {ist[0]}")


def erhaltungsprobe(daten, erhaltung):
    # altstand nutzt denselben strengen YAML-Leser wie die Vorlagenprüfung.
    from altstand import vergleichen
    try:
        anders = vergleichen(daten, erhaltung)
    except (OSError, KeyError, AttributeError, TypeError, ValueError, RecursionError) as fehler:
        if erhaltung is None:
            raise ValueError("ALTSTAND-V1 --erhaltung für phase0-ci erforderlich") from fehler
        raise ValueError("ALTSTAND-V1 ZUORDNUNG OFFEN") from fehler
    if anders:
        raise ValueError("ALTSTAND-V1 ABWEICHUNG " + " ".join(anders))


def buendeln(kern, plan, vorhanden=(), vorher=(), *, app=None, erhaltung=None):
    a, erste = vorlage(*kern, KERN)
    paketlauf(a)
    b, zweite = vorlage(*plan, LERNPLAN)
    for daten in (a, b):
        erhaltungsprobe(daten, erhaltung)
    ohne_wiederholung((a, b), vorher)
    env = a["env"] | b["env"]
    fordere(env == b["env"] and all(env[k] == v for k, v in a["env"].items())
            and env["WERKZEUG"] == env["WERKZEUGE"] and env["PRODUKT"] == env["STAND"],
            "Unterschiedliche Quellstände oder Werkzeuge")
    if app is not None:
        ansichten(b, app)
        if "--profilstart" in zweite:
            programm = Path(__file__).resolve().with_name("heftstand.py")
            probe = subprocess.run([sys.executable, "-I", "-B", programm, app], capture_output=True)
            fordere(probe.returncode == 0 and probe.stdout == b"HEFTSTAND-V1 9\n" and not probe.stderr,
                    "Historische Reisehefttests vor dem Start kontrollieren")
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
    # Ein bekannter Einzelzweig steht für fünf oder drei schon eingeplante
    # Jobs. Ein neuer Gesamtzweig würde diesen Teil nochmals ausführen.
    bekannt = {z.strip().removeprefix("refs/heads/") for z in vorhanden if z.strip()}
    einzelzweige = {daten["on"]["push"]["branches"][0] for daten in (a, b)}
    fordere(zweig not in bekannt, "Dieser Lauf ist bereits vorgesehen oder vorhanden")
    fordere(not (einzelzweige & bekannt), "Ein Teil dieser Prüfung ist bereits vorgesehen oder vorhanden")
    return fertig


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("kern", type=Path)
    parser.add_argument("plan", type=Path)
    parser.add_argument("--geprueft", nargs=2, required=True, metavar=("KERN_SHA256", "PLAN_SHA256"))
    parser.add_argument("--zweige", type=Path, required=True, help="Vorhandene und geplante Zweignamen, einer pro Zeile")
    parser.add_argument("--vorher", type=Path, action="append", default=[],
                        help="Bereits gestartete Linux-Vorlage, einmal je Datei")
    parser.add_argument("--app", type=Path, help="Produktverzeichnis mit produkt/App für die lokale Gegenprobe")
    parser.add_argument("--erhaltung", type=Path, help="Erhaltungsbericht zum Produkt bei direktem phase0-ci")
    parser.add_argument("--laufstand", type=Path, required=True, help="Lokale GitHub-Antworten zu offenen Läufen")
    args = parser.parse_args()
    try:
        abgeschlossen = keine_parallele_probe(args.laufstand)
        a, b = args.geprueft
        sys.stdout.buffer.write(buendeln((args.kern.read_bytes(), a), (args.plan.read_bytes(), b),
                                        abgeschlossen.union(args.zweige.read_text(encoding="utf-8").splitlines()),
                                        (pfad.read_bytes() for pfad in args.vorher), app=args.app,
                                        erhaltung=args.erhaltung).encode())
    except (KeyError, OSError, ValueError, TypeError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
