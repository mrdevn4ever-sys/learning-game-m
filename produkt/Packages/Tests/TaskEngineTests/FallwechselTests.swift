import Foundation
import Testing
@testable import TaskEngine

struct FallwechselTests: Stationsprobe {
    private let k = Reisekanton.luzern
    private let c = "MU.1.A.1.a"
    private let tag: Int64 = 86_400

    private func verlauf() throws -> Lernreise {
        var h = Lernreise()
        let id = ID(c, k, 1)
        let s = try #require(Lernstation.finden(c))
        try vorbereiten(&h, id, s)
        try setze(&h, id, .zurFrageV2)
        try setze(&h, id, .abgeben(.wort(s.richtig)))
        return h
    }

    private func zug(_ h: inout Lernreise, _ nr: Int, _ z: Fallheft.Zug, _ t: Int64 = 100, ok: Bool = true) throws {
        let vorher = h
        let angenommen = h.anwenden(.fallprobeV1(ID(c, k, nr), z), zeit: t)
        try #require(angenommen == ok, "\(nr) · \(z)")
        if !ok { #expect(h == vorher) }
    }

    private func beginn(_ h: inout Lernreise, _ nr: Int, _ t: Int64 = 100) throws {
        try zug(&h, nr, .öffnenV2(nr.isMultiple(of: 2) ? .wechsel : .ausgang, vertauscht: false), t)
    }

    @Test func zweiVerschiedeneFassungenJeStation() throws {
        let alle = Array(Fallprobe.alle.values) + Array(Fallprobe.wechsel.values)
        try #require(alle.count == 1304)
        #expect(Set(Fallprobe.alle.keys) == Set(Fallprobe.wechsel.keys))
        #expect(Set(alle.map { $0.frage.lowercased() }).count == 1304)
        #expect(Set(alle.map { $0.tipp.lowercased() }).count == 1304)
        #expect(Set(alle.map { $0.erklärung.lowercased() }).count == 1304)
        #expect(Fallprobe.finden(c)?.frage.contains("Tunnel") == true)
        #expect(Fallprobe.finden(c, form: .wechsel)?.frage.contains("Mia") == true)
        #expect(Fallprobe.finden("Fremd", form: .wechsel) == nil)
    }

    @Test func alleUebertragungenMitBeidenAntwortfolgenUndDreiHilfen() throws {
        for f in Fallprobe.wechsel.values {
            let s = try #require(Lernstation.finden(f.code))
            for ort in Reisekanton.allCases {
                var j = Fallheft()
                let a = ID(f.code, ort, 1), b = ID(f.code, ort, 2)
                let tausch = ort == .bern
                for z: Fallheft.Zug in [.öffnenV2(.ausgang, vertauscht: false), .prüfen(1)] {
                    let ok = j.anwenden(a, z, zeit: 100)
                    try #require(ok)
                }
                #expect(j.vorschau(ort, f.code) == f)
                for n in 0...3 {
                    let z: Fallheft.Zug = n == 0 ? .öffnenV2(.wechsel, vertauscht: tausch) : .hilfe(n)
                    let ok = j.anwenden(b, z, zeit: tag + 100)
                    try #require(ok)
                    let blatt = try #require(j.blatt(ort, f.code))
                    #expect(blatt.vorher == .abweichend && blatt.orientierung != nil)
                    #expect(blatt.antworten[tausch ? 1 : 0] == f.passend)
                    #expect(blatt.hinweise == Array([f.tipp, s.wissen, s.beispiel].prefix(n)))
                    #expect(!blatt.vorlesen.contains(f.erklärung))
                }
                let fertig = j.anwenden(b, .prüfen(tausch ? 1 : 0), zeit: tag + 100)
                try #require(fertig)
                let e = try #require(j.letzter(ort, f.code))
                #expect(e.ergebnis == .mitHilfe && e.ab == 2 * tag + 100)
                #expect(e.antwort == f.passend && e.vergleich.contains(f.erklärung))
                #expect(j.nächsteForm(ort, f.code) == .ausgang)
            }
        }
    }

    @Test func unsicherOhneAntwortOhneFalschesUrteil() throws {
        for n in 0...3 {
            var h = try verlauf()
            let station = h.stationen
            try beginn(&h, 1)
            for i in 0..<n { try zug(&h, 1, .hilfe(i + 1)) }
            try zug(&h, 1, .unsicherV2)
            let e = try #require(h.fallheft.letzter(k, c))
            #expect(e.ergebnis == .unsicher && e.wahl == nil && e.antwort == nil)
            #expect(e.serie == 0 && e.ab == tag + 100 && !e.selbständig)
            #expect(!e.vergleich.contains("Deine Wahl") && !e.vergleich.contains("Passender ist"))
            #expect(e.vergleich.contains(e.blatt.aufgabe.passend))
            #expect(e.vergleich.contains(e.blatt.aufgabe.erklärung))
            #expect(h.stationen == station)
            try zug(&h, 1, .prüfen(0), ok: false)
            try zug(&h, 1, .unsicherV2, ok: false)
            try beginn(&h, 2, tag + 100)
            #expect(h.fallheft.blatt(k, c)?.vorher == .unsicher)
        }
    }

    @Test func vorgezogeneAntwortZaehltNurAlsUebung() throws {
        var h = try verlauf()
        try beginn(&h, 1)
        try zug(&h, 1, .prüfen(0))
        try beginn(&h, 2, 101)
        try zug(&h, 2, .prüfen(0), 102)
        let e = try #require(h.fallheft.letzter(k, c))
        #expect(e.ergebnis == .geübt && !e.selbständig && e.passt)
        #expect(e.serie == 1 && e.ab == 100 + 3 * tag)
        try beginn(&h, 3, 100 + 3 * tag)
        try zug(&h, 3, .prüfen(0), 100 + 3 * tag)
        #expect(h.fallheft.belege.last?.ab == 100 + 10 * tag)
        #expect(h.fallheft.belege.last?.ergebnis == .passend)
    }

    @Test func nurDerLetzteVergleichZaehltMitExakterTagesgrenze() throws {
        for dauer: Int64 in [0, 1, 86_399, 86_400, 86_401] {
            var h = try verlauf()
            try beginn(&h, 1)
            try zug(&h, 1, .prüfen(1))
            let termin = 100 + tag
            try zug(&h, 1, .vergleichenV2, 100)
            try zug(&h, 1, .vergleichenV2, termin)
            #expect(h.fallheft.vergleichsnummer == 2)
            #expect(h.fallheft.nachgelesen(ID(c, k, 1)) == termin)
            let beginnzeit = termin + dauer
            try beginn(&h, 2, beginnzeit)
            try zug(&h, 1, .vergleichenV2, beginnzeit, ok: false)
            try zug(&h, 2, .prüfen(0), beginnzeit)
            let e = try #require(h.fallheft.letzter(k, c))
            let frisch = dauer < tag
            #expect(e.blatt.vergleichGesehen == frisch && e.selbständig != frisch)
            #expect(e.ab == beginnzeit + (frisch ? tag : 3 * tag))
            #expect(h.fallheft.nachgelesen(ID(c, k, 1)) == nil)
        }
    }

    @Test func alterStartUndOffenesBlattBleibenLesbar() throws {
        var h = try verlauf()
        for nr in 1...2 {
            try zug(&h, nr, .beginnen(vertauscht: true))
            #expect(h.fallheft.blatt(k, c)?.aufgabe == Fallprobe.finden(c))
            try zug(&h, nr, .hilfe(1))
            try zug(&h, nr, .hilfe(2))
            try zug(&h, nr, .hilfe(3), ok: false)
            try zug(&h, nr, .unsicherV2, ok: false)
            try zug(&h, nr, .prüfen(1))
        }
        try zug(&h, 3, .öffnenV2(.wechsel, vertauscht: false))
        #expect(h.fallheft.blatt(k, c)?.form == .wechsel)
        try zug(&h, 3, .unsicherV2)
        try zug(&h, 4, .beginnen(vertauscht: false), ok: false)
    }

    @Test func keineFremdeFormUndKeineWiederholungVeralteterSchritte() throws {
        var h = try verlauf()
        try zug(&h, 1, .vergleichenV2, ok: false)
        try zug(&h, 1, .öffnenV2(.wechsel, vertauscht: false), ok: false)
        try beginn(&h, 1)
        try zug(&h, 1, .hilfe(3), ok: false)
        try zug(&h, 1, .prüfen(2), ok: false)
        try zug(&h, 1, .unsicherV2)
        try zug(&h, 2, .öffnenV2(.ausgang, vertauscht: false), ok: false)
        try beginn(&h, 2)
        try zug(&h, 1, .prüfen(1), ok: false)
        for n in 1...3 { try zug(&h, 2, .hilfe(n)) }
        try zug(&h, 2, .hilfe(4), ok: false)
        try zug(&h, 2, .prüfen(1))
        try zug(&h, 1, .vergleichenV2, ok: false)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.ergebnis == .abweichend && e.antwort == e.blatt.aufgabe.gegenbeispiel)
        #expect(e.vergleich.contains(e.blatt.aufgabe.passend))
    }

