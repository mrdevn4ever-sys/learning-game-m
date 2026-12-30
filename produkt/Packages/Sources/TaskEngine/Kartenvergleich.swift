import Foundation

/// Nur geprüfte Karten aus der lokalen Bibliothek. Weder die Eingabe noch ein
/// unbelegter Zusammenhang werden in das Ergebnis übernommen.
public struct Kartenvergleich: Equatable, Sendable {
    public struct Aufgabe: Decodable, Equatable, Sendable {
        let eins, zwei: String
        public let frage, lösung: String
    }

    /// Nur die in diesem Vergleich geöffneten Abschnitte.
    public struct Hilfen: Equatable, Sendable {
        public var tipps = false
        public var antwort = false
        public var ersterBeleg = false
        public var zweiterBeleg = false

        public init() {}
    }

    /// Ein Rücksprung von der Einzelkarte. Die Reihenfolge im Vergleich
    /// und der Weg zur Ausgangskarte dürfen sich dabei nicht ändern.
    public struct Rückkehr: Sendable {
        public let paar: Kartenvergleich
        public let hilfen: Hilfen
        public let start: Fragefaden?
        public let rückweg: Wissensrückweg
        private let ziel: Wissenskarte

        public init?(_ paar: Kartenvergleich, zu faden: Fragefaden, hilfen: Hilfen,
                     start: Fragefaden?, rückweg: Wissensrückweg) {
            guard paar.eindeutig, let ziel = faden.karte,
                  ziel == paar.erste.first || ziel == paar.zweite.first else { return nil }
            if let start {
                guard let k = start.karte, Wissensbibliothek.nachID[k.id] == k else { return nil }
            }
            self.paar = paar
            self.hilfen = hilfen
            self.start = start
            self.rückweg = rückweg
            self.ziel = ziel
        }

        public func gilt(für faden: Fragefaden) -> Bool { faden.karte == ziel }
    }

    public let erste, zweite: [Wissenskarte]

    private init(_ erste: [Wissenskarte], _ zweite: [Wissenskarte]) {
        self.erste = erste
        self.zweite = zweite
    }

    public init?(_ a: Wissenskarte, _ b: Wissenskarte) {
        guard a.id != b.id, Wissensbibliothek.nachID[a.id] == a,
              Wissensbibliothek.nachID[b.id] == b else { return nil }
        self.init([a], [b])
    }

    public func wählen(_ karte: Wissenskarte, zuerst: Bool) -> Self? {
        guard Wissensbibliothek.nachID[karte.id] == karte else { return nil }
        return zuerst ? Self([karte], zweite) : Self(erste, [karte])
    }

    public var gleicheKarte: Bool { erste.count == 1 && erste == zweite }
    public var eindeutig: Bool { erste.count == 1 && zweite.count == 1 && !gleicheKarte }
    public var getauscht: Self { Self(zweite, erste) }

    public var aufgabe: Aufgabe? {
        guard eindeutig, let a = erste.first, let b = zweite.first else { return nil }
        return Self.aufgaben[[a.id, b.id]]
    }

    static let aufgaben = prüfen(inhalt)

    static func prüfen(_ text: String) -> [Set<String>: Aufgabe] {
        let bestand = Wissensbibliothek.karten
        let erwartet = Set(bestand.flatMap { k in k.weiter.map { Set([k.id, $0]) } })
        guard let alle = try? JSONDecoder().decode([Aufgabe].self, from: Data(text.utf8)),
              erwartet.count == 120, alle.count == erwartet.count else { return [:] }
        var paare = [Set<String>: Aufgabe]()
        var fragen = Set<String>(), antworten = Set<String>()
        for a in alle {
            let paar: Set<String> = [a.eins, a.zwei]
            guard paar.count == 2, erwartet.contains(paar), paare[paar] == nil,
                  (20...145).contains(a.frage.count), a.frage.hasSuffix("?"),
                  (20...205).contains(a.lösung.count), a.lösung.hasSuffix("."),
                  fragen.insert(a.frage).inserted, antworten.insert(a.lösung).inserted,
                  [a.frage, a.lösung].allSatisfy({
                      !$0.contains("://") && !$0.contains("@") && !$0.contains("\n")
                  }) else { return [:] }
            paare[paar] = a
        }
        return paare
    }

    private static func ohneArtikel(_ w: [String]) -> [String] {
        guard w.count > 1, let erstes = w.first,
              ["der", "die", "das", "den", "dem", "ein", "eine", "einen", "einer", "einem"].contains(erstes)
        else { return w }
        return Array(w.dropFirst())
    }

