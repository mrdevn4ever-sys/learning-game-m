import Foundation
import Testing
import TaskEngine

struct WerkstattvergleichTests {
    private let mond = "gestalten-6-beleg-v2"
    private let tanz = "sport-4-beobachtung-v2"

    private func plan(_ werte: [Int]) -> [Int: Int] {
        var wahl = [Int: Int]()
        for (i, wert) in werte.enumerated() where wert >= 0 { wahl[i] = wert }
        return wahl
    }

    @Test func jederMondschrittFolgtDemGewaehltenWortInSeinerListe() throws {
        let aufgabe = try #require(Fachversuch.für(mond, teil: .mitmachen))
        let listen: [[Werkstattvergleich.Mondschritt?]] = [
            [nil, .anfang, .kontur, .vergleich],
            [nil, .vergleich, .kontur, .anfang],
            [nil, .kontur, .anfang, .vergleich]
        ]
        #expect(aufgabe.felder.count == 3)
        var texte = Set<String>()
        for nummer in 0..<64 {
            let stellen = [nummer / 16, (nummer / 4) % 4, nummer % 4]
            let wahl = plan(stellen.map { $0 - 1 })
            let bild = try #require(Werkstattvergleich.für(mond, teil: .mitmachen, plan: wahl))
            guard case .mond(let reihe) = bild else {
                Issue.record("Mondbilder fehlen.")
                return
            }
            let soll = stellen.enumerated().map { listen[$0.offset][$0.element] }
            #expect(reihe == soll)
            for i in stellen.indices {
                let text = stellen[i] == 0 ? "Noch offen" : aufgabe.felder[i].auswahl[stellen[i] - 1]
                #expect(bild.beschreibung.contains("Schritt \(i + 1). " + text + "."))
            }
            texte.insert(bild.beschreibung)
            abgabe(aufgabe, wahl, passt: stellen == [1, 2, 3])
        }
        #expect(texte.count == 64)
    }

    @Test func pfeileAendernJeweilsNurEineEigenschaft() throws {
        let aufgabe = try #require(Fachversuch.für(mond, teil: .selbst))
        let namen = ["Linien entfernen", "Pfeil verbreitern"]
        #expect(aufgabe.felder.map(\.auswahl) == [namen, namen])
        let vorlage = Werkstattvergleich.Pfeil.vorlage
        #expect(vorlage.linien == [-32, -24, -16, -8, 8, 16, 24, 32])
        #expect(vorlage.strichbreite == 4)
        let varianten: [Werkstattvergleich.Pfeil?] = [nil, .platz, .breite]
        var texte = Set<String>()
        for a in -1...1 {
            for b in -1...1 {
                let wahl = plan([a, b])
                let bild = try #require(Werkstattvergleich.für(mond, teil: .selbst, plan: wahl))
                guard case .pfeile(let links, let rechts) = bild else {
                    Issue.record("Die Varianten fehlen.")
                    return
                }
                #expect(links == varianten[a + 1] && rechts == varianten[b + 1])
                for (name, entwurf) in [("A", links), ("B", rechts)] {
                    switch entwurf {
                    case .platz:
                        #expect(entwurf?.linien == [-32, -24, 24, 32])
                        #expect(entwurf?.strichbreite == vorlage.strichbreite)
                        #expect(bild.beschreibung.contains(name + ". Vier Linien nahe am Pfeil fehlen."))
                    case .breite:
                        #expect(entwurf?.linien == vorlage.linien)
                        #expect(entwurf?.strichbreite == 10)
                        #expect(bild.beschreibung.contains(name + ". Der Pfeil ist breiter."))
                    case nil: #expect(bild.beschreibung.contains(name + ". Noch offen."))
                    case .vorlage: Issue.record("Statt des Entwurfs erscheint die Vorlage.")
                    }
                }
                texte.insert(bild.beschreibung)
                abgabe(aufgabe, wahl, passt: a != b)
            }
        }
        #expect(texte.count == 9)
    }

