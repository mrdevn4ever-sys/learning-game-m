import Testing
import TaskEngine

struct FragefadenTests {
    @Test func rueckwegUeberAlleRedaktionellenVerweise() {
        var anzahl = 0
        for k in Wissensbibliothek.karten {
            let erste = Fragefaden(k, sicht: .zeigen)
            for n in k.verwandte {
                var p = Wissensrückweg()
                let nächste = Fragefaden(n, sicht: .warum)
                p.wechseln(von: erste, zu: nächste)
                #expect(p.vorher == erste)
                p.wechseln(von: nächste, zu: Fragefaden(n, sicht: .anders))
                #expect(p.anzahl == 1)
                let zurück = p.zurück()
                #expect(zurück == erste && p.vorher == nil)
                anzahl += 1
            }
        }
        #expect(anzahl == 240)
    }

    @Test func rueckwegVermeidetKreiseUndVerwirftFruehereZiele() throws {
        let karten = try #require(Wissensbibliothek.themen(.region).first?.karten)
        try #require(karten.count >= 3)
        let a = Fragefaden(karten[0]), b = Fragefaden(karten[1]), c = Fragefaden(karten[2])
        var p = Wissensrückweg()
        p.wechseln(von: a, zu: b)
        p.wechseln(von: b, zu: c)
        #expect(p.anzahl == 2 && p.vorher == b)
        p.wechseln(von: c, zu: b)
        #expect(p.anzahl == 1 && p.vorher == a)
        p.wechseln(von: b, zu: a)
        #expect(p.anzahl == 0)
        p.wechseln(von: a, zu: c)
        p.wechseln(von: nil, zu: b)
        #expect(p.vorher == nil)
    }

    private static let lu = Lernsuche(kanton: .luzern, stufe: 6)
    private static let be = Lernsuche(kanton: .bern, stufe: 1)

    @Test func sechzigNeueBeispieleMitVerdeckterAntwortInBeidenReihenfolgen() throws {
        var fragen = Set<String>()
        var tipps = Set<String>()
        var gründe = Set<String>()
        for k in Wissenskarte.alle {
            let a = try #require(Wissensprobe(k, tauschen: false))
            var b = try #require(Wissensprobe(k, tauschen: true))
            #expect(a.karte == k && a.id == k.id && b.karte.herkunft == k.herkunft)
            #expect(a.frage == b.frage && a.frage.hasSuffix("?"))
            #expect(![k.frage, k.irrtum, k.probiere].contains(a.frage))
            #expect(a.möglichkeiten.count == 2 && Set(a.möglichkeiten).count == 2)
            #expect(a.möglichkeiten == Array(b.möglichkeiten.reversed()))
            #expect(a.möglichkeiten.allSatisfy { !$0.isEmpty && $0.count <= 80 })
            #expect(b.wahl == nil && b.tipp == nil && b.antwort == nil && b.erklärung == nil)
            b.wählen(-1)
            b.wählen(2)
            b.prüfen()
            #expect(b.wahl == nil && !b.fertig && b.stand == .offen)
            b.helfen()
            let tipp = try #require(b.tipp)
            #expect(!tipp.isEmpty && b.antwort == nil && b.erklärung == nil)
            b.wählen(0)
            b.wählen(1)
            #expect(b.antwort == nil && b.erklärung == nil && b.stand == .offen)
            b.prüfen()
            #expect(b.stand == .passend && b.mitTipp && b.tipp == nil)
            #expect(b.antwort == a.möglichkeiten.first && b.fertig)
            let grund = try #require(b.erklärung)
            #expect(grund != tipp && !grund.isEmpty)
            fragen.insert(a.frage)
            tipps.insert(tipp)
            gründe.insert(grund)
        }
        #expect(fragen.count == 60 && tipps.count == 60 && gründe.count == 60)
    }

    @Test func ersteWahlKorrekturUndAufdeckenBleibenVerschieden() throws {
        for k in Wissenskarte.alle {
            for drehen in [true, false] {
                let index = drehen ? 1 : 0
                let neu = try #require(Wissensprobe(k, tauschen: drehen))
                var sofort = neu
                sofort.wählen(index)
                sofort.prüfen()
                #expect(sofort.stand == .passend && !sofort.mitTipp)
                var üben = neu
                üben.wählen(1 - index)
                üben.prüfen()
                #expect(üben.stand == .nochmals && üben.wahl == nil && !üben.fertig)
                #expect(üben.antwort == nil && üben.erklärung == sofort.erklärung)
                üben.prüfen()
                #expect(üben.stand == .nochmals)
                var auflösung = üben
                auflösung.aufdecken()
                #expect(auflösung.stand == .aufgedeckt && auflösung.wahl == nil)
                üben.helfen()
                üben.wählen(index)
                üben.prüfen()
                #expect(üben.stand == .verbessert && üben.mitTipp)
                for ende in [üben, sofort, auflösung] {
                    var kopie = ende
                    kopie.wählen(1 - index)
                    kopie.helfen()
                    kopie.prüfen()
                    kopie.aufdecken()
                    #expect(kopie == ende && ende.antwort == neu.möglichkeiten[index])
                }
                #expect(Wissensprobe(k, tauschen: drehen) == neu)
            }
        }
    }

