"""Wortbestand und Zuordnung der indirekten Kartenfragen, ohne Swift-Suchindex."""

import json
from collections import Counter
from pathlib import Path
import re
import sys
import unicodedata


# Nur die tatsächlich zusammengezogenen Verben. Im Wortvergleich bleiben
# die Vorsilben erhalten, auch bei negierten Sätzen.
VERBEN = {
    "grossschreibe": "gross schreibe",
    "ausgeht": "aus geht", "aussieht": "aus sieht", "mitwächst": "mit wächst",
    "zurückläuft": "zurück läuft", "mitentscheiden": "mit entscheiden",
    "wegnimmt": "weg nimmt", "aussagt": "aus sagt", "zurückschiebt": "zurück schiebt",
}
FRAGEWORT = {"warum", "woraus", "wie", "was", "wozu", "wo", "wieso", "woran", "welche", "wohin"}
EINTRAG = re.compile(
    r'^        "([a-z0-9-]+)": \(\n'
    r'            "([^"\n]+)",\n'
    r'            "([^"\n]+)"\n'
    r'        \),$', re.MULTILINE,
)


def laden(root):
    karten = {}
    for band, soll in enumerate((24, 36, 60), 1):
        pfad = root / f"produkt/inhalte/lernreise/wissen-v{band}.json"
        daten = json.loads(pfad.read_text(encoding="utf-8"))
        if len(daten) != soll:
            raise ValueError(pfad)
        for datensatz in daten:
            k = datensatz["karte"] if band == 3 else datensatz
            if k["id"] in karten:
                raise ValueError(k["id"])
            karten[k["id"]] = (k["frage"], k["irrtum"])
    pfad = root / "produkt/Packages/Sources/TaskEngine/IndirekteFragen.swift"
    text = pfad.read_text(encoding="utf-8")
    text = text.split("static let indirekt:", 1)[1]
    gefunden = EINTRAG.findall(text)
    if len(gefunden) != len(karten) or len(re.findall(r'^        "', text, re.M)) != len(gefunden):
        raise ValueError("Anzahl oder Schreibweise der Einträge")
    return karten, {nr: (frage, irrtum) for nr, frage, irrtum in gefunden}


def wörter(text):
    return re.findall(r"[^\W_]+", unicodedata.normalize("NFC", text).lower())


def vergleichen(karten, formen):
    if formen.keys() != karten.keys():
        raise ValueError("Kartenkennungen")
    eindeutig = set()
    fragen_mit_ob = 0
    for nr, direkt in karten.items():
        for frage, satz in zip(direkt, formen[nr], strict=True):
            lang = "Kannst du mir bitte erklären, " + satz + "?"
            if len(lang) > 160 or len(lang.encode()) > 600:
                raise ValueError("Zu lang " + nr)
            a = wörter(frage)
            b = wörter(satz)
            if not b or tuple(b) in eindeutig:
                raise ValueError("Doppelte oder fehlende Form " + nr)
            eindeutig.add(tuple(b))
            anfang = a[0] if a[0] in FRAGEWORT else "ob"
            if b[0] != anfang:
                raise ValueError("Frageart " + nr)
            if anfang == "ob":
                fragen_mit_ob += 1
                b = b[1:]
            gebunden = [teil for w in b for teil in VERBEN.get(w, w).split()]
            if Counter(a) != Counter(gebunden):
                raise ValueError("Wörter, Einschränkungen oder Zahlen " + nr)
    return len(eindeutig), fragen_mit_ob


def gegenproben(karten, formen):
    nr = "natur-tag"
    a, b = formen[nr]
    falsch = [
        {nr: (b, a)},
        {nr: (a + " nicht", b)},
        {nr: ("ob " + a, b)},
        {nr: (a, b.replace("ausgeht", "geht"))},
        {nr: formen["natur-mond"]},
    ]
    for name, wort, neu in (("geschichte-verfassung", "1848", "1849"),
                             ("zahlreihe-primzahl", "keine", "eine")):
        x, y = formen[name]
        falsch.append({name: (x.replace(wort, neu), y)})
    for fall in falsch:
        try:
            vergleichen(karten, formen | fall)
        except ValueError:
            continue
        raise ValueError("Veränderte Testkopie durchgelassen")
    return len(falsch)


if __name__ == "__main__":
    original, indirekt = laden(Path(sys.argv[1]))
    print("NEBENSAETZE-V1", len(original), *vergleichen(original, indirekt),
          gegenproben(original, indirekt))
