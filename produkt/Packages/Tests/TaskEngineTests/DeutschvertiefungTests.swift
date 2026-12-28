import Foundation
import Testing
@testable import TaskEngine

struct DeutschvertiefungTests {
    private typealias Schritt = Paarjournal.Schritt
    private let hören = "D.1.A.1.a"
    private let lesen = "D.2.B.1.a"
    private let schluss: [Schritt] = [.versuch(.erklärt), .vergleichen, .einschätzen(.passend)]

    private func setze(_ h: inout Lernreise, _ code: String, _ schritte: [Schritt],
                       erlaubt: Bool = true, zeit: Int64 = 100) throws {
        for schritt in schritte {
            let alt = h
            let id = h.deutschjournal.nächste(h.kanton, code)
            let ok = h.anwenden(.deutschpaarV1(id, schritt), zeit: zeit)
            try #require(ok == erlaubt, "\(code) · \(schritt)")
            if !ok { #expect(alt == h) }
        }
    }

    @Test func alleKlassenInBeidenKantonenGetrennteVorlagenHilfenUndVergleiche() throws {
        for k in [Reisekanton.luzern, .bern] {
            var codes = Set<String>()
            var stoffe = Set<String>()
            var anzahlen = [Int]()
            for stufe in 1...6 {
                let stationen = Lernstation.angebot(k, stufe, fach: .deutsch)
                anzahlen.append(stationen.count)
                for s in stationen {
                    let b = try #require(Deutschvertiefung.finden(s.code))
                    let c = b.code
                    codes.insert(c)
                    stoffe.formUnion([b.stoff, b.stoff2])
                    #expect(s.aufgabenpaar?.ziel == b.ziel && b.hörstück == s.hörtext)
                    #expect(s.auftrag != b.auftrag && s.wechsel != b.wechsel)
                    var h = Lernreise()
                    if k != h.kanton || stufe != h.stufe {
                        let ok = h.anwenden(.profil(k, stufe), zeit: 1)
                        try #require(ok)
                    }
                    try setze(&h, c, [.beginnen])
                    let start = try #require(h.deutschjournal.blatt(k, c))
                    #expect(start.texte(b) == [b.auftrag])
                    #expect(start.ton(b) == Deutschvertiefung.sprechfassung(b.auftrag + "\n" + b.stoff))
                    #expect(start.vorlage(b) == (s.hörtext ? nil : b.stoff))
                    if s.hörtext { try setze(&h, c, [.hörtextAnfragen]) }
                    try setze(&h, c, [.hilfe, .hilfe, .versuch(.erklärt)])
                    let erster = try #require(h.deutschjournal.blatt(k, c))
                    #expect(erster.texte(b) == [b.auftrag, b.tipp, b.schritt])
                    try setze(&h, c, [.vergleichen])
                    #expect(h.deutschjournal.blatt(k, c)?.texte(b).last == b.weg)
                    try setze(&h, c, [.einschätzen(.begründen), .wechseln])
                    let neu = try #require(h.deutschjournal.blatt(k, c))
                    #expect(neu.texte(b) == [b.wechsel])
                    #expect(neu.ton(b) == Deutschvertiefung.sprechfassung(b.wechsel + "\n" + b.stoff2))
                    #expect(neu.vorlage(b) == (s.hörtext ? nil : b.stoff2))
                    #expect(!neu.aktuell.hörwunsch && !neu.aktuell.lesefassung)
                    if s.hörtext { try setze(&h, c, [.lesefassung]) }
                    try setze(&h, c, [.hilfe, .hilfe])
                    let mit = try #require(h.deutschjournal.blatt(k, c))
                    let texte = mit.texte(b)
                    try #require(texte.count == 3)
                    #expect(texte[1] == Paarjournal.Blick.begründen.anregung(.deutsch) + "\n" + b.bruecke)
                    #expect(texte[2].contains(b.weg) && !texte.contains(b.vergleich))
                    #expect(texte[2].hasPrefix("Suche einen ähnlichen Schritt"))
                    if s.hörtext {
                        #expect(!texte[2].contains("\n" + b.stoff + "\n"))
                    } else {
                        #expect(texte[2].contains("\n" + b.stoff + "\n"))
                    }
                    try setze(&h, c, [.versuch(.aufgeschrieben), .vergleichen])
                    #expect(h.deutschjournal.blatt(k, c)?.texte(b).last == b.vergleich)
                    try setze(&h, c, [.einschätzen(.passend)])
                    #expect(h.deutschjournal.blatt(k, c)?.texte(b).last == b.rueckfrage)
                    try setze(&h, c, [.abschliessen])
                    #expect(h.weiterlernen.isEmpty && h.deutschjournal.einträge.count == 1)
                    #expect(h.mathejournal.einträge.isEmpty && h.stationen.belege.isEmpty && h.verlauf.isEmpty)
                    #expect(h.deutschjournal.termin(k, c, jetzt: 100) == 86_500)
                }
            }
            #expect(anzahlen == [35, 30, 22, 20, 21, 20])
            #expect(codes.count == 148 && stoffe.count == 296)
        }
    }

    @Test func hoerstueckErfordertAusdruecklicheWahlProTeil() throws {
        var h = Lernreise()
        let b = try #require(Deutschvertiefung.finden(hören))
        try setze(&h, hören, [.beginnen])
        let warten: [Schritt] = [.hilfe, .versuch(.erklärt), .versuch(.offen), .vergleichen, .wechseln, .abschliessen]
        try setze(&h, hören, warten, erlaubt: false)
        try setze(&h, hören, [.lesefassung])
        try setze(&h, hören, [.lesefassung], erlaubt: false)
        #expect(h.deutschjournal.blatt(.luzern, hören)?.vorlage(b) == b.stoff)
        try setze(&h, hören, schluss + [.wechseln])
        #expect(h.deutschjournal.blatt(.luzern, hören)?.vorlage(b) == nil)
        try setze(&h, hören, warten, erlaubt: false)
        try setze(&h, hören, [.hörtextAnfragen])
        try setze(&h, hören, [.hörtextAnfragen], erlaubt: false)
        #expect(h.deutschjournal.blatt(.luzern, hören)?.vorlage(b) == nil)
        try setze(&h, hören, [.versuch(.offen), .lesefassung, .vergleichen])
        try setze(&h, hören, [.einschätzen(.passend)], erlaubt: false)
        try setze(&h, hören, [.einschätzen(.gelesen), .abschliessen])
        let e = try #require(h.deutschjournal.einträge.first)
        #expect(!e.blatt.erste.hörwunsch && e.blatt.erste.lesefassung)
        #expect(e.blatt.zweite?.hörwunsch == true && e.blatt.zweite?.lesefassung == true)
    }

    @Test func keineFremdenCodesUndKeineTonfreigabeBeiLesetextOderMathe() throws {
        var h = Lernreise()
        let m = "MA.2.A.1.b"
        try setze(&h, m, [.beginnen], erlaubt: false)
        try setze(&h, lesen, [.beginnen])
        try setze(&h, lesen, [.hörtextAnfragen, .lesefassung], erlaubt: false)
        let alt = h
        let id = h.deutschjournal.nächste(.luzern, lesen)
        let falsch = h.anwenden(.mathepaarV1(id, .hilfe), zeit: 100)
        #expect(!falsch && h == alt)
        let f = try #require(Deutschvertiefung.finden(hören))
        let offen = try #require(h.deutschjournal.blatt(.luzern, lesen))
        #expect(offen.texte(f).isEmpty && offen.ton(f).isEmpty && offen.vorlage(f) == nil)
        let start = h.anwenden(.mathepaarV1(h.mathejournal.nächste(.luzern, m), .beginnen), zeit: 100)
        try #require(start)
        let vorher = h
        for schritt: Schritt in [.hörtextAnfragen, .lesefassung] {
            let ok = h.anwenden(.mathepaarV1(h.mathejournal.nächste(.luzern, m), schritt), zeit: 100)
            #expect(!ok && h == vorher)
        }
        #expect(h.weiterlernen.count == 2)
    }

    @Test func alterKnopfSpieltKeineHilfeInNeuenAuftragEin() throws {
        var h = Lernreise()
        try setze(&h, lesen, [.beginnen])
        let id = h.deutschjournal.nächste(.luzern, lesen)
        try setze(&h, lesen, schluss + [.wechseln])
        let vorher = h
        let alt = h.anwenden(.deutschpaarV1(id, .hilfe), zeit: 101)
        #expect(!alt && h == vorher)
        let anders = h.anwenden(.profil(.bern, 1), zeit: 101)
        try #require(anders)
        #expect(h.weiterlernen.isEmpty)
        try setze(&h, lesen, [.beginnen], zeit: 101)
        let zurück = h.anwenden(.profil(.luzern, 1), zeit: 102)
        try #require(zurück)
        #expect(h.weiterlernen == vorher.weiterlernen)
        #expect(h.deutschjournal.blatt(.bern, lesen)?.zweite == nil)
        #expect(h.deutschjournal.blatt(.luzern, lesen)?.zweite != nil)
    }

    @Test func speicherErhaeltAuswahlAberKeinFreiesSuchwort() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let speicher = try Reisespeicher(basis: ort, profileID: "original", prüfsumme: { String($0.count) })
        var h = try speicher.laden()
        let b = try #require(Deutschvertiefung.finden(hören))
        let schritte: [Schritt] = [.beginnen, .hörtextAnfragen, .hilfe, .versuch(.erklärt), .vergleichen,
                                    .einschätzen(.ausführen), .wechseln, .lesefassung, .versuch(.aufgeschrieben),
                                    .vergleichen, .einschätzen(.passend), .abschliessen]
        for (index, s) in schritte.enumerated() {
            let alt = h
            try setze(&h, hören, [s])
            try speicher.speichern(h, nach: alt)
            let geladen = try speicher.laden()
            #expect(geladen == h)
            if index < schritte.count - 1 {
                #expect(geladen.bericht(teile: [.stationen]) == nil)
                #expect(geladen.weiterlernen.count == 1)
            }
            if s == .lesefassung {
                let offen = try #require(geladen.deutschjournal.blatt(.luzern, hören))
                #expect(offen.vorlage(b) == b.stoff2)
                #expect(offen.aktuell.hörwunsch == false)
                #expect(offen.texte(b) == [b.wechsel])
                let suchwort = "NICHTIMHEFT"
                #expect(Wortfund.suchen(suchwort, in: b.stoff2) == .nichtGefunden)
                let encoder = JSONEncoder()
                let daten = try encoder.encode(geladen.schritte)
                let json = String(decoding: daten, as: UTF8.self)
                #expect(!json.contains(suchwort) && !json.contains(b.stoff2))
            }
            h = geladen
        }
        #expect(h.weiterlernen.isEmpty && h.berichtsposten.first?.anzahl == 1)
        #expect(h.bericht(teile: [.sprachen]) == nil)
        let text = try #require(h.bericht(teile: [.stationen]))
        #expect(text.contains("Ton angefragt") && text.contains("Lesefassung geöffnet"))
        #expect(text.contains(b.stoff2) && text.contains(b.rueckfrage) && text.contains(b.grenze))
        #expect(!text.contains(b.vergleich) && !text.contains(b.weg))
        #expect(!h.bericht().contains("Noch keine bestätigten Antworten."))
    }

