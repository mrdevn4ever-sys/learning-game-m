import Foundation
import Testing
@testable import TaskEngine

struct FallheftTests: Stationsprobe {
    private let code = "MU.1.A.1.a"
    private var id: Fallheft.ID { Fallheft.ID(code, .luzern, 1) }

    private func spiel(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ t: Int64 = 100) throws {
        let ok = h.anwenden(a, zeit: t)
        try #require(ok, "\(a)")
    }

    private func ablehnen(_ h: inout Lernreise, _ a: Lernreise.Aktion) {
        let vor = h
        let ok = h.anwenden(a, zeit: 120)
        #expect(!ok && h == vor)
    }

    private func start() throws -> Lernreise {
        var h = Lernreise()
        let s = try #require(Lernstation.finden(code))
        try vorbereiten(&h, id, s)
        try setze(&h, id, .zurFrageV2)
        try setze(&h, id, .abgeben(.wort(s.richtig)))
        return h
    }

    private func eintrag(_ h: inout Lernreise, _ t: Int64, wahl: Int = 0, hilfe: Bool = false) throws -> Fallheft.Beleg {
        let nr = h.fallheft.nächste(h.kanton, code)
        try spiel(&h, .fallprobeV1(nr, .beginnen(vertauscht: false)), t)
        if hilfe { try spiel(&h, .fallprobeV1(nr, .hilfe(1)), t) }
        try spiel(&h, .fallprobeV1(nr, .prüfen(wahl)), t)
        return try #require(h.fallheft.letzter(h.kanton, code))
    }

    @Test func sechsFaecherMitEigenenFragen() throws {
        let alle = Fallprobe.alle
        try #require(alle.count == 652)
        #expect(Set(alle.values.map(\.frage)).count == 652)
        var gruppen = [String: Int]()
        for f in alle.values {
            let s = try #require(Lernstation.finden(f.code))
            let fach = try #require(f.code.components(separatedBy: ".").first)
            gruppen[fach, default: 0] += 1
            #expect(f.frage != s.frage && f.passend != f.gegenbeispiel)
            #expect(!s.wissen.isEmpty && f.erklärung != f.tipp)
        }
        #expect(gruppen == ["NMG": 250, "BS": 150, "MU": 116, "TTG": 49, "BG": 65, "MI": 22])
    }

    @Test func fehlerhafteZeilenUndDublettenSperren() throws {
        let z = try #require(Falltexte.v1.split(separator: "\n").first.map(String.init))
        let f = z.components(separatedBy: "|")
        #expect(Fallprobe.katalog(z)?.count == 1)
        #expect(Fallprobe.katalog(z + "\n" + z) == nil)
        #expect(Fallprobe.katalog(z + "\nX|" + f.dropFirst().joined(separator: "|")) == nil)
        for unklar in [z + "|", " " + z, z.replacingOccurrences(of: "?", with: "."),
                        z.replacingOccurrences(of: f[2], with: f[3]), z + String(repeating: "a", count: 261)] {
            #expect(Fallprobe.lesen(unklar) == nil)
        }
        #expect(Fallprobe.finden("MA.1.A.4.a") == nil)
    }

