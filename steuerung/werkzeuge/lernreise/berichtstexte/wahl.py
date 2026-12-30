"""Offene Regeltests für vier Textstellen in einem genau bestimmten Jahresbericht.

Liest den festgehaltenen Lauf und seinen Quellstand. Führt keinen Swift-Code aus.
Keine Übernahme auf neue Produktstände und kein Ersatz für die Geräteprüfung.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import sys
from uuid import NAMESPACE_URL, uuid5

from jsonschema import Draft202012Validator, FormatChecker
from jsonschema.exceptions import SchemaError, ValidationError


HIER = Path(__file__).resolve().parent
STAND = HIER / "stand-a874b24.json"
SUMME = "6a8ba2940a0eac72e674391aecc55c78183160c0eb8ca2be7b80768704906169"
METHODE = "JahresmappeTests.jahresberichtTrenntPflichtVerbotUndOffeneWahlJeZiel"
JA = "Die Wahl passt."
NEIN = "Die Wahl passt noch nicht."
OFFEN = "Noch keine bestätigte Wahl zur Kontrollfrage."
GRENZE = "Die praktische Arbeit und ihre Ausführung bleiben ungeprüft. Weitere Hilfen sind unbekannt."
REGELN = {
    JA: "Genau einmal bei bestätigter Wahl der vorgegebenen Lösung, sonst nirgends im Bericht.",
    NEIN: "Genau einmal bei bestätigter Wahl der anderen Antwort, sonst nirgends im Bericht.",
    OFFEN: "Vor der Bestätigung einzige Ergebniszeile, danach keine solche Zeile.",
    GRENZE: "In jeder geprüften Phase die letzte Berichtszeile.",
}
AUSSCHLUSS = ["Anzeige auf dem iPad", "Vorlesen", "Darstellung im PDF", "fachliche Richtigkeit der Vorlage",
              "praktische Ausführung", "Lernwirkung", "unabhängige Freigabe"]


def fordere(ok, grund):
    if not ok:
        raise ValueError(grund)


def eindeutig(paare):
    wert = dict(paare)
    fordere(len(wert) == len(paare), "Doppelter JSON-Schlüssel")
    return wert


def lesen(text):
    def fehler(_):
        raise ValueError("Unzulässiger Zahlenwert")
    return json.loads(text, object_pairs_hook=eindeutig, parse_constant=fehler)


def daten(obj):
    return json.dumps(obj, ensure_ascii=False, allow_nan=False, sort_keys=True,
                      separators=(",", ":")).encode("utf-8")


def sha(roh):
    return hashlib.sha256(roh).hexdigest()


def bindung(roh):
    fordere(sha(roh) == SUMME, "Anderer Prüfstand")
    return lesen(roh)


def laden(wurzel, stand):
    dateien = {}
    for pfad, erwartet in stand["quellen"].items():
        name = Path(pfad).name
        quelle = wurzel / pfad
        fordere(name not in dateien and not quelle.is_symlink()
                and quelle.resolve().is_relative_to(wurzel.resolve()), "Uneindeutige Quelldatei")
        roh = quelle.read_bytes()
        kopf = f"blob {len(roh)}\0".encode("ascii")
        fordere(hashlib.sha1(kopf + roh).hexdigest() == erwartet, "Anderer Stand von " + pfad)
        dateien[name] = roh
    return dateien


def eindeutig_nach(zeilen, feld, anzahl):
    werte = {t[feld]: t for t in zeilen}
    fordere(len(werte) == len(zeilen) == anzahl, "Fehlender oder doppelter Eintrag für " + feld)
    return werte


def gruppen(bericht, auftraege, inhalt, test, stand):
    """Verknüpft Aufgaben, Solltexte, Teilbezüge und die Messwerte des öffentlichen Tests."""
    p = stand["produkt"]
    fordere(bericht["produkt"] == auftraege["stand"] == p and bericht["prüfung"] == METHODE
            and bericht["quelle"] == stand["job"]["html_url"] and type(bericht["versuch"]) is int
            and bericht["versuch"] == stand["job"]["run_attempt"] == 1
            and bericht["regeln"] == [JA, NEIN] and bericht["offenSichtbar"] is True
            and all(x is False for x in [bericht["unabhängig"], bericht["freigabe"], auftraege["freigabe"]]),
            "Kandidat, Verfahren oder Geltungsbereich weicht ab")
    karten = eindeutig_nach(auftraege["jahresaufgaben"], "bezug", 64)
    aufgaben = eindeutig_nach(lesen(inhalt.split('#"""')[1].split('"""#')[0]), "bezug", 64)
    fälle = eindeutig_nach(bericht["gruppen"], "id", 124)
    block = test.split("func " + METHODE.split(".")[1] + "() throws {")[1]
    schlüssel = block.split("let lösungen: [String: String] = [")[1].split("\n        ]")[0]
    soll = lesen("{" + schlüssel.rstrip().removesuffix(",") + "}")
    fordere(karten.keys() == aufgaben.keys() == soll.keys(), "Abweichender Satz von Kontrollfragen")
    geordnet = {}
    for nr, karte in karten.items():
        a = aufgaben[nr]
        fordere(a["titel"] == karte["titel"] and len(a["antworten"]) == 2
                and a["antworten"].count(soll[nr]) == 1
                and type(a["richtig"]) is int and a["richtig"] in (0, 1)
                and a["antworten"][a["richtig"]] == soll[nr], "Sollantwort " + nr)
        for k, name in (("LU", "Luzern"), ("BE", "Bern")):
            if karte[k] is None:
                continue
            ident = name + "-jahr-v1-" + nr + "-1"
            g = fälle[ident]
            erwartet = dict(kanton=k, bezug=karte[k], art=karte["bezugsart"], auftrag=a["titel"],
                            klasse=a["stufe"], fach=a["fach"], erwartet=soll[nr],
                            ja=12, nein=12, offen=24, unzulässig=0, ausgelassen=0)
            fordere(daten({n: g[n] for n in erwartet}) == daten(erwartet), "Bezug oder Messwerte " + ident)
            geordnet[ident] = g
    fordere(geordnet.keys() == fälle.keys()
            and Counter(t["kanton"] for t in fälle.values()) == {"LU": 62, "BE": 62}, "Zuordnung fehlt")
    werte = {k: sum(g[k] for g in fälle.values()) for k in ("ja", "nein", "offen", "unzulässig", "ausgelassen")}
    gesamt = werte["ja"] + werte["nein"] + werte["offen"]
    pflicht = werte["ja"] + werte["nein"]
    werte.update(gesamt=gesamt, pflicht=pflicht, verbot=2 * gesamt - pflicht, entscheidungen=2 * gesamt)
    fordere(daten(bericht["messwerte"]) == daten(werte), "Summen stimmen nicht")
    return geordnet


def protokoll(stand, fälle, job, roh):
    """Optionaler Abgleich mit dem GitHub-Job und dessen vollständigem Textprotokoll."""
    kopf = stand["job"]
    fordere(daten({k: job[k] for k in kopf}) == daten(kopf) and kopf["conclusion"] == "success"
            and kopf["status"] == "completed" and kopf["run_attempt"] == 1, "Abweichender Auftrag")
    schritte = [s for s in job["steps"] if s["name"] == "Echte Swift-Pakete und beide XML-Berichte"]
    fordere(len(schritte) == 1 and schritte[0]["conclusion"] == "success", "Paketschritt fehlt")
    zeilen = [re.sub(r"^\d{4}-\S+Z ", "", t) for t in roh.decode("utf-8-sig").splitlines()]
    def einmal(text):
        fordere(zeilen.count(text) == 1, "Fehlende oder mehrfache Messzeile " + text)
        return zeilen.index(text)
    start = einmal("QUELLINVENTAR-V1 " + stand["produkt"] + " " + stand["inventar"])
    version = einmal("Swift version 6.2.1 (swift-6.2.1-RELEASE)")
    ende = einmal("SWIFTPM-V1 2399 {'xctest': 0, 'swift-testing': 2399}")
    fordere(start < version < ende and zeilen[version + 1] == "Target: x86_64-unknown-linux-gnu"
            and re.fullmatch(r"✔ Test run with 2399 tests in 198 suites passed after \d+\.\d+ seconds\.",
                             zeilen[version + 2]), "Abweichendes Paketergebnis")
    ist = [t for t in zeilen if t.startswith("JAHRESBELEG-V1")]
    erwartet = [f"JAHRESBELEG-V1 {n} {g['ja']} {g['nein']} {g['offen']} {g['unzulässig']} {g['ausgelassen']}"
                for n, g in fälle.items()]
    fordere(sorted(ist) == sorted(erwartet) and all(t in zeilen[version + 3:ende] for t in ist),
            "Abweichende Messwerte der Berichtsprüfung")
    fordere(sha(roh) == stand["logSHA256"], "Anderes Jobprotokoll")


def quellen(stand, d):
    """Benutzt dieselbe Position wie das offene Swift-Textinventar, in UTF-8-Bytes."""
    pfad, = [k for k in stand["quellen"] if k.endswith("/Jahresmappe.swift")]
    roh = d["Jahresmappe.swift"]
    stellen = {}
    for satz in REGELN:
        literal = daten(satz)
        fordere(roh.count(literal) == 1, "Keine eindeutige Textstelle")
        start = roh.index(literal)
        zeile = roh.count(b"\n", 0, start) + 1
        spalte = start - roh.rfind(b"\n", 0, start)
        stellen[satz] = f"{pfad}#L{zeile}.C{spalte}.UTF8-{start}-{start + len(literal)}"
    return stellen


def status(stand, stelle, satz, ziel, herkunft, quelle):
    # Jede vollständige Folge von sechs Phasen nur einmal zählen.
    umfang = dict(kandidat=stand["produkt"], ziel=stelle + " · " + ziel,
                  ausfuehrungsort="adapter", population="synthetisch",
                  laufzeitversion="Swift 6.2.1 (swift-6.2.1-RELEASE)",
                  geraeteklasse="x86_64-unknown-linux-gnu", eingabeart="Ereignisfolge im Swift-Paket",
                  pruefsatz=METHODE, auswertungseinheit="Ein Verlauf mit sechs Berichtsständen",
                  bedingungen=[REGELN[satz], "Je Hilfestufe von 0 bis 3 beide Endwahlen mit Umwahl.",
                               "Erst nach Bestätigung werten. Danach widersprechende Selbstauskunft."],
                  ausschluesse=AUSSCHLUSS, digestArtefakt=quelle)
    return dict(schemaVersion="1.0.0", claim=satz, verfahren="regeltest", ergebnis="passed",
                geltungsbereich=umfang, herkunft=herkunft,
                fallzahlen=dict(erwartet=8, ausgefuehrt=8, bestanden=8, gescheitert=0,
                                unentschieden=0, uebersprungen=0),
                berichtstext="Der Satz im erzeugten Bericht folgte in acht synthetischen Verläufen "
                             "der geprüften Regel. Anzeige und Lernwirkung bleiben offen.")


def offen(stand, stelle, satz, ebene):
    return dict(schemaVersion="1.0.0", claim=satz, verfahren="none", ergebnis="open",
                geltungsbereich=dict(kandidat=stand["produkt"], ziel=stelle + " · " + ebene,
                                    ausfuehrungsort="keiner", population="keine"),
                herkunft=dict(zeitpunkt=stand["job"]["completed_at"],
                              pruefidentitaet="Abgrenzung gegenüber dem öffentlichen Swift-Test"),
                berichtstext="Hier ist kein Nachweis für die folgende Verwendung enthalten. " + ebene + ".")


def eintraege(stand, d, fälle):
    job = stand["job"]
    lauf = uuid5(NAMESPACE_URL, job["html_url"] + "#attempt-" + str(job["run_attempt"]))
    herkunft = dict(zeitpunkt=job["completed_at"], pruefidentitaet="GitHub Actions · " + job["html_url"],
                    laufId=str(lauf), digestPruefsatz=sha(d["JahresmappeTests.swift"]),
                    digestRegeln=sha(daten(REGELN)), digestBericht=sha(d["jahresbelege-a874b24.json"]))
    quelle = sha(d["Jahresmappe.swift"])
    for satz, stelle in quellen(stand, d).items():
        for ident in sorted(fälle):
            yield status(stand, stelle, satz, ident, herkunft, quelle)
        for ebene in ("Anzeige auf dem iPad", "Sprachausgabe", "Darstellung im PDF"):
            yield offen(stand, stelle, satz, ebene)


def prüfen(wurzel, job=None, log=None):
    stand = bindung(STAND.read_bytes())
    d = laden(wurzel, stand)
    schema = lesen(d["belegstatus.schema.json"])
    Draft202012Validator.check_schema(schema)
    validiere = Draft202012Validator(schema, format_checker=FormatChecker())
    texte = lesen(d["swifttexte-a874b24.json"])
    fordere(texte["stand"] == stand["produkt"] and texte["schema"] ==
            stand["quellen"]["produkt/vertraege/v1/belegstatus.schema.json"], "Swift-Textinventar")
    bericht = lesen(d["jahresbelege-a874b24.json"])
    fälle = gruppen(bericht, lesen(d[bericht["verzeichnis"]]), d["Jahresinhalt.swift"].decode(),
                    d["JahresmappeTests.swift"].decode(), stand)
    fordere((job is None) == (log is None), "Job und Protokoll gehören zusammen")
    if job is not None:
        protokoll(stand, fälle, job, log)
    werte = list(eintraege(stand, d, fälle))
    for wert in werte:
        validiere.validate(wert)
    anzahl = Counter(wert["ergebnis"] for wert in werte)
    fordere(anzahl == {"passed": 496, "open": 12}
            and len({w["geltungsbereich"]["ziel"] for w in werte}) == len(werte), "Status fehlt")
    zeilen = b"".join(daten(wert) + b"\n" for wert in werte)
    # Die Nullen beziehen sich ausschliesslich auf die beiden bewertenden Sätze.
    index = dict(produkt=stand["produkt"], lauf=stand["job"]["html_url"],
                 protokollErneutGeprüft=job is not None, unabhängig=False, freigabe=False,
                 prüfung=METHODE, schemaSHA256=sha(d["belegstatus.schema.json"]),
                 swiftInventar=texte["zeilenSHA256"], berichtSHA256=sha(d["jahresbelege-a874b24.json"]),
                 zeilenSHA256=sha(zeilen), stellen=quellen(stand, d), regeln=REGELN,
                 regeltestsJeText=len(fälle), offeneVerwendungenJeText=3, belegstatus=anzahl,
                 aufträge=64, kantonszuordnungen=len(fälle), verläufe=8 * len(fälle),
                 wahlurteile=dict(texte=[JA, NEIN], **bericht["messwerte"]),
                 ausschlüsse=AUSSCHLUSS)
    return index, zeilen


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--wurzel", type=Path, help="Projektverzeichnis mit den gebundenen Dateien")
    parser.add_argument("--job", type=Path, help="Öffentliche Jobmetadaten als JSON")
    parser.add_argument("--protokoll", type=Path, help="Vollständige Protokolldatei des Paketjobs")
    parser.add_argument("--zeilen", action="store_true", help="Belegstatus v1 als JSON Lines")
    args = parser.parse_args()
    index, zeilen = prüfen(args.wurzel or HIER.parents[3], lesen(args.job.read_bytes()) if args.job else None,
                           args.protokoll.read_bytes() if args.protokoll else None)
    ausgabe = json.dumps(index, ensure_ascii=False, indent=2, sort_keys=True).encode() + b"\n"
    sys.stdout.buffer.write(zeilen if args.zeilen else ausgabe)


if __name__ == "__main__":
    try:
        main()
    except (SchemaError, ValidationError):
        sys.exit("Abgleich gesperrt. Belegstatus entspricht nicht dem Schema.")
    except (ValueError, KeyError, IndexError, TypeError, OSError) as fehler:
        sys.exit("Abgleich gesperrt. " + str(fehler))
