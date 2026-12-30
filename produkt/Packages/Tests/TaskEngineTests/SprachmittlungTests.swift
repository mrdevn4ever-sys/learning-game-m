import Testing
import TaskEngine

struct SprachmittlungTests {
    @Test func gehoertesBeispielZaehltErstNachDemOeffnen() throws {
        for s in Sprachmittlung.alle {
            var r = try #require(Nachrichtenrunde(s))
            for i in 0...1 {
                r.mitlesen()
                let text = r.aktuell.beispiel
                let vergleich = r.prüfen(text)
                var spur = try #require(r.nachhören(folge: 0))
                r.musterGeöffnet(in: spur)
                #expect(!r.beispielVorherGeöffnet && !r.beispiel)
                for nr in 0..<spur.anzahl {
                    spur.wählen(0, bei: nr)
                    spur.prüfen(bei: nr)
                    spur.weiter(bei: nr)
                }
                #expect(spur.muster == text && !r.beispielVorherGeöffnet)
                r.musterGeöffnet(in: spur)
                #expect(r.beispielVorherGeöffnet && !r.beispiel && r.erste == vergleich)
                #expect(vergleich?.nachBeispiel == false)
                if i == 0 { r.weiter() }
            }
            r.wiederholen()
            #expect(r.beispielVorherGeöffnet && !r.beispiel)
        }
    }

    @Test func spaeteOderFremdeHoerprobeKannKeineHilfeErfinden() throws {
        var r = try französisch()
        r.mitlesen()
        _ = r.prüfen("Probe")
        var spur = try #require(r.nachhören(folge: 0))
        for nr in 0..<spur.anzahl {
            spur.wählen(0, bei: nr)
            spur.prüfen(bei: nr)
            spur.weiter(bei: nr)
        }
        try #require(spur.fertig)
        r.weiter()
        r.mitlesen()
        _ = r.prüfen("Probe")
        r.musterGeöffnet(in: spur)
        #expect(!r.beispielVorherGeöffnet && !r.beispiel)
        r.wiederholen()
        r.musterGeöffnet(in: spur)
        #expect(!r.beispielVorherGeöffnet && r.erste == nil)
        for s in Sprachmittlung.alle where s.id != r.serie.id {
            var fremd = try #require(Nachrichtenrunde(s))
            fremd.mitlesen()
            _ = fremd.prüfen("Probe")
            fremd.musterGeöffnet(in: spur)
            #expect(!fremd.beispielVorherGeöffnet)
        }
    }

    @Test func sechzehnNeueHoertexteMitEigenenBeispielen() throws {
        var neu = Set<String>(), deutsch = Set<String>()
        let original = Set(Sprachmittlung.alle.flatMap { $0.meldungen.map(\.ton) })
        for s in Sprachmittlung.alle {
            var p = try #require(Postwechsel(s))
            #expect(p.fach.rawValue == s.fach && p.id == s.id)
            for i in 0...1 {
                #expect(p.nummer == i && !p.aufgedeckt && !p.mitgelesen && !p.mitTipp)
                #expect(p.beispiele.isEmpty && p.erklärung == nil && p.lesefassung == nil)
                p.wechseln()
                #expect(p.nummer == i && !original.contains(p.aktuell.ton))
                neu.insert(p.aktuell.ton)
                p.zeigen()
                #expect(p.beispiele.count == 2 && p.erklärung != nil)
                deutsch.formUnion(p.beispiele)
                p.wechseln()
            }
            #expect(p.nummer == 0 && p.beispiele.isEmpty && p.hinweis == nil)
        }
        #expect(neu.count == 16 && deutsch.count == 32)
    }

    @Test func lesefassungUndTippDerUebertragungSindUnabhaengig() throws {
        for s in Sprachmittlung.alle {
            var p = try #require(Postwechsel(s))
            p.helfen()
            #expect(p.hinweis != nil && !p.mitgelesen && p.beispiele.isEmpty)
            p.mitlesen()
            #expect(p.lesefassung == p.aktuell.ton)
            p.mitlesen()
            #expect(p.lesefassung == nil && p.mitgelesen)
            p.zeigen()
            #expect(p.hinweis != nil && p.erklärung != nil)
            p.wechseln()
            #expect(p.lesefassung == nil && !p.mitgelesen && p.hinweis == nil && p.erklärung == nil)
        }
    }

