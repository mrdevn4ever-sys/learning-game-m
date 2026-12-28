/// Kontrollplan ausserhalb des App-Pakets. Die acht Zeilen legen die
/// erwarteten Wartezeiten fest, ohne die Produktkonstanten zu lesen.
@main struct Terminprobe {
    static func main() {
        var anzahl = 0
        var grenzen = 0
        var abmeldungen = 0
        let fristen: [Int64] = [86400, 259200, 604800, 86400, 86400, 86400, 86400, 86400]
        for ort in [Reisekanton.luzern, .bern] {
            for stufe in 1...6 {
                for reihe in 0..<3 {
                    for stelle in 0..<6 {
                        for (fall, dauer) in fristen.enumerated() {
                            var plan = Atelierplan()
                            guard let id = plan.ziel(ort, stufe, reihe, stelle),
                                  let aufgabe = id.fall else { fatalError("Auftrag fehlt") }
                            var b = Ateliervergleich(aufgabe)
                            if fall == 3 { b.öffnen(.tipp) }
                            if fall == 4 { b.öffnen(.weg) }
                            if fall == 5 {
                                precondition(b.vergleichen(.frage, .prüfen))
                                b.öffnen(.zwischenschritt)
                                precondition(b.vergleichen(.zwischen, .passt))
                            }
                            precondition(b.vergleichen(.frage, fall == 0 ? .prüfen : .passt))
                            if fall == 2 || fall == 5 || fall == 6 || fall == 7 {
                                precondition(b.vergleichen(.zusatz, fall == 6 ? .prüfen : .passt))
                                if fall == 7 { b.öffnen(.zusatzweg) }
                            }
                            let zeit: Int64 = 1_700_000_000
                            let ab = zeit + dauer
                            let zug = Atelierplan.Zug.merken(b, beginn: zeit - 300)
                            precondition(plan.anwenden(id, zug, zeit: zeit))
                            for d: Int64 in [-1, 0, 1] {
                                let liste = plan.fällig(ort, stufe, jetzt: ab + d)
                                precondition(liste.count == (d < 0 ? 0 : 1))
                                grenzen += 1
                            }
                            guard let ziel = plan.fällig(ort, stufe, jetzt: ab).first?.nächstes,
                                  let neu = ziel.fall else { fatalError("Anschluss fehlt") }
                            precondition(ziel.stelle == (stelle == 5 ? 0 : stelle + 1))
                            precondition(neu.frage != aufgabe.frage && ziel.reihe == reihe)
                            let anderer: Reisekanton = ort == .bern ? .luzern : .bern
                            precondition(plan.fällig(anderer, stufe, jetzt: ab).isEmpty)
                            var w = Ateliervergleich(neu)
                            precondition(w.vergleichen(.frage, .passt))
                            var kopie = plan
                            precondition(!kopie.anwenden(ziel, .merken(w, beginn: ab - 1), zeit: ab + 1))
                            precondition(!kopie.anwenden(id, zug, zeit: ab + 1))
                            precondition(kopie == plan)
                            precondition(kopie.anwenden(ziel, .merken(w, beginn: ab), zeit: ab + 1))
                            precondition(kopie.blätter.count == 2 && kopie.blätter.last?.nachPause == true)
                            plan.gerätezeit(zeit - 1)
                            precondition(plan.fällig(ort, stufe, jetzt: ab).isEmpty)
                            precondition(plan.anwenden(ziel, .entfernen, zeit: ab))
                            precondition(plan.blätter.count == 1)
                            abmeldungen += 1
                            anzahl += 1
                        }
                    }
                }
            }
        }
        precondition(anzahl == 1728 && grenzen == 5184 && abmeldungen == 1728)
        print("TERMINPROBE-V1", anzahl, grenzen, abmeldungen)
    }
}
