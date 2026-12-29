"""Prüft Altverhalten, Abweisung ohne Fachbericht und den gesamten v1-Katalog."""
from copy import deepcopy
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from produkt.werkzeuge.referenz import ContractError, evaluate_trace, load_json
from produkt.werkzeuge.referenz.contracts import CONTRACTS
from rt16_faelle import abschliessen, zugpaar
from ruecknahme import auswerten


def muss(ok, ziel):
    if not ok:
        raise ValueError(ziel)


def fehler(events, erwartet):
    try:
        auswerten(events)
    except ContractError as exc:
        muss(exc.code == erwartet, (exc.code, erwartet))
        return
    raise ValueError("Ungültige Spur mit Bericht")


def kommando(events, pfad, neu):
    pfad.write_text(json.dumps({"events": events}), encoding="utf-8")
    aufruf = [str(Path(__file__).with_name("ruecknahme.py"))] if neu else ["-m", "produkt.werkzeuge.referenz"]
    return subprocess.run([sys.executable, "-B", *aufruf, "--trace", str(pfad)],
                          capture_output=True, text=True, timeout=30, check=False)


def pruefen():
    gueltig = ungueltig = frueher = blockiert = umkehr = 0
    for datei in sorted((CONTRACTS / "spuren").glob("*.json")):
        zeile = load_json(datei)
        alt = evaluate_trace(zeile["events"])
        muss(alt["decisions"] == zeile["expected"], datei.name)
        muss(auswerten(zeile["events"]) == alt, datei.name)
        gueltig += 1
    for datei in sorted((CONTRACTS / "ungueltig").glob("*.json")):
        zeile = load_json(datei)
        fehler(zeile["events"], zeile["expectedError"])
        ungueltig += 1
    with TemporaryDirectory() as verzeichnis:
        datei = Path(verzeichnis) / "test.json"
        for wer in ("child", "app"):
            for marke in ("gap", "seq"):
                spur, a, b = zugpaar("cli-" + wer + "-" + marke, wer, wer)
                spur.undo(a, wer)
                spur.undo(b, wer)
                ereignisse = abschliessen(spur, marke, marke)
                alt = kommando(ereignisse, datei, False)
                muss(alt.returncode == 0 and not alt.stderr, "Altes Kommando")
                bericht = json.loads(alt.stdout)
                muss(bericht["facts"]["observation.valid"] == "wahr" and
                     bericht["decisions"]["attempt.result.correct"] == "must_claim", "Altbefund")
                frueher += 1
                neu = kommando(ereignisse, datei, True)
                muss(neu.returncode == 2 and not neu.stdout and json.loads(neu.stderr)
                     == {"error": "undo_dependency"}, "Bericht muss ganz fehlen")
                blockiert += 1
                korrekt = deepcopy(ereignisse)
                rueck = [e["payload"] for e in korrekt if e["type"] == "action.undone"]
                rueck[0]["moveId"], rueck[1]["moveId"] = b, a
                neu = kommando(korrekt, datei, True)
                muss(neu.returncode == 0 and not neu.stderr and
                     json.loads(neu.stdout) == evaluate_trace(korrekt), "Richtige Reihenfolge")
                umkehr += 1
    muss((gueltig, ungueltig, frueher, blockiert, umkehr) == (46, 12, 4, 4, 4), "Umfang")
    print("RUECKNAHME-V1", json.dumps(dict(bestand=gueltig, alteFehler=ungueltig, vorher=frueher,
          ohneBericht=blockiert, umgekehrt=umkehr), sort_keys=True))


if __name__ == "__main__":
    pruefen()
