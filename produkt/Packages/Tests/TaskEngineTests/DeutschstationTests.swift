import Foundation
import Testing
@testable import TaskEngine

struct DeutschstationTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private func anwenden(_ heft: inout Lernreise, _ id: ID, _ s: Schritt, erlaubt: Bool = true) throws {
        let vorher = heft.stationen
        let ok = heft.anwenden(.stationV1(id, s), zeit: 200)
        try #require(ok == erlaubt)
        if !erlaubt { #expect(heft.stationen == vorher) }
    }

    @Test func ueberAlleStufenUndBeideProfile() throws {
        let alle = Lernstation.deutsch
        try #require(alle.count == 114)
        #expect(Set(alle.map(\.bereich)).count == 6)
        #expect(Set(alle.map(\.klasse)) == Set(1...6))
        #expect(Set(alle.map(\.id)).count == alle.count)
        #expect(Set(alle.compactMap(\.impuls)).count == alle.count)
        #expect(alle.filter(\.hörtext).count == 22)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let vorher = Set(codes.filter(r.ohneStationsbezug))
            let offen = Set(codes.filter(r.ohneLernangebot))
            let deutsch = Set(codes.filter { $0.hasPrefix("D.") })
            #expect(deutsch.count == 148 && offen.isDisjoint(with: deutsch))
            #expect(vorher.intersection(deutsch) == Set(alle.map(\.code)))
            #expect(offen == vorher.subtracting(deutsch))
            #expect(offen.count == (k == .luzern ? 760 : 759))
            #expect(r.aufbauten(fach: .deutsch, zyklus: nil, nurLücken: true, mitDeutsch: true).isEmpty)
            #expect(Lernstation.angebot(k, 0, fach: .deutsch).isEmpty)
            // Ab der dritten Klasse kommt im jeweiligen Profil die erste Fremdsprache dazu.
            let en = Lernstation.angebot(k, 3, fach: .englisch)
            let fr = Lernstation.angebot(k, 3, fach: .franzoesisch)
            #expect(en.filter { !$0.ergänzt && !$0.parallel }.count == (k == .luzern ? 14 : 0))
            #expect(en.filter { !$0.parallel }.count == (k == .luzern ? 18 : 0))
            #expect(fr.filter { !$0.ergänzt && !$0.parallel }.count == (k == .bern ? 13 : 0))
            #expect(fr.filter { !$0.parallel }.count == (k == .bern ? 17 : 0))
            #expect(en.count == (k == .luzern ? 21 : 0))
            #expect(fr.count == (k == .bern ? 20 : 0))
            #expect(en.allSatisfy { $0.fach == .englisch && $0.kanton == k && $0.klasse == 3 })
            #expect(fr.allSatisfy { $0.fach == .franzoesisch && $0.kanton == k && $0.klasse == 3 })
            #expect(Lernstation.angebot(k, 2, fach: .englisch).isEmpty)
            #expect(Lernstation.angebot(k, 2, fach: .franzoesisch).isEmpty)
            for s in alle {
                #expect(r.lernangebot(s.code) == s)
                #expect(s.fach == .deutsch && !s.zahlenfrage)
                #expect(Lernstation.angebot(k, s.klasse, fach: .deutsch).contains(s))
                let z = s.klasse <= 2 ? 1 : 2
                let liste = r.aufbauten(fach: .deutsch, zyklus: z, nurLücken: false, suche: s.titel, mitDeutsch: true)
                let funde = liste.flatMap { t in r.plan.stufen(t, zyklus: z).map(t.verweis) }
                #expect(funde.contains(s.code))
            }
        }
    }

    @Test func alleFragenMitUndOhneAuswahlInBeidenFolgen() throws {
        for k in Reisekanton.allCases {
            for s in Lernstation.deutsch {
                var heft = Lernreise()
                heft.anwenden(.profil(k, s.klasse), zeit: 100)
                for nr in 1...2 {
                    let id = ID(s.code, k, nr)
                    try anwenden(&heft, id, .öffnen)
                    try anwenden(&heft, id, .vorlesen, erlaubt: false)
                    try anwenden(&heft, id, .material, erlaubt: false)
                    try anwenden(&heft, id, .lesefassung, erlaubt: s.hörtext)
                    try anwenden(&heft, id, .lesefassung, erlaubt: false)
                    try anwenden(&heft, id, .anfragen(.hilfe(1)), erlaubt: false)
                    for i in 1...3 {
                        try anwenden(&heft, id, .hilfe(i))
                        try anwenden(&heft, id, .anfragen(.hilfe(i)))
                    }
                    try anwenden(&heft, id, .zurFrage)
                    try anwenden(&heft, id, .anfragen(.vorlage), erlaubt: false)
                    try anwenden(&heft, id, .anfragen(.antwort(0)), erlaubt: false)
                    try anwenden(&heft, id, .abgeben(.zahl(.passend)), erlaubt: false)
                    #expect(s.lesen("Das erkläre ich anders.") == nil)
                    for i in 0...1 {
                        var frei = heft
                        let wert = try #require(s.lesen(s.antworten[i]))
                        try anwenden(&frei, id, .abgeben(wert))
                        #expect(frei.stationen.belege.last?.passt == (i == s.richtig))
                    }
                    try anwenden(&heft, id, .auswahl)
                    let b = try #require(heft.stationen.blatt(k, s.code))
                    #expect(b.vorlesetext(.frage) == s.frage)
                    #expect(b.vorlesetext(.antwort(2)) == nil && b.vorlesetext(.hilfe(3)) == nil)
                    for i in 0...1 {
                        var wahl = heft
                        let index = nr == 1 ? i : 1 - i
                        #expect(b.vorlesetext(.antwort(i)) == s.antworten[index])
                        try anwenden(&wahl, id, .abgeben(.wahl(i)))
                        #expect(wahl.stationen.belege.last?.passt == (index == s.richtig))
                    }
                    try anwenden(&heft, id, .abgeben(.wahl(0)))
                    let neu = try #require(heft.stationen.belege.last)
                    #expect(neu.bericht.contains(s.grenze))
                    #expect(neu.blatt.lesefassung == s.hörtext)
                    #expect(neu.blatt.stimme.stand(.hilfe(1)) == [.ungeklärt])
                    if let n = heft.stationen.nachbar(neu) { #expect(n.aufbau == s.aufbau && n.klasse == s.klasse) }
                }
            }
        }
    }

    @Test func hoerversuchUndLesefassungBeiGleicherAntwort() throws {
        let s = try #require(Lernstation.finden("D.1.A.1.a"))
        let id = ID(s.code, .luzern, 1)
        for mitlesen in [false, true] {
            var heft = Lernreise()
            try anwenden(&heft, id, .öffnen)
            let b = try #require(heft.stationen.blatt(.luzern, s.code))
            #expect(b.vorlesetext(.vorlage) == s.impuls)
            #expect(b.vorlesetext(.auftrag)?.contains(s.impuls ?? "") == false)
            #expect(b.vorlesetext(.frage) == nil)
            try anwenden(&heft, id, .rückmeldung(0, .gestartet), erlaubt: false)
            try anwenden(&heft, id, .anfragen(.auftrag))
            try anwenden(&heft, id, .anfragen(.vorlage))
            try anwenden(&heft, id, .rückmeldung(1, .gestartet), erlaubt: false)
            try anwenden(&heft, id, .rückmeldung(2, .gestartet))
            try anwenden(&heft, id, .rückmeldung(2, .ausfall), erlaubt: false)
            if mitlesen { try anwenden(&heft, id, .lesefassung) }
            try anwenden(&heft, id, .zurFrage)
            try anwenden(&heft, id, .anfragen(.frage))
            try anwenden(&heft, id, .rückmeldung(3, .keineStimme))
            try anwenden(&heft, id, .auswahl)
            try anwenden(&heft, id, .anfragen(.antwort(1)))
            try anwenden(&heft, id, .rückmeldung(4, .ausfall))
            try anwenden(&heft, id, .anfragen(.antwort(0)))
            try anwenden(&heft, id, .abgeben(.wahl(s.richtig)))
            try anwenden(&heft, id, .rückmeldung(5, .gestartet), erlaubt: false)
            let a = try #require(heft.stationen.belege.last)
            #expect(a.passt && a.blatt.lesefassung == mitlesen)
            #expect(a.bericht.contains("Lesefassung des Hörtexts geöffnet.") == mitlesen)
            #expect(a.bericht.contains("Lesefassung im Blatt nicht geöffnet.") != mitlesen)
            #expect(a.bericht.contains("Textvorlage · Ton gestartet"))
            #expect(a.bericht.contains("Auftrag · Start nicht bestätigt"))
            #expect(a.blatt.stimme.stand(.frage) == [.keineStimme])
            #expect(a.blatt.stimme.stand(.antwort(1)) == [.ausfall])
            #expect(a.blatt.stimme.stand(.antwort(0)) == [.ungeklärt])
            #expect(heft.bericht().contains(a.bericht))
        }
    }

    @Test func alteRueckmeldungNachWechselUndGetrennteNeuanfrage() throws {
        var heft = Lernreise()
        let id = ID("D.1.A.1.a", .luzern, 1)
        try anwenden(&heft, id, .öffnen)
        try anwenden(&heft, id, .anfragen(.vorlage))
        try anwenden(&heft, id, .zurFrage)
        try anwenden(&heft, id, .rückmeldung(1, .gestartet), erlaubt: false)
        try anwenden(&heft, id, .zurück)
        try anwenden(&heft, id, .anfragen(.vorlage))
        try anwenden(&heft, id, .rückmeldung(2, .ausfall))
        try anwenden(&heft, id, .anfragen(.vorlage))
        try anwenden(&heft, id, .rückmeldung(3, .gestartet))
        let b = try #require(heft.stationen.blatt(.luzern, id.code))
        #expect(b.stimme.stand(.vorlage) == [.ungeklärt, .ausfall, .gestartet])
    }
}
