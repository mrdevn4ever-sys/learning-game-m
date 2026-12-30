import Foundation
import Testing
@testable import TaskEngine

struct QuellenfragenTests {
    private static let lu = Lernsuche(kanton: .luzern, stufe: 6)
    private static let be = Lernsuche(kanton: .bern, stufe: 1)

    @Test func vermutungenBleibenAmBelegUndAmUrteilDerDirektenFrage() throws {
        var gesehen = Set<String>()
        for karte in Wissensbibliothek.karten {
            for frage in Quellenweg.nachfragen(karte) {
                let satz = frage.vermutung
                #expect(satz.hasPrefix("Stimmt es, dass ") && satz.last == "?" && satz.count <= 160)
                let neu = gesehen.insert(satz.lowercased()).inserted
                #expect(neu)
                let inhalt = String(satz.dropFirst("Stimmt es, dass ".count))
                for anfang in ["Stimmt es, dass ", "Stimmt es dass ", "Ist es wahr, dass ", "Ist es wahr dass "] {
                    #expect(Quellenweg.finden(anfang + inhalt) == frage)
                    #expect(Quellenweg.finden("Bitte, " + anfang + inhalt) == frage)
                }
                let fund = Self.lu.auskunft(satz)
                let f = try #require(fund.faden, "Fehlende Vermutung \(frage.id)")
                #expect(f.nachfrage == frage && f.karte == karte && f.text == frage.antwort)
                #expect(f.quelle == karte.herkunft && !fund.fortsetzung && fund.vorschläge.isEmpty)
                #expect(f.wechseln(.warum).text.contains(karte.beleg))
                #expect(f.wechseln(.anders).wechseln(.irrtum) == f)
                #expect(Quellenweg.finden("Stimmt es nicht, dass " + inhalt) == nil)
                #expect(Quellenweg.finden(satz + " Und warum?") == nil)
            }
        }
        #expect(gesehen.count == 360)
    }

    @Test func wortstellungBeiGetrenntenVerbenUndEinschueben() throws {
        let beispiele = [
            "natur-mond-0": "der Mond Sonnenlicht zurückwirft",
            "natur-mond-1": "der Mond gar kein Sonnenlicht zurückwirft",
            "weltall-mars-2": "eine Reise zum Mars genau sieben Monate dauert",
            "technik-seilrolle-1": "der Vergleich der Seilrollen die Reibung ausdrücklich ausschliesst",
            "kultur-hypokaust-2": "im römischen Speisesaal mit der Bodenheizung zehn Personen zusammen assen",
            "natur-licht-1": "die Seite alle Lichtquellen in einer einzigen Gruppe zusammenfasst",
            "alltag-eisschrank-0": "Eis, das man im Winter aus Seen holte, noch im Sommer kühlen konnte",
            "geschichte-quelle-0": "es von unserer Frage abhängt, was wir aus einer historischen Quelle lernen",
            "wortart-nomen-0": "man auch Nomen für Gefühle grossschreibt",
            "wortart-nomen-1": "man Nomen für Gefühle ausnahmsweise immer kleinschreibt",
            "natur-spiegel-0": "die beiden Winkel am Spiegel gleich gross sind, wenn man sie zum Lot misst",
            "natur-tag-0": "die Erde sich jeden Tag um ihre eigene Achse dreht",
            "natur-tag-1": "sich die Erde nur einmal im Jahr um ihre eigene Achse dreht"
        ]
        for (id, satz) in beispiele {
            let frage = "Ist es wahr, dass " + satz + "?"
            let f = try #require(Self.be.auskunft(frage).faden)
            #expect(f.nachfrage?.id == id)
        }
    }

    @Test func dieOffeneVermutungErhaeltKeineErfundeneAntwort() throws {
        let auftrag = "Stimmt es, dass eine Reise zum Mars genau sieben Monate dauert?"
        let f = try #require(Self.lu.auskunft(auftrag).faden)
        #expect(f.nachfrage?.urteil == .offen && f.text.contains("Reisezeit fehlt"))
        let herkunft = try #require(Self.lu.auskunft("Woher weisst du das?", nach: f).faden)
        #expect(herkunft.nachfrage == f.nachfrage && herkunft.text.contains("Missionsbericht"))
        var blatt = Hausblatt(kanton: .luzern, klasse: 6)
        blatt.auftrag = auftrag
        let fund = try #require(Lernsuche.Hausfund(blatt, in: Self.lu))
        #expect(fund.öffnen(.luzern, 6)?.faden == f)
        #expect(fund.öffnen(.bern, 6) == nil && fund.öffnen(.luzern, 5) == nil)
    }

    @Test func vermutungDarfKeineVorzeichenVerneinungenOderWarnungenVerlieren() throws {
        let f = try #require(Self.be.auskunft("Stimmt es, dass die Schweiz 26 Kantone hat?").faden)
        #expect(f.nachfrage?.urteil == .belegt)
        let widerspruch = Self.be.auskunft("Stimmt es dass die Schweiz 24 Kantone hat?", nach: f)
        #expect(widerspruch.faden?.nachfrage?.urteil == .widerspricht && !widerspruch.fortsetzung)
        for zahl in ["27", "-26", "+26", "2,6", "2.6", "2/6", "nicht 26", "26 oder 24"] {
            let text = "Stimmt es, dass die Schweiz " + zahl + " Kantone hat?"
            let auskunft = Self.be.auskunft(text, nach: f)
            #expect(auskunft.faden?.nachfrage == nil && !auskunft.fortsetzung)
        }
        let basis = "Stimmt es, dass der Mond Sonnenlicht zurückwirft?"
        for (zusatz, erwartet) in [(" Ich habe Angst.", Lernsuche.Ergebnis.hilfe),
                                   (" a@b.ch", .persönlich), (" Heute?", .zeitabhängig),
                                   (String(repeating: " ", count: 161), .zuLang)] {
            let fund = Self.be.auskunft(basis + zusatz, nach: f)
            #expect(fund.antwort == erwartet && fund.faden == nil && !fund.fortsetzung)
        }
    }

    @Test func dreiUnterschiedlicheLesefragenProKarte() throws {
        try #require(Quellenweg.vollständigeFragen(Quellenweg.fragentext))
        var ids = Set<String>(), fragen = Set<String>(), wege = Set<String>()
        for k in Wissensbibliothek.karten {
            let liste = Quellenweg.nachfragen(k)
            #expect(liste.map(\.frage) == liste.map(\.frage).sorted())
            #expect(liste.map(\.urteil.rawValue).sorted() == [0, 1, 2])
            for n in liste {
                ids.insert(n.id)
                fragen.insert(n.frage)
                wege.insert(n.nachsehen)
                #expect(n.thema == k.id && n.id == k.id + "-" + String(n.urteil.rawValue))
                #expect(k.beleg.contains(n.stelle) && n.antwort.hasPrefix(n.frage))
                #expect(n.antwort.contains(n.urteil == .offen ? n.lücke : n.belegt))
                #expect(n.antwort.contains(n.nachsehen) == (n.urteil == .offen))
            }
        }
        #expect(ids.count == 360 && fragen.count == 360 && wege.count == 120)
    }