    @Test func lesefassungNenntDieGegenantwortErstBeiDerNachfrage() throws {
        for k in Wissenskarte.alle {
            for drehen in [true, false] {
                var probe = try #require(Wissensprobe(k, tauschen: drehen))
                let start = probe.lesetext
                #expect(probe.gegenfrage == nil && start.hasPrefix(probe.frage))
                #expect(start.contains("Eins. " + probe.möglichkeiten[0]))
                #expect(start.contains("Zwei. " + probe.möglichkeiten[1]))
                probe.wählen(0)
                #expect(probe.lesetext == start)
                probe.helfen()
                let hilfe = try #require(probe.tipp)
                #expect(probe.lesetext.contains(hilfe) && probe.gegenfrage == nil)
                #expect(probe.lesetext == start + "\nTipp.\n" + hilfe)
                var aufgedeckt = probe
                aufgedeckt.aufdecken()
                var direkt = probe
                direkt.wählen(drehen ? 1 : 0)
                direkt.prüfen()
                probe.wählen(drehen ? 0 : 1)
                probe.prüfen()
                let grund = try #require(probe.erklärung)
                #expect(probe.lesetext.contains(grund) && probe.gegenfrage == nil)
                probe.wählen(drehen ? 1 : 0)
                probe.prüfen()
                let abschlüsse = [(direkt, "Das passt mit dem Tipp."), (aufgedeckt, "Zum Vergleichen aufgedeckt"),
                                  (probe, "Du hast deine Idee verbessert.")]
                for (ende, meldung) in abschlüsse {
                    let auftrag = try #require(ende.gegenfrage)
                    let richtig = try #require(ende.antwort)
                    #expect(auftrag.contains("«" + ende.möglichkeiten[drehen ? 0 : 1] + "»"))
                    #expect(ende.lesetext.hasSuffix(auftrag) && ende.lesetext.contains(richtig))
                    #expect(ende.lesetext.contains(ende.meldung) && ende.lesetext.contains(grund))
                    // «Das passt mit dem Tipp.» ist die Rückmeldung. Die
                    // gesonderte Zeile «Tipp.» und der Hinweis entfallen.
                    let zeilen = ende.lesetext.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
                    #expect(!zeilen.contains("Tipp.") && !zeilen.contains(hilfe))
                    #expect(zeilen == [probe.frage, meldung, richtig, grund, auftrag])
                }
            }
        }
    }

    @Test func mondbeispielUnterscheidetSichtUndBeleuchtung() throws {
        let mond = try #require(Self.be.auskunft("Mond").faden?.karte)
        var runde = try #require(Wissensprobe(mond, tauschen: false))
        #expect(runde.möglichkeiten[1] == "Die Sonne beleuchtet nur einen Streifen.")
        runde.wählen(1)
        runde.aufdecken()
        #expect(runde.wahl == nil && runde.stand == .aufgedeckt)
        #expect(runde.antwort == "Wir sehen wenig von der hellen Mondhälfte.")
        #expect(runde.erklärung == "Die Sonne beleuchtet eine Hälfte. Diese zeigt gerade fast ganz von uns weg.")
        #expect(runde.karte.herkunft.contains("NASA"))
    }

    @Test func wortInDerGegenrichtungErstBeimVergleichSichtbar() throws {
        let en = try #require(Self.lu.auskunft("Wie heisst warum auf Englisch?").faden)
        #expect(en.titel == "why — warum" && en.vergleich == nil)
        for sicht in [Fragefaden.Sicht.anders, .zeigen] {
            let auftrag = en.wechseln(sicht)
            #expect(auftrag.titel == "Englisch · warum")
            #expect(!auftrag.text.lowercased().contains("why"))
            #expect(auftrag.vergleich == (sicht == .anders ? "why" : nil))
            #expect(auftrag.quelle == en.quelle)
            #expect(auftrag.wechseln(.kurz) == en)
        }
        #expect(Self.be.auskunft("Sag es anders", nach: en).faden == nil)
    }

