import Foundation
import Testing
@testable import TaskEngine

struct AusflugTests {
    private func haltepunkte(_ kanton: Reisekanton = .luzern) throws -> [(Int, Ausflug.Fahrt, Int, Reiseprobe)] {
        var liste = [(Int, Ausflug.Fahrt, Int, Reiseprobe)]()
        for klasse in 1...6 {
            for weg in Ausflug.Weg.allCases {
                var heft = Lernreise()
                heft.anwenden(.profil(kanton, klasse), zeit: t)
                try setze(&heft, .fahren(weg))
                for i in 0..<3 {
                    try setze(&heft, .wählen(2))
                    try setze(&heft, .prüfen)
                    let f = try #require(heft.album.offen(kanton, klasse)?.fahrt)
                    let p = try #require(Reiseprobe.für(f, klasse: klasse, halt: i))
                    liste.append((klasse, f, i, p))
                    try setze(&heft, .weiter)
                }
            }
        }
        return liste
    }

    @Test func ansagenNurZumSichtbarenStandAnAllenHalten() throws {
        for k in 1...6 {
            for weg in Ausflug.Weg.allCases {
                var heft = Lernreise()
                heft.anwenden(.profil(.bern, k), zeit: t)
                try setze(&heft, .fahren(weg))
                for i in 0..<3 {
                    let f = try #require(heft.album.offen(.bern, k)?.fahrt)
                    let h = try #require(f.halt)
                    #expect(h.ansage(.frage) == Lernansage.fahrplan(h.aufgabe.ort + ". " + h.aufgabe.frage))
                    #expect(h.ansage(.ergebnis) == nil && h.ansage(.tipp) == nil)
                    #expect(Reiseprobe.für(f, klasse: k, halt: i) == nil)
                    #expect(Reiseprobe.hilfe(f, klasse: k) == nil)
                    for (j, zeile) in h.zeilen.enumerated() {
                        #expect(h.ansage(.zeile(j)) == Lernansage.fahrplan(zeile))
                    }
                    for (j, option) in h.aufgabe.antworten.enumerated() {
                        #expect(h.ansage(.antwort(j)) == Lernansage.fahrplan("Antwort \(j + 1). " + option))
                    }
                    try setze(&heft, .tipp)
                    try setze(&heft, .wählen(0))
                    let vor = try #require(heft.album.offen(.bern, k)?.fahrt)
                    #expect(vor.halt?.ansage(.tipp) == Lernansage.fahrplan("Tipp. " + h.aufgabe.tipp))
                    #expect(vor.halt?.ansage(.ergebnis) == nil)
                    #expect(Reiseprobe.hilfe(vor, klasse: k) != nil)
                    #expect(Reiseprobe.für(vor, klasse: k, halt: i) == nil)
                    try setze(&heft, .prüfen)
                    let nach = try #require(heft.album.offen(.bern, k)?.fahrt?.halt)
                    let ton = try #require(nach.ansage(.ergebnis))
                    #expect(ton.contains(Lernansage.fahrplan(h.aufgabe.erklärung)))
                    #expect(!ton.contains(":"))
                    try setze(&heft, .weiter)
                }
            }
        }
    }

    @Test func einzelfragenSperrenFremdeNummernUndKlassen() throws {
        for (klasse, f, i, _) in try haltepunkte() {
            let h = try #require(f.halt)
            for zahl in [Int.min, -1, h.zeilen.count + 3, Int.max] {
                #expect(h.ansage(.zeile(zahl)) == nil && h.ansage(.antwort(zahl)) == nil)
                #expect(Reiseprobe.für(f, klasse: klasse, halt: zahl) == nil)
            }
            #expect(h.ansage(.tipp) == nil && h.ansage(.antwort(3)) == nil)
            for falsch in 0...7 where falsch != klasse {
                #expect(Reiseprobe.hilfe(f, klasse: falsch) == nil)
                #expect(Reiseprobe.für(f, klasse: falsch, halt: i) == nil)
            }
        }
    }

