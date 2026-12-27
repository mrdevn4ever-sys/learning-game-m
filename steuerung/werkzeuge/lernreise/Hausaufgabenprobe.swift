import Foundation
import TaskEngine

// Offene, getrennt erstellte Erwartungswerte. Dieses Programm wird weder in
// die App noch in die Testmodule eingebunden. Kein verdeckter Abnahmenachweis.
struct Zahlfall: Decodable {
    let aufgabe: String
    let soll, rest, falsch: Int
    let grund: String
}
struct Messfall: Decodable {
    let art, a, b, von, nach: String
    let morgen: Bool
    let soll, falsch, grund: String
}
struct Wortfall: Decodable {
    let frage, soll, grund, einwand: String
}
enum Ausfall: Error { case nachweis(String) }
func brauchen(_ wert: Bool, _ text: String) throws {
    if !wert { throw Ausfall.nachweis(text) }
}
func lesen<T: Decodable>(_ pfad: String) throws -> T {
    try JSONDecoder().decode(T.self, from: Data(contentsOf: URL(fileURLWithPath: pfad)))
}

func zahlen(_ fälle: [Zahlfall]) throws {
    try brauchen(fälle.count == 56 && Set(fälle.map(\.aufgabe)).count == fälle.count, "Zahlfälle")
    var wege = 0
    var arten = Set<String>()
    for f in fälle {
        guard let aufgabe = Zahlenhilfe(f.aufgabe) else { throw Ausfall.nachweis(f.aufgabe) }
        try brauchen(f.soll != f.falsch && !f.grund.isEmpty, f.aufgabe)
        arten.insert(aufgabe.art.rawValue)
        let division = aufgabe.art == .teilen
        try brauchen(division ? (0..<aufgabe.b).contains(f.rest) : f.rest == 0, "Rest " + f.aufgabe)
        for weg in aufgabe.wege {
            let ort = f.aufgabe + " " + weg.rawValue
            let teil = division ? "1" : String(aufgabe.b / 2)
            guard let schritte = aufgabe.schritte(weg, eigenerTeil: teil),
                  schritte.count >= (division ? 2 : 1) else { throw Ausfall.nachweis(ort) }
            let i = division ? (weg == .direkt ? 0 : schritte.count - 3) : schritte.count - 1
            let ziel = schritte[i]
            guard case .passt = ziel.prüfen(String(f.soll)),
                  case .abweichung = ziel.prüfen(String(f.falsch)),
                  case .offen = ziel.prüfen(""),
                  case .offen = ziel.prüfen("0 oder 1")
            else { throw Ausfall.nachweis("Zahl oder Gegenprobe " + ort) }
            if division {
                guard let rest = schritte.last,
                      case .passt = rest.prüfen(String(f.rest)),
                      case .abweichung = rest.prüfen(String(f.rest + 1)),
                      case .offen = rest.prüfen("1,2") else { throw Ausfall.nachweis("Rest " + ort) }
            }
            wege += 1
        }
        try brauchen(aufgabe.folge != aufgabe, "Wiederholung " + f.aufgabe)
    }
    try brauchen(arten.count == 4, "Rechenarten")
    print("Zahlen · \(fälle.count) Rechnungen über \(wege) Wege. Alle Zielwerte und Gegenproben bestanden.")
}

