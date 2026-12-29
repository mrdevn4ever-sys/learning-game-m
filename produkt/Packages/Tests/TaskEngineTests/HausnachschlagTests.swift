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

    @Test func werkstaettenUndGeschichtenAusDemProfilBleibenAufrufbar() throws {
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: k, stufe: stufe)
                for text in ["Forschen", "Rhythmus üben", "Hörverstehen", "Was ist ein Rollenbild?"] {
                    let b = blatt(text, suche)
                    let vorher = suche.auskunft(text)
                    let fund = Lernsuche.Hausfund(b, in: suche)
                    switch vorher.antwort {
                    case .werkstatt(let ids):
                        let f = try #require(fund)
                        #expect(!ids.isEmpty && f.titel.contains("Übung"))
                        #expect(f.öffnen(k, stufe) == vorher)
                        #expect(f.öffnen(k == .bern ? .luzern : .bern, stufe) == nil)
                        #expect(f.öffnen(k, stufe % 6 + 1) == nil)
                        if text == "Hörverstehen" { #expect(stufe >= 3) }
                    case .geschichte(let g):
                        #expect(fund?.titel.contains(g.titel) == true)
                        #expect(fund?.öffnen(k, stufe) == vorher)
                    default: break
                    }
                }
            }
        }
        let lu = Lernsuche(kanton: .luzern, stufe: 3)
        for text in ["Forschen", "Rhythmus üben", "Hörverstehen", "Was ist ein Rollenbild?"] {
            var b = blatt(text, lu)
            let alt = try #require(Lernsuche.Hausfund(b, in: lu))
            b.weg = "Meine eigene Idee"
            #expect(Lernsuche.Hausfund(b, in: lu) == alt)
            b.weg = "Ich habe Angst"
            #expect(Lernsuche.Hausfund(b, in: lu) == nil)
        }
    }

    @Test func bruchvergleichMitAusdruecklichemVerbVerdraengtDieLeereKartenwahl() throws {
        for index in [Self.lu, Self.be] {
            for text in ["Vergleiche 1/4 mit 1/3", "Vergleiche 1/3 mit 1/4",
                         "Vergleiche ein Viertel mit einem Drittel", "Vergleiche ein Drittel mit einem Viertel"] {
                let a = index.auskunft(text)
                #expect(a.vergleich == nil && a.faden?.seite?.art == .bruchvergleich)
                let f = try #require(Lernsuche.Hausfund(blatt(text, index), in: index))
                #expect(f.öffnen(index.ort, index.klasse)?.faden == a.faden)
            }
            #expect(index.auskunft("1/4 + 1/3").faden?.seite?.art != .bruchvergleich)
            #expect(index.auskunft("Vergleiche Wetter mit Klima").vergleich != nil)
        }
    }

    @Test func massstabNurAlsVollstaendigeFrageImAuftrag() throws {
        for index in [Self.lu, Self.be] {
            for wert in ["1:25000", "1:25 000", "1:25’000"] {
                let wortlaut = "Was bedeutet ein Massstab von " + wert + "?"
                var b = blatt(wortlaut, index)
                #expect(b.hinweis == nil)
                let fund = try #require(Lernsuche.Hausfund(b, in: index))
                #expect(fund.öffnen(index.ort, index.klasse)?.faden?.karte?.id == "karte-massstab")
                b.weg = "12345"
                #expect(Lernsuche.Hausfund(b, in: index) == nil)
                b.fassung = "Ich habe Angst"
                #expect(b.hinweis == .hilfe)
            }
            for text in ["Was bedeutet ein Massstab von 1:25000? 7", "Adresse 1:25000",
                         "Was bedeutet ein Massstab von 1:26000?", "Was bedeutet ein Massstab von 1:25000? www.test.ch"] {
                let b = blatt(text, index)
                #expect(b.hinweis != nil && Lernsuche.Hausfund(b, in: index) == nil)
            }
        }
    }

    @Test func beiUhrzeitUndBruchErstDieLesartWaehlen() throws {
        for (text, wert) in [("1/2", "0,5"), ("2/4", "1/2"), ("07:05", "55"),
                             ("12:30", "30"), ("12:00", "60"), ("23:59", "1"), ("0:00", "60")] {
            var b = blatt(text, Self.lu)
            let weg = try #require(b.lesart)
            #expect(weg.lesart == (text.contains(":") ? .zeit : .bruch))
            #expect(weg.andereAntwort(wert) == true)
            #expect(Lernsuche.Hausfund(b, in: Self.lu) == nil)
            b.weg = "Mein Name ist Mond"
            #expect(b.lesart == nil)
        }
        for text in ["12 : 30", "12 ÷ 3", "1/0", "24:00", "07:60", "1/2 + 1/3", "x@y.ch"] {
            #expect(blatt(text, Self.be).lesart == nil)
        }
    }
}
