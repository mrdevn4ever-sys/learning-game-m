import Foundation
import Testing
@testable import TaskEngine

struct MathejournalTests {
    private typealias S = Mathejournal.Schritt
    private let c = "MA.2.A.1.b"
    private let tag: Int64 = 86_400
    private let glatt: [S] = [.beginnen, .versuch(.erklärt), .vergleichen, .einschätzen(.passend),
                              .wechseln, .versuch(.aufgeschrieben), .vergleichen, .einschätzen(.passend), .abschliessen]

    private func gehe(_ h: inout Lernreise, _ schritte: [S], code: String? = nil,
                      zeit: Int64 = 100, erlaubt: Bool = true) throws {
        for s in schritte {
            let alt = h
            let n = h.mathejournal.nächste(h.kanton, code ?? c)
            let ok = h.anwenden(.mathepaarV1(n, s), zeit: zeit)
            try #require(ok == erlaubt, "\(n) · \(s)")
            if !ok { #expect(h == alt) }
        }
    }

    @Test func beideAusgabenAlleKlassenZweiAufgabenMitVerdecktenWegen() throws {
        for k in [Reisekanton.luzern, .bern] {
            var codes = Set<String>()
            for klasse in 1...6 {
                let auswahl = Lernstation.angebot(k, klasse, fach: .mathematik)
                try #require(!auswahl.isEmpty)
                for s in auswahl {
                    let code = s.code
                    let b = try #require(Mathevertiefung.finden(code))
                    let neu = codes.insert(code)
                    #expect(neu.inserted)
                    #expect(b.auftrag != s.auftrag && b.wechsel != s.wechsel)
                    var h = Lernreise()
                    if k != h.kanton || klasse != h.stufe {
                        let ok = h.anwenden(.profil(k, klasse), zeit: 1)
                        try #require(ok)
                    }
                    try gehe(&h, [.beginnen], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b) == [b.auftrag])
                    try gehe(&h, [.hilfe, .hilfe, .versuch(.erklärt)], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b) == [b.auftrag, b.tipp, b.schritt])
                    try gehe(&h, [.vergleichen], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b).last == b.weg)
                    try gehe(&h, [.einschätzen(.begründen), .wechseln], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b) == [b.wechsel])
                    try gehe(&h, [.hilfe, .hilfe, .versuch(.aufgeschrieben)], code: code)
                    let sichtbar = try #require(h.mathejournal.blatt(k, code)?.texte(b))
                    #expect(sichtbar.count == 3 && !sichtbar.contains(b.vergleich))
                    #expect(sichtbar[1] == Mathejournal.Blick.begründen.impuls + "\n" + b.bruecke)
                    #expect(sichtbar.last?.contains(b.weg) == true)
                    try gehe(&h, [.vergleichen], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b).last == b.vergleich)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b).contains(b.rueckfrage) == false)
                    try gehe(&h, [.einschätzen(.passend)], code: code)
                    #expect(h.mathejournal.blatt(k, code)?.texte(b).last == b.rueckfrage)
                    try gehe(&h, [.abschliessen], code: code)
                    #expect(h.mathejournal.einträge.count == 1 && h.weiterlernen.isEmpty)
                    #expect(h.mathejournal.termin(k, code, jetzt: 100) == 100 + tag)
                }
            }
            #expect(codes.count == 181)
            #expect(codes == Set(Lernstation.liste(.mathematik).map(\.code)))
        }
    }

    @Test func beschaedigtesRegisterVerwirftAuchTeillieferung() throws {
        let alle = Lernstation.liste(.mathematik)
        let a = Mathevertiefung.zahlenV1
        let b = Mathevertiefung.formenV1
        let z = Mathevertiefung.datenV1
        let text = try #require(Mathevertiefung.finden(c)?.ziel)
        for daten in [[a, b], [a, b, z, b], [a, "{}", z], [a, "[]", z],
                      [a, b.replacingOccurrences(of: text, with: " "), z],
                      [a, b.replacingOccurrences(of: c, with: "MA.2.A.1.xxxx"), z]] {
            #expect(Mathevertiefung.laden(daten, zu: alle).isEmpty)
        }
        #expect(Mathevertiefung.finden("MA") == nil)
    }

    @Test func falscherStandFalscheAufgabeUndDoppeltippBleibenFolgenlos() throws {
        var h = Lernreise()
        try gehe(&h, [.beginnen], code: "MA.9.A.3.x", erlaubt: false)
        try gehe(&h, [.beginnen], code: String(repeating: "a", count: 65), erlaubt: false)
        let n = h.mathejournal.nächste(.luzern, c)
        try gehe(&h, [.beginnen], zeit: 0)
        let stand = h.mathejournal.nächste(.luzern, c)
        try gehe(&h, [.hilfe])
        for id in [n, stand, h.mathejournal.nächste(.bern, c)] {
            let alt = h
            let ok = h.anwenden(.mathepaarV1(id, .hilfe), zeit: 100)
            #expect(!ok && h == alt)
        }
        try gehe(&h, [.hilfe])
        try gehe(&h, [.hilfe, .beginnen, .wechseln, .ändern, .vergleichen,
                      .einschätzen(.passend), .abschliessen], erlaubt: false)
        try gehe(&h, [.versuch(.erklärt), .ändern, .versuch(.offen)])
        try gehe(&h, [.hilfe, .versuch(.aufgeschrieben), .einschätzen(.gelesen), .wechseln], erlaubt: false)
        try gehe(&h, [.vergleichen])
        try gehe(&h, [.ändern, .vergleichen, .einschätzen(.passend)], erlaubt: false)
        try gehe(&h, [.einschätzen(.gelesen)])
        try gehe(&h, [.einschätzen(.passend), .abschliessen], erlaubt: false)
        try gehe(&h, [.wechseln, .versuch(.erklärt), .vergleichen])
        try gehe(&h, [.wechseln, .einschätzen(.gelesen), .abschliessen], erlaubt: false)
        try gehe(&h, [.einschätzen(.ausführen), .abschliessen])
        try gehe(&h, [.abschliessen], erlaubt: false)
        #expect(h.mathejournal.nächste(.luzern, c).nummer == 2)
    }

    @Test func kantonKlasseUndLaufendeRundeTrennenDenEinstieg() throws {
        var h = Lernreise()
        try gehe(&h, [.beginnen, .hilfe])
        let alt = h.weiterlernen
        try #require(alt.count == 1)
        let wechseln = h.anwenden(.profil(.bern, 2), zeit: 100)
        try #require(wechseln)
        #expect(h.weiterlernen.isEmpty)
        try gehe(&h, [.beginnen], erlaubt: false)
        let erste = h.anwenden(.profil(.bern, 1), zeit: 100)
        try #require(erste)
        try gehe(&h, [.beginnen])
        #expect(h.weiterlernen.first?.id != alt.first?.id)
        let zurück = h.anwenden(.profil(.luzern, 1), zeit: 100)
        try #require(zurück)
        #expect(h.weiterlernen == alt)
        let runde = h.anwenden(.starten(.mathematik), zeit: 100)
        try #require(runde)
        #expect(h.weiterlernen.isEmpty)
        try gehe(&h, [.hilfe], erlaubt: false)
    }

    @Test func jedeEinschaetzungLenktDieErsteHilfeImWechsel() throws {
        let b = try #require(Mathevertiefung.finden(c))
        var hilfen = Set<String>()
        for blick in [Mathejournal.Blick.passend, .verstehen, .ausführen, .begründen, .gelesen] {
            var h = Lernreise()
            try gehe(&h, [.beginnen, .versuch(blick == .gelesen ? .offen : .erklärt),
                          .vergleichen, .einschätzen(blick), .wechseln, .hilfe])
            let t = try #require(h.mathejournal.blatt(.luzern, c)?.texte(b))
            #expect(t == [b.wechsel, blick.impuls + "\n" + b.bruecke])
            hilfen.insert(t[1])
            try gehe(&h, [.versuch(.erklärt), .vergleichen, .einschätzen(.passend), .abschliessen])
            #expect(h.mathejournal.termin(.luzern, c, jetzt: 100) == 100 + tag)
        }
        #expect(hilfen.count == 5)
    }

    @Test func frueheWiederholungVerschiebtTerminNichtUndOffenesBlattIstKeinePause() throws {
        var h = Lernreise()
        try gehe(&h, glatt)
        let t = 100 + 3 * tag
        #expect(h.mathejournal.termin(.luzern, c, jetzt: 100) == t)
        try gehe(&h, glatt, zeit: 101)
        #expect(!h.mathejournal.fällig(.luzern, c, jetzt: t - 1))
        #expect(h.mathejournal.fällig(.luzern, c, jetzt: t))
        try gehe(&h, [.beginnen], zeit: t - 1)
        #expect(!h.mathejournal.fällig(.luzern, c, jetzt: t))
        try gehe(&h, Array(glatt.dropFirst()), zeit: t)
        #expect(h.mathejournal.einträge.last?.blatt.nachPause == false)
        try gehe(&h, glatt, zeit: t + 1)
        #expect(h.mathejournal.einträge.last?.blatt.nachPause == true)
        #expect(h.mathejournal.termin(.luzern, c, jetzt: t + 1) == t + 1 + 3 * tag)
    }

    @Test func unklareZeitRuecksprungUndDatumsgrenzeErfindenKeinePause() throws {
        for zeit: Int64 in [0, 253402300799] {
            var h = Lernreise()
            try gehe(&h, glatt, zeit: zeit)
            #expect(h.mathejournal.termin(.luzern, c, jetzt: 253402300799) == nil)
        }
        var h = Lernreise()
        try gehe(&h, glatt)
        #expect(h.mathejournal.termin(.luzern, c, jetzt: 99) == nil)
        let wechsel = h.anwenden(.profil(.bern, 2), zeit: 99)
        let zurück = h.anwenden(.profil(.luzern, 1), zeit: 200)
        try #require(wechsel && zurück)
        #expect(!h.mathejournal.fällig(.luzern, c, jetzt: 4 * tag))
        try gehe(&h, glatt, zeit: 4 * tag)
        #expect(h.mathejournal.einträge.last?.blatt.nachPause == false)
        #expect(h.mathejournal.termin(.luzern, c, jetzt: 4 * tag) == 7 * tag)
    }

    @Test func tagesideeNutztNurPassendesAbgeschlossenesPaarAlsEigenangabe() throws {
        let wege = Tagesweg.angebot(.luzern, klasse: 2)
        let w = try #require(wege.first { $0.id == "mathematik-2-zehner-zusatz" })
        var h = Lernreise()
        let ok = h.anwenden(.profil(.luzern, 2), zeit: 2)
        try #require(ok)
        try gehe(&h, glatt, code: w.station.code)
        let frei = try #require(h.tagesideen([w], jetzt: 101).first)
        #expect(frei.art == .knacknuss && frei.anlass == .eigeneAngabe)
        try gehe(&h, [.beginnen, .hilfe] + Array(glatt.dropFirst()), code: w.station.code)
        let hilfe = try #require(h.tagesideen([w], jetzt: 102).first)
        #expect(hilfe.art == .einstieg && hilfe.grund.contains("Hilfe"))
        try gehe(&h, [.beginnen, .versuch(.erklärt), .vergleichen, .einschätzen(.begründen),
                      .wechseln, .versuch(.erklärt), .vergleichen, .einschätzen(.passend)], code: w.station.code)
        #expect(h.tagesideen([w], jetzt: 103).first == hilfe)
        try gehe(&h, [.abschliessen], code: w.station.code)
        let neu = try #require(h.tagesideen([w], jetzt: 104).first)
        #expect(neu.art == .einstieg && neu.grund.contains(Mathejournal.Blick.begründen.impuls))
        let id = h.stationen.nächste(.luzern, w.station.code)
        let andere = try #require(w.station.antworten.indices.first { $0 != w.station.richtig })
        for schritt: Stationsjournal.Schritt in [.öffnen, .zurFrage, .auswahl, .abgeben(.wahl(andere))] {
            let angenommen = h.anwenden(.stationV1(id, schritt), zeit: 104)
            try #require(angenommen)
        }
        let beobachtet = try #require(h.tagesideen([w], jetzt: 104).first)
        #expect(beobachtet.anlass == .station && beobachtet.art == .einstieg)
        try gehe(&h, glatt, code: w.station.code, zeit: 105)
        #expect(h.tagesideen([w], jetzt: 105).first == beobachtet)
        let wechsel = h.anwenden(.profil(.bern, 2), zeit: 105)
        try #require(wechsel)
        #expect(h.tagesideen(Tagesweg.angebot(.bern, klasse: 2), jetzt: 105).allSatisfy { $0.anlass == .start })
    }

    @Test func keineUebertragungVonUhrzeitZuRueckgeldOderAnderenFremdenTaetigkeiten() throws {
        for ort in [Reisekanton.luzern, .bern] {
            var verknüpft = Set<String>()
            for klasse in 1...6 {
                let wege = Tagesweg.angebot(ort, klasse: klasse)
                for s in Lernstation.angebot(ort, klasse, fach: .mathematik) {
                    var h = Lernreise()
                    if ort != .luzern || klasse != 1 {
                        let ok = h.anwenden(.profil(ort, klasse), zeit: 1)
                        try #require(ok)
                    }
                    try gehe(&h, glatt, code: s.code)
                    let ideen = h.tagesideen(wege, jetzt: 101).filter { $0.anlass != .start }
                    if let bezug = Mathevertiefung.finden(s.code)?.anschluss {
                        #expect(ideen.map(\.id) == [bezug.ziel])
                        #expect(ideen.first?.grund.contains(bezug.grund) == true)
                        verknüpft.insert(bezug.ziel)
                    } else { #expect(ideen.isEmpty) }
                }
            }
            #expect(verknüpft == Set(["mathematik-2-zehner-zusatz", "mathematik-3-raster-zusatz",
                                       "mathematik-4-schaetzen-zusatz", "ma-6-mittelwert",
                                       "mathematik-6-plaene-zusatz", "ma-6-preise"]))
            #expect(!verknüpft.contains("ma-3-summe"))
        }
    }

    @Test func speichernNeuladenUndBerichtNurBeiAuswahlNachBeidenVergleichen() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let speicher = try Reisespeicher(basis: ort, profileID: "original", prüfsumme: { String($0.count) })
        var h = try speicher.laden()
        for (i, schritt) in glatt.enumerated() {
            let alt = h
            try gehe(&h, [schritt])
            try speicher.speichern(h, nach: alt)
            let geladen = try speicher.laden()
            #expect(geladen == h)
            if i == 2 {
                let b = try #require(Mathevertiefung.finden(c))
                let text = try #require(geladen.mathejournal.blatt(.luzern, c)?.texte(b).last)
                #expect(text.contains(b.schritt) && text.contains(b.weg))
            }
            if i < glatt.count - 1 {
                #expect(geladen.bericht(teile: [.stationen]) == nil)
                #expect(geladen.weiterlernen.count == 1)
            }
            h = geladen
        }
        #expect(h.berichtsposten.first?.anzahl == 1)
        #expect(h.bericht(teile: [.medien]) == nil)
        let bericht = try #require(h.bericht(teile: [.stationen]))
        let b = try #require(Mathevertiefung.finden(c))
        #expect(bericht.contains(c) && bericht.contains(b.grenze) && bericht.contains("Selbstauskünfte"))
        #expect(bericht.contains(b.rueckfrage))
        #expect(!bericht.contains(b.weg) && !bericht.contains(b.vergleich))
        #expect(!h.bericht().contains("Noch keine bestätigten Antworten."))
        #expect(h.stationen.belege.isEmpty && h.verlauf.isEmpty && h.weiterlernen.isEmpty)
    }
}
