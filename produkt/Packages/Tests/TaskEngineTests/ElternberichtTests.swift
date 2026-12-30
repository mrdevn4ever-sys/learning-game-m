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

    private func post(_ ort: Reisekanton, _ nr: Int, eintrag: Int,
                      beispiel: Bool = false, text: String? = nil) throws -> Aktion {
        let serie = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: ort))
        var runde = try #require(Nachrichtenrunde(serie, einzeln: nr))
        runde.mitlesen()
        if beispiel { runde.zeigen() }
        let eingabe = text ?? runde.aktuell.beispiel
        let ergebnis = runde.prüfen(eingabe)
        let v = try #require(ergebnis)
        return .spracheV1(ort, 6, eintrag, .nachricht(serie.id, nr, v))
    }

    @Test func posttermineGehoerenZurLetztenNachrichtJeKantonUndPosition() throws {
        let h = try heft([.profil(.luzern, 6),
            post(.luzern, 0, eintrag: 1), post(.luzern, 1, eintrag: 2, beispiel: true),
            post(.luzern, 0, eintrag: 3, beispiel: true), post(.luzern, 1, eintrag: 4),
            .profil(.bern, 6), post(.bern, 0, eintrag: 5)])
        let text = try #require(h.bericht(teile: [.sprachen]))
        let abschnitte = text.components(separatedBy: "\n\n").filter { $0.contains("Erster Vergleich dieser Runde") }
        let vorschlag = "Dieselbe Nachricht erneut üben ab "
        try #require(abschnitte.count == 5)
        #expect(!abschnitte[0].contains(vorschlag) && !abschnitte[1].contains(vorschlag))
        #expect(abschnitte[2].contains("Luzern") && abschnitte[2].contains("Nachricht 1"))
        #expect(abschnitte[2].hasSuffix(vorschlag + "1970-01-02T00:01:43Z"))
        #expect(abschnitte[3].contains("Nachricht 2") && abschnitte[3].hasSuffix(vorschlag + "1970-01-02T00:01:42Z"))
        #expect(abschnitte[4].contains("Bern") && abschnitte[4].hasSuffix(vorschlag + "1970-01-04T00:01:46Z"))
        #expect(text.components(separatedBy: "Hörverstehen, Aussprache").count == 2)
        #expect(text.contains("selbstständiges Formulieren und Behalten bleiben offen"))
        #expect(h.berichtsposten == [Berichtsposten(id: .sprachen, anzahl: 5)])
        #expect(h.bericht(teile: [.termine]) == nil)
    }

    @Test func uhrwechselMachtPostterminOffenBisZumNeuenVergleich() throws {
        let a = try post(.luzern, 1, eintrag: 1)
        var h = try heft([.profil(.luzern, 6), a])
        #expect(h.bericht().contains("Dieselbe Nachricht erneut üben ab 1970-01-04T00:01:41Z"))
        for aktion in [Aktion.profil(.bern, 6), .profil(.luzern, 6)] {
            let ok = h.anwenden(aktion, zeit: 90)
            try #require(ok)
        }
        let text = try #require(h.bericht(teile: [.sprachen]))
        #expect(text.contains("Übungstermin offen") && !text.contains("1970-01-04"))
        let b = try post(.luzern, 1, eintrag: 2)
        let ok = h.anwenden(b, zeit: 110)
        try #require(ok)
        #expect(!h.bericht().contains("Übungstermin offen"))
        #expect(h.bericht().contains("Dieselbe Nachricht erneut üben ab 1970-01-04T00:01:50Z"))
    }

    @Test func keinPostterminBeiFehlenderOderNichtDarstellbarerZeit() throws {
        let a = try post(.luzern, 0, eintrag: 1)
        for zeit: Int64 in [0, 253_402_300_799] {
            var h = Lernreise()
            for aktion in [Aktion.profil(.luzern, 6), a] {
                let ok = h.anwenden(aktion, zeit: zeit)
                try #require(ok)
            }
            let text = h.bericht()
            #expect(text.contains("Übungstermin offen"))
            #expect(!text.contains("Dieselbe Nachricht erneut üben ab"))
            #expect(!text.contains("1970-01-01"))
        }
    }

    @Test func postberichtNachNeustartOhneRohtextUndNurImSprachteil() throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let privat = "Meine ganz eigene Antwort"
        let a = try post(.luzern, 1, eintrag: 1, text: privat)
        var h = Lernreise()
        for aktion: Aktion in [.werkstattV1("sport-1-praxisweg-v1", .tag), .profil(.luzern, 6), a] {
            let alt = h
            let ok = h.anwenden(aktion, zeit: 110)
            try #require(ok)
            try ort.speichern(h, nach: alt)
        }
        let neu = try ort.laden()
        let nurPost = try #require(neu.bericht(teile: [.sprachen]))
        let nurTermin = try #require(neu.bericht(teile: [.termine]))
        #expect(h.bericht() == neu.bericht())
        #expect(nurPost.contains("Dieselbe Nachricht erneut üben ab 1970-01-02T00:01:50Z"))
        #expect(!nurPost.contains("Nachricht 1") && !nurPost.contains("sport-1-praxisweg-v1"))
        #expect(!nurTermin.contains("Nachricht") && !neu.bericht().contains(privat))
        let nurWort = try heft([.profil(.luzern, 3),
            .spracheV1(.luzern, 3, 1, .karte("FS1E.1.A.1.a", .verstehen, .gleich))])
        #expect(!nurWort.bericht().contains("Hörverstehen, Aussprache"))
        #expect(!nurWort.bericht().contains("Dieselbe Nachricht erneut üben ab"))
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

    @Test func vorschauFuerAlleBereicheUndJedeAuswahl() throws {
        let teile = Berichtsteil.allCases
        try #require(teile.count == 14)
        // Die Reihenfolge der Zähler darf die Reihenfolge der Datei nicht ändern.
        let posten = teile.indices.reversed().map { Berichtsposten(id: teile[$0], anzahl: $0 + 1) }
        var geprüft = 0
        for maske in 0..<(1 << teile.count) {
            var auswahl = [Berichtsteil]()
            var anzahl = 0
            for i in teile.indices where maske & (1 << i) != 0 {
                auswahl.append(teile[i])
                anzahl += i + 1
            }
            let text = Berichtsposten.vorschau(posten, für: Set(auswahl))
            if auswahl.isEmpty {
                #expect(text == nil)
            } else {
                let zeile = anzahl == 1 ? "1 Eintrag" : "\(anzahl) Einträge"
                let namen = auswahl.map(\.rawValue).joined(separator: ", ")
                #expect(text == "In der Datei · " + zeile + "\n" + namen)
            }
            geprüft += 1
        }
        #expect(geprüft == 16_384)
        print("BERICHTSUMFANG-V1", teile.count, geprüft)
    }

    @Test func vorschauPasstZurDateiUndLehntWiderspruecheAb() throws {
        let jahre = Berichtsposten(id: .jahr, anzahl: 1)
        let andere = Berichtsposten(id: .kurz, anzahl: 9)
        #expect(Berichtsposten.vorschau([], für: [.jahr]) == nil)
        #expect(Berichtsposten.vorschau([jahre], für: [.jahr, .kurz]) == nil)
        #expect(Berichtsposten.vorschau([jahre, jahre], für: [.jahr]) == nil)
        for n in [0, -1] {
            let defekt = Berichtsposten(id: .jahr, anzahl: n)
            #expect(Berichtsposten.vorschau([defekt], für: [.jahr]) == nil)
        }
        let gross = Berichtsposten(id: .jahr, anzahl: Int.max)
        #expect(Berichtsposten.vorschau([gross, andere], für: [.jahr, .kurz]) == nil)
        let gruppe = try beispiele().filter { [Berichtsteil.lektionen, .kapitel, .termine].contains($0.0) }
        let h = try heft(gruppe.flatMap { $0.2 })
        try #require(h.berichtsposten.count == 3)
        for maske in 0..<8 {
            let teile = Set(gruppe.enumerated().compactMap { maske & (1 << $0.offset) == 0 ? nil : $0.element.0 })
            let datei = h.bericht(teile: teile)
            let hinweis = Berichtsposten.vorschau(h.berichtsposten, für: teile)
            if maske == 0 {
                #expect(datei == nil && hinweis == nil)
                continue
            }
            let text = try #require(datei)
            let sicht = try #require(hinweis)
            let zeilen = sicht.components(separatedBy: "\n")
            try #require(zeilen.count == 2)
            #expect(text.components(separatedBy: "\n").dropFirst().first == "Ausgewählte Bereiche · " + zeilen[1])
            for (teil, beispiel, _) in gruppe {
                #expect(sicht.contains(teil.rawValue) == teile.contains(teil))
                #expect(text.contains(beispiel) == teile.contains(teil))
                #expect(!sicht.contains(beispiel))
            }
        }
    }

    @Test func vorschauZaehltNurAusfluegeMitBestaetigungUndKurzvergleiche() throws {
        let id = Lernreise().freiheft.nächste("mathematik-1-paare-zusatz", ort: .luzern)
        let schritte: [Aktion] = [
            .freiversuchV1(id, .beginnen),
            .ausflugV1(.luzern, 1, 0, .fahren(.zug)),
            .ausflugV1(.luzern, 1, 1, .wählen(0)),
            .ausflugV1(.luzern, 1, 2, .prüfen),
            .ausflugV1(.luzern, 1, 3, .weiter),
            .ausflugV1(.luzern, 1, 4, .wählen(1)),
            .ausflugV1(.luzern, 1, 5, .prüfen),
            .freiversuchV1(id, .vergleichen),
            .profil(.bern, 1),
            .ausflugV1(.bern, 1, 6, .fahren(.schiff)),
            .ausflugV1(.bern, 1, 7, .wählen(0)),
            .ausflugV1(.bern, 1, 8, .prüfen)
        ]
        var h = Lernreise()
        for (i, aktion) in schritte.enumerated() {
            let ok = h.anwenden(aktion, zeit: 100 + Int64(i))
            try #require(ok)
            let anzahl = i < 3 ? 0 : (i < 11 ? 1 : 2)
            #expect((h.berichtsposten.first { $0.id == .ausflüge }?.anzahl ?? 0) == anzahl)
            #expect((h.berichtsposten.first { $0.id == .kurz }?.anzahl ?? 0) == (i < 7 ? 0 : 1))
        }
        let vorschau = Berichtsposten.vorschau(h.berichtsposten, für: [.ausflüge, .kurz])
        #expect(vorschau == "In der Datei · 3 Einträge\nFahrten nach Luzern, Kurzaufgaben")
        let fahrten = try #require(h.bericht(teile: [.ausflüge]))
        let kurz = try #require(h.bericht(teile: [.kurz]))
        #expect(fahrten.components(separatedBy: "Gewählt wurde «").count == 4)
        #expect(!fahrten.contains("Kurzaufgabe") && !kurz.contains("Gewählt wurde «"))
    }

    @Test func worttermineBleibenBeiDerLetztenRichtungUndDemPassendenKanton() throws {
        let code = "FS1E.1.A.1.a"
        let h = try heft([.profil(.luzern, 3),
            .spracheV1(.luzern, 3, 1, .karte(code, .verstehen, .gleich)),
            .spracheV1(.luzern, 3, 2, .karte(code, .schreiben, .offen)),
            .profil(.luzern, 6),
            .spracheV1(.luzern, 6, 3, .karte(code, .verstehen, .gleich)),
            .profil(.bern, 3),
            .spracheV1(.bern, 3, 4, .karte("FS1F.1.A.1.a", .verstehen, .aufgedeckt))])
        let text = try #require(h.bericht(teile: [.sprachen]))
        let zeilen = text.components(separatedBy: "\n\n").filter { $0.contains("Wortkarte aus Klasse") }
        let vorschlag = "Wortkarte in dieser Richtung erneut üben ab "
        try #require(zeilen.count == 4)
        #expect(!zeilen[0].contains(vorschlag))
        #expect(zeilen[1].hasSuffix(vorschlag + "1970-01-02T00:01:42Z"))
        // Früheres Üben in einer höheren Klasse verschiebt die Frist nicht.
        #expect(zeilen[2].hasSuffix(vorschlag + "1970-01-04T00:01:41Z"))
        #expect(zeilen[3].hasSuffix(vorschlag + "1970-01-02T00:01:46Z"))
        #expect(h.bericht(teile: [.termine]) == nil)
    }

    @Test func satzpaarHatErstNachSatzZweiEinenTerminUndVerdecktKeineWortkarte() throws {
        let code = "FS1E.1.A.1.a"
        let s = try #require(Lernstation.finden(code))
        var h = try heft([.profil(.luzern, 3), .spracheV1(.luzern, 3, 1, .karte(code, .verstehen, .gleich))])
        let vorschlag = "Beide Beispielsätze erneut üben ab "
        let offen = "Satz 2 steht noch aus."
        for i in 1...3 {
            var r = try #require(h.sprache.satzbeginn(s))
            if i == 1 { r.helfen() }
            if !r.zweiter {
                for j in r.teile.indices { r.wählen(j) }
            }
            let vorlage = r.vorlage
            let wert = r.abschliessen(vorlage)
            let inhalt = try #require(wert)
            let ok = h.anwenden(.spracheV1(.luzern, 3, i + 1, inhalt), zeit: 101 + Int64(i))
            try #require(ok)
            let text = try #require(h.bericht(teile: [.sprachen]))
            #expect(text.contains("Wortkarte in dieser Richtung erneut üben ab 1970-01-04T00:01:41Z"))
            if i == 2 {
                #expect(text.hasSuffix(vorschlag + "1970-01-02T00:01:43Z"))
                #expect(!text.contains(offen))
            } else {
                #expect(text.components(separatedBy: offen).count == 2)
                #expect(!text.contains(vorschlag) && !text.contains("Übungstermin offen"))
            }
        }
    }

    @Test func nachUhrsprungKeineVeraltetenWortUndSatztermineImExport() throws {
        let code = "FS1E.1.A.1.a"
        let a = Satzrunde.Versuch(befund: .vorlage, gelegt: true, teileGesehen: true, hilfen: 0)
        let b = Satzrunde.Versuch(befund: .vorlage, gelegt: false, teileGesehen: false, hilfen: 0)
        var h = try heft([.werkstattV1("sport-1-praxisweg-v1", .tag), .profil(.luzern, 3),
            .spracheV1(.luzern, 3, 1, .karte(code, .schreiben, .gleich)),
            .spracheV1(.luzern, 3, 2, .satzV1(code, 1, a)),
            .spracheV1(.luzern, 3, 3, .satzV1(code, 2, b))])
        #expect(h.bericht().components(separatedBy: "erneut üben ab ").count == 3)
        let ok = h.anwenden(.profil(.bern, 3), zeit: 90)
        try #require(ok)
        let text = try #require(h.bericht(teile: [.sprachen]))
        #expect(!text.contains("erneut üben ab ") && !text.contains("Satz 2 steht noch aus."))
        #expect(text.components(separatedBy: "Übungstermin offen").count == 3)
        let nurWerkstatt = try #require(h.bericht(teile: [.termine]))
        #expect(!nurWerkstatt.contains("Übungstermin offen") && !nurWerkstatt.contains(code))
    }

    @Test func widerrufSperrtAlteLeseExportUndLoeschauftraegeSofort() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try speicher(basis)
        let h = try eintragen(ort)
        try await prüfeWiderruf(Reiseablage.gemeinsam, basis, ort, h)
    }

    // Derselbe Stand und dieselbe Figur bleiben erhalten. Die Sperre muss
    // bereits innerhalb der ersten Minute wirken, auch nach neuer Freigabe.
    private func prüfeWiderruf(_ ablage: isolated Reiseablage, _ basis: URL,
                               _ ort: Reisespeicher, _ h: Lernreise) throws {
        let stand = Reisezeichen()
        var buch = Buchfreigabe()
        let wert = buch.anfordern(stand, pfad: [])
        let frage = try #require(wert)
        buch.antwort(frage, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        let alt = try #require(buch.sitzung)
        let ausgabe = try #require(Buchauftrag(profil: .fuchs, zweck: .export([.lektionen]), sitzung: alt))
        let löschen = try #require(Buchauftrag(profil: .fuchs, zweck: .zurücksetzen, sitzung: alt))
        buch.abbrechen()
        let neueFrage = buch.anfordern(stand, pfad: [])
        let neu = try #require(neueFrage)
        buch.antwort(neu, bestätigt: true, aktiv: true, stand: stand, pfad: [])
        let frisch = try #require(buch.sitzung)
        #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try ablage.öffnen(in: basis, für: .fuchs, freigabe: alt) { daten in
                Issue.record("Lesen trotz geschlossener Sitzung")
                return daten.base64EncodedString()
            }
        }
        #expect(throws: Reisespeicher.Fehler.geändert) {
            _ = try ablage.ausgeben(ort, erwartet: h, auftrag: ausgabe)
        }
        #expect(throws: Reisespeicher.Fehler.geändert) {
            try ablage.entfernen(ort, erwartet: .bereit(h), auftrag: löschen)
        }
        #expect(ContinuousClock.now < alt.ende)
        #expect(try ort.laden() == h)
        let erlaubt = try #require(Buchauftrag(profil: .fuchs, zweck: .export([.lektionen]), sitzung: frisch))
        let text = try ablage.ausgeben(ort, erwartet: h, auftrag: erlaubt)
        #expect(text.contains("Lektionschecks · Freiwillige"))
    }
}
