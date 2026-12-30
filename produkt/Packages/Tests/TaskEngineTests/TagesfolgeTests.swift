import Foundation
import Testing
@testable import TaskEngine

struct TagesfolgeTests {
    private let ziel = "mathematik-1-paare-zusatz"

    @Test func aktuelleUebungswegeNachBildprofilUndKantonswechsel() throws {
        var abgaben = 0, angaben = 0, zusatz = 0, alt = 0, wieder = 0
        for ort in Reisekanton.allCases {
            let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
            defer { try? FileManager.default.removeItem(at: basis) }
            let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
            let hier = try #require(Tagesweg.finden(ziel, ort: ort))
            let dort = try #require(Tagesweg.finden(ziel, ort: anderer))
            var erwartet = [(Bildprofil, Tagesidee, String)]()

            func speicher(_ bild: Bildprofil) throws -> Reisespeicher {
                try Reisespeicher(basis: basis, profileID: bild.rawValue) { $0.base64EncodedString() }
            }
            for bild in Bildprofil.allCases {
                var h = try speicher(bild).laden()
                func weiter(_ aktion: Lernreise.Aktion) throws {
                    var neu = h
                    try #require(neu.anwenden(aktion, zeit: 100) == true)
                    try speicher(bild).speichern(neu, nach: h)
                    h = try speicher(bild).laden()
                    try #require(h == neu)
                }
                func idee() throws -> Tagesidee {
                    let alle = h.tagesideen([hier, dort], jetzt: 100)
                    try #require(alle.count == 1)
                    let v = try #require(alle.first)
                    #expect(v.weg.ort == h.kanton)
                    return v
                }
                if h.kanton != ort { try weiter(.profil(ort, 1)) }
                let id = h.zieljournal.nächste(ziel, .anwenden)
                try weiter(.zielwegV2(id, .beginnen))
                if bild == .fuchs { try weiter(.zielwegV2(id, .tipp)) }
                #expect(try idee().anlass == .start)
                #expect(h.bericht(teile: [.wege]) == nil)
                let wert: Zielweg.Fall.Vergleich = bild == .hase ? .alternative : .ziel
                try weiter(.zielwegV2(id, .abgeben(.tastatur(wert))))
                let b = try #require(h.zieljournal.beobachtung(id, kanton: ort))
                let v = try idee()
                #expect(v.anlass == .übung)
                #expect(v.art == (bild == .vogel ? .knacknuss : .einstieg))
                #expect(b.passt == (bild != .hase) && b.versuch.hilfe == (bild == .fuchs))
                #expect(h.bericht(teile: [.wege])?.contains(b.ergebnis) == true)
                abgaben += 1

                switch bild {
                case .fuchs:
                    #expect(v.grund.contains("Hilfe"))
                case .hase:
                    #expect(v.grund.contains("passte die Antwort noch nicht"))
                    try weiter(.zielwegV2(id, .probeV1(.einschätzen(.unsicher))))
                    #expect(try idee().grund.contains("noch unsicher"))
                    angaben += 1
                case .vogel:
                    #expect(v.grund.contains("passte deine Eingabe"))
                    try weiter(.zielwegV2(id, .probeV1(.öffnen(.wechsel))))
                    try weiter(.zielwegV2(id, .probeV1(.tipp(.wechsel))))
                    #expect(try idee() == v)
                    try weiter(.zielwegV2(id, .probeV1(.antwort(.wechsel, .tastatur(.alternative)))))
                    let neu = try idee()
                    #expect(neu.art == .einstieg && neu.grund.contains("Zusatzantwort"))
                    zusatz += 1
                }

                // Ein späterer Altbeleg mit derselben Uhrzeit gehört zum anderen Kanton.
                let vorher = try idee()
                try weiter(.profil(anderer, 1))
                #expect(try idee().anlass == .start)
                let id2 = h.zieljournal.nächste(ziel, .anwenden)
                try weiter(.zielwegV1(id2, .beginnen))
                try weiter(.zielwegV1(id2, .abgeben(.tastatur(.ziel))))
                let dortiger = try idee()
                #expect(dortiger.anlass == .übung && dortiger.art == .knacknuss)
                alt += 1
                try weiter(.profil(ort, 1))
                #expect(try idee() == vorher)
                #expect(h.zieljournal.beobachtung(id, kanton: ort) == b)
                let bericht = try #require(h.bericht(teile: [.wege]))
                #expect(h.berichtsposten.first { $0.id == .wege }?.anzahl == 2)
                #expect(bericht.contains(h.zieljournal.bericht(b)))
                erwartet.append((bild, vorher, bericht))
            }
            for (bild, v, bericht) in erwartet {
                let h = try speicher(bild).laden()
                #expect(h.kanton == ort && h.tagesideen([dort, hier], jetzt: 100) == [v])
                #expect(h.bericht(teile: [.wege]) == bericht)
                wieder += 1
            }
        }
        #expect(abgaben == 6 && angaben == 2 && zusatz == 2 && alt == 6 && wieder == 6)
        print("TAGESBEZUG-V1", abgaben, angaben, zusatz, alt, wieder)
    }

