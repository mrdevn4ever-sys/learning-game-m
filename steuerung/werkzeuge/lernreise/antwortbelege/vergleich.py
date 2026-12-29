"""Vergleich der tatsächlich erhaltenen Swift-Antworten mit den Druckheften."""
import json
import re
import sys
from itertools import zip_longest
from pathlib import Path

from heftdaten import lesen


def muss(ok, wo):
    if not ok:
        raise ValueError(wo)


def eindeutig(paare):
    d = {}
    for k, v in paare:
        muss(k not in d, f"Doppeltes Feld {k}")
        d[k] = v
    return d


def zeile(d):
    return json.dumps(d, ensure_ascii=False, sort_keys=True, separators=(",", ":"), allow_nan=False)


def anfrage(q):
    return {k: q[k] for k in ("kanton", "code", "klasse", "antworten")}


def folgen():
    # Profil, Versuchszähler, Index im Heft, sichtbar, vorher gesehen
    for i in (0, 1):
        yield f"wahl{i}", 1, i, True, False
        yield f"nochmals{i}", 2, i, True, False
        yield f"drittes{i}", 3, i, True, False
        yield f"anders{i}", 4, 1 - i, False, False
        yield f"vertauscht{i}", 1, 1 - i, True, False
        yield f"frei{i}", 1, i, False, False
        yield f"gesehen{i}", 1, i, False, True


TEXT = {
    "wahl": ("Vergleiche die beiden Antworten.", "Deine Wahl passt."),
    "wort": ("Schau dir den Unterschied an.", "Deine Eingabe passt."),
    "zahl": ("Deine Zahl hat einen anderen Wert.", "Deine Zahl passt."),
}
ART = {
    "wahl": {"Gewählte Antwort"},
    "wort": {"Eingegebener Bruchwert", "Eingegebene Antwort", "Eingegebener Wortlaut"},
    "zahl": {"Eingegebener Zahlenwert"},
}
GESEHEN = "Die Antwortmöglichkeiten waren schon sichtbar."
MARKER = "Eigene Eingabe nach geöffneter Auswahl."
TIPP = "Zeige in der Frage, woran du die passende Antwort erkennst."
ZWEI = "Du hast zweimal dieselbe Antwort gewählt. Probiere diesen Weg."
DREI = ("Du hast es mehrmals versucht. Erkläre die Lösung jemandem in deinen Worten. "
        "Was entscheidet zwischen den beiden Antworten?")


def gleich(ist, soll, ort):
    # Anders als ein nacktes == unterscheidet dies 1, true, 1.0 und fehlende Felder.
    muss(type(ist) is type(soll) and ist == soll, ort)