    @Test func zweiteSituationenInBeidenKantonen() throws {
        let soll = [
            "5 Kinder", "Die Blume", "Ring", "4 Enten", "Der Schwan", "Laut",
            "4 Plätze", "12", "16 Koffer", "7 Kinder", "5", "15 Personen",
            "07:40", "25 Minuten", "12:05", "10:35", "35 Minuten", "09:13",
            "Ahorn", "09:40", "50 Minuten", "Grün", "14:00", "65 Minuten",
            "17:02", "17:24", "10 Minuten", "12:03", "12:11", "8 Minuten",
            "17:28", "6 Minuten", "Rot um 3 Minuten", "15:35", "3 Minuten", "Stern um 2 Minuten"
        ]
        for ort in Reisekanton.allCases {
            let liste = try haltepunkte(ort)
            try #require(liste.count == soll.count)
            #expect(Set(liste.map { $0.3.frage }).count == 36)
            for (nr, eintrag) in liste.enumerated() {
                var p = eintrag.3
                #expect(eintrag.1.halt?.aufgabe.frage != p.frage)
                #expect(p.antworten.count == 3 && Set(p.antworten).count == 3)
                let ziel = try #require(p.antworten.firstIndex(of: soll[nr]))
                #expect(p.wahl == nil && p.erklärung == nil && p.hinweis == nil)
                p.ausführen(.wählen(ziel))
                #expect(p.erklärung == nil && p.hinweis == nil)
                p.ausführen(.prüfen)
                #expect(p.fertig && p.erklärung?.hasPrefix("Deine Wahl passt.") == true)
                #expect(!p.lesetext.contains(":"))
            }
        }
    }

    @Test func jederFehlversuchBekommtEineEigeneHilfeUndJedeZweiteWahlEinEnde() throws {
        var hilfen = 0, versuche = 0
        for (_, _, _, basis) in try haltepunkte() {
            var tipps = Set<String>()
            for erste in 0..<3 {
                var p = basis
                let davor = p.lesetext
                p.ausführen(.wählen(erste))
                p.ausführen(.prüfen)
                if p.fertig { continue }
                let tipp = try #require(p.hinweis)
                #expect(!tipp.isEmpty && !davor.contains(Lernansage.fahrplan(tipp)))
                #expect(p.lesetext.contains(Lernansage.fahrplan(tipp)) && p.erklärung == nil && p.wahl == nil)
                #expect(tipps.insert(tipp).inserted)
                hilfen += 1
                var passend = 0
                for zweite in 0..<3 {
                    var weiter = p
                    weiter.ausführen(.wählen(zweite))
                    let zwischen = weiter.lesetext
                    weiter.ausführen(.prüfen)
                    let ende = try #require(weiter.erklärung)
                    #expect(weiter.ersterVersuch == erste && weiter.wahl == zweite && weiter.hinweis == nil)
                    #expect(weiter.fertig && !zwischen.contains(Lernansage.fahrplan(ende)))
                    #expect(weiter.lesetext.hasSuffix(Lernansage.fahrplan(ende)))
                    if ende.hasPrefix("Deine Wahl passt.") { passend += 1 }
                    versuche += 1
                }
                #expect(passend == 1)
            }
            #expect(tipps.count == 2)
        }
        #expect(hilfen == 72 && versuche == 216)
    }

    @Test func reiseprobeDoppeltePruefungUndNeustart() throws {
        for (_, _, _, basis) in try haltepunkte() {
            var p = basis
            for a in [Reiseprobe.Aktion.prüfen, .neu, .wählen(-1), .wählen(3)] {
                let ok = p.ausführen(a)
                #expect(!ok && p.lesetext == basis.lesetext)
            }
            p.ausführen(.wählen(0))
            p.ausführen(.prüfen)
            let erneut = p.ausführen(.prüfen)
            #expect(!erneut)
            if !p.fertig { p.ausführen(.wählen(2)); p.ausführen(.prüfen) }
            let wechsel = p.ausführen(.wählen(1))
            #expect(p.fertig && !wechsel)
            p.ausführen(.neu)
            #expect(!p.fertig && p.wahl == nil && p.ersterVersuch == nil && p.lesetext == basis.lesetext)
        }
    }

    @Test func bildmengenAnAllenZwoelfJungenHalten() throws {
        let alt = [3,3,4,4,3,3,8,3,13,9,3,13]
        let neu = [5,3,5,6,3,4,10,3,16,12,3,15]
        for (i, eintrag) in try haltepunkte().prefix(12).enumerated() {
            let basis = try #require(Reiseprobe.hilfe(eintrag.1, klasse: eintrag.0))
            #expect(basis.anzahl == alt[i] && eintrag.3.material.anzahl == neu[i])
            for var bild in [basis, eintrag.3.material] {
                #expect(bild.zeiten.isEmpty)
                for punkt in 0..<bild.anzahl { bild.markieren(punkt) }
                bild.markieren(-1)
                bild.markieren(bild.anzahl)
                #expect(bild.markiert == Set(0..<bild.anzahl))
                bild.markieren(0)
                #expect(!bild.markiert.contains(0))
                let sprung = bild.gehen(5)
                #expect(!sprung)
                bild.leeren()
                #expect(bild.markiert.isEmpty)
            }
        }
    }

