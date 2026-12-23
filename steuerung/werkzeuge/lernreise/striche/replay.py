"""Offene Wiederholungsprobe für zwei Swift-Module an einem festen Git-Stand."""
import argparse
from collections import Counter, defaultdict
import hashlib
import itertools
import json
import os
import re
from pathlib import Path
import subprocess
import tempfile

STAND = "452fbf011a1b796d87c475906e33c84801e27fc9"
HIER = Path(__file__).resolve().parent
QUELLE = "produkt/Packages/Sources"
ZIFFERN = "0123456789"
ZEICHEN = "+−×=÷"
POSITIV = {
    "ziffer": list(ZIFFERN),
    "gemischt": list(ZIFFERN + ZEICHEN),
    "folge": ["15", "51", "01", "304", "8+7=15", "1+5=0"],
}
NEGATIV = {
    "gesperrt": list(ZEICHEN),
    "unklar": ["schraeg", "doppelstrich", "abgesetzt", "winkel", "abgebrochen"],
    "luecke": ["innen", "ende"],
}
EINMAL = {
    "defekt": ["zeit_rueckwaerts", "zeit_zu_lang", "zeit_fehlt", "zeit_negativ",
               "ort_ungueltig", "zu_viele_punkte", "zu_viele_striche"],
    "leer": ["keine_felder", "kein_strich", "kein_punkt"],
}


def sha(daten):
    return hashlib.sha256(daten).hexdigest()


def bauen(repo, ordner, stand):
    def git(*args):
        return subprocess.check_output(
            ["git", "--no-replace-objects", "-C", str(repo), *args],
            env={**os.environ, "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0"},
        )

    if not re.fullmatch("[0-9a-f]{40}", stand) or git("cat-file", "-t", stand) != b"commit\n":
        raise ValueError("Der Vergleich braucht eine vollständige lokale Commit-ID")
    ordner.mkdir()
    hashes = {}
    swift = ["swiftc", "-swift-version", "6", "-strict-concurrency=complete",
             "-warnings-as-errors", "-parse-as-library", "-I", str(ordner),
             "-module-cache-path", str(ordner / "cache")]
    objekte = []
    for modul in ("InputKit", "RecognitionKit"):
        dateien = []
        basis = f"{QUELLE}/{modul}"
        for pfad in git("ls-tree", "-r", "--name-only", stand, "--", basis).decode().splitlines():
            if not pfad.endswith(".swift"):
                continue
            if Path(pfad).parent != Path(basis):
                raise ValueError(f"Unerwarteter Quellpfad {pfad}")
            daten = git("cat-file", "blob", stand + ":" + pfad)
            hashes[pfad] = sha(daten)
            ziel = ordner / pfad
            ziel.parent.mkdir(parents=True, exist_ok=True)
            ziel.write_bytes(daten)
            dateien.append(str(ziel))
        if not dateien:
            raise RuntimeError(f"Keine Swift-Quellen für {modul} gefunden")
        objekt = str(ordner / (modul + ".o"))
        subprocess.run(swift + ["-module-name", modul, "-whole-module-optimization",
                                 "-emit-module", "-emit-module-path", str(ordner / (modul + ".swiftmodule")),
                                 "-emit-object", "-o", objekt, *dateien], check=True)
        objekte.append(objekt)

    quellen = []
    for name in ("Formen.swift", "Probe.swift", "Befund.swift"):
        daten = (HIER / name).read_bytes()
        hashes[name] = sha(daten)
        (ordner / name).write_bytes(daten)
        quellen.append(str(ordner / name))
    hashes["replay.py"] = sha(Path(__file__).read_bytes())
    exe = str(ordner / "Probe")
    subprocess.run(swift + ["-module-name", "Strichprobe", *quellen, *objekte, "-lm", "-o", exe], check=True)
    daten = subprocess.check_output([exe])
    if subprocess.check_output([exe]) != daten:
        raise RuntimeError("Zwei Läufe desselben Programms weichen voneinander ab")
    return hashes, daten


