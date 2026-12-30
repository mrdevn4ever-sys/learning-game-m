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

    @Test func spaeterWechselGibtDieLetztenSekundenAuchNachNeustartNichtZurueck() throws {
        for vergangen: Double in [8, 9, 3600] {
            var zeit = Reisezeit()
            zeit.grenze = .fünf
            for _ in 0..<58 { _ = zeit.reservieren(am: jetzt) }
            let teil = zeit.reservieren(am: jetzt)
            let erster = try #require(teil)
            zeit.pausieren(erster, aktiv: 2, am: jetzt)
            #expect(zeit.rest == 8)
            let buchung = zeit.reservieren(am: jetzt)
            let lauf = try #require(buchung)
            #expect(zeit.rest == 3)
            #expect(zeit.eingabeErlaubt(im: lauf, aktiv: .milliseconds(7999)))
            #expect(!zeit.eingabeErlaubt(im: lauf, aktiv: .seconds(vergangen)))
            zeit.pausieren(lauf, aktiv: vergangen, am: jetzt.addingTimeInterval(vergangen))
            #expect(zeit.rest == 0)
            zeit = try JSONDecoder().decode(Reisezeit.self, from: JSONEncoder().encode(zeit))
            #expect(zeit.reservieren(am: jetzt.addingTimeInterval(vergangen)) == nil)
            zeit.grenze = .zehn
            #expect(zeit.rest == 300)
        }
    }

    @Test func verspaeteteWechselUndHintergrundBelastenNurDieAktiveZeit() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        let buchung = zeit.reservieren(am: jetzt)
        let erster = try #require(buchung)
        zeit.pausieren(erster, aktiv: 7.25, am: jetzt.addingTimeInterval(7.25))
        #expect(zeit.rest == 292.75)
        let danach = zeit.reservieren(am: jetzt.addingTimeInterval(7.25))
        let zweiter = try #require(danach)
        #expect(zeit.rest == 287.75 && zweiter.dauer == 5)
        zeit.pausieren(erster, aktiv: 121, am: jetzt)
        #expect(zeit.rest == 287.75)
        zeit.pausieren(zweiter, aktiv: 1.5, am: jetzt.addingTimeInterval(8.75))
        #expect(zeit.rest == 291.25)
        let rückkehr = zeit.reservieren(am: jetzt.addingTimeInterval(3600))
        let dritter = try #require(rückkehr)
        #expect(zeit.rest == 286.25)
        #expect(!zeit.eingabeErlaubt(im: zweiter, aktiv: .zero))
        #expect(zeit.eingabeErlaubt(im: dritter, aktiv: .zero))
        zeit.pausieren(dritter, aktiv: 6.25, am: jetzt.addingTimeInterval(3606.25))
        #expect(zeit.rest == 285)
    }

    @Test func laufenderWechselZaehltAbSchweizerMitternachtNeu() throws {
        // Jeweils 00.00 Uhr in Zürich nach einem 23- bzw. 25-Stunden-Tag.
        for sekunden: Double in [1_774_821_600, 1_792_969_200] {
            let mitternacht = Date(timeIntervalSince1970: sekunden)
            let abend = mitternacht.addingTimeInterval(-4)
            let morgen = mitternacht.addingTimeInterval(2.5)
            var zeit = Reisezeit()
            zeit.grenze = .fünf
            for _ in 0..<10 { _ = zeit.reservieren(am: abend) }
            let buchung = zeit.reservieren(am: abend)
            let alt = try #require(buchung)
            zeit.pausieren(alt, aktiv: 6.5, am: morgen)
            #expect(zeit.rest == 297.5)
            zeit = try JSONDecoder().decode(Reisezeit.self, from: JSONEncoder().encode(zeit))
            let start = zeit.reservieren(am: morgen)
            let neu = try #require(start)
            zeit.pausieren(alt, aktiv: 99, am: morgen)
            #expect(zeit.rest == 292.5)
            zeit.pausieren(neu, aktiv: 6.5, am: abend)
            #expect(zeit.rest == 291)
        }
    }

    @Test func ungueltigeDauerUndAlteGrenzeErzeugenKeineNachbuchung() throws {
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        let buchung = zeit.reservieren(am: jetzt)
        let alt = try #require(buchung)
        let morgen = jetzt.addingTimeInterval(86_400)
        for dauer: Double in [.nan, .infinity, -Double.infinity, -1] {
            zeit.pausieren(alt, aktiv: dauer, am: morgen)
            #expect(zeit.rest == 295)
        }
        zeit.grenze = .zehn
        #expect(!zeit.eingabeErlaubt(im: alt, aktiv: .zero))
        zeit.pausieren(alt, aktiv: 301, am: morgen)
        #expect(zeit.rest == 595)
    }

    @Test func beimProfilwechselBleibtDieVerspaetungBeimBisherigenKind() throws {
        var zeichen = Reisezeichen()
        zeichen.zeit.grenze = .fünf
        let a = zeichen.zeit.reservieren(am: jetzt)
        let fuchs = try #require(a)
        zeichen.zeit.pausieren(fuchs, aktiv: 9, am: jetzt.addingTimeInterval(9))
        zeichen.profil = .hase
        zeichen.zeit.grenze = .fünf
        let b = zeichen.zeit.reservieren(am: jetzt.addingTimeInterval(20))
        let hase = try #require(b)
        zeichen.zeit.pausieren(hase, aktiv: 0.5, am: jetzt.addingTimeInterval(20.5))
        zeichen = try JSONDecoder().decode(Reisezeichen.self, from: JSONEncoder().encode(zeichen))
        #expect(zeichen.zeit.rest == 299.5)
        zeichen.profil = .fuchs
        #expect(zeichen.zeit.rest == 291)
    }
}
