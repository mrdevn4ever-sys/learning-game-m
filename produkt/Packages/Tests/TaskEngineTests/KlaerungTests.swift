import Foundation
import Testing
@testable import TaskEngine

struct KlaerungTests {
    private struct Daten: Decodable {
        let ziel: String
        let fragen: [[String]]
    }
    private let ziel = "mathematik-1-paare-zusatz"

    @Test func zweiFragenNachErstemFehlerInBeidenKantonen() throws {
        let roh = try JSONDecoder().decode([Daten].self, from: Data(Klärung.inhalt.utf8))
        let freitext = try JSONDecoder().decode([Freifrage.Inhalt].self, from: Data(Freifrage.inhalt.utf8))
        #expect(roh.map(\.ziel) == freitext.map(\.abschnitt))
        var fragen = Set<String>()
        var formen = Set<Int>()
        var anzahl = 0
        for (d, text) in zip(roh, freitext) {
            let f = try #require(Freifrage.finden(d.ziel))
            guard case .erkannt(let fehler) = f.prüfen(text.abweichend[0]),
                  case .erkannt(let korrektur) = f.prüfen(text.passend[0]) else {
                Issue.record("Vergleich fehlt · \(d.ziel)")
                continue
            }
            for k in Reisekanton.allCases where k.fächer(stufe: f.klasse).contains(f.fach) {
                var h = Freiheft()
                var vorher = [Klärung.Art: Int]()
                for versuch in 1...2 {
                    let id = h.nächste(f.id, ort: k)
                    func tu(_ s: Freiheft.Schritt) throws {
                        try #require(h.anwenden(id, s, ort: k, klasse: f.klasse, zeit: 80) == true)
                    }
                    try tu(.beginnen)
                    try tu(.abgeben(fehler))
                    let erste = try #require(h.blätter.last?.abgaben.first)
                    for (index, art) in Klärung.Art.allCases.enumerated() {
                        try tu(.rückfrageV1(.öffnen(art)))
                        let p = try #require(h.blätter.last?.klärung.offen)
                        let erwartung = d.fragen[index]
                        let platz = try #require(p.optionen.firstIndex(of: erwartung[1]))
                        #expect(p.art == art && p.frage == erwartung[0])
                        #expect(p.optionen[1 - platz] == erwartung[2])
                        #expect(p.auflösung == nil && p.passt == nil && p.wahl == nil)
                        #expect(p.sprechtext.contains(p.optionen[0]) && p.sprechtext.contains(p.optionen[1]))
                        #expect(p.sprechtext.contains(p.frage) && !p.sprechtext.contains(erwartung[3]))
                        fragen.insert(p.frage)
                        formen.insert(platz)
                        if versuch == 2 { #expect(vorher[art] == 1 - platz) }
                        vorher[art] = platz
                        let ton = h.anwenden(id, .rückfrageV1(.vorlesen(art)), ort: k, klasse: f.klasse, zeit: 80)
                        #expect(ton == (f.fach != .englisch && f.fach != .franzoesisch))
                        let wahl = versuch == 1 ? platz : 1 - platz
                        try tu(.rückfrageV1(.bestätigen(art, wahl)))
                        let b = try #require(h.blätter.last?.klärung.blätter.last)
                        #expect(b.wahl == wahl && b.passt == (versuch == 1))
                        #expect(b.auflösung?.contains(erwartung[3]) == true && b.vorlesen == ton)
                        #expect(h.blätter.last?.abgaben == [erste])
                        anzahl += 1
                    }
                    let hilfe = try #require(h.blätter.last?.klärung)
                    #expect(hilfe.offen == nil && hilfe.verbleibend.isEmpty && hilfe.vorschlag == nil)
                    #expect(hilfe.rückblick.contains(versuch == 1 ? "Beide Wahlen passen" : "Beide Wahlen weichen ab"))
                    try tu(.abgeben(korrektur))
                    let b = try #require(h.blätter.last)
                    #expect(b.fertig && b.üben && !b.darfNachfragen)
                    #expect(b.klärung == hilfe && b.abgaben.first == erste && b.abgaben.count == 2)
                    #expect(b.bericht.contains("Ursache der ersten Abweichung bleibt offen"))
                }
            }
        }
        #expect(fragen.count == 294 && formen == [0, 1] && anzahl == 1140)
    }

    @Test func offeneFrageSperrtFremdeSchritteUndKeinKlickWertetDoppelt() throws {
        let f = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let falsch) = f.prüfen("123") else {
            Issue.record("Abweichende Zahl fehlt")
            return
        }
        var h = Freiheft()
        let id = h.nächste(ziel, ort: .luzern)
        func versuch(_ s: Freiheft.Schritt, _ soll: Bool) {
            let vorher = h
            let ok = h.anwenden(id, s, ort: .luzern, klasse: 1, zeit: 10)
            #expect(ok == soll)
            if !ok { #expect(vorher == h) }
        }
        versuch(.beginnen, true)
        versuch(.rückfrageV1(.öffnen(.auftrag)), false)
        versuch(.rückfrageV1(.angeben(.eingabe)), false)
        versuch(.abgeben(falsch), true)
        versuch(.rückfrageV1(.angeben(.schritt)), true)
        #expect(h.blätter.last?.klärung.vorschlag == .grundlage)
        versuch(.rückfrageV1(.angeben(.eingabe)), false)
        versuch(.rückfrageV1(.bestätigen(.grundlage, 0)), false)
        versuch(.rückfrageV1(.öffnen(.grundlage)), true)
        for s: Freiheft.Schritt in [.hilfe(1), .abgeben(falsch), .vergleichen, .zeigen, .frageHören,
                    .rückfrageV1(.öffnen(.auftrag)), .rückfrageV1(.angeben(.offen)),
                    .rückfrageV1(.bestätigen(.auftrag, 0)), .rückfrageV1(.bestätigen(.grundlage, -1)),
                    .rückfrageV1(.bestätigen(.grundlage, 2)), .rückfrageV1(.auslassen(.auftrag)),
                    .rückfrageV1(.vorlesen(.auftrag))] {
            versuch(s, false)
        }
        versuch(.rückfrageV1(.vorlesen(.grundlage)), true)
        versuch(.rückfrageV1(.vorlesen(.grundlage)), false)
        versuch(.rückfrageV1(.auslassen(.grundlage)), true)
        versuch(.rückfrageV1(.öffnen(.grundlage)), false)
        versuch(.rückfrageV1(.bestätigen(.grundlage, 1)), false)
        let leer = try #require(h.blätter.last?.klärung.blätter.first)
        #expect(leer.ausgelassen && leer.passt == nil && leer.auflösung == nil)
        versuch(.rückfrageV1(.öffnen(.auftrag)), true)
        versuch(.rückfrageV1(.bestätigen(.auftrag, 1)), true)
        versuch(.rückfrageV1(.bestätigen(.auftrag, 0)), false)
        versuch(.vergleichen, true)
        versuch(.rückfrageV1(.angeben(.eingabe)), false)
        versuch(.rückfrageV1(.öffnen(.auftrag)), false)
        #expect(h.blätter.last?.selbstVerglichen == true)
        #expect(h.blätter.last?.abgaben.count == 1)
    }

    @Test func auslassenEmpfiehltNurDieNochOffeneFrage() throws {
        let f = try #require(Freifrage.finden(ziel))
        let id = Freiheft().nächste(ziel, ort: .luzern)
        for art in Klärung.Art.allCases {
            var k = Klärung()
            let andere: Klärung.Art = art == .auftrag ? .grundlage : .auftrag
            let angabe: Klärung.EigeneAngabe = art == .auftrag ? .auftrag : .schritt
            for schritt: Klärung.Schritt in [.angeben(angabe), .öffnen(art), .auslassen(art)] {
                let ok = k.anwenden(schritt, id: id, frage: f)
                try #require(ok)
            }
            #expect(k.vorschlag == andere)
            #expect(k.rückblick.contains(andere.titel))
            #expect(!k.rückblick.contains(art.titel))
        }
    }

    @Test func empfehlungBeziehtSichAufBeobachtungStattUrsache() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        guard case .erkannt(let falsch) = w.frage.prüfen("5"),
              case .erkannt(let richtig) = w.frage.prüfen("1") else {
            Issue.record("Befund fehlt")
            return
        }
        for art in Klärung.Art.allCases {
            var h = Lernreise()
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            func tu(_ s: Freiheft.Schritt) throws {
                try #require(h.anwenden(.freiversuchV1(id, s), zeit: 50) == true)
            }
            try tu(.beginnen)
            try tu(.abgeben(falsch))
            try tu(.rückfrageV1(.angeben(.eingabe)))
            #expect(h.tagesideen([w], jetzt: 50).first?.grund.contains("anderes eingeben") == true)
            try tu(.rückfrageV1(.öffnen(art)))
            let p = try #require(h.freiheft.blätter.last?.klärung.offen)
            let option = art == .auftrag ? "Die Kinder mit Billett" : "4 Kinder"
            let i = try #require(p.optionen.firstIndex(of: option))
            try tu(.rückfrageV1(.bestätigen(art, i)))
            try tu(.abgeben(richtig))
            let idee = try #require(h.tagesideen([w], jetzt: 50).first)
            #expect(idee.art == .einstieg && idee.anlass == .kurz)
            #expect(idee.grund.contains(art == .auftrag ? "Wahl zum Auftrag" : "kleinen Schritt"))
            #expect(h.verlauf.isEmpty && h.zieljournal.belege.isEmpty && h.tagesheft.blätter.isEmpty)
            let neu = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(neu, .beginnen), zeit: 60) == true)
            try #require(h.anwenden(.freiversuchV1(neu, .abgeben(richtig)), zeit: 70) == true)
            #expect(h.tagesideen([w], jetzt: 70).first?.art == .knacknuss)
            #expect(h.anwenden(.freiversuchV1(neu, .rückfrageV1(.öffnen(art))), zeit: 80) == false)
        }
    }

    @Test func beschaedigteDatenErgebenKeinTeilangebot() throws {
        let daten = Data(Klärung.inhalt.utf8)
        var a = try #require(JSONSerialization.jsonObject(with: daten) as? [[String: Any]])
        #expect(Klärung.vollständig(daten))
        for (feld, wert) in ["ziel": "erfunden", "fragen": [["Fehlt"]]] as [String: Any] {
            var b = a
            b[0][feld] = wert
            let neu = try JSONSerialization.data(withJSONObject: b)
            #expect(!Klärung.vollständig(neu))
        }
        a.removeLast()
        let kurz = try JSONSerialization.data(withJSONObject: a)
        #expect(!Klärung.vollständig(kurz))
    }
}
