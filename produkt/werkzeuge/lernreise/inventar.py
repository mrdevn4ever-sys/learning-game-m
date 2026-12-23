#!/usr/bin/env python3
"""Offenes Karteninventar v1, Python 3.10+ und Swift 6.

Aus dem Projekt: python3 produkt/werkzeuge/lernreise/inventar.py [--check | --write | --self-test]
Der Standardlauf vergleicht nur. --write erzeugt den Stand neu, ohne eine Freigabe zu setzen.
"""
import argparse
import copy
import json
import subprocess
import tempfile
from pathlib import Path

ENGINE = Path("produkt/Packages/Sources/TaskEngine")
ZIEL = Path("produkt/inhalte/lernreise/karten-v1.json")

# Das Produkt selbst liefert die sichtbaren Inhalte und die tatsächliche Kantonsauswahl.
EXPORT = r"""
import Foundation
let karten: [[String: Any]] = ReiseKarten.alle.map { k in
    let orte = Dictionary(uniqueKeysWithValues: Reisekanton.allCases.map {
        ($0.rawValue, $0.fächer(stufe: k.stufe).contains(k.fach))
    })
    return ["id": k.id, "fach": k.fach.rawValue, "stufe": k.stufe, "frage": k.frage,
            "antworten": k.antworten, "richtig": k.richtig, "tipp": k.tipp,
            "grund": k.grund, "angeboten": orte]
}
FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: karten))
"""

