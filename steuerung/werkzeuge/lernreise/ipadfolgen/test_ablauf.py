import json
import re
from pathlib import Path
import unittest

from ablauf import Beobachtung, KLASSE, WEGE

FILTER = "testTageszielEigeneAntwortUndFreiwilligeWiederholung"
BILD = "testWeiterBildwahlNurImPassendenKantonNachNeustart"


def grenze(name, status, klasse=KLASSE):
    return f"Test Case '-[{klasse} {name}]' {status}."


class AblaufTests(unittest.TestCase):
    def setUp(self):
        self.x = Beobachtung()
        self.x.lesen(grenze(FILTER, "started"))
        self.x.lesen('    t =    13.29s Tap "tag-wiederholen" Switch')

    def test_suche_nach_taste(self):
        for i in range(12):
            self.x.lesen(f"t = {14+i}.00s Press Target Application x, then drag to y")
        self.x.lesen('t = 26.03s Checking existence of \x60"tag-leer" Any\x60')
        self.x.lesen('t = 26.305s Find the "tag-leer" Any')
        self.assertEqual(self.x.lesen(grenze(FILTER, "failed")),
                         dict(methode=FILTER, taste="tag-wiederholen", letzteSuche="tag-leer",
                              suchvorgänge=2, wischversuche=12, abstandMS=13015))
        self.assertIsNone(self.x.bericht())

    def test_kein_ergebnis_fuer_erfolg_oder_auslassen(self):
        for status in ("passed", "skipped"):
            self.setUp()
            self.assertIsNone(self.x.lesen(grenze(FILTER, status)))
            self.assertIsNone(self.x.bericht())

    def test_abbruch_wird_keinem_anderen_fall_zugerechnet(self):
        self.assertIsNone(self.x.lesen(grenze(BILD, "started")))
        self.assertIsNone(self.x.bericht())
        self.x.lesen('t = 0.2s Tap "bildweg-hilfe" Button')
        self.assertIsNone(self.x.lesen(grenze(FILTER, "failed")))

    def test_keine_eingabewerte_oder_fremden_kennungen(self):
        for s in ('Type "Privat"', 'Find the "Privat" TextField', 'Tap "Privat" Button',
                  'Checking existence of "bildweg-hinweis" Any', 'Find the "tag-leer-Privat" Any'):
            self.x.lesen("t = 15.00s " + s)
        self.assertIsNone(self.x.bericht())
        self.x.lesen('t = 18s Find the "tag-leer" Any mit Privat')
        text = json.dumps(self.x.lesen(grenze(FILTER, "failed")))
        self.assertNotIn("Privat", text)
        self.assertNotIn("bildweg", text)
        self.assertIn("tag-leer", text)

    def test_zeiten_werden_nicht_ueber_neustart_vermischt(self):
        self.x.lesen('t = 0s Find the "tag-leer" Any')
        z = self.x.bericht()
        self.assertIsNone(z["taste"])
        self.assertIsNone(z["abstandMS"])
        self.assertEqual(z["letzteSuche"], "tag-leer")

    def test_fremde_suite_oder_unbekannter_fall(self):
        for n, k in ((FILTER, "ChnobelUITests.AndereTests"), ("testFremd", KLASSE)):
            self.x.lesen(grenze(n, "started", k))
            self.x.lesen('t = 1s Tap "tag-wiederholen" Button')
            self.assertIsNone(self.x.lesen(grenze(n, "failed", k)))

    def wortfrist(self, karten):
        # Beide Zustände teilen dieselbe barrierefreie Gruppe. Der unbekannte
        # Termin darf die Kennung nicht verlieren oder ein Datum vortäuschen.
        text = " ".join(karten.split())
        self.assertEqual(text.count('"wort-termin"'), 1)
        self.assertEqual(text.count('Sprachfrist(kennung: "wort-termin") { jetzt in '
                                    'journal.worttermin(s, richtung, jetzt: jetzt) }'), 1)
        self.assertEqual(text.count("struct Sprachfrist: View {"), 1)
        frist = karten.split("struct Sprachfrist: View {")[1].split("\n}")[0]
        self.assertEqual(frist.count(".accessibilityIdentifier("), 1)
        self.assertEqual(frist.count("?? unklar"), 1)
        kurz = " ".join(frist.split())
        for stelle in [
                'var unklar = "Der Zeitpunkt für die Wiederholung ist offen."',
                'let jetzt = Int64(Date().timeIntervalSince1970) let wert = termin(jetzt)',
                'let ab: Int64? = wert.flatMap { $0.ab > jetzt ? $0.ab : nil }',
                'VStack(alignment: .leading, spacing: 4) { '
                'Text(wert?.ansage(jetzt: jetzt, kalender: kalender) ?? unklar) '
                'if let ab { Text("Erneut ab " + Date(timeIntervalSince1970: TimeInterval(ab)) '
                '.formatted(date: .abbreviated, time: .standard)).font(.callout) } } '
                '.accessibilityElement(children: .combine) .accessibilityIdentifier(kennung)']:
            self.assertEqual(kurz.count(stelle), 1, stelle)

    def test_wortfrist_bei_falscher_kennung_oder_zeit_nicht_bestaetigen(self):
        karten = Path("produkt/App/Chnobel/Views/WortkartenView.swift").read_text(encoding="utf-8")
        self.wortfrist(karten)
        for alt, neu in [
                ('kennung: "wort-termin"', 'kennung: "wort-text"'),
                ('.accessibilityIdentifier(kennung)', '.accessibilityIdentifier("termin")'),
                ('.accessibilityIdentifier(kennung)', '.accessibilityIdentifier(kennung)' * 2),
                ('children: .combine', 'children: .ignore'),
                ('jetzt: jetzt, kalender: kalender', 'jetzt: 0, kalender: kalender'),
                ('journal.worttermin(s, richtung', 'journal.worttermin(s, .schreiben'),
                ('?? unklar', '?? ""'),
                ('Zeitpunkt für die Wiederholung ist offen', 'Zeitpunkt steht fest'),
                ('$0.ab > jetzt', '$0.ab < jetzt'),
                ('if let ab {', 'if let ab = wert?.ab {')]:
            self.assertIn(alt, karten)
            with self.subTest(alt=alt), self.assertRaises(AssertionError):
                self.wortfrist(karten.replace(alt, neu, 1))

    def test_alle_vierzehn_methoden_und_kennungen(self):
        p = Path("produkt/App")
        tests = (p / "ChnobelUITests/LernmaterialUITests.swift").read_text(encoding="utf-8")
        ansichten = [f.read_text(encoding="utf-8") for f in (p / "Chnobel/Views").glob("*.swift")]
        self.assertEqual(len(WEGE), 14)
        for name, werte in WEGE.items():
            start = "func " + name + "()"
            self.assertEqual(tests.count(start), 1)
            rumpf = tests.split(start)[1].split("\n    }")[0]
            for wert in werte.split():
                self.assertIn('"' + wert + '"', rumpf, name)
                if wert == "bildweg-wahl-1":
                    muster = r'.accessibilityIdentifier("bildweg-wahl-\(i)")'
                elif wert in ("bruch-blatt-aufgabe", "bruch-blatt-schritt"):
                    muster = '.accessibilityIdentifier(aufgabe ? "bruch-blatt-aufgabe" : "bruch-blatt-schritt")'
                elif wert in ("wort-termin", "wort-eingabe"):
                    karten = (p / "Chnobel/Views/WortkartenView.swift").read_text(encoding="utf-8")
                    if wert == "wort-termin":
                        self.wortfrist(karten)
                    else:
                        self.assertEqual(karten.count('.accessibilityIdentifier("wort-eingabe")'), 1)
                    continue
                elif wert == "lernreise-englisch":
                    muster = 'self == .mathe ? "lernreise-stationen" : "lernreise-" + rawValue'
                    reise = (p / "Chnobel/Views/LernreiseView.swift").read_text(encoding="utf-8")
                    self.assertIn("case deutsch, mathe, englisch,", reise)
                    self.assertIn("angebot(f.name, f.fach.symbol, f.taste,", reise)
                elif wert.startswith(("lernen-", "weiter-")):
                    ende = wert.split("-", 1)[1]
                    muster = f'.accessibilityIdentifier(kennung("{ende}"))'
                else:
                    muster = '.accessibilityIdentifier("' + wert + '")'
                self.assertEqual(sum(x.count(muster) for x in ansichten), 1, wert)

    def test_letzter_strich_bleibt_dem_ersten_entwurf_zugeordnet(self):
        kurz = "testKurzaufgabeLetztenStrichNachVergleichWiederherstellen"
        self.x.lesen(grenze(kurz, "started"))
        self.x.lesen('t = 10.00s Tap "lernen-strich-zurueck" Button')
        self.x.lesen('t = 11.04s Checking existence of `"lernen-strich-vor" Button`')
        self.assertEqual(self.x.bericht()["letzteSuche"], "lernen-strich-vor")
        self.x.lesen('t = 19.75s Tap "weiter-entwurf-oeffnen" Button')
        self.x.lesen('t = 20.02s Find the "weiter-strich-vor" Button')
        self.x.lesen('t = 20.05s Type text "Mein persönlicher Plan"')
        self.assertEqual(self.x.lesen(grenze(kurz, "failed")),
                         dict(methode=kurz, taste="weiter-entwurf-oeffnen",
                              letzteSuche="weiter-strich-vor", suchvorgänge=1,
                              wischversuche=0, abstandMS=300))

    def test_beide_blaetter_auch_bei_leerem_text_einzeln_adressierbar(self):
        p = Path("produkt/App/Chnobel/Views")
        lern = (p / "LernmaterialView.swift").read_text(encoding="utf-8")
        heft = (p / "PruefheftView.swift").read_text(encoding="utf-8")
        vergleich = heft.split("private struct Freiarbeit: View")[1].split("private var lösung: some View")[1]
        vergleich = vergleich.split("if blatt.wechsel {")[0]
        for name, rolle in (("notiz", "ersteIdee"), ("zweiterWeg", "weitereIdee")):
            self.assertEqual(vergleich.count(
                f"Lernentwurf(notiz: ${name}, mitSchreibknopf: false, abschnitt: .{rolle})"), 1)
        self.assertNotIn("if !notiz", vergleich)
        self.assertNotIn("notiz.hatInhalt", vergleich)
        self.assertIn("private var folge: Bool { abschnitt == .weitereIdee }", lern)
        self.assertEqual(lern.count('''private func kennung(_ name: String) -> String {
        if wahlaufgabe { return "wahl-" + name }
        if anschluss { return (folge ? "aussage-zweit-" : "aussage-") + name }
        return (folge ? "weiter-" : "lernen-") + name
    }'''), 1)
        self.assertEqual(lern.count("var wahlaufgabe = false"), 1)
        self.assertEqual(lern.count("wahlaufgabe: true"), 1)
        self.assertEqual(" ".join(lern.split()).count(
            "Lernentwurf(notiz: entwurf, mitSchreibknopf: false, tastatur: $schreibt, wahlaufgabe: true)"), 1)
        self.assertEqual(lern.count('.accessibilityIdentifier("wahl-antwort-\\(i)")'), 1)
        for zweit, fokus, rolle in (("false", "tippt", "ersteIdee"), ("true", "ändert", "weitereIdee")):
            start = f"Lernentwurf(notiz: entwurf(zweit: {zweit}), mitSchreibknopf: false, tastatur: ${fokus},"
            ende = f"abschnitt: .{rolle}, anschluss: true)"
            self.assertEqual(" ".join(lern.split()).count(start + " " + ende), 1)
        for ende in ("entwurf-oeffnen", "entwurf", "entwurf-fertig", "skizze", "striche",
                     "leeren", "strich-zurueck", "strich-vor"):
            self.assertEqual(lern.count(
                f'.accessibilityIdentifier(kennung("{ende}"))'), 1)

    def test_uebernahme_nur_mit_schreibrahmen_und_aktivem_profil(self):
        p = Path("produkt/App/Chnobel/Views")
        lern = (p / "LernmaterialView.swift").read_text(encoding="utf-8")
        reise = (p / "LernreiseView.swift").read_text(encoding="utf-8")
        self.assertEqual(lern.count("if !anschluss && mitSchreibknopf && schreibrahmen != nil && !notiz.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {"), 1)
        self.assertIn("Schreibknopf(text: notiz.text,", lern)
        self.assertIn("Schreibrahmen(kanton: heft.kanton, klasse: heft.stufe, profil: profil)", reise)
        for name in ("medienlabor", "zielwege"):
            teil = reise.split(f".sheet(isPresented: ${name})")[1].split(".sheet(")[0]
            self.assertIn(r".environment(\.schreibrahmen, schreibrahmen)", teil)

    def test_wortrunde_ohne_freie_werte_im_bericht(self):
        ziel = "testWortrundeNurGefilterteKarteSchreibstelleUndRueckweg"
        self.x.lesen(grenze(ziel, "started"))
        self.x.lesen('t = 9.00s Tap "wort-runde-start" Button')
        self.x.lesen('t = 13.01s Find the "wort-termin" Any')
        self.x.lesen('t = 13.42s Find the "Eigener Text" TextView')
        self.x.lesen('t = 14.71s Find the "wort-runde-wert-meinwort" Any')
        self.assertEqual(self.x.lesen(grenze(ziel, "failed")),
                         dict(methode=ziel, taste="wort-runde-start",
                              letzteSuche="wort-termin", suchvorgänge=1,
                              wischversuche=0, abstandMS=5710))

    def test_auswahl_und_kurzfrage_getrennt_von_eingaben(self):
        ziel = "testKurzantwortBleibtNachNeustartImRueckblickGetrennt"
        self.x.lesen(grenze(ziel, "started"))
        self.x.lesen('t = 5.00s Tap "tag-kurz" Button')
        self.x.lesen('t = 7.50s Find the "frei-start" Any')
        self.assertEqual(self.x.bericht()["letzteSuche"], "frei-start")
        self.x.lesen('t = 8.00s Tap "frei-start" Button')
        self.x.lesen('t = 8.20s Find the "frei-antwort" Any')
        self.x.lesen('t = 8.30s Type text "5"')
        self.assertEqual(self.x.lesen(grenze(ziel, "failed")),
                         dict(methode=ziel, taste="frei-start", letzteSuche="frei-antwort",
                              suchvorgänge=1, wischversuche=0, abstandMS=300))


