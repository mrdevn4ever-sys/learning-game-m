import Foundation
import Testing
@testable import TaskEngine

struct LesestreifenTests {
    @Test func abschnitteAnSatzUndTeilsatzgrenzen() {
        for paar in [
            ["Du siehst eine blaue Türe. ", "Geh durch die Türe und schau dich um."],
            ["Wenn die vier Kinder ankommen, ", "verteilen wir die Karten untereinander."],
            ["« Où est mon livre ? »\n", "Il est sur la table."],
            ["Look at the red door.  ", "What’s behind it today?"],
            ["Schau hin.\r\n\t", "Was hat sich verändert?"]
        ] {
            #expect(Lesestreifen(paar.joined()).teile == paar)
        }
        for n in 10...50 {
            let wörter = Array(repeating: "Wort", count: n)
            let teile = Lesestreifen(wörter.joined(separator: " ")).teile
            #expect(teile.allSatisfy { (5...9).contains($0.split(separator: " ").count) })
        }
    }

    @Test func formelnMasseUndWoerterBleibenGanz() {
        for ausdruck in ["2,75 kg", "1 250 cm²", "CHF 12.50", "12 Fr. 50 Rp.", "4 °C", "30 %",
                         "1\u{202F}500 m", "3 · (4 + 5) = 27", "18 : 6 = 3", "½ + ¼ = ¾",
                         "3 × 4 × 5 × 6 × 7 = 2520", "3. Klasse", "z. B.", "l’école", "don’t",
                         "Grossbuchstaben-Spiel", "👩🏽‍🔬", "cafe\u{301}"] {
            for n in 1...10 {
                let text = String(repeating: "Wort ", count: n) + ausdruck + " steht hier auf dem Blatt in deiner Mappe."
                let teile = Lesestreifen(text).teile
                #expect(teile.contains { $0.contains(ausdruck) })
                #expect(teile.joined().utf8.elementsEqual(text.utf8))
            }
        }
    }

    @Test func nurDieAnsichtAendertAbstaende() {
        for leer in ["", "  ", "\r\n\t", "\u{00A0} \n"] {
            #expect(Lesestreifen(leer).teile == [leer])
            #expect(Lesestreifen.anzeige(leer, weit: true).isEmpty)
        }
        let text = "\t  Grüezi 👋  déjà\tvu\n3\u{00A0}kg! \r\n"
        let streifen = Lesestreifen(text)
        #expect(Lesestreifen.anzeige(text, weit: false) == "Grüezi 👋  déjà\tvu\n3\u{00A0}kg!")
        #expect(Lesestreifen.anzeige(text, weit: true) == "Grüezi  👋    déjà\tvu\n3\u{00A0}kg!")
        #expect(streifen.teile.joined().utf8.elementsEqual(text.utf8))
    }

