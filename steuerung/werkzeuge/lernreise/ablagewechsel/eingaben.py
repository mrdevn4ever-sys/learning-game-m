"""Dieselben Tastatureingaben an beide Pakete senden. Lösungen bleiben beim Leser."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path

from matrix import eindeutig, lesen, muss, zeile

ORT = Path(__file__).resolve().parent
URTEILE = {"passt", "weicht", "offen"}
UMFANG = {"mathe": (92, 17), "sprachen": (33, 8), "heft": (45, 9)}


def beispiele(quelle):
    for fach, (anzahl, aufgaben) in UMFANG.items():
        gesehen, codes = set(), {}
        pfad = ORT / f"{fach}.tsv"
        for n, zeilentext in enumerate(pfad.read_text(encoding="utf-8").splitlines(), 1):
            felder = zeilentext.split("\t")
            muss(len(felder) == (4 if fach == "heft" else 3), f"{fach} · {n}")
            code, eingabe, urteil = felder[:3]
            tipp = felder[3] if fach == "heft" else "nein"
            muss(code and eingabe.strip() == eingabe and eingabe and urteil in URTEILE
                 and tipp in {"ja", "nein"} and (tipp == "nein" or urteil == "passt")
                 and (code, eingabe) not in gesehen, f"{fach} · Zeile {n}")
            gesehen.add((code, eingabe))
            codes.setdefault(code, set()).add(urteil)
            yield fach, code, eingabe, urteil, tipp == "ja"
        muss(len(gesehen) == anzahl and len(codes) == aufgaben and
             all(werte == URTEILE for werte in codes.values()), f"Verteilung {fach}")
    # Gedruckte Lösung und Gegenantwort sowie widersprüchliche Eingabe.
    for q in lesen(quelle):
        links, rechts = q["antworten"]
        for i, antwort in enumerate([links, rechts]):
            yield "hefte", q["code"], antwort, ("passt" if i == q["richtig"] else "weicht"), False
        yield "hefte", q["code"], links + " oder " + rechts, "offen", False


def anfragen(liste):
    return "".join(zeile(dict(nr=n, quelle=fach, code=code, eingabe=eingabe)) + "\n"
                   for n, (fach, code, eingabe, _, _) in enumerate(liste, 1)).encode()


def kontrolle(quelle, messung, neu):
    zähler = Counter()
    namen = {}
    fehler = []
    for n, (fall, roh) in enumerate(zip(quelle, messung.splitlines(), strict=True), 1):
        fach, code, _, ziel, schreibvergleich = fall
        ist = json.loads(roh, object_pairs_hook=eindeutig)
        muss(type(ist) is dict and set(ist) == {"nr", "urteil", "schreibvergleich", "eingabehilfe"}
             and type(ist["nr"]) is int and ist["nr"] == n and ist["urteil"] in URTEILE
             and type(ist["schreibvergleich"]) is bool and type(ist["eingabehilfe"]) is bool,
             f"Ergebniszeile {n}")
        urteil = ist["urteil"]
        muss(ist["eingabehilfe"] is (neu and fach != "heft" and urteil == "offen"), f"Hilfe {n}")
        zähler["eingabehilfen"] += int(ist["eingabehilfe"])
        zähler["schreibvergleiche"] += int(ist["schreibvergleich"])
        zähler["andereSchreibmeldung"] += int(ist["schreibvergleich"] != schreibvergleich)
        zähler["anderesUrteil"] += int(urteil != ziel)
        namen.setdefault(fach, Counter())[ziel + "/" + urteil] += 1
        if urteil != ziel or ist["schreibvergleich"] != schreibvergleich:
            fehler.append((n, code, ziel, urteil))
    if neu:
        muss(not fehler, f"Abweichung bei Eingabe oder Schreibvergleich {fehler[:6]}")
    return dict(zähler=zähler, sollIst=namen, ausgabe=hashlib.sha256(messung).hexdigest())


def ausführen(aktion, quelle, ziel):
    liste = list(beispiele(quelle))
    muss(len(liste) == 7856, "Gesamtumfang")
    roh = anfragen(liste)
    plan = ziel / "eingaben.jsonl"
    if aktion == "plan":
        with plan.open("xb") as stream:
            stream.write(roh)
        return
    muss(plan.read_bytes() == roh, "Andere Eingaben")
    vorher, nachher = [kontrolle(liste, (ziel / f"eingaben-{name}.jsonl").read_bytes(), heute)
                       for name, heute in [("alt", False), ("neu", True)]]
    muss(vorher["sollIst"]["hefte"] == nachher["sollIst"]["hefte"], "Druckhefte")
    print("EINGABEN-V1", zeile(dict(fälle=len(liste), vorher=vorher, nachher=nachher,
                                    plan=hashlib.sha256(roh).hexdigest(),
                                    soll=hashlib.sha256(zeile(liste).encode()).hexdigest())))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("aktion", choices=("plan", "prüfen"))
    p.add_argument("quelle", type=Path)
    p.add_argument("ziel", type=Path)
    a = p.parse_args()
    ausführen(a.aktion, a.quelle, a.ziel)
