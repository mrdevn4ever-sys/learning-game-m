"""Getrennte Swift-Prozesse für bisherige, fortgesetzte und erneut geladene Hefte."""
import argparse
import base64
import hashlib
import json
from collections import Counter
from pathlib import Path
import sys

from journal import fassungen, prüfen

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "antwortbelege"))
from heftdaten import lesen
from vergleich import eindeutig, muss, zeile

PROFILE = ("original", "hase", "vogel")
NUMMERN = {1: "zurFrage", 2: "zurFrageV2", 3: "zurFrageV3"}


def daten(quelle, vorher):
    n = 0
    for neu, alt in zip(lesen(quelle), lesen(vorher), strict=True):
        for name in ("kanton", "klasse", "code", "antworten", "richtig"):
            muss(neu[name] == alt[name], f"Zuordnung {name}")
        for fassung in (1, 2):
            for pause in (False, True):
                n += 1
                fall = dict(nr=n, klasse=neu["klasse"], fassung=fassung, kanton=neu["kanton"],
                            profil=PROFILE[(n-1) % 3], code=neu["code"], pause=pause)
                yield fall, alt, neu
    muss(n == 10248, "Gesamtzahl")


def prüfen_schritte(fall, schritte, fertig):
    nr = fall["nr"]
    namen = [NUMMERN[fall["fassung"]]]
    if fertig:
        if fall["pause"]:
            namen.append("zurFrageV3")
        namen.append("zurFrageV3")
    muss(fassungen(schritte) == namen, f"Fragefassungen {nr}")
    ort = {"BE": "Bern", "LU": "Luzern"}[fall["kanton"]]
    wechsel = fall["kanton"] != "LU" or fall["klasse"] != 1
    züge = {1: [], 2: []}
    for i, eintrag in enumerate(schritte):
        a = eintrag["aktion"]
        muss("karte" not in eintrag, f"Fremde Karte {nr}")
        if i == 0 and wechsel:
            muss(a == {"profil": {"_0": ort, "_1": fall["klasse"]}}, f"Klassenwahl {nr}")
            muss(eintrag["zeit"] == 1000 + nr, f"Profilzeit {nr}")
            continue
        muss(set(a) == {"stationV1"}, f"Aktion {nr}")
        id_ = a["stationV1"]["_0"]
        versuch = id_["nummer"]
        muss(versuch in (1, 2) and id_["code"] == fall["code"] and id_["kanton"] == ort,
             f"Kennung {nr}")
        muss(eintrag["zeit"] == versuch * 1000 + nr, f"Zeit {nr}")
        muss(versuch == 2 or not züge[2], f"Versuchsfolge {nr}")
        züge[versuch].append(next(iter(a["stationV1"]["_1"])))
    wahl = "auswahl" if fall["fassung"] == 1 else "auswahlV2"
    ende = [namen[0]]
    if fall["pause"]:
        ende.append("zurück")
        if fertig:
            ende.append("zurFrageV3")
    if not fall["pause"] or fertig:
        ende.extend((wahl, "abgeben"))
    muss(züge[1][-len(ende):] == ende, f"Erster Versuch {nr}")
    if fertig:
        muss(züge[2][-2:] == ["zurFrageV3", "abgeben"], f"Eigener Versuch {nr}")
    else:
        muss(not züge[2], f"Zusätzlicher Versuch {nr}")


def hashwert(d):
    return base64.b64encode(hashlib.sha256(d).digest()).decode("ascii")


def datei(ordner, fall):
    return ordner / str(fall["nr"]) / "Lernreise" / (fall["profil"] + ".json")


def protokolle(ziel, name):
    with (ziel / name).open(encoding="utf-8") as f:
        for x in f:
            yield json.loads(x, object_pairs_hook=eindeutig)