    @Test func spaeteRueckmeldungZumFrueherenTeilBeiOffenerWiederholung() throws {
        let tag: Int64 = 86_400
        let anwendung = 100 + tag
        let rückkehr = anwendung + tag
        let termin = anwendung + 3 * tag
        var offen = 0, angaben = 0, antworten = 0, fristen = 0
        for ort in Reisekanton.allCases {
            let weg = try #require(Tagesweg.finden(ziel, ort: ort))
            // Alte Hefte, nach einem Update fortgesetzte Hefte und neue Hefte.
            for (anfangV1, weiterV1) in [(true, true), (true, false), (false, false)] {
                for eigeneAngabe in [false, true] {
                    let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                    defer { try? FileManager.default.removeItem(at: basis) }
                    func speicher() throws -> Reisespeicher {
                        try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
                    }
                    var h = try speicher().laden()
                    func speichern(_ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
                        var neu = h
                        try #require(neu.anwenden(aktion, zeit: zeit) == true)
                        try speicher().speichern(neu, nach: h)
                        h = try speicher().laden()
                        try #require(h == neu)
                    }
                    func üben(_ id: Zielkennung, _ s: Zielweg.Schritt, _ zeit: Int64) throws {
                        let alt = zeit < rückkehr ? anfangV1 : weiterV1
                        try speichern(alt ? .zielwegV1(id, s) : .zielwegV2(id, s), zeit)
                    }
                    func idee(_ zeit: Int64) throws -> Tagesidee {
                        try #require(h.tagesideen([weg], jetzt: zeit).first)
                    }
                    if h.kanton != ort { try speichern(.profil(ort, 1), 100) }
                    let erster = h.zieljournal.nächste(ziel, .üben)
                    let zweiter = h.zieljournal.nächste(ziel, .anwenden)
                    for (id, zeit) in [(erster, Int64(100)), (zweiter, anwendung)] {
                        try üben(id, .beginnen, zeit)
                        try üben(id, .abgeben(.tastatur(.ziel)), zeit)
                    }
                    let vorher = try idee(rückkehr)
                    #expect(vorher.art == .knacknuss && vorher.grund.contains(zweiter.teil.titel))
                    let belege = h.zieljournal.belege
                    let dritter = h.zieljournal.nächste(ziel, .wiederholen)
                    try üben(dritter, .beginnen, rückkehr)
                    #expect(try idee(rückkehr) == vorher)
                    offen += 1
                    if eigeneAngabe {
                        try üben(erster, .probeV1(.einschätzen(.unsicher)), rückkehr)
                        #expect(try idee(rückkehr).grund.contains("noch unsicher"))
                        angaben += 1
                    } else {
                        let schritte: [Zielprobe.Schritt] = [
                            .öffnen(.auftrag), .vorlesen(.auftrag), .tipp(.auftrag), .auslassen(.auftrag),
                            .öffnen(.wechsel), .tipp(.wechsel)
                        ]
                        for s in schritte {
                            try üben(erster, .probeV1(s), rückkehr)
                            #expect(try idee(rückkehr) == vorher)
                            offen += 1
                        }
                        try üben(erster, .probeV1(.antwort(.wechsel, .tastatur(.alternative))), rückkehr)
                        #expect(try idee(rückkehr).grund.contains("Zusatzantwort"))
                        antworten += 1
                    }
                    let nachher = try idee(rückkehr)
                    #expect(nachher.anlass == .übung && nachher.art == .einstieg)
                    #expect(nachher.grund.contains(erster.teil.titel))
                    #expect(h.zieljournal.belege == belege && h.zieljournal.versuch(dritter) != nil)
                    // Der andere Teil behält seinen Termin. Erst die Abgabe
                    // ändert die Empfehlung, ein früher Beginn tilgt keine Frist.
                    let plan = h.zieljournal.empfehlung(ziel, jetzt: termin - 1, kanton: ort)
                    #expect(plan.ab == termin && !plan.fällig)
                    try üben(dritter, .abgeben(.tastatur(.ziel)), termin)
                    let neu = try idee(termin)
                    #expect(neu.art == .knacknuss && neu.grund.contains(dritter.teil.titel))
                    let fällig = h.zieljournal.empfehlung(ziel, jetzt: termin, kanton: ort)
                    #expect(fällig.ab == termin && fällig.fällig)
                    fristen += 1
                }
            }
        }
        #expect(offen == 48 && angaben == 6 && antworten == 6 && fristen == 12)
        print("TAGESRUECKKEHR-V1", offen, angaben, antworten, fristen)
    }