func messen(_ fälle: [Messfall]) throws {
    try brauchen(fälle.count == 87, "Messfälle")
    var arten = Set<String>(), paare = Set<String>(), fragen = Set<String>()
    for f in fälle {
        let ort = [f.art, f.a, f.b, f.von, f.nach, f.morgen ? "morgen" : "heute"].joined(separator: " ")
        guard let art = Messhilfe.Art(rawValue: f.art), !f.grund.isEmpty,
              f.soll != f.falsch, fragen.insert(ort).inserted else { throw Ausfall.nachweis(ort) }
        arten.insert(f.art)
        var eingabe = Messhilfe.Eingabe(art)
        eingabe.eins = f.a
        eingabe.zwei = f.b
        if art == .dauer { eingabe.morgen = f.morgen }
        if !art.einheiten.isEmpty {
            guard let von = Messhilfe.Einheit(rawValue: f.von),
                  let nach = Messhilfe.Einheit(rawValue: f.nach) else { throw Ausfall.nachweis(ort) }
            eingabe.von = von
            eingabe.nach = nach
            paare.insert(f.von + "–" + f.nach)
        }
        let aufgabe = try eingabe.aufgabe()
        guard let ende = aufgabe.schritte.last, ende.prüfen(f.soll).passend,
              !ende.prüfen(f.falsch).passend, ende.prüfen("") == .leer, !ende.prüfen("1 oder 2").passend
        else { throw Ausfall.nachweis("Wert oder Gegenprobe " + ort) }
        if art == .ankunft {
            guard let tag = aufgabe.schritte.dropLast().last, tag.einheit == "Tageswechsel",
                  tag.prüfen(f.morgen ? "1" : "0").passend,
                  !tag.prüfen(f.morgen ? "0" : "1").passend else { throw Ausfall.nachweis("Tag " + ort) }
        }
        if !art.einheiten.isEmpty {
            guard case .andereEinheit(let text) = ende.prüfen(f.a + " " + f.von), text.contains("Menge stimmt")
            else { throw Ausfall.nachweis("Ausgangseinheit " + ort) }
            try brauchen(ende.prüfen(f.soll + " " + f.nach).passend, "Zieleinheit " + ort)
        }
        if art == .wechsel || art == .ankunft {
            let satz: Messhilfe.Deutung.Wahl
            if art == .wechsel {
                guard let preis = Decimal(string: f.a, locale: Locale(identifier: "en_US_POSIX")),
                      let gegeben = Decimal(string: f.b, locale: Locale(identifier: "en_US_POSIX")) else {
                    throw Ausfall.nachweis("Preis " + ort)
                }
                satz = preis == gegeben ? .genau : (preis < gegeben ? .zurück : .fehlt)
                if preis < gegeben {
                    var gedreht = eingabe
                    gedreht.eins = f.b
                    gedreht.zwei = f.a
                    let fehlt = try gedreht.aufgabe()
                    try brauchen(fehlt.abschliessen(f.soll, mit: .fehlt).passend &&
                        !fehlt.abschliessen(f.soll, mit: .zurück).passend, "Vertauschte Beträge " + ort)
                }
            } else { satz = f.morgen ? .morgen : .heute }
            try brauchen(!aufgabe.abschliessen(f.soll, mit: nil).passend, "Fehlender Satz " + ort)
            for wahl in Messhilfe.Deutung.Wahl.allCases {
                try brauchen(aufgabe.abschliessen(f.soll, mit: wahl).passend == (wahl == satz) &&
                    !aufgabe.abschliessen(f.falsch, mit: wahl).passend, "Bedeutung " + ort)
            }
        } else {
            try brauchen(aufgabe.abschliessen(f.soll, mit: nil).passend, "Ohne Zusatz " + ort)
        }
        let neu = try eingabe.andere().aufgabe()
        try brauchen(neu.frage != aufgabe.frage, "Wiederholung " + ort)
    }
    try brauchen(arten.count == 7 && paare.count == 44, "Grössen und Einheiten")
    print("Zeit, Geld und Masse · \(fälle.count) Aufgaben, \(paare.count) Richtungen. Alle Werte und Gegenproben bestanden.")
}

func wörter(_ fälle: [Wortfall]) throws {
    var schlüssel = [String: Wortfall]()
    for f in fälle {
        try brauchen(schlüssel[f.frage] == nil && !f.grund.isEmpty, "Wortfall " + f.frage)
        schlüssel[f.frage] = f
    }
    try brauchen(fälle.count == 28, "Anzahl Wortfälle")
    var weitere = 0
    for wort in Auftragswort.allCases {
        var probe = Auftragsprobe(wort)
        for neu in [false, true] {
            guard probe.neu == neu, probe.grund == nil, !probe.passt, !probe.mitHilfe,
                  let f = schlüssel.removeValue(forKey: probe.frage.auftrag),
                  let i = probe.frage.auswahl.firstIndex(of: f.soll)
            else { throw Ausfall.nachweis("Zuordnung " + probe.frage.auftrag) }
            if !f.einwand.isEmpty { weitere += 1 }
            probe.prüfen()
            try brauchen(!probe.bestätigt, "Leer " + f.frage)
            probe.wählen(1 - i)
            probe.prüfen()
            try brauchen(!probe.passt && probe.mitHilfe && probe.grund != nil, "Gegenwahl " + f.frage)
            probe.wählen(i)
            try brauchen(!probe.bestätigt && probe.grund == nil, "Zwischenwahl " + f.frage)
            probe.prüfen()
            try brauchen(probe.passt && probe.mitHilfe, "Korrektur " + f.frage)
            probe.weiter()
        }
    }
    try brauchen(schlüssel.isEmpty, "Überzählige Wortfälle")
    try brauchen(weitere == 0, "Redaktionelle Einwände in der zweiten Probe")
    print("Aufträge · \(fälle.count) Entscheidungen und Gegenwahlen bestanden. Redaktionelle Anmerkungen in der zweiten Probe · \(weitere).")
}

do {
    try brauchen(CommandLine.arguments.count == 4, "Drei Dateien für Zahlen, Masse und Auftragswörter angeben.")
    try zahlen(lesen(CommandLine.arguments[1]))
    try messen(lesen(CommandLine.arguments[2]))
    try wörter(lesen(CommandLine.arguments[3]))
} catch {
    print("Hausaufgabenprobe fehlgeschlagen. \(error)")
    exit(1)
}
