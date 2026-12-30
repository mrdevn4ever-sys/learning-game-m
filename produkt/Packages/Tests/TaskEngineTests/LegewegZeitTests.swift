import Foundation
@testable import TaskEngine
import Testing

struct LegewegZeitTests {
    @Test func vorschauDerZuggeschichteErstNachEinerPassendenAbgabe() throws {
        for k in Reisekanton.allCases {
            var h = Lernreise()
            if h.kanton != k { try #require(h.anwenden(.profil(k, 1), zeit: 99) == true) }
            try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 100)
            let vorher = Wiederblick(h, jetzt: 86_499)
            let v = try #require(vorher.ausblick(.mathematik))
            #expect(v.ab == 86_500 && vorher.anwendungen.isEmpty)
            #expect(v.thema == Legeweg.Aufgabe.zug.titel)
            let jetzt = Wiederblick(h, jetzt: v.ab)
            #expect(jetzt.anwendungen.map(\.weg) == [.zuggeschichte] && jetzt.ausblick() == nil)
            try schritt([.öffnen(.zug), .bereitstellen, .hoch, .bestätigen(nil, .ohneZahl), .schliessen],
                         heft: &h, zeit: 86_502)
            #expect(Wiederblick(h, jetzt: 86_503).nächsterWechsel == nil)
            try schritt([.öffnen(.start), .bestätigen(14, .tastatur), .schliessen], heft: &h, zeit: 86_504)
            #expect(Wiederblick(h, jetzt: 86_505).ausblick() == nil)
        }
    }

    private func schritt(_ aktionen: [Legeweg.Aktion], heft: inout Lernreise, zeit: Int64) throws {
        for a in aktionen {
            try #require(heft.anwenden(.legewegV1(a), zeit: zeit) == true)
        }
    }

