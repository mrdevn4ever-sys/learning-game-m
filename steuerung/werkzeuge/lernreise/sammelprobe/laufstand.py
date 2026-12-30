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


def nur_abgleich(job):
    """Die Vereinigung darf keine weiteren, unbekannten Prüfungen enthalten."""
    if job["conclusion"] != "failure" or not nummer(job["runner_id"]):
        return False
    vergleiche = 0
    for s in job["steps"]:
        name, ende = s["name"], s["conclusion"]
        if s.get("status") != "completed":
            return False
        if re.fullmatch(r"Jede der [1-9][0-9]* Identitäten für diesen Versuch genau einmal abgleichen", name):
            if ende != "failure":
                return False
            vergleiche += 1
        elif name in ("Set up job", "Beide unveränderten Quellstände prüfen", "Complete job"):
            if ende != "success":
                return False
        elif re.fullmatch(r"(Post )?Run actions/(checkout|setup-python)@[0-9a-f]{40}", name):
            if ende != "success" and not (name.startswith("Post ") and ende == "skipped"):
                return False
        else:
            return False
    return vergleiche == 1


def pruefausfuehrung(jobs, ohne, ende):
    """Nur den Ausschluss eines Prüfstarts ableiten, nie einen positiven Testnachweis."""
    fehlt = sorted(j["id"] for j in jobs if j["conclusion"] == "skipped"
                   and j["runner_id"] in (None, 0) and not j["steps"])
    info = dict(status="ungeklaert", grund=None, uebersprungen=fehlt, abgleich=None)
    if not ohne or ende not in ("failure", "cancelled"):
        return info
    if len(ohne) + len(fehlt) == len(jobs):
        return dict(info, status="nicht_gestartet", grund="keine_zuteilung")

    # Ein alter Schlussjob konnte auch nach elf ausgelassenen Gruppen starten.
    # Alle Namen eindeutig prüfen, unabhängig von der Reihenfolge der API-Seiten.
    rollen = {j.get("name"): j for j in jobs}
    soll = {"pakete", "vereinigung", *(f"folge{i}" for i in range(1, 12))}
    if "einstieg" in rollen:
        soll.add("einstieg")
    if ende != "failure" or len(rollen) != len(jobs) or rollen.keys() != soll:
        return info
    vergleich = rollen["vereinigung"]
    if (ohne == [rollen["pakete"]["id"]] and len(fehlt) == len(jobs) - 2
            and nur_abgleich(vergleich)):
        return dict(info, status="nicht_gestartet", grund="nur_abgleich", abgleich=vergleich["id"])
    return info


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
    ohne_ende = []
    for j in jobs:
        fordere(nummer(j["id"]) and j["id"] not in ids and j["status"] == "completed",
                "Jobkennung oder Zustand")
        ids.add(j["id"])
        fordere(nummer(j["run_id"]) and nummer(j["run_attempt"])
                and (j["run_id"], j["head_sha"], j["run_attempt"]) == (nr, sha, versuch),
                "Stand, Versuch oder Lauf abweichend")
        status, runner, schritte = j["conclusion"], j["runner_id"], j["steps"]
        fordere(runner is None or (type(runner) is int and runner >= 0), "Ungültige Runnerkennung")
        fordere(isinstance(schritte, list) and status in
                ("success", "cancelled", "failure", "timed_out", "skipped", "neutral", "startup_failure"),
                "Unbekannter Jobzustand")
        fordere(all(isinstance(s, dict) and isinstance(s.get("name"), str)
                    and s["name"].strip() and "conclusion" in s for s in schritte),
                "Unvollständige Schrittangabe")
        # Nach einem Abbruch können Schritte im abgeschlossenen Job weiter
        # als laufend oder wartend erscheinen. Einen belegten Fehler davor
        # und die fehlenden Endstände unabhängig voneinander festhalten.
        for schritt in schritte:
            zustand = schritt.get("status", "completed")
            if zustand != "completed" or schritt["conclusion"] is None:
                ohne_ende.append(dict(job=j["id"], schritt=schritt["name"],
                                      letzterStatus=zustand if zustand in ("in_progress", "pending", "queued")
                                      else "unbekannt"))
        probleme = [s["name"] for s in schritte if s.get("status", "completed") == "completed"
                    and s["conclusion"] in ("failure", "timed_out")]
        if (status == "success" and nummer(runner)
                and all(s.get("status", "completed") == "completed"
                        and s["conclusion"] in ("success", "skipped") for s in schritte)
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
                schrittfehler=fehlgeschlagen, ohneEndstand=ohne_ende,
                ohneZuteilung=sorted(ohne), weitere=sorted(rest),
                pruefausfuehrung=pruefausfuehrung(jobs, ohne, ende), freigabe=False)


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
