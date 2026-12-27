import Foundation
import Testing
@testable import TaskEngine

@MainActor
struct DeutschwerkstattTests {
    private func neu() throws -> URL {
        let u = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: u, withIntermediateDirectories: true)
        return u
    }

    private func ziel(_ u: URL, _ fach: Hausablage.Fach = .deutsch) -> Hausablage {
        Hausablage(basis: u, profil: .fuchs, fach: fach) { $0.base64EncodedString() }
    }

    @Test func schreibenUeberarbeitenNeustartUndVollstaendigeLoeschung() async throws {
        let u = try neu()
        defer { try? FileManager.default.removeItem(at: u) }
        let q = Reiseablage.gemeinsam
        let haus = ziel(u, .hausaufgaben), ort = ziel(u)
        let h0 = try await q.hausblatt(haus), d0 = try await q.hausblatt(ort)
        #expect(h0.blatt == nil && d0.blatt == nil)
        var arbeitsblatt = Hausblatt(kanton: .bern, klasse: 3)
        arbeitsblatt.auftrag = "Zerlege die Zahl."
        try await q.hausblatt(haus, ersetzen: arbeitsblatt, nach: h0)
        let s = try #require(Lernstation.finden("D.4.A.1.e"))
        var brief = Hausblatt(kanton: .luzern, klasse: s.klasse)
        brief.auftrag = s.code
        brief.weg = "Das Schloss\nHeute im Saal"
        brief.fassung = "Das grüne Schloss\nHeute im Saal"
        await #expect(throws: Hausablage.Fehler.konflikt) { try await q.hausblatt(ort, ersetzen: brief, nach: h0) }
        let d1 = try await q.hausblatt(ort, ersetzen: brief, nach: d0)
        #expect(d1.blatt?.vergleich?.contains("Wort 2") == true)
        let getrennterStand = try await q.hausblatt(haus)
        #expect(getrennterStand.blatt == arbeitsblatt)
        let neu = try await q.hausblatt(ziel(u))
        #expect(neu.blatt == brief && !neu.beschädigt)
        #expect(!Lernreise().bericht().contains(brief.fassung))
        await #expect(throws: Hausablage.Fehler.konflikt) { try await q.hausblatt(ort, ersetzen: brief, nach: d0) }
        let leer = try await q.hausblatt(ort, ersetzen: nil, nach: neu)
        #expect(leer.blatt == nil && !leer.beschädigt)
        _ = try await q.hausblatt(ort, ersetzen: brief, nach: leer)
        var z = try Reisezeichen.laden(in: u)
        try z.zumLöschenVormerken(in: u, erwartet: .fuchs)
        await #expect(throws: Hausablage.Fehler.profil) { try await q.hausblatt(ort) }
        _ = try await q.profildatenEntfernen(in: u, erwartet: z) { _ in }
        for fach in Hausablage.Fach.allCases {
            let datei = Hausablage.datei(in: u, profil: .fuchs, fach: fach)
            #expect(!FileManager.default.fileExists(atPath: datei.path))
        }
        await #expect(throws: Hausablage.Fehler.konflikt) { try await q.hausblatt(ort, ersetzen: brief, nach: leer) }
    }

    @Test func keineAufgabenfremdenOderPrivatenTexteInDerDeutschablage() async throws {
        let u = try neu()
        defer { try? FileManager.default.removeItem(at: u) }
        let q = Reiseablage.gemeinsam, ort = ziel(u)
        let d = try await q.hausblatt(ort)
        for (id, text) in [("Schreibheft", ""), ("D.1.A.1.a", "Ich wohne am See."),
                           ("D.4.G.1.e", "Der Wald ist grün."), ("MA.1.A.1.b", "Vier Frösche."),
                           ("Schreibheft", "Mein Passwort"), ("Schreibheft", String(repeating: "ä", count: 601))] {
            var b = Hausblatt(kanton: .luzern, klasse: 1)
            b.auftrag = id
            b.weg = text
            await #expect(throws: Hausablage.Fehler.inhalt) { try await q.hausblatt(ort, ersetzen: b, nach: d) }
        }
        var b = Hausblatt(kanton: .luzern, klasse: 1)
        b.auftrag = "Schreibheft"
        b.fassung = "Zwei blaue Tassen."
        try await q.hausblatt(ort, ersetzen: b, nach: d)
        let h = ziel(u, .hausaufgaben)
        let h0 = try await q.hausblatt(h)
        try await q.hausblatt(h, ersetzen: b, nach: h0)
        let fremd = try Data(contentsOf: Hausablage.datei(in: u, profil: .fuchs))
        try fremd.write(to: Hausablage.datei(in: u, profil: .fuchs, fach: .deutsch))
        let defekt = try await q.hausblatt(ort)
        #expect(defekt.beschädigt && defekt.blatt == nil)
        await #expect(throws: Hausablage.Fehler.beschädigt) { try await q.hausblatt(ort, ersetzen: b, nach: defekt) }
    }

    @Test func textplanTrenntLeereDoppelteUndWeitereZeilen() {
        let leer = Schreibplan.prüfen("")
        #expect(leer.count == 3)
        let d = Schreibplan.prüfen("Der Hof soll grün sein.\n  DER HOF  soll grün sein.  \n1234")
        #expect(d[1].contains("oben schon") && d[2] == leer[2])
        let e = Schreibplan.prüfen("Der Weg ist schön.\nHier gibt es Blumen.\nEtwa Tulpen.\nAuch Rosen.")
        #expect(e.count == 4 && e[1].contains("weil") && e[2] != leer[2])
        #expect(!e.joined().contains("Rosen"))
    }

    @Test func hinweiseFuerZweiLesartenMitFreierReihenfolge() throws {
        #expect(Lesespur.für(0) == nil && Lesespur.für(7) == nil)
        let richtig = [[(0, 0), (0, 1), (2, 2)], [(1, 1), (1, 3), (2, 2)], [(0, 1), (0, 3), (1, 0), (1, 2), (1, 4)]]
        for klasse in 1...6 {
            let s = try #require(Lesespur.für(klasse))
            let zulässig = richtig[(klasse - 1) / 2].map { Lesespur.Wahl($0.0, $0.1) }
            let paare = s.ideen.indices.flatMap { i in s.absätze.indices.map { Lesespur.Wahl(i, $0) } }
            #expect(s.vergleichen(.init(-1, 0), .init(0, 0)) == nil)
            #expect(s.vergleichen(.init(0, 0), .init(2, s.absätze.count)) == nil)
            for a in paare {
                for b in paare {
                    let v = try #require(s.vergleichen(a, b))
                    let möglich = a.idee != b.idee && zulässig.contains(a) && zulässig.contains(b)
                    if case .zwei(let x, let y) = v {
                        #expect(möglich && !x.isEmpty && !y.isEmpty)
                    } else { #expect(!möglich) }
                    #expect((v == .andereIdee) == (a.idee == b.idee))
                    #expect(!v.text.isEmpty)
                }
            }
        }
    }

    @Test func tonUndLesefassungDurchJedenSpeicherschritt() throws {
        let u = try neu()
        defer { try? FileManager.default.removeItem(at: u) }
        let datei = try Reisespeicher(basis: u, profileID: Bildprofil.fuchs.rawValue) { $0.base64EncodedString() }
        let s = try #require(Lernstation.finden("D.1.A.1.a"))
        let id = Stationsjournal.Kennung(s.code, .luzern, 1)
        var heft = try datei.laden()
        let schritte: [Stationsjournal.Schritt] = [
            .öffnen, .anfragen(.vorlage), .rückmeldung(1, .gestartet), .lesefassung, .zurFrage,
            .anfragen(.frage), .auswahl, .anfragen(.antwort(0)), .rückmeldung(3, .ausfall), .abgeben(.wahl(s.richtig))
        ]
        for schritt in schritte {
            let vorher = heft
            let ok = heft.anwenden(.stationV1(id, schritt), zeit: 77)
            try #require(ok)
            try datei.speichern(heft, nach: vorher)
            let kopie = try datei.laden()
            #expect(kopie == heft)
            heft = kopie
        }
        let b = try #require(heft.stationen.belege.last)
        #expect(b.blatt.lesefassung && b.blatt.stimme.stand(.vorlage) == [.gestartet])
        #expect(b.blatt.stimme.stand(.frage) == [.ungeklärt])
        #expect(b.blatt.stimme.stand(.antwort(0)) == [.ausfall])
    }
}