    @Test func gleichLangeSchritteMitRueckwegOderOhneBestimmtenEndpunkt() throws {
        let aufgabe = try #require(Fachversuch.für(tanz, teil: .mitmachen))
        #expect(aufgabe.felder.map(\.auswahl) == [["Links", "Rechts"], ["Links", "Rechts"]])
        let ende: [[Int?]] = [[nil, nil, nil], [nil, -2, 0], [nil, 0, 2]]
        let wörter = ["noch offen", "nach links", "nach rechts"]
        var texte = Set<String>()
        for a in -1...1 {
            for b in -1...1 {
                let wahl = plan([a, b])
                let bild = try #require(Werkstattvergleich.für(tanz, teil: .mitmachen, plan: wahl))
                guard case .schritte(let weg) = bild else {
                    Issue.record("Die Schritte fehlen.")
                    return
                }
                #expect(weg.erster?.rawValue == wahl[0] && weg.zweiter?.rawValue == wahl[1])
                #expect(weg.ende == ende[a + 1][b + 1])
                #expect(bild.beschreibung.contains("Schritt eins " + wörter[a + 1]))
                #expect(bild.beschreibung.contains("Schritt zwei " + wörter[b + 1]))
                #expect(bild.beschreibung.contains("Endpunkt ist noch offen") == (wahl.count < 2))
                #expect(bild.beschreibung.contains("wieder am Start") == (weg.ende == 0))
                texte.insert(bild.beschreibung)
                abgabe(aufgabe, wahl, passt: a == 1 && b == 0)
            }
        }
        #expect(texte.count == 9)
    }

    @Test func tanzbildBleibtBeiAllenEingabenDasselbe() throws {
        let aufgabe = try #require(Fachversuch.für(tanz, teil: .selbst))
        let namen = ["Gleich", "Geändert"]
        #expect(aufgabe.felder.map(\.auswahl) == [namen, namen])
        let antwort = ["noch offen", "gleich", "geändert"]
        var texte = Set<String>()
        for a in -1...1 {
            for b in -1...1 {
                let wahl = plan([a, b])
                let bild = try #require(Werkstattvergleich.für(tanz, teil: .selbst, plan: wahl))
                guard case .folge(let folge) = bild else {
                    Issue.record("Die Bildfolge fehlt.")
                    return
                }
                #expect(folge.haltungen == [.aufrecht, .hocke])
                #expect(folge.weg == [.rechts, .rechts])
                #expect(folge.richtung?.rawValue == wahl[0] && folge.höhe?.rawValue == wahl[1])
                #expect(bild.beschreibung.contains("aufrecht nach rechts"))
                #expect(bild.beschreibung.contains("tief in den Knien nach rechts"))
                #expect(bild.beschreibung.contains("Richtung " + antwort[a + 1] + ". Höhe " + antwort[b + 1]))
                texte.insert(bild.beschreibung)
                abgabe(aufgabe, wahl, passt: a == 0 && b == 1)
            }
        }
        #expect(texte.count == 9)
    }

    @Test func nurBeideAufgabenUndKeineErfundenenWahlen() {
        for id in [mond, tanz] {
            #expect(Werkstattvergleich.für(id, teil: .verstehen, plan: [:]) == nil)
            for teil in [Lernseite.Teil.mitmachen, .selbst] {
                let leer = Werkstattvergleich.für(id, teil: teil, plan: [:])
                let ungültig = Werkstattvergleich.für(id, teil: teil, plan: [0: 4, 1: -1, 2: 3, 8: 0])
                #expect(leer != nil && leer == ungültig)
            }
        }
        for id in ["gestalten-6-beleg-v1", "sport-4-beobachtung-v1", "musik-5-begriffe-v2", "sport-3-staffel-v2"] {
            #expect(Werkstattvergleich.für(id, teil: .mitmachen, plan: [:]) == nil)
            #expect(Werkstattvergleich.für(id, teil: .selbst, plan: [:]) == nil)
        }
    }

    private func abgabe(_ aufgabe: Fachversuch, _ wahl: [Int: Int], passt: Bool) {
        switch aufgabe.prüfen(wahl) {
        case .offen: #expect(wahl.count < aufgabe.felder.count)
        case .überdenken: #expect(wahl.count == aufgabe.felder.count && !passt)
        case .passend: #expect(wahl.count == aufgabe.felder.count && passt)
        }
    }
}
