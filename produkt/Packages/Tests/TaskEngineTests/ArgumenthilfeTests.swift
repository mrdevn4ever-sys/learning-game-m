import Testing
import TaskEngine

struct ArgumenthilfeTests {
    @Test func hilferufVorWortvergleichUndGemerkterFassung() {
        for teil in Argumenthilfe.Teil.allCases {
            var a = Argumenthilfe()
            for _ in 0..<2 {
                a.ändern(teil, "Das ist meine Idee.")
                a.merken()
                a.ändern(teil, "Meine Telefonnummer")
                #expect(a.schutz == .privat)
                a.prüfen()
                a.merken()
                #expect(!a.geprüft && a.änderung(teil) == nil)
                #expect(a.vorher(teil) == "Das ist meine Idee.")
                a.ändern(teil, "Hilf mir!")
                #expect(a.schutz == .hilfe)
                a.prüfen()
                a.merken()
                #expect(a.befund(teil) == nil && a.vorher(teil) == "Das ist meine Idee.")
                a.ändern(teil, "Wir wollen Ruhe.")
                a.prüfen()
                #expect(a.schutz == nil && a.geprüft && a.änderung(teil) == .anders)
                a.wechseln()
            }
        }
        var b = Argumenthilfe()
        b.ändern(.meinung, "Hilf")
        b.ändern(.grund, "mir")
        #expect(b.schutz == .hilfe)
        b.ändern(.meinung, "Meine Adresse")
        b.ändern(.einwand, "hilf mir")
        b.merken()
        #expect(b.schutz == .hilfe && !b.hatVergleich)
        b.verwerfen()
        #expect(b.schutz == nil && !b.hatEntwürfe)
    }

    @Test func erstNachVergleichNurBeobachtbareTextmerkmale() {
        var blatt = Argumenthilfe()
        #expect(!blatt.hatText && !blatt.hatEntwürfe)
        blatt.ändern(.meinung, "Wir wollen Ruhe.")
        #expect(blatt.befund(.meinung) == nil)
        blatt.prüfen()
        #expect(blatt.befund(.meinung) == .offen)
        #expect(blatt.befund(.grund) == .leer)
        #expect(blatt.befund(.beispiel) == .leer)
        #expect(blatt.befund(.einwand) == .leer)
        blatt.ändern(.grund, "…")
        #expect(blatt.befund(.meinung) == nil)
        blatt.prüfen()
        #expect(blatt.befund(.grund) == .ohneWort)
        blatt.ändern(.grund, "Weil der Mond aus Käse ist.")
        blatt.ändern(.beispiel, "Zum Beispiel am Dienstag.")
        blatt.ändern(.einwand, "Aber wie wäre es mit Musik?")
        blatt.prüfen()
        #expect(blatt.befund(.grund) == .signal("weil"))
        #expect(blatt.befund(.beispiel) == .signal("beispiel"))
        #expect(blatt.befund(.einwand) == .signal("aber"))
        blatt.ändern(.grund, "Weil der Mond aus Käse ist.")
        #expect(blatt.geprüft)
        blatt.ändern(.grund, "Mittlerweile ist es ruhiger.")
        blatt.prüfen()
        #expect(blatt.befund(.grund) == .offen)
    }

    @Test func wiederholteWortfolgeUndSinnveraenderndeVerneinungGetrennt() {
        var a = Argumenthilfe()
        a.ändern(.meinung, "Wir wollen Musik.")
        for variante in ["wir wollen musik", "\n Wir   wollen Musik!", "WIR WOLLEN MUSIK?"] {
            a.ändern(.grund, variante)
            a.prüfen()
            #expect(a.befund(.grund) == .wiederholt(.meinung))
            #expect(a.befund(.meinung) == .wiederholt(.grund))
        }
        for variante in ["Wir wollen keine Musik.", "Wir wollen nie Musik.", "Wir wollen nicht Musik."] {
            a.ändern(.einwand, variante)
            a.prüfen()
            #expect(a.befund(.einwand) == .verneinung(.meinung))
        }
        a.ändern(.meinung, "Wir warten schon.")
        a.ändern(.grund, "Wir warten schön.")
        a.prüfen()
        #expect(a.befund(.grund) == .offen)
        a.ändern(.grund, "Nicht.")
        a.ändern(.einwand, "Nie.")
        a.prüfen()
        #expect(a.befund(.einwand) == .offen)
    }

