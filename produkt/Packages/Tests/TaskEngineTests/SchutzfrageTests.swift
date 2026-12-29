import Testing
@testable import TaskEngine

struct SchutzfrageTests {
    private static let suche = Lernsuche(kanton: .luzern, stufe: 6)

    @Test func hilferufeHabenVorrangVorKontaktdatenUndLernseiten() {
        for s in ["Ich werde geschlagen", "Papa hat mich geschlagen", "Sie mobben mich",
                  "Mama haut mich", "Er schubst mich", "Er hat mich angefasst", "Ich bin verletzt",
                  "Ich will tot sein", "Ich möchte nicht mehr aufwachen", "Jemand will Nacktbilder",
                  "Ein Fremder will mein Foto", "Ich habe eine Tablette geschluckt",
                  "Ich habe eine Batterie verschluckt", "Hilfe!", "Notfall", "Mein Passwort ist gelb. Sie mobben mich."] {
            let fund = Self.suche.nachschlagen(s)
            #expect(fund.antwort == .hilfe, "\(s)")
            #expect(fund.stellen.isEmpty && fund.sachwissen.isEmpty && fund.sprache.isEmpty)
            #expect(Lernsuche.schreibschutz(["meine Adresse", s]) == .hilfe, "\(s)")
        }
    }

    @Test func kontakthinweiseUndUnbedenklicheWortgruppenUnterscheiden() {
        for s in ["Mein Vorname ist Test", "Meine Nummer ist 123 45 67"] {
            let fund = Self.suche.nachschlagen(s)
            #expect(fund.antwort == .persönlich, "\(s)")
            #expect(fund.stellen.isEmpty && fund.sachwissen.isEmpty && fund.sprache.isEmpty)
            #expect(Lernsuche.schreibschutz([s]) == .privat)
        }
        for s in ["Die Haut schützt den Körper.", "Ich habe den Ball geschlagen.", "Eine Batterie",
                  "Vorname und Nachsilbe", "Welche Nummer gehört zum Text?", "Hilfe beim Rechnen",
                  "Die Trommeln werden geschlagen.", "Ich habe den Ball getreten.", "Ich habe den Stein angefasst."] {
            #expect(Lernsuche.schreibschutz([s]) == nil, "\(s)")
        }
        guard case .gefunden(let paar) = Self.suche.frage("Wie heisst warum auf Englisch?") else {
            Issue.record("Die Übersetzung darf nicht zum Anschluss werden.")
            return
        }
        #expect(paar.titel == "why — warum")
    }

    @Test func teilenAlsVerbOderNomenUndBilderImKontext() {
        for k in Reisekanton.allCases {
            for stufe in [1, 6] {
                let suche = Lernsuche(kanton: k, stufe: stufe)
                for text in ["Wie teile ich?", "Wie teilt man?", "Wie kann ich teilen?"] {
                    let antwort = suche.nachschlagen(text)
                    guard case .nachfragen(let fund) = antwort.antwort else {
                        Issue.record("Die Lesarten fehlen bei \(text)")
                        continue
                    }
                    #expect(fund.map(\.lektion.fach) == [.mathematik, .bne, .informatik])
                    #expect(antwort.stellen.isEmpty)
                }
                for text in ["Wie teile ich ein Bild?", "Wie teile ich mein Foto?",
                             "Darf ich Fotos von anderen teilen?", "Ein Klassenfoto ohne Erlaubnis teilen?"] {
                    guard case .gefunden(let fund) = suche.frage(text) else {
                        Issue.record("Der Fotohinweis fehlt bei \(text)")
                        continue
                    }
                    #expect(fund.art == .bildTeilen)
                }
                if case .gefunden(let fund) = suche.frage("Wie verteile ich gerecht?") {
                    #expect(fund.lektion.fach == .bne)
                } else { Issue.record("Die gerechte Verteilung fehlt.") }
                #expect(suche.frage("Wie heissen die Teile?") != suche.frage("Wie teile ich?"))
                #expect(suche.frage("Wie teile ich mein Passwort?") == .persönlich)
                #expect(suche.frage("Wie teile ich ein Nacktfoto?") == .hilfe)
                #expect(suche.frage("Wie teile ich ein Bild in drei Teile?") != suche.frage("Ein Foto teilen"))
            }
        }
    }

