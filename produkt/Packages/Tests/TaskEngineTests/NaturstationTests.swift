import Foundation
import Testing
@testable import TaskEngine

struct NaturstationTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private func setzen(_ h: inout Lernreise, _ id: ID, _ schritt: Schritt, _ erlaubt: Bool = true) throws {
        let alt = h
        let ok = h.anwenden(.stationV1(id, schritt), zeit: 100)
        try #require(ok == erlaubt, "\(id.code), \(schritt)")
        if !erlaubt { #expect(h == alt) }
    }

    @Test func genauDieFehlendenStufenMitKantonZyklusUndStrang() throws {
        let alle = Lernstation.natur
        try #require(alle.count == 304 && Set(alle.map(\.code)).count == alle.count)
        #expect(Set(alle.map(\.bereich)).count == 12)
        #expect(Set(alle.map(\.titel)).count == alle.count)
        #expect(Set(alle.compactMap(\.befund)).count == alle.count)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let vorher = Set(codes.filter(r.ohneSprachbezug))
            let offen = Set(codes.filter(r.ohneForschungsbezug))
            #expect(offen.count == 355 && offen.isSubset(of: vorher))
            #expect(vorher.subtracting(offen) == Set(alle.map(\.code)))
            #expect(Set(codes.filter { $0.hasPrefix("NMG.") }).count == 351)
            #expect(offen.allSatisfy { !$0.hasPrefix("NMG.") })
            #expect(r.aufbauten(fach: .nmg, zyklus: nil, nurLücken: true, mitForschung: true).isEmpty)
            for kls in 1...6 {
                let liste = Lernstation.angebot(k, kls, fach: .nmg)
                let zusatz = Lernstation.weitere.filter { $0.fach == .nmg && $0.klasse == kls }
                #expect(liste == alle.filter { $0.klasse == kls } + zusatz)
                #expect(Set(liste.map(\.bereich)).count == 12)
            }
            for s in alle {
                try #require(r.mitForschung(s.code) == s)
                let z = s.klasse < 3 ? 1 : 2
                let fund = r.aufbauten(fach: .nmg, zyklus: z, nurLücken: false, suche: s.titel, mitForschung: true)
                let passend = fund.filter { zeile in
                    r.plan.stufen(zeile, zyklus: z).contains { zeile.verweis($0) == s.code }
                }
                #expect(passend.count == 1)
                let zeile = try #require(passend.first)
                #expect(zeile.code == s.aufbau)
                #expect(zeile.url.hasPrefix(k == .bern ? "https://be.lehrplan.ch/" : "https://lu.lehrplan.ch/"))
                #expect(zeile.ausgabe == (k == .bern ? "2016-06-23" : "2016-02-29"))
                #expect(s.strang == zeile.code + "." + (zeile.strang ?? ""))
            }
        }
    }

    @Test func alleAuftraegeMitVerdecktemBefundUndBeidenAntwortfolgen() throws {
        try #require(Lernstation.natur.count == 304)
        for s in Lernstation.natur {
            for k in Reisekanton.allCases {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                for nr in 1...2 {
                    let id = ID(s.code, k, nr)
                    let token = UUID()
                    try setzen(&h, id, .öffnen, false)
                    try setzen(&h, id, .forschen(token))
                    try setzen(&h, id, .forschen(UUID()), false)
                    let b = try #require(h.stationen.blatt(k, s.code))
                    #expect(b.forschungsID == token)
                    #expect(b.vorlesetext(.vorlage) == s.impuls)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.befund ?? "") == false)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.vorwissen ?? "") == true)
                    #expect(b.vorlesetext(.befund) == nil && b.vorlesetext(.hilfe(1)) == nil)
                    try setzen(&h, id, .anfragen(.befund), false)
                    try setzen(&h, id, .hilfe(1), false)
                    try setzen(&h, id, .einschätzen(.passt), false)
                    try setzen(&h, id, .zurFrage, false)
                    try setzen(&h, id, .anfragen(.vorlage))
                    try setzen(&h, id, .aufdecken(nr == 1 ? .notiz : .ohneText))
                    try setzen(&h, id, .aufdecken(.ausgelassen), false)
                    try setzen(&h, id, .rückmeldung(1, .gestartet), false)
                    try setzen(&h, id, .anfragen(.befund))
                    try setzen(&h, id, .rückmeldung(2, .gestartet))
                    try setzen(&h, id, .einschätzen(nr == 1 ? .passt : .ändern))
                    try setzen(&h, id, .einschätzen(.offen), false)
                    if nr == 2 { for i in 1...3 { try setzen(&h, id, .hilfe(i)) } }
                    let auf = try #require(h.stationen.blatt(k, s.code))
                    #expect(auf.hilfenBeimVergleich == 0)
                    #expect(auf.vorlesetext(.befund)?.contains(s.befund ?? "") == true)
                    try setzen(&h, id, .zurFrage)
                    try setzen(&h, id, .anfragen(.befund), false)
                    try setzen(&h, id, .abgeben(.zahl(.passend)), false)
                    let kurz = try #require(s.varianten)
                    try #require(!kurz.isEmpty)
                    for text in kurz {
                        let treffer = try #require(s.lesen(text))
                        #expect(treffer == .umschreibung)
                        #expect(s.lesen("nicht " + text + " oder doch") == nil)
                        #expect(s.lesen(text + " oder " + s.antworten[1 - s.richtig]) == nil)
                        var w = h
                        try setzen(&w, id, .abgeben(treffer))
                        #expect(w.stationen.belege.last?.passt == true)
                    }
                    try setzen(&h, id, .abgeben(.wahl(0)), false)
                    #expect(s.lesen("Anderer Erklärungsversuch aus der Klasse") == nil)
                    for i in 0...1 {
                        var frei = h
                        let wert = try #require(s.lesen(s.antworten[i]))
                        try setzen(&frei, id, .abgeben(wert))
                        #expect(frei.stationen.belege.last?.passt == (i == s.richtig))
                    }
                    try setzen(&h, id, .auswahl)
                    try setzen(&h, id, .abgeben(.umschreibung), false)
                    let wahl = try #require(h.stationen.blatt(k, s.code))
                    for i in 0...1 {
                        let index = nr == 1 ? i : 1 - i
                        #expect(wahl.vorlesetext(.antwort(i)) == s.antworten[index])
                        var w = h
                        try setzen(&w, id, .abgeben(.wahl(i)))
                        #expect(w.stationen.belege.last?.passt == (index == s.richtig))
                    }
                    try setzen(&h, id, .abgeben(.wahl(nr == 1 ? s.richtig : 1 - s.richtig)))
                    let beleg = try #require(h.stationen.belege.last)
                    #expect(beleg.passt && beleg.bericht.contains(s.grenze))
                    #expect(beleg.bericht.contains("Beobachtung und Auftrag · Ton gestartet"))
                    #expect(beleg.blatt.vergleich == (nr == 1 ? .passt : .ändern))
                    #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == (nr == 1 ? .warten(259_300) : .fällig))
                    if let nächster = h.stationen.nachbar(beleg) { #expect(nächster.strang == s.strang) }
                }
            }
        }
    }

    @Test func ohneErsteIdeeUndMitSpaeterHilfeKeineErfundeneBestaetigung() throws {
        let s = try #require(Lernstation.finden("NMG.1.1.a"))
        var h = Lernreise()
        _ = h.anwenden(.profil(.luzern, s.klasse))
        let id = ID(s.code, .luzern, 1)
        try setzen(&h, id, .forschen(UUID()))
        try setzen(&h, id, .aufdecken(.ausgelassen))
        try setzen(&h, id, .einschätzen(.passt), false)
        try setzen(&h, id, .einschätzen(.ändern), false)
        for i in 1...3 { try setzen(&h, id, .hilfe(i)) }
        try setzen(&h, id, .einschätzen(.offen))
        try setzen(&h, id, .zurFrage)
        try setzen(&h, id, .abgeben(.wort(1 - s.richtig)))
        #expect(h.stationen.belege.last?.passt == false)
        #expect(h.bericht().contains("Zuvor geöffnete Hilfen · 3"))
        #expect(h.bericht().contains("übersprungen"))
    }

    @Test func sachfragenMitGanzerAntwortUndOhneGeratenesSchluesselwort() throws {
        let s = try #require(Lernstation.finden("NMG.1.1.a"))
        #expect(s.lesen("  dEr   HUT.  ") == .umschreibung)
        #expect(s.lesen("DER HUT UNTERSCHEIDET SIE") == .wort(s.richtig))
        #expect(s.lesen("das malen unterscheidet sie") == .wort(1 - s.richtig))
        for rest in ["Der Hut?", "Der Hut..", "Eher nicht der Hut", "Der Hut und das Malen", "Hut oder Malen",
                     "der Hüt", "Hut 23", String(repeating: " ", count: 600) + "Hut"] {
            #expect(s.lesen(rest) == nil)
        }
    }

    @Test func nachschlagenNurVonBekanntenBegriffenUndOhneFreitextreste() throws {
        for k in Reisekanton.allCases {
            let suche = Lernsuche(kanton: k, stufe: 1)
            let merkmale = suche.sachbegriffe("Was ist ein Merkmal?")
            #expect(merkmale.contains { $0.code == "NMG.1.1.a" })
            #expect(merkmale.contains { $0.code == "NMG.8.1.a" })
            #expect(merkmale.first?.klasse == 1)
            let gefunden = suche.nachschlagen("Was ist ein Merkmal?")
            #expect(gefunden.sachwissen == merkmale && gefunden.sprache.isEmpty)
            for roh in ["Merkmal und Wohnort", "Merkmal 123456", "Merkmal @ test", "Merkmal Angst",
                        "Was ist ein Merkmal vielleicht?", "Nicht ein Merkmal", ""] {
                #expect(suche.sachbegriffe(roh).isEmpty)
                let fund = suche.nachschlagen(roh)
                #expect(fund.sachwissen.isEmpty && fund.sprache.isEmpty)
            }
        }
    }
}
