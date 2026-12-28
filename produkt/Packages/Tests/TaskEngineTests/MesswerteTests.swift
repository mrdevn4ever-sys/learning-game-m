import TaskEngine
import Testing

struct MesswerteTests {
    private func weg(_ art: Messhilfe.Art, _ eins: String, _ zwei: String) throws -> Messhilfe {
        var e = Messhilfe.Eingabe(art)
        e.eins = eins
        e.zwei = zwei
        return try e.aufgabe()
    }

    @Test func gleicheSchreibartAuchBeiAndererLoesung() throws {
        for art in Messhilfe.Art.allCases {
            var e = Messhilfe.Eingabe(art).andere()
            let erwartet: [Messhilfe.Schritt.Schreibart]
            switch art {
            case .wechsel, .zusammen: erwartet = [.ganz, .ganz, .ganz, .geld]
            case .dauer: erwartet = [.ganz, .ganz, .ganz]
            case .ankunft: erwartet = [.ganz, .ganz, .ganz, .uhr]
            case .laenge, .gewicht, .inhalt: erwartet = [.mass, .mass]
            }
            for _ in 0..<12 {
                let aufgabe = try e.aufgabe()
                #expect(aufgabe.schritte.map(\.schreibart) == erwartet)
                e = e.andere()
            }
        }
    }

    @Test func rappenBisZurGleichenGrenzeWieFranken() {
        let geld = Matheatelier.Format.hundertstel("Franken")
        let paare = [
            ("0,00", "00 Rp.", 0),
            ("0.01", "1 Rappen", 1),
            ("10'000.00", "1’000’000 Rp.", 1_000_000),
            ("99'999.99", "9999999 Rp.", 9_999_999),
            ("199'999.98", "19\u{202F}999\u{202F}998 Rappen", 19_999_998),
            ("999'999 Fr. 99 Rp.", "99'999'999 Rp.", 99_999_999)
        ]
        for (franken, rappen, wert) in paare {
            #expect(geld.lesen(franken) == wert)
            #expect(geld.lesen(rappen) == wert)
        }
        for falsch in ["100'000'000 Rp.", "999999999 Rappen", "123'456'78 Rp.",
                        "1'23'456 Rp.", "1''000'000 Rp.", "10.000.000 Rp.",
                        "1'000'000", "1'000'000 Fr.", "999'999 Fr. 100 Rp."] {
            #expect(geld.lesen(falsch) == nil)
        }
    }

    @Test func hoechsteSummeUndUmwegUeberRappen() throws {
        let summe = try weg(.zusammen, "99999.99", "99'999 Fr. 99 Rp.")
        #expect(summe.schritte[2].prüfen("19999998").passend)
        #expect(summe.abschliessen("199999.98", mit: nil).passend)
        let einheit = summe.abschliessen("19'999'998 Rp.", mit: nil)
        guard case .andereEinheit(let hinweis) = einheit else {
            Issue.record("Gleicher Betrag in Rappen wurde nicht als Einheitenwechsel erkannt.")
            return
        }
        #expect(hinweis.contains("Geldbetrag stimmt"))
        #expect(!summe.abschliessen("19'999'999 Rp.", mit: nil).text.contains("Geldbetrag stimmt"))
        #expect(!summe.abschliessen("19999998", mit: nil).passend)
        let ausRappen = try weg(.zusammen, "9'999'999 Rp.", "9999999 Rappen")
        #expect(ausRappen == summe)
        #expect(throws: Messhilfe.Fehler.betrag("Preis")) {
            try weg(.wechsel, "10'000'000 Rp.", "0")
        }
    }

    @Test func jedeStartminuteMitEinerMinuteFahrt() throws {
        for start in 0..<1_440 {
            let eingabe = "\(start / 60):" + String(String(100 + start % 60).dropFirst())
            let tag: Messhilfe.Deutung.Wahl = start == 1_439 ? .morgen : .heute
            let fahrt = try weg(.ankunft, eingabe, "01")
            let ankunft = Matheatelier.Format.uhrzeit.zeigen((start + 1) % 1_440)
            #expect(fahrt.schritte[0].prüfen(String(start)).passend)
            #expect(fahrt.schritte[1].prüfen(String(start + 1)).passend)
            #expect(fahrt.abschliessen(ankunft, mit: tag).passend)
            #expect(!fahrt.abschliessen(eingabe, mit: tag).passend)
        }
    }

    @Test func tageswechselIstEineAnzahlUndKeineUhrzeit() throws {
        let heute = try weg(.ankunft, "0:00", "0000")
        let morgen = try weg(.ankunft, "0:00", "1440")
        #expect(heute.abschliessen("00:00", mit: .heute).passend)
        #expect(morgen.abschliessen("00:00", mit: .morgen).passend)
        for (fahrt, richtig, falsch) in [(heute, "00", "01"), (morgen, "01", "00")] {
            let schritt = fahrt.schritte[2]
            #expect(schritt.prüfen(richtig).passend)
            #expect(!schritt.prüfen(falsch).passend)
            for wert in ["2", "0:00", "00:01", "0.1", "-0", "1 min", "０１", "1e0"] {
                guard case .format = schritt.prüfen(wert) else {
                    Issue.record("Ungültige Tageseingabe als Zahl verwendet · \(wert)")
                    continue
                }
            }
        }
    }

    /// Unabhängige Dezimalstellen relativ zu mm, mg bzw. ml. Ohne
    /// Gleitkomma aus den Ziffern in der kleinsten Einheit aufgebaut.
    private func schreibweise(_ ziffern: String, _ stellen: Int) -> String {
        guard stellen > 0 else { return ziffern }
        let nullen = String(repeating: "0", count: max(0, stellen + 1 - ziffern.count))
        let text = nullen + ziffern
        return text.dropLast(stellen) + "," + text.suffix(stellen)
    }

    @Test func alleRichtungenMitNullKleinsterUndGroessterMenge() throws {
        let gruppen: [(Messhilfe.Art, [(Messhilfe.Einheit, Int)])] = [
            (.laenge, [(.km, 6), (.m, 3), (.dm, 2), (.cm, 1), (.mm, 0)]),
            (.gewicht, [(.t, 9), (.kg, 6), (.g, 3), (.mg, 0)]),
            (.inhalt, [(.l, 3), (.dl, 2), (.cl, 1), (.ml, 0)])
        ]
        var anzahl = 0
        for (art, einheiten) in gruppen {
            for (von, a) in einheiten {
                for (nach, b) in einheiten where a != b {
                    var e = Messhilfe.Eingabe(art)
                    e.von = von
                    e.nach = nach
                    for kleinste in ["0", "1", String(repeating: "9", count: 6 + a)] {
                        e.eins = schreibweise(kleinste, a) + " " + von.rawValue
                        let aufgabe = try e.aufgabe()
                        let ziel = schreibweise(kleinste, b)
                        #expect(aufgabe.abschliessen(ziel, mit: nil).passend)
                        #expect(aufgabe.abschliessen(ziel + " " + nach.name, mit: nil).passend)
                        let anders = aufgabe.abschliessen(e.eins, mit: nil)
                        #expect(!anders.passend && anders.text.contains("Menge stimmt"))
                        let zahl = try #require(Int(kleinste))
                        let daneben = schreibweise(String(zahl == 0 ? 1 : zahl - 1), b)
                        #expect(!aufgabe.abschliessen(daneben, mit: nil).passend)
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 132)
    }
}