    @Test func alleTeilmengenDerSechsWegnahmebilderMitAnsageUndRuecknahme() throws {
        var bilder = 0, mengen = 0
        func prüfen(_ start: Reisematerial, _ n: Int, _ name: String, _ gruppe: String,
                    _ weg: String, _ da: String, _ auftrag: String) throws {
            let anleitung = auftrag + " Tippe noch einmal, um das rückgängig zu machen."
            try #require(start.wegnahme && start.anzahl == n && start.markiert.isEmpty)
            #expect(start.gruppen.map(\.name) == [gruppe])
            #expect(start.bildanleitung == anleitung)
            var ungültig = start
            for i in [Int.min, -1, n, Int.max] {
                ungültig.markieren(i)
                #expect(ungültig.bildname(i) == nil && ungültig == start)
            }
            bilder += 1
            for maske in 0..<(1 << n) {
                let wahl = (0..<n).filter { maske & (1 << $0) != 0 }
                let rest = (0..<n).filter { !wahl.contains($0) }
                var bild = start
                for i in wahl.reversed() { bild.markieren(i) }
                #expect(bild.markiert == Set(wahl))
                #expect(bild.bildstand == "\(wahl.count) \(weg) · \(rest.count) \(da)")
                let namen = (0..<n).map { "\(name) \($0 + 1), \(wahl.contains($0) ? weg : da)" }
                let gehört = (0..<n).compactMap { bild.bildname($0) }
                #expect(gehört == namen)
                let fort = wahl.count == 1 ? "ist 1 \(name)" : "sind \(wahl.count) \(gruppe)"
                let hier = rest.count == 1 ? "1 \(name) ist" : "\(rest.count) \(gruppe) sind"
                let ton = "Am Anfang sind \(n) \(gruppe) \(da). " +
                    "In deinem Bild \(fort) \(weg). \(hier) \(da). " + anleitung
                #expect(bild.bildansage == ton)
                var leer = bild
                leer.leeren()
                #expect(leer == start)
                for i in wahl { bild.markieren(i) }
                #expect(bild == start)
                mengen += 1
            }
        }
        for (klasse, f, halt, probe) in try haltepunkte() where halt == 0 && klasse <= 2 {
            let alt = try #require(Reiseprobe.hilfe(f, klasse: klasse))
            let neu = probe.material
            switch (klasse, f.weg) {
            case (1, .schiff):
                try prüfen(alt, 4, "Möwe", "Möwen", "weggeflogen", "auf dem Steg",
                           "Tippe auf jede Möwe, die wegfliegt.")
                try prüfen(neu, 6, "Ente", "Enten", "weggeschwommen", "am Steg",
                           "Tippe auf jede Ente, die wegschwimmt.")
            case (2, .zug):
                let auftrag = "Tippe für jede Person, die sich setzt, auf einen freien Platz."
                try prüfen(alt, 8, "Platz", "Plätze", "besetzt", "frei", auftrag)
                try prüfen(neu, 10, "Platz", "Plätze", "besetzt", "frei", auftrag)
            case (2, .schiff):
                let auftrag = "Tippe auf jedes Kind, das an Bord geht."
                try prüfen(alt, 9, "Kind", "Kinder", "an Bord", "am Steg", auftrag)
                try prüfen(neu, 12, "Kind", "Kinder", "an Bord", "am Ufer", auftrag)
            default: continue
            }
        }
        #expect(bilder == 6 && mengen == 5_968)
    }

