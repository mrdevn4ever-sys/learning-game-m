import Foundation
import TaskEngine
import Testing

struct WerkstattplanTests {
    private let sport = "sport-1-praxisweg-v1"
    private let musik = "musik-1-praxisweg-v1"
    private let englisch = "englisch-3-post-v1"

    @Test func alleAngeboteVormerkbarOhneLeistungsdaten() throws {
        for kanton in Reisekanton.allCases {
            let register = try #require(Werkstattregister(kanton))
            var heft = Lernreise()
            for klasse in 1...6 {
                if heft.kanton != kanton || heft.stufe != klasse {
                    try #require(heft.anwenden(.profil(kanton, klasse), zeit: 10) == true)
                }
                #expect(heft.werkstattplan(jetzt: 10).isEmpty)
                let ids = register.angebote.filter { $0.klasse == klasse }.map(\.id)
                try #require(!ids.isEmpty)
                for id in ids {
                    try #require(heft.anwenden(.werkstattV1(id, .tag), zeit: 10) == true)
                }
                let plan = heft.werkstattplan(jetzt: 86_410)
                #expect(plan.map(\.id) == ids.sorted())
                #expect(plan.allSatisfy { $0.kanton == kanton && $0.klasse == klasse && $0.fällig })
            }
            #expect(heft.verlauf.isEmpty && heft.legeeinträge.isEmpty && heft.kapitelnotizen.isEmpty)
            #expect(heft.fachmerkliste.isEmpty && heft.merkliste.isEmpty && heft.rundenZahl == 0)
            #expect(heft.bericht().contains("Noch keine bestätigten Antworten."))
        }
    }

    @Test func fristenGeltenAbDerSekundeDerVormerkung() throws {
        let fristen: [(Werkstattabstand, Int64)] = [(.tag, 86_400), (.drei, 259_200), (.woche, 604_800)]
        let start: Int64 = 1_800_012_345
        for (abstand, sekunden) in fristen {
            var heft = Lernreise()
            try #require(heft.anwenden(.werkstattV1(sport, abstand), zeit: start) == true)
            let grenze = start + sekunden
            let vor = try #require(heft.werkstattplan(jetzt: grenze - 1).first)
            #expect(vor.id == sport && vor.zeit == start && vor.abstand == abstand)
            #expect(vor.fälligAb == grenze && !vor.fällig && !vor.uhrUnsicher)
            let ab = try #require(heft.werkstattplan(jetzt: grenze).first)
            #expect(ab.fällig && !ab.uhrUnsicher)
        }
    }

    @Test func aendernErsetztUndSortiertNachFristDannKennung() throws {
        var heft = Lernreise()
        try #require(heft.anwenden(.werkstattV1(musik, .woche), zeit: 10) == true)
        try #require(heft.anwenden(.werkstattV1(sport, .drei), zeit: 20) == true)
        let zuerst = heft.werkstattplan(jetzt: 259_220)
        #expect(zuerst.map(\.id) == [sport, musik])
        #expect(zuerst.map(\.fällig) == [true, false])
        try #require(heft.anwenden(.werkstattV1(musik, .tag), zeit: 172_820) == true)
        let gleich = heft.werkstattplan(jetzt: 259_220)
        #expect(gleich.map(\.id) == [musik, sport])
        #expect(gleich.map(\.fälligAb) == [259_220, 259_220])
        #expect(gleich.map(\.zeit) == [172_820, 20])
        #expect(gleich.map(\.abstand) == [.tag, .drei])
    }

