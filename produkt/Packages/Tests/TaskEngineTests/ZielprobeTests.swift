import Foundation
import Testing
@testable import TaskEngine

struct ZielprobeTests {
    private let doppelt = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func setze(_ h: inout Lernreise, _ id: Zielkennung, _ s: Zielweg.Schritt,
                       _ zeit: Int64 = 100, ok: Bool = true) throws {
        let vorher = h
        let result = h.anwenden(.zielwegV1(id, s), zeit: zeit)
        try #require(result == ok, "\(id) · \(s)")
        if !ok { #expect(h == vorher) }
    }

    @discardableResult
    private func antwort(_ h: inout Lernreise, _ teil: Zielweg.Teil, _ jetzt: Int64 = 100,
                          _ wert: Zielweg.Fall.Vergleich = .ziel) throws -> Zielkennung {
        let id = h.zieljournal.nächste(doppelt, teil)
        try setze(&h, id, .beginnen, jetzt)
        try setze(&h, id, .abgeben(.tastatur(wert)), jetzt)
        return id
    }

    @Test func jedeAufgabeInBeidenProfilenMitBeidenAntwortwegen() throws {
        var alle = Set<String>()
        var zählen = [Reisekanton: Int]()
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                for ziel in Zielweg.angebot(k, klasse) {
                    var h = Lernreise()
                    _ = h.anwenden(.profil(k, klasse), zeit: 100)
                    let id = h.zieljournal.nächste(ziel.id, .üben)
                    try setze(&h, id, .beginnen)
                    try setze(&h, id, .abgeben(.tastatur(.alternative)))
                    let quelle = h.zieljournal.belege
                    for art in Zielprobe.Art.allCases {
                        let aufgabe = try #require(Zielprobe.aufgabe(ziel.id, art))
                        alle.insert(aufgabe.frage)
                        zählen[k, default: 0] += 1
                        try setze(&h, id, .probeV1(.öffnen(art)))
                        let b = try #require(h.zieljournal.probe(id)?.offen)
                        #expect(b.aufgabe == aufgabe && b.art == art && b.begegnung == 1)
                        #expect(b.optionen.isEmpty && b.vorlage == aufgabe.frage)
                        #expect(b.ergebnis == nil && b.erklärung == nil)
                        #expect(aufgabe.vergleichen("") == nil)
                        #expect(aufgabe.vergleichen(String(repeating: "1", count: 961)) == nil)
                        let unverändert = h
                        try setze(&h, id, .probeV1(.auswahl(art)))
                        let liste = try #require(h.zieljournal.probe(id)?.offen?.optionen)
                        try #require(liste.count == 2 && liste[0] != liste[1])
                        let paar = liste.compactMap { aufgabe.vergleichen($0) }
                        try #require(paar == [.ziel, .alternative] || paar == [.alternative, .ziel])
                        for i in liste.indices {
                            #expect(aufgabe.vergleichen("Nicht " + liste[i]) == nil)
                            var tastatur = unverändert
                            try setze(&tastatur, id, .probeV1(.antwort(art, .tastatur(paar[i]))))
                            var auswahl = h
                            try setze(&auswahl, id, .probeV1(.antwort(art, .auswahl(i))))
                            for heft in [tastatur, auswahl] {
                                let p = try #require(heft.zieljournal.probe(id))
                                let ende = try #require(p.blätter.last)
                                #expect(ende.vergleich == paar[i] && p.offen == nil)
                                #expect(ende.erklärung?.contains(aufgabe.grund) == true)
                                #expect(p.rückblickZumHören.contains(aufgabe.grund))
                                #expect(heft.verlauf.isEmpty && heft.zieljournal.belege == quelle)
                            }
                        }
                        try setze(&h, id, .probeV1(.antwort(art, .auswahl(0))))
                    }
                    #expect(h.zieljournal.probe(id)?.verfügbar.isEmpty == true)
                    #expect(h.zieljournal.probe(id)?.vorschlag == nil)
                    #expect(h.zieljournal.belege == quelle)
                }
            }
        }
        #expect(alle.count == 441)
        #expect(zählen[.luzern] == 426 && zählen[.bern] == 429)
        #expect(Zielprobe.aufgabe("unbekannt", .schritt) == nil)
    }

    @Test func keinVorgriffAufLoesungOderWechselDerEingabeart() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(doppelt, .üben)
        try setze(&h, id, .probeV1(.öffnen(.schritt)), ok: false)
        try setze(&h, id, .beginnen)
        try setze(&h, id, .probeV1(.einschätzen(.auftrag)), ok: false)
        try setze(&h, id, .abgeben(.tastatur(.andererWert)))
        let b = try #require(h.zieljournal.beobachtung(id))
        #expect(h.zieljournal.rückfrage(id, kanton: .luzern)?.vorschlag == .schritt)
        try setze(&h, id, .probeV1(.einschätzen(.auftrag)))
        #expect(h.zieljournal.probe(id)?.vorschlag == .auftrag)
        for s in [Zielprobe.Schritt.einschätzen(.eingabe), .tipp(.auftrag), .vorlesen(.auftrag),
                  .auswahl(.auftrag), .antwort(.auftrag, .tastatur(.ziel)), .auslassen(.auftrag)] {
            try setze(&h, id, .probeV1(s), 5, ok: false)
        }
        try setze(&h, id, .probeV1(.öffnen(.auftrag)))
        try setze(&h, id, .probeV1(.tipp(.auftrag)))
        try setze(&h, id, .probeV1(.vorlesen(.auftrag)))
        for s in [Zielprobe.Schritt.öffnen(.wechsel), .tipp(.auftrag), .vorlesen(.auftrag),
                  .auswahl(.schritt), .antwort(.wechsel, .tastatur(.ziel)), .auslassen(.wechsel),
                  .antwort(.auftrag, .tastatur(.andererWert)), .antwort(.auftrag, .auswahl(0))] {
            try setze(&h, id, .probeV1(s), 10, ok: false)
        }
        let frage = try #require(h.zieljournal.probe(id)?.offen)
        #expect(frage.vorlage.contains(frage.aufgabe.tipp))
        #expect(!frage.vorlage.contains(frage.aufgabe.grund))
        try setze(&h, id, .probeV1(.auswahl(.auftrag)))
        for e in [Zielweg.Eingabe.tastatur(.ziel), .auswahl(-1), .auswahl(2)] {
            try setze(&h, id, .probeV1(.antwort(.auftrag, e)), ok: false)
        }
        try setze(&h, id, .probeV1(.auslassen(.auftrag)))
        try setze(&h, id, .probeV1(.öffnen(.auftrag)), ok: false)
        try setze(&h, id, .probeV1(.antwort(.auftrag, .auswahl(0))), ok: false)
        let p = try #require(h.zieljournal.probe(id))
        #expect(p.blätter[0].ausgelassen && p.blätter[0].erklärung == nil)
        #expect(!p.rückblickZumHören.contains(frage.aufgabe.grund))
        #expect(p.bericht.contains("Ohne Antwort ausgelassen"))
        #expect(h.zieljournal.beobachtung(id) == b && h.verlauf.isEmpty)
        try antwort(&h, .üben)
        try setze(&h, id, .probeV1(.öffnen(.wechsel)), ok: false)
    }

    @Test func keineStilleAufgabeBeimWechselDesKantons() throws {
        var h = Lernreise()
        let lu = try antwort(&h, .üben)
        try setze(&h, lu, .probeV1(.öffnen(.wechsel)))
        let vorher = try #require(h.zieljournal.probe(lu)?.offen)
        #expect(vorher.begegnung == 1)
        let folge = h.zieljournal.nächste(doppelt, .üben)
        try setze(&h, folge, .beginnen, ok: false)
        _ = h.anwenden(.profil(.bern, 1), zeit: 100)
        try setze(&h, lu, .probeV1(.tipp(.wechsel)), ok: false)
        try setze(&h, folge, .beginnen)
        _ = h.anwenden(.profil(.luzern, 1), zeit: 100)
        #expect(h.zieljournal.fortsetzen(doppelt, kanton: .luzern) == lu)
        try setze(&h, folge, .abgeben(.tastatur(.ziel)), ok: false)
        _ = h.anwenden(.profil(.bern, 1), zeit: 100)
        try setze(&h, folge, .abgeben(.tastatur(.ziel)))
        try setze(&h, folge, .probeV1(.öffnen(.wechsel)))
        try setze(&h, folge, .probeV1(.auswahl(.wechsel)))
        let be = try #require(h.zieljournal.probe(folge)?.offen)
        #expect(be.begegnung == 2)
        _ = h.anwenden(.profil(.luzern, 1), zeit: 100)
        #expect(h.zieljournal.fortsetzen(doppelt, kanton: .luzern) == lu)
        #expect(h.zieljournal.rückfrage(lu, kanton: .luzern)?.offen == vorher)
        #expect(h.zieljournal.beobachtung(lu, kanton: .luzern)?.id == lu)
        #expect(h.zieljournal.beobachtung(folge, kanton: .luzern) == nil)
        try setze(&h, lu, .probeV1(.auswahl(.wechsel)))
        #expect(h.zieljournal.probe(lu)?.offen?.optionen == Array(be.optionen.reversed()))
        try setze(&h, lu, .probeV1(.antwort(.wechsel, .auswahl(1))))
        #expect(h.zieljournal.fortsetzen(doppelt, kanton: .luzern) == nil)
        #expect(h.zieljournal.fortsetzen(doppelt, kanton: .bern) == folge)
        #expect(h.zieljournal.probe(folge)?.offen == be)
    }

    @Test func neueFrageVerkuerztNurAbUrspruenglicherAbgabe() throws {
        let anchor = 100 + tag
        for schritt in [Zielprobe.Schritt.tipp(.wechsel), .vorlesen(.wechsel),
                        .antwort(.wechsel, .tastatur(.alternative)), .einschätzen(.unsicher)] {
            var h = Lernreise()
            try antwort(&h, .üben)
            let id = try antwort(&h, .anwenden, anchor)
            #expect(h.zieljournal.empfehlung(doppelt, jetzt: anchor).ab == anchor + 3 * tag)
            if case .einschätzen = schritt {} else { try setze(&h, id, .probeV1(.öffnen(.wechsel)), anchor) }
            try setze(&h, id, .probeV1(schritt), anchor + 2 * tag)
            let plan = h.zieljournal.empfehlung(doppelt, jetzt: anchor + 2 * tag)
            #expect(plan.fällig && plan.ab == anchor + tag)
            #expect(h.zieljournal.empfehlung(doppelt, jetzt: anchor).zeitOffen)
            let n = try antwort(&h, .wiederholen, anchor + 5 * tag)
            #expect(h.zieljournal.beobachtung(n)?.tage == 1)
        }
        var h = Lernreise()
        let erste = try antwort(&h, .üben)
        let id = try antwort(&h, .anwenden, anchor)
        try setze(&h, erste, .probeV1(.einschätzen(.unsicher)), anchor)
        try setze(&h, id, .probeV1(.öffnen(.wechsel)), anchor)
        try setze(&h, id, .probeV1(.antwort(.wechsel, .tastatur(.ziel))), anchor)
        #expect(h.zieljournal.empfehlung(doppelt, jetzt: anchor).ab == anchor + 3 * tag)
        try antwort(&h, .üben, 253_402_300_699)
        let offen = h.zieljournal.empfehlung(doppelt, jetzt: 253_402_300_799)
        #expect(offen.zeitOffen && !offen.fällig && offen.ab == nil)
    }

    @Test func keinRatenBeiZeilenumbruechenUndGemischtenAngaben() throws {
        let f = try #require(Zielprobe.aufgabe("mathematik-2-zehner-zusatz", .wechsel))
        #expect(f.vergleichen("61") == .ziel && f.vergleichen("51") == .alternative)
        #expect(f.vergleichen("62") == .andererWert)
        for s in ["6\n1", "6\t1", "1  200", "1\n200", "1\t200", "1 20", "1,2", "8 oder 9", "ausser 61"] {
            #expect(f.vergleichen(s) == nil)
            #expect(Zielweg.Fall.vergleichen(s, lösung: "1200", abweichung: "1000") == nil)
        }
        for s in ["1’200", "1 200", "1\u{202F}200", "  1200\n"] {
            #expect(Zielweg.Fall.vergleichen(s, lösung: "1200", abweichung: "1000") == .ziel)
        }
    }

    @Test func eingabewechselBewahrtHilfenUndErzeugtKeineAntwort() throws {
        var h = Lernreise()
        let id = h.zieljournal.nächste(doppelt, .üben)
        try setze(&h, id, .beginnen)
        try setze(&h, id, .tastaturV1, ok: false)
        try setze(&h, id, .auswahl)
        let optionen = try #require(h.zieljournal.versuch(id)?.möglichkeiten)
        try setze(&h, id, .tastaturV1)
        try setze(&h, id, .abgeben(.auswahl(0)), ok: false)
        #expect(h.zieljournal.versuch(id)?.hilfe == true)
        #expect(h.zieljournal.belege.isEmpty)
        try setze(&h, id, .auswahl)
        #expect(h.zieljournal.versuch(id)?.möglichkeiten == optionen)
        try setze(&h, id, .tastaturV1)
        try setze(&h, id, .abgeben(.tastatur(.ziel)))
        try setze(&h, id, .probeV1(.öffnen(.wechsel)))
        try setze(&h, id, .probeV1(.tastatur(.wechsel)), ok: false)
        try setze(&h, id, .probeV1(.auswahl(.wechsel)))
        let auswahl = try #require(h.zieljournal.probe(id)?.offen?.optionen)
        try setze(&h, id, .probeV1(.tastatur(.schritt)), ok: false)
        try setze(&h, id, .probeV1(.tastatur(.wechsel)))
        try setze(&h, id, .probeV1(.antwort(.wechsel, .auswahl(1))), ok: false)
        let p = try #require(h.zieljournal.probe(id)?.offen)
        #expect(p.optionen.isEmpty && p.hilfe && p.ergebnis == nil)
        try setze(&h, id, .probeV1(.auswahl(.wechsel)))
        #expect(h.zieljournal.probe(id)?.offen?.optionen == auswahl)
        try setze(&h, id, .probeV1(.tastatur(.wechsel)))
        try setze(&h, id, .probeV1(.antwort(.wechsel, .tastatur(.ziel))))
        #expect(h.zieljournal.probe(id)?.früherÜben == true)
        let bericht = h.bericht()
        #expect(bericht.components(separatedBy: "vor der Rückkehr zur Eingabe gesehen").count == 3)
        #expect(h.zieljournal.belege.count == 1)
        let neu = try antwort(&h, .anwenden, tag + 101)
        #expect(h.zieljournal.beobachtung(neu)?.tage == 1)
    }

    @Test func wiederaufnahmeNachJedemSchrittUndKeineRohdaten() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var h = Lernreise()
        let id = h.zieljournal.nächste(doppelt, .üben)
        let roh = "873516"
        let f = try #require(Zielprobe.aufgabe(doppelt, .wechsel))
        let vergleich = try #require(f.vergleichen(roh))
        let schritte: [Zielweg.Schritt] = [.beginnen, .abgeben(.tastatur(.ziel)), .probeV1(.einschätzen(.eingabe)),
            .probeV1(.öffnen(.wechsel)), .probeV1(.vorlesen(.wechsel)), .probeV1(.tipp(.wechsel)),
            .probeV1(.auswahl(.wechsel)), .probeV1(.tastatur(.wechsel)),
            .probeV1(.antwort(.wechsel, .tastatur(vergleich))), .probeV1(.öffnen(.schritt)),
            .probeV1(.auswahl(.schritt)), .probeV1(.antwort(.schritt, .auswahl(1)))]
        for s in schritte {
            let vor = h
            try setze(&h, id, s)
            try ort.speichern(h, nach: vor)
            let neu = try ort.laden()
            #expect(neu == h)
            h = neu
        }
        #expect(h.zieljournal.belege.count == 1 && h.verlauf.isEmpty)
        let bericht = h.bericht()
        for text in ["Eigene Angabe", "Tipp geöffnet", "Vorlesen angefordert", "anderen Wert", "Fehlerursache"] {
            #expect(bericht.contains(text))
        }
        #expect(!bericht.contains(roh))
        #expect(!String(decoding: try JSONEncoder().encode(h.schritte), as: UTF8.self).contains(roh))
    }

    @Test func abweichendeZusatzantwortErhaeltVorEinemNeuenZielEineUebung() throws {
        var h = Lernreise()
        let id = try antwort(&h, .anwenden)
        try setze(&h, id, .probeV1(.öffnen(.wechsel)))
        try setze(&h, id, .probeV1(.antwort(.wechsel, .tastatur(.alternative))))
        let weg = try #require(Zielweg.finden(doppelt))
        let anderes = try #require(Zielweg.finden("mathematik-1-paare-zusatz"))
        let wahl = try #require(h.zieljournal.tagesziel([anderes, weg], jetzt: 100, kanton: .luzern))
        #expect(wahl.id == doppelt && wahl.wahl.teil == .üben)
    }

    @Test func rueckblickBenenntDieHoechsteHilfeVorDerAbgabe() throws {
        for anzahl in 0...3 {
            var h = Lernreise()
            let id = h.zieljournal.nächste(doppelt, .üben)
            try setze(&h, id, .beginnen)
            for _ in 0..<anzahl { try setze(&h, id, .tipp) }
            try setze(&h, id, .abgeben(.tastatur(.ziel)))
            let b = try #require(h.zieljournal.beobachtung(id))
            #expect(b.hilfetext.contains("vor der Abgabe geöffnet") == (anzahl > 0))
            #expect(b.hilfetext.contains("Lösung mit Begründung") == (anzahl == 3))
            #expect(b.hilfetext.contains("Ersten Schritt") == (anzahl == 2))
            #expect(h.bericht().contains(b.hilfetext))
        }
    }
}