# Beschreibt die Aufgabe, keine Diagnose. Die Schlüssel bilden zugleich das feste Inventar.
ZIELE = {
    "deutsch-1-reim-v1": "Ein Reimwort wählen",
    "deutsch-1-silben-v1": "Ein zweisilbiges Wort finden",
    "deutsch-1-spur-v1": "Eine Figur ihrer Tätigkeit zuordnen",
    "deutsch-2-mehrzahl-v1": "Die Mehrzahl ergänzen",
    "deutsch-2-ablauf-v1": "Die erste Handlung ermitteln",
    "deutsch-2-frage-v1": "Das Satzzeichen einer Frage wählen",
    "deutsch-3-verb-v1": "Das Verb bestimmen",
    "deutsch-3-wortbau-v1": "Ein zusammengesetztes Wort bilden",
    "deutsch-3-perspektive-v1": "Die Erzählperspektive erkennen",
    "deutsch-4-zeit-v1": "Das Präteritum erkennen",
    "deutsch-4-hinweis-v1": "Aus Textspuren auf ein Ereignis schliessen",
    "deutsch-4-synonym-v1": "Ein Wort aus dem Zusammenhang deuten",
    "deutsch-5-bezug-v1": "Den Bezug eines Pronomens finden",
    "deutsch-5-komma-v1": "Die Kommagrenze erkennen",
    "deutsch-5-vergleich-v1": "Einen sprachlichen Vergleich erkennen",
    "deutsch-6-indirekt-v1": "Eine verneinte Pflicht deuten",
    "deutsch-6-sicht-v1": "Beobachtung von Vermutung trennen",
    "deutsch-6-argument-v1": "Einen Vorschlag mit einem Grund verbinden",
    "englisch-3-farbe-v1": "Einen Farbauftrag verstehen",
    "englisch-3-tiere-v1": "Ein Tier im Satz identifizieren",
    "englisch-3-gruss-v1": "Einen Morgengruss wählen",
    "englisch-4-lage-v1": "Eine Ortsangabe verstehen",
    "englisch-4-zahl-v1": "Ein Zahlwort zuordnen",
    "englisch-4-wunsch-v1": "Eine passende Bitte auswählen",
    "englisch-5-uhr-v1": "Eine Uhrzeit übertragen",
    "englisch-5-weg-v1": "Einer Weganweisung folgen",
    "englisch-5-vergleich-v1": "Einen Vergleich deuten",
    "englisch-6-ausnahme-v1": "Eine Ausnahme verstehen",
    "englisch-6-einladung-v1": "Zwei Teilaufträge unterscheiden",
    "englisch-6-zeitfolge-v1": "Die zeitliche Reihenfolge erschliessen",
    "franzoesisch-3-gruss-v1": "Eine Begrüssung auswählen",
    "franzoesisch-3-farbe-v1": "Eine Farbangabe verstehen",
    "franzoesisch-3-familie-v1": "Ein Familienmitglied identifizieren",
    "franzoesisch-4-ort-v1": "Eine Ortsangabe deuten",
    "franzoesisch-4-snack-v1": "Einen Essenswunsch zuordnen",
    "franzoesisch-4-monat-v1": "Einen Monat erkennen",
    "franzoesisch-5-einladung-v1": "Tag und Uhrzeit einer Einladung verbinden",
    "franzoesisch-5-weg-v1": "Einen Weg in zwei Teilen deuten",
    "franzoesisch-5-menge-v1": "Eine Platzanzahl verstehen",
    "franzoesisch-6-verneinung-v1": "Eine zeitlich begrenzte Verneinung deuten",
    "franzoesisch-6-folge-v1": "Die frühere Handlung bestimmen",
    "franzoesisch-6-verschoben-v1": "Eine Terminverschiebung verstehen",
    "nmg-1-tier-v1": "Einen Vogel am Merkmal erkennen",
    "nmg-1-pflanze-v1": "Einen Pflanzenteil zuordnen",
    "nmg-1-sinn-v1": "Ein Sinnesorgan zuordnen",
    "nmg-2-wasser-v1": "Eine Zustandsänderung erkennen",
    "nmg-2-jahr-v1": "Den Jahreswechsel einordnen",
    "nmg-2-karte-v1": "Ein Planzeichen deuten",
    "nmg-3-schatten-v1": "Die Lage eines Schattens bestimmen",
    "nmg-3-beruf-v1": "Eine berufliche Tätigkeit zuordnen",
    "nmg-3-zeit-v1": "Ein frühes Wachstumsstadium erkennen",
    "nmg-4-vergleich-v1": "Eine veränderte Bedingung finden",
    "nmg-4-gemeinde-v1": "Verschiedene Bedürfnisse einbeziehen",
    "nmg-4-richtung-v1": "Eine Kartenrichtung bestimmen",
    "nmg-5-versuch-v1": "Ein Gegenbeispiel zum Schwimmen und Sinken deuten",
    "nmg-5-arbeit-v1": "Einen Produktionsschritt zuordnen",
    "nmg-5-quellen-v1": "Eine zeitgenössische Quelle erkennen",
    "nmg-6-daten-v1": "Wetter und Klima unterscheiden",
    "nmg-6-versuchgrenze-v1": "Störfaktoren im Versuch erkennen",
    "nmg-6-mitreden-v1": "Eine Beteiligungsform auswählen",
    "informatik-1-muster-v1": "Eine Farbfolge fortsetzen",
    "informatik-1-ablauf-v1": "Die Endposition ermitteln",
    "informatik-1-sortieren-v1": "Nach einem Merkmal gruppieren",
    "informatik-2-zeichen-v1": "Eine Zeichenfolge entschlüsseln",
    "informatik-2-folge-v1": "Eine Schrittfolge auswerten",
    "informatik-2-medium-v1": "Ein Medium für Klang wählen",
    "informatik-3-schleife-v1": "Eine Befehlsgruppe wiederholen",
    "informatik-3-filter-v1": "Zwei Filterbedingungen anwenden",
    "informatik-3-quelle-v1": "Eine Meinung erkennen",
    "informatik-4-verzweigung-v1": "Einen Bedingungszweig auswerten",
    "informatik-4-daten-v1": "Nötige Daten auswählen",
    "informatik-4-pixel-v1": "Die Anzahl Bildpunkte bestimmen",
    "informatik-5-testfall-v1": "Einen unterscheidenden Testfall wählen",
    "informatik-5-beleg-v1": "Einen überprüfbaren Beleg erkennen",
    "informatik-5-fehler-v1": "Einen überzähligen Schritt entdecken",
    "informatik-6-bedingung-v1": "Offene Grenzen beachten",
    "informatik-6-schleifen-v1": "Verschachtelte Wiederholungen zählen",
    "informatik-6-ausschnitt-v1": "Die Aussagegrenze eines Ausschnitts erkennen",
    "musik-1-klang-v1": "Einen ausklingenden Ton beschreiben",
    "musik-1-pause-v1": "Die Bedeutung einer Pause erkennen",
    "musik-1-paar-v1": "Klang und Pause zählen",
    "musik-2-tempo-v1": "Eine Tempoänderung erkennen",
    "musik-2-saite-v1": "Ein Saiteninstrument zuordnen",
    "musik-2-echo-v1": "Eine Folge von Tondauern vergleichen",
    "musik-3-melodie-v1": "Die Melodierichtung bestimmen",
    "musik-3-lautstaerke-v1": "Lautstärke von Tonhöhe unterscheiden",
    "musik-3-form-v1": "Die Wiederkehr eines Teils erkennen",
    "musik-4-puls-v1": "Freie Schläge im Takt bestimmen",
    "musik-4-kanon-v1": "Versetzte Stimmeinsätze erkennen",
    "musik-4-rhythmus-v1": "Dauern im Verhältnis vergleichen",
    "musik-5-werte-v1": "Notenwerte in Beziehung setzen",
    "musik-5-gruppe-v1": "Betonungsmuster erkennen",
    "musik-5-begriffe-v1": "Eine dynamische Anweisung deuten",
    "musik-6-tempozahl-v1": "Tempo in Zeitabstände umrechnen",
    "musik-6-aufnahme-v1": "Aufnahme und eigene Ausführung unterscheiden",
    "musik-6-variation-v1": "Einen Wechsel der Klangfarbe erkennen",
    "gestalten-1-linie-v1": "Eine gebogene Linie erkennen",
    "gestalten-1-hell-v1": "Einen Helligkeitsunterschied wählen",
    "gestalten-1-form-v1": "Die Ecken einer Form zählen",
    "gestalten-2-spur-v1": "Werkzeug und Abdruck verbinden",
    "gestalten-2-mischung-v1": "Eine aufgehellte Farbe erkennen",
    "gestalten-2-bildteil-v1": "Eine Position im Bild bestimmen",
    "gestalten-3-davor-v1": "Räumliche Überdeckung deuten",
    "gestalten-3-muster-v1": "Ein Bildmuster fortsetzen",
    "gestalten-3-flaeche-v1": "Eine Collage beschreiben",
    "gestalten-4-sicht-v1": "Eine Aufsicht erkennen",
    "gestalten-4-kontrast-v1": "Einen Hell-Dunkel-Kontrast vergleichen",
    "gestalten-4-kriterium-v1": "Eine Formvorgabe prüfen",
    "gestalten-5-ausschnitt-v1": "Die Grenze eines Bildausschnitts erkennen",
    "gestalten-5-tiefe-v1": "Die Wirkung der Entfernung deuten",
    "gestalten-5-druck-v1": "Eine Druckform spiegeln",
    "gestalten-6-perspektive-v1": "Den Fluchtpunkt erkennen",
    "gestalten-6-beleg-v1": "Ähnlichkeit von Urheberschaft trennen",
    "gestalten-6-entwurf-v1": "Die Lesbarkeit gezielt vergleichen",
    "technik-1-falten-v1": "Eine Faltspur erkennen",
    "technik-1-stoff-v1": "Einen biegsamen Werkstoff wählen",
    "technik-1-rollen-v1": "Ein drehendes Bauteil finden",
    "technik-2-verbinden-v1": "Eine lösbare Verbindung wählen",
    "technik-2-faden-v1": "Ein Streifenmuster ergänzen",
    "technik-2-plan-v1": "Eine Entwurfsphase erkennen",
    "technik-3-weben-v1": "Einen Webrhythmus fortsetzen",
    "technik-3-messen-v1": "Bandlängen vergleichbar machen",
    "technik-3-modell-v1": "Die Aussagegrenze eines Modells erkennen",
    "technik-4-schnitt-v1": "Eine Nahtzugabe berechnen",
    "technik-4-vergleich-v1": "Vergleichsbedingungen für Brücken wählen",
    "technik-4-bewegung-v1": "Die Drehrichtung eines Zahnrads bestimmen",
    "technik-5-muster-v1": "Den Stoffbedarf planen",
    "technik-5-protokoll-v1": "Eine Planänderung erkennen",
    "technik-5-massstab-v1": "Eine Modelllänge umrechnen",
    "technik-6-verbrauch-v1": "Einen Materialrest bestimmen",
    "technik-6-nachweis-v1": "Arbeitsschritte als Beleg wählen",
    "technik-6-test-v1": "Einen fairen Rollversuch planen",
    "sport-1-folge-v1": "Den Beginn einer Bewegung erkennen",
    "sport-1-richtung-v1": "Die Bewegungsrichtung deuten",
    "sport-1-punkte-v1": "Treffer zählen",
    "sport-2-wechsel-v1": "Den Wechsel der Reihe beachten",
    "sport-2-signal-v1": "Ein Spielsignal zuordnen",
    "sport-2-muster-v1": "Eine Tanzfolge ordnen",
    "sport-3-staffel-v1": "Eine Staffelreihenfolge deuten",
    "sport-3-bogen-v1": "Eine Laufstrecke nachvollziehen",
    "sport-3-spielregel-v1": "Eine Punkteregel anwenden",
    "sport-4-zeit-v1": "Laufzeiten vergleichen",
    "sport-4-choreo-v1": "Eine Endposition im Tanz ermitteln",
    "sport-4-beobachtung-v1": "Eine Selbstauskunft erkennen",
    "sport-5-taktik-v1": "Eine Anspielstation wählen",
    "sport-5-orientierung-v1": "Eine Bewegungsrichtung bestimmen",
    "sport-5-rhythmus-v1": "Wiederholte Tanzmuster zählen",
    "sport-6-vergleich-v1": "Vergleichbare Laufstrecken finden",
    "sport-6-teilung-v1": "Markierungen auf Zonen verteilen",
    "sport-6-plan-v1": "Plan und Bewegung trennen",
    "bne-1-teilen-v1": "Eine gleiche Aufteilung erkennen",
    "bne-1-nochmal-v1": "Einen wiederverwendbaren Gegenstand wählen",
    "bne-1-reden-v1": "Zuhören als Gesprächsbeitrag erkennen",
    "bne-2-papier-v1": "Papier erneut nutzen",
    "bne-2-wunsch-v1": "Ein genanntes Bedürfnis identifizieren",
    "bne-2-tausch-v1": "Eine Ausleihmöglichkeit finden",
    "bne-3-verpackung-v1": "Verpackungsmengen vergleichen",
    "bne-3-platz-v1": "Zwei Wünsche im Raum berücksichtigen",
    "bne-3-wasser-v1": "Eine Verbrauchsänderung bestimmen",
    "bne-4-teilenfair-v1": "Eine gleich lange Nutzung planen",
    "bne-4-reparatur-v1": "Eine Reparaturmöglichkeit wählen",
    "bne-4-wege-v1": "Die Grenze einer Zählung beachten",
    "bne-5-verteilung-v1": "Zwei Standortanforderungen verbinden",
    "bne-5-vergleich-v1": "Papierabfall pro Kind vergleichen",
    "bne-5-zweck-v1": "Den Zweck eines Vorschlags erkennen",
    "bne-6-konflikt-v1": "Vor- und Nachteile abwägen",
    "bne-6-stimmen-v1": "Die Reichweite einer Befragung einschätzen",
    "bne-6-zukunft-v1": "Messwert und Zukunftsprognose unterscheiden",
}

