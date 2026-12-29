"""Kandidatengebundene Belege. Detaillisten bleiben im temporären Prüfverzeichnis."""
import argparse
import hashlib
import json
import re
import uuid
from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from tempfile import TemporaryDirectory

from jsonschema import Draft202012Validator, FormatChecker

from heftdaten import lesen
from vergleich import folgen, muss, vergleichen, zeile

BASIS = Path(__file__).resolve().parent
SCHEMA = "produkt/vertraege/v1/belegstatus.schema.json"
AUSSCHLUSS = [
    "Keine fachliche oder didaktische Beurteilung der Heftinhalte",
    "Keine Aussage über freie Umschreibungen, eigene Lösungen oder den Lernerfolg",
    "Keine Bedienung, Darstellung, Tonwiedergabe, Praxisleistung oder Geräteprüfung",
    "Kein Nachweis für die Ausführung in einer signierten App",
]


def digest(d):
    return hashlib.sha256(zeile(d).encode()).hexdigest()


def dateihash(p):
    with p.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()


def regeln(wurzel):
    teile = {p.name: dateihash(p) for p in regeldateien()}
    teile[SCHEMA] = dateihash(wurzel / SCHEMA)
    return digest(teile)


def regeldateien():
    return [BASIS / p for p in ("Antwortbelege.swift", "vergleich.py", "heftdaten.py", "belege.py")]


def textziele(fragen):
    eindeutig = {}
    for q in fragen:
        d = {k: v for k, v in q.items() if k != "kanton"}
        muss(eindeutig.setdefault(q["code"], d) == d, q["code"] + " Kantonsunterschied")
    muss(len(eindeutig) == 1405, "Codezahl")
    for code, q in sorted(eindeutig.items()):
        felder = {k: q[k] for k in ("frage", "impuls", "schritt", "grund")}
        felder.update(antwortA=q["antworten"][0], antwortB=q["antworten"][1])
        for name, wert in felder.items():
            yield code, name, wert


def offen(kandidat, ursprung, code, name, wert):
    ziel = f"{code} · {name} · {digest(wert)}"
    return dict(schemaVersion="1.0.0", claim="Fachliche und sprachliche Eignung von " + ziel,
                geltungsbereich=dict(kandidat=kandidat, ziel=ziel, ausfuehrungsort="keiner",
                                     population="keine"), herkunft=ursprung,
                verfahren="none", ergebnis="open",
                berichtstext="Fachliche und sprachliche Eignung für diese Klassenstufe offen.")


def regel(kandidat, ursprung, lauf, version, artefakt, regelhash, q, d):
    ziel = f"{q['kanton']} · {q['klasse']}. Klasse · {q['code']}"
    return dict(
        schemaVersion="1.0.0",
        claim=ziel + " · Die getesteten Antworten, Urteile und Hilfestufen entsprechen dem Heft und den Prüfregeln.",
        verfahren="regeltest", ergebnis="passed",
        geltungsbereich=dict(kandidat=kandidat, ziel=ziel, ausfuehrungsort="adapter",
                             population="synthetisch", laufzeitversion=version,
                             geraeteklasse="Linux x86_64 · Swift-Paket",
                             eingabeart="Beide Heftantworten als Auswahl und als Eingabetext",
                             pruefsatz=f"{q['heft']} · Nr. {q['nummer']} · 14 Antworten und 3 Abweisungen",
                             auswertungseinheit="Kanton und Stationscode mit zusammengehörigen Versuchen",
                             bedingungen=["Profil mit angegebener Klasse", "Keine Auftragstipps",
                                          "Praktische Arbeit ausgelassen", "Keine Zeitabstände geprüft"],
                             ausschluesse=AUSSCHLUSS, digestArtefakt=artefakt),
        herkunft=dict(**ursprung, laufId=lauf, digestRegeln=regelhash,
                      digestPruefsatz=digest([q, list(folgen()), "leer", "unbekannt", "vorWahl"]),
                      digestBericht=digest(d)),
        fallzahlen=dict(erwartet=17, ausgefuehrt=17, bestanden=17, gescheitert=0,
                        unentschieden=0, uebersprungen=0),
        berichtstext="17 synthetische Fälle am Swift-Paket geprüft. Fachliche Eignung und Wirkung bei Kindern offen.")


