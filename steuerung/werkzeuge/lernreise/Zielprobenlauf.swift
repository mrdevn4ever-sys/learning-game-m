import Foundation
import TaskEngine

// Eigener Erwartungswert aus der separat gelösten offenen Fassung.
// Die Eingabekategorie der App und ihre eingespeicherten Schlüssel
// dienen nicht als Referenz. Auch die angezeigte Reihenfolge wird geprüft.
guard CommandLine.arguments.count == 2 else { fatalError("Datei mit Zweitantworten angeben.") }
let datei = URL(fileURLWithPath: CommandLine.arguments[1])
let soll = try JSONDecoder().decode([String: String].self, from: Data(contentsOf: datei))
var gesehen = Set<String>()
var richtig = 0, falsch = 0, offen = 0
var ausgelassen = 0, unbegründet = 0, geraten = 0
var falscheRückmeldung = 0

for k in Reisekanton.allCases {
    for klasse in 1...6 {
        for z in Zielweg.angebot(k, klasse) {
            var heft = Lernreise()
            _ = heft.anwenden(.profil(k, klasse), zeit: 50)
            let id = heft.zieljournal.nächste(z.id, .üben)
            for s in [Zielweg.Schritt.beginnen, .abgeben(.tastatur(.alternative))] {
                guard heft.anwenden(.zielwegV1(id, s), zeit: 100) else { fatalError(z.id) }
            }
            for (i, art) in [Zielprobe.Art.auftrag, .schritt, .wechsel].enumerated() {
                let code = z.id + "#" + String(i + 1)
                gesehen.insert(code)
                var probe = heft
                guard let erwartet = soll[code],
                      probe.anwenden(.zielwegV1(id, .probeV1(.öffnen(art))), zeit: 101),
                      let vor = probe.zieljournal.probe(id)?.offen,
                      vor.erklärung == nil, vor.ergebnis == nil, vor.optionen.isEmpty,
                      probe.anwenden(.zielwegV1(id, .probeV1(.auswahl(art))), zeit: 102),
                      let b = probe.zieljournal.probe(id)?.offen, b.optionen.count == 2,
                      Set(b.optionen).count == 2, b.optionen.contains(erwartet)
                else { fatalError("Fehlender oder unklarer Vergleich · " + code) }
                for (platz, wert) in b.optionen.enumerated() {
                    let positiv = wert == erwartet
                    var h = probe
                    let s = Zielprobe.Schritt.antwort(art, .auswahl(platz))
                    guard h.anwenden(.zielwegV1(id, .probeV1(s)), zeit: 103),
                          let ende = h.zieljournal.probe(id)?.blätter.last,
                          let ergebnis = ende.ergebnis, let erklärung = ende.erklärung,
                          h.zieljournal.belege == heft.zieljournal.belege, h.verlauf.isEmpty
                    else { fatalError("Unbestätigte Antwort · " + code) }
                    let wort = b.aufgabe.vergleichen(wert)
                    let wahl = ende.vergleich
                    if positiv {
                        richtig += 2
                        if wort != .ziel { ausgelassen += 1 }
                        if wahl != .ziel { ausgelassen += 1 }
                    } else {
                        falsch += 2
                        if wort == .ziel { unbegründet += 1 }
                        if wahl == .ziel { unbegründet += 1 }
                        if wort != .alternative || wahl != .alternative { falscheRückmeldung += 1 }
                    }
                    let rückmeldung = positiv ? "» passt hier." : "» passt hier noch nicht."
                    if !ergebnis.hasSuffix(rückmeldung) || !erklärung.hasPrefix("Passend ist «" + erwartet + "». ") {
                        falscheRückmeldung += 1
                    }
                }
                for s in ["", "nicht " + erwartet, b.optionen.joined(separator: " oder "), "1\n200"] {
                    offen += 1
                    if b.aufgabe.vergleichen(s) != nil { geraten += 1 }
                }
            }
        }
    }
}
print("Ausgelassene Bestätigungen \(ausgelassen)/\(richtig) · unberechtigte Bestätigungen \(unbegründet)/\(falsch)")
print("Unklare Eingaben bewertet \(geraten)/\(offen) · abweichende Rückmeldungen \(falscheRückmeldung)")
guard gesehen == Set(soll.keys), gesehen.count == 441, richtig == 1710, falsch == 1710, offen == 3420,
      ausgelassen + unbegründet + geraten + falscheRückmeldung == 0 else { fatalError("Gegenprobe fehlgeschlagen.") }
