import Foundation
import Testing
@testable import TaskEngine

struct WissenDreiTests {
    @Test func jedesThemaGenauEinmalUndSeineBeidenNachbarn() {
        let alle = Wissensbibliothek.karten
        let themen = Wissensbibliothek.themen()
        #expect(alle.count == 120 && themen.count == 40)
        #expect(alle.prefix(60).elementsEqual(Wissenskarte.alle))
        #expect(Set(alle.map(\.url)).count == 120 && Set(alle.map(\.titel)).count == 120)
        #expect(Set(themen.map(\.id)).count == 40 && Set(themen.map(\.titel)).count == 40)
        var fund = [String]()
        for b in Wissensbibliothek.Bereich.allCases where b != .alle {
            let t = Wissensbibliothek.themen(b)
            #expect(!t.isEmpty)
            fund += t.map(\.id)
            for gruppe in t {
                let ids = Set(gruppe.karten.map(\.id))
                #expect(ids.count == 3)
                for k in gruppe.karten {
                    #expect(k.verwandte.map(\.id) == k.weiter)
                    #expect(Set(k.weiter) == ids.subtracting([k.id]))
                }
            }
        }
        #expect(fund.sorted() == themen.map(\.id).sorted())
        #expect(Wissensbibliothek.themen(.region).map(\.id) == ["luzern", "bern", "alpen", "seen", "alltag"])
    }

    @Test func alleKartenMitHerkunftUndFuenfErklaerungen() {
        let neu = Wissensbibliothek.karten.filter { $0.ausgabe == "Wissen 3" }
        #expect(neu.count == 60 && neu.flatMap(\.begriffe).count == 352)
        let gruppen = Dictionary(grouping: neu) { Fragefaden($0).fach }.mapValues { $0.count }
        #expect(gruppen == [.mathematik: 15, .deutsch: 15, .nmg: 15, .musik: 9, .sport: 3, .technik: 3])
        for k in neu {
            #expect(k.herkunft == k.quelle + " · Wissen 3 · 28.12.2026")
            #expect(k.beleg.count > 50 && k.url.hasPrefix("https://"))
            let lang = Fragefaden(k, sicht: .warum).text
            #expect(lang.contains(k.kurz) && lang.contains(k.warum))
            let fäden = Fragefaden.Sicht.allCases.map { Fragefaden(k, sicht: $0) }
            #expect(Set(fäden.map(\.text)).count == 5)
            for f in fäden {
                #expect(!f.text.contains("://") && !f.quelle.contains("://"))
                #expect((f.vergleich != nil) == (f.sicht == .zeigen))
            }
        }
    }

    @Test func fragenUndIrrtuemerInBeidenKantonen() {
        let lu = Lernsuche(kanton: .luzern, stufe: 1)
        let be = Lernsuche(kanton: .bern, stufe: 6)
        for k in Wissensbibliothek.karten {
            for (text, sicht) in [(k.frage, Fragefaden.Sicht.warum), (k.irrtum, .irrtum)] {
                let ziel = Fragefaden(k, sicht: sicht)
                let a = lu.auskunft(text)
                let b = be.auskunft("Kannst du mir bitte sagen, " + text)
                #expect(a.faden == ziel, "\(k.id) · \(text)")
                #expect(b.faden == ziel, "\(k.id) · \(text)")
                #expect(a.vorschläge.isEmpty && b.vorschläge.isEmpty)
            }
        }
    }

    @Test func suchbegriffeBleibenEindeutig() {
        for k in Wissensbibliothek.karten {
            for s in [k.titel] + k.begriffe {
                let r = Wissenskarte.suche(s, ähnlich: true)
                #expect(r.funde.compactMap { $0.karte?.id } == [k.id], "\(k.id) · \(s)")
                #expect(r.fragen.isEmpty)
            }
        }
    }

    @Test func bedeutungWechseltNurAufWunsch() throws {
        let suche = Lernsuche(kanton: .bern, stufe: 5)
        let kreis = try #require(suche.auskunft("Was ist ein Radius?").faden)
        #expect(kreis.karte?.id == "rund-radius")
        #expect(suche.auskunft("Sag es anders", nach: kreis).faden == kreis.wechseln(.anders))
        let d = suche.auskunft("Durchmesser", nach: kreis)
        #expect(!d.fortsetzung && d.faden?.karte?.id == "rund-durchmesser")
        let neu = suche.auskunft("Kapellbrücke", nach: d.faden)
        #expect(neu.faden?.karte?.id == "luzern-kapellbruecke")
        #expect(suche.auskunft("Warum?", nach: neu.faden).faden == neu.faden?.wechseln(.warum))
        for (text, erwartung) in [("Kapellbrücke. Ich habe Angst", Lernsuche.Ergebnis.hilfe),
                                   ("Radius test@example.org", .persönlich),
                                   ("Wie hoch steht das Wasser heute am Nadelwehr?", .zeitabhängig)] {
            let r = suche.auskunft(text, nach: neu.faden)
            #expect(r.antwort == erwartung && r.faden == nil && !r.fortsetzung && r.vorschläge.isEmpty)
        }
    }

