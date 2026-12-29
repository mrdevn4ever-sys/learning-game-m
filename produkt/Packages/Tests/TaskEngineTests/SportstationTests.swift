import Foundation
import Testing
@testable import TaskEngine

struct SportstationTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private func tun(_ h: inout Lernreise, _ id: ID, _ aktion: Schritt, erlaubt: Bool = true) throws {
        let alt = h
        let ok = h.anwenden(.stationV1(id, aktion), zeit: 100)
        try #require(ok == erlaubt, "\(id.code) · \(aktion)")
        if !erlaubt { #expect(h == alt) }
    }

    @Test func zweiProfileMitAllenStrangkennungenUndPassenderKlasse() throws {
        let neu = Lernstation.bewegung
        try #require(neu.count == 150 && Set(neu.map(\.code)).count == 150)
        #expect(Set(neu.map(\.bereich)).count == 6)
        #expect(Set(neu.map(\.auftrag)).count == 150)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let bisNatur = Set(codes.filter(r.ohneForschungsbezug))
            let jetzt = Set(codes.filter(r.ohneSportbezug))
            #expect(jetzt.count == 205 && jetzt.isSubset(of: bisNatur))
            #expect(bisNatur.subtracting(jetzt) == Set(neu.map(\.code)))
            #expect(Set(codes.filter { $0.hasPrefix("BS.") }).count == 166)
            #expect(jetzt.allSatisfy { !$0.hasPrefix("BS.") })
            #expect(r.aufbauten(fach: .sport, zyklus: nil, nurLücken: true, aktuell: true).isEmpty)
            for klasse in 1...6 {
                let liste = Lernstation.angebot(k, klasse, fach: .sport)
                let zusatz = Lernstation.weitere.filter { $0.fach == .sport && $0.klasse == klasse }
                #expect(liste == neu.filter { $0.klasse == klasse } + zusatz)
                #expect(Set(liste.map(\.bereich)).count == 6)
            }
            for s in neu {
                try #require(r.zuordnung(s.code) == s && r.mitForschung(s.code) == nil)
                let zyklus = s.klasse < 3 ? 1 : 2
                let treffer = r.aufbauten(fach: .sport, zyklus: zyklus, nurLücken: false, suche: s.titel, aktuell: true)
                let fund = treffer.filter { z in
                    r.plan.stufen(z, zyklus: zyklus).contains { z.verweis($0) == s.code }
                }
                try #require(fund.count == 1)
                let z = fund[0]
                #expect(z.code == s.aufbau && s.strang == z.code + "." + (z.strang ?? ""))
                let ort = k == .luzern ? "LU" : "BE"
                #expect(z.url == "https://\(ort.lowercased()).lehrplan.ch/container/\(ort)_DE_Fachbereich_BS.pdf")
                #expect(z.ausgabe == (k == .luzern ? "2016-02-29" : "2016-06-23"))
                if s.code.hasPrefix("BS.6.") { #expect(s.planhinweis.contains("Aufsicht")) }
            }
        }
    }

    @Test func alleSechsAnordnungenEindeutigUndUnabhaengigVonDerAnzeige() throws {
        let reihen = [[0,1,2], [1,0,2], [0,2,1], [1,2,0], [2,0,1], [2,1,0]]
        try #require(Lernstation.bewegung.count == 150)
        for s in Lernstation.bewegung {
            let folge = try #require(s.folge)
            var angebote = Set<[String]>()
            for nr in 1...6 {
                let start = try #require(Bewegungsfolge(s, versuch: nr))
                angebote.insert(start.angebot)
                for r in reihen {
                    var plan = start
                    let erwartet = r.map { start.angebot[$0] }
                    for i in r { _ = plan.anwenden(.legen(i), hilfen: 0) }
                    _ = plan.anwenden(.prüfen, hilfen: nr % 4)
                    let vergleich = try #require(plan.erster)
                    #expect(vergleich.karten == erwartet)
                    #expect(vergleich.abweichung == (0..<3).first { erwartet[$0] != folge[$0] })
                    #expect(vergleich.passt == (erwartet == folge))
                    #expect(vergleich.hilfen == nr % 4 && !plan.ausführungBeobachtet)
                    if !vergleich.passt {
                        _ = plan.anwenden(.verbessern, hilfen: 3)
                        #expect(plan.entwurf == Array(folge.prefix(vergleich.abweichung ?? 0)))
                        for text in folge.dropFirst(plan.entwurf.count) {
                            let i = try #require(plan.angebot.firstIndex(of: text))
                            _ = plan.anwenden(.legen(i), hilfen: 3)
                        }
                        _ = plan.anwenden(.prüfen, hilfen: 3)
                        #expect(plan.letzter?.passt == true && plan.anzahl == 2)
                        #expect(plan.erster == vergleich && plan.wiederholen)
                    }
                }
            }
            #expect(angebote.count == 6)
        }
    }

