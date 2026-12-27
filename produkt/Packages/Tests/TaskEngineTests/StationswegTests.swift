import Foundation
import Testing
@testable import TaskEngine

struct StationswegTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private let code = "MA.1.A.4.a"

    private func anwenden(_ h: inout Lernreise, _ id: ID, _ schritte: [Schritt], zeit: Int64 = 100, ok: Bool = true) throws {
        for schritt in schritte {
            let vorher = h
            let ergebnis = h.anwenden(.stationV1(id, schritt), zeit: zeit)
            try #require(ergebnis == ok, "\(schritt)")
            if !ok { #expect(h == vorher) }
        }
    }

    @Test func ungueltigeAnzeigezeitMachtKeinenVersuchFaellig() throws {
        let s = try #require(Lernstation.finden(code))
        var h = Lernreise()
        _ = h.anwenden(.profil(.luzern, 1), zeit: 80)
        let id = ID(code, .luzern, 1)
        try anwenden(&h, id, [.öffnen, .zurFrage, .abgeben(.zahl(.passend))])
        for zeit: Int64 in [.min, -1, 0, 99, 253_402_300_800, .max] {
            #expect(h.stationen.termin(.luzern, code, jetzt: zeit) == nil)
            #expect(h.stationen.stand(.luzern, code, jetzt: zeit) == .zeitUnklar)
            #expect(h.stationen.wiederholen([s], kanton: .luzern, jetzt: zeit).isEmpty)
        }
        #expect(h.stationen.stand(.luzern, code, jetzt: 253_402_300_799) == .fällig)
    }

    @Test func zweiteAufgabeBleibtEineEigeneAngabeOhneWeiterePunkte() throws {
        for angabe in Stationsjournal.Anwendung.allCases {
            for ort in Reisekanton.allCases {
                var h = Lernreise()
                _ = h.anwenden(.profil(ort, 1), zeit: 90)
                let id = ID(code, ort, 1)
                try anwenden(&h, id, [.zweiteÖffnen, .zweiteAngabe(angabe)], ok: false)
                try anwenden(&h, id, [.öffnen, .zurFrage])
                try anwenden(&h, id, [.zweiteÖffnen, .zweiteAngabe(angabe)], ok: false)
                try anwenden(&h, id, [.abgeben(.zahl(.passend))])
                let vorher = try #require(h.stationen.letzter(ort, code))
                #expect(vorher.zweite == .verdeckt && vorher.passt)
                #expect(h.stationen.termin(ort, code, jetzt: 100) == 259_300)
                try anwenden(&h, id, [.zweiteAngabe(angabe)], ok: false)
                try anwenden(&h, id, [.zweiteÖffnen])
                #expect(h.stationen.letzter(ort, code)?.zweite == .verglichen)
                try anwenden(&h, id, [.zweiteÖffnen], ok: false)
                try anwenden(&h, id, [.zweiteAngabe(angabe)], zeit: 101)
                try anwenden(&h, id, [.zweiteÖffnen, .zweiteAngabe(.passt), .zweiteAngabe(.üben)], ok: false)
                let b = try #require(h.stationen.letzter(ort, code))
                #expect(b.zweite == .eigeneAngabe(angabe) && b.zweite.sichtbar)
                #expect(b.eingabe == vorher.eingabe && b.zeit == vorher.zeit && b.passt == vorher.passt)
                #expect(b.ergebnis == vorher.ergebnis && b.blatt == vorher.blatt)
                #expect(h.stationen.belege.count == 1 && h.verlauf.isEmpty)
                #expect(h.bericht().contains(angabe.titel) && h.bericht().contains("Ausführung bleibt offen"))
                let ab: Int64 = angabe == .passt ? 259_300 : 86_500
                #expect(h.stationen.termin(ort, code, jetzt: 101) == ab)
                #expect(h.stationen.stand(ort, code, jetzt: ab - 1) != .fällig)
                #expect(h.stationen.stand(ort, code, jetzt: ab) == .fällig)
                let weg = try #require(h.stationen.nächsterSchritt(id))
                switch angabe {
                case .passt: #expect(weg.weg == .erklären)
                case .unsicher: #expect(weg.weg == .beispiel && weg.auftrag == b.blatt.station.beispiel)
                case .üben: #expect(weg.weg == .ersterSchritt && weg.auftrag == b.blatt.station.schritt)
                case .offen: #expect(weg.weg == .andersAnwenden && weg.auftrag == b.blatt.station.wechsel)
                }
            }
        }
    }

    @Test func zweiAbweichungenUndNeuerErfolgMitHilfe() throws {
        var h = Lernreise()
        let s = try #require(Lernstation.finden(code))
        for n in 1...3 {
            let id = ID(code, .luzern, n)
            try anwenden(&h, id, [.öffnen])
            if n == 3 { try anwenden(&h, id, [.hilfe(1)]) }
            let eingabe: Lernstation.Eingabe = .zahl(n == 1 ? .anderer : n == 2 ? .gegenwert : .passend)
            try anwenden(&h, id, [.zurFrage, .abgeben(eingabe), .zweiteÖffnen, .zweiteAngabe(.passt)])
            let rat = try #require(h.stationen.nächsterSchritt(id))
            #expect(rat.auftrag == [s.schritt, s.beispiel, s.auftrag][n - 1])
            #expect(rat.weg == [.ersterSchritt, .beispiel, .hinweis][n - 1])
            #expect(h.stationen.termin(.luzern, code, jetzt: 101) == 86_500)
        }
        #expect(h.stationen.belege.map(\.passt) == [false, false, true])
        #expect(h.stationen.nächsterSchritt(ID(code, .luzern, 1))?.weg == .ersterSchritt)
        #expect(h.stationen.nächsterSchritt(ID(code, .bern, 1)) == nil)
    }

    @Test func fristenAeltesteZuerstUndKeineUebernahmeAusAnderemKanton() throws {
        let a = try #require(Lernstation.finden(code))
        let b = try #require(Lernstation.finden("MA.1.A.1.b"))
        let auswahl = [a, b]
        var h = Lernreise()
        let eins = ID(a.code, .luzern, 1)
        let zwei = ID(b.code, .luzern, 1)
        try anwenden(&h, eins, [.öffnen, .zurFrage, .abgeben(.zahl(.passend))])
        try anwenden(&h, zwei, [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(1 - b.richtig))], zeit: 111)
        #expect(h.stationen.nächsterSchritt(zwei)?.auftrag == b.tipp)
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 86_510).isEmpty)
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 86_511) == [b])
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 259_300) == [b, a])
        #expect(h.stationen.wiederholen(auswahl, kanton: .bern, jetzt: 259_300).isEmpty)
        try anwenden(&h, eins, [.zweiteÖffnen, .zweiteAngabe(.üben)], zeit: 259_301)
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 259_301) == [a, b])
        try anwenden(&h, ID(a.code, .luzern, 2), [.öffnen], zeit: 259_302)
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 259_302) == [b])
        _ = h.anwenden(.profil(.bern, 1), zeit: 2)
        #expect(h.stationen.wiederholen(auswahl, kanton: .luzern, jetzt: 259_303).isEmpty)
        #expect(h.stationen.termin(.luzern, b.code, jetzt: 259_303) == nil)
    }

    @Test func alterVersuchUndFalschesProfilAendernKeineBestaetigteAbgabe() throws {
        var h = Lernreise()
        let alt = ID(code, .luzern, 1)
        try anwenden(&h, alt, [.öffnen, .zurFrage, .abgeben(.zahl(.passend)), .zweiteÖffnen])
        for (k, klasse) in [(Reisekanton.bern, 1), (.luzern, 3)] {
            _ = h.anwenden(.profil(k, klasse), zeit: 100)
            try anwenden(&h, alt, [.zweiteAngabe(.unsicher)], ok: false)
        }
        _ = h.anwenden(.profil(.luzern, 1), zeit: 100)
        let neu = ID(code, .luzern, 2)
        try anwenden(&h, neu, [.öffnen])
        try anwenden(&h, alt, [.zweiteAngabe(.üben)], ok: false)
        try anwenden(&h, neu, [.zurFrage, .abgeben(.zahl(.anderer))])
        try anwenden(&h, alt, [.zweiteAngabe(.üben)], ok: false)
        #expect(h.stationen.belege.map(\.zweite) == [.verglichen, .verdeckt])
        #expect(!h.stationen.istAktuell(alt) && h.stationen.istAktuell(neu))
    }

    @Test func neuesHeftUndWiederaufnahmeNachJedemSchritt() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        func speicher(_ profil: Bildprofil) throws -> Reisespeicher {
            try Reisespeicher(basis: ordner, profileID: profil.rawValue) { $0.base64EncodedString() }
        }
        let id = ID(code, .luzern, 1)
        var h = Lernreise()
        let folge: [Schritt] = [.öffnen, .zurFrage, .abgeben(.zahl(.passend)), .zweiteÖffnen, .zweiteAngabe(.unsicher)]
        for schritt in folge {
            let vorher = h
            try anwenden(&h, id, [schritt])
            try speicher(.fuchs).speichern(h, nach: vorher)
            let geladen = try speicher(.fuchs).laden()
            let anderes = try speicher(.hase).laden()
            #expect(geladen == h && anderes.stationen.belege.isEmpty)
            h = geladen
        }
        #expect(h.stationen.nächsterSchritt(id)?.weg == .beispiel)
        #expect(h.stationen.termin(.luzern, code, jetzt: 100) == 86_500)
    }
}