    @Test func alleFragenFuehrenDirektZuIhrerQuelle() throws {
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                let fund = Self.lu.auskunft(n.frage)
                let f = try #require(fund.faden, "\(n.id) · \(n.frage) · \(fund.antwort)")
                #expect(f.nachfrage == n && f.text == n.antwort && f.sicht == .irrtum, "\(n.id)")
                #expect(f.karte == k && f.quelle == k.herkunft && f.seite == nil)
                #expect(fund.bild == nil && fund.vergleich == nil && fund.vorschläge.isEmpty)
                #expect(fund.stellen.isEmpty && fund.sprache.isEmpty && fund.sachwissen.isEmpty)
                #expect(f.wechseln(.warum).text.contains(k.beleg))
                #expect(f.wechseln(.zeigen).vergleich == k.probe)
                #expect(f.wechseln(.anders).wechseln(.irrtum) == f)
            }
        }
    }

    @Test func ganzeAussagenImFragenbuchAbgleichen() throws {
        let sätze = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(sätze[k.id])
            for n in Quellenweg.nachfragen(k) {
                let a = s.aussagen[n.urteil.rawValue]
                #expect(Quellenweg.finden("Stimmt das: " + a) == n)
                #expect(Quellenweg.finden("Stimmt das? " + a) == n)
                #expect(Quellenweg.finden(a + " Stimmt das?") == n, "\(a)")
                #expect(Quellenweg.finden("  Bitte   " + n.frage.lowercased() + "\n") == n)
                #expect(Quellenweg.finden(a) == nil)
                #expect(Quellenweg.finden("Nicht " + n.frage) == nil)
            }
        }
    }

    @Test func katalogUndDirektantwortBeiAllenAussagenUnterscheiden() throws {
        let sätze = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        let lang = try #require(Quellenweg.ergänzungen(Quellenweg.vollständigeAussagen))
        var angeboten = [0, 0, 0], unverändert = 0, geschützt = 0
        for k in Wissensbibliothek.karten {
            let s = try #require(sätze[k.id])
            for n in Quellenweg.nachfragen(k) {
                let original = s.aussagen[n.urteil.rawValue]
                let a = lang[n.id] ?? original
                for text in ["Stimmt das: " + a, "Stimmt das? " + a, a + " Stimmt das?"] {
                    #expect(Quellenweg.direkt(text) == n, "\(n.id)")
                    #expect(Quellenweg.fragevorschläge(text).isEmpty)
                }
                #expect(Quellenweg.finden(a) == nil && Quellenweg.direkt(n.frage) == n)
                guard lang[n.id] != nil else {
                    unverändert += 1
                    continue
                }
                let direkt = try #require(Self.lu.auskunft("Stimmt das? " + a).faden, "\(n.id)")
                #expect(direkt.nachfrage == n && direkt.karte == k && direkt.text == n.antwort)
                for text in ["Stimmt das: " + original, "Stimmt das? " + original,
                             original + " Stimmt das?", "Bitte, stimmt das? " + original] {
                    #expect(Quellenweg.finden(text) == n)
                    #expect(Quellenweg.direkt(text) == nil, "\(n.id)")
                    #expect(Quellenweg.fragevorschläge(text) == [n.frage])
                }
                let fund = Self.lu.auskunft("Stimmt das? " + original)
                #expect(fund.faden == nil && !fund.fortsetzung && fund.leseursprung == nil)
                #expect(fund.bild == nil && fund.vergleich == nil && fund.vorschläge.isEmpty)
                #expect(fund.stellen.isEmpty && fund.sprache.isEmpty && fund.sachwissen.isEmpty)
                // «schlägt» und acht Ziffern bleiben geschützt, selbst wenn
                // die Leserunde genau so einen Satz im Katalog enthält.
                if n.id == "saiten-klavier-0" || n.id == "geschichte-verfassung-1" {
                    let erwartet: Lernsuche.Ergebnis = n.id == "saiten-klavier-0" ? .hilfe : .persönlich
                    #expect(fund.antwort == erwartet && fund.lesefragen.isEmpty)
                    geschützt += 1
                    continue
                }
                #expect(fund.antwort == .unbekannt && fund.lesefragen.map(\.frage) == [n.frage], "\(n.id)")
                let wahl = try #require(fund.lesefragen.first, "\(n.id)")
                #expect(Self.lu.bestätigen(wahl)?.faden == direkt)
                angeboten[n.urteil.rawValue] += 1
            }
        }
        #expect(unverändert == 151 && geschützt == 2 && angeboten == [68, 83, 56])
    }

    @Test func erstDenBezugKlaerenDannAmPassendenTextPruefen() throws {
        let alt = try #require(Self.be.auskunft("Hat die Schweiz 26 Kantone?").faden)
        let fälle: [(String, String, Quellenweg.Urteil)] = [
            ("Stimmt das? Wasser wird in der Erklärung gar nicht behandelt.",
             "Bleibt Wasser im Text über die Keimung unerwähnt?", .widerspricht),
            ("Stimmt das: In einem Dorf stimmten zweihundert Personen ab.",
             "Stimmten in unserem Dorf zweihundert Personen über das Frauenstimmrecht ab?", .offen),
            ("Beide Kammern sind gleichgestellt. Stimmt das?",
             "Sind Nationalrat und Ständerat in der Schweiz gleichgestellt?", .belegt)
        ]
        for (text, frage, urteil) in fälle {
            let fund = Self.be.auskunft(text, nach: alt)
            #expect(fund.antwort == .unbekannt && fund.faden == nil && !fund.fortsetzung)
            #expect(fund.leseursprung == nil && fund.lesefragen.map(\.frage) == [frage])
            let wahl = try #require(fund.lesefragen.first)
            #expect(Self.lu.bestätigen(wahl) == nil)
            #expect(Lernsuche(kanton: .bern, stufe: 2).bestätigen(wahl) == nil)
            #expect(Lernsuche(kanton: .luzern, stufe: 1).bestätigen(wahl) == nil)
            let neu = try #require(Self.be.bestätigen(wahl)?.faden)
            #expect(neu.nachfrage?.urteil == urteil && neu == Self.be.auskunft(frage).faden)
            var blatt = Hausblatt(kanton: .bern, klasse: 1)
            blatt.auftrag = text
            let hilfe = try #require(Lernsuche.Hausfund(blatt, in: Self.be))
            #expect(hilfe.öffnen(.bern, 1) == fund)
            #expect(hilfe.öffnen(.bern, 2) == nil && hilfe.öffnen(.luzern, 1) == nil)
        }
    }

    @Test func keineFreieErgaenzungOderSchutzumgehungUeberDieKurzform() throws {
        let alt = try #require(Self.be.auskunft("Stimmt das? Die Schweiz hat 26 Kantone.").faden)
        #expect(alt.nachfrage?.urteil == .belegt)
        #expect(Self.be.auskunft("Die Schweiz hat 24 Kantone. Stimmt das?").faden?.nachfrage?.urteil == .widerspricht)
        #expect(Self.be.auskunft("Stimmt das: Die Erde dreht sich jeden Tag um die eigene Achse.").faden?.nachfrage?.urteil == .belegt)
        let kurz = "Stimmt das? Die Übersicht spricht von 26 Kantonen."
        for text in ["Stimmt das? Die Übersicht spricht von -26 Kantonen.",
                     "Stimmt das? Die Übersicht spricht von 27 Kantonen.",
                     "Stimmt das? Die Übersicht spricht nicht von 26 Kantonen.",
                     "Stimmt das? Frankreich hat 26 Kantone.", kurz + " Und Seen?"] {
            let f = Self.be.auskunft(text, nach: alt)
            #expect(f.faden?.nachfrage == nil && !f.fortsetzung && f.lesefragen.isEmpty, "\(text)")
        }
        for (zusatz, erwartet) in [(" Ich habe Angst.", Lernsuche.Ergebnis.hilfe),
                                   (" a@b.ch", .persönlich), (" Heute?", .zeitabhängig),
                                   (String(repeating: " ", count: 161), .zuLang)] {
            let f = Self.be.auskunft(kurz + zusatz, nach: alt)
            #expect(f.antwort == erwartet && f.faden == nil && !f.fortsetzung && f.lesefragen.isEmpty)
        }
    }

    @Test func ergaenzungenMitFehlendemBezugOderMehrdeutigerZuordnungVerwerfen() throws {
        let original = Quellenweg.vollständigeAussagen
        let zeile = "schweiz-foederalismus-0|Die Schweiz hat 26 Kantone."
        try #require(original.contains(zeile))
        for ersatz in ["", zeile + "\n" + zeile, "unbekannt-0|Die Schweiz hat 26 Kantone.",
                       "schweiz-foederalismus-0|Die Übersicht spricht von 26 Kantonen.",
                       "schweiz-foederalismus-0|Die Schweiz hat 24 Kantone.",
                       "schweiz-foederalismus-0|Die Erde dreht sich jeden Tag um die eigene Achse.",
                       "schweiz-foederalismus-0|Die Schweiz hat 26 Kantone?",
                       "schweiz-foederalismus-0|Mehr unter https://beispiel.invalid."] {
            let neu = original.replacingOccurrences(of: zeile, with: ersatz)
            #expect(!Quellenweg.vollständigeFragen(Quellenweg.fragentext, zusätze: neu), "\(ersatz)")
        }
    }

    @Test func unvollstaendigeOderDoppelteTabellenNichtLaden() throws {
        let basis = Quellenweg.fragentext
        let kopf = try #require(basis.split(separator: "\n").first)
        let f = kopf.split(separator: "|").map(String.init)
        try #require(f.count == 5)
        #expect(!Quellenweg.vollständigeFragen(String(basis.dropFirst(kopf.count))))
        #expect(!Quellenweg.vollständigeFragen(basis + "\n" + String(kopf)))
        for (feld, wert) in [(0, "neue-karte"), (1, f[2]), (2, "Kurz?"), (3, String(f[3].dropLast())),
                             (4, "lies"), (4, "Rufe https://beispiel.invalid auf."), (4, f[4] + "|neu")] {
            var neu = f
            neu[feld] = wert
            let text = neu.joined(separator: "|") + String(basis.dropFirst(kopf.count))
            #expect(!Quellenweg.vollständigeFragen(text), "\(wert)")
        }
    }

    @Test func keinUrteilUeberEinAnderesLandOderEineAndereZahl() throws {
        let richtig = try #require(Self.be.auskunft("Hat die Schweiz 26 Kantone?").faden)
        #expect(richtig.nachfrage?.urteil == .belegt)
        #expect(Self.be.auskunft("Hat die Schweiz 24 Kantone?").faden?.nachfrage?.urteil == .widerspricht)
        for s in ["Hat die Schweiz 27 Kantone?", "Hat die Schweiz -26 Kantone?", "Hat die Schweiz 2,6 Kantone?",
                  "Hat die Schweiz nicht 26 Kantone?", "Hat Frankreich 26 Kantone?", "Hat die Schweiz 26 Kantone? Und Seen?"] {
            #expect(Self.be.auskunft(s, nach: richtig).faden?.nachfrage == nil, "\(s)")
        }
    }

    @Test func offeneFrageErklaerenUndWiederAufnehmen() throws {
        let s = Self.be
        let f = try #require(s.auskunft("Dauert eine Reise zum Mars genau sieben Monate?").faden)
        #expect(f.nachfrage?.urteil == .offen && f.text.contains("Reisezeit fehlt"))
        let w = s.auskunft("Warum?", nach: f)
        let warum = try #require(w.faden)
        #expect(w.fortsetzung && warum.text.contains("Oxidation") && warum.text.contains("Reisezeit fehlt"))
        let anders = try #require(s.auskunft("Ich verstehe nicht.", nach: warum).faden)
        #expect(anders.sicht == .anders && anders.nachfrage == f.nachfrage)
        #expect(s.auskunft("Stimmt das?", nach: anders).faden == f)
        let fremd = try #require(s.auskunft("Hat die Schweiz 26 Kantone?", nach: f).faden)
        let zweite = try #require(fremd.nachfrage)
        #expect(f.nachlesen(zweite) == nil)
        #expect(s.auskunft("Saturn", nach: f).faden?.nachfrage == nil)
        let karte = try #require(f.karte)
        #expect(Fragefaden(karte).nachfrage == nil)
    }

    @Test func alleTextfragenBleibenInJederAnsichtBeiIhrerQuelle() throws {
        var geprüft = 0
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                let f = try #require(Fragefaden(k).nachlesen(n))
                for sicht in Fragefaden.Sicht.allCases {
                    let neu = f.wechseln(sicht)
                    #expect(neu.karte == k && neu.nachfrage == n && neu.quelle == k.herkunft)
                    #expect(neu.text.hasPrefix(n.frage + "\n\n"), "\(n.id) · \(sicht)")
                    #expect(neu.wechseln(.irrtum) == f)
                    #expect(neu.vergleich == (sicht == .zeigen ? k.probe : nil))
                }
                let kurz = f.wechseln(.kurz).text
                #expect(kurz.contains(n.urteil.titel))
                #expect(kurz.contains(n.urteil == .offen ? n.lücke : n.belegt))
                let anders = f.wechseln(.anders).text
                if n.urteil == .offen {
                    #expect(anders.contains(n.lücke) && anders.contains(n.nachsehen))
                } else {
                    #expect(anders.contains(n.stelle) && anders.contains(n.belegt))
                }
                let zeigen = f.wechseln(.zeigen).text
                #expect(zeigen.contains(k.beleg) && zeigen.hasSuffix("Eine andere Aufgabe zum Thema\n\n" + k.probiere))
                #expect(zeigen.contains(n.nachsehen) == (n.urteil == .offen))
                geprüft += 1
            }
        }
        #expect(geprüft == 360)
    }

    @Test func reisedauerNichtDurchMarsfarbeErsetzen() throws {
        let suche = Self.be
        let frage = "Dauert eine Reise zum Mars genau sieben Monate?"
        let mars = try #require(suche.auskunft(frage).faden)
        let warum = try #require(suche.auskunft("Warum?", nach: mars).faden)
        let anders = try #require(suche.auskunft("Ich verstehe nicht.", nach: warum).faden)
        #expect(anders.text.contains("Reisezeit fehlt") && anders.text.contains("Missionsbericht"))
        #expect(!anders.text.contains("Eisenkette"))
        let kurz = try #require(suche.auskunft("Noch einfacher!", nach: anders).faden)
        #expect(kurz.text.contains("Reisezeit fehlt") && !kurz.text.contains("Marsboden"))
        let zeigen = try #require(suche.auskunft("Zeig es mir", nach: kurz).faden)
        #expect(zeigen.text.hasPrefix(frage) && zeigen.text.contains("Datum des Starts"))
        #expect(zeigen.text.contains("Eine andere Aufgabe zum Thema") && zeigen.vergleich == mars.karte?.probe)
        #expect(suche.auskunft("Stimmt das?", nach: zeigen).faden == mars)
        let thema = try #require(suche.auskunft("Mars", nach: zeigen).faden)
        #expect(thema.nachfrage == nil && thema.text.contains("Marsboden"))
    }

    @Test func nachfrageZuFalscherZahlBleibtEinWiderspruch() throws {
        let suche = Self.lu
        for (zahl, urteil) in [("24", Quellenweg.Urteil.widerspricht), ("26", .belegt)] {
            let frage = "Hat die Schweiz " + zahl + " Kantone?"
            let f = try #require(suche.auskunft(frage).faden)
            let kurz = suche.auskunft("Kurz gesagt", nach: f)
            let k = try #require(kurz.faden)
            #expect(kurz.fortsetzung && k.text.hasPrefix(frage) && k.text.contains(urteil.titel))
            #expect(k.text.contains("26 Kantone") && k.nachfrage?.urteil == urteil)
            let anders = try #require(suche.auskunft("Sag es bitte anders", nach: k).faden)
            #expect(anders.text.contains("26 Kantone") && anders.nachfrage == f.nachfrage)
            #expect(suche.auskunft("Stimmt das?", nach: anders).faden == f)
        }
    }

    @Test func quellenfrageGehtBeiSchutzUndThemenwechselVerloren() throws {
        let suche = Self.be
        let f = try #require(suche.auskunft("Dauert eine Reise zum Mars genau sieben Monate?").faden)
        let anders = try #require(suche.auskunft("Sag es anders", nach: f).faden)
        for (text, art) in [("Meine Adresse", Lernsuche.Ergebnis.persönlich),
                            ("Ich habe Angst.", .hilfe), ("Wie spät ist es?", .zeitabhängig)] {
            let aus = suche.auskunft(text, nach: anders)
            #expect(aus.antwort == art && aus.faden == nil && !aus.fortsetzung)
            #expect(suche.auskunft("Sag es anders", nach: aus.faden).faden == nil)
        }
        let neu = try #require(suche.auskunft("Hat die Schweiz 26 Kantone?", nach: anders).faden)
        let kurz = try #require(suche.auskunft("Noch einfacher!", nach: neu).faden)
        #expect(kurz.text.contains("26 Kantone") && !kurz.text.contains("Reisezeit"))
        #expect(kurz.quelle == neu.quelle && kurz.quelle != f.quelle)
    }

    @Test func hausfrageBehaeltNurDieKanonischeKarte() throws {
        var b = Hausblatt(kanton: .bern, klasse: 1)
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                b.auftrag = "Bitte  " + n.frage.lowercased()
                let alt = b
                let fund = try #require(Lernsuche.Hausfund(b, in: Self.be), "\(n.frage)")
                #expect(fund.öffnen(.bern, 1)?.faden?.nachfrage == n)
                #expect(fund.öffnen(.luzern, 1) == nil && fund.öffnen(.bern, 2) == nil)
                #expect(fund.titel == "Nachlesen · " + k.titel && b == alt)
            }
        }
    }

    @Test func schutzUndZeitschrankenGehenDemWortlautVor() throws {
        let a = "Hat die Schweiz 26 Kantone?"
        let f = try #require(Self.lu.auskunft(a).faden)
        for (eingabe, art) in [("Ich habe Angst. " + a, Lernsuche.Ergebnis.hilfe),
                              ("Meine Adresse. " + a, .persönlich), (String(repeating: " ", count: 161) + a, .zuLang),
                              ("Stimmt das: In unserem Dorf geht die Sonne heute um sieben Uhr auf.", .zeitabhängig)] {
            let fund = Self.lu.auskunft(eingabe, nach: f)
            #expect(fund.antwort == art && fund.faden == nil, "\(eingabe)")
        }
        for i in [0, 7] {
            #expect(Lernsuche(kanton: .luzern, stufe: i).auskunft(a).faden == nil)
        }
    }

    @Test func warumLiefertAuchDieKurzeAntwortUndErkenntDieZifferEins() throws {
        let s = Self.lu
        let saturn = try #require(s.auskunft("Woraus bestehen die Ringe des Saturn?").faden)
        #expect(saturn.text.contains("Eis und Gestein") && saturn.sicht == .warum)
        for frage in ["Warum ist 1 keine Primzahl?", "Wieso ist die 1 keine Primzahl?", "Weshalb ist die Eins keine Primzahl?"] {
            let f = try #require(s.auskunft(frage).faden, "\(frage)")
            #expect(f.karte?.id == "zahlreihe-primzahl" && f.text.contains("nur einen"))
        }
        for frage in ["Warum ist -1 keine Primzahl?", "Warum ist 1,1 keine Primzahl?", "Warum ist 1/2 keine Primzahl?"] {
            #expect(s.auskunft(frage).faden?.karte?.id != "zahlreihe-primzahl")
        }
    }

    @Test func hilferufGehtAuchAufAltemHausblattVor() throws {
        var b = Hausblatt(kanton: .bern, klasse: 3)
        b.auftrag = "Warum entsteht ein Schatten?"
        b.thema = "zurueckgezogene-lernseite"
        #expect(b.hinweis == .ungültig)
        b.weg = "Ich habe Angst."
        #expect(b.hinweis == .hilfe)
        let suche = Lernsuche(kanton: .bern, stufe: 3)
        #expect(b.themenvorschläge(in: suche).isEmpty)
        #expect(Lernsuche.Hausfund(b, in: suche) == nil)
        b.weg = ""
        #expect(b.hinweis == .ungültig)
        b.thema = nil
        b.sachweg = try #require(Sachweg(klasse: 4))
        b.weg = "Hilf"
        b.fassung = "mir"
        #expect(b.hinweis == .hilfe)
        b.fassung = ""
        #expect(b.hinweis == .ungültig)
    }

    @Test func eigenerRechenwegBleibtBisZurBewusstenWiederwahlVomBlattGetrennt() throws {
        let seite = UUID()
        let text = "Wie viele Äpfel sind es zusammen?"
        var b = Hausblatt(kanton: .luzern, klasse: 3)
        b.auftrag = text
        var weg = try #require(Sachweg(klasse: 3))
        weg.anfangen(.zeichnen)
        let modell = weg.zuordnen(.zusammen)
        let paar = weg.einsetzen("3", "4")
        #expect(modell == .weiter && paar == .weiter)
        weg.helfen()
        b.sachweg = weg
        var wahl = Hausblatt.Wegwahl()
        wahl.vorÄnderung(b, profil: .fuchs, seite: seite)
        for neuerText in [text + "!", "", text.lowercased(), text + " "] {
            b.auftrag = neuerText
            wahl.prüfen(b, profil: .fuchs, seite: seite)
            #expect(wahl.vorgemerkt && b.sachweg == nil)
            #expect(wahl.passend(b, profil: .fuchs, seite: seite) == nil)
        }
        b.auftrag = text
        b.weg = "Ich lege zwei Reihen."
        b.fassung = "Ich zähle die beiden Reihen."
        b.skizze = Data([1, 2, 3])
        let daten = try JSONEncoder().encode(b)
        let gelesen = try JSONDecoder().decode(Hausblatt.self, from: daten)
        #expect(gelesen == b && gelesen.sachweg == nil)
        let wieder = try #require(wahl.passend(b, profil: .fuchs, seite: seite))
        #expect(wieder == weg && b.sachweg == nil)
        b.sachweg = wieder
        wahl.verwerfen()
        #expect(!wahl.vorgemerkt && b.sachweg == weg)
        #expect(b.weg == gelesen.weg && b.fassung == gelesen.fassung && b.skizze == gelesen.skizze)
    }

    @Test func wegwahlVerfaelltBeiSchutzWechselUndVerwerfen() throws {
        let seite = UUID()
        var b = Hausblatt(kanton: .bern, klasse: 3)
        b.auftrag = "Wie viele bleiben?"
        var weg = try #require(Sachweg(klasse: 3))
        weg.anfangen(.suchen)
        b.sachweg = weg
        var wahl = Hausblatt.Wegwahl()
        wahl.vorÄnderung(b, profil: .fuchs, seite: seite)
        b.auftrag = "Wie viele bleiben"
        b.auftrag = "Wie viele bleiben?"
        #expect(wahl.passend(b, profil: .fuchs, seite: seite) == weg)
        for (profil, nummer) in [(Bildprofil.hase, seite), (.fuchs, UUID())] {
            var alt = wahl
            #expect(alt.passend(b, profil: profil, seite: nummer) == nil)
            alt.prüfen(b, profil: profil, seite: nummer)
            #expect(alt.passend(b, profil: .fuchs, seite: seite) == nil)
        }
        for feld in [\Hausblatt.auftrag, \Hausblatt.weg, \Hausblatt.fassung] {
            for text in ["Ich habe Angst.", "Meine Adresse", String(repeating: "a", count: 601)] {
                var alt = wahl, gesperrt = b
                gesperrt[keyPath: feld] = text
                alt.prüfen(gesperrt, profil: .fuchs, seite: seite)
                #expect(!alt.vorgemerkt && alt.passend(b, profil: .fuchs, seite: seite) == nil)
            }
        }
        wahl.verwerfen()
        #expect(wahl.passend(b, profil: .fuchs, seite: seite) == nil)
        b.sachweg = try #require(Sachweg(klasse: 3, aufgabe: "k3-1a"))
        wahl.vorÄnderung(b, profil: .fuchs, seite: seite)
        #expect(!wahl.vorgemerkt)
    }

    @Test func englischeLangformBleibtAnDieVerneinungGebunden() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 5)
        let kurz = try #require(suche.auskunft("Was heisst I can’t auf Deutsch?").faden?.seite)
        #expect(kurz.titel == "I can’t — ich kann nicht")
        #expect(kurz.lektion.id == "englisch-4-can-zusatz")
        for frage in ["Was heisst I cannot auf Deutsch?", "Was heisst auf Deutsch «I cannot»?", "I cannot"] {
            #expect(suche.frage(frage) == .gefunden(kurz), "\(frage)")
        }
        let positiv = try #require(suche.auskunft("Was heisst I can auf Deutsch?").faden?.seite)
        #expect(positiv.titel == "I can — ich kann" && positiv.id != kurz.id)
        for frage in ["Was heisst I cannot swim auf Deutsch?", "Was heisst I cannot not auf Deutsch?",
                      "Was heisst I cannot auf Englisch?", "Was heisst I-cannot auf Deutsch?",
                      "Was heisst ou auf Deutsch?", "Was heisst la ferme auf Deutsch?",
                      "Was heisst sûr auf Deutsch?", "Was heisst fermé auf Deutsch?"] {
            #expect(suche.frage(frage) == .unbekannt, "\(frage)")
        }
        let bern = Lernsuche(kanton: .bern, stufe: 4)
        #expect(bern.frage("Was heisst I cannot auf Deutsch?") == .unbekannt)
    }

    @Test func morgenOhneArtikelBietetBeideLesartenJeZielsprache() throws {
        for kanton in Reisekanton.allCases {
            let suche = Lernsuche(kanton: kanton, stufe: 6)
            for (sprache, tag, zeit) in [("Englisch", "tomorrow — morgen", "morning — der Morgen"),
                                         ("Französisch", "demain — morgen", "le matin — der Morgen")] {
                let folgetag = try #require(suche.auskunft("Wie heisst morgen auf \(sprache)?").faden?.seite)
                let tageszeit = try #require(suche.auskunft("Wie heisst der Morgen auf \(sprache)?").faden?.seite)
                #expect(folgetag.titel == tag && tageszeit.titel == zeit)
                #expect(folgetag.id != tageszeit.id)
                for frage in ["Wie heisst Morgen auf \(sprache)?", "Wie sagt man auf \(sprache) «Morgen»?"] {
                    let fund = suche.auskunft(frage)
                    #expect(fund.faden == nil, "\(frage)")
                    #expect(fund.antwort == .nachfragen([folgetag, tageszeit]), "\(frage)")
                }
            }
            #expect(suche.frage("Wie heisst Morgen auf Deutsch?") == .unbekannt)
            #expect(suche.frage("Wie wird morgen das Wetter?") == .zeitabhängig)
        }
    }

    @Test func kommaVorOderNichtBleibtVonDezimalzahlenGetrennt() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 5)
        for (frage, antwort) in [("Ist 8 gerade, oder nicht?", "8 ist gerade."),
                                 ("Ist 7 gerade, oder nicht?", "7 ist ungerade."),
                                 ("Ist 8 ungerade, oder nicht?", "8 ist gerade.")] {
            let fund = try #require(suche.auskunft(frage).faden?.seite, "\(frage)")
            #expect(fund.lektion.id == "ma-2-teilen")
            #expect(fund.erklärung.hasPrefix(antwort) && !fund.ausKatalog)
        }
        for frage in ["Ist 8,5 gerade, oder nicht?", "Ist 8,0 gerade?", "Ist 2,5 eine gerade Zahl?",
                      "Ist 8, gerade oder nicht?", "Ist 3 + 5 gerade, oder nicht?",
                      "Ist 8 gerade,, oder nicht?", "Ist 8.5 gerade, oder nicht?"] {
            if case .gefunden = suche.frage(frage) {
                Issue.record("Unzulässige Zahlenantwort für \(frage)")
            }
        }
    }

    @Test func widerspruchZeigtDieFuerDieFrageEntscheidendenAngaben() throws {
        let stellen = [
            ("natur-fuchs", "einzige Raupennahrung", "nur Brennnesseln"),
            ("natur-licht", "direkte und indirekte Lichtquellen", "direkte und indirekte Lichtquellen"),
            ("technik-rampe", "Kraft längs der Bahn und Weg", "gleichmässig längs der idealen Rampe"),
            ("erde-vulkan", "Aufstieg, Austritt und Erstarren", "austritt und danach erstarrt"),
            ("geschichte-frauenstimmrecht", "Abstimmungen von 1959 und 1971", "1959 die erste Abstimmung"),
            ("kunst-hochdruck", "ausgehobenen Stellen bleiben frei", "Vertiefungen bleiben frei"),
            ("daten-anteil", "positive Gesamtzahl", "mindestens einem Versuch"),
            ("daten-mittel", "Summe aller Werte wird durch deren Anzahl geteilt", "teile die Summe durch die Anzahl der Werte"),
            ("alpen-grimsel", "Pferde und Maultiere als Lasttiere", "Pferde und Maultiere"),
            ("alpen-rigi", "feste Stange zwischen den Gleisen", "fest zwischen den Schienen"),
            ("seen-bodensee", "Bayern und Baden-Württemberg", "Bayern und Baden-Württemberg"),
            ("schlag-xylophon", "Wechsel beider Schlägel auf einem Stab", "mit beiden Schlägeln")
        ]
        for (id, stelle, kern) in stellen {
            let k = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .widerspricht })
            #expect(k.beleg.contains(stelle) && n.belegt.contains(kern), "\(id)")
            let punkte = n.belegt.filter { $0 == "." }.count
            #expect(n.belegt.count < k.beleg.count && punkte == 1)
            for suche in [Self.be, Self.lu] {
                let f = try #require(suche.auskunft(n.frage).faden)
                for sicht in Fragefaden.Sicht.allCases {
                    let g = f.wechseln(sicht)
                    let ganz = sicht == .warum || sicht == .zeigen
                    #expect(g.text.contains(ganz ? k.beleg : n.belegt) && g.quelle == k.herkunft, "\(id) · \(sicht)")
                    #expect(g.text.contains(k.beleg) == ganz)
                }
            }
        }
    }

    @Test func ersteAbstimmungBleibtVonZweiterUndFehlenderDorfzahlGetrennt() throws {
        let frage = "Fand die erste eidgenössische Abstimmung zum Frauenstimmrecht 1929 statt?"
        let erste = try #require(Self.lu.auskunft(frage).faden)
        let fund = Self.lu.auskunft("Stimmt das? Die erste der beiden Abstimmungen war 1929.")
        #expect(fund.faden == nil && fund.lesefragen.map(\.frage) == [frage])
        let wahl = try #require(fund.lesefragen.first)
        let gleich = try #require(Self.lu.bestätigen(wahl)?.faden)
        let ganz = "Stimmt das? Die erste eidgenössische Abstimmung zum Frauenstimmrecht fand 1929 statt."
        #expect(Self.lu.auskunft(ganz).faden == erste)
        #expect(erste == gleich && erste.nachfrage?.urteil == .widerspricht)
        #expect(erste.text.contains("Petition von 1929") && erste.text.contains("1959 die erste Abstimmung"))
        let zweite = try #require(Self.lu.auskunft("War die zweite eidgenössische Abstimmung zum Frauenstimmrecht im Jahr 1971?", nach: erste).faden)
        #expect(zweite.nachfrage?.urteil == .belegt && zweite.text.contains("Die zweite der genannten Abstimmungen war 1971."))
        let dorf = try #require(Self.lu.auskunft("Stimmten in unserem Dorf zweihundert Personen über das Frauenstimmrecht ab?", nach: zweite).faden)
        #expect(dorf.nachfrage?.urteil == .offen && dorf.text.contains("Teilnehmerzahl"))
        #expect(!dorf.text.contains("1959") && dorf.text.contains("Ergebnistabelle"))
    }

    @Test func alleGegenfragenUndLeserundenVerwendenDieselbeKorrektur() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        var geprüft = 0, ergänzt = 0
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .widerspricht })
            let f = try #require(Quellenweg.finden("Stimmt das: " + s.aussagen[1]))
            #expect(f == n && n.belegt == s.gegenbeleg)
            var r = try #require(Quellenweg(k, reihenfolge: 0))
            var tipps = Set<String>()
            for urteil in Quellenweg.Urteil.allCases {
                r.helfen()
                r.helfen()
                let tipp = try #require(r.schritt)
                tipps.insert(tipp)
                #expect(r.grund == nil && r.ergebnis == nil)
                r.wählen(urteil)
                r.prüfen()
                #expect(r.fertig && !r.aufgedeckt)
                if urteil == .widerspricht {
                    let grund = try #require(r.grund)
                    #expect(grund.contains(n.belegt) && r.lesetext.contains(grund))
                    if n.belegt != s.aussagen[0] {
                        #expect(tipp.contains(n.stelle))
                        ergänzt += 1
                    }
                }
                r.weiter()
            }
            #expect(tipps.count == 1)
            geprüft += 1
        }
        #expect(geprüft == 120 && ergänzt == 120)
    }

    @Test func lesefrageMitDreherErstNachBestaetigungBeantworten() throws {
        let frage = "Wirft der Mond Sonnenlicht zurück?"
        let fund = Self.lu.auskunft("Wirft der Mond Sonennlicht zurück?")
        #expect(fund.antwort == .unbekannt && fund.faden == nil && !fund.fortsetzung)
        #expect(fund.vorschläge.isEmpty && fund.bild == nil && fund.waage == nil && fund.vergleich == nil)
        #expect(fund.stellen.isEmpty && fund.sprache.isEmpty && fund.sachwissen.isEmpty)
        #expect(fund.lesefragen.map(\.frage) == [frage])
        let vorschlag = try #require(fund.lesefragen.first)
        let neu = try #require(Self.lu.bestätigen(vorschlag))
        #expect(neu == Self.lu.auskunft(frage) && neu.lesefragen.isEmpty)
        #expect(neu.faden?.nachfrage?.urteil == .belegt && neu.faden?.karte?.id == "natur-mond")
        #expect(Lernsuche(kanton: .bern, stufe: 6).bestätigen(vorschlag) == nil)
        #expect(Lernsuche(kanton: .luzern, stufe: 5).bestätigen(vorschlag) == nil)
    }

    @Test func lesefrageMitDreherLoestAlteFrageAbUndBehaeltVerneinung() throws {
        let alt = try #require(Self.be.auskunft("Hat die Schweiz 26 Kantone?").faden)
        let frage = "Wirft der Mond gar kein Sonnenlicht zurück?"
        let fund = Self.be.auskunft("Wirft der Mond gar kein Sonennlicht zurück?", nach: alt)
        #expect(fund.antwort == .unbekannt && fund.faden == nil && !fund.fortsetzung)
        #expect(fund.lesefragen.map(\.frage) == [frage])
        let wahl = try #require(fund.lesefragen.first)
        let mond = try #require(Self.be.bestätigen(wahl)?.faden)
        #expect(mond.nachfrage?.frage == frage && mond.nachfrage?.urteil == .widerspricht)
        let warum = Self.be.auskunft("Warum?", nach: mond)
        let f = try #require(warum.faden)
        #expect(warum.fortsetzung && f.sicht == .warum && f.nachfrage == mond.nachfrage)
        #expect(f.quelle == mond.quelle && f.quelle != alt.quelle)
    }

    @Test func hausblattUebergibtNurDieZuBestaetigendeLesefrage() throws {
        var b = Hausblatt(kanton: .luzern, klasse: 6)
        b.auftrag = "Wirft der Mond Sonennlicht zurück?"
        b.weg = "Ich zeichne einen gelben Pfeil."
        let alt = b
        let fund = try #require(Lernsuche.Hausfund(b, in: Self.lu))
        #expect(fund.öffnen(.bern, 6) == nil && fund.öffnen(.luzern, 5) == nil)
        let offen = try #require(fund.öffnen(.luzern, 6))
        #expect(offen == Self.lu.auskunft(b.auftrag) && offen.faden == nil && offen.antwort == .unbekannt)
        #expect(offen.lesefragen.map(\.frage) == ["Wirft der Mond Sonnenlicht zurück?"])
        let wahl = try #require(offen.lesefragen.first)
        #expect(Self.lu.bestätigen(wahl) == Self.lu.auskunft("Wirft der Mond Sonnenlicht zurück?"))
        #expect(b == alt && fund.öffnen(.luzern, 6) == offen)
        b.weg = "Ich habe Angst."
        #expect(Lernsuche.Hausfund(b, in: Self.lu) == nil)
    }

    @Test func schutzGehtAuchBeiEinemLesefragendreherVor() throws {
        let text = "Wirft der Mond Sonennlicht zurück?"
        let vorher = try #require(Self.lu.auskunft("Wirft der Mond Sonnenlicht zurück?").faden)
        for (eingabe, art) in [("Meine Adresse. " + text, Lernsuche.Ergebnis.persönlich),
                              (text + " Ich habe Angst.", .hilfe),
                              (String(repeating: " ", count: 161) + text, .zuLang)] {
            let fund = Self.lu.auskunft(eingabe, nach: vorher)
            #expect(fund.antwort == art && fund.lesefragen.isEmpty && fund.faden == nil && !fund.fortsetzung)
        }
        for klasse in [0, 7] {
            #expect(Lernsuche(kanton: .luzern, stufe: klasse).auskunft(text).lesefragen.isEmpty)
        }
    }

    @Test func keineLesefrageBeiGeaenderterAussageOderAnhang() throws {
        let alt = try #require(Self.be.auskunft("Hat die Schweiz 26 Kantone?").faden)
        for text in ["Hat die Schweiz 62 Kantone?", "Hat die Schweiz 27 Kantnoe?",
                     "Hat die Schweiz -26 Kantnoe?", "Hat die Schweiz 2,6 Kantnoe?",
                     "Hat die Schweiz nicht 26 Kantnoe?", "Hat Frankreich 26 Kantnoe?",
                     "Wirft der Mond gar kien Sonnenlicht zurück?", "Wirft der Mond nicht Sonennlicht zurück?",
                     "Wirft der Mond Sonennlicht zurück? Und Seen?", "Wirft der Mond Sonennlicht zurück? 4",
                     "Wirft der Mond Sonennlicht zurcük?", "Sonennlicht zurück?"] {
            let fund = Self.be.auskunft(text, nach: alt)
            #expect(fund.lesefragen.isEmpty && fund.faden?.nachfrage == nil, "\(text)")
        }
    }

    @Test func alleLesefragenBietenBeiEinemFremdbuchstabenNurDenWortlautAn() throws {
        var anzahl = 0
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                #expect(Quellenweg.fragevorschläge(n.frage).isEmpty)
                var wörter = n.frage.dropLast().split(separator: " ").map(String.init)
                let i = try #require(wörter.indices.dropFirst().first {
                    let wort = wörter[$0]
                    return wort.count >= 4 && wort.first?.isUppercase == true && wort.allSatisfy(\.isLetter)
                })
                wörter[i] = "x" + wörter[i]
                let versuch = wörter.joined(separator: " ") + "?"
                #expect(Quellenweg.fragevorschläge(versuch) == [n.frage], "\(versuch)")
                #expect(Quellenweg.fragevorschläge(versuch + " Und hier?").isEmpty)
                #expect(Quellenweg.finden(versuch) == nil)
                let auskunft = Self.lu.auskunft(versuch)
                #expect(auskunft.lesefragen.map(\.frage) == [n.frage] && auskunft.faden == nil, "\(versuch)")
                anzahl += 1
            }
        }
        #expect(anzahl == 360)
    }

    @Test func lesefrageErlaubtGenauEineLokaleKorrektur() {
        for wort in ["Sonnenlich", "Sonennlicht", "Sonnenlichtt", "Sonnenlixht"] {
            #expect(Quellenweg.fragevorschläge("Bitte  wirft der Mond " + wort + "  .").isEmpty)
            #expect(Quellenweg.fragevorschläge("Bitte  wirft der Mond " + wort + " zurück  .") ==
                    ["Wirft der Mond Sonnenlicht zurück?"])
        }
        for wort in ["Sonnnlict", "Sonn3nlicht", "Sonnen-licht", "Sonnen licht", "Sonnenlicht?"] {
            #expect(Quellenweg.fragevorschläge("Wirft der Mond " + wort + " zurück?").isEmpty)
        }
        #expect(Quellenweg.fragevorschläge("Hat die Schweiz 26 Kantnoe?") == ["Hat die Schweiz 26 Kantone?"])
    }

    @Test func gegenbelegeErklaerenDenUnterschiedAnDerPassendenTextstelle() throws {
        let stellen = [
            ("natur-tag", "tägliche Drehung der Erde um ihre Achse vom jährlichen Umlauf um die Sonne", "jeden Tag um ihre Achse"),
            ("technik-hebel", "Produkt aus Kraft und Hebelarm auf jeder Seite", "Kraft mal Länge des Hebelarms"),
            ("weltall-mars", "Oxidation eisenhaltiger Minerale im Boden", "Eisen in Mineralen im Boden"),
            ("karte-legende", "Signaturen, Farben und Abkürzungen", "Kartenzeichen und Abkürzungen"),
            ("zahlreihe-primzahl", "natürliche Zahlen über eins", "nur einen positiven Teiler"),
            ("flaeche-rechteck", "Produkt aus Länge und Breite in derselben Einheit", "multiplizierst du Länge und Breite"),
            ("flaeche-dreieck", "durch die Diagonale gewonnenes Dreieck besitzt die Hälfte der Fläche", "je der Hälfte der Fläche"),
            ("rund-radius", "Verbindung vom Mittelpunkt zur Kreislinie", "nur das andere liegt auf der Kreislinie"),
            ("daten-anzahl", "Anzahl der Beobachtungen, auf die ein bestimmtes Ergebnis zutrifft", "jeden Treffer genau einmal"),
            ("wortart-verb", "Einzahl oder Mehrzahl gemeint ist", "das Subjekt in der Einzahl oder Mehrzahl steht"),
            ("wortart-adjektiv", "mit einem Verb wie «sein» stehen", "nach «ist» ganz am Ende"),
            ("wortbau-grundwort", "die Grundbedeutung vor. Der linke schränkt sie ein", "der linke Teil grenzt sie näher ein"),
            ("sinn-synonym", "wenn ihre Bedeutungen gleich oder ähnlich genug sind", "ihre Bedeutungen dort ähnlich genug sind"),
            ("sinn-doppelt", "sprachlichen Form überein, bezeichnen jedoch unterschiedliche Dinge", "gleiche Form und verschiedene Bedeutungen"),
            ("luzern-spreuerbruecke", "Name mit der Spreu aus den Mühlen erklärt", "Spreu aus den Mühlen"),
            ("seen-genfersee", "fliesst bei Genf weiter in Richtung Mittelmeer", "fliesst bei Genf weiter")
        ]
        #expect(Set(stellen.map { $0.0 }).count == 16)
        for (id, stelle, kern) in stellen {
            let k = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .widerspricht })
            let ja = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .belegt })
            #expect(k.beleg.contains(stelle) && n.belegt.contains(kern) && n.belegt != ja.belegt, "\(id)")
            if id == "wortart-adjektiv" {
                #expect(n.belegt.contains("Im Beispiel «Der Drache ist müde»"))
                #expect(!k.beleg.contains("Der Drache") && k.beleg.contains("«sein»"))
            }
            #expect(n.belegt.count < k.beleg.count && n.belegt.filter { $0 == "." }.count == 1)
            for suche in [Self.be, Self.lu] {
                let f = try #require(suche.auskunft(n.frage).faden)
                #expect(f.nachfrage == n && f.text.contains(kern), "\(id)")
                #expect(f.wechseln(.kurz).text.contains(kern) && f.wechseln(.anders).text.contains(kern))
                #expect(f.wechseln(.warum).text.contains(stelle) && f.quelle == k.herkunft)
            }
        }
    }

    @Test func offeneAngabeLaesstSichMitDemVorgeschlagenenSchrittPruefen() throws {
        let stellen = [
            ("natur-schatten", "Massstab der Zeichnung", "mit dem Massstab um"),
            ("kultur-klickkoeder", "Zahl der Klicks", "aller Aufrufe"),
            ("geschichte-frauenstimmrecht", "Teilnehmerzahl", "das Dorf einzeln"),
            ("wald-laub", "über acht Wochen", "Ende der achten Woche"),
            ("tierwelt-storch", "ganzen Winter", "Beginn bis zum Ende des Winters"),
            ("zahlreihe-teiler", "Die 24 kennen wir schon", "positive ganze Zahl"),
            ("zahlreihe-primzahl", "letzte Zahl der ersten Zeile", "zwei verschiedene positive Teiler"),
            ("flaeche-rand", "beiden Seitenlängen", "verdopple das Ergebnis"),
            ("flaeche-dreieck", "eines passenden Rechtecks", "derselben Grundseite und Höhe"),
            ("rund-radius", "beim Zeichnen", "Mittelpunkt des gezeichneten Kreises"),
            ("alpen-rigi", "sitzenden Personen", "besetzten Sitzplätze"),
            ("saiten-klavier", "Farbe und Material", "Beschreibung dieses Klaviers"),
            ("luzern-kapellbruecke", "wer die Bilder wann", "genaue Branddatum"),
            ("textil-weben", "Zahl der Kettfäden", "ganze Stoffbreite"),
            ("zeichen-komma", "Satz über den Einkauf", "Wörter nach «und»"),
            ("alltag-eisschrank", "Gewichtsangabe für den grössten Eisblock", "für genau diesen Block")
        ]
        #expect(Set(stellen.map { $0.0 }).count == 16)
        for (id, fehlt, schritt) in stellen {
            let k = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .offen })
            switch id {
            case "flaeche-dreieck":
                #expect(n.nachsehen.contains("senkrechte Höhe mit dem Massstab in Meter"))
                #expect(n.nachsehen.contains("Halbiere") && n.nachsehen.contains("4 Quadratmeter"))
            case "kultur-klickkoeder":
                #expect(n.frage.contains("an einem Tag") && n.lücke.contains("jeden einzelnen Tag"))
                #expect(n.nachsehen.contains("Tag für Tag") && n.nachsehen.contains("genau 100"))
                let r = try #require(Quellenweg(k, reihenfolge: 4))
                #expect(r.aussage.contains("an einem Tag hundertmal") && !r.aussage.contains("heute"))
                #expect(Quellenweg.finden("Stimmt das: " + r.aussage) == n)
            case "geschichte-frauenstimmrecht":
                #expect(n.nachsehen.contains("welches Dorf und welche Abstimmung"))
                #expect(n.nachsehen.contains("Zahl der Teilnehmenden"))
            default: break
            }
            #expect(n.lücke.contains(fehlt) && n.nachsehen.contains(schritt), "\(id)")
            let f = try #require(Self.lu.auskunft(n.frage).faden)
            #expect(f.nachfrage == n && f.text.contains(fehlt) && f.text.contains(schritt))
            #expect(f.wechseln(.kurz).text.contains(fehlt) && f.wechseln(.zeigen).text.contains(schritt))
            var runde = try #require(Quellenweg(k, reihenfolge: 4))
            runde.wählen(.offen)
            runde.prüfen()
            #expect(runde.fertig && runde.grund?.contains(fehlt) == true, "\(id)")
        }
    }

    @Test func beiTeilernDieBekannteVierundzwanzigUndDieUnbekannteZahlTrennen() throws {
        let f = try #require(Self.be.auskunft("Ist die gesuchte Zahl in unserer Aufgabe ein Teiler von 24?").faden)
        let n = try #require(f.nachfrage)
        #expect(n.urteil == .offen && n.lücke.contains("die Zahl, durch die wir 24 teilen sollen"))
        #expect(n.nachsehen.contains("positive ganze Zahl") && n.nachsehen.contains("Durch null darfst du nie teilen"))
        let anders = try #require(Self.be.auskunft("Sag es anders", nach: f).faden)
        #expect(anders.nachfrage == n && anders.text.contains(n.nachsehen))
        let regel = try #require(Self.be.auskunft("Bleibt beim Teilen einer Zahl durch einen ihrer Teiler immer der Rest eins?", nach: anders).faden)
        #expect(regel.nachfrage?.urteil == .widerspricht && regel.text.contains("ohne Rest"))
    }

    @Test func pruefwegErstNachAufloesungDerOffenenAussage() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        var wege = Set<String>()
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .offen })
            var r = try #require(Quellenweg(k, reihenfolge: 4))
            #expect(r.aussage == s.aussagen[2])
            let start = r.lesetext
            r.helfen()
            let spur = r.lesetext
            r.helfen()
            r.wählen(.widerspricht)
            r.prüfen()
            let neuerVersuch = r.lesetext
            #expect(r.grund == nil && r.rückfrage != nil)
            var aufgedeckt = r
            aufgedeckt.helfen()
            r.wählen(.offen)
            r.prüfen()
            let grund = try #require(r.grund)
            #expect(aufgedeckt.aufgedeckt && aufgedeckt.grund == grund && !r.aufgedeckt)
            #expect(grund.hasPrefix(s.lücke) && r.lesetext.contains(grund), "\(k.id)")
            let teile = grund.components(separatedBy: "\n\nSo kannst du es prüfen\n")
            try #require(teile.count == 2)
            let weg = teile[1]
            #expect((20...160).contains(weg.count))
            wege.insert(weg)
            for vorher in [start, spur, neuerVersuch] {
                #expect(!vorher.contains(weg) && !vorher.contains(s.lücke), "\(k.id)")
            }
            if k.id != "natur-fuchs" && k.id != "seen-genfersee" {
                #expect(weg == n.nachsehen, "\(k.id)")
            }
            for u in [Quellenweg.Urteil.belegt, .widerspricht] {
                r.weiter()
                r.wählen(u)
                r.prüfen()
                #expect(r.fertig && !r.lesetext.contains(weg) && !r.lesetext.contains(n.nachsehen))
            }
        }
        #expect(wege.count == 120)
    }

    @Test func derKonkretePruefwegBleibtInDerFragerundeZuerstVerdeckt() throws {
        var durchgänge = 0
        for k in Wissensbibliothek.karten {
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .offen })
            var r = try #require(Quellenweg(k, reihenfolge: 0))
            for u in Quellenweg.Urteil.allCases {
                if u == .offen { r.helfen() }
                r.wählen(u)
                r.prüfen()
                r.weiter()
            }
            try #require(r.anzahlZumÜben == 1)
            let ersterGrund = try #require(r.grund)
            r.alsFragenÜben()
            try #require(r.zweiteRunde && r.aussage == n.frage)
            r.helfen()
            r.helfen()
            r.wählen(.belegt)
            r.prüfen()
            #expect(r.grund == nil && !r.lesetext.contains(ersterGrund))
            #expect(!r.lesetext.contains(n.nachsehen) && !r.lesetext.contains(n.lücke))
            r.wählen(.offen)
            r.prüfen()
            let grund = try #require(r.grund)
            #expect(grund.contains(n.lücke) && grund.hasSuffix(n.nachsehen))
            #expect(n.antwort == n.frage + "\n\n" + grund && !r.weitere)
            durchgänge += 1
        }
        #expect(durchgänge == 120)
    }

    @Test func zeitOrtUndTierartNurSoGenauWieInDerAussage() throws {
        let fälle = [
            ("natur-fuchs", "Kannst du Eier erkennen?", "die Art noch offen"),
            ("seen-genfersee", "Welches Gewässer bei Genf", "die Rhone bei Genf"),
            ("seen-brienzersee", "Farbe heute", "zu diesem Zeitpunkt"),
            ("wetter-wind", "Beobachtung von heute", "Für diesen Tag"),
            ("luzern-nadelwehr", "heute dort arbeiten", "Die Zahl der Menschen am Wehr")
        ]
        for (id, zurAussage, zurFrage) in fälle {
            let k = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .offen })
            var r = try #require(Quellenweg(k, reihenfolge: 4))
            r.wählen(.offen)
            r.prüfen()
            let grund = try #require(r.grund)
            #expect(grund.contains(zurAussage) && !grund.contains(zurFrage), "\(id)")
            #expect(n.antwort.contains(zurFrage) && !n.antwort.contains(zurAussage), "\(id)")
            if id == "seen-genfersee" { #expect(!grund.contains("Rhone")) }
            if id == "natur-fuchs" { #expect(!grund.contains("Kleinen Fuchses")) }
        }
    }

    @Test func nachpruefenTrenntHinweiseVonDenGesuchtenAngaben() throws {
        let fälle = [
            ("natur-jahreszeiten", "wie viele Regentage", "Vergleicht erst danach"),
            ("natur-falter", "derselben Puppe", "Datum und Uhrzeit"),
            ("kultur-hypokaust", "wirklich dabei", "Liste der Eingeladenen"),
            ("kultur-landessprachen", "anonyme Übersicht", "Fehlen Antworten"),
            ("kultur-alphorn", "genau dem Alphorn", "auf der Bühne"),
            ("technik-rampe", "senkrechte Höhe", "schrägen Bahn"),
            ("weltall-mars", "Missionsbericht", "nur für diese Reise"),
            ("wetter-wind", "woher der Wind kommt", "wohin er weht"),
            ("erde-vulkan", "auch die Kurven", "Massstab in Meter"),
            ("karte-hoehe", "Höhe am Start", "Ziel 80 Meter höher"),
            ("wald-totholz", "jede Art einmal", "zur selben Art"),
            ("stoffe-papier", "Seiten und den Umschlag", "100 Prozent"),
            ("daten-anteil", "mindestens einen Versuch", "Verdopple die Trefferzahl"),
            ("daten-mittel", "mindestens einen Messwert", "derselben Einheit"),
            ("zeichen-rede", "Begleitsatz", "dieselbe Figur"),
            ("wortbau-chen", "den Namen erklärt", "allein verrät den Grund nicht"),
            ("sinn-gegenteil", "Markierungen des Kindes", "die Paare"),
            ("luzern-nadelwehr", "tatsächlich dort", "wer eingeteilt war"),
            ("alltag-waschtag", "mehrere Einträge", "einzelner Dienstag"),
            ("blasen-querfloete", "Material", "silberne Farbe"),
            ("tanz-kanon", "jedes Kind einmal", "Zahl der Einsätze"),
            ("textil-stricken", "ohne ihn zu dehnen", "100 Zentimeter")
        ]
        #expect(Set(fälle.map { $0.0 }).count == 22)
        for (id, merkmal, grenze) in fälle {
            let k = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(k).first { $0.urteil == .offen })
            #expect(n.nachsehen.contains(merkmal) && n.nachsehen.contains(grenze), "\(id)")
            for suche in [Self.lu, Self.be] {
                let fund = try #require(suche.auskunft(n.frage).faden)
                #expect(fund.nachfrage == n && fund.quelle == k.herkunft)
                let warum = try #require(suche.auskunft("Wie kann ich das prüfen?", nach: fund).faden)
                #expect(warum.text.contains(k.beleg) && warum.text.contains(n.nachsehen))
                let kurz = warum.wechseln(.kurz)
                #expect(kurz.text.contains(n.lücke) && !kurz.text.contains(n.nachsehen))
            }
        }
    }

    @Test func einzelneBitteBleibtAnDerVollstaendigenLesefrage() throws {
        var anzahl = 0
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                let satz = String(n.frage.dropLast())
                for f in ["Bitte, " + n.frage, satz + ", bitte?", satz + " bitte ?"] {
                    #expect(Quellenweg.finden(f) == n, "\(f)")
                    #expect(Quellenweg.fragevorschläge(f).isEmpty, "\(f)")
                }
                anzahl += 1
            }
        }
        #expect(anzahl == 360)
        let original = "Wirft der Mond Sonnenlicht zurück?"
        for suche in [Self.be, Self.lu] {
            let f = try #require(suche.auskunft(original).faden)
            #expect(suche.auskunft("Bitte, " + original).faden == f)
            #expect(suche.auskunft("Wirft der Mond Sonnenlicht zurück, bitte?").faden == f)
            for text in ["Bitte, wirft der Mond Sonennlicht zurück?", "Wirft der Mond Sonennlicht zurück, bitte?"] {
                let fund = suche.auskunft(text, nach: f)
                #expect(fund.faden == nil && !fund.fortsetzung && fund.lesefragen.map(\.frage) == [original])
            }
        }
    }

    @Test func tastaturOhneUmlauteFuehrtErstZurWahlDerLesefrage() throws {
        var anzahl = 0
        for k in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(k) {
                let klein = n.frage.lowercased()
                let text = klein.replacingOccurrences(of: "ä", with: "ae")
                    .replacingOccurrences(of: "ö", with: "oe")
                    .replacingOccurrences(of: "ü", with: "ue")
                guard text != klein else { continue }
                #expect(Quellenweg.finden(text) == nil)
                #expect(Quellenweg.fragevorschläge(text) == [n.frage], "\(text)")
                #expect(Quellenweg.fragevorschläge(text + " Und warum?").isEmpty)
                anzahl += 1
            }
        }
        #expect(anzahl == 212)
        let alt = try #require(Self.be.auskunft("Hat die Schweiz 26 Kantone?").faden)
        let fund = Self.be.auskunft("Wirft der Mond gar kein Sonnenlicht zurueck, bitte?", nach: alt)
        #expect(fund.antwort == .unbekannt && fund.faden == nil && !fund.fortsetzung)
        #expect(fund.lesefragen.map(\.frage) == ["Wirft der Mond gar kein Sonnenlicht zurück?"])
        let wahl = try #require(fund.lesefragen.first)
        #expect(Self.lu.bestätigen(wahl) == nil)
        let f = try #require(Self.be.bestätigen(wahl)?.faden)
        #expect(f.karte?.id == "natur-mond" && f.nachfrage?.urteil == .widerspricht)
        let beleg = try #require(Self.be.auskunft("Wo steht das?", nach: f).faden)
        #expect(beleg.nachfrage == f.nachfrage && beleg.quelle == f.quelle && beleg.quelle != alt.quelle)
        let frage = "Hatten alle Räume im Römerbad von Augusta Raurica die gleiche Bodenheizung?"
        let teil = frage.replacingOccurrences(of: "Räume", with: "Raeume")
        #expect(Quellenweg.fragevorschläge(teil) == [frage])
    }

    @Test func indirekteFragenOhneUmlauteBietenNurDieGepruefteFrageAn() {
        var anzahl = 0
        for karte in Wissensbibliothek.karten {
            for n in Quellenweg.nachfragen(karte) {
                let satz = String(n.vermutung.dropFirst("Stimmt es, dass ".count))
                let teil = satz.lowercased().replacingOccurrences(of: "ä", with: "ae")
                    .replacingOccurrences(of: "ö", with: "oe")
                    .replacingOccurrences(of: "ü", with: "ue")
                #expect(Quellenweg.fragevorschläge(n.vermutung).isEmpty)
                guard teil != satz.lowercased() else { continue }
                for anfang in ["Stimmt es, dass ", "Stimmt es dass ", "Ist es wahr, dass ", "Ist es wahr dass "] {
                    let text = anfang + teil
                    #expect(Quellenweg.finden(text) == nil, "\(text)")
                    #expect(Quellenweg.fragevorschläge(text) == [n.frage], "\(text)")
                    #expect(Quellenweg.fragevorschläge(text + " Und warum?").isEmpty)
                }
                anzahl += 1
            }
        }
        #expect(anzahl == 212)
    }

    @Test func auchGemischteSchreibungUndAndereStellungVonSichBrauchenEineWahl() {
        let paare = [
            ("alle Raeume im Römerbad von Augusta Raurica die gleiche Bodenheizung hatten",
             "Hatten alle Räume im Römerbad von Augusta Raurica die gleiche Bodenheizung?"),
            ("die alte Haut einer Raupe sich nur ein Stueck weit dehnen kann",
             "Kann sich die alte Haut einer Raupe nur ein Stück weit dehnen?"),
            ("die Raupe im Garten sich am Montag haeutet",
             "Häutet sich die Raupe im Garten am Montag?"),
            ("die verhakten Gesteinsbloecke sich bei einem Erdbeben plötzlich bewegen",
             "Bewegen sich die verhakten Gesteinsblöcke bei einem Erdbeben plötzlich?"),
            ("Homonyme sich in ihrer sprachlichen Form unterscheiden muessen",
             "Müssen sich Homonyme in ihrer sprachlichen Form unterscheiden?")
        ]
        for (teil, frage) in paare {
            for text in ["Bitte, stimmt es, dass " + teil + "?", "Ist es wahr dass " + teil + ", bitte?"] {
                #expect(Quellenweg.finden(text) == nil)
                #expect(Quellenweg.fragevorschläge(text) == [frage], "\(text)")
            }
        }
    }

    @Test func indirekteUmschriftBehaeltUrteilQuelleUndProfilErstNachBestaetigung() throws {
        let paare = [
            ("Ist es wahr dass man auch Nomen fuer Gefühle grossschreibt?", "wortart-nomen-0"),
            ("Stimmt es, dass der Mond gar kein Sonnenlicht zurueckwirft?", "natur-mond-1"),
            ("Bitte, stimmt es dass der Stoff fuer die Tasche zehn Kettfaeden hat?", "textil-weben-2")
        ]
        for suche in [Self.be, Self.lu] {
            let alt = try #require(suche.auskunft("Hat die Schweiz 26 Kantone?").faden)
            for (text, id) in paare {
                let fund = suche.auskunft(text, nach: alt)
                #expect(fund.antwort == .unbekannt && fund.faden == nil && !fund.fortsetzung)
                #expect(fund.leseursprung == nil && fund.lesefragen.count == 1)
                let wahl = try #require(fund.lesefragen.first)
                let neu = try #require(suche.bestätigen(wahl)?.faden)
                #expect(neu.nachfrage?.id == id && neu == suche.auskunft(wahl.frage).faden)
                let beleg = try #require(suche.auskunft("Wo steht das?", nach: neu).faden)
                #expect(beleg.nachfrage == neu.nachfrage && beleg.quelle == neu.quelle && beleg.quelle != alt.quelle)
            }
        }
        var blatt = Hausblatt(kanton: .bern, klasse: 1)
        blatt.auftrag = paare[1].0
        let haus = try #require(Lernsuche.Hausfund(blatt, in: Self.be))
        let fund = try #require(haus.öffnen(.bern, 1))
        #expect(fund.faden == nil && fund.lesefragen.map(\.frage) == ["Wirft der Mond gar kein Sonnenlicht zurück?"])
        let wahl = try #require(fund.lesefragen.first)
        #expect(Lernsuche(kanton: .luzern, stufe: 1).bestätigen(wahl) == nil)
        #expect(Lernsuche(kanton: .bern, stufe: 6).bestätigen(wahl) == nil)
        #expect(Self.be.bestätigen(wahl)?.faden?.nachfrage?.urteil == .widerspricht)
    }

    @Test func indirekteUmschriftDarfKeineWeitereAenderungVerdecken() throws {
        let alt = try #require(Self.lu.auskunft("Hat die Schweiz 26 Kantone?").faden)
        for text in ["Stimmt es, dass das Schweizer Bundesarchiv die Gewaltenteilung von -1848 erklaert?",
                     "Ist es wahr dass das Schweizer Bundesarchiv die Gewaltenteilung von 1847 erklaert?",
                     "Stimmt es nicht, dass der Mond Sonnenlicht zurueckwirft?",
                     "Stimmt es, dass der Mond nicht Sonnenlicht zurueckwirft?",
                     "Ist es wahr, dass der Mond Sonennlicht zurueckwirft?",
                     "Stimmt es, dass der Mond Sonnenlicht zurueckwirft oder nicht?",
                     "Bitte, stimmt es, dass der Mond Sonnenlicht zurueckwirft, bitte?",
                     "Der Mond Sonnenlicht zurueckwirft?",
                     "Stimmt es, dass die Puppenzeit bei diesem Schmetterling genau zwoelf Tage daürt?"] {
            #expect(Quellenweg.finden(text) == nil && Quellenweg.fragevorschläge(text).isEmpty, "\(text)")
            let fund = Self.lu.auskunft(text, nach: alt)
            #expect(fund.lesefragen.isEmpty && fund.faden?.nachfrage == nil && !fund.fortsetzung, "\(text)")
        }
        let text = "Stimmt es, dass der Mond Sonnenlicht zurueckwirft?"
        for (zusatz, erwartet) in [(" Ich habe Angst.", Lernsuche.Ergebnis.hilfe),
                                   (" a@b.ch", .persönlich), (" Heute?", .zeitabhängig),
                                   (String(repeating: " ", count: 161), .zuLang)] {
            let fund = Self.lu.auskunft(text + zusatz, nach: alt)
            #expect(fund.antwort == erwartet && fund.faden == nil && fund.lesefragen.isEmpty && !fund.fortsetzung)
        }
    }

    @Test func ersatzschreibungLaesstZahlenVerneinungenUndZweiteFragenUnberuehrt() throws {
        let alt = try #require(Self.lu.auskunft("Hat die Schweiz 26 Kantone?").faden)
        for text in ["Erklaert das Schweizer Bundesarchiv die Gewaltenteilung von 1847?",
                     "Erklaert das Schweizer Bundesarchiv die Gewaltenteilung von -1848?",
                     "Wirft der Mond nicht Sonnenlicht zurueck?", "Wirft der Mond Sonennlicht zurueck?",
                     "Bitte, wirft der Mond Sonnenlicht zurueck oder nicht?",
                     "Wirft der Mond Sonnenlicht zurueck? Und die Erde?",
                     "Wirft der Mond Sonnenlicht zurück? Bitte?", "Bitte, wirft der Mond Sonnenlicht zurück, bitte?",
                     "Daürt die Puppenzeit bei diesem Schmetterling genau zwoelf Tage?"] {
            #expect(Quellenweg.finden(text) == nil && Quellenweg.fragevorschläge(text).isEmpty, "\(text)")
            let fund = Self.lu.auskunft(text, nach: alt)
            #expect(fund.lesefragen.isEmpty && fund.faden?.nachfrage == nil && !fund.fortsetzung, "\(text)")
        }
        let text = "Bitte, wirft der Mond Sonnenlicht zurueck?"
        for (anhang, erwartet) in [(" Ich habe Angst.", Lernsuche.Ergebnis.hilfe),
                                    (" Meine Adresse", .persönlich), (" Heute?", .zeitabhängig),
                                    (String(repeating: " ", count: 161), .zuLang)] {
            let fund = Self.lu.auskunft(text + anhang, nach: alt)
            #expect(fund.antwort == erwartet && fund.faden == nil && fund.lesefragen.isEmpty)
        }
    }

    @Test func kurzeAnschluesseHabenFuerAlleKartenEinenVollstaendigenWortlaut() throws {
        var erreicht = Set<String>()
        var doppelt = 0
        let index = Quellenweg.anschlusswörter
        #expect(index.count == 120)
        for karte in Wissensbibliothek.karten {
            let start = Fragefaden(karte)
            let fragen = Quellenweg.nachfragen(karte)
            let teile = try #require(index[karte.id])
            try #require(teile.count == 3 && Set(teile).count == 3)
            for teil in teile {
                let text = "Und " + teil + "?"
                let wahl = try #require(Quellenweg.anschlussfragen(text, nach: start))
                try #require((1...2).contains(wahl.count), "\(karte.id) · \(teil)")
                if wahl.count == 2 { doppelt += 1 }
                #expect(Quellenweg.anschlussfragen(text, nach: nil) == [])
                #expect(Quellenweg.anschlussfragen("Bitte, " + text.uppercased(), nach: start) == wahl)
                #expect(Quellenweg.anschlussfragen(text + " Und warum?", nach: start) == nil)
                for n in wahl {
                    #expect(fragen.contains(n) && n.thema == karte.id)
                    #expect(Quellenweg.direkt(n.frage) == n)
                    erreicht.insert(n.id)
                }
            }
            for n in fragen {
                let lauf = try #require(start.nachlesen(n))
                let kurz = try #require(lauf.kurzeRückfrage)
                let wahl = try #require(Quellenweg.anschlussfragen(kurz, nach: lauf))
                #expect((1...2).contains(wahl.count))
                #expect(wahl.allSatisfy { $0 != n && $0.thema == karte.id })
            }
            let erste = try #require(fragen.first)
            let danach = try #require(start.nachlesen(erste))
            let weitere = try #require(Quellenweg.anschlussfragen("Und die anderen Fragen?", nach: danach))
            #expect(weitere == Array(fragen.dropFirst()))
        }
        #expect(erreicht.count == 360 && doppelt == 20)
    }

    @Test func dienstagMeintJeNachLesetextDenMondOderDieWaesche() throws {
        let beispiele = [
            ("natur-mond", "Sehen wir am Dienstag einen Vollmond?"),
            ("alltag-waschtag", "Wusch die Familie auf dem Land ihre Wäsche jeweils am Dienstag?")
        ]
        for (id, frage) in beispiele {
            let karte = try #require(Wissensbibliothek.nachID[id])
            let start = Fragefaden(karte, sicht: .anders)
            for suche in [Self.be, Self.lu] {
                let angebot = suche.auskunft("Und  am\nDienstag, bitte?", nach: start)
                #expect(angebot.antwort == .unbekannt && angebot.faden == nil && !angebot.fortsetzung)
                #expect(angebot.leseursprung == start && angebot.lesefragen.map(\.frage) == [frage])
                #expect(angebot.bild == nil && angebot.vergleich == nil && angebot.vorschläge.isEmpty)
                let wahl = try #require(angebot.lesefragen.first)
                let faden = try #require(suche.bestätigen(wahl)?.faden)
                let n = try #require(faden.nachfrage)
                #expect(n.urteil == .offen && n.thema == id && n.frage == frage)
                #expect(faden.text.contains(n.nachsehen) && faden.quelle == karte.herkunft)
                let beleg = try #require(suche.auskunft("Wo steht das?", nach: faden).faden)
                #expect(beleg.nachfrage == n && beleg.text.contains(karte.beleg))
                let neu = suche.auskunft("Welche anderen Fragen gibt es dazu?", nach: beleg)
                #expect(neu.faden == nil && neu.leseursprung == beleg && neu.lesefragen.count == 2)
                #expect(neu.lesefragen.allSatisfy { $0.frage != frage })
            }
        }
    }

    @Test func widerspruechlicheFragenZumMondErstNachWahlAufloesen() throws {
        let karte = try #require(Wissensbibliothek.nachID["natur-mond"])
        let start = Fragefaden(karte)
        let fund = Self.be.auskunft("Und der Mond?", nach: start)
        #expect(fund.faden == nil && fund.leseursprung == start && !fund.fortsetzung)
        let fragen = Set(["Wirft der Mond Sonnenlicht zurück?", "Wirft der Mond gar kein Sonnenlicht zurück?"])
        #expect(Set(fund.lesefragen.map(\.frage)) == fragen)
        for v in fund.lesefragen {
            #expect(Lernsuche(kanton: .luzern, stufe: 1).bestätigen(v) == nil)
            #expect(Lernsuche(kanton: .bern, stufe: 2).bestätigen(v) == nil)
            let neu = try #require(Self.be.bestätigen(v)?.faden)
            let erwartet: Quellenweg.Urteil = v.frage.contains("gar kein") ? .widerspricht : .belegt
            #expect(neu.nachfrage?.urteil == erwartet && neu.karte == karte)
            let weiter = Self.be.auskunft("Und am Dienstag?", nach: neu)
            #expect(weiter.faden == nil && weiter.leseursprung == neu)
            #expect(weiter.lesefragen.map(\.frage) == ["Sehen wir am Dienstag einen Vollmond?"])
        }
    }

    @Test func anschlussOhnePassendenTextOderMitZusaetzenNichtsErgaenzen() throws {
        let mond = Fragefaden(try #require(Wissensbibliothek.nachID["natur-mond"]))
        let kantone = Fragefaden(try #require(Wissensbibliothek.nachID["schweiz-foederalismus"]))
        for start in [nil, kantone] as [Fragefaden?] {
            let f = Self.lu.auskunft("Und am Dienstag?", nach: start)
            #expect(f.lesefragen.isEmpty && f.leseursprung == nil && f.faden == nil)
        }
        for (text, art) in [("Und am Dienstag? Ich habe Angst.", Lernsuche.Ergebnis.hilfe),
                            ("Und am Dienstag? Meine Adresse", .persönlich),
                            ("Und am Dienstag? Heute?", .zeitabhängig),
                            ("Und am Dienstag?" + String(repeating: " ", count: 161), .zuLang)] {
            let f = Self.be.auskunft(text, nach: mond)
            #expect(f.antwort == art && f.faden == nil && !f.fortsetzung)
            #expect(f.leseursprung == nil && f.lesefragen.isEmpty)
        }
        let wahl = Self.be.auskunft("Und 24 Kantone?", nach: kantone)
        #expect(wahl.lesefragen.map(\.frage) == ["Hat die Schweiz 24 Kantone?"])
        for text in ["Und -24 Kantone?", "Und 2,4 Kantone?", "Und 27 Kantone?", "Und nicht 24 Kantone?",
                     "Und 24 Kantone? Woher?", "Bitte, und 24 Kantone bitte?"] {
            let f = Self.be.auskunft(text, nach: kantone)
            #expect(f.lesefragen.isEmpty && f.leseursprung == nil && !f.fortsetzung, "\(text)")
        }
    }
}
