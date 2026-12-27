import Foundation

/// Feste, redaktionelle Texte. Die Quellenadresse wird ausschliesslich als
/// Text für den geschützten Bericht ausgeliefert. Keine Abfrage im Netz.
public struct Wissenskarte: Decodable, Sendable, Identifiable, Equatable {
    public let id, titel, frage, kurz, anders, warum, irrtum, richtig, probiere, probe: String
    public let begriffe, weiter: [String]
    public let quelle, url, beleg, stand: String
    public static let fassung = "Wissen 1"

    public static let alle: [Self] = {
        guard let werte = try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8)),
              werte.count == 24, Set(werte.map(\.id)).count == werte.count,
              werte.allSatisfy({ w in
                  w.weiter.count == 2 && Set(w.weiter).count == 2 &&
                  !w.weiter.contains(w.id) && w.weiter.allSatisfy { id in werte.contains { $0.id == id } }
              }) else { return [] }
        return werte
    }()

    public var verwandte: [Self] {
        weiter.compactMap { id in Self.alle.first { $0.id == id } }
    }

    public var herkunft: String { "\(quelle) · \(Self.fassung) · \(stand)" }

    private static let fragen: [String: [Fragefaden]] = {
        var werte = [String: [Fragefaden]]()
        func eintragen(_ text: String, _ karte: Self, _ sicht: Fragefaden.Sicht) {
            let f = Fragefaden(karte, sicht: sicht)
            let satz = Lernsuche.teile(text).joined(separator: " ")
            if !werte[satz, default: []].contains(f) { werte[satz, default: []].append(f) }
        }
        for karte in alle {
            for wort in karte.begriffe + [karte.titel] {
                let wörter = Lernsuche.teile(wort)
                if let erstes = wörter.first, ["warum", "wie", "was", "welche"].contains(erstes) {
                    let sicht: Fragefaden.Sicht = erstes == "welche" ? .kurz : .warum
                    eintragen(wort, karte, sicht)
                    if erstes == "warum" {
                        for synonym in ["wieso", "weshalb"] {
                            eintragen(([synonym] + wörter.dropFirst()).joined(separator: " "), karte, sicht)
                        }
                    }
                    continue
                }
                for anfang in ["", "was bedeutet ", "was ist ", "was sind ", "erkläre ", "erkläre mir ",
                               "was ist ein ", "was ist eine ", "was ist der ", "was ist die ", "was ist das ",
                               "was sind die ", "was heisst "] {
                    eintragen(anfang + wort, karte, .kurz)
                }
            }
            for (frage, sicht) in [(karte.frage, Fragefaden.Sicht.warum), (karte.irrtum, .irrtum)] {
                eintragen(frage, karte, sicht)
                let wörter = Lernsuche.teile(frage)
                if let erstes = wörter.first, ["warum", "wieso", "weshalb"].contains(erstes) {
                    for synonym in ["warum", "wieso", "weshalb"] {
                        eintragen(([synonym] + wörter.dropFirst()).joined(separator: " "), karte, sicht)
                    }
                }
            }
        }
        return werte
    }()

    static func suche(_ text: String, ähnlich: Bool) -> (funde: [Fragefaden], fragen: [Self]) {
        guard text.allSatisfy({ $0.isLetter || $0.isWhitespace || $0.isNumber || "?!.,-«»’'/".contains($0) })
        else { return ([], []) }
        let satz = Lernsuche.teile(text).joined(separator: " ")
        if let wert = fragen[satz] { return (wert, []) }
        guard ähnlich, (4...32).contains(satz.count), !satz.contains(" ") else { return ([], []) }
        return ([], alle.filter { k in
            k.begriffe.contains { wort in
                let kürzel = Lernsuche.teile(wort).joined(separator: " ")
                return !kürzel.contains(" ") && Lernsuche.ähnlich(kürzel, satz)
            }
        })
    }
}

/// Behält genau einen gewählten Inhalt. Kein Suchtext, kein Verlauf,
/// kein Schreibzugriff auf Lernstand, Aufgaben oder Journal.
public struct Fragefaden: Sendable, Equatable {
    public enum Sicht: String, Sendable, CaseIterable {
        case kurz, anders, warum, irrtum, zeigen
        public var titel: String {
            switch self {
            case .kurz: "Kurz gesagt"
            case .anders: "Sag es anders"
            case .warum: "Warum?"
            case .irrtum: "Stimmt das?"
            case .zeigen: "Zeig es mir"
            }
        }
        public var symbol: String {
            switch self {
            case .kurz: "text.quote"
            case .anders: "bubble.left.and.bubble.right"
            case .warum: "questionmark.circle"
            case .irrtum: "checkmark.circle"
            case .zeigen: "hand.draw"
            }
        }
    }

