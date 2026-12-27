import Testing
import TaskEngine

struct FragehilfeAlltagTests {
    private static let lu = Lernsuche(kanton: .luzern, stufe: 5)
    private static let be = Lernsuche(kanton: .bern, stufe: 3)

    private func fund(_ frage: String, in suche: Lernsuche = Self.lu) -> Lernsuche.Treffer? {
        guard case .gefunden(let treffer) = suche.frage(frage) else { return nil }
        return treffer
    }

    @Test func spracheVorDemAusdruckUndMehrwortgruppen() {
        #expect(fund("Wie sagt man auf Englisch «guten Morgen»?")?.titel == "good morning — guten Morgen")
        #expect(fund("Was heisst auf Deutsch «I can't»?")?.titel == "I can’t — ich kann nicht")
        #expect(fund("Wie heisst auf Französisch das Fahrrad?", in: Self.be)?.titel == "un vélo — ein Velo")
        #expect(fund("Wie sagt man auf Französisch «ich wohne»?", in: Self.be)?.titel == "j’habite — ich wohne")
        #expect(Self.be.frage("Wie sagt man auf Englisch guten Morgen?") == .unbekannt)
        #expect(Self.lu.frage("Wie sagt man auf Französisch ich wohne in Luzern?") == .persönlich)
    }

    @Test func warumUndUebersetzungsrichtung() {
        #expect(Self.lu.frage("Warum?") == .unbekannt)
        #expect(fund("Wie heisst warum auf Englisch?")?.titel == "why — warum")
        #expect(fund("Was heisst pourquoi auf Deutsch?")?.titel == "pourquoi — warum")
        #expect(Self.lu.frage("Was heisst gelb auf Deutsch?") == .unbekannt)
        #expect(Self.lu.frage("Was heisst gelb auf Französisch und Englisch?") == .unbekannt)
        #expect(fund("Was heisst où auf Deutsch?")?.titel == "où — wo")
        #expect(Self.lu.frage("Was heisst ou auf Deutsch?") == .unbekannt)
    }

    @Test func erklaerungenStattZufaelligerBeispiele() {
        for frage in ["Wozu braucht eine Pflanze Wurzeln?", "Warum brauchen Pflanzen Wurzeln?"] {
            #expect(fund(frage)?.lektion.id == "nmg-1-pflanze-v1")
            #expect(fund(frage)?.erklärung.contains("Wasser") == true)
        }
        #expect(fund("Warum entsteht ein Schatten?")?.lektion.id == "nmg-3-schatten-v1")
        #expect(Self.lu.frage("Warum steht die Dose auf dem Tisch?") == .unbekannt)
        #expect(Self.lu.frage("Warum brauchen Pflanzen Wurzeln auf dem Mond?") == .unbekannt)
    }

    @Test func schweizerAusdrueckeMitBeispielseite() {
        for (frage, antwort) in [("Was ist ein Znüni?", "Vormittag"), ("Was ist ein Guetzli?", "Keks"),
                                ("Was bedeutet Billett?", "Fahrkarte"), ("Was ist ein Velo?", "Fahrrad"),
                                ("Was ist Retourgeld?", "zurück")] {
            let treffer = fund(frage)
            #expect(treffer?.erklärung.contains(antwort) == true, "\(frage)")
            #expect(treffer?.quelle.contains("Fragehilfe") == true)
        }
        #expect(fund("Wie heissen Fahrkarten auf Englisch?")?.titel == "tickets — Billette")
        #expect(Self.lu.frage("Wie viel kostet ein Billett heute?") == .zeitabhängig)
    }

    @Test func geradeAlsZahlLinieOderZeit() {
        #expect(fund("Warum ist 7 eine gerade Zahl?")?.erklärung.contains("7 ist ungerade") == true)
        #expect(fund("Ist 0 gerade?")?.erklärung.contains("0 ist gerade") == true)
        #expect(fund("Was sind gerade Zahlen?")?.erklärung.contains("ohne Rest") == true)
        #expect(fund("Was ist eine Gerade?")?.lektion.id == "gestalten-1-linie-v1")
        #expect(Self.lu.frage("Ist der Bus gerade da?") == .zeitabhängig)
        #expect(fund("Ist 2,5 eine gerade Zahl?") == nil)
        #expect(fund("Ist 3 + 4 gerade?") == nil)
    }
}