    @Test func wiederholungUndSelbstauskunftSindKeinAutomatischesUrteil() throws {
        var h = Lernreise()
        let plan = [Schritt.beginnen] + schluss + [.wechseln] + schluss + [.abschliessen]
        try setze(&h, lesen, plan)
        #expect(h.deutschjournal.termin(.luzern, lesen, jetzt: 101) == 259_300)
        try setze(&h, lesen, plan, zeit: 200)
        #expect(!h.deutschjournal.fällig(.luzern, lesen, jetzt: 259_299))
        #expect(h.deutschjournal.fällig(.luzern, lesen, jetzt: 259_300))
        try setze(&h, lesen, plan, zeit: 259_300)
        #expect(h.deutschjournal.einträge.last?.blatt.nachPause == true)
        let ideen = h.tagesideen(Tagesweg.angebot(.luzern, klasse: 1), jetzt: 259_300)
        #expect(ideen.allSatisfy { $0.anlass == .start })
        #expect(h.verlauf.isEmpty && h.stationen.belege.isEmpty && h.berichtsposten.first?.anzahl == 3)
        let zurück = h.anwenden(.profil(.bern, 2), zeit: 10)
        try #require(zurück)
        #expect(h.deutschjournal.termin(.luzern, lesen, jetzt: 600_000) == nil)
    }

