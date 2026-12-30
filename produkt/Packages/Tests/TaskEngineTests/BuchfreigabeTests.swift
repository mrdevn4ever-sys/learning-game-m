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

    @Test func kopierteOffeneAnfrageVerliertAuchDieSpaeteBestaetigung() throws {
        let stand = Reisezeichen()
        for abgebrochen in [true, false] {
            var buch = Buchfreigabe()
            let wert = buch.anfordern(stand, pfad: [.lernreise])
            let frage = try #require(wert)
            var kopie = buch
            if abgebrochen { buch.abbrechen() }
            else { buch.antwort(frage, bestätigt: false, aktiv: true, stand: stand, pfad: [.lernreise]) }
            #expect(!kopie.pausiert)
            kopie.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [.lernreise])
            #expect(kopie.sitzung == nil && !kopie.pausiert)
            let nächsterWert = buch.anfordern(stand, pfad: [])
            let neu = try #require(nächsterWert)
            buch.antwort(neu, bestätigt: true, aktiv: true, stand: stand, pfad: [])
            kopie.abbrechen()
            #expect(buch.sitzung?.gültig(für: .fuchs) == true)
        }
    }

    @Test func dieselbeAnfrageGibtUnterGleichzeitigenAntwortenNurEineSitzungFrei() async throws {
        let stand = Reisezeichen()
        var buch = Buchfreigabe()
        let wert = buch.anfordern(stand, pfad: [])
        let frage = try #require(wert)
        let offen = buch
        let anzahl = await withTaskGroup(of: Int.self, returning: Int.self) { gruppe in
            for _ in 0..<64 {
                gruppe.addTask {
                    var kopie = offen
                    kopie.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [])
                    return kopie.sitzung == nil ? 0 : 1
                }
            }
            var summe = 0
            for await wert in gruppe { summe += wert }
            return summe
        }
        #expect(anzahl == 1)
    }

    @Test func abbruchWiderruftDateikopienTrotzNeuerEntsperrung() throws {
        let stand = Reisezeichen()
        var buch = Buchfreigabe()
        let wert = buch.anfordern(stand, pfad: [])
        let frage = try #require(wert)
        let beginn = ContinuousClock.now
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [], jetzt: beginn)
        let alt = try #require(buch.sitzung)
        var kopie = buch
        let datei = Berichtsübergabe(text: "Alt", sitzung: alt)
        let dokument = datei
        let vorher = try dokument.mitDaten { String(decoding: $0, as: UTF8.self) }
        #expect(vorher == "Alt")
        buch.abbrechen()
        #expect(kopie.sitzung == nil && !kopie.pausiert)
        #expect(!alt.gültig(für: .fuchs, jetzt: beginn))
        #expect(Buchauftrag(profil: .fuchs, zweck: .export([.tage]), sitzung: alt, jetzt: beginn) == nil)
        let zweiteAnfrage = buch.anfordern(stand, pfad: [])
        let neu = try #require(zweiteAnfrage)
        buch.antwort(neu, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        let frisch = try #require(buch.sitzung)
        kopie.abbrechen()
        #expect(alt.id != frisch.id && frisch.gültig(für: .fuchs))
        #expect(throws: CocoaError.self) {
            _ = try dokument.mitDaten { _ in Issue.record("Alte Dateikopie freigegeben") }
        }
        let neueDatei = Berichtsübergabe(text: "Neu", sitzung: frisch)
        let danach = try neueDatei.mitDaten { String(decoding: $0, as: UTF8.self) }
        #expect(danach == "Neu")
        neueDatei.schliessen()
        #expect(frisch.gültig(für: .fuchs))
    }

    @Test func abgelaufeneSitzungErlaubtKeineUebergabeAuchOhneAbbruch() throws {
        let stand = Reisezeichen()
        var buch = Buchfreigabe()
        let wert = buch.anfordern(stand, pfad: [])
        let frage = try #require(wert)
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [],
                     jetzt: .now.advanced(by: .seconds(-61)))
        let alt = try #require(buch.sitzung)
        let datei = Berichtsübergabe(text: "Abgelaufen", sitzung: alt)
        #expect(throws: CocoaError.self) { _ = try datei.mitDaten { $0.count } }
    }
}