def speichern(p, validator, menge, zahl):
    ziele = set()
    with p.open("x", encoding="utf-8") as f:
        for eintrag in menge:
            validator.validate(eintrag)
            ziel = eintrag["geltungsbereich"]["ziel"]
            muss(ziel not in ziele, "Doppeltes Ziel " + ziel)
            ziele.add(ziel)
            print(zeile(eintrag), file=f)
    muss(len(ziele) == zahl, f"{p.name} Anzahl")
    return dateihash(p)


def ausgabe(args):
    wurzel = args.quelle.resolve()
    schema = json.loads((wurzel / SCHEMA).read_bytes())
    Draft202012Validator.check_schema(schema)
    v = Draft202012Validator(schema, format_checker=FormatChecker())
    for stand in (args.kandidat, args.werkzeug):
        muss(re.fullmatch("[a-f0-9]{40}", stand), "Stand")
    muss(re.fullmatch(r"[1-9]\d*/attempts/[1-9]\d*", args.lauf), "Lauf")
    url = "https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/" + args.lauf
    lauf = str(uuid.uuid5(uuid.NAMESPACE_URL, url))
    ursprung = dict(zeitpunkt=datetime.now(timezone.utc).isoformat(timespec="seconds"),
                     pruefidentitaet="Chnobel · eigene Entwicklungsprüfung · " + url)
    version = (args.daten / "version").read_text().strip().splitlines()
    muss("Swift version 6.2.1" in version[0] and any("x86_64-unknown-linux-gnu" in x for x in version),
         "Version")
    artefakt = dateihash(args.daten / "antwort")
    regeln_hash = regeln(wurzel)
    fragen = lesen(wurzel)
    zähler = Counter()
    orte = Counter()
    gesamt = hashlib.sha256()

    def geprüft():
        with (args.daten / "spuren").open(encoding="utf-8") as f:
            for q, d in vergleichen(fragen, f):
                orte[q["kanton"] + "/" + str(q["klasse"])] += 1
                gesamt.update((zeile(d) + "\n").encode())
                for b in d["spuren"]:
                    zähler[b["typ"]] += 1
                    zähler["passend" if b["passt"] else "abweichend"] += 1
                    zähler["nachAuswahl"] += int(b["nachAuswahl"])
                    if not b["passt"]:
                        n = b["nummer"]
                        zähler[{2: "zweiterSchritt", 3: "vergleich"}.get(n, "ersterHinweis")] += 1
                yield regel(args.kandidat, ursprung, lauf, version[0], artefakt, regeln_hash, q, d)

    ziel = args.daten / "belege"
    muss(not ziel.exists(), "Ziel existiert bereits")
    with TemporaryDirectory(dir=args.daten) as tmp:
        ordner = Path(tmp)
        r = speichern(ordner / "regeln.jsonl", v, geprüft(), 2562)
        muss(zähler["passend"] == zähler["abweichend"] == 17934 and
             zähler["nachAuswahl"] == 5124 and zähler["wahl"] == 20496 and
             zähler["zweiterSchritt"] == zähler["vergleich"] == 2562, "Antwortverteilung")
        felder = list(textziele(fragen))
        t = speichern(ordner / "texte.jsonl", v,
                      (offen(args.kandidat, ursprung, *x) for x in felder), 8430)
        stand = dict(kandidat=args.kandidat, werkzeug=args.werkzeug, version=version,
                     ursprung=ursprung, laufId=lauf, digestArtefakt=artefakt, digestRegeln=regeln_hash,
                     digestHefteingaben=digest(fragen), digestSpuren=gesamt.hexdigest(),
                     digestTextziele=digest(felder), digestOffen=t, digestRegelstatus=r,
                     verschiedeneTexte=len({x[2] for x in felder}), offeneFelder=len(felder),
                     profilCodes=len(fragen), verteilung=orte, antworten=zähler, abweisungen=3*len(fragen),
                     regelfaelle=17*len(fragen), ausschluesse=AUSSCHLUSS)
        (ordner / "stand.json").write_text(zeile(stand) + "\n", encoding="utf-8")
        ordner.rename(ziel)
    return stand


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("quelle", type=Path)
    parser.add_argument("daten", type=Path)
    for k in ["kandidat", "werkzeug", "lauf"]:
        parser.add_argument(k)
    print("BELEGE-V1", zeile(ausgabe(parser.parse_args())))
