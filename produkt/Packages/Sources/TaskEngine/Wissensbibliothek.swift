import Foundation

/// Bände 1 und 2 bleiben mit dem datierten Originalbestand prüfbar.
/// Der dritte Band ergänzt den gemeinsamen Index erst nach einem
/// vollständigen Abgleich von Themen, Querverweisen und Aufgaben.
public enum Wissensbibliothek {
    public enum Bereich: String, CaseIterable, Sendable, Identifiable {
        case alle = "Alle Themen"
        case rechnen = "Mathematik"
        case sprache = "Wörter und Sätze"
        case region = "Unterwegs in der Schweiz"
        case klang = "Musik und Gestalten"
        case natur = "Natur und Technik"
        case kultur = "Geschichte und Zusammenleben"

        public var id: String { rawValue }
    }

    struct Übung: Decodable, Equatable, Sendable {
        let frage, passend, andere, tipp, grund: String
    }
    struct Eintrag: Decodable, Sendable {
        let bereich, thema: String
        let karte: Wissenskarte
        let fall: Übung
    }

    static func laden(_ text: String) -> [Eintrag] {
        guard let neu = try? JSONDecoder().decode([Eintrag].self, from: Data(text.utf8)),
              neu.count == 60, Wissenskarte.alle.count == 60 else { return [] }
        let alle = Wissenskarte.alle + neu.map(\.karte)
        guard Set(alle.map(\.id)).count == alle.count,
              Set(alle.map(\.url)).count == alle.count,
              Set(alle.map(\.titel)).count == alle.count,
              Set(alle.flatMap { [$0.frage, $0.irrtum] }).count == 2 * alle.count,
              Set(neu.map { $0.fall.frage }).count == neu.count else { return [] }
        var ids = Set(Wissenskarte.themen.map(\.id))
        var titel = Set(Wissenskarte.themen.map(\.titel))
        for i in stride(from: 0, to: neu.count, by: 3) {
            let drei = neu[i..<(i + 3)]
            let namen = Set(drei.map { $0.karte.id })
            let id = String(neu[i].karte.id.prefix { $0 != "-" })
            guard !id.isEmpty, ids.insert(id).inserted, !neu[i].thema.isEmpty,
                  titel.insert(neu[i].thema).inserted else { return [] }
            for eintrag in drei {
                let k = eintrag.karte, f = eintrag.fall
                let inhalte = [k.titel, k.frage, k.kurz, k.anders, k.warum, k.irrtum,
                               k.richtig, k.probiere, k.probe, k.quelle, k.beleg]
                let aufgabe = [f.frage, f.passend, f.andere, f.tipp, f.grund]
                guard eintrag.thema == neu[i].thema, eintrag.bereich == neu[i].bereich,
                      k.id.hasPrefix(id + "-"), k.stand == "28.12.2026",
                      k.weiter.count == 2, Set(k.weiter) == namen.subtracting([k.id]),
                      k.begriffe.count >= 5, Set(k.begriffe).count == k.begriffe.count,
                      k.beleg.count > 50, let url = URL(string: k.url), url.scheme == "https",
                      url.host?.isEmpty == false, url.user == nil, url.password == nil,
                      [k.frage, k.irrtum].allSatisfy({ $0.hasSuffix("?") && $0.count <= 160 }),
                      f.frage.hasSuffix("?"), f.andere.count <= 80, f.passend.count <= 80,
                      Set(aufgabe).count == 5, !inhalte.contains(f.frage),
                      (inhalte + aufgabe + k.begriffe).allSatisfy({
                          !$0.isEmpty && !$0.contains("://") && !$0.contains("@")
                      }) else { return [] }
            }
        }
        for g in ["rechnen", "sprache", "region", "klang"] {
            guard neu.filter({ $0.bereich == g }).count == 15 else { return [] }
        }
        return neu
    }

    static let einträge = laden(bandDrei)
    static let register = Dictionary(uniqueKeysWithValues: einträge.map { ($0.karte.id, $0) })