    @Test func wortsucheBehaeltSatzzeichenWortgrenzenUndUmlaute() throws {
        let text = "«Schön, schön!» Die Schöne ist schon da. Schön schön."
        let ergebnis = Wortfund.suchen(" SCHÖN schön ", in: text)
        guard case .gefunden(let fund) = ergebnis else {
            Issue.record("Wortfolge fehlt")
            return
        }
        #expect(fund.anzahl == 2 && fund.stelle == "Schön, schön")
        #expect(fund.davor + fund.stelle + fund.danach == text)
        #expect(Wortfund.suchen("Schö", in: text) == .nichtGefunden)
        #expect(Wortfund.suchen("schon schon", in: text) == .nichtGefunden)
        #expect(Wortfund.suchen("die ist", in: text) == .nichtGefunden)
        #expect(Wortfund.suchen("die Schöne ist schon da", in: "") == .nichtGefunden)
        #expect(Wortfund.suchen("?!", in: text) == .leer)
        #expect(Wortfund.suchen(String(repeating: "ü", count: 121), in: text) == .zuLang)
        #expect(Wortfund.suchen("ä", in: String(repeating: "ä", count: 451)) == .zuLang)
        let überlappung = Wortfund.suchen("ha ha", in: "ha ha ha")
        guard case .gefunden(let mehrere) = überlappung else {
            Issue.record("Überlappung fehlt")
            return
        }
        #expect(mehrere.anzahl == 2)
    }

