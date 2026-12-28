"""Prüft die sichtbaren Verweise aus den 22 Stationen gegen beide Register."""
import re
import sys
from pathlib import Path

from stationen import fordere, register


def zieltexte(quelle):
    namen = dict(re.findall(r'case \.(\w+): "([^"]+)"', (quelle / "Denkaufgaben.swift").read_text(encoding="utf-8")))
    inhalt = (quelle / "Denkangebot.swift").read_text(encoding="utf-8")
    ziele = {}
    for codes, name in re.findall(r'case ("[^"\n]+"(?:, "[^"\n]+")*):\s*\(\.(\w+), "', inhalt):
        for code in re.findall(r'"([^"]+)"', codes):
            fordere(name in namen and code not in ziele, code)
            ziele[code] = namen[name]
    fordere(len(ziele) == 22 and len(set(ziele.values())) == 7, "Themen und Stationen")
    return ziele


def vergleichen(ziele, zeilen, listen):
    offen = set(ziele)
    links = 0
    for zeile in zeilen:
        spalten = [t.strip() for t in zeile.strip().strip("|").split("|")]
        fordere(len(spalten) == 6, "Sechs Spalten")
        code, klasse, titel, thema, lu, be = spalten
        fordere(code in offen and ziele[code] == thema, f"{code} Thema")
        offen.remove(code)
        for ort, zelle in [("LU", lu), ("BE", be)]:
            treffer = [r for r in listen[ort] if r["Stufencode"] == code]
            fordere(len(treffer) == 1, f"{ort} {code} Register")
            s = treffer[0]
            fordere(s["Stationsklasse"] == klasse and s["Stationstitel"] == titel, f"{ort} {code} Blatt")
            soll = [f'[{ort} {n}]({s["Quelle"]}#page={n})' for n in s["PDF-Blatt"].split()]
            fordere(", ".join(soll) == zelle, f"{ort} {code} Quelle")
            links += len(soll)
    fordere(not offen, "Fehlende Station")
    return links


def prüfung(app, dokument):
    ziele = zieltexte(app / "produkt/Packages/Sources/TaskEngine")
    listen = {k: register(app, k) for k in ("LU", "BE")}
    zeilen = [z for z in dokument.read_text(encoding="utf-8").splitlines()
              if re.match(r"^\| (MA|D|NMG|MI)\.", z)]
    links = vergleichen(ziele, zeilen, listen)
    fehler = [zeilen[:1] + zeilen, zeilen[1:], [zeilen[0].replace("#page=", "#page=0")] + zeilen[1:],
              [zeilen[0].replace("Plättchen zählen", "Laute entdecken")] + zeilen[1:]]
    for probe, grund in zip(fehler, ["Thema", "Fehlende Station", "Quelle", "Thema"], strict=True):
        try:
            vergleichen(ziele, probe, listen)
        except ValueError as ex:
            if grund not in str(ex):
                raise
        else:
            raise ValueError(f"Fehler nicht erkannt {grund}")
    print("ANSCHLUSS-V1", len(ziele), len(listen) * len(ziele), links, len(fehler))


if __name__ == "__main__":
    prüfung(Path(sys.argv[1]), Path(sys.argv[2]))
