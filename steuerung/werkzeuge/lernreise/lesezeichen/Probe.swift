// Diese Datei wird mit dem unveränderten Lesezeichen-Ausschnitt kompiliert.
// Die Farbe dient nur dem Typabgleich der Stationsdefinition.
private struct Color {
    init(red: Double, green: Double, blue: Double) {}
}

@MainActor
private enum NotebookStore {
    static var ordner = "leer"

    static func applicationURL() throws -> URL {
        URL(fileURLWithPath: FileManager.default.currentDirectoryPath, isDirectory: true)
            .appendingPathComponent(ordner, isDirectory: true).appendingPathComponent("daten")
    }

    static var datei: URL {
        get throws {
            try applicationURL().deletingLastPathComponent().appendingPathComponent("lesezeichen-v1.json")
        }
    }
}

@MainActor
@main
private enum Probe {
    private enum Fehler: Error {
        case anfang, seiten, weg, vorgabe, wechsel, verbrauch, akzeptiert, verändert, kalender
    }

    private static let seiten: [Reiseprofil: Station] = [
        .fuchs: .lesen, .hase: .schreiben, .vogel: .zeigen
    ]

    static func main() throws {
        #if SEITEN
        NotebookStore.ordner = "seiten"
        var alt = try Lesezeichen.load()
        alt.profil = .vogel
        alt.seiten = seiten
        try alt.save()
        print("schreiben-ohne-wege")
        #elseif WEGE
        NotebookStore.ordner = "wege"
        var alt = try Lesezeichen.load()
        alt.seiten = seiten
        alt.seiten[.hase] = .lernreise
        alt.profil = .fuchs
        alt.weg = .zug
        alt.profil = .vogel
        alt.weg = .schiff
        alt.profil = .hase
        alt.weg = .zug
        try alt.save()
        print("schreiben-mit-wegen")
        #elseif ZIEL
        let frisch = try Lesezeichen.load()
        guard frisch.profil == .fuchs, frisch.seiten.isEmpty, frisch.weg == nil,
              frisch.zeit == Reisezeit(), !FileManager.default.fileExists(atPath: try NotebookStore.datei.path)
        else { throw Fehler.anfang }
        print("fehlende-datei")
        try migrieren()
        // Kontrolle mit demselben Aufbau verhindert, dass ein genereller
        // Formatfehler als Ablehnung eines falschen Wertes gezählt wird.
        NotebookStore.ordner = "leer"
        try Data(vorgabe(5, 0).utf8).write(to: NotebookStore.datei, options: .atomic)
        let gültig = try Lesezeichen.load()
        guard gültig.zeit.rest == 300, !gültig.zeit.handschrift else { throw Fehler.vorgabe }
        print("gueltiges-limit")
        try ablehnen("{", "defekte-datei")
        try ablehnen(vorgabe(7, 0), "falsches-limit")
        try ablehnen(vorgabe(5, -1), "negativer-verbrauch")
        try ablehnen(vorgabe(5, 50), "fehlender-tag")
        try tagesgrenze("2026-03-28T23:00:00Z", stunden: 23)
        print("sommerzeit-23h")
        try tagesgrenze("2026-10-24T22:00:00Z", stunden: 25)
        print("winterzeit-25h")
        #endif
    }

