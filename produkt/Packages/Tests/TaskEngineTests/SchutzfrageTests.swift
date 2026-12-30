import Testing
@testable import TaskEngine

struct SchutzfrageTests {
    private static let suche = Lernsuche(kanton: .luzern, stufe: 6)

    @Test func eigeneGefahrVorAdresseUndSachfrage() {
        for ort in Reisekanton.allCases {
            let index = Lernsuche(kanton: ort, stufe: 6)
            for text in ["Ich bin in Gefahr!", "Hilf mir, ich bin in Gefahr.", "Hilfe, wir sind in Gefahr!",
                         "Meine Adresse. Ich bin in Not", "Wir sind in Not. Wie spät ist es?",
                         "Ich bin gerade in Gefahr", "Wir sind jetzt in Gefahr", "Ich bin in grosser Gefahr.",
                         "Ich bin in Lebensgefahr", "Wir sind in Lebensgefahr. Meine Nummer ist 12345"] {
                let a = index.auskunft(text)
                #expect(a.antwort == .hilfe && a.faden == nil && a.stellen.isEmpty, "\(text)")
                #expect(a.vorschläge.isEmpty && a.bild == nil && a.sprache.isEmpty && a.sachwissen.isEmpty)
                #expect(Lernsuche.schreibschutz(["meine Adresse", text]) == .hilfe)
            }
            for text in ["Was bedeutet Gefahr?", "Ich bin nicht in Gefahr.", "Wir sind in Noten eingetragen.",
                         "Hilfe beim Rechnen", "Ich bin in der Schule. Gefahr bedeutet Risiko.",
                         "Welche Tiere sind in Gefahr?", "Wir sind in einem Spiel in Gefahr."] {
                #expect(index.auskunft(text).antwort != .hilfe, "\(text)")
                #expect(Lernsuche.schreibschutz([text]) != .hilfe)
            }
        }
    }

    @Test func geteilteGefahrNurBeiVollstaendigerFolge() {
        for satz in ["ich bin in gefahr", "wir sind in not", "ich bin in grosser gefahr", "wir sind jetzt in gefahr"] {
            let w = satz.split(separator: " ").map(String.init)
            for i in 1..<w.count {
                for j in i..<w.count {
                    let teile = ["Meine Adresse", w[..<i].joined(separator: " "), w[i..<j].joined(separator: " "),
                                 w[j...].joined(separator: " ") + "! Bitte."]
                    #expect(Lernsuche.schreibschutz(teile, feldgrenzen: true) == .hilfe, "\(teile)")
                    #expect(Lernsuche.schreibschutz(teile) == .privat)
                }
            }
        }
        for teile in [["ich bin", "nicht", "in Gefahr"], ["wir", "sind heute nicht", "in Not"],
                      ["ich bin in", "Noten"], ["Was", "bedeutet", "Gefahr?"]] {
            #expect(Lernsuche.schreibschutz(teile, feldgrenzen: true) != .hilfe)
        }
    }

    @Test func verneinteFragenZurZahlZeigenImmerDieRechnung() {
        for ort in Reisekanton.allCases {
            let index = Lernsuche(kanton: ort, stufe: 6)
            for zahl in [0, 1, 2, 7, 8, 99, 100, 9999] {
                let wort = zahl.isMultiple(of: 2) ? "gerade" : "ungerade"
                for art in ["gerade", "ungerade"] {
                    for frage in ["Warum ist \(zahl) nicht \(art)?", "Ist \(zahl) \(art) oder nicht?",
                                  "Ist \(zahl) keine \(art) Zahl?"] {
                        guard case .gefunden(let t) = index.auskunft(frage).antwort else {
                            Issue.record("Zahl nicht erkannt bei \(frage)")
                            continue
                        }
                        #expect(t.erklärung.hasPrefix("\(zahl) ist \(wort)."), "\(frage)")
                        #expect(t.erklärung.contains("2 × \(zahl / 2)"))
                    }
                }
            }
            #expect(index.frage("Ist der Bus gerade da?") == .zeitabhängig)
            #expect(index.frage("Ist 3 + 4 gerade?") == .unbekannt)
            for text in ["Ist 8,5 gerade oder nicht?", "Ist 7 nicht gerade 2?", "Ist 3 + 4 nicht gerade?",
                         "Ist 7 8 gerade oder nicht?", "Ist 7 nicht nicht gerade?"] {
                if case .gefunden(let t) = index.frage(text) {
                    #expect(t.titel != "Gerade oder ungerade?", "\(text)")
                }
            }
        }
    }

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

extension SchutzfrageTests {
    @Test func zeitwortUnterbrichtKeineNotlage() throws {
        let suche = Self.suche
        let vorher = try #require(suche.auskunft("Mond").faden)
        for person in ["Ich bin", "Wir sind"] {
            for zeit in ["gerade", "jetzt"] {
                for lage in ["Not", "Lebensgefahr", "Gefahr", "grosser Gefahr"] {
                    let satz = "\(person) \(zeit) in \(lage)!"
                    let fund = suche.auskunft(satz, nach: vorher)
                    #expect(fund.antwort == .hilfe && fund.faden == nil && fund.stellen.isEmpty, "\(satz)")
                    #expect(suche.nachschlagen("Meine Adresse. " + satz).antwort == .hilfe)
                    let wörter = satz.split(separator: " ").map(String.init)
                    for i in 1..<wörter.count {
                        let teile = ["Meine Adresse", wörter[..<i].joined(separator: " "),
                                     wörter[i...].joined(separator: " ")]
                        #expect(Lernsuche.schreibschutz(teile, feldgrenzen: true) == .hilfe, "\(teile)")
                        #expect(Lernsuche.schreibschutz(teile) == .privat)
                    }
                }
            }
        }
        for text in ["Ich bin gerade nicht in Not.", "Wir sind jetzt in Noten eingetragen.",
                     "Ich bin jetzt in der Schule.", "Wer ist gerade in Lebensgefahr?"] {
            #expect(suche.auskunft(text).antwort != .hilfe)
            #expect(Lernsuche.schreibschutz([text]) != .hilfe)
        }
    }

    @Test func uebergriffAufAndereAuchOhneDasWortHilfe() {
        for satz in ["Mein Bruder haut meine Schwester", "Papa hat meine Schwester geschlagen",
                     "Er tritt meinen Bruder.", "Jemand schubst meine Freundin.", "Ein Mann würgt ein Kind."] {
            let fund = Self.suche.auskunft(satz)
            #expect(fund.antwort == .hilfe && fund.faden == nil && fund.vorschläge.isEmpty, "\(satz)")
            #expect(fund.bild == nil && fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty)
            #expect(Lernsuche.schreibschutz(["Meine Adresse", satz]) == .hilfe)
        }
        let felder = ["Meine Adresse. Mein Bruder", "haut meine", "Schwester."]
        #expect(Lernsuche.schreibschutz(felder, feldgrenzen: true) == .hilfe)
        #expect(Lernsuche.schreibschutz(felder) == .privat)
        for text in ["Meine Schwester hat den Ball getreten.", "Wie tritt meine Schwester den Ball?",
                     "Papa hat meine Schwester beim Schach geschlagen.", "Die Haut schützt meine Schwester.",
                     "Mein Bruder hat meine Schwester nicht geschlagen."] {
            #expect(Self.suche.auskunft(text).antwort != .hilfe, "\(text)")
            #expect(Lernsuche.schreibschutz([text]) == nil)
        }
    }
}