    private static let register: [[String]: [Wissenskarte]] = {
        var r = [[String]: [Wissenskarte]]()
        func eintragen(_ begriff: String, _ k: Wissenskarte) {
            let auch = begriff.lowercased().replacingOccurrences(of: "ä", with: "ae")
                .replacingOccurrences(of: "ö", with: "oe").replacingOccurrences(of: "ü", with: "ue")
            for wort in [begriff, auch] {
                let schlüssel = ohneArtikel(Lernsuche.teile(wort))
                if !schlüssel.isEmpty && !(r[schlüssel]?.contains(k) ?? false) {
                    r[schlüssel, default: []].append(k)
                }
            }
        }
        let dazu = ["flaeche-rechteck": ["Fläche", "Flächeninhalt", "Rechteckfläche"],
                    "flaeche-rand": ["Umfang eines Rechteckes"],
                    "saiten-geige": ["Geige"], "zeichen-ende": ["Punkt"]]
        // «mit Adjektiven», «mit Namenwörtern» und ähnliche Dativformen
        // sind auf die folgenden bekannten Mehrzahlen begrenzt.
        let mitN: Set<String> = ["Substantive", "Namenwörter", "Tunwörter", "Adjektive", "Wiewörter",
            "Eigenschaftswörter", "Wortstämme", "Grundwörter", "Bestimmungswörter", "Gegenteile",
            "Antonyme", "Gegenwörter", "Stellenwerte", "Kreismittelpunkte"]
        for k in Wissensbibliothek.karten {
            eintragen(k.titel, k)
            for b in k.begriffe where !b.hasSuffix("?") {
                let anfang = Lernsuche.teile(b).first ?? ""
                if !["was", "wann", "wie", "warum", "welche", "unterschied"].contains(anfang) {
                    eintragen(b, k)
                }
            }
            for b in dazu[k.id] ?? [] { eintragen(b, k) }
            for b in Wissenskarte.wortformen[k.id] ?? [] {
                eintragen(b, k)
                if mitN.contains(b) { eintragen(b + "n", k) }
            }
            if k.id.hasPrefix("rund-") { eintragen("Kreis", k) }
            if k.id.hasPrefix("zahlen-") { eintragen("Zahlen", k) }
            if ["natur-verdunstung", "natur-kondensation", "natur-regen"].contains(k.id) {
                eintragen("Wasser", k)
            }
        }
        return r
    }()

    /// Nur nach dem Schutzfilter der Lernsuche aufrufen. Ein ganzes bekanntes
    /// Fragemuster wie «Wetter und Klima» hat Vorrang. In einem Titel kann
    /// selbst «und» stehen. Deshalb müssen beide Seiten vollständig passen.
    static func suchen(_ text: String) -> Self? {
        guard text.utf8.count <= 600, text.count <= 160 else { return nil }
        var w = Lernsuche.teile(text)
        guard w.count >= 2, !Set(w).isDisjoint(with: ["vergleiche", "vergleich", "unterschied",
            "unterscheiden", "unterscheidet", "oder", "und", "versus", "vs"]) else { return nil }
        if w.first == "bitte" { w.removeFirst() }
        if w.last == "bitte" { w.removeLast() }
        var ausdrücklich = false
        for anfang in [["was", "ist", "der", "unterschied", "zwischen"], ["unterschied", "zwischen"],
                       ["was", "unterscheidet"], ["wie", "unterscheiden", "sich"],
                       ["vergleiche"], ["vergleich", "zwischen"], ["vergleich"]] where w.starts(with: anfang) {
            w.removeFirst(anfang.count)
            ausdrücklich = true
            break
        }
        let trennung: Set<String> = ausdrücklich ? ["und", "oder", "mit", "von", "vom", "vs", "versus"] :
                                                 ["und", "oder", "vs", "versus"]
        let stellen = w.indices.filter { trennung.contains(w[$0]) }
        let rückfrage = ausdrücklich || w.contains("vs") || w.contains("versus")
        let leer = Self([], [])
        guard !stellen.isEmpty else { return ausdrücklich ? leer : nil }
        var roh = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let ende = roh.last, ".?!".contains(ende) { roh.removeLast() }
        guard roh.allSatisfy({ $0.isLetter || $0.isNumber || $0.isWhitespace || "«»-,/".contains($0) })
        else { return rückfrage ? leer : nil }
        var paare = [Self]()
        var teilweise: Self?
        for i in stellen {
            let links = register[ohneArtikel(Array(w[..<i]))] ?? []
            let rechts = register[ohneArtikel(Array(w[(i + 1)...]))] ?? []
            let treffer = Self(links, rechts)
            if !links.isEmpty && !rechts.isEmpty {
                paare.append(treffer)
            } else if rückfrage && stellen.count == 1 {
                teilweise = treffer
            }
        }
        if paare.count == 1 { return paare.first }
        if paare.isEmpty, ausdrücklich, let ganz = register[ohneArtikel(w)], ganz.count == 1 {
            return Self(ganz, ganz)
        }
        if let teilweise { return teilweise }
        return rückfrage ? leer : nil
    }
}
