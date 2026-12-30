import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Synchronization
import Testing
@testable import TaskEngine

@MainActor
struct ProfilverwaltungTests {
    @Test func angebrocheneZeileBehaeltUrsprungUndGroesseBeiHalbenPunkten() {
        let messung = Reisefelder.messen(.lernreise(minimum: 224), breite: 697.5, gross: false, anzahl: 5) { i, _ in
            [45.5, 54, 47.5, 66, 58][i]
        }
        let ecken = [CGPoint(x: 0, y: 0), CGPoint(x: 236.5, y: 0), CGPoint(x: 473, y: 0),
                     CGPoint(x: 0, y: 66), CGPoint(x: 236.5, y: 66)]
        #expect(messung.rahmen.map(\.origin) == ecken)
        #expect(messung.grösse == CGSize(width: 697.5, height: 132))
        for (i, feld) in messung.rahmen.enumerated() {
            #expect(feld.size == CGSize(width: 224.5, height: i < 3 ? 54 : 66))
        }
    }

    @Test func dieselbenVierKartenBeimDrehenTeilenUndVergroessern() {
        let ziele: [Heftseite] = [.rechnen, .lesen, .zeigen, .schreiben]
        for w: CGFloat in [1120, 956, 700, 339, 487.9, 488, 993.9, 994, 1120] {
            for gross in [false, true] {
                var reihe = [Heftseite]()
                let tafel = Reisefelder.messen(.heft, breite: w, gross: gross, anzahl: 4) { i, platz in
                    reihe.append(ziele[i])
                    return i == 3 ? 292 : 215
                }
                let n = gross || w < 488 ? 1 : w < 994 ? 2 : 4
                #expect(reihe == ziele && tafel.rahmen.count == 4)
                #expect(tafel.rahmen.filter { $0.minY == 0 }.count == n)
                let blatt = tafel.rahmen[3]
                #expect(abs(blatt.maxX - w) < 0.001 && blatt.maxY == tafel.grösse.height)
                #expect(blatt.height == 292 && tafel.grösse.width == w)
                #expect(tafel.grösse.height == 292 + CGFloat(4 / n - 1) * (215 + 18))
            }
        }
    }

    @Test func zeilenNehmenDenHoechstenTextOhneUeberlappung() {
        for w in 280...1120 {
            let wert = CGFloat(w)
            let n = w >= 994 ? 4 : w >= 488 ? 2 : 1
            let höhen: [CGFloat] = [319, 245, 215, 376]
            var gemessen = [CGFloat]()
            let m = Reisefelder.messen(.heft, breite: wert, gross: false, anzahl: 4) { i, platz in
                gemessen.append(platz)
                return höhen[i]
            }
            #expect(m.rahmen.count == 4 && gemessen.count == 4)
            for i in m.rahmen.indices {
                let r = m.rahmen[i]
                #expect(r.height >= höhen[i] && gemessen[i] == r.width)
                #expect(r.minX >= 0 && r.maxX <= wert && r.maxY <= m.grösse.height)
                if i % n == 0 {
                    #expect(r.minX == 0)
                    if i > 0 { #expect(r.minY == m.rahmen[i - 1].maxY + 18) }
                } else {
                    #expect(r.minX == m.rahmen[i - 1].maxX + 18)
                    #expect(r.minY == m.rahmen[i - 1].minY)
                }
            }
        }
    }

    @Test func lernreiseHatWeiterhinBisZuDreiSpaltenUndEigeneAbstaende() {
        for klein: CGFloat in [198, 212, 224, 300, 318] {
            for n in [1, 2, 3, 4] {
                for gross in [false, true] {
                    let breite = CGFloat(n) * (klein + 12) - 12
                    let m = Reisefelder.messen(.lernreise(minimum: klein), breite: breite,
                                               gross: gross, anzahl: 11) { i, platz in
                        #expect(platz >= klein)
                        return 44
                    }
                    let spalten = gross ? 1 : min(3, n)
                    #expect(m.rahmen.count == 11)
                    for (i, feld) in m.rahmen.enumerated() {
                        #expect(feld.minY == CGFloat(i / spalten) * 56)
                        let links = CGFloat(i % spalten) * (feld.width + 12)
                        #expect(abs(feld.minX - links) < 0.001)
                    }
                    #expect(m.grösse.height == CGFloat(10 / spalten) * 56 + 44)
                }
            }
        }
    }

    @Test func keineKartenOderOffenerBreitenvorschlagBleibenMessbar() {
        for w: CGFloat? in [nil, CGFloat.infinity, -CGFloat.infinity, CGFloat.nan, -1, 0] {
            let leer = Reisefelder.messen(.heft, breite: w, gross: false, anzahl: 0) { _, _ in
                Issue.record("Leere Tafel fordert eine Messung an")
                return 1
            }
            #expect(leer.rahmen.isEmpty && leer.grösse.height == 0)
            let feld = Reisefelder.messen(.heft, breite: w, gross: false, anzahl: 1) { _, _ in 215 }
            #expect(feld.grösse.width.isFinite && feld.grösse.width > 0)
            #expect(feld.rahmen == [CGRect(origin: .zero, size: feld.grösse)])
            let reise = Reisefelder.messen(.lernreise(minimum: 224), breite: w,
                                           gross: false, anzahl: 1) { _, _ in 70 }
            #expect(reise.grösse.width.isFinite && reise.grösse.width > 0)
            #expect(reise.rahmen.first?.height == 70)
        }
    }

    @Test func alleVierStartkartenSindUnabhaengigVomSichtbarenAusschnittVorhanden() {
        let ziele: [Heftseite] = [.rechnen, .lesen, .zeigen, .schreiben]
        for breite in [Double.nan, -.infinity, .infinity, -20, 0, 1, 180, 280, 487.9, 488, 960, 993.9, 994, 1120] {
            for gross in [false, true] {
                let tafel = Hefttafel(breite: breite, grosseSchrift: gross)
                #expect(tafel.zeilen.flatMap { $0 } == ziele)
                #expect(tafel.zeilen.last?.last == .schreiben)
                if gross || !breite.isFinite || breite < 488 {
                    #expect(tafel.zeilen == [[.rechnen], [.lesen], [.zeigen], [.schreiben]])
                } else if breite < 994 {
                    #expect(tafel.zeilen == [[.rechnen, .lesen], [.zeigen, .schreiben]])
                } else {
                    #expect(tafel.zeilen == [ziele])
                }
            }
        }
    }

    @Test func startkartenBleibenBeimDrehenUndVergroessernGeordnet() {
        // Je 34 Punkte Rand. Unter 994 Punkten Platz keine einzelne
        // vierte Karte auf einer eigenen Zeile.
        let quer = Hefttafel(breite: 1024 - 68, grosseSchrift: false)
        let hoch = Hefttafel(breite: 768 - 68, grosseSchrift: false)
        let geteilt = Hefttafel(breite: 375 - 36, grosseSchrift: false)
        let gross = Hefttafel(breite: 1120, grosseSchrift: true)
        #expect(quer == hoch && geteilt == gross)
        #expect(quer.zeilen.map(\.count) == [2, 2])
        #expect(geteilt.zeilen.map(\.count) == [1, 1, 1, 1])
        #expect(Hefttafel(breite: 1120, grosseSchrift: false).zeilen.map(\.count) == [4])
        for breite in 0...1120 {
            let tafel = Hefttafel(breite: Double(breite), grosseSchrift: false)
            for zeile in tafel.zeilen where zeile.count > 1 {
                #expect(zeile.count * 235 + (zeile.count - 1) * Hefttafel.abstand <= breite)
            }
        }
    }

    private func ordner() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    @Test func heftstartStopptBeiUngueltigerTestoptionVorDemErstenDateizugriff() async throws {
        let option = "--uitest-store"
        let id = UUID().uuidString
        for argumente in [
            [option], [option, ""], [option, "--reiseheft"], [option, "../development"],
            [option, id + "/.."], [option + "=" + id], [option, id, option],
            [option, id, option, id], [option, id, "--reiseheft", option, UUID().uuidString]
        ] {
            do {
                _ = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: true, anwendungsdaten: {
                    throw Reisezeichen.Fehler.konflikt
                }, vorbereiten: { _ in throw Reisezeichen.Fehler.auftrag })
                Issue.record("Ungültiger Testaufruf wurde angenommen")
            } catch Heftleser.Startfehler.testkennung {}
        }
    }