GRENZEN = {
    "deutsch": "Keine Aussage über selbstständiges Lesen oder freies Schreiben.",
    "englisch": "Keine Aussage über Hörverstehen, freie Sprachmittlung oder Aussprache.",
    "franzoesisch": "Keine Aussage über Hörverstehen, freie Sprachmittlung oder Aussprache.",
    "nmg": "Keine Beobachtung einer eigenen Untersuchung oder einer revidierten Vermutung.",
    "informatik": "Keine Beobachtung eigener Programme oder selbstständiger Quellenprüfung.",
    "musik": "Keine Messung von Gehör, Rhythmus oder eigener Aufführung.",
    "gestalten": "Keine Aussage über Gestaltungspraxis, Kreativität oder Urheberschaft.",
    "technik": "Keine Aussage über Werkzeugführung, Herstellung oder Belastbarkeit.",
    "sport": "Keine Beobachtung einer Bewegung oder der sportlichen Leistung.",
    "bne": "Keine Aussage über persönliche Haltung, Kooperation oder eigenes Handeln.",
}


def export(root):
    with tempfile.TemporaryDirectory(prefix="chnobel-karten-") as temp:
        main = Path(temp) / "main.swift"
        main.write_text(EXPORT, encoding="utf-8")
        engine = root / ENGINE
        exe = Path(temp) / "export"
        subprocess.run(["swiftc", "-swift-version", "6", engine / "Reisekarte.swift",
                        engine / "ReiseKarten.swift", main, "-o", exe], check=True)
        return json.loads(subprocess.check_output([exe]))