    public let karte: Wissenskarte?
    public let seite: Lernsuche.Treffer?
    public let sicht: Sicht
    public var titel: String { karte?.titel ?? seite?.titel ?? "" }
    public var quelle: String { karte?.herkunft ?? seite?.quelle ?? "" }
    public var fach: Reisefach { seite?.lektion.fach ?? .nmg }
    public var auswahl: [Sicht] {
        if karte != nil { return Sicht.allCases }
        return [.kurz, .anders, .zeigen]
    }

    public init(_ karte: Wissenskarte, sicht: Sicht = .kurz) {
        self.karte = karte
        self.sicht = sicht
        seite = nil
    }

    public init(_ seite: Lernsuche.Treffer) {
        self.init(seite, sicht: .kurz)
    }

    private init(_ seite: Lernsuche.Treffer, sicht: Sicht) {
        self.seite = seite
        self.sicht = sicht
        karte = nil
    }

    public func wechseln(_ sicht: Sicht) -> Self {
        if let karte { return Self(karte, sicht: sicht) }
        if let seite { return Self(seite, sicht: sicht) }
        return self
    }

    static func anschluss(_ text: String) -> Sicht? {
        guard text.utf8.count <= 600, text.count <= 160,
              text.allSatisfy({ $0.isLetter || $0.isWhitespace || "?!.,’'".contains($0) }) else { return nil }
        let satz = Lernsuche.teile(text).filter { $0 != "bitte" }.joined(separator: " ")
        switch satz {
        case "kurz", "kurzer", "nochmal kurz", "kurz gesagt", "einfach erklaren", "sag es kurz",
             "noch einfacher", "erklar es einfacher", "erklare es einfacher": return .kurz
        case "anders", "sag es anders", "sags anders", "sag s anders", "sag das anders", "sag es mir anders",
             "anders erklaren", "erklare es anders", "erklare mir das anders", "erklar es anders", "erklar mir das anders",
             "ich verstehe es nicht", "ich verstehe das nicht", "ein beispiel", "zum beispiel",
             "zeig mir ein beispiel", "nenn mir ein beispiel": return .anders
        case "warum", "wieso", "weshalb", "warum denn", "warum ist das so", "wieso ist das so",
             "wie kommt das", "genauer", "erzahl mir mehr": return .warum
        case "stimmt das", "stimmt das wirklich", "gegenbeispiel", "was stimmt nicht": return .irrtum
        case "zeig es mir", "zeig mir das", "zeigs mir", "zeig s mir", "wie kann ich das sehen", "ausprobieren",
             "selbst probieren", "zeig mir wie", "wie geht das": return .zeigen
        default: return nil
        }
    }

    public var text: String {
        if let k = karte {
            switch sicht {
            case .kurz: return k.kurz
            case .anders: return k.anders
            case .warum: return k.frage + "\n\n" + k.warum
            case .irrtum: return k.irrtum + "\n\n" + k.richtig
            case .zeigen: return k.probiere
            }
        }
        guard let s = seite else { return "" }
        switch sicht {
        case .kurz: return s.erklärung
        case .anders:
            switch s.art {
            case .bildTeilen:
                return "Ein Kind möchte sein Gesicht nicht im Gruppenchat sehen. Das Klassenfoto bleibt bei dir."
            case .bruchvergleich:
                return "Nimm zwölf gleich grosse Stücke. Ein Drittel davon sind vier Stücke. Ein Viertel sind nur drei."
            case .wort(let wort):
                return "Versuche die andere Richtung. Wie sagst du «\(wort.deutsch)» auf \(s.lektion.fach.titel)?"
            case .kurzantwort:
                return "Zum Weiterlesen aus «\(s.lektion.titel)»\n\n" + s.lektion.beispiel
            default: return s.lektion.beispiel
            }
        case .zeigen: return s.ziel
        case .warum:
            if s.art == .begründung || s.art == .bruchvergleich { return s.erklärung }
            return "Die Seite begründet das nicht ausdrücklich. Schau mit deiner Lehrperson nach, welche Erklärung zum Beispiel passt.\n\n" + s.erklärung
        case .irrtum:
            return "Das kann ich hier nicht sicher beurteilen. Vergleiche deine Vermutung mit diesem Text und frage deine Lehrperson.\n\n" + s.erklärung
        }
    }

