import Foundation
import Testing
import TaskEngine

struct FachvorschauTests {
    private let musik = "musik-5-begriffe-v2"
    private let staffel = "sport-3-staffel-v2"

    private func wahlen(_ werte: [Int]) -> [Int: Int] {
        var plan = [Int: Int]()
        for (i, wert) in werte.enumerated() where wert >= 0 { plan[i] = wert }
        return plan
    }

    @Test func vierToeneMitAllenStaerkenUndOffenenPlaetzen() throws {
        let versuch = try #require(Fachversuch.für(musik, teil: .mitmachen))
        let namen = ["Leise", "Mittel", "Kräftig", "Sehr kräftig"]
        #expect(versuch.felder.count == 4)
        #expect(versuch.felder.allSatisfy { $0.auswahl == namen })
        var texte = Set<String>()
        for nr in 0..<625 {
            let stellen = [1, 5, 25, 125].map { nr / $0 % 5 - 1 }
            let plan = wahlen(stellen)
            let bild = try #require(Fachvorschau.für(musik, teil: .mitmachen, plan: plan))
            guard case .punktfolge(let reihe) = bild else {
                Issue.record("Die vier Töne fehlen.")
                return
            }
            #expect(reihe.mitten == [1, 3, 5, 7])
            #expect(reihe.schluss == .gleich)
            #expect(reihe.stärken.map { $0?.rawValue ?? -1 } == stellen)
            let text = reihe.beschreibung
            for (i, wert) in stellen.enumerated() {
                let wort = wert < 0 ? "noch offen" : namen[wert].lowercased()
                #expect(text.contains("Ton \(i + 1) " + wort + "."))
            }
            #expect(text.contains("Punktmitten sind gleich"))
            texte.insert(text)
            if plan.count < 4 { #expect(versuch.prüfen(plan) == .offen) }
        }
        #expect(texte.count == 625)
    }

    @Test func groesseUndLetzterAbstandAendernSichUnabhaengig() throws {
        let versuch = try #require(Fachversuch.für(musik, teil: .selbst))
        #expect(versuch.felder.map(\.auswahl) == [["Grösser", "Kleiner"], ["Kürzer", "Länger"]])
        let stärken = [[-1, -1, -1, -1], [0, 1, 2, 3], [3, 2, 1, 0]]
        let letzteMitte: [Int?] = [nil, 6, 8]
        let grössen = ["Punktgrössen sind noch offen", "Punkte werden grösser", "Punkte werden kleiner"]
        let abstände = ["Abstand ist noch offen", "Abstand ist kürzer", "Abstand ist länger"]
        var texte = Set<String>()
        for i in -1...1 {
            for j in -1...1 {
                let plan = wahlen([i, j])
                let bild = try #require(Fachvorschau.für(musik, teil: .selbst, plan: plan))
                guard case .punktfolge(let reihe) = bild else {
                    Issue.record("Die Punktfolge fehlt.")
                    return
                }
                #expect(reihe.stärken.map { $0?.rawValue ?? -1 } == stärken[i + 1])
                #expect(reihe.mitten == [1, 3, 5, letzteMitte[j + 1]])
                #expect(reihe.beschreibung.contains(grössen[i + 1]))
                #expect(reihe.beschreibung.contains(abstände[j + 1]))
                texte.insert(reihe.beschreibung)
                prüfung(versuch, plan, zweiteWahl: 0)
            }
        }
        #expect(texte.count == 9)
    }

    @Test func staffelMitBeidenRichtungenOderDenBeidenSignalen() throws {
        var texte = Set<String>()
        for teil in [Lernseite.Teil.mitmachen, .selbst] {
            let versuch = try #require(Fachversuch.für(staffel, teil: teil))
            let kurve = teil == .selbst
            let auswahl = kurve
                ? [["Vor der Kurve", "Hinter der Kurve"], ["Warten", "Jetzt"]]
                : [["Vor dem Feld", "Im Feld"], ["Beide nach rechts", "Aufeinander zu"]]
            #expect(versuch.felder.map(\.auswahl) == auswahl)
            let orte = kurve
                ? ["Abschnitt ist noch offen", "Vor der Kurve ist eine Stelle", "Hinter der Kurve ist eine Stelle"]
                : ["Wechsel ist noch offen", "vor dem gelben Feld markiert", "im gelben Feld markiert"]
            let zusätze = kurve
                ? ["Signal ist noch offen", "Signal lautet «Warten»", "Signal lautet «Jetzt»"]
                : ["Laufrichtungen sind noch offen", "Beide Pfeile zeigen nach rechts", "Pfeile zeigen aufeinander zu"]
            for i in -1...1 {
                for j in -1...1 {
                    let plan = wahlen([i, j])
                    let bild = try #require(Fachvorschau.für(staffel, teil: teil, plan: plan))
                    guard case .staffel(let weg) = bild else {
                        Issue.record("Die Staffel fehlt.")
                        return
                    }
                    #expect(weg.kurve == kurve)
                    #expect(weg.ort?.rawValue == plan[0])
                    #expect(weg.signal?.rawValue == (kurve ? plan[1] : nil))
                    #expect(weg.richtung?.rawValue == (kurve ? nil : plan[1]))
                    #expect(weg.beschreibung.contains(orte[i + 1]))
                    #expect(weg.beschreibung.contains(zusätze[j + 1]))
                    #expect(weg.beschreibung.contains("Feld mit Rahmen"))
                    texte.insert(weg.beschreibung)
                    prüfung(versuch, plan, zweiteWahl: kurve ? 1 : 0)
                }
            }
        }
        #expect(texte.count == 18)
    }

    @Test func keineVorauswahlBeiFehlendenOderFremdenWerten() {
        for id in [musik, staffel] {
            #expect(Fachvorschau.für(id, teil: .verstehen, plan: [:]) == nil)
            for teil in [Lernseite.Teil.mitmachen, .selbst] {
                let leer = Fachvorschau.für(id, teil: teil, plan: [:])
                let fremd = Fachvorschau.für(id, teil: teil, plan: [0: -1, 1: 9, 7: 1])
                #expect(leer != nil && leer == fremd)
            }
        }
        #expect(Fachvorschau.für("sport-3-staffel-v1", teil: .selbst, plan: [:]) == nil)
        #expect(Fachvorschau.für("musik-1-paar-v2", teil: .mitmachen, plan: [:]) == nil)
    }

    private func prüfung(_ versuch: Fachversuch, _ plan: [Int: Int], zweiteWahl: Int) {
        let ergebnis = versuch.prüfen(plan)
        if plan.count < 2 {
            #expect(ergebnis == .offen)
        } else if plan[0] != 1 {
            #expect(ergebnis == .überdenken(0))
        } else if plan[1] != zweiteWahl {
            #expect(ergebnis == .überdenken(1))
        } else if case .passend(let text) = ergebnis {
            #expect(!text.isEmpty)
        } else {
            Issue.record("Der vollständige passende Plan wurde abgewiesen.")
        }
    }
}
