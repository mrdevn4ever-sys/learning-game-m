import TaskEngine

// Die Zeitpunkte werden unabhängig von stand(), worttermin() und satztermin()
// vorgegeben. Diese Probe läuft unverändert auch auf dem früheren Stand.
@main struct Sprachzeiten {
    static func schritt(_ h: inout Lernreise, _ inhalt: Sprachjournal.Inhalt, _ zeit: Int64) {
        let nr = h.sprache.einträge.count + 1
        let a = Lernreise.Aktion.spracheV1(h.kanton, h.stufe, nr, inhalt)
        precondition(h.anwenden(a, zeit: zeit))
    }

    static func paar(_ h: inout Lernreise, _ s: Lernstation, _ erster: Int64, _ zweiter: Int64, _ tipp: Bool) {
        var r = h.sprache.satzbeginn(s)!
        if tipp { r.helfen() }
        for i in r.teile.indices { r.wählen(i) }
        schritt(&h, r.abschliessen("")!, erster)
        precondition(h.sprache.satzstand(s, jetzt: erster) == .offen)
        var z = h.sprache.satzbeginn(s)!
        let text = z.vorlage
        schritt(&h, z.abschliessen(text)!, zweiter)
    }

    static func main() {
        var wort = 0, daneben = 0, satz = 0, abweichend = 0
        let vorlagen = Lernstation.wortschatz
        precondition(vorlagen.count == 248 && Set(vorlagen.map(\.code)).count == 248)
        let werte: [Sprachjournal.Abgleich] = [.zeichen, .aufgedeckt, .gleich, .schreibung, .offen]
        for s in vorlagen {
            var start = Lernreise()
            precondition(start.anwenden(.profil(s.kanton!, s.klasse), zeit: 100))
            for richtung in Sprachjournal.Richtung.allCases {
                for a in werte {
                    var original = start
                    schritt(&original, .karte(s.code, richtung, a), 1_000)
                    let faellig: Int64 = a == .gleich ? 260_200 : 87_400
                    for b in werte {
                        for zeit in [44_200, faellig - 1, faellig, faellig + 1] {
                            var h = original
                            schritt(&h, .karte(s.code, richtung, b), zeit)
                            let kandidat: Int64 = zeit + (b == .gleich ? 259_200 : 86_400)
                            let soll = zeit < faellig ? min(faellig, kandidat) : kandidat
                            let kurz = b != .gleich || (a != .gleich && zeit < faellig)
                            let davor: Stationsjournal.Stand = kurz ? .nochmals : .warten(soll)
                            let ok = h.sprache.stand(s, richtung, jetzt: soll - 1) == davor &&
                                     h.sprache.stand(s, richtung, jetzt: soll) == .fällig
                            wort += 1
                            if !ok { daneben += 1 }
                        }
                    }
                }
            }
            for kurz in [false, true] {
                var original = start
                paar(&original, s, 101, 110, kurz)
                let ab: Int64 = kurz ? 86_510 : 259_310
                let zeiten: [(Int64, Int64)] = [(200, 220), (ab - 1, ab + 1), (ab, ab + 1), (ab + 1, ab + 2)]
                for (a, b) in zeiten {
                    var h = original
                    paar(&h, s, a, b, false)
                    let soll = a < ab ? ab : b + 259_200
                    let sofort: Stationsjournal.Stand = soll <= b ? .fällig :
                        (a < ab && kurz ? .nochmals : .warten(soll))
                    let ok = h.sprache.satzstand(s, jetzt: b) == sofort &&
                             h.sprache.satzstand(s, jetzt: max(b, soll)) == .fällig
                    satz += 1
                    if !ok { abweichend += 1 }
                }
            }
        }
        precondition(wort == 49_600 && satz == 1_984)
        print("SPRACHZEIT-V1 \(wort) \(daneben) \(satz) \(abweichend)")
    }
}
