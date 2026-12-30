"""Berichtsaussagen im gebundenen öffentlichen Paketlauf für drei fest gebundene Stände.

Der Abgleich liest Quellen und Messzeilen. Er führt weder die App noch Swift aus.
Die Ausgabe enthält keine Lerndaten und erteilt keine Freigabe.
"""
import argparse
from collections import Counter
import json
from pathlib import Path
import re
import sys
from uuid import NAMESPACE_URL, uuid5

from jsonschema import Draft202012Validator, FormatChecker
from jsonschema.exceptions import SchemaError, ValidationError

if __name__ == "__main__":
    sys.path.insert(0, str(Path(__file__).resolve().parent))

import wahl as w
from wahl import daten, fordere, lesen, sha


HIER = Path(__file__).resolve().parent
STAND = HIER / "stand-49b8e9a.json"
SUMME = "9558d9254a3a8c23afbb2c1a00214825fcb9112e0cb365b777a51c11258388e9"
MAPPE = "Jahresmappe.swift"
INHALT = "Jahresinhalt.swift"
TON = "Kapitelton.swift"
TEST = "JahresmappeTests.swift"
NEU = HIER / "stand-c67f555.json"
SUMME_NEU = "929b89f500b9f22e7629c1fbb550c796ac06d38db2fb72c16b529dc907b72fda"
PRODUKT_NEU = "c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f"
FORTSETZUNG = HIER / "stand-3a9e342.json"
SUMME_FORTSETZUNG = "17c14741ba2949153682ffbceecd3299440d80b70e53a239ad5268bca972de0c"
PRODUKT_FORTSETZUNG = "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc"
ZUSATZ = (
    "FORMPAUSE-V1 18 36", "KAPITELVORSCHLAG-V1 124 496", "KAPITELEINTRAG-V1 3 2",
    "SPRACHFRIST-V1 30", "POSTLESEN-V1 16 64", "POSTENTWURF-V1 32 128",
    "POSTWORTLAUT-V1 16 32 16 64", "POSTNEIN-V1 16 16",
)
VERWENDUNG = ("Anzeige auf dem iPad", "Sprachausgabe", "Darstellung im PDF")
VERFAHREN = {
    "wahl": (w.METHODE.split(".")[1], 8, "Ein Verlauf mit Umwahl und sechs Berichtsständen"),
    "rückblick": ("einschaetzungUndVergleichNachNeustart", 2, "Ein Verlauf mit zweimaligem Laden"),
    "termin": ("terminUndZweiterSchrittJeAufgabeUndKanton", 2,
               "Ein Ausgangsverlauf mit sechs verschiedenen Öffnungszeiten"),
    "ton": ("jahrestonBleibtImElternberichtBeimRichtigenVersuch", 18,
            "Ein Verlauf mit zwei Versuchen, vier Zeitpunkten und zwei Berichtsumfängen"),
}