    @Test func hoerbareZeichenBleibenEinzelnUndInLeserichtung() throws {
        #expect(Deutschvertiefung.sprechfassung("○ △ □") == "Kreis Dreieck Quadrat")
        #expect(Deutschvertiefung.sprechfassung("☆ ☆ ★") == "Leerer Stern, leerer Stern, ausgemalter Stern")
        #expect(Deutschvertiefung.sprechfassung("○ ○ ○ ◉") == "Ei, Ei, Ei, Ei mit Punkt")
        #expect(Deutschvertiefung.sprechfassung("★ ☾ ★") == "Stern Mond Stern")
        #expect(Deutschvertiefung.sprechfassung("Mai ▰▰, Juni ▰▰▰▰.") == "Mai Block Block, Juni Block Block Block Block.")
        #expect(Deutschvertiefung.sprechfassung("A ●●● und B ●.") == "A Punkt Punkt Punkt und B Punkt.")
        let b = try #require(Deutschvertiefung.finden("D.2.B.1.a"))
        var h = Lernreise()
        try setze(&h, b.code, [.beginnen])
        let offen = try #require(h.deutschjournal.blatt(.luzern, b.code))
        #expect(offen.vorlage(b)?.contains("○ △ □") == true)
        #expect(offen.ton(b).contains("Kreis Dreieck Quadrat"))
        #expect(!offen.ton(b).contains("Stern") && !offen.ton(b).contains(b.weg))
    }

    @Test func bearbeitenErstNachVergleichUndKeinUrteilUeberDieHandlung() throws {
        let b = try #require(Deutschvertiefung.finden("D.4.A.1.e"))
        let lesen = try #require(Deutschvertiefung.finden("D.2.B.1.a"))
        #expect(Wortwechsel(lesen, zweite: false) == nil)
        let a = try #require(Wortwechsel(b, zweite: false))
        let z = try #require(Wortwechsel(b, zweite: true))
        #expect(a.start == "Das Turnen ist am Montag im Hof.")
        #expect(z.start == "Bringt bitte rote Hüte mit!")
        #expect(a.rückmeldung(a.start, verglichen: false) == nil)
        #expect(a.rückmeldung(a.start, verglichen: true) == .unverändert)
        #expect(a.rückmeldung("Das Turnen ist am Dienstag im Hof.", verglichen: true) == .gleich)
        #expect(a.rückmeldung("Das Turnen ist am  Dienstag im Hof.", verglichen: true) == .abstände)
        #expect(z.rückmeldung("Bringt bitte bunte Schals mit", verglichen: true) == .satzende)
        #expect(z.rückmeldung("Bringt bitte bunte Schals mit!", verglichen: true) == .gleich)
        #expect(z.rückmeldung("Bitte bringt bunte Schals mit!", verglichen: true) == .anders)
        #expect(z.rückmeldung("", verglichen: true) == .leer)
    }

    @Test func jedeVorlageIstMitEigenemKontextDurchsuchbar() throws {
        for s in Lernstation.liste(.deutsch) {
            let b = try #require(Deutschvertiefung.finden(s.code))
            for text in [b.stoff, b.stoff2] {
                let wörter = text.split { !$0.isLetter && !$0.isNumber }
                let wort = try #require(wörter.first)
                guard case .gefunden(let fund) = Wortfund.suchen(String(wort), in: text) else {
                    Issue.record("Keine Fundstelle \(s.code)")
                    return
                }
                #expect(fund.stelle == String(wort))
                #expect(fund.davor + fund.stelle + fund.danach == text)
            }
        }
    }

    @Test func registerMitDoppeltenFehlendenOderLeerenTeilenBleibtGesperrt() throws {
        let a = Deutschvertiefung.verstehenV1
        let b = Deutschvertiefung.ausdruckV1
        let c = Deutschvertiefung.spracheV1
        let alle = Lernstation.liste(.deutsch)
        for teile in [[a, b], [a, b, c, a], ["[]", b, c], [a, b, "{}"],
                      [a.replacingOccurrences(of: hören, with: "D.9.X.0"), b, c],
                      [a.replacingOccurrences(of: "\"stoff\":", with: "\"alt\":"), b, c]] {
            #expect(Deutschvertiefung.laden(teile, zu: alle).isEmpty)
        }
    }
}
