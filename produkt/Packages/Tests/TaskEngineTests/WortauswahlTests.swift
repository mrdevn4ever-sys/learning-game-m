import Testing
import TaskEngine

struct WortauswahlTests {
    private static let bern = Lernsuche(kanton: .bern, stufe: 4)
    private static let luzern = Lernsuche(kanton: .luzern, stufe: 6)

    private func wort(_ frage: String, in suche: Lernsuche) -> String? {
        guard case .gefunden(let t) = suche.frage(frage), case .wort = t.art else { return nil }
        return t.titel
    }

    @Test func gleichwertigeFormulierungenBeimUebenUndNachschlagen() {
        var varianten = 0
        var paare = 0
        var hilfen = Set<String>()
        var anzahl = 0
        for (fach, ort) in [(Reisefach.englisch, Reisekanton.luzern), (.franzoesisch, .bern)] {
            let suche = Lernsuche(kanton: ort, stufe: 6)
            for stufe in 3...6 {
                for lektion in Lernmaterial.themen(fach: fach, stufe: stufe, kanton: ort) {
                    for w in Wortschatz.für(lektion.id) {
                        anzahl += 1
                        if let t = w.merkhilfe {
                            #expect(!t.isEmpty)
                            hilfen.insert(w.original)
                        }
                        if !w.weitereFormen.isEmpty { paare += 1 }
                        let formen = Set(w.weitereFormen)
                        #expect(formen.count == w.weitereFormen.count)
                        #expect(!formen.contains(w.deutsch))
                        for form in formen {
                            varianten += 1
                            #expect(w.prüfe(form, aufDeutsch: true) == .passend)
                            #expect(w.prüfe(form, aufDeutsch: false) != .passend)
                            #expect(w.prüfe("nicht " + form, aufDeutsch: true) == .vergleichen)
                            let anfrage = "Wie heisst \(form) auf \(fach.titel)?"
                            let e = suche.frage(anfrage)
                            let t: [Lernsuche.Treffer]
                            switch e {
                            case .gefunden(let fund): t = [fund]
                            case .nachfragen(let liste): t = liste
                            default: t = []
                            }
                            #expect(t.contains { $0.art == .wort(w) }, "\(anfrage)")
                        }
                    }
                }
            }
        }
        #expect(anzahl == 219 && paare == 18 && varianten == 26 && hilfen.count == 14)
    }

    @Test func bedeutungswechselIstKeinFluechtigkeitsfehler() throws {
        for (id, original, anders) in [("franzoesisch-4-ort-v1", "sur", "sûr"),
                                       ("franzoesisch-5-ville-zusatz", "où", "ou"),
                                       ("franzoesisch-4-ecole-zusatz", "ferme", "fermé")] {
            let w = try #require(Wortschatz.für(id).first { $0.original == original })
            #expect(w.prüfe(anders, aufDeutsch: false) == .vergleichen)
            #expect(w.merkhilfe?.lowercased().contains("«" + anders + "»") == true)
        }
        let uhr = try #require(Wortschatz.für("englisch-5-uhr-v1").first { $0.original == "half past" })
        #expect(uhr.merkhilfe?.contains("halb drei") == true)
        #expect(uhr.prüfe("halb", aufDeutsch: true) == .vergleichen)
        #expect(uhr.prüfe("eine halbe Stunde vor", aufDeutsch: true) == .vergleichen)
    }

    @Test func artikelUndWortartBleibenErhalten() {
        let be = Self.bern
        for frage in ["Was heisst la montre auf Deutsch?", "Was heisst auf Deutsch «la ferme»?",
                      "Was heisst une ferme?", "la ferme", "Was heisst la livre auf Deutsch?",
                      "Was bedeutet une livre?", "Was bedeutet le livre auf Französisch?"] {
            #expect(be.frage(frage) == .unbekannt, "\(frage)")
            #expect(be.auskunft(frage).faden == nil, "\(frage)")
        }
        for buch in ["le livre", "un livre", "livre"] {
            #expect(wort("Was heisst \(buch) auf Deutsch?", in: be) == "le livre — das Buch")
        }
        #expect(wort("Wie heisst auf Deutsch «une table»?", in: be) == "la table — der Tisch")
        #expect(wort("Was heisst montre auf Deutsch?", in: be) == "montre — zeige")
        #expect(wort("Was heisst ferme auf Deutsch?", in: be) == "ferme — schliesse")
    }

    @Test func akzenteKoennenDieBedeutungAendern() {
        let be = Self.bern
        for frage in ["Was heisst sûr auf Deutsch?", "Was heisst auf Deutsch «SU\u{0302}R»?",
                      "Was bedeutet fermé?", "Was heisst auf Deutsch «fermé»?"] {
            #expect(be.frage(frage) == .unbekannt, "\(frage)")
        }
        #expect(wort("Was heisst sur auf Deutsch?", in: be) == "sur — auf")
        #expect(wort("Was heisst un velo auf Deutsch?", in: be) == "un vélo — ein Velo")
        #expect(wort("Was heisst ma soeur auf Deutsch?", in: be) == "ma sœur — meine Schwester")
        #expect(wort("Was heisst ton prenom auf Deutsch?", in: be) == "ton prénom — dein Vorname")
        #expect(wort("Was heisst où auf Deutsch?", in: Self.luzern) == "où — wo")
        #expect(Self.luzern.frage("Was heisst ou auf Deutsch?") == .unbekannt)
    }

    @Test func dieZielspracheBestimmtDieSuchrichtung() {
        let lu = Self.luzern
        for frage in ["Wie heisst hat auf Englisch?", "Wie sagt man auf Englisch «hat»?",
                      "Wie sagt man auf Englisch «yellow»?"] {
            #expect(lu.frage(frage) == .unbekannt, "\(frage)")
        }
        #expect(wort("Wie heisst der Hut auf Englisch?", in: lu) == "hat — Hut")
        #expect(wort("Was heisst hat auf Deutsch?", in: lu) == "hat — Hut")
        #expect(wort("Wie heissen Fahrkarten auf Englisch?", in: lu) == "tickets — Billette")
        #expect(Self.bern.frage("Was heisst Fahrrad auf Deutsch?") == .unbekannt)
        #expect(wort("Wie heisst das Fahrrad auf Französisch?", in: Self.bern) == "un vélo — ein Velo")
        #expect(Self.bern.frage("Was heisst la ferme auf Deutsch? Ich blute") == .hilfe)
        #expect(lu.frage("Wie heisst hat auf Englisch? Ich wohne in Bern") == .persönlich)
    }
}
