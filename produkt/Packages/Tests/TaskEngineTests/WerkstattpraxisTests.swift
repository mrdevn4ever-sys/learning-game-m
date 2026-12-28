import Foundation
import Testing
@testable import TaskEngine

struct WerkstattpraxisTests {
    @Test func alleGrundkartenBeiderProfileBietenEineEigeneHandlung() throws {
        let aktiv = ReiseKarten.aktuell.filter { $0.id.hasSuffix("-v2") }
        try #require(aktiv.count == 25 && Set(aktiv.map(\.id)) == Set(Werkstattpraxis.karten.keys))
        for ort in Reisekanton.allCases {
            for karte in aktiv {
                let material = Lernmaterial.fachthemen(fach: karte.fach, stufe: karte.stufe, kanton: ort)
                let seite = try #require(material.first { $0.id == karte.id })
                #expect(Werkstattpraxis.für(seite.id, teil: .verstehen) == nil)
                #expect(Werkstattpraxis.für(seite.id, teil: .mitmachen) == nil)
                let p = try #require(Werkstattpraxis.für(seite.id, teil: .selbst))
                #expect(p.bewegung == (karte.fach == .sport))
                let plan = try #require(Fachversuch.für(seite.id, teil: .selbst))
                #expect(plan.auftrag != p.auftrag)
                if case .offen = plan.prüfen([:]) {} else { Issue.record("Plan gilt ohne Wahl als geprüft.") }
            }
        }
        for id in ["", "sport-4-beobachtung-v1", "gestalten-6-beleg-v3"] {
            #expect(Werkstattpraxis.für(id, teil: .selbst) == nil)
        }
    }

    @Test func vergleichBleibtVomVersuchUndVomWechselGetrennt() {
        var texte = Set<String>()
        for p in Werkstattpraxis.karten.values {
            let frei = [p.material, p.auftrag, p.beobachtung, p.alternative, p.beispiel, p.wechsel]
            for zeile in frei {
                #expect(zeile.count >= 10 && zeile.count <= 230)
                #expect(zeile.trimmingCharacters(in: .whitespacesAndNewlines) == zeile)
                let neu = texte.insert(zeile).inserted
                #expect(neu)
            }
            #expect(p.beobachtung.contains("?") && p.wechsel.contains("?"))
            #expect(p.abschnitte(.anders) == [p.alternative, p.beobachtung])
            #expect(p.abschnitte(.vergleichen) == [p.beispiel])
            for weg in Werkstattpraxis.Weg.allCases where weg != .vergleichen {
                #expect(!p.abschnitte(weg).joined(separator: " ").contains(p.beispiel))
            }
        }
        #expect(texte.count == 150)
    }

    @Test func neunBewegungsangeboteMitBegleitungUndErsatzweg() throws {
        #expect(Werkstattpraxis.karten.values.filter(\.bewegung).count == 9)
        for p in Werkstattpraxis.karten.values {
            let anfang = p.bewegung ? [p.begleitung] : []
            #expect(p.abschnitte(.versuchen) == anfang + [p.material, p.auftrag, p.beobachtung])
            #expect(p.abschnitte(.verändern) == anfang + [p.wechsel])
            #expect(p.abschnitte(.anders).first == p.alternative)
            if p.bewegung {
                #expect(p.begleitung.contains("erwachsenen Person") && p.begleitung.contains("freiem Platz"))
            }
        }
        let tanz = try #require(Werkstattpraxis.karten["sport-4-beobachtung-v2"])
        #expect(tanz.auftrag.contains("Armwelle") && tanz.auftrag.contains("Schritte nach rechts"))
        #expect(tanz.alternative.contains("Fingern") && tanz.wechsel.contains("zurück"))
    }

    @Test func pruefpunkteFuerEntwurfMaterialTaktUndQuelle() throws {
        let p = Werkstattpraxis.karten
        let schild = try #require(p["gestalten-6-beleg-v2"])
        #expect(schild.auftrag.contains("gleichen Ort") && schild.beispiel.contains("Pfeilspitze"))
        let band = try #require(p["technik-6-verbrauch-v2"])
        for (breite, länge) in [(2, 32), (1, 34)] {
            #expect(3 * 12 - 2 * breite == länge && band.beispiel.contains("\(länge) cm"))
        }
        let musik = try #require(p["musik-6-tempozahl-v2"])
        #expect(musik.beispiel.contains("doppelt") && musik.wechsel.contains("sechs Felder"))
        let quelle = try #require(p["informatik-3-quelle-v2"])
        #expect(quelle.beispiel.contains("Klassenrat") && quelle.wechsel.contains("Datum"))
    }
}
