import Foundation
import Testing
@testable import TaskEngine

struct QuellenfragenTests {
    private static let lu = Lernsuche(kanton: .luzern, stufe: 6)
    private static let be = Lernsuche(kanton: .bern, stufe: 1)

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
        let gleich = try #require(Self.lu.auskunft("Stimmt das? Die erste der beiden Abstimmungen war 1929.").faden)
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
        #expect(geprüft == 120 && ergänzt == 12)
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
}