    private static let gruppen: [(Bereich, Wissenskarte.Thema)] = {
        let kultur: Set<String> = ["kultur-wasserleitung", "kultur-landessprachen", "kultur-bildausschnitt",
                                   "schweiz", "geschichte", "karte"]
        let musik: Set<String> = ["kultur-alphorn", "kunst"]
        var liste: [(Bereich, Wissenskarte.Thema)] = Wissenskarte.themen.map { thema in
            let g: Bereich = musik.contains(thema.id) ? .klang : kultur.contains(thema.id) ? .kultur : .natur
            return (g, thema)
        }
        for i in stride(from: 0, to: einträge.count, by: 3) {
            let e = einträge[i]
            let bereich: Bereich
            switch e.bereich {
            case "rechnen": bereich = .rechnen
            case "sprache": bereich = .sprache
            case "region": bereich = .region
            default: bereich = .klang
            }
            let id = String(e.karte.id.prefix { $0 != "-" })
            liste.append((bereich, Wissenskarte.Thema(id: id, titel: e.thema,
                          karten: einträge[i..<(i + 3)].map(\.karte))))
        }
        return liste
    }()

    public static func themen(_ bereich: Bereich = .alle) -> [Wissenskarte.Thema] {
        gruppen.compactMap { gebiet, thema in bereich == .alle || gebiet == bereich ? thema : nil }
    }

    public static let karten = themen().flatMap(\.karten)
    static let nachID = Dictionary(uniqueKeysWithValues: karten.map { ($0.id, $0) })

    /// Nur die offene Fragehilfe besitzt diese Auswahl. Sie verweist auf
    /// feste Karten im Katalog, nie auf Suchtext oder eigene Antworten.
    public struct Frageliste: Sendable {
        public private(set) var bereich: Bereich = .alle
        public private(set) var offen = Set<String>()
        public private(set) var start: String?
        public private(set) var zuerstKurz = false
        public private(set) var fassung = UUID()

        public init() {}

        public var themen: [Wissenskarte.Thema] { Wissensbibliothek.themen(bereich) }
        public var umfang: String {
            let liste = themen
            let anzahl = liste.reduce(0) { $0 + $1.karten.count }
            return "\(liste.count) Themen · \(anzahl) Fragen"
        }

        /// Die Leselänge bleibt eine Wahl des Kindes in dieser Frageliste.
        /// Eine bereits dargestellte Zeile darf keinen alten Modus öffnen.
        public mutating func leselängeWechseln(in stand: UUID) {
            guard fassung == stand else { return }
            zuerstKurz.toggle()
            fassung = UUID()
        }

        public mutating func lesen(_ id: String, thema: String, in stand: UUID) -> Fragefaden? {
            guard let karte = öffnen(id, thema: thema, in: stand) else { return nil }
            return Fragefaden(karte, sicht: zuerstKurz ? .kurz : .warum)
        }

        /// Ein Antippen des bereits gewählten Bereichs behält die Lesestelle.
        public mutating func wählen(_ neu: Bereich) {
            guard neu != bereich else { return }
            bereich = neu
            offen.removeAll()
            start = nil
            fassung = UUID()
        }

        @discardableResult
        public mutating func umschalten(_ id: String, in stand: UUID) -> Bool {
            guard stand == fassung, let thema = themen.first(where: { $0.id == id }) else { return false }
            if offen.remove(id) == nil {
                offen.insert(id)
            } else if let start, thema.karten.contains(where: { $0.id == start }) {
                self.start = nil
            }
            fassung = UUID()
            return true
        }

        /// Auch bei einem schnellen Wechsel zwischen «Alle Themen» und
        /// einer einzelnen Gruppe muss die Taste zur sichtbaren Liste gehören.
        public mutating func öffnen(_ id: String, thema: String, in stand: UUID) -> Wissenskarte? {
            guard stand == fassung, offen.contains(thema),
                  let gruppe = themen.first(where: { $0.id == thema }),
                  let karte = gruppe.karten.first(where: { $0.id == id }) else { return nil }
            start = karte.id
            fassung = UUID()
            return karte
        }
    }
}
