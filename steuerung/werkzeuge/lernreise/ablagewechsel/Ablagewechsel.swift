import Foundation
import TaskEngine
#if canImport(CryptoKit)
import CryptoKit
#else
import HeftSumme
#endif

// Dieselbe Datei wird als zwei getrennte Programme gegen die jeweilige
// öffentliche TaskEngine gebaut. Keine Änderungen an den Produktquellen.
private func summe(_ daten: Data) -> String {
    #if canImport(CryptoKit)
    return Data(SHA256.hash(data: daten)).base64EncodedString()
    #else
    var wert = [UInt8](repeating: 0, count: 32)
    let ok = daten.withUnsafeBytes { p in
        heft_digest(p.bindMemory(to: UInt8.self).baseAddress, p.count, &wert)
    }
    precondition(ok == 1)
    return Data(wert).base64EncodedString()
    #endif
}

private struct Abbruch: Error {
    let test: String
    init(_ wert: String) { test = wert }
}

private struct Fall: Decodable {
    let nr, klasse, fassung: Int
    let kanton, profil, code: String
    let pause: Bool
}

private struct Befund: Codable, Equatable {
    let frage, bericht, erklärung, impuls, schritt, grund: String
    let passt: Bool

    init(_ b: Stationsjournal.Beleg) {
        frage = b.blatt.fragestellung
        bericht = b.bericht
        erklärung = b.erklärung
        passt = b.passt
        impuls = b.fragehilfe?.impuls ?? ""
        schritt = b.fragehilfe?.schritt ?? ""
        grund = b.fragehilfe?.vergleich ?? ""
    }
}

private struct Zeile: Encodable {
    let nr: Int
    let eingang, ausgang: String
    let vorher: Befund
    let zusätzlich, gegenprobe: Befund?
}

private typealias ID = Stationsjournal.Kennung
private typealias Schritt = Stationsjournal.Schritt

private struct Probe {
    let q: Fall
    let ordner, datei: URL
    let k: Reisekanton
    let s: Lernstation
    let ort: Reisespeicher
    var heft = Lernreise()
    var nummer = 1
    var id: ID { ID(q.code, k, nummer) }

    init(_ q: Fall, _ basis: URL) throws {
        guard let kanton = ["LU": Reisekanton.luzern, "BE": .bern][q.kanton],
              let aufgabe = Lernstation.finden(q.code), aufgabe.klasse == q.klasse,
              (1...2).contains(q.fassung), q.nr > 0 else { throw Abbruch("Fall \(q.nr)") }
        self.q = q
        k = kanton
        s = aufgabe
        ordner = basis.appendingPathComponent(String(q.nr), isDirectory: true)
        datei = ordner.appendingPathComponent("Lernreise").appendingPathComponent(q.profil + ".json")
        ort = try Reisespeicher(basis: ordner, profileID: q.profil, prüfsumme: summe)
    }

    func kontrollieren(_ korrekt: Bool, _ stufe: String) throws {
        guard korrekt else { throw Abbruch("Fall \(q.nr) · \(q.code) · \(stufe)") }
    }

    mutating func ändern(_ aktion: Lernreise.Aktion, speichern: Bool = true) throws {
        let alt = heft
        let ok = heft.anwenden(aktion, zeit: Int64(1000 * nummer + q.nr))
        try kontrollieren(ok, "Ereignis")
        if speichern { try ort.speichern(heft, nach: alt) }
    }

    mutating func sende(_ schritt: Schritt, speichern: Bool = true) throws {
        try ändern(.stationV1(id, schritt), speichern: speichern)
    }

    mutating func öffnen() throws {
        if s.forschen {
            let token = UUID(uuidString: String(format: "5954BA63-E751-4D41-8188-%012d", 2 * q.nr + nummer))
            guard let token else { throw Abbruch("Forschungskennung") }
            try sende(.forschen(token))
            try sende(.aufdecken(.ohneText))
            try sende(.einschätzen(.ändern))
        } else {
            try sende(.öffnen)
        }
        if s.sportplanung { try sende(.planen(.auslassen)) }
        if s.musikstation { try sende(.musik(.auslassen)) }
        if s.werkstation { try sende(.werk(.auslassen)) }
    }

