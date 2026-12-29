"""Getrennte Swift-Prozesse für bisherige, fortgesetzte und erneut geladene Hefte."""
import argparse
import base64
import hashlib
import json
import re
from collections import Counter
from pathlib import Path
import sys

from journal import prüfen

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "antwortbelege"))
from heftdaten import lesen
from vergleich import ART, GESEHEN, MARKER, TIPP, eindeutig, muss, zeile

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


def erwartete_schritte(fall, heft, fertig):
    """Vollständiger Ablauf aus Druckheft und Prüfplan, ohne Swift-Protokolle."""
    nr, code, klasse = fall["nr"], fall["code"], fall["klasse"]
    ort = {"BE": "Bern", "LU": "Luzern"}[fall["kanton"]]
    fach = code.partition(".")[0]
    if ort != "Luzern" or klasse != 1:
        yield {"zeit": 1000 + nr, "aktion": {"profil": {"_0": ort, "_1": klasse}}}

    for versuch in range(1, 3 if fertig else 2):
        schritte = []
        if fach in ("NMG", "MI"):
            token = f"5954BA63-E751-4D41-8188-{2*nr + versuch:012d}"
            schritte.extend([{"forschen": {"_0": token}}, {"aufdecken": {"_0": "ohneText"}},
                             {"einschätzen": {"_0": "ändern"}}])
        else:
            schritte.append({"öffnen": {}})
        praxis = {"BS": "planen", "BG": "werk", "TTG": "werk", "MU": "musik"}.get(fach)
        if praxis:
            schritte.append({praxis: {"_0": {"auslassen": {}}}})
        richtig = heft["richtig"]
        if versuch == 1:
            schritte.append({NUMMERN[fall["fassung"]]: {}})
            if fall["pause"]:
                schritte.append({"zurück": {}})
                if fertig:
                    schritte.append({"zurFrageV3": {}})
            if fertig or not fall["pause"]:
                gedreht = fall["fassung"] == 2
                schritte.append({"auswahlV2": {"vertauscht": True}} if gedreht else {"auswahl": {}})
                index = richtig if gedreht else 1 - richtig
                schritte.append({"abgeben": {"_0": {"wahl": {"_0": index}}}})
        else:
            zahlen = eingabeart(heft) == "zahl"
            eingabe = {"zahl": {"_0": "passend"}} if zahlen else {"wort": {"_0": richtig}}
            schritte.extend([{"zurFrageV3": {}}, {"abgeben": {"_0": eingabe}}])
        for schritt in schritte:
            kennung = {"kanton": ort, "code": code, "nummer": versuch}
            aktion = {"stationV1": {"_0": kennung, "_1": schritt}}
            yield {"zeit": 1000 * versuch + nr, "aktion": aktion}


def prüfen_schritte(fall, heft, schritte, fertig):
    soll = list(erwartete_schritte(fall, heft, fertig))
    # Auch zusätzliche Ereignisse, nicht ausgefüllte Felder und true statt 1 zurückweisen.
    muss(zeile(schritte) == zeile(soll), f"Ereignisfolge {fall['nr']} · fertig={fertig}")


def eingabeart(heft):
    zahl = r"(?:[0-9]+|[0-9]{1,3}(?:\u2009[0-9]{3})+)(?:[.,][0-9]+)?"
    return "zahl" if all(re.fullmatch(zahl, x) for x in heft["antworten"]) else "wort"


