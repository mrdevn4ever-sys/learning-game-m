"""Offene Gegenprobe. Fragevarianten und zwei abweichende Entscheidungen bleiben sichtbar."""
from pathlib import Path
import hashlib
import json
import re
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[2] / "produkt/werkzeuge/lernreise"))
import zielwege as z

PRÜFUNG = "a7ab3e06cf26d6cd46384595dc4beba3b1ea6211ef837ecd5bdf4cf43bb162f6"
INHALT = "340a62f1766623c4811a087ab0d4e190894d2b11a883cc2f0ef39e98ecf60877"


def ordnung(s):
    return hashlib.sha256(s.encode()).hexdigest()


def abgleich(inhalt, daten):
    ids = {weg["id"] for weg in inhalt}
    z.fordere(set(daten) == {"version", "eins", "zwei", "drei", "vier", "korrekturen"} and daten["version"] == 1,
              "Vergleichsversion")
    for runde in ("eins", "zwei"):
        z.fordere(ids == set(daten[runde]) and all(re.fullmatch("[01]{4}", f) for f in daten[runde].values()),
                  "Unvollständige Runde " + runde)
    alt = daten["korrekturen"]
    z.fordere(len(alt) == 38 and all(set(w) <= {"eins", "zwei", "drei"} for w in alt.values()), "Textgeschichte")
    fehler = {"eins": set(), "zwei": set()}
    änderung = {"eins": set(), "zwei": set(), "drei": set()}
    for weg in inhalt:
        nr = weg["id"]
        for i, f in enumerate(weg["fragen"]):
            key = f"{nr}:{i+1}"
            vorher = alt.get(key, {})
            vier = f[:3]
            drei = vorher.get("drei", vier)
            zwei = vorher.get("zwei", drei)
            eins = vorher.get("eins", zwei)
            for name, damals, danach in [("eins", eins, zwei), ("zwei", zwei, drei), ("drei", drei, vier)]:
                if name in vorher:
                    z.fordere(len(damals) == 3 and damals[1] != damals[2] and damals != danach, "Redaktion " + key)
                    änderung[name].add(key)
            for name, feld in [("eins", eins), ("zwei", zwei)]:
                index = int(daten[name][nr][i])
                if sorted(feld[1:], reverse=name == "zwei")[index] != feld[1]:
                    fehler[name].add(key)
            if key in daten["drei"]:
                wahl, grund = daten["drei"][key]
                z.fordere(wahl in ("0", "1") and grund.strip() and
                          sorted(drei[1:], key=ordnung)[int(wahl)] == drei[1], "Dritter Vergleich " + key)
            if key in daten["vier"]:
                wort, grund = daten["vier"][key]
                z.fordere(wort == vier[1] and grund.strip(), "Schlussprüfung " + key)
            # Mindestens eine zur tatsächlich ausgelieferten Lesart passende
            # Entscheidung, auch wenn der erste und zweite Durchgang abweichen.
            if vier == zwei and key not in fehler["zwei"]:
                continue
            z.fordere((vier == drei and key in daten["drei"]) or key in daten["vier"], "Ungeprüft " + key)
    z.fordere(fehler == {"eins": {"sport-2-signal-v1:2"}, "zwei": {"informatik-3-schleife-v1:4"}}, "Abweichungen")
    z.fordere([len(änderung[n]) for n in ("eins", "zwei", "drei")] == [34, 4, 3], "Anzahl Änderungen")
    z.fordere(set(daten["drei"]) == set(alt) | fehler["eins"] | fehler["zwei"] and
              set(daten["vier"]) == änderung["drei"], "Fehlende Nachprüfung")
    return fehler


def main():
    daten = (HERE / "zielwege-vergleich.json").read_bytes()
    z.fordere(hashlib.sha256(daten).hexdigest() == PRÜFUNG, "Prüfwerte")
    inhalt = z.prüfen(z.laden())
    z.fordere(z.quelle(inhalt) == z.DATEI.read_text() and hashlib.sha256(z.DATEI.read_bytes()).hexdigest() == INHALT,
              "Abweichender App-Inhalt")
    ergebnis = abgleich(inhalt, json.loads(daten, object_pairs_hook=z.eindeutig))
    print("Je 587/588 Entscheidungen stimmten in den zwei vollständigen Durchgängen überein.")
    for nr, kritik in ergebnis.items():
        print(nr, "·", *sorted(kritik))
    print("38 Aufgaben überarbeitet, 39 Begründungen und 3 abschliessende Formulierungsprüfungen abgeglichen.")


if __name__ == "__main__":
    main()