    @Test func keineWegnahmeBeiDenUebrigenBildernUndUhren() throws {
        var bilder = 0, uhren = 0
        for (klasse, f, halt, probe) in try haltepunkte() {
            if halt == 0 && (klasse == 2 || (klasse == 1 && f.weg == .schiff)) { continue }
            let alt = try #require(Reiseprobe.hilfe(f, klasse: klasse))
            for var bild in [alt, probe.material] {
                #expect(!bild.wegnahme && bild.bildname(0) == nil)
                if klasse >= 3 {
                    #expect(bild.bildanleitung.isEmpty && bild.bildstand.isEmpty && bild.bildansage.isEmpty)
                    uhren += 1
                    continue
                }
                let anleitung = "Tippe auf die Bilder. Ein zweites Tippen nimmt das Häkchen weg."
                let reihe = bild.gruppen.map { $0.zahl == 1 ? $0.name : "\($0.name). \($0.zahl)" }
                let anfang = anleitung + " " + reihe.joined(separator: ". ")
                #expect(bild.bildanleitung == anleitung && bild.bildstand == "Markiert · 0")
                #expect(bild.bildansage == anfang + ". Markiert sind 0.")
                for i in 0..<bild.anzahl {
                    bild.markieren(i)
                    #expect(bild.bildname(i) == nil)
                    #expect(bild.bildstand == "Markiert · \(i + 1)")
                    #expect(bild.bildansage == anfang + ". Markiert sind \(i + 1).")
                }
                bilder += 1
            }
        }
        #expect(bilder == 18 && uhren == 48)
    }

    @Test func zeitwerkzeugNurMitUhrenAusDerFrage() throws {
        var zähler = 0
        for (k, f, _, p) in try haltepunkte() where k >= 3 {
            let alt = try #require(Reiseprobe.hilfe(f, klasse: k))
            let h = try #require(f.halt)
            for (uhr, frage) in [(alt, h.aufgabe.frage), (p.material, p.frage)] {
                #expect(uhr.anzahl == 0 && !uhr.zeiten.isEmpty)
                #expect(uhr.zeiten.first == uhr.start)
                let soll = (0..<1440).filter { frage.contains(Reisematerial.uhr($0)) }
                #expect(soll == uhr.zeiten.sorted())
                var blatt = uhr
                for minute in uhr.zeiten {
                    blatt.beginnen(minute)
                    blatt.gehen(60)
                    blatt.gehen(-10)
                    blatt.gehen(5)
                    blatt.gehen(-1)
                    #expect(blatt.jetzt == minute + 54)
                    blatt.zurück()
                    #expect(blatt.jetzt == minute + 55)
                    blatt.leeren()
                    #expect(blatt == uhr)
                }
                zähler += 1
            }
        }
        #expect(zähler == 48)
    }

    @Test func keinUeberlaufOderStillerTageswechsel() throws {
        let eintrag = try #require(try haltepunkte().last)
        var uhr = eintrag.3.material
        for z in [Int.min, -2, 0, 2, Int.max] {
            let möglich = uhr.gehen(z)
            #expect(!möglich && uhr.jetzt == uhr.start)
        }
        for _ in 0..<25 { uhr.gehen(-60) }
        #expect((0..<60).contains(uhr.jetzt))
        uhr.leeren()
        for _ in 0..<25 { uhr.gehen(60) }
        #expect((1380..<1440).contains(uhr.jetzt))
        uhr.leeren()
        for _ in 0..<61 { uhr.gehen(1); uhr.gehen(-1) }
        #expect(uhr.schritte.count == 120 && uhr.jetzt == uhr.start)
        let fremd = uhr.beginnen(0)
        #expect(!fremd && uhr.schritte.count == 120)
        #expect(Reisematerial.uhr(0) == "00:00" && Reisematerial.uhr(1439) == "23:59")
        #expect(Reisematerial.uhr(-1).isEmpty && Reisematerial.uhr(1440).isEmpty)
    }

    @Test func karteNenntBeideWegeUndJeweilsDenWirklichenStand() throws {
        for erster in Ausflug.Weg.allCases {
            var heft = Lernreise()
            let anderer: Ausflug.Weg = erster == .zug ? .schiff : .zug
            try setze(&heft, .fahren(erster))
            try setze(&heft, .wählen(0))
            try setze(&heft, .zurKarte)
            let a = try #require(heft.album.offen(heft.kanton, heft.stufe))
            #expect(a.kartenansage.hasPrefix("Weiter mit dem " + erster.name))
            #expect(a.kartenansage.contains("Deine Wahl kannst du ändern oder prüfen"))
            try setze(&heft, .fahren(anderer))
            try setze(&heft, .wählen(1))
            try setze(&heft, .prüfen)
            try setze(&heft, .zurKarte)
            let b = try #require(heft.album.offen(heft.kanton, heft.stufe))
            #expect(b.kartenansage.contains("Die Erklärung ist offen.") && !b.kartenansage.contains("starte"))
            try setze(&heft, .fahren(anderer))
            try setze(&heft, .weiter)
            for _ in 0..<2 {
                try setze(&heft, .wählen(0))
                try setze(&heft, .prüfen)
                try setze(&heft, .weiter)
            }
            let c = try #require(heft.album.offen(heft.kanton, heft.stufe))
            #expect(c.kartenansage.contains("Weiter mit dem " + erster.name))
            #expect(!c.kartenansage.contains("Weiter mit dem " + anderer.name))
            #expect(c.kartenansage.contains("schon angekommen"))
        }
    }