    @Test func unbekannteUndProfilfremdeKennungenBleibenDraussen() throws {
        var heft = Lernreise()
        for id in ["", sport + " ", "sport-1-praxisweg-v2", "sport-2-praxisweg-v1", englisch] {
            #expect(heft.anwenden(.werkstattV1(id, .tag), zeit: 1) == false)
        }
        #expect(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 1) == false)
        #expect(heft == Lernreise())
        try #require(heft.anwenden(.profil(.luzern, 3), zeit: 2) == true)
        try #require(heft.anwenden(.werkstattV1(englisch, .tag), zeit: 3) == true)
        try #require(heft.anwenden(.profil(.bern, 3), zeit: 4) == true)
        let vorher = heft
        #expect(heft.werkstattplan(jetzt: 5).isEmpty)
        #expect(heft.anwenden(.werkstattV1(englisch, .tag), zeit: 5) == false)
        #expect(heft.anwenden(.werkstattV1(englisch, .entfernen), zeit: 5) == false)
        #expect(heft == vorher)
        try #require(heft.anwenden(.profil(.luzern, 3), zeit: 6) == true)
        #expect(heft.werkstattplan(jetzt: 6).map(\.id) == [englisch])
    }

    @Test func dieselbeKennungInZweiKantonenBleibtGetrennt() throws {
        var heft = Lernreise()
        try #require(heft.anwenden(.werkstattV1(sport, .tag), zeit: 1) == true)
        try #require(heft.anwenden(.profil(.bern, 1), zeit: 2) == true)
        #expect(heft.werkstattplan(jetzt: 2).isEmpty)
        #expect(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 2) == false)
        try #require(heft.anwenden(.werkstattV1(sport, .woche), zeit: 3) == true)
        #expect(heft.werkstattplan(jetzt: 3).map(\.abstand) == [.woche])
        try #require(heft.anwenden(.profil(.luzern, 1), zeit: 4) == true)
        #expect(heft.werkstattplan(jetzt: 4).map(\.abstand) == [.tag])
        try #require(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 5) == true)
        #expect(heft.werkstattplan(jetzt: 5).isEmpty)
        try #require(heft.anwenden(.profil(.bern, 1), zeit: 6) == true)
        #expect(heft.werkstattplan(jetzt: 6).map(\.zeit) == [3])
    }

    @Test func offeneRundeUndLegewegSperrenJedeAenderung() throws {
        for start: Lernreise.Aktion in [.klassenmathe, .legewegV1(.öffnen(.start))] {
            var heft = Lernreise()
            try #require(heft.anwenden(.werkstattV1(sport, .tag), zeit: 1) == true)
            try #require(heft.anwenden(start, zeit: 2) == true)
            let vorher = heft
            #expect(heft.anwenden(.werkstattV1(musik, .tag), zeit: 3) == false)
            #expect(heft.anwenden(.werkstattV1(sport, .drei), zeit: 3) == false)
            #expect(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 3) == false)
            #expect(heft == vorher)
        }
    }

    @Test func fristDarfDasLetzteDatumErreichenAberNichtUeberschreiten() throws {
        let ende: Int64 = 253_402_300_799
        var heft = Lernreise()
        try #require(heft.anwenden(.werkstattV1(sport, .woche), zeit: ende - 604_800) == true)
        let vorher = heft
        for zeit in [ende - 604_799, ende, Int64.max] {
            #expect(heft.anwenden(.werkstattV1(sport, .woche), zeit: zeit) == false)
        }
        #expect(heft == vorher)
        let termin = try #require(heft.werkstattplan(jetzt: ende).first)
        #expect(termin.fälligAb == ende && termin.fällig && !termin.uhrUnsicher)
        try #require(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: ende) == true)
    }

    @Test func ruecksprungBeruecksichtigtAuchAndereHeftaktionen() throws {
        var heft = Lernreise()
        try #require(heft.anwenden(.werkstattV1(sport, .tag), zeit: 10) == true)
        try #require(heft.anwenden(.profil(.bern, 2), zeit: 100_000) == true)
        try #require(heft.anwenden(.profil(.luzern, 1), zeit: 90_000) == true)
        let vorher = heft
        #expect(heft.anwenden(.werkstattV1(musik, .tag), zeit: 89_999) == false)
        #expect(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 89_999) == false)
        #expect(heft.anwenden(.werkstattV1(sport, .woche), zeit: 99_999) == false)
        #expect(heft == vorher)
        for zeit in [Int64.min, 99_999, Int64.max] {
            let unsicher = try #require(heft.werkstattplan(jetzt: zeit).first)
            #expect(unsicher.uhrUnsicher && !unsicher.fällig)
        }
        let wieder = try #require(heft.werkstattplan(jetzt: 100_000).first)
        #expect(!wieder.uhrUnsicher && wieder.fällig)
    }

