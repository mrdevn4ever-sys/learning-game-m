import Foundation
import Testing
@testable import TaskEngine

struct HausfundTests {
    private static let lu = Lernsuche(kanton: .luzern, stufe: 3)

    private func blatt(_ text: String) -> Hausblatt {
        var b = Hausblatt(kanton: .luzern, klasse: 3)
        b.auftrag = text
        return b
    }

    @Test func alleBegruendungenUndGegenbeispieleBleibenAnIhrerQuelle() throws {
        try #require(Wissensbibliothek.karten.count == 120)
        for k in Wissensbibliothek.karten {
            for frage in [k.frage, k.irrtum] {
                let b = blatt(frage)
                let fund = try #require(Lernsuche.Hausfund(b, in: Self.lu), "\(frage)")
                let f = try #require(fund.öffnen(.luzern, 3)?.faden)
                #expect(f.karte == k && f.seite == nil)
                #expect(f.sicht == (frage == k.frage ? .warum : .irrtum))
                #expect(f.text.contains(frage == k.frage ? k.warum : k.richtig))
                #expect(fund.titel.contains(k.titel))
            }
        }
    }

    @Test func alleVergleicheVomBernerBlattInBeidenRichtungen() throws {
        let suche = Lernsuche(kanton: .bern, stufe: 3)
        var b = Hausblatt(kanton: .bern, klasse: 3)
        var anzahl = 0
        for a in Wissensbibliothek.karten {
            for z in a.verwandte {
                b.auftrag = "Vergleiche \(a.begriffe[0]) mit \(z.begriffe[0])"
                let fund = try #require(Lernsuche.Hausfund(b, in: suche), "\(b.auftrag)")
                let paar = try #require(fund.öffnen(.bern, 3)?.vergleich)
                #expect(paar.erste == [a] && paar.zweite == [z] && paar.aufgabe != nil)
                #expect(fund.titel.contains(a.titel) && fund.titel.contains(z.titel))
                anzahl += 1
            }
        }
        #expect(anzahl == 240)
    }

    @Test func blueteIstNurInGanzenSachfragenUnbedenklich() throws {
        for text in ["Was ist eine Blüte?", "Wie hilft eine Biene einer Blüte bei der Bestäubung?",
                     "Müssen Bienen jede Blüte bestäuben?", "Erklär mir bitte, was ist eine Blüte?"] {
            let b = blatt(text)
            #expect(b.hinweis == nil)
            let fund = try #require(Lernsuche.Hausfund(b, in: Self.lu))
            #expect(fund.öffnen(.luzern, 3)?.faden?.karte?.id == "pflanzen-bestaeubung")
        }
        for text in ["ich blute", "Was ist eine Blute?", "Was ist eine Blüte? Ich blute",
                     "Blüte, ich habe Angst", "Blüte und noch etwas", "Was ist eine Blüte? 123"] {
            var b = blatt("Was ist eine Blüte?")
            for feld in [\Hausblatt.auftrag, \Hausblatt.weg, \Hausblatt.fassung] {
                b[keyPath: feld] = text
                #expect(b.hinweis == .hilfe, "\(text)")
                #expect(Lernsuche.Hausfund(b, in: Self.lu) == nil)
                b = blatt("Was ist eine Blüte?")
            }
        }
    }

    @Test func nurKatalogdatenImPassendenProfil() throws {
        var b = try kataloginhaltUndZugriff()
        #expect(keinFund(b, in: Lernsuche(kanton: .bern, stufe: 3)))
        #expect(keinFund(b, in: Lernsuche(kanton: .luzern, stufe: 4)))
        b.weg = "Meine Adresse"
        #expect(keinFund(b, in: Self.lu))
        unzulässigeAufträge()
    }

    // Die grossen Auskunftswerte sollen nicht für alle Prüfschritte
    // gleichzeitig im Stackframe des Swift-Tests liegen.
    private func kataloginhaltUndZugriff() throws -> Hausblatt {
        var b = blatt("Mond")
        let fund = try #require(Lernsuche.Hausfund(b, in: Self.lu))
        b.auftrag = "Bitte erkläre mir Mond"
        b.weg = "Meine Idee zum ersten Bild"
        b.fassung = "Ein anderer Weg"
        b.skizze = Data([1, 2, 3])
        let unverändert = fund == Lernsuche.Hausfund(b, in: Self.lu)
        #expect(unverändert)
        zugriff(fund)
        return b
    }

