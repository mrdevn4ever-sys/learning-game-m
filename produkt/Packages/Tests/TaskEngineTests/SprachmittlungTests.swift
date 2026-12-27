import Testing
import TaskEngine

struct SprachmittlungTests {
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
}