    @Test func gepruefteUhrStartetNurDieVormerkfristenNeu() throws {
        var heft = Lernreise()
        let vorher = heft.anwenden(.werkstattzeitNeuV1, zeit: 50)
        #expect(!vorher)
        try #require(heft.anwenden(.werkstattV1(sport, .tag), zeit: 500_000) == true)
        try #require(heft.anwenden(.profil(.bern, 1), zeit: 600_000) == true)
        try #require(heft.anwenden(.werkstattV1(musik, .tag), zeit: 600_001) == true)
        #expect(!heft.werkstattzeitGültig(10_000))
        try #require(heft.anwenden(.werkstattzeitNeuV1, zeit: 10_000) == true)
        #expect(heft.werkstattzeitGültig(10_000))
        #expect(heft.alleVormerkungen.count == 2)
        #expect(heft.bericht().contains("Frist nach Uhrwechsel offen"))
        let alleOhneFrist = heft.alleVormerkungen.allSatisfy { $0.uhrUnsicher }
        #expect(alleOhneFrist)
        #expect(heft.werkstattplan(jetzt: 800_000).first?.fällig == false)
        try #require(heft.anwenden(.werkstattV1(musik, .entfernen), zeit: 10_001) == true)
        try #require(heft.anwenden(.profil(.luzern, 1), zeit: 10_002) == true)
        try #require(heft.anwenden(.werkstattV1(sport, .tag), zeit: 10_003) == true)
        #expect(heft.werkstattplan(jetzt: 96_403).first?.fällig == true)
        #expect(!heft.bericht().contains("Frist nach Uhrwechsel offen"))
    }

