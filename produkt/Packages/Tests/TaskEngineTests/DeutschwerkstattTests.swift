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

    @Test func blickwechselBeiZweiBelegtenSpurenOderGemeinsamerStelleInBeidenReihenfolgen() throws {
        let stellen = ["Pip spitzt die Ohren und geht zum Fenster.",
                       "Noa greift nach dem Schild, schaut zur Tür und lässt es doch stehen.",
                       "Sie atmete langsam aus."]
        let nummern = [3, 4, 3]
        let deutungen = [[0, 2], [1, 2], [0, 1]]
        var anzahl = 0
        var gemeinsam = 0
        for klasse in 1...6 {
            let s = try #require(Lesespur.für(klasse))
            let stufe = (klasse - 1) / 2
            let paare = s.ideen.indices.flatMap { i in s.absätze.indices.map { Lesespur.Wahl(i, $0) } }
            for a in paare {
                for b in paare {
                    let probe = s.blickwechsel(a, b)
                    let vergleich = try #require(s.vergleichen(a, b))
                    if a.absatz == nummern[stufe] - 1 && b.absatz == a.absatz
                        && [a.idee, b.idee].sorted() == deutungen[stufe] {
                        guard case .offen(let hinweis) = vergleich else {
                            Issue.record("Eine mehrdeutige Stelle ist noch kein zweiter Beleg.")
                            continue
                        }
                        #expect(hinweis.contains("dieselbe Stelle"))
                        gemeinsam += 1
                    } else if case .zwei = vergleich {
                        anzahl += 1
                    } else {
                        #expect(probe == nil)
                        continue
                    }
                    let p = try #require(probe)
                    let rückwärts = try #require(s.blickwechsel(b, a))
                    #expect(p.abschnitt == nummern[stufe])
                    #expect(p.zitat == stellen[stufe])
                    #expect(s.absätze[p.abschnitt - 1].contains(p.zitat))
                    #expect(p.deutungen == Array(rückwärts.deutungen.reversed()))
                    #expect(Set(p.deutungen).count == 2)
                    #expect(p.antworten == [s.ideen[a.idee].gedanke, s.ideen[b.idee].gedanke, "Der neue Satz lässt beides offen."])
                    #expect(p.auftrag.contains("?") && !p.auftrag.isEmpty)
                    let vorlage = s.absätze.joined(separator: " ")
                    #expect(p.sätze.count == 3 && Set(p.sätze).count == 3)
                    for satz in p.sätze.indices {
                        #expect(!vorlage.contains(p.sätze[satz]))
                        for wahl in p.antworten.indices {
                            let text = try #require(p.rückfrage(satz: satz, wahl: wahl))
                            let andereWahl = wahl == 2 ? 2 : 1 - wahl
                            #expect(text == rückwärts.rückfrage(satz: satz, wahl: andereWahl))
                            #expect(text.hasSuffix("?"))
                        }
                    }
                }
            }
        }
        #expect(anzahl == 40)
        #expect(gemeinsam == 12)
    }

    @Test func erfundeneSaetzeStaerkenJeEineIdeeOderLassenBeideOffen() throws {
        let spuren = [[(0, 1), (2, 2)], [(1, 1), (2, 2)], [(0, 3), (1, 2)]]
        let zuordnung = [[1, 2, 0], [2, 1, 0], [0, 1, 2]]
        for i in spuren.indices {
            let s = try #require(Lesespur.für(i * 2 + 1))
            let w = spuren[i].map { Lesespur.Wahl($0.0, $0.1) }
            let p = try #require(s.blickwechsel(w[0], w[1]))
            for satz in 0..<3 {
                for wahl in 0..<3 {
                    let text = try #require(p.rückfrage(satz: satz, wahl: wahl))
                    if wahl != zuordnung[i][satz] {
                        #expect(text.contains("Welches Wort aus") || text.contains("Was ist neu?"))
                        if wahl == 2 {
                            #expect(text.contains("Was bleibt offen?") && !text.contains("zu deiner Idee"))
                        }
                    } else if wahl == 2 {
                        #expect(text.contains("ergänzen"))
                    } else {
                        #expect(text.contains("trotzdem mitspielen"))
                    }
                }
            }
        }
    }

    @Test func blickwechselWeistFremdeStellenSaetzeUndAntwortenAb() throws {
        let s = try #require(Lesespur.für(1))
        let a = Lesespur.Wahl(0, 0), b = Lesespur.Wahl(2, 2)
        let p = try #require(s.blickwechsel(a, b))
        for wert in [Int.min, -1, 3, Int.max] {
            #expect(s.blickwechsel(.init(wert, 0), b) == nil)
            #expect(s.blickwechsel(a, .init(2, wert)) == nil)
            #expect(p.rückfrage(satz: wert, wahl: 0) == nil)
            #expect(p.rückfrage(satz: 1, wahl: wert) == nil)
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
