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

from ablauf import Beobachtung
from beleg import UUID, UT, ergebnis, lesen, sammeln
from plan import FOLGEN, STAND, filterliste, inventory, verlange, verteilen

STILLE = 30 * 60


def beobachten(befehl, stille=STILLE):
    # Xcode hat beim App-Start mehr als zwei Stunden ohne Ausgabe blockiert.
    # Auf neue Bytes warten, auch wenn noch kein Zeilenumbruch angekommen ist.
    with selectors.DefaultSelector() as ereignisse, subprocess.Popen(
        befehl, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, start_new_session=True,
    ) as lauf:
        ausgabe = bytearray()
        letzte = Beobachtung()
        ereignisse.register(lauf.stdout, selectors.EVENT_READ)
        try:
            frist = time.monotonic() + stille
            rest = b""
            while True:
                if not ereignisse.select(max(0, frist - time.monotonic())):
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
                    text = zeile.decode(errors="replace")
                    if datenstand := letzte.lesen(text):
                        print("BEDIENUNG-V1 Fehler", json.dumps(datenstand, sort_keys=True), flush=True)
                    fall = UT.search(text)
                    if fall:
                        print(fall[1], fall[2], fall[3], flush=True)
                    elif b"error:" in zeile:
                        # Veröffentliche nur Quellort und keine unkontrollierten Meldungen.
                        ort = re.search(rb"/([A-Za-z0-9_]+\.swift):(\d+)(?::\d+)?: error:", zeile)
                        if ort:
                            print("Xcode-Fehler", ort[1].decode(), ort[2].decode(), flush=True)
                    elif b"unexpected termination of ch.chnobel.app" in zeile:
                        print("Xcode meldet unerwartetes Ende der App", flush=True)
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
    status, protokoll = beobachten(befehl(gruppe, ziel, temp))
    verlange(status == 0, f"Xcode mit Status {status} beendet")
    def abrufen(teil):
        return lesen(subprocess.check_output(["xcrun", "xcresulttool", "get", "test-results",
                     teil, "--path", str(temp / "gruppe.xcresult")], timeout=120))
    resultat = ergebnis(nr, gruppe, kontext, ziel, status, abrufen("summary"), abrufen("tests"), protokoll)
    kontrollieren()
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as ausgabe:
        print("beleg=" + json.dumps(resultat, separators=(",", ":")), file=ausgabe)
    print("Geprüfte Teilmenge", nr, {k: len(v) for k, v in resultat["ids"].items()})


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("folge", type=int, choices=range(FOLGEN + 1), help="0 für Gesamtabgleich")
    ausfuehren(parser.parse_args().folge)
