"""Zeitliche Einordnung der Lesetipp-Probe. Kein Ursachen- oder Freigabenachweis.

Eine gemeinsame, nach Chnobel gefilterte Ausgabe von simctl log show über
stdin einlesen. JSON erhält die Prozesskennung und die höhere Zeitauflösung.
Kompakte Zeilen sind ebenfalls möglich. Die Warnungen aus dem Systemlog und
die Warnungsknoten aus xcresult sind verschiedene Beobachtungen. Nie addieren.
"""
from collections import Counter, defaultdict
from datetime import datetime, timezone
import json
import re
import sys


# Nur zwischen zwei sichtbaren Marken einordnen. Die Aufräumarbeiten der
# Synthese können sich zeitlich mit dem Aufbau des Players überschneiden.
FENSTER = {
    "Sitzung": ("Audiositzung", {"Suche"}),
    "Suche": ("Stimmenwahl", {"SucheBeendet"}),
    "Stimme": ("Stimme", {"Synthesizer"}),
    "Synthesizer": ("Synthesizer", {"Schreiben"}),
    "Schreiben": ("Schreibaufruf", {"SchreibenBeendet"}),
    "SchreibenBeendet": ("Pufferempfang", {
        "Endpuffer", "Empfangen", "Fertigmeldung", "Einzelwert", "Abbruch",
        "Frist", "Format", "FormatOderLaenge", "Unvollstaendig",
    }),
    "Empfangen": ("Tonspur", {"Aufbau", "Unvollstaendig"}),
    "Trennen": ("Synthese_abbauen", {"Getrennt"}),
    "Aufbau": ("Player_aufbauen", {"Player"}),
    "Zurueck": ("Zurueckspulen", {"Player"}),
    "Player": ("Vorbereiten", {"Abspielen"}),
    "Abspielen": ("Start", {"Gestartet", "KeinStart"}),
    "Stopp": ("Stoppen", {"Gestoppt"}),
}
MARKEN = set(FENSTER) | {"Empfang", "NichtVorbereitet"}
for _, enden in FENSTER.values():
    MARKEN.update(enden)

PRIORITAET = re.compile(r"priority inversion|quality-of-service", re.I)
KOMPAKT = re.compile(
    r"^(?P<zeit>\d{4}-\d\d-\d\d[ T]\d\d:\d\d:\d\d(?:\.\d+)?(?:Z|[+-]\d\d:?\d\d)?)\s+"
    r"(?:\w+\s+)?Chnobel(?:\[(?P<pid>\d+)(?::[0-9a-fxA-F]+)?\])?:?\s+(?P<text>.*)$"
)


def zeitpunkt(wert):
    if not isinstance(wert, str) or not re.search(r"[T ]\d\d:\d\d:\d\d", wert):
        return None
    try:
        zeit = datetime.fromisoformat(wert.replace("Z", "+00:00"))
        if zeit.tzinfo is not None:
            return zeit.astimezone(timezone.utc)
        return zeit
    except (ValueError, OverflowError):
        return None


def eintraege(roh):
    if roh.lstrip().startswith("["):
        for eintrag in json.loads(roh):
            if not isinstance(eintrag, dict):
                raise ValueError
            yield eintrag
        return
    for zeile in roh.splitlines():
        treffer = KOMPAKT.fullmatch(zeile.strip())
        if treffer:
            yield {"timestamp": treffer["zeit"], "processID": treffer["pid"],
                   "eventMessage": treffer["text"]}
        elif PRIORITAET.search(zeile):
            # Ein beschädigter Zeitstempel darf die Meldung nicht verschwinden lassen.
            yield {"eventMessage": zeile}


def fenster(marken):
    offen = {}
    for zeit, name in sorted(marken, key=lambda m: m[0]):
        if name in {"Sitzung", "Empfang", "Stopp", "Stimme"}:
            offen.clear()
        for start in list(offen):
            phase, enden = FENSTER[start]
            if name in enden:
                von = offen.pop(start)
                if von is not None and von < zeit:
                    yield von, zeit, phase
        if name in FENSTER:
            # Zwei gleichzeitige Aufträge sind ohne Auftragskennung untrennbar.
            offen[name] = None if name in offen else zeit