    @Test func alleOrtsansagenUndFreiwilligeAufgabeImAlbum() throws {
        for ort in Reisekanton.allCases {
            for weg in Ausflug.Weg.allCases {
                var h = Lernreise()
                h.anwenden(.profil(ort, 3), zeit: t)
                try fertig(&h, weg, tipp: false, falsch: true)
                try setze(&h, .vormerken(weg))
                let karte = try #require(h.album.offen(ort, 3))
                for ortswahl in Ausflug.Ort.allCases {
                    #expect(karte.kartenansage.contains(ortswahl.name))
                    var k = h
                    try setze(&k, .ort(ortswahl))
                    let seite = try #require(k.album.offen(ort, 3))
                    #expect(seite.kartenansage.contains(seite.seitentitel))
                    #expect(seite.kartenansage.contains("Seite ins Reisebuch eintragen"))
                    try setze(&k, .eintragen)
                    let vorher = k
                    let buch = try #require(k.album.seiten(ort, 3).first?.buchfahrt)
                    for i in 0..<3 {
                        var p = try #require(Reiseprobe.für(buch, klasse: 3, halt: i))
                        p.ausführen(.wählen(0))
                        p.ausführen(.prüfen)
                        #expect(k == vorher && !k.bericht().contains(p.frage))
                    }
                }
            }
        }
    }

    private let t: Int64 = 1_800_000_000

    private func aktion(_ h: Lernreise, _ s: Ausflug.Schritt) -> Lernreise.Aktion {
        .ausflugV1(h.kanton, h.stufe, h.album.revision, s)
    }

    private func setze(_ h: inout Lernreise, _ s: Ausflug.Schritt) throws {
        let a = aktion(h, s)
        let ok = h.anwenden(a, zeit: t)
        try #require(ok, "\(s)")
    }

    private func ablehnen(_ h: inout Lernreise, _ s: Ausflug.Schritt) {
        let vorher = h
        let a = aktion(h, s)
        let ok = h.anwenden(a, zeit: t)
        #expect(!ok && h == vorher, "\(s)")
    }

    private func fertig(_ h: inout Lernreise, _ weg: Ausflug.Weg, tipp: Bool, falsch: Bool) throws {
        try setze(&h, .fahren(weg))
        for _ in 0..<3 {
            let halt = try #require(h.album.offen(h.kanton, h.stufe)?.fahrt?.halt)
            if tipp { try setze(&h, .tipp) }
            try setze(&h, .wählen((halt.aufgabe.richtig + (falsch ? 1 : 0)) % 3))
            try setze(&h, .prüfen)
            try setze(&h, .weiter)
        }
    }