    @Test func berichtTrenntUhrpruefungUndNeuwahlAuchNachDemLaden() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let format = ISO8601DateFormatter()
        func datum(_ zeit: Int64) -> String {
            format.string(from: Date(timeIntervalSince1970: TimeInterval(zeit)))
        }
        let technik = "technik-2-praxisweg-v1"
        let prüfen = "Gerätezeit beim letzten Eintrag unklar."
        let neu = "Frist nach Uhrwechsel offen"
        let fristen: [(Werkstattabstand, Int64)] = [(.tag, 86_400), (.drei, 259_200), (.woche, 604_800)]
        var geladen = 0, erholt = 0, neuGewählt = 0
        for ort in Reisekanton.allCases {
            let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
            for (art, dauer) in fristen {
                for sprung: Int64 in [0, 650_000] {
                    let ordner = basis.appendingPathComponent(UUID().uuidString)
                    let datei = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
                    var h = try datei.laden()
                    func sichern(_ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
                        let vorher = h
                        let ok = h.anwenden(aktion, zeit: zeit)
                        try #require(ok)
                        try datei.speichern(h, nach: vorher)
                    }
                    if h.kanton != ort { try sichern(.profil(ort, 1), 100) }
                    try sichern(.werkstattV1(sport, art), 100)
                    try sichern(.profil(anderer, 2), 700_000)
                    try sichern(.werkstattV1(technik, .woche), 700_000)
                    let erster = datum(100 + dauer), zweiter = datum(700_000 + 604_800)
                    let vor = try #require(h.bericht(teile: [.termine]))
                    #expect(vor.contains(erster) && vor.contains(zweiter))
                    try sichern(.profil(ort, 1), sprung)
                    let stand = try datei.laden()
                    try #require(stand == h)
                    let plan = try #require(stand.werkstattplan(jetzt: sprung).first)
                    #expect(plan.uhrUnsicher && !plan.fällig)
                    #expect(Wiederblick(stand, jetzt: sprung).werkstattUhr)
                    let auswahl = try #require(stand.bericht(teile: [.termine]))
                    for bericht in [auswahl, stand.bericht()] {
                        #expect(bericht.contains(sport) && bericht.contains(technik))
                        try #require(bericht.components(separatedBy: prüfen).count == 2)
                        #expect(bericht.components(separatedBy: "Frist bis zur Uhrprüfung offen").count == 3)
                        #expect(!bericht.contains(erster) && !bericht.contains(zweiter) && !bericht.contains(neu))
                    }
                    geladen += 1

                    // Bei wieder erreichter Gerätezeit gelten beide alten Wünsche.
                    var weiter = stand
                    try #require(weiter.anwenden(.profil(anderer, 2), zeit: 699_999) == true)
                    #expect(weiter.bericht(teile: [.termine]) == auswahl)
                    try #require(weiter.anwenden(.profil(ort, 1), zeit: 700_000) == true)
                    try #require(weiter.bericht(teile: [.termine]) == vor)
                    #expect(weiter.werkstattplan(jetzt: 700_000).first?.fällig == true)
                    erholt += 1

                    // Eine ausdrücklich neu gesetzte Uhr löscht hingegen alle Fristen.
                    try sichern(.werkstattzeitNeuV1, 50)
                    let leer = try #require(h.bericht(teile: [.termine]))
                    #expect(leer.components(separatedBy: neu).count == 3 && !leer.contains(prüfen))
                    try sichern(.werkstattV1(sport, .tag), 51)
                    let wieder = try datei.laden()
                    let gemischt = try #require(wieder.bericht(teile: [.termine]))
                    try #require(gemischt.contains(datum(86_451) + " · " + ort.rawValue + " · 1. Klasse · " + sport))
                    #expect(gemischt.contains(neu + " · " + anderer.rawValue + " · 2. Klasse · " + technik))
                    #expect(!gemischt.contains(erster) && !gemischt.contains(zweiter) && !gemischt.contains(prüfen))
                    #expect(wieder.werkstattplan(jetzt: 86_451).first?.fällig == true)
                    var erneut = wieder
                    try #require(erneut.anwenden(.profil(anderer, 2), zeit: 49) == true)
                    let gesperrt = try #require(erneut.bericht(teile: [.termine]))
                    #expect(gesperrt.contains(prüfen) && !gesperrt.contains(datum(86_451)))
                    #expect(gesperrt.contains(neu + " · " + anderer.rawValue + " · 2. Klasse · " + technik))
                    neuGewählt += 1
                }
            }
        }
        #expect(geladen == 12 && erholt == 12 && neuGewählt == 12)
        print("WERKSTATTUHR-V1", geladen, erholt, neuGewählt)
    }

    @Test func journalStelltDenAktuellenPlanWiederHerUndLaesstSichLoeschen() throws {
        let ort = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ort) }
        let datei = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        var heft = try datei.laden()
        func dauerhaft(_ aktion: Lernreise.Aktion, zeit: Int64) throws {
            let alt = heft
            try #require(heft.anwenden(aktion, zeit: zeit) == true)
            try datei.speichern(heft, nach: alt)
            let neu = try datei.laden()
            #expect(neu == heft)
            heft = neu
        }
        try dauerhaft(.werkstattV1(sport, .tag), zeit: 10)
        try dauerhaft(.werkstattV1(sport, .drei), zeit: 20)
        try dauerhaft(.werkstattV1(musik, .woche), zeit: 30)
        #expect(heft.werkstattplan(jetzt: 30).map(\.fälligAb) == [259_220, 604_830])
        let bericht = heft.bericht()
        #expect(bericht.contains("Wiedervorlage") && bericht.contains(sport) && bericht.contains(musik))
        try dauerhaft(.werkstattV1(sport, .entfernen), zeit: 40)
        #expect(heft.werkstattplan(jetzt: 40).map(\.id) == [musik])
        #expect(!heft.bericht().contains(sport) && heft.bericht().contains(musik))
        #expect(heft.anwenden(.werkstattV1(sport, .entfernen), zeit: 50) == false)
        try datei.löschen(heft)
        let neu = try Reisespeicher(basis: ort, profileID: "hase") { $0.base64EncodedString() }
        #expect(try neu.laden() == Lernreise())
    }
}
