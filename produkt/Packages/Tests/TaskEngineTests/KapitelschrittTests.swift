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

    @Test func vorschlagUnterscheidetOffeneUndWiederVerdeckteHilfen() throws {
        let fälle = [(false, false, "", "Lies noch einmal die Frage. Öffne den Tipp"),
                     (true, false, "Decke den Tipp zu. ", "Lies den Tipp noch einmal."),
                     (false, true, "Decke das Beispiel zu. ", "Suche im Beispiel den ersten Schritt."),
                     (true, true, "Decke den Tipp und das Beispiel zu. ", "Decke das Beispiel zu. Probiere den ersten Schritt mit dem Tipp.")]
        var zuordnungen = 0, geprüft = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for a in Transferaufgabe.angebote(fach, stufe: klasse) {
                        zuordnungen += 1
                        var v = Transfervergleich()
                        v.wählen(.gestützt)
                        let ohne = "Zeig den entscheidenden Schritt noch einmal. " + a.prüfpunkt
                        #expect(v.vorschlag(zu: a, tippOffen: false, beispielOffen: false) == ohne)
                        #expect(!v.tippGenutzt && !v.beispielGesehen)
                        v.tipp()
                        v.vergleichen()
                        // Beide waren offen. Für den Vorschlag zählt, was jetzt noch sichtbar ist.
                        for (tipp, beispiel, zu, üben) in fälle {
                            v.wählen(.gestützt)
                            let schritt = v.vorschlag(zu: a, tippOffen: tipp, beispielOffen: beispiel)
                            #expect(schritt == zu + ohne)
                            v.wählen(.offen)
                            let idee = try #require(v.vorschlag(zu: a, tippOffen: tipp, beispielOffen: beispiel))
                            #expect(idee.hasPrefix(üben))
                            #expect(idee.contains("Öffne den Tipp") == (!tipp && !beispiel))
                            #expect(v.tippGenutzt && v.beispielGesehen)
                            geprüft += 1
                        }
                    }
                }
            }
        }
        #expect(zuordnungen == 124 && geprüft == 496)
        print("KAPITELVORSCHLAG-V1", zuordnungen, geprüft)
    }

    @Test func nurHilfenDesBestaetigtenSeitenbesuchsImKapitelbericht() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        let id = "deutsch-1-praxis-v1"
        var h = try ort.laden()
        func sichern(_ aktion: Lernreise.Aktion) throws {
            let alt = h
            try #require(h.anwenden(aktion, zeit: 100) == true)
            try ort.speichern(h, nach: alt)
            let geladen = try ort.laden()
            #expect(geladen == h)
            h = geladen
        }
        var besuche = 0
        for besuch in 1...3 {
            var erste = Transfervergleich()
            var zweite = Kapitelversuch()
            if besuch != 2 {
                erste.tipp()
                erste.vergleichen()
            }
            if besuch != 3 {
                zweite.beginnen()
                zweite.weiter()
                if besuch == 1 { zweite.weiter() }
                zweite.zudecken()
            }
            let angabe = Kapitelnotiz.Angabe(id: id, art: .offen, tipp: erste.tippGenutzt,
                beispiel: erste.beispielGesehen, mitgelesen: false, folgehilfe: zweite.genutzt)
            besuche += 1
            if besuch == 1 {
                // Abbruch vor der ausdrücklichen Bestätigung. Die Vorschau ist nur lokal.
                #expect(angabe.folgehilfe == .schritt)
                h = try ort.laden()
                #expect(h.kapitelnotizen.isEmpty && h.bericht(teile: [.kapitel]) == nil)
                continue
            }
            try sichern(.kapitelfrageV1(angabe))
        }
        try sichern(.profil(.bern, 1))
        let bern = try #require(Jahresbilanz(heft: h, fach: .deutsch))
        #expect(bern.notizen.isEmpty)
        try sichern(.profil(.luzern, 1))
        let luzern = try #require(Jahresbilanz(heft: h, fach: .deutsch))
        let hinweise = luzern.notizen.map { $0.angabe.hilfen }
        let erwartet = [
            "Erste Aufgabe · Für diesen Eintrag ist kein Tipp, Beispiel oder Lesetext vermerkt. Neue Frage · Geöffnet bis zur Stufe «Tipp».",
            "Auf dieser Seite geöffnet · Tipp, Beispiel (erste Aufgabe)."
        ]
        #expect(hinweise == erwartet)
        let auszug = try #require(h.bericht(teile: [.kapitel]))
        let zeilen = auszug.components(separatedBy: "\n")
        let hilfen = zeilen.filter { $0.hasPrefix("Erste Aufgabe ·") || $0.hasPrefix("Auf dieser Seite geöffnet ·") }
        #expect(hilfen == erwartet)
        #expect(!auszug.contains("Tipp und erster Schritt") && !auszug.contains("Die Wahl passt"))
        #expect(h.verlauf.isEmpty && h.rundenZahl == 0)
        #expect(besuche == 3 && h.kapitelnotizen.count == 2)
        print("KAPITELEINTRAG-V1", besuche, h.kapitelnotizen.count)
    }

    @Test func kleineFragenBegleitenAlleAuftraegeOhneLoesung() throws {
        var ids = Set<String>(), fragen = Set<String>()
        var anzahl = 0
        for ort in Reisekanton.allCases {
            var lokal = Set<String>()
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for a in Transferaufgabe.angebote(fach, stufe: klasse) {
                        let frage = try #require(a.fragetipp)
                        #expect(frage.contains("?") && (35...175).contains(frage.count))
                        #expect(![a.frage, a.tipp, a.beispiel, a.prüfpunkt, a.weiter].contains(frage))
                        #expect(!frage.contains(a.beispiel) && !frage.contains(a.weiter))
                        #expect(a.sprechstücke(frage).map(\.text).joined() == frage)
                        #expect(a.sprechstücke(frage).allSatisfy { $0.sprache == .deutsch })
                        if ids.insert(a.id).inserted { fragen.insert(frage) }
                        lokal.insert(a.id)
                        anzahl += 1
                    }
                }
            }
            #expect(lokal.count == 62)
        }
        #expect(anzahl == 124 && ids.count == 64 && fragen.count == 64)
        let reim = try #require(Transferaufgabe.angebote(.deutsch, stufe: 1).first)
        let laut = try #require(reim.fragetipp)
        #expect(laut.contains("erste Geräusch") && !laut.contains("Maus") && !laut.contains("Hut"))
        let beide = Transferaufgabe.angebote(.mathematik, stufe: 1)
        #expect(beide.count == 2)
        #expect(beide.contains { $0.fragetipp?.contains("Kreise") == true })
        #expect(beide.contains { $0.fragetipp?.contains("Wagen") == true })
    }

    @Test func kleineFrageOhneEinschaetzungBleibtFreiwillig() throws {
        let a = try #require(Transferaufgabe.angebote(.musik, stufe: 3).first)
        var hilfe = KapitelFragetipp()
        #expect(!hilfe.geöffnet && !hilfe.sichtbar)
        hilfe.wechseln(für: a)
        #expect(hilfe.geöffnet && hilfe.sichtbar)
        hilfe.zudecken()
        #expect(hilfe.geöffnet && !hilfe.sichtbar)
        hilfe.wechseln(für: a)
        #expect(hilfe.sichtbar)
        hilfe.wechseln(für: a)
        #expect(hilfe.geöffnet && !hilfe.sichtbar)
        #expect(!KapitelFragetipp().geöffnet)
    }

    @Test func nurBestaetigteFragehilfeBleibtImBericht() throws {
        let id = "deutsch-1-praxis-v1"
        let alt = Kapitelnotiz.Angabe(id: id, art: .offen, tipp: false, beispiel: false, mitgelesen: false)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let daten = try encoder.encode(alt)
        #expect(!String(decoding: daten, as: UTF8.self).contains("fragetipp"))
        let original = try JSONDecoder().decode(Kapitelnotiz.Angabe.self, from: daten)
        #expect(original.fragetipp == nil && original == alt)
        let wieder = try encoder.encode(original)
        #expect(wieder == daten)

        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        let vorher = try ort.laden()
        var h = vorher
        let angabe = Kapitelnotiz.Angabe(id: id, art: .offen, tipp: false, beispiel: false,
                                         mitgelesen: false, fragetipp: true)
        #expect(h.kapitelnotizen.isEmpty && h.bericht(teile: [.kapitel]) == nil)
        let gespeichert = h.anwenden(.kapitelfrageV1(angabe), zeit: 100)
        try #require(gespeichert)
        try ort.speichern(h, nach: vorher)
        let neu = try ort.laden()
        let zeile = try #require(neu.kapitelnotizen.first)
        #expect(neu == h && zeile.angabe == angabe && zeile.angabe.fragetipp == true)
        #expect(!zeile.angabe.tipp && !zeile.angabe.beispiel && zeile.angabe.folgehilfe == nil)
        let bericht = try #require(neu.bericht(teile: [.kapitel]))
        #expect(bericht.contains("Auf dieser Seite geöffnet · Tipp als Frage (erste Aufgabe)."))
        #expect(!bericht.contains("erste Geräusch") && !bericht.contains("kein Tipp, Beispiel"))
        #expect(neu.verlauf.isEmpty && neu.rundenZahl == 0)
    }
}
