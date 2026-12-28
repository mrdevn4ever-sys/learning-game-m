import Foundation
import Testing
@testable import TaskEngine

struct FormheftTests {
    private let ziel = "mathematik-1-paare-zusatz"

    private func antwort(_ f: Freifrage) throws -> Freifrage.Befund {
        let wert = try #require(Antwortspur.vorgaben[f.id]?.passend.first)
        guard case .erkannt(let befund) = f.prüfen(wert) else { throw Fehler.unbekannt }
        return befund
    }
    private enum Fehler: Error { case unbekannt }

    @Test func keineSelbstaendigkeitNachAngeforderterFormhilfeUndEigenerTermin() throws {
        var zahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if h.kanton != ort || h.stufe != klasse {
                    try #require(h.anwenden(.profil(ort, klasse), zeit: 50) == true)
                }
                let wege = Freifrage.alle.values.filter {
                    $0.klasse == klasse && ort.fächer(stufe: klasse).contains($0.fach)
                }.sorted { $0.id < $1.id }
                for f in wege {
                    let id = h.freiheft.nächste(f.id, ort: ort)
                    for s: Freiheft.Schritt in [.beginnen, .formhilfeV1, .abgeben(try antwort(f))] {
                        try #require(h.anwenden(.freiversuchV1(id, s), zeit: 100) == true)
                    }
                    let b = try #require(h.freiheft.letztes(f.id, ort: ort))
                    #expect(b.abgaben.count == 1 && b.abgaben.first?.befund.passt == true)
                    #expect(b.üben && b.abgaben.first?.ohneHilfe == false && b.hilfen == 0 && !b.vorlesen)
                    #expect(b.bericht.contains("Übung zur Antwortform angefragt"))
                    #expect(h.freiheft.nächsterTag(b, jetzt: 100) == 86500)
                    zahl += 1
                }
                let übersicht = h.zielübersicht(kanton: ort, klasse: klasse)
                let pläne = try wege.map { f in try #require(Tagesweg.finden(f.id, ort: ort)) }
                let früh = h.tagesideen(pläne, jetzt: 86499)
                let später = h.tagesideen(pläne, jetzt: 86500)
                #expect(früh.count == wege.count && später.count == wege.count)
                #expect(übersicht.filter { $0.kurz != nil }.count == wege.count)
                #expect(übersicht.allSatisfy { $0.kurzOhneTipp == nil })
                for t in früh {
                    #expect(t.art == .einstieg && t.anlass == .kurz && t.grund.contains("Antwortform"))
                    #expect(t.wiederaufnahme?.fällig == false && t.wiederaufnahme?.ab == 86500)
                }
                for t in später {
                    #expect(t.wiederaufnahme?.fällig == true && t.wiederaufnahme?.grund.contains("Antwortform") == true)
                }
            }
        }
        #expect(zahl == 285)
    }

    @Test func offeneAnfrageAendertLetztenAbschlussNicht() throws {
        var h = Lernreise()
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        let erst = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(erst, .beginnen), zeit: 100) == true)
        let ok = try antwort(w.frage)
        try #require(h.anwenden(.freiversuchV1(erst, .abgeben(ok)), zeit: 100) == true)
        let vorher = h.tagesideen([w], jetzt: 150)
        let neu = h.freiheft.nächste(ziel, ort: .luzern)
        for s: Freiheft.Schritt in [.beginnen, .formhilfeV1] {
            try #require(h.anwenden(.freiversuchV1(neu, s), zeit: 150) == true)
            #expect(h.tagesideen([w], jetzt: 150) == vorher)
        }
        #expect(h.kurzberichte.count == 1 && h.kurzberichte[0].id == erst)
        try #require(h.anwenden(.freiversuchV1(neu, .abgeben(ok)), zeit: 200) == true)
        let zielstand = try #require(h.zielübersicht(kanton: .luzern, klasse: 1).first { $0.id == ziel })
        #expect(zielstand.kurzOhneTipp?.id == erst && zielstand.kurz?.id == neu)
        #expect(zielstand.ersteKurzantwortOhneHilfe?.contains("erste gewertete Abgabe") == true)
        #expect(zielstand.ersteKurzantwortOhneHilfe?.contains("ohne Vermerk") == true)
        #expect(h.tagesideen([w], jetzt: 200).first?.wiederaufnahme?.ab == 86600)
    }

    private struct Hülle: Decodable { let daten: Data }

    @Test func nachSpeichernUndNeustartNurAnfrageOhneAuswahlUndEingabetext() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher(_ profil: String = "hase") throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil) { $0.base64EncodedString() }
        }
        var h = Lernreise()
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        func speichern(_ s: Freiheft.Schritt) throws {
            var neu = h
            try #require(neu.anwenden(.freiversuchV1(id, s), zeit: 100) == true)
            try speicher().speichern(neu, nach: h)
            h = try speicher().laden()
            #expect(h == neu)
        }
        try speichern(.beginnen)
        let f = try #require(Freifrage.finden(ziel))
        let text = "siebenundneunzig"
        #expect(f.eingabehinweis(text) != nil)
        try speichern(.formhilfeV1)
        let b = try #require(h.freiheft.letztes(ziel, ort: .luzern))
        #expect(b.formhilfe && b.abgaben.isEmpty && h.kurzberichte.isEmpty)
        var test = try #require(Formübung(auf: b))
        test.wählen(1)
        test.prüfen()
        let noch = try speicher().laden()
        #expect(noch == h && Formübung(auf: b)?.wahl == nil)
        try speichern(.abgeben(antwort(f)))
        let bericht = h.bericht()
        #expect(bericht.contains("Übung zur Antwortform angefragt"))
        let datei = basis.appendingPathComponent("Lernreise/hase.json")
        let hülle = try JSONDecoder().decode(Hülle.self, from: Data(contentsOf: datei))
        let json = String(decoding: hülle.daten, as: UTF8.self)
        #expect(json.contains("formhilfeV1"))
        for inhalt in [text, test.frage, "Drei Hüte fehlen", "Puppen"] {
            #expect(!json.contains(inhalt) && !bericht.contains(inhalt))
        }
        let separat = try speicher("vogel").laden()
        #expect(separat.freiheft.blätter.isEmpty)
    }

    @Test func doppeltFremdesBlattUndKantonswechsel() throws {
        var h = Lernreise()
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 50) == true)
        let grund = h
        let fremd = h.freiheft.nächste(ziel, ort: .bern)
        #expect(h.anwenden(.freiversuchV1(fremd, .formhilfeV1), zeit: 50) == false)
        #expect(h == grund)
        try #require(h.anwenden(.freiversuchV1(id, .formhilfeV1), zeit: 51) == true)
        let gemerkt = h
        #expect(h.anwenden(.freiversuchV1(id, .formhilfeV1), zeit: 52) == false)
        #expect(h == gemerkt)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 53) == true)
        try #require(h.anwenden(.freiversuchV1(fremd, .beginnen), zeit: 54) == true)
        let a = try #require(h.freiheft.letztes(ziel, ort: .luzern))
        let b = try #require(h.freiheft.letztes(ziel, ort: .bern))
        #expect(a.formhilfe && !b.formhilfe && !a.fertig && !b.fertig)
        #expect(Formübung(auf: a)?.gilt(auf: b) == false)
    }

    @Test func angeforderterHinweisInAllenProfilenBisZurWiederaufnahme() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                var h = Lernreise()
                if h.kanton != ort || h.stufe != klasse {
                    try #require(h.anwenden(.profil(ort, klasse), zeit: 50) == true)
                }
                let fragen = Freifrage.alle.values.filter {
                    $0.klasse == klasse && ort.fächer(stufe: klasse).contains($0.fach)
                }.sorted { $0.id < $1.id }
                for f in fragen {
                    let id = h.freiheft.nächste(f.id, ort: ort)
                    for schritt: Freiheft.Schritt in [.beginnen, .formhinweisV1] {
                        try #require(h.anwenden(.freiversuchV1(id, schritt), zeit: 100) == true)
                    }
                    let offen = try #require(h.freiheft.letztes(f.id, ort: ort))
                    #expect(offen.abgaben.isEmpty && !offen.formhilfe && offen.formhinweis)
                    #expect(Formübung(auf: offen) == nil)
                    #expect(h.anwenden(.freiversuchV1(id, .formhinweisV1), zeit: 100) == false)
                    let schritt = Freiheft.Schritt.abgeben(try antwort(f))
                    try #require(h.anwenden(.freiversuchV1(id, schritt), zeit: 100) == true)
                    let b = try #require(h.freiheft.letztes(f.id, ort: ort))
                    let a = try #require(b.abgaben.first)
                    #expect(a.formhinweis && !a.formhilfe && !a.ohneHilfe && b.üben)
                    #expect(b.bericht.contains("Hinweis zur Antwortform angefragt"))
                    #expect(!b.bericht.contains("Übung zur Antwortform angefragt"))
                    anzahl += 1
                }
                let wege = try fragen.map { f in try #require(Tagesweg.finden(f.id, ort: ort)) }
                let ideen = h.tagesideen(wege, jetzt: 86500)
                #expect(ideen.count == fragen.count)
                for idee in ideen {
                    #expect(idee.grund.contains("Hinweis zur Antwortform") && idee.art == .einstieg)
                    #expect(idee.wiederaufnahme?.ab == 86500 && idee.wiederaufnahme?.fällig == true)
                    #expect(idee.wiederaufnahme?.grund.contains("Hinweis zur Antwortform") == true)
                }
                #expect(h.zielübersicht(kanton: ort, klasse: klasse).allSatisfy { $0.kurzOhneTipp == nil })
            }
        }
        #expect(anzahl == 285)
    }

    @Test func hinweisErstZurKorrekturUndSelbstvergleichOhneAbgabe() throws {
        var h = Lernreise()
        let id = h.freiheft.nächste(ziel, ort: .luzern)
        let f = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let falsch) = f.prüfen("5") else { throw Fehler.unbekannt }
        for s: Freiheft.Schritt in [.beginnen, .abgeben(falsch), .formhinweisV1, .abgeben(try antwort(f))] {
            try #require(h.anwenden(.freiversuchV1(id, s), zeit: 100) == true)
        }
        let b = try #require(h.freiheft.letztes(ziel, ort: .luzern))
        #expect(b.abgaben.map { $0.formhinweis } == [false, true])
        #expect(b.abgaben.map { $0.ohneHilfe } == [true, false])
        #expect(h.anwenden(.freiversuchV1(id, .formhinweisV1), zeit: 110) == false)
        for s: Freiheft.Schritt in [.formhinweisV1, .formhilfeV1] {
            var neu = Lernreise()
            for a: Freiheft.Schritt in [.beginnen, s, .vergleichen] {
                try #require(neu.anwenden(.freiversuchV1(id, a), zeit: 100) == true)
            }
            let blick = try #require(neu.zielübersicht(kanton: .luzern, klasse: 1).first { $0.id == ziel })
            let eintrag = try #require(blick.einträge.first { $0.id == "kurz" })
            #expect(eintrag.hilfen.contains(s == .formhinweisV1 ? "Hinweis zur Antwortform" : "Übung zur Antwortform"))
            #expect(blick.kurz?.abgaben.isEmpty == true && blick.kurzOhneTipp == nil)
        }
    }

    @Test func formhinweisNurAlsMarkeUndKeineAuswertungNachWortstamm() throws {
        let thema = try #require(Freifrage.finden("bne-1-nochmal-v1"))
        for wort in ["rot", "rote", "ROTER!", "roten"] {
            #expect(thema.prüfen(wort) == .offen)
            #expect(thema.eingabehinweis(wort)?.contains("Foto") == true)
        }
        for wort in ["grün oder rot", "nicht grün", "rotes Foto", "rot und blau"] {
            #expect(thema.prüfen(wort) == .offen)
            #expect(thema.eingabehinweis(wort)?.contains("Foto") != true)
        }
        let daten = try JSONEncoder().encode(Freiheft.Schritt.formhinweisV1)
        #expect(try JSONDecoder().decode(Freiheft.Schritt.self, from: daten) == .formhinweisV1)
        #expect(String(decoding: daten, as: UTF8.self) == "{\"formhinweisV1\":{}}")
    }
}
