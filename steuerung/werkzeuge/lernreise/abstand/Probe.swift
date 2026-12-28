import TaskEngine

// Dieselben öffentlichen Aufrufe für beide Pakete. Alle Zeiten in Sekunden.
// Der Treiber erhält keinen Lösungsschlüssel für die Vorschlagsauswahl.
func schritt(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ t: Int64) {
    precondition(h.anwenden(a, zeit: t), "Schritt abgewiesen")
}

func abschliessen(_ h: inout Lernreise, _ t: Int64) {
    while let k = h.runde?.karte {
        schritt(&h, .wählen(k.richtig), t)
        schritt(&h, .prüfen, t)
        schritt(&h, .weiter, t)
    }
    schritt(&h, .beenden, t)
}

let t: Int64 = 1_800_000_000
let tag: Int64 = 86_400
var fälle = 0
var abweichungen = 0
for ort in [Reisekanton.luzern, .bern] {
    for start in [Int64(1), 43_200, 86_399, 86_400, 86_401] {
        for prüfung in [Int64(86_401), 172_800] {
            for pausieren in [false, true] {
                var h = Lernreise()
                if ort != h.kanton { schritt(&h, .profil(ort, 1), t) }
                schritt(&h, .klassenmathe, t)
                guard let erste = h.runde?.karte, let thema = Lernmaterial.zurKarte(erste) else {
                    fatalError("Keine erste Karte")
                }
                abschliessen(&h, t)
                schritt(&h, .kompass(erste.id), t + start)
                guard let r = h.runde, let neu = r.karte, neu.frage != erste.frage else {
                    fatalError("Keine neue Zahlenfolge")
                }
                if pausieren {
                    schritt(&h, .beenden, t + start)
                    schritt(&h, .fortsetzen(r.nummer), t + prüfung)
                }
                abschliessen(&h, t + prüfung)
                let plan = Lernkompass(heft: h, jetzt: t + prüfung)
                guard let stand = plan.themen.first(where: { $0.id == thema.id }) else { fatalError("Kein Thema") }
                let gut = stand.fällig == (start < tag) && stand.intervallInTagen == (start < tag ? 1 : 3)
                print("ANZEIGE", ort.rawValue, start, prüfung, pausieren, stand.fällig, stand.intervallInTagen ?? -1, gut)
                fälle += 1
                if !gut { abweichungen += 1 }
            }
        }
    }
}
print("KARTEN-V1", fälle, abweichungen)
fälle = 0
abweichungen = 0
guard let z = Zielweg.finden("ma-1-doppelt") else { fatalError("Kein Übungsweg") }
for ort in [Reisekanton.luzern, .bern] {
    let anderer: Reisekanton = ort == .luzern ? .bern : .luzern
    for a in Zielweg.Teil.allCases {
        for b in Zielweg.Teil.allCases where b != a {
            var h = Lernreise()
            if h.kanton != ort { schritt(&h, .profil(ort, 1), t) }
            let eins = h.zieljournal.nächste(z.id, a)
            schritt(&h, .zielwegV1(eins, .beginnen), t)
            schritt(&h, .profil(anderer, 1), t + 1)
            let zwei = h.zieljournal.nächste(z.id, b)
            schritt(&h, .zielwegV1(zwei, .beginnen), t + 1)
            schritt(&h, .zielwegV1(zwei, .tipp), t + 2)
            for (kanton, teil) in [(anderer, b), (ort, a)] {
                if h.kanton != kanton { schritt(&h, .profil(kanton, 1), t + 3) }
                let v = h.zieljournal.tagesziel([z], jetzt: t + tag, kanton: kanton)
                let gut = v?.wahl.teil == teil
                print("WECHSEL", ort.rawValue, a.rawValue, b.rawValue, kanton.rawValue,
                      teil.rawValue, v?.wahl.teil.rawValue ?? "-", gut)
                fälle += 1
                if !gut { abweichungen += 1 }
            }
        }
    }
}
print("KANTONE-V1", fälle, abweichungen)
