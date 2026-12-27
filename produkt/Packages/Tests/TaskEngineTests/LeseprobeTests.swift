import CoreDomain
import Foundation
import TaskEngine
import Testing

struct LeseprobeTests {
    @Test func jedeKarteHatEinePassendeWahl() throws {
        var heft = Leseprobe()
        let lösungen = ["Mond", "Schuh", "Vera", "Noa"]
        for lösung in lösungen {
            let aufgabe = try #require(heft.aufgabe)
            #expect(aufgabe.wörter.count == 3)
            #expect(Set(aufgabe.wörter).count == 3)
            #expect(aufgabe.wörter.contains(lösung))
            #expect(heft.hilfen.isEmpty)
            for wort in aufgabe.wörter {
                var probe = heft
                probe.wähle(wort)
                #expect(probe.passt == .unknown)
                probe.prüfe()
                #expect(probe.passt == (wort == lösung ? .yes : .no))
                let antwort = try #require(probe.abgabe)
                #expect(antwort.rückmeldung.contains(wort))
            }
            heft.wähle(lösung)
            heft.prüfe()
            heft.weiter()
        }
        #expect(heft.aufgabe == nil)
        #expect(heft.abgaben.map(\.wort) == lösungen)
        heft.weiter()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.passt == .unknown)
        #expect(heft.abgaben.count == 4)
    }

    @Test func aenderungAbwahlUndLeereAbgabeBleibenOffen() {
        var heft = Leseprobe()
        heft.wähle("Haus")
        heft.wähle("Mond")
        #expect(heft.auswahl == "Mond")
        heft.wähle("Mond")
        heft.wähle("Schuh")
        heft.prüfe()
        #expect(heft.auswahl == nil)
        #expect(heft.passt == .unknown)
        #expect(heft.abgaben.isEmpty)
        heft.weiter()
        #expect(heft.aufgabe == .schiff)
        #expect(heft.abgaben.isEmpty)
    }

    @Test func rueckmeldungBleibtBeimNeuenAnlaufAlsHilfeErhalten() {
        var heft = Leseprobe()
        heft.wähle("Haus")
        heft.prüfe()
        #expect(heft.abgabe?.rückmeldung.contains("Ende") == true)
        heft.zeigeTipp()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.abgaben.count == 1)
        #expect(heft.abgabe?.hilfen.isEmpty == true)
        heft.erneut()
        #expect(heft.passt == .unknown)
        heft.zeigeTipp()
        heft.wähle("Mond")
        heft.prüfe()
        #expect(heft.abgabe?.hilfen == [.rückmeldung, .tipp])
        #expect(heft.abgaben.map(\.passt) == [.no, .yes])
        heft.erneut()
        #expect(heft.passt == .yes)
    }

    @Test func auftragUndLesetextBleibenGetrennt() throws {
        var heft = Leseprobe()
        for _ in 0..<2 {
            #expect(heft.lesetextAnfordern() == nil)
            heft.weiter()
        }
        for name in ["Vera", "Noa"] {
            let karte = try #require(heft.aufgabe)
            #expect(!karte.auftrag.contains(karte.text))
            #expect(!karte.auftrag.contains(name))
            #expect(!karte.tipp.contains(name))
            #expect(heft.hilfen.isEmpty)
            let text = heft.lesetextAnfordern()
            #expect(text == karte.text)
            #expect(heft.passt == .unknown)
            heft.wähle(name)
            heft.prüfe()
            #expect(heft.abgabe?.hilfen == [.vorlesenAngefordert])
            #expect(heft.passt == .yes)
            heft.weiter()
        }
    }
}

extension LeseprobeTests {
    // Deterministischer Ersatz für den SHA-256-Adapter der iPad-App.
    @MainActor private func speicher(_ basis: URL, _ profil: String = "hase") throws -> Lesespeicher {
        try Lesespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
    }