    @Test func wechselUndTippUeberlebenJedenNeustart() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        var h = try verlauf()
        try beginn(&h, 1)
        try zug(&h, 1, .unsicherV2)
        try zug(&h, 1, .vergleichenV2)
        try zug(&h, 2, .öffnenV2(.wechsel, vertauscht: true))
        for n in 1...3 { try zug(&h, 2, .hilfe(n)) }
        try zug(&h, 2, .prüfen(0))
        var geladen = Lernreise()
        for schritt in h.schritte {
            let alt = geladen
            let ok = geladen.anwenden(schritt.aktion, zeit: schritt.zeit)
            try #require(ok)
            let ort = try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
            try ort.speichern(geladen, nach: alt)
            let neu = try ort.laden()
            try #require(neu == geladen)
            geladen = neu
        }
        #expect(geladen == h)
        #expect(geladen.fallheft.belege.map(\.ergebnis) == [.unsicher, .abweichend])
        #expect(geladen.fallheft.belege.last?.blatt.vergleichGesehen == true)
    }

    @Test func zeitZurueckVorDemOeffnenBleibtMarkiert() throws {
        var h = try verlauf()
        try beginn(&h, 1, 500)
        try zug(&h, 1, .unsicherV2, 500)
        try beginn(&h, 2, 499)
        try zug(&h, 2, .prüfen(0), tag + 500)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.ab == nil && e.zeitUnklar && e.serie == 0 && e.ergebnis == .geübt)
        #expect(h.fallheft.stand(k, c, jetzt: tag + 501) == .zeitUnklar)
    }

    @Test func unsicherheitZurueckZumAnderenFallNurImEigenenProfil() throws {
        var h = try verlauf()
        try beginn(&h, 1)
        try zug(&h, 1, .unsicherV2)
        let t = tag + 100
        let p = try #require(Wiederblick(h, jetzt: t).punkte.first { $0.weg == .fallprobe(c) })
        let fremd = h.anwenden(.profil(.bern, 1), zeit: t)
        try #require(fremd)
        #expect(!h.verfügbar(p, jetzt: t))
        try zug(&h, 1, .vergleichenV2, t, ok: false)
        #expect(h.fallheft.nächsteForm(.bern, c) == .ausgang)
        let wieder = h.anwenden(.profil(k, 1), zeit: t)
        try #require(wieder)
        #expect(h.verfügbar(p, jetzt: t))
        try beginn(&h, 2, t)
        #expect(!h.verfügbar(p, jetzt: t))
        #expect(h.weiterlernen.first?.weg == .fallprobe(ID(c, k, 2)))
        try zug(&h, 2, .prüfen(0), t)
        #expect(h.fallheft.belege.last?.ergebnis == .passend)
    }

    @Test func neueVorschauUndHilfenBeiAllenFragen() throws {
        var anzahl = 0, geteilt = 0
        for c in Fallprobe.alle.keys {
            for k in Reisekanton.allCases {
                let tausch = k == .bern
                var j = Fallheft()
                for nr in 1...2 {
                    let zeit = Int64(nr) * tag, id = ID(c, k, nr)
                    let form: Fallprobe.Form = nr == 1 ? .ausgang : .wechsel
                    let f = try #require(Fallprobe.finden(c, form: form))
                    let start = j.anwenden(id, .frageV3(form, vertauscht: tausch), zeit: zeit)
                    try #require(start)
                    let b = try #require(j.blatt(k, c))
                    try #require(b.verdeckt && b.hinweise.isEmpty && b.fallbezogen)
                    #expect(b.vorlesen.contains(f.frage))
                    #expect(!b.vorlesen.contains("\nA. ") && !b.vorlesen.contains("\nB. "))
                    #expect(f.abschnitte.joined(separator: " ") == f.frage)
                    #expect(f.abschnitte.last?.hasSuffix("?") == true)
                    if f.abschnitte.count == 2 {
                        let ok = j.anwenden(id, .gliedernV3, zeit: zeit)
                        try #require(ok)
                        let v = try #require(j.blatt(k, c))
                        #expect(v.vorlesen.contains(f.aufgeteilt) && v.verdeckt)
                        geteilt += 1
                    } else {
                        let ok = j.anwenden(id, .gliedernV3, zeit: zeit)
                        #expect(!ok && f.abschnitte == [f.frage])
                    }
                    let zeigen = j.anwenden(id, .ideenV3, zeit: zeit)
                    try #require(zeigen)
                    for n in 1...3 {
                        let ok = j.anwenden(id, .hilfe(n), zeit: zeit)
                        try #require(ok)
                        let v = try #require(j.blatt(k, c))
                        try #require(!v.verdeckt && v.hinweise.count == n)
                        #expect(v.hinweise[0] == f.tipp)
                        if n >= 2 {
                            #expect(v.hinweise[1].contains("A. " + v.antworten[0]))
                            #expect(v.hinweise[1].contains("B. " + v.antworten[1]))
                        }
                        #expect(v.vorlesen.contains(f.erklärung) == (n == 3))
                        #expect(v.vorlesen.contains(v.hinweise.joined(separator: "\n")))
                    }
                    let abgabe = j.anwenden(id, .prüfen(tausch ? 1 : 0), zeit: zeit)
                    try #require(abgabe)
                    let e = try #require(j.letzter(k, c))
                    #expect(e.passt && e.ergebnis == .mitHilfe && e.serie == 0 && e.ab == zeit + tag)
                    #expect(e.lesetext == f.frage + "\n" + e.vergleich)
                    #expect(e.denkauftrag.contains(f.passend) && e.denkauftrag.contains(f.gegenbeispiel))
                    #expect(e.blatt.hilfetext.contains(f.aufgeteilt) && e.blatt.hilfetext.contains(f.erklärung))
                    #expect(e.denkauftrag.contains(f.tipp) && e.denkauftrag.contains(f.aufgeteilt))
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 2608 && geteilt == 2600)
    }

    @Test func keineAbgabeOderHinweiseVorDenIdeen() throws {
        var h = try verlauf()
        try zug(&h, 1, .frageV3(.wechsel, vertauscht: true), ok: false)
        try zug(&h, 1, .frageV3(.ausgang, vertauscht: true))
        for schritt: Fallheft.Zug in [.hilfe(1), .prüfen(0), .unsicherV2, .rückblickV3,
                                      .frageV3(.ausgang, vertauscht: true), .öffnenV2(.ausgang, vertauscht: false)] {
            try zug(&h, 1, schritt, ok: false)
        }
        try zug(&h, 2, .ideenV3, ok: false)
        try zug(&h, 1, .gliedernV3)
        try zug(&h, 1, .gliedernV3, ok: false)
        try zug(&h, 1, .ideenV3)
        for schritt: Fallheft.Zug in [.gliedernV3, .rückblickV3, .ideenV3] {
            try zug(&h, 1, schritt, ok: false)
        }
        try zug(&h, 1, .prüfen(1))
        let e = try #require(h.fallheft.belege.last)
        #expect(e.passt && e.blatt.gegliedert && e.ergebnis == .mitHilfe && e.ab == 100 + tag)
    }

    @Test func rueckblickBeiFehlenderOderRuecklaeufigerZeit() throws {
        for zeit: Int64 in [0, 100, 199_999] {
            var h = try verlauf()
            try beginn(&h, 1, 200_000)
            try zug(&h, 1, .unsicherV2, 200_000)
            try zug(&h, 1, .vergleichenV2, zeit)
            let t: Int64 = 200_000 + tag
            try beginn(&h, 2, t)
            try zug(&h, 2, .prüfen(0), t)
            let e = try #require(h.fallheft.belege.last)
            #expect(e.passt && !e.selbständig && e.serie == 0 && e.ab == t + tag)
            #expect(e.blatt.lesezeitOffen && !e.blatt.vergleichGesehen)
            #expect(e.vergleich.contains("Abstand dazu ist unklar") && !e.vergleich.contains("frisch"))
            try beginn(&h, 3, t + tag)
            try zug(&h, 3, .prüfen(0), t + tag)
            #expect(h.fallheft.belege.last?.selbständig == true)
        }
    }

    @Test func frueheVorschauUndSpaetesZeigenBleibenUebung() throws {
        var h = try verlauf()
        try beginn(&h, 1)
        try zug(&h, 1, .prüfen(1))
        let ab = 100 + tag
        try zug(&h, 2, .frageV3(.wechsel, vertauscht: false), ab - 1)
        #expect(h.fallheft.stand(k, c, jetzt: ab) == .offen)
        #expect(h.fallheft.terminstand(k, c, jetzt: ab) == .fällig)
        try zug(&h, 2, .ideenV3, ab + 1)
        try zug(&h, 2, .prüfen(0), ab + 1)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.ergebnis == .geübt && e.ab == ab && e.blatt.beginn == ab - 1)
    }

    @Test func frischerFehlerBeiVerstrichenemTermin() throws {
        var h = try verlauf()
        try beginn(&h, 1)
        try zug(&h, 1, .prüfen(1))
        let ab = 100 + tag
        try beginn(&h, 2, ab - 1)
        try zug(&h, 2, .prüfen(1), ab + 1)
        #expect(h.fallheft.belege.last?.ab == ab)
        try beginn(&h, 3, ab + 1)
        try zug(&h, 3, .prüfen(0), ab + 1)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.ergebnis == .geübt && e.serie == 0 && e.ab == ab + 1 + tag)
        #expect(e.blatt.kurzePause && !e.blatt.direkt)
    }

    @Test func neueZeitbasisOhneFremdeFrist() throws {
        var h = try verlauf()
        try beginn(&h, 1, 2_000_000_000)
        try zug(&h, 1, .prüfen(0), 2_000_000_000)
        #expect(h.fallheft.terminstand(k, c, jetzt: 300) == .zeitUnklar)
        let weg = h.anwenden(.profil(.bern, 1), zeit: 300)
        let heim = h.anwenden(.profil(k, 1), zeit: 301)
        try #require(weg && heim)
        #expect(h.fallheft.stand(k, c, jetzt: 2_001_000_000) == .zeitUnklar)
        try beginn(&h, 2, 302)
        try zug(&h, 2, .prüfen(0), 302)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.blatt.letztePauseOffen && !e.selbständig && e.serie == 0)
        #expect(h.fallheft.stand(k, c, jetzt: 302) == .warten(302 + tag))
        try beginn(&h, 3, 302 + tag)
        try zug(&h, 3, .prüfen(0), 302 + tag)
        #expect(h.fallheft.belege.last?.ab == 302 + 4 * tag)
    }

    @Test func unterbruchBeiOffenerVorschau() throws {
        var h = try verlauf()
        try zug(&h, 1, .frageV3(.ausgang, vertauscht: false), 200)
        let a = h.anwenden(.profil(.bern, 1), zeit: 150)
        let b = h.anwenden(.profil(k, 1), zeit: 201)
        try #require(a && b)
        try zug(&h, 1, .ideenV3, 201)
        try zug(&h, 1, .prüfen(0), 201)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.zeitUnklar && e.ab == nil && !e.selbständig && e.passt)
        var ende = try verlauf()
        let grenze: Int64 = 253_402_300_799
        try zug(&ende, 1, .frageV3(.ausgang, vertauscht: false), grenze)
        try zug(&ende, 1, .ideenV3, grenze)
        try zug(&ende, 1, .prüfen(0), grenze)
        let bEnde = try #require(ende.fallheft.belege.last)
        #expect(bEnde.ab == nil && bEnde.serie == 0 && !bEnde.selbständig)
    }

    @Test func nachlesenInVorschauUeberlebtNeustart() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        var h = try verlauf()
        try zug(&h, 1, .frageV3(.ausgang, vertauscht: false))
        try zug(&h, 1, .ideenV3)
        try zug(&h, 1, .unsicherV2)
        let ab = 100 + tag
        try zug(&h, 2, .frageV3(.wechsel, vertauscht: true), ab)
        try zug(&h, 2, .rückblickV3, ab)
        try zug(&h, 1, .vergleichenV2, ab, ok: false)
        try zug(&h, 2, .rückblickV3, ab + 1)
        #expect(h.weiterlernen.first?.weg == .fallprobe(ID(c, k, 2)))
        try zug(&h, 2, .ideenV3, ab + tag + 2)
        try zug(&h, 2, .prüfen(1), ab + tag + 2)
        let e = try #require(h.fallheft.belege.last)
        #expect(e.blatt.vergleichGesehen && e.ergebnis == .mitHilfe && e.passt)
        #expect(h.fallheft.vergleichsnummer == 2)
        var gelesen = Lernreise()
        for schritt in h.schritte {
            let alt = gelesen
            let ok = gelesen.anwenden(schritt.aktion, zeit: schritt.zeit)
            try #require(ok)
            let ort = try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
            try ort.speichern(gelesen, nach: alt)
            let neu = try ort.laden()
            try #require(neu == gelesen)
            gelesen = neu
        }
        #expect(gelesen == h)
    }
}