    @Test func jederEinstiegImDrittenBandErreichtDieKarte() {
        for kanton in [Reisekanton.bern, .luzern] {
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: kanton, stufe: stufe)
                var eingaben = 0
                for e in Wissensbibliothek.einträge {
                    let k = e.karte
                    for wort in [k.titel, k.frage, k.irrtum] + k.begriffe {
                        let r = suche.auskunft(wort)
                        #expect(r.faden?.karte == k, "\(kanton) · \(stufe) · \(k.id) · \(wort)")
                        eingaben += 1
                    }
                    let anfang = Fragefaden(k)
                    let neu = suche.auskunft("Zeig es mir", nach: anfang)
                    #expect(neu.fortsetzung && neu.faden?.vergleich == k.probe)
                    let ende = suche.auskunft("Ich habe Angst", nach: neu.faden)
                    #expect(ende.antwort == .hilfe && ende.faden == nil && ende.vorschläge.isEmpty)
                }
                #expect(eingaben == 532)
            }
        }
    }

    @Test func schutzTrotzPassenderSachfrageUndOhneVerlustDesThemasBeiEindeutigerFrage() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 4)
        let gefühl = try #require(suche.auskunft("Warum schreibt man Freude gross?").faden)
        #expect(gefühl.karte?.id == "wortart-nomen" && gefühl.text.contains("Freude"))
        let not = suche.auskunft("Warum schreibt man Angst gross?", nach: gefühl)
        #expect(not.antwort == .hilfe && not.faden == nil && not.vorschläge.isEmpty)
        let pass = try #require(suche.auskunft("Grimselpass").faden)
        let ort = suche.auskunft("Grimselpass, meine Strasse", nach: pass)
        #expect(ort.antwort == .persönlich && ort.faden == nil && ort.vorschläge.isEmpty)
        for (s, aussage) in [("Was haben Malerin und malen gemeinsam?", "«mal»"),
                             ("Welche Hand hebe ich beim Spiegeltanz?", "links"),
                             ("Wann setze ich einen Punkt?", "Aussage"),
                             ("Was ist ein Vielfaches?", "Malreihen"),
                             ("Warum ist der Brienzersee türkis?", "Gesteinsteilchen")] {
            let f = try #require(suche.auskunft(s).faden)
            #expect(f.text.contains(aussage), "\(s)")
        }
    }

    @Test func beideReihenfolgenVomFehlerZurVerbesserung() throws {
        var fragen = Set<String>()
        for k in Wissensbibliothek.karten {
            let original = try #require(Wissensprobe(k, tauschen: false))
            let einmalig = fragen.insert(original.frage).inserted
            #expect(einmalig)
            #expect(original.frage != k.frage && original.frage != k.probiere)
            for tausch in [false, true] {
                var p = try #require(Wissensprobe(k, tauschen: tausch))
                let richtig = tausch ? 1 : 0
                #expect(p.möglichkeiten[richtig] == original.möglichkeiten[0])
                #expect(p.erklärung == nil && p.antwort == nil && p.tipp == nil)
                p.helfen()
                let tipp = try #require(p.tipp)
                #expect(p.lesetext.contains(tipp))
                p.wählen(1 - richtig)
                p.prüfen()
                #expect(p.stand == .nochmals && p.wahl == nil && p.antwort == nil)
                let grund = try #require(p.erklärung)
                #expect(p.lesetext.contains(grund) && p.gegenfrage == nil)
                p.wählen(richtig)
                p.prüfen()
                #expect(p.stand == .verbessert && p.antwort == original.möglichkeiten[0])
                #expect(p.gegenfrage?.contains(original.möglichkeiten[1]) == true)
                #expect(p.tipp == nil && p.erklärung == grund)
            }
        }
        #expect(fragen.count == 120)
    }

    @Test func aufdeckenUndErsterVersuchBleibenGetrennt() throws {
        for e in Wissensbibliothek.einträge {
            var p = try #require(Wissensprobe(e.karte, tauschen: true))
            #expect(p.frage == e.fall.frage && p.möglichkeiten == [e.fall.andere, e.fall.passend])
            var direkt = p
            p.aufdecken()
            p.wählen(1)
            p.prüfen()
            #expect(p.stand == .aufgedeckt && p.antwort == e.fall.passend && p.wahl == nil)
            direkt.wählen(1)
            direkt.prüfen()
            direkt.aufdecken()
            #expect(direkt.stand == .passend && direkt.erklärung == e.fall.grund)
        }
    }

    @Test func keineVermischungBeiFehlendenOderDoppeltenDaten() throws {
        let text = Wissensbibliothek.bandDrei
        let daten = try #require(JSONSerialization.jsonObject(with: Data(text.utf8)) as? [[String: Any]])
        #expect(Wissensbibliothek.laden("").isEmpty)
        for feld in ["thema", "bereich", "karte", "fall"] {
            var kopie = daten
            kopie[0][feld] = daten[23][feld]
            let kaputt = String(decoding: try JSONSerialization.data(withJSONObject: kopie), as: UTF8.self)
            #expect(Wissensbibliothek.laden(kaputt).isEmpty, "\(feld)")
        }
    }
}
