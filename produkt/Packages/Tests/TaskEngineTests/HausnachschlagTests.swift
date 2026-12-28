import Foundation
import Testing
@testable import TaskEngine

struct HausnachschlagTests {
    private static let lu = Lernsuche(kanton: .luzern, stufe: 6)
    private static let be = Lernsuche(kanton: .bern, stufe: 6)

    private func blatt(_ frage: String, _ index: Lernsuche) -> Hausblatt {
        var b = Hausblatt(kanton: index.ort, klasse: index.klasse)
        b.auftrag = frage
        return b
    }

    private func treffer(_ e: Lernsuche.Ergebnis) -> [Lernsuche.Treffer] {
        switch e {
        case .gefunden(let t): return [t]
        case .nachfragen(let ts): return ts
        default: return []
        }
    }

    @Test func alleTitelInDerEigenenKlasseMitQuelleUndUebung() throws {
        var ids = Set<String>()
        var zuordnungen = 0
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                let suche = Lernsuche(kanton: kanton, stufe: klasse)
                for fach in kanton.fächer(stufe: klasse) {
                    for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: kanton) {
                        let b = blatt(l.titel, suche)
                        let h = Lernsuche.Hausfund(b, in: suche)
                        let antwort = h?.öffnen(kanton, klasse)?.antwort ?? .unbekannt
                        guard let t = treffer(antwort).first(where: { $0.lektion == l }) else {
                            Issue.record("Hausblatt ohne Titel \(kanton) · \(l.id) · \(l.titel)")
                            continue
                        }
                        #expect(t.quelle.contains(l.id))
                        #expect(Fragefaden(t).wechseln(.zeigen).text == l.anwenden)
                        ids.insert(l.id)
                        zuordnungen += 1
                    }
                }
            }
        }
        #expect(ids.count == 390)
        #expect(zuordnungen == 756)
    }

    @Test func dreiLesartenErstNachWahlMitBeispiel() throws {
        for suche in [Self.lu, Self.be] {
            for text in ["Was bedeutet teilen?", "Wie teile ich?", "Wie teilt man?"] {
                let b = blatt(text, suche)
                let h = try #require(Lernsuche.Hausfund(b, in: suche))
                let a = try #require(h.öffnen(suche.ort, suche.klasse))
                #expect(h.titel.contains("wählen") && a.faden == nil, "\(text)")
                #expect(a.vorschläge.isEmpty && a.bild == nil)
                #expect(suche.auskunft(text).antwort == a.antwort)
                #expect(suche.auskunft("Was bedeutet Teiler?").faden?.karte?.id == "zahlreihe-teiler")
                guard case .nachfragen(let liste) = a.antwort else {
                    Issue.record("Keine Rückfrage zu \(text)")
                    continue
                }
                #expect(liste.map(\.lektion.fach) == [.mathematik, .bne, .informatik])
                #expect(liste.map(\.auswahltitel) == ["Rechnen und in Gruppen aufteilen",
                                                      "Etwas fair verteilen", "Ein Foto weitergeben"])
                #expect(Set(liste.map(\.id)).count == 3)
                for t in liste {
                    let f = Fragefaden(t)
                    let anders = try #require(suche.auskunft("Sag es anders", nach: f).faden)
                    let zeigen = try #require(suche.auskunft("Zeig es mir", nach: anders).faden)
                    #expect(anders.text != t.erklärung && anders.quelle == t.quelle)
                    #expect(zeigen.text == t.ziel && zeigen.quelle == t.quelle)
                }
            }
        }
    }

    @Test func fotoAusEinerAnderenKlasseBleibtLesbarAberKeinBlattthema() throws {
        let b = blatt("Wie teile ich ein Foto?", Self.lu)
        let h = try #require(Lernsuche.Hausfund(b, in: Self.lu))
        let a = try #require(h.öffnen(.luzern, 6))
        let f = try #require(a.faden)
        #expect(f.seite?.art == .bildTeilen && f.text.contains("vertraute erwachsene Person"))
        #expect(f.wechseln(.anders).text.contains("Gruppenchat"))
        #expect(f.quelle.contains("Fotoregel"))
        #expect(b.themenvorschläge(in: Self.lu).isEmpty)
        #expect(h.öffnen(.bern, 6) == nil && h.öffnen(.luzern, 3) == nil)
    }

    @Test func wortUndBuchtitelBleibenGetrennt() throws {
        let b = blatt("Wie heisst du?", Self.be)
        let fund = try #require(Lernsuche.Hausfund(b, in: Self.be))
        let a = try #require(fund.öffnen(.bern, 6))
        #expect(a.faden == nil)
        let t = treffer(a.antwort)
        #expect(t.contains { $0.art == .thema && $0.titel == "Wie heisst du?" })
        #expect(t.contains { $0.titel.hasSuffix("— du") && $0.quelle.contains("Wortschatz") })
    }

    @Test func festeTexteAuchBeiSchweizerWoerternUndBruechen() throws {
        for (frage, beleg) in [("Was ist ein Znüni?", "Vormittag"),
                               ("1/4 < 1/3", "gleich grossen Broten"),
                               ("Wie heisst warum auf Englisch?", "why")] {
            let b = blatt(frage, Self.lu)
            let h = try #require(Lernsuche.Hausfund(b, in: Self.lu), "\(frage)")
            let f = try #require(h.öffnen(.luzern, 6)?.faden, "\(frage)")
            #expect(f.text.contains(beleg) && !f.quelle.isEmpty)
        }
    }

    @Test func eigeneRechenzahlUndRechnungBleibenAufDemBlatt() throws {
        for text in ["Ist 3781 eine gerade Zahl?", "Ist 0 gerade?"] {
            let b = blatt(text, Self.lu)
            let t = try #require(treffer(Self.lu.frage(text)).first)
            #expect(!t.ausKatalog)
            let a = Lernsuche.Hausfund(b, in: Self.lu)?.öffnen(.luzern, 6)
            #expect(a?.faden?.seite == nil)
            let seiten = treffer(a?.antwort ?? .unbekannt)
            #expect(seiten.isEmpty)
        }
        #expect(Lernsuche.Hausfund(blatt("27 + 9", Self.lu), in: Self.lu) == nil)
    }

    @Test func auswahlEnthaeltKeinBlattUndBeachtetSchutzInAllenFeldern() throws {
        var b = blatt("Wie teile ich?", Self.be)
        let h = try #require(Lernsuche.Hausfund(b, in: Self.be))
        b.weg = "Erste Idee mit Farben"
        b.fassung = "Drei Gruppen malen"
        b.skizze = Data([1, 2, 3])
        #expect(Lernsuche.Hausfund(b, in: Self.be) == h)
        for feld in [\Hausblatt.auftrag, \Hausblatt.weg, \Hausblatt.fassung] {
            for text in ["Mein Name ist Mond", "Ich habe Angst", "Wie teile ich? a@b.ch"] {
                var kopie = b
                kopie[keyPath: feld] = text
                #expect(Lernsuche.Hausfund(kopie, in: Self.be) == nil)
                #expect(kopie.themenvorschläge(in: Self.be).isEmpty)
            }
        }
    }
}