    @Test func alleAuftraegeHabenGetrennteHilfenUndEineNeueSituation() throws {
        var fragen = Set<String>()
        var modelle = Set<String>()
        for thema in Argumenthilfe.Thema.allCases {
            var a = Argumenthilfe(thema: thema)
            for folge in [false, true] {
                #expect(a.folge == folge)
                fragen.insert(a.auftrag.frage)
                for teil in Argumenthilfe.Teil.allCases {
                    let idee = a.auftrag.idee(teil)
                    #expect(!idee.isEmpty)
                    modelle.insert(idee)
                    a.ändern(teil, idee)
                    a.prüfen()
                    #expect(a.befund(teil) != .wortfolgeWieImBeispiel)
                    #expect(a.hilfe(teil).isEmpty)
                    a.helfen(teil)
                    #expect(a.hilfe(teil) == [teil.tipp])
                    a.helfen(teil)
                    #expect(a.hilfe(teil) == [teil.tipp, teil.anfang])
                    a.ändern(teil, teil.anfang)
                    a.prüfen()
                    #expect(a.befund(teil) == .satzanfang)
                    a.helfen(teil)
                    a.helfen(teil)
                    #expect(a.stufe(teil) == 3)
                    let letzte = try #require(a.hilfe(teil).last)
                    #expect(letzte.contains(idee))
                    a.ändern(teil, idee.uppercased())
                    a.prüfen()
                    #expect(a.befund(teil) == .wortfolgeWieImBeispiel)
                    a.ändern(teil, "Nicht " + idee)
                    a.prüfen()
                    #expect(a.befund(teil) == .verneinungZumBeispiel)
                    a.ändern(teil, "")
                }
                a.wechseln()
            }
        }
        #expect(fragen.count == 8)
        #expect(modelle.count == 32)
    }

    @Test func fassungBleibtBisZumAusdruecklichenErsetzenOderVerwerfen() {
        var a = Argumenthilfe()
        a.ändern(.meinung, "  ")
        a.merken()
        #expect(!a.hatVergleich)
        a.ändern(.meinung, "Wir wollen Ruhe.")
        a.ändern(.beispiel, "Auf der Bank.")
        a.ändern(.einwand, "Und das Singen?")
        a.merken()
        #expect(a.änderung(.meinung) == .gleich)
        a.ändern(.meinung, "Wir wollen keine Ruhe.")
        a.ändern(.grund, "Wir üben einen Kanon.")
        a.ändern(.beispiel, "auf der Bank!")
        a.ändern(.einwand, "")
        #expect(a.änderung(.meinung) == .verneinung)
        #expect(a.änderung(.grund) == .neu)
        #expect(a.änderung(.beispiel) == .form)
        #expect(a.änderung(.einwand) == .entfernt)
        #expect(a.vorher(.meinung) == "Wir wollen Ruhe.")
        a.ändern(.meinung, "Wir singen zusammen.")
        #expect(a.änderung(.meinung) == .anders)
        a.merken()
        #expect(a.vorher(.meinung) == "Wir singen zusammen.")
        a.wechseln()
        #expect(!a.hatVergleich && !a.hatText)
        a.ändern(.grund, "Heute kommt Besuch.")
        a.helfen(.grund)
        a.prüfen()
        a.wechseln()
        #expect(a.text(.grund) == "Wir üben einen Kanon.")
        #expect(a.stufe(.grund) == 0 && !a.geprüft)
        a.wechseln()
        #expect(a.text(.grund) == "Heute kommt Besuch.")
        #expect(a.stufe(.grund) == 1 && a.geprüft)
        a.verwerfen()
        #expect(!a.hatEntwürfe && !a.hatVergleich && !a.folge)
        a.wechseln()
        #expect(!a.hatText && !a.geprüft && a.stufe(.grund) == 0)
    }

    @Test func hilfeNachDemSchreibenAendertKeineBeobachtungRueckwirkend() {
        var a = Argumenthilfe(thema: .garten)
        let vorher = a.auftrag.idee(.grund)
        a.ändern(.grund, vorher)
        a.prüfen()
        let beobachtung = a.befund(.grund)
        for _ in 0..<3 { a.helfen(.grund) }
        #expect(a.befund(.grund) == beobachtung)
        a.ändern(.grund, vorher.uppercased() + "!")
        a.prüfen()
        #expect(a.befund(.grund) == beobachtung)
        a.ändern(.grund, "")
        a.ändern(.grund, vorher)
        a.prüfen()
        #expect(a.befund(.grund) == .wortfolgeWieImBeispiel)
    }

