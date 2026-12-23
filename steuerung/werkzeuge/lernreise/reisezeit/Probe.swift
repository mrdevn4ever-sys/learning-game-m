import Foundation
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

// Feste UTC-Zeitpunkte und von Hand bestimmte Sollwerte. Keine Systemuhr.
private enum Fehler: Error { case zeit, dauer, erwartung(Int), aufruf }

private func utc(_ wert: String) throws -> Date {
    guard let datum = ISO8601DateFormatter().date(from: wert) else { throw Fehler.zeit }
    return datum
}

private func prüfen(_ bedingung: Bool, zeile: Int = #line) throws {
    guard bedingung else { throw Fehler.erwartung(zeile) }
}

private func konto(_ grenze: Reisezeit.Grenze = .fünf) -> Reisezeit {
    var zeit = Reisezeit()
    zeit.grenze = grenze
    return zeit
}

@discardableResult
private func buchen(_ zeit: inout Reisezeit, _ datum: Date, dauer: Double = 5) throws -> Reisezeit.Abschnitt {
    guard let teil = zeit.reservieren(am: datum), teil.dauer == dauer else { throw Fehler.dauer }
    return teil
}

private func laden<T: Codable>(_ wert: T) throws -> T {
    try JSONDecoder().decode(T.self, from: JSONEncoder().encode(wert))
}

private func zeitwechsel(_ start: String, _ davor: String, _ danach: String,
                         _ ende: String, _ folgetag: String) throws {
    var zeit = konto()
    try buchen(&zeit, utc(start))
    try prüfen(zeit.rest == 295)
    try buchen(&zeit, utc(davor))
    try prüfen(zeit.rest == 290)
    zeit = try laden(zeit)
    try buchen(&zeit, utc(danach))
    try prüfen(zeit.rest == 285)
    try buchen(&zeit, utc(ende))
    try prüfen(zeit.rest == 280)
    try buchen(&zeit, utc(folgetag))
    try prüfen(zeit.rest == 295)
}

private func fall(_ name: String, _ test: () throws -> Void) {
    do {
        try test()
        print(name)
    } catch {
        // Keine gespeicherten Werte, Pfade oder Fehlermeldungen aus Foundation ausgeben.
        let ort: String
        if case Fehler.erwartung(let zeile) = error { ort = " (Zeile \(zeile))" }
        else { ort = "" }
        FileHandle.standardError.write(Data("Fehlgeschlagen: \(name)\(ort)\n".utf8))
        exit(1)
    }
}