# Die Regeln beschreiben nur das, was die jeweilige Swift-Prüfung vergleicht.
# Eine Prüfung mit contains belegt beispielsweise keine einmalige Ausgabe.
FEST = {
    **{k: ("wahl", v) for k, v in w.REGELN.items()},
    "Eigener Vergleich · ": ("wahl", "Zeile mit der gewählten Angabe erst ab der ersten "
                             "Einschätzung. Geprüft sind .passt und .üben, jeweils entgegen dem Wahlurteil."),
    "Eigene Angabe zur zweiten Aufgabe · ": ("wahl", "Zeile mit der gewählten Angabe .passt oder "
                                            ".üben nur im letzten der sechs geprüften Zustände."),
    "Deine Einschätzung zum ersten Auftrag ist noch offen.": (
        "rückblick", "Genau einmal nach Bestätigung und erneutem Laden. Vor Bestätigung, in der "
        "Pause und nach erneutem Laden des Abschlusses fehlt dieser Hinweis."),
    "Zweiter Auftrag noch nicht geöffnet.": ("termin", "Während der Pause vorhanden. Der Text "
                                              "des zweiten Auftrags fehlt zu diesem Zeitpunkt."),
    "Der Vergleich dazu ist noch zu.": ("termin", "Satzteil nach Öffnen des zweiten Auftrags "
                                       "vorhanden und nach dem Öffnen des Vergleichs entfernt."),
    "Der Rückblick ist noch offen.": ("termin", "Satzteil nach Öffnen des Vergleichs vorhanden "
                                     "und nach Abschluss mit .offen entfernt."),
}
INHALTSREGELN = {
    "frage": ("wahl", "", "Die Frage steht genau ab der Bestätigung als eigene Zeile im Bericht. "
               "Geprüft wird das Vorhandensein, nicht die Zahl gleicher Zeilen."),
    "auftrag": ("rückblick", "Erster Auftrag · ", "Das Präfix fehlt in fünf früheren Phasen. "
                 "Nach dem Rückblick steht der ganze Eintrag einmal im neu geladenen Bericht."),
    "wechsel": ("termin", "Zweiter Auftrag · ", "Das Präfix fehlt in der Pause. Bei jeder Öffnung "
                 "steht der zweite Auftrag mit seinem Wortlaut im Bericht."),
    "probe": ("rückblick", "Beispiel zum zweiten Auftrag · ", "Das Beispiel fehlt in fünf früheren "
               "Phasen. Nach dem Rückblick steht der ganze Eintrag einmal im neu geladenen Bericht."),
}
LESEN = {
    "Lesefassung vor der Kontrollfrage geöffnet.": "Mitlesen vor dem Übergang gewählt.",
    "Lesefassung vor der Kontrollfrage nicht geöffnet.": "Mitlesen vor dem Übergang nicht gewählt.",
    "Hörbeispiel · Kein Tonbeleg bei Übergabe zur Kontrollfrage.": "Übergang ohne Tonbeleg.",
}
STIMME = {
    "Hörbeispiel · Keine passende Stimme verfügbar.": "Fehlende Stimme gemeldet.",
    "Ton gestartet": "Mindestens ein bestätigter Start in diesem Versuch.",
    "Start fehlgeschlagen": "Mindestens ein gemeldeter Startfehler in diesem Versuch.",
    "Anfrage ohne bestätigtes Ergebnis": "Zu einer Anfrage steht die Rückmeldung aus.",
    "Ob das Kind zugehört oder den Inhalt verstanden hat, bleibt offen.": "Nur bei bestätigtem "
    "Start. Auch dann wird kein Hörverständnis abgeleitet.",
}
HILFEN = (
    "Keine der drei Hilfen vor der Kontrollfrage geöffnet.",
    "Hinweis geöffnet.",
    "Hinweis und Teilschritt geöffnet.",
    "Hinweis, Teilschritt und Beispiel vor der Kontrollfrage geöffnet.",
)


def aktuell():
    roh = FORTSETZUNG.read_bytes()
    fordere(sha(roh) == SUMME_FORTSETZUNG, "Abweichender Prüfstand der Fortsetzungen")
    stand = lesen(roh)
    fordere(stand["produkt"] == PRODUKT_FORTSETZUNG, "Fremdes Produkt")
    return stand


def bindung(roh, *, neu=False):
    fordere(sha(roh) == (SUMME_NEU if neu else SUMME), "Abweichender Prüfstand")
    return lesen(roh)