    @Test func zuLangeEingabeErsetztDenEntwurfNichtDurchEinenAusschnitt() {
        var a = Argumenthilfe()
        let voll = String(repeating: "ö", count: 240)
        let passt = a.ändern(.grund, voll)
        #expect(passt)
        for text in [voll + "A", "A" + String(repeating: "\u{301}", count: 1_024)] {
            let angenommen = a.ändern(.grund, text)
            #expect(!angenommen)
            #expect(a.text(.grund) == voll)
        }
    }

    @Test func satzstellenInAllenVierFeldernStattBlossemSignalwort() throws {
        let fragen: [(Argumenthilfe.Teil, String)] = [
            (.meinung, "dein Vorschlag"), (.grund, "warum dein Vorschlag"),
            (.beispiel, "deiner Szene"), (.einwand, "die andere Person")
        ]
        for (teil, frage) in fragen {
            for anderes in Argumenthilfe.Teil.allCases where anderes != teil {
                var a = Argumenthilfe(thema: .pause)
                a.ändern(anderes, "Was wünschen wir uns?\nWir wollen Musik.")
                a.ändern(teil, "WIR wollen   Musik! Aber wie wäre es mit einer Ruhezone?")
                #expect(a.befund(teil) == nil)
                a.prüfen()
                let b = try #require(a.befund(teil))
                #expect(b == .satzvergleich(anderes, hier: 1, dort: 2, verneinung: false))
                let tipp = b.hinweis(teil)
                #expect(tipp.contains("Satz 1 mit Satz 2") && tipp.contains(anderes.titel))
                #expect(tipp.contains(frage) && !tipp.contains("Musik") && !tipp.contains("Ruhezone"))
                #expect(a.befund(anderes) == .satzvergleich(teil, hier: 2, dort: 1, verneinung: false))
            }
        }
    }

    @Test func verneinungImEinwandNichtAlsUrteilUeberDenText() throws {
        var a = Argumenthilfe()
        a.ändern(.meinung, "Wir wollen Musik.")
        a.ändern(.grund, "Wir können tanzen.")
        a.ändern(.einwand, "Wir können tanzen. Wir wollen keine Musik. Aber wie geht das?")
        a.prüfen()
        let b = try #require(a.befund(.einwand))
        #expect(b == .satzvergleich(.meinung, hier: 2, dort: 1, verneinung: true))
        #expect(b.hinweis(.einwand).contains("Was ändert sich dadurch?"))
        a.merken()
        a.ändern(.einwand, "Wir können tanzen. Wir wollen Musik. Aber wie geht das?")
        #expect(a.änderung(.einwand) == .verneinung && a.befund(.einwand) == nil)
        a.prüfen()
        #expect(a.befund(.einwand) == .satzvergleich(.meinung, hier: 2, dort: 1, verneinung: false))
        a.wechseln()
        a.prüfen()
        #expect(a.befund(.einwand) == .leer)
        a.wechseln()
        a.ändern(.beispiel, "Hilf mir!")
        a.prüfen()
        #expect(a.schutz == .hilfe && a.befund(.einwand) == nil)
    }

    @Test func keineTeilsatztrefferUndKeineGeratenenSatznummern() {
        var a = Argumenthilfe()
        a.ändern(.meinung, "Wir wollen Musik.")
        for einwand in [
            "Wir wollen Musik hören. Aber wann?", "Aber wir wollen Musik. Heute auch.",
            "Wir wollen z. B. Musik. Aber wann?", "Am 3. Mai. Wir wollen Musik. Aber wann?",
            "«Wir wollen Musik.» Aber wer sagt das?", "Wir wollen Musík. Aber wann?"
        ] {
            a.ändern(.einwand, einwand)
            a.prüfen()
            #expect(a.befund(.einwand) == .signal("aber"))
        }
        a.ändern(.meinung, "Mehr Musik!")
        a.ändern(.einwand, "Mehr Musik? Aber wohin mit der Band?")
        a.prüfen()
        #expect(a.befund(.einwand) == .signal("aber"))
    }
}
