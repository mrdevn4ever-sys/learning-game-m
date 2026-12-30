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

    // Wirkliche Runden verwenden. Die gleiche Antwort kann bei der nächsten
    // Anzeige an einer anderen Stelle stehen.
    private func technikRunde(_ h: inout Lernreise, karte: Reisekarte, beginn: Int64,
                              ende: Int64? = nil, wahl: String? = nil, tipp: Bool = false) throws {
        let aktion: Lernreise.Aktion = h.verlauf.isEmpty ? .fachrunde(.technik) : .kompass(karte.id)
        try #require(h.anwenden(aktion, zeit: beginn) == true)
        let zeit = ende ?? beginn
        var gefunden = false
        while let k = h.runde?.karte {
            var i = k.richtig
            if k.id == karte.id {
                gefunden = true
                if let wahl { i = try #require(k.antworten.firstIndex(of: wahl)) }
                if tipp { try #require(h.anwenden(.tipp, zeit: zeit) == true) }
            }
            for schritt in [Lernreise.Aktion.wählen(i), .prüfen, .weiter] {
                try #require(h.anwenden(schritt, zeit: zeit) == true)
            }
        }
        try #require(gefunden)
        try #require(h.anwenden(.beenden, zeit: zeit) == true)
    }

    private func technikWeg(_ h: Lernreise, _ id: String, unsicher: Bool = false) throws -> Lektionsweg {
        let plan = Lernkompass(heft: h, jetzt: 2_000_000, uhrUnsicher: unsicher)
        let thema = try #require(plan.themen.first { $0.id == id })
        return try #require(Lektionsweg(thema: thema, heft: h.lektionen))
    }

    @Test func technikFragtNachDerBestaetigtenWahlUndWechseltDieDarstellung() throws {
        let fälle: [(String, String, String, String)] = [
            ("technik-3-messen-v2", "Band B", "steif", "Finger"),
            ("technik-3-messen-v2", "Band C", "Grösse", "Strich"),
            ("technik-3-modell-v2", "Die flache", "Knöpfe", "ohne Falte"),
            ("technik-3-modell-v2", "Unter die", "Stütze", "frei"),
            ("technik-5-muster-v2", "Ein Quadrat", "Richtung", "Drehe"),
            ("technik-5-muster-v2", "Je ein", "Zeile", "Seitenmitten"),
            ("technik-5-massstab-v2", "Wie viele", "Tragkraft", "Herausziehen"),
            ("technik-5-massstab-v2", "Wie lange", "Regen", "Metall"),
            ("technik-6-verbrauch-v2", "Zweimal 20", "aneinanderstossen", "Markiere"),
            ("technik-6-verbrauch-v2", "Zweimal 24", "doppelte", "Zeichne")
        ]
        for ort in Reisekanton.allCases {
            var texte = Set<String>()
            for (id, anfang, merkmal, schritt) in fälle {
                let k = try #require(Fachaufgaben.nachID[id]?.karte)
                let wahl = try #require(k.antworten.first { $0.hasPrefix(anfang) })
                var h = Lernreise()
                try #require(h.anwenden(.profil(ort, k.stufe), zeit: 1) == true)
                try technikRunde(&h, karte: k, beginn: 2, wahl: wahl)
                let eins = try technikWeg(h, id)
                #expect(eins.einstieg == .mitmachen && eins.grund.contains(merkmal))
                #expect(h.verfügbar(eins))
                try technikRunde(&h, karte: k, beginn: 3, wahl: wahl)
                let zwei = try technikWeg(h, id)
                #expect(zwei.einstieg == .verstehen && zwei.grund.contains("zweimal"))
                #expect(zwei.grund.contains(schritt) && !h.verfügbar(eins) && h.verfügbar(zwei))
                for weg in [eins, zwei] {
                    #expect(weg.ansage.contains(weg.grund) && weg.grund.hasSuffix("?"))
                    #expect(!weg.grund.contains(k.antworten[k.richtig]) && weg.grund.count <= 240)
                    texte.insert(weg.grund)
                }
                let andere = try #require(k.antworten.first { $0 != wahl && $0 != k.antworten[k.richtig] })
                try technikRunde(&h, karte: k, beginn: 4, wahl: andere)
                let drei = try technikWeg(h, id)
                #expect(drei.einstieg == .verstehen && !drei.grund.contains("zweimal"))
                #expect(!h.verfügbar(zwei) && drei.grund != eins.grund)
            }
            #expect(texte.count == 20)
        }
    }

    @Test func technikTransferErstBeiErneuterAnzeigeNachEinemTagOhneKartentipp() throws {
        let fälle = ["technik-3-messen-v2": "Haarband", "technik-3-modell-v2": "Rändern",
                     "technik-5-muster-v2": "Spalte", "technik-5-massstab-v2": "Stecklaschen",
                     "technik-6-verbrauch-v2": "30 cm"]
        for ort in Reisekanton.allCases {
            for (id, merkmal) in fälle {
                let k = try #require(Fachaufgaben.nachID[id]?.karte)
                var h = Lernreise()
                try #require(h.anwenden(.profil(ort, k.stufe), zeit: 1) == true)
                try technikRunde(&h, karte: k, beginn: 100)
                let normal = try technikWeg(h, id)
                #expect(!normal.grund.contains(merkmal))
                var früh = h
                try technikRunde(&früh, karte: k, beginn: 86_499, ende: 90_000)
                #expect(try technikWeg(früh, id).grund == normal.grund)
                var mitTipp = h
                try technikRunde(&mitTipp, karte: k, beginn: 86_500, tipp: true)
                let hilfe = try technikWeg(mitTipp, id)
                #expect(hilfe.grund.contains("Tipp") && !hilfe.grund.contains(merkmal))
                try technikRunde(&h, karte: k, beginn: 86_500)
                let weg = try technikWeg(h, id)
                #expect(weg.einstieg == .selbst && weg.grund.contains(merkmal) && weg.grund.hasSuffix("?"))
                #expect(weg.ansage.contains(weg.grund) && h.verfügbar(weg))
                #expect(try technikWeg(h, id, unsicher: true).grund == normal.grund)
                let stand = Lernkompass(heft: h, jetzt: 86_500).themen.first { $0.id == id }
                #expect(stand?.abstand == 86_400 && stand?.intervallInTagen == 1)
                #expect(h.alleVormerkungen.isEmpty)
                try #require(h.anwenden(.lektionscheckV1(ort, k.stufe, 0, id, .schritt, 0), zeit: 86_501) == true)
                let neu = try technikWeg(h, id)
                #expect(neu.einstieg == .mitmachen && !neu.grund.contains(merkmal) && !h.verfügbar(weg))
                try #require(h.anwenden(.profil(ort == .bern ? .luzern : .bern, k.stufe), zeit: 86_502) == true)
                #expect(!h.verfügbar(neu) && Lernkompass(heft: h).themen.isEmpty)
            }
        }
    }

    @Test func technikKeinImpulsAusEntwurfArchivOderRuecksprungDerUhr() throws {
        let id = "technik-6-verbrauch-v2"
        let k = try #require(Fachaufgaben.nachID[id]?.karte)
        var h = Lernreise()
        try #require(h.anwenden(.profil(.bern, 6), zeit: 10) == true)
        var alt = h
        try #require(alt.anwenden(.starten(.technik), zeit: 10) == true)
        let archiv = try #require(alt.runde?.karte)
        try #require(archiv.id == "technik-6-verbrauch-v1")
        for aktion in [Lernreise.Aktion.wählen((archiv.richtig + 1) % 3), .prüfen, .beenden] {
            try #require(alt.anwenden(aktion, zeit: 10) == true)
        }
        #expect(Lernkompass(heft: alt).themen.isEmpty)
        try #require(h.anwenden(.fachrunde(.technik), zeit: 100) == true)
        let frage = try #require(h.runde?.karte)
        try #require(frage.id == id)
        let i = try #require(frage.antworten.firstIndex(of: k.antworten[0]))
        try #require(h.anwenden(.wählen(i), zeit: 100) == true)
        #expect(Lernkompass(heft: h).themen.isEmpty)
        try #require(h.anwenden(.wählen(frage.richtig), zeit: 100) == true)
        try #require(h.anwenden(.prüfen, zeit: 100) == true)
        let weg = try technikWeg(h, id)
        #expect(weg.einstieg == .selbst && !weg.grund.contains("aneinanderstossen"))
        while let nächste = h.runde?.karte {
            if nächste.id != id {
                try #require(h.anwenden(.wählen(nächste.richtig), zeit: 100) == true)
                try #require(h.anwenden(.prüfen, zeit: 100) == true)
            }
            try #require(h.anwenden(.weiter, zeit: 100) == true)
        }
        try #require(h.anwenden(.beenden, zeit: 100) == true)
        try #require(h.anwenden(.profil(.luzern, 6), zeit: 200_000) == true)
        try #require(h.anwenden(.profil(.bern, 6), zeit: 150_000) == true)
        try technikRunde(&h, karte: k, beginn: 150_001)
        let nachher = try technikWeg(h, id)
        #expect(nachher.grund == weg.grund && !h.verfügbar(weg))
        var kopie = Lernreise()
        for s in h.schritte { try #require(kopie.anwenden(s.aktion, zeit: s.zeit) == true) }
        #expect(try technikWeg(kopie, id) == nachher)
    }

    private func werkRunde(_ h: inout Lernreise, karte: Reisekarte, beginn: Int64,
                              ende: Int64? = nil, wahl: String? = nil, tipp: Bool = false) throws {
        let aktion: Lernreise.Aktion = h.verlauf.isEmpty ? .fachrunde(karte.fach) : .kompass(karte.id)
        try #require(h.anwenden(aktion, zeit: beginn) == true)
        let zeit = ende ?? beginn
        var gefunden = false
        var rest = 3
        while let k = h.runde?.karte {
            try #require(rest > 0)
            rest -= 1
            var i = k.richtig
            if k.id == karte.id {
                gefunden = true
                if let wahl { i = try #require(k.antworten.firstIndex(of: wahl)) }
                if tipp { try #require(h.anwenden(.tipp, zeit: zeit) == true) }
            }
            for schritt in [Lernreise.Aktion.wählen(i), .prüfen, .weiter] {
                try #require(h.anwenden(schritt, zeit: zeit) == true)
            }
        }
        try #require(gefunden)
        try #require(h.anwenden(.beenden, zeit: zeit) == true)
    }

    private func startheft(_ k: Reisekarte, _ ort: Reisekanton) throws -> Lernreise {
        var h = Lernreise()
        if ort != h.kanton || k.stufe != h.stufe {
            try #require(h.anwenden(.profil(ort, k.stufe), zeit: 1) == true)
        }
        return h
    }

    private func werkwechsel(_ id: String, _ ort: Reisekanton = .luzern) throws -> Werkstattwechsel {
        let k = try #require(Fachaufgaben.nachID[id]?.karte)
        var h = try startheft(k, ort)
        try werkRunde(&h, karte: k, beginn: 100)
        try werkRunde(&h, karte: k, beginn: 86_500)
        let weg = try technikWeg(h, id)
        return try #require(weg.werkfrage(im: h.lektionen, kanton: ort, klasse: k.stufe))
    }

    @Test func werkstattUnterscheidetAlleFuenfzigWahlenUndIhreWiederholung() throws {
        for ort in Reisekanton.allCases {
            var fragen = Set<String>()
            for id in Werkstattpraxis.karten.keys.sorted() {
                let k = try #require(Fachaufgaben.nachID[id]?.karte)
                let abweichungen = k.antworten.filter { $0 != k.antworten[k.richtig] }
                try #require(abweichungen.count == 2)
                for wahl in abweichungen {
                    var h = try startheft(k, ort)
                    try werkRunde(&h, karte: k, beginn: 100, wahl: wahl)
                    let eins = try technikWeg(h, id)
                    let erste = try #require(eins.werkRückfrage)
                    #expect(eins.einstieg == .mitmachen && eins.grund.hasSuffix(erste))
                    try werkRunde(&h, karte: k, beginn: 101, wahl: wahl)
                    let zwei = try technikWeg(h, id)
                    let erneut = try #require(zwei.werkRückfrage)
                    #expect(zwei.einstieg == .verstehen && zwei.grund.hasSuffix(erneut))
                    #expect(zwei.grund.contains("zweimal") && erste != erneut)
                    #expect(!zwei.hatWerkfrage && !eins.hatWerkfrage && !h.verfügbar(eins))
                    for frage in [erste, erneut] {
                        #expect(frage.hasSuffix("?") && frage.count <= 160)
                        fragen.insert(frage)
                    }
                    let andere = try #require(abweichungen.first { $0 != wahl })
                    try werkRunde(&h, karte: k, beginn: 102, wahl: andere)
                    let drei = try technikWeg(h, id)
                    let neu = try #require(drei.werkRückfrage)
                    // Im Sportplan gehört «zweimal» zur Aufgabe selbst. Prüfe die
                    // Rückmeldung getrennt von der wörtlichen Frage zur Wahl.
                    let wechsel = "Die letzten beiden Antworten zum Thema passten noch nicht. "
                    #expect(drei.grund == wechsel + neu)
                    #expect(neu != erste && neu != erneut)
                    if id == "sport-6-plan-v2" && andere == "Beide Male direkt nach vorne passen" {
                        #expect(neu.contains("zweimal einen freien Weg"))
                    }
                    #expect(drei.einstieg == .verstehen && !h.verfügbar(zwei))
                }
            }
            #expect(fragen.count == 100)
        }
    }

    @Test func werkstattNurBeiRechtzeitigerAnzeigeOhneTippUndMitSichererUhr() throws {
        for ort in Reisekanton.allCases {
            for id in Werkstattpraxis.karten.keys.sorted() {
                let k = try #require(Fachaufgaben.nachID[id]?.karte)
                var h = try startheft(k, ort)
                try werkRunde(&h, karte: k, beginn: 100)
                #expect(try technikWeg(h, id).hatWerkfrage == false)
                var früh = h, tipp = h
                try werkRunde(&früh, karte: k, beginn: 86_499, ende: 90_000)
                #expect(try technikWeg(früh, id).hatWerkfrage == false)
                try werkRunde(&tipp, karte: k, beginn: 86_500, tipp: true)
                #expect(try technikWeg(tipp, id).hatWerkfrage == false)
                try werkRunde(&h, karte: k, beginn: 86_500)
                let weg = try technikWeg(h, id)
                #expect(weg.hatWerkfrage && weg.werkRückfrage == nil && weg.einstieg == .selbst)
                #expect(try technikWeg(h, id, unsicher: true).hatWerkfrage == false)
                let auftrag = try #require(weg.werkfrage(im: h.lektionen, kanton: ort, klasse: k.stufe))
                #expect(weg.grund.hasSuffix(auftrag.frage) && auftrag.frage.hasSuffix("?"))
                #expect(h.verfügbar(weg) && h.alleVormerkungen.isEmpty)
            }
        }
    }

    @Test func werkstattVerwirftDenAuftragBeiNeuerAngabeOderFalschemProfil() throws {
        for ort in Reisekanton.allCases {
            let fremd: Reisekanton = ort == .bern ? .luzern : .bern
            for id in Werkstattpraxis.karten.keys.sorted() {
                let k = try #require(Fachaufgaben.nachID[id]?.karte)
                var h = try startheft(k, ort)
                try werkRunde(&h, karte: k, beginn: 100)
                try werkRunde(&h, karte: k, beginn: 86_500)
                let weg = try technikWeg(h, id)
                #expect(weg.werkfrage(im: h.lektionen, kanton: fremd, klasse: k.stufe) == nil)
                #expect(weg.werkfrage(im: h.lektionen, kanton: ort, klasse: k.stufe % 6 + 1) == nil)
                let aktion = Lernreise.Aktion.lektionscheckV1(ort, k.stufe, 0, id, .schritt, 0)
                try #require(h.anwenden(aktion, zeit: 86_501) == true)
                #expect(weg.werkfrage(im: h.lektionen, kanton: ort, klasse: k.stufe) == nil)
                let neu = try technikWeg(h, id)
                #expect(!h.verfügbar(weg) && !neu.hatWerkfrage && neu.einstieg == .mitmachen)
            }
        }
    }

    @Test func werkstattLiestNurDenGeradeOffenenTeilUndDecktBeidesWiederZu() throws {
        var inhalte = Set<String>()
        for id in Werkstattpraxis.karten.keys.sorted() {
            let start = try werkwechsel(id)
            #expect(start.lesestoff == [start.frage] && start.tipp == nil && start.vergleich == nil)
            var w = start
            let a = w.wechseln(.tipp, von: start, aktiv: true)
            let tipp = try #require(w.tipp)
            #expect(a && w.vergleich == nil && w.lesestoff == [start.frage, "Tipp. " + tipp])
            let mitTipp = w
            let b = w.wechseln(.vergleich, von: mitTipp, aktiv: true)
            let bild = try #require(w.vergleich)
            #expect(b && w.lesestoff == mitTipp.lesestoff + ["Zum Vergleichen. " + bild])
            let beide = w
            let c = w.wechseln(.tipp, von: beide, aktiv: true)
            #expect(c && w.tipp == nil && w.lesestoff == [start.frage, "Zum Vergleichen. " + bild])
            w.zudecken()
            #expect(w == start && w.lesestoff == [start.frage])
            inhalte.formUnion([start.frage, tipp, bild])
        }
        #expect(inhalte.count == 75)
    }

    @Test func werkstattKeineVerzoegerteTasteUndKeinVerratenNachWechsel() throws {
        let start = try werkwechsel("musik-6-tempozahl-v2")
        let fremd = try werkwechsel("sport-6-teilung-v2")
        var w = start
        let inaktiv = w.wechseln(.vergleich, von: start, aktiv: false)
        let quer = w.wechseln(.tipp, von: fremd, aktiv: true)
        #expect(!inaktiv && !quer && w == start)
        let direkt = w.wechseln(.vergleich, von: start, aktiv: true)
        let doppelt = w.wechseln(.vergleich, von: start, aktiv: true)
        #expect(direkt && !doppelt && w.tipp == nil && w.vergleichOffen)
        let offen = w
        w.zudecken()
        let alt = w.wechseln(.tipp, von: offen, aktiv: true)
        #expect(!alt && w == start)
    }

    @Test func werkstattBeispielePassenZuTonlaengenPasswegenUndZeichenketten() throws {
        let fälle = [
            "musik-6-tempozahl-v2": ["halbe Sekunde", "anderthalb Sekunden", "eine Sekunde"],
            "sport-6-teilung-v2": ["über 4 nach 5", "über 2 nach 1"],
            "informatik-1-muster-v2": ["letzte «miau»", "«wau»"],
            "sport-3-staffel-v2": ["beide Pfeile nach unten", "«Los»"]
        ]
        for (id, stellen) in fälle {
            let start = try werkwechsel(id, .bern)
            var w = start
            let ok = w.wechseln(.vergleich, von: start, aktiv: true)
            let text = try #require(w.vergleich)
            #expect(ok && stellen.allSatisfy { text.contains($0) })
            let abdeckung = w
            let zu = w.wechseln(.vergleich, von: abdeckung, aktiv: true)
            #expect(zu && w == start)
        }
    }

    @Test func bestaetigteWahlVorOffenemTippSagtNichtsUeberSeineNutzung() throws {
        let id = "informatik-1-muster-v2"
        let k = try #require(Fachaufgaben.nachID[id]?.karte)
        for ort in Reisekanton.allCases {
            let grund = "Deine Wahl passte. Beim Prüfen war der Tipp zur Karte offen."
            var anfang = try startheft(k, ort)
            try werkRunde(&anfang, karte: k, beginn: 100)
            for tippZuerst in [false, true] {
                var h = anfang
                try #require(h.anwenden(.kompass(id), zeit: 86_500) == true)
                let frage = try #require(h.runde?.karte)
                let wahl = Lernreise.Aktion.wählen(frage.richtig)
                let folge: [Lernreise.Aktion] = tippZuerst ? [.tipp, wahl] : [wahl, .tipp]
                for aktion in folge {
                    try #require(h.anwenden(aktion, zeit: 86_501) == true)
                }
                #expect(h.verlauf == anfang.verlauf)
                for aktion in [Lernreise.Aktion.prüfen, .weiter, .beenden] {
                    try #require(h.anwenden(aktion, zeit: 86_502) == true)
                }
                let weg = try technikWeg(h, id)
                #expect(weg.grund.hasPrefix(grund) && weg.ansage.contains(grund))
                #expect(!weg.hatWerkfrage && weg.werkRückfrage == nil && weg.einstieg == .selbst)
                #expect(h.verfügbar(weg, jetzt: 86_502, uhrUnsicher: true))
            }
        }
    }

    @Test func werkRueckfrageVerliertNachEinemEintragAuchImOffenenBlattIhreGueltigkeit() throws {
        let id = "informatik-1-muster-v2"
        let k = try #require(Fachaufgaben.nachID[id]?.karte)
        for ort in Reisekanton.allCases {
            var h = try startheft(k, ort)
            let wahl = "Die zweite Form wird ein Kreis."
            try werkRunde(&h, karte: k, beginn: 100, wahl: wahl)
            let a = try technikWeg(h, id)
            let text = try #require(a.werkRückfrage)
            #expect(text.contains("vorne zwei Kreise") && a.grund.hasSuffix(text))
            #expect(Lesestreifen(text).teile.first?.contains("das zweite Bild") == true)
            #expect(a.einblendbar(auf: .mitmachen, zeitwechsel: false))
            #expect(!a.einblendbar(auf: .verstehen, zeitwechsel: false))
            #expect(!a.einblendbar(auf: .selbst, zeitwechsel: false))
            try werkRunde(&h, karte: k, beginn: 101, wahl: wahl)
            let b = try technikWeg(h, id)
            #expect(!h.verfügbar(a, jetzt: 101) && h.verfügbar(b, jetzt: 101))
            #expect(b.grund.contains("zweimal") && b.einblendbar(auf: .verstehen, zeitwechsel: false))
            #expect(!b.einblendbar(auf: .mitmachen, zeitwechsel: false))
            let aktion = Lernreise.Aktion.lektionscheckV1(ort, k.stufe, 0, id, .schritt, 0)
            try #require(h.anwenden(aktion, zeit: 102) == true)
            #expect(!h.verfügbar(b, jetzt: 102))
            let neu = try technikWeg(h, id)
            #expect(h.verfügbar(neu, jetzt: 102) && neu.werkRückfrage == nil)
            #expect(!neu.grund.contains("zweimal") && !neu.hatWerkfrage)
        }
    }

    @Test func werkfrageNachUhrwechselNurBeiErneutGueltigerQuelle() throws {
        let id = "sport-3-staffel-v2"
        let k = try #require(Fachaufgaben.nachID[id]?.karte)
        for ort in Reisekanton.allCases {
            var h = try startheft(k, ort)
            try werkRunde(&h, karte: k, beginn: 100)
            let angabe = Lernreise.Aktion.lektionscheckV1(ort, k.stufe, 0, id, .schritt, 0)
            try #require(h.anwenden(angabe, zeit: 86_499) == true)
            try werkRunde(&h, karte: k, beginn: 86_500)
            let weg = try technikWeg(h, id)
            #expect(weg.hatWerkfrage && !weg.grund.contains("Pause"))
            #expect(h.verfügbar(weg, jetzt: 86_500))
            #expect(!h.verfügbar(weg, jetzt: 86_499))
            #expect(!h.verfügbar(weg, jetzt: 86_501, uhrUnsicher: true))
            #expect(!h.verfügbar(weg, jetzt: 0))
            #expect(weg.einblendbar(auf: .selbst, zeitwechsel: false))
            #expect(!weg.einblendbar(auf: .selbst, zeitwechsel: true))
            #expect(!weg.einblendbar(auf: .mitmachen, zeitwechsel: false))
            let eingrenzung = try technikWeg(h, id, unsicher: true)
            #expect(!eingrenzung.hatWerkfrage && eingrenzung.einstieg == .selbst)
            #expect(h.verfügbar(eingrenzung, jetzt: 86_500, uhrUnsicher: true))
            #expect(eingrenzung.grund.contains("Deine Wahl passte."))
        }
    }

    @Test func andererAuftragBrauchtAndereVerbindungenUndKeineVerstecktenBilder() throws {
        for ort in Reisekanton.allCases {
            var streifen = try werkwechsel("technik-6-verbrauch-v2", ort)
            let neu = streifen
            #expect(neu.frage.contains("Vier Papierstreifen") && neu.frage.contains("9 cm"))
            #expect(neu.frage.contains("drei gleichen Überlappungen") && neu.frage.contains("30 cm"))
            #expect(neu.lesestoff == [neu.frage])
            let zeigen = streifen.wechseln(.vergleich, von: neu, aktiv: true)
            let text = try #require(streifen.vergleich)
            let anzahl = 4, länge = 9, ziel = 30
            let stellen = anzahl - 1
            let breite = (anzahl * länge - ziel) / stellen
            #expect(zeigen && breite == 2 && anzahl * länge - stellen * breite == ziel)
            #expect(anzahl * länge - stellen * 3 == 27)
            #expect(text.contains("Jede Überlappung ist \(breite) cm breit."))
            #expect(text.contains("36 cm minus dreimal 2 cm"))
            streifen.zudecken()
            #expect(streifen == neu)

            let dach = try werkwechsel("technik-5-massstab-v2", ort)
            #expect(dach.frage.contains("je zwei Stecklaschen") && dach.frage.contains("weit auseinander"))
            #expect(!dach.frage.contains("Modellbank") && dach.vergleich == nil)
            var bewegung = try werkwechsel("sport-4-beobachtung-v2", ort)
            let anfang = bewegung
            #expect(anfang.frage.contains("Stell dir zwei Figuren vor"))
            let öffnen = bewegung.wechseln(.tipp, von: anfang, aktiv: true)
            let tipp = try #require(bewegung.tipp)
            #expect(öffnen && tipp.contains("zweite Schritt") && bewegung.vergleich == nil)
            #expect(!bewegung.lesestoff.joined().contains("in den Bildern"))
        }
    }
}
