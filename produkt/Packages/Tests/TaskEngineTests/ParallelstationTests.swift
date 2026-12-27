import Foundation
import Testing
@testable import TaskEngine

struct ParallelstationTests: Stationsprobe {
    @Test func lueckenloserAbgleichMitBeidenStufenregistern() throws {
        let neu = Lernstation.parallelangebote
        try #require(neu.count == 199)
        let alle = Reisefach.allCases.flatMap { Lernstation.liste($0) }
        let alt = Set(alle.filter { !$0.parallel }.map(\.code))
        var unterschiede = [Set<String>]()
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = Set(r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) })
            let fehlend = codes.subtracting(alt)
            try #require(fehlend.count == 187 && codes.count == 1281)
            unterschiede.append(fehlend)
            let imProfil = alle.filter { $0.passt(in: k) }
            #expect(imProfil.count == codes.count && Set(imProfil.map(\.code)) == codes)
            #expect(Set(neu.filter { $0.passt(in: k) }.map(\.code)) == fehlend)
            for c in fehlend {
                let s = try #require(r.zuordnung(c))
                #expect(s.parallel && !s.ergänzt && s.code == c)
                #expect(Lernstation.angebot(k, s.klasse, fach: s.fach).contains(s))
                let zyklus = s.klasse <= 2 ? 1 : 2
                let fund = r.aufbauten(fach: s.fach, zyklus: zyklus, nurLücken: false,
                                        suche: c, aktuell: true, nurParallel: true)
                let genau = fund.filter { z in r.plan.stufen(z, zyklus: zyklus).contains { z.verweis($0) == c } }
                try #require(genau.count == 1, "\(k) · \(c)")
                #expect(r.aufbauten(fach: s.fach, zyklus: nil, nurLücken: true,
                                    suche: c, aktuell: true, nurParallel: true).isEmpty)
                let früher = !r.plan.kennungen(c).isEmpty || !r.werkstätten(c).isEmpty ||
                             !r.anwendungen(c).isEmpty || r.labor(c) != nil
                try #require(früher, "\(c) · \(k)")
            }
            for s in neu where !s.passt(in: k) {
                #expect(r.zuordnung(s.code) == nil)
                #expect(!Lernstation.angebot(k, s.klasse, fach: s.fach).contains(s))
            }
        }
        try #require(unterschiede.count == 2)
        #expect(unterschiede[0].intersection(unterschiede[1]).count == 175)
        #expect(unterschiede[0].union(unterschiede[1]) == Set(neu.map(\.code)))
    }

    @Test func antwortformenUndAbweichendeZahlen() throws {
        let neu = Lernstation.parallelangebote
        try #require(neu.count == 199)
        #expect(neu.filter { $0.fach == .mathematik }.count == 37)
        #expect(neu.filter(\.zahlenfrage).count == 29)
        for s in neu {
            let richtig = try #require(s.lesen(s.antworten[s.richtig]))
            let fehler = try #require(s.lesen(s.antworten[1 - s.richtig]))
            if s.zahlenfrage {
                #expect(richtig == .zahl(.passend) && fehler == .zahl(.gegenwert))
                #expect(s.lesen("987654") == .zahl(.anderer))
            } else {
                #expect(richtig == .wort(s.richtig) && fehler == .wort(1 - s.richtig))
            }
            #expect(s.lesen("nicht " + s.antworten[s.richtig]) == nil)
            #expect(s.lesen(String(repeating: "x", count: 601)) == nil)
            for v in s.varianten ?? [] {
                #expect(s.lesen(v) == .umschreibung)
                #expect(s.lesen(v + " oder " + s.antworten[1 - s.richtig]) == nil)
            }
        }
    }

    @Test func praktischerWegBisZurWiederholungUndSelbsteinschaetzung() throws {
        var wege = 0
        for s in Lernstation.parallelangebote {
            for k in Reisekanton.allCases where s.passt(in: k) {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                let id = ID(s.code, k, 1)
                try vorbereiten(&h, id, s)
                try setze(&h, id, .hilfe(2), ok: false)
                for i in 1...3 {
                    try setze(&h, id, .hilfe(i))
                    let b = try #require(h.stationen.blatt(k, s.code))
                    if s.fach == .mathematik {
                        let sichtbar = [s.tipp, s.schritt, s.beispiel].prefix(i)
                        let text = [s.titel, s.ziel, s.wissen, s.auftrag] + sichtbar
                        #expect(b.mathematischerLesetext == text.joined(separator: " … "))
                    } else {
                        #expect(b.mathematischerLesetext == nil)
                        #expect(b.vorlesetext(.hilfe(i)) != nil || !b.teile(.hilfe(i)).isEmpty)
                    }
                }
                try setze(&h, id, .zurFrage)
                if s.fach == .mathematik {
                    try setze(&h, id, .vorlesen)
                    let b = try #require(h.stationen.blatt(k, s.code))
                    #expect(b.ton && b.mathematischerLesetext == [s.titel, s.frage].joined(separator: " … "))
                }
                let falsch = try #require(s.lesen(s.antworten[1 - s.richtig]))
                try setze(&h, id, .abgeben(falsch))
                let ergebnis = try #require(h.stationen.letzter(k, s.code))
                #expect(!ergebnis.passt && ergebnis.erklärung.contains(s.warum))
                #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == .fällig)
                let zwei = ID(s.code, k, 2)
                try vorbereiten(&h, zwei, s)
                try setze(&h, id, .zweiteÖffnen, ok: false)
                try setze(&h, zwei, .zurFrage)
                try setze(&h, zwei, .auswahl)
                let b = try #require(h.stationen.blatt(k, s.code))
                #expect(b.antworten == Array(s.antworten.reversed()))
                if s.fach == .mathematik {
                    let hörbar = [s.titel, s.frage] + b.antworten
                    #expect(b.mathematischerLesetext == hörbar.joined(separator: " … "))
                }
                try setze(&h, zwei, .abgeben(.wahl(1 - s.richtig)))
                try setze(&h, zwei, .zweiteAngabe(.üben), ok: false)
                try setze(&h, zwei, .zweiteÖffnen)
                try setze(&h, zwei, .zweiteAngabe(.üben))
                #expect(h.stationen.nächsterSchritt(zwei)?.weg == .ersterSchritt)
                #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == .fällig)
                #expect(h.stationen.belege.map(\.passt) == [false, true])
                #expect(h.verlauf.isEmpty)
                wege += 1
            }
        }
        #expect(wege == 374)
    }

    @Test func nachschlagenInBeidenSprachfolgenUndImSachregister() throws {
        for k in Reisekanton.allCases {
            let suche = Lernsuche(kanton: k, stufe: 6)
            var paare = 0
            for s in Lernstation.parallelangebote {
                if let wort = s.wort, let sinn = s.sinn {
                    let hier = s.kanton == k
                    #expect(suche.sprachkarten(wort).contains(s) == hier, "\(s.code) · \(wort)")
                    #expect(suche.sprachkarten(sinn).contains(s) == hier, "\(s.code) · \(sinn)")
                    #expect(Sprachjournal.vorrat(k, 6, s.fach).contains(s) == hier)
                    if hier { paare += 1 }
                } else if let begriff = s.begriff {
                    #expect(suche.sachbegriffe("Was bedeutet " + begriff + "?").contains(s), "\(s.code) · \(begriff)")
                }
            }
            #expect(paare == 12)
        }
    }
}
