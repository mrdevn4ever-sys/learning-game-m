import Foundation
import Testing
@testable import TaskEngine

struct TageswegTests {
    private let ziel = "mathematik-1-paare-zusatz"

    @Test func beideAngeboteSindVollstaendigUndDieStationHatIhreEigeneQuelle() throws {
        var ziele = Set<String>()
        var codes = Set<String>()
        var aufgaben = Set<String>()
        var alle = 0
        for k in Reisekanton.allCases {
            var orte = Set<String>()
            let register = try #require(Primarstufen.für(k))
            for klasse in 1...6 {
                let wege = Tagesweg.angebot(k, klasse: klasse)
                let fächer = k.fächer(stufe: klasse)
                #expect(Set(wege.map(\.frage.fach)) == Set(fächer))
                let soll = fächer.compactMap { Lernpfad(fach: $0, stufe: klasse, kanton: k) }
                    .flatMap { $0.abschnitte.map(\.id) }
                #expect(wege.map(\.id) == soll)
                for w in wege {
                    alle += 1
                    #expect(orte.insert(w.id).inserted)
                    ziele.insert(w.id)
                    let s = w.station
                    codes.insert(s.code)
                    #expect(w.ort == k && s.klasse == klasse && w.frage.klasse == klasse)
                    #expect(Lernstation.angebot(k, klasse, fach: s.fach).contains(s))
                    #expect(w.frage.fach == s.fach || (w.frage.fach == .bne && s.forschen))
                    let fund = register.zeilen.first { a in a.stufen.contains { a.verweis($0) == s.code } }
                    let reihe = try #require(fund)
                    let bezug = try #require(w.bezug)
                    #expect(bezug.contains(s.code) && bezug.contains(reihe.url) && bezug.contains(reihe.ausgabe))
                    #expect(bezug.contains(reihe.seiten.map(String.init).joined(separator: ", ")))
                    for art in Tagesweg.Art.allCases {
                        aufgaben.insert(w.aufgabe(art))
                        #expect(w.aufgabe(art) != s.auftrag && w.aufgabe(art) != w.frage.frage)
                        #expect(w.beispiel(art) != w.aufgabe(art))
                        var h = Lernreise()
                        h.anwenden(.profil(k, klasse), zeit: 5)
                        let id = h.tagesheft.nächstes(w, art: art)
                        for schritt: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(.erklärt)] {
                            try #require(h.anwenden(.tageszielV1(id, schritt), zeit: 10) == true)
                        }
                        let b = try #require(h.tagesheft.letzterEintrag(k, ziel: w.id))
                        #expect(b.aufgabe == w.aufgabe(art) && b.beispiel == w.beispiel(art))
                        #expect(h.stationen.belege.isEmpty && h.freiheft.blätter.isEmpty && h.verlauf.isEmpty)
                        #expect(!h.bericht().contains(reihe.url))
                        let nr = h.stationen.nächste(k, s.code)
                        let start: Stationsjournal.Schritt = s.forschen ? .forschen(UUID()) : .öffnen
                        try #require(h.anwenden(.stationV1(nr, start), zeit: 11) == true)
                        #expect(h.stationen.blatt(k, s.code)?.station == s)
                    }
                }
            }
            #expect(orte.count == (k == .luzern ? 142 : 143))
        }
        #expect(alle == 285 && ziele.count == 147 && codes.count == 155 && aufgaben.count == 310)
        #expect(Tagesweg.angebot(.bern, klasse: 0).isEmpty)
        #expect(Tagesweg.angebot(.luzern, klasse: 7).isEmpty)
    }

    @Test func falscherKatalogGibtKeineTeilplaeneFrei() throws {
        let daten = Data(Tagesweg.inhalt.utf8)
        let l = try #require(JSONSerialization.jsonObject(with: daten) as? [[String: String]])
        #expect(Tagesweg.lesen(Data()).isEmpty)
        for (feld, wert) in [("ziel", "fremd"), ("code", "D.1.A.1.a"), ("code", "MA.1.A.4.h"),
                             ("vergleich", ""), ("bruecke", l[1]["bruecke"]!), ("knacknuss", String(repeating: "a", count: 181))] {
            var kopie = l
            kopie[0][feld] = wert
            let fehler = try JSONSerialization.data(withJSONObject: kopie)
            #expect(Tagesweg.lesen(fehler).isEmpty)
        }
    }

    @Test func tagesvorschlagTrenntWahlHilfeUndEigenenEintrag() throws {
        let wege = Tagesweg.angebot(.luzern, klasse: 1)
        let w = try #require(wege.first { $0.id == ziel })
        let m = try #require(Modulfrage.paar(ziel).first)
        for tipp in [false, true] {
            var h = Lernreise()
            try #require(h.anwenden(.modultestV1(.mathematik, [m.id]), zeit: 30) == true)
            let karte = try #require(h.runde?.karte)
            if tipp { try #require(h.anwenden(.tipp, zeit: 30) == true) }
            try #require(h.anwenden(.wählen(karte.richtig), zeit: 30) == true)
            #expect(h.tagesideen(wege, jetzt: 30).first?.anlass == .start)
            try #require(h.anwenden(.prüfen, zeit: 30) == true)
            try #require(h.anwenden(.beenden, zeit: 30) == true)
            let v = try #require(h.tagesideen(wege, jetzt: 30).first)
            #expect(v.id == ziel && v.anlass == .modul)
            #expect(v.art == (tipp ? .einstieg : .knacknuss))
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            guard case .erkannt(let falsch) = w.frage.prüfen("5"),
                  case .erkannt(let richtig) = w.frage.prüfen("1") else {
                Issue.record("Freifrage nicht verfügbar")
                return
            }
            for s: Freiheft.Schritt in [.beginnen, .abgeben(falsch), .abgeben(richtig)] {
                try #require(h.anwenden(.freiversuchV1(id, s), zeit: 30) == true)
            }
            let danach = try #require(h.tagesideen(wege, jetzt: 30).first)
            #expect(danach.anlass == .kurz && danach.art == .einstieg && danach.grund.contains("erster Eintrag"))
            try #require(h.anwenden(.profil(.bern, 1), zeit: 30) == true)
            let andere = Tagesweg.angebot(.bern, klasse: 1)
            #expect(h.tagesideen(wege, jetzt: 30).isEmpty)
            #expect(h.tagesideen(andere, jetzt: 30).allSatisfy { $0.anlass == .start })
        }
    }

    @Test func kontrollfrageUndUnsicherheitInVerbundenerStation() throws {
        let w = try #require(Tagesweg.finden(ziel, ort: .luzern))
        var h = Lernreise()
        let s = w.station
        let id = h.stationen.nächste(.luzern, s.code)
        for a: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(s.richtig))] {
            try #require(h.anwenden(.stationV1(id, a), zeit: 10) == true)
        }
        let ideen = h.tagesideen([w, w], jetzt: 10)
        #expect(ideen.count == 1 && ideen.first?.anlass == .station && ideen.first?.art == .knacknuss)
        try #require(h.anwenden(.stationV1(id, .zweiteÖffnen), zeit: 10) == true)
        try #require(h.anwenden(.stationV1(id, .zweiteAngabe(.unsicher)), zeit: 10) == true)
        #expect(h.tagesideen([w], jetzt: 10).first?.art == .einstieg)
        #expect(h.tagesheft.blätter.isEmpty)
    }

    @Test func eigeneAngabeBestimmtVorschlagUndZeitErstNachVergleich() throws {
        let wege = Tagesweg.angebot(.luzern, klasse: 1)
        let weg = try #require(wege.last)
        for wert in Tagesheft.Angabe.allCases {
            var h = Lernreise()
            let id = h.tagesheft.nächstes(weg, art: .einstieg)
            for a: Tagesheft.Schritt in [.beginnen, .vergleichen, .einschätzen(wert)] {
                try #require(h.anwenden(.tageszielV1(id, a), zeit: 20) == true)
            }
            let t: Int64 = wert == .erklärt ? 259_220 : 86_420
            #expect(h.tagesideen(wege, jetzt: t - 1).allSatisfy { !$0.fällig })
            let idee = try #require(h.tagesideen(wege, jetzt: t).first)
            #expect(idee.id == weg.id && idee.fällig && idee.anlass == .eigeneAngabe)
            #expect(idee.art == (wert == .erklärt ? .knacknuss : .einstieg))
            #expect(h.tagesideen([weg], jetzt: 19).first?.zeitOffen == true)
            #expect(h.tagesideen([weg], jetzt: Int64.max).first?.fällig == false)
        }
    }
}