    @Test func jedeKarteMitBelegUndZweiWechselseitigenVerweisen() {
        let alle = Wissenskarte.alle.filter { $0.ausgabe == "Wissen 1" }
        #expect(alle.count == 24)
        #expect(Set(alle.map(\.url)).count == alle.count)
        #expect(alle.flatMap(\.begriffe).count == 134)
        for k in alle {
            #expect(k.herkunft.contains(k.quelle) && k.herkunft.contains("27.12.2026"))
            #expect(k.url.hasPrefix("https://") && k.beleg.count > 50)
            #expect(k.verwandte.map(\.id) == k.weiter)
            #expect(k.verwandte.allSatisfy { $0.weiter.contains(k.id) && $0 != k })
            #expect(Set(Fragefaden.Sicht.allCases.map { Fragefaden(k, sicht: $0).text }).count == 5)
        }
    }

    @Test func alleFragenUndFalschenAnnahmenInBeidenKantonen() {
        for suche in [Self.lu, Self.be] {
            for karte in Wissenskarte.alle {
                for (frage, sicht) in [(karte.frage, Fragefaden.Sicht.warum), (karte.irrtum, .irrtum)] {
                    let f = suche.auskunft(frage)
                    #expect(f.faden?.karte == karte && f.faden?.sicht == sicht, "\(frage) · \(f.antwort)")
                    #expect(f.faden?.text.contains(sicht == .warum ? karte.warum : karte.richtig) == true)
                    #expect(f.sprache.isEmpty && f.stellen.isEmpty && f.sachwissen.isEmpty && f.auswahl.isEmpty)
                    #expect(f.faden?.vergleich == nil)
                }
            }
        }
    }

    @Test func alleSchreibweisenFuehrenZumRichtigenBeleg() {
        for karte in Wissenskarte.alle {
            for eingabe in karte.begriffe + [karte.titel] {
                let f = Self.lu.auskunft("  " + eingabe.uppercased() + "? ")
                #expect(f.faden?.karte == karte, "\(eingabe) · \(f.antwort)")
            }
        }
    }

    @Test func anschliessenOhneTextspeicherUndNeueDarstellung() throws {
        for karte in Wissenskarte.alle {
            var letzter = Fragefaden(karte)
            for (frage, sicht) in [("Sag es bitte anders", Fragefaden.Sicht.anders), ("Warum?", .warum),
                                  ("Zeig es mir", .zeigen), ("Stimmt das?", .irrtum), ("Noch einfacher!", .kurz)] {
                let f = Self.be.auskunft(frage, nach: letzter)
                #expect(f.fortsetzung && f.auswahl.isEmpty && f.stellen.isEmpty && f.sprache.isEmpty)
                let neu = try #require(f.faden)
                #expect(neu == letzter.wechseln(sicht))
                #expect(neu.quelle == karte.herkunft)
                #expect(neu.vergleich == (sicht == .zeigen ? karte.probe : nil))
                letzter = neu
            }
        }
    }

    @Test func schalterfrageZeigtBeiAllenLesefragenGenauDerenQuelle() throws {
        var anzahl = 0
        for karte in Wissensbibliothek.karten {
            for frage in Quellenweg.nachfragen(karte) {
                let start = try #require(Fragefaden(karte).nachlesen(frage))
                let auskunft = Self.be.auskunft("Woher weiss Chnobel das?", nach: start.wechseln(.anders))
                let f = try #require(auskunft.faden, "\(frage.id)")
                #expect(auskunft.fortsetzung && auskunft.lesefragen.isEmpty && auskunft.stellen.isEmpty)
                #expect(f == start.wechseln(.warum) && f.wechseln(.irrtum) == start)
                #expect(!f.weitereSichten.contains(.warum) && f.quellenfenster?.text == karte.beleg)
                for sicht in [Fragefaden.Sicht.kurz, .anders, .irrtum, .zeigen] {
                    let davor = start.wechseln(sicht)
                    #expect(davor.weitereSichten.contains(.warum) && !davor.weitereSichten.contains(sicht))
                    #expect(davor.quellenfenster?.titel == "Woher weiss Chnobel das?")
                    #expect(davor.quellenfenster?.text == f.text)
                }
                #expect(f.nachfrage == frage && f.quelle == karte.herkunft && f.vergleich == nil)
                #expect(f.text.hasPrefix(frage.frage + "\n\n") && f.text.contains(karte.beleg))
                #expect(f.text.contains("Quelle des Lesetexts\n" + karte.quelle) && !f.text.contains("://"))
                if frage.urteil == .offen {
                    #expect(f.text.contains("Das bleibt eine Vermutung.") && f.text.contains("So kannst du es prüfen"))
                } else {
                    #expect(f.text.contains(frage.urteil.titel) && !f.text.contains("Das bleibt eine Vermutung."))
                }
                anzahl += 1
            }
        }
        #expect(anzahl == 360)
    }

