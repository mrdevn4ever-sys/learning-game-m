"""Offener Abgleich der drei Wahlen pro Forscherfall.

Die erste Lösung bezieht sich auf den ursprünglichen Text, die zweite
auf die redigierte Fassung. Danach wurden bei der Bildzeile der Dativ
und der Bezug der Vogelzählung korrigiert. Identische Lösungsindizes
allein bestätigen keine unveränderte Bedeutung oder fachliche Abnahme.
"""
from copy import deepcopy
from hashlib import sha256
import json
from pathlib import Path

ORT = Path(__file__).resolve().parent
PRODUKT = ORT.parents[2] / "produkt"
FRAGEN = ("id", "klasse", "einstieg", "frage", "vermutungen", "beobachtung",
          "gruende", "folgefrage", "folgeideen")


def eindeutig(paare):
    daten = dict(paare)
    if len(daten) != len(paare):
        raise ValueError("Doppelte Zuordnung")
    return daten


def hashwert(fall):
    text = json.dumps({k: fall[k] for k in FRAGEN}, ensure_ascii=False,
                      sort_keys=True, separators=(",", ":"))
    return sha256(text.encode()).hexdigest()


def prüfen(fälle, belege):
    if len(fälle) != 36 or len(belege) != 36 or {z["id"] for z in fälle} != set(belege):
        raise ValueError("Unvollständige oder doppelte Zuordnung")
    redigiert = 0
    for fall in fälle:
        key = fall["id"]
        beleg = belege[key]
        nachtrag = key == "informatik-2-bildzeile-forschen-v1"
        if nachtrag != ("korrektur" in beleg):
            raise ValueError("Fehlende oder unbekannte Korrektur " + key)
        if hashwert(fall) != beleg["korrektur" if nachtrag else "redaktion"]:
            raise ValueError("Geänderte Aufgabe oder Reihenfolge " + key)
        if nachtrag:
            vorher = dict(fall)
            vorher["einstieg"] = fall["einstieg"].replace("mit sechs Pfotenabdrücken", "mit sechs Pfotenabdrücke")
            vorher["folgefrage"] = fall["folgefrage"].replace(
                "die Vögel, die du auf dem Zaun und auf dem Weg siehst?", "die Vögel auf dem Foto?")
            if hashwert(vorher) != beleg["redaktion"]:
                raise ValueError("Ungeprüfte Änderung der Bildzeile")
        if beleg["eingabe"] != beleg["redaktion"]:
            redigiert += 1
        wahl = [fall[k] for k in ("passend", "grund", "folgeindex")]
        if any(type(x) is not int or x not in range(3) for x in wahl + beleg["wahl"] + beleg["neueWahl"]):
            raise ValueError("Ungültige Wahl " + key)
        if wahl != beleg["wahl"] or wahl != beleg["neueWahl"]:
            raise ValueError("Abweichende Zweitlösung " + key)
    if redigiert != 31:
        raise ValueError("Anderer Redaktionsstand")
    return redigiert


def gegenproben(fälle, belege):
    vertauscht = deepcopy(fälle)
    vertauscht[0]["vermutungen"][0:2] = vertauscht[0]["vermutungen"][1::-1]
    proben = [fälle[:-1], fälle[:-1] + fälle[:1], vertauscht,
              [dict(fälle[0], folgefrage="Welche Farbe?")] + fälle[1:]]
    for k in ("passend", "grund", "folgeindex"):
        proben.append([dict(fälle[0], **{k: (fälle[0][k] + 1) % 3})] + fälle[1:])
    for falsch in proben:
        try:
            prüfen(falsch, belege)
        except ValueError:
            continue
        raise ValueError("Verfälschung übersehen")
    return len(proben)


def main():
    quelle = PRODUKT / "inhalte/lernreise/forschen-v1.json"
    swift = PRODUKT / "Packages/Sources/TaskEngine/ForscherfallInhalt.swift"
    fälle = json.loads(quelle.read_bytes(), object_pairs_hook=eindeutig)["familien"]
    roh = swift.read_text(encoding="utf-8").split('"""')[1]
    if json.loads(roh, object_pairs_hook=eindeutig) != fälle:
        raise ValueError("Abweichende Daten im App-Paket")
    belege = json.loads((ORT / "forschen-zweitloesungen.json").read_bytes(), object_pairs_hook=eindeutig)
    redigiert = prüfen(fälle, belege)
    proben = gegenproben(fälle, belege)
    print(f"36 Fälle, zwei offene Vergleichsrunden mit je 108 übereinstimmenden Lösungsindizes. "
          f"{redigiert} Fälle nach der ersten und ein Fall nach der zweiten Runde redigiert. "
          f"{proben} Gegenproben erkannt.")


if __name__ == "__main__":
    main()
