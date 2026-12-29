"""Vergleicht die Wortlaute aus TaskEngine mit den beiden Prüftabellen.

Vor dem Lauf erzeugt 'plan' die Eingabe. 'pruefen' braucht die unveränderte
JSONL-Ausgabe des separat gebauten Swift-Programms. 'nachlesen' rekonstruiert
ausschliesslich die belegten Soll-Ist-Gleichheiten aus dem protokollierten Lauf.
Keine Ausstellerprüfung, keine Freigabe, kein Urteil über das Unterrichtsziel.
"""
import argparse
from datetime import datetime, timezone
from hashlib import sha256
import json
from pathlib import Path
import re
import runpy
import sys
from uuid import NAMESPACE_URL, uuid5

ORDNER = Path(__file__).resolve().parent
BASIS = ORDNER.parents[3]
STAND = "cb7fd963ae46824a182ebfef080c58561e84c9b0"
URL = "https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/"
IMAGE = "swift:6.2.1-noble@sha256:0e4716bd34384d22963a63afbdbc93be3129dfd0753185aa1ded27755abdcae8"
REGELN = ["belege.py", "nachfragen.py", "Lesebeleg.swift", "lesestatus.py"]
DATEN = runpy.run_path(str(ORDNER / "nachfragen.py"))
ABWEICHEND = {
    "wetter-wind": "Für diesen Tag fehlt eine Windbeobachtung aus Luzern.",
    "luzern-nadelwehr": "Die Zahl der Menschen am Wehr steht nicht im Lesetext.",
    "seen-brienzersee": "Für die Farbe am Ufer fehlt eine Beobachtung zu diesem Zeitpunkt.",
    "seen-genfersee": "Der Flusslauf verrät keine Wassertemperatur für den Vortag.",
}


def genau(bedingung, hinweis):
    if not bedingung:
        raise ValueError(hinweis)


def eindeutig(paare):
    d = {}
    for k, v in paare:
        genau(k not in d, "Doppelter Schlüssel")
        d[k] = v
    return d


def kanon(x):
    return json.dumps(x, sort_keys=True, separators=(",", ":"), ensure_ascii=False,
                      allow_nan=False).encode("utf-8")


def summe(x):
    return sha256(x).hexdigest()


def zeilen(rows):
    return b"".join(kanon(row) + b"\n" for row in rows)


def eingabe():
    ordner = BASIS / "docs/lehrplan"
    tabelle = DATEN["tabelle"]
    _, *alt = tabelle(ordner / "quellenfragen.tsv", DATEN["BELEGE"])
    neu = tabelle(ordner / "nachfragen.tsv", DATEN["FRAGEN"])
    fragen = {r[0]: r for r in neu}
    genau(len(alt) == len(neu) == len(fragen) == 120, "Kartenanzahl")
    genau({r[0] for r in alt} == set(fragen), "Kartenkennungen")
    return [r + fragen[r[0]] for r in alt]


def tsv(daten):
    return "".join("\t".join(r) + "\n" for r in daten).encode("utf-8")


def erwartung(daten):
    for kanton, klasse in (("LU", 3), ("BE", 5)):
        for r in daten:
            code, band, datum, _, quelle, _, text, stelle, aussage, _, _, fehlt, fassung = r[:13]
            fehlt = ABWEICHEND.get(code, fehlt)
            antworten = ["Das passt zum Lesetext. " + aussage,
                         "Der Lesetext sagt etwas anderes. " + aussage,
                         "Das lässt sich mit diesem Text nicht entscheiden. " + fehlt + "\n\n" + r[17]]
            for nr, frage in enumerate(r[14:17]):
                warum = "Hier fehlt etwas. " + fehlt if nr == 2 else "Achte auf diese Stelle. «" + stelle + "»"
                yield dict(id=code, kanton=kanton, klasse=klasse, urteil=nr, frage=frage,
                           antwort=frage + "\n\n" + antworten[nr],
                           warum=frage + "\n\n" + warum + "\n\n" + text,
                           herkunft=f"{quelle} · Wissen {band} · {datum}", quellfassung=fassung)


def vergleichen(ist, soll):
    genau(len(ist) == len(soll) == 720, "Umfang der Ausgaben")
    for i, (a, b) in enumerate(zip(ist, soll, strict=True)):
        genau(kanon(a) == kanon(b), f"Abweichung in Fall {i+1}")


def regeln():
    return summe(kanon({name: summe((ORDNER / name).read_bytes()) for name in REGELN}))


