import Foundation
import Testing
@testable import TaskEngine

struct GrundversuchTests {
    let ziel = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func setze(_ h: inout Lernreise, _ id: Zielkennung, _ s: Zielweg.Schritt,
                       _ zeit: Int64 = 100) throws {
        let ok = h.anwenden(.zielwegV1(id, s), zeit: zeit)
        try #require(ok, "\(s) für \(id)")
    }

    private func ablehnen(_ h: inout Lernreise, _ id: Zielkennung, _ s: Grundversuch.Schritt) {
        let alt = h
        let ok = h.anwenden(.zielwegV1(id, .grundlageV1(s)), zeit: 0)
        #expect(!ok && h == alt)
    }

    @Test func alleTeileBleibenNachDerVoruebungOffenUndUnbewertet() throws {
        var n = 0
        for k in Reisekanton.allCases {
            for stufe in 1...6 {
                for z in Zielweg.angebot(k, stufe) {
                    for teil in Zielweg.Teil.allCases {
                        var h = Lernreise()
                        if h.kanton != k || h.stufe != stufe { h.anwenden(.profil(k, stufe), zeit: 1) }
                        let id = h.zieljournal.nächste(z.id, teil)
                        try setze(&h, id, .beginnen)
                        try setze(&h, id, .grundlageV1(.öffnen))
                        try setze(&h, id, .grundlageV1(.wählen(0)))
                        try setze(&h, id, .grundlageV1(.prüfen))
                        let v = try #require(h.zieljournal.versuch(id))
                        #expect(v.hilfe && v.vorübung?.geprüft == true)
                        #expect(h.weiterlernen.first?.weg == .ziel(id))
                        #expect(h.weiterlernen.first?.hinweis.contains("Vorübung offen") == true)
                        #expect(h.verlauf.isEmpty && h.zieljournal.belege.isEmpty && h.freiheft.blätter.isEmpty)
                        #expect(h.merkliste.isEmpty && h.zieljournal.probe(id) == nil)
                        try setze(&h, id, .grundlageV1(.zurück))
                        try setze(&h, id, .abgeben(.tastatur(.ziel)))
                        let b = try #require(h.zieljournal.beobachtung(id))
                        #expect(h.zieljournal.belege.count == 1 && b.passt && b.versuch.hilfe)
                        #expect(b.hilfetext.contains("Vorübung geöffnet") && h.weiterlernen.isEmpty)
                        #expect(h.zieljournal.versuch(id) == nil)
                        let neu = h.zieljournal.nächste(z.id, teil)
                        try setze(&h, neu, .beginnen)
                        #expect(h.zieljournal.versuch(neu)?.hilfe == false)
                        n += 1
                    }
                }
            }
        }
        #expect(n == 1140)
    }

    @Test func echteDateiNachJedemSchrittAuchBeiBestaetigterFehlwahl() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        func ort(_ profil: String) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        var h = Lernreise()
        let id = h.zieljournal.nächste(ziel, .üben)
        func speichern(_ s: Zielweg.Schritt) throws {
            var neu = h
            try setze(&neu, id, s)
            try ort("hase").speichern(neu, nach: h)
            h = try ort("hase").laden()
            #expect(neu == h)
            #expect(try ort("vogel").laden() == Lernreise())
        }