    @MainActor @Test func jedeEingabeUeberstehtErneutesOeffnen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let store = try speicher(basis)
        var heft = try store.laden()
        @MainActor func schritt(_ aktion: (inout Leseprobe) -> Void) throws {
            let vorher = heft
            aktion(&heft)
            try store.speichern(heft, nach: vorher)
            #expect(try speicher(basis).laden() == heft)
        }
        try schritt { $0.wähle("Haus") }
        try schritt { $0.prüfe() }
        try schritt { $0.erneut() }
        try schritt { $0.zeigeTipp() }
        try schritt { $0.wähle("Mond") }
        try schritt { $0.prüfe() }
        try schritt { $0.weiter() }
        #expect(try store.laden().aufgabe == .schiff)
        try schritt { $0.weiter() }
        try schritt { _ = $0.lesetextAnfordern() }
        try schritt { $0.wähle("Vera") }
        try schritt { $0.prüfe() }
        try schritt { $0.weiter() }
        try schritt { $0.weiter() }
        let ende = try store.laden()
        #expect(ende.aufgabe == nil)
        #expect(ende.abgaben.map(\.wort) == ["Haus", "Mond", "Vera"])
        #expect(ende.abgaben.map(\.hilfen) == [[], [.rückmeldung, .tipp], [.vorlesenAngefordert]])
        try store.löschen(ende)
        #expect(try store.laden() == Leseprobe())
    }

    @MainActor @Test func fremdesProfilOderVeralteterStandWirdNichtUeberschrieben() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        for profil in ["", "..", "A", "../hase", "hase/vogel"] {
            #expect(throws: Lesespeicher.Fehler.profil) { try speicher(basis, profil) }
        }
        let hase = try speicher(basis)
        let vogel = try speicher(basis, "vogel")
        var heft = Leseprobe()
        heft.weiter()
        try hase.speichern(heft, nach: Leseprobe())
        #expect(throws: Lesespeicher.Fehler.geändert) { try hase.speichern(heft, nach: Leseprobe()) }
        #expect(throws: Lesespeicher.Fehler.geändert) { try hase.löschen(nil) }
        #expect(try vogel.laden() == Leseprobe())
        let ordner = basis.appendingPathComponent("Leseprobe")
        try FileManager.default.copyItem(at: ordner.appendingPathComponent("hase.json"),
                                         to: ordner.appendingPathComponent("vogel.json"))
        #expect(throws: Lesespeicher.Fehler.beschädigt) { try vogel.laden() }
        try vogel.löschen(nil)
        #expect(try hase.laden() == heft)
        #expect(try vogel.laden() == Leseprobe())
    }

    @MainActor @Test func manipulierteSchritteWerdenAuchMitNeuerPruefsummeAbgewiesen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let store = try speicher(basis)
        var heft = Leseprobe()
        heft.wähle("Haus")
        heft.prüfe()
        try store.speichern(heft, nach: Leseprobe())
        let datei = basis.appendingPathComponent("Leseprobe/hase.json")
        let original = try JSONDecoder().decode([String: Data].self, from: Data(contentsOf: datei))
        let text = String(decoding: try #require(original["inhalt"]), as: UTF8.self)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        var proben = [Data("kaputt".utf8), try encoder.encode(["inhalt": original["inhalt"], "prüfsumme": Data()])]
        for (alt, neu) in [("Haus", "Vera"), ("maus", "schiff"), ("prüfen", "erneut"),
                           ("wortwahl-v1", "wortwahl-v2")] {
            let anders = text.replacingOccurrences(of: alt, with: neu)
            #expect(anders != text)
            let inhalt = Data(anders.utf8)
            proben.append(try encoder.encode(["inhalt": inhalt, "prüfsumme": inhalt]))
        }
        for bytes in proben {
            try bytes.write(to: datei)
            #expect(throws: Lesespeicher.Fehler.beschädigt) { try store.laden() }
            #expect(throws: Lesespeicher.Fehler.geändert) { try store.speichern(heft, nach: Leseprobe()) }
            #expect(try Data(contentsOf: datei) == bytes)
        }
        try store.löschen(nil)
        #expect(try store.laden() == Leseprobe())
    }
}