def prüfe_beleg(fall, beleg, versuch, typ, passt, vor, tipp, heft):
    ort = f"Beleg {fall['nr']} · {versuch} · {passt}"
    texte = {"frage", "bericht", "erklärung", "impuls", "schritt", "grund"}
    muss(type(beleg) is dict and set(beleg) == texte | {"passt"} and beleg["passt"] is passt
         and all(type(beleg[k]) is str for k in texte) and beleg["frage"].strip(), ort)
    if heft:
        muss(heft["frage"] == beleg["frage"], ort + " Frage")
    for k in ("impuls", "schritt", "grund"):
        if passt:
            muss(beleg[k] == "", ort + " unerwartete Hilfe")
        else:
            muss(beleg[k].strip() and (not heft or beleg[k] == heft[k]), ort + " " + k)
    grund = heft["grund"] if heft else beleg["grund"]
    anfang = vor + grund
    e = beleg["erklärung"]
    muss(e.startswith(anfang) and e.endswith(tipp), ort + " Erklärung")
    zusatz = e[len(anfang):len(e)-len(tipp)]
    muss(e == anfang + zusatz + tipp and (not zusatz or re.fullmatch(r" Auch möglich · \S[^\n]*", zusatz))
         and MARKER not in e and GESEHEN not in e, ort + " weitere Lösungen")
    ortsname = {"BE": "Bern", "LU": "Luzern"}[fall["kanton"]]
    kopf = f"{ortsname} · {fall['klasse']}. Klasse · {fall['code']} · "
    ende = f" · Versuch {versuch}"
    titel, _, rest = beleg["bericht"].partition("\n")
    muss(titel.startswith(kopf) and titel.endswith(ende) and titel[len(kopf):-len(ende)].strip(),
         ort + " Kopfdaten")
    frage = beleg["frage"] + "\n"
    muss(rest.startswith(frage), ort + " Frage im Bericht")
    urteil, _, rest = rest[len(frage):].partition("\n")
    ende_urteil = " passt." if passt else " weicht ab."
    muss(urteil in {x + ende_urteil for x in ART[typ]}, ort + " Urteil")
    muss(rest.startswith(e + "\nGeöffnete Hilfen zum Auftrag · 0 von 3.")
         and MARKER not in rest and len(rest[len(e)+1:].splitlines()) >= 3, ort + " Hilfen")
    return zusatz, titel[:-len(ende)]


def rückmeldungen(fall, früher, heute, alt, neu):
    n = fall["nr"]
    x, y, z = alt["vorher"], neu["zusätzlich"], neu["gegenprobe"]
    muss(zeile(x) == zeile(neu["vorher"]), f"Alte Rückmeldung {n}")
    antwort = heute["antworten"][heute["richtig"]]
    falsch = heute["antworten"][1-heute["richtig"]]
    vor = f"Hier passt «{antwort}». "
    v2 = fall["fassung"] == 2
    tipp = TIPP if v2 else "Erkläre, was an der anderen Antwort nicht zur Frage passt. Vergleiche mit dem Beispiel."
    a = prüfe_beleg(fall, x, 1, "wahl", False, f"Gewählt wurde «{falsch}». " + vor,
                    " " + tipp, früher if v2 else None)
    b = prüfe_beleg(fall, y, 2, eingabeart(heute), True, vor, "", heute)
    c = prüfe_beleg(fall, z, 2, eingabeart(heute), False, vor, " " + TIPP, heute)
    muss(a == b == c, f"Zusatz oder Titel verändert {n}")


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
             set(neu) == set(alt) | {"zusätzlich", "gegenprobe"} and
             type(alt["nr"]) is int and type(neu["nr"]) is int and alt["nr"] == neu["nr"] == n,
             f"Protokoll {n}")
        a = datei(ziel / "original", fall).read_bytes()
        b = datei(ziel / "weiter", fall).read_bytes()
        muss(hashwert(a) == alt["eingang"] == alt["ausgang"] == neu["eingang"] and
             hashwert(b) == neu["ausgang"] and a != b, f"Dateivergleich {n}")
        zuvor, danach = [prüfen(x, fall["profil"]) for x in (a, b)]
        prüfen_schritte(fall, früher, zuvor, False)
        prüfen_schritte(fall, heute, danach, True)
        muss(zeile(danach[:len(zuvor)]) == zeile(zuvor), f"Vorige Schritte {n}")
        rückmeldungen(fall, früher, heute, alt, neu)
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
    return dict(fälle=sum(statistik.values()), gegenproben=sum(statistik.values()),
                kombinationen=statistik, profile=profile,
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
    muss(zeile(status) == zeile({"Fenster": 9, "Rücksetzen": 10, "Geschwister": 7, "Veraltet": 7,
                    "Wiederöffnen": 5, "Beschädigung": 10}), "Profilprüfungen")
    ergebnis.update(profilprüfungen=status, plan=hashlib.sha256(plan).hexdigest())
    print("ABLAGEWECHSEL-V1", zeile(ergebnis))


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("aktion", choices=("plan", "prüfen"))
    for k in ("quelle", "vorher", "ziel"):
        p.add_argument(k, type=Path)
    ausführen(p.parse_args())