def messung(stand, fälle, job, roh):
    kopf = stand["job"]
    fordere(daten({k: job.get(k) for k in kopf}) == daten(kopf)
            and kopf["conclusion"] == "success" and kopf["status"] == "completed"
            and kopf["run_attempt"] == 1, "Anderer Auftrag")
    schritte = [s for s in job["steps"] if s["name"] == "Echte Swift-Pakete und beide XML-Berichte"]
    fordere(len(schritte) == 1 and schritte[0]["conclusion"] == "success"
            and schritte[0]["status"] == "completed" and schritte[0]["number"] == 11, "Paketschritt")
    zeilen = [re.sub(r"^\d{4}-\S+Z ", "", t) for t in roh.decode("utf-8-sig").splitlines()]

    def einmal(text):
        fordere(zeilen.count(text) == 1, "Fehlende oder mehrfache Messzeile " + text)
        return zeilen.index(text)

    start = einmal("QUELLINVENTAR-V1 " + stand["produkt"] + " " + stand["inventar"])
    version = einmal("Swift version 6.2.1 (swift-6.2.1-RELEASE)")
    neu = stand["produkt"] in (PRODUKT_NEU, PRODUKT_FORTSETZUNG)
    n = 2416 if stand["produkt"] == PRODUKT_FORTSETZUNG else (2406 if neu else 2402)
    fordere(stand["pakete"] == n and stand["suiten"] == 198, "Testumfang")
    ende = einmal(f"SWIFTPM-V1 {n} {{'xctest': 0, 'swift-testing': {n}}}")
    fordere(start < version < version + 2 < ende
            and zeilen[version + 1] == "Target: x86_64-unknown-linux-gnu"
            and re.fullmatch(rf"✔ Test run with {n} tests in 198 suites passed after \d+\.\d+ seconds\.",
                             zeilen[version + 2]), "Paketergebnis")
    erwartet = ["JAHRESRUECKBLICK-V1 124 248 248 496 4", "JAHRESTON-V1 12 216 1728"]
    fordere(len(fälle) == 124, "Unvollständige Zuordnungen")
    for name, g in fälle.items():
        erwartet.append(f"JAHRESBELEG-V1 {name} {g['ja']} {g['nein']} {g['offen']} "
                        f"{g['unzulässig']} {g['ausgelassen']}")
        erwartet.append(f"JAHRESTERMIN-V1 {name} 4 4 4")
    marken = ("JAHRESBELEG-V1", "JAHRESTERMIN-V1", "JAHRESRUECKBLICK-V1", "JAHRESTON-V1")
    if neu:
        erwartet.extend(["JAHRESHILFEPAUSE-V1 64 124 496 992 496 496 2480",
                         "BERICHTSUMFANG-V1 14 16384", "SATZAUSZUG-V1 3"])
        marken += ("JAHRESHILFEPAUSE-V1", "BERICHTSUMFANG-V1", "SATZAUSZUG-V1")
    if stand["produkt"] == PRODUKT_FORTSETZUNG:
        erwartet.extend(ZUSATZ)
        marken += tuple(z.split()[0] for z in ZUSATZ)
    ist = [(nr, t) for nr, t in enumerate(zeilen) if t.startswith(marken)]
    fordere(Counter(t for _, t in ist) == Counter(erwartet)
            and all(version + 2 < nr < ende for nr, _ in ist), "Abweichende Jahresmessung")
    fordere(sha(roh) == stand["logSHA256"], "Abweichendes Protokoll")


def fundstelle(stand, d, name, text, *, feld=None):
    """UTF-8-Intervall des wörtlichen Anteils. Bei Rohtexten auch das JSON-Feld binden."""
    pfad, = [k for k in stand["quellen"] if Path(k).name == name]
    roh = d[name]
    if feld:
        muster = daten(feld) + b": " + daten(text)
        fordere(roh.count(muster) == 1, "Uneindeutiger Auftragstext")
        start = roh.index(muster) + len(daten(feld)) + 3
        teil = daten(text)[1:-1]
    else:
        teil = text.encode()
        ab = roh.index(b"public var text: String {") if name == TON else 0
        fordere(roh.count(teil, ab) == 1, "Uneindeutige Berichtsstelle " + text)
        start = roh.index(teil, ab)
    zeile = roh.count(b"\n", 0, start) + 1
    spalte = start - roh.rfind(b"\n", 0, start)
    return f"{pfad}#L{zeile}.C{spalte}.UTF8-{start}-{start + len(teil)}"


