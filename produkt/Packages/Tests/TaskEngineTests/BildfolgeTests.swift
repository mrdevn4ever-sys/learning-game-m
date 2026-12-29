import Foundation
import Testing
@testable import TaskEngine

/// Offene fachliche Gegenprobe. Die erwartete Position wird aus der Vorlage
/// und den angebotenen Bildern bestimmt, bevor der Lösungsschlüssel gelesen wird.
struct BildfolgeTests {
    private typealias Spiel = Bildheft.Spiel
    private typealias Ort = Bildheft.Ort
    private typealias Karte = Bildheft.Karte

    private struct Fehler: Error {
        let grund: String
        init(_ grund: String) { self.grund = grund }
    }

    /// Ein Wort oder kurzer Ausdruck, der innerhalb dieses Katalogs genau
    /// auf die beschriebene Tätigkeit oder Eigenschaft verweist.
    private let merkmale = [
        "katze": "schnurrt", "hund": "bellt", "fisch": "Kiemen", "vogel": "Schnabel",
        "hase": "hoppelt", "schmetterling": "Raupe",
        "apfel": "Kerngehäuse", "birne": "zum Stiel hin schmal", "banane": "krumme Frucht",
        "karotte": "spitze Wurzel", "brot": "Kruste", "kaese": "Milch",
        "sonne": "wärmt die Erde", "mond": "Sichel", "stern": "Lichtpunkt", "wolke": "Watte",
        "regen": "Wassertropfen", "schnee": "Flocken",
        "baum": "Stamm", "blume": "Nektar", "blatt": "Adern", "pilz": "Hut auf einem Stiel",
        "berg": "Gipfel", "fluss": "Ufern",
        "buch": "Seiten umblättern", "stift": "Mine", "schere": "Klingen", "lineal": "Messen",
        "rucksack": "Schultern", "pinsel": "weiche Haare",
        "haus": "Dach", "stuhl": "lehnst dich", "tisch": "Teller", "bett": "Matratze",
        "lampe": "schaltest", "uhr": "Zeiger",
        "velo": "Pedale", "bus": "Haltestelle", "zug": "Schienen", "auto": "vier Räder",
        "schiff": "Festmachen", "flugzeug": "Tragflächen",
        "ball": "ins Tor", "trommel": "gespanntes Fell", "gitarre": "Saiten", "drachen": "Schnur",
        "puzzle": "ineinander", "wuerfel": "sechs Seiten"
    ]


    @Test func zweiNeueSaetzeJeBildInDreiSprachen() throws {
        var sätze = Set<String>()
        for bild in Bildwort.alle {
            for fach in [Reisefach.deutsch, .englisch, .franzoesisch] {
                for später in [false, true] {
                    let satz = try #require(Bildsatz.finden(bild, fach, erneut: später))
                    #expect(satz.text.hasSuffix(".") && satz.text.first?.isUppercase == true)
                    #expect(satz.text != bild.beispiel(fach) && satz.text != bild.merkmal)
                    let name = bild.name(fach).lowercased()
                    let ohneArtikel = name.hasPrefix("l’") ? String(name.dropFirst(2)) :
                        name.split(separator: " ").dropFirst().joined(separator: " ")
                    #expect(!ohneArtikel.isEmpty && !satz.text.lowercased().contains(ohneArtikel))
                    #expect(satz.teile.count == 3 && Set(satz.teile).count == 3)
                    #expect(!satz.text.contains("  ") && !satz.text.contains("~"))
                    let neu = sätze.insert(satz.text).inserted
                    #expect(neu)
                }
            }
            #expect(Bildsatz.finden(bild, .mathematik, erneut: false) == nil)
        }
        #expect(sätze.count == 288)
    }