    @Test func alleFahrplaeneMitNachgerechnetenZielenUndZweiFehlerwegen() throws {
        let lösungen = [
            ["3 Kinder", "Hasenwagen", "Rot"], ["3 Möwen", "Der Mond", "Lang"],
            ["3 Plätze", "Gleis 8", "13 Koffer"], ["5 Kinder", "Boje 3", "13 Kinder"],
            ["08:35", "20 Minuten", "09:10"], ["09:20", "25 Minuten", "10:05"],
            ["Fuchs", "10:50", "59 Minuten"], ["Welle", "13:00", "66 Minuten"],
            ["15:23", "15:42", "12 Minuten"], ["14:12", "14:29", "4 Minuten"],
            ["15:55", "5 Minuten", "Blitz um 5 Minuten"], ["15:02", "1 Minute", "Schwan um 3 Minuten"]
        ]
        var fragen = Set<String>()
        for (i, antworten) in lösungen.enumerated() {
            let weg: Ausflug.Weg = i.isMultiple(of: 2) ? .zug : .schiff
            let karten = Fahrplan.karten(weg, klasse: i / 2 + 1)
            try #require(karten.count == 3)
            #expect(karten.last?.ort == "Luzern")
            for (j, k) in karten.enumerated() {
                fragen.insert(k.frage)
                try #require(k.antworten.count == 3 && k.fehler.count == 3 && k.antworten.indices.contains(k.richtig))
                #expect(k.antworten[k.richtig] == antworten[j])
                #expect(Set(k.antworten).count == 3 && Set(k.fehler).count == 3)
                #expect(k.fehler[k.richtig].isEmpty && !k.tipp.isEmpty && !k.erklärung.isEmpty)
            }
        }
        let zug = Fahrplan.karten(.zug, klasse: 2)
        let schiff = Fahrplan.karten(.schiff, klasse: 2)
        #expect(zug[0].fehler[0].contains("Jedes Kind besetzt aber einen der 8 freien Plätze"))
        #expect(zug[1].fehler[2].contains("Zwischen 6 und 10 liegt noch eine gerade Zahl"))
        #expect(schiff[0].fehler[2].contains("Die Gruppe am Steg wird aber kleiner"))
        #expect(schiff[2].fehler[0].contains("Unten winken aber 5 Kinder"))
        #expect(fragen.count == 36)
        #expect(Fahrplan.karten(.zug, klasse: 0).isEmpty)
        #expect(Fahrplan.karten(.schiff, klasse: 7).isEmpty)
    }

