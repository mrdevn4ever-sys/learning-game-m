import Foundation
import TaskEngine
import Testing

struct ReisezeitTests {
    private let jetzt = Date(timeIntervalSince1970: 1_800_000_000)

    @Test func keinLimitAlsVorgabeUndProfileGetrennt() {
        var fuchs = Reisezeit()
        let hase = Reisezeit()
        #expect(fuchs.rest == nil)
        #expect(fuchs.reservieren(am: jetzt) == nil)
        fuchs.grenze = .fünf
        fuchs.handschrift = false
        #expect(hase.handschrift)
        #expect(hase.rest == nil)
        #expect(fuchs.rest == 300)
    }

    @Test func neustartVerlaengertZeitNicht() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        zeit.handschrift = false
        for _ in 0..<60 {
            #expect(zeit.reservieren(am: jetzt)?.dauer == 5)
            zeit = try JSONDecoder().decode(Reisezeit.self, from: JSONEncoder().encode(zeit))
        }
        #expect(!zeit.handschrift)
        #expect(zeit.rest == 0)
        #expect(zeit.reservieren(am: jetzt) == nil)
        #expect(zeit.reservieren(am: jetzt.addingTimeInterval(-86400)) == nil)
        #expect(zeit.reservieren(am: jetzt.addingTimeInterval(86400))?.dauer == 5)
        #expect(zeit.rest == 295)
    }

    @Test func hintergrundUndKurzeSchlusszeit() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        let beginn = zeit.reservieren(am: jetzt)
        let erster = try #require(beginn)
        zeit.pausieren(erster, aktiv: 1.25)
        #expect(zeit.rest == 298.75)
        for _ in 0..<59 { _ = zeit.reservieren(am: jetzt) }
        let schluss = zeit.reservieren(am: jetzt)
        let ende = try #require(schluss)
        #expect(ende.dauer == 3.75)
        zeit.pausieren(ende, aktiv: -1)
        zeit.pausieren(ende, aktiv: .nan)
        #expect(zeit.rest == 0)
        zeit.grenze = .zehn
        #expect(zeit.rest == 300)
    }

    @Test func fehlerhafterZaehlerWirdNichtAlsNeustartGelesen() {
        let roh = Data(#"{"handschrift":false,"grenze":5,"sekunden":-1}"#.utf8)
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Reisezeit.self, from: roh) }
    }

    @Test func pausierenNachZurueckgestelltemDatumBerechnetNurAktiveZeit() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        _ = zeit.reservieren(am: jetzt)
        let gestern = jetzt.addingTimeInterval(-86400)
        let start = zeit.reservieren(am: gestern)
        let lauf = try #require(start)
        zeit.pausieren(lauf, aktiv: 1)
        #expect(zeit.rest == 294)

        zeit = try JSONDecoder().decode(Reisezeit.self, from: JSONEncoder().encode(zeit))
        let weiter = zeit.reservieren(am: gestern)
        let zweiter = try #require(weiter)
        zeit.pausieren(zweiter, aktiv: 0.25)
        #expect(zeit.rest == 293.75)
        _ = zeit.reservieren(am: jetzt)
        #expect(zeit.rest == 288.75)
        _ = zeit.reservieren(am: jetzt.addingTimeInterval(86400))
        #expect(zeit.rest == 295)
    }

    @Test func altePauseDarfNeuenTagNichtEntlasten() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        let start = zeit.reservieren(am: jetzt)
        let erster = try #require(start)
        let weiter = zeit.reservieren(am: jetzt.addingTimeInterval(86400))
        let zweiter = try #require(weiter)
        zeit.pausieren(erster, aktiv: 0)
        #expect(zeit.rest == 295)
        zeit.pausieren(zweiter, aktiv: 1)
        #expect(zeit.rest == 299)
    }

    @Test func eingabeWartetAufReservierungUndEndetGenauAnDerZeitgrenze() throws {
        var zeit = Reisezeit()
        let start = ContinuousClock.now
        #expect(zeit.eingabeErlaubt(im: nil, seit: nil, jetzt: start))
        zeit.grenze = .fünf
        #expect(!zeit.eingabeErlaubt(im: nil, seit: start, jetzt: start))
        let wert = zeit.reservieren(am: jetzt)
        let erster = try #require(wert)
        #expect(!zeit.eingabeErlaubt(im: erster, seit: nil, jetzt: start))
        #expect(!zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start.advanced(by: .seconds(-1))))
        #expect(zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start))
        // Ein verspäteter Timer darf weder am Ende der ersten fünf Sekunden
        // die Eingabe sperren noch nach fünf Minuten weitere Zeit gewähren.
        #expect(zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start.advanced(by: .seconds(5))))
        #expect(!zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start.advanced(by: .seconds(300))))
        zeit.pausieren(erster, aktiv: 1.25)
        #expect(!zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start))
        #expect(!zeit.eingabeErlaubt(im: nil, seit: nil, jetzt: start))
        for _ in 0..<59 { _ = zeit.reservieren(am: jetzt) }
        let letzteBuchung = zeit.reservieren(am: jetzt)
        let schluss = try #require(letzteBuchung)
        #expect(zeit.rest == 0 && schluss.dauer == 3.75)
        let ende = start.advanced(by: .milliseconds(3750))
        #expect(zeit.eingabeErlaubt(im: schluss, seit: start, jetzt: ende.advanced(by: .nanoseconds(-1))))
        #expect(!zeit.eingabeErlaubt(im: schluss, seit: start, jetzt: ende))
        #expect(!zeit.eingabeErlaubt(im: schluss, seit: start, jetzt: ende.advanced(by: .seconds(1))))
        #expect(!zeit.eingabeErlaubt(im: nil, seit: nil, jetzt: ende))
        _ = zeit.reservieren(am: jetzt.addingTimeInterval(86_400))
        #expect(!zeit.eingabeErlaubt(im: erster, seit: start, jetzt: start))
    }
}
