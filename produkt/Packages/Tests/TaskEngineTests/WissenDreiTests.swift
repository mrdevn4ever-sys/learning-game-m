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

    @Test func jedesThemaMitDreiFragenAusDerListeOeffnen() {
        var liste = Wissensbibliothek.Frageliste()
        var versuche = 0
        for b in Wissensbibliothek.Bereich.allCases {
            liste.wählen(b)
            let themen = Wissensbibliothek.themen(b)
            #expect(liste.themen == themen && liste.offen.isEmpty && liste.start == nil)
            #expect(liste.umfang == "\(themen.count) Themen · \(themen.count * 3) Fragen")
            for t in themen {
                liste.umschalten(t.id, in: liste.fassung)
                for k in t.karten {
                    let wahl = liste.öffnen(k.id, thema: t.id, in: liste.fassung)
                    #expect(wahl == k && liste.start == k.id && liste.offen.contains(t.id))
                    versuche += 1
                }
                liste.umschalten(t.id, in: liste.fassung)
                #expect(liste.offen.isEmpty && liste.start == nil)
            }
        }
        #expect(versuche == 240)
    }

    @Test func zweiOffeneOrteUndRueckkehrNachLuzern() {
        var l = Wissensbibliothek.Frageliste()
        l.wählen(.region)
        l.umschalten("luzern", in: l.fassung)
        l.umschalten("bern", in: l.fassung)
        let karte = l.öffnen("luzern-nadelwehr", thema: "luzern", in: l.fassung)
        #expect(karte?.id == "luzern-nadelwehr")
        l.wählen(.region)
        #expect(l.offen == ["luzern", "bern"] && l.start == karte?.id)
        l.umschalten("bern", in: l.fassung)
        #expect(l.start == "luzern-nadelwehr" && l.offen == ["luzern"])
        l.umschalten("luzern", in: l.fassung)
        #expect(l.start == nil && l.offen.isEmpty)
    }

    @Test func nachBereichswechselKeineVerspaeteteWahl() {
        var l = Wissensbibliothek.Frageliste()
        l.wählen(.region)
        l.umschalten("luzern", in: l.fassung)
        let alt = l.fassung
        l.wählen(.alle)
        l.umschalten("luzern", in: l.fassung)
        let jetzt = l.fassung
        let kandidat = l.öffnen("luzern-kapellbruecke", thema: "luzern", in: alt)
        let zu = l.umschalten("luzern", in: alt)
        #expect(kandidat == nil && !zu && l.fassung == jetzt && l.start == nil)
        let gültig = l.öffnen("luzern-kapellbruecke", thema: "luzern", in: jetzt)
        #expect(gültig?.id == "luzern-kapellbruecke")
        let doppelt = l.öffnen("luzern-nadelwehr", thema: "luzern", in: jetzt)
        #expect(doppelt == nil && l.start == "luzern-kapellbruecke")
        l.wählen(.rechnen)
        #expect(l.start == nil && l.offen.isEmpty && l.umfang == "5 Themen · 15 Fragen")
    }

    @Test func falscheGruppeUnbekannteUndGeschlosseneFragenBleibenZu() {
        var l = Wissensbibliothek.Frageliste()
        l.wählen(.region)
        l.umschalten("bern", in: l.fassung)
        let stand = l.fassung
        for (gruppe, karte) in [("luzern", "luzern-nadelwehr"), ("bern", "luzern-nadelwehr"),
                               ("bern", "unbekannt"), ("", "")] {
            let fehlversuch = l.öffnen(karte, thema: gruppe, in: stand)
            #expect(fehlversuch == nil && l.fassung == stand && l.start == nil)
        }
        for id in ["fremd", "schweiz", ""] {
            let ergebnis = l.umschalten(id, in: stand)
            #expect(!ergebnis && l.fassung == stand && l.offen == ["bern"])
        }
    }

    @Test func frischeListeMerktKeineWahlAusEinerAnderenAnsicht() {
        var a = Wissensbibliothek.Frageliste()
        a.wählen(.region)
        a.umschalten("luzern", in: a.fassung)
        let stand = a.fassung
        let frage = a.öffnen("luzern-nadelwehr", thema: "luzern", in: stand)
        #expect(frage != nil)
        var b = Wissensbibliothek.Frageliste()
        #expect(b.bereich == .alle && b.offen.isEmpty && b.start == nil && b.umfang == "40 Themen · 120 Fragen")
        let fremd = b.umschalten("luzern", in: a.fassung)
        #expect(!fremd && b.offen.isEmpty)
        #expect(a.start == "luzern-nadelwehr" && a.offen == ["luzern"])
    }

    @Test func ganzeWortfragenOeffnenNurDieBelegteKurzfassung() {
        let karten = Wissenskarte.begriffskarten
        #expect(karten.count == 203 && Set(karten.values.map(\.id)).count == 91)
        let suche = Lernsuche(kanton: .luzern, stufe: 1)
        for (wort, karte) in karten {
            let a = suche.auskunft("Was bedeutet das Wort «\(wort)»?")
            #expect(a.faden == Fragefaden(karte), "\(wort)")
            #expect(a.faden?.text == karte.kurz && a.faden?.quelle == karte.herkunft)
            #expect(a.vorschläge.isEmpty && a.stellen.isEmpty && a.bild == nil && !a.fortsetzung)
        }
    }

    @Test func erklaerbittenUndHausfragenBehaltenDasRichtigeThema() throws {
        for suche in [Lernsuche(kanton: .luzern, stufe: 1), Lernsuche(kanton: .bern, stufe: 6)] {
            for (satz, id, beleg) in [
                ("Kannst du mir bitte den Begriff „Radius“ erklären?", "rund-radius", "Mittelpunkt"),
                ("Was ist mit Verdunstung gemeint?", "natur-verdunstung", "Dampf"),
                ("Ich verstehe das Wort «Magma» nicht.", "erde-vulkan", "Erdinneren"),
                ("Was versteht man unter dem Begriff relative Häufigkeit?", "daten-anteil", "Anteil"),
                ("Erklär mir das Wort Ja-Nein-Frage bitte!", "satz-frage", "Verb"),
                ("Was meint man mit Teiler?", "zahlreihe-teiler", "ohne Rest")
            ] {
                let f = try #require(suche.auskunft(satz).faden)
                #expect(f.karte?.id == id && f.text.contains(beleg))
                #expect(suche.auskunft("Warum?", nach: f).faden == f.wechseln(.warum))
            }
        }
        var blatt = Hausblatt(kanton: .bern, klasse: 6)
        let suche = Lernsuche(kanton: .bern, stufe: 6)
        blatt.auftrag = "Was ist mit Verdunstung gemeint?"
        let haus = try #require(Lernsuche.Hausfund(blatt, in: suche))
        #expect(haus.öffnen(.bern, 6)?.faden?.karte?.id == "natur-verdunstung")
        #expect(haus.öffnen(.bern, 5) == nil && haus.öffnen(.luzern, 6) == nil)
    }

    @Test func wortfragenZeigenDieVerschiedenenBedeutungen() {
        for stufe in [1, 6] {
            let suche = Lernsuche(kanton: .bern, stufe: stufe)
            let echo = Lernstation.sachwissen.filter { $0.begriff == "Echo" }
                .sorted { (abs(stufe - $0.klasse), $0.code) < (abs(stufe - $1.klasse), $1.code) }
            let codes = Set(echo.map(\.code))
            #expect(codes.contains("MU.1.A.1.a") && codes.contains("NMG.4.2.d"))
            let satz = "Was ist mit «Echo» gemeint?"
            let antwort = suche.auskunft(satz)
            #expect(antwort.faden == nil && antwort.sachwissen == echo)
            #expect(suche.sachbegriffe(satz) == echo)
            let tropfen = suche.auskunft("Was heisst der Begriff Kondensation?")
            #expect(tropfen.faden?.karte?.id == "natur-kondensation")
            #expect(tropfen.sachwissen.contains { $0.code == "NMG.2.2.f" })
            let teilen = suche.auskunft("Was heisst das Wort «teilen»?")
            #expect(teilen.faden == nil)
            if case .nachfragen(let wahl) = teilen.antwort {
                #expect(wahl.map(\.lektion.fach) == [.mathematik, .bne, .informatik])
            } else { Issue.record("Die Lesarten von teilen fehlen.") }
            for (wort, beleg) in [("Znüni", "Vormittag"), ("Billett", "Fahrkarte"), ("Guetzli", "Keks"),
                                  ("Velo", "Fahrrad"), ("Retourgeld", "zurück"), ("Rückgeld", "zurück"),
                                  ("Wechselgeld", "zurück")] {
                let alltag = suche.auskunft("Ich verstehe das Wort «\(wort)» nicht.")
                #expect(alltag.faden?.text.contains(beleg) == true)
                #expect(alltag.faden == suche.auskunft("Was bedeutet \(wort)?").faden)
            }
        }
    }

    @Test func begriffsfragenLassenKeineZusaetzeUnterDenTischFallen() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 3)
        let vorher = try #require(suche.auskunft("Radius").faden)
        for (satz, ziel) in [
            ("Was bedeutet das Wort «Raduis»?", Lernsuche.Ergebnis.unbekannt),
            ("Was bedeutet das Wort «Radius» oder «Durchmesser»?", .unbekannt),
            ("Ich verstehe den Begriff kein Radius nicht.", .unbekannt),
            ("Was ist mit -1 Primzahl gemeint?", .unbekannt),
            ("Was ist mit Marsstaub gemeint?", .unbekannt),
            ("Was bedeutet das Wort Radius heute?", .zeitabhängig),
            ("Was bedeutet das Wort Radius? Ich habe Angst.", .hilfe),
            ("Was bedeutet das Wort Echo? a@example.org", .persönlich),
            ("Was bedeutet das Wort Echo? Ich wohne", .persönlich)
        ] {
            let a = suche.auskunft(satz, nach: vorher)
            #expect(a.antwort == ziel && a.faden == nil && !a.fortsetzung, "\(satz)")
            #expect(a.sachwissen.isEmpty && a.stellen.isEmpty && a.sprache.isEmpty)
            #expect(a.vorschläge.isEmpty && a.bild == nil && a.vergleich == nil && a.lesefragen.isEmpty)
            #expect(suche.sachbegriffe(satz).isEmpty)
        }
    }
}