def inventar(karten):
    gesehen = set()
    daten = []
    for k in karten:
        key, fach, stufe = k["id"], k["fach"], k["stufe"]
        if key not in ZIELE or not key.startswith(f"{fach}-{stufe}-"):
            raise ValueError(f"Unbekannte oder falsch zugeordnete ID: {key}")
        if key in gesehen:
            raise ValueError(f"Doppelte ID: {key}")
        gesehen.add(key)
        # Unabhängiger Abgleich mit MASTERPROMPT Abschnitt 10, keine Kompetenzzuordnung.
        erwartet = {
            "Luzern": stufe >= {"englisch": 3, "franzoesisch": 5}.get(fach, 1),
            "Bern": stufe >= {"englisch": 5, "franzoesisch": 3}.get(fach, 1),
        }
        if k["angeboten"] != erwartet:
            raise ValueError(f"Falsche Kantonsauswahl: {key}")
        optionen = k["antworten"]
        if len(optionen) != 3 or len(set(optionen)) != 3 or k["richtig"] not in range(3):
            raise ValueError(f"Ungültige Auswahl: {key}")
        daten.append({**k, "richtigeWahl": optionen[k["richtig"]], "lernhandlung": ZIELE[key],
                      "herkunft": "eigen", "lehrplanbezug": "offen", "freigabe": "offen"})
    if len(gesehen) != 168 or gesehen != ZIELE.keys():
        raise ValueError(f"Inventar unvollständig: {sorted(ZIELE.keys() - gesehen)}")
    return {
        "version": 1,
        "umfang": "Feste Auswahlkarten. Generierte Mathematikaufgaben sind separat.",
        "herkunft": {"eigen": {"art": "Eigenentwicklung Chnobel", "quelle": (ENGINE / "ReiseKarten.swift").as_posix(),
                               "rechtepruefung": "offen"}},
        "stufe": "Eigene Klassenempfehlung. Keine bestätigte Lehrplanstufe.",
        "angeboten": "Sichtbarkeit im jeweiligen Profil der Deutschschweiz gemäss App, keine Lehrplanfreigabe.",
        "lehrplan21": {"fachpruefung": "offen", "kompetenzcode": None, "quelle": None, "ausgabe": None},
        "richtig": "Nullbasierter Index in antworten vor dem Mischen.",
        "nachweis": "Nur die bestätigte Wahl in der konkreten Aufgabe. Tipp und Vorlesewunsch werden separat erfasst.",
        "grenzeJeFach": GRENZEN,
        "karten": daten,
    }


