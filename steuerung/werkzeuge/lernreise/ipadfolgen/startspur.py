"""Nur feste Hinweise zum iPad-Start. Kein Ersatz für die Ergebnisprüfung."""
import re

from ablauf import FALL


MARKEN = frozenset(("start", "vordergrund", "profil", "station", "treffer",
                    "bereit", "tap", "klasse", "offen"))
FILTER = re.compile(r"-only-testing:ChnobelUITests/([A-Za-z0-9_]+)/([A-Za-z0-9_]+)")


class Startspur:
    """Ein Start gehört nur zu einem ausdrücklich angeforderten UI-Test.

    Die Position folgt wie im Testbaum dem Sollinventar mit Speicherfällen zuerst.
    In isolierten Prozessproben ohne Inventar zählt die Filterreihenfolge.
    Die Anwendungsmarke nennt den Beginn einer Prüfung. Erst «offen» wird
    nach der erfolgreichen Prüfung der Klassenauswahl ausgegeben.
    """
    def __init__(self, befehl, gruppe=None):
        self.fälle = {}
        for arg in befehl:
            m = FILTER.fullmatch(str(arg))
            if m:
                name = ("ChnobelUITests." + m[1], m[2])
                self.fälle[name] = None if name in self.fälle else len(self.fälle) + 1
        if gruppe is not None:
            basis = len(gruppe["swiftdata"]["definitions"])
            self.fälle = {(r["module"] + "." + r["suite"], r["name"]): basis + i
                          for i, r in enumerate(gruppe["ui"]["definitions"], 1)}
        self.aktiv = None
        self.marken = []
        self.weitere = False

    def bericht(self, anlass):
        if self.aktiv is None or anlass not in ("failed", "skipped", "still", "abbruch"):
            return None
        return {"position": self.fälle[self.aktiv], "anlass": anlass,
                "marken": list(self.marken), "weitere": self.weitere}

    def lesen(self, zeile):
        m = FALL.match(zeile)
        if m:
            name = (m[1], m[2])
            stand = self.bericht(m[3]) if name == self.aktiv else None
            self.aktiv = name if m[3] == "started" and self.fälle.get(name) else None
            self.marken = []
            self.weitere = False
            return stand
        if zeile.lstrip().startswith("Test Case "):
            # Bei unklarer Grenze keine Folgezeile einem alten Fall zuschreiben.
            self.aktiv = None
        if self.aktiv is not None:
            kopf, _, marke = zeile.strip().partition("|")
            if kopf == "ChnobelEinstieg1" and marke in MARKEN:
                if len(self.marken) == 36:
                    self.weitere = True
                    self.marken.pop(0)
                self.marken.append(marke)
        return None


def fehlerbaum(gruppe, ziel, summary, baum, zuordnen):
    """Ordnet nur eindeutige Einträge zu. Keine Texte aus dem Ergebnisbaum."""
    geräte = summary.get("devicesAndConfigurations")
    if (not isinstance(geräte, list) or len(geräte) != 1
            or geräte[0]["device"]["deviceId"].lower() != ziel.lower()):
        return {"diagnose": "Simulator unklar"}
    zahlen = {}
    for feld in ("totalTestCount", "passedTests", "failedTests", "skippedTests", "expectedFailures"):
        zahl = summary.get(feld)
        if type(zahl) is int and 0 <= zahl <= 10000:
            zahlen[feld] = zahl
    nativ, ui = (len(gruppe[g]["definitions"]) for g in ("swiftdata", "ui"))
    status = {i: [] for i in range(1, nativ + ui + 1)}
    fremd = 0
    stapel = [(k, ()) for k in baum["testNodes"]]
    while stapel:
        k, eltern = stapel.pop()
        kinder = k.get("children", [])
        if not isinstance(kinder, list):
            raise ValueError("Kinderliste")
        if k.get("nodeType") == "Test Case":
            nr = zuordnen(k, eltern, gruppe)
            if nr not in status:
                fremd += 1
            else:
                wert = k.get("result")
                if wert == "Passed" and (kinder or k.get("testFailures", []) != [] or any(
                        type(k.get(f, 0)) is not int or k.get(f, 0) != 0 for f in
                        ("errors", "failures", "failedTests", "skippedTests", "expectedFailures"))):
                    wert = None
                status[nr].append(wert)
        elif k.get("nodeType") in ("Test Plan", "Test Bundle", "Unit test bundle", "UI test bundle", "Test Suite"):
            stapel.extend((kind, eltern + (k,)) for kind in kinder)
        else:
            fremd += 1

    def teile(bereich):
        fächer = {art: [] for art in ("Passed", "Failed", "Skipped", "fehlt", "mehrfach", "unklar")}
        for i in bereich:
            werte = status[i]
            if not werte:
                art = "fehlt"
            elif len(werte) > 1:
                art = "mehrfach"
            elif werte[0] in ("Passed", "Failed", "Skipped"):
                art = werte[0]
            else:
                art = "unklar"
            fächer[art].append(i)
        return fächer

    return {"diagnose": "Fehlerlauf", "zusammenfassung": zahlen, "nichtZugeordnet": fremd,
            "swiftdata": teile(range(1, nativ + 1)), "ui": teile(range(nativ + 1, nativ + ui + 1))}
