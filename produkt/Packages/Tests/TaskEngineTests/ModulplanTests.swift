import Foundation
import Testing
@testable import TaskEngine

struct ModulplanTests {
    private let tag: Int64 = 86_400
    private let ziel = "ma-1-doppelt"

    private func plan(_ h: Lernreise, _ zeit: Int64, unsicher: Bool = false) throws -> Jahresbilanz {
        try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: zeit, uhrUnsicher: unsicher,
                                   auswahl: .mitAnwendung))
    }

    private func stand(_ h: Lernreise, _ zeit: Int64, unsicher: Bool = false) throws -> Modulplan {
        let b = try plan(h, zeit, unsicher: unsicher)
        return try #require(b.abschnitte.first { $0.id == ziel }?.plan)
    }

    private func versuch(_ h: inout Lernreise, _ zeit: Int64, tipp: Bool = false,
                         passend: Bool = true, ende: Int64? = nil) throws {
        let start = try #require(try plan(h, zeit).einzelfrage(ziel))
        try #require(h.anwenden(start, zeit: zeit) == true)
        let k = try #require(h.runde?.karte)
        if tipp { try #require(h.anwenden(.tipp, zeit: zeit) == true) }
        let wahl = passend ? k.richtig : (k.richtig + 1) % 3
        for a: Lernreise.Aktion in [.wählen(wahl), .prüfen, .weiter, .beenden] {
            try #require(h.anwenden(a, zeit: ende ?? zeit) == true)
        }
    }

    @Test func anwendungNachEchterPauseFuehrtZuEinemDreiUndSiebenTagen() throws {
        var h = Lernreise()
        try versuch(&h, 10)
        #expect(try stand(h, 10).tage == 1)
        #expect(try stand(h, 9 + tag).fällig == false)
        #expect(try stand(h, 10 + tag).fällig)
        #expect(try plan(h, 10 + tag).vorschlag.id == ziel)
        try versuch(&h, 10 + tag)
        let weiter = try stand(h, 10 + tag)
        #expect(weiter.tage == 3 && weiter.frage.variante == "C")
        #expect(weiter.fälligAb == 10 + 4 * tag)
        #expect(try stand(h, 9 + 4 * tag).fällig == false)
        try versuch(&h, 10 + 4 * tag)
        let danach = try stand(h, 10 + 4 * tag)
        #expect(danach.tage == 7 && danach.wiederholung && danach.frage.variante == "A")
        #expect(danach.fälligAb == 10 + 11 * tag)
        try versuch(&h, 10 + 11 * tag)
        #expect(try stand(h, 10 + 11 * tag).tage == 7)
        #expect(try stand(h, 10 + 11 * tag).frage.variante == "B")
    }

    @Test func frueheBekannteOderOffenGebliebeneKarteVerlaengertNicht() throws {
        var h = Lernreise()
        try versuch(&h, 10)
        try versuch(&h, 11)
        #expect(try stand(h, 11).fälligAb == 10 + tag)
        try versuch(&h, 12, ende: 12 + tag)
        #expect(try stand(h, 12 + tag).tage == 1)
        #expect(try stand(h, 12 + tag).fälligAb == 10 + tag)
        #expect(try stand(h, 12 + tag).fällig)
        try versuch(&h, 12 + 2 * tag)
        #expect(try stand(h, 12 + 2 * tag).tage == 1)
        #expect(try stand(h, 12 + 2 * tag).wiederholung == true)
        #expect(try stand(h, 12 + 2 * tag).fälligAb == 12 + 3 * tag)
    }

    @Test func kartentippFehlerUndAuslassenUnterbrechenDieFrist() throws {
        var h = Lernreise()
        try versuch(&h, 1)
        try versuch(&h, 1 + tag, tipp: true)
        #expect(try stand(h, 1 + tag).tage == nil)
        #expect(try plan(h, 1 + tag).vorschlag.empfehlung == .neuerVersuch)
        try versuch(&h, 2 + tag, passend: false)
        #expect(try stand(h, 2 + tag).tage == nil)
        #expect(try plan(h, 2 + tag).vorschlag.empfehlung == .eingabePrüfen)
        try versuch(&h, 3 + tag)
        #expect(try stand(h, 3 + tag).tage == 1)
        let start = try #require(try plan(h, 4 + tag).einzelfrage(ziel))
        for a: Lernreise.Aktion in [start, .tipp, .wählen(0), .modulAuslassenV1, .beenden] {
            try #require(h.anwenden(a, zeit: 4 + tag) == true)
        }
        let p = try stand(h, 4 + tag)
        #expect(p.zuletztÜbersprungen && p.übersprungen == 1 && p.tage == nil)
        #expect(h.verlauf.count == 4)
        #expect(try plan(h, 8 * tag).vorschlag.grund.contains("übersprungen"))
    }

    @Test func beiMehrerenOffenenFragenKommtDieLaengstePauseZuerst() throws {
        var h = Lernreise()
        let beginn = try plan(h, 12)
        #expect(beginn.vorschlag.id == "mathematik-1-paare-zusatz")
        for schritt: Lernreise.Aktion in [beginn.start, .modulAuslassenV1, .modulAuslassenV1, .beenden] {
            try #require(h.anwenden(schritt, zeit: 12) == true)
        }
        let nächste = try plan(h, 13)
        #expect(nächste.vorschlag.id == beginn.vorschlag.id)
        let einzel = try #require(nächste.einzelfrage(beginn.vorschlag.id))
        for schritt: Lernreise.Aktion in [einzel, .modulAuslassenV1, .beenden] {
            try #require(h.anwenden(schritt, zeit: 13) == true)
        }
        #expect(try plan(h, 14).vorschlag.id == ziel)
        #expect(h.verlauf.isEmpty)
    }

    @Test func dreiRundenImErstenJahrMitFehlerhinweisUndUnbekannterZeit() throws {
        var h = Lernreise()
        for wort in ["Dosen", "Eier"] {
            let b = try plan(h, 0)
            try #require(h.anwenden(b.start, zeit: 0) == true)
            #expect(h.runde?.karte?.frage.contains(wort) == true)
            for aktion: Lernreise.Aktion in [.modulAuslassenV1, .modulAuslassenV1, .beenden] {
                try #require(h.anwenden(aktion, zeit: 0) == true)
            }
        }
        let b = try plan(h, 0)
        try #require(h.anwenden(b.start, zeit: 0) == true)
        let k = try #require(h.runde?.karte)
        #expect(k.frage.contains("Becher") && k.antworten.first == "2")
        for aktion: Lernreise.Aktion in [.wählen(0), .prüfen, .weiter, .modulAuslassenV1, .beenden] {
            try #require(h.anwenden(aktion, zeit: 0) == true)
        }
        #expect(h.bericht().contains("siebte") && h.bericht().contains("Zeit offen"))
        #expect(!h.bericht().contains("1970-01-01"))
        #expect(try plan(h, 1).vorschlag.plan?.wechsel.contains("Wiederholung") == true)
    }

    @Test func falscheUhrUndGrenzenBelegenKeinenAbstand() throws {
        var h = Lernreise()
        try versuch(&h, 100)
        #expect(try stand(h, 100 + tag, unsicher: true).fälligAb == nil)
        #expect(try stand(h, 9).fälligAb == nil)
        #expect(try stand(h, Int64.max).fälligAb == nil)
        try versuch(&h, 8)
        #expect(try stand(h, 8).tage == 1)
        try versuch(&h, 0)
        #expect(try stand(h, tag).fälligAb == nil)
        try versuch(&h, 253_402_300_799)
        #expect(try stand(h, 253_402_300_799).fälligAb == nil)
        #expect(try stand(h, 253_402_300_799).zeittext?.contains("unklar") == true)
    }

    @Test func wiederaufnahmeImAnderenKantonBehaeltDieFrageOhneVorgriff() throws {
        var h = Lernreise()
        let luzern = try plan(h, 1)
        try #require(h.anwenden(luzern.start, zeit: 1) == true)
        try #require(h.anwenden(.tipp, zeit: 2) == true)
        try #require(h.anwenden(.beenden, zeit: 3) == true)
        let pause = try plan(h, 4)
        #expect(pause.start == .fortsetzen(1) && pause.einzelfrage(ziel) == nil)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 4) == true)
        let bern = try plan(h, 5)
        #expect(bern.abschnitte.map(\.frage.variante) == ["B", "A"])
        try #require(h.anwenden(.fortsetzen(1), zeit: 6) == true)
        #expect(h.runde?.tipp == true && h.kanton == .luzern && h.modulspuren.count == 1)
        for a: Lernreise.Aktion in [.modulAuslassenV1, .modulAuslassenV1, .beenden, .profil(.bern, 1)] {
            try #require(h.anwenden(a, zeit: 7) == true)
        }
        let neu = try plan(h, 8)
        #expect(neu.abschnitte.allSatisfy { $0.frage.variante == "B" && $0.abgaben == 0 && $0.plan?.übersprungen == 0 })
        #expect(h.verlauf.isEmpty)
    }

    @Test func uebersprungeneAltrundenUndDritteFrageUeberstehenJedenNeustart() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
        var h = try datei.laden()
        func schritt(_ a: Lernreise.Aktion) throws {
            let alt = h
            try #require(h.anwenden(a, zeit: 80) == true)
            try datei.speichern(h, nach: alt)
            let neu = try datei.laden()
            #expect(h == neu)
            h = neu
        }
        for variante in ["A", "B"] {
            let p = try stand(h, 80)
            #expect(p.frage.variante == variante && !p.wiederholung)
            try schritt(.modultestV1(.mathematik, ["modul-v1-" + variante + "-" + ziel]))
            try schritt(.tipp)
            try schritt(.modulAuslassenV1)
            try schritt(.beenden)
        }
        let c = try stand(h, 80)
        #expect(c.frage.variante == "C" && !c.wiederholung && c.übersprungen == 2)
        try schritt(try #require(try plan(h, 80).einzelfrage(ziel)))
        let k = try #require(h.runde?.karte)
        try schritt(.wählen(k.richtig))
        try schritt(.beenden)
        try schritt(try plan(h, 80).start)
        #expect(h.runde?.karte == k && h.runde?.wahl == k.richtig)
        try schritt(.prüfen)
        try schritt(.weiter)
        try schritt(.beenden)
        #expect(h.verlauf.count == 1 && h.verlauf.first?.passt == true)
        #expect(!h.bericht().contains("modul-v1-A-") && !h.bericht().contains("modul-v1-B-"))
        #expect(try stand(h, 80).wiederholung)
        #expect(try stand(h, 80).frage.variante == "A")
    }

    @Test func offeneModulfrageUeberUhrgrenzePlantKeinePause() throws {
        for beginn: Int64 in [0, 100_000] {
            var h = Lernreise()
            try versuch(&h, beginn, ende: 1)
            let zeit = 1 + tag
            let p = try stand(h, zeit)
            #expect(p.fälligAb == nil)
            #expect(!p.fällig)
            for art: Jahresbilanz.Auswahl in [.grundpaar, .mitAnwendung] {
                let b = try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: zeit, auswahl: art))
                let a = try #require(b.abschnitte.first { $0.id == ziel })
                #expect(a.empfehlung == .zeitOffen)
                #expect(a.abgaben == 1 && a.passendOhneKartentipp == 1)
                #expect(a.grund.contains("unklar"))
            }
            let blick = Wiederblick(h, jetzt: zeit)
            #expect(blick.zeitUnklar)
            #expect(blick.punkte.allSatisfy { $0.art != "Modulfrage" })
        }
    }

    @Test func nachZeitkorrekturBrauchtDerAbstandZweiNeueAnfaenge() throws {
        var h = Lernreise()
        try versuch(&h, 100_000, ende: 1)
        try versuch(&h, 1 + tag)
        let neu = try stand(h, 1 + tag)
        #expect(neu.tage == 1)
        #expect(neu.fälligAb == 1 + 2 * tag)
        for art: Jahresbilanz.Auswahl in [.grundpaar, .mitAnwendung] {
            let b = try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: 1 + tag, auswahl: art))
            let a = try #require(b.abschnitte.first { $0.id == ziel })
            #expect(a.abstand == nil)
            #expect(a.hinweis.contains("Zeitabstand ist unklar"))
            #expect(a.empfehlung == .abwechseln)
        }
        try versuch(&h, 1 + 2 * tag)
        let b = try plan(h, 1 + 2 * tag)
        let a = try #require(b.abschnitte.first { $0.id == ziel })
        #expect(a.abstand == tag)
        #expect(a.plan?.tage == 3)
    }

    @Test func uhrsprungErsetztKeineHilfeBeiTippOderAbweichung() throws {
        for tipp in [false, true] {
            var h = Lernreise()
            try versuch(&h, 100_000, tipp: tipp, passend: tipp, ende: 1)
            for art: Jahresbilanz.Auswahl in [.grundpaar, .mitAnwendung] {
                let b = try #require(Jahresbilanz(heft: h, fach: .mathematik, jetzt: 1 + tag, auswahl: art))
                let a = try #require(b.abschnitte.first { $0.id == ziel })
                #expect(a.empfehlung == (tipp ? .neuerVersuch : .eingabePrüfen))
                #expect(a.plan?.fälligAb == nil)
            }
        }
    }

    private func kartenwahl(_ h: inout Lernreise, _ variante: String, _ text: String,
                            tipp: Bool = false, auslassen: Bool = false) throws {
        let id = "modul-v1-" + variante + "-" + ziel
        try #require(h.anwenden(.modultestV1(.mathematik, [id]), zeit: 10) == true)
        let k = try #require(h.runde?.karte)
        let i = try #require(k.antworten.firstIndex(of: text))
        if tipp { try #require(h.anwenden(.tipp, zeit: 10) == true) }
        try #require(h.anwenden(.wählen(i), zeit: 10) == true)
        if auslassen {
            try #require(h.anwenden(.modulAuslassenV1, zeit: 10) == true)
        } else {
            try #require(h.anwenden(.prüfen, zeit: 10) == true)
            try #require(h.anwenden(.weiter, zeit: 10) == true)
        }
        try #require(h.anwenden(.beenden, zeit: 10) == true)
    }

    @Test func gleicheAntwortAufAnderemKnopfFuehrtZumVergleich() throws {
        for (variante, text) in [("A", "6"), ("C", "5")] {
            var h = Lernreise()
            try kartenwahl(&h, variante, text)
            #expect(try stand(h, 10).zeittext == nil)
            try kartenwahl(&h, variante, text, tipp: true)
            #expect(h.verlauf[0].wahl != h.verlauf[1].wahl)
            let a = try plan(h, 10).vorschlag
            #expect(a.id == ziel && a.empfehlung == .eingabePrüfen)
            #expect(a.grund.contains("die letzten beiden Male dieselbe Antwort") && a.grund.contains("Letzte bestätigte Wahl anschauen"))
            #expect(a.grund.contains("Vergleiche die beiden Antworten") && !a.grund.contains(a.frage.karte.frage))
            #expect(a.abgaben == 2 && a.mitTipp == 1 && a.plan?.fälligAb == nil)
            let blick = try #require(Modulrückblick(a))
            #expect(blick.wahl == text && blick.schritt != nil)
        }
    }

    @Test func gleicherKnopfOderPassendeZwischenwahlSindKeineWiederholteFehlwahl() throws {
        var h = Lernreise()
        try kartenwahl(&h, "A", "6")
        try kartenwahl(&h, "A", "4")
        #expect(h.verlauf[0].wahl == h.verlauf[1].wahl)
        #expect(try stand(h, 10).zeittext == nil)
        try kartenwahl(&h, "A", "6")
        #expect(try stand(h, 10).zeittext == nil)
        try kartenwahl(&h, "A", "8")
        #expect(try stand(h, 10).fälligAb == 10 + tag)
        try kartenwahl(&h, "A", "6")
        #expect(try stand(h, 10).zeittext == nil)
        #expect(try plan(h, 10).vorschlag.empfehlung == .eingabePrüfen)
    }

    @Test func auslassenUndKantonswechselBestaetigenKeineZweiteWahl() throws {
        var h = Lernreise()
        try kartenwahl(&h, "A", "6")
        try #require(h.anwenden(.profil(.bern, 1), zeit: 10) == true)
        try kartenwahl(&h, "A", "6")
        #expect(try stand(h, 10).zeittext == nil)
        try kartenwahl(&h, "A", "6", auslassen: true)
        #expect(try plan(h, 10).vorschlag.grund.contains("übersprungen"))
        try kartenwahl(&h, "B", "Auf der 6")
        #expect(try stand(h, 10).zeittext == nil)
        try kartenwahl(&h, "C", "5")
        let start = try #require(try plan(h, 10).einzelfrage(ziel))
        #expect(start == .modultestV1(.mathematik, ["modul-v1-A-" + ziel]))
        try kartenwahl(&h, "A", "6")
        let a = try plan(h, 10).vorschlag
        #expect(a.abgaben == 4 && a.grund.contains("die letzten beiden Male dieselbe Antwort"))
        try kartenwahl(&h, "B", "Auf der 6", auslassen: true)
        let b = try plan(h, 10).vorschlag
        #expect(b.abgaben == 4 && b.grund.contains("übersprungen") && !b.grund.contains("dieselbe Antwort"))
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 10) == true)
        #expect(try stand(h, 10).zeittext == nil)
    }

    @Test func terminNachAllenDreiFragenVersprichtKeineNeueFrage() throws {
        var h = Lernreise()
        try versuch(&h, 10)
        let b = try stand(h, 10 + tag)
        #expect(b.fällig && !b.wiederholung && b.zeittext?.contains("neue Frage") == true)
        try versuch(&h, 10 + tag)
        try versuch(&h, 10 + 4 * tag)
        let termin = 10 + 11 * tag
        #expect(try stand(h, termin - 1).fällig == false)
        let a = try plan(h, termin).vorschlag
        #expect(a.empfehlung == .nachPause && a.schonGezeigt && a.plan?.fälligAb == termin)
        #expect(a.grund.contains("Geräteuhr") && a.grund.contains("vor der Wahl"))
        #expect(!a.grund.contains("neue Frage") && a.plan?.wechsel.contains("Wiederholung") == true)
        #expect(try stand(h, termin, unsicher: true).zeittext?.contains("unklar") == true)
    }
}