    @Test func fehlendeReisezeitIstKeinGegenbelegUndKeineZeitangabe() throws {
        let suche = Self.lu
        let mars = try #require(suche.auskunft("Dauert eine Reise zum Mars genau sieben Monate?").faden)
        for frage in ["Ist das nur eine Vermutung?", "Wie kann ich das prüfen?", "Wo steht das im Text?",
                      "Bitte, zeig mir die Textstelle!", "Woher weisst du das?", "Wie finde ich das heraus?"] {
            let f = try #require(suche.auskunft(frage, nach: mars).faden, "\(frage)")
            #expect(f.nachfrage == mars.nachfrage && f.nachfrage?.urteil == .offen)
            #expect(f.text.contains("Reisezeit fehlt") && f.text.contains("Missionsbericht"))
            #expect(f.text.contains("Oxidation") && f.text.contains("NASA Science"))
            #expect(!f.text.contains("Der Text sagt etwas anderes"))
        }
        for (zahl, urteil) in [("24", Quellenweg.Urteil.widerspricht), ("26", .belegt)] {
            let kantone = try #require(suche.auskunft("Hat die Schweiz \(zahl) Kantone?", nach: mars).faden)
            let f = try #require(suche.auskunft("Steht das wirklich im Text?", nach: kantone).faden)
            #expect(f.nachfrage?.urteil == urteil && f.text.contains("26 Kantone"))
            #expect(f.text.contains(urteil.titel) && f.text.contains("Präsenz Schweiz"))
            #expect(!f.text.contains("Missionsbericht") && f.quelle != mars.quelle)
        }
    }

    @Test func eigenesBeispielBleibtVonDerTextstelleGetrennt() throws {
        let frage = "Steht ein Adjektiv immer direkt vor einem Nomen?"
        let start = try #require(Self.be.auskunft(frage).faden)
        let f = try #require(Self.be.auskunft("Wo steht das?", nach: start).faden)
        let karte = try #require(f.karte)
        #expect(karte.beleg.contains("«sein»") && !karte.beleg.contains("Drache"))
        #expect(f.text.contains(karte.beleg + "\n\nQuelle des Lesetexts\n" + karte.quelle))
        #expect(f.text.contains("Chnobels Erklärung\nDer Text sagt etwas anderes. Im Beispiel «Der Drache ist müde»"))
    }

    @Test func keinUrteilOhneEindeutigeLesefrage() throws {
        let suche = Self.lu
        let frage = "Woher weiss Chnobel das?"
        #expect(suche.auskunft(frage).faden == nil)
        let mars = try #require(suche.auskunft("Mars").faden)
        let quelle = try #require(suche.auskunft(frage, nach: mars).faden)
        let karte = try #require(mars.karte)
        #expect(quelle.überschrift == frage && quelle.quelle == mars.quelle && quelle.nachfrage == nil)
        #expect(quelle.text.contains(karte.beleg) && !quelle.text.contains("Vermutung"))
        #expect(suche.auskunft("Ist das belegt?", nach: quelle).faden == nil)
        #expect(suche.auskunft("Warum?", nach: quelle).faden == mars.wechseln(.warum))
        #expect(quelle.weitereSichten == Fragefaden.Sicht.allCases)
        #expect(quelle.quellenfenster?.text == karte.beleg)
        let erklärung = quelle.wechseln(.warum)
        #expect(erklärung.text.contains(karte.warum) && erklärung.text != quelle.text)
        #expect(!erklärung.weitereSichten.contains(.warum))
        #expect(erklärung.quellenfenster?.text == karte.beleg)
        let f = try #require(suche.auskunft("Hat die Schweiz 24 Kantone?").faden)
        for text in ["Wo steht das nicht?", "Wo steht das? Und Bern?", "Wo steht das im Text 2?",
                     "Wo steht das im Text + 1?", "Ist das eine Vermutung über den Mars?", "Wo? Steht das?"] {
            let ergebnis = suche.auskunft(text, nach: f)
            #expect(!ergebnis.fortsetzung && ergebnis.faden?.nachfrage == nil, "\(text)")
        }
        for (text, art) in [("Wo steht das? Meine Adresse", Lernsuche.Ergebnis.persönlich),
                            ("Ich habe Angst. Wo steht das?", .hilfe), ("Wo steht das heute?", .zeitabhängig)] {
            let ergebnis = suche.auskunft(text, nach: f)
            #expect(ergebnis.antwort == art && ergebnis.faden == nil && !ergebnis.fortsetzung)
        }
    }