    @Test func jedeStationInBeidenKantonenMitZusaetzlichemWeg() throws {
        for k in Reisekanton.allCases {
            var alle = 0, wege = 0, neu = Set<String>()
            for klasse in 1...6 {
                var h = Lernreise()
                if k != h.kanton || klasse != h.stufe { try spiel(&h, .profil(k, klasse)) }
                for fach in h.fächer {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        let nr = Fallheft.ID(s.code, k, 1)
                        let a = h.übungen(s, von: nr, führen: false)
                        let b = h.übungen(s, von: nr, führen: true)
                        try #require(!a.isEmpty && Set(a.map(\.id)) == Set(b.map(\.id)), "\(k) \(s.code)")
                        alle += 1
                        wege += a.count
                        if a.contains(where: { $0.weg == .fallprobe }) {
                            #expect(a.count == 1 && a[0].von == nr && !a[0].begonnen)
                            #expect(b == a && a[0].kennung == "fallprobe")
                            // Auch den tatsächlichen Einstieg mitsamt der Fachaufgabe durchspielen.
                            var reise = h
                            try vorbereiten(&reise, nr, s)
                            try setze(&reise, nr, .zurFrageV2)
                            try setze(&reise, nr, .auswahlV2(vertauscht: false))
                            try setze(&reise, nr, .abgeben(.wahl(s.richtig)))
                            let ziel = try #require(reise.zusatzwege(nr).first)
                            let beleg = reise.stationen
                            let tausch = k == .bern
                            try spiel(&reise, .fallprobeV1(nr, .beginnen(vertauscht: tausch)))
                            try #require(reise.erreichbar(ziel))
                            try spiel(&reise, .fallprobeV1(nr, .prüfen(tausch ? 1 : 0)))
                            #expect(reise.fallheft.letzter(k, s.code)?.selbständig == true)
                            #expect(reise.stationen == beleg)
                            neu.insert(s.code)
                        }
                    }
                }
            }
            #expect(neu == Set(Fallprobe.alle.keys))
            #expect(alle == 1281 && wege == (k == .luzern ? 1581 : 1582))
        }
    }

    @Test func alleFaelleInBeidenReihenfolgenMitAbgestuftenHilfen() throws {
        for f in Fallprobe.alle.values {
            let s = try #require(Lernstation.finden(f.code))
            for tausch in [true, false] {
                var j = Fallheft()
                let nr = j.nächste(.bern, f.code)
                for n in 0...2 {
                    let z: Fallheft.Zug = n == 0 ? .beginnen(vertauscht: tausch) : .hilfe(n)
                    let ok = j.anwenden(nr, z, zeit: 1)
                    try #require(ok)
                    let b = try #require(j.blatt(.bern, f.code))
                    #expect(b.antworten[tausch ? 1 : 0] == f.passend)
                    #expect(b.hinweise == Array([f.tipp, s.wissen].prefix(n)))
                    #expect(!b.vorlesen.contains(f.erklärung))
                }
                let ok = j.anwenden(nr, .prüfen(0), zeit: 2)
                try #require(ok)
                let e = try #require(j.letzter(.bern, f.code))
                #expect(e.passt != tausch && !e.selbständig)
                #expect(e.vergleich.contains(f.erklärung) && e.vergleich.contains(f.passend))
            }
        }
    }

    @Test func nurNachEinerStationUndNieMitFremderNummer() throws {
        var h = Lernreise()
        ablehnen(&h, .fallprobeV1(id, .beginnen(vertauscht: true)))
        h = try start()
        ablehnen(&h, .fallprobeV1(.init(code, .bern, 1), .beginnen(vertauscht: true)))
        ablehnen(&h, .fallprobeV1(.init(code, .luzern, 2), .beginnen(vertauscht: true)))
        ablehnen(&h, .fallprobeV1(id, .hilfe(1)))
        try spiel(&h, .profil(.luzern, 2))
        ablehnen(&h, .fallprobeV1(id, .beginnen(vertauscht: false)))
    }

    @Test func keineSpruengeKeineDoppelbuchungKeineAenderungAnDerStation() throws {
        var h = try start()
        let vorher = h.stationen
        let ziel = try #require(h.zusatzwege(id).first)
        #expect(ziel.weg == .fallprobe && h.erreichbar(ziel))
        try spiel(&h, .fallprobeV1(id, .beginnen(vertauscht: true)))
        for z: Fallheft.Zug in [.beginnen(vertauscht: false), .hilfe(0), .hilfe(2), .prüfen(-1), .prüfen(2)] {
            ablehnen(&h, .fallprobeV1(id, z))
        }
        try spiel(&h, .fallprobeV1(id, .hilfe(1)))
        ablehnen(&h, .fallprobeV1(id, .hilfe(1)))
        try spiel(&h, .fallprobeV1(id, .hilfe(2)))
        ablehnen(&h, .fallprobeV1(id, .hilfe(3)))
        try spiel(&h, .fallprobeV1(id, .prüfen(1)))
        ablehnen(&h, .fallprobeV1(id, .prüfen(0)))
        ablehnen(&h, .fallprobeV1(id, .beginnen(vertauscht: false)))
        #expect(h.stationen == vorher && h.fallheft.belege.count == 1)
        #expect(h.erreichbar(ziel) && h.fallheft.belege[0].passt)
    }

    @Test func profilwechselUndFortsetzenOhneAntwortVerrat() throws {
        var h = try start()
        try spiel(&h, .fallprobeV1(id, .beginnen(vertauscht: true)))
        try spiel(&h, .fallprobeV1(id, .hilfe(1)))
        let punkt = try #require(h.weiterlernen.first)
        #expect(punkt.weg == .fallprobe(id) && h.zusatzwege(id).first?.begonnen == true)
        let f = try #require(Fallprobe.finden(code))
        #expect(!punkt.hinweis.contains(f.passend) && !punkt.hinweis.contains(f.tipp))
        try spiel(&h, .profil(.bern, 1))
        #expect(!h.weiterlernen.contains(punkt) && h.zusatzwege(id).isEmpty)
        ablehnen(&h, .fallprobeV1(id, .prüfen(1)))
        try spiel(&h, .profil(.luzern, 1))
        #expect(h.weiterlernen.contains(punkt))
        try spiel(&h, .fallprobeV1(id, .prüfen(1)))
        #expect(!h.weiterlernen.contains(punkt) && h.zusatzwege(id).first?.begonnen == false)
    }

    @Test func faelligkeitBeiFehlerHilfeUndEigenerLoesung() throws {
        for (wahl, hilfe, tage) in [(1, false, 1), (0, true, 1), (0, false, 3)] {
            var h = try start()
            let e = try eintrag(&h, 100, wahl: wahl, hilfe: hilfe)
            let ab = Int64(100 + tage * 86_400)
            #expect(e.ab == ab && e.selbständig == (tage == 3))
            #expect(h.fallheft.stand(.luzern, code, jetzt: ab - 1) == .warten(ab))
            #expect(h.fallheft.stand(.luzern, code, jetzt: ab) == .fällig)
            let weg = Wiederblick.Weg.fallprobe(code)
            #expect(!Wiederblick(h, jetzt: ab - 1).punkte.contains { $0.weg == weg })
            let p = try #require(Wiederblick(h, jetzt: ab).punkte.first { $0.weg == weg })
            #expect(h.verfügbar(p, jetzt: ab))
            let nr = h.fallheft.nächste(.luzern, code)
            try spiel(&h, .fallprobeV1(nr, .beginnen(vertauscht: false)), ab)
            #expect(!h.verfügbar(p, jetzt: ab))
            #expect(h.fallheft.stand(.luzern, code, jetzt: ab) == .offen)
            try spiel(&h, .fallprobeV1(nr, .prüfen(0)), ab)
            #expect(!h.verfügbar(p, jetzt: ab + 14 * 86_400))
        }
    }

    @Test func fruehesUebenVerlaengertNichtUndVerzoegerteAbgabeZaehltNichtAlsAbruf() throws {
        var h = try start()
        let e = try eintrag(&h, 100, wahl: 1)
        let früh = try eintrag(&h, 110)
        #expect(e.ab == früh.ab && früh.serie == 0)
        let nr = h.fallheft.nächste(.luzern, code)
        try spiel(&h, .fallprobeV1(nr, .beginnen(vertauscht: true)), 86_499)
        try spiel(&h, .fallprobeV1(nr, .prüfen(1)), 86_501)
        #expect(h.fallheft.stand(.luzern, code, jetzt: 86_501) == .fällig)
        #expect(h.fallheft.belege.last?.serie == 0)
    }

    @Test func abstandWaechstNachPausenUndSinktBeiHilfen() throws {
        var h = try start()
        var t: Int64 = 100
        for tage: Int64 in [3, 7, 14, 14] {
            let b = try eintrag(&h, t)
            t += tage * 86_400
            #expect(b.ab == t)
        }
        let b = try eintrag(&h, t, hilfe: true)
        #expect(b.ab == t + 86_400 && b.serie == 0)
    }

    @Test func rueckwaertsUndObereZeitgrenzeErzeugenKeinFaellig() throws {
        var h = try start()
        _ = try eintrag(&h, 200)
        #expect(h.fallheft.stand(.luzern, code, jetzt: 150) == .zeitUnklar)
        let b = try eintrag(&h, 150)
        #expect(b.ab == nil && b.serie == 0)
        #expect(Wiederblick(h, jetzt: 400_000).zeitUnklar)
        let ende = try eintrag(&h, 253_402_300_799)
        #expect(ende.ab == nil)
    }

    @Test func reiseLaedtJedenZwischenstandNachNeustart() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let reise = try start()
        var h = Lernreise()
        let aktionen: [Lernreise.Aktion] = reise.schritte.map(\.aktion) + [
            .fallprobeV1(id, .beginnen(vertauscht: true)), .fallprobeV1(id, .hilfe(1)),
            .fallprobeV1(id, .hilfe(2)), .fallprobeV1(id, .prüfen(0))]
        for a in aktionen {
            let vor = h
            try spiel(&h, a)
            let ort = try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
            try ort.speichern(h, nach: vor)
            let geladen = try ort.laden()
            try #require(geladen == h)
            h = geladen
        }
        #expect(h.fallheft.belege.last?.passt == false)
        #expect(h.fallheft.belege.last?.blatt.hilfen == 2)
    }
}