    mutating func fehlwahl(speichern: Bool) throws {
        try sende(q.fassung == 1 ? .auswahl : .auswahlV2(vertauscht: true), speichern: speichern)
        guard let b = heft.stationen.blatt(k, q.code),
              let index = b.antworten.firstIndex(of: s.antworten[1 - s.richtig])
        else { throw Abbruch("Wahl \(q.nr)") }
        try sende(.abgeben(.wahl(index)), speichern: speichern)
    }

    func beleg() throws -> Befund {
        guard let b = heft.stationen.letzter(k, q.code), b.id == id,
              heft.stationen.belege.count == nummer, heft.stationen.blatt(k, q.code) == nil,
              b.passt == (nummer == 2) else { throw Abbruch("Beleg \(q.nr)") }
        return Befund(b)
    }

    func bytes() throws -> Data { try Data(contentsOf: datei) }

    #if HEUTE
    // Für diesen Weg wird nur der erste Versuch fortgesetzt. Das neue
    // Programm wählt die Fassung wie der Knopf im Aufgabenblatt.
    mutating func pauseFortsetzen() throws {
        heft = try ort.laden()
        guard q.pause, let blatt = heft.stationen.blatt(k, q.code), !blatt.prüft, !blatt.auswahl,
              blatt.frageAufruf == (q.fassung == 1 ? .zurFrage : .zurFrageV2)
        else { throw Abbruch("Fragefassung \(q.nr)") }
        try sende(blatt.frageAufruf)
        try fehlwahl(speichern: true)
        let befund = try beleg()
        try kontrollieren(try ort.laden() == heft && befund.frage == blatt.fragestellung,
                          "Fortsetzung des bisherigen Versuchs")
    }

    // Die schon gespeicherte Folge von 1745ed6 mit einem erneuten V3-Aufruf
    // muss weiterhin lesbar bleiben, auch wenn die App ihn jetzt vermeidet.
    mutating func fortsetzen() throws -> Zeile {
        let anfang = try bytes()
        heft = try ort.laden()
        try kontrollieren(try bytes() == anfang, "Änderung beim Öffnen")
        try kontrollieren(heft.kanton == k && heft.stufe == q.klasse, "Profil")
        if q.pause {
            guard let blatt = heft.stationen.blatt(k, q.code), !blatt.prüft, !blatt.auswahl,
                  heft.stationen.belege.isEmpty else { throw Abbruch("Pause \(q.nr)") }
            try sende(.zurFrageV3)
            try fehlwahl(speichern: true)
        }
        let früher = try beleg()
        try kontrollieren(try ort.laden() == heft, "erster Versuch nach Neustart")
        nummer = 2
        try öffnen()
        try sende(.zurFrageV3)
        let vorAntwort = try bytes()
        var zweig = self
        guard let andere = s.lesen(s.antworten[1 - s.richtig]),
              let eingabe = s.lesen(s.antworten[s.richtig]) else { throw Abbruch("Eingabe \(q.nr)") }
        try zweig.sende(.abgeben(andere), speichern: false)
        guard let befund = zweig.heft.stationen.letzter(k, q.code), befund.id == id,
              !befund.passt, zweig.heft.stationen.belege.count == 2,
              zweig.heft.stationen.blatt(k, q.code) == nil else { throw Abbruch("Zweig \(q.nr)") }
        try kontrollieren(try bytes() == vorAntwort, "Gegenprobe verändert die Ablage")
        try sende(.abgeben(eingabe))
        let aktuell = try beleg()
        let ende = try bytes()
        let neu = try Reisespeicher(basis: ordner, profileID: q.profil, prüfsumme: summe)
        let geladen = try neu.laden()
        try kontrollieren(geladen == heft && geladen.stationen.belege.map(Befund.init) == [früher, aktuell],
                          "beide Versuche nach Neustart")
        try kontrollieren(try bytes() == ende, "Änderung beim erneuten Öffnen")
        return Zeile(nr: q.nr, eingang: summe(anfang), ausgang: summe(ende),
                     vorher: früher, zusätzlich: aktuell, gegenprobe: Befund(befund))
    }
    #else
    mutating func vorbereiten() throws -> Zeile {
        try kontrollieren(!FileManager.default.fileExists(atPath: datei.path), "Datei vorhanden")
        if k != heft.kanton || q.klasse != heft.stufe { try ändern(.profil(k, q.klasse)) }
        try öffnen()
        let frage: Schritt = q.fassung == 1 ? .zurFrage : .zurFrageV2
        try sende(frage)
        if q.pause { try sende(.zurück) }
        else { try fehlwahl(speichern: true) }
        let anfang = try bytes()
        try kontrollieren(try ort.laden() == heft, "Ausgangszustand")
        if q.pause {
            // Referenz am alten Paket rechnerisch fortsetzen, die Datei bleibt offen.
            try sende(frage, speichern: false)
            try fehlwahl(speichern: false)
        }
        let früher = try beleg()
        try kontrollieren(try bytes() == anfang, "veränderte Referenz")
        return Zeile(nr: q.nr, eingang: summe(anfang), ausgang: summe(anfang),
                     vorher: früher, zusätzlich: nil, gegenprobe: nil)
    }