    @Test func uhrzeitenVorUndNachDerAenderung() throws {
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .luzern))
        var p = try #require(Postwechsel(s))
        #expect(p.aktuell.auftrag.contains("Vormittag"))
        p.zeigen()
        #expect(p.beispiele.first == "Um 10.30 Uhr auf Gleis 2.")
        #expect(p.erklärung?.contains("10.13 Uhr") == true)
        p.wechseln()
        #expect(p.aktuell.auftrag.contains("Morgen"))
        p.zeigen()
        #expect(p.beispiele.first == "Gleis 6, Abfahrt um 8.10 Uhr.")
        #expect(p.erklärung?.contains("seven fifty") == true || p.erklärung?.contains("Seven fifty") == true)
    }

    @Test func uebungInBeidenKantonenMitPassenderSprache() throws {
        var paare = Set<String>()
        var anzahl = 0
        for ort in [Reisekanton.bern, .luzern] {
            for klasse in 1...6 {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    guard let s = Sprachmittlung.angebot(fach, klasse: klasse, kanton: ort) else { continue }
                    let r = try #require(Postwechsel(s))
                    #expect(r.fach == fach && s.stufe == klasse)
                    paare.insert(r.id)
                    anzahl += 1
                }
            }
        }
        #expect(paare.count == 8 && anzahl == 12)
    }

    @Test func wiederholenMerktBeispieleFuerJedeNachrichtGetrennt() throws {
        for s in Sprachmittlung.alle {
            for a in [false, true] {
                for b in [false, true] {
                    var r = try #require(Nachrichtenrunde(s))
                    for i in 0...1 {
                        if (i == 0 ? a : b) {
                            r.zeigen()
                        } else {
                            r.mitlesen()
                            let muster = r.aktuell.beispiel
                            _ = r.prüfen(muster)
                        }
                        if i == 0 { r.weiter() }
                    }
                    for _ in 0..<3 {
                        r.wiederholen()
                        #expect(r.vorher == nil && r.nummer == 0)
                        for i in 0...1 {
                            let bekannt = i == 0 ? a : b
                            #expect(!r.beispiel && r.beispielVorherGeöffnet == bekannt)
                            #expect(r.erste == nil && r.letzte == nil && r.zugang == .ohneTon)
                            r.mitlesen()
                            let text = r.aktuell.beispiel
                            let eingabe = r.prüfen(text)
                            let v = try #require(eingabe)
                            #expect(v.nachBeispiel == bekannt && !v.nachRückmeldung)
                            #expect(v.stand == .passend && v.hilfen == 0)
                            if i == 0 { r.weiter() }
                        }
                    }
                }
            }
        }
    }

    @Test func beispielNachErstversuchAendertNurDieFolge() throws {
        var r = try französisch()
        r.mitlesen()
        let t = r.aktuell.beispiel
        let erste = r.prüfen(t)
        r.zeigen()
        #expect(r.erste == erste && r.erste?.nachBeispiel == false)
        r.wiederholen()
        #expect(!r.beispiel && r.beispielVorherGeöffnet)
        r.mitlesen()
        let zweite = r.prüfen(t)
        #expect(zweite?.nachBeispiel == true && zweite?.nachRückmeldung == false)
        #expect(zweite?.hilfetext.contains("Beispiel") == true)
    }

    @Test func wiederholungLoeschtAlteTonanfrageUndHilfen() throws {
        var r = try französisch()
        let id = r.anfordern()
        r.einsteigen()
        r.helfen()
        r.helfen()
        r.zeigen()
        r.wiederholen()
        r.tonstart(id)
        #expect(r.zugang == .ohneTon && !r.wortschatz && r.hilfen == 0)
        let t = r.aktuell.beispiel
        let keinZugang = r.prüfen(t)
        #expect(keinZugang == nil && r.erste == nil)
        let jetzt = r.anfordern()
        r.tonstart(jetzt)
        let v = r.prüfen(t)
        #expect(v?.zugang == .ton && v?.nachBeispiel == true && v?.hilfen == 0)
        var neu = try französisch()
        neu.mitlesen()
        let unabhängig = neu.prüfen(t)
        #expect(unabhängig?.nachBeispiel == false)
    }

    @Test func keineUebernahmeVonNachrichtAuftragOderFremdemBeispiel() {
        var anzahl = 0
        for s in Sprachmittlung.alle {
            for (nr, m) in s.meldungen.enumerated() {
                for text in [m.ton, m.auftrag, m.tipp, m.ordnung, s.meldungen[1 - nr].beispiel] {
                    #expect(m.vergleichen(text) == .offen)
                    anzahl += 1
                }
                #expect(m.vergleichen(m.beispiel) == .passend)
            }
        }
        #expect(anzahl == 80)
    }

    @Test func zeichenVerbrauchenKeinenErstvergleich() throws {
        for s in Sprachmittlung.alle {
            var r = try #require(Nachrichtenrunde(s))
            for nr in 0...1 {
                r.mitlesen()
                for text in ["???", "…", "🙂", " — ", "!", "  ", "?", String(repeating: "B", count: 201)] {
                    let fehlend = r.prüfen(text)
                    #expect(fehlend == nil && r.erste == nil && r.letzte == nil)
                    #expect(r.nachhören(folge: 0) == nil)
                }
                let muster = r.aktuell.beispiel
                let erster = r.prüfen(muster)
                #expect(erster?.nachRückmeldung == false && erster?.stand == .passend)
                if nr == 0 { r.weiter() }
            }
        }
    }

    @Test func alleHilfenUndBeispielNebeneinander() throws {
        for wort in [false, true] {
            for tipps in 0...2 {
                for beispiel in [false, true] {
                    var r = try französisch()
                    r.mitlesen()
                    if wort { r.einsteigen() }
                    if beispiel { r.zeigen() }
                    for _ in 0..<tipps { r.helfen() }
                    let meldung = r.aktuell.beispiel
                    let a = r.prüfen(meldung)
                    let v = try #require(a)
                    #expect(v.hilfen == tipps + (wort ? 1 : 0))
                    #expect(v.hilfetext.contains("Beispiel") == beispiel)
                    #expect(v.hilfetext.contains("Hilfe") == (v.hilfen > 0))
                    if v.hilfen > 0 { #expect(v.hilfetext.contains(["", "Eine Hilfe", "Zwei Hilfen", "Drei Hilfen"][v.hilfen])) }
                    r.prüfen(meldung)
                    #expect(r.letzte?.hilfetext.contains("weiterer Versuch") == true)
                    #expect(r.erste == v)
                }
            }
        }
    }

    @Test func alleSechszehnNachrichtenMitBelegUndKorrektur() throws {
        var stellen = 0
        for s in Sprachmittlung.alle {
            var r = try #require(Nachrichtenrunde(s))
            for (nr, m) in s.meldungen.enumerated() {
                r.mitlesen()
                r.prüfen("Ein eigener Wortlaut")
                let alt = r.erste
                for folge in 0..<8 {
                    var ü = try #require(r.nachhören(folge: folge))
                    #expect(ü.start.contains("offen"))
                    #expect(ü.anzahl == m.teile.count && ü.nachricht == m.ton)
                    for (i, t) in m.teile.enumerated() {
                        stellen += 1
                        let richtig = (folge >> i) & 1
                        #expect(ü.name == t.name && ü.muster == nil)
                        if i > 0 { #expect(ü.start == "Prüfe auch die nächste Angabe.") }
                        #expect(ü.beleg == nil && ü.begründung == nil && ü.tipp == nil)
                        #expect(t.formen.contains(ü.möglichkeiten[richtig]))
                        #expect(t.verwechselt.contains(ü.möglichkeiten[1 - richtig]))
                        let anfang = ü
                        ü.weiter(bei: i)
                        ü.helfen(bei: i - 1)
                        ü.wählen(richtig, bei: i - 1)
                        ü.wählen(2, bei: i)
                        ü.prüfen(bei: i)
                        #expect(ü == anfang)
                        ü.helfen(bei: i)
                        #expect(ü.tipp == t.hilfe)
                        ü.wählen(1 - richtig, bei: i)
                        ü.prüfen(bei: i)
                        #expect(!ü.passt && ü.geprüft && ü.tipp == nil)
                        let quelle = try #require(ü.beleg)
                        #expect(m.ton.contains(quelle) && !quelle.isEmpty)
                        let falsch = ü
                        ü.wählen(richtig, bei: i)
                        #expect(ü == falsch)
                        ü.weiter(bei: i)
                        #expect(ü.platz == i && ü.wahl == nil && ü.beleg == nil)
                        ü.wählen(richtig, bei: i)
                        ü.prüfen(bei: i)
                        #expect(ü.passt && ü.begründung?.hasPrefix("Jetzt passt es.") == true)
                        ü.weiter(bei: i)
                    }
                    #expect(ü.fertig && ü.möglichkeiten.isEmpty && ü.tipp == nil && ü.name == nil)
                    #expect(ü.muster == m.beispiel)
                    let ende = ü
                    ü.wählen(0, bei: ü.anzahl)
                    ü.prüfen(bei: ü.anzahl)
                    ü.weiter(bei: ü.anzahl)
                    #expect(ü == ende && r.erste == alt && r.letzte == alt)
                }
                if nr == 0 { r.weiter() }
            }
        }
        #expect(stellen == 288)
    }

    @Test func fehlendeOderVerwechselteAngabeZuerst() throws {
        for s in Sprachmittlung.alle {
            var r = try #require(Nachrichtenrunde(s))
            for (nr, m) in s.meldungen.enumerated() {
                r.mitlesen()
                for (i, t) in m.teile.enumerated() {
                    let rest = m.teile.indices.filter { $0 != i }.map { m.teile[$0].formen[0] }
                    r.prüfen(rest.joined(separator: ", "))
                    #expect(r.letzte?.stand == .teilweise([i]))
                    #expect(r.nachhören(folge: 1)?.name == t.name)
                    var teile = m.teile.map { $0.formen[0] }
                    teile[i] = try #require(t.verwechselt.first)
                    r.prüfen(teile.joined(separator: ", "))
                    #expect(r.letzte?.stand == .vergleichen(i))
                    #expect(r.nachhören(folge: 2)?.name == t.name)
                }
                if nr == 0 { r.weiter() }
            }
        }
    }

    @Test func wegUndSelbstkorrekturAusDemOriginal() throws {
        let en = try #require(Sprachmittlung.angebot(.englisch, klasse: 5, kanton: .bern))
        var r = try #require(Nachrichtenrunde(en))
        r.mitlesen()
        r.prüfen("Park, Bibliothek")
        #expect(r.nachhören(folge: 3)?.start.contains("unterwegs") == true)
        #expect(r.nachhören(folge: 3)?.name == "Zwischenstation")
        let bestellung = try #require(Sprachmittlung.angebot(.englisch, klasse: 4, kanton: .luzern))
        let m = bestellung.meldungen[1]
        #expect(m.ton.contains("Sorry, I mean") && m.teile[1].hilfe.contains("Sorry, I mean"))
    }

    private func französisch() throws -> Nachrichtenrunde {
        let serie = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 5, kanton: .luzern))
        return try #require(Nachrichtenrunde(serie))
    }

    @Test func genauDieAngebotenenSprachenMitKantonalerQuelle() throws {
        #expect(Sprachmittlung.alle.count == 8)
        for ort in Reisekanton.allCases {
            let p = try #require(Primarstufen.für(ort))
            var anzahl = 0
            for fach in Reisefach.allCases {
                for k in 0...7 {
                    let angebot = Sprachmittlung.angebot(fach, klasse: k, kanton: ort)
                    let erwartet = (fach == .englisch || fach == .franzoesisch) && ort.fächer(stufe: k).contains(fach)
                    #expect((angebot != nil) == erwartet)
                    guard let angebot else { continue }
                    anzahl += 1
                    let code = try #require(angebot.code(ort))
                    #expect(code.hasSuffix(".1.C.1.a"))
                    #expect(p.aufbauten(fach: fach, zyklus: 2, nurLücken: false, suche: code).count == 1)
                }
            }
            #expect(anzahl == 6)
        }
    }

    @Test func vollstaendigeAbschnitteEinzelnUndImZusammenhang() {
        var formen = 0
        for serie in Sprachmittlung.alle {
            #expect(serie.meldungen.count == 2)
            for m in serie.meldungen {
                #expect(m.vergleichen(m.beispiel) == .passend)
                #expect(m.vergleichen("nicht " + m.beispiel) == .offen)
                #expect(m.vergleichen(m.beispiel + " oder " + m.beispiel) == .offen)
                #expect(m.vergleichen("... ") == .leer)
                #expect(m.vergleichen(String(repeating: "a", count: 201)) == .zuLang)
                var teile = m.teile.map { $0.formen[0] }
                for (i, t) in m.teile.enumerated() {
                    let alt = teile[i]
                    for v in t.formen {
                        teile[i] = v
                        formen += 1
                        #expect(m.vergleichen(teile.joined(separator: ", ")) == .passend)
                    }
                    for v in t.verwechselt {
                        teile[i] = v
                        #expect(m.vergleichen(teile.joined(separator: ", ")) == .vergleichen(i))
                    }
                    teile[i] = alt
                    var rest = teile
                    rest.remove(at: i)
                    #expect(m.vergleichen(rest.joined(separator: " ")) == .teilweise([i]))
                }
            }
        }
        #expect(formen >= 246)
    }

    @Test func zweiEinladungenVertauschterTagUhrzeitUndOffenerWortlaut() throws {
        let m = try französisch().aktuell
        #expect(m.vergleichen("Mittwoch, 16 Uhr, sechs Kinder") == .passend)
        #expect(m.vergleichen("Wir sind 6 Kinder. Am Mittwoch um vier Uhr nachmittags.") == .passend)
        #expect(m.vergleichen("Dienstag um 16 Uhr. Sechs Kinder.") == .vergleichen(0))
        #expect(m.vergleichen("Mittwoch um 17 Uhr. 6 Kinder.") == .vergleichen(1))
        #expect(m.vergleichen("Mittwoch um 6 Uhr. 16 Kinder.") == .offen)
        #expect(m.vergleichen("Mittwoch um 16 Uhr. Sechs Kinder und sieben Kinder.") == .offen)
        #expect(m.vergleichen("Mittwoch, -16 Uhr, 6 Kinder") == .offen)
        #expect(m.vergleichen("Mittwoch um 16 Uhr ohne sechs Kinder") == .offen)
        #expect(m.vergleichen("Mittwoch um 16 Uhr") == .teilweise([2]))
        #expect(!m.erkläre(.offen).contains("falsch"))
    }

    @Test func korrigierteBestellungUndWegInFalscherRichtung() throws {
        let e = try #require(Sprachmittlung.angebot(.englisch, klasse: 4, kanton: .luzern))
        let m = e.meldungen[0]
        #expect(m.vergleichen("13 Brötli und zwei Äpfel") == .passend)
        #expect(m.vergleichen("Zwei Äpfel, dreizehn Brötchen") == .passend)
        #expect(m.vergleichen("30 Brötchen, zwei Äpfel") == .vergleichen(0))
        let weg = try #require(Sprachmittlung.angebot(.englisch, klasse: 5, kanton: .bern))
        #expect(weg.meldungen[0].vergleichen("Bibliothek, Park") == .passend)
        #expect(weg.meldungen[0].vergleichen("Park, Bibliothek") == .reihenfolge)
    }

    @Test func satzrahmenErlaubenKeineFremdenOderWidersprechendenTeile() throws {
        let e = try #require(Sprachmittlung.angebot(.englisch, klasse: 3, kanton: .luzern))
        let m = e.meldungen[0]
        #expect(m.vergleichen("Nimm das blaue Buch und die rote Tasche mit!") == .passend)
        for eingabe in ["Nimm das blaue Buch und die rote Tasche nicht mit!",
                        "Nimm die rote Tasche und kein blaues Buch mit",
                        "Bring das blaue Buch mit und die rote Tasche",
                        "Nimm die rote Tasche und ein blaues Buch mit oder bleib",
                        "Nimm und die rote Tasche und ein blaues Buch mit",
                        "Bring eine blaue Tasche und ein rotes Buch mit",
                        "Ich brauche eine rote Tasche und ein blaues Buch",
                        "Nimm ein blaues Buch und eine rote Tasche mit?"] {
            #expect(m.vergleichen(eingabe) == .offen)
        }
        let f = try französisch().aktuell
        #expect(f.vergleichen("Wir sechs Kinder treffen uns am Mittwoch um 16 Uhr.") == .passend)
        #expect(f.vergleichen("Wir sechs Kinder treffen uns am Mittwoch um 1,6 Uhr.") == .offen)
    }

    @Test func gleicheWorteNachTonOderTextUndUnveraenderterErstvergleich() throws {
        var r = try französisch()
        let beiStart = r.aktuell.beispiel
        let keinStart = r.prüfen(beiStart)
        #expect(keinStart == nil && r.erste == nil)
        let alt = r.anfordern()
        r.abbrechen()
        r.tonstart(alt)
        #expect(r.zugang == .ohneTon)
        let neu = r.anfordern()
        r.tonstart(neu)
        let erster = r.prüfen(beiStart)
        #expect(erster?.stand == .passend && erster?.zugang == .ton)
        r.mitlesen()
        r.einsteigen()
        r.helfen()
        r.zeigen()
        let zweiter = r.prüfen(beiStart)
        #expect(zweiter?.stand == .passend && zweiter?.zugang == .mitlesen)
        #expect(zweiter?.nachRückmeldung == true && zweiter?.nachBeispiel == true)
        #expect(zweiter?.hilfen == 2)
        #expect(r.erste == erster && erster?.hilfen == 0)
        let spät = r.anfordern()
        let weiter = r.weiter()
        #expect(weiter && r.vorher == erster && r.letzte == nil && r.erste == nil)
        r.tonstart(spät)
        #expect(!r.gestartet && !r.beispiel && !r.lesefassung && !r.wortschatz && r.hilfen == 0)
        r.mitlesen()
        let leer = r.prüfen(" ")
        #expect(leer == nil && r.erste == nil)
        let altText = r.prüfen(beiStart)
        #expect(altText?.stand != .passend && altText?.zugang == .lesen)
        let ende = r.weiter()
        #expect(!ende && r.nummer == 1)
    }

    @Test func originalInEinzeluebungNurFuerSpaetereVergleiche() throws {
        var nachrichten = 0, abgewiesen = 0
        for s in Sprachmittlung.alle {
            for nr in 0...1 {
                var r = try #require(Nachrichtenrunde(s, einzeln: nr))
                let start = r.anfordern()
                r.tonstart(start)
                let text = r.aktuell.beispiel
                let wert = r.prüfen(text)
                let alt = try #require(wert)
                let spur = try #require(r.nachhören(folge: nr))
                #expect(!r.lesefassung && r.zugang == .ton && alt.zugang == .ton)
                #expect(alt.stand == .passend && !alt.nachBeispiel && !alt.nachRückmeldung)
                var ohneAnzeige = r
                let unberührt = ohneAnzeige.prüfen(text)
                #expect(unberührt?.zugang == .ton)
                ohneAnzeige.originalGeöffnet(in: spur)
                #expect(ohneAnzeige.zugang == .ton)
                abgewiesen += 1
                r.originalGeöffnet(in: spur)
                r.originalGeöffnet(in: spur)
                #expect(r.lesefassung && r.zugang == .mitlesen && !r.beispielVorherGeöffnet)
                #expect(r.erste == alt && r.letzte == alt)
                let erneut = r.prüfen(text)
                #expect(erneut?.zugang == .mitlesen && erneut?.nachRückmeldung == true)
                #expect(erneut?.nachBeispiel == false && erneut?.stand == .passend && r.erste == alt)
                for i in 0...1 {
                    var andere = try #require(Nachrichtenrunde(s, einzeln: i))
                    let id = andere.anfordern()
                    andere.tonstart(id)
                    let beispiel = andere.aktuell.beispiel
                    andere.prüfen(beispiel)
                    andere.originalGeöffnet(in: spur)
                    #expect(andere.zugang == .ton)
                    abgewiesen += 1
                }
                r.wiederholen()
                let neu = r.anfordern()
                r.tonstart(neu)
                r.prüfen(text)
                r.originalGeöffnet(in: spur)
                #expect(r.zugang == .ton && !r.beispielVorherGeöffnet)
                abgewiesen += 1
                nachrichten += 1
            }
        }
        #expect(nachrichten == 16 && abgewiesen == 64)
        print("POSTLESEN-V1", nachrichten, abgewiesen)
    }

    @Test func entwurfWechselNurNachVergleichOderAusdruecklicherWahl() throws {
        var seiten = 0, rückfragen = 0
        for serie in Sprachmittlung.alle {
            for einzeln in [false, true] {
                for nr in 0...1 {
                    var r = try #require(Nachrichtenrunde(serie, einzeln: nr))
                    if !einzeln {
                        r = try #require(Nachrichtenrunde(serie))
                        if nr == 1 { r.zeigen(); r.weiter() }
                    }
                    let ziel: Nachrichtenentwurf.Wechsel = !einzeln && nr == 0 ? .nächste : .ende
                    var e = Nachrichtenentwurf()
                    e.text = "Mein Anfang"
                    let nochNicht = e.wechseln(in: &r)
                    #expect(nochNicht == .bleiben && e.rückfrage == nil && e.text == "Mein Anfang")
                    r.zeigen()
                    var leer = Nachrichtenentwurf()
                    var probe = r
                    let nurBeispiel = leer.wechseln(in: &probe)
                    #expect(nurBeispiel == ziel && probe.erste == nil)
                    for schritt in 0..<4 {
                        switch schritt {
                        case 0: break
                        case 1:
                            r.mitlesen()
                            e.text = r.aktuell.beispiel
                            let versuch = e.prüfen(in: &r)
                            #expect(versuch?.stand == .passend && r.erste == versuch)
                            probe = r
                            var fertig = e
                            let nachVergleich = fertig.wechseln(in: &probe)
                            #expect(nachVergleich == ziel && fertig.text.isEmpty && fertig.vergleich == nil)
                            e.text += " neu"
                            #expect(e.vergleich == nil)
                        default:
                            e.text = schritt == 2 ? "..." : String(repeating: "a", count: 201)
                            let ungültig = e.prüfen(in: &r)
                            #expect(ungültig == nil)
                            #expect(e.vergleich == (schritt == 2 ? .leer : .zuLang))
                        }
                        let alt = e.text, erster = r.erste, letzter = r.letzte
                        let status = e.wechseln(in: &r)
                        let id = try #require(e.rückfrage)
                        #expect(status == .nachfragen && e.text == alt && r.nummer == nr)
                        var verworfen = e
                        probe = r
                        let bestätigt = verworfen.wechseln(in: &probe, verwerfen: id)
                        #expect(bestätigt == ziel && verworfen.text.isEmpty && verworfen.rückfrage == nil)
                        #expect((ziel == .nächste ? probe.vorher : probe.erste) == erster)
                        probe = r
                        probe.wiederholen()
                        probe.zeigen()
                        let veraltet = e.wechseln(in: &probe, verwerfen: id)
                        #expect(veraltet == .bleiben && e.text == alt)
                        if schritt.isMultiple(of: 2) { e.behalten() } else { e.text += "!" }
                        let verspätet = e.wechseln(in: &r, verwerfen: id)
                        #expect(verspätet == .bleiben && e.rückfrage == nil && !e.text.isEmpty)
                        #expect(r.nummer == nr && r.erste == erster && r.letzte == letzter)
                        rückfragen += 1
                    }
                    seiten += 1
                }
            }
        }
        #expect(seiten == 32 && rückfragen == 128)
        print("POSTENTWURF-V1", seiten, rückfragen)
    }
}
