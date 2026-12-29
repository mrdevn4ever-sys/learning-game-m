"""Vergleich der Kurzfragen mit Formhilfe und Antwortspur, ohne App-Import."""
from copy import deepcopy
from pathlib import Path
import json
import re
import sys


EINZELN = frozenset("""
informatik-5-testfall-v1 musik-1-klang-v1 musik-2-tempo-v1 musik-2-saite-v1
gestalten-1-form-v1 gestalten-3-vertiefung-schablone-v2 gestalten-4-sicht-v1
technik-2-plan-v1 technik-3-weben-v1 technik-6-vertiefung-wechsel-v1
sport-1-punkte-v2 sport-2-muster-v1 sport-3-staffel-v2 sport-3-bogen-v2
sport-4-vertiefung-freilauf-v1 sport-4-choreo-v1 sport-6-teilung-v2 sport-6-vergleich-v1
""".split())
JAHR = "nmg-3-zeit-v1"
TAUSCH = "sport-6-vertiefung-folge-v1"


def fordere(ok, ort):
    if not ok:
        raise ValueError(ort)


def ordnen(liste):
    index = {eintrag["abschnitt"]: eintrag for eintrag in liste}
    fordere(len(index) == len(liste) == 147, "Kennungen")
    return index


def pruefen(daten):
    fragen, formen, spuren = map(ordnen, daten)
    fordere(fragen.keys() == formen.keys() == spuren.keys(), "Zuordnung")
    gesehen = set()
    werte = 0
    for name, frage in fragen.items():
        form, spur = formen[name], spuren[name]
        fordere(all(frage[k] == spur[k] for k in ("art", "frage", "format", "passend", "abweichend")), name)
        fordere(form["auftrag"] == frage["frage"] and form["format"] == frage["format"], name)
        if frage["art"] != "zahl":
            continue
        gesehen.add(name)
        fordere(bool(re.search(r"\bZiffer\b", frage["format"])) == (name in EINZELN), name)
        fordere(("Jahreszahl" in frage["format"]) == (name == JAHR), name)
        muster = r"[0-9]" if name in EINZELN else r"[0-9]{4}" if name == JAHR else r"[0-9]{1,4}"
        richtig, anders = frage["passend"], frage["abweichend"]
        alle = richtig + anders
        fordere(richtig and anders and all(re.fullmatch(muster, s) for s in alle), name)
        werte += len(alle)
        fordere(len(set(map(int, alle))) == len(alle), name)
        fordere(re.fullmatch(muster, form["passt"]), name)
        for angebot in (form["passt"], form["anders"]):
            if re.fullmatch(r"[0-9]+", angebot):
                fordere(int(angebot) not in set(map(int, alle)), name)
        if name == JAHR:
            fordere((form["passt"], form["anders"]) == ("2008", "08"), name)
        elif name == TAUSCH:
            fordere((form["passt"], form["anders"]) == ("18", "81"), name)
        else:
            fordere(not re.fullmatch(r"[0-9]+", form["anders"]), name)
    fordere(EINZELN.union({JAHR, TAUSCH}) <= gesehen, "Zahlfragen")
    fordere(len(gesehen) == 74 and werte == 149, "Umfang")
    return len(fragen), len(gesehen), len(EINZELN), len(gesehen - EINZELN - {JAHR}), werte


def gegenproben(daten):
    ziel = "musik-1-klang-v1"
    wert = ordnen(daten[0])[ziel]["passend"][0]
    def versuch(nr):
        kopie = deepcopy(daten)
        fragen, formen, spuren = map(ordnen, kopie)
        if nr == 0:
            kopie[1].append(kopie[1][0])
        elif nr == 1:
            spuren[ziel]["abschnitt"] = "ohne-zuordnung"
        elif nr == 2:
            formen[ziel]["auftrag"] = formen[JAHR]["auftrag"]
        elif nr == 3:
            formen[ziel]["passt"] = wert
        elif nr == 4:
            formen[JAHR]["passt"] = "208"
        elif nr == 5:
            formen[ziel]["passt"] = "09"
        elif nr == 6:
            for register in (fragen, spuren):
                register[JAHR]["passend"] = ["197"]
        elif nr == 7:
            for register in (fragen, spuren):
                register[ziel]["abweichend"] = [wert]
        elif nr == 8:
            for register in (fragen, spuren, formen):
                register[ziel]["format"] = "Eine ganze Zahl."
        elif nr == 9:
            spuren[ziel]["passend"] = ["0", "1"]
        return kopie

    for nr in range(10):
        kandidat = versuch(nr)
        try:
            pruefen(kandidat)
        except ValueError:
            continue
        raise RuntimeError(f"Veränderung {nr} übersehen")
    return 10


if __name__ == "__main__":
    ordner = Path(sys.argv[1]) / "produkt/inhalte/lernreise"
    daten = [json.loads((ordner / (name + "-v1.json")).read_text(encoding="utf-8"))
             for name in ("freifragen", "formuebung", "antwortspuren")]
    print("ANTWORTFORM-V1", *pruefen(daten), gegenproben(daten))
