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

    @Test func uhrbruchImOffenenPaarErhaeltBeideAngabenOhneNeuenTermin() throws {
        var brüche = 0, wiedergaben = 0, folgetermine = 0
        let ab = 100 + 3 * tag
        for ort in Reisekanton.allCases {
            for fach in [Reisefach.deutsch, .mathematik] {
                let station = try #require(Lernstation.angebot(ort, 1, fach: fach).first)
                let code = station.code
                var züge = glatt
                if station.hörtext {
                    züge.insert(.hörtextAnfragen, at: 1)
                    let wechsel = try #require(züge.firstIndex(of: .wechseln))
                    züge.insert(.lesefassung, at: wechsel + 1)
                }
                func journal(_ h: Lernreise) -> Paarjournal {
                    fach == .deutsch ? h.deutschjournal : h.mathejournal
                }
                func eintragen(_ h: inout Lernreise, _ zug: S, _ zeit: Int64) throws {
                    let id = journal(h).nächste(ort, code)
                    let aktion: Lernreise.Aktion = fach == .deutsch ? .deutschpaarV1(id, zug) : .mathepaarV1(id, zug)
                    let ok = h.anwenden(aktion, zeit: zeit)
                    try #require(ok)
                }
                var basis = Lernreise()
                if ort != basis.kanton { try #require(basis.anwenden(.profil(ort, 1), zeit: 100) == true) }
                for zug in züge { try eintragen(&basis, zug, 100) }
                let erste = try #require(journal(basis).letzter(ort, code))
                try #require(journal(basis).termin(ort, code, jetzt: 100) == ab)
                let wechsel = try #require(züge.firstIndex(of: .wechseln))
                for sprung in [1, wechsel, züge.count - 2, züge.count - 1] {
                    for zeit: Int64 in [0, 90] {
                        var h = basis
                        for (i, zug) in züge.enumerated() {
                            // Einmal bleibt die Uhr zurückgestellt, einmal läuft sie
                            // nach einem fehlenden Zeitwert über den Beginn hinaus.
                            let t = i < sprung ? ab : (i > sprung && zeit == 0 ? ab + 1 : zeit)
                            try eintragen(&h, zug, t)
                            if i == 0 {
                                let offen = try #require(journal(h).blatt(ort, code))
                                #expect(offen.nachPause)
                                let weg: Weiterstelle.Weg = fach == .deutsch ? .deutschpaar(offen.id) : .mathepaar(offen.id)
                                #expect(h.weiterlernen.first?.weg == weg)
                            }
                        }
                        let j = journal(h)
                        try #require(j.einträge.count == 2)
                        #expect(j.einträge[0] == erste)
                        let neu = j.einträge[1]
                        #expect(neu.blatt.erste == erste.blatt.erste && neu.blatt.zweite == erste.blatt.zweite)
                        #expect(neu.rückblick.contains("Zeitspanne unklar.") && !neu.rückblick.contains("nach Pause"))
                        let bericht = try #require(h.bericht(teile: [.stationen]))
                        #expect(bericht.contains(erste.rückblick) && bericht.contains(neu.rückblick))
                        #expect(h.weiterlernen.isEmpty)
                        try #require(j.termin(ort, code, jetzt: ab + 10 * tag) == nil)
                        let plan = Wiederblick(h, jetzt: ab + 10 * tag)
                        #expect(plan.zeitUnklar && !plan.punkte.contains { $0.weg == .paar(code) })
                        brüche += 1

                        var neuGeladen = Lernreise()
                        for schritt in h.schritte {
                            let ok = neuGeladen.wiedergeben(schritt)
                            try #require(ok)
                        }
                        try #require(neuGeladen == h)
                        wiedergaben += 1
                        for zug in züge { try eintragen(&neuGeladen, zug, ab + 2) }
                        let frisch = journal(neuGeladen)
                        #expect(frisch.letzter(ort, code)?.blatt.nachPause == false)
                        try #require(frisch.termin(ort, code, jetzt: ab + 2) == ab + 2 + 3 * tag)
                        folgetermine += 1
                    }
                }
            }
        }
        #expect(brüche == 32 && wiedergaben == 32 && folgetermine == 32)
        print("PAARUHR-V1", brüche, wiedergaben, folgetermine)
    }

    @Test func uhrwechselTrenntOffenePaareKantoneUndBildprofileAuchBeimLaden() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        func laden(_ h: Lernreise, _ profil: String) throws -> Lernreise {
            let speicher = try Reisespeicher(basis: ordner, profileID: profil, prüfsumme: { $0.base64EncodedString() })
            var neu = try speicher.laden()
            for schritt in h.schritte.dropFirst(neu.schritte.count) {
                let alt = neu
                let ok = neu.wiedergeben(schritt)
                try #require(ok)
                try speicher.speichern(neu, nach: alt)
            }
            let wieder = try speicher.laden()
            try #require(wieder == h)
            return wieder
        }

        let daneben = "MA.1.A.4.a", frisch = "MA.2.A.1.a"
        var h = Lernreise()
        try gehe(&h, [.beginnen], zeit: 200)
        var vogel = try laden(h, "vogel")
        try gehe(&h, [.beginnen, .hilfe], code: daneben, zeit: 210)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 220) == true)
        try gehe(&h, [.beginnen], zeit: 230)
        h = try laden(h, "hase")
        try #require(h.anwenden(.profil(.luzern, 1), zeit: 50) == true)
        h = try laden(h, "hase")
        #expect(h.weiterlernen.count == 2)
        let rest = Array(glatt.dropFirst())
        try gehe(&h, glatt, code: frisch, zeit: 250)
        for code in [c, daneben] {
            try gehe(&h, rest, code: code, zeit: 260)
            #expect(h.mathejournal.termin(.luzern, code, jetzt: 260) == nil)
        }
        #expect(h.mathejournal.letzter(.luzern, daneben)?.blatt.erste.hilfen == 1)
        try #require(h.anwenden(.profil(.bern, 1), zeit: 270) == true)
        #expect(h.weiterlernen.count == 1)
        try gehe(&h, rest, zeit: 280)
        h = try laden(h, "hase")
        #expect(h.mathejournal.termin(.bern, c, jetzt: 280) == nil)
        #expect(h.mathejournal.termin(.luzern, frisch, jetzt: 280) == 250 + 3 * tag)
        #expect(h.weiterlernen.isEmpty)

        // Das andere Bildprofil hat keinen Uhrbruch. Ein Rücksprung genau
        // beim Beginn gehört bereits zum neuen Blatt, die Zeit null nie.
        vogel = try laden(vogel, "vogel")
        try gehe(&vogel, rest, zeit: 201)
        #expect(vogel.mathejournal.termin(.luzern, c, jetzt: 201) == 201 + 3 * tag)
        try gehe(&vogel, glatt, zeit: 90)
        #expect(vogel.mathejournal.termin(.luzern, c, jetzt: 90) == 90 + 3 * tag)
        try gehe(&vogel, [.beginnen], zeit: 0)
        try gehe(&vogel, rest, zeit: 300)
        vogel = try laden(vogel, "vogel")
        #expect(vogel.mathejournal.termin(.luzern, c, jetzt: 300) == nil)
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
