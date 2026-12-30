"""Lokaler Nachweis einer neuen Mac-Zuteilung nach einem abgebrochenen Auftrag."""
from datetime import datetime, timezone
import json
import re

from laufstand import fordere, nummer

PROJEKT = "mrdevn4ever-sys/learning-game-m"
API = f"https://api.github.com/repos/{PROJEKT}/actions"
WEB = f"https://github.com/{PROJEKT}/actions"
# Auch bei leerer Warteschlange und neuer Produktkennung bleibt der Vorfall
# bekannt. Die blosse Abwesenheit des abgebrochenen Jobs entlastet nicht.
AUSFALL = 52741800395
ENDE = datetime(2026, 12, 30, 11, 51, 32, tzinfo=timezone.utc)


def zeit(wert):
    fordere(isinstance(wert, str) and re.fullmatch(r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9:]{8}Z", wert),
            "Zeitangabe der Mac-Zuteilung fehlt")
    return datetime.strptime(wert, "%Y-%m-%dT%H:%M:%SZ").replace(tzinfo=timezone.utc)


def pruefen(jobs, jetzt):
    fordere(isinstance(jobs, list) and jobs, "Liste der Mac-Aufträge fehlt")
    ids = set()
    sperre = ENDE
    erfolge = []
    for job in jobs:
        fordere(isinstance(job, dict), "Unvollständiger Mac-Auftrag")
        nr, lauf = job.get("id"), job.get("run_id")
        fordere(nummer(nr) and nummer(lauf) and nr not in ids and nummer(job.get("run_attempt")),
                "Auftrag fehlt oder doppelt")
        ids.add(nr)
        fordere(job.get("url") == f"{API}/jobs/{nr}" and job.get("run_url") == f"{API}/runs/{lauf}"
                and job.get("html_url") == f"{WEB}/runs/{lauf}/job/{nr}"
                and isinstance(job.get("head_sha"), str) and re.fullmatch("[a-f0-9]{40}", job["head_sha"]),
                "Abweichende Quelle des Mac-Auftrags")
        fordere(job.get("labels") == ["macos-26"] and job.get("status") == "completed",
                "Mac-Auftrag offen oder falsche Plattform")
        status, runner, schritte = job.get("conclusion"), job.get("runner_id"), job.get("steps")
        fordere("runner_id" in job and (runner is None or type(runner) is int and runner >= 0)
                and isinstance(schritte, list), "Unklare Zuteilung")
        ende = zeit(job.get("completed_at"))
        fordere(ende <= jetzt, "Mac-Auftrag liegt in der Zukunft")
        if status == "skipped":
            # Bei übersprungenen Jobs kann GitHub den Beginn eine Sekunde
            # nach dem Ende melden. Sie belegen keine Übergabe an einen Mac.
            fordere(not runner and not schritte, "Übersprungener Auftrag mit Ausführung")
            continue
        start = zeit(job.get("started_at"))
        fordere(zeit(job.get("created_at")) <= start <= ende, "Zeitfolge des Mac-Auftrags")
        if not runner:
            fordere(not schritte and status in {"cancelled", "failure", "startup_failure", "timed_out"},
                    "Widersprüchlicher Auftrag ohne Mac")
            sperre = max(sperre, ende)
            continue
        fordere(status in {"success", "cancelled", "failure", "timed_out"}, "Unklarer Auftragsstatus")
        if status != "success":
            # Ein beendeter Auftrag mit unfertigen Schritten belegt keine
            # zuverlässige Ausführung, auch wenn ein Rechner zugeteilt war.
            # Ein regulär abgeschlossener roter Test bleibt davon getrennt.
            if not schritte or any(not isinstance(s, dict) or s.get("status") != "completed"
                                    or not s.get("conclusion") for s in schritte):
                sperre = max(sperre, ende)
            continue
        fordere(job.get("runner_group_name") == "GitHub Actions"
                and isinstance(job.get("runner_name"), str) and job["runner_name"].strip()
                and start < ende and schritte and all(
                    isinstance(s, dict) and isinstance(s.get("name"), str) and s["name"].strip()
                    and s.get("status") == "completed" and s.get("conclusion") in {"success", "skipped"}
                    for s in schritte) and any(s["conclusion"] == "success" for s in schritte),
                "Erfolg ohne ausgeführte Schritte auf einem bereitgestellten Mac")
        if lauf != AUSFALL:
            erfolge.append((start, nr))
    fordere(erfolge and max(erfolge)[0] > sperre,
            f"Nach der letzten unvollständigen Mac-Ausführung fehlt ein erfolgreicher Mac-Auftrag. Siehe Lauf {AUSFALL}.")
    return max(erfolge)[1]


def eindeutig(paare):
    daten = dict(paare)
    fordere(len(daten) == len(paare), "Doppeltes Feld im Mac-Auftrag")
    return daten


def datei(pfad):
    daten = json.loads(pfad.read_text(encoding="utf-8"), object_pairs_hook=eindeutig)
    return pruefen(daten, datetime.now(timezone.utc))
