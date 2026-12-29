import Foundation
import Testing
@testable import TaskEngine

struct KapitelschrittTests {
    @Test func jedeAnwendungHatVierEigeneHilfstexteInBeidenProfilen() throws {
        var alle = Set<String>(), texte = Set<String>(), fremd = Set<String>()
        for k in Reisekanton.allCases {
            var imProfil = Set<String>()
            for stufe in 1...6 {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, stufe), zeit: 20)
                for fach in h.fächer {
                    let b = try #require(Jahresbilanz(heft: h, fach: fach))
                    for a in b.pfad.anwendungen {
                        let s = try #require(Kapitelschritt.für(a))
                        #expect(s.frage == a.weiter && s.id == a.id)
                        #expect(s.beispiel != a.beispiel && s.tipp != a.tipp)
                        imProfil.insert(s.id)
                        alle.insert(s.id)
                        let hilfen = [s.tipp, s.schritt, s.beispiel, s.prüfpunkt]
                        texte.formUnion(hilfen)
                        for text in [s.frage] + hilfen {
                            let teile = a.sprechstücke(text)
                            #expect(teile.map(\.text).joined() == text)
                            for teil in teile where teil.sprache != .deutsch {
                                #expect(teil.sprache == a.fach && teil.text.hasPrefix("«") && teil.text.hasSuffix("»"))
                                fremd.insert(a.id)
                            }
                        }
                    }
                }
            }
            #expect(imProfil.count == 62)
        }
        #expect(alle.count == 64 && texte.count == 256 && fremd.count == 8)
    }

    @Test func keinTeilbestandOderDoppelterSchluessel() throws {
        let zeilen = Kapitelschritt.inhalt.split(separator: "\n").map(String.init)
        let erste = try #require(zeilen.first)
        #expect(Kapitelschritt.lesen(zeilen.dropFirst().joined(separator: "\n")) == nil)
        #expect(Kapitelschritt.lesen((zeilen + [erste]).joined(separator: "\n")) == nil)
        #expect(Kapitelschritt.lesen(Kapitelschritt.inhalt.replacingOccurrences(of: "|", with: "||")) == nil)
        let spalten = erste.split(separator: "|").map(String.init)
        var falsch = spalten
        falsch[3] = falsch[2]
        let text = ([falsch.joined(separator: "|")] + zeilen.dropFirst()).joined(separator: "\n")
        #expect(Kapitelschritt.lesen(text) == nil)
    }

    @Test func variantenRechnenMitDenNeuenAngaben() throws {
        let liste = try #require(Kapitelschritt.lesen(Kapitelschritt.inhalt))
        let garten = try #require(liste["mathematik-5-garten-v1"])
        for x in 1...5 {
            let y = 10 - x
            #expect(garten.beispiel.contains("\(x) und \(y)"))
            #expect(garten.beispiel.contains(String(x * y)))
        }
        let fest = try #require(liste["bne-4-praxis-v1"])
        #expect(fest.beispiel.contains("45 Franken") && fest.beispiel.contains("keine Reserve"))
        let reim = try #require(liste["deutsch-1-praxis-v1"])
        #expect(!reim.tipp.contains("Fisch") && reim.beispiel.contains("Fisch"))
    }

    @Test func zudeckenUndErneutesOeffnenVerlierenKeineHilfe() {
        for muster in 0..<256 {
            var v = Kapitelversuch()
            v.weiter()
            #expect(!v.begonnen && v.sichtbar == nil && v.nächste == nil)
            var stufe = 0, bisher = 0
            for bit in 0..<8 {
                v.beginnen()
                if muster & (1 << bit) == 0 {
                    v.weiter()
                    stufe = min(3, stufe + 1)
                } else {
                    v.zudecken()
                    stufe = 0
                }
                bisher = max(bisher, stufe)
                #expect(v.begonnen && v.genutzt == Kapitelhilfe(rawValue: bisher))
                #expect(v.sichtbar == Kapitelhilfe(rawValue: stufe))
                #expect(v.nächste == Kapitelhilfe(rawValue: stufe + 1))
                for art in Kapitelhilfe.allCases { #expect(v.zeigt(art) == (art.rawValue <= stufe)) }
            }
        }
    }

    @Test func nurGeoeffneteStufeInDerBestaetigtenSelbstauskunft() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        var h = try ort.laden()
        for stufe in Kapitelhilfe.allCases {
            let alt = h
            let a = Kapitelnotiz.Angabe(id: "deutsch-1-praxis-v1", art: .offen, tipp: false,
                                        beispiel: false, mitgelesen: false, folgehilfe: stufe)
            try #require(h.anwenden(.kapitelfrageV1(a), zeit: 100) == true)
            try ort.speichern(h, nach: alt)
            let neu = try ort.laden()
            #expect(neu == h && neu.kapitelnotizen.last?.angabe.folgehilfe == stufe)
            #expect(neu.bericht().contains("Neue Frage · Geöffnet bis zur Stufe «" + stufe.text + "»"))
            #expect(neu.verlauf.isEmpty && neu.rundenZahl == 0)
            let json = String(decoding: try JSONEncoder().encode(a), as: UTF8.self)
            #expect(!json.contains("Fisch") && !json.contains("Tisch"))
            let defekt = json.replacingOccurrences(of: "\"folgehilfe\":\(stufe.rawValue)", with: "\"folgehilfe\":4")
            #expect((try? JSONDecoder().decode(Kapitelnotiz.Angabe.self, from: Data(defekt.utf8))) == nil)
        }
    }
}