def abgleich(ziel, liste):
    statistik = Counter()
    ort = Counter()
    profile = Counter()
    hash_alt, hash_neu = hashlib.sha256(), hashlib.sha256()
    geändert = set()
    for fall_daten, alt, neu in zip(liste, protokolle(ziel, "alt.jsonl"),
                                      protokolle(ziel, "neu.jsonl"), strict=True):
        fall, früher, heute = fall_daten
        n = fall["nr"]
        muss(set(alt) == {"nr", "eingang", "ausgang", "vorher"} and
             set(neu) == set(alt) | {"zusätzlich"} and
             type(alt["nr"]) is int and type(neu["nr"]) is int and alt["nr"] == neu["nr"] == n,
             f"Protokoll {n}")
        a = datei(ziel / "original", fall).read_bytes()
        b = datei(ziel / "weiter", fall).read_bytes()
        muss(hashwert(a) == alt["eingang"] == alt["ausgang"] == neu["eingang"] and
             hashwert(b) == neu["ausgang"] and a != b, f"Dateivergleich {n}")
        zuvor, danach = [prüfen(x, fall["profil"]) for x in (a, b)]
        prüfen_schritte(fall, zuvor, False)
        prüfen_schritte(fall, danach, True)
        muss(zeile(danach[:len(zuvor)]) == zeile(zuvor), f"Vorige Schritte {n}")
        x, y = alt["vorher"], neu["zusätzlich"]
        muss(zeile(x) == zeile(neu["vorher"]), f"Alte Rückmeldung {n}")
        muss(x["passt"] is False and y["passt"] is True and x["impuls"] and x["schritt"]
             and x["grund"] and not (y["impuls"] or y["schritt"] or y["grund"]), f"Hilfen {n}")
        antwort = heute["antworten"][heute["richtig"]]
        falsch = heute["antworten"][1-heute["richtig"]]
        muss(x["erklärung"].startswith(f"Gewählt wurde «{falsch}». Hier passt «{antwort}». ")
             and x["grund"] in x["erklärung"], f"Früherer Vergleich {n}")
        if fall["fassung"] == 2:
            for k in ("frage", "impuls", "schritt", "grund"):
                muss(x[k] == früher[k], f"Früheres Heft {k} {n}")
        muss(y["frage"] == heute["frage"] and
             y["erklärung"].startswith(f"Hier passt «{antwort}». " + heute["grund"]), f"Heutiges Heft {n}")
        for bericht, versuch in [(x, 1), (y, 2)]:
            muss(f" · Versuch {versuch}\n" + bericht["frage"] + "\n" in bericht["bericht"] and
                 "\n" + bericht["erklärung"] + "\n" in bericht["bericht"], f"Bericht {n}")
        if früher != heute:
            geändert.add((fall["kanton"], fall["code"]))
        statistik[namen(fall)] += 1
        ort[fall["kanton"] + "/" + str(fall["klasse"])] += 1
        profile[fall["profil"]] += 1
        for hash_, roh in [(hash_alt, a), (hash_neu, b)]:
            hash_.update(hashlib.sha256(roh).digest())
    muss(len(geändert) == 14 and len({k[1] for k in geändert}) == 8, "Änderungen")
    muss(len(statistik) == 4 and set(statistik.values()) == {2562} and
         profile == {p: 3416 for p in PROFILE} and len(ort) == 12, "Verteilung")
    return dict(fälle=sum(statistik.values()), kombinationen=statistik, profile=profile,
                klassen=ort, geänderteZuordnungen=len(geändert), vorher=hash_alt.hexdigest(),
                fortgesetzt=hash_neu.hexdigest())


def namen(fall):
    return NUMMERN[fall["fassung"]] + ("-offen" if fall["pause"] else "-abgegeben")


def ausführen(args):
    ziel = args.ziel
    liste = list(daten(args.quelle, args.vorher))
    pfad = ziel / "plan.jsonl"
    plan = "".join(zeile(x) + "\n" for x, _, _ in liste).encode()
    if args.aktion == "plan":
        with pfad.open("xb") as f:
            f.write(plan)
        return
    muss(pfad.read_bytes() == plan, "Veränderter Prüfplan")
    ergebnis = abgleich(ziel, liste)
    status = json.loads((ziel / "profile.json").read_bytes(), object_pairs_hook=eindeutig)
    muss(status == {"Fenster": 9, "Rücksetzen": 10, "Geschwister": 7, "Veraltet": 7,
                    "Wiederöffnen": 5, "Beschädigung": 10}, "Profilprüfungen")
    ergebnis.update(profilprüfungen=status, plan=hashlib.sha256(plan).hexdigest())
    print("ABLAGEWECHSEL-V1", zeile(ergebnis))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("aktion", choices=("plan", "prüfen"))
    for k in ("quelle", "vorher", "ziel"):
        p.add_argument(k, type=Path)
    ausführen(p.parse_args())
