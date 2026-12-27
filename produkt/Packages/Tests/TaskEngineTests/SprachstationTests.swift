import Foundation
import Testing
@testable import TaskEngine

struct SprachstationTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    @Test func alleVierProfileMitGenauerDifferenzZumBisherigenRegister() throws {
        let alle = Lernstation.fremd
        try #require(alle.count == 201)
        #expect(Set(alle.map(\.titel)).count == alle.count)
        #expect(Set(alle.compactMap(\.impuls)).count == alle.count)
        for ort in Reisekanton.allCases {
            let register = try #require(Werkstattregister(ort))
            let codes = register.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let vorher = Set(codes.filter(register.ohneLernangebot))
            let lücken = Set(codes.filter(register.ohneSprachbezug))
            let neu = alle.filter { $0.kanton == ort }
            #expect(neu.count == (ort == .luzern ? 101 : 100))
            #expect(vorher.subtracting(lücken) == Set(neu.map(\.code)))
            #expect(lücken.isSubset(of: vorher) && lücken.count == 659)
            #expect(lücken.filter { $0.hasPrefix("FS") }.isEmpty)
            for fach in [Reisefach.englisch, .franzoesisch] {
                let hier = neu.filter { $0.fach == fach }
                #expect(Set(hier.map(\.bereich)).count == 6)
                for klasse in 1...6 {
                    let liste = Lernstation.angebot(ort, klasse, fach: fach)
                    let erlaubt = ort.fächer(stufe: klasse).contains(fach)
                    #expect(liste.isEmpty != erlaubt)
                    let neuHier = Lernstation.weitere.filter { $0.kanton == ort && $0.fach == fach }
                    #expect(liste == (hier + neuHier).filter { $0.klasse == klasse })
                    let vorrat = Sprachjournal.vorrat(ort, klasse, fach)
                    #expect(vorrat == (hier + neuHier).filter { $0.klasse <= klasse })
                }
            }
            for s in alle {
                if s.kanton != ort {
                    #expect(register.mitSprachstation(s.code) == nil)
                    continue
                }
                #expect(register.mitSprachstation(s.code) == s)
                let suche = register.aufbauten(fach: s.fach, zyklus: 2, nurLücken: false, suche: s.titel, mitSprachen: true)
                #expect(suche.contains { $0.code == s.aufbau })
                let offen = register.aufbauten(fach: s.fach, zyklus: 2, nurLücken: true, suche: s.code, mitSprachen: true)
                #expect(offen.isEmpty)
            }
        }
    }

    private func schritt(_ heft: inout Lernreise, _ id: ID, _ s: Schritt, _ erwartet: Bool = true) throws {
        let ok = heft.anwenden(.stationV1(id, s), zeit: 100)
        try #require(ok == erwartet)
    }

    @Test func jedeFrageMitPersonenwechselWortlautVariantenUndBeidenAnordnungen() throws {
        try #require(!Lernstation.fremd.isEmpty)
        for s in Lernstation.fremd {
            let ort = try #require(s.kanton)
            let anders: Reisekanton = ort == .luzern ? .bern : .luzern
            var heft = Lernreise()
            heft.anwenden(.profil(anders, s.klasse))
            try schritt(&heft, ID(s.code, anders, 1), .öffnen, false)
            heft.anwenden(.profil(ort, s.klasse), zeit: 100)
            for nr in 1...2 {
                let id = ID(s.code, ort, nr)
                try schritt(&heft, id, .öffnen)
                try schritt(&heft, id, .material, false)
                try schritt(&heft, id, .anfragen(.wort), false)
                try schritt(&heft, id, .anfragen(.vorlage))
                try schritt(&heft, id, .rückmeldung(2, .gestartet), false)
                try schritt(&heft, id, .rückmeldung(1, nr == 1 ? .gestartet : .keineStimme))
                if nr == 2 {
                    try schritt(&heft, id, .lesefassung, s.hörtext)
                    try schritt(&heft, id, .worthilfe)
                    try schritt(&heft, id, .worthilfe, false)
                    try schritt(&heft, id, .anfragen(.wort))
                    try schritt(&heft, id, .rückmeldung(2, .ausfall))
                    for i in 1...3 { try schritt(&heft, id, .hilfe(i)) }
                }
                let start = try #require(heft.stationen.blatt(ort, s.code))
                #expect(start.passage(.vorlage)?.fach == s.fach)
                #expect(start.passage(.wort)?.text == (nr == 2 ? s.wort : nil))
                #expect(start.passage(.frage) == nil)
                try teile(start, .auftrag)
                if nr == 2 {
                    for i in 1...3 { try teile(start, .hilfe(i)) }
                }
                try schritt(&heft, id, .zurFrage)
                let frage = try #require(heft.stationen.blatt(ort, s.code))
                try teile(frage, .frage)
                #expect(frage.passage(.vorlage) == nil && frage.passage(.wort) == nil)
                #expect(frage.passage(.antwort(0)) == nil)
                try schritt(&heft, id, .abgeben(.zahl(.passend)), false)
                #expect(s.lesen("nicht " + s.antworten[s.richtig] + " xyz") == nil)
                for i in 0...1 {
                    var v = heft
                    let e = try #require(s.lesen(" " + s.antworten[i] + "\n"))
                    #expect(e == .wort(i))
                    try schritt(&v, id, .abgeben(e))
                    #expect(v.stationen.belege.last?.passt == (i == s.richtig))
                }
                let varianten = try #require(s.varianten)
                for variante in varianten {
                    let e = try #require(s.lesen(variante))
                    #expect(e == .umschreibung)
                    var v = heft
                    try schritt(&v, id, .abgeben(e))
                    #expect(v.stationen.belege.last?.passt == true)
                }
                if varianten.isEmpty { try schritt(&heft, id, .abgeben(.umschreibung), false) }
                try schritt(&heft, id, .auswahl)
                try schritt(&heft, id, .abgeben(.umschreibung), false)
                let wahl = try #require(heft.stationen.blatt(ort, s.code))
                for i in 0...1 {
                    let index = nr == 1 ? i : 1 - i
                    #expect(wahl.passage(.antwort(i))?.fach == (s.zielsprache == true ? s.fach : .deutsch))
                    #expect(wahl.vorlesetext(.antwort(i)) == s.antworten[index])
                    var v = heft
                    try schritt(&v, id, .abgeben(.wahl(i)))
                    #expect(v.stationen.belege.last?.passt == (index == s.richtig))
                }
                try schritt(&heft, id, .abgeben(.wahl(nr == 1 ? s.richtig : 1 - s.richtig)))
                let beleg = try #require(heft.stationen.belege.last)
                #expect(beleg.blatt.lesefassung == (s.hörtext && nr == 2))
                #expect(beleg.bericht.contains("Wortkarte im Auftrag geöffnet.") == (nr == 2))
                #expect(beleg.bericht.contains("Textvorlage · Ton gestartet") == (nr == 1))
                #expect(beleg.bericht.contains(s.grenze))
                #expect(heft.stationen.stand(ort, s.code, jetzt: 86_500) == (nr == 1 ? .warten(259_300) : .fällig))
            }
        }
    }

    private func teile(_ b: Stationsjournal.Blatt, _ p: Stationsstimme.Passage) throws {
        let teile = b.teile(p)
        #expect((b.passage(p.ziel) != nil) == teile.isEmpty)
        #expect(b.passage(.abschnitt(p, -1)) == nil)
        #expect(b.passage(.abschnitt(p, teile.count)) == nil)
        for (i, teil) in teile.enumerated() {
            #expect(b.passage(.abschnitt(p, i)) == teil)
            #expect(!teil.text.contains("«") && !teil.text.contains("»"))
        }
    }

    @Test func fragehilfeMitWortbelegUndOhneVermischungOderResttext() throws {
        let lu = Lernsuche(kanton: .luzern, stufe: 3)
        let be = Lernsuche(kanton: .bern, stufe: 3)
        #expect(lu.sprachkarten("Was bedeutet touch?").first?.sinn == "berühren")
        #expect(lu.sprachkarten("Wie sagt man berühren auf Englisch?").first?.wort == "touch")
        #expect(lu.sprachkarten("Was bedeutet un balai?").isEmpty)
        #expect(be.sprachkarten("Was bedeutet un balai?").first?.wort == "un balai")
        #expect(be.sprachkarten("touch").isEmpty)
        #expect(Lernsuche(kanton: .bern, stufe: 2).sprachkarten("un balai").isEmpty)
        for roh in ["Was bedeutet touch nicht?", "touch und meine Adresse", "touch @test", "Angst touch",
                    "Wie heisst berühren auf Französisch?", "Was bedeutet touch 99999999?", "Was bedeutet touch heute?"] {
            #expect(lu.sprachkarten(roh).isEmpty)
        }
        for ort in Reisekanton.allCases {
            let suche = Lernsuche(kanton: ort, stufe: 6)
            for s in Lernstation.fremd where s.kanton == ort {
                let wort = try #require(s.wort)
                let ergebnis = suche.sprachkarten(wort)
                #expect(ergebnis.contains(s), "\(s.code) · \(wort)")
                #expect(ergebnis.allSatisfy { $0.kanton == ort })
            }
        }
    }

    @Test func keinDeutscherTonFuerEinFranzoesischesZitat() {
        let teile = Sprachstück.teilen("Hier steht «On joue ?» und dort «Oui !».", fach: .franzoesisch)
        #expect(teile.map(\.fach) == [.deutsch, .franzoesisch, .deutsch, .franzoesisch])
        #expect(teile.map(\.text) == ["Hier steht", "On joue ?", "und dort", "Oui !"])
        #expect(Lernstation.schreibform(" l’école  ?") == "l'école?")
        #expect(Lernstation.schreibform("l'ecole?") != "l'école?")
        #expect(Lernstation.schreibform("Tu viens.") != Lernstation.schreibform("Tu viens ?"))
    }
}
