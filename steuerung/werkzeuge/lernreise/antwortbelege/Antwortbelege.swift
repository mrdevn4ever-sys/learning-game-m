import Foundation
import TaskEngine

// Ausschliesslich die öffentliche Schnittstelle des unveränderten Pakets.
// Die Eingabedatei enthält weder Lösungsschlüssel noch erwartete Rückmeldungen.
private struct Aufgabe: Decodable {
    let kanton, code: String
    let klasse: Int
    let antworten: [String]
}

private struct Spur: Encodable {
    let fall: String
    let nummer: Int
    let antwort: String
    let typ: String
    let passt: Bool
    let ergebnis, erklärung, bericht: String
    let offen, nachAuswahl: Bool
    let begründung, anderer, impuls, schritt, grund, rat, zusätzlich: String?
}

private struct Probe: Encodable {
    let kanton, code, frage: String
    let klasse: Int
    let leer, unbekannt, vorWahl: Bool
    let spuren: [Spur]
}

private struct Abbruch: Error {
    let grund: String
    init(_ g: String) { grund = g }
}

private typealias ID = Stationsjournal.Kennung
private typealias Schritt = Stationsjournal.Schritt

private func sende(_ h: inout Lernreise, _ id: ID, _ schritt: Schritt) throws {
    guard h.anwenden(.stationV1(id, schritt), zeit: 100 + Int64(id.nummer)) else {
        throw Abbruch("Abgewiesener Schritt \(id.code) · \(id.nummer) · \(schritt)")
    }
}

private func öffnen(_ h: inout Lernreise, _ id: ID, _ s: Lernstation) throws {
    if s.forschen {
        try sende(&h, id, .forschen(UUID()))
        try sende(&h, id, .aufdecken(.ohneText))
        try sende(&h, id, .einschätzen(.ändern))
    } else {
        try sende(&h, id, .öffnen)
    }
    // Keine praktische Leistung vortäuschen.
    if s.sportplanung { try sende(&h, id, .planen(.auslassen)) }
    if s.musikstation { try sende(&h, id, .musik(.auslassen)) }
    if s.werkstation { try sende(&h, id, .werk(.auslassen)) }
    try sende(&h, id, .zurFrageV2)
}

private func antwort(_ h: inout Lernreise, _ id: ID, _ e: Lernstation.Eingabe, _ fall: String,
                     _ wort: String) throws -> Spur {
    try sende(&h, id, .abgeben(e))
    guard let b = h.stationen.letzter(id.kanton, id.code), b.id == id,
          h.stationen.belege.count == id.nummer,
          h.stationen.blatt(id.kanton, id.code) == nil,
          let plan = h.stationen.nächsterSchritt(id) else {
        throw Abbruch("Kein eindeutiger Abschluss \(id.code) · \(fall)")
    }
    let t = b.fragehilfe
    let typ: String
    switch b.eingabe {
    case .wahl: typ = "wahl"
    case .wort: typ = "wort"
    case .zahl: typ = "zahl"
    case .umschreibung: typ = "umschreibung"
    }
    return Spur(fall: fall, nummer: id.nummer, antwort: wort, typ: typ, passt: b.passt,
                ergebnis: b.ergebnis, erklärung: b.erklärung, bericht: b.bericht,
                offen: b.blatt.auswahl, nachAuswahl: b.blatt.nachAuswahl,
                begründung: t == nil ? nil : plan.grund, anderer: b.andererVorschlag, impuls: t?.impuls, schritt: t?.schritt,
                grund: t?.vergleich, rat: t == nil ? nil : plan.auftrag,
                zusätzlich: t.map { plan.weitereHilfe($0) })
}

private func wählen(_ h: inout Lernreise, _ id: ID, _ tausch: Bool, _ platz: Int,
                    _ fall: String) throws -> Spur {
    try sende(&h, id, .auswahlV2(vertauscht: tausch))
    guard let b = h.stationen.blatt(id.kanton, id.code), b.antworten.indices.contains(platz)
    else { throw Abbruch("Fehlender Platz \(id.code)") }
    return try antwort(&h, id, .wahl(platz), fall, b.antworten[platz])
}

private func schreiben(_ h: inout Lernreise, _ id: ID, _ wort: String, _ fall: String) throws -> Spur {
    guard let b = h.stationen.blatt(id.kanton, id.code), let e = b.station.lesen(wort)
    else { throw Abbruch("Heftantwort nicht erkannt \(id.code) · \(fall)") }
    return try antwort(&h, id, e, fall, wort)
}

private func prüfen(_ q: Aufgabe) throws -> Probe {
    guard let k = ["LU": Reisekanton.luzern, "BE": .bern][q.kanton],
          let s = Lernstation.finden(q.code), q.klasse == s.klasse, q.antworten.count == 2
    else { throw Abbruch("Profil oder Station fehlt \(q.code)") }
    var basis = Lernreise()
    if k != basis.kanton || q.klasse != basis.stufe {
        guard basis.anwenden(.profil(k, q.klasse), zeit: 80) else { throw Abbruch("Profil \(q.code)") }
    }
    let id = ID(q.code, k, 1)
    try öffnen(&basis, id, s)
    guard let b = basis.stationen.blatt(k, q.code), !b.auswahl, basis.stationen.belege.isEmpty
    else { throw Abbruch("Fehlender Ausgang \(q.code)") }
    let leer = s.lesen(" \n\t ") == nil
    let unbekannt = s.lesen("⚑  unzuordenbar  ⚑") == nil
    var ungültig = basis
    let abgelehnt = !ungültig.anwenden(.stationV1(id, .abgeben(.wahl(0))), zeit: 101)
    var spuren = [Spur]()
    for i in 0...1 {
        var h = basis
        spuren.append(try wählen(&h, id, false, i, "wahl\(i)"))
        let zwei = ID(q.code, k, 2)
        try öffnen(&h, zwei, s)
        spuren.append(try wählen(&h, zwei, true, 1 - i, "nochmals\(i)"))
        let drei = ID(q.code, k, 3)
        try öffnen(&h, drei, s)
        spuren.append(try wählen(&h, drei, false, i, "drittes\(i)"))
        let vier = ID(q.code, k, 4)
        try öffnen(&h, vier, s)
        spuren.append(try schreiben(&h, vier, q.antworten[1-i], "anders\(i)"))
        h = basis
        spuren.append(try wählen(&h, id, true, i, "vertauscht\(i)"))
        h = basis
        spuren.append(try schreiben(&h, id, q.antworten[i], "frei\(i)"))
        h = basis
        try sende(&h, id, .auswahlV2(vertauscht: true))
        try sende(&h, id, .selbstSchreibenV1)
        spuren.append(try schreiben(&h, id, q.antworten[i], "gesehen\(i)"))
    }
    return Probe(kanton: q.kanton, code: q.code, frage: b.fragestellung, klasse: q.klasse,
                 leer: leer, unbekannt: unbekannt, vorWahl: abgelehnt && ungültig == basis, spuren: spuren)
}

@main
enum Antwortbelege {
    static func main() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let decoder = JSONDecoder()
        var anzahl = 0
        while let zeile = readLine() {
            let q = try decoder.decode(Aufgabe.self, from: Data(zeile.utf8))
            var daten = try encoder.encode(prüfen(q))
            daten.append(10)
            try FileHandle.standardOutput.write(contentsOf: daten)
            anzahl += 1
        }
        guard anzahl == 2562 else { throw Abbruch("Eingaben \(anzahl)") }
    }
}