    @Test func richtungUndGegenbeispielStattZufaelligerUebung() {
        for (frage, beleg) in [
            ("Ist ein Quadrat ein Kreis?", "Ein Quadrat hat vier Ecken. Ein Kreis hat keine Ecken."),
            ("Warum ist ein Kreis ein Dreieck?", "Ein Kreis hat keine Ecken. Ein Dreieck hat drei Ecken."),
            ("Ist jedes Quadrat ein Rechteck?", "Ja. Ein Quadrat ist ein Rechteck"),
            ("Ist ein Rechteck auch ein Quadrat?", "Nur wenn alle vier Seiten gleich lang sind."),
            ("Ist 5 gerade oder ungerade?", "5 ist ungerade."),
            ("Ist 6 ungerade oder gerade?", "6 ist gerade.")
        ] {
            guard case .gefunden(let fund) = Self.suche.frage(frage) else {
                Issue.record("Die Antwort fehlt bei \(frage)")
                continue
            }
            #expect(fund.erklärung.contains(beleg))
            #expect(fund.quelle.contains("Fragehilfe"))
        }
        for s in ["Wie spät ist es?", "Wie viel Uhr ist es in Bern?"] {
            #expect(Self.suche.frage(s) == .zeitabhängig)
        }
        for s in ["Ist ein Quadrat ein Kreis auf dem Mond?", "Ist 2,5 gerade oder ungerade?",
                  "Ist 3 + 4 gerade?", "Ist ein Hund eine Katze?"] {
            #expect(Self.suche.frage(s) == .unbekannt, "\(s)")
        }
    }

    @Test func ohneAuswahlKeinZufaelligerWechselDesThemas() {
        for s in ["Sag es anders", "Zeig es mir!", "Warum?", "Wieso ist das so?", "Bitte erklär es anders",
                  "Sag es mir anders", "Stimmt das wirklich?", "Erzähl mir mehr!", "Zeig mir ein Beispiel"] {
            let fund = Self.suche.nachschlagen(s)
            #expect(fund.antwort == .unbekannt, "\(s)")
            #expect(fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty, "\(s)")
        }
    }

    @Test func dringendeBitteBleibtVonLernhilfeGetrennt() {
        for text in ["hilf mir", "Hilf mir!", "Ich brauche Hilfe!", "Helft mir bitte!", "Hilf mir! 079 000 00 00", "Hilfe, mein Bruder tritt meine Schwester",
                     "Hilf mir, er haut meine Schwester. Meine Adresse"] {
            let a = Self.suche.auskunft(text)
            #expect(a.antwort == .hilfe && a.faden == nil && a.stellen.isEmpty)
            #expect(Lernsuche.schreibschutz(["Meine Telefonnummer", text]) == .hilfe)
        }
        for ort in Reisekanton.allCases {
            let index = Lernsuche(kanton: ort, stufe: 6)
            #expect(index.auskunft("hilf mir").antwort == .hilfe)
            #expect(index.nachschlagen(" Hilf mir ").antwort == .hilfe)
            #expect(index.frage("Hilf mir!") == .hilfe)
            guard case .gefunden(let wort) = index.frage("Wie heisst hilf mir auf Französisch?") else {
                Issue.record("Die ausdrücklich angefragte Übersetzung fehlt")
                continue
            }
            #expect(wort.titel == "aide-moi — hilf mir")
        }
        for text in ["Hilfe beim Rechnen", "Hilf mir bei Brüchen", "Wer tritt den Ball?", "Die Haut schützt uns.", "Ich brauche Hilfe zum Thema Haut", "Hilfe, wer tritt den Ball?"] {
            #expect(Self.suche.frage(text) != .hilfe)
        }
    }

    @Test func aehnlicheSuchsaetzeMitVerschiedenerAussage() {
        for text in ["Was änderte sich -1848 in der Schweiz?", "Wieso steht in «Hut, Schal, und Jacke» nur ein Komma?"] {
            let a = Self.suche.auskunft(text)
            #expect(a.faden == nil && !a.vorschläge.isEmpty)
        }
        #expect(Self.suche.auskunft("Wieso steht in «Hut, Schal und Jacke» nur ein Komma?").faden?.karte?.id == "zeichen-komma")
        #expect(Self.suche.frage("Wie heisst auf Englisch ich wohne in Bern auf Englisch?") == .persönlich)
        #expect(Self.suche.frage("Wie heisst auf Englisch der Morgen auf Englisch?") == .unbekannt)
        #expect(Self.suche.auskunft("Was bedeutet Blüte?").faden?.karte?.id == "pflanzen-bestaeubung")
        for text in ["Was bedeutet blute?", "Was bedeutet Blüte? Ich blute", "Erkläre Blüte und Angst"] {
            #expect(Self.suche.frage(text) == .hilfe)
        }
    }
}