    @Test func alleKontrollfragenMitUndOhnePlanUndSelbstangabe() throws {
        try #require(Lernstation.bewegung.count == 150)
        for s in Lernstation.bewegung {
            for k in Reisekanton.allCases {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                for nr in 1...2 {
                    let id = ID(s.code, k, nr)
                    try tun(&h, id, .forschen(UUID()), erlaubt: false)
                    try tun(&h, id, .öffnen)
                    let b = try #require(h.stationen.blatt(k, s.code))
                    let plan = try #require(b.plan)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.planhinweis) == true)
                    #expect(b.vorlesetext(.auftrag)?.contains("Ordne die drei Karten") == true)
                    #expect(b.vorlesetext(.plan) == nil)
                    try tun(&h, id, .zurFrage, erlaubt: false)
                    try tun(&h, id, .planen(.prüfen), erlaubt: false)
                    try tun(&h, id, .anfragen(.plan), erlaubt: false)
                    try tun(&h, id, .anfragen(.karte(Int.max)), erlaubt: false)
                    try tun(&h, id, .planen(.legen(-1)), erlaubt: false)
                    try tun(&h, id, .planen(.legen(3)), erlaubt: false)
                    if nr == 1 {
                        let schritte = try #require(s.folge)
                        for text in schritte {
                            let i = try #require(plan.angebot.firstIndex(of: text))
                            #expect(b.vorlesetext(.karte(i)) == text)
                            try tun(&h, id, .planen(.legen(i)))
                            try tun(&h, id, .planen(.legen(i)), erlaubt: false)
                        }
                        try tun(&h, id, .anfragen(.plan))
                        try tun(&h, id, .rückmeldung(1, .gestartet))
                        try tun(&h, id, .planen(.prüfen))
                        try tun(&h, id, .planen(.verbessern), erlaubt: false)
                        try tun(&h, id, .planen(.angeben(.begleitet)))
                    } else {
                        try tun(&h, id, .planen(.auslassen))
                        try tun(&h, id, .planen(.legen(0)), erlaubt: false)
                        let neu = try #require(h.stationen.blatt(k, s.code))
                        let text = try #require(neu.vorlesetext(.plan))
                        #expect(text == neu.plan?.rückmeldung && neu.plan?.gelegt.isEmpty == true)
                        try tun(&h, id, .anfragen(.plan))
                        try tun(&h, id, .rückmeldung(1, .gestartet))
                    }
                    try tun(&h, id, .zurFrage)
                    try tun(&h, id, .anfragen(.plan), erlaubt: false)
                    try tun(&h, id, .anfragen(.karte(0)), erlaubt: false)
                    try tun(&h, id, .planen(.angeben(.vorgestellt)), erlaubt: false)
                    #expect(s.lesen("Vielleicht oder doch anders") == nil)
                    let varianten = try #require(s.varianten)
                    for text in varianten {
                        let e = try #require(s.lesen(text))
                        #expect(e == .umschreibung)
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == true)
                        #expect(s.lesen(text + " oder " + s.antworten[1 - s.richtig]) == nil)
                    }
                    for i in 0...1 {
                        let e = try #require(s.lesen(s.antworten[i]))
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == (i == s.richtig))
                    }
                    try tun(&h, id, .auswahl)
                    try tun(&h, id, .abgeben(.umschreibung), erlaubt: false)
                    for i in 0...1 {
                        var test = h
                        try tun(&test, id, .abgeben(.wahl(i)))
                        #expect(test.stationen.belege.last?.passt == ((nr == 1 ? i : 1 - i) == s.richtig))
                    }
                    try tun(&h, id, .abgeben(.wahl(nr == 1 ? s.richtig : 1 - s.richtig)))
                    let beleg = try #require(h.stationen.belege.last)
                    #expect(beleg.passt && beleg.bericht.contains(s.grenze))
                    #expect(beleg.bericht.contains("Bewegung wurde nicht beobachtet"))
                    #expect(beleg.bericht.contains(nr == 1 ? "Eigene Angabe" : "Keine Angabe"))
                    #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == (nr == 1 ? .warten(259_300) : .fällig))
                }
            }
        }
    }
}