    @Test func jedeSatzrundeInJedemZugelassenenProfilMitAllenIrrwegen() throws {
        var runden = 0
        var irrwege = 0
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                let ort = Ort(kanton, klasse)
                for fach in sprachen(ort) {
                    for gruppe in 0..<8 {
                        var heft = Bildheft()
                        let spiel = Spiel.satz(fach)
                        try zug(&heft, ort, .starten(gruppe, spiel))
                        var früh = [Karte]()
                        for i in 0..<12 {
                            let karte = try #require(heft.runde(ort)?.karte)
                            let ziel = try lösen(karte, gruppe: gruppe, spiel: spiel)
                            guard karte.wiederholt == (i >= 6), karte.spiel.sprache == fach,
                                  !karte.grund.isEmpty, !karte.tipp.isEmpty else { throw Fehler(karte.vorlage) }
                            if i < 6 { früh.append(karte) } else {
                                let vor = früh[i - 6]
                                guard vor.motiv == karte.motiv, vor.auswahl != karte.auswahl,
                                      vor.richtig != ziel, vor.vorlage != karte.vorlage else {
                                    throw Fehler("Keine zweite Beschreibung bei \(karte.vorlage)")
                                }
                            }
                            for falsch in karte.auswahl.indices where falsch != ziel {
                                var kopie = heft
                                try zug(&kopie, ort, .wählen(falsch))
                                try zug(&kopie, ort, .prüfen)
                                let e = try #require(kopie.runde(ort)?.abgabe)
                                guard !e.passt, e.erklärung.contains(karte.auswahl[falsch].bild.merkmal),
                                      e.erklärung.contains(karte.motiv.merkmal),
                                      e.bericht.contains("kein Hörverständnis") else { throw Fehler(e.bericht) }
                                irrwege += 1
                            }
                            if i < 6 && i.isMultiple(of: 2) { try zug(&heft, ort, .hilfe) }
                            let nummer = i < 6 && !i.isMultiple(of: 2) ? (ziel + 1) % 3 : ziel
                            try zug(&heft, ort, .wählen(nummer))
                            try zug(&heft, ort, .prüfen)
                            guard heft.runde(ort)?.abgabe?.passt == (nummer == ziel) else { throw Fehler(karte.vorlage) }
                            try zug(&heft, ort, .weiter)
                        }
                        #expect(heft.runde(ort)?.fertig == true && heft.einträge.count == 12)
                        runden += 1
                    }
                }
            }
        }
        #expect(runden == 192 && irrwege == 4_608)
    }

    @Test func erklaerungUndTonZurTatsaechlichenSatzsprache() throws {
        let ort = Ort(.bern, 3)
        var h = Bildheft()
        try zug(&h, ort, .starten(0, .satz(.franzoesisch)))
        try zug(&h, ort, .vorlesen)
        let k = try #require(h.runde(ort)?.karte)
        #expect(k.vorlage == "Je ronronne sur tes genoux.")
        #expect(k.sprechtext == k.vorlage && !k.sprechtext.contains("chat"))
        #expect(k.tipp == "Auf Deutsch heisst der Satz so. Ich schnurre auf deinem Schoss.")
        try zug(&h, ort, .wählen(k.richtig))
        try zug(&h, ort, .prüfen)
        let e = try #require(h.einträge.first)
        #expect(e.vorlesen && !e.hilfe && e.bericht.contains("Ton angefordert"))
        #expect(h.runde(ort)?.umfang == 6)
    }

    @Test func gleichlautendeAnfaengeBrauchenEinZweitesMerkmal() throws {
        var doppelt = 0
        var dreifach = 0
        let ort = Ort(.luzern, 2)
        for gruppe in 0..<8 {
            var h = Bildheft()
            for _ in 1...30 {
                try zug(&h, ort, .starten(gruppe, .rätsel))
                for _ in 0..<6 {
                    let k = try #require(h.runde(ort)?.karte)
                    let anfang = k.motiv.wort.split(separator: " ").last?.first
                    let gleich = k.auswahl.filter { $0.bild.wort.split(separator: " ").last?.first == anfang }.count
                    if gleich == 2 { doppelt += 1 }
                    if gleich == 3 { dreifach += 1 }
                    guard k.tipp.hasSuffix(k.motiv.bildhinweis) == (gleich > 1) else { throw Fehler(k.vorlage) }
                    try zug(&h, ort, .auslassen)
                }
                try zug(&h, ort, .schliessen)
            }
        }
        #expect(doppelt == 276 && dreifach == 42)
    }

    @Test func alleSechsAnordnungenDer288SaetzeUndIhreReparatur() throws {
        var geprüft = 0
        for wort in Bildwort.alle {
            for fach in [Reisefach.deutsch, .englisch, .franzoesisch] {
                for erneut in [false, true] {
                    let s = try #require(Bildsatz.finden(wort, fach, erneut: erneut))
                    for a in 0..<3 {
                        for b in 0..<3 where b != a {
                            var r = Satzstreifen(s)
                            let abfolge = [a, b, 3 - a - b]
                            guard r.auswahl != s.teile, r.lesetext == nil, !r.tun(.prüfen),
                                  abfolge.allSatisfy({ r.tun(.anfügen($0)) }), r.tun(.prüfen),
                                  r.fertig == (r.entwurf == s.text), r.meldung != nil, !r.tun(.prüfen)
                            else { throw Fehler(s.text) }
                            if !r.fertig {
                                guard r.lesetext == nil, r.tun(.zurück), r.tun(.anfügen(abfolge[2])),
                                      r.tun(.prüfen), r.offen, r.lesetext == s.text else { throw Fehler("Zweite Hilfe") }
                                while r.tun(.zurück) {}
                                for teil in s.teile {
                                    let index = try #require(r.auswahl.firstIndex(of: teil))
                                    guard r.tun(.anfügen(index)) else { throw Fehler(teil) }
                                }
                                guard r.tun(.prüfen), r.fertig, r.entwurf == s.text else { throw Fehler(s.text) }
                            }
                            let vorher = r.auswahl
                            guard !r.tun(.zurück), r.tun(.erneut), r.auswahl != vorher, r.auswahl != s.teile,
                                  r.versuche == 0, r.entwurf.isEmpty, r.lesetext == nil else { throw Fehler("Neustart") }
                            geprüft += 1
                        }
                    }
                }
            }
        }
        #expect(geprüft == 1_728)
    }

    @Test func unvollstaendigeOderDoppelteSatzwahlBewirktKeinUrteil() throws {
        let bild = try #require(Bildwort.finden("schere"))
        let s = try #require(Bildsatz.finden(bild, .englisch, erneut: true))
        var r = Satzstreifen(s)
        #expect(!r.tun(.anfügen(-1)) && !r.tun(.anfügen(3)))
        #expect(!r.tun(.erneut) && !r.tun(.zurück))
        #expect(r.tun(.anfügen(1)) == true)
        #expect(!r.tun(.anfügen(1)) && !r.tun(.prüfen))
        #expect(r.tun(.vorlage) && r.lesetext == s.text)
        #expect(r.tun(.vorlage) && r.lesetext == nil)
        #expect(r.gelegt == [1] && r.versuche == 0 && r.meldung == nil)
    }

    @Test func welchesMerkmalUnterscheidetDasBildVonDenAnderen() {
        #expect(Set(merkmale.keys) == Set(Bildwort.alle.map(\.id)))
        for (motiv, hinweis) in merkmale {
            let treffer = Bildwort.alle.filter { $0.merkmal.contains(hinweis) }
            #expect(treffer.map(\.id) == [motiv])
        }
    }

    private func sprachen(_ ort: Ort) -> [Reisefach] {
        let erste: Reisefach = ort.kanton == .bern ? .franzoesisch : .englisch
        let zweite: Reisefach = ort.kanton == .bern ? .englisch : .franzoesisch
        return ort.klasse < 3 ? [.deutsch] : ort.klasse < 5 ? [.deutsch, erste] : [.deutsch, erste, zweite]
    }

    private func spiele(_ ort: Ort) -> [Spiel] {
        [.paar, .menge, .reihe, .rätsel] + sprachen(ort).map(Spiel.wort)
    }

    @Test func beispielUndWortFolgenDerKantonalenSprachreihenfolge() {
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                let erwartet = sprachen(Ort(kanton, klasse))
                #expect(Bildwort.sprachen(kanton, klasse) == erwartet)
                for fach in erwartet {
                    for bild in Bildwort.alle {
                        let paar = [bild.name(fach), bild.beispiel(fach)]
                        switch fach {
                        case .deutsch: #expect(paar == [bild.wort, bild.satz])
                        case .englisch: #expect(paar == [bild.englisch, bild.englischSatz])
                        case .franzoesisch: #expect(paar == [bild.französisch, bild.französischSatz])
                        default: Issue.record("Unpassendes Sprachfach")
                        }
                    }
                }
            }
        }
    }

    /// Kleinster Takt mit mindestens zwei vollständigen Blöcken. Auch eine
    /// angefangene dritte Gruppe muss zum selben Takt passen.
    private func nächstesBild(_ k: Karte) throws -> String {
        let reihe = k.folge.map(\.id)
        let periode = [1, 2, 3].first { p in
            reihe.count >= 2 * p && reihe.indices.allSatisfy { reihe[$0] == reihe[$0 % p] }
        }
        guard let periode, periode >= 2, periode == k.takt else { throw Fehler("Takt \(reihe)") }
        let bilder = Set(k.auswahl.map(\.bild.id))
        guard Set(reihe).isSubset(of: bilder) else { throw Fehler("Ablenker \(reihe), \(bilder)") }
        return reihe[reihe.count - periode]
    }

    private func lösen(_ k: Karte, gruppe: Int, spiel: Spiel) throws -> Int {
        guard k.spiel == spiel, k.auswahl.count == 3, Set(k.auswahl.map(\.id)).count == 3,
              k.auswahl.allSatisfy({ $0.bild.gruppe == gruppe }),
              k.folge.allSatisfy({ $0.gruppe == gruppe }),
              !k.tipp.isEmpty, !k.grund.isEmpty, !k.sprechtext.isEmpty
        else { throw Fehler("Unklare Aufgabe \(k.vorlage)") }
        let passt: (Bildheft.Wahl) -> Bool
        switch spiel {
        case .paar:
            passt = { $0.bild.wort == k.vorlage }
        case .menge:
            let zahlen = ["Ein Punkt", "2 Punkte", "3 Punkte", "4 Punkte", "5 Punkte", "6 Punkte"]
            guard let i = zahlen.firstIndex(of: k.vorlage), i + 1 == k.punkte,
                  Set(k.auswahl.map(\.bild.id)).count == 1,
                  k.auswahl.allSatisfy({ (1...6).contains($0.anzahl) }) else {
                throw Fehler("Unklare Menge \(k.vorlage)")
            }
            passt = { $0.anzahl == i + 1 }
        case .reihe:
            let gesucht = try nächstesBild(k)
            passt = { $0.bild.id == gesucht }
        case .wort(let fach):
            guard k.sprechtext == k.vorlage else { throw Fehler("Gesprochenes Wort \(k.vorlage)") }
            switch fach {
            case .deutsch: passt = { $0.bild.wort == k.vorlage }
            case .englisch: passt = { $0.bild.englisch == k.vorlage }
            case .franzoesisch: passt = { $0.bild.französisch == k.vorlage }
            default: throw Fehler("Sprachfach \(fach)")
            }
        case .satz(let fach):
            let treffer = Bildwort.alle.filter { Bildsatz.finden($0, fach, erneut: k.wiederholt)?.text == k.vorlage }
            guard treffer.count == 1, let bild = treffer.first, k.sprechtext == k.vorlage else {
                throw Fehler("Uneindeutige Satzvorlage \(k.vorlage)")
            }
            passt = { $0.bild == bild }
        case .rätsel:
            let treffer = merkmale.filter { k.vorlage.contains($0.value) }
            guard treffer.count == 1, let id = treffer.first?.key else { throw Fehler(k.vorlage) }
            passt = { $0.bild.id == id }
        }
        let treffer = k.auswahl.indices.filter { passt(k.auswahl[$0]) }
        guard treffer.count == 1, let index = treffer.first, k.richtig == index else {
            throw Fehler("Abweichender Schlüssel \(k.vorlage), \(treffer)")
        }
        if spiel != .menge {
            guard k.auswahl.allSatisfy({ $0.anzahl == 1 }), k.auswahl[index].bild == k.motiv else {
                throw Fehler("Unpassendes Bild \(k.vorlage)")
            }
        }
        return index
    }

    private func zug(_ h: inout Bildheft, _ ort: Ort, _ z: Bildheft.Zug) throws {
        let n = h.revision
        guard h.anwenden(z, revision: n, ort: ort, zeit: Int64(n + 1)) else { throw Fehler("Zug \(z)") }
    }

    @Test func alleSpieleMitBeidenFalschenWahlenUndGeaenderterNachrunde() throws {
        var runden = 0
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                let ort = Ort(kanton, klasse)
                for spiel in spiele(ort) {
                    for gruppe in 0..<8 {
                        var heft = Bildheft()
                        try zug(&heft, ort, .starten(gruppe, spiel))
                        var vorher = [Karte]()
                        for i in 0..<12 {
                            guard let k = heft.runde(ort)?.karte, k.wiederholt == (i >= 6) else {
                                throw Fehler("Fehlende Karte \(i) in \(spiel)")
                            }
                            let zahl = try lösen(k, gruppe: gruppe, spiel: spiel)
                            if i < 6 {
                                vorher.append(k)
                                for falsch in k.auswahl.indices where falsch != zahl {
                                    var variante = heft
                                    try zug(&variante, ort, .wählen(falsch))
                                    try zug(&variante, ort, .prüfen)
                                    guard variante.runde(ort)?.abgabe?.passt == false else {
                                        throw Fehler("Falsches Bild akzeptiert \(k.vorlage)")
                                    }
                                }
                            } else {
                                let alt = vorher[i - 6]
                                guard alt.motiv.id == k.motiv.id, alt.auswahl != k.auswahl,
                                      alt.richtig != zahl, alt.punkte == k.punkte else {
                                    throw Fehler("Keine passende Wiederholung \(k.vorlage)")
                                }
                            }
                            try zug(&heft, ort, .wählen(i < 6 ? (zahl + 1) % 3 : zahl))
                            try zug(&heft, ort, .prüfen)
                            guard heft.runde(ort)?.abgabe?.passt == (i >= 6) else {
                                throw Fehler("Abweichende Rückmeldung \(k.vorlage)")
                            }
                            try zug(&heft, ort, .weiter)
                        }
                        guard Set(vorher.map(\.motiv.id)).count == 6, heft.runde(ort)?.umfang == 12 else {
                            throw Fehler("Unvollständige Gruppe \(gruppe)")
                        }
                        runden += 1
                    }
                }
            }
        }
        #expect(runden == 576)
    }

    @Test func wederErstePositionNochAnzahlOderTaktSindFest() throws {
        let ort = Ort(.luzern, 6)
        var runden = 0
        for gruppe in 0..<8 {
            for spiel in spiele(ort) {
                var heft = Bildheft()
                var positionen = Set<[Int]>()
                var start = Set<Int>()
                var mengen = Set<Int>()
                var jeMotiv = [String: Set<Int>]()
                var andereBilder = [String: Set<String>]()
                var lücken = [Int: Set<Int>]()
                for _ in 1...30 {
                    try zug(&heft, ort, .starten(gruppe, spiel))
                    var antworten = [Int]()
                    for i in 0..<6 {
                        guard let k = heft.runde(ort)?.karte else { throw Fehler("Karte \(i)") }
                        let zahl = try lösen(k, gruppe: gruppe, spiel: spiel)
                        antworten.append(zahl)
                        if i == 0 {
                            start.insert(zahl)
                            if spiel == .menge { mengen.insert(k.punkte) }
                        }
                        if spiel == .menge {
                            let motiv = k.auswahl[zahl].bild.id
                            jeMotiv[motiv, default: []].insert(k.punkte)
                        } else {
                            for j in k.auswahl.indices where j != zahl {
                                andereBilder[k.motiv.id, default: []].insert(k.auswahl[j].bild.id)
                            }
                        }
                        if spiel == .reihe {
                            lücken[k.takt, default: []].insert(k.folge.count % k.takt)
                        }
                        try zug(&heft, ort, .wählen(zahl))
                        try zug(&heft, ort, .prüfen)
                        try zug(&heft, ort, .weiter)
                    }
                    positionen.insert(antworten)
                    try zug(&heft, ort, .schliessen)
                    runden += 1
                }
                guard start == [0, 1, 2], positionen.count >= 4 else {
                    throw Fehler("Positionen \(gruppe), \(spiel), Anfang \(start), Folgen \(positionen.count)")
                }
                let bildIDs = Set(Bildwort.alle.filter { $0.gruppe == gruppe }.map(\.id))
                if spiel == .menge {
                    #expect(mengen == Set(1...6))
                    #expect(Set(jeMotiv.keys) == bildIDs)
                    for motiv in bildIDs { #expect(jeMotiv[motiv] == Set(1...6)) }
                } else {
                    #expect(Set(andereBilder.keys) == bildIDs)
                    for motiv in bildIDs {
                        #expect(andereBilder[motiv] == bildIDs.subtracting([motiv]))
                    }
                }
                if spiel == .reihe {
                    #expect(lücken[2] == [0, 1])
                    #expect(lücken[3] == [0, 1, 2])
                }
            }
        }
        #expect(runden == 1_680)
    }
}