    @Test func testvorgabeOhneStorePaarDarfDasNormaleHeftNichtOeffnen() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        let normal = wurzel.appendingPathComponent("Chnobel").appendingPathComponent("development", isDirectory: true)
        try FileManager.default.createDirectory(at: normal, withIntermediateDirectories: true)
        var vorher = Reisezeichen()
        vorher.profil = .vogel
        vorher.zeit.grenze = .fünf
        _ = vorher.zeit.reservieren(am: Date(timeIntervalSince1970: 100))
        try vorher.speichern(in: normal)
        let datei = normal.appendingPathComponent("lesezeichen-v1.json")
        let original = try Data(contentsOf: datei)
        let id = UUID()
        let optionen = ["--uitest-zeitpause", "--uitest-entwuerfe", "--uitest-ohne-erkennung",
                        "--bildhilfe-ohne-stimme", "--phase0", "--phase0-test-controls",
                        "--phase0-hidden-hint-mutation"]
        var gesperrt = 0, normalGeöffnet = 0, getrennt = 0
        for option in optionen {
            for argumente in [[option], ["Chnobel", "--reiseheft", option], [option, id.uuidString, "--reiseheft"]] {
                do {
                    _ = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: true, anwendungsdaten: {
                        throw Reisezeichen.Fehler.konflikt
                    }, vorbereiten: { _ in throw Reisezeichen.Fehler.auftrag })
                    Issue.record("Testvorgabe ohne eigenen Ordner angenommen")
                } catch Heftleser.Startfehler.testkennung { gesperrt += 1 }
                let regulär = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: false,
                    anwendungsdaten: { wurzel }, vorbereiten: { url in
                        guard url == normal else { throw Reisezeichen.Fehler.profil }
                    })
                #expect(regulär.stand == vorher && regulär.basis == normal)
                normalGeöffnet += 1
            }
            for argumente in [[option, "--uitest-store", id.uuidString],
                              ["--uitest-store", id.uuidString.lowercased(), option]] {
                let start = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: true,
                    anwendungsdaten: { wurzel }, vorbereiten: { ziel in
                        guard ziel.lastPathComponent == "ui-test-" + id.uuidString else {
                            throw Reisezeichen.Fehler.profil
                        }
                        try FileManager.default.createDirectory(at: ziel, withIntermediateDirectories: true)
                    })
                #expect(start.basis != normal && start.stand == Reisezeichen())
                getrennt += 1
            }
        }
        #expect(gesperrt == 21 && normalGeöffnet == 21 && getrennt == 14)
        #expect(try Data(contentsOf: datei) == original)
        print("PROFILVORGABEN-V1 \(optionen.count) \(gesperrt) \(normalGeöffnet) \(getrennt)")
    }

    @Test func heftstartOhneTestoptionUndOhneDebugBewahrtDasNormaleProfil() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        let normal = wurzel.appendingPathComponent("Chnobel").appendingPathComponent("development", isDirectory: true)
        try FileManager.default.createDirectory(at: normal, withIntermediateDirectories: true)
        var gespeichert = Reisezeichen()
        gespeichert.profil = .vogel
        gespeichert.zeit.grenze = .zehn
        try gespeichert.speichern(in: normal)
        let fälle: [(Bool, [String])] = [
            (true, ["--reiseheft"]), (false, ["--uitest-store", UUID().uuidString]),
            (false, ["--uitest-store", "ungültig"]), (false, [])
        ]
        for (debug, argumente) in fälle {
            let start = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: debug,
                anwendungsdaten: { wurzel }, vorbereiten: { url in
                    guard url == normal else { throw Reisezeichen.Fehler.profil }
                })
            #expect(start.basis == normal)
            #expect(start.stand == gespeichert && start.stand.wechselGeschützt)
        }
    }

    @Test func heftstartVerwendetDieselbeTestbasisWieDasNotizheft() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        let id = UUID()
        let argumente = ["Chnobel", "--uitest-store", id.uuidString.lowercased(), "--reiseheft", "--uitest-entwuerfe"]
        #expect(try Heftleser.testkennung(in: argumente, debug: true) == id)
        let erwartet = wurzel.appendingPathComponent("Chnobel", isDirectory: true)
            .appendingPathComponent("ui-test-" + id.uuidString, isDirectory: true)
            .appendingPathComponent("notebook.store").deletingLastPathComponent()
        let neu = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: true,
            anwendungsdaten: { wurzel }, vorbereiten: { basis in
                guard basis == erwartet else { throw Reisezeichen.Fehler.profil }
                try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
            })
        #expect(neu.basis == erwartet && neu.stand == Reisezeichen())
        var stand = neu.stand
        stand.profil = .hase
        stand.weg = .zug
        stand.seiten[.hase] = .lesen
        try stand.speichern(in: neu.basis)
        let erneut = try await Heftleser.gemeinsam.öffnen(argumente: argumente, debug: true,
            anwendungsdaten: { wurzel }, vorbereiten: { _ in })
        #expect(erneut.basis == erwartet && erneut.stand == stand)
        #expect(try FileManager.default.contentsOfDirectory(atPath: erwartet.path) == ["lesezeichen-v1.json"])
    }

    @Test func heftstartBrichtAuchVorUndBeiDerPfadermittlungAb() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        for vorher in [true, false] {
            let start = Task {
                if vorher { withUnsafeCurrentTask { $0?.cancel() } }
                return try await Heftleser.gemeinsam.öffnen(argumente: [], debug: false, anwendungsdaten: {
                    if vorher { throw Reisezeichen.Fehler.konflikt }
                    withUnsafeCurrentTask { $0?.cancel() }
                    return wurzel
                }, vorbereiten: { _ in throw Reisezeichen.Fehler.auftrag })
            }
            do {
                _ = try await start.value
                Issue.record("Abgebrochener Start lieferte einen Stand")
            } catch is CancellationError {}
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: wurzel.path).isEmpty)
    }

    @Test func gleichzeitigeHeftstartsTrennenProfileUndAbbrueche() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        let id = UUID().uuidString
        let argumente = ["--uitest-store", id, "--reiseheft"]
        let heft = wurzel.appendingPathComponent("Chnobel", isDirectory: true)
        let test = heft.appendingPathComponent("ui-test-" + id, isDirectory: true)
        let normal = heft.appendingPathComponent("development", isDirectory: true)
        try FileManager.default.createDirectory(at: test, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: normal, withIntermediateDirectories: true)
        var links = Reisezeichen()
        links.weg = .schiff
        try links.speichern(in: test)
        var rechts = Reisezeichen()
        rechts.profil = .vogel
        rechts.familienschutz = true
        try rechts.speichern(in: normal)
        let leser = Heftleser.gemeinsam
        async let a = leser.öffnen(argumente: argumente, debug: true, anwendungsdaten: { wurzel }, vorbereiten: { _ in })
        async let abbruch = leser.öffnen(argumente: argumente, debug: true, anwendungsdaten: { wurzel },
            vorbereiten: { _ in withUnsafeCurrentTask { $0?.cancel() } })
        async let b = leser.öffnen(argumente: argumente, debug: false, anwendungsdaten: { wurzel }, vorbereiten: { _ in })
        do {
            _ = try await abbruch
            Issue.record("Verworfener Start lieferte ein Profil")
        } catch is CancellationError {}
        let (erster, zweiter) = try await (a, b)
        #expect(erster.basis == test && erster.stand == links)
        #expect(zweiter.basis == normal && zweiter.stand == rechts)
        #expect(try Reisezeichen.laden(in: test) == links)
        #expect(try Reisezeichen.laden(in: normal) == rechts)
    }

    @Test func heftleserBereitetZuerstVorUndBleibtOhneSchreibzugriff() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let unterordner = basis.appendingPathComponent("Test")
        let neu = try await Heftleser.gemeinsam.öffnen(in: unterordner) { url in
            try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
        }
        #expect(neu == Reisezeichen())
        let dateien = try FileManager.default.contentsOfDirectory(atPath: unterordner.path)
        #expect(dateien.isEmpty)
    }

    @Test func heftleserLiestNeuUndSchuetztAlteStaende() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var a = Reisezeichen()
        a.profil = .vogel
        a.zeit.grenze = .fünf
        a.weg = .schiff
        a.seiten[.vogel] = .schreiben
        try a.speichern(in: basis)
        var alt = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in }
        #expect(alt == a && alt.wechselGeschützt)
        a.weg = .zug
        try a.speichern(in: basis)
        let neu = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in }
        #expect(neu == a && neu.weg == .zug && alt.weg == .schiff)
        #expect(throws: Reisezeichen.Fehler.self) { try alt.speichern(in: basis) }
        #expect(try Reisezeichen.laden(in: basis) == neu)
    }

    @Test func heftleserZeigtKeinLeeresProfilBeiFehler() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = basis.appendingPathComponent("lesezeichen-v1.json")
        let roh = Data("{".utf8)
        try roh.write(to: ort)
        do {
            _ = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in throw Reisezeichen.Fehler.auftrag }
            Issue.record("Vorbereitung wurde übergangen")
        } catch Reisezeichen.Fehler.auftrag {}
        do {
            _ = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in }
            Issue.record("Defektes Lesezeichen angenommen")
        } catch is DecodingError {}
        #expect(try Data(contentsOf: ort) == roh)
        // Ein gültiges Lesezeichen nach einer Reparatur muss neu gelesen werden.
        try FileManager.default.removeItem(at: ort)
        var gerettet = Reisezeichen()
        gerettet.profil = .hase
        try gerettet.speichern(in: basis)
        let neu = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in }
        #expect(neu == gerettet)
    }

    @Test func heftleserBrichtVorDemZugriffUndVorDemDekodierenAb() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = basis.appendingPathComponent("lesezeichen-v1.json")
        try Data("{".utf8).write(to: ort)
        for vorher in [true, false] {
            let abbruch = Task {
                if vorher { withUnsafeCurrentTask { $0?.cancel() } }
                return try await Heftleser.gemeinsam.öffnen(in: basis) { _ in
                    if vorher { throw Reisezeichen.Fehler.konflikt }
                    withUnsafeCurrentTask { $0?.cancel() }
                }
            }
            do {
                _ = try await abbruch.value
                Issue.record("Abgebrochener Leseauftrag lieferte einen Stand")
            } catch is CancellationError {}
        }
        #expect(try Data(contentsOf: ort) == Data("{".utf8))
    }

    @Test func heftleserErhaeltUnterbrochenenLoeschauftrag() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var a = Reisezeichen()
        a.profil = .hase
        try a.speichern(in: basis)
        try a.zumLöschenVormerken(in: basis, erwartet: .hase)
        var b = try await Heftleser.gemeinsam.öffnen(in: basis) { _ in }
        #expect(b == a && b.löschauftrag == .hase)
        #expect(throws: Reisezeichen.Fehler.self) { try b.speichern(in: basis) }
    }

    @Test func altesLesezeichenBleibtLesbarUndVeralteteAnsichtVerliert() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = #"{"profil":"hase","seiten":["hase","lesen","original","rechnen"],"wege":["hase","zug"]}"#
        try Data(alt.utf8).write(to: basis.appendingPathComponent("lesezeichen-v1.json"))
        var zeichen = try Reisezeichen.laden(in: basis)
        #expect(zeichen.profil == .hase)
        #expect(zeichen.seiten[.fuchs] == .rechnen)
        #expect(zeichen.weg == .zug)
        #expect(!zeichen.wechselGeschützt)
        var zweitesFenster = zeichen
        zeichen.familienschutz = true
        try zeichen.speichern(in: basis)
        #expect(zeichen.wechselGeschützt)
        #expect(throws: Reisezeichen.Fehler.self) { try zweitesFenster.speichern(in: basis) }
        #expect(throws: Reisezeichen.Fehler.self) {
            try zweitesFenster.zumLöschenVormerken(in: basis, erwartet: .hase)
        }
        #expect(try Reisezeichen.laden(in: basis) == zeichen)
    }

    @Test func einZeitlimitSchuetztAuchDenRueckweg() throws {
        var zeichen = Reisezeichen()
        zeichen.zeit.grenze = .fünf
        zeichen.profil = .vogel
        #expect(zeichen.zeit.grenze == .unbegrenzt)
        #expect(zeichen.wechselGeschützt)
        zeichen.profil = .fuchs
        zeichen.zeit.grenze = .unbegrenzt
        #expect(!zeichen.wechselGeschützt)
    }

    @Test func gespeicherteSpielstaendeSindNachDemLoeschenWiederLeer() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let id = zeichen.profil.rawValue
        let reise = try Reisespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        let lese = try Lesespeicher(basis: basis, profileID: id) { $0.base64EncodedString() }
        let praxis = try Praxisheft(basis: basis, profileID: id)
        var heft = Lernreise()
        heft.anwenden(.klassenmathe)
        try reise.speichern(heft, nach: Lernreise())
        var karte = Leseprobe()
        karte.zeigeTipp()
        try lese.speichern(karte, nach: Leseprobe())
        var plan = Praxisprobe()
        for zeichen in [Praxisprobe.Zeichen.hand, .faust, .hand] { plan.anhaengen(zeichen) }
        plan.pruefen()
        plan.abschliessen(.vorgestellt)
        let notiz = try #require(plan.eintrag)
        try praxis.aendern(von: nil, zu: notiz)
        #expect(try reise.laden() == heft)
        #expect(try lese.laden() == karte)
        #expect(try praxis.lesen() == notiz)
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .hase)
        _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        #expect(try reise.laden() == Lernreise())
        #expect(try lese.laden() == Leseprobe())
        #expect(try praxis.lesen() == nil)
    }

    @Test func verspaeteterErsterSchrittDarfGeloeschtesJournalNichtNeuAnlegen() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let andere = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var ersterSchritt = Lernreise()
        ersterSchritt.anwenden(.klassenmathe)
        var zeichen = Reisezeichen()
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let queue = Reiseablage.gemeinsam
        _ = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await queue.sichern(alt, neu: ersterSchritt, nach: Lernreise())
        }
        try await queue.sichern(andere, neu: ersterSchritt, nach: Lernreise())
        let neu = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        try await queue.sichern(neu, neu: ersterSchritt, nach: Lernreise())
        try await queue.löschen(neu, erwartet: ersterSchritt)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await queue.sichern(neu, neu: ersterSchritt, nach: Lernreise())
        }
        #expect(try neu.laden() == Lernreise())
        #expect(try andere.laden() == ersterSchritt)
    }

    @Test func offenerAuftragSperrtAlteUndNeueSchreibsitzungenBisZumNeustart() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let queue = Reiseablage.gemeinsam
        typealias Hefte = (reise: Reisespeicher, lesen: Lesespeicher, praxis: Praxisheft)
        func hefte(_ id: String = "hase") throws -> Hefte {
            try (Reisespeicher(basis: basis, profileID: id) { $0.base64EncodedString() },
                 Lesespeicher(basis: basis, profileID: id) { $0.base64EncodedString() },
                 Praxisheft(basis: basis, profileID: id))
        }
        var schritt = Lernreise()
        schritt.anwenden(.klassenmathe)
        var text = Leseprobe()
        text.zeigeTipp()
        var gruss = Praxisprobe()
        for zeichen in [Praxisprobe.Zeichen.hand, .faust, .hand] { gruss.anhaengen(zeichen) }
        gruss.pruefen()
        gruss.abschliessen(.ausprobiert)
        let notiz = try #require(gruss.eintrag)
        let alt = try hefte()
        let andere = try hefte("vogel")
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .hase)
        let während = try hefte()
        for ort in [alt, während] {
            #expect(throws: Reisezeichen.Fehler.auftrag) { try ort.reise.laden() }
            #expect(throws: Reisezeichen.Fehler.auftrag) { try ort.lesen.laden() }
            #expect(throws: Reisezeichen.Fehler.auftrag) { try ort.praxis.lesen() }
        }
        #expect(throws: Reisespeicher.Fehler.geändert) { try alt.reise.speichern(schritt, nach: Lernreise()) }
        #expect(throws: Lesespeicher.Fehler.geändert) { try alt.lesen.speichern(text, nach: Leseprobe()) }
        #expect(throws: CocoaError.self) { try alt.praxis.aendern(von: nil, zu: notiz) }
        #expect(throws: Reisezeichen.Fehler.auftrag) { try während.reise.speichern(schritt, nach: Lernreise()) }
        #expect(throws: Reisezeichen.Fehler.auftrag) { try während.lesen.speichern(text, nach: Leseprobe()) }
        #expect(throws: Reisezeichen.Fehler.auftrag) { try während.praxis.aendern(von: nil, zu: notiz) }
        try andere.reise.speichern(schritt, nach: Lernreise())
        try andere.lesen.speichern(text, nach: Leseprobe())
        try andere.praxis.aendern(von: nil, zu: notiz)
        await #expect(throws: CocoaError.self) {
            _ = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in
                throw CocoaError(.fileWriteNoPermission)
            }
        }
        let erneut = try hefte()
        #expect(throws: Reisezeichen.Fehler.auftrag) { try erneut.reise.speichern(schritt, nach: Lernreise()) }
        #expect(throws: Reisezeichen.Fehler.auftrag) { try erneut.lesen.speichern(text, nach: Leseprobe()) }
        #expect(throws: Reisezeichen.Fehler.auftrag) { try erneut.praxis.aendern(von: nil, zu: notiz) }
        #expect(dateien(.hase, in: basis).allSatisfy { !FileManager.default.fileExists(atPath: $0.path) })
        var geladen = try Reisezeichen.laden(in: basis)
        try geladen.zumLöschenVormerken(in: basis, erwartet: .hase)
        _ = try await queue.profildatenEntfernen(in: basis, erwartet: geladen) { _ in }
        for ort in [alt, während, erneut] {
            #expect(throws: Reisespeicher.Fehler.geändert) { try ort.reise.speichern(schritt, nach: Lernreise()) }
            #expect(throws: Lesespeicher.Fehler.geändert) { try ort.lesen.speichern(text, nach: Leseprobe()) }
            #expect(throws: CocoaError.self) { try ort.praxis.aendern(von: nil, zu: notiz) }
        }
        let frisch = try hefte()
        try frisch.reise.speichern(schritt, nach: Lernreise())
        try frisch.lesen.speichern(text, nach: Leseprobe())
        try frisch.praxis.aendern(von: nil, zu: notiz)
        #expect(try andere.reise.laden() == schritt)
        #expect(try andere.lesen.laden() == text)
        #expect(try andere.praxis.lesen() == notiz)
    }

    @Test func bestaetigteKennungBleibtBeiAbbruchGebunden() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let marke = basis.appendingPathComponent("checkpoint-id")
        let id = UUID().uuidString
        try Data(id.utf8).write(to: marke)
        var zeichen = Reisezeichen()
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let queue = Reiseablage.gemeinsam
        await #expect(throws: CocoaError.self) {
            _ = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { konto in
                if konto == "heft.v1.original." + id { throw CocoaError(.fileWriteNoPermission) }
            }
        }
        var geladen = try Reisezeichen.laden(in: basis)
        try Data(UUID().uuidString.utf8).write(to: marke)
        #expect(throws: Reisezeichen.Fehler.anker) { try geladen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        let konten = Mutex(Set<String>())
        await #expect(throws: Reisezeichen.Fehler.anker) {
            _ = try await queue.profildatenEntfernen(in: basis, erwartet: geladen) { konto in
                konten.withLock { _ = $0.insert(konto) }
            }
        }
        #expect(konten.withLock { $0.isEmpty })
        try FileManager.default.removeItem(at: marke)
        try geladen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let fertig = try await queue.profildatenEntfernen(in: basis, erwartet: geladen) { konto in
            konten.withLock { _ = $0.insert(konto) }
        }
        let erwartet: Set<String> = [basis.appendingPathComponent("phase0.store").path, "heft.v1.original." + id]
        #expect(konten.withLock { $0 } == erwartet)
        #expect(try Reisezeichen.laden(in: basis) == fertig)
        #expect(fertig.löschauftrag == nil)
    }

    @Test func alterAuftragUebernimmtDieKennungEinerOffenenMigration() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = #"{"profil":"original","seiten":[],"löschauftrag":"original"}"#
        try Data(alt.utf8).write(to: basis.appendingPathComponent("lesezeichen-v1.json"))
        let pending = basis.appendingPathComponent("checkpoint-id.pending")
        let id = UUID().uuidString
        try Data(id.utf8).write(to: pending)
        var geladen = try Reisezeichen.laden(in: basis)
        try geladen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let konten = Mutex(Set<String>())
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: geladen) { konto in
            konten.withLock { _ = $0.insert(konto) }
        }
        #expect(konten.withLock { $0.contains("heft.v1.original." + id) })
        #expect(!FileManager.default.fileExists(atPath: pending.path))
        #expect(neu.löschauftrag == nil)
    }

    private func dateien(_ profil: Bildprofil, in basis: URL) -> [URL] {
        let id = profil.rawValue
        let hex: String = switch profil {
        case .fuchs: "6f726967696e616c"
        case .hase: "68617365"
        case .vogel: "766f67656c"
        }
        let archiv = profil == .fuchs ? basis : basis.appendingPathComponent(id)
        return ["Lernreise/" + id, "Leseprobe/" + id, "Praxisprobe/" + hex].map {
            basis.appendingPathComponent($0 + ".json")
        } + ["phase0.store", "phase0.store-shm", "phase0.store-wal", "phase0.store-journal", "checkpoint-id"].map {
            archiv.appendingPathComponent($0)
        }
    }

    @Test func nurGewaehltesProfilMitAllenHeftseitenEntfernen() async throws {
        #expect(Set(Bildprofil.allCases) == [.fuchs, .hase, .vogel])
        for profil in Bildprofil.allCases {
            try await prüfeLöschung(ziel: profil)
        }
    }

    private func prüfeLöschung(ziel: Bildprofil) async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        var testdaten = [URL: Data]()
        for figur in Bildprofil.allCases {
            zeichen.profil = figur
            zeichen.weg = .schiff
            zeichen.seiten[figur] = .zeigen
            zeichen.zeit.grenze = .zehn
            for url in dateien(figur, in: basis) { testdaten[url] = Data(UUID().uuidString.utf8) }
        }
        for name in ["notebook.store", "notebook.store-wal", "Lernreise/hase.json.bak", "vogel/anderes"] {
            testdaten[basis.appendingPathComponent(name)] = Data("unverändert".utf8)
        }
        for (url, daten) in testdaten {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try daten.write(to: url)
        }
        zeichen.profil = ziel
        zeichen.familienschutz = true
        try zeichen.speichern(in: basis)
        let ziele = dateien(ziel, in: basis)
        let marke = try #require(ziele.last)
        let id = try String(contentsOf: marke, encoding: .utf8)
        let konten: Set<String> = [ziele[3].path, "heft.v1." + ziel.rawValue + "." + id]
        let protokoll = Mutex<Set<String>>([])
        try zeichen.zumLöschenVormerken(in: basis, erwartet: ziel)
        #expect(try Reisezeichen.laden(in: basis).löschauftrag == ziel)
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { konto in
            protokoll.withLock { _ = $0.insert(konto) }
        }
        #expect(protokoll.withLock { $0 } == konten)
        #expect(try Reisezeichen.laden(in: basis) == neu)
        #expect(neu.löschauftrag == nil)
        #expect(neu.familienschutz)
        #expect(neu.profil == ziel)
        #expect(neu.zeit == Reisezeit())
        #expect(neu.weg == nil)
        #expect(neu.seiten[ziel] == nil)
        for figur in Bildprofil.allCases where figur != ziel {
            var andere = neu
            andere.profil = figur
            #expect(andere.zeit.grenze == .zehn)
            #expect(andere.weg == .schiff)
            #expect(andere.seiten[figur] == .zeigen)
        }
        for (url, daten) in testdaten {
            if ziele.contains(url) { #expect(!FileManager.default.fileExists(atPath: url.path)) }
            else { #expect(try Data(contentsOf: url) == daten) }
        }
    }

    @Test func abbruchImSchluesselbundErlaubtNurBestaetigteWiederaufnahme() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.seiten[.fuchs] = .lesen
        try zeichen.speichern(in: basis)
        let marke = basis.appendingPathComponent("checkpoint-id")
        let id = UUID().uuidString
        try Data(id.utf8).write(to: marke)
        let archiv = basis.appendingPathComponent("phase0.store")
        try Data("Test".utf8).write(to: archiv)
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .vogel) }
        await #expect(throws: Reisezeichen.Fehler.self) {
            _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        }
        #expect(try Data(contentsOf: archiv) == Data("Test".utf8))
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        await #expect(throws: CocoaError.self) {
            _ = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: zeichen) { konto in
                if konto.hasPrefix("heft.") { throw CocoaError(.fileWriteNoPermission) }
            }
        }
        #expect(!FileManager.default.fileExists(atPath: archiv.path))
        #expect(try String(contentsOf: marke, encoding: .utf8) == id)
        var geladen = try Reisezeichen.laden(in: basis)
        #expect(geladen.löschauftrag == .fuchs)
        #expect(throws: Reisezeichen.Fehler.self) { try geladen.speichern(in: basis) }
        try geladen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let neu = try await Reiseablage.gemeinsam.profildatenEntfernen(in: basis, erwartet: geladen) { _ in }
        #expect(neu.löschauftrag == nil)
        #expect(neu.seiten[.fuchs] == nil)
        #expect(!FileManager.default.fileExists(atPath: marke.path))
    }

    @Test func fremdePfadeUndUnklareAnkerStoppenVorErsterAenderung() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        let fremd = basis.appendingPathComponent("hase", isDirectory: true)
        try FileManager.default.createDirectory(at: fremd, withIntermediateDirectories: true)
        let ziel = basis.appendingPathComponent("Lernreise")
        try FileManager.default.createSymbolicLink(at: ziel, withDestinationURL: fremd)
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        try FileManager.default.removeItem(at: ziel)
        try Data("fremder Anker".utf8).write(to: basis.appendingPathComponent("checkpoint-id"))
        #expect(throws: Reisezeichen.Fehler.self) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        #expect(try Reisezeichen.laden(in: basis) == Reisezeichen())
    }
}