@main
private struct Probe {
    static func main() throws {
        let mittag = try utc("2026-06-12T10:00:00Z")
        let gestern = try utc("2026-06-11T10:00:00Z")
        let folgetag = try utc("2026-06-12T22:00:00Z")
        let datei = URL(fileURLWithPath: "reservierung.json")
        if CommandLine.arguments.dropFirst() == ["--abbruch"] {
            var zeit = konto()
            let erster = try buchen(&zeit, mittag)
            zeit.pausieren(erster, aktiv: 2.5)
            try buchen(&zeit, mittag.addingTimeInterval(10))
            try JSONEncoder().encode(zeit).write(to: datei, options: .withoutOverwriting)
            _exit(73) // Ohne Pause und ohne Aufräumen der Prozesslaufzeit beenden.
        }
        guard CommandLine.arguments.dropFirst() == ["--pruefen"] else { throw Fehler.aufruf }

        fall("neustart") {
            var zeit = try JSONDecoder().decode(Reisezeit.self, from: Data(contentsOf: datei))
            try prüfen(zeit.grenze == .fünf && zeit.rest == 292.5)
            let nächster = try buchen(&zeit, mittag.addingTimeInterval(20))
            zeit.pausieren(nächster, aktiv: 0.75)
            try prüfen(zeit.rest == 291.75)
        }

        fall("sommerzeit-23h") {
            try zeitwechsel("2026-03-28T23:00:00Z", "2026-03-29T00:59:55Z",
                            "2026-03-29T01:00:00Z", "2026-03-29T21:59:55Z", "2026-03-29T22:00:00Z")
        }
        fall("winterzeit-25h") {
            try zeitwechsel("2026-10-24T22:00:00Z", "2026-10-25T00:59:55Z",
                            "2026-10-25T01:00:00Z", "2026-10-25T22:59:55Z", "2026-10-25T23:00:00Z")
        }
        fall("datum-zurueck") {
            var zeit = konto()
            try buchen(&zeit, mittag)
            let a = try buchen(&zeit, gestern)
            zeit.pausieren(a, aktiv: 1.5)
            try prüfen(zeit.rest == 293.5)
            zeit = try laden(zeit)
            let b = try buchen(&zeit, gestern.addingTimeInterval(60))
            zeit.pausieren(b, aktiv: 0.125)
            try prüfen(zeit.rest == 293.375)
            try buchen(&zeit, mittag.addingTimeInterval(120))
            try prüfen(zeit.rest == 288.375)
            try buchen(&zeit, folgetag)
            try prüfen(zeit.rest == 295)
        }
        fall("tagessprung") {
            var zeit = konto()
            let alt = try buchen(&zeit, mittag)
            let neu = try buchen(&zeit, utc("2026-08-31T22:00:00Z"))
            zeit.pausieren(alt, aktiv: 0)
            try prüfen(zeit.rest == 295)
            zeit.pausieren(neu, aktiv: 3)
            try prüfen(zeit.rest == 297)
            try buchen(&zeit, utc("2026-09-01T00:00:00Z"))
            try prüfen(zeit.rest == 292)
        }
        fall("pausen") {
            var zeit = konto()
            let a = try buchen(&zeit, mittag)
            zeit.pausieren(a, aktiv: 0)
            try prüfen(zeit.rest == 300)
            let b = try buchen(&zeit, mittag.addingTimeInterval(30))
            zeit.pausieren(b, aktiv: 4.75)
            zeit.pausieren(b, aktiv: 1)
            try prüfen(zeit.rest == 295.25)
            let c = try buchen(&zeit, mittag.addingTimeInterval(90))
            for ungültig in [-1.0, .infinity, .nan, 5, 6] {
                zeit.pausieren(c, aktiv: ungültig)
                try prüfen(zeit.rest == 290.25)
            }
        }
        fall("rest-und-sperre") {
            var zeit = konto()
            let a = try buchen(&zeit, mittag)
            zeit.pausieren(a, aktiv: 3.75)
            for i in 1...59 { try buchen(&zeit, mittag.addingTimeInterval(Double(i * 5))) }
            try prüfen(zeit.rest == 1.25)
            let rest = try buchen(&zeit, mittag.addingTimeInterval(300), dauer: 1.25)
            zeit.pausieren(rest, aktiv: 0.75)
            try prüfen(zeit.rest == 0.5)
            try buchen(&zeit, mittag.addingTimeInterval(305), dauer: 0.5)
            zeit = try laden(zeit)
            try prüfen(zeit.rest == 0)
            try prüfen(zeit.reservieren(am: gestern) == nil)
            try prüfen(zeit.reservieren(am: mittag.addingTimeInterval(600)) == nil)
            try buchen(&zeit, folgetag)
            try prüfen(zeit.rest == 295)
        }
        fall("getrennte-profile") {
            var profile = [konto(), konto(.zehn), Reisezeit()]
            profile[0].handschrift = false
            try buchen(&profile[0], mittag)
            let b = try buchen(&profile[1], mittag.addingTimeInterval(30))
            profile[1].pausieren(b, aktiv: 2)
            profile = try laden(profile)
            try prüfen(profile.map(\.rest) == [295, 598, nil])
            try prüfen(profile.map(\.handschrift) == [false, true, true])
            try prüfen(profile[2].reservieren(am: mittag) == nil)
            try buchen(&profile[1], folgetag)
            try prüfen(profile.map(\.rest) == [295, 595, nil])
        }
        fall("limitwechsel") {
            var zeit = konto(.zehn)
            for i in 0..<61 { try buchen(&zeit, mittag.addingTimeInterval(Double(i * 5))) }
            try prüfen(zeit.rest == 295)
            zeit.grenze = .fünf
            try prüfen(zeit.rest == 0 && zeit.reservieren(am: mittag.addingTimeInterval(310)) == nil)
            zeit.grenze = .unbegrenzt
            try prüfen(zeit.rest == nil && zeit.reservieren(am: mittag.addingTimeInterval(320)) == nil)
            zeit = try laden(zeit)
            zeit.grenze = .fünfzehn
            try prüfen(zeit.rest == 595)
            zeit.grenze = .dreissig
            try prüfen(zeit.rest == 1495)
            zeit.grenze = .sechzig
            try prüfen(zeit.rest == 3295)
        }
    }
}