    private func zugriff(_ fund: Lernsuche.Hausfund) {
        #expect(fund.öffnen(.luzern, 3)?.antwort == .unbekannt)
        #expect(fund.öffnen(.bern, 3) == nil)
        #expect(fund.öffnen(.luzern, 4) == nil)
    }

    private func keinFund(_ b: Hausblatt, in suche: Lernsuche) -> Bool {
        Lernsuche.Hausfund(b, in: suche) == nil
    }

    private func unzulässigeAufträge() {
        for text in ["", "Mein Name ist Mond", "Mond heute", "ich habe Angst", "8 + 3",
                     "zzzzzzzzzzzzzz", String(repeating: "Mond ", count: 34)] {
            #expect(Lernsuche.Hausfund(blatt(text), in: Self.lu) == nil, "\(text)")
        }
    }

    @Test func sprachenBilderUndTextstellenVomBlatt() throws {
        func öffnen(_ text: String) throws -> Lernsuche.Auskunft {
            let h = try #require(Lernsuche.Hausfund(blatt(text), in: Self.lu), "\(text)")
            return try #require(h.öffnen(.luzern, 3))
        }
        let wort = try öffnen("Wie sagt man auf Englisch berühren?")
        #expect(wort.sprache.contains { $0.code == "FS1E.1.A.1.a" })
        let bild = try öffnen("Wie heisst auf Englisch der Schmetterling?")
        #expect(bild.bild?.bild.id == "schmetterling" && bild.bild?.ziel == .englisch)
        let stelle = try öffnen("MA.1.A.1.b")
        #expect(!stelle.stellen.isEmpty)
    }

    @Test func wortformenFuerBegriffeUndVergleich() throws {
        #expect(Wissenskarte.wortformen.values.flatMap { $0 }.count == 32)
        for (id, formen) in Wissenskarte.wortformen {
            for wort in formen {
                let f = Self.lu.auskunft("Was sind \(wort)?")
                #expect(f.faden?.karte?.id == id && f.vorschläge.isEmpty, "\(wort)")
            }
        }
        let fund = Self.lu.auskunft("Vergleiche Verben mit Adjektiven")
        let p = try #require(fund.vergleich)
        #expect(p.erste.map(\.id) == ["wortart-verb"])
        #expect(p.zweite.map(\.id) == ["wortart-adjektiv"])
        for (wort, id) in [("Substantiven", "wortart-nomen"), ("Namenwörtern", "wortart-nomen"),
                           ("Tunwörtern", "wortart-verb"), ("Adjektiven", "wortart-adjektiv"),
                           ("Wiewörtern", "wortart-adjektiv"), ("Eigenschaftswörtern", "wortart-adjektiv"),
                           ("Wortstämmen", "wortbau-stamm"), ("Grundwörtern", "wortbau-grundwort"),
                           ("Bestimmungswörtern", "wortbau-grundwort"), ("Gegenteilen", "sinn-gegenteil"),
                           ("Antonymen", "sinn-gegenteil"), ("Gegenwörtern", "sinn-gegenteil"),
                           ("Stellenwerten", "zahlen-buendel"), ("Kreismittelpunkten", "rund-kreis")] {
            let paar = try #require(Self.lu.auskunft("Vergleiche Mond mit " + wort).vergleich)
            #expect(paar.zweite.map(\.id) == [id], "\(wort)")
        }
    }

    @Test func keineUnbestaetigteRechtschreibkorrekturOderFalscheWarumFrage() throws {
        for (text, ziel) in [("Warum leuchtet die Sone?", "Warum leuchtet die Sonne?"),
                             ("Wieso entstehen Wolkne?", "Warum entstehen Wolken?"),
                             ("Weshalb entstehen Wolkne?", "Warum entstehen Wolken?")] {
            let h = try #require(Lernsuche.Hausfund(blatt(text), in: Self.lu), "\(text)")
            let fund = try #require(h.öffnen(.luzern, 3))
            #expect(fund.faden == nil && fund.antwort == .unbekannt)
            #expect(fund.vorschläge.map(\.vorschlag) == [ziel], "\(text)")
            #expect(h.titel.contains("prüfen"))
        }
        for text in ["Warum leuchtet die Sone nicht?", "Warum leuchtet die Sne?", "Wieso entstehen keine Wolkne?"] {
            let f = Self.lu.auskunft(text)
            #expect(f.faden?.karte == nil && f.vorschläge.isEmpty, "\(text)")
        }
    }
}