    @Test func rechenstartIstEineWahlUndKeineAbgabe() throws {
        for k in Reisekanton.allCases {
            for wahl in [Rechenstart.legen, .wechseln] {
                var h = Lernreise()
                if h.kanton != k { try #require(h.anwenden(.profil(k, 1), zeit: 1) == true) }
                let vorher = h
                let weg = try #require(wahl.öffnen(in: h))
                #expect(h == vorher)
                try #require(h.anwenden(weg, zeit: 2) == true)
                let offen = try #require(h.legeweg)
                let aufgabe: Legeweg.Aufgabe = wahl == .legen ? .start : .wechsel
                #expect(offen.aufgabe == aufgabe && h.kanton == k && h.stufe == 1)
                #expect(offen.bild.oben == 0 && offen.bild.unten == 0 && offen.bild.daneben == 0)
                #expect(!offen.bereitgestellt && !offen.vorgezeigt && !offen.tipp && offen.hilfen.isEmpty)
                #expect(h.legeeinträge.isEmpty && h.verlauf.isEmpty && offen.abgabe == nil)
                #expect(Rechenstart.legen.öffnen(in: h) == nil)
                #expect(Rechenstart.wechseln.öffnen(in: h) == nil)
                try schritt([.schliessen], heft: &h, zeit: 3)
                #expect(Wiederblick(h, jetzt: 200_000).anwendungen.isEmpty)
            }
        }
    }

    @Test func andereKlassenUndOffeneKartenBleibenBeimWechselErhalten() throws {
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                var h = Lernreise()
                if h.kanton != k || stufe != 1 {
                    try #require(h.anwenden(.profil(k, stufe), zeit: 4) == true)
                }
                if stufe != 1 {
                    #expect(Rechenstart.legen.öffnen(in: h) == nil)
                    #expect(Rechenstart.wechseln.öffnen(in: h) == nil)
                }
                try #require(h.anwenden(.klassenmathe, zeit: 5) == true)
                let alt = h
                #expect(Rechenstart.legen.öffnen(in: h) == nil)
                #expect(Rechenstart.wechseln.öffnen(in: h) == nil)
                #expect(h == alt && h.kanton == k && h.stufe == stufe)
            }
        }
    }

    @Test func neunUndSechsErlaubtZweiSiebenerUndEinenKreisImEigenenProfil() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let a = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        let b = try Reisespeicher(basis: ort, profileID: "original") { $0.base64EncodedString() }
        var h = try a.laden()
        let start = try #require(Rechenstart.wechseln.öffnen(in: h))
        let schritte: [Lernreise.Aktion] = [start, .legewegV1(.mengen(9, 6)), .legewegV1(.runter),
            .legewegV1(.daneben), .legewegV1(.rückgängig), .legewegV1(.daneben),
            .legewegV1(.bestätigen(15, .tastatur)), .legewegV1(.schliessen)]
        for (i, aktion) in schritte.enumerated() {
            let alt = h
            try #require(h.anwenden(aktion, zeit: 10 + Int64(i)) == true)
            try a.speichern(h, nach: alt)
            let neu = try a.laden()
            #expect(neu == h)
            #expect(try b.laden() == Lernreise())
            h = neu
            if i == 4 {
                let bild = try #require(h.legeweg?.bild)
                #expect(bild.oben == 8 && bild.unten == 7 && bild.daneben == 0)
            }
        }
        let e = try #require(h.legeeinträge.first)
        #expect(h.legeeinträge.count == 1 && e.aufgabe == .wechsel && e.rücknahmen == 1)
        #expect(e.vergleich.bild == .doppelt(7, 1) && e.vergleich.zahlPasst == true)
        #expect(e.rückfrage.contains("einzelne Kreis") && !e.mitHilfe)
        #expect(h.bericht().contains("7 + 7 + 1"))
        #expect(Legevorschlag(heft: h, jetzt: 20)?.aufgabe == .anschluss)
    }

    @Test func ohneAchtUndSiebenZaehltErstDieNeueBestaetigung() throws {
        for k in Reisekanton.allCases {
            var h = Lernreise()
            if k != h.kanton { try #require(h.anwenden(.profil(k, 1), zeit: 1) == true) }
            try schritt([.öffnen(.wechsel), .vorlesen], heft: &h, zeit: 3)
            try schritt([.bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 900)
            #expect(Wiederblick(h, jetzt: 87_299).anwendungen.isEmpty)
            let reise = try #require(Legevorschlag(heft: h, jetzt: 87_300))
            #expect(reise.aufgabe == .zug && reise.nachPause && reise.grund.contains("9 und 6"))
            #expect(!reise.grund.contains("8 und 7"))
            #expect(Wiederblick(h, jetzt: 87_300).anwendungen.map(\.weg) == [.zuggeschichte])
            #expect(Legevorschlag(heft: h, jetzt: 87_300, uhrUnsicher: true)?.nachPause == false)
            try schritt([.öffnen(.kleiner), .schliessen], heft: &h, zeit: 899)
            #expect(Legevorschlag(heft: h, jetzt: 100_000)?.zeitUnklar == true)
            #expect(Wiederblick(h, jetzt: 100_000).anwendungen.isEmpty)
        }
    }

    @Test func unpassendeZugzahlOderMengenBekommenEinenNeuenTermin() throws {
        for zug: [Legeweg.Aktion] in [[.bestätigen(12, .tastatur)],
                                      [.mengen(7, 5), .bestätigen(13, .tastatur)],
                                      [.mengen(7, 5), .bestätigen(nil, .ohneZahl)]] {
            var h = Lernreise()
            try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 100)
            try schritt([.öffnen(.zug)] + zug + [.schliessen], heft: &h, zeit: 86_500)
            #expect(Legevorschlag(heft: h, jetzt: 86_501)?.aufgabe == .kleiner)
            #expect(Wiederblick(h, jetzt: 172_899).anwendungen.isEmpty)
            let neu = try #require(Wiederblick(h, jetzt: 172_900).anwendungen.first)
            #expect(neu.weg == .zuggeschichte)
            #expect(Legevorschlag(heft: h, jetzt: 172_900, uhrUnsicher: true)?.nachPause == false)
            try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 172_901)
            #expect(!h.verfügbar(neu, jetzt: 172_902))
            #expect(Wiederblick(h, jetzt: 300_000).anwendungen.isEmpty)
            #expect(h.legeeinträge.last?.kindtext.contains("13 Plätze") == true)
        }
    }

    @Test func rueckfrageVerraetDieAnzahlDanebenNicht() throws {
        for (aufgabe, a, b) in [(Legeweg.Aufgabe.start, 8, 7), (.wechsel, 9, 6), (.zug, 8, 5)] {
            var h = Lernreise()
            let abtrennen = Array(repeating: Legeweg.Aktion.daneben, count: a - b)
            try schritt([.öffnen(aufgabe), .mengen(a, b)] + abtrennen +
                        [.bestätigen(2 * b, .tastatur)], heft: &h, zeit: 2)
            let e = try #require(h.legeeinträge.last)
            #expect(e.kindtext == "Schau noch einmal auf dein Bild.")
            #expect(e.ansage.contains("Wie viele liegen noch daneben?"))
            #expect(!e.ansage.contains("noch " + String(a - b)))
            #expect(e.vergleich.bild == .doppelt(b, a - b))
        }
    }

    @Test func neuerMengenfehlerNachErledigterGeschichteOeffnetDenTerminWieder() throws {
        var h = Lernreise()
        try schritt([.öffnen(.wechsel), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 100)
        try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 86_500)
        #expect(Wiederblick(h, jetzt: 200_000).anwendungen.isEmpty)
        try schritt([.öffnen(.zug), .mengen(7, 5), .bestätigen(nil, .ohneZahl), .schliessen],
                    heft: &h, zeit: 200_100)
        try schritt([.öffnen(.kleiner), .bestätigen(12, .tastatur), .schliessen], heft: &h, zeit: 200_101)
        #expect(Wiederblick(h, jetzt: 286_499).anwendungen.isEmpty)
        #expect(Wiederblick(h, jetzt: 286_500).anwendungen.map(\.weg) == [.zuggeschichte])
    }

    @Test func vierzehnNachBildOderNurZahlFuehrtZuAnderenFragen() throws {
        func antwort(_ kreise: Int, _ ecken: Int, _ zahl: Int) throws -> Legeweg.Eintrag {
            var h = Lernreise()
            try schritt([.öffnen(.start)], heft: &h, zeit: 1)
            if kreise + ecken > 0 { try schritt([.mengen(kreise, ecken)], heft: &h, zeit: 2) }
            try schritt([.bestätigen(zahl, .tastatur)], heft: &h, zeit: 3)
            return try #require(h.legeeinträge.last)
        }
        let bild = try antwort(7, 7, 14)
        #expect(bild.ansage.contains("14 passt zu deinem Bild") && bild.ansage.contains("Kreise"))
        #expect(bild.vergleich.zahlPasst == false && !bild.anschlussMöglich)
        let rest = try antwort(8, 6, 14)
        #expect(rest.ansage.contains("Vierecke") && !rest.ansage.contains("Kreise"))
        let nurZahl = try antwort(7, 7, 15)
        #expect(nurZahl.ansage.contains("Deine Zahl stimmt") && !nurZahl.anschlussMöglich)
        let richtig = try antwort(8, 7, 14)
        #expect(richtig.ansage.contains("Beide Mengen passen") && richtig.ansage.contains("Zähle weiter"))
        let ohne = try antwort(0, 0, 14)
        #expect(!ohne.ansage.contains("passt zu deinem Bild"))
        let zahl = try antwort(0, 0, 15)
        #expect(zahl.frageZumBild == nil && zahl.ansage == zahl.kindtext)
        #expect(zahl.ansage.contains("zeigen") && !zahl.ansage.contains("Zehn"))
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

    @Test func zeitsprungBeimBestaetigenOderDavorGiltNichtAlsPause() throws {
        for stelle in 1...4 {
            var h = Lernreise()
            let züge: [Legeweg.Aktion] = [.öffnen(.start), .bereitstellen, .hoch, .bestätigen(15, .blatt), .schliessen]
            for (i, aktion) in züge.enumerated() {
                try schritt([aktion], heft: &h, zeit: i < stelle ? 100_000 : 1)
            }
            for jetzt: Int64 in [86_401, 200_000] {
                #expect(Legevorschlag(heft: h, jetzt: jetzt)?.nachPause == false)
                let plan = Wiederblick(h, jetzt: jetzt)
                #expect(plan.zeitUnklar && plan.anwendungen.isEmpty)
            }
            try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 100_001)
            #expect(Legevorschlag(heft: h, jetzt: 186_401)?.nachPause == true)
        }
    }

    @Test func zugNurEinmalNachFristUndKeinAlterLink() throws {
        for k in Reisekanton.allCases {
            var h = Lernreise()
            if h.kanton != k { h.anwenden(.profil(k, 1), zeit: 99) }
            try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 100)
            #expect(Wiederblick(h, jetzt: 86_499).anwendungen.isEmpty)
            for zeit: Int64 in [86_499, 86_500] {
                var vorlage = h
                try schritt([.öffnen(.zug), .bereitstellen, .bestätigen(nil, .ohneZahl), .schliessen],
                             heft: &vorlage, zeit: zeit)
                try schritt([.öffnen(.wechsel), .bestätigen(15, .tastatur), .schliessen],
                             heft: &vorlage, zeit: 86_501)
                #expect(Wiederblick(vorlage, jetzt: 86_501).anwendungen.map(\.weg) == [.zuggeschichte])
                try schritt([.öffnen(.zug), .bereitstellen, .hoch, .bestätigen(nil, .ohneZahl), .schliessen],
                             heft: &vorlage, zeit: 86_502)
                #expect(Wiederblick(vorlage, jetzt: 180_000).anwendungen.isEmpty)
            }
            let plan = Wiederblick(h, jetzt: 86_500)
            let punkt = try #require(plan.anwendungen.first)
            #expect(punkt.weg == .zuggeschichte && punkt.kanton == k && punkt.fach == .mathematik)
            #expect(plan.punkte.isEmpty && !punkt.fortsetzen)
            #expect(h.verfügbar(punkt, jetzt: 86_500) && !h.verfügbar(punkt, jetzt: 86_499))
            try schritt([.öffnen(.zug)], heft: &h, zeit: 86_500)
            #expect(!h.verfügbar(punkt, jetzt: 86_500))
            try schritt([.schliessen], heft: &h, zeit: 86_500)
            #expect(h.verfügbar(punkt, jetzt: 86_500))
            try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 86_500)
            try schritt([.öffnen(.wechsel), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 86_501)
            #expect(Legevorschlag(heft: h, jetzt: 86_502)?.aufgabe == .anschluss)
            #expect(Wiederblick(h, jetzt: 180_000).anwendungen.isEmpty)
            try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 86_503)
            #expect(!h.verfügbar(punkt, jetzt: 172_903))
            #expect(Wiederblick(h, jetzt: 172_903).anwendungen.map(\.weg) == [.zuggeschichte])
            h.anwenden(.profil(k, 2), zeit: 172_904)
            #expect(Wiederblick(h, jetzt: 172_905).anwendungen.isEmpty)
        }
    }

    @Test func frueheGeschichteUndKantoneHabenGetrennteTermine() throws {
        var h = Lernreise()
        try schritt([.öffnen(.start), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 1)
        try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 86_400)
        try schritt([.öffnen(.wechsel), .bestätigen(15, .tastatur), .schliessen], heft: &h, zeit: 86_401)
        #expect(Wiederblick(h, jetzt: 86_401).anwendungen.isEmpty)
        h.anwenden(.profil(.bern, 1), zeit: 86_402)
        #expect(Wiederblick(h, jetzt: 172_800).anwendungen.isEmpty)
        try schritt([.öffnen(.zug), .bestätigen(13, .tastatur), .schliessen], heft: &h, zeit: 86_403)
        h.anwenden(.profil(.luzern, 1), zeit: 86_404)
        #expect(Wiederblick(h, jetzt: 172_799).anwendungen.isEmpty)
        #expect(Wiederblick(h, jetzt: 172_800).anwendungen.map(\.weg) == [.zuggeschichte])
        let alt = try #require(Legevorschlag(heft: h, jetzt: 172_800))
        #expect(alt.nachPause && Legevorschlag(heft: h, jetzt: 172_799) != alt)
    }

    @Test func umordnenOhneZahlGiltAuchAbseitsDerZehn() throws {
        for a in Legeweg.Aufgabe.allCases {
            var h = Lernreise()
            try schritt([.öffnen(.start), .bestätigen(15, .blatt), .schliessen], heft: &h, zeit: 20)
            try schritt([.öffnen(a), .bereitstellen, .bestätigen(nil, .ohneZahl), .schliessen], heft: &h, zeit: 21)
            let rat = try #require(Legevorschlag(heft: h, jetzt: 100_000))
            #expect(rat.aufgabe == a && !rat.nachPause && rat.grund.contains("zusammen"))
            try schritt([.öffnen(a), .bereitstellen, .hoch, .bestätigen(nil, .ohneZahl), .schliessen], heft: &h, zeit: 22)
            let e = try #require(h.legeeinträge.last)
            #expect(e.anschlussMöglich && e.vergleich.zahlPasst == nil)
            if a == .start {
                #expect(e.vergleich.bild == .anders)
                #expect(Legevorschlag(heft: h, jetzt: 22)?.aufgabe == .wechsel)
            }
        }
    }

    @Test func zeitgrenzenUndWiedergabeMitAnfangshilfe() throws {
        let max: Int64 = 253_402_300_799
        for t in [0, max - 86_400, max - 86_399, max] {
            var h = Lernreise()
            try schritt([.öffnen(.start), .bereitstellen, .hilfe(.gleich), .daneben,
                         .hilfe(.paarbeispiel), .zurück, .rückgängig, .bestätigen(nil, .ohneZahl), .schliessen],
                        heft: &h, zeit: t)
            var neu = Lernreise()
            for eintrag in h.schritte {
                let bytes = try JSONEncoder().encode(eintrag.aktion)
                let aktion = try JSONDecoder().decode(Lernreise.Aktion.self, from: bytes)
                try #require(neu.anwenden(aktion, zeit: eintrag.zeit) == true)
            }
            #expect(neu == h && neu.bericht() == h.bericht())
            let plan = Wiederblick(neu, jetzt: max)
            #expect((plan.anwendungen.count == 1) == (t == max - 86_400))
            #expect(plan.zeitUnklar == (t != max - 86_400))
        }
    }
}