def bericht(roh):
    marken = defaultdict(list)
    warnungen = []
    andere = 0
    for zeile in eintraege(roh):
        pfad = zeile.get("processImagePath") or zeile.get("process")
        if pfad and str(pfad).rsplit("/", 1)[-1] != "Chnobel":
            continue
        text = zeile.get("eventMessage")
        if not isinstance(text, str):
            continue
        zeit = zeitpunkt(zeile.get("timestamp"))
        wert = zeile.get("processID")
        pid = int(wert) if re.fullmatch(r"[1-9][0-9]{0,9}", str(wert)) else None
        if PRIORITAET.search(text):
            warnungen.append((pid, zeit))
            continue
        m = re.search(r"\bChnobelTon ([A-Za-z]+)\s*$", text)
        if m and m[1] in MARKEN and zeit is not None and pid is not None:
            marken[pid].append((zeit, m[1]))
        elif "threadperformance" in str(zeile.get("subsystem", "")).lower() or "thread performance checker" in text.lower():
            andere += 1

    # Datum und Zone bleiben beim Vergleich erhalten. Zeiten mit und ohne
    # Zone lassen sich nicht vergleichbar machen, ohne eine Zone zu erraten.
    bereiche = []
    grenzen = defaultdict(set)
    for pid, protokoll in marken.items():
        for zone in (False, True):
            teil = [(t, art) for t, art in protokoll if (t.tzinfo is not None) == zone]
            for t, _ in teil:
                grenzen[t].add(pid)
            bereiche.extend((pid, a, b, phase) for a, b, phase in fenster(teil))

    mit_pid, ohne_pid, unklar = Counter(), Counter(), Counter()
    prozessmeldungen = Counter(p for p, _ in warnungen)
    phasen = defaultdict(Counter)
    for pid, zeit in warnungen:
        if zeit is None:
            unklar["Zeit_fehlt"] += 1
            continue
        if zeit in grenzen and (pid is None or pid in grenzen[zeit]):
            unklar["Zeitgleich_mit_Marke"] += 1
            continue
        treffer = [(p, phase) for p, a, b, phase in bereiche
                   if (pid is None or p == pid) and a.tzinfo == zeit.tzinfo and a < zeit < b]
        if len(treffer) == 1:
            (ohne_pid if pid is None else mit_pid)[treffer[0][1]] += 1
            if pid is not None:
                phasen[pid][treffer[0][1]] += 1
        elif treffer:
            unklar["Mehrere_Prozesse" if len({p for p, _ in treffer}) > 1 else "Mehrere_Phasen"] += 1
        elif pid is not None and pid not in marken:
            unklar["Prozess_ohne_Marken"] += 1
        else:
            unklar["Kein_eindeutiges_Zeitfenster"] += 1

    # Gleiche Zeit und Prozess können auch unterschiedliche Meldungen sein.
    # Jede Zeile zählt. Der Zusatzwert wird nie von der Gesamtzahl abgezogen.
    gleiche = Counter((p, t) for p, t in warnungen if p is not None and t is not None)
    # Pro App-Prozess nur Summen, ohne Kennungen und Zeiten. Die Zahl der
    # gestarteten Ausgaben hilft, Lesetipps von anderen Kaltstarts zu trennen.
    ablaeufe = []
    for pid, protokoll in marken.items():
        ablaeufe.append({
            "Starts": sum(name == "Gestartet" for _, name in protokoll),
            "Prioritaetsmeldungen": prozessmeldungen[pid],
            "Phasen": dict(phasen[pid]),
            "Unklar": prozessmeldungen[pid] - sum(phasen[pid].values()),
        })
    return {
        "Hinweis": "Zeitliche Nähe im Systemlog. Keine Ursachenaussage oder Freigabe.",
        "Prozesse_mit_Tonmarken": len(marken),
        "Pro_Tonprozess": ablaeufe,
        "Tonmarken": sum(map(len, marken.values())),
        "Prioritaetsmeldungen": len(warnungen),
        "Davon_weitere_zur_gleichen_Zeit_im_selben_Prozess": sum(n - 1 for n in gleiche.values()),
        "Prozess_und_Zeitfenster": dict(mit_pid),
        "Nur_Zeitfenster": dict(ohne_pid),
        "Unklar": dict(unklar),
        "Sonstige_ThreadPerformance_Eintraege": andere,
    }


def main():
    try:
        ausgabe = bericht(sys.stdin.read())
    except (ValueError, OSError, RecursionError):
        print("Tondiagnose konnte die Eingabe nicht lesen.", file=sys.stderr)
        return 2
    print(json.dumps(ausgabe, sort_keys=True, ensure_ascii=False))
    if not ausgabe["Tonmarken"]:
        print("Tondiagnose ohne verwendbare Marken.", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