extension ProfilverwaltungTests {
    @Test func heftstartMeldetNurDieGescheiterteLadephase() async throws {
        let wurzel = try ordner()
        defer { try? FileManager.default.removeItem(at: wurzel) }
        let id = UUID().uuidString
        let argumente = ["--uitest-store", id, "--reiseheft"]
        let basis = wurzel.appendingPathComponent("Chnobel", isDirectory: true)
            .appendingPathComponent("ui-test-" + id, isDirectory: true)
        let datei = basis.appendingPathComponent("lesezeichen-v1.json")
        let leser = Heftleser.gemeinsam
        let anlegen: @Sendable (URL) throws -> Void = { ort in
            try FileManager.default.createDirectory(at: ort, withIntermediateDirectories: true)
        }
        let daten: @Sendable () throws -> URL = { wurzel }
        var vorbereiten = 0, lesen = 0, bereit = 0, gesperrt = 0, abbruch = 0
        let ordnertext = "Der Speicherort für dein Reiseheft konnte nicht vorbereitet werden. Versuche es noch einmal."
        let lesetext = "Das Lesezeichen ist nicht lesbar. Es bleibt unverändert."
        // Auch bei der Pfadermittlung darf kein fremder Fehlertext durchkommen.
        do {
            _ = try await leser.öffnenFürAnzeige(argumente: argumente, debug: true, anwendungsdaten: {
                throw CocoaError(.fileReadNoPermission, userInfo: [NSFilePathErrorKey: "Probe"])
            }, vorbereiten: anlegen)
            Issue.record("Fehlende Wurzel angenommen")
        } catch let fehler as Heftleser.Ladefehler {
            #expect(fehler == .vorbereitung && fehler.rawValue == ordnertext)
            vorbereiten += 1
        }

        // Eine Datei blockiert den Testordner. Der erste Versuch darf sie nicht ersetzen.
        let blockade = wurzel.appendingPathComponent("Chnobel")
        let roh = Data("{".utf8)
        try roh.write(to: blockade)
        do {
            _ = try await leser.öffnenFürAnzeige(argumente: argumente, debug: true,
                                               anwendungsdaten: daten, vorbereiten: anlegen)
            Issue.record("Datei als Ordner angenommen")
        } catch let fehler as Heftleser.Ladefehler {
            #expect(fehler == .vorbereitung && fehler.rawValue == ordnertext)
            vorbereiten += 1
        }
        #expect(try Data(contentsOf: blockade) == roh)
        try FileManager.default.removeItem(at: blockade)
        let neu = try await leser.öffnenFürAnzeige(argumente: argumente, debug: true,
                                                 anwendungsdaten: daten, vorbereiten: anlegen)
        try #require(neu.basis == basis && neu.stand == Reisezeichen())
        bereit += 1
        try roh.write(to: datei)

        // Derselbe DecodingError kann aus der Vorbereitung oder dem eigentlichen
        // Lesezugriff stammen. Die erste fehlgeschlagene Phase entscheidet.
        for vorab in [true, false] {
            do {
                _ = try await leser.öffnenFürAnzeige(argumente: argumente, debug: true, anwendungsdaten: daten) { ort in
                    if vorab { _ = try Reisezeichen.laden(in: ort) }
                }
                Issue.record("Unvollständiges Lesezeichen angenommen")
            } catch let fehler as Heftleser.Ladefehler {
                if vorab {
                    #expect(fehler == .vorbereitung && fehler.rawValue == ordnertext)
                    vorbereiten += 1
                } else {
                    #expect(fehler == .lesen && fehler.rawValue == lesetext)
                    lesen += 1
                }
            }
            #expect(try Data(contentsOf: datei) == roh)
        }
        do {
            _ = try await leser.öffnenFürAnzeige(argumente: argumente + ["--uitest-store", id],
                                               debug: true, anwendungsdaten: daten, vorbereiten: anlegen)
            Issue.record("Doppelte Testkennung angenommen")
        } catch Heftleser.Startfehler.testkennung { gesperrt += 1 }
        for beiVorbereitung in [false, true] {
            let start = Task {
                try await leser.öffnenFürAnzeige(argumente: argumente, debug: true, anwendungsdaten: {
                    if !beiVorbereitung { throw CancellationError() }
                    return wurzel
                }, vorbereiten: { _ in withUnsafeCurrentTask { $0?.cancel() } })
            }
            do {
                _ = try await start.value
                Issue.record("Abbruch übergangen")
            } catch is CancellationError { abbruch += 1 }
        }
        #expect(try Data(contentsOf: datei) == roh)
        try FileManager.default.removeItem(at: datei)
        var gerettet = Reisezeichen()
        gerettet.profil = .vogel
        try gerettet.speichern(in: basis)
        let erneut = try await leser.öffnenFürAnzeige(argumente: argumente, debug: true,
                                                    anwendungsdaten: daten, vorbereiten: anlegen)
        try #require(erneut.basis == basis && erneut.stand == gerettet)
        bereit += 1
        #expect(vorbereiten == 3 && lesen == 1 && bereit == 2 && gesperrt == 1 && abbruch == 2)
        print("HEFTLADEFEHLER-V1 \(vorbereiten) \(lesen) \(bereit) \(gesperrt) \(abbruch)")
    }
}