    @Test func neuerInhaltUndSchutzLoesenDenBezug() throws {
        let mond = try #require(Self.lu.auskunft("Was ist eine Mondsichel?").faden)
        #expect(mond.karte?.id == "natur-mond")
        #expect(Self.lu.auskunft("Was ist der Mond?").faden?.karte == mond.karte)
        let biel = try #require(Self.lu.auskunft("Sind Biel und Bienne zwei verschiedene Städte?", nach: mond).faden)
        #expect(biel.karte?.id == "kultur-biel")
        #expect(biel.text.contains("Nein."))
        for (frage, antwort) in [("Ich werde geschlagen", Lernsuche.Ergebnis.hilfe),
                                 ("sag es anders @", .persönlich), ("Wie spät ist es?", .zeitabhängig),
                                 ("Warum ist der Mond aus Käse?", .unbekannt), ("", .leer),
                                 (String(repeating: "x", count: 161), .zuLang)] {
            let f = Self.lu.auskunft(frage, nach: biel)
            #expect(f.antwort == antwort, "\(frage)")
            #expect(f.faden == nil && !f.fortsetzung && f.auswahl.isEmpty)
            #expect(Self.lu.auskunft("Warum?", nach: f.faden).faden == nil)
        }
        #expect(Lernsuche(kanton: .bern, stufe: 7).auskunft("Mond").faden == nil)
    }

    @Test func korrekturErstNachWahlUndKeineAntwortAufAnhaenge() {
        for tipp in ["Kondensatoin", "Jahresziten", "Alphron"] {
            let f = Self.be.auskunft(tipp)
            #expect(f.auswahl.count == 1 && f.faden == nil, "\(tipp)")
        }
        for frage in ["Warum geht die Sonne nachts aus und regnet es?", "Alphorn + 8",
                      "Sind Biel und Bienne zwei verschiedene Städte auf dem Mars?", "Kondensatoin heute"] {
            let f = Self.be.auskunft(frage)
            #expect(f.auswahl.isEmpty && f.faden?.karte == nil, "\(frage)")
        }
        #expect(Self.be.auskunft("Wieso regnet es?").faden?.sicht == .warum)
        #expect(Self.lu.auskunft("Wie entstehen Wolken?").faden?.text.contains("Tröpfchen") == true)
    }

    @Test func dreiLesartenUndSprachwechselOhneVerschleppung() throws {
        let alt = try #require(Self.lu.auskunft("Tag und Nacht").faden)
        let a = Self.lu.auskunft("Wie teile ich?", nach: alt)
        #expect(a.faden == nil)
        guard case .nachfragen(let liste) = a.antwort else {
            Issue.record("Keine Auswahl für teilen")
            return
        }
        #expect(liste.count == 3)
        for treffer in liste {
            let f = Self.lu.auskunft("Zeig es mir", nach: Fragefaden(treffer))
            #expect(f.faden?.text == treffer.ziel && f.faden?.quelle == treffer.quelle)
        }
        let en = try #require(Self.lu.auskunft("Wie heisst warum auf Englisch?", nach: alt).faden)
        #expect(en.seite?.titel == "why — warum")
        #expect(Self.lu.auskunft("Sag es anders", nach: en).faden?.vergleich == "why")
        #expect(Self.be.auskunft("Sag es anders", nach: en).faden == nil)
    }