def auswerten(q, d):
    ort = f"{q['kanton']} {q['code']}"
    kopf = {k: q[k] for k in ("kanton", "klasse", "code", "frage")}
    kopf.update(leer=True, unbekannt=True, vorWahl=True)
    muss(type(d) is dict and d.keys() == set(kopf) | {"spuren"}, ort + " Kopf")
    for k, wert in kopf.items():
        gleich(d[k], wert, ort + " " + k)
    muss(type(d["spuren"]) is list and len(d["spuren"]) == 14, ort + " Anzahl")
    a, r = q["antworten"], q["richtig"]
    # Gedruckte Zahlen sind vorzeichenlos. U+2009 trennt vollständige Dreiergruppen.
    zahl = r"(?:[0-9]+|[0-9]{1,3}(?:\u2009[0-9]{3})+)(?:[.,][0-9]+)?"
    frei = "zahl" if all(re.fullmatch(zahl, x) for x in a) else "wort"
    varianten = set()
    for (fall, nr, i, wahl, gesehen), b in zip(folgen(), d["spuren"], strict=True):
        wo = f"{ort} {fall}"
        typ = "wahl" if wahl else frei
        passt = i == r
        soll = dict(fall=fall, nummer=nr, antwort=a[i], typ=typ, passt=passt,
                    ergebnis=TEXT[typ][passt], offen=wahl, nachAuswahl=gesehen)
        muss(type(b) is dict and type(b.get("bericht")) is str and
             type(b.get("erklärung")) is str, wo + " Texte")
        vor = (f"Gewählt wurde «{a[i]}». " if wahl else "") + f"Hier passt «{a[r]}». {q['grund']}"
        nach = (" " + GESEHEN if gesehen else "") + ("" if passt else " " + TIPP)
        e = b["erklärung"]
        muss(e.startswith(vor) and e.endswith(nach), wo + " Erklärung")
        mitte = e[len(vor):len(e) - len(nach)]
        # Nicht im Heft gedruckte weitere Schreibweisen nur auf Markierung und Konstanz prüfen.
        muss(mitte == "" or re.fullmatch(r" Auch möglich · \S[^\n]*", mitte), wo + " Zusatz")
        muss(e.count(GESEHEN) == int(gesehen) and e.count(TIPP) == int(not passt), wo + " Kennzeichnung")
        varianten.add(mitte)
        kopfzeile, _, rest = b["bericht"].partition("\n")
        frage = q["frage"] + "\n"
        muss(rest.startswith(frage), wo + " Frage mit Umbrüchen")
        urteil, _, rest = rest[len(frage):].partition("\n")
        muss(rest.startswith(e + "\n"), wo + " vollständige Erklärung")
        bericht = [kopfzeile, q["frage"], urteil, e] + rest[len(e)+1:].split("\n")
        land = {"LU": "Luzern", "BE": "Bern"}[q["kanton"]]
        prefix = f"{land} · {q['klasse']}. Klasse · {q['code']} · "
        muss(len(bericht) >= 7 and bericht[0].startswith(prefix)
             and bericht[0].endswith(f" · Versuch {nr}"), wo + " Kopfzeile")
        gleich(bericht[1], q["frage"], wo + " Frage")
        endung = " passt." if passt else " weicht ab."
        muss(bericht[2].endswith(endung) and bericht[2][:-len(endung)] in ART[typ], wo + " Urteil")
        gleich(bericht[3], e, wo + " Begründung im Bericht")
        muss(bericht[4].startswith("Geöffnete Hilfen zum Auftrag · 0 von 3." +
                                  (" " + MARKER if gesehen else "")) and
             b["bericht"].count(MARKER) == int(gesehen), wo + " Auswahl im Bericht")
        if not passt:
            t, s, g = q["impuls"], q["schritt"], q["grund"]
            bezug = {"wahl": "Vergleiche deine Wahl mit der Frage.",
                     "zahl": "Deine Zahl hat denselben Wert wie der andere Vorschlag.",
                     "wort": ("Dein Bruch hat den Wert des anderen Vorschlags."
                              if bericht[2].startswith("Eingegebener Bruchwert ")
                              else "Deine Eingabe passt zum anderen Vorschlag.")}[typ]
            soll.update(impuls=t, schritt=s, grund=g, rat={2: s, 3: g}.get(nr, t),
                        zusätzlich={2: t, 3: t + " " + s}.get(nr, s),
                        begründung={2: ZWEI, 3: DREI}.get(nr, bezug))
            if not wahl:
                soll["anderer"] = a[1-r]
        muss(set(b) == set(soll) | {"erklärung", "bericht"}, wo + " Felder")
        for k, wert in soll.items():
            gleich(b[k], wert, wo + " " + k)
    muss(len(varianten) == 1, ort + " Wechsel der Varianten")


def vergleichen(fragen, zeilen):
    for n, (q, zeilentext) in enumerate(zip_longest(fragen, zeilen), 1):
        muss(q is not None and zeilentext is not None, f"Ungleiche Länge ab Zeile {n}")
        d = json.loads(zeilentext, object_pairs_hook=eindeutig)
        auswerten(q, d)
        yield q, d


if __name__ == "__main__":
    if len(sys.argv) != 4 or sys.argv[1] != "vorbereiten":
        raise SystemExit("vergleich.py vorbereiten PROJEKT ANFRAGE")
    fragen = lesen(Path(sys.argv[2]))
    with Path(sys.argv[3]).open("x", encoding="utf-8") as f:
        for q in fragen:
            print(zeile(anfrage(q)), file=f)
