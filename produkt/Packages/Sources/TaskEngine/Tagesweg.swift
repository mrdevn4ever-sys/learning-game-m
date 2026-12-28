import Foundation

/// Eine redaktionelle Verbindung zur Arbeit in einer Station. Der Lehrplancode
/// gehört zur Station. Das Tagesziel übernimmt keine Beurteilung von dort.
public struct Tagesweg: Sendable, Equatable, Identifiable {
    struct Inhalt: Sendable, Decodable {
        let ziel, code, bruecke, einstieg, vergleich, knacknuss, weg: String
    }
    public enum Art: String, Codable, Sendable, CaseIterable {
        case einstieg, knacknuss
        public var titel: String { self == .einstieg ? "Einfach anfangen" : "Knacknuss" }
    }

    public let ort: Reisekanton
    public let frage: Freifrage
    public let station: Lernstation
    public let verbindung: String
    private let einstieg, vergleich, knacknuss, weg: String
    public var id: String { frage.id }
    public func aufgabe(_ art: Art) -> String { art == .einstieg ? einstieg : knacknuss }
    public func beispiel(_ art: Art) -> String { art == .einstieg ? vergleich : weg }

    public var bezug: String? {
        guard let zeile = Self.aufbauten[ort]?[station.code] else { return nil }
        let blatt = zeile.seiten.map(String.init).joined(separator: ", ")
        return "Verbundene Station · \(station.titel) · \(station.code)\n" +
            "\(zeile.thema) · Ausgabe \(zeile.ausgabe) · PDF-Blatt \(blatt)\n\(zeile.url)"
    }

    private static let aufbauten: [Reisekanton: [String: Primarstufen.Aufbau]] = {
        var daten = [Reisekanton: [String: Primarstufen.Aufbau]]()
        for ort in Reisekanton.allCases {
            guard let lehrplan = Primarstufen.für(ort) else { return [:] }
            for reihe in lehrplan.zeilen {
                for stufe in reihe.stufen {
                    let code = reihe.verweis(stufe)
                    guard daten[ort]?[code] == nil else { return [:] }
                    daten[ort, default: [:]][code] = reihe
                }
            }
        }
        return daten
    }()

    static func lesen(_ daten: Data) -> [Reisekanton: [String: Self]] {
        guard let texte = try? JSONDecoder().decode([Inhalt].self, from: daten), texte.count == 155 else { return [:] }
        var pläne = [Reisekanton: [String: Self]]()
        var einmal = Set<String>()
        for z in texte {
            guard let f = Freifrage.finden(z.ziel), let s = Lernstation.finden(z.code),
                  s.klasse == f.klasse, s.fach == f.fach || (f.fach == .bne && s.forschen),
                  [z.bruecke, z.einstieg, z.vergleich, z.knacknuss, z.weg].allSatisfy({
                      (12...180).contains($0.count) && einmal.insert($0).inserted
                  }) else { return [:] }
            var eingesetzt = false
            for ort in Reisekanton.allCases where s.passt(in: ort) && ort.fächer(stufe: f.klasse).contains(f.fach) {
                guard pläne[ort]?[z.ziel] == nil, let quelle = aufbauten[ort]?[s.code],
                      !quelle.seiten.isEmpty, !quelle.url.isEmpty else { return [:] }
                pläne[ort, default: [:]][f.id] = Self(ort: ort, frage: f, station: s, verbindung: z.bruecke,
                    einstieg: z.einstieg, vergleich: z.vergleich, knacknuss: z.knacknuss, weg: z.weg)
                eingesetzt = true
            }
            if !eingesetzt { return [:] }
        }
        guard pläne[.luzern]?.count == 142, pläne[.bern]?.count == 143 else { return [:] }
        return pläne
    }

    private static let pläne = lesen(Data(inhalt.utf8))

    public static func finden(_ ziel: String, ort: Reisekanton) -> Self? { pläne[ort]?[ziel] }
    public static func angebot(_ ort: Reisekanton, klasse: Int) -> [Self] {
        ort.fächer(stufe: klasse).flatMap { fach -> [Self] in
            guard let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: ort) else { return [] }
            return pfad.abschnitte.compactMap { finden($0.id, ort: ort) }
        }
    }
}