    @Test func keineBeilaeufigenLektionenUndKeinTitelverlust() throws {
        for name in ["Regentropfen", "Mondsichel", "Schmetterling"] {
            let auskunft = Self.lu.auskunft(name)
            let f = try #require(auskunft.faden)
            #expect(f.karte != nil && auskunft.stellen.isEmpty)
            let andere = Self.lu.auskunft("Sag’s anders", nach: f)
            let zeigen = Self.lu.auskunft("Zeig's mir!", nach: andere.faden)
            #expect(andere.faden?.sicht == .anders && zeigen.faden?.sicht == .zeigen)
            #expect(zeigen.faden?.karte == f.karte)
            if case .gefunden(let t) = auskunft.antwort { #expect(t.art != .thema) }
            if case .nachfragen(let treffer) = auskunft.antwort { #expect(!treffer.contains { $0.art == .thema }) }
        }
        let be = Lernsuche(kanton: .bern, stufe: 6)
        guard case .nachfragen(let belege) = be.auskunft("Wie heisst du?").antwort else {
            Issue.record("Lernseite und Wortschatz müssen wählbar bleiben")
            return
        }
        #expect(belege.contains { $0.titel == "Wie heisst du?" && $0.art == .thema })
        #expect(belege.contains { $0.titel.hasSuffix("— du") })
    }

    @Test func alleAktivenLernseitenBleibenImSelbenThema() {
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 6)
            for stufe in 1...6 {
                for fach in kanton.fächer(stufe: stufe) {
                    for seite in Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton) {
                        let ergebnis = suche.auskunft(seite.titel).antwort
                        let treffer: [Lernsuche.Treffer]
                        switch ergebnis {
                        case .gefunden(let t): treffer = [t]
                        case .nachfragen(let t): treffer = t
                        default: treffer = []
                        }
                        guard let t = treffer.first(where: { $0.lektion == seite }) else {
                            Issue.record("Seite fehlt bei \(seite.id)")
                            continue
                        }
                        let faden = Fragefaden(t)
                        #expect(faden.wechseln(.anders).text == seite.beispiel)
                        #expect(faden.wechseln(.zeigen).text == seite.anwenden)
                        #expect(faden.quelle.contains(seite.id))
                    }
                }
            }
        }
    }

    @Test func erstLesefrageWaehlenDannDieAussagePruefen() throws {
        var karten = 0, gewählt = 0, verworfen = 0
        for karte in Wissensbibliothek.karten {
            let start = Fragefaden(karte)
            let quelle = try #require(Self.lu.auskunft("Wo steht das?", nach: start).faden)
            let v = Self.lu.auskunft("Ist das belegt?", nach: quelle)
            #expect(v.antwort == .unbekannt && v.faden == nil && !v.fortsetzung)
            #expect(v.leseursprung == quelle && v.auswahl.isEmpty && v.stellen.isEmpty)
            let fragen = Quellenweg.nachfragen(karte)
            try #require(fragen.count == 3)
            try #require(v.lesefragen.map(\.frage) == fragen.map(\.frage))
            karten += 1
            for (frage, ziel) in zip(v.lesefragen, fragen) {
                let fund = try #require(Self.lu.bestätigen(frage))
                let f = try #require(fund.faden)
                #expect(f.nachfrage == ziel && f.karte == karte && f.text == ziel.antwort)
                #expect(fund.leseursprung == nil && fund.lesefragen.isEmpty)
                let nachher = Self.lu.auskunft("Ist das belegt?", nach: f)
                #expect(nachher.faden?.nachfrage == ziel && nachher.faden?.sicht == .warum)
                #expect(nachher.lesefragen.isEmpty && nachher.leseursprung == nil)
                gewählt += 1
                try #require(Self.be.bestätigen(frage) == nil)
                verworfen += 1
            }
        }
        #expect(karten == 120 && gewählt == 360 && verworfen == 360)
        print("LESEWAHL-V1", karten, gewählt, verworfen)
    }

    @Test func schutzUndProfilwechselBeendenDieOffeneLesefrage() throws {
        let mars = try #require(Self.be.auskunft("Mars").faden)
        let wahl = Self.be.auskunft("Bitte, ist das eine Vermutung?", nach: mars)
        #expect(wahl.leseursprung == mars && wahl.lesefragen.count == 3)
        let eine = try #require(wahl.lesefragen.first)
        let andereKlasse = Lernsuche(kanton: .bern, stufe: 2)
        let andererOrt = Lernsuche(kanton: .luzern, stufe: 1)
        #expect(andereKlasse.bestätigen(eine) == nil && andererOrt.bestätigen(eine) == nil)
        for text in ["Ich habe Angst. Wo steht das?", "Ist das belegt? Meine Adresse",
                     "Wo steht das heute?", "Ist das nicht belegt?", "Ist das belegt? Und die Erde?",
                     String(repeating: "a", count: 161)] {
            let fund = Self.be.auskunft(text, nach: wahl.leseursprung)
            #expect(fund.leseursprung == nil && fund.lesefragen.isEmpty && fund.faden == nil)
        }
        #expect(Self.be.auskunft("Ist das belegt?").lesefragen.isEmpty)
        let ungültig = Lernsuche(kanton: .luzern, stufe: 0).auskunft("Ist das belegt?", nach: mars)
        #expect(ungültig.lesefragen.isEmpty && ungültig.leseursprung == nil)
    }

    @Test func kurzeUndLangeAntwortenAusDerFrageliste() throws {
        var liste = Wissensbibliothek.Frageliste()
        var alle = Set<String>()
        for thema in liste.themen {
            let ok = liste.umschalten(thema.id, in: liste.fassung)
            try #require(ok)
            for karte in thema.karten {
                let alt = liste.fassung
                liste.leselängeWechseln(in: alt)
                liste.leselängeWechseln(in: alt)
                let ungültig = liste.lesen(karte.id, thema: thema.id, in: alt)
                #expect(liste.zuerstKurz && ungültig == nil)
                let kurz = liste.lesen(karte.id, thema: thema.id, in: liste.fassung)
                let f = try #require(kurz)
                #expect(f.sicht == .kurz && f.text == karte.kurz && f.quelle == karte.herkunft)
                #expect(f.weitereSichten.contains(.warum) && liste.start == karte.id)
                liste.leselängeWechseln(in: liste.fassung)
                let lang = liste.lesen(karte.id, thema: thema.id, in: liste.fassung)
                #expect(lang == f.wechseln(.warum) && lang?.text.contains(karte.warum) == true)
                alle.insert(karte.id)
            }
        }
        #expect(alle.count == 120 && !liste.zuerstKurz)
    }

    @Test func erklaerenNachEigenerWahlKorrekturOderAufdecken() throws {
        var fertig = 0, selbst = 0, gesehen = 0
        for karte in Wissensbibliothek.karten {
            for tausch in [false, true] {
                let passend = tausch ? 1 : 0
                var start = try #require(Wissensprobe(karte, tauschen: tausch))
                #expect(start.erklärhilfe == nil)
                start.helfen()
                let tipp = try #require(start.tipp)
                var verbessert = start, aufgedeckt = start
                verbessert.wählen(1 - passend)
                verbessert.prüfen()
                #expect(verbessert.erklärhilfe == nil)
                verbessert.wählen(passend)
                verbessert.prüfen()
                aufgedeckt.aufdecken()
                start.wählen(passend)
                start.prüfen()
                for fall in [start, verbessert, aufgedeckt] {
                    var weg = try #require(fall.erklärhilfe)
                    let anfang = weg
                    #expect(weg.id == karte.id && weg.herkunft == karte.herkunft)
                    #expect(weg.schritt == .selbst && weg.frage == fall.frage)
                    #expect(weg.text.contains(fall.möglichkeiten[1 - passend]))
                    #expect(weg.text.contains("geändert") == (fall.stand == .verbessert))
                    #expect(weg.text.contains("aufgedeckt") == (fall.stand == .aufgedeckt))
                    weg.weiter(.quelle)
                    weg.weiter(.anders)
                    #expect(weg == anfang)
                    weg.weiter(.tipp)
                    #expect(weg.schritt == .tipp && weg.text.hasPrefix(tipp))
                    weg.weiter(.anders)
                    #expect(weg.schritt == .anders && weg.text.hasPrefix(karte.anders))
                    weg.weiter(.vergleich)
                    let grund = try #require(fall.erklärung)
                    #expect(weg.schritt == .vergleich && weg.text.contains(grund))
                    #expect(weg.text.hasPrefix(fall.möglichkeiten[passend]))
                    weg.weiter(.quelle)
                    #expect(weg.schritt == .quelle && weg.text.hasPrefix(karte.beleg))
                    #expect(weg.lesetext == weg.frage + "\n" + weg.titel + "\n" + weg.text)
                    gesehen += 1
                    weg.weiter(.selbst)
                    try #require(weg == anfang)
                    weg.weiter(.vergleich)
                    #expect(weg.schritt == .vergleich)
                    weg.weiter(.selbst)
                    try #require(weg == anfang && fall.erklärhilfe == anfang)
                    selbst += 1
                    fertig += 1
                }
            }
        }
        #expect(fertig == 720 && gesehen == 720 && selbst == 720)
        print("ERKLAERWEG-V1", fertig, gesehen, selbst)
    }
}