    @Test func offeneWiederholungErhaeltDenKurzbefundDesJeweiligenKantons() throws {
        var h = Lernreise()
        for ort in Reisekanton.allCases {
            if h.kanton != ort { try #require(h.anwenden(.profil(ort, 1), zeit: 10) == true) }
            let w = try #require(Tagesweg.finden(ziel, ort: ort))
            #expect(h.tagesideen([w], jetzt: 10).first?.anlass == .start)
            let id = h.freiheft.nächste(ziel, ort: ort)
            guard case .erkannt(let richtig) = w.frage.prüfen("1") else {
                Issue.record("Billettaufgabe fehlt")
                return
            }
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 10) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(richtig)), zeit: 10) == true)
            let vorher = h.tagesideen([w], jetzt: 10)
            #expect(vorher.first?.anlass == .kurz && vorher.first?.art == .knacknuss)

            let neu = h.freiheft.nächste(ziel, ort: ort)
            for s: Freiheft.Schritt in [.beginnen, .frageHören, .hilfe(1)] {
                try #require(h.anwenden(.freiversuchV1(neu, s), zeit: 10) == true)
                #expect(h.tagesideen([w], jetzt: 10) == vorher)
            }
            try #require(h.anwenden(.freiversuchV1(neu, .vergleichen), zeit: 10) == true)
            let danach = try #require(h.tagesideen([w], jetzt: 10).first)
            #expect(danach.art == .einstieg && danach.grund.contains("selbst verglichen"))
        }
    }

    @Test func nurBestaetigteRueckfrageOderEigeneAngabeVerdraengtNeuereStation() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let falsch) = w.frage.prüfen("5") else {
            Issue.record("Erster Versuch fehlt")
            return
        }
        for eigeneAngabe in [false, true] {
            var h = Lernreise()
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 30) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(falsch)), zeit: 30) == true)
            let station = h.stationen.nächste(.luzern, w.station.code)
            for s: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(w.station.richtig))] {
                try #require(h.anwenden(.stationV1(station, s), zeit: 30) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 30)
            #expect(vorher.first?.anlass == .station && vorher.first?.art == .knacknuss)

            if eigeneAngabe {
                try #require(h.anwenden(.freiversuchV1(id, .rückfrageV1(.angeben(.eingabe))), zeit: 30) == true)
            } else {
                for s: Klärung.Schritt in [.öffnen(.auftrag), .vorlesen(.auftrag), .auslassen(.auftrag),
                                           .öffnen(.grundlage)] {
                    try #require(h.anwenden(.freiversuchV1(id, .rückfrageV1(s)), zeit: 30) == true)
                    #expect(h.tagesideen([w], jetzt: 30) == vorher)
                }
                let schritt = Freiheft.Schritt.rückfrageV1(.bestätigen(.grundlage, 0))
                try #require(h.anwenden(.freiversuchV1(id, schritt), zeit: 30) == true)
            }
            let danach = try #require(h.tagesideen([w], jetzt: 30).first)
            #expect(danach.anlass == .kurz && danach.art == .einstieg)
        }
    }

    private func ersteKurzantwort(zeit: Int64 = 70) throws -> Lernreise {
        let f = try #require(Freifrage.finden(ziel))
        var h = Lernreise()
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let wert) = f.prüfen("1") else {
            Issue.record("Kurzantwort fehlt")
            return h
        }
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: zeit) == true)
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(wert)), zeit: zeit) == true)
        return h
    }

    @Test func offeneKorrekturUndLetzterAbschlussBleibenGetrennt() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = try ersteKurzantwort()
        let vorher = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        guard case .erkannt(let falsch) = w.frage.prüfen("5"),
              case .erkannt(let richtig) = w.frage.prüfen("1") else {
            Issue.record("Billettaufgabe fehlt")
            return
        }
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 86_471) == true)
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(falsch)), zeit: 86_472) == true)
        let offen = try #require(h.tagesideen([w], jetzt: 86_472).first)
        #expect(offen.grund.contains("Korrektur ist noch offen") && offen.art == .einstieg)
        #expect(offen.wiederaufnahme == vorher && vorher.grund.contains("passte"))
        try #require(h.anwenden(.freiversuchV1(id, .abgeben(richtig)), zeit: 86_473) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 86_473).first)
        #expect(!danach.grund.contains("noch offen") && !danach.fällig)
        #expect(danach.wiederaufnahme?.ab == 172_873 && danach.wiederaufnahme?.teil == .wiederholen)
        #expect(danach.wiederaufnahme?.grund.contains("wich ab") == true)
    }

    @Test func andereFreieAnwendungZaehltAuchNachFreigabeImZweitenKanton() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        try #require(h.anwenden(.profil(.bern, 1), zeit: 80) == true)
        let fremd = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(fremd, .beginnen), zeit: 81) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 82) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .wiederholen && plan.fällig && plan.belegtIn == nil)
        let hier = h.zieljournal.nächste(ziel, plan.teil)
        try #require(h.anwenden(.zielwegV1(hier, .beginnen), zeit: 86_470) == true)
        try #require(h.anwenden(.zielwegV1(hier, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        #expect(h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme == nil)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 86_472) == true)
        try #require(h.anwenden(.zielwegV1(fremd, .abgeben(.tastatur(.ziel))), zeit: 86_473) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_474) == true)
        #expect(h.tagesideen([w], jetzt: 86_474).first?.wiederaufnahme == nil)
    }

    @Test func wennBeideAnwendungenBelegtSindBleibtDerKantonErkennbar() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        try #require(h.anwenden(.profil(.bern, 1), zeit: 80) == true)
        for teil in [Zielweg.Teil.anwenden, .wiederholen] {
            let id = h.zieljournal.nächste(ziel, teil)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 81) == true)
        }
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 82) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.belegtIn == .bern && plan.fällig)
        #expect(h.zieljournal.spur(ziel).offen.count == 2)
    }

    @Test func fristZaehltAbBeginnUndErstEineBestaetigteAbgabeBeendetSie() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = try ersteKurzantwort()
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .anwenden && plan.fällig)
        let alt = h.zieljournal.nächste(ziel, plan.teil)
        try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 86_469) == true)
        try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        #expect(h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme == plan)
        let neu = h.zieljournal.nächste(ziel, plan.teil)
        for s: Zielweg.Schritt in [.beginnen, .tipp] {
            try #require(h.anwenden(.zielwegV1(neu, s), zeit: 86_472) == true)
            #expect(h.tagesideen([w], jetzt: 86_472).first?.wiederaufnahme == plan)
        }
        try #require(h.anwenden(.zielwegV1(neu, .abgeben(.tastatur(.alternative))), zeit: 86_473) == true)
        let ende = try #require(h.tagesideen([w], jetzt: 86_473).first)
        #expect(ende.wiederaufnahme == nil && !ende.fällig && ende.anlass == .übung)
        #expect(ende.art == .einstieg && h.zieljournal.belege.last?.passt == false)
        #expect(h.freiheft.blätter.count == 1 && h.tagesheft.blätter.isEmpty)
    }

    @Test func tageseinschaetzungGleicheFrageUndKantonswechselErsetzenKeinenTransfer() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let nr = h.tagesheft.nächstes(w, art: .knacknuss)
        for s: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(.erklärt)] {
            try #require(h.anwenden(.tageszielV1(nr, s), zeit: 80) == true)
        }
        let neu = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(neu, .beginnen), zeit: 81) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first)
        #expect(plan.fällig && !plan.tageszielFällig && plan.ab == 86_470 && plan.tagesfrist == 259_280)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 86_470) == true)
        let id = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_470) == true)
        try #require(h.anwenden(.zielwegV1(id, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_472) == true)
        #expect(h.tagesideen([w], jetzt: 86_472).first?.wiederaufnahme == plan.wiederaufnahme)
        let id2 = h.zieljournal.nächste(ziel, .anwenden)
        try #require(h.anwenden(.zielwegV1(id2, .beginnen), zeit: 86_473) == true)
        try #require(h.anwenden(.zielwegV1(id2, .abgeben(.tastatur(.ziel))), zeit: 86_474) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 86_474).first)
        #expect(!danach.fällig && danach.wiederaufnahme == nil && danach.ab == 259_280)
        #expect(h.tagesideen([w], jetzt: 259_280).first?.tageszielFällig == true)
    }

    @Test func vorDemRuecksprungBegonneneAufgabeBleibtAuchBeiErneutErreichterUhrzeitAlt() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let antwort) = w.frage.prüfen("1") else {
            Issue.record("Billettaufgabe nicht gefunden")
            return
        }
        for erstSpäterAbgeben in [false, true] {
            var h = Lernreise()
            let alt = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(alt, .beginnen), zeit: 90_000) == true)
            if !erstSpäterAbgeben {
                try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 90_001) == true)
            }
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 70) == true)
            try #require(h.anwenden(.freiversuchV1(id, .abgeben(antwort)), zeit: 70) == true)
            #expect(h.tagesideen([w], jetzt: 86_469).first?.fällig == false)
            #expect(h.tagesideen([w], jetzt: 86_470).first?.fällig == true)
            if erstSpäterAbgeben {
                try #require(h.anwenden(.zielwegV1(alt, .abgeben(.tastatur(.ziel))), zeit: 90_001) == true)
            }
            let plan = try #require(h.tagesideen([w], jetzt: 90_001).first)
            #expect(plan.wiederaufnahme?.fällig == true && plan.ab == 86_470)
            let neu = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(neu, .beginnen), zeit: 90_002) == true)
            try #require(h.anwenden(.zielwegV1(neu, .abgeben(.tastatur(.ziel))), zeit: 90_003) == true)
            #expect(h.tagesideen([w], jetzt: 90_003).first?.wiederaufnahme == nil)
        }
    }

    @Test func spaetereUebernahmeAusAnderemKantonOeffnetKeineErledigteFrist() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for vorherErledigt in [false, true] {
            var h = try ersteKurzantwort()
            if vorherErledigt {
                let erster = h.zieljournal.nächste(ziel, .anwenden)
                try #require(h.anwenden(.zielwegV1(erster, .beginnen), zeit: 86_470) == true)
                try #require(h.anwenden(.zielwegV1(erster, .abgeben(.tastatur(.ziel))), zeit: 86_471) == true)
            }
            let vorher = h.tagesideen([w], jetzt: 86_471).first?.wiederaufnahme
            #expect((vorher == nil) == vorherErledigt)
            try #require(h.anwenden(.profil(.bern, 1), zeit: 86_472) == true)
            let id = h.zieljournal.nächste(ziel, .anwenden)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_473) == true)
            try #require(h.anwenden(.profil(.luzern, 1), zeit: 86_474) == true)
            try #require(h.anwenden(.zielwegV1(id, .abgeben(.tastatur(.ziel))), zeit: 86_475) == true)
            #expect(h.zieljournal.belege.last?.versuch.kanton == .bern)
            #expect(h.zieljournal.belege.last?.kanton == .luzern)
            #expect(h.tagesideen([w], jetzt: 86_475).first?.wiederaufnahme == vorher)
        }
    }

    @Test func ohneVerlaesslicheUhrKeineKurzfristUndKeinVermeintlicherAbstand() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for zeit: Int64 in [0, 253_402_300_799] {
            let h = try ersteKurzantwort(zeit: zeit)
            let plan = try #require(h.tagesideen([w], jetzt: 253_402_300_799).first)
            #expect(plan.zeitOffen && !plan.fällig && plan.ab == nil)
        }
        var h = try ersteKurzantwort()
        for zeit: Int64 in [Int64.min, 69, Int64.max] {
            #expect(h.tagesideen([w], jetzt: zeit).first?.zeitOffen == true)
        }
        try #require(h.anwenden(.profil(.bern, 1), zeit: 10) == true)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 11) == true)
        let plan = try #require(h.tagesideen([w], jetzt: 180_000).first)
        #expect(plan.zeitOffen && plan.ab == nil && !plan.fällig)
    }

    @Test func letzteAbgabeStattOeffnungOderUhrBestimmtDieZwanzigEintraege() throws {
        var h = Lernreise()
        let langeOffen = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(langeOffen, .beginnen), zeit: 200) == true)
        for _ in 0..<21 {
            let id = h.freiheft.nächste("ma-1-doppelt", ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 201) == true)
            try #require(h.anwenden(.freiversuchV1(id, .vergleichen), zeit: 201) == true)
        }
        #expect(h.kurzberichte.count == 21)
        try #require(h.anwenden(.freiversuchV1(langeOffen, .vergleichen), zeit: 0) == true)
        #expect(h.kurzberichte.count == 22 && h.kurzberichte.last?.id == langeOffen)
        #expect(h.kurzberichte.suffix(20).first?.id.nummer == 3)
        #expect(Set(h.kurzberichte.map(\.id)).count == 22)
    }

    @Test func stationBehaeltIhrenBelegBisZurNaechstenAbgabe() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let s = w.station
        let id = h.stationen.nächste(.luzern, s.code)
        for a: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(s.richtig))] {
            try #require(h.anwenden(.stationV1(id, a), zeit: 40) == true)
        }
        let vorher = h.tagesideen([w], jetzt: 40)
        #expect(vorher.first?.anlass == .station && vorher.first?.art == .knacknuss)
        let neu = h.stationen.nächste(.luzern, s.code)
        for a: Stationsjournal.Schritt in [.öffnen, .hilfe(1), .zurFrage, .auswahl] {
            try #require(h.anwenden(.stationV1(neu, a), zeit: 50) == true)
            #expect(h.tagesideen([w], jetzt: 50) == vorher)
        }
        let blatt = try #require(h.stationen.blatt(.luzern, s.code))
        let anders = try #require(blatt.antworten.firstIndex { $0 != s.antworten[s.richtig] })
        try #require(h.anwenden(.stationV1(neu, .abgeben(.wahl(anders))), zeit: 50) == true)
        let danach = try #require(h.tagesideen([w], jetzt: 50).first)
        #expect(danach.anlass == .station && danach.art == .einstieg)
    }

    @Test func einAmTerminNeuBegonnenerZweiterWegBleibtVorrangig() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        for teil in [Zielweg.Teil.anwenden, .wiederholen] {
            var h = try ersteKurzantwort()
            let id = h.zieljournal.nächste(ziel, teil)
            try #require(h.anwenden(.zielwegV1(id, .beginnen), zeit: 86_470) == true)
            let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
            #expect(plan.teil == teil && plan.fällig && plan.belegtIn == nil)
            let p = try #require(Wiederblick(h, jetzt: 86_470).anwendungen.first)
            #expect(p.fortsetzen && p.weg == .anwendung(ziel, teil))
        }
    }

    @Test func alteZusatzfrageBleibtErreichbarUndGibtAndereAnwendungFrei() throws {
        var h = try ersteKurzantwort()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let id = h.zieljournal.nächste(ziel, .anwenden)
        for s: Zielweg.Schritt in [.beginnen, .abgeben(.tastatur(.ziel)), .probeV1(.öffnen(.wechsel))] {
            try #require(h.anwenden(.zielwegV1(id, s), zeit: 75) == true)
        }
        let plan = try #require(h.tagesideen([w], jetzt: 86_470).first?.wiederaufnahme)
        #expect(plan.teil == .wiederholen && plan.fällig)
        #expect(h.zieljournal.offeneFrage(ziel, .anwenden, kanton: .luzern) == id)
        #expect(h.zieljournal.offeneFrage(ziel, .anwenden, kanton: .bern) == nil)
    }
}
