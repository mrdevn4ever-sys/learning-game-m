import Foundation
import Testing
@testable import TaskEngine

struct BuchfreigabeTests {
    @Test func auchNachDerKinderzeitAberNurFuerDieGewaehlteFigur() throws {
        var stand = Reisezeichen()
        stand.zeit.grenze = .fünf
        let datum = Date(timeIntervalSince1970: 1_700_000_000)
        for _ in 0..<60 { _ = stand.zeit.reservieren(am: datum) }
        #expect(stand.zeit.rest == 0)
        var buch = Buchfreigabe()
        let frageWert = buch.anfordern(stand, pfad: [])
        let frage = try #require(frageWert)
        #expect(buch.pausiert && buch.sitzung == nil)
        #expect(buch.anfordern(stand, pfad: []) == nil)
        let start = ContinuousClock.now
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [], jetzt: start)
        let zugang = try #require(buch.sitzung)
        #expect(zugang.gültig(für: .fuchs, jetzt: start.advanced(by: .seconds(59))))
        #expect(!zugang.gültig(für: .hase, jetzt: start))
        #expect(!zugang.gültig(für: .fuchs, jetzt: start.advanced(by: .seconds(60))))
        #expect(buch.pausiert)
        buch.abbrechen()
        #expect(!buch.pausiert && buch.sitzung == nil)
        #expect(stand.zeit.reservieren(am: datum) == nil)
    }

    @Test func ablehnungInaktivitaetUndWechselVerbrauchenDieAnfrage() throws {
        let stand = Reisezeichen()
        for fallnummer in 1...4 {
            var buch = Buchfreigabe()
            let frageWert = buch.anfordern(stand, pfad: [.lernreise])
            let frage = try #require(frageWert)
            var aktuell = stand
            if fallnummer == 4 { aktuell.profil = .hase }
            buch.antwort(frage, bestätigt: fallnummer != 1, aktiv: fallnummer != 2,
                         stand: aktuell, pfad: fallnummer == 3 ? [] : [.lernreise])
            #expect(!buch.pausiert && buch.sitzung == nil)
            buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [.lernreise])
            #expect(!buch.pausiert && buch.sitzung == nil)
        }
    }

    @Test func hintergrundUndSpaeteAntwortBeeinflussenKeineNeuereAbfrage() throws {
        var buch = Buchfreigabe()
        let stand = Reisezeichen()
        #expect(buch.anfordern(stand, pfad: [.lesen]) == nil)
        #expect(buch.anfordern(stand, pfad: [.lernreise, .rechnen]) == nil)
        let altWert = buch.anfordern(stand, pfad: [])
        let alt = try #require(altWert)
        buch.abbrechen()
        let neuWert = buch.anfordern(stand, pfad: [])
        let neu = try #require(neuWert)
        buch.antwort(alt, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        #expect(buch.pausiert && buch.sitzung == nil)
        buch.antwort(neu, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        #expect(buch.sitzung != nil)
        buch.abbrechen()
        buch.antwort(neu, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        #expect(!buch.pausiert && buch.sitzung == nil)
    }

    @Test @MainActor func keinBerichtWaehrendEinerProfilloeschung() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        var stand = Reisezeichen()
        var buch = Buchfreigabe()
        let anfrageWert = buch.anfordern(stand, pfad: [])
        let anfrage = try #require(anfrageWert)
        try stand.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        buch.antwort(anfrage, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        #expect(!buch.pausiert && buch.sitzung == nil)
        #expect(buch.anfordern(stand, pfad: []) == nil)
    }
}
