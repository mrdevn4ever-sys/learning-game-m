"""Lokale Lesezeichenmigration zwischen drei festen Chnobel-Ständen."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

HIER = Path(__file__).resolve().parent
SEITEN = "7fd31fc26270aac59a258328b7726286b1745cca"
WEGE = "4f8bc662dc79ff93f21bb9c3eac1fffd7599734c"
ZIEL = "452fbf011a1b796d87c475906e33c84801e27fc9"
ANSICHT = "produkt/App/Chnobel/Views/ReiseheftView.swift"
ZEIT = "produkt/Packages/Sources/TaskEngine/Reisezeit.swift"
PINS = {
    (SEITEN, ANSICHT): "a8d230a6e5fb7f73eb6f9046348816e09815d4458f0d452b355e2a545000f968",
    (WEGE, ANSICHT): "24812ef8cc1b8b44ab3ed5d938c463f84f434d75ab01cb86e4b36a2ecf6c82c7",
    (ZIEL, ANSICHT): "d32cc4dcd0700288899c5e1d6783c791db68f6ca5cf6966e1fcf270dcc285a0e",
    (ZIEL, ZEIT): "a263d78ded7295d1c6794fc52d3049c8bf3b66d434f43e1118d03a4ecf3add3f",
}
SOLLFÄLLE = {
    SEITEN: ["schreiben-ohne-wege"],
    WEGE: ["schreiben-mit-wegen"],
    ZIEL: ["fehlende-datei", "lesen-ohne-wege", "lesen-mit-wegen", "drei-profile",
           "neustart-und-pause", "limit-nach-neustart", "gueltiges-limit",
           "defekte-datei", "falsches-limit",
           "negativer-verbrauch", "fehlender-tag", "sommerzeit-23h", "winterzeit-25h"],
}


def sha256(roh):
    return hashlib.sha256(roh).hexdigest()


def git(*args):
    return subprocess.check_output(["git", "--no-replace-objects", "-c", "protocol.allow=never", *args])


def quellen():
    if git("rev-parse", "--show-prefix").strip():
        raise ValueError("Vom Stamm des Repositorys aus starten")
    git("merge-base", "--is-ancestor", SEITEN, WEGE)
    git("merge-base", "--is-ancestor", WEGE, ZIEL)
    ergebnis = {}
    for (stand, pfad), erwartet in PINS.items():
        eintrag = git("ls-tree", stand, "--", pfad).decode().rstrip("\n")
        meta, name = eintrag.split("\t")
        modus, typ, blob = meta.split()
        if (name, modus, typ) != (pfad, "100644", "blob"):
            raise ValueError("Quellpfad oder Modus abweichend")
        daten = git("cat-file", "blob", blob)
        if sha256(daten) != erwartet:
            raise ValueError("Abweichende Quellbytes " + stand + " " + pfad)
        ergebnis[stand, pfad] = daten
    return ergebnis


def modell(roh):
    # Unveränderter zusammenhängender Ausschnitt. Ein Platzhalter für die
    # Stationsfarbe erspart eine Abhängigkeit von SwiftUI auf Linux.
    anfang = b"enum Reiseprofil: String, CaseIterable, Codable {"
    ende = b"@MainActor\nstruct ReiseheftView: View {"
    if roh.count(anfang) != 1 or roh.count(ende) != 1:
        raise ValueError("Ausschnitt nicht eindeutig")
    teil = roh[roh.index(anfang):roh.index(ende)]
    if teil.count(b"private struct Lesezeichen: Codable {") != 1:
        raise ValueError("Lesezeichen fehlt")
    return teil


def testen(swiftc):
    daten = quellen()
    probe = (HIER / "Probe.swift").read_bytes()
    version = subprocess.check_output([swiftc, "--version"], text=True).splitlines()[0]
    fälle = []
    with tempfile.TemporaryDirectory(prefix="chnobel-lesezeichen-") as tmp:
        wurzel = Path(tmp).resolve()
        for stand, variante in ((SEITEN, "SEITEN"), (WEGE, "WEGE"), (ZIEL, "ZIEL")):
            ort = wurzel / variante
            ort.mkdir()
            quelle = ort / "Probe.swift"
            quelle.write_bytes(b"import Foundation\n" + modell(daten[stand, ANSICHT]) + probe)
            dateien = [quelle]
            if stand == ZIEL:
                reisezeit = ort / "Reisezeit.swift"
                reisezeit.write_bytes(daten[stand, ZEIT])
                dateien.append(reisezeit)
            programm = ort / "probe"
            subprocess.run([swiftc, "-swift-version", "6", "-parse-as-library", "-warnings-as-errors",
                            "-D", variante, *dateien, "-o", programm], check=True)
            ausgeführt = subprocess.check_output([programm], cwd=wurzel, text=True).splitlines()
            if ausgeführt != SOLLFÄLLE[stand]:
                raise ValueError("Fälle fehlen oder weichen ab " + stand)
            fälle.extend(ausgeführt)
    return dict(gegenstand="Synthetische lokale Lesezeichenmigration", ziel=ZIEL, compiler=version,
                quellen=[dict(commit=k[0], pfad=k[1], sha256=v) for k, v in PINS.items()],
                probeSha256=sha256(probe), werkzeugSha256=sha256(Path(__file__).read_bytes()),
                anzahl=len(fälle), fälle=fälle, native="NOT_RUN", releaseAuthorized=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--swiftc", default="swiftc")
    print(json.dumps(testen(parser.parse_args().swiftc), ensure_ascii=False, indent=2))
