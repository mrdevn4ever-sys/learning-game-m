import Foundation
import Testing
@testable import TaskEngine

@MainActor
struct HausablageTests {
    private let queue = Reiseablage.gemeinsam

    private func ordner() throws -> URL {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        return basis
    }

    private func ort(_ basis: URL, _ profil: Bildprofil = .fuchs) -> Hausablage {
        // Deterministischer Ersatz nur für den injizierten Prüfschritt.
        Hausablage(basis: basis, profil: profil) { $0.base64EncodedString() }
    }

    private func datei(_ basis: URL, _ profil: Bildprofil = .fuchs) -> URL {
        basis.appendingPathComponent("Hausblatt/" + profil.rawValue + ".json")
    }

    private func entwurf(_ kanton: Reisekanton = .bern) -> Hausblatt {
        var blatt = Hausblatt(kanton: kanton, klasse: 4)
        blatt.auftrag = "Zeichne zwei gleich grosse Teile."
        blatt.schlüssel = .zeichnen
        blatt.weg = "Ein Rechteck teilen."
        blatt.fassung = "Das Rechteck genau in der Mitte teilen."
        // Die Ablage erhält die Skizze als undurchsichtige Daten.
        blatt.skizze = Data([0, 1, 254, 255, 42])
        return blatt
    }

