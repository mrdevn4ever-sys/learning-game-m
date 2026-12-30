"""Nur tatsächliche, warnungsfreie Ausführungen desselben Diagnoseversuchs verbinden."""
from collections import Counter
import json
import re

from produkt.werkzeuge.ci.phase0_evidence import validate_ipad
from plan import FOLGEN, GRUPPEN, INVENTAR, LESETIPP, STAND, binden, hashwert, verlange, verteilen

TON = "Lesetipp mit zwei bestätigten Wiedergabestarts"
UT = re.compile(r"Test Case '-\[(ChnobelUITests\.\w+) (\w+)\]' (started|passed|failed|skipped)\b")
UUID = re.compile("[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}")

# Xcode kann eine Prioritätswarnung nur im Prozessprotokoll ausgeben.
# Nur die bekannten technischen Vorspanne entfernen. Bei der UI-Automation
# kommen auch eingegebene Texte und die Beschriftungen gesuchter Tasten vor.
FARBE = re.compile(r"\x1b\[[0-9;]*m")
LOGKOPF = re.compile(
    r"(?:(?:\d{4}-\d\d-\d\d[ T])?\d\d:\d\d:\d\d(?:\.\d+)?(?:Z|[+-]\d\d:?\d\d)? )?"
    r"(?:[\w.-]+(?:\([\w.-]+\))?\[\d+(?::[0-9a-fA-Fx]+)?\]:? )?"
    r"(?:\[RuntimeIssues\] )?", re.I)
DIAGNOSE = re.compile(r"(?:(?:Thread Performance Checker|Runtime Warning|Warning): *"
                      r"|\[Thread Performance Checker\] *){1,3}", re.I)
WARTEKETTE = re.compile(r"Thread running at [\w-]+ quality-of-service class "
                        r"waiting on a lower QoS thread\b", re.I)
PRIORITAET = re.compile(r"priority inversions?\b", re.I)


def prioritaetswarnung(protokoll):
    for roh in protokoll.splitlines():
        zeile = " ".join(FARBE.sub("", roh).split())
        kopf = LOGKOPF.match(zeile).end()
        meldung = DIAGNOSE.match(zeile, kopf)
        if meldung and PRIORITAET.match(zeile, meldung.end()):
            return True
        if WARTEKETTE.match(zeile, meldung.end() if meldung else kopf):
            return True
    return False


def ohne_doppel(schluessel):
    verlange(len(dict(schluessel)) == len(schluessel), "Doppeltes JSON-Feld")
    return dict(schluessel)


def lesen(text):
    return json.loads(text, object_pairs_hook=ohne_doppel)


def tonpruefung(protokoll, pflicht):
    aktiv = None
    starts = ende = treffer = 0
    for zeile in protokoll.splitlines():
        fall = UT.search(zeile)
        if fall:
            name = fall[1] + "." + fall[2]
            if fall[3] == "started":
                aktiv = name
                starts += int(name == LESETIPP)
            else:
                ende += int(name == aktiv == LESETIPP and fall[3] == "passed")
                aktiv = None
        if zeile.strip() == TON:
            verlange(aktiv == LESETIPP, "Wiedergabestarts im falschen Fall")
            treffer += 1
    verlange((starts, treffer, ende) == (int(pflicht),) * 3, "Wiedergaben nicht belegt")


def ui_verlauf(protokoll, namen):
    # Keine übergangenen Erstfehler und keine unvollständigen Wiederanläufe.
    aktuell = None
    bestanden = Counter()
    for zeile in protokoll.splitlines():
        m = UT.search(zeile)
        if not m:
            continue
        name = m[1] + "." + m[2]
        if m[3] == "started":
            verlange(aktuell is None, "Überlappende oder abgebrochene Tests")
            aktuell = name
        else:
            verlange(name == aktuell and m[3] == "passed", "Fehler oder unerwartetes Testende")
            bestanden[name] += 1
            aktuell = None
    verlange(aktuell is None and bestanden == Counter(namen), "Lücken im Xcode-Protokoll")


def zuordnung(nr, gruppe, quelle, lauf, versuch):
    verlange(type(nr) is int and 1 <= nr <= FOLGEN, "Folgennummer")
    verlange(re.fullmatch(r"[0-9a-f]{40}", quelle) and
             all(re.fullmatch(r"[1-9][0-9]*", i) for i in (lauf, versuch)), "Laufkennung")
    return {"produkt": STAND, "inventar": INVENTAR, "werkzeug": quelle,
            "lauf": lauf, "versuch": versuch, "folge": nr, "teil": hashwert(gruppe)}


def ergebnis(nr, gruppe, kontext, ipad, status, summary, baum, protokoll):
    verlange(type(status) is int and status == 0, "Xcode nicht erfolgreich")
    verlange(UUID.fullmatch(ipad), "Ungültiges Ziel")
    geraete = summary.get("devicesAndConfigurations")
    verlange(isinstance(geraete, list) and len(geraete) == 1
             and geraete[0]["device"]["deviceId"].lower() == ipad.lower(), "Falscher Simulator")
    for feld in ("warnings", "runtimeWarnings", "warningCount", "runtimeWarningCount"):
        if feld in summary:
            wert = summary[feld]
            verlange((type(wert) is int and wert == 0) or wert == [], "Warnung in der Zusammenfassung")
    # Unveränderter Prüfer. Ein Runtime-Warning-Kind am Testfall sperrt den Teil.
    geprueft = validate_ipad(summary, baum, gruppe)
    ids = {g: geprueft[g]["executedTestIds"] for g in GRUPPEN}
    verlange(not prioritaetswarnung(protokoll), "Prioritätswarnung im Xcode-Protokoll")
    ui_verlauf(protokoll, ids["ui"])
    tonpruefung(protokoll, LESETIPP in ids["ui"])
    return {"bindung": zuordnung(nr, gruppe, *kontext), "ids": ids}


def sammeln(daten, kontext, jobs):
    folgen = verteilen(daten)
    verlange(set(jobs) == {f"folge{n}" for n in range(1, FOLGEN + 1)}, "Falsche Jobliste")
    gesamt = {g: Counter() for g in GRUPPEN}
    for nr, gruppe in enumerate(folgen, 1):
        job = jobs[f"folge{nr}"]
        verlange(job["result"] == "success", "Abbruch oder fehlgeschlagene Folge")
        ausgabe = lesen(job["outputs"]["beleg"])
        verlange(set(ausgabe) == {"bindung", "ids"} and
                 hashwert(ausgabe["bindung"]) == hashwert(zuordnung(nr, gruppe, *kontext)),
                 "Fremde Folge oder falscher Versuch")
        verlange(set(ausgabe["ids"]) == set(GRUPPEN), "Falsche Testgruppen")
        for g in GRUPPEN:
            ids = ausgabe["ids"][g]
            verlange(isinstance(ids, list) and Counter(ids) == Counter(r["id"] for r in gruppe[g]["definitions"]),
                     "Testfall fehlt, ist fremd oder doppelt")
            gesamt[g].update(ids)
    soll = binden(daten)
    for g in GRUPPEN:
        verlange(gesamt[g] == Counter(r["id"] for r in soll[g]), "Falsches Gesamtinventar")
    return {g: gesamt[g].total() for g in GRUPPEN}
