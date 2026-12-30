"""Statische Quellkontrolle. Keine Ausführung von SwiftUI, Gerätecode oder Dateiexport."""
import argparse
from pathlib import Path
import re
import sys
import unittest


WURZEL = Path(__file__).resolve().parents[4]
ANSICHTEN = ("LernreiseView", "PruefheftView", "ZielwegeView")


def block(text, anfang):
    """Begrenzt die Suche auf den eingerückten Swift-Abschnitt der betreffenden Ansicht."""
    muster = r"(?m)^([ ]*)" + re.escape(anfang) + r"[^\n]*\n[\s\S]*?^\1\}"
    treffer = re.search(muster, text)
    if not treffer:
        raise AssertionError("Abschnitt fehlt " + anfang)
    return " ".join(re.sub(r"//[^\n]*|/\*[\s\S]*?\*/", "", treffer[0]).split())


def folge(text, *erwartet):
    pos = 0
    for wort in erwartet:
        i = text.find(wort, pos)
        if i < 0:
            raise AssertionError(f"Fehlt oder an falscher Stelle im Abschnitt {text[:60]} … {wort}")
        pos = i + len(wort)


def prüfen(reise, heft, ziele, kern, auftrag):
    wahl = block(reise, "@ViewBuilder private var berichtSichern:")
    folge(wahl, "let umfang = Berichtsposten.vorschau(posten, für: ausgewählt)",
          "Jeder gewählte Bereich umfasst alle gespeicherten Einträge dieses Profils aus allen Klassen und beiden Kantonen.",
          "Die Filter bei den Lernzielen gelten nur für die Ansicht.",
          "ForEach(posten) { eintrag in Toggle(isOn: Binding(get: { ausgewählt.contains(eintrag.id) }",
          "if wert { ausgewählt.insert(eintrag.id) } else { ausgewählt.remove(eintrag.id) }",
          "Text(eintrag.id.rawValue)", "if eintrag.id == .sprachen {", "Beim Satzbau enthält die Datei",
          "die Art der Eingabe und die Zahl der geöffneten Hilfen.", "ob Satzteile eingeblendet waren.",
          "Eigene Sätze werden nicht exportiert.", r'Text(eintrag.anzahl == 1 ? "1 Eintrag" : "\(eintrag.anzahl) Einträge")',
          'Button(ausgewählt.count == posten.count ? "Auswahl leeren" : "Alle Bereiche auswählen")',
          r"if ausgewählt.count == posten.count { ausgewählt.removeAll() } else { ausgewählt = Set(posten.map(\.id)) }",
          "lernreise-alle-bereiche", "Für das Sichern ist eine neue Gerätefreigabe nötig.",
          r'Text("\(ausgewählt.count) von \(posten.count) Bereichen ausgewählt")',
          "if let umfang { Text(umfang)", "lernreise-berichtsumfang", "else if !ausgewählt.isEmpty {",
          "Die Auswahl ist nicht mehr aktuell.", 'Button("Bericht sichern") { geschützt(.exportieren) }',
          ".disabled(ausgewählt.isEmpty || umfang == nil)", "lernreise-export")
    folge(block(reise, "private func reiseinhalt("),
          "if let sitzung { if phase == .active && !verdeckt && sitzung.gültig(für: profil) { bericht }")
    folge(block(reise, "private func laden(_ id:"), "ausgewählt.removeAll() posten = []",
          "heft = geladen if sitzung != nil { posten = geladen.berichtsposten }")
    folge(block(reise, "private func geschützt("), "freigabe.gültig(für: profil) else { schliessen(); return }",
          "erwartet = .bereit(heft)", ": .export(ausgewählt)",
          "guard let aufgabe = Buchauftrag(profil: profil, zweck: zweck, sitzung: freigabe) else { return }",
          "let erlaubt = await Gerätecode.erlaubt(zweck, kontext: kontext)",
          "abfrage === kontext, sicherung === aufgabe, phase == .active, ContinuousClock.now < aufgabe.ende",
          'guard erlaubt else { melde("Der Gerätecode wurde nicht bestätigt. Die Lernreise bleibt unverändert.") return }',
          "case .exportieren: guard case .bereit(let stand) = erwartet else { return }",
          "let text = try await Reiseablage.gemeinsam.ausgeben(ort, erwartet: stand, auftrag: aufgabe)",
          "guard sichtbar, abfrage === kontext, phase == .active else { schliessen(); return }",
          "guard let sitzung, sitzung.gültig(für: profil) else { schliessen(); return }",
          "export = Reisedokument(text: text, sitzung: sitzung) exportieren = true")
    # Eine kopierte Frist allein erlaubt nach dem Schliessen des Elternbereichs
    # noch einen Export. Der Puffer muss dieselbe widerrufbare Sitzung behalten.
    folge(block(reise, "private func schliessen()"),
          "exportieren = false export?.schliessen() export = nil", "ende()")
    dokument = block(reise, "private struct Reisedokument: FileDocument")
    folge(dokument, "private let puffer: Berichtsübergabe",
          "init(text: String, sitzung: Buchfreigabe.Sitzung) { puffer = Berichtsübergabe(text: text, sitzung: sitzung) }",
          "func schliessen() { puffer.schliessen() }",
          "throws -> FileWrapper { try puffer.mitDaten { FileWrapper(regularFileWithContents: $0) } }")
    folge(block(auftrag, "public init(text: String, sitzung: Buchfreigabe.Sitzung)"),
          "self.sitzung = sitzung ende = sitzung.ende inhalt = Data(text.utf8)")
    folge(block(auftrag, "public func mitDaten<T>"), "try sperre.withLock {",
          "guard let daten = inhalt, ContinuousClock.now < ende else {",
          "inhalt = nil throw CocoaError(.userCancelled) }",
          "guard let sitzung else { return kopieren(daten) }",
          "do { return try sitzung.verwenden { kopieren(daten) } } catch {",
          "inhalt = nil throw CocoaError(.userCancelled) }")
    folge(reise, ".fileExporter(isPresented: $exportieren, document: export, contentType: .plainText,")
    folge(block(kern, "public static func vorschau("), "guard !teile.isEmpty else { return nil }",
          "guard eintrag.anzahl > 0, gesehen.insert(eintrag.id).inserted else { return nil }",
          "if teile.contains(eintrag.id) { let (neu, überlauf) = summe.addingReportingOverflow(eintrag.anzahl)",
          "guard !überlauf else { return nil } summe = neu", "guard teile.isSubset(of: gesehen) else { return nil }",
          r"Berichtsteil.allCases.filter { teile.contains($0) }.map(\.rawValue)",
          r'summe == 1 ? "1 Eintrag" : "\(summe) Einträge"', r'return "In der Datei · \(umfang)\n" + namen.joined')
    folge(block(kern, "func bericht(teile:"), r"guard !teile.isEmpty, teile.isSubset(of: Set(berichtsposten.map(\.id)))",
          "else { return nil } return formatieren(teile)")
    folge(block(kern, "private func formatieren("), "let teile = auswahl ?? Set(Berichtsteil.allCases)",
          r'Berichtsteil.allCases.filter { teile.contains($0) }.map(\.rawValue).joined(separator: ", ")')
    folge(block(ziele, "struct FamilienzieleView:"), "Die Filter gelten nur für diese Lernzielansicht.",
          "Sie schränken die exportierte Datei nicht ein. Jede Antwort zählt beim Kanton der Abgabe.",
          'Picker("Kanton", selection: $kanton)', 'Picker("Klasse", selection: $klasse)',
          "stand.zielübersicht(kanton: ort, klasse: stufe)", "let liste = zeilen.filter")
    eltern = block(reise, "private var bericht:")
    folge(eltern, "berichtSichern FamilienzieleView(heft: heft)", "Freibericht(heft: heft)", "Jahresbericht(mappe: heft.jahresmappe)")
    folge(eltern, "Bis zu 20 Einträge. Beim Satzbau", "die Art der Eingabe, die Zahl der geöffneten Hilfen",
          "ob Satzteile eingeblendet waren. Eigene Sätze stehen nicht im Heft. Ein Tonstart belegt kein Zuhören.",
          "heft.sprache.einträge.suffix(20).reversed()")
    folge(block(heft, "struct Jahresbericht:"), "letzten 20 begonnenen Versuche.",
          "Wenn du «Jahresaufträge» auswählst, enthält die Datei alle begonnenen Versuche.", "mappe.blätter.suffix(20).reversed()")
    folge(block(heft, "struct Freibericht:"), "let werte = heft.kurzberichte", "Bis zu 20 Einträge",
          "Wenn du «Kurzaufgaben» auswählst, enthält die Datei alle Einträge mit einer Abgabe oder einem eigenen Vergleich.",
          "werte.suffix(20).reversed()")
    for quelle, hinweis in (
        ("atelier.blätter", "Wähle «Lernstationen», um alle gemerkten Blätter zu exportieren."),
        ("deutschjournal.einträge", "Wähle «Lernstationen», um alle abgeschlossenen Deutschpaare zu exportieren."),
        ("ratsbuch.blätter", "Wenn du «Lernstationen» auswählst, enthält die Datei alle Klassenratsrunden."),
        ("zahlenheft.blätter", "Wenn du «Lernstationen» auswählst, enthält die Datei alle begonnenen Zahlenaufgaben."),
        ("mathejournal.einträge", "Wähle «Lernstationen», um alle abgeschlossenen Mathepaare zu exportieren."),
        ("medienmappe.blätter", "Wenn du «Medienlabor» auswählst, enthält die Datei alle begonnenen Kartenrunden."),
    ):
        folge(block(reise, f"if !heft.{quelle}.isEmpty"), "Die letzten 20 ", hinweis, f"heft.{quelle}.suffix(20).reversed()")
    folge(block(kern, "if teile.contains(.sprachen),"), "einschliesslich Satzbau",
          "die Art der Eingabe und die Zahl der geöffneten Hilfen vermerkt.",
          "ob Satzteile eingeblendet waren. Eigene Sätze stehen nicht in der Datei. Ein Tonstart belegt kein Zuhören.",
          "for (index, e) in sprache.einträge.enumerated() {")
    folge(block(kern, "private extension Freiheft.Blatt"),
          "var imKurzbericht: Bool { !abgaben.isEmpty || selbstVerglichen }")
    folge(block(kern, "var kurzberichte:"), r"let erfasst = freiheft.blätter.filter(\.imKurzbericht)",
          "for eintrag in schritte.reversed()", "case .abgeben, .vergleichen:",
          "if let b = offen.removeValue(forKey: id) { neueste.append(b) }",
          "return erfasst.filter { offen[$0.id] != nil } + neueste.reversed()")
    folge(block(kern, "private func formatieren("), "let freie = teile.contains(.kurz) ? kurzberichte : []")
    posten = block(kern, "var berichtsposten:")
    folge(posten, "Berichtsteil.allCases.compactMap { teil in",
          r"case .kurz: freiheft.blätter.lazy.filter(\.imKurzbericht).count", "case .sprachen: sprache.einträge.count",
          "case .jahr: jahresmappe.blätter.count case .kapitel:", "return n > 0 ? Berichtsposten(id: teil, anzahl: n) : nil")
    for teil, quellen in {
        "stationen": "atelier.blätter denkbuch.belege stationen.belege mathejournal.einträge deutschjournal.einträge forschen.abschlüsse zahlenheft.blätter ratsbuch.blätter",
        "medien": "laborjournal.belege medienmappe.blätter",
        "jahr": "jahresmappe.blätter", "kurz": "freie",
    }.items():
        if teil in ("stationen", "medien"):
            folge(posten, f"case .{teil}: " + " + ".join(q + ".count" for q in quellen.split()) + " case .")
        for q in quellen.split():
            folge(block(kern, f"if teile.contains(.{teil}), !{q}.isEmpty"), f" in {q} {{")


class BerichtsauswahlTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        produkt = WURZEL / "produkt"
        pfade = [produkt / "App/Chnobel/Views" / (name + ".swift") for name in ANSICHTEN]
        pfade.append(produkt / "Packages/Sources/TaskEngine/Reisebericht.swift")
        pfade.append(produkt / "Packages/Sources/TaskEngine/Buchauftrag.swift")
        cls.quellen = [p.read_text(encoding="utf-8") for p in pfade]

    def test_verbindung_der_berichtsteile(self):
        prüfen(*self.quellen)

    def test_export_behaelt_frist_und_widerruf_bis_zur_datei(self):
        prüfen(*self.quellen)
        for nr, alt, neu in (
            (0, "Reisedokument(text: text, sitzung: sitzung)", "Reisedokument(text: text, ende: sitzung.ende)"),
            (0, "Berichtsübergabe(text: text, sitzung: sitzung)", "Berichtsübergabe(text: text, ende: sitzung.ende)"),
            (0, "func schliessen() { puffer.schliessen() }", "func schliessen() {}"),
            (0, "try puffer.mitDaten", "try ungeschützt.mitDaten"),
            (4, "self.sitzung = sitzung", "self.sitzung = nil"),
            (4, "ende = sitzung.ende", "ende = .now + .seconds(3600)"),
            (4, "ContinuousClock.now < ende else", "true else"),
            (4, "return try sitzung.verwenden { kopieren(daten) }", "return kopieren(daten)"),
        ):
            with self.subTest(stelle=alt):
                kopie = self.quellen.copy()
                self.assertIn(alt, kopie[nr])
                kopie[nr] = kopie[nr].replace(alt, neu)
                with self.assertRaises(AssertionError):
                    prüfen(*kopie)

    def test_einzelne_aenderungen_werden_erkannt(self):
        for nr, alt, neu in (
            (0, "vorschau(posten, für: ausgewählt)", "vorschau(posten, für: [])"),
            (0, "ausgewählt.remove(eintrag.id)", "ausgewählt.removeAll()"),
            (0, "eintrag.anzahl == 1", "eintrag.anzahl > 0"),
            (0, r"ausgewählt = Set(posten.map(\.id))", "ausgewählt = []"),
            (0, "aus allen Klassen und beiden Kantonen", "aus dieser Klasse"),
            (0, "|| umfang == nil", "&& umfang == nil"),
            (0, ".export(ausgewählt)", ".export(Set(Berichtsteil.allCases))"),
            (0, "guard erlaubt else", "guard true else"),
            (0, "sicherung === aufgabe", "true"),
            (0, "alle Klassenratsrunden", "nur eine Klassenratsrunde"),
            (0, "Eigene Sätze werden nicht exportiert.", "Eigene Sätze werden exportiert."),
            (1, "mappe.blätter.suffix(20)", "mappe.blätter.prefix(20)"),
            (1, "alle Einträge mit einer Abgabe oder einem eigenen Vergleich", "alle geöffneten Blätter"),
            (2, "Sie schränken die exportierte Datei nicht ein.", "Sie gelten auch für die Datei."),
            (3, "let teile = auswahl ?? Set(Berichtsteil.allCases)", "let teile = Set(Berichtsteil.allCases)"),
            (3, "guard !teile.isEmpty, teile.isSubset(of: Set(berichtsposten.map(\\.id))) else { return nil }", "if teile.isEmpty { return formatieren(nil) }"),
            (3, "guard !teile.isEmpty else { return nil }", "if teile.isEmpty { return \"Alle Bereiche\" }"),
            (0, ".disabled(ausgewählt.isEmpty || umfang == nil)", ".disabled(false)"),
            (3, "!abgaben.isEmpty || selbstVerglichen", "!abgaben.isEmpty && selbstVerglichen"),
            (3, r"freiheft.blätter.lazy.filter(\.imKurzbericht).count", "freiheft.blätter.count"),
            (3, r"let erfasst = freiheft.blätter.filter(\.imKurzbericht)", "let erfasst = freiheft.blätter"),
            (3, "for eintrag in schritte.reversed()", "for eintrag in schritte"),
            (3, "let freie = teile.contains(.kurz) ? kurzberichte : []", "let freie = kurzberichte"),
            (3, " + ratsbuch.blätter.count", ""),
            (3, "if teile.contains(eintrag.id)", "if true"),
            (3, "guard !überlauf else", "guard überlauf else"),
            (3, "return formatieren(teile)", "return formatieren(nil)"),
            (3, "for b in jahresmappe.blätter {", "for b in jahresmappe.blätter.suffix(20) {"),
            (3, "Eigene Sätze stehen nicht in der Datei.", "Eigene Sätze stehen in der Datei."),
        ):
            with self.subTest(stelle=alt):
                kopie = self.quellen.copy()
                self.assertEqual(kopie[nr].count(alt), 1)
                kopie[nr] = kopie[nr].replace(alt, neu, 1)
                with self.assertRaises(AssertionError):
                    prüfen(*kopie)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("--wurzel", type=Path, default=WURZEL)
    args, rest = parser.parse_known_args()
    WURZEL = args.wurzel
    unittest.main(argv=[sys.argv[0], *rest])