    @Test func gleicheOrtswahlInZwoelfProfilenAuchMitTippsUndFehlversuchen() throws {
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for weg in Ausflug.Weg.allCases {
                    for hilfe in [false, true] {
                        for fehler in [false, true] {
                            var h = Lernreise()
                            h.anwenden(.profil(kanton, klasse), zeit: t)
                            try fertig(&h, weg, tipp: hilfe, falsch: fehler)
                            try setze(&h, .vormerken(weg))
                            let a = try #require(h.album.offen(kanton, klasse))
                            #expect(a.angekommen && a.ortswahl == [.brücke, .see, .turm])
                            #expect(a.buchfahrt?.halte.allSatisfy { $0.hilfe == hilfe && $0.bestätigt } == true)
                            for ort in Ausflug.Ort.allCases {
                                var mitZiel = h
                                try setze(&mitZiel, .ort(ort))
                                try setze(&mitZiel, .eintragen)
                                let s = try #require(mitZiel.album.seiten(kanton, klasse).first)
                                #expect(s.vorgemerkt == weg && s.ort == ort && s.ortswahl.isEmpty)
                                #expect(mitZiel.weiterlernen.isEmpty && mitZiel.verlauf.isEmpty)
                                #expect(mitZiel.bericht().contains(s.seitentitel))
                            }
                        }
                    }
                }
            }
        }
    }

    @Test func alleAntwortenErstNachAbgabeMitPassenderErklaerung() throws {
        for klasse in 1...6 {
            for weg in Ausflug.Weg.allCases {
                var h = Lernreise()
                h.anwenden(.profil(.luzern, klasse), zeit: t)
                try setze(&h, .fahren(weg))
                for k in Fahrplan.karten(weg, klasse: klasse) {
                    for i in 0..<3 {
                        var kopie = h
                        try setze(&kopie, .wählen(i))
                        let vor = try #require(kopie.album.offen(.luzern, klasse)?.fahrt?.halt)
                        #expect(vor.rückmeldung == nil && !vor.lesetext.contains(k.erklärung))
                        #expect(!vor.lesetext.contains(k.tipp))
                        try setze(&kopie, .tipp)
                        try setze(&kopie, .prüfen)
                        let nach = try #require(kopie.album.offen(.luzern, klasse)?.fahrt?.halt)
                        let erwartung = (i == k.richtig ? "Deine Wahl passt." : k.fehler[i]) + " " + k.erklärung
                        #expect(nach.rückmeldung == erwartung && !nach.lesetext.contains(":"))
                        let gehört = nach.lesetext.replacingOccurrences(of: " Uhr ", with: ":")
                        #expect(gehört.contains(k.tipp) && gehört.hasSuffix(erwartung))
                        #expect(kopie.bericht().contains(erwartung))
                        ablehnen(&kopie, .wählen((i + 1) % 3))
                        ablehnen(&kopie, .prüfen)
                    }
                    try setze(&h, .wählen(0))
                    try setze(&h, .prüfen)
                    try setze(&h, .weiter)
                }
            }
        }
    }

    @Test func ersteOderZweiteFahrtBewusstWaehlenOhneHeimlicheUebernahme() throws {
        for erster in Ausflug.Weg.allCases {
            let zweiter: Ausflug.Weg = erster == .zug ? .schiff : .zug
            var h = Lernreise()
            try fertig(&h, erster, tipp: true, falsch: true)
            try setze(&h, .vormerken(erster))
            try setze(&h, .ort(.turm))
            #expect(!h.bericht().contains("Wasserturm"))
            try fertig(&h, zweiter, tipp: false, falsch: false)
            let a = try #require(h.album.offen(.luzern, 1))
            #expect(a.fahrten.count == 2 && a.vorgemerkt == nil && a.ort == nil)
            for weg in [erster, zweiter] {
                var b = h
                try setze(&b, .vormerken(weg))
                try setze(&b, .ort(.see))
                try setze(&b, .eintragen)
                let seite = try #require(b.album.seiten(.luzern, 1).first)
                #expect(seite.seitentitel == "Mit dem " + weg.name + " nach Luzern · Seeufer")
                #expect(seite.buchfahrt?.halte.first?.hilfe == (weg == erster))
                #expect(seite.eintrag == t && b.album.offen(.luzern, 1) == nil)
                ablehnen(&b, .eintragen)
                ablehnen(&b, .ort(.turm))
            }
        }
    }

    @Test func kartenwechselBewahrtZweiAngefangeneWegeUndSperrtFremdeSchritte() throws {
        var h = Lernreise()
        let start = aktion(h, .fahren(.zug))
        let leer = h.bericht()
        for s: Ausflug.Schritt in [.tipp, .prüfen, .ort(.see), .eintragen, .vormerken(.zug)] { ablehnen(&h, s) }
        try setze(&h, .fahren(.zug))
        for s: Ausflug.Schritt in [.fahren(.schiff), .prüfen, .weiter, .wählen(-1), .wählen(3)] { ablehnen(&h, s) }
        try setze(&h, .tipp)
        try setze(&h, .wählen(2))
        let alt = try #require(h.album.offen(.luzern, 1)?.fahrt)
        #expect(h.bericht() == leer)
        try setze(&h, .zurKarte)
        try fertig(&h, .schiff, tipp: false, falsch: false)
        ablehnen(&h, .vormerken(.schiff))
        #expect(h.anwenden(start, zeit: t) == false)
        let n = h.album.revision
        for aktion in [Lernreise.Aktion.ausflugV1(.bern, 1, n, .fahren(.zug)),
                       .ausflugV1(.luzern, 2, n, .fahren(.zug))] {
            #expect(h.anwenden(aktion, zeit: t) == false)
        }
        try setze(&h, .fahren(.zug))
        #expect(h.album.offen(.luzern, 1)?.fahrt == alt)
        try setze(&h, .prüfen)
        try setze(&h, .zurKarte)
        try setze(&h, .fahren(.zug))
        #expect(h.album.offen(.luzern, 1)?.fahrt?.halt?.bestätigt == true)
    }

    @Test func nachSiebenTagenUndNeustartDieselbeSeiteGetrenntVonAnderenProfilen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        let hase = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        var h = Lernreise()
        try fertig(&h, .zug, tipp: true, falsch: true)
        try fertig(&h, .schiff, tipp: false, falsch: false)
        try setze(&h, .vormerken(.zug))
        try setze(&h, .ort(.brücke))
        try setze(&h, .eintragen)
        let original = try #require(h.album.seiten(.luzern, 1).first)
        try setze(&h, .fahren(.schiff))
        try setze(&h, .wählen(1))
        #expect(h.weiterlernen.first?.weg == .ausflug(2))
        let später = t + 7 * 86_400
        try #require(h.anwenden(.profil(.bern, 1), zeit: später) == true)
        #expect(h.weiterlernen.isEmpty && h.album.seiten(.bern, 1).isEmpty)
        let beginn = aktion(h, .fahren(.zug))
        try #require(h.anwenden(beginn, zeit: später) == true)
        #expect(h.weiterlernen.first?.weg == .ausflug(3))
        try #require(h.anwenden(.profil(.luzern, 2), zeit: später) == true)
        #expect(h.weiterlernen.isEmpty && h.album.seiten(.luzern, 2).isEmpty)
        try #require(h.anwenden(.profil(.luzern, 1), zeit: später) == true)
        var neu = Lernreise()
        for s in h.schritte {
            let alt = neu
            try #require(neu.anwenden(s.aktion, zeit: s.zeit) == true)
            try ort.speichern(neu, nach: alt)
            #expect(try ort.laden() == neu)
        }
        let wieder = try ort.laden()
        #expect(wieder.album.seiten(.luzern, 1) == [original])
        #expect(wieder.weiterlernen.map(\.weg) == [.ausflug(2)])
        #expect(wieder.album.offen(.luzern, 1)?.fahrt?.halt?.wahl == 1)
        #expect(wieder.album.offen(.bern, 1)?.fahrt?.halt?.wahl == nil)
        #expect(try hase.laden() == Lernreise())
        try ort.löschen(wieder)
        #expect(try ort.laden() == Lernreise())
    }

    @Test func offeneKarteUndPlaettchenBleibenUngestoert() throws {
        var h = Lernreise()
        try #require(h.anwenden(.klassenmathe, zeit: t) == true)
        ablehnen(&h, .fahren(.schiff))
        try #require(h.anwenden(.beenden, zeit: t) == true)
        try #require(h.anwenden(.legewegV1(.öffnen(.start)), zeit: t) == true)
        ablehnen(&h, .fahren(.zug))
        try #require(h.anwenden(.legewegV1(.schliessen), zeit: t) == true)
        try setze(&h, .fahren(.zug))
        let vorher = h.album
        try #require(h.anwenden(.fortsetzen(1), zeit: t) == true)
        ablehnen(&h, .tipp)
        #expect(h.album == vorher)
    }

    @Test func offeneWahlZeigtNurDieEigeneAntwortUndSchuetztDasMaterial() throws {
        for kanton in [Reisekanton.luzern, .bern] {
            for klasse in 1...6 {
                for weg in Ausflug.Weg.allCases {
                    var h = Lernreise()
                    h.anwenden(.profil(kanton, klasse), zeit: t)
                    try setze(&h, .fahren(weg))
                    for i in 0..<3 {
                        let f = try #require(h.album.offen(kanton, klasse)?.fahrt)
                        #expect(f.halt?.offeneWahl == nil && f.nachlegen(klasse: klasse, halt: i) == nil)
                        for j in 0..<3 {
                            try setze(&h, .wählen(j))
                            let halt = try #require(h.album.offen(kanton, klasse)?.fahrt?.halt)
                            #expect(halt.offeneWahl == halt.aufgabe.antworten[j])
                            #expect(halt.rückmeldung == nil && halt.ansage(.ergebnis) == nil)
                        }
                        try setze(&h, .prüfen)
                        let danach = try #require(h.album.offen(kanton, klasse)?.fahrt)
                        #expect(danach.halt?.offeneWahl == nil && danach.halt?.rückmeldung != nil)
                        #expect(danach.nachlegen(klasse: klasse, halt: i) == Reiseprobe.hilfe(danach, klasse: klasse))
                        #expect(danach.nachlegen(klasse: klasse, halt: i+1) == nil)
                        try setze(&h, .weiter)
                    }
                }
            }
        }
    }

    @Test func alteBuchseiteGibtFrischesMaterialOhneAntwortOderBerichtZuAendern() throws {
        var h = Lernreise()
        h.anwenden(.profil(.luzern, 2), zeit: t)
        try fertig(&h, .zug, tipp: false, falsch: true)
        try setze(&h, .vormerken(.zug))
        try setze(&h, .ort(.see))
        try setze(&h, .eintragen)
        let alt = h
        let f = try #require(h.album.seiten(.luzern, 2).first?.buchfahrt)
        for i in [Int.min, -1, 3, Int.max] { #expect(f.nachlegen(klasse: 2, halt: i) == nil) }
        for k in [0, 1, 3, 7] { #expect(f.nachlegen(klasse: k, halt: 0) == nil) }
        var material = try #require(f.nachlegen(klasse: 2, halt: 0))
        for i in 0..<5 { material.markieren(i) }
        #expect(material.bildstand == "5 besetzt · 3 frei")
        #expect(f.nachlegen(klasse: 2, halt: 0)?.markiert.isEmpty == true)
        #expect(h == alt && h.bericht() == alt.bericht())
    }
}