    @Test func nurEinzelnGewaehlteFreieFassungAusDemEigenenProfilKopieren() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = Hausablage(basis: basis, profil: .fuchs, fach: .deutsch) { $0.base64EncodedString() }
        let anderes = Hausablage(basis: basis, profil: .hase, fach: .deutsch) { $0.base64EncodedString() }
        let vorher = try await queue.hausblatt(ziel)
        var text = Hausblatt(kanton: .luzern, klasse: 1)
        text.auftrag = "Schreibheft"
        text.weg = "Ich zeichne zwei Reihen."
        text.fassung = "Ich verbinde die Punkte paarweise."
        _ = try await queue.hausblatt(ziel, ersetzen: text, nach: vorher)
        let neu = try await queue.hausblatt(ziel)
        let frei = try #require(neu.blatt)
        #expect(frei.tageskopie(neueFassung: false, ort: .luzern, stufe: 1) == text.weg)
        #expect(frei.tageskopie(neueFassung: true, ort: .luzern, stufe: 1) == text.fassung)
        for wahl in [false, true] {
            #expect(frei.tageskopie(neueFassung: wahl, ort: .bern, stufe: 1) == nil)
            #expect(frei.tageskopie(neueFassung: wahl, ort: .luzern, stufe: 2) == nil)
        }
        // Das Ziel allein schaltet das aktive Bildprofil nicht um.
        await #expect(throws: Hausablage.Fehler.profil) { try await queue.hausblatt(anderes) }
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let fremd = try await queue.hausblatt(anderes)
        #expect(fremd.blatt == nil && !fremd.beschädigt)
        await #expect(throws: Hausablage.Fehler.profil) { try await queue.hausblatt(ziel) }
        await #expect(throws: Hausablage.Fehler.profil) {
            try await queue.hausblatt(ziel, ersetzen: nil, nach: neu)
        }
        zeichen.profil = .fuchs
        try zeichen.speichern(in: basis)
        let haus = try await queue.hausblatt(ort(basis))
        #expect(haus.blatt == nil && !haus.beschädigt)
        let gleich = try await queue.hausblatt(ziel)
        #expect(gleich.blatt == text)
        let weg = try await queue.hausblatt(ziel, ersetzen: nil, nach: gleich)
        #expect(weg.blatt == nil && !weg.beschädigt)
    }

    @Test func geschuetzteOderFachgebundeneTexteNichtInsTageszielUebernehmen() throws {
        var b = Hausblatt(kanton: .bern, klasse: 6)
        b.auftrag = "Schreibheft"
        b.weg = "Mein Beispiel"
        b.fassung = " \n "
        #expect(b.tageskopie(neueFassung: false, ort: .bern, stufe: 6) == b.weg)
        #expect(b.tageskopie(neueFassung: true, ort: .bern, stufe: 6) == nil)
        for inhalt in ["Ich habe Angst.", "a@b.ch", String(repeating: "a", count: 601)] {
            var gesperrt = b
            gesperrt.fassung = inhalt
            #expect(gesperrt.hinweis != nil)
            #expect(gesperrt.tageskopie(neueFassung: false, ort: .bern, stufe: 6) == nil)
            #expect(gesperrt.tageskopie(neueFassung: true, ort: .bern, stufe: 6) == nil)
        }
        var bild = b
        bild.skizze = Data([1])
        #expect(bild.tageskopie(neueFassung: false, ort: .bern, stufe: 6) == nil)
        b.auftrag = "D.2.A.1.a"
        #expect(b.tageskopie(neueFassung: false, ort: .bern, stufe: 6) == nil)
    }

    @Test func skizzeUndZweiFassungenBleibenErhaltenBisZurLoeschung() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let leer = try await queue.hausblatt(ziel)
        #expect(leer.blatt == nil && !leer.beschädigt)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await queue.hausblatt(ziel, ersetzen: nil, nach: leer)
        }
        let blatt = entwurf()
        let neu = try await queue.hausblatt(ziel, ersetzen: blatt, nach: leer)
        #expect(neu.blatt == blatt && !neu.beschädigt)
        let erneut = try await queue.hausblatt(ort(basis))
        #expect(erneut.blatt == blatt && !erneut.beschädigt)
        var nurBild = Hausblatt(kanton: .luzern, klasse: 1)
        nurBild.skizze = blatt.skizze
        let bild = try await queue.hausblatt(ziel, ersetzen: nurBild, nach: erneut)
        #expect(bild.blatt == nurBild)
        let weg = try await queue.hausblatt(ziel, ersetzen: nil, nach: bild)
        #expect(weg.blatt == nil && !weg.beschädigt)
        #expect(!FileManager.default.fileExists(atPath: datei(basis).path))
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(ziel, ersetzen: blatt, nach: leer)
        }
    }

    @Test func zweiFensterAuchBeiGleichenBytesUndAenderungAusserhalbDerAblage() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let leer = try await queue.hausblatt(ziel)
        let blatt = entwurf()
        let stand = try await queue.hausblatt(ziel, ersetzen: blatt, nach: leer)
        let fenster = try await queue.hausblatt(ziel)
        let neu = try await queue.hausblatt(ziel, ersetzen: blatt, nach: stand)
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(ziel, ersetzen: nil, nach: fenster)
        }
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(ziel, ersetzen: self.entwurf(.luzern), nach: fenster)
        }
        let fremd = Data("geändert".utf8)
        try fremd.write(to: datei(basis))
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(ziel, ersetzen: blatt, nach: neu)
        }
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(ziel, ersetzen: nil, nach: neu)
        }
        #expect(try Data(contentsOf: datei(basis)) == fremd)
    }

    @Test func wechselTrenntZieleUndSperrtAltesFensterDesAnderenProfils() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let fuchs = ort(basis)
        let hase = ort(basis, .hase)
        var zeichen = Reisezeichen()
        let leer = try await queue.hausblatt(fuchs)
        let alt = try await queue.hausblatt(fuchs, ersetzen: entwurf(), nach: leer)
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        await #expect(throws: Hausablage.Fehler.profil) { try await queue.hausblatt(fuchs) }
        await #expect(throws: Hausablage.Fehler.profil) {
            try await queue.hausblatt(fuchs, ersetzen: nil, nach: alt)
        }
        let neu = try await queue.hausblatt(hase)
        #expect(neu.blatt == nil && !neu.beschädigt)
        let anderes = entwurf(.luzern)
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(hase, ersetzen: anderes, nach: alt)
        }
        try await queue.hausblatt(hase, ersetzen: anderes, nach: neu)
        let haseVorher = try Data(contentsOf: datei(basis, .hase))
        zeichen.profil = .fuchs
        try zeichen.speichern(in: basis)
        let unverändert = try await queue.hausblatt(fuchs)
        #expect(unverändert.blatt == alt.blatt)
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        await #expect(throws: Hausablage.Fehler.profil) { try await queue.hausblatt(fuchs) }
        await #expect(throws: Hausablage.Fehler.profil) {
            try await queue.hausblatt(fuchs, ersetzen: anderes, nach: unverändert)
        }
        zeichen = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
        #expect(zeichen.löschauftrag == nil)
        #expect(!FileManager.default.fileExists(atPath: datei(basis).path))
        #expect(try Data(contentsOf: datei(basis, .hase)) == haseVorher)
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(fuchs, ersetzen: anderes, nach: unverändert)
        }
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let danach = try await queue.hausblatt(hase)
        #expect(danach.blatt == anderes)
    }

    @Test func profildatenEntfernenSperrtAuchEinAltesLeeresFensterJederFigur() async throws {
        for figur in Bildprofil.allCases {
            let basis = try ordner()
            defer { try? FileManager.default.removeItem(at: basis) }
            var zeichen = Reisezeichen()
            zeichen.profil = figur
            try zeichen.speichern(in: basis)
            let ziel = ort(basis, figur)
            let alt = try await queue.hausblatt(ziel)
            try zeichen.zumLöschenVormerken(in: basis, erwartet: figur)
            _ = try await queue.profildatenEntfernen(in: basis, erwartet: zeichen) { _ in }
            let neu = try await queue.hausblatt(ziel)
            #expect(neu.blatt == nil && !neu.beschädigt)
            let blatt = entwurf()
            await #expect(throws: Hausablage.Fehler.konflikt) {
                try await queue.hausblatt(ziel, ersetzen: blatt, nach: alt)
            }
            #expect(!FileManager.default.fileExists(atPath: datei(basis, figur).path))
            let frisch = try await queue.hausblatt(ziel, ersetzen: blatt, nach: neu)
            #expect(frisch.blatt == blatt)
        }
    }

    @Test func falschesProfilKaputteHuelleUndFalschePruefsummeNurGezieltLoeschbar() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let hase = ort(basis, .hase)
        let leer = try await queue.hausblatt(hase)
        let blatt = entwurf()
        try await queue.hausblatt(hase, ersetzen: blatt, nach: leer)
        let fremd = try Data(contentsOf: datei(basis, .hase))
        zeichen.profil = .fuchs
        try zeichen.speichern(in: basis)
        let ziel = ort(basis)
        let leerFuchs = try await queue.hausblatt(ziel)
        try await queue.hausblatt(ziel, ersetzen: blatt, nach: leerFuchs)
        let url = datei(basis)
        let daten = try Data(contentsOf: url)
        var hülle = try #require(try JSONSerialization.jsonObject(with: daten) as? [String: String])
        hülle["summe"] = "falsch"
        let fehler = try JSONSerialization.data(withJSONObject: hülle)
        for kaputt in [fremd, Data(), Data("{".utf8), fehler] {
            try kaputt.write(to: url)
            let stand = try await queue.hausblatt(ziel)
            #expect(stand.blatt == nil && stand.beschädigt)
            await #expect(throws: Hausablage.Fehler.beschädigt) {
                try await queue.hausblatt(ziel, ersetzen: blatt, nach: stand)
            }
            #expect(try Data(contentsOf: url) == kaputt)
            let entfernt = try await queue.hausblatt(ziel, ersetzen: nil, nach: stand)
            #expect(entfernt.blatt == nil && !entfernt.beschädigt)
            #expect(!FileManager.default.fileExists(atPath: url.path))
            #expect(try Data(contentsOf: datei(basis, .hase)) == fremd)
        }
    }

    @Test func ungueltigeEingabenLassenAltenStandUndDateiUnberuehrt() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let alt = try await queue.hausblatt(ziel)
        let blatt = entwurf()
        let stand = try await queue.hausblatt(ziel, ersetzen: blatt, nach: alt)
        let vorher = try Data(contentsOf: datei(basis))
        var unzulässig = [Hausblatt(kanton: .bern, klasse: 1), Hausblatt(kanton: .bern, klasse: 7)]
        var fehler = blatt
        fehler.fassung = String(repeating: "Z", count: 601)
        unzulässig.append(fehler)
        fehler = blatt
        fehler.auftrag = "Kontakt @"
        unzulässig.append(fehler)
        fehler = blatt
        fehler.skizze = Data()
        unzulässig.append(fehler)
        fehler.skizze = Data(repeating: 0, count: 1_048_577)
        unzulässig.append(fehler)
        for neu in unzulässig {
            await #expect(throws: Hausablage.Fehler.inhalt) {
                try await queue.hausblatt(ziel, ersetzen: neu, nach: stand)
            }
            #expect(try Data(contentsOf: datei(basis)) == vorher)
        }
        let gültig = entwurf(.luzern)
        let danach = try await queue.hausblatt(ziel, ersetzen: gültig, nach: stand)
        #expect(danach.blatt == gültig)
    }

    @Test func zuGrosseDateiUndFalscherDateitypSindKeinLeeresBlatt() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let url = datei(basis)
        let leer = try await queue.hausblatt(ziel)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        await #expect(throws: Hausablage.Fehler.datei) { try await queue.hausblatt(ziel) }
        var zeichen = Reisezeichen()
        #expect(throws: Reisezeichen.Fehler.dateityp) {
            try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        }
        #expect(zeichen.löschauftrag == nil)
        try FileManager.default.removeItem(at: url)
        let riesig = Data(repeating: 0, count: 3_000_001)
        try riesig.write(to: url)
        await #expect(throws: Hausablage.Fehler.datei) { try await queue.hausblatt(ziel) }
        let blatt = entwurf()
        await #expect(throws: Hausablage.Fehler.datei) {
            try await queue.hausblatt(ziel, ersetzen: blatt, nach: leer)
        }
        #expect(try Data(contentsOf: url) == riesig)
    }

    @Test func skizzeBerichtigenOderEntfernenBewahrtBeideTexte() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let original = entwurf(.luzern)
        var stand = try await queue.hausblatt(ziel)
        for bild in [original.skizze, Data([0, 1, 254]), nil, original.skizze] {
            var neu = original
            neu.skizze = bild
            stand = try await queue.hausblatt(ziel, ersetzen: neu, nach: stand)
            let gelesen = try await queue.hausblatt(ort(basis))
            #expect(gelesen.blatt == neu && !gelesen.beschädigt)
            #expect(gelesen.blatt?.weg == original.weg && gelesen.blatt?.fassung == original.fassung)
        }
    }

    @Test func nachUebergrosserSkizzeOhneVerlustBerichtigen() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        let leer = try await queue.hausblatt(ziel)
        let original = entwurf()
        let alt = try await queue.hausblatt(ziel, ersetzen: original, nach: leer)
        var neu = original
        neu.skizze = Data(repeating: 47, count: 1_048_577)
        #expect(neu.hinweis == .zuGross)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await queue.hausblatt(ziel, ersetzen: neu, nach: alt)
        }
        let gelesen = try await queue.hausblatt(ziel)
        #expect(gelesen.blatt == original)
        neu.skizze = Data([47, 48])
        #expect(neu.hinweis == nil)
        let berichtigt = try await queue.hausblatt(ziel, ersetzen: neu, nach: alt)
        #expect(berichtigt.blatt == neu && berichtigt.blatt?.fassung == original.fassung)
    }
}