def regeln(stand, d, fälle):
    sprache = [k for k, g in fälle.items() if g["fach"] in {"englisch", "franzoesisch"}]
    fordere(len(sprache) == 12, "Sprachprofile")
    ziele = sorted(fälle)
    for text, (art, bedingung) in FEST.items():
        yield MAPPE, fundstelle(stand, d, MAPPE, text), text, art, bedingung, ziele
    for name, gruppe in [(MAPPE, LESEN), (TON, STIMME)]:
        for text, grund in gruppe.items():
            yield name, fundstelle(stand, d, name, text), text, "ton", grund, sorted(sprache)
    aufträge = lesen(d[INHALT].decode().split('#"""')[1].split('"""#')[0])
    for a in aufträge:
        gruppe = [k for k in ziele if k.endswith("-jahr-v1-" + a["bezug"] + "-1")]
        fordere(len(gruppe) in (1, 2), "Fehlender Kanton")
        for feld, (art, anfang, bedingung) in INHALTSREGELN.items():
            text = a[feld]
            ort = fundstelle(stand, d, INHALT, text, feld=feld)
            yield INHALT, ort, anfang + text, art, bedingung, gruppe
    for n, text in enumerate(HILFEN):
        ort = fundstelle(stand, d, MAPPE, text)
        if stand["produkt"] in (PRODUKT_NEU, PRODUKT_FORTSETZUNG):
            regel = (f"Nach dem Laden der Stufe {n} erscheint genau diese Hilfszeile im Jahresauszug. "
                     "Erst die Bestätigung ergibt ein Wahlurteil. Ein zusätzlicher Kapiteleintrag "
                     "verändert den Auszug nicht.")
            yield MAPPE, ort, text, "hilfe", regel, ziele
        else:
            # Bei 49b8e9a ist nur die Hilfestufe durch diesen Test gesichert.
            yield MAPPE, ort, text, None, "", []


def verfahren(stand):
    auswahl = VERFAHREN.copy()
    if stand["produkt"] in (PRODUKT_NEU, PRODUKT_FORTSETZUNG):
        auswahl["hilfe"] = ("jahreshilfenNachUnterbrechungUndVorBestaetigung", 1,
                             "Ein geladener Hilfestand mit zwei getrennten Wahl- und Bestätigungsfolgen")
    return auswahl


def protokollzeilen(stand, d, regelliste):
    job = stand["job"]
    prüfsatz = sha(d[TEST])
    quelle = sha(d["jahresbelege-" + stand["produkt"][:7] + ".json"])
    lauf = str(uuid5(NAMESPACE_URL, job["html_url"] + "#attempt-" + str(job["run_attempt"])))
    for name, ort, text, art, regel, ziele in regelliste:
        if art is None:
            yield w.offen(stand, ort, text, "Hilfewortlaut im erzeugten Bericht")
        else:
            methode, zahl, einheit = verfahren(stand)[art]
            ursprung = dict(zeitpunkt=job["completed_at"], pruefidentitaet="GitHub Actions · " + job["html_url"],
                             laufId=lauf, digestPruefsatz=prüfsatz, digestRegeln=sha(daten([text, regel, methode])),
                             digestBericht=quelle if art in ("wahl", "termin") else stand["logSHA256"])
            for ziel in ziele:
                eintrag = w.status(stand, ort, text, ziel, ursprung, sha(d[name])) if text in w.REGELN else None
                if eintrag is None:
                    eintrag = dict(schemaVersion="1.0.0", claim=text, verfahren="regeltest", ergebnis="passed",
                                   herkunft=ursprung,
                                   berichtstext="Der öffentliche Test prüft diesen Wortlaut oder Satzteil "
                                                "nur unter den genannten Bedingungen. Eine Anzeige, das "
                                                "Abspielen von Ton und eine Lernwirkung bleiben ungeprüft.",
                                   fallzahlen=dict(erwartet=zahl, ausgefuehrt=zahl, bestanden=zahl,
                                                   gescheitert=0, unentschieden=0, uebersprungen=0),
                                   geltungsbereich=dict(kandidat=stand["produkt"], ziel=ort + " · " + ziel,
                                                        ausfuehrungsort="adapter", population="synthetisch",
                                                        laufzeitversion="Swift 6.2.1 (swift-6.2.1-RELEASE)",
                                                        geraeteklasse="x86_64-unknown-linux-gnu",
                                                        eingabeart="Ereignisfolge im Swift-Paket",
                                                        pruefsatz="JahresmappeTests." + methode,
                                                        auswertungseinheit=einheit, bedingungen=[regel],
                                                        ausschluesse=w.AUSSCHLUSS, digestArtefakt=sha(d[name])))
                yield eintrag
        for verwendung in VERWENDUNG:
            yield w.offen(stand, ort, text, verwendung)


