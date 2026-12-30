import Foundation
import Testing
@testable import TaskEngine

struct StationspauseTests: Stationsprobe {
    private func wechseln(_ h: inout Lernreise, _ ort: Reisekanton, _ klasse: Int) throws {
        if h.kanton == ort && h.stufe == klasse { return }
        let ok = h.anwenden(.profil(ort, klasse), zeit: 100)
        try #require(ok)
    }

    private func einzigeStelle(_ h: Lernreise, _ weg: Weiterstelle.Weg, _ titel: String) throws -> Weiterstelle {
        let liste = h.weiterlernen
        try #require(liste.count == 1, "\(weg)")
        let stelle = liste[0]
        #expect(stelle.kanton == h.kanton && stelle.klasse == h.stufe)
        #expect(stelle.weg == weg)
        #expect(stelle.titel.contains(titel))
        #expect(!stelle.hinweis.isEmpty && !stelle.id.isEmpty)
        return stelle
    }

    @Test func alleStationenVomAuftragBisZurZweitenAufgabe() throws {
        var insgesamt = Set<String>()
        var kontrollen = 0
        for ort in Reisekanton.allCases {
            var gesehen = Set<String>()
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(ort, klasse, fach: fach) {
                        let einmal = gesehen.insert(s.code).inserted
                        try #require(einmal && s.klasse == klasse && s.fach == fach && s.passt(in: ort))
                        var h = Lernreise()
                        try wechseln(&h, ort, klasse)
                        let id = ID(s.code, ort, 1)
                        let weg = Weiterstelle.Weg.station(id, fach)
                        // Auch Forschungsnotiz, Werkspur, Sportplan und Klangraster
                        // gelangen über ihre regulären Schritte zur Kontrollfrage.
                        try vorbereiten(&h, id, s)
                        let auftrag = try einzigeStelle(h, weg, s.titel)
                        #expect(h.stationen.fortsetzungsziel(ort, s.code) == id)
                        try setze(&h, id, .hilfe(1))
                        let hilfe = try einzigeStelle(h, weg, s.titel)
                        #expect(hilfe.hinweis != auftrag.hinweis)
                        try setze(&h, id, .zurFrage)
                        try setze(&h, id, .auswahl)
                        let frage = try einzigeStelle(h, weg, s.titel)
                        #expect(frage.hinweis != hilfe.hinweis)
                        #expect(h.stationen.belege.isEmpty)
                        try setze(&h, id, .abgeben(.wahl(s.richtig)))
                        #expect(h.weiterlernen.isEmpty)
                        #expect(h.stationen.fortsetzungsziel(ort, s.code) == nil)
                        try setze(&h, id, .zweiteÖffnen)
                        #expect(h.stationen.fortsetzungsziel(ort, s.code) == id)
                        let vergleich = try einzigeStelle(h, weg, s.titel)
                        #expect(vergleich.hinweis != frage.hinweis)

                        var neu = h
                        try setze(&h, id, .zweiteAngabe(.unsicher))
                        #expect(h.weiterlernen.isEmpty)
                        #expect(h.stationen.fortsetzungsziel(ort, s.code) == nil)
                        #expect(h.stationen.belege.count == 1 && h.verlauf.isEmpty)
                        // Ein neuer Versuch sperrt die zuvor offene Einschätzung.
                        let zweite = ID(s.code, ort, 2)
                        try setze(&neu, zweite, s.forschen ? .forschen(UUID()) : .öffnen)
                        let wieder = try einzigeStelle(neu, .station(zweite, fach), s.titel)
                        #expect(wieder.id != vergleich.id)
                        try setze(&neu, id, .zweiteAngabe(.passt), ok: false)
                        #expect(neu.weiterlernen == [wieder])
                        #expect(neu.stationen.belege.first?.zweite == .verglichen)
                        #expect(neu.stationen.fortsetzungsziel(ort, s.code) == zweite)
                        kontrollen += 1
                    }
                }
            }
            #expect(gesehen.count == 1281)
            insgesamt.formUnion(gesehen)
        }
        #expect(insgesamt.count == 1405)
        #expect(kontrollen == 2562)
        print("STATIONSZIEL-V1", insgesamt.count, kontrollen, kontrollen * 5)
    }

    @Test func alleMedienauftraegeBleibenJeKantonUndVersuchGetrennt() throws {
        try #require(Medienauftrag.alle.count == 21)
        for a in Medienauftrag.alle {
            var h = Lernreise()
            func labor(_ nummer: Int, _ schritt: Laborjournal.Schritt, _ zeit: Int64) throws {
                let ok = h.anwenden(.medienlaborV1(a.id, nummer, schritt), zeit: zeit)
                try #require(ok, "\(a.id) · \(nummer) · \(schritt)")
            }
            var stellen = [Reisekanton: Weiterstelle]()
            for ort in Reisekanton.allCases {
                try wechseln(&h, ort, a.klasse)
                #expect(h.weiterlernen.isEmpty)
                #expect(Medienauftrag.angebot(ort, a.klasse).contains(a))
                try labor(1, .öffnen, 130)
                let vor = try einzigeStelle(h, .labor(a.id, 1), a.titel)
                try labor(1, ort == .luzern ? .tipp : .beispiel, 90)
                let nach = try einzigeStelle(h, .labor(a.id, 1), a.titel)
                #expect(nach.hinweis != vor.hinweis)
                stellen[ort] = nach
                try wechseln(&h, ort, a.klasse % 6 + 1)
                #expect(h.weiterlernen.isEmpty)
            }
            #expect(stellen[.bern]?.id != stellen[.luzern]?.id)
            for ort in Reisekanton.allCases {
                try wechseln(&h, ort, a.klasse)
                let alt = try #require(stellen[ort])
                #expect(h.weiterlernen == [alt])
                try labor(1, .bestätigen(a.richtig), 88)
                #expect(h.weiterlernen.isEmpty)
                try labor(2, .öffnen, 80)
                let neu = try einzigeStelle(h, .labor(a.id, 2), a.titel)
                #expect(neu.id != alt.id)
                try labor(2, .bestätigen(1 - a.richtig), 80)
                #expect(h.weiterlernen.isEmpty)
                let belege = h.laborjournal.belege.filter { $0.blatt.ort == ort }
                #expect(belege.map(\.blatt.nummer) == [1, 2])
                #expect(belege.map(\.passt) == [true, true])
            }
        }
    }

    @Test func langeListeFolgtDemJournalAuchNachUhrsprungUndWiedergabe() throws {
        var h = Lernreise()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                try wechseln(&h, ort, klasse)
                let themen = ort.fächer(stufe: klasse).flatMap { Lernstation.angebot(ort, klasse, fach: $0) }
                var wege = [Weiterstelle.Weg]()
                for s in themen {
                    let id = ID(s.code, ort, 1)
                    let start: Schritt = s.forschen ? .forschen(UUID()) : .öffnen
                    let ok = h.anwenden(.stationV1(id, start), zeit: 100)
                    try #require(ok)
                    wege.append(.station(id, s.fach))
                }
                for a in Medienauftrag.angebot(ort, klasse) {
                    let ok = h.anwenden(.medienlaborV1(a.id, 1, .öffnen), zeit: 99)
                    try #require(ok)
                    wege.append(.labor(a.id, 1))
                }
                let vorher = h.weiterlernen
                #expect(vorher.map(\.weg) == Array(wege.reversed()))
                #expect(Set(vorher.map(\.id)).count == wege.count)
                let i = try #require(themen.firstIndex { $0.fach == .mathematik })
                let id = ID(themen[i].code, ort, 1)
                let ok = h.anwenden(.stationV1(id, .hilfe(1)), zeit: 0)
                try #require(ok)
                let zuletzt = wege.remove(at: i)
                wege.append(zuletzt)
                #expect(h.weiterlernen.map(\.weg) == Array(wege.reversed()))
            }
        }
        var neu = Lernreise()
        for schritt in h.schritte {
            let ok = neu.anwenden(schritt.aktion, zeit: schritt.zeit)
            try #require(ok)
        }
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                try wechseln(&neu, ort, klasse)
                try wechseln(&h, ort, klasse)
                #expect(neu.weiterlernen == h.weiterlernen)
                #expect(neu.weiterlernen.allSatisfy { $0.kanton == ort && $0.klasse == klasse })
            }
        }
    }
}