extension LeseprobeTests {
    @Test func dreiTonspurenOhneVerratVonWortwahlOderLesetext() throws {
        var heft = Leseprobe()
        for karte in Leseprobe.Aufgabe.allCases {
            #expect(heft.aufgabe == karte)
            let anweisung = heft.anfordern(.auftrag)
            let auftrag = try #require(anweisung)
            #expect(auftrag.contains(karte.frage))
            #expect(karte.wörter.allSatisfy { !auftrag.contains($0) })
            #expect(heft.hilfen == [.auftragAngefordert])
            let vorschläge = heft.anfordern(.auswahl)
            let wahl = try #require(vorschläge)
            #expect(wahl == karte.wörter.joined(separator: ". ") + ".")
            #expect(!wahl.contains(karte.frage))
            #expect(heft.auswahl == nil && heft.passt == .unknown)
            if karte.anlaut {
                #expect(heft.anfordern(.lesetext) == nil)
                #expect(auftrag.contains(karte.text))
            } else {
                #expect(!auftrag.contains(karte.text))
                #expect(!wahl.contains(karte.text))
                #expect(!heft.hilfen.contains(.vorlesenAngefordert))
                #expect(heft.anfordern(.lesetext) == karte.text)
            }
            heft.weiter()
            #expect(heft.hilfen.isEmpty && heft.gestarteteTöne.isEmpty)
        }
    }

    @Test func veralteterFehlenderOderDoppelterStartBleibtOhneWirkung() throws {
        var heft = Leseprobe()
        heft.wiedergabestart(.auftrag, karte: .maus)
        #expect(heft == Leseprobe())
        _ = heft.anfordern(.auswahl)
        let bitte = heft
        heft.wiedergabestart(.auftrag, karte: .maus)
        heft.wiedergabestart(.auswahl, karte: .schiff)
        #expect(heft == bitte)
        heft.wiedergabestart(.auswahl, karte: .maus)
        let gestartet = heft
        _ = heft.anfordern(.auswahl)
        heft.wiedergabestart(.auswahl, karte: .maus)
        #expect(heft == gestartet)
        _ = heft.anfordern(.auftrag)
        heft.wähle("Haus")
        heft.prüfe()
        let antwort = try #require(heft.abgabe)
        #expect(antwort.gestarteteTöne == [.auswahl])
        #expect(antwort.zugang.contains("Antwortmöglichkeiten – Ton gestartet"))
        #expect(antwort.zugang.contains("Auftrag – angefordert, Start offen"))
        #expect(!antwort.zugang.contains("Lesetext"))
        let abgegeben = heft
        heft.wiedergabestart(.auftrag, karte: .maus)
        #expect(heft.anfordern(.auswahl) == nil)
        #expect(heft == abgegeben)
        heft.erneut()
        #expect(heft.gestarteteTöne == [.auswahl])
        heft.weiter()
        _ = heft.anfordern(.auswahl)
        heft.wiedergabestart(.auswahl, karte: .maus)
        #expect(heft.gestarteteTöne.isEmpty)
    }

    @MainActor @Test func lesewunschUndPlayerstartGetrenntNachNeuladen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let store = try speicher(basis)
        var heft = Leseprobe()
        heft.weiter()
        heft.weiter()
        _ = heft.anfordern(.auftrag)
        _ = heft.anfordern(.lesetext)
        _ = heft.anfordern(.auswahl)
        try store.speichern(heft, nach: Leseprobe())
        let vorher = try store.laden()
        #expect(vorher == heft && vorher.gestarteteTöne.isEmpty)
        heft.wiedergabestart(.lesetext, karte: .reise)
        heft.wiedergabestart(.auswahl, karte: .reise)
        heft.wähle("Vera")
        heft.prüfe()
        try store.speichern(heft, nach: vorher)
        let neu = try store.laden()
        #expect(heft == neu)
        #expect(neu.abgabe?.gestarteteTöne == [.auswahl, .lesetext])
        #expect(neu.abgabe?.zugang.contains("Lesetext – Ton gestartet") == true)
        #expect(neu.abgabe?.zugang.contains("Auftrag – angefordert, Start offen") == true)
        #expect(neu.abgabe?.passt == .yes)
        #expect(try speicher(basis, "igel").laden() == Leseprobe())
    }
}
