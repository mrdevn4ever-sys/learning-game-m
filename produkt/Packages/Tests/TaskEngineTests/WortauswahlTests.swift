import Testing
import TaskEngine

struct WortauswahlTests {
    private static let bern = Lernsuche(kanton: .bern, stufe: 4)
    private static let luzern = Lernsuche(kanton: .luzern, stufe: 6)

    private func wort(_ frage: String, in suche: Lernsuche) -> String? {
        guard case .gefunden(let t) = suche.frage(frage), case .wort = t.art else { return nil }
        return t.titel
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
