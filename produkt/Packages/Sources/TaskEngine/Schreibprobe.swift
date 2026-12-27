import Foundation

/// Der Vergleich benennt ausschliesslich ein Textmerkmal oder eine bekannte
/// Formulierung. Unbekannte Varianten bleiben offen, auch nach einer Hilfe.
public struct Schreibprobe: Sendable, Equatable, Identifiable {
    public enum Ergebnis: Equatable, Sendable {
        case leer, zuLang, wortlaut, genau, gegenbeispiel, zeichen, schreibung, offen
    }

    public let id: String
    public let frage: String
    public let muster: String
    public let varianten: [String]
    public let gegenbeispiel: String
    public let erklärung: String
    public let tipp: String
    public let genau: Bool

    public static func aufgabe(_ id: String) -> Self? { katalog[id] }

    private static let katalog: [String: Self] = {
        var fragen = [String: Self]()
        for zeile in schreibauftraege.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
            guard f.count == 8, f.indices.allSatisfy({ $0 == 3 || !f[$0].isEmpty }),
                  ["genau", "wortlaut"].contains(f[7]), fragen[f[0]] == nil else { return [:] }
            let weitere = f[3].split(separator: "~").map { $0.trimmingCharacters(in: .whitespaces) }
            let probe = Self(id: f[0], frage: f[1], muster: f[2], varianten: weitere, gegenbeispiel: f[4],
                             erklärung: f[5], tipp: f[6], genau: f[7] == "genau")
            guard probe.prüfen(f[4]) == .gegenbeispiel else { return [:] }
            fragen[f[0]] = probe
        }
        return fragen
    }()

    private static func wortfolge(_ text: String) -> String {
        var wert = text.lowercased().replacingOccurrences(of: "’", with: "'")
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
        if let letztes = wert.last, ".?!".contains(letztes) { wert.removeLast() }
        return wert.trimmingCharacters(in: .whitespaces)
    }

    public func prüfen(_ text: String) -> Ergebnis {
        guard text.utf8.count <= 1_024 && text.count <= 240 else { return .zuLang }
        let eingabe = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !eingabe.isEmpty else { return .leer }
        let gültig = [muster] + varianten
        if genau {
            if gültig.contains(eingabe) { return .genau }
            if gegenbeispiel == eingabe { return .gegenbeispiel }
        }
        let wörter = Self.wortfolge(eingabe)
        if gültig.contains(where: { Self.wortfolge($0) == wörter }) { return genau ? .schreibung : .wortlaut }
        if !genau && wörter == Self.wortfolge(gegenbeispiel) { return .gegenbeispiel }
        let sprache = Locale(identifier: "de_CH")
        if gültig.contains(where: {
            Self.wortfolge($0).compare(wörter, options: .diacriticInsensitive, locale: sprache) == .orderedSame
        }) { return .zeichen }
        return .offen
    }

    public func hinweis(_ ergebnis: Ergebnis) -> String {
        switch ergebnis {
        case .leer: "Schreib zuerst deine Idee ins Feld."
        case .zuLang: "Versuche es mit einem kurzen Text mit höchstens 240 Zeichen."
        case .genau: "Dein Text stimmt mit einer hinterlegten Schreibweise überein."
        case .wortlaut: "Die Wörter passen zu einer der hinterlegten Antworten. Grossschreibung und Schlusszeichen bleiben hier offen."
        case .gegenbeispiel: erklärung
        case .zeichen: "Schau auf die Zeichen über oder unter den Buchstaben. Ein Akzent oder Umlaut kann den Sinn ändern."
        case .schreibung: "Die Wörter sehen ähnlich aus. Vergleiche Grossschreibung, Abstände, Apostrophe und Satzzeichen."
        case .offen: "Diesen Wortlaut kenne ich hier nicht. Vergleiche mit dem Beispiel. Hast du dasselbe mit anderen Worten gesagt?"
        }
    }
}
