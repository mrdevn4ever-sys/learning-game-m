"""Ausführung auf wegwerfbaren Runnern mit frisch gebautem Projekt."""
import argparse
import json
import os
import re
from pathlib import Path
import selectors
import signal
import subprocess
import time

from produkt.werkzeuge.ci.phase0_evidence import normalise, resolve_identity
from ablauf import Beobachtung
from startspur import Startspur, fehlerbaum
from beleg import UUID, UT, ergebnis, lesen, sammeln
from plan import FOLGEN, STAND, filterliste, inventory, verlange, verteilen

STILLE = 30 * 60


TESTDATEIEN = frozenset((
    "NotebookStoreTests.swift", "Phase0StoreTests.swift", "ProfilfreigabeTests.swift",
    "RepairSessionTests.swift", "TonpfadTests.swift", "KorrekturUITests.swift",
    "LernmaterialUITests.swift", "LernreiseUITests.swift", "NotebookUITests.swift",
    "Phase0UITests.swift", "ReiseheftUITests.swift", "RepairNotebookUITests.swift",
))


def beobachten(befehl, stille=STILLE, *, gruppe=None):
    # Xcode hat beim App-Start mehr als zwei Stunden ohne Ausgabe blockiert.
    # Auf neue Bytes warten, auch wenn noch kein Zeilenumbruch angekommen ist.
    with selectors.DefaultSelector() as ereignisse, subprocess.Popen(
        befehl, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True,
    ) as lauf:
        ausgabe = bytearray()
        letzte = Beobachtung()
        spur = Startspur(befehl, gruppe)

        def hinweis(daten):
            if daten:
                print("HEFTSTART-V1", json.dumps(daten, sort_keys=True), flush=True)

        def auswerten(zeile):
            text = zeile.decode(errors="replace")
            hinweis(spur.lesen(text))
            if datenstand := letzte.lesen(text):
                print("BEDIENUNG-V1 Fehler", json.dumps(datenstand, sort_keys=True), flush=True)
            fall = UT.search(text)
            if fall and spur.fälle.get((fall[1], fall[2])):
                print(fall[1], fall[2], fall[3], flush=True)
            elif b"error:" in zeile:
                # Veröffentliche nur Quellort und keine unkontrollierten Meldungen.
                ort = re.search(rb"/([A-Za-z0-9_]+\.swift):(\d+)(?::\d+)?: error:", zeile)
                if ort and ort[1].decode() in TESTDATEIEN and 1 <= len(ort[2]) <= 5:
                    print("Xcode-Fehler", ort[1].decode(), int(ort[2]), flush=True)
            elif b"unexpected termination of ch.chnobel.app" in zeile:
                print("Xcode meldet unerwartetes Ende der App", flush=True)

        ereignisse.register(lauf.stdout, selectors.EVENT_READ)
        try:
            frist = time.monotonic() + stille
            rest = b""
            while True:
                if not ereignisse.select(max(0, frist - time.monotonic())):
                    hinweis(spur.bericht("still"))
                    if datenstand := letzte.bericht():
                        print("BEDIENUNG-V1 Abbruch", json.dumps(datenstand, sort_keys=True), flush=True)
                    raise TimeoutError("Xcode ohne weitere Ausgabe")
                daten = os.read(lauf.stdout.fileno(), 65536)
                if not daten:
                    break
                frist = time.monotonic() + stille
                ausgabe.extend(daten)
                *zeilen, rest = (rest + daten).split(b"\n")
                for zeile in zeilen:
                    auswerten(zeile)
            if rest:
                auswerten(rest)
            hinweis(spur.bericht("abbruch"))
            return lauf.wait(timeout=stille), ausgabe.decode(errors="replace")
        except BaseException:
            try:
                os.killpg(lauf.pid, signal.SIGTERM)
                lauf.wait(timeout=5)
            except subprocess.TimeoutExpired:
                os.killpg(lauf.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            raise


def befehl(folge, ziel, temp):
    verlange(UUID.fullmatch(ziel), "Ungültiges iPad")
    verlange((temp / "DerivedData").is_dir() and not (temp / "gruppe.xcresult").exists(),
             "Fehlender Build oder vorhandenes Ergebnis")
    return ["xcodebuild", "-project", "produkt/App/Chnobel.xcodeproj", "-scheme", "Chnobel",
            "-destination", "platform=iOS Simulator,id=" + ziel, "-derivedDataPath", str(temp / "DerivedData"),
            "-resultBundlePath", str(temp / "gruppe.xcresult"), "CODE_SIGNING_ALLOWED=YES",
            "CODE_SIGN_IDENTITY=-", "-parallel-testing-enabled", "NO", *filterliste(folge),
            "test-without-building"]


def stand(pfad, sha):
    def git(*args):
        return subprocess.check_output(["git", "-C", str(pfad), *args]).decode().strip()
    verlange(git("rev-parse", "HEAD") == sha and not git("status", "--porcelain"), "Quelle geändert")


# Nur feste Kategorien für die direkten Kinder des ersten beanstandeten
# Testfalls. Weder Namen noch frei formulierte Knotentypen ausgeben.
KNOTEN = {
    "Runtime Warning": "Laufzeitwarnung",
    "Warning": "Warnung",
    "Failure Message": "Fehlermeldung",
    "Test Case": "Testfall",
    "Test Case Run": "Durchlauf",
    "Test Suite": "Testsammlung",
    "Attachment": "Anhang",
}


def sollposition(knoten, eltern, gruppe):
    # Einsbasiert, in der Sollreihenfolge des Prüfers. Ein einzelner
    # Methodenname ohne passenden Rahmen reicht auch für den Hinweis nicht.
    reihen = [z for art in ("swiftdata", "ui") for z in gruppe[art]["definitions"]]
    kontext = []
    try:
        for elternteil in eltern:
            if elternteil.get("nodeType") == "Test Plan":
                continue
            name = normalise(elternteil["name"].removesuffix(".xctest"))
            if kontext and not name.startswith(kontext[-1] + "."):
                name = kontext[-1] + "." + name
            if "nodeIdentifier" in elternteil:
                explizit = normalise(elternteil["nodeIdentifier"])
                if explizit not in {name, name.split(".", 1)[-1]}:
                    return None
            kontext.append(name)
        wert = resolve_identity(knoten.get("name"), kontext, reihen)
        if "nodeIdentifier" in knoten and resolve_identity(knoten["nodeIdentifier"], kontext, reihen) != wert:
            return None
    except ValueError:
        return None
    return next(i for i, z in enumerate(reihen, 1) if z["id"] == wert)


def baumhinweis(baum, gruppe):
    # Die Reihenfolge entspricht dem Tiefendurchlauf des unveränderten
    # Prüfers. Hinter dem ersten Abbruch ist der Baum noch ungeprüft.
    offen = [(wurzel, ()) for wurzel in reversed(baum["testNodes"])]
    nummer = 0
    while offen:
        knoten, eltern = offen.pop()
        kinder = knoten.get("children", [])
        if knoten.get("nodeType") != "Test Case":
            offen.extend((kind, eltern + (knoten,)) for kind in reversed(kinder))
            continue
        nummer += 1
        if kinder:
            arten = {}
            for kind in kinder:
                typ = kind.get("nodeType") if isinstance(kind, dict) else None
                art = KNOTEN.get(typ, "Sonstiges") if isinstance(typ, str) else "Sonstiges"
                arten[art] = arten.get(art, 0) + 1
            return {"fall": nummer, "soll": sollposition(knoten, eltern, gruppe),
                    "kinder": len(kinder), "arten": arten}


def auswertung(nr, gruppe, kontext, ziel, status, summary, baum, protokoll):
    try:
        return ergebnis(nr, gruppe, kontext, ziel, status, summary, baum, protokoll)
    except ValueError as fehler:
        if fehler.args == ("Verschachtelte iPad-Testfaelle",):
            try:
                if hinweis := baumhinweis(baum, gruppe):
                    print("BAUMHINWEIS-V1", json.dumps(hinweis, sort_keys=True), flush=True)
            except Exception:
                # Unlesbare Angaben oder ein defekter Ausgabekanal betreffen
                # nur den optionalen Hinweis. Die Ablehnung bleibt unverändert.
                pass
        raise


def ausfuehren(nr):
    kontext = tuple(os.environ[k] for k in ("WERKZEUG", "GITHUB_RUN_ID", "GITHUB_RUN_ATTEMPT"))
    def kontrollieren():
        stand(Path.cwd(), STAND)
        stand(Path(__file__).resolve().parents[4], kontext[0])
    kontrollieren()
    daten = inventory()
    if nr == 0:
        geprueft = sammeln(daten, kontext, lesen(os.environ["FOLGENBELEGE"]))
        kontrollieren()
        print("Getrennte Diagnose ohne Freigabe", STAND, geprueft)
        return
    gruppe = verteilen(daten)[nr - 1]
    temp = Path(os.environ["RUNNER_TEMP"])
    ziel = os.environ["IPAD_ID"]
    status, protokoll = beobachten(befehl(gruppe, ziel, temp), gruppe=gruppe)
    def abrufen(teil):
        return lesen(subprocess.check_output(["xcrun", "xcresulttool", "get", "test-results",
                     teil, "--path", str(temp / "gruppe.xcresult")], timeout=120 if status == 0 else 30,
                     stderr=subprocess.DEVNULL if status != 0 else None))
    if status != 0:
        # Auch ein fehlendes oder beschädigtes Bündel darf den ursprünglichen
        # Prozessfehler weder überdecken noch als gültiges Ergebnis zählen.
        try:
            try:
                diagnose = fehlerbaum(gruppe, ziel, abrufen("summary"), abrufen("tests"), sollposition)
            except Exception:
                diagnose = {"diagnose": "Ergebnis nicht lesbar"}
            diagnose["folge"] = nr
            print("FEHLERBAUM-V1", json.dumps(diagnose, sort_keys=True), flush=True)
        finally:
            verlange(status == 0, f"Xcode mit Status {status} beendet")
    resultat = auswertung(nr, gruppe, kontext, ziel, status, abrufen("summary"), abrufen("tests"), protokoll)
    kontrollieren()
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as ausgabe:
        print("beleg=" + json.dumps(resultat, separators=(",", ":")), file=ausgabe)
    print("Geprüfte Teilmenge", nr, {k: len(v) for k, v in resultat["ids"].items()})


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("folge", type=int, choices=range(FOLGEN + 1), help="0 für Gesamtabgleich")
    ausfuehren(parser.parse_args().folge)
