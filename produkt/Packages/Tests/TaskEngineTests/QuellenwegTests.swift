import Foundation
import Testing
@testable import TaskEngine

struct QuellenwegTests {
    @Test func jedeKarteHatEineEigeneKurzeKorrektur() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        let korrekturen = Set(register.values.map(\.gegenbeleg))
        #expect(korrekturen.count == 120)
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            let text = s.gegenbeleg
            #expect((15...115).contains(text.count) && text.count < k.beleg.count, "\(k.id)")
            #expect(!s.aussagen.contains(text) && text != s.lücke, "\(k.id)")
            let punkte = text.filter { $0 == "." }.count
            #expect(text.hasSuffix(".") && punkte == 1, "\(k.id)")
        }
    }

    @Test func korrekturenBeziehenSichAufDieStreitigeStelle() throws {
        // Die weiteren 28 Textstellen stehen in QuellenfragenTests.
        let stellen: [(String, String, String)] = [
            ("natur-jahreszeiten", "gegensätzliche Jahreszeiten", "gegensätzliche Jahreszeiten"),
            ("natur-mond", "zurückgeworfene Sonnenlicht", "wirft Sonnenlicht zurück"),
            ("natur-verdunstung", "unterhalb des Siedepunkts", "unter dem Siedepunkt"),
            ("natur-kondensation", "Abkühlen feuchter Luft", "feuchte Luft abkühlt"),
            ("natur-regen", "geschmolzenen Eiskristallen", "Eiskristalle schmelzen"),
            ("natur-raupe", "aufreisst", "reisst auf"),
            ("natur-falter", "vier Entwicklungsstadien", "vier Schritte"),
            ("natur-schatten", "hinter einem Hindernis", "hinter dem Hindernis"),
            ("natur-spiegel", "zwei Winkeln von null Grad", "beide null Grad"),
            ("kultur-wasserleitung", "unterirdische Leitung", "unterirdischen Leitung"),
            ("kultur-hypokaust", "Hohlraum für die warme Luft", "Platz für warme Luft"),
            ("kultur-roemerbad", "Ausnahme bei der Bodenheizung", "eine Ausnahme"),
            ("kultur-landessprachen", "vier Landessprachen", "vier Landessprachen"),
            ("kultur-mundart", "regionale Unterschiede", "je nach Region"),
            ("kultur-biel", "Ortstafeln und in Fahrplänen", "in Fahrplänen"),
            ("kultur-alphorn", "Wuchs einer Tanne am Hang", "Tanne am Hang"),
            ("kultur-jodel", "Naturjodel vom verbreiteten zweiteiligen Jodellied", "zwei verschiedene Formen"),
            ("kultur-kuhglocke", "im Nebel und bei Nacht", "bei Nacht und im Nebel"),
            ("kultur-bildausschnitt", "Wahl des Ausschnitts", "Wahl des Ausschnitts"),
            ("kultur-klickkoeder", "versprochene Inhalt fehlen kann", "im Beitrag fehlen"),
            ("kultur-fakt", "belegbare Tatsachen", "belegbaren Tatsachen"),
            ("technik-seilrolle", "Einfluss der Reibung", "Einfluss die Reibung"),
            ("weltall-sonne", "Verschmelzung von Wasserstoff zu Helium", "Wasserstoff zu Helium"),
            ("weltall-saturn", "unterschiedlichen Umlaufgeschwindigkeiten", "schneller als andere"),
            ("wetter-wind", "Einfluss der Erdrotation", "die Richtung des Windes"),
            ("wetter-prognose", "leicht veränderte Ausgangswerte", "Startwerte leicht verändert"),
            ("wetter-klima", "langjährigen Mittelwerten", "über viele Jahre"),
            ("erde-gebirge", "stauchen und verdicken", "dicker"),
            ("erde-erdbeben", "plötzlich gegeneinander gleiten", "plötzlich aneinander vorbei"),
            ("schweiz-foederalismus", "eigenen politischen Einrichtungen der 26 Kantone", "26 Kantone"),
            ("schweiz-parlament", "Gleichstellung beider Kammern", "gleichgestellt"),
            ("schweiz-abstimmung", "Wahlen und Abstimmungen über Sachfragen", "Wahlen von Abstimmungen"),
            ("geschichte-quelle", "Fragestellung den Erkenntniswert", "von deiner Frage"),
            ("geschichte-verfassung", "Gewaltenteilung von 1848", "1848"),
            ("karte-massstab", "einem Kartenzentimeter in 250 Meter", "250 Meter"),
            ("karte-hoehe", "Abstand der Höhenlinien und Steilheit", "Abstand der Höhenlinien"),
            ("kunst-collage", "verschiedene Papiere", "verschiedenen Papieren"),
            ("kunst-farbkreis", "drei komplementäre Farbpaare", "drei Paare"),
            ("pflanzen-keimung", "Wasserbedarf", "Samen Wasser brauchen"),
            ("pflanzen-bestaeubung", "Tiere und Wind", "auch Tiere"),
            ("pflanzen-verbreitung", "gebremste Fallbewegung", "gebremst"),
            ("wald-totholz", "Käfer und Pilze", "auch Pilze"),
            ("wald-pilz", "Versorgung des Pilzes mit Zucker", "mit Zucker versorgt"),
            ("wald-laub", "Laubart, Wärme und Feuchtigkeit", "Feuchtigkeit den Abbau"),
            ("tierwelt-igel", "Absinken der Körpertemperatur", "Körpertemperatur sinkt"),
            ("tierwelt-schneehase", "Tageslänge als Signal", "Wechsel zwischen Sommer- und Winterfell"),
            ("tierwelt-storch", "Überwintern einzelner Weissstörche", "Einige Weissstörche"),
            ("stoffe-papier", "wichtige Quelle für Faserstoffe", "wichtige Quelle für Fasern"),
            ("stoffe-glas", "Zuordnung weiterer Farben zu Grün", "zum Grünglas"),
            ("stoffe-mehrweg", "erneute Befüllung", "erneut gefüllt"),
            ("zahlen-strahl", "festen Längeneinheit", "gleich gross"),
            ("zahlen-nachbarn", "unmittelbar folgende Zahl", "direkt davor und direkt danach"),
            ("zahlen-buendel", "mit Nullen berücksichtigt", "Null als Platzhalter"),
            ("zahlreihe-teiler", "kein Rest übrig bleibt", "ohne Rest"),
            ("zahlreihe-vielfache", "kleinste gemeinsame positive Ergebnis", "kleinste positive Zahl"),
            ("flaeche-rand", "zwei Paaren gleich langer gegenüberliegender Seiten", "zwei Paare"),
            ("rund-kreis", "demselben festen Abstand", "denselben Abstand"),
            ("rund-durchmesser", "doppelten Radiuslänge", "zwei Radien"),
            ("wortart-nomen", "vorstellen oder empfinden", "Gefühle"),
            ("zeichen-ende", "Punkt beendet im laufenden Text", "ein Punkt"),
            ("zeichen-komma", "entfällt dort das Komma", "ohne Komma"),
            ("zeichen-rede", "ausserhalb des Paars", "ausserhalb"),
            ("wortbau-stamm", "auf dasselbe Grundwort zurückgehen", "derselben Wortfamilie"),
            ("wortbau-chen", "gefühlsbetonte Sicht", "ein Gefühl"),
            ("satz-zweit", "erste Einheit des Satzes", "eine ganze Einheit"),
            ("satz-frage", "beginnt direkt mit der gebeugten Verbform", "direkt am Anfang"),
            ("satz-klammer", "Klammer um andere Wörter", "andere Wörter einschliessen"),
            ("sinn-gegenteil", "Bedeutung ihm entgegengesetzt", "entgegengesetzte Bedeutungen"),
            ("luzern-kapellbruecke", "viele Bilder verloren gingen", "viele Gemälde verloren"),
            ("luzern-nadelwehr", "von Hand bewegt", "von Hand"),
            ("bern-aareschlaufe", "Halbinsel im Bogen der Aare", "Halbinsel"),
            ("bern-zytglogge", "westlichen Stadteingang", "im Westen"),
            ("bern-lauben", "vor Sonne und Regen schützen", "vor Regen und Sonne"),
            ("alpen-wassen", "dreifachen Blick", "dreimal"),
            ("seen-brienzersee", "feine Schwebstoffe aus den Zuflüssen", "Farbe und Trübung"),
            ("alltag-eisschrank", "Nach der Lagerung", "im Sommer"),
            ("alltag-waschtag", "seltenen, aufwendigen grossen Wäsche", "nur selten"),
            ("alltag-schiefertafel", "Abwischen und Trocknen", "wieder beschreiben"),
            ("saiten-geige", "erhöht die Reibung", "mehr Reibung"),
            ("saiten-gitarre", "bei unveränderter Spannung", "Ton höher"),
            ("saiten-klavier", "Hammerschlag auf die Saiten", "Hammer die Saiten"),
            ("blasen-klarinette", "zum Schwingen", "Blatt am Mundstück zum Schwingen"),
            ("blasen-querfloete", "trifft auf ihren fernen Rand", "erreicht den gegenüberliegenden Rand"),
            ("blasen-posaune", "ändert sich die Rohrlänge", "Länge des Rohrs"),
            ("schlag-pauke", "Mehr Spannung erhöht den Ton", "höher"),
            ("schlag-trommel", "Fell auf der Unterseite", "Drähte unten"),
            ("tanz-spiegel", "möglichst gleichzeitig", "gleichzeitig"),
            ("tanz-kanon", "zeitlich versetzt", "nacheinander"),
            ("tanz-hoehe", "andere Höhe im Raum", "Höhe verändern"),
            ("textil-spinnen", "Vor dem Spinnen", "vor dem Spinnen"),
            ("textil-weben", "im Wechsel von oben und unten", "unter dem nächsten"),
            ("textil-stricken", "auch mit den Fingern", "mit den Fingern"),
        ]
        let ids = Set(stellen.map { $0.0 })
        #expect(ids.count == 92 && stellen.count == ids.count)
        for (id, stelle, kern) in stellen {
            let karte = try #require(Wissensbibliothek.nachID[id])
            let n = try #require(Quellenweg.nachfragen(karte).first { $0.urteil == .widerspricht })
            #expect(karte.beleg.contains(stelle) && n.belegt.contains(kern), "\(id)")
            let fund = try #require(Quellenweg.finden(n.frage))
            #expect(fund == n && fund.antwort.contains(kern), "\(id)")
        }
    }

    @Test func korrekturErstNachEntscheidInBeidenRunden() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            var r = try #require(Quellenweg(k, reihenfolge: 2))
            for runde in 0..<2 {
                #expect(r.zweiteRunde == (runde == 1))
                r.helfen()
                r.helfen()
                let tipp = try #require(r.schritt)
                let spur = try #require(r.spur)
                #expect(tipp.contains(s.stelle) && !tipp.contains(s.gegenbeleg), "\(k.id)")
                #expect(!spur.contains(s.gegenbeleg) && r.grund == nil && r.ergebnis == nil)
                r.wählen(.belegt)
                r.prüfen()
                let rückfrage = try #require(r.rückfrage)
                #expect(!rückfrage.contains(s.gegenbeleg) && r.grund == nil && r.ergebnis == nil)
                r.wählen(.widerspricht)
                r.prüfen()
                let grund = try #require(r.grund)
                #expect(grund.contains(s.gegenbeleg) && r.lesetext.contains(grund), "\(k.id)")
                if runde == 0 {
                    for u in [Quellenweg.Urteil.belegt, .offen] {
                        r.weiter()
                        r.wählen(u)
                        r.prüfen()
                    }
                    #expect(r.anzahlZumÜben == 1)
                    r.alsFragenÜben()
                }
            }
        }
    }

    @Test func achtMusterAusHinweisKorrekturUndAufdeckenJeLesekarte() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        var läufe = 0
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            let fragen = Quellenweg.nachfragen(k)
            for maske in 0..<8 {
                var r = try #require(Quellenweg(k, reihenfolge: maske % 6))
                var geplant = Set<String>()
                for i in 0..<3 {
                    let vorher = r
                    r.alsFragenÜben()
                    #expect(r == vorher && r.anzahlZumÜben == 0 && r.einladung == nil)
                    let index = try #require(s.aussagen.firstIndex(of: r.aussage))
                    let u = try #require(Quellenweg.Urteil(rawValue: index))
                    if maske & (1 << i) != 0 {
                        let n = try #require(fragen.first { $0.urteil == u })
                        geplant.insert(n.frage)
                        switch i {
                        case 0: r.helfen()
                        case 1:
                            r.wählen(u == .offen ? .belegt : .offen)
                            r.prüfen()
                            #expect(r.versucht && !r.fertig)
                        default:
                            for _ in 0..<3 { r.helfen() }
                            #expect(r.aufgedeckt)
                        }
                    }
                    if !r.fertig {
                        r.wählen(u)
                        r.prüfen()
                    }
                    if i != 2 {
                        #expect(r.einladung == nil && r.anzahlZumÜben == 0)
                        r.weiter()
                    }
                }
                #expect(r.anzahlZumÜben == geplant.count)
                let ef = r
                r.alsFragenÜben()
                if geplant.isEmpty {
                    #expect(r == ef && !r.zweiteRunde)
                } else {
                    let info = try #require(ef.einladung)
                    #expect(ef.lesetext.contains(info))
                    for i in 1...geplant.count {
                        let n = try #require(fragen.first { $0.frage == r.aussage })
                        let entfernt = geplant.remove(n.frage)
                        #expect(entfernt == n.frage && r.karte == k && r.nummer == i)
                        #expect(r.zweiteRunde && !r.fertig && r.wahl == nil && r.vorher == nil)
                        #expect(r.hilfen == 0 && !r.aufgedeckt && r.grund == nil && r.rückfrage == nil)
                        #expect(r.ergebnis == nil && r.einladung == nil && r.schlussfrage == nil)
                        #expect(r.lesetext.contains(n.frage) && r.lesetext.contains(k.beleg))
                        #expect(!r.lesetext.contains(n.nachsehen) && !r.lesetext.contains(info))
                        r.wählen(n.urteil)
                        r.prüfen()
                        #expect(r.fertig && r.ergebnis?.contains(r.beschriftung(n.urteil)) == true)
                        let grund = try #require(r.grund)
                        #expect(n.antwort == n.frage + "\n\n" + grund)
                        #expect(r.weitere == !geplant.isEmpty)
                        r.weiter()
                    }
                    #expect(geplant.isEmpty && r.fertig && !r.weitere && r.anzahlZumÜben == 0)
                    let fertig = r
                    r.alsFragenÜben()
                    #expect(fertig == r && r.schlussfrage != nil)
                }
                läufe += 1
            }
        }
        #expect(läufe == 960)
    }

    @Test func rueckfrageNachVergleichssatzMitGegenbelegUndOffenerFrage() throws {
        let k = try #require(Wissensbibliothek.nachID["weltall-mars"])
        for u in Quellenweg.Urteil.allCases {
            var r = try #require(Quellenweg(k, reihenfolge: 0))
            for n in Quellenweg.Urteil.allCases {
                if n == u { r.helfen(); r.helfen() }
                r.wählen(n)
                r.prüfen()
                r.weiter()
            }
            #expect(r.anzahlZumÜben == 1)
            r.alsFragenÜben()
            #expect(r.titel == "Frage 1 von 1")
            for falsch in Quellenweg.Urteil.allCases where falsch != u {
                var z = r
                z.wählen(falsch)
                z.prüfen()
                #expect(z.vorher == falsch && z.wahl == nil && z.rückfrage != nil && z.grund == nil)
                z.wählen(u)
                z.prüfen()
                #expect(z.ergebnis?.contains("neuen Versuch") == true && z.einladung == nil)
                #expect(z.grund?.contains("Missionsbericht") == (u == .offen))
                #expect(z.grund?.contains("Sauerstoff") == (u == .widerspricht))
            }
            r.helfen()
            #expect(r.spur != nil && r.schritt == nil)
            r.helfen()
            #expect(r.schritt?.contains("Vermutung") == true && r.ergebnis == nil)
            r.helfen()
            #expect(r.aufgedeckt && r.fertig && !r.weitere && r.einladung == nil)
            let alt = r
            r.alsFragenÜben()
            r.weiter()
            #expect(alt == r)
        }
    }

    @Test func leserundeBleibtBeiDerKarteUndWertetDenVersuchNichtUm() throws {
        for k in Wissensbibliothek.karten {
            var p = try #require(Wissensprobe(k, tauschen: true))
            let leer = p.zurQuelle()
            #expect(leer == nil && !p.mitBeleg)
            p.wählen(0)
            p.prüfen()
            p.wählen(1)
            let falsch = p.zurQuelle(reihenfolge: -1)
            #expect(falsch == nil && !p.mitBeleg)
            let start = p.zurQuelle(reihenfolge: 0)
            var r = try #require(start)
            #expect(r.karte == k && p.mitBeleg && !p.mitTipp && p.stand == .nochmals)
            #expect(p.antwort == nil && p.wahl == 1)
            let vorher = p
            for _ in 0..<3 { r.helfen() }
            #expect(r.aufgedeckt && p == vorher)
            p.prüfen()
            #expect(p.stand == .verbessert && p.mitBeleg)
            var direkt = try #require(Wissensprobe(k, tauschen: false))
            direkt.wählen(0)
            direkt.prüfen()
            let fertig = direkt
            let nachher = direkt.zurQuelle()
            #expect(nachher?.karte == k && direkt == fertig && !direkt.mitBeleg)
        }
    }

    @Test func hoerenWarntVorDerAussageUndStelltDieSchlussfrageErstNachDemLetztenUrteil() throws {
        let mond = try #require(Wissensbibliothek.nachID["natur-mond"])
        var r = try #require(Quellenweg(mond, reihenfolge: 2))
        let anfang = Quellenweg.anleitung + "\nLesetext von Chnobel.\n" + mond.beleg
        #expect(Quellenweg.anleitung.contains("Manche Aussagen sind absichtlich falsch."))
        #expect(r.aussage.contains("kein Sonnenlicht"))
        #expect(r.lesetext.hasPrefix(anfang + "\n" + r.titel + ".\n" + r.aussage))
        r.wählen(.belegt)
        r.prüfen()
        let rückfrage = try #require(r.rückfrage)
        #expect(r.lesetext.contains(rückfrage) && r.schlussfrage == nil)
        for urteil in [Quellenweg.Urteil.widerspricht, .belegt] {
            r.wählen(urteil)
            r.prüfen()
            #expect(r.weitere && r.schlussfrage == nil && !r.lesetext.contains("Erfinde selbst"))
            r.weiter()
            #expect(r.lesetext.hasPrefix(anfang) && !r.lesetext.contains(rückfrage))
        }
        #expect(r.nummer == 3 && r.schlussfrage == nil && !r.lesetext.contains("Erfinde selbst"))
        var aufgedeckt = r
        for _ in 0..<3 { aufgedeckt.helfen() }
        r.wählen(.offen)
        r.prüfen()
        for ende in [r, aufgedeckt] {
            let grund = try #require(ende.grund)
            let frage = try #require(ende.schlussfrage)
            #expect(frage.contains("Wo könntest du die fehlende Angabe finden?"))
            #expect(ende.lesetext.hasSuffix(grund + "\n" + frage))
        }
    }

    @Test func alleDreiBaendeMitEigenemBelegUndDreiAussagen() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        var aussagen = Set<String>(), lücken = Set<String>()
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            #expect(k.beleg.contains(s.stelle))
            #expect(s.aussagen.count == 3 && Set(s.aussagen).count == 3)
            aussagen.formUnion(s.aussagen)
            lücken.insert(s.lücke)
            let r = try #require(Quellenweg(k))
            #expect(r.karte.herkunft == k.herkunft && r.lesetext.contains(k.beleg))
            #expect(!r.lesetext.contains(k.url) && !r.lesetext.contains(s.lücke))
            #expect(r.spur == nil && r.schritt == nil && r.grund == nil && r.ergebnis == nil)
        }
        #expect(register.count == 120 && aussagen.count == 360 && lücken.count == 120)
    }

    @Test func jedeReihenfolgeJedesUrteilUndJedeKorrektur() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            var reihen = Set<[String]>()
            for nr in 0..<6 {
                var r = try #require(Quellenweg(k, reihenfolge: nr))
                var spur = [String]()
                for i in 1...3 {
                    spur.append(r.aussage)
                    #expect(!r.fertig && r.nummer == i && !r.versucht && r.hilfen == 0 && r.wahl == nil)
                    let start = r
                    r.prüfen()
                    r.weiter()
                    #expect(r == start)
                    let pos = try #require(s.aussagen.firstIndex(of: r.aussage))
                    let richtig = try #require(Quellenweg.Urteil(rawValue: pos))
                    for wahl in Quellenweg.Urteil.allCases where wahl != richtig {
                        var fallprobe = r
                        fallprobe.wählen(wahl)
                        fallprobe.prüfen()
                        #expect(fallprobe.vorher == wahl && fallprobe.wahl == nil && fallprobe.rückfrage != nil)
                        #expect(!fallprobe.fertig && fallprobe.ergebnis == nil && fallprobe.grund == nil)
                        fallprobe.wählen(richtig)
                        fallprobe.prüfen()
                        #expect(fallprobe.ergebnis?.contains("neuen Versuch") == true && !fallprobe.aufgedeckt)
                    }
                    r.wählen(richtig)
                    r.prüfen()
                    #expect(r.fertig && r.weitere == (i < 3) && r.ergebnis?.contains(richtig.titel) == true)
                    #expect(r.grund?.contains(s.lücke) == (richtig == .offen))
                    let fest = r
                    r.helfen()
                    r.wählen(.offen)
                    r.prüfen()
                    #expect(r == fest && r.lesetext.contains(richtig.titel))
                    r.weiter()
                    if i == 3 { #expect(r == fest) }
                }
                #expect(Set(spur) == Set(s.aussagen))
                reihen.insert(spur)
            }
            #expect(reihen.count == 6)
        }
    }

    @Test func textstelleVergleichUndAufdeckenBleibenVerschieden() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            var r = try #require(Quellenweg(k, reihenfolge: 4))
            r.wählen(.belegt)
            r.helfen()
            #expect(r.spur?.contains(s.stelle) == true && r.schritt == nil)
            #expect(!r.fertig && !r.lesetext.contains(s.lücke))
            r.helfen()
            #expect(r.schritt?.contains(s.aussagen[0]) == true && r.ergebnis == nil)
            #expect(!r.lesetext.contains(s.lücke))
            r.helfen()
            #expect(r.wahl == nil && r.aufgedeckt && r.fertig && !r.versucht)
            #expect(r.ergebnis?.contains("aufgedeckt") == true && r.lesetext.contains(s.lücke))
            r.weiter()
            #expect(r.spur == nil && r.schritt == nil && !r.aufgedeckt && r.vorher == nil)
        }
    }

    @Test func mondUndKartenmassstabMitBelegUndFehlenderAngabe() throws {
        let mond = try #require(Wissensbibliothek.nachID["natur-mond"])
        var r = try #require(Quellenweg(mond, reihenfolge: 0))
        #expect(r.aussage.contains("Sonnenlicht"))
        r.wählen(.belegt)
        r.prüfen()
        r.weiter()
        #expect(r.aussage.contains("kein Sonnenlicht"))
        r.wählen(.widerspricht)
        r.prüfen()
        r.weiter()
        #expect(r.aussage.contains("Dienstag"))
        r.wählen(.offen)
        r.prüfen()
        #expect(r.grund?.contains("Mondkalender") == true)
        let massstab = try #require(Wissensbibliothek.nachID["karte-massstab"])
        var m = try #require(Quellenweg(massstab, reihenfolge: 2))
        #expect(m.aussage.contains("25 Meter"))
        m.wählen(.widerspricht)
        m.prüfen()
        #expect(m.grund?.contains("250 Meter") == true)
    }

    @Test func fremdeFundstelleLueckeUndDoppelterSchluesselStoppenDieZuordnung() throws {
        let text = Quellenweg.inhalt
        let zeilen = text.split(separator: "\n")
        #expect(Quellenweg.lesen(zeilen.dropFirst().joined(separator: "\n")) == nil)
        #expect(Quellenweg.lesen(text + "\n" + String(zeilen[0])) == nil)
        #expect(Quellenweg.lesen(text.replacingOccurrences(of: "|tägliche Drehung|", with: "|jährliche Drehung|")) == nil)
        #expect(Quellenweg.lesen(text.replacingOccurrences(of: "|tägliche Drehung|", with: "||")) == nil)
        let k = try #require(Wissensbibliothek.karten.first)
        #expect(Quellenweg(k, reihenfolge: -1) == nil && Quellenweg(k, reihenfolge: 6) == nil)
    }

    @Test func lesetextVorDemEndeBleibtAlsHilfeSichtbar() throws {
        for k in Wissensbibliothek.karten {
            var v = try #require(Wissensprobe(k, tauschen: false))
            v.nachlesen()
            #expect(v.mitBeleg && !v.mitTipp && !v.fertig && v.antwort == nil)
            v.wählen(0)
            v.prüfen()
            #expect(v.lesetext.contains("Lesetext zur Quelle") && v.fertig)
            var nachher = try #require(Wissensprobe(k))
            nachher.aufdecken()
            nachher.nachlesen()
            #expect(!nachher.mitBeleg)
        }
    }
}
