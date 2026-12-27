import Foundation

/// Der Index umfasst nur Titel und feste Wissenstexte. Lösungsfelder,
/// Beobachtungen, persönliche Entwürfe und Eingaben bleiben ausserhalb.
public extension Lernsuche {
    struct Lesestelle: Sendable, Equatable, Identifiable {
        public let code: String
        public let fach: Reisefach
        public let klasse: Int
        public let titel, text: String
        public var id: String { code }
        public var quelle: String { "Chnobel · \(fach.titel) · \(klasse). Klasse · \(code)" }
    }

    /// Der erste Zugriff kann beim Aufbau der Suche ausserhalb der
    /// Oberfläche stattfinden. Der gemeinsame Index enthält keine Anfragen.
    static func lerntexteOrdnen() { _ = Textregister.gemeinsam }
}

struct Textregister: Sendable {
    static let gemeinsam = Self()

    private struct Eintrag: Sendable {
        let stelle: Lernsuche.Lesestelle
        let kanton: Reisekanton?
        let titel: String
        let wörterImTitel: Set<String>
        let wörterImText: Set<String>
    }
    private let inhalte: [Eintrag]
    private let stellen: [String: Set<Int>]
    private let kennungen: [String: Int]

    private init() {
        var liste = [Eintrag]()
        var index = [String: Set<Int>]()
        var codes = [String: Int]()
        for fach in Reisefach.allCases {
            for s in Lernstation.liste(fach) {
                let titel = Self.wörter(s.titel)
                let wissen = Set(Self.wörter(s.wissen))
                let n = liste.count
                for wort in wissen.union(titel) { index[wort, default: []].insert(n) }
                codes[s.code.lowercased()] = n
                liste.append(Eintrag(
                    stelle: .init(code: s.code, fach: fach, klasse: s.klasse, titel: s.titel, text: s.wissen),
                    kanton: s.kanton, titel: titel.joined(separator: " "),
                    wörterImTitel: Set(titel), wörterImText: wissen
                ))
            }
        }
        inhalte = liste
        stellen = index
        kennungen = codes
    }

    private static func wörter(_ text: String) -> [String] {
        text.precomposedStringWithCanonicalMapping.lowercased()
            .split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static let weglassen = Set("""
    was wie warum weshalb wieso wozu bitte erkläre erklär erklären bedeutet bedeuten ist sind
    das der die den dem ein eine einen einer einem eines mir zeigt zeige funktioniert funktionieren
    ich du kann kannst finde finden suchen suche lerne lernen und
    """.split(whereSeparator: \.isWhitespace).map(String.init))
    private static let sperren = Set("""
    kein keiner keinen keine keinmal nicht niemals ohne oder nein falsch nie aktuell jetzt heute
    gestern morgen derzeit passwort adresse nachname
    """.split(whereSeparator: \.isWhitespace).map(String.init))

    func finden(_ text: String, ort: Reisekanton, klasse: Int, auslassen: Set<String>) -> [Lernsuche.Lesestelle] {
        guard (1...6).contains(klasse) else { return [] }
        func aktiv(_ e: Eintrag) -> Bool {
            guard !auslassen.contains(e.stelle.code) else { return false }
            guard let kanton = e.kanton else { return true }
            return kanton == ort && e.stelle.klasse <= klasse
        }
        let roh = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if let i = kennungen[roh] { return aktiv(inhalte[i]) ? [inhalte[i].stelle] : [] }
        let teile = Self.wörter(roh)
        let begriffe = Set(teile).subtracting(Self.weglassen)
        guard !begriffe.isEmpty, begriffe.count <= 8, begriffe.isDisjoint(with: Self.sperren),
              begriffe.allSatisfy({ $0.allSatisfy(\.isLetter) }),
              begriffe.contains(where: { $0.count >= 4 }) else { return [] }
        let treffer = begriffe.compactMap { stellen[$0] }.sorted { $0.count < $1.count }
        guard treffer.count == begriffe.count, var schnitt = treffer.first else { return [] }
        for m in treffer.dropFirst() { schnitt.formIntersection(m) }
        let titel = teile.joined(separator: " ")
        let grund = !Set(teile).isDisjoint(with: ["warum", "weshalb", "wieso", "wozu"])
        var resultate = [(rang: Int, abstand: Int, stelle: Lernsuche.Lesestelle)]()
        for i in schnitt {
            let e = inhalte[i]
            guard aktiv(e) else { continue }
            let imText = begriffe.isSubset(of: e.wörterImText)
            let imTitel = begriffe.isSubset(of: e.wörterImTitel)
            guard imText || (imTitel && !grund) else { continue }
            let rang = e.titel == titel ? 0 : (imText && imTitel ? 1 : (imTitel ? 2 : 3))
            resultate.append((rang, abs(klasse - e.stelle.klasse), e.stelle))
        }
        resultate.sort { a, b in
            if a.rang != b.rang { return a.rang < b.rang }
            if a.abstand != b.abstand { return a.abstand < b.abstand }
            return a.stelle.code < b.stelle.code
        }
        return resultate.prefix(5).map(\.stelle)
    }
}
