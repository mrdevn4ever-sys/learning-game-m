import Foundation
import Testing
import TaskEngine

struct HausblattTests {
    @Test func feldgrenzenTrennenKeineVollstaendigenHilferufe() {
        var b = Hausblatt(kanton: .luzern, klasse: 3)
        b.auftrag = "Hilf"
        b.weg = "mir!"
        #expect(b.hinweis == .hilfe)
        b.fassung = "Meine Adresse"
        #expect(b.hinweis == .hilfe)
        b.auftrag = "Ich"
        b.weg = "brauche"
        b.fassung = "Hilfe"
        #expect(b.hinweis == .hilfe)
        b.auftrag = "Mein"
        b.weg = "Name"
        b.fassung = ""
        #expect(b.hinweis == .privat)
        b.auftrag = "Hilf mir bei Brüchen"
        b.weg = "Ich zeichne zwei Teile."
        #expect(b.hinweis == nil)
        b.auftrag = "Was ist eine Blüte?"
        #expect(b.hinweis == nil)
    }

    @Test func verbzusatzGehoertZumSelbenSatzUndIstKeineOrtsangabe() {
        #expect(Auftragswort.ideen("Zähle die Bücher auf dem Tisch.").isEmpty)
        #expect(Auftragswort.ideen("Fasse den Ball. Arbeitet zusammen.").isEmpty)
        #expect(Auftragswort.ideen("Zählt bis zehn! Auf die Plätze.").isEmpty)
        #expect(Auftragswort.ideen("Zähle drei Tiere auf und beschreibe eines.") == [.nennen, .beschreiben])
        #expect(Auftragswort.ideen("Fasse die Geschichte zusammen. Zeichne das Ende.") == [.zusammenfassen, .zeichnen])
        #expect(Auftragswort.ideen("Zähle die Bücher auf dem Tisch auf.") == [.nennen])
    }

