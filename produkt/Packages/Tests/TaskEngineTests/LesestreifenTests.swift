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
}