class Kurzantworten(unittest.TestCase):
    """Gegenprobe zum öffentlichen Aufgabentext und zu den Eingaben des UI-Tests.

    Die Prüfung findet verwechselte Sollwerte vor dem Simulatorlauf.
    Sie liest nur feste Testdaten. Sichtbarkeit und Bedienung prüft Xcode.
    """

    @classmethod
    def setUpClass(cls):
        def lesen(name):
            return Path(name).read_text(encoding="utf-8")

        cls.tests = lesen("produkt/App/ChnobelUITests/LernmaterialUITests.swift")
        cls.daten = json.loads(lesen("produkt/inhalte/lernreise/freifragen-v1.json"))
        swift = lesen("produkt/Packages/Sources/TaskEngine/Freitextinhalt.swift")
        cls.inhalt = json.loads(swift.split('#"""', 1)[1].split('"""#', 1)[0])
        cls.gegenprobe = json.loads(lesen("steuerung/werkzeuge/lernreise/freiantworten-v1.json"))

    def abgleich(self, methode, abschnitt, lösung, quelle=None):
        code = self.tests if quelle is None else quelle
        start = "func " + methode + "() {"
        self.assertEqual(code.count(start), 1)
        rumpf = code.split(start)[1].split("\n    }", 1)[0]
        einträge = [d for d in self.daten if d["abschnitt"] == abschnitt]
        self.assertEqual(len(einträge), 1)
        d = einträge[0]
        self.assertEqual(d["passend"], [lösung])
        self.assertEqual([e["wahl"] for e in self.gegenprobe
                          if (e["frage"], e["format"]) == (d["frage"], d["format"])], [lösung])
        werte = re.findall(r'^\s*eingeben\("frei-antwort", "([^"]+)", app\)$', rumpf, re.MULTILINE)
        self.assertEqual(len(werte), rumpf.count('eingeben("frei-antwort"'))
        self.assertTrue(werte)
        return rumpf, d, werte

    def billette(self, code):
        rumpf, d, werte = self.abgleich(FILTER, "mathematik-1-paare-zusatz", str(6 - 5), code)
        self.assertIn("6 Kinder", d["frage"])
        self.assertIn("5 Billette", d["frage"])
        self.assertEqual(werte, d["passend"])
        self.assertIn('warteAufText("frei-frage", "5 Billette", app)', rumpf)
        self.assertIn('let grund = "Deine erste gewertete Antwort in der Kurzaufgabe passte. ', rumpf)
        self.assertIn('XCTAssertEqual(finde("tag-grund", app).label, grund)', rumpf)
        self.assertNotIn('contains("erster Eintrag")', rumpf)

    def test_billettzahl_und_fruehere_verwechslung(self):
        self.assertEqual(self.inhalt, self.daten)
        self.assertEqual(len(self.inhalt), 147)
        self.billette(self.tests)
        for alt, neu in [('eingeben("frei-antwort", "1", app)', 'eingeben("frei-antwort", "5", app)'),
                         ('XCTAssertEqual(finde("tag-grund", app).label, grund)',
                          'XCTAssertTrue(finde("tag-grund", app).label.contains("erster Eintrag"))')]:
            with self.subTest(muster=alt), self.assertRaises(AssertionError):
                self.billette(self.tests.replace(alt, neu))

    def test_lift_korrektur_hat_zwei_verschiedene_befunde(self):
        rumpf, d, werte = self.abgleich("testTageszielLeereFachwahlUndZurueckZumThema",
                                      "ma-1-doppelt", str(10 - 4))
        self.assertIn("10. Stock", d["frage"])
        self.assertIn("4 Stockwerke nach unten", d["frage"])
        self.assertEqual(werte, ["7", "6"])
        self.assertIn(werte[0], d["abweichend"])
        self.assertIn("Erster Versuch · Der Eintrag passt hier noch nicht.", rumpf)
        self.assertIn("Nach dem Prüfhinweis · Der Eintrag passt zu einer hinterlegten Lösung.", rumpf)
        self.assertIn("erster Eintrag mit Wertung ab", rumpf)

    def test_ganzes_wort_bleibt_ungewertet(self):
        for methode in ("testHausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen",
                        "testHausKurzaufgabeMitFachwechselUndFrischemBlatt"):
            rumpf, d, werte = self.abgleich(methode, "deutsch-1-laute-zusatz", "F")
            self.assertIn("«Fisch» und «Feder»", d["frage"])
            self.assertEqual(werte, ["Fisch"])
            self.assertNotIn("fisch", [w.lower() for w in d["passend"] + d["abweichend"]])
            self.assertIn("nicht als Fehler", rumpf)
            self.assertLess(rumpf.index('"frei-offen"'), rumpf.index('"frei-selbst"'))
