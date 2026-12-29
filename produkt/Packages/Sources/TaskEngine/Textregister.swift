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

    /// Flüchtige Leseübung ohne Antwortschlüssel der Stationskontrolle.
    /// Sie trägt weder eine freie Ausführung noch eine Hörleistung ins Heft ein.
    struct Nachleseblatt: Sendable, Equatable {
        public struct Abschnitt: Sendable, Equatable, Identifiable {
            public let id, titel, text: String
            public let fach: Reisefach
            public let original: Bool

            public var stimmen: [Sprachstück] {
                if original { return [Sprachstück(text: text, fach: fach)] }
                return Sprachstück.anweisung(text, fach: fach)
            }
        }

        public let stelle: Lesestelle
        private let teile: [Abschnitt]
        private var sprung: Int?
        private let melodie: String?
        public func klang() -> Data? {
            guard jetzt.id == "auftrag", let melodie else { return nil }
            return Klangraster(motiv: melodie, versuch: 1)?.klang(.vorlage)
        }
        public var mitMusik: Bool { jetzt.id == "auftrag" && melodie != nil }
        public private(set) var index = 0
        public var jetzt: Abschnitt { teile[index] }
        public var nächsterTitel: String? { index + 1 < teile.count ? teile[index + 1].titel : nil }
        public var anzahl: Int { teile.count }

        public init?(_ fund: Lesestelle, kanton: Reisekanton, stufe: Int) {
            guard (1...6).contains(stufe), let s = Lernstation.finden(fund.code),
                  s.passt(in: kanton), !s.fremdsprache || s.klasse <= stufe,
                  fund == Lesestelle(s) else { return nil }
            stelle = fund
            melodie = s.motiv
            var liste = [Abschnitt]()
            func einfügen(_ id: String, _ titel: String, _ text: String, vorlage: Bool = false) {
                liste.append(Abschnitt(id: id, titel: titel, text: text, fach: s.fach, original: vorlage))
            }
            var ziel = [s.ziel]
            if s.sportplanung { ziel.insert(s.planhinweis, at: 0) }
            if s.werkstation { ziel.insert(s.werkhinweis, at: 0) }
            if let vorwissen = s.vorwissen { ziel.append(vorwissen) }
            einfügen("ziel", "Darum geht es", ziel.joined(separator: "\n\n"))
            if let impuls = s.impuls {
                einfügen("vorlage", s.forschen ? "Was vermutest du?" : "Zum Lesen oder Hören",
                         impuls, vorlage: s.fremdsprache)
            }
            if let befund = s.befund { einfügen("beobachtung", "Was fällt dir auf?", befund) }
            var auftrag = [s.auftrag]
            if let ideen = s.ideen { auftrag += ideen }
            if let merkmal = s.merkmal { auftrag.append(merkmal) }
            if let folge = s.folge, folge.count == 3 {
                auftrag += ["Welcher Schritt kommt zuerst? Ordne die drei Karten im Kopf.",
                            folge[1], folge[2], folge[0]]
            }
            if let motiv = s.motiv {
                let töne = motiv.map { $0 == "-" ? "Pause" : String($0) }
                auftrag.append("Zum Mitlesen, Schlag für Schlag\n" + töne.joined(separator: " · "))
            }
            einfügen("auftrag", "Versuche es selbst", auftrag.joined(separator: "\n\n"))
            einfügen("tipp", "Ein Tipp", s.tipp)
            einfügen("schritt", "Ein erster Schritt", s.schritt)
            einfügen("beispiel", "Ein Beispiel", s.beispiel)
            einfügen("wechsel", "Probiere eine andere Aufgabe", s.wechsel)
            einfügen("vergleich", "Eine Idee zum Vergleichen", s.pruefen)
            guard liste.allSatisfy({ !$0.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
            else { return nil }
            teile = liste
        }

        /// Ein Doppeltipp auf eine alte Seite darf nie zwei Hilfen aufdecken.
        @discardableResult public mutating func blättern(von id: String, vorwärts: Bool) -> Bool {
            let ziel = index + (vorwärts ? 1 : -1)
            guard jetzt.id == id, teile.indices.contains(ziel) else { return false }
            if !vorwärts, id == "wechsel", let ausgelassen = sprung {
                index = ausgelassen
                sprung = nil
            } else {
                index = ziel
            }
            return true
        }

        @discardableResult public mutating func selbstVersuchen(von id: String) -> Bool {
            guard jetzt.id == id, ["auftrag", "tipp", "schritt"].contains(id),
                  let i = teile.firstIndex(where: { $0.id == "wechsel" }) else { return false }
            sprung = index
            index = i
            return true
        }
    }

    /// Der erste Zugriff kann beim Aufbau der Suche ausserhalb der
    /// Oberfläche stattfinden. Der gemeinsame Index enthält keine Anfragen.
    static func lerntexteOrdnen() { _ = Textregister.gemeinsam }
}

public extension Lernsuche.Lesestelle {
    init(_ station: Lernstation) {
        self.init(code: station.code, fach: station.fach, klasse: station.klasse,
                  titel: station.titel, text: station.wissen)
    }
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
                    stelle: .init(s),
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
