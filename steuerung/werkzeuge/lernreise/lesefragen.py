"""Prüft den Wortlaut des Lesebuchs. Keine App-Eingaben und kein Swift-Test."""

from collections import defaultdict
from hashlib import sha256
from pathlib import Path
import json


def untersuchen(text):
    # Leeres Feld an der Stelle des gesuchten Wortes. Alle anderen Wörter
    # einschliesslich Zahlen und Satzzeichen bleiben Teil der Frage.
    index = defaultdict(list)
    fragen = set()
    karten = set()
    zeilen = text.split('static let fragentext = #"""', 1)[1].split('"""#', 1)[0]
    for zeile in zeilen.strip().splitlines():
        karte, ja, nein, offen, _ = zeile.split("|")
        if not karte or karte in karten:
            raise ValueError("Kartenkennung fehlt oder mehrfach vergeben")
        karten.add(karte)
        for frage in (ja, nein, offen):
            if not frage.endswith("?") or frage.lower() in fragen:
                raise ValueError("Frage ohne Schlusszeichen oder mehrfach vergeben")
            fragen.add(frage.lower())
            wörter = frage[:-1].split()
            gefunden = False
            for i, wort in enumerate(wörter):
                if i and wort.isalpha() and wort[0].isupper() and len(wort) >= 4:
                    muster = wörter[:i] + [""] + wörter[i + 1:]
                    index[tuple(w.lower() for w in muster)].append(karte)
                    gefunden = True
            if not gefunden:
                raise ValueError("Keine Wortposition in " + karte)
    if len(karten) != 120 or len(fragen) != 360:
        raise ValueError("Unerwartete Anzahl Karten oder Fragen")
    return {
        "karten": len(karten),
        "fragen": len(fragen),
        "positionen": sum(map(len, index.values())),
        "muster": len(index),
        "mehrfach": sum(len(v) > 1 for v in index.values()),
        "textSha256": sha256(text.encode()).hexdigest(),
    }


if __name__ == "__main__":
    quelle = Path("produkt/Packages/Sources/TaskEngine/Quellenfragen.swift")
    print(json.dumps(untersuchen(quelle.read_bytes().decode()), sort_keys=True))
