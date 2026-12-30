import Foundation
import Testing
import TaskEngine

struct FreiversuchTests {
    private let ziel = "mathematik-1-paare-zusatz"

    /// Bei jeder Eingabe liegen Speichern und Wiederaufnahme in getrennten Sitzungen.
    private struct Probe {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        var heft = Lernreise()
        var datei: URL { basis.appendingPathComponent("Lernreise/hase.json") }

        func ort(_ profil: String = "hase") throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }

        func entfernen() { try? FileManager.default.removeItem(at: basis) }

        mutating func weiter(_ aktion: Lernreise.Aktion, zeit: Int64 = 100) throws {
            var neu = heft
            try #require(neu.anwenden(aktion, zeit: zeit) == true)
            try ort().speichern(neu, nach: heft)
            heft = try ort().laden()
            try #require(heft == neu)
            #expect(heft.bericht() == neu.bericht())
        }

        mutating func frei(_ id: Freiheft.Kennung, _ schritt: Freiheft.Schritt, zeit: Int64 = 100) throws {
            try weiter(.freiversuchV1(id, schritt), zeit: zeit)
        }

        func gesperrt(_ id: Freiheft.Kennung, _ schritt: Freiheft.Schritt) throws {
            var probe = heft
            #expect(probe.anwenden(.freiversuchV1(id, schritt), zeit: 0) == false)
            #expect(probe == heft)
            #expect(try ort().laden() == heft)
        }
    }

    /// Die Daten im äusseren JSON sind in Base64 eingebettet.
    /// Nur der dekodierte Inhalt der Hülle zeigt den wirklichen Journaleintrag.
    private struct Hülle: Codable {
        let daten: Data
        let summe: String
    }

    private func befund(_ eingabe: String) throws -> Freifrage.Befund {
        let frage = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let ergebnis) = frage.prüfen(eingabe) else {
            throw Fehler.keineZuordnung
        }
        return ergebnis
    }

    private enum Fehler: Error { case keineZuordnung }

    @Test func bestaetigteRueckfrageAuslassenUndKorrekturUeberJedenNeustart() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")), zeit: 110)
        try p.frei(id, .hilfe(1), zeit: 112)
        try p.frei(id, .rückfrageV1(.öffnen(.auftrag)), zeit: 113)
        try p.frei(id, .rückfrageV1(.vorlesen(.auftrag)), zeit: 114)
        let hinweis = try #require(p.heft.weiterlernen.first { $0.weg == .frei(id) }?.hinweis)
        #expect(hinweis.contains("Danach siehst du deinen Tipp wieder.") && !hinweis.contains("Tipp ist offen"))
        let offen = try #require(p.heft.kurzberichte.first)
        #expect(offen.berichtszeit == 110 && offen.zeitbezug == "Erste Abgabe")
        #expect(offen.bericht.contains("zweite Eingabe ist noch offen"))
        #expect(offen.bericht.contains("Prüfhinweis zur ersten Abgabe kann bei der Wahl helfen"))
        #expect(offen.bericht.contains("Noch offen. Vorlesen angefragt."))
        try p.gesperrt(id, .abgeben(befund("1")))
        let position = try #require(offen.klärung.offen?.optionen.firstIndex(of: "Die Kinder mit Billett"))
        try p.frei(id, .rückfrageV1(.bestätigen(.auftrag, position)), zeit: 115)
        try p.frei(id, .rückfrageV1(.öffnen(.grundlage)), zeit: 116)
        try p.frei(id, .rückfrageV1(.auslassen(.grundlage)), zeit: 117)
        try p.frei(id, .frageHören, zeit: 118)
        try p.frei(id, .abgeben(befund("0001")), zeit: 120)
        let b = try #require(p.heft.kurzberichte.first)
        #expect(b.berichtszeit == 120 && b.zeitbezug == "Zweite Abgabe" && b.üben && b.fertig)
        #expect(b.abgaben.map(\.hilfen) == [0, 1] && b.abgaben.map(\.vorlesen) == [false, true])
        #expect(b.abgaben.map(\.befund.passt) == [false, true])
        #expect(b.klärung.blätter.map(\.vorlesen) == [true, false])
        #expect(b.klärung.blätter.first?.passt == false && b.klärung.blätter.last?.ausgelassen == true)
        #expect(b.klärung.blätter.last?.passt == nil)
        #expect(!b.bericht.contains("zweite Eingabe ist noch offen") && !p.heft.bericht().contains("0001"))
        #expect(p.heft.weiterlernen.isEmpty && p.heft.verlauf.isEmpty)
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let t = try #require(p.heft.tagesideen([w], jetzt: 86_520).first?.wiederaufnahme)
        #expect(t.fällig && t.grund.contains("zum Auftrag") && t.teil == .anwenden)
        let antwort = p.heft.zieljournal.nächste(ziel, t.teil)
        try p.weiter(.zielwegV1(antwort, .beginnen), zeit: 86_520)
        #expect(p.heft.tagesideen([w], jetzt: 86_520).first?.fällig == true)
        try p.weiter(.zielwegV1(antwort, .abgeben(.tastatur(.ziel))), zeit: 86_521)
        #expect(p.heft.tagesideen([w], jetzt: 86_521).first?.wiederaufnahme == nil)
        #expect(p.heft.kurzberichte.first == b)
    }

    @Test func nachEigenerAngabeOhneKorrekturKeineBehauptungUeberEineWahl() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")))
        try p.frei(id, .rückfrageV1(.angeben(.auftrag)))
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        #expect(p.heft.tagesideen([w], jetzt: 100).first?.grund.contains("angegeben") == true)
        try p.frei(id, .vergleichen, zeit: 0)
        let b = try #require(p.heft.kurzberichte.first)
        #expect(b.berichtszeit == 0 && b.zeitbezug == "Lösung zum Vergleich geöffnet")
        #expect(b.bericht.contains("Eigene Angabe zum ersten Versuch") && !b.bericht.contains("Rückfragen"))
        #expect(!b.bericht.contains("Korrektur") && !b.bericht.contains("zweite Eingabe ist noch offen"))
        #expect(p.heft.bericht().contains("Lösung zum Vergleich geöffnet · Zeit offen"))
        let plan = try #require(p.heft.tagesideen([w], jetzt: 180_000).first)
        #expect(plan.zeitOffen && !plan.fällig && plan.grund.contains("Ob du selbst verglichen hast, bleibt offen."))
    }

    @Test func freiKorrekturNachNeustartTrenntHilfenUndBewahrtKeineEingabetexte() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        let frage = try #require(Freifrage.finden(ziel))
        let leer = p.heft.bericht()
        try p.frei(id, .beginnen)
        #expect(p.heft.bericht() == leer)
        try p.frei(id, .abgeben(befund("5")), zeit: 110)
        let erster = try #require(p.heft.freiheft.letztes(ziel, ort: .luzern))
        #expect(!erster.fertig && erster.abgaben.count == 1)
        #expect(erster.abgaben.first?.befund.passt == false)
        let offen = p.heft.bericht()
        #expect(offen.contains("1970-01-01T00:01:50Z"))
        #expect(offen.contains("Der Eintrag passt hier noch nicht."))
        #expect(!offen.contains("Noch keine bestätigten Antworten."))
        #expect(!offen.contains("Nach dem Prüfhinweis"))
        try p.frei(id, .hilfe(1), zeit: 112)
        try p.frei(id, .hilfe(2), zeit: 113)
        try p.frei(id, .frageHören, zeit: 114)
        #expect(p.heft.bericht() == offen)
        try p.frei(id, .abgeben(befund("0001")), zeit: 120)
        try p.frei(id, .zeigen, zeit: 130)
        try p.frei(id, .einschätzen(.erklärt), zeit: 140)
        let b = try #require(p.heft.freiheft.letztes(ziel, ort: .luzern))
        #expect(b.abgaben.first == erster.abgaben.first)
        #expect(b.abgaben.map(\.befund.passt) == [false, true])
        #expect(b.abgaben.map(\.hilfen) == [0, 2])
        #expect(b.abgaben.map(\.vorlesen) == [false, true])
        #expect(b.abschluss == 120 && b.wechsel && b.eindruck == .erklärt)
        #expect(b.üben && !b.selbstVerglichen)
        #expect(p.heft.verlauf.isEmpty && p.heft.kapitelnotizen.isEmpty)
        let text = try await Reiseablage.gemeinsam.bericht(p.ort(), erwartet: p.heft)
        for belegt in [frage.frage, "1970-01-01T00:02:00Z", "Erster Versuch", "Weder Tipp noch Beispiel",
                       "Nach dem Prüfhinweis", "Tipp und Beispiel geöffnet.", "Vorlesen angefragt.",
                       "Vergleich zur zweiten Aufgabe geöffnet.", "Eigene Angabe · Ich habe meinen Weg erklärt.",
                       "selbstständige Anwendung bleiben offen"] {
            #expect(text.contains(belegt))
        }
        for ausgelassen in ["0001", "hase", frage.tipp, frage.beispiel, frage.zeigen, frage.vergleich] {
            #expect(!text.contains(ausgelassen))
        }
        let hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: p.datei))
        let journal = String(decoding: hülle.daten, as: UTF8.self)
        #expect(journal.contains("freiversuchV1") && journal.contains(ziel))
        for wert in ["0001", "\"5\"", frage.frage, frage.auflösung, frage.vergleich] {
            #expect(!journal.contains(wert))
        }
        let neu = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(neu, .beginnen, zeit: 150)
        try p.gesperrt(id, .vergleichen)
        #expect(p.heft.freiheft.blätter.first == b)
        #expect(p.heft.freiheft.blätter.last?.abgaben.isEmpty == true)
        #expect(p.heft.bericht() == text)
    }

    @Test func freiSelbstvergleichOhneAbgabeErfindetKeinErgebnis() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        let frage = try #require(Freifrage.finden(ziel))
        let leer = p.heft.bericht()
        try p.frei(id, .beginnen)
        try p.frei(id, .frageHören)
        try p.frei(id, .hilfe(1))
        #expect(p.heft.bericht() == leer)
        try p.frei(id, .vergleichen, zeit: 0)
        let blatt = try #require(p.heft.freiheft.letztes(ziel, ort: .luzern))
        #expect(blatt.selbstVerglichen && blatt.fertig && blatt.abgaben.isEmpty)
        #expect(blatt.eindruck == nil && !blatt.wechsel)
        let text = p.heft.bericht()
        for teil in [frage.frage, "Zeit offen", "Lösung zum eigenen Vergleich geöffnet.",
                     "Hilfestufe 1 von 2.", "Vorlesen angefragt."] {
            #expect(text.contains(teil))
        }
        for teil in ["Erster Versuch", "Der Eintrag passt", "Eigene Angabe", "Noch keine bestätigten Antworten."] {
            #expect(!text.contains(teil))
        }
        try p.gesperrt(id, .abgeben(befund("1")))
        try p.gesperrt(id, .einschätzen(.erklärt))
    }

    @Test func freiSelbstvergleichNachErstemFehlerLaesstDiesenStehen() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("5")))
        try p.frei(id, .hilfe(1))
        try p.frei(id, .vergleichen)
        let blatt = try #require(p.heft.freiheft.letztes(ziel, ort: .luzern))
        #expect(blatt.abgaben.count == 1 && blatt.selbstVerglichen)
        #expect(blatt.abgaben.first?.hilfen == 0 && blatt.hilfen == 1)
        let text = p.heft.bericht()
        #expect(text.contains("Der Eintrag passt hier noch nicht."))
        #expect(text.contains("Beim Vergleich · Hilfestufe 1 von 2."))
        #expect(!text.contains("Nach dem Prüfhinweis"))
        #expect(!text.contains("Der Eintrag passt zu einer hinterlegten Lösung."))
    }

    @Test func hilfenBeimVergleichUndFreiwilligeEinschaetzungBleibenGetrennt() throws {
        let fehlt = "Zur zweiten Aufgabe ist keine eigene Einschätzung eingetragen."
        let offen = "Du kannst die zweite Aufgabe noch einschätzen."
        var ohneAbgabe = 0, nachAbgabe = 0, fortgesetzt = 0, neuBegonnen = 0

        func prüfe(_ ort: Reisekanton, zuerst: Bool, stufe: Int, ton: Bool) throws {
            var p = Probe()
            defer { p.entfernen() }
            if ort != p.heft.kanton { try p.weiter(.profil(ort, 1)) }
            let id = p.heft.freiheft.nächste(ziel, ort: ort)
            try p.frei(id, .beginnen)
            if zuerst { try p.frei(id, .abgeben(befund("5")), zeit: 101) }
            let vorher = try #require(p.heft.freiheft.letztes(ziel, ort: ort))
            if stufe >= 1 { try p.frei(id, .hilfe(1), zeit: 102) }
            if stufe == 2 { try p.frei(id, .hilfe(2), zeit: 103) }
            if ton { try p.frei(id, .frageHören, zeit: 104) }
            let vorVergleich = try #require(p.heft.freiheft.letztes(ziel, ort: ort))
            #expect(!vorVergleich.text.contains("Beim Vergleich ·"))
            if zuerst && stufe == 1 && ton {
                #expect(vorVergleich.text.contains("Nach der ersten Abgabe · Tipp geöffnet · Vorlesen angefragt."))
            }
            try p.frei(id, .vergleichen, zeit: 105)
            let b = try #require(p.heft.freiheft.letztes(ziel, ort: ort))
            #expect(b.selbstVerglichen && b.abgaben == vorher.abgaben)
            #expect(!b.text.contains("Die zweite Eingabe ist noch offen.") && !b.text.contains("Nach der ersten Abgabe ·"))
            if zuerst {
                try #require(b.abgaben.count == 1)
                #expect(b.abgaben[0].ohneHilfe && !b.abgaben[0].befund.passt)
                #expect(b.text.contains("Weder Tipp noch Beispiel geöffnet."))
            } else {
                try #require(b.abgaben.isEmpty)
                #expect(!b.text.contains("Erster Versuch"))
            }
            let zeile = "Beim Vergleich · Hilfestufe \(stufe) von 2." + (ton ? " Vorlesen angefragt." : "")
            let blick = try #require(p.heft.zielübersicht(kanton: ort, klasse: 1).first { $0.id == ziel })
            let verlauf = try #require(blick.einträge.first { $0.id == "kurz" })
            let auszug = try #require(p.heft.bericht(teile: [.kurz]))
            for text in [b.text, b.bericht, verlauf.hilfen, auszug, p.heft.bericht()] {
                try #require(text.components(separatedBy: "Beim Vergleich · Hilfestufe").count == 2)
                #expect(text.contains(zeile))
                #expect(text.components(separatedBy: "Vorlesen angefragt.").count == (ton ? 2 : 1))
                #expect(!text.contains("Nach dem Prüfhinweis ·") && !text.contains("Die zweite Eingabe ist noch offen."))
                #expect(!text.contains("Der Eintrag passt zu einer hinterlegten Lösung."))
            }
            if zuerst { nachAbgabe += 1 } else { ohneAbgabe += 1 }

            try p.frei(id, .zeigen, zeit: 106)
            let anderer: Reisekanton = ort == .bern ? .luzern : .bern
            try p.weiter(.profil(anderer, 1), zeit: ton ? 90 : 107)
            #expect(p.heft.weiterlernen.isEmpty)
            #expect(!p.heft.freiheft.hinweis(ziel, ort: anderer, jetzt: 108).contains(offen))
            try p.weiter(.profil(ort, 1), zeit: 108)
            let hinweis = p.heft.freiheft.hinweis(ziel, ort: ort, jetzt: 108)
            try #require(hinweis.contains(offen) && hinweis.contains("freiwillig"))
            #expect(hinweis.contains("unklar") == ton)
            #expect(p.heft.weiterlernen.first?.weg == .frei(id))
            let offenBlick = try #require(p.heft.zielübersicht(kanton: ort, klasse: 1).first { $0.id == ziel })
            let offenZeile = try #require(offenBlick.einträge.first { $0.id == "kurz" })
            #expect(offenZeile.hilfen.contains(fehlt))
            #expect(p.heft.bericht().contains(fehlt) && !p.heft.bericht().contains(offen))

            var neu = p.heft
            let nächste = neu.freiheft.nächste(ziel, ort: ort)
            try #require(neu.anwenden(.freiversuchV1(nächste, .beginnen), zeit: 109) == true)
            #expect(neu.anwenden(.freiversuchV1(id, .einschätzen(.erklärt)), zeit: 110) == false)
            #expect(neu.weiterlernen.first?.weg == .frei(nächste))
            #expect(!neu.freiheft.hinweis(ziel, ort: ort, jetzt: 110).contains(offen))
            #expect(neu.bericht().contains(fehlt) && !neu.bericht().contains(offen))
            neuBegonnen += 1

            try p.frei(id, .einschätzen(.versucht), zeit: 109)
            try #require(p.heft.weiterlernen.isEmpty)
            #expect(!p.heft.freiheft.hinweis(ziel, ort: ort, jetzt: 109).contains(offen))
            let fertig = try #require(p.heft.bericht(teile: [.kurz]))
            #expect(!fertig.contains(fehlt) && fertig.contains(Freiheft.Eindruck.versucht.text))
            #expect(fertig.components(separatedBy: zeile).count == 2)
            fortgesetzt += 1
        }

        for ort in Reisekanton.allCases {
            for zuerst in [false, true] {
                for stufe in 0...2 {
                    for ton in [false, true] {
                        try prüfe(ort, zuerst: zuerst, stufe: stufe, ton: ton)
                    }
                }
            }
        }
        #expect(ohneAbgabe == 12 && nachAbgabe == 12 && fortgesetzt == 24 && neuBegonnen == 24)
        print("FREIVERGLEICH-V1", ohneAbgabe, nachAbgabe, fortgesetzt, neuBegonnen)
    }

    @Test func freiKantonUndKlasseTrennenOffeneUndGeschlosseneAufgaben() throws {
        var p = Probe()
        defer { p.entfernen() }
        let lu = p.heft.freiheft.nächste(ziel, ort: .luzern)
        let be = p.heft.freiheft.nächste(ziel, ort: .bern)
        try p.frei(lu, .beginnen)
        try p.frei(lu, .abgeben(befund("5")))
        let offen = try #require(p.heft.freiheft.letztes(ziel, ort: .luzern))
        try p.weiter(.profil(.luzern, 2))
        try p.gesperrt(lu, .abgeben(befund("1")))
        try p.weiter(.profil(.bern, 1))
        try p.gesperrt(lu, .vergleichen)
        #expect(p.heft.freiheft.letztes(ziel, ort: .bern) == nil)
        try p.frei(be, .beginnen)
        try p.frei(be, .vergleichen)
        let vergleich = try #require(p.heft.freiheft.letztes(ziel, ort: .bern))
        #expect(vergleich.schonBearbeitet && vergleich.selbstVerglichen && vergleich.abgaben.isEmpty)
        try p.weiter(.profil(.luzern, 1))
        #expect(p.heft.freiheft.letztes(ziel, ort: .luzern) == offen)
        try p.frei(lu, .abgeben(befund("1")))
        #expect(p.heft.freiheft.letztes(ziel, ort: .luzern)?.abgaben.count == 2)
        #expect(p.heft.freiheft.letztes(ziel, ort: .bern) == vergleich)
        let text = p.heft.bericht()
        #expect(text.contains("ohne Auswahl · Luzern · 1. Klasse"))
        #expect(text.contains("ohne Auswahl · Bern · 1. Klasse"))
    }

    @Test func freiKeineKorrekturInSpielModultestOderLegeweg() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        let antwort = try befund("1")
        try p.weiter(.klassenmathe)
        try p.weiter(.wählen(1))
        try p.gesperrt(id, .abgeben(antwort))
        try p.weiter(.beenden)
        let bilanz = try #require(Jahresbilanz(heft: p.heft, fach: .mathematik))
        try p.weiter(bilanz.start)
        try p.weiter(.tipp)
        try p.gesperrt(id, .hilfe(1))
        try p.weiter(.beenden)
        let pausen = p.heft.pausen
        #expect(pausen.count == 2)
        try p.weiter(.legewegV1(.öffnen(.start)))
        try p.gesperrt(id, .vergleichen)
        try p.weiter(.legewegV1(.schliessen))
        try p.frei(id, .abgeben(antwort))
        #expect(p.heft.pausen == pausen && p.heft.verlauf.isEmpty)
        #expect(p.heft.freiheft.letztes(ziel, ort: .luzern)?.abgaben.first?.hilfen == 0)
        let modul = try #require(pausen.last)
        try p.weiter(.fortsetzen(modul.nummer))
        #expect(p.heft.runde == modul)
    }

    @Test func freiFremderZeitruecklaufBleibtBeimNeuladenBekannt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("1")), zeit: 120)
        let vorher = p.heft.freiheft.hinweis(ziel, ort: .luzern, jetzt: 86_520)
        #expect(vorher.contains("mindestens ein Tag"))
        try p.gesperrt(id, .hilfe(1))
        #expect(p.heft.freiheft.hinweis(ziel, ort: .luzern, jetzt: 86_520) == vorher)
        try p.weiter(.profil(.bern, 3), zeit: 101)
        try p.weiter(.profil(.luzern, 1), zeit: 86_520)
        #expect(p.heft.freiheft.hinweis(ziel, ort: .luzern, jetzt: 86_520).contains("unklar"))
        #expect(p.heft.freiheft.letztes(ziel, ort: .luzern)?.abschluss == 120)
    }

    @Test func freiKonfliktBeiZeitgleicherAbgabeUndSpaetererLoeschung() async throws {
        var p = Probe()
        defer { p.entfernen() }
        let alt = try p.ort()
        let vogel = try p.ort("vogel")
        let ablage = Reiseablage.gemeinsam
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        let start = p.heft
        var abweichend = start
        let fehler = try befund("5")
        try #require(abweichend.anwenden(.freiversuchV1(id, .abgeben(fehler)), zeit: 100) == true)
        try vogel.speichern(start, nach: Lernreise())
        try vogel.speichern(abweichend, nach: start)
        try p.frei(id, .abgeben(befund("1")))
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(abweichend, nach: start) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(start) }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await ablage.bericht(alt, erwartet: start)
        }
        let aktuell = p.heft
        #expect(try alt.laden() == aktuell)
        try await ablage.löschen(p.ort(), erwartet: aktuell)
        #expect(!FileManager.default.fileExists(atPath: p.datei.path))
        let neu = try p.ort()
        #expect(try neu.laden() == Lernreise())
        try neu.speichern(start, nach: Lernreise())
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.speichern(abweichend, nach: start) }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.löschen(start) }
        #expect(try neu.laden() == start)
        #expect(try vogel.laden() == abweichend)
    }

    @Test func freiUngueltigerBefundMitPassenderPruefsummeBleibtGesperrt() throws {
        var p = Probe()
        defer { p.entfernen() }
        let id = p.heft.freiheft.nächste(ziel, ort: .luzern)
        try p.frei(id, .beginnen)
        try p.frei(id, .abgeben(befund("1")))
        let hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: p.datei))
        let journal = String(decoding: hülle.daten, as: UTF8.self)
        let defekt = journal.replacingOccurrences(of: "\"position\":0", with: "\"position\":99")
        try #require(defekt != journal)
        let daten = Data(defekt.utf8)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let roh = try encoder.encode(Hülle(daten: daten, summe: daten.base64EncodedString()))
        try roh.write(to: p.datei)
        let ort = try p.ort()
        #expect(throws: Reisespeicher.Fehler.beschädigt) { _ = try ort.laden() }
        #expect(throws: Reisespeicher.Fehler.geändert) { try ort.löschen(p.heft) }
        #expect(try Data(contentsOf: p.datei) == roh)
    }
}
