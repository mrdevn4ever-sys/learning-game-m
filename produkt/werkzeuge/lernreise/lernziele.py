"""Aktive Kataloge und Lernzielverweise vergleichen. Keine pädagogische Freigabe."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[3]
MATRIX = ROOT / "docs/lehrplan"


def fordere(bedingung, text):
    if not bedingung:
        raise ValueError(text)


def eindeutig(paarliste):
    daten = dict(paarliste)
    fordere(len(daten) == len(paarliste), "Doppelter JSON-Schlüssel")
    return daten


def lesen(name):
    return json.loads((MATRIX / (name + ".json")).read_bytes(), object_pairs_hook=eindeutig)


def index(daten, feld, anzahl):
    zeilen = daten[feld]
    ids = [z["id"] for z in zeilen]
    fordere(len(ids) == len(set(ids)) == anzahl and all(ids), f"Bestand {feld} inkonsistent")
    return {z["id"]: z for z in zeilen}


def nachweise(mathe, sprache, bne, ersatz):
    ordner = ROOT / "produkt/Packages/Sources/TaskEngine"
    hashes = dict(ersatz["quellstand"])
    hashes[sprache["quellstand"]["datei"]] = sprache["quellstand"]["sha256"]
    for datei, wert in mathe["quellstand"]["sha256"].items():
        hashes[mathe["quellstand"]["verzeichnis"] + "/" + datei] = wert
    for eintrag in bne["material"].values():
        hashes[eintrag["pfad"]] = eintrag["sha256"]
    fordere(len(hashes) == 9, "Quellstand unvollständig")
    for pfad, soll in hashes.items():
        datei = (ROOT / pfad).resolve()
        fordere(datei.parent == ordner and datei.suffix == ".swift"
                and hashlib.sha256(datei.read_bytes()).hexdigest() == soll, "Quellstand " + pfad)
    sprachen = index(sprache, "quellen", 6)
    bne_quellen = index(bne, "quellen", 18)
    for kanton in ("LU", "BE"):
        for z in sprache["lektionen"]:
            bezug = z[kanton]
            if bezug is not None:
                fordere(bezug["quelle"] in sprachen and bezug["quelle"] == kanton + "-" + z["fach"]
                        and bezug["codes"] and all(bezug["codes"]), "Sprachquelle " + z["id"])
        for z in bne["lektionen"] + bne["anwendungen"]:
            ids = z["quellen"][kanton]
            fordere(ids and all(q in bne_quellen and bne_quellen[q]["kanton"] == kanton for q in ids)
                    and bool(z[kanton]) == (z["art"] == "Teilbezug"), "BNE-Quelle " + z["id"])
        for z in mathe["lektionen"] + mathe["reihen"]:
            fordere(z[kanton] in mathe["stufen"] and mathe["stufen"][z[kanton]]["pdfBlatt"][kanton]
                    and z["grenze"], "Mathematikquelle " + z["id"])


def katalog():
    # Erst das echte Modul samt Abhängigkeiten bauen. Keine Kopie von
    # Unterrichtstexten oder von Sprach- und Klassenregeln in diesem Prüfer.
    with tempfile.TemporaryDirectory(prefix="chnobel-ziele-") as ordner:
        temp = Path(ordner)
        bauen = ["swift", "build", "--package-path", str(ROOT / "produkt/Packages"),
                 "--scratch-path", str(temp / "build"), "--jobs", "4"]
        subprocess.run(bauen + ["--target", "TaskEngine"], check=True, stdout=subprocess.DEVNULL)
        ausgabe = Path(subprocess.check_output(bauen + ["--show-bin-path"], text=True).strip())
        objekte = []
        for modul in ("CoreDomain", "ObservationLog", "TaskEngine"):
            teile = sorted((ausgabe / (modul + ".build")).glob("*.swift.o"))
            fordere(teile, "Kein Objekt für " + modul)
            objekte.extend(teile)
        ziel = temp / "aktive-wege"
        subprocess.run(["swiftc", "-swift-version", "6", "-I", ausgabe / "Modules",
                        Path(__file__).with_suffix(".swift"), *objekte, "-o", ziel], check=True)
        return json.loads(subprocess.check_output([ziel]), object_pairs_hook=eindeutig)


def prüfen(daten):
    basis = index(lesen("lernreise-v1"), "karten", 168)
    ersatz = lesen("ersatz-v2")
    neue = index(ersatz, "karten", 25)
    alt = index(lesen("vertiefung-v1"), "karten", 108)
    quer = lesen("vertiefung-v2")["ersatz"]
    fordere(len(quer) == 13 and set(quer) <= alt.keys(), "Vertiefungswechsel fehlt")
    fordere(set(ersatz["ersatz"]) <= basis.keys() and set(ersatz["ersatz"].values()) == neue.keys(),
            "Unvollständiger Grundkartenwechsel")
    for vorher, nachher in ersatz["ersatz"].items():
        del basis[vorher]
        basis[nachher] = neue[nachher]
    karten = {**basis, **{quer.get(k, k): v for k, v in alt.items()}}
    fordere(len(karten) == len(daten["karten"]) == 276 and karten.keys() == set(daten["karten"]),
            "Karte fehlt, doppelt oder archiviert")
    mathe = lesen("mathematik-lernziele")
    sprache = lesen("sprachzusatz-lernziele")
    bne = lesen("bne-zusatz-lernziele")
    nachweise(mathe, sprache, bne, ersatz)
    m = index(mathe, "lektionen", 54)
    s = index(sprache, "lektionen", 42)
    b = index(bne, "lektionen", 18)
    transfer = index(bne, "anwendungen", 6)
    reihen = index(mathe, "reihen", 18)
    atelier = [v for r in reihen.values() for v in r["varianten"]]
    fordere(len(set(atelier)) == 108 and Counter(atelier) == Counter(daten["atelier"]),
            "Mathevarianten weichen ab")
    refs = {**karten, **m, **s, **b}
    fordere(len(refs) == 390, "Überschneidung zwischen Registern")
    alle_seiten, alle_anwendungen, alle_ziele = set(), set(), set()
    gruppen = {}
    wege = daten["wege"]
    fordere(len(wege) == 120, "Unerwartete Anzahl Lernwege")
    for kanton in ("LU", "BE"):
        teil = [w for w in wege if w["kanton"] == kanton]
        fordere(len(teil) == len({(w["klasse"], w["fach"]) for w in teil}) == 60,
                "Doppelter oder fehlender Jahresweg")
        seiten = [k for w in teil for k in w["lektionen"]]
        anwendungen = [k for w in teil for k in w["anwendungen"]]
        ziele = [k for w in teil for k in w["abschnitte"]]
        fordere(len(set(seiten)) == len(seiten) == 378 and set(seiten) <= refs.keys(),
                "Seitenabgleich " + kanton)
        fordere(len(set(anwendungen)) == len(anwendungen) == 62 and transfer.keys() <= set(anwendungen),
                "Anwendungsabgleich " + kanton)
        fordere(len(set(seiten) & karten.keys()) == 270, "Karten pro Kanton")
        fordere(len(ziele) == len(set(ziele)) and set(ziele) <= set(seiten), "Teilziel ohne Seite")
        for w in teil:
            start = [f"{w['fach']}-{w['klasse']}-"]
            if w["fach"] == "mathematik":
                start.append(f"ma-{w['klasse']}-")
            fordere(w["anwendungen"] and w["abschnitte"] and set(w["abschnitte"]) <= set(w["lektionen"])
                    and all(k.startswith(tuple(start)) for k in w["lektionen"] + w["anwendungen"]),
                    "Falsches Fach, falsche Klasse oder Ziel ausserhalb des Wegs")
            for k in w["lektionen"]:
                if w["fach"] != "bne":
                    fordere(refs[k].get(kanton), "Fehlender Bezug " + kanton + " " + k)
                fordere(refs[k].get("grenze"), "Grenze fehlt " + k)
        for k in s:
            fordere(bool(s[k][kanton]) == (k in seiten), "Sprachfolge stimmt nicht " + k)
        alle_seiten.update(seiten)
        alle_ziele.update(ziele)
        alle_anwendungen.update(anwendungen)
        fordere((len(ziele), sum(w["wortpaare"] for w in teil)) ==
                {"LU": (142, 166), "BE": (143, 162)}[kanton], "Teilziele oder Wortpaare " + kanton)
        gruppen[kanton] = {"wege": len(teil), "teilziele": len(ziele), "lektionen": len(seiten),
                           "anwendungen": len(anwendungen), "wortpaare": sum(w["wortpaare"] for w in teil)}
    fordere(alle_seiten == refs.keys() and len(alle_ziele) == 147 and len(alle_anwendungen) == 64,
            "Lücke im Gesamtbestand")
    return {"profile": gruppen, "lektionen": len(alle_seiten), "teilziele": len(alle_ziele),
            "anwendungen": len(alle_anwendungen), "atelier": len(atelier),
            "fachlicheFreigabe": False, "vollständigerLehrplan": False}


def gegenproben(daten):
    import copy
    for test in ("archiv", "lücke", "doppelt", "fremd", "atelier", "verwaist", "vertauscht", "wörter"):
        fall = copy.deepcopy(daten)
        if test == "archiv":
            fall["karten"][0] = "musik-1-paar-v1"
        elif test == "lücke":
            fall["wege"][0]["lektionen"].pop()
        elif test == "doppelt":
            fall["wege"][-1] = fall["wege"][0]
        elif test == "fremd":
            fall["wege"][0]["lektionen"][0] = "fremde-kennung"
        elif test == "atelier":
            fall["atelier"][1] = fall["atelier"][0]
        elif test == "vertauscht":
            a, b = fall["wege"][:2]
            a["anwendungen"], b["anwendungen"] = b["anwendungen"], a["anwendungen"]
        elif test == "wörter":
            fall["wege"][0]["wortpaare"] += 1
        else:
            fall["wege"][0]["abschnitte"][0] = "unbekannt"
        try:
            prüfen(fall)
        except ValueError:
            continue
        raise RuntimeError("Fehler nicht erkannt " + test)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--gegenproben", action="store_true")
    optionen = parser.parse_args()
    bestand = katalog()
    ergebnis = prüfen(bestand)
    if optionen.gegenproben:
        gegenproben(bestand)
        ergebnis["erkannteGegenproben"] = 8
    print(json.dumps(ergebnis, ensure_ascii=False, indent=2))