def matrix():
    soll = {}
    for art, faelle in EINMAL.items():
        for name in faelle:
            soll[art, "einmal", name] = "_"
    for kombination in itertools.product(("eckig", "rund"), ("stift", "finger"),
                                         ("36", "92", "165"), ("vor", "zurueck"),
                                         ("dicht", "aussetzer")):
        for art, faelle in {**POSITIV, **NEGATIV}.items():
            for name in faelle:
                soll[art, "/".join(kombination), name] = name if art in POSITIV else "_"
    return soll


def auswerten(daten, details):
    erwartet = matrix()
    summen = defaultdict(Counter)
    gruppen = defaultdict(lambda: defaultdict(Counter))
    fehler = Counter()
    zeilen = []
    offen = set()
    befunde = Counter()
    lesarten = []
    for satz in daten.decode("utf-8").splitlines():
        if satz.startswith("befund\t"):
            _, variante, name, befund = satz.split("\t")
            offen.remove((variante, name))
            befunde[befund] += 1
            continue
        lesarten.append(satz)
        art, variante, name, soll, ist = satz.split("\t")
        if art == "gemischt" and ist == "_":
            offen.add((variante, name))
        if erwartet.pop((art, variante, name), None) != soll:
            raise ValueError(f"Unbekannter, inkonsistenter oder doppelter Fall: {satz}")
        if soll == "_":
            status = "abgelehnt" if ist == "_" else "unerwuenscht"
        elif ist == "_":
            status = "offen"
        else:
            status = "richtig" if soll == ist else "falsch"
        summen[art]["n"] += 1
        summen[art][status] += 1
        for gruppe in ["fall/" + name, *variante.split("/")]:
            gruppen[art][gruppe]["n"] += 1
            gruppen[art][gruppe][status] += 1
        if status in {"falsch", "unerwuenscht"}:
            fehler[f"{art}/{name} -> {ist}"] += 1
        if details:
            zeilen.append([art, variante, name, soll, ist, status])
    if offen:
        raise ValueError("Diagnoseeinträge fehlen")
    if erwartet:
        raise ValueError(f"{len(erwartet)} Fälle fehlen")
    result = {"summen": summen, "aufteilung": gruppen, "fehlvorschlaege": fehler,
              "befund_offen_gemischt": befunde,
              "zeilen_sha256": sha(("\n".join(lesarten) + "\n").encode())}
    if details:
        result["faelle"] = zeilen
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repo", type=Path, default=Path.cwd(), help="Wurzel des lokalen Git-Repositorys")
    parser.add_argument("--details", action="store_true", help="Zusätzlich jede Prüfzeile ausgeben")
    parser.add_argument("--vergleich", help="Zusätzliche lokale Commit-ID mit 40 Hex-Zeichen")
    args = parser.parse_args()

    def pruefen(temp, stand):
        hashes, daten = bauen(args.repo.resolve(), temp / stand, stand)
        result = auswerten(daten, True)
        result.update(stand=stand, quellen_sha256=hashes,
                      swift=subprocess.check_output(["swiftc", "--version"], text=True).splitlines(),
                      art="Offene synthetische Adapterprobe ohne Abnahme", laufwiederholung="identisch",
                      korrektur="eingesetzte Vorschau 16 vor Bestätigung zu 15 geändert")
        return result

    with tempfile.TemporaryDirectory(prefix="strichprobe-") as temp:
        result = pruefen(Path(temp), STAND)
        laeufe = [result]
        if args.vergleich:
            if args.vergleich == STAND:
                raise ValueError("Vergleichsstand und Ausgangsstand sind gleich")
            neu = pruefen(Path(temp), args.vergleich)
            wechsel = Counter()
            for a, b in zip(result["faelle"], neu["faelle"], strict=True):
                if a[:4] != b[:4]:
                    raise ValueError("Fall oder Sollwert im Vergleich verschieden")
                if a[4] != b[4]:
                    wechsel[f"{a[0]}/{a[5]} -> {b[5]}"] += 1
            result["vergleich"] = neu
            result["wechsel"] = wechsel
            laeufe.append(neu)
    if not args.details:
        for lauf in laeufe:
            del lauf["faelle"]
    print(json.dumps(result, ensure_ascii=False, sort_keys=True, indent=2))
    for lauf in laeufe:
        if lauf["fehlvorschlaege"]:
            raise SystemExit("Falsche oder unerwünschte Vorschläge bei " + lauf["stand"])


if __name__ == "__main__":
    main()
