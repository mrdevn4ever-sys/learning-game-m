"""Unterscheidet technische Ausführung und fehlende Zuteilung einer iPad-Diagnose.

Eingabe ist ein JSON-Array mit je einer GitHub-Antwort unter "lauf" und
der zugehörigen vollständigen Jobliste unter "aufträge". Keine Netzaufrufe.
"""
import json
import re
import sys
from pathlib import Path


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def nummer(n):
    return type(n) is int and n > 0


def befund(lauf, aufträge):
    nr, sha, versuch = lauf["id"], lauf["head_sha"], lauf["run_attempt"]
    fordere(nummer(nr) and nummer(versuch) and re.fullmatch("[a-f0-9]{40}", sha)
            and lauf["head_branch"].startswith("ci/ipad-"), "Keine iPad-Diagnose")
    fordere(lauf["status"] == "completed", "Lauf nicht abgeschlossen")
    jobs = aufträge["jobs"]
    fordere(isinstance(jobs, list) and nummer(aufträge["total_count"])
            and len(jobs) == aufträge["total_count"], "Jobliste leer oder unvollständig")
    ende = lauf["conclusion"]
    ids, fehlgeschlagen, ohne, rest = set(), [], [], []
    for j in jobs:
        fordere(nummer(j["id"]) and j["id"] not in ids and j["status"] == "completed",
                "Jobkennung oder Zustand")
        ids.add(j["id"])
        fordere((j["run_id"], j["head_sha"], j["run_attempt"]) == (nr, sha, versuch),
                "Stand, Versuch oder Lauf abweichend")
        status, runner, schritte = j["conclusion"], j["runner_id"], j["steps"]
        fordere(isinstance(schritte, list) and status in
                ("success", "cancelled", "failure", "timed_out", "skipped", "neutral", "startup_failure"),
                "Unbekannter Jobzustand")
        probleme = [s["name"] for s in schritte if s["conclusion"] in ("failure", "timed_out")]
        if (status == "success" and nummer(runner) and not probleme
                and any(s["conclusion"] == "success" for s in schritte)):
            continue
        if status == "cancelled" and runner in (0, None) and not schritte:
            ohne.append(j["id"])
        elif status in ("failure", "timed_out") and nummer(runner) and probleme:
            fehlgeschlagen.append(dict(job=j["id"], schritte=probleme))
        else:
            rest.append(j["id"])
    if fehlgeschlagen:
        art = "Schritt fehlgeschlagen"
    elif len(ohne) == len(jobs):
        art = "Ohne Zuteilung abgebrochen"
    elif ohne or rest:
        art = "Unvollständig"
    elif ende == "success":
        art = "Jobs erfolgreich"
    else:
        art = "Ungeklärt"
    return dict(lauf=nr, workflowCommit=sha, versuch=versuch, github=ende, befund=art,
                schrittfehler=fehlgeschlagen, ohneZuteilung=sorted(ohne), weitere=sorted(rest),
                freigabe=False)


def einordnen(liste):
    fordere(isinstance(liste, list) and liste, "Eingabe fehlt")
    ergebnisse = [befund(**item) for item in liste]
    fordere(len({x["lauf"] for x in ergebnisse}) == len(ergebnisse), "Lauf mehrfach gezählt")
    return sorted(ergebnisse, key=lambda x: x["lauf"])


if __name__ == "__main__":
    try:
        print(json.dumps(einordnen(json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))),
                         indent=2, ensure_ascii=False))
    except (OSError, KeyError, ValueError, TypeError, AttributeError, IndexError) as fehler:
        sys.exit(str(fehler))