    mutating func wiederlesen() throws -> Zeile {
        let vorher = try bytes()
        heft = try ort.laden()
        try kontrollieren(q.pause && heft.kanton == k && heft.stufe == q.klasse, "Wiederlesen")
        let alt = try beleg()
        let nachher = try bytes()
        try kontrollieren(vorher == nachher, "Änderung beim Wiederlesen")
        return Zeile(nr: q.nr, eingang: summe(vorher), ausgang: summe(nachher),
                     vorher: alt, zusätzlich: nil, gegenprobe: nil)
    }

    func ältereVersion() throws {
        let vorher = try bytes()
        do {
            _ = try ort.laden()
            throw Abbruch("Unbekannte Fassung unbemerkt gelesen \(q.nr)")
        } catch Reisespeicher.Fehler.beschädigt {}
        try kontrollieren(try bytes() == vorher, "Überschreibung beim Rückweg")
    }
    #endif
}

@main
enum Ablagewechsel {
    static func main() async throws {
        let args = CommandLine.arguments
        guard args.count == 3 else { throw Abbruch("Aufruf") }
        let basis = URL(fileURLWithPath: args[2], isDirectory: true)
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let dec = JSONDecoder()
        #if HEUTE
        if args[1] == "profile" {
            let werte = try await profilprobe(basis, summe)
            try FileHandle.standardOutput.write(contentsOf: enc.encode(werte))
            return
        }
        #endif
        var n = 0
        while let text = readLine() {
            n += 1
            let q = try dec.decode(Fall.self, from: Data(text.utf8))
            guard q.nr == n else { throw Abbruch("Reihenfolge") }
            var fall = try Probe(q, basis)
            let z: Zeile
            #if HEUTE
            if args[1] == "pause" {
                if q.pause { try fall.pauseFortsetzen() }
                continue
            }
            guard args[1] == "weiter" else { throw Abbruch("Neue Version") }
            z = try fall.fortsetzen()
            #else
            if args[1] == "rückweg" {
                try fall.ältereVersion()
                continue
            }
            if args[1] == "wieder" {
                guard q.pause else { continue }
                z = try fall.wiederlesen()
            } else {
                guard args[1] == "alt" else { throw Abbruch("Alte Version") }
                z = try fall.vorbereiten()
            }
            #endif
            var daten = try enc.encode(z)
            daten.append(10)
            try FileHandle.standardOutput.write(contentsOf: daten)
        }
        guard n == 10248 else { throw Abbruch("Unvollständige Liste") }
    }
}