    @Test func tageswegeFragenUndStationenBeiderKantoneBleibenBytegenauErhalten() throws {
        func prüfe(_ text: String) {
            let teile = Lesestreifen(text).teile
            if !teile.joined().utf8.elementsEqual(text.utf8) ||
                teile.contains(where: { $0.allSatisfy(\.isWhitespace) }) ||
                teile.flatMap({ $0.split(whereSeparator: \.isWhitespace) }) != text.split(whereSeparator: \.isWhitespace) {
                Issue.record("Wort oder Zeichen verloren · \(text)")
            }
        }
        var stationen = Set<String>(), ziele = Set<String>(), module = Set<String>()
        var proben = Set<String>(), klärungen = Set<String>()
        var wege = 0
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for w in Tagesweg.angebot(k, klasse: klasse) {
                    wege += 1
                    prüfe(w.verbindung)
                    for art in Tagesweg.Art.allCases {
                        prüfe(w.aufgabe(art))
                        prüfe(w.beispiel(art))
                    }
                    let f = w.frage
                    ziele.insert(f.id)
                    [f.frage, f.format, f.tipp, f.beispiel, f.zeigen, f.vergleich, f.auflösung].forEach(prüfe)
                    for m in Modulfrage.familie(f.id) {
                        module.insert(m.id)
                        [m.karte.frage, m.karte.tipp, m.karte.grund, m.anschluss, m.vergleich].forEach(prüfe)
                    }
                    for art in Zielprobe.Art.allCases {
                        let p = try #require(Zielprobe.aufgabe(f.id, art))
                        proben.insert(p.frage)
                        [p.frage, p.tipp, p.grund].forEach(prüfe)
                    }
                    let id = Freiheft().nächste(f.id, ort: k)
                    for art in Klärung.Art.allCases {
                        var klärung = Klärung()
                        let geöffnet = klärung.anwenden(.öffnen(art), id: id, frage: f)
                        try #require(geöffnet)
                        let blatt = try #require(klärung.offen)
                        klärungen.insert(blatt.frage)
                        prüfe(blatt.frage)
                        blatt.optionen.forEach(prüfe)
                    }
                }
                for fach in k.fächer(stufe: klasse) {
                    for s in Lernstation.angebot(k, klasse, fach: fach) {
                        stationen.insert(s.code)
                        [s.frage, s.auftrag, s.wissen, s.tipp, s.schritt, s.beispiel, s.warum, s.wechsel].forEach(prüfe)
                    }
                }
            }
        }
        #expect(wege == 285 && ziele.count == 147)
        #expect(module.count == 441 && proben.count == 441 && klärungen.count == 294)
        #expect(stationen.count == 1405)
    }

    /// Auch die Rückwärtstasten müssen jede Gruppe wieder erreichen.
    private func lesen(_ text: String, kurz: Bool) throws -> [String] {
        let fenster = Lesestreifen.Fenster(text)
        var stellen = [Lesestreifen.Fenster.Stelle]()
        var position = 0
        let erste = fenster.stelle(0, kürzer: kurz)
        try #require(erste.anzahl > 0 && erste.vorher == 0 && erste.index == 0)
        for i in 0..<erste.anzahl {
            let s = fenster.stelle(position, kürzer: kurz)
            try #require(s.index == i && s.anzahl == erste.anzahl)
            if kurz {
                let ganz = fenster.stelle(position, kürzer: false)
                if text.isEmpty {
                    // Der leere Ausgangstext hat in beiden Ansichten genau
                    // eine leere Stelle. Eine Teilstringsuche prüft das nicht.
                    #expect(s.text.isEmpty && ganz.text.isEmpty)
                    #expect(s == ganz)
                    #expect(s.index == 0 && s.anzahl == 1)
                    #expect(s.vorher == 0 && s.nachher == 0)
                } else {
                    #expect(!s.text.isEmpty)
                    #expect(ganz.text.contains(s.text))
                }
                #expect(fenster.stelle(position, kürzer: true) == s)
            }
            stellen.append(s)
            position = s.nachher
        }
        for erwartet in stellen.reversed() {
            let s = fenster.stelle(position, kürzer: kurz)
            try #require(s == erwartet)
            position = s.vorher
        }
        #expect(position == 0)
        let teile = stellen.map(\.text)
        #expect(teile.joined().utf8.elementsEqual(text.utf8))
        return teile
    }

    @Test func umschaltenHaeltDieKleineStelleImLangenAbschnitt() throws {
        let wer = try lesen("Mia malt. Ueli singt.", kurz: true)
        #expect(wer == ["Mia malt. ", "Ueli singt."])
        let satz = "Ein roter Bus hält neben der Schule. "
        let text = satz + "Ein Kind öffnet leise die Türe."
        let f = Lesestreifen.Fenster(text)
        #expect(f.teilbar)
        let start = f.stelle(0, kürzer: true)
        let mitte = f.stelle(start.nachher, kürzer: true)
        #expect(mitte.index == 1 && mitte.anzahl == 4)
        #expect(mitte.text == "hält neben der Schule. ")
        let ganz = f.stelle(start.nachher, kürzer: false)
        #expect(ganz.text == satz && ganz.index == 0 && ganz.anzahl == 2)
        #expect(ganz.vorher == start.nachher)
        #expect(f.stelle(ganz.nachher, kürzer: true).text == "Ein Kind öffnet ")
        #expect(f.stelle(Int.min, kürzer: true) == start)
        #expect(f.stelle(Int.max, kürzer: false).index == 1)
        for kürzer in [true, false] {
            for leer in ["", "\n", "Maus", "7 × 3 + 1 = 22"] {
                #expect(try lesen(leer, kurz: kürzer) == [leer])
                #expect(!Lesestreifen.Fenster(leer).teilbar)
            }
        }
    }

    @Test func gemischteMassePreiseUndRechnungenBleibenAuchImKurzmodusZusammen() throws {
        for mass in ["1 h 15 min", "2 Stunden 1 Minute", "1 Stunde 20 Minuten", "2 min 40 s",
                     "1 kg 750 g", "3 km 250 m", "2 m 15 cm", "3 l 2 dl", "6 Franken 50 Rappen",
                     "2 Fr. 20 Rp.", "Fr. 68.–", "CHF 45.60", "1\u{202F}200 cm²", "9’151 − 2’966",
                     "12 : 3 = 4", "3 × (4 + 2) = 18"] {
            for n in 1...10 {
                let text = String(repeating: "Wort ", count: n) + mass + " steht auf dem grossen Blatt."
                for kürzer in [true, false] {
                    let teile = try lesen(text, kurz: kürzer)
                    #expect(teile.contains { $0.contains(mass) }, "\(text) · \(teile)")
                }
            }
        }
        #expect(Lesestreifen("Das sind 3 kg.\n2 g liegen daneben.").teile.count == 2)
    }

    @Test func kartenUndGeschichtenBleibenInBeidenGroessenUnveraendert() throws {
        var texte = Leseprobe.Aufgabe.allCases.map(\.text)
        for klasse in 1...6 {
            let spur = try #require(Lesespur.für(klasse))
            texte.append(spur.absätze.joined(separator: "\n"))
        }
        texte += ["Schau hin.\r\n\tWas ist das?", "« Où est mon livre ? »\nIl est là.",
                  "Eine 👩🏽‍🔬 arbeitet im Labor. Danach geht sie ins Cafe\u{301}."]
        for text in texte {
            let gross = try lesen(text, kurz: false)
            let klein = try lesen(text, kurz: true)
            #expect(gross == Lesestreifen(text).teile)
            #expect(klein.count >= gross.count)
            #expect(klein.allSatisfy { !$0.allSatisfy(\.isWhitespace) })
        }
        for n in 1...48 {
            let text = Array(repeating: "Wort", count: n).joined(separator: " ")
            let teile = try lesen(text, kurz: true)
            #expect(teile.allSatisfy { $0.split(whereSeparator: \.isWhitespace).count <= 4 })
        }
    }
}