extension FragefadenTests {
    private static let hilfsfragen: [(Quellenweg.Urteil, String)] = [
        (.belegt, "Welche Wörter im Lesetext bestätigen das?"),
        (.widerspricht, "Wie müsstest du die Frage ändern, damit sie zum Lesetext passt?"),
        (.offen, "Welche Angabe fehlt?")
    ]

    @Test func angezeigteHilfsfragenHolenDieEigeneQuelleZurueck() throws {
        let profile = [Reisekanton.luzern, .bern].flatMap { ort in
            (1...6).map { Lernsuche(kanton: ort, stufe: $0) }
        }
        var proProfil = Array(repeating: 0, count: profile.count)
        var belegt = 0, widerspruch = 0, offen = 0
        for (i, karte) in Wissensbibliothek.karten.enumerated() {
            let index = i % profile.count
            let fragen = Quellenweg.nachfragen(karte)
            for (urteil, hilfe) in Self.hilfsfragen {
                let frage = try #require(fragen.first { $0.urteil == urteil })
                let start = try #require(Fragefaden(karte).nachlesen(frage))
                let zeigen = start.wechseln(.zeigen)
                try #require(zeigen.text.contains("\n\n" + hilfe))
                let fund = profile[index].auskunft(hilfe, nach: zeigen)
                try #require(fund.fortsetzung && fund.lesefragen.isEmpty && fund.leseursprung == nil)
                let f = try #require(fund.faden)
                try #require(f == start.wechseln(.warum) && f.quelle == karte.herkunft)
                try #require(f.text.contains(frage.frage) && f.text.contains(karte.beleg))
                switch urteil {
                case .belegt, .widerspricht:
                    try #require(f.text.contains(urteil.titel) && !f.text.contains("Das bleibt eine Vermutung."))
                    if urteil == .belegt { belegt += 1 } else { widerspruch += 1 }
                case .offen:
                    try #require(f.text.contains("Das bleibt eine Vermutung.") && f.text.contains("So kannst du es prüfen"))
                    offen += 1
                }
                proProfil[index] += 1
            }
        }
        try #require(belegt == 120 && widerspruch == 120 && offen == 120)
        try #require(proProfil.count == 12 && proProfil.allSatisfy { $0 == 30 })
        print("LESEHILFSFRAGEN-V1", belegt, widerspruch, offen, proProfil.count)
    }

