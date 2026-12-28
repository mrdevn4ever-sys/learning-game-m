import TaskEngine

// Das Paket liefert passende Wahlen. Die Sollzeit berechnet dieser Treiber
// separat aus dem festen Zeitstrahl. Es geht ausschliesslich um Fristen.
func schritt(_ h: inout Lernreise, _ a: Lernreise.Aktion, _ t: Int64) {
    precondition(h.anwenden(a, zeit: t))
}

func aufgabe(_ h: inout Lernreise, _ w: Tagesweg, _ start: Int64, _ ende: Int64, _ wert: Tagesheft.Angabe) {
    let id = h.tagesheft.nächstes(w, art: wert == .erklärt ? .knacknuss : .einstieg)
    schritt(&h, .tageszielV1(id, .beginnen), start)
    schritt(&h, .tageszielV1(id, .vergleichen), start)
    schritt(&h, .tageszielV1(id, .einschätzen(wert)), ende)
}

func bilanz(_ h: Lernreise, _ w: Tagesweg, _ t: Int64) -> Jahresbilanz {
    Jahresbilanz(heft: h, fach: w.frage.fach, jetzt: t, auswahl: .mitAnwendung)!
}

func modul(_ h: inout Lernreise, _ w: Tagesweg, _ start: Int64, _ ende: Int64) {
    let aktion = bilanz(h, w, start).einzelfrage(w.id)!
    schritt(&h, aktion, start)
    let k = h.runde!.karte!
    schritt(&h, .wählen(k.richtig), ende)
    schritt(&h, .prüfen, ende)
    schritt(&h, .weiter, ende)
    precondition(h.runde!.fertig)
    schritt(&h, .beenden, ende)
}

let tag: Int64 = 86_400
let t: Int64 = 1_800_000_000
let termin = t + tag
let ende = termin + 20
var ziele = Set<String>()
var fächer = Set<String>()
var anzahl = 0
var fehler = 0
for ort in [Reisekanton.luzern, .bern] {
    for klasse in 1...6 {
        let wege = Tagesweg.angebot(ort, klasse: klasse)
        precondition(!wege.isEmpty)
        for w in wege {
            var basis = Lernreise()
            if basis.kanton != ort || basis.stufe != klasse {
                schritt(&basis, .profil(ort, klasse), t - 10)
            }
            ziele.insert(w.id)
            fächer.insert(w.frage.fach.rawValue)
            anzahl += 1
            var tage = basis
            aufgabe(&tage, w, t - 1, t, .unsicher)
            var fragen = basis
            modul(&fragen, w, t - 1, t)
            let t0 = tage.tagesheft.letzterEintrag(ort, ziel: w.id)!
            precondition(tage.tagesheft.termin(t0, jetzt: t) == termin)
            precondition(bilanz(fragen, w, t).abschnitte.first { $0.id == w.id }!.plan!.fälligAb == termin)
            for delta: Int64 in [-1, 0, 1] {
                let start = termin + delta
                let soll = delta < 0 ? termin : ende + 3 * tag
                var a = tage
                aufgabe(&a, w, start, ende, .erklärt)
                let blatt = a.tagesheft.letzterEintrag(ort, ziel: w.id)!
                let zeit = a.tagesheft.termin(blatt, jetzt: ende)
                if zeit != soll { fehler += 1 }
                var b = fragen
                modul(&b, w, start, ende)
                let neuer = bilanz(b, w, ende).abschnitte.first { $0.id == w.id }!
                if neuer.plan?.fälligAb != soll || neuer.abstand != start - t { fehler += 1 }
            }
            var c = fragen
            modul(&c, w, t + 1, termin - 1)
            modul(&c, w, termin, ende)
            let abschnitt = bilanz(c, w, ende).abschnitte.first { $0.id == w.id }!
            if abschnitt.abstand != 1 || abschnitt.plan?.tage != 1 || abschnitt.plan?.fälligAb != ende + tag {
                fehler += 1
            }
        }
        print("KLASSE-V1", ort.rawValue, klasse, wege.count, anzahl, fehler)
    }
}
precondition(anzahl == 285)
print("FRISTEN-V1", anzahl, ziele.count, fächer.count, 7 * anzahl, fehler)
