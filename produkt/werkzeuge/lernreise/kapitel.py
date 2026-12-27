"""Quellen jeder offenen Fachaufgabe mit der ausgelieferten Kennung verbinden."""
import argparse
import hashlib
import json
import re
from functools import lru_cache

from lernziele import MATRIX, lesen, fordere
from primarstufen import ZIEL_SWIFT, PROFILE, laden, kontrolliere, sollwerte


ZIEL = ZIEL_SWIFT.with_name("Kapitelregister.swift")
AUFGABEN = ZIEL_SWIFT.with_name("Transferaufgabe.swift")
SEITE = MATRIX / "kapitel.md"
FÄCHER = dict(mathematik="MA", deutsch="D", nmg="NMG", informatik="MI",
              gestalten="BG", technik="TTG", musik="MU", sport="BS")


@lru_cache(maxsize=2)
def aufbauten(ort):
    zeilen = [z for name in ("MA", "D", "MI", "gestalten", "sport", "musik", "FS", "NMG")
              for z in laden(name) if z["kanton"] == ort]
    return kontrolliere(zeilen, ort, sollwerte(ort))[0]


def herstellen(d):
    fordere(d["stand"] == "2026-12-27" and d["fachlichFreigegeben"] is False, "Quellenstand")
    roh = AUFGABEN.read_bytes()
    fordere(hashlib.sha256(roh).hexdigest() == d["sha256"], "Aufgabentext erneut vergleichen")
    katalog = re.findall(r'Transferaufgabe\(id: "([^"]+)", fach: \.(\w+), stufe: (\d),\s+titel: "([^"]+)"',
                         roh.decode())
    fordere(len(katalog) == len(set(r[0] for r in katalog)) == 64, "Transferaufgaben")
    bne = {z["id"] for z in lesen("bne-zusatz-lernziele")["anwendungen"]}
    fordere(len(bne) == 6 and bne == {z[0] for z in katalog if z[1] == "bne"}, "BNE separat")
    daten = {z["id"]: z for z in d["aufgaben"]}
    fordere(len(daten) == len(d["aufgaben"]) == 58 and set(daten) == {z[0] for z in katalog} - bne,
            "Fehlende oder doppelte Anwendung")
    liste = ["# Quellen zu den offenen Kapitelaufgaben", "",
             "58 Fachaufgaben ergänzen die [sechs Aufgaben zu Zusammenleben und Umwelt](bne-zusatz-lernziele.json). "
             "Die Tabelle zählt je Kanton 56 Fachaufgaben und verweist auf die PDF-Blätter einschliesslich Deckblatt. "
             "Ein Strich markiert eine in diesem Profil noch nicht angebotene Fremdsprache.", "",
             "Die Zuordnungen beschreiben einen Teil der Tätigkeit. Aus einer Selbstauskunft lässt sich keine fachliche "
             "Beurteilung ableiten. Die Schuljahre sind redaktionelle Empfehlungen. Die unabhängige Fachfreigabe ist offen.", "",
             "## Fundstellen", "",
             "| Klasse | Aufgabe | Luzern | Deutschsprachiges Bern |", "|---|---|---|---|"]
    anzahl = dict.fromkeys(PROFILE, 0)
    for kennung, fach, klasse, titel in katalog:
        if fach == "bne":
            continue
        zeile = daten[kennung]
        fordere(set(zeile) == {"id", "ziel", "grenze", *PROFILE} and kennung.startswith(f"{fach}-{klasse}-"),
                "Kennung " + kennung)
        for feld in ("ziel", "grenze"):
            wert = zeile[feld]
            fordere(isinstance(wert, str) and wert == wert.strip() and len(wert) >= 16 and
                    not any(x in wert for x in ('"""', '\\#', '\n', 'ß')), "Aussage " + kennung)
        spalten = []
        for ort in PROFILE:
            sprachen = ("FS1E", "FS2F") if ort == "LU" else ("FS2E", "FS1F")
            präfix = {**FÄCHER, "englisch": sprachen[0], "franzoesisch": sprachen[1]}[fach]
            code = zeile[ort]
            if präfix.startswith("FS") and int(klasse) < (3 if präfix[2] == "1" else 5):
                fordere(code is None, "Sprachenfolge " + kennung)
                spalten.append("–")
                continue
            aufbau = aufbauten(ort).get(code)
            fordere(aufbau and code.startswith(präfix + "."), "Fremde Stufe " + kennung)
            blätter = ", ".join(map(str, aufbau["seiten"]))
            quer = ""
            if int(klasse) <= 2 and code[-1] not in aufbau["stufen1"]:
                quer = " · Vorgriff"
            elif int(klasse) >= 3 and code[-1] not in aufbau["stufen2"]:
                quer = " · Rückgriff"
            elif int(klasse) in (3, 4) and code.startswith("MI.2."):
                quer = " · Vorgriff"
            spalten.append(f'[{code} · {blätter}]({aufbau["url"]}){quer}')
            anzahl[ort] += 1
        liste.append(f"| {klasse} | {titel} | " + " | ".join(spalten) + " |")
    fordere(anzahl == {"LU": 56, "BE": 56}, "Angebote je Profil")
    liste.extend(["", "Der [Tätigkeitsvergleich](primarstufe/kapitel.json) nennt das Ziel und die Aussagegrenze je Aufgabe. "
                  "Die Fachquellen und Ausgaben stehen im [Stufenregister](primarstufe/README.md). Abruf 27. Dezember 2026.",
                  "", "Die Prüfung erfolgt im Projektverzeichnis mit " +
                  chr(96) + "python3 -B produkt/werkzeuge/lernreise/kapitel.py" + chr(96) + ".", ""])
    text = json.dumps(daten, sort_keys=True, ensure_ascii=False, indent=1)
    return ('// Erzeugt mit produkt/werkzeuge/lernreise/kapitel.py --schreiben\n'
            'extension Kapitelbezug {\n    static let register = #"""\n' + text + '\n"""#\n}\n',
            '\n'.join(liste))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--schreiben", action="store_true")
    args = p.parse_args()
    for pfad, text in zip((ZIEL, SEITE), herstellen(lesen("primarstufe/kapitel")), strict=True):
        if args.schreiben:
            pfad.write_bytes(text.encode())
        fordere(pfad.read_bytes() == text.encode(), "Abweichendes Kapitelregister " + pfad.name)
    print("58 Fachaufgaben, 112 kantonale Verweise, sechs BNE-Aufgaben im Grundregister.")
