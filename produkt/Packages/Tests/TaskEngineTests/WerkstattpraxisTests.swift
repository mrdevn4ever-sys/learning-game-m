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

    @Test func jedeDerZwanzigVariantenErklaertGenauDenGewaehltenWeg() throws {
        let fälle: [(String, Lernseite.Teil, [String], String)] = [
            ("informatik-1-muster-v2", .selbst, ["Kreis", "Stern", "Kreis", "Stern"], "noch einmal Kreis, Stern"),
            ("informatik-1-muster-v2", .selbst, ["Stern", "Kreis", "Stern", "Kreis"], "noch einmal Stern, Kreis"),
            ("musik-1-paar-v2", .selbst, ["Still", "Ton", "Ton", "Ton"], "Pause steht am Anfang"),
            ("musik-1-paar-v2", .selbst, ["Ton", "Still", "Ton", "Ton"], "Pause steht an zweiter Stelle"),
            ("musik-1-paar-v2", .selbst, ["Ton", "Ton", "Ton", "Still"], "Pause steht am Ende"),
            ("musik-6-tempozahl-v2", .selbst, ["Ein Puls", "Ein Puls", "Zwei Pulse"], "dritte Ton dauert zwei"),
            ("musik-6-tempozahl-v2", .selbst, ["Ein Puls", "Zwei Pulse", "Ein Puls"], "zweite Ton dauert zwei"),
            ("musik-6-tempozahl-v2", .selbst, ["Zwei Pulse", "Ein Puls", "Ein Puls"], "erste Ton dauert zwei"),
            ("gestalten-2-bildteil-v2", .selbst, ["Hoch", "Tief"], "In Bild A steht die Sonne hoch"),
            ("gestalten-2-bildteil-v2", .selbst, ["Tief", "Hoch"], "In Bild A verdeckt der Berg"),
            ("gestalten-6-beleg-v2", .selbst, ["Linien entfernen", "Pfeil verbreitern"], "mehr Platz, in B wird er breiter"),
            ("gestalten-6-beleg-v2", .selbst, ["Pfeil verbreitern", "Linien entfernen"], "breiter, in B bekommt er mehr Platz"),
            ("technik-5-muster-v2", .mitmachen, ["Block oben links", "Vier Ecken", "Nach oben"], "In A liegt der Block"),
            ("technik-5-muster-v2", .mitmachen, ["Vier Ecken", "Block oben links", "Nach oben"], "In A sind die Ecken belegt"),
            ("sport-1-richtung-v2", .selbst, ["Links", "Links"], "Du planst den Weg links"),
            ("sport-1-richtung-v2", .selbst, ["Rechts", "Rechts"], "Du planst den Weg rechts"),
            ("sport-6-teilung-v2", .mitmachen, ["Zone 1", "Zone 3"], "von 2 nach 1, dann von 2 nach 3"),
            ("sport-6-teilung-v2", .mitmachen, ["Zone 3", "Zone 1"], "von 2 nach 3, dann von 2 nach 1"),
            ("sport-6-teilung-v2", .selbst, ["Zone 1", "Zone 4"], "Die Deckung wechselt von 3 nach 1"),
            ("sport-6-teilung-v2", .selbst, ["Zone 3", "Zone 1"], "Das Ziel wechselt von 4 nach 1")
        ]
        var gründe = Set<String>()
        for (id, teil, wörter, kern) in fälle {
            let v = try #require(Fachversuch.für(id, teil: teil))
            try #require(v.felder.count == wörter.count)
            var plan = [Int: Int]()
            for i in v.felder.indices {
                plan[i] = try #require(v.felder[i].auswahl.firstIndex(of: wörter[i]))
            }
            guard case .passend(let grund) = v.prüfen(plan) else {
                Issue.record("Zulässiger Weg fehlt · \(id) · \(wörter)")
                continue
            }
            #expect(grund.contains(kern), "\(id) · \(wörter)")
            gründe.insert(grund)
        }
        #expect(fälle.count == 20 && gründe.count == 20)
    }

    @Test func erklaerungenBleibenAnDieVollstaendigeWahlGebunden() throws {
        var gründe = Set<String>()
        var gültig = 0
        for (id, praxis) in Werkstattpraxis.karten {
            for teil in [Lernseite.Teil.mitmachen, .selbst] {
                let v = try #require(Fachversuch.für(id, teil: teil))
                var pläne = [[Int: Int]()]
                for (i, feld) in v.felder.enumerated() {
                    pläne = pläne.flatMap { vorher in
                        feld.auswahl.indices.map { j in
                            var plan = vorher
                            plan[i] = j
                            return plan
                        }
                    }
                }
                for plan in pläne {
                    guard case .passend(let grund) = v.prüfen(plan) else { continue }
                    gründe.insert(grund)
                    gültig += 1
                    #expect(!grund.isEmpty && !grund.contains(praxis.beispiel))
                    for i in v.felder.indices {
                        var neu = plan
                        neu[i] = nil
                        #expect(v.prüfen(neu) == .offen)
                        neu[i] = v.felder[i].auswahl.count
                        #expect(v.prüfen(neu) == .offen)
                    }
                    // Auch nach dem Öffnen des Selbstvergleichs gilt nur die Feldwahl.
                    _ = praxis.abschnitte(.vergleichen)
                    #expect(v.prüfen([:]) == .offen && v.prüfen(plan) == .passend(grund))
                }
            }
        }
        #expect(gültig == 61 && gründe.count == 61)
    }

    @Test func vergleichStelltEineEigeneFrageAuchAufDemAnderenWeg() throws {
        let karten = Werkstattpraxis.karten
        for (id, praxis) in karten {
            #expect(praxis.beispiel.contains("?"), "\(id)")
            #expect(!praxis.beispiel.contains(praxis.beobachtung), "\(id)")
        }
        let ton = try #require(karten["musik-6-aufnahme-v2"])
        #expect(ton.alternative.contains("fünf Streifen") && ton.beobachtung.contains("Töne oder Streifen"))
        #expect(!ton.beobachtung.contains("hörst"))
        let tanz = try #require(karten["sport-4-beobachtung-v2"])
        #expect(tanz.alternative.contains("Wiederhole") && tanz.beobachtung.contains("Kopf oder die Hand"))
        let pfeil = try #require(karten["gestalten-6-beleg-v2"])
        #expect(pfeil.alternative.contains("Abstände") && pfeil.beispiel.contains("extra prüfen"))
        let staffel = try #require(karten["sport-3-staffel-v2"])
        #expect(staffel.alternative.contains("zwei Pfeile") && staffel.beispiel.contains("erst beim Ausprobieren"))
        let bank = try #require(karten["technik-5-massstab-v2"])
        #expect(bank.beispiel.contains("echte Bank") && bank.beispiel.contains("nicht ablesen"))
    }

    @Test func brueckenVergleichenDieSenkungGegenDieEigeneStarthoehe() throws {
        let id = "technik-3-modell-v2"
        let karte = try #require(Werkstattpraxis.karten[id])
        #expect(karte.material.contains("Lineal") && karte.auftrag.contains("gleichem Spalt"))
        #expect(karte.auftrag.contains("ohne und dann mit demselben Radiergummi"))
        #expect(karte.alternative.contains("ohne und mit Radiergummi"))
        let flach = (start: 4, ende: 3)
        let gefaltet = (start: 6, ende: 4)
        let a = flach.start - flach.ende
        let b = gefaltet.start - gefaltet.ende
        #expect(gefaltet.ende > flach.ende && b > a)
        for brücke in [flach, gefaltet] {
            #expect(karte.beispiel.contains("von \(brücke.start) auf \(brücke.ende) cm"))
        }
        #expect(karte.beispiel.contains("\(a) cm und \(b) cm") && karte.beispiel.contains("sinkt trotzdem mehr"))
        let v = try #require(Fachversuch.für(id, teil: .selbst))
        #expect(v.prüfen([0: 1, 1: 0]) == .offen)
        #expect(v.prüfen([0: 1, 1: 0, 2: 0]) == .überdenken(2))
        guard case .passend(let grund) = v.prüfen([0: 1, 1: 0, 2: 1]) else {
            Issue.record("Der Messplan wurde verworfen.")
            return
        }
        #expect(grund.contains("Last in der Mitte") && !grund.contains("cm"))
    }
}
