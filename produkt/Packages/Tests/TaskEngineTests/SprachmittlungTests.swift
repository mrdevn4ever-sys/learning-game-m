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

    @Test func weitergebenMitEigenenSaetzenUndEinerVerdrehtenAngabe() throws {
        let fälle: [(String, Int, String, String, String, Int)] = [
            ("englisch-3-post-v1", 0, "eine rote Tasche und ein blaues Buch",
             "Bring bitte das blaue Buch und die rote Tasche mit.",
             "eine gelbe Tasche und ein blaues Buch", 0),
            ("englisch-3-post-v1", 1, "ein grüner Bleistift und ein rotes Buch",
             "Ich brauche jetzt ein rotes Buch und einen grünen Stift.",
             "ein grüner Bleistift und ein blaues Buch", 1),
            ("franzoesisch-3-post-v1", 0, "ein blauer Ball und ein rotes Buch",
             "In der Schachtel sind ein rotes Buch und ein blauer Ball.",
             "ein blauer Ball und ein grünes Buch", 1),
            ("franzoesisch-3-post-v1", 1, "ein grüner Stift und ein roter Ball",
             "Auf dem Tisch liegen ein roter Ball und ein grüner Bleistift.",
             "ein blauer Stift und ein roter Ball", 0),
            ("englisch-4-post-v1", 0, "13 Brötchen und 2 Äpfel",
             "Wir hätten gern dreizehn Brötchen und zwei Äpfel.",
             "30 Brötchen und 2 Äpfel", 0),
            ("englisch-4-post-v1", 1, "4 Birnen und 15 Taschen",
             "Pack bitte vier Birnen und fünfzehn Beutel für die Klasse ein.",
             "4 Birnen und 50 Taschen", 1),
            ("franzoesisch-4-post-v1", 0, "2 Äpfel und 4 Birnen",
             "Es sind noch vier Birnen und zwei Äpfel da.",
             "2 Äpfel und 5 Birnen", 1),
            ("franzoesisch-4-post-v1", 1, "6 Orangen und 3 Äpfel",
             "Für das Picknick haben wir noch drei Äpfel und sechs Orangen übrig.",
             "6 Orangen und 3 Birnen", 1),
            ("englisch-5-post-v1", 0, "an der Bibliothek vorbei zum Park",
             "Geh an der Bibliothek vorbei, dann kommst du zum Park.",
             "an der Brücke vorbei zum Park", 0),
            ("englisch-5-post-v1", 1, "am Bahnhof vorbei zum Museum",
             "Geh zuerst am Bahnhof vorbei und dann weiter zum Museum.",
             "am Bahnhof vorbei zum See", 1),
            ("franzoesisch-5-post-v1", 0, "Mittwoch, 16 Uhr, 6 Kinder",
             "Wir treffen uns am Mittwoch um vier Uhr nachmittags und sind sechs Kinder.",
             "Mittwoch, 16 Uhr, 7 Kinder", 2),
            ("franzoesisch-5-post-v1", 1, "7 Kinder, Freitag, 17 Uhr",
             "Wir sieben Kinder treffen uns am Freitag um fünf Uhr nachmittags.",
             "7 Kinder, Donnerstag, 17 Uhr", 1),
            ("englisch-6-post-v1", 0, "8.40 Uhr, Gleis 3",
             "Der Zug fährt um 8 Uhr 40 auf Gleis drei ab.",
             "8.14 Uhr, Gleis 3", 0),
            ("englisch-6-post-v1", 1, "Gleis 5, 9.50 Uhr",
             "Auf Gleis fünf fährt der Zug neu um zehn vor zehn ab.",
             "Gleis 5, 9.15 Uhr", 1),
            ("franzoesisch-6-post-v1", 0, "Dienstag, 16 Uhr, vor der Bibliothek",
             "Wir treffen uns am Dienstag um vier Uhr nachmittags vor der Bibliothek.",
             "Dienstag, 16 Uhr, in der Bibliothek", 2),
            ("franzoesisch-6-post-v1", 1, "vor dem Bahnhof, Donnerstag, 17 Uhr",
             "Wir sehen uns jetzt vor dem Bahnhof, und zwar am Donnerstag um fünf Uhr nachmittags.",
             "vor der Bibliothek, Donnerstag, 17 Uhr", 0)
        ]
        var ids = Set<String>(), anzahl = 0
        for (id, nr, kurz, frei, verdreht, stelle) in fälle {
            let s = try #require(Sprachmittlung.alle.first { $0.id == id })
            try #require(s.meldungen.indices.contains(nr))
            let m = s.meldungen[nr]
            ids.insert(id + "-" + String(nr))
            #expect(m.vergleichen(kurz) == .passend)
            #expect(m.vergleichen(frei) == .passend)
            #expect(m.vergleichen(verdreht) == .vergleichen(stelle))
            for text in [kurz, frei] {
                #expect(m.vergleichen("nicht " + text) == .offen)
                #expect(m.vergleichen(text + " oder " + verdreht) == .offen)
            }
            var r = try #require(Nachrichtenrunde(s, einzeln: nr))
            r.mitlesen()
            let wert = r.prüfen(verdreht)
            let übung = try #require(r.nachhören(folge: nr))
            #expect(übung.name == m.teile[stelle].name)
            let erneut = r.prüfen(frei)
            #expect(erneut?.stand == .passend && erneut?.nachRückmeldung == true && r.erste == wert)
            anzahl += 1
        }
        #expect(ids.count == 16 && anzahl == 16)
        print("POSTWORTLAUT-V1", ids.count, anzahl * 2, anzahl, anzahl * 4)
    }

    @Test func undZwarNurZwischenBestaetigtenAngaben() throws {
        let m = try französisch().aktuell
        #expect(m.vergleichen("Mittwoch, und zwar um 16 Uhr, sechs Kinder.") == .passend)
        #expect(m.vergleichen("Mittwoch und zwar um 17 Uhr, sechs Kinder.") == .vergleichen(1))
        #expect(m.vergleichen("Mittwoch und zwar um 16 Uhr.") == .teilweise([2]))
        for wortlaut in [
            "und zwar Mittwoch um 16 Uhr sechs Kinder",
            "Mittwoch um 16 Uhr sechs Kinder und zwar",
            "Mittwoch und zwar nicht um 16 Uhr sechs Kinder",
            "Mittwoch zwar um 16 Uhr sechs Kinder",
            "Mittwoch und und zwar um 16 Uhr sechs Kinder",
            "Mittwoch und zwar um 16 Uhr statt um 17 Uhr sechs Kinder",
            "Mittwoch um 16 Uhr und zwar keine sechs Kinder"
        ] {
            #expect(m.vergleichen(wortlaut) == .offen)
        }
    }

    @Test func andereWortfolgeUndVerneinungAuseinanderhalten() throws {
        let paare: [(String, Int, String, String)] = [
            ("englisch-3-post-v1", 0, "Ich soll eine rote Tasche und ein blaues Buch mitbringen.",
             "Ich soll eine rote Tasche mitbringen, aber kein blaues Buch."),
            ("englisch-3-post-v1", 1, "Wir brauchen einen grünen Bleistift und ein rotes Buch.",
             "Wir brauchen ein rotes Buch, aber keinen grünen Bleistift."),
            ("franzoesisch-3-post-v1", 0, "In der Schachtel sind ein blauer Ball und ein rotes Buch.",
             "In der Schachtel ist ein rotes Buch, aber kein blauer Ball."),
            ("franzoesisch-3-post-v1", 1, "Auf dem Tisch liegen ein grüner Stift und ein roter Ball.",
             "Auf dem Tisch liegt ein grüner Stift, aber kein roter Ball."),
            ("englisch-4-post-v1", 0, "Wir hätten gern 13 Brötchen und zwei Äpfel.",
             "Wir hätten gern 13 Brötchen, aber keine zwei Äpfel."),
            ("englisch-4-post-v1", 1, "Pack bitte vier Birnen und 15 Taschen ein.",
             "Pack bitte vier Birnen ein, aber nicht 15 Taschen."),
            ("franzoesisch-4-post-v1", 0, "Es sind noch zwei Äpfel und vier Birnen da.",
             "Es sind noch zwei Äpfel da, aber keine vier Birnen."),
            ("franzoesisch-4-post-v1", 1, "Fürs Picknick bleiben sechs Orangen und drei Äpfel übrig.",
             "Fürs Picknick bleiben drei Äpfel übrig, aber keine sechs Orangen."),
            ("englisch-5-post-v1", 0, "Geh an der Bibliothek vorbei und dann weiter zum Park.",
             "Geh nicht an der Bibliothek vorbei, wenn du zum Park willst."),
            ("englisch-5-post-v1", 1, "Am Bahnhof vorbei geht es zum Museum.",
             "Am Bahnhof vorbei geht es nicht zum Museum."),
            ("franzoesisch-5-post-v1", 0, "Wir treffen uns am Mittwoch um 16 Uhr. Wir sind sechs Kinder.",
             "Wir treffen uns am Mittwoch um 16 Uhr. Wir sind nicht sechs Kinder."),
            ("franzoesisch-5-post-v1", 1, "Wir sieben Kinder treffen uns am Freitag um 17 Uhr.",
             "Wir sieben Kinder treffen uns am Freitag nicht um 17 Uhr."),
            ("englisch-6-post-v1", 0, "Um 8.40 Uhr auf Gleis 3.",
             "Um 8.40 Uhr, aber nicht auf Gleis 3."),
            ("englisch-6-post-v1", 1, "Gleis 5, Abfahrt um 9.50 Uhr.",
             "Gleis 5, Abfahrt nicht um 9.50 Uhr."),
            ("franzoesisch-6-post-v1", 0, "Wir treffen uns am Dienstag um 16 Uhr vor der Bibliothek.",
             "Wir treffen uns am Dienstag um 16 Uhr nicht vor der Bibliothek."),
            ("franzoesisch-6-post-v1", 1, "Wir sehen uns vor dem Bahnhof, am Donnerstag um 17 Uhr.",
             "Wir sehen uns vor dem Bahnhof, aber nicht am Donnerstag um 17 Uhr.")
        ]
        var geprüft = Set<String>()
        for (id, nr, antwort, verneint) in paare {
            let serie = try #require(Sprachmittlung.alle.first { $0.id == id })
            try #require(serie.meldungen.indices.contains(nr))
            let m = serie.meldungen[nr]
            #expect(m.vergleichen(antwort) == .passend)
            #expect(m.vergleichen(verneint) == .offen)
            geprüft.insert(id + "-" + String(nr))
        }
        #expect(geprüft.count == 16)
        print("POSTNEIN-V1", geprüft.count, paare.count)
    }

    @Test func zeitangabenInBeidenSprachenMitUndOhneUhr() throws {
        let fälle: [(String, Int, Int, String, String, String, String)] = [
            ("franzoesisch-5-post-v1", 0, 1, "Mittwoch,", "16:00", "06:00", "sechs Kinder"),
            ("franzoesisch-5-post-v1", 1, 2, "Sieben Kinder, Freitag", "17.00", "07.00", ""),
            ("franzoesisch-6-post-v1", 0, 1, "Dienstag", "16h00", "17h00", "vor der Bibliothek"),
            ("franzoesisch-6-post-v1", 1, 2, "Vor dem Bahnhof am Donnerstag", "17:00", "16:00", ""),
            ("englisch-6-post-v1", 0, 0, "", "08.40", "08.14", "ab Gleis drei"),
            ("englisch-6-post-v1", 1, 1, "Gleis fünf,", "09:50", "09:15", "")
        ]
        for (id, nr, stelle, anfang, neu, andere, ende) in fälle {
            let s = try #require(Sprachmittlung.alle.first { $0.id == id })
            var r = try #require(Nachrichtenrunde(s, einzeln: nr))
            r.mitlesen()
            let m = r.aktuell
            let vorher = r.prüfen(anfang + " um " + andere + " " + ende)
            let erster = try #require(vorher)
            #expect(erster.stand == .vergleichen(stelle))
            let genauer = try #require(r.nachhören(folge: 0))
            #expect(genauer.name == m.teile[stelle].name)
            let ergebnis = r.prüfen(anfang + " um " + neu + " " + ende)
            #expect(ergebnis?.stand == .passend && ergebnis?.nachRückmeldung == true)
            #expect(r.erste == erster)
            if !neu.contains("h") {
                #expect(m.vergleichen(anfang + " um " + neu + " Uhr " + ende) == .passend)
                #expect(m.vergleichen(anfang + " um " + andere + " Uhr " + ende) == .vergleichen(stelle))
            }
            for unsicher in ["nicht um " + neu, "um -" + neu, "um " + neu + " oder " + andere,
                             "um " + neu + "?", "um " + neu + " und " + neu] {
                #expect(m.vergleichen(anfang + " " + unsicher + " " + ende) == .offen)
            }
            #expect(m.vergleichen(anfang + " " + ende) == .teilweise([stelle]))
        }
    }

    @Test func abfahrtMitGleisUndAenderungNichtVerwechseln() throws {
        let s = try #require(Sprachmittlung.angebot(.englisch, klasse: 6, kanton: .bern))
        let erste = s.meldungen[0], zweite = s.meldungen[1]
        #expect(s.meldungen.allSatisfy { $0.auftrag.contains("Vormittag") })
        #expect(erste.vergleichen("Um 8.40 ab Perron drei.") == .passend)
        #expect(erste.vergleichen("Um 08:40 Uhr ab Gleis vier.") == .vergleichen(1))
        #expect(erste.vergleichen("Um 08:14 Uhr ab Gleis vier.") == .offen)
        #expect(zweite.vergleichen("Ab Gleis fünf um 9.50.") == .passend)
        #expect(zweite.vergleichen("Gleis 5, um 09:15 Uhr.") == .vergleichen(1))
        #expect(zweite.vergleichen("Gleis 5, um 09:5 Uhr.") == .offen)
        #expect(zweite.vergleichen("Gleis 5, um 21:50 Uhr.") == .offen)
        #expect(zweite.vergleichen("Gleis 5, um 9,50 Uhr.") == .offen)
    }

    @Test func beiTreffpunktenGehtEsUmZeitUndOrtStattKinderzahl() throws {
        let einladung = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 5, kanton: .luzern))
        let ort = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: 6, kanton: .luzern))
        for i in 0...1 {
            let gruppe = try #require(einladung.meldungen[i].teile.first { $0.name == "Uhrzeit" })
            let treffen = try #require(ort.meldungen[i].teile.first { $0.name == "Uhrzeit" })
            #expect(gruppe.hilfe.contains("enfants") && gruppe.hilfe.contains("heures"))
            #expect(!treffen.hilfe.contains("Anzahl") && !treffen.hilfe.contains("enfants"))
            #expect(treffen.hilfe.contains(i == 0 ? "mardi" : "jeudi"))
        }
    }

    @Test func antwortAufDieNeueNachrichtErstNachDemAufdecken() throws {
        var alle = Set<String>()
        for serie in Sprachmittlung.alle {
            var post = try #require(Postwechsel(serie))
            for nummer in 0...1 {
                #expect(post.nummer == nummer)
                #expect(post.antwort == nil)
                post.mitlesen()
                post.helfen()
                #expect(post.antwort == nil)
                post.zeigen()
                let antwort = try #require(post.antwort)
                #expect(!antwort.auftrag.isEmpty && !antwort.tipp.isEmpty && antwort.prüffrage.contains("?"))
                #expect(antwort.beispiele.count == 2)
                for beispiel in antwort.beispiele {
                    #expect(!beispiel.isEmpty && !post.beispiele.contains(beispiel))
                    #expect(!antwort.tipp.contains(beispiel))
                    alle.insert(beispiel)
                }
                post.wechseln()
                #expect(post.antwort == nil)
            }
        }
        #expect(alle.count == 32)
    }

    @Test func einladungenZusagenOderAbsagenMitGeaendertemTermin() throws {
        for kanton in [Reisekanton.luzern, .bern] {
            for klasse in 5...6 {
                let serie = try #require(Sprachmittlung.angebot(.franzoesisch, klasse: klasse, kanton: kanton))
                var post = try #require(Postwechsel(serie))
                let daten = klasse == 5 ? ["mercredi à quinze heures", "lundi à dix-huit heures"]
                                       : ["jeudi à quinze heures devant le musée", "vendredi à dix-huit heures devant la poste"]
                for (nr, termin) in daten.enumerated() {
                    let ton = post.aktuell.ton.lowercased()
                    #expect(ton.contains(termin) && ton.contains("?"))
                    if nr == 1 {
                        #expect(ton.contains("finalement"))
                        #expect(ton.contains(klasse == 5 ? "mercredi" : "jeudi"))
                    }
                    post.zeigen()
                    let antwort = try #require(post.antwort)
                    let möglich = antwort.beispiele
                    #expect(möglich.count == 2)
                    for (i, text) in möglich.enumerated() {
                        let satz = text.lowercased()
                        #expect(satz.contains(termin) && satz.contains("merci"))
                        #expect(satz.contains("je ne peux pas") == (i == 1))
                    }
                    post.wechseln()
                }
            }
        }
    }

    @Test func zugangVorDemSelbstvergleichBleibtAuchNachDemWeiterhoerenErhalten() throws {
        let wege: [Nachrichtenrunde.Zugang] = [.ohneTon, .ton, .lesen, .mitlesen]
        for serie in Sprachmittlung.alle {
            for weg in wege {
                var post = try #require(Postwechsel(serie))
                for _ in 0...1 {
                    #expect(post.zugangBeimVergleich == nil && !post.tonGestartet && !post.mitgelesen)
                    let aufgegeben = post.anfordern()
                    post.abbrechen()
                    post.tonstart(aufgegeben)
                    let alt = post.anfordern()
                    let neu = post.anfordern()
                    post.tonstart(alt)
                    #expect(!post.tonGestartet)
                    if weg == .ton || weg == .mitlesen { post.tonstart(neu) }
                    if weg == .lesen || weg == .mitlesen {
                        post.mitlesen()
                        post.mitlesen()
                    }
                    post.zeigen()
                    post.tonstart(neu)
                    #expect(post.tonGestartet == (weg == .ton || weg == .mitlesen))
                    #expect(post.zugangBeimVergleich == weg)
                    let nochmals = post.anfordern()
                    post.tonstart(nochmals)
                    post.mitlesen()
                    post.zeigen()
                    #expect(post.zugangBeimVergleich == weg)
                    let verspätet = post.anfordern()
                    post.wechseln()
                    post.tonstart(verspätet)
                    #expect(!post.tonGestartet && post.zugangBeimVergleich == nil)
                }
            }
        }
    }
}
