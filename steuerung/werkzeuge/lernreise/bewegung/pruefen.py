"""Prüft die vollständige offene Bewegungsprobe für einen lokalen Git-Stand."""
from collections import Counter, defaultdict
from hashlib import sha256
from pathlib import Path
import json
import os
import re
import subprocess
import sys
import tempfile

from bewegung import HIER, PROFIL, kennung, kodieren, schreiben

BILD = "swift:6.2.1-noble@sha256:0e4716bd34384d22963a63afbdbc93be3129dfd0753185aa1ded27755abdcae8"
ORDNER = "steuerung/werkzeuge/lernreise/bewegung"
QUELLEN = ("produkt/Packages/Sources/InputKit", "produkt/Packages/Sources/RecognitionKit")
EINZELN = dict(ziffer="0123456789", gemischt="0123456789+−×=÷", gesperrt="+−×=÷",
               spiegel="25", luecke=("mitte", "ende"), leer=("feld",), kontext=("3x5", "3x17"),
               folge=("15", "51", "01", "304", "8+7=15", "1+5=0"),
               gegen=("gross_m", "gross_w", "gross_e", "doppelpfeil", "drei_senkrechte",
                      "drei_waagerechte", "rechteckwelle", "stern"))


def sollwerte():
    matrix = {}
    for p in PROFIL:
        for gruppe, namen in EINZELN.items():
            for n in namen:
                soll = n if gruppe in ("ziffer", "gemischt", "spiegel", "folge") else "_"
                matrix[kennung(p), gruppe, n] = "15" if gruppe == "kontext" else soll
    if len(matrix) != 2448 or len(PROFIL) != 48:
        raise ValueError("Prüfumfang")
    return matrix


def auswerten(auftraege, antworten):
    matrix = sollwerte()
    gruppen = defaultdict(Counter)
    details = defaultdict(Counter)
    kontexte = defaultdict(list)
    unfertig = Counter()
    fehler = []
    for (profil, gruppe, name, soll), ist in zip(auftraege, antworten, strict=True):
        if matrix.pop((profil, gruppe, name), None) != soll:
            raise ValueError("Fremde, doppelte oder geänderte Aufgabe")
        if gruppe == "kontext":
            kontexte[profil].append(ist)
        if not ist or any(c not in "0123456789+−×=÷_" for c in ist) or ("_" in ist and ist != "_"):
            raise ValueError("Beschädigte Lesart")
        if ist == soll:
            status = "zurückgewiesen" if soll == "_" else "richtig"
        elif ist == "_":
            status = "offen"
            unfertig[gruppe + "/" + name] += 1
        else:
            status = "unerwünscht" if soll == "_" else "verwechselt"
            fehler.append([profil, gruppe, name, soll, ist])
        gruppen[gruppe][status] += 1
        if gruppe in ("ziffer", "gemischt", "folge"):
            for faktor in profil.split("/"):
                details[gruppe + "/" + faktor][status] += 1
    if matrix or len(kontexte) != 48 or any(len(set(x)) != 1 for x in kontexte.values()):
        raise ValueError("Unvollständige Matrix oder kontextabhängige Lesart")
    return dict(gruppen=gruppen, faktoren=details, offeneFormen=unfertig,
                fehler=fehler, kontextPaare=len(kontexte), umfang=len(auftraege))


def quellstand(stand, ordner):
    if not re.fullmatch("[a-f0-9]{40}", stand):
        raise ValueError("Vollständige Commit-ID erforderlich")
    def git(*args):
        return subprocess.check_output(
            ["git", "--no-replace-objects", *args],
            env={**os.environ, "GIT_NO_LAZY_FETCH": "1", "GIT_TERMINAL_PROMPT": "0"})

    if git("cat-file", "-t", stand) != b"commit\n":
        raise ValueError("Kein Commit")
    daten = {}
    for modul in (*QUELLEN, ORDNER):
        namen = git("ls-tree", "-r", "--name-only", stand, "--", modul).decode().splitlines()
        if not namen:
            raise ValueError(modul)
        for name in namen:
            p = Path(name)
            if p.parent != Path(modul):
                raise ValueError(name)
            if p.suffix != ".swift" and modul != ORDNER:
                continue
            inhalt = git("cat-file", "blob", stand + ":" + name)
            if modul == ORDNER and p.suffix in {".py", ".json", ".swift"}:
                if (HIER / p.name).read_bytes() != inhalt:
                    raise ValueError("Abweichende Prüfquelle " + name)
            daten[name] = sha256(inhalt).hexdigest()
            ziel = ordner / p
            ziel.parent.mkdir(parents=True, exist_ok=True)
            ziel.write_bytes(inhalt)
    pflicht = ("bewegung.py", "pruefen.py", "Eingang.swift", "geneigt.json", "gerade.json", "gegen.json")
    if not all(ORDNER + "/" + name in daten for name in pflicht):
        raise ValueError("Fehlende Prüfquelle")
    return daten


def adapter(ordner):
    befehl = """
        flag=(-swift-version 6 -strict-concurrency=complete -warnings-as-errors -parse-as-library -I /tmp -module-cache-path /tmp/cache)
        for m in InputKit RecognitionKit; do
          swiftc "${flag[@]}" -module-name "$m" -whole-module-optimization -emit-module -emit-module-path "/tmp/$m.swiftmodule" -emit-object -o "/tmp/$m.o" /code/produkt/Packages/Sources/"$m"/*.swift
        done
        swiftc "${flag[@]}" -module-name Bewegungsprobe /code/steuerung/werkzeuge/lernreise/bewegung/Eingang.swift InputKit.o RecognitionKit.o -lm -o Eingang
        ./Eingang < /code/eingaben
        ./Eingang < /code/eingaben
    """
    return subprocess.check_output([
        "docker", "run", "--rm", "--network", "none", "--user", f"{os.getuid()}:{os.getgid()}",
        "-e", "HOME=/tmp", "-e", "XDG_CACHE_HOME=/tmp/cache", "-v", f"{ordner}:/code:ro",
        "--workdir", "/tmp", BILD, "bash", "-eu", "-c", befehl])


def pruefen(stand):
    with tempfile.TemporaryDirectory(prefix="chnobel-bewegung-") as name:
        ordner = Path(name)
        dateien = quellstand(stand, ordner)
        auftraege, eingabe = schreiben(ordner / "eingaben")
        if schreiben(ordner / "eingaben") != (auftraege, eingabe):
            raise ValueError("Abweichende Eingaben")
        roh = adapter(ordner)
        mitte = len(roh) // 2
        if not mitte or roh[:mitte] != roh[mitte:]:
            raise ValueError("Lesarten bei Wiederholung verschieden")
        ergebnis = auswerten(auftraege, roh[:mitte].decode().splitlines())
        ergebnis.update(stand=stand, eingabeSha256=eingabe, lesartenSha256=sha256(roh[:mitte]).hexdigest(),
                        dateienSha256=sha256(kodieren(dateien).encode()).hexdigest(),
                        identischeDurchlaeufe=2, verdeckt=False, automatischeBewertung=False)
        return ergebnis


if __name__ == "__main__":
    wert = pruefen(sys.argv[1])
    print("BEWEGUNG-V1", json.dumps(wert, ensure_ascii=False, sort_keys=True))
    if wert["fehler"]:
        raise SystemExit("Unerwünschte oder verwechselte Vorschläge")
