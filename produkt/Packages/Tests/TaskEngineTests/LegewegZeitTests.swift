import Foundation
import TaskEngine
import Testing

struct LegewegZeitTests {
    private func schritt(_ aktionen: [Legeweg.Aktion], heft: inout Lernreise, zeit: Int64) throws {
        for a in aktionen {
            try #require(heft.anwenden(.legewegV1(a), zeit: zeit) == true)
        }
    }

    @Test func wechselUndTextErstNachVerlaesslichemAbstandVorschlagen() throws {
        var h = Lernreise()
        try schritt([.öffnen(.start), .vormachen, .mengen(8, 7), .hoch, .hoch,
                     .bestätigen(15, .blatt), .schliessen], heft: &h, zeit: 400)
        #expect(Legevorschlag(heft: h, jetzt: 401)?.aufgabe == .wechsel)
        try schritt([.öffnen(.wechsel), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 415)
        #expect(Legevorschlag(heft: h, jetzt: 86_799)?.aufgabe == .anschluss)
        #expect(Legevorschlag(heft: h, jetzt: 86_800)?.aufgabe == .zug)
        #expect(Legevorschlag(heft: h, jetzt: 86_800)?.nachPause == true)
        #expect(Legevorschlag(heft: h, jetzt: 86_800, uhrUnsicher: true)?.nachPause == false)
        #expect(Legevorschlag(heft: h, jetzt: Int64.max)?.nachPause == false)
        #expect(Legevorschlag(heft: h, jetzt: Int64.min)?.nachPause == false)
        try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 86_810)
        #expect(Legevorschlag(heft: h, jetzt: 86_811)?.aufgabe != .zug)
        let bericht = h.bericht()
        #expect(bericht.contains("vorgezeigt") && bericht.contains("Plätze im Zug"))
        #expect(bericht.contains("Zehner") && bericht.contains("Zahl 13 stimmt"))
        #expect(!bericht.contains("selbstständig") && !bericht.contains("beherrscht"))
    }

    @Test func rueckstellungUndGleicheZeitDuerfenNeuenAnkerNichtVortaeuschen() throws {
        var h = Lernreise()
        try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 1_000)
        try schritt([.öffnen(.wechsel)], heft: &h, zeit: 1_200)
        try schritt([.bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 1_000)
        let unklar = try #require(Legevorschlag(heft: h, jetzt: 200_000))
        #expect(!unklar.nachPause && unklar.grund.contains("unklar"))
        try schritt([.öffnen(.start), .bestätigen(14, .tastatur), .schliessen], heft: &h, zeit: 1_010)
        #expect(Legevorschlag(heft: h, jetzt: 200_000)?.aufgabe == .kleiner)
        try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 2_010)
        #expect(Legevorschlag(heft: h, jetzt: 200_000)?.nachPause == true)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 3_000) == true)
        #expect(Legevorschlag(heft: h, jetzt: 200_000)?.nachPause == false)
        #expect(Legevorschlag(heft: h, jetzt: 200_000)?.aufgabe == .start)
    }

    @Test func letzteBewegungVorUndNachDemBeispielBleibtUnterscheidbar() throws {
        var h = Lernreise()
        try schritt([.öffnen(.start), .bereitstellen, .hoch, .hoch, .vormachen,
                     .bestätigen(15, .blatt)], heft: &h, zeit: 50)
        let zuerst = try #require(h.legeeinträge.first)
        #expect(zuerst.bereitgestellt && zuerst.nachBeispiel == false)
        #expect(zuerst.text.contains("vor der Anforderung"))
        try schritt([.nochmals], heft: &h, zeit: 51)
        #expect(h.legeweg?.bild.kreise == 0 && h.legeweg?.abgabe == nil)
        #expect(h.anwenden(.legewegV1(.nochmals), zeit: 51) == false)
        try schritt([.mengen(8, 7), .hoch, .hoch, .vormachen, .zurück, .tipp, .hoch, .hoch,
                     .bestätigen(15, .nachBlattBearbeitet)], heft: &h, zeit: 52)
        let nachher = try #require(h.legeeinträge.last)
        #expect(!nachher.bereitgestellt && nachher.nachBeispiel == true && nachher.nachTipp == true)
        #expect(nachher.hilfeZuvor && nachher.vergleich == zuerst.vergleich)
        #expect(nachher.text.contains("folgte auf") && !nachher.text.contains("berichtigt"))
        #expect(!h.bericht().contains("Noch keine bestätigten Antworten."))
    }

    @Test func andereRechnungHebtWiderspruchBeiAchtUndSiebenNichtAuf() throws {
        for (menge, zahl) in [(7,15), (8,14)] {
            var h = Lernreise()
            try schritt([.öffnen(.start), .mengen(menge, 7), .bestätigen(zahl, .tastatur), .schliessen],
                         heft: &h, zeit: 1)
            try schritt([.öffnen(.kleiner), .bestätigen(12, .tastatur), .schliessen], heft: &h, zeit: 2)
            let rat = try #require(Legevorschlag(heft: h, jetzt: 86_405))
            #expect(rat.aufgabe == .start && !rat.nachPause)
        }
    }

    @Test func wiedereinstiegNachJedemSchrittUndLoeschung() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let datei = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        var h = try datei.laden()
        func dauerhaft(_ a: Lernreise.Aktion) throws {
            let alt = h
            try #require(h.anwenden(a, zeit: 1) == true)
            try datei.speichern(h, nach: alt)
            let gelesen = try datei.laden()
            #expect(gelesen == h)
            h = gelesen
        }
        try dauerhaft(.legewegV1(.öffnen(.start)))
        #expect(h.anwenden(.klassenmathe) == false && h.anwenden(.profil(.bern, 3)) == false)
        for a: Legeweg.Aktion in [.vorlesen, .tipp, .vormachen, .schliessen] {
            try dauerhaft(.legewegV1(a))
        }
        #expect(h.legeeinträge.isEmpty && !h.bericht().contains("vorgezeigt"))
        for a: Legeweg.Aktion in [.öffnen(.start), .mengen(8, 7), .daneben, .bestätigen(15, .korrigiert), .schliessen] {
            try dauerhaft(.legewegV1(a))
        }
        let e = try #require(h.legeeinträge.first)
        #expect(e.hilfeZuvor && !e.tipp && !e.vorgezeigt)
        #expect(h.bericht().contains("7 + 7 + 1") && h.bericht().contains("berichtigt"))
        #expect(h.bericht().contains("früher") && !h.bericht().contains("Zehner"))
        try dauerhaft(.klassenmathe)
        #expect(h.anwenden(.legewegV1(.öffnen(.wechsel))) == false)
        try datei.löschen(h)
        let leer = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        #expect(try leer.laden() == Lernreise())
    }
}