    public var vergleich: String? {
        if sicht == .zeigen, let karte { return karte.probe }
        if sicht == .anders, let seite, case .wort(let wort) = seite.art { return wort.original }
        return nil
    }
}

public extension Lernsuche {
    struct Auskunft: Equatable, Sendable {
        public let antwort: Ergebnis
        public let sprache, sachwissen: [Lernstation]
        public let stellen: [Lesestelle]
        public let faden: Fragefaden?
        public let auswahl: [Wissenskarte]
        public let fortsetzung: Bool

        fileprivate init(_ antwort: Ergebnis, sprache: [Lernstation] = [], sachwissen: [Lernstation] = [],
                         stellen: [Lesestelle] = [], faden: Fragefaden? = nil, auswahl: [Wissenskarte] = [],
                         fortsetzung: Bool = false) {
            self.antwort = antwort
            self.sprache = sprache
            self.sachwissen = sachwissen
            self.stellen = stellen
            self.faden = faden
            self.auswahl = auswahl
            self.fortsetzung = fortsetzung
        }
    }

    /// Persönliche, zeitabhängige und sensible Eingaben beenden den alten
    /// Zusammenhang vor jeder Fortsetzung. Mehrdeutigkeit erfordert Auswahl.
    func auskunft(_ text: String, nach vorher: Fragefaden? = nil) -> Auskunft {
        let fund = nachschlagen(text)
        switch fund.antwort {
        case .gefunden, .unbekannt, .nachfragen, .ähnlich: break
        default: return Auskunft(fund.antwort)
        }
        guard (1...6).contains(klasse) else { return Auskunft(.unbekannt) }
        if let vorher, let sicht = Fragefaden.anschluss(text) {
            if let seite = vorher.seite,
               !kantonsseite(seite.lektion) { return Auskunft(.unbekannt) }
            return Auskunft(.unbekannt, faden: vorher.wechseln(sicht), fortsetzung: true)
        }
        let unsicher: Bool
        switch fund.antwort {
        case .unbekannt, .ähnlich: unsicher = fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty
        default: unsicher = false
        }
        let wissen = Wissenskarte.suche(text, ähnlich: unsicher)
        if wissen.funde.count == 1, let faden = wissen.funde.first {
            // Eine vollständige Warum- oder Irrtumsfrage hat einen präzisen
            // Beleg. Kein zusätzlicher Zufallstreffer aus der Volltextsuche.
            if faden.sicht != .kurz { return Auskunft(.unbekannt, faden: faden) }
            // Ein genauer Sachbegriff verdrängt beiläufige Treffer aus
            // Aufträgen. Wortpaare und exakte Titel bleiben erreichbar.
            let kandidaten: [Treffer]
            switch fund.antwort {
            case .gefunden(let t): kandidaten = [t]
            case .nachfragen(let t): kandidaten = t
            default: kandidaten = []
            }
            let passend = kandidaten.filter {
                if case .wort = $0.art { return true }
                return Self.teile($0.lektion.titel) == Self.teile(text)
            }
            let antwort: Ergebnis
            if passend.count == 1, let t = passend.first { antwort = .gefunden(t) }
            else if passend.isEmpty { antwort = .unbekannt }
            else { antwort = .nachfragen(passend) }
            return Auskunft(antwort, sprache: fund.sprache, sachwissen: fund.sachwissen, faden: faden)
        }
        if !wissen.fragen.isEmpty || wissen.funde.count > 1 {
            return Auskunft(fund.antwort, sprache: fund.sprache, sachwissen: fund.sachwissen,
                            stellen: fund.stellen, auswahl: wissen.fragen + wissen.funde.compactMap(\.karte))
        }
        let faden: Fragefaden?
        if case .gefunden(let seite) = fund.antwort { faden = Fragefaden(seite) } else { faden = nil }
        return Auskunft(fund.antwort, sprache: fund.sprache, sachwissen: fund.sachwissen,
                        stellen: fund.stellen, faden: faden)
    }

    private func kantonsseite(_ seite: Lernlektion) -> Bool {
        ort.fächer(stufe: klasse).contains(seite.fach) &&
        Lernmaterial.fachthemen(fach: seite.fach, stufe: seite.stufe, kanton: ort).contains(seite)
    }
}
