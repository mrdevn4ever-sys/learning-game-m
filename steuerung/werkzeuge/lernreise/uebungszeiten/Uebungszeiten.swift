import TaskEngine

// Die gleiche Datei läuft gegen beide Stände. Nur öffentliche Aktionen
// des Reisehefts und die jeweils sichtbaren Termine werden ausgewertet.
@main struct Uebungszeiten {
    static let tag: Int64 = 86_400

    static func zeiten(_ ab: Int64) -> [(Int64, Int64)] {
        [(200, 210), (ab - 1, ab + 1), (ab, ab + 1), (ab + 1, ab + 2)]
    }

    static func erwartet(_ ab: Int64, _ start: Int64, _ schluss: Int64, kurz: Bool) -> Int64 {
        let neu = schluss + (kurz ? tag : 3 * tag)
        return start < ab ? min(ab, neu) : neu
    }

    static func senden(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ zeit: Int64) {
        precondition(h.anwenden(a, zeit: zeit))
    }

    static func forschen(_ h: inout Lernreise, _ f: Forscherfall, _ a: Int64, _ b: Int64, _ kurz: Bool) {
        let id = h.forschen.einstieg(h.kanton, f.id)
        let g = kurz ? (f.grund + 1) % 3 : f.grund
        let z: [Forscherjournal.Zug] = [.aufdecken(nil), .vergleichen(f.passend, g), .weiter, .übertragen(f.folgeindex)]
        for (nr, zug) in z.enumerated() { senden(&h, .forschenV1(id, nr + 1, zug), nr == 0 ? a : b) }
    }

    static func station(_ h: inout Lernreise, _ a: Int64, _ b: Int64, _ art: Int) {
        let id = h.stationen.nächste(h.kanton, "MA.1.A.4.a")
        senden(&h, .stationV1(id, .öffnen), a)
        if art == 1 { senden(&h, .stationV1(id, .hilfe(1)), a) }
        if art == 2 { senden(&h, .stationV1(id, .material), a) }
        senden(&h, .stationV1(id, .zurFrage), b)
        senden(&h, .stationV1(id, .abgeben(.zahl(art == 0 ? .anderer : .passend))), b)
    }

    static func kurzaufgabe(_ h: inout Lernreise, _ w: Tagesweg, _ a: Int64, _ b: Int64) {
        let id = h.freiheft.nächste(w.id, ort: w.ort)
        senden(&h, .freiversuchV1(id, .beginnen), a)
        senden(&h, .freiversuchV1(id, .vergleichen), b)
    }

    static func main() {
        var fälle = 0, fDiff = 0, kurz = 0, kDiff = 0
        var stationen = 0, sDiff = 0, karten = 0, aDiff = 0
        for k in Reisekanton.allCases {
            for vorher in [true, false] {
                let ab = 100 + (vorher ? tag : 3 * tag)
                var basis = Lernreise()
                basis.anwenden(.profil(k, 1), zeit: 100)
                station(&basis, 100, 100, vorher ? 0 : 3)
                for art in 0...2 {
                    for (a, b) in zeiten(ab) {
                        var h = basis
                        station(&h, a, b, art)
                        let soll = erwartet(ab, a, b, kurz: true)
                        if h.stationen.termin(k, "MA.1.A.4.a", jetzt: b) != soll { sDiff += 1 }
                        stationen += 1
                    }
                }
                for f in Forscherfall.spuren + Forscherfall.alle {
                    var original = Lernreise()
                    original.anwenden(.profil(k, f.klasse), zeit: 100)
                    forschen(&original, f, 100, 100, vorher)
                    for neu in [true, false] {
                        for (a, b) in zeiten(ab) {
                            var h = original
                            forschen(&h, f, a, b, neu)
                            let soll = erwartet(ab, a, b, kurz: neu)
                            let davor = b >= soll || h.forschen.stand(k, f.id, jetzt: soll - 1) != .fällig
                            let dann = h.forschen.stand(k, f.id, jetzt: max(b, soll)) == .fällig
                            if !davor || !dann { fDiff += 1 }
                            fälle += 1
                        }
                    }
                }
            }
            for klasse in 1...6 {
                var original = Lernreise()
                original.anwenden(.profil(k, klasse), zeit: 100)
                for w in Tagesweg.angebot(k, klasse: klasse) {
                    var basis = original
                    kurzaufgabe(&basis, w, 100, 100)
                    for (a, b) in zeiten(100 + tag) {
                        var h = basis
                        kurzaufgabe(&h, w, a, b)
                        let soll = erwartet(100 + tag, a, b, kurz: true)
                        if h.tagesideen([w], jetzt: b).first?.wiederaufnahme?.ab != soll { kDiff += 1 }
                        kurz += 1
                    }
                }
                senden(&original, .fachrunde(.deutsch), 100)
                let id = original.runde!.karte!.id
                while let v = original.runde?.karte {
                    senden(&original, .wählen(v.richtig), 100)
                    senden(&original, .prüfen, 100)
                    senden(&original, .weiter, 100)
                }
                senden(&original, .beenden, 100)
                for tipp in [true, false] {
                    for (a, b) in zeiten(100 + tag) {
                        var h = original
                        senden(&h, .kompass(id), a)
                        let v = h.runde!.karte!
                        if tipp { senden(&h, .tipp, b) }
                        senden(&h, .wählen(tipp ? v.richtig : (v.richtig + 1) % 3), b)
                        senden(&h, .prüfen, b)
                        senden(&h, .weiter, b)
                        senden(&h, .beenden, b)
                        let soll = erwartet(100 + tag, a, b, kurz: true)
                        let stimmt = Lernkompass(heft: h, jetzt: b).themen.first { $0.id == id }?.fälligAb == soll
                        if !stimmt { aDiff += 1 }
                        karten += 1
                    }
                }
            }
        }
        precondition(fälle == 3456 && kurz == 1140 && stationen == 48 && karten == 96)
        print("UEBUNGSZEIT-V1 \(fälle) \(fDiff) \(kurz) \(kDiff) \(stationen) \(sDiff) \(karten) \(aDiff)")
    }
}