    @Test func hilfsfrageGibtKeinUrteilVorUndWechseltKeineQuelle() throws {
        for (text, urteil) in [("Hat die Schweiz 26 Kantone?", Quellenweg.Urteil.belegt),
                               ("Hat die Schweiz 24 Kantone?", .widerspricht),
                               ("Dauert eine Reise zum Mars genau sieben Monate?", .offen)] {
            let start = try #require(Self.be.auskunft(text).faden)
            try #require(start.nachfrage?.urteil == urteil)
            for (_, hilfe) in Self.hilfsfragen {
                let fund = Self.be.auskunft("Bitte, " + hilfe, nach: start.wechseln(.anders))
                let f = try #require(fund.faden)
                #expect(fund.fortsetzung && f.nachfrage == start.nachfrage && f.quelle == start.quelle)
                if urteil == .offen {
                    #expect(f.text.contains("Reisezeit fehlt") && f.text.contains("Missionsbericht"))
                    #expect(!f.text.contains("Der Text sagt etwas anderes"))
                } else {
                    #expect(f.text.contains(urteil.titel) && f.text.contains("26 Kantone"))
                    #expect(!f.text.contains("Missionsbericht"))
                }
            }
        }
    }

    @Test func hilfsfrageOhneAussageErfordertEineNeueWahl() throws {
        let mars = try #require(Self.be.auskunft("Mars").faden)
        let karte = try #require(mars.karte)
        let ohneProfil = Lernsuche(kanton: .bern, stufe: 0)
        for (_, hilfe) in Self.hilfsfragen {
            let leer = Self.be.auskunft(hilfe)
            #expect(leer.faden == nil && !leer.fortsetzung && leer.lesefragen.isEmpty)
            let wahl = Self.be.auskunft(hilfe, nach: mars)
            #expect(!wahl.fortsetzung && wahl.faden == nil && wahl.leseursprung == mars)
            try #require(wahl.lesefragen.count == 3)
            #expect(wahl.lesefragen.map(\.frage) == Quellenweg.nachfragen(karte).map(\.frage))
            for eintrag in wahl.lesefragen {
                #expect(Self.lu.bestätigen(eintrag) == nil)
                let f = try #require(Self.be.bestätigen(eintrag)?.faden)
                #expect(f.nachfrage?.frage == eintrag.frage && f.karte == karte)
                let verworfen = ohneProfil.auskunft(hilfe, nach: f)
                #expect(verworfen.faden == nil && verworfen.lesefragen.isEmpty && !verworfen.fortsetzung)
            }
        }
    }

    @Test func hilfsfragenBeachtenAbbruchSchutzUndZusaetze() throws {
        let start = try #require(Self.lu.auskunft("Hat die Schweiz 24 Kantone?").faden)
        for (_, hilfe) in Self.hilfsfragen {
            for text in ["Nicht " + hilfe, hilfe + " Und der Mars?", "2 " + hilfe,
                         "Bitte, " + hilfe + " bitte", hilfe + "?"] {
                let fund = Self.lu.auskunft(text, nach: start)
                #expect(!fund.fortsetzung && fund.faden?.nachfrage == nil)
                #expect(fund.leseursprung == nil && fund.lesefragen.isEmpty)
            }
            for (text, art) in [("Ich habe Angst. " + hilfe, Lernsuche.Ergebnis.hilfe),
                                 (hilfe + " Meine Adresse", .persönlich), (hilfe + " Heute?", .zeitabhängig),
                                 (String(repeating: "x", count: 161) + hilfe, .zuLang), ("", .leer)] {
                let abbruch = Self.lu.auskunft(text, nach: start)
                #expect(abbruch.antwort == art && abbruch.faden == nil && !abbruch.fortsetzung)
                #expect(abbruch.leseursprung == nil && abbruch.lesefragen.isEmpty)
                let erneut = Self.lu.auskunft(hilfe, nach: abbruch.faden)
                #expect(erneut.faden == nil && erneut.lesefragen.isEmpty && !erneut.fortsetzung)
            }
        }
    }
}