extension ProfilverwaltungTests {
    @Test func standabgleichTrenntVorbereitungLesenUndKonflikt() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let datei = basis.appendingPathComponent("lesezeichen-v1.json")
        var vorbereitung = 0, lesen = 0, konflikt = 0, gleich = 0
        for profil in Bildprofil.allCases {
            var zeichen = Reisezeichen()
            let leer = zeichen.standfehler { basis }
            try #require(leer == nil)
            try #require(!FileManager.default.fileExists(atPath: datei.path))
            gleich += 1
            zeichen.profil = profil
            try zeichen.speichern(in: basis)
            let ursprünglich = try Data(contentsOf: datei)
            let defekt = Data("{".utf8)
            try defekt.write(to: datei)
            // Derselbe Lesefehler, einmal schon beim Ermitteln des Ordners.
            let vorab = zeichen.standfehler {
                _ = try Reisezeichen.laden(in: basis)
                return basis
            }
            try #require(vorab == .laden(.vorbereitung))
            try #require(vorab?.hinweis == Heftleser.Ladefehler.vorbereitung.rawValue)
            vorbereitung += 1
            let unlesbar = zeichen.standfehler { basis }
            try #require(unlesbar == .laden(.lesen))
            try #require(unlesbar?.hinweis == Heftleser.Ladefehler.lesen.rawValue)
            try #require(try Data(contentsOf: datei) == defekt)
            lesen += 1
            try ursprünglich.write(to: datei)
            let wieder = zeichen.standfehler { basis }
            try #require(wieder == nil)
            try #require(try Data(contentsOf: datei) == ursprünglich)
            gleich += 1
            try FileManager.default.removeItem(at: datei)
            let weg = zeichen.standfehler { basis }
            try #require(weg == .konflikt)
            try #require(weg?.hinweis == "Das Lesezeichen ist nicht mehr aktuell. Bitte lade es erneut.")
            try #require(!FileManager.default.fileExists(atPath: datei.path))
            konflikt += 1
        }
        let anzahl = Bildprofil.allCases.count
        try #require(anzahl > 0 && vorbereitung == anzahl && lesen == anzahl && konflikt == anzahl && gleich == 2 * anzahl)
        print("HEFTABGLEICH-V1 \(vorbereitung) \(lesen) \(konflikt) \(gleich)")
    }

    @Test func standabgleichBindetDenBuchzugriffAnDieGanzeRevision() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        try zeichen.speichern(in: basis)
        var zugang = Buchfreigabe()
        let anfrage = zugang.anfordern(zeichen, pfad: [])
        let frage = try #require(anfrage)
        zugang.antwort(frage, bestätigt: true, aktiv: true, stand: zeichen, pfad: [])
        let freigabe = try #require(zugang.sitzung)
        let queue = Reiseablage.gemeinsam
        let offen = try await queue.öffnen(in: basis, für: .fuchs, freigabe: freigabe) { $0.base64EncodedString() }
        #expect(try offen.ort.laden() == Lernreise())
        var anderesFenster = zeichen
        // Keine sichtbare Änderung, nur die neue Revision.
        try anderesFenster.speichern(in: basis)
        let alt = zeichen.standfehler { basis }
        let aktuell = anderesFenster.standfehler { basis }
        #expect(alt == .konflikt && aktuell == nil)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await queue.öffnen(in: basis, für: .fuchs, freigabe: freigabe) { $0.base64EncodedString() }
        }
        #expect(throws: Reisezeichen.Fehler.konflikt) { try zeichen.speichern(in: basis) }
        #expect(throws: Reisezeichen.Fehler.konflikt) { try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs) }
        #expect(try Reisezeichen.laden(in: basis) == anderesFenster)
    }

    @Test func standabgleichErlaubtFortsetzungAberKeineAlteSchreibsitzung() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let queue = Reiseablage.gemeinsam
        let vorher = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var auftrag = Reisezeichen()
        try auftrag.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let alt = Reisezeichen().standfehler { basis }
        #expect(alt == .konflikt)
        let während = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var schritt = Lernreise()
        schritt.anwenden(.klassenmathe)
        var fortsetzung = try Reisezeichen.laden(in: basis)
        let aktuell = fortsetzung.standfehler { basis }
        try #require(aktuell == nil && fortsetzung.löschauftrag == .fuchs)
        var zugang = Buchfreigabe()
        let anfrage = zugang.anfordern(fortsetzung, pfad: [])
        #expect(anfrage == nil)
        #expect(throws: Reisezeichen.Fehler.auftrag) { try während.speichern(schritt, nach: Lernreise()) }
        try fortsetzung.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        let fertig = try await queue.profildatenEntfernen(in: basis, erwartet: fortsetzung) { _ in }
        let veraltet = fortsetzung.standfehler { basis }
        let bereit = fertig.standfehler { basis }
        #expect(veraltet == .konflikt && bereit == nil && fertig.löschauftrag == nil)
        for speicher in [vorher, während] {
            #expect(throws: Reisespeicher.Fehler.geändert) { try speicher.speichern(schritt, nach: Lernreise()) }
        }
        let neu = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        try neu.speichern(schritt, nach: Lernreise())
        #expect(try neu.laden() == schritt)
    }
}