    #if ZIEL
    static func migrieren() throws {
        NotebookStore.ordner = "seiten"
        var alt = try Lesezeichen.load()
        guard alt.profil == .vogel, alt.seiten == seiten else { throw Fehler.seiten }
        for profil in Reiseprofil.allCases {
            alt.profil = profil
            guard alt.weg == nil, alt.zeit == Reisezeit() else { throw Fehler.vorgabe }
        }
        alt.weg = .zug
        alt.zeit.handschrift = false
        try alt.save()
        let neu = try Lesezeichen.load()
        guard neu.seiten == seiten, neu.weg == .zug, !neu.zeit.handschrift else { throw Fehler.wechsel }
        print("lesen-ohne-wege")

        NotebookStore.ordner = "wege"
        var buch = try Lesezeichen.load()
        var erwartet = seiten
        erwartet[.hase] = .lernreise
        guard buch.profil == .hase, buch.seiten == erwartet else { throw Fehler.seiten }
        let wege: [Reiseprofil: Reiseweg] = [.fuchs: .zug, .vogel: .schiff, .hase: .zug]
        for profil in Reiseprofil.allCases {
            buch.profil = profil
            guard buch.weg == wege[profil], buch.zeit == Reisezeit() else { throw Fehler.weg }
        }
        print("lesen-mit-wegen")

        let datum = Date(timeIntervalSince1970: 1_800_000_000)
        buch.profil = .vogel
        buch.zeit.grenze = .zehn
        buch.profil = .fuchs
        buch.zeit.grenze = .fünf
        buch.zeit.handschrift = false
        guard buch.zeit.reservieren(am: datum)?.dauer == 5 else { throw Fehler.verbrauch }
        try buch.save()
        var geladen = try Lesezeichen.load()
        guard geladen.profil == .fuchs, geladen.seiten == erwartet,
              geladen.zeit.rest == 295, !geladen.zeit.handschrift else { throw Fehler.vorgabe }
        geladen.profil = .vogel
        guard geladen.zeit.rest == 600, geladen.zeit.handschrift else { throw Fehler.vorgabe }
        geladen.profil = .hase
        guard geladen.zeit == Reisezeit() else { throw Fehler.vorgabe }
        for profil in Reiseprofil.allCases {
            geladen.profil = profil
            guard geladen.weg == wege[profil] else { throw Fehler.weg }
        }
        print("drei-profile")

        geladen.profil = .fuchs
        guard let lauf = geladen.zeit.reservieren(am: datum) else { throw Fehler.verbrauch }
        geladen.zeit.pausieren(lauf, aktiv: 2.25)
        try geladen.save()
        let weiter = try Lesezeichen.load()
        guard weiter.zeit.rest == 292.75 else { throw Fehler.verbrauch }
        print("neustart-und-pause")

        var stand = weiter
        for _ in 0..<58 {
            guard stand.zeit.reservieren(am: datum)?.dauer == 5 else { throw Fehler.verbrauch }
        }
        guard stand.zeit.reservieren(am: datum)?.dauer == 2.75 else { throw Fehler.verbrauch }
        try stand.save()
        var abgelaufen = try Lesezeichen.load()
        guard abgelaufen.zeit.rest == 0, abgelaufen.zeit.reservieren(am: datum) == nil,
              abgelaufen.zeit.reservieren(am: datum.addingTimeInterval(-86400)) == nil else {
            throw Fehler.verbrauch
        }
        abgelaufen.profil = .vogel
        guard abgelaufen.zeit.rest == 600 else { throw Fehler.vorgabe }
        print("limit-nach-neustart")
    }

    static func vorgabe(_ grenze: Int, _ sekunden: Int) -> String {
        """
        {"profil":"original","seiten":[],"vorgaben":["original",
          {"handschrift":false,"grenze":\(grenze),"sekunden":\(sekunden)}]}
        """
    }

    static func ablehnen(_ text: String, _ id: String) throws {
        NotebookStore.ordner = "leer"
        let url = try NotebookStore.datei
        let daten = Data(text.utf8)
        try daten.write(to: url, options: .atomic)
        do {
            _ = try Lesezeichen.load()
            throw Fehler.akzeptiert
        } catch is DecodingError {
            guard try Data(contentsOf: url) == daten else { throw Fehler.verändert }
        }
        print(id)
    }

    static func tagesgrenze(_ utc: String, stunden: Int) throws {
        // Feste UTC-Zeitpunkte. Das erwartete Tagesende wird unabhängig
        // von der Zeitzonenlogik der App mit 23 bzw. 25 Stunden berechnet.
        let start = try Date(utc, strategy: .iso8601)
        let ende = start.addingTimeInterval(TimeInterval(stunden * 3600))
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        for _ in 0..<60 {
            guard zeit.reservieren(am: start)?.dauer == 5 else { throw Fehler.verbrauch }
        }
        guard zeit.rest == 0, zeit.reservieren(am: ende.addingTimeInterval(-1)) == nil,
              zeit.reservieren(am: ende)?.dauer == 5, zeit.rest == 295 else { throw Fehler.kalender }
    }
    #endif
}