def beleg(r, m):
    key = f"{r['id']}-{r['urteil']}"
    ziel = f"{r['kanton']} Klasse {r['klasse']} · {key}"
    return dict(
        schemaVersion="1.0.0", verfahren="regeltest", ergebnis="passed",
        claim="Zur Frage «" + r["frage"] + "» stimmen Antwort, Begründung und Herkunft im Paket mit der Prüftabelle überein.",
        geltungsbereich=dict(
            kandidat=STAND, ziel=ziel, ausfuehrungsort="adapter", population="synthetisch",
            laufzeitversion="Swift 6.2.1 · Linux", geraeteklasse="GitHub-Runner Ubuntu 24.04",
            eingabeart="Feste Frage als Text", pruefsatz="nachfragen.tsv und quellenfragen.tsv",
            auswertungseinheit="Eine vollständige Ausgabe pro Frage und Profil",
            bedingungen=["TaskEngine ohne Netz", IMAGE, "Quellfassung " + r["quellfassung"]],
            ausschluesse=["Fachliche Richtigkeit", "Andere Formulierungen", "Anzeige, Ton und Export",
                           "iPad-Bedienung", "Lernerfolg", "Unabhängige Abnahme"],
            digestArtefakt=m["programm"]),
        herkunft=dict(zeitpunkt=m["zeit"], pruefidentitaet="Chnobel · Entwicklungsprüfung der Lesetexte",
                      laufId=str(uuid5(NAMESPACE_URL, m["lauf"])), digestPruefsatz=m["eingabe"],
                      digestRegeln=m["regeln"], digestBericht=summe(kanon(r))),
        fallzahlen=dict(erwartet=1, ausgefuehrt=1, bestanden=1, gescheitert=0, unentschieden=0, uebersprungen=0),
        berichtstext="Der Pakettext stimmt im getesteten Beispiel mit der lokalen Vorlage überein. Fachprüfung und iPad-Ausgabe sind offen.")


def binden(daten, saetze, m):
    from produkt.werkzeuge.referenz import validate_evidence

    genau(re.fullmatch(re.escape(URL) + r"[1-9][0-9]*/attempts/[1-9][0-9]*", m["lauf"]), "Laufkennung")
    genau(datetime.fromisoformat(m["zeit"]).tzinfo is not None, "Zeitangabe")
    genau(re.fullmatch("[0-9a-f]{64}", m["programm"]), "Programm")
    plan = summe(tsv(daten))
    regel = regeln()
    genau(m["eingabe"] == plan and m["regeln"] == regel and m["produkt"] == STAND, "Prüfbindung")
    genau(m["ausgabe"] == summe(zeilen(saetze)), "Ausgabe")
    status = []
    for r in saetze:
        b = beleg(r, m)
        validate_evidence(b, expected_candidate=STAND, expected_count=1,
                          expected_digests={"digestArtefakt": m["programm"], "digestPruefsatz": plan,
                                            "digestRegeln": regel, "digestBericht": summe(kanon(r))})
        status.append(b)
    genau(len({b["geltungsbereich"]["ziel"] for b in status}) == 720, "Ziele")
    return zeilen(status)


def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(required=True, dest="modus")
    sub.add_parser("plan")
    lauf = sub.add_parser("pruefen")
    for name in ("ausgabe", "programm"):
        lauf.add_argument(name, type=Path)
    lauf.add_argument("lauf")
    archiv = sub.add_parser("nachlesen")
    archiv.add_argument("messung", type=Path)
    archiv.add_argument("--zeilen", action="store_true")
    a = p.parse_args()
    daten = eingabe()
    if a.modus == "plan":
        sys.stdout.buffer.write(tsv(daten))
        return
    soll = list(erwartung(daten))
    if a.modus == "pruefen":
        ist = [json.loads(z, object_pairs_hook=eindeutig) for z in a.ausgabe.read_bytes().splitlines()]
        vergleichen(ist, soll)
        genau(a.programm.stat().st_size > 0, "Leeres Programm")
        m = dict(produkt=STAND, eingabe=summe(tsv(daten)), ausgabe=summe(zeilen(ist)),
                 regeln=regeln(), programm=summe(a.programm.read_bytes()), lauf=a.lauf,
                 zeit=datetime.now(timezone.utc).isoformat(timespec="seconds"), anzahl=len(ist))
        m["belege"] = summe(binden(daten, ist, m))
        print("LESESTATUS-V1", kanon(m).decode())
        return
    m = json.loads(a.messung.read_bytes(), object_pairs_hook=eindeutig)
    genau(set(m) == {"produkt", "eingabe", "ausgabe", "regeln", "programm", "lauf", "zeit",
                     "anzahl", "belege"} and m["anzahl"] == len(soll) == 720, "Messfelder")
    roh = binden(daten, soll, m)
    genau(summe(roh) == m["belege"], "Änderung seit der Messung")
    if a.zeilen:
        sys.stdout.buffer.write(roh)
    else:
        print("LESESTATUS-ARCHIV-V1", len(soll), summe(roh))


if __name__ == "__main__":
    main()
