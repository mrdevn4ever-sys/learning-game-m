import Foundation
import Testing
@testable import TaskEngine

struct AtelierplanTests {
    private typealias Aktion = Lernreise.Aktion
    private let tag: Int64 = 86_400

    private func eintragen(_ h: inout Lernreise, _ aktion: Aktion, _ zeit: Int64 = 100) throws {
        let ok = h.anwenden(aktion, zeit: zeit)
        try #require(ok)
    }

    private func abweisen(_ h: inout Lernreise, _ aktion: Aktion, _ zeit: Int64 = 100) {
        let alt = h
        let ok = h.anwenden(aktion, zeit: zeit)
        #expect(!ok)
        #expect(alt == h)
    }

    private func kennung(_ h: Lernreise, _ reihe: Int = 0, _ stelle: Int = 0) throws -> Atelierplan.Ziel {
        try #require(h.atelier.ziel(h.kanton, h.stufe, reihe, stelle))
    }

    private func abgabe(_ z: Atelierplan.Ziel, _ ergebnis: Matheatelier.Abgleich,
                        ab t: Int64 = 100) throws -> Aktion {
        var vergleich = Ateliervergleich(try #require(z.fall))
        vergleich.vergleichen(.frage, ergebnis)
        return .atelierV1(z, .merken(vergleich, beginn: t))
    }

    @Test func alleReihenMitAnderenZahlenUndGenauEinemTerminJeReihe() throws {
        var ids = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if ort != h.kanton || klasse != h.stufe { try eintragen(&h, .profil(ort, klasse)) }
                for r in 0..<3 {
                    let z = try kennung(h, r)
                    try eintragen(&h, abgabe(z, .prüfen))
                }
                for i in 0..<6 {
                    let zeit = 100 + Int64(i + 1) * tag
                    #expect(Wiederblick(h, jetzt: zeit - 1).punkte.isEmpty)
                    let p = Wiederblick(h, jetzt: zeit).punkte
                    try #require(p.count == 3)
                    for (r, punkt) in p.enumerated() {
                        guard case .atelier(let z) = punkt.weg else { Issue.record("Falsches Ziel"); return }
                        let b = try #require(h.atelier.blatt(ort, klasse, r))
                        let fall = try #require(z.fall)
                        #expect(z == b.nächstes && z.stelle == (i + 1) % 6)
                        #expect(fall.frage != b.ziel.fall?.frage)
                        #expect(punkt.titel == fall.titel && punkt.fach == .mathematik)
                        #expect(!punkt.fortsetzen && h.verfügbar(punkt, jetzt: zeit))
                        ids.insert(fall.id)
                        try eintragen(&h, abgabe(z, .prüfen, ab: zeit), zeit)
                        #expect(!h.verfügbar(punkt, jetzt: zeit))
                        #expect(h.atelier.blätter.last?.nachPause == true)
                    }
                }
            }
        }
        #expect(ids.count == 108)
    }

    @Test func leerUndSchreibweiseErzeugenKeinenTermin() throws {
        var h = Lernreise()
        let z = try kennung(h)
        for ergebnis in [Matheatelier.Abgleich.leer, .format] {
            abweisen(&h, try abgabe(z, ergebnis))
        }
        #expect(h.berichtsposten.isEmpty && h.atelier.blätter.isEmpty)
    }

    @Test func verschachtelteFragenNurAmPassendenOrt() throws {
        let z = try kennung(Lernreise())
        var spur = Ateliervergleich(try #require(z.fall))
        spur.öffnen(.zwischenschritt)
        spur.öffnen(.zusatzweg)
        #expect(!spur.schritt && !spur.erklärung)
        spur.vergleichen(.zwischen, .passt)
        spur.vergleichen(.zusatz, .passt)
        #expect(spur.zwischen.letzte == nil && spur.zusatz.letzte == nil)
        spur.vergleichen(.frage, .prüfen)
        spur.öffnen(.zwischenschritt)
        spur.vergleichen(.zwischen, .passt)
        #expect(spur.anstoss.contains("Zwischenschritt passte"))
        spur.vergleichen(.frage, .passt)
        spur.vergleichen(.zusatz, .prüfen)
        #expect(spur.anstoss.contains("beiden Fragen"))
        spur.öffnen(.zusatzweg)
        spur.vergleichen(.zusatz, .passt)
        #expect(spur.tage == 1 && spur.gültig && spur.erklärung)
        #expect(spur.frage.erste == false && spur.frage.letzte == true)
        #expect(spur.text.contains("nach Änderung passend"))
        spur.vergleichen(.frage, .prüfen)
        #expect(spur.zusatz.letzte == nil && spur.gültig && !spur.erklärung)
    }

    @Test func kuerzerNachGeoeffneterHilfeUndNachKorrektur() throws {
        let z = try kennung(Lernreise())
        for hilfe in [Ateliervergleich.Hilfe.tipp, .weg, .zusatzweg] {
            var v = Ateliervergleich(try #require(z.fall))
            v.vergleichen(.frage, .passt)
            #expect(v.tage == 3)
            v.vergleichen(.zusatz, .passt)
            #expect(v.tage == 7)
            v.öffnen(hilfe)
            #expect(v.tage == 1)
        }
        var v = Ateliervergleich(try #require(z.fall))
        for feld in [true, false, true] { v.vergleichen(.frage, feld ? .passt : .prüfen) }
        #expect(v.frage.abweichung && v.tage == 1)
    }

    @Test func folgeterminNachSiebenTagenUndNeueFristNachAbweichung() throws {
        var h = Lernreise()
        let z = try kennung(h, 2, 5)
        let fall = try #require(z.fall)
        var spur = Ateliervergleich(fall)
        spur.vergleichen(.frage, fall.abgleich(fall.lösung))
        let zusatz = fall.hilfe.weiter
        spur.vergleichen(.zusatz, zusatz.prüfen(zusatz.lösung))
        try eintragen(&h, .atelierV1(z, .merken(spur, beginn: 91)))
        let ab = 100 + 7 * tag
        let neu = try kennung(h, 2)
        #expect(h.atelier.fällig(.luzern, 1, jetzt: ab - 1).isEmpty)
        #expect(h.atelier.fällig(.luzern, 1, jetzt: ab).first?.nächstes == neu)
        abweisen(&h, try abgabe(neu, .prüfen, ab: ab - 1), ab)
        abweisen(&h, try abgabe(neu, .prüfen, ab: ab + 1), ab)
        try eintragen(&h, abgabe(neu, .prüfen, ab: ab), ab)
        #expect(h.atelier.blätter.last?.ab == ab + tag)
    }

    @Test func frueheUndFremdeAntwortenVerschiebenDenTerminNicht() throws {
        var h = Lernreise()
        let z = try kennung(h)
        let a = try abgabe(z, .passt)
        try eintragen(&h, a)
        let ab = 100 + 3 * tag
        abweisen(&h, a, ab)
        abweisen(&h, try abgabe(kennung(h, 0, 2), .passt, ab: ab), ab)
        let nächstes = try kennung(h, 0, 1)
        abweisen(&h, try abgabe(nächstes, .passt, ab: ab - 1), ab - 1)
        guard case .atelierV1(_, let zug) = try abgabe(z, .passt, ab: ab) else { return }
        abweisen(&h, .atelierV1(nächstes, zug), ab)
        #expect(h.atelier.blätter.first?.ab == ab)
    }

    @Test func stufeKantonUndLaufendeKarteSindGetrennt() throws {
        var h = Lernreise()
        let z = try kennung(h)
        let a = try abgabe(z, .passt)
        try eintragen(&h, .profil(.bern, 1))
        abweisen(&h, a)
        try eintragen(&h, .profil(.luzern, 2))
        abweisen(&h, a)
        try eintragen(&h, .profil(.luzern, 1))
        abweisen(&h, .fachrunde(.mathematik))
        try eintragen(&h, .klassenmathe)
        #expect(h.runde != nil)
        abweisen(&h, a)
        #expect(h.atelier.ziel(.bern, -1, 0, 0) == nil)
        #expect(h.atelier.ziel(.bern, 3, Int.max, 0) == nil)
        #expect(h.atelier.ziel(.bern, 3, 0, 6) == nil)
    }

    @Test func entfernenBewahrtVergleichUndSperrtAlteKnopfdrucke() throws {
        var h = Lernreise()
        let z = try kennung(h)
        let a = try abgabe(z, .passt)
        abweisen(&h, .atelierV1(z, .entfernen))
        try eintragen(&h, a)
        let folge = try kennung(h, 0, 1)
        abweisen(&h, .atelierV1(z, .entfernen))
        try eintragen(&h, .atelierV1(folge, .entfernen))
        abweisen(&h, .atelierV1(folge, .entfernen))
        abweisen(&h, a)
        #expect(h.atelier.blätter.count == 1)
        #expect(Wiederblick(h, jetzt: 1_000_000).punkte.isEmpty)
        try eintragen(&h, abgabe(kennung(h), .passt))
        #expect(h.atelier.blätter.last?.nachPause == false)
    }

    @Test func uhrwechselUnterbrichtFristOhneNeueReihenZuSperren() throws {
        var h = Lernreise()
        try eintragen(&h, abgabe(kennung(h), .passt))
        try eintragen(&h, .profil(.bern, 1), 101)
        try eintragen(&h, .profil(.luzern, 1), 100)
        let unklar = Wiederblick(h, jetzt: 900_000)
        #expect(unklar.zeitUnklar && unklar.punkte.isEmpty)
        try eintragen(&h, abgabe(kennung(h, 1), .prüfen))
        #expect(Wiederblick(h, jetzt: 900_000).punkte.count == 1)
        let z = try kennung(h, 0, 1)
        abweisen(&h, try abgabe(z, .passt, ab: 900_000), 900_000)
        abweisen(&h, try abgabe(kennung(h, 2), .passt), 253_402_300_799)
        try eintragen(&h, .atelierV1(z, .entfernen))
        #expect(!Wiederblick(h, jetzt: 900_000).zeitUnklar)
    }

    @Test func berichtUndSpeicherOhneTexteOderZahlenDesKindes() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "original", prüfsumme: { String($0.count) })
        let fremd = try Reisespeicher(basis: basis, profileID: "hase", prüfsumme: { String($0.count) })
        var h = Lernreise()
        let alt = h
        let z = try kennung(h)
        let fall = try #require(z.fall)
        var spur = Ateliervergleich(fall)
        #expect(fall.abgleich("762354192") == .format)
        let eingabe = "762354"
        #expect(fall.abgleich(eingabe) == .prüfen)
        spur.vergleichen(.frage, fall.abgleich(eingabe))
        try eintragen(&h, .atelierV1(z, .merken(spur, beginn: 97)))
        try speicher.speichern(h, nach: alt)
        let neu = try speicher.laden()
        #expect(neu == h)
        let anderes = try fremd.laden()
        #expect(anderes.atelier.blätter.isEmpty)
        let daten = try JSONEncoder().encode(h.schritte)
        #expect(!String(decoding: daten, as: UTF8.self).contains(eingabe))
        let bericht = try #require(h.bericht(teile: [.stationen]))
        #expect(bericht.contains("Matheatelier") && bericht.contains("abweichend"))
        #expect(!bericht.contains(eingabe) && !bericht.contains("Noch keine bestätigten Antworten"))
        #expect(h.bericht(teile: [.jahr]) == nil)
        #expect(h.berichtsposten.map(\.anzahl) == [1])
    }
}
