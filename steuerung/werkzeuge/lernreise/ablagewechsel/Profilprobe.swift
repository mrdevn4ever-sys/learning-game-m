import Foundation
import TaskEngine

private enum Profilprobenfehler: Error {
    case keinLeererTestordner
    case schrittFehlt
    case prüfung(String, Int)
    case abbruchImTest
    case unerwarteterAnker
}

private func speicherkonflikt(_ arbeit: @Sendable () async throws -> Void) async throws -> Bool {
    do { try await arbeit() }
    catch Reisespeicher.Fehler.geändert { return true }
    return false
}

private func auftragssperre(_ arbeit: @Sendable () async throws -> Void) async throws -> Bool {
    do { try await arbeit() }
    catch Reisezeichen.Fehler.auftrag { return true }
    return false
}

/// Nur mit einem eigenen, leeren Testordner. Keine Gerätefreigabe, kein Schlüsselbund.
func profilprobe(_ basis: URL, _ summe: @escaping @Sendable (Data) -> String) async throws -> [String:Int] {
    guard basis.isFileURL, try FileManager.default.contentsOfDirectory(atPath: basis.path).isEmpty else {
        throw Profilprobenfehler.keinLeererTestordner
    }
    let ablage = Reiseablage.gemeinsam
    var anzahl = [String:Int]()
    func prüfe(_ bereich: String, _ passt: Bool, zeile: Int = #line) throws {
        guard passt else { throw Profilprobenfehler.prüfung(bereich, zeile) }
        anzahl[bereich, default: 0] += 1
    }
    func ort(_ figur: Bildprofil) throws -> Reisespeicher {
        try Reisespeicher(basis: basis, profileID: figur.rawValue, prüfsumme: summe)
    }
    func datei(_ figur: Bildprofil) -> URL {
        basis.appendingPathComponent("Lernreise").appendingPathComponent(figur.rawValue + ".json")
    }
    func schritt(_ alt: Lernreise, _ kanton: Reisekanton, _ klasse: Int, _ zeit: Int64) throws -> Lernreise {
        var neu = alt
        guard neu.anwenden(.profil(kanton, klasse), zeit: zeit) else { throw Profilprobenfehler.schrittFehlt }
        return neu
    }

    let leer = Lernreise()
    let fuchs = try ort(.fuchs), fenster = try ort(.fuchs)
    let hase = try ort(.hase), vogel = try ort(.vogel)
    let h = try schritt(leer, .bern, 3, 101)
    let v = try schritt(leer, .luzern, 6, 102)
    try await ablage.sichern(hase, neu: h, nach: leer)
    try await ablage.sichern(vogel, neu: v, nach: leer)
    let hDaten = try Data(contentsOf: datei(.hase)), vDaten = try Data(contentsOf: datei(.vogel))
    let stand = try await MainActor.run {
        var zeichen = try Reisezeichen.laden(in: basis)
        zeichen.seiten = [.fuchs: .lernreise, .hase: .lesen, .vogel: .schreiben]
        zeichen.weg = .zug
        try zeichen.speichern(in: basis)
        return zeichen
    }
    let konflikt = try await MainActor.run {
        var alt = Reisezeichen()
        alt.profil = .vogel
        do { try alt.speichern(in: basis) }
        catch Reisezeichen.Fehler.konflikt { return true }
        return false
    }
    try prüfe("Fenster", konflikt)
    try prüfe("Fenster", try Reisezeichen.laden(in: basis) == stand)

    // Beide Fenster arbeiten vom selben Stand. Die Reihenfolge der Ankunft ist frei.
    let altA = try await ablage.laden(fuchs), altB = try await ablage.laden(fenster)
    try prüfe("Fenster", altA == leer && altB == leer)
    let a = try schritt(altA, .bern, 4, 103)
    let b = try schritt(altB, .luzern, 2, 104)
    async let konfliktA = speicherkonflikt { try await ablage.sichern(fuchs, neu: a, nach: altA) }
    async let konfliktB = speicherkonflikt { try await ablage.sichern(fenster, neu: b, nach: altB) }
    let (verlorA, verlorB) = try await (konfliktA, konfliktB)
    try prüfe("Fenster", verlorA != verlorB)
    let gültig = verlorA ? b : a
    let folge = try schritt(gültig, .bern, 5, 105)
    let original = try Data(contentsOf: datei(.fuchs))
    try prüfe("Fenster", try await ablage.laden(ort(.fuchs)) == gültig)
    try prüfe("Fenster", try await speicherkonflikt { try await ablage.löschen(fenster, erwartet: leer) })
    try prüfe("Fenster", try await speicherkonflikt { _ = try await ablage.bericht(fuchs, erwartet: leer) })
    try prüfe("Fenster", try await speicherkonflikt { try await ablage.löschen(fuchs, erwartet: nil) })
    try prüfe("Fenster", try Data(contentsOf: datei(.fuchs)) == original)

    let vormerkung = try await MainActor.run {
        var zeichen = stand
        try zeichen.zumLöschenVormerken(in: basis, erwartet: .fuchs)
        return zeichen
    }
    try prüfe("Rücksetzen", vormerkung.löschauftrag == .fuchs)
    let währenddessen = try ort(.fuchs)
    try prüfe("Rücksetzen", try await auftragssperre { _ = try await ablage.laden(fuchs) })
    try prüfe("Rücksetzen", try await auftragssperre { _ = try await ablage.lesen(währenddessen) })
    try prüfe("Rücksetzen", try await auftragssperre {
        try await ablage.sichern(währenddessen, neu: folge, nach: gültig)
    })
    try prüfe("Rücksetzen", try await auftragssperre {
        _ = try await ablage.profildatenEntfernen(in: basis, erwartet: stand) { _ in
            throw Profilprobenfehler.unerwarteterAnker
        }
    })
    // Die künstliche Unterbrechung trifft den Schritt nach dem Entfernen der Heftdatei.
    let anker = basis.appendingPathComponent("phase0.store").path
    do {
        _ = try await ablage.profildatenEntfernen(in: basis, erwartet: vormerkung) { ziel in
            guard ziel == anker else { throw Profilprobenfehler.unerwarteterAnker }
            throw Profilprobenfehler.abbruchImTest
        }
        throw Profilprobenfehler.prüfung("Abbruch fehlt", #line)
    } catch Profilprobenfehler.abbruchImTest {
        try prüfe("Rücksetzen", !FileManager.default.fileExists(atPath: datei(.fuchs).path))
    }
    let offen = try Reisezeichen.laden(in: basis)
    try prüfe("Rücksetzen", offen == vormerkung)
    try prüfe("Rücksetzen", try await auftragssperre { _ = try await ablage.laden(währenddessen) })
    try prüfe("Geschwister", try await ablage.laden(hase) == h)
    try prüfe("Geschwister", try await ablage.laden(vogel) == v)
    let fertig = try await ablage.profildatenEntfernen(in: basis, erwartet: offen) { ziel in
        guard ziel == anker else { throw Profilprobenfehler.unerwarteterAnker }
    }
    try prüfe("Rücksetzen", fertig.löschauftrag == nil && fertig.profil == .fuchs && fertig.weg == nil)
    try prüfe("Rücksetzen", try Reisezeichen.laden(in: basis) == fertig)
    try prüfe("Geschwister", fertig.seiten == [.hase: .lesen, .vogel: .schreiben])
    try prüfe("Veraltet", try await auftragssperre {
        _ = try await ablage.profildatenEntfernen(in: basis, erwartet: offen) { _ in
            throw Profilprobenfehler.unerwarteterAnker
        }
    })
    let neu = try ort(.fuchs)
    try prüfe("Wiederöffnen", try await ablage.laden(neu) == leer)
    try prüfe("Veraltet", try await speicherkonflikt { try await ablage.sichern(fuchs, neu: a, nach: leer) })
    try prüfe("Veraltet", try await speicherkonflikt { try await ablage.sichern(währenddessen, neu: b, nach: leer) })
    try await ablage.sichern(neu, neu: gültig, nach: leer)
    // Bytegleiche Neuerstellung darf der alten Sitzung kein Schreibrecht zurückgeben.
    try prüfe("Wiederöffnen", try Data(contentsOf: datei(.fuchs)) == original)
    try prüfe("Veraltet", try await speicherkonflikt { try await ablage.sichern(fenster, neu: folge, nach: gültig) })
    try prüfe("Veraltet", try await speicherkonflikt { try await ablage.löschen(fuchs, erwartet: gültig) })
    try prüfe("Veraltet", try await speicherkonflikt { _ = try await ablage.bericht(fenster, erwartet: gültig) })
    try prüfe("Wiederöffnen", try await ablage.laden(ort(.fuchs)) == gültig)

    // Ein intaktes fremdes Journal und ein abgebrochenes Dokument sind zwei verschiedene Fehlerfälle.
    for defekt in [hDaten, Data("{".utf8)] {
        try defekt.write(to: datei(.fuchs), options: .atomic)
        let probe = try ort(.fuchs)
        guard case .beschädigt = try await ablage.lesen(probe) else {
            throw Profilprobenfehler.prüfung("Schaden unerkannt", #line)
        }
        do {
            _ = try await ablage.laden(probe)
            throw Profilprobenfehler.prüfung("Schaden geladen", #line)
        } catch Reisespeicher.Fehler.beschädigt {
            try prüfe("Beschädigung", try Data(contentsOf: datei(.fuchs)) == defekt)
        }
        try prüfe("Beschädigung", try await speicherkonflikt { try await ablage.sichern(neu, neu: folge, nach: gültig) })
        try prüfe("Beschädigung", try await speicherkonflikt { try await ablage.löschen(neu, erwartet: gültig) })
        try prüfe("Beschädigung", try await speicherkonflikt { _ = try await ablage.bericht(neu, erwartet: gültig) })
        try prüfe("Beschädigung", try Data(contentsOf: datei(.fuchs)) == defekt)
    }
    try await ablage.löschen(neu, erwartet: nil)
    let erneut = try ort(.fuchs)
    try prüfe("Wiederöffnen", try await ablage.laden(erneut) == leer)
    try prüfe("Veraltet", try await speicherkonflikt { try await ablage.sichern(neu, neu: a, nach: leer) })
    try await ablage.sichern(erneut, neu: b, nach: leer)
    try prüfe("Wiederöffnen", try await ablage.laden(ort(.fuchs)) == b)
    try prüfe("Geschwister", try Data(contentsOf: datei(.hase)) == hDaten)
    try prüfe("Geschwister", try Data(contentsOf: datei(.vogel)) == vDaten)
    try prüfe("Geschwister", try await ablage.laden(ort(.hase)) == h)
    try prüfe("Geschwister", try await ablage.laden(ort(.vogel)) == v)
    return anzahl
}
