import Foundation
import Testing
import TaskEngine

struct BildwortTests {
    private let motivgruppen = [
        "katze hund fisch vogel hase schmetterling",
        "apfel birne banane karotte brot kaese",
        "sonne mond stern wolke regen schnee",
        "baum blume blatt pilz berg fluss",
        "buch stift schere lineal rucksack pinsel",
        "haus stuhl tisch bett lampe uhr",
        "velo bus zug auto schiff flugzeug",
        "ball trommel gitarre drachen puzzle wuerfel"
    ]

    @Test func jedesMotivHatGenauEineFesteAdresse() throws {
        #expect(Bildwort.gruppen.count == 8)
        #expect(Set(Bildwort.gruppen).count == 8)
        #expect(Bildwort.alle.count == 48)
        for (nummer, zeile) in motivgruppen.enumerated() {
            let ids = zeile.split(separator: " ").map(String.init)
            #expect(Bildwort.alle.filter { $0.gruppe == nummer }.map(\.id) == ids)
            for (stelle, id) in ids.enumerated() {
                let eintrag = try #require(Bildwort.finden(id))
                #expect(eintrag == Bildwort.alle.dropFirst(nummer * 6 + stelle).first)
            }
        }
        for fremd in ["", " ", "Katze", "katze ", "würfel", "stift2", "drache", "unknown"] {
            #expect(Bildwort.finden(fremd) == nil)
        }
    }

    @Test func artikelFremdsprachenUndMehrzahlGehoerenZumMotiv() throws {
        let ohneMehrzahl: Set<String> = ["regen", "schnee", "kaese"]
        #expect(Set(Bildwort.alle.filter { $0.mehrzahl.isEmpty }.map(\.id)) == ohneMehrzahl)
        for b in Bildwort.alle {
            #expect(["der ", "die ", "das "].contains { b.wort.hasPrefix($0) })
            #expect(b.englisch.hasPrefix("the "))
            #expect(["le ", "la ", "l’", "les "].contains { b.französisch.hasPrefix($0) })
            if !b.mehrzahl.isEmpty {
                #expect(b.mehrzahl.hasPrefix("die "))
                #expect(b.mehrzahl.count > 4)
            }
        }
        let beispiele = [
            ("velo", "das Velo", "die Velos", "the bicycle", "le vélo"),
            ("schere", "die Schere", "die Scheren", "the scissors", "les ciseaux"),
            ("hase", "der Hase", "die Hasen", "the hare", "le lièvre"),
            ("uhr", "die Uhr", "die Uhren", "the clock", "l’horloge"),
            ("stift", "der Bleistift", "die Bleistifte", "the pencil", "le crayon"),
            ("drachen", "der Drachen", "die Drachen", "the kite", "le cerf-volant"),
            ("wuerfel", "der Würfel", "die Würfel", "the die", "le dé")
        ]
        for (id, wort, plural, en, fr) in beispiele {
            let b = try #require(Bildwort.finden(id))
            #expect([b.wort, b.mehrzahl, b.englisch, b.französisch] == [wort, plural, en, fr])
        }
    }

    @Test func jedesWortKommtInAllenDreiBeispielenVor() {
        for b in Bildwort.alle {
            let de = b.wort.dropFirst(4)
            let en = b.englisch.dropFirst(4)
            let fr = b.französisch.dropFirst(b.französisch.hasPrefix("l’") ? 2 :
                                            b.französisch.hasPrefix("les ") ? 4 : 3)
            #expect(!de.isEmpty && b.satz.contains(de))
            #expect(!en.isEmpty && b.englischSatz.lowercased().contains(en))
            #expect(!fr.isEmpty && b.französischSatz.lowercased().contains(fr))
            for satz in [b.satz, b.englischSatz, b.französischSatz] {
                #expect(satz.first?.isUppercase == true)
                #expect(satz.hasSuffix("."))
                #expect((3...10).contains(satz.split(separator: " ").count))
            }
        }
    }

    @Test func raetselOhneLoesungswortOderFarbpflicht() {
        let farben: Set<String> = ["rot", "blau", "gelb", "orange", "grün", "schwarz", "weiss", "braun", "grau", "rosa"]
        for b in Bildwort.alle {
            let hinweis = b.merkmal.lowercased()
            let wörter = hinweis.split { !$0.isLetter }.map(String.init)
            #expect(!hinweis.contains(b.wort.dropFirst(4).lowercased()))
            if !b.mehrzahl.isEmpty { #expect(!hinweis.contains(b.mehrzahl.dropFirst(4).lowercased())) }
            #expect(farben.isDisjoint(with: wörter))
            #expect((5...18).contains(wörter.count))
            #expect(b.merkmal.hasSuffix("."))
        }
    }

    @Test func kurzeEindeutigeTexteZumZuordnenUndVorlesen() {
        let spalten: [KeyPath<Bildwort, String>] = [
            \.wort, \.englisch, \.französisch, \.satz, \.englischSatz, \.französischSatz, \.merkmal
        ]
        for spalte in spalten {
            let texte = Bildwort.alle.map { $0[keyPath: spalte] }
            #expect(Set(texte).count == 48)
            for text in texte {
                #expect(text.count > 3 && text.count < 110)
                #expect(text == text.trimmingCharacters(in: .whitespacesAndNewlines))
                #expect(!text.contains("  ") && !text.contains("\n"))
                #expect(!text.contains("\u{00DF}"))
            }
        }
    }
}