def prüfen(wurzel, job=None, log=None, *, neu=False, fortsetzen=False):
    fordere((job is None) == (log is None), "Job und Protokoll nur zusammen")
    fordere(not (neu and fortsetzen), "Zwei verschiedene Prüfstände angefordert")
    stand = aktuell() if fortsetzen else bindung((NEU if neu else STAND).read_bytes(), neu=neu)
    kurz = stand["produkt"][:7]
    fordere(kurz == ("3a9e342" if fortsetzen else "c67f555" if neu else "49b8e9a"), "Quellstand")
    mit_hilfe = neu or fortsetzen
    d = w.laden(wurzel, stand)
    basis = d["jahresbelege-" + kurz + ".json"]
    bericht = lesen(basis)
    erhaltung = lesen(d["erhaltung-" + kurz + ".json"])
    inventar = None
    if not mit_hilfe:
        texte = lesen(d["swifttexte-49b8e9a.json"])
        fordere(texte["stand"] == stand["produkt"] and texte["schema"] ==
                stand["quellen"]["produkt/vertraege/v1/belegstatus.schema.json"], "Swift-Textinventar")
        inventar = texte["zeilenSHA256"]
    fordere(stand["produkt"] == erhaltung["commit"]
            and stand["baum"] == erhaltung["baum"] and erhaltung["integrationBlocked"] is True
            and erhaltung["identitäten"]["inventarSha256"] == stand["inventar"]
            and erhaltung["identitäten"]["gruppen"]["packages"] == stand["pakete"],
            "Kandidat, Inventar oder Schema weicht ab")
    test = d[TEST].decode()
    for methode, _, _ in verfahren(stand).values():
        fordere(test.count("@Test func " + methode + "() throws {") == 1, "Fehlender öffentlicher Test")
    fälle = w.gruppen(bericht, lesen(d[bericht["verzeichnis"]]), d[INHALT].decode(), test, stand)
    zeit = bericht["zeitfälle"]
    fordere(zeit["prüfung"] == "JahresmappeTests." + VERFAHREN["termin"][0]
            and zeit["gesamt"] == 1488 and zeit["gerätelauf"] is False
            and all(zeit[k] == 496 for k in ("vorTermin", "abTermin", "uhrUnklar"))
            and all(g["zeitfälle"] == {"vorTermin": 4, "abTermin": 4, "uhrUnklar": 4}
                    for g in fälle.values()), "Zeitfälle")
    if job is not None:
        messung(stand, fälle, job, log)
    schema = lesen(d["belegstatus.schema.json"])
    Draft202012Validator.check_schema(schema)
    validiere = Draft202012Validator(schema, format_checker=FormatChecker())
    liste = list(regeln(stand, d, fälle))
    werte = list(protokollzeilen(stand, d, liste))
    for wert in werte:
        validiere.validate(wert)
    anzahl = Counter(wert["ergebnis"] for wert in werte)
    je_test = Counter(wert["geltungsbereich"]["pruefsatz"] for wert in werte if wert["ergebnis"] == "passed")
    fordere(len(liste) == len({r[1] for r in liste}) == 278
            and anzahl == ({"passed": 2328, "open": 834} if mit_hilfe else {"passed": 1832, "open": 838})
            and len({w["geltungsbereich"]["ziel"] for w in werte}) == len(werte), "Status fehlt")
    stellen = len(liste)
    zusatz = []
    if fortsetzen:
        from fortsetzung import ergaenzen
        zusatz = ergaenzen(stand, d)
        for eintrag in zusatz:
            validiere.validate(eintrag)
        werte.extend(zusatz)
        stellen = len({b["geltungsbereich"]["ziel"].split(" · ", 1)[0] for b in werte})
        anzahl.update(e["ergebnis"] for e in zusatz)
        je_test.update(e["geltungsbereich"]["pruefsatz"] for e in zusatz if e["ergebnis"] == "passed")
        fordere(anzahl == {"passed": 2356, "open": 918} and stellen == 306
                and len({b["geltungsbereich"]["ziel"] for b in werte}) == len(werte),
                "Fehlende oder doppelte Belegstellen im Verlauf")
    zeilen = b"".join(daten(wert) + b"\n" for wert in werte)
    index = dict(produkt=stand["produkt"], lauf=stand["job"]["html_url"], quellstand=stand["quellstand"],
                 protokollErneutGeprüft=job is not None, unabhängig=False, freigabe=False,
                 schemaSHA256=sha(d["belegstatus.schema.json"]), swiftInventar=inventar,
                 zeilenSHA256=sha(zeilen), berichtSHA256=sha(basis), belegstatus=anzahl,
                 belegstellen=stellen, regeltestsJePrüfsatz=je_test,
                 verfahren={art: dict(methode=m, verläufeJeZuordnung=n, einheit=e)
                            for art, (m, n, e) in verfahren(stand).items()},
                 aufträge=64, zuordnungen=len(fälle), wahlurteile=bericht["messwerte"],
                 hilfewortlautOffen=[] if mit_hilfe else list(HILFEN), verwendungenOffen=list(VERWENDUNG),
                 ausschlüsse=w.AUSSCHLUSS)
    if fortsetzen:
        index["fortsetzungen"] = {
            "stellen": stellen - len(liste),
            "verwendungenOffen": sum(e["ergebnis"] == "open" for e in zusatz),
            "regeltests": dict(Counter(e["geltungsbereich"]["pruefsatz"]
                                      for e in zusatz if e["ergebnis"] == "passed")),
            "hinweis": "Ein synthetischer Testverlauf kann mehrere Textstellen betreffen. "
                       "Die Zählung der Stellen misst weder Kinder noch unabhängige Versuche."
        }
    return index, zeilen


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--stand", choices=["49b8e9a", "c67f555", "3a9e342"], default="49b8e9a")
    parser.add_argument("--wurzel", type=Path, help="Projektkopie mit gebundenen Quellen")
    parser.add_argument("--job", type=Path, help="Öffentliche Jobmetadaten als JSON")
    parser.add_argument("--protokoll", type=Path, help="Vollständiges Protokoll des Paketjobs")
    parser.add_argument("--zeilen", action="store_true", help="Status nach Belegschema v1")
    args = parser.parse_args()
    index, zeilen = prüfen(args.wurzel or HIER.parents[3], lesen(args.job.read_bytes()) if args.job else None,
                           args.protokoll.read_bytes() if args.protokoll else None, neu=args.stand == "c67f555",
                           fortsetzen=args.stand == "3a9e342")
    sys.stdout.buffer.write(zeilen if args.zeilen else daten(index) + b"\n")


if __name__ == "__main__":
    try:
        main()
    except (SchemaError, ValidationError):
        sys.exit("Abgleich gesperrt. Fehler im Belegschema.")
    except (ValueError, KeyError, IndexError, TypeError, OSError) as fehler:
        sys.exit("Abgleich gesperrt. " + str(fehler))
