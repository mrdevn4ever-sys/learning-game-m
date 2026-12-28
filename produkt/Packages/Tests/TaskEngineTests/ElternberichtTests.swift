import Foundation
import Testing
@testable import TaskEngine

struct ElternberichtTests {
    private typealias Aktion = Lernreise.Aktion

    private func heft(_ schritte: [Aktion]) throws -> Lernreise {
        var h = Lernreise()
        for (i, schritt) in schritte.enumerated() {
            let ok = h.anwenden(schritt, zeit: 100 + Int64(i))
            try #require(ok)
        }
        return h
    }

    private func beispiele() throws -> [(Berichtsteil, String, [Aktion])] {
        let ziel = "mathematik-1-paare-zusatz"
        let weg = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let tag = Lernreise().tagesheft.nächstes(weg, art: .knacknuss)
        let frei = Lernreise().freiheft.nächste(ziel, ort: .luzern)
        let jahr = Jahresmappe.Kennung(.luzern, "jahr-v1-mathematik-1-praxis-v1", 1)
        let id = Stationsjournal.Kennung("MA.1.A.4.a", .luzern, 1)
        let nr = Lernreise().zieljournal.nächste("ma-1-doppelt", .üben)
        return [
            (.auswahl, "Gewählt wurde «", [.starten(.deutsch), .wählen(0), .prüfen]),
            (.lektionen, "Lektionschecks · Freiwillige", [.lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .erklären, 0)]),
            (.ausflüge, "Nach Luzern · Spielpläne", [.ausflugV1(.luzern, 1, 0, .fahren(.zug)),
                .ausflugV1(.luzern, 1, 1, .wählen(0)), .ausflugV1(.luzern, 1, 2, .prüfen)]),
            (.bilder, "Bilder entdecken · bestätigte", [.bildwegV1(.luzern, 1, 0, .starten(0, .menge)),
                .bildwegV1(.luzern, 1, 1, .wählen(0)), .bildwegV1(.luzern, 1, 2, .prüfen)]),
            (.tage, "Tagesziele · Offene", [.tageszielV1(tag, .beginnen)]),
            (.kurz, "Kurzaufgaben ohne Antwortvorschläge", [.freiversuchV1(frei, .beginnen), .freiversuchV1(frei, .vergleichen)]),
            (.sprachen, "Ein Wortvergleich erfasst", [.profil(.luzern, 3),
                .spracheV1(.luzern, 3, 1, .karte("FS1E.1.A.1.a", .verstehen, .gleich))]),
            (.stationen, "Lernstationen · Kontrollfragen", [.stationV1(id, .öffnen), .stationV1(id, .zurFrage),
                .stationV1(id, .abgeben(.zahl(.passend)))]),
            (.medien, "Medienlabor · Verständnisfragen", [.medienlaborV1("labor-MI.2.3.a-v1", 1, .öffnen),
                .medienlaborV1("labor-MI.2.3.a-v1", 1, .bestätigen(0))]),
            (.wege, "Meine Übungswege · Version", [.zielwegV1(nr, .beginnen), .zielwegV1(nr, .abgeben(.tastatur(.ziel)))]),
            (.plättchen, "Rechnen mit Plättchen · Bestätigte", [.legewegV1(.öffnen(.start)),
                .legewegV1(.bestätigen(15, .tastatur)), .legewegV1(.schliessen)]),
            (.jahr, "Jahresaufträge · Praktische", [.jahresauftragV1(jahr, .öffnen)]),
            (.kapitel, "Kapitelaufgaben · Eigene", [.kapitelfrageV1(.init(id: "deutsch-1-praxis-v1",
                art: .erklärt, tipp: false, beispiel: false, mitgelesen: false))]),
            (.termine, "Wiedervorlage · selbst gewählte", [.werkstattV1("sport-1-praxisweg-v1", .tag)])
        ]
    }

    @Test func jederEinzelbereichIstAlleinAusgebbar() throws {
        let liste = try beispiele()
        #expect(liste.map { $0.0 } == Berichtsteil.allCases)
        for (teil, zeile, schritte) in liste {
            let h = try heft(schritte)
            #expect(h.berichtsposten.map(\.id) == [teil])
            #expect(h.berichtsposten.map(\.anzahl) == [1])
            let ausgabe = try #require(h.bericht(teile: [teil]))
            #expect(ausgabe.contains(zeile))
            #expect(!ausgabe.contains("Noch keine bestätigten"))
            #expect(h.bericht(teile: []) == nil)
            for anderer in Berichtsteil.allCases where anderer != teil {
                #expect(h.bericht(teile: [anderer]) == nil)
                #expect(h.bericht(teile: [anderer, teil]) == nil)
            }
        }
    }

    @Test func ausgelasseneBereicheBleibenAusserhalbDerDatei() throws {
        let muster = try beispiele()
        let termin = try #require(muster.first { $0.0 == .termine })
        for (teil, zeile, schritte) in muster where teil != .termine {
            let h = try heft(termin.2 + schritte)
            #expect(h.berichtsposten.count == 2)
            let nurTermin = try #require(h.bericht(teile: [.termine]))
            let nurBereich = try #require(h.bericht(teile: [teil]))
            let beide = try #require(h.bericht(teile: [teil, .termine]))
            #expect(nurTermin.contains("sport-1-praxisweg-v1"))
            #expect(!nurTermin.contains(zeile))
            #expect(nurBereich.contains(zeile))
            #expect(!nurBereich.contains("sport-1-praxisweg-v1"))
            #expect(beide.contains(zeile) && beide.contains("sport-1-praxisweg-v1"))
        }
    }

    @Test func nurBestaetigteWahlOderVergleichMachtEinBlattSichtbar() throws {
        let ziel: Set<Berichtsteil> = [.auswahl, .ausflüge, .bilder, .kurz, .stationen, .wege, .medien]
        for (teil, _, schritte) in try beispiele() where ziel.contains(teil) {
            let h = try heft(Array(schritte.dropLast()))
            #expect(h.berichtsposten.isEmpty)
            #expect(h.bericht(teile: [teil]) == nil)
        }
        #expect(Lernreise().bericht(teile: []) == nil)
    }

    @Test func alleTeilmengenVonDreiBereichenSindGetrennt() throws {
        let ziel: Set<Berichtsteil> = [.lektionen, .kapitel, .termine]
        let gruppe = try beispiele().filter { ziel.contains($0.0) }
        let h = try heft(gruppe.flatMap { $0.2 })
        #expect(h.berichtsposten.count == 3)
        for maske in 0..<8 {
            let teile = Set(gruppe.enumerated().compactMap { maske & (1 << $0.offset) == 0 ? nil : $0.element.0 })
            let text = h.bericht(teile: teile)
            #expect((text == nil) == (maske == 0))
            for (teil, zeile, _) in gruppe {
                #expect((text?.contains(zeile) == true) == teile.contains(teil))
                #expect((text?.contains(teil.rawValue) == true) == teile.contains(teil))
            }
        }
    }

    @Test func einstellungenNurBisZurExaktenGrenzeUndZumSelbenStand() throws {
        let start = ContinuousClock.now
        var stand = Reisezeichen()
        let a = try #require(Einstellungszeit(stand: stand, jetzt: start))
        let b = try #require(Einstellungszeit(stand: stand, jetzt: start))
        #expect(a.gültig(für: stand, offen: a.id, aktiv: true, jetzt: a.ende.advanced(by: .nanoseconds(-1))))
        #expect(!a.gültig(für: stand, offen: a.id, aktiv: true, jetzt: a.ende))
        #expect(!a.gültig(für: stand, offen: a.id, aktiv: true, jetzt: a.ende.advanced(by: .seconds(1))))
        #expect(!a.gültig(für: stand, offen: b.id, aktiv: true, jetzt: start))
        #expect(!a.gültig(für: stand, offen: nil, aktiv: true, jetzt: start))
        #expect(!a.gültig(für: stand, offen: a.id, aktiv: false, jetzt: start))
        stand.zeit.handschrift = false
        #expect(!a.gültig(für: stand, offen: a.id, aktiv: true, jetzt: start))
        stand = Reisezeichen()
        stand.profil = .hase
        #expect(!a.gültig(für: stand, offen: a.id, aktiv: true, jetzt: start))
    }

    @Test func keineFreigabeBeiGleicherFigurMitGeaendertenEinstellungen() throws {
        var buch = Buchfreigabe()
        var stand = Reisezeichen()
        let wert = buch.anfordern(stand, pfad: [])
        let frage = try #require(wert)
        stand.familienschutz = true
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        #expect(!buch.pausiert)
        #expect(buch.sitzung == nil)
    }

    private func ordner() throws -> URL {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        return basis
    }

    private func speicher(_ basis: URL) throws -> Reisespeicher {
        try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
    }

    private func eintragen(_ ort: Reisespeicher) throws -> Lernreise {
        var h = Lernreise()
        for a: Aktion in [.lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .erklären, 0),
                          .werkstattV1("sport-1-praxisweg-v1", .tag)] {
            let alt = h
            let ok = h.anwenden(a, zeit: 400 + Int64(h.schritte.count))
            try #require(ok)
            try ort.speichern(h, nach: alt)
        }
        return h
    }

    private func freigabe(stand: Reisezeichen = Reisezeichen(),
                          jetzt: ContinuousClock.Instant = .now) throws -> Buchfreigabe.Sitzung {
        var buch = Buchfreigabe()
        let anfrage = buch.anfordern(stand, pfad: [])
        let frage = try #require(anfrage)
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [], jetzt: jetzt)
        return try #require(buch.sitzung)
    }

    private func auftrag(_ zweck: Buchauftrag.Zweck, zeit: ContinuousClock.Instant = .now) throws -> Buchauftrag {
        let s = try freigabe(jetzt: zeit)
        return try #require(Buchauftrag(profil: .fuchs, zweck: zweck, sitzung: s, jetzt: zeit))
    }

    @Test func keinExportOhneSitzungPassendesProfilUndEchteAuswahl() throws {
        let s = try freigabe()
        #expect(Buchauftrag(profil: .fuchs, zweck: .export([]), sitzung: s) == nil)
        #expect(Buchauftrag(profil: .fuchs, zweck: .export([.jahr]), sitzung: nil) == nil)
        #expect(Buchauftrag(profil: .fuchs, zweck: .zurücksetzen, sitzung: nil) == nil)
        #expect(Buchauftrag(profil: .hase, zweck: .export([.tage]), sitzung: s) == nil)
        #expect(Buchauftrag(profil: .fuchs, zweck: .zurücksetzen, sitzung: s, jetzt: s.ende) == nil)
    }

    @Test func keineErfundeneZeitFuerPlaettchenOderKapitel() throws {
        let ziel: Set<Berichtsteil> = [.plättchen, .kapitel]
        for (teil, _, schritte) in try beispiele() where ziel.contains(teil) {
            var h = Lernreise()
            for aktion in schritte {
                let ok = h.anwenden(aktion, zeit: 0)
                try #require(ok)
            }
            let text = try #require(h.bericht(teile: [teil]))
            #expect(text.contains("Zeit offen"))
            #expect(!text.contains("1970-01-01"))
            #expect(!h.bericht().contains("1970-01-01"))
            let normal = try heft(schritte)
            let bekannt = try #require(normal.bericht(teile: [teil]))
            #expect(bekannt.contains("1970-01-01T00:01:"))
        }
    }

    @Test func dateikopieIstNachAbbruchOderAblaufNichtMehrLesbar() throws {
        let übergabe = Berichtsübergabe(text: "Probe", ende: .now.advanced(by: .seconds(60)))
        let kopie = übergabe
        let vorher = try kopie.mitDaten { String(decoding: $0, as: UTF8.self) }
        #expect(vorher == "Probe")
        übergabe.schliessen()
        #expect(throws: CocoaError.self) { _ = try kopie.mitDaten { $0.count } }
        kopie.schliessen()
        #expect(throws: CocoaError.self) { _ = try übergabe.mitDaten { $0.count } }
        let zuSpät = Berichtsübergabe(text: "Probe", ende: .now.advanced(by: .seconds(-1)))
        #expect(throws: CocoaError.self) { _ = try zuSpät.mitDaten { $0.count } }
    }

    /// Die Minute soll mit dem ersten Arbeiter beginnen. Unter Volllast
    /// kann der Start der Taskgruppe länger als die ganze Sitzung dauern.
    private final class GemeinsamerStart: @unchecked Sendable {
        private let zugriff = NSLock()
        private var wert: Buchauftrag?

        func auftrag(_ erstellen: () throws -> Buchauftrag) rethrows -> Buchauftrag {
            try zugriff.withLock {
                if let wert { return wert }
                let neu = try erstellen()
                wert = neu
                return neu
            }
        }
    }

    @Test func gleichzeitigKannJedeErlaubnisNurEinmalWirken() async throws {
        let start = GemeinsamerStart()
        let anzahl = await withTaskGroup(of: Int.self, returning: Int.self) { gruppe in
            for _ in 0..<64 {
                gruppe.addTask {
                    do {
                        let einmalig = try start.auftrag { try self.auftrag(.export([.tage])) }
                        // Der zu prüfende Zugriff liegt ausserhalb der Startsperre.
                        try einmalig.einmal(für: "original", zweck: .export([.tage])) {}
                        return 1
                    } catch Reisespeicher.Fehler.geändert { return 0 }
                    catch {
                        Issue.record("Unerwarteter Fehler bei der gemeinsamen Freigabe")
                        return 0
                    }
                }
            }
            var erfolge = 0
            for await wert in gruppe { erfolge += wert }
            return erfolge
        }
        #expect(anzahl == 1)
    }

    @Test func abgelaufeneExportfreigabeAuchBeiGleichzeitigenAnfragenGesperrt() async throws {
        let abgelaufen = try auftrag(.export([.tage]), zeit: .now.advanced(by: .seconds(-61)))
        await withTaskGroup(of: Void.self) { gruppe in
            for _ in 0..<64 {
                gruppe.addTask {
                    #expect(throws: Reisespeicher.Fehler.geändert) {
                        try abgelaufen.einmal(für: "original", zweck: .export([.tage])) {
                            Issue.record("Abgelaufene Erlaubnis ausgeführt")
                        }
                    }
                }
            }
        }
    }

    @Test func erneuteAusgabeBrauchtEigeneFreigabe() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let h = try eintragen(ort)
        try await prüfeEinmaligeAusgabe(Reiseablage.gemeinsam, ort, h)
    }

    // Die Zeit im Test vor der Ausführung auf der Ablage ist unbeschränkt.
    // Hier muss der zweite Zugriff an der Einmaligkeit scheitern, während
    // die echte Freigabe noch gültig wäre. Den Ablauf prüfen wir getrennt.
    private func prüfeEinmaligeAusgabe(_ ablage: isolated Reiseablage,
                                         _ ort: Reisespeicher, _ h: Lernreise) throws {
        let a = try auftrag(.export([.lektionen]))
        let text = try ablage.ausgeben(ort, erwartet: h, auftrag: a)
        #expect(text.contains("Lektionschecks · Freiwillige"))
        #expect(!text.contains("sport-1-praxisweg-v1"))
        #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try ablage.ausgeben(ort, erwartet: h, auftrag: a)
        }
        #expect(ContinuousClock.now < a.ende)
        let b = try auftrag(.export([.termine]))
        let anders = try ablage.ausgeben(ort, erwartet: h, auftrag: b)
        #expect(!anders.contains("Lektionschecks"))
        #expect(anders.contains("sport-1-praxisweg-v1"))
    }

    @Test func verspaeteteErstausgabeScheitertAuchMitUnveraendertemHeft() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let h = try eintragen(ort)
        let alt = try auftrag(.export([.lektionen]), zeit: .now.advanced(by: .seconds(-61)))
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await Reiseablage.gemeinsam.ausgeben(ort, erwartet: h, auftrag: alt)
        }
        #expect(try ort.laden() == h)
    }

    @Test func abgelaufeneWiderrufeneUndFremdeAuftraegeEntfernenNichts() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let h = try eintragen(ort)
        let abbruch = try auftrag(.zurücksetzen)
        abbruch.abbrechen()
        let ablauf = try auftrag(.zurücksetzen, zeit: .now.advanced(by: .seconds(-61)))
        let export = try auftrag(.export([.termine]))
        for a in [abbruch, ablauf, export] {
            await #expect(throws: Reisespeicher.Fehler.geändert) {
                try await Reiseablage.gemeinsam.entfernen(ort, erwartet: .bereit(h), auftrag: a)
            }
            #expect(try ort.laden() == h)
        }
        let neu = try auftrag(.zurücksetzen)
        try await Reiseablage.gemeinsam.entfernen(ort, erwartet: .bereit(h), auftrag: neu)
        #expect(try ort.laden() == Lernreise())
    }

    @Test func alteSitzungNachIdentischemNeuaufbauBleibtGesperrt() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let alt = try speicher(basis)
        let h = try eintragen(alt)
        let andere = try speicher(basis)
        try andere.löschen(h)
        let neu = try speicher(basis)
        let wieder = try eintragen(neu)
        #expect(h == wieder)
        let e = try auftrag(.export([.lektionen]))
        let l = try auftrag(.zurücksetzen)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await Reiseablage.gemeinsam.ausgeben(alt, erwartet: h, auftrag: e)
        }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await Reiseablage.gemeinsam.bericht(alt, erwartet: h)
        }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await Reiseablage.gemeinsam.entfernen(alt, erwartet: .bereit(h), auftrag: l)
        }
        #expect(try neu.laden() == h)
    }

    @Test func andererSchadenBleibtBisZurNeuenPruefungErhalten() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let pfad = basis.appendingPathComponent("Lernreise")
        try FileManager.default.createDirectory(at: pfad, withIntermediateDirectories: true)
        let ziel = pfad.appendingPathComponent("original.json")
        try Data([1, 255]).write(to: ziel)
        let alt = try await Reiseablage.gemeinsam.lesen(ort)
        guard case .beschädigt = alt else { Issue.record("Schaden nicht erfasst"); return }
        try Data([1, 254]).write(to: ziel)
        #expect(Buchauftrag(profil: .fuchs, zweck: .beschädigt, sitzung: nil) == nil)
        let erster = try auftrag(.beschädigt)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await Reiseablage.gemeinsam.entfernen(ort, erwartet: alt, auftrag: erster)
        }
        #expect(try Data(contentsOf: ziel) == Data([1, 254]))
        let aktuell = try await Reiseablage.gemeinsam.lesen(ort)
        let zweiter = try auftrag(.beschädigt)
        try await Reiseablage.gemeinsam.entfernen(ort, erwartet: aktuell, auftrag: zweiter)
        #expect(!FileManager.default.fileExists(atPath: ziel.path))
    }

    @Test @MainActor func neuesLesezeichenVerwirftFreigabeAuchWennProfilZurueckwechselt() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let h = try eintragen(ort)
        let e = try auftrag(.export([.lektionen]))
        let l = try auftrag(.zurücksetzen)
        var stand = Reisezeichen()
        stand.profil = .hase
        try stand.speichern(in: basis)
        stand.profil = .fuchs
        try stand.speichern(in: basis)
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try await Reiseablage.gemeinsam.ausgeben(ort, erwartet: h, auftrag: e)
        }
        await #expect(throws: Reisespeicher.Fehler.geändert) {
            try await Reiseablage.gemeinsam.entfernen(ort, erwartet: .bereit(h), auftrag: l)
        }
        let s = try freigabe(stand: stand)
        let ok = try #require(Buchauftrag(profil: .fuchs, zweck: .export([.termine]), sitzung: s))
        let text = try await Reiseablage.gemeinsam.ausgeben(ort, erwartet: h, auftrag: ok)
        #expect(text.contains("Wiedervorlage"))
    }
}