        try speichern(.beginnen)
        try speichern(.grundlageV1(.öffnen))
        try speichern(.grundlageV1(.vorlesen))
        let v = try #require(h.zieljournal.versuch(id)?.vorübung)
        let i = try #require(v.möglichkeiten.firstIndex(of: "Vier und drei"))
        try speichern(.grundlageV1(.wählen(i)))
        try speichern(.grundlageV1(.zurück))
        try speichern(.grundlageV1(.öffnen))
        let offen = try #require(h.zieljournal.versuch(id)?.vorübung)
        #expect(offen.offen && offen.vorlesen && offen.wahl == i && offen.passt == nil)
        #expect(!h.bericht().contains("Vier und drei"))
        try speichern(.grundlageV1(.prüfen))
        let falsch = try #require(h.zieljournal.versuch(id)?.vorübung)
        let beispiel = try #require(falsch.alternative)
        #expect(falsch.passt == false && h.zieljournal.belege.isEmpty)
        try speichern(.grundlageV1(.zurück))
        try speichern(.abgeben(.tastatur(.ziel)))
        #expect(h.bericht().contains("Bestätigte Wahl in der Vorübung · Vier und drei"))
        #expect(h.bericht().contains("Die Eingabe passt zur hinterlegten Lösung."))
        let blick = try #require(h.zielübersicht(kanton: .luzern, klasse: 1).first { $0.id == ziel })
        #expect(blick.eingetippt == nil && blick.aufgaben == 1 && blick.letzte?.passt == true)
        #expect(blick.gemeinsam.contains(beispiel))
        let plan = h.zieljournal.empfehlung(ziel, jetzt: 110)
        #expect(plan.teil == .einstieg && plan.grund.contains("Vorübung"))
        #expect(h.zielübersicht(kanton: .bern, klasse: 1).allSatisfy { !$0.hatVerlauf })
        try ort("hase").löschen(h)
        #expect(try ort("hase").laden() == Lernreise())
    }

    @Test func offenGelasseneWahlBleibtImBerichtOhneErgebnis() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(ziel, .einstieg)
        try setze(&h, id, .beginnen)
        try setze(&h, id, .grundlageV1(.öffnen))
        try setze(&h, id, .grundlageV1(.wählen(1)))
        try setze(&h, id, .abgeben(.tastatur(.ziel)))
        let text = h.bericht()
        #expect(text.contains("Vorübung geöffnet · keine bestätigte Wahl"))
        #expect(!text.contains("Bestätigte Wahl in der Vorübung"))
        #expect(!text.contains("Vier und vier") && !text.contains("Vier und drei"))
        #expect(h.zieljournal.belege.count == 1 && h.weiterlernen.isEmpty)
        ablehnen(&h, id, .prüfen)
    }

    @Test func hilfeVerlaengertKeinenWiederholungsabstandAuchBeiPassenderWahl() throws {
        var h = Lernreise()
        let üben = h.zieljournal.nächste(ziel, .üben)
        try setze(&h, üben, .beginnen)
        try setze(&h, üben, .abgeben(.tastatur(.ziel)))
        let anwenden = h.zieljournal.nächste(ziel, .anwenden)
        let später = tag + 101
        try setze(&h, anwenden, .beginnen, später)
        var ohne = h
        try setze(&ohne, anwenden, .abgeben(.tastatur(.ziel)), später)
        #expect(ohne.zieljournal.belege.last?.tage == 3)
        try setze(&h, anwenden, .grundlageV1(.öffnen), später)
        let v = try #require(h.zieljournal.versuch(anwenden)?.vorübung)
        let i = try #require(v.möglichkeiten.firstIndex(of: "Vier und vier"))
        try setze(&h, anwenden, .grundlageV1(.wählen(i)), später)
        try setze(&h, anwenden, .grundlageV1(.prüfen), später)
        try setze(&h, anwenden, .abgeben(.tastatur(.ziel)), später)
        #expect(h.zieljournal.belege.last?.versuch.vorübung?.passt == true)
        #expect(h.zieljournal.belege.last?.tage == 1)
        let plan = h.zieljournal.empfehlung(ziel, jetzt: später)
        #expect(plan.ab == später + tag && !plan.fällig)
        #expect(h.zieljournal.empfehlung(ziel, jetzt: später + tag).fällig)
    }

    @Test func unzulaessigeDoppelteFremdeUndVeralteteSchritteAendernNichts() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(ziel, .üben)
        ablehnen(&h, id, .öffnen)
        try setze(&h, id, .beginnen)
        ablehnen(&h, id, .wählen(1))
        try setze(&h, id, .grundlageV1(.öffnen))
        for zug in [Grundversuch.Schritt.öffnen, .wählen(-1), .wählen(2), .prüfen] {
            ablehnen(&h, id, zug)
        }
        h.anwenden(.profil(.bern, 1), zeit: 101)
        ablehnen(&h, id, .wählen(0))
        #expect(h.weiterlernen.isEmpty)
        h.anwenden(.profil(.luzern, 1), zeit: 102)
        try setze(&h, id, .grundlageV1(.wählen(0)))
        ablehnen(&h, id, .wählen(0))
        try setze(&h, id, .grundlageV1(.prüfen))
        ablehnen(&h, id, .prüfen)
        try setze(&h, id, .abgeben(.tastatur(.ziel)))
        try setze(&h, id, .probeV1(.öffnen(.wechsel)))
        ablehnen(&h, id, .öffnen)
        try setze(&h, id, .probeV1(.auslassen(.wechsel)))
        let nr = h.zieljournal.nächste(ziel, .üben)
        try setze(&h, nr, .beginnen)
        ablehnen(&h, id, .öffnen)
        try setze(&h, nr, .grundlageV1(.öffnen))
        #expect(h.zieljournal.versuch(nr)?.vorübung?.wahl == nil)
    }
}