def serialisieren(karten):
    # Reihenfolge gehört zur Wiederherstellung. Objektschlüssel sind plattformunabhängig sortiert.
    return (json.dumps(inventar(karten), ensure_ascii=False, sort_keys=True, indent=2) + "\n").encode("utf-8")


def abgleichen(karten, stand):
    if serialisieren(karten) != stand:
        raise ValueError("Kartenstand weicht ab. Änderung und Version prüfen, danach bewusst --write verwenden.")


def selbsttest(karten):
    stand = serialisieren(karten)
    abgleichen(karten, stand)

    def verwirft(probe, grund):
        try:
            abgleichen(probe, stand)
        except ValueError as fehler:
            if grund in str(fehler):
                return
            raise
        raise AssertionError(f"Fehler nicht erkannt: {grund}")

    erste = karten[0]
    verwirft([{**erste, "id": erste["id"] + "-falsch"}, *karten[1:]], "Unbekannte")
    verwirft([erste, *karten], "Doppelte ID")
    verwirft(karten[:-1], "unvollständig")
    verwirft([{**erste, "frage": erste["frage"] + "!"}, *karten[1:]], "weicht ab")
    verwirft([{**erste, "antworten": ["a", "b", "a"]}, *karten[1:]], "Ungültige Auswahl")
    verwirft([{**erste, "richtig": (erste["richtig"] + 1) % 3}, *karten[1:]], "weicht ab")
    for fach in ("englisch", "franzoesisch"):
        for ort in ("Luzern", "Bern"):
            probe = copy.deepcopy(karten)
            k = next(k for k in probe if k["fach"] == fach and k["stufe"] == 3)
            k["angeboten"][ort] = not k["angeboten"][ort]
            verwirft(probe, "Kantonsauswahl")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[3])
    parser.add_argument("--output", type=Path)
    gruppe = parser.add_mutually_exclusive_group()
    for arg in ("--check", "--write", "--self-test"):
        gruppe.add_argument(arg, action="store_true")
    args = parser.parse_args()
    ziel = args.output or args.root / ZIEL
    try:
        karten = export(args.root)
        if args.self_test:
            selbsttest(karten)
            print("10 Gegenproben und unveränderter Kontrollstand bestanden.")
        elif args.write:
            inhalt = serialisieren(karten)
            ziel.parent.mkdir(parents=True, exist_ok=True)
            ziel.write_bytes(inhalt)
            print(f"{len(karten)} Karten geschrieben: {ziel}")
        else:
            abgleichen(karten, ziel.read_bytes())
            print(f"{len(karten)} Karten stimmen mit dem Inventar überein.")
    except (ValueError, OSError, subprocess.CalledProcessError) as fehler:
        parser.exit(1, f"Inventur fehlgeschlagen: {fehler}\n")


if __name__ == "__main__":
    main()