    @Test func reineWortwahlOhneAutomatischeDeutung() {
        #expect(Auftragswort.ideen("Nenne zwei Seen, vergleiche ihre Lage und begründe deine Wahl.") ==
            [.nennen, .vergleichen, .begründen])
        #expect(Auftragswort.ideen("Fasse den ganzen Text zusammen.") == [.zusammenfassen])
        #expect(Auftragswort.ideen("Zähle zwei Arten auf und nenne Beispiele.") == [.nennen])
        #expect(Auftragswort.ideen("Übersetze «Vergleiche die Bilder» ins Englische.") == [.übersetzen])
        #expect(Auftragswort.ideen("Markiere „erkläre“ und \"prüfe\".") == [.markieren])
        #expect(Auftragswort.ideen("Ordne die Wörter. Begruende deine Wahl.") == [.ordnen, .begründen])
        for roh in ["Erklärungen beschriften", "Nenne oder erkläre", "Erkläre nicht die Lösung", "«zeichne",
                    "Schätze meine Telefonnummer", "Nenne " + String(repeating: "A", count: 155),
                    "Markiere «nenne» ohne zu rechnen", "Zeichne mein Passwort", "Fasse den Ball."] {
            #expect(Auftragswort.ideen(roh).isEmpty, "\(roh)")
        }
    }

    @Test func beideSituationenMitFestemInhaltsschluesselUndGetrenntenHilfen() throws {
        let schlüssel: [Auftragswort: [String]] = [
            .nennen: ["Heft und Zeitung", "Vier und acht"],
            .beschreiben: ["gelber Kreis", "Lautstärke bleibt gleich"],
            .erklären: ["Seine Höhe kommt dazu", "Würfel hält es"],
            .begründen: ["weil zwei Liter", "bleibt ein Kind übrig"],
            .vergleichen: ["gleich lang", "gleich lang"],
            .ordnen: ["2, 5, 7", "Morgen, Mittag, Abend"],
            .zeichnen: ["links und eines", "in jedem drei Punkte"],
            .berechnen: ["6 Franken", "9 Meter"],
            .schätzen: ["Zusammen etwa 40", "Knapp fünf Franken"],
            .prüfen: ["widerlegt", "4 × 6 = 24"],
            .markieren: ["rote", "singt"],
            .übersetzen: ["Tasche ist rot", "Velo ist blau"],
            .untersuchen: ["dieselbe Starthöhe", "vor und nach dem Falten"],
            .zusammenfassen: ["erreichte das Team den Zug nicht", "bei Regen in der Halle"]
        ]
        #expect(Set(schlüssel.keys) == Set(Auftragswort.allCases))
        var fragen = Set<String>()
        var positionen = [Set<Int>(), Set<Int>()]
        for wort in Auftragswort.allCases {
            #expect(wort.plan.schritte.count == 3)
            #expect(!wort.plan.ziel.isEmpty && !wort.plan.kontrolle.isEmpty)
            var probe = Auftragsprobe(wort)
            for (nummer, teil) in try #require(schlüssel[wort]).enumerated() {
                #expect(probe.neu == (nummer == 1))
                let frisch = fragen.insert(probe.frage.auftrag).inserted
                #expect(frisch)
                #expect(probe.auswahl == nil && !probe.mitHilfe)
                #expect(Set(probe.frage.auswahl).count == 2)
                let funde = probe.frage.auswahl.indices.filter { probe.frage.auswahl[$0].contains(teil) }
                #expect(funde.count == 1)
                let gut = try #require(funde.first)
                positionen[nummer].insert(gut)
                probe.wählen(-1)
                probe.wählen(2)
                probe.prüfen()
                #expect(probe.grund == nil && probe.auswahl == nil)
                probe.wählen(1 - gut)
                #expect(probe.grund == nil)
                probe.prüfen()
                #expect(probe.grund != nil && !probe.passt && probe.mitHilfe)
                probe.weiter()
                #expect(probe.neu == (nummer == 1))
                probe.wählen(gut)
                #expect(probe.grund == nil && !probe.passt)
                probe.prüfen()
                #expect(probe.passt && probe.mitHilfe)
                probe.wählen(1 - gut)
                #expect(probe.auswahl == gut)
                probe.weiter()
            }
            #expect(probe.neu && probe.passt)
        }
        #expect(fragen.count == 28)
        #expect(positionen == [[0, 1], [0, 1]])
    }

    @Test func freieAntwortVergleichtNurDieWoerterUndVertraegtUnicode() {
        var blatt = Hausblatt(kanton: .bern, klasse: 2)
        #expect(blatt.hinweis == .leer && blatt.vergleich == nil)
        blatt.weg = "Grün  und gelb"
        blatt.fassung = "Grün\nund gelb "
        #expect(blatt.vergleich?.contains("dieselben Wörter") == true)
        blatt.fassung = "Grün und gelb und rot."
        #expect(blatt.vergleich?.contains("Wort 4") == true)
        blatt.fassung = "Grün UND gelb"
        #expect(blatt.vergleich?.contains("Wort 2") == true)
        blatt.fassung = " "
        #expect(blatt.vergleich == nil)
        blatt.auftrag = String(repeating: "🚃", count: 160)
        blatt.weg = String(repeating: "Ü", count: 600)
        #expect(blatt.hinweis == nil)
        blatt.weg += "X"
        #expect(blatt.hinweis == .zuLang)
        blatt.weg = ""
        blatt.auftrag += "Y"
        #expect(blatt.hinweis == .zuLang)
        blatt.auftrag = "a" + String(repeating: "\u{301}", count: 700)
        #expect(blatt.hinweis == .zuLang)
    }

    @Test func vorsichtInAllenDreiFeldernUndVorrangBeiGefahr() {
        for feld in [\Hausblatt.auftrag, \Hausblatt.weg, \Hausblatt.fassung] {
            var blatt = Hausblatt(kanton: .luzern, klasse: 3)
            blatt.auftrag = "Nenne zwei Beispiele."
            for text in ["meine Adresse", "ICH HEISSE Test", "079 123 45 67", "a@b.ch", "www.beispiel.ch",
                         "je m’appelle Test", "my name is Test", "Ich wohne dort."] {
                blatt[keyPath: feld] = text
                #expect(blatt.hinweis == .privat, "\(text)")
                #expect(blatt.auftragswörter.isEmpty)
            }
            blatt.weg = "Passwort"
            blatt[keyPath: feld] = "Jemand tut mir weh."
            #expect(blatt.hinweis == .hilfe)
        }
    }

    @Test func alleAktivenSeitenAlsHausaufgabeOhneFremdeJahrgaenge() {
        var themen = Set<String>()
        var paarungen = 0
        for kanton in Reisekanton.allCases {
            var proKanton = Set<String>()
            for klasse in 1...6 {
                var blatt = Hausblatt(kanton: kanton, klasse: klasse)
                blatt.auftrag = "Markiere den Anfang."
                for fach in kanton.fächer(stufe: klasse) {
                    let seiten = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: kanton)
                    #expect(!seiten.isEmpty)
                    paarungen += 1
                    for l in seiten {
                        blatt.thema = l.id
                        #expect(blatt.lektion == l && blatt.hinweis == nil)
                        themen.insert(l.id)
                        proKanton.insert(l.id)
                    }
                }
                blatt.thema = "nmg-3-schatten-v1"
                #expect((blatt.hinweis == nil) == (klasse == 3))
            }
            #expect(proKanton.count == 378)
        }
        #expect(themen.count == 390)
        #expect(paarungen == 120)
    }

    @Test func vorschlagBleibtImEigenenLernmaterial() {
        let index = Lernsuche(kanton: .luzern, stufe: 3)
        var blatt = Hausblatt(kanton: .luzern, klasse: 3)
        blatt.auftrag = "Warum entsteht ein Schatten?"
        #expect(blatt.themenvorschläge(in: index).map(\.id) == ["nmg-3-schatten-v1"])
        var anderes = Hausblatt(kanton: .bern, klasse: 2)
        anderes.auftrag = blatt.auftrag
        #expect(anderes.themenvorschläge(in: index).isEmpty)
        blatt.weg = "mein Name"
        #expect(blatt.themenvorschläge(in: index).isEmpty)
        blatt.weg = ""
        blatt.auftrag = "Warum entsteht ein Schatten auf dem Mars?"
        #expect(blatt.themenvorschläge(in: index).isEmpty)
    }

    @Test func verneinteUndAlternativeAuftraegeFuehrenZuKeinerVorauswahl() {
        for text in ["Nenne weder Tiere noch Pflanzen.", "Anstatt zu zeichnen, beschreibe den Baum.",
                     "Erkläre keinesfalls den Schluss.", "Entweder zeichnen, sonst markieren."] {
            #expect(Auftragswort.ideen(text).isEmpty)
        }
        #expect(Auftragswort.ideen("Übersetze «weder rot noch grün».") == [.übersetzen])
        #expect(Auftragswort.ideen("Nenne zwei Tiere und zeichne eines.") == [.nennen, .zeichnen])
    }
}
