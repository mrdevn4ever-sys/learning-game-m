import CoreDomain
import Foundation

/// Das einzige geprüfte Bildmerkmal ist eine gemeinsame Kante zweier
/// gesetzter Felder mit unterschiedlicher Helligkeitsgruppe.
public struct Kontrasttafel: Sendable, Equatable {
    public static let auftrag = "Gestalte ein Fenster. Lass eine helle und eine dunkle Fläche eine ganze Seite teilen."
    public static let legende = "S und E sind hell. N und B sind dunkel. Der Punkt ist ein freies Feld. Jede Zeile beginnt links bei A."
    public static let anleitung = "Wähle deine Farbe und tippe dann auf ein Feld. Mit Leer radierst du."
    public var rückfrage: String {
        if let erster, let letzter, anzahl > 1 && erster.farben == letzter.farben {
            return "Du bist zum ersten Bild zurückgekehrt. Warum hast du dich dafür entschieden?"
        }
        return "Zeige auf eine veränderte Stelle. Wie wirkt sie jetzt auf dich?"
    }

    public enum Farbe: String, CaseIterable, Codable, Sendable {
        case frei = "Leer", sonne = "Hellgelb", eis = "Hellblau", nacht = "Dunkelblau", beere = "Dunkelrot"
        public var hell: Bool? {
            switch self {
            case .frei: nil
            case .sonne, .eis: true
            case .nacht, .beere: false
            }
        }
        public var zeichen: String {
            switch self {
            case .frei: "·"
            case .sonne: "S"
            case .eis: "E"
            case .nacht: "N"
            case .beere: "B"
            }
        }
    }
    public enum Grund: String, CaseIterable, Codable, Sendable {
        case stärker = "Ich will den Unterschied deutlicher zeigen."
        case ruhe = "Ich möchte mehr ruhige Flächen."
        case aufmerksam = "Ich möchte den Blick an eine andere Stelle lenken."
        case form = "Ich möchte eine neue Form ausprobieren."
        case offen = "Mein Grund bleibt offen."
    }
    public enum Wirkung: String, CaseIterable, Codable, Sendable {
        case ruhig = "Für mich wirkt es ruhig."
        case lebhaft = "Für mich wirkt es lebhaft."
        case anders = "Für mich wirkt es anders."
        case offen = "Ich lasse die Wirkung offen."
    }
    /// Die Wahl gehört nur zum angezeigten Entwurf. Erst der Vergleich
    /// übergibt die persönliche Wirkung an das Journal.
    public struct Wirkungswahl: Equatable, Sendable {
        private let farben: [Farbe]
        private let herkunft: Herkunft
        private let nummer: Int
        private let wirkung: Wirkung

        public init?(_ wert: Wirkung, für tafel: Kontrasttafel) {
            guard tafel.vergleichbar else { return nil }
            farben = tafel.farben
            herkunft = tafel.herkunft
            nummer = tafel.anzahl
            wirkung = wert
        }

        public func aktuell(_ tafel: Kontrasttafel) -> Wirkung? {
            guard tafel.vergleichbar, nummer == tafel.anzahl, herkunft == tafel.herkunft,
                  farben == tafel.farben else { return nil }
            return wirkung
        }
    }

    public enum Zug: Equatable, Codable, Sendable {
        case malen(Int, Farbe), leeren, vorlage, zurück, vergleichen(Wirkung), überarbeiten(Grund)
    }
    public enum Herkunft: String, Equatable, Sendable {
        case raster = "Im Raster gesetzt"
        case vorlage = "Vorlage geöffnet"
        case gemischt = "Vorlage verändert"
        case fremd = "Fremdes Bild"
    }
    /// Offene Versuche auf Papier nach dem Vergleich. Keine Übernahme ins Bild.
    public enum Papieridee: Int, CaseIterable, Sendable {
        case paar, ecke, winkel, insel, streifen, wechsel

        public var blatt: (titel: String, auftrag: String, tipp: String, raster: String, vergleich: String, weiter: String) {
            switch self {
            case .paar:
                ("Ein leuchtendes Paar",
                 "Zeichne zwei Felder nebeneinander. Male eines hell und eines dunkel. Zeige die Seite, die beide teilen.",
                 "Beginne links. Fahre am rechten Rand des ersten Feldes entlang.",
                 "SN../..../..../....",
                 "A1 und B1 teilen genau eine Seite. Auf einer Seite der Linie siehst du Hellgelb, auf der anderen Dunkelblau.",
                 "Drehe dein Blatt um eine Vierteldrehung. Zeige dieselbe Seite wieder.")
            case .ecke:
                ("Nur eine Ecke",
                 "Male A1 hell und B2 dunkel. Können beide Felder eine ganze Seite teilen? Versuche es mit einem weiteren dunklen Feld.",
                 "Fahre von A1 zuerst nach rechts und dann nach unten. Welches Feld liegt auf deinem Weg?",
                 "SN../.N../..../....",
                 "A1 und B2 teilen nur einen Punkt. Das zusätzliche dunkle B1 bildet mit A1 eine gemeinsame Seite.",
                 "Lass B1 wieder frei. An welcher anderen Stelle hilft dir ein dunkles Feld?")
            case .winkel:
                ("Ein Winkel aus zwei Seiten",
                 "Male genau zwei dunkle Felder so um ein helles Feld, dass du zwei Seiten wie bei einem L nachfahren kannst.",
                 "Lege einen Finger auf das helle Feld. Wo wäre ein Nachbar rechts und einer darunter?",
                 "..../.EN./.B../....",
                 "Am hellen B2 bilden die Seiten zu C2 und B3 den Winkel. Die zwei dunklen Felder treffen einander nur an einer Ecke.",
                 "Drehe das L auf dem Papier. Bleibt die Zahl der gemeinsamen Seiten gleich?")
            case .insel:
                ("Eine helle Insel",
                 "Zeichne eine helle Insel aus einem Feld. Umgib sie mit vier dunklen Feldern. Wie viele Seiten der Insel siehst du?",
                 "Wähle ein Feld, das keinen Rand des Blattes berührt. Beginne darüber.",
                 ".N../NSN./.N../....",
                 "B2 teilt mit B1, A2, C2 und B3 je eine Seite. Das sind vier Hell-Dunkel-Kanten.",
                 "Verschiebe die Insel in eine Ecke. Wie viele direkte Nachbarn passen dort hin?")
            case .streifen:
                ("Vier breite Streifen",
                 "Male vier volle Zeilen. Wechsle nach jeder Zeile zwischen hell und dunkel. Wie viele kurze Seiten trennen die Streifen?",
                 "Betrachte erst die Grenze zwischen Zeile 1 und 2. Zähle die kurzen Stücke von links nach rechts.",
                 "EEEE/BBBB/EEEE/BBBB",
                 "Es gibt drei Grenzen mit je vier kurzen Seiten. Zusammen sind es zwölf. Innerhalb jeder Zeile bleibt es gleich hell.",
                 "Male jetzt senkrechte Streifen. Welche Richtung hat die Grenze? Zähle noch einmal.")
            case .wechsel:
                ("Das ganze Fenster",
                 "Fülle alle 16 Felder. Schaffst du es, dass an jeder gemeinsamen Seite ein helles und ein dunkles Feld liegen?",
                 "Wechsle nach jedem Feld. Beginne die nächste Zeile mit der anderen Helligkeit.",
                 "SNSN/NSNS/SNSN/NSNS",
                 "Jede Zeile hat drei Farbwechsel. In vier Zeilen sind es zwölf. In den Spalten sind es noch einmal zwölf. Zusammen sind es 24.",
                 "Wechsle die Helligkeit in einem der vier mittleren Felder. Wie viele der 24 Seiten verlieren den Unterschied? Versuche dasselbe an einer Ecke.")
            }
        }

        public var auflösung: String {
            switch self {
            case .paar: "Die gemeinsame Seite dreht sich mit. Sie verläuft jetzt von links nach rechts."
            case .ecke: "A2 liegt unter A1. Male A2 dunkel. Nun teilen A1 und A2 eine Seite."
            case .winkel: "Auch nach der Drehung bleiben zwei Seiten. Nur ihre Lage ändert sich."
            case .insel: "Eine Insel in A1 hat nur zwei direkte Nachbarn. Das sind B1 und A2."
            case .streifen: "Die drei Grenzen verlaufen von oben nach unten. Drei mal vier ergibt wieder zwölf."
            case .wechsel: "Mit der anderen Helligkeit verliert ein mittleres Feld vier Hell-Dunkel-Kanten. An der Ecke sind es zwei. Es bleiben 20 oder 22."
            }
        }

        public var beispiel: [Farbe] {
            blatt.raster.compactMap { zeichen -> Farbe? in
                switch zeichen {
                case "S": Farbe.sonne
                case "E": Farbe.eis
                case "N": Farbe.nacht
                case "B": Farbe.beere
                case ".": Farbe.frei
                default: nil
                }
            }
        }

        public var nächste: Self { Self(rawValue: rawValue + 1) ?? .paar }
    }

    public struct Bild: Equatable, Sendable {
        public let farben: [Farbe]
        public let herkunft: Herkunft
        public let wirkung: Wirkung
        public let grund: Grund?
        public var leer: Bool { !farben.contains { $0 != .frei } }
        public var kanten: [(Int, Int)] {
            var paare: [(Int, Int)] = []
            for i in farben.indices {
                guard let a = farben[i].hell else { continue }
                for j in [i + 1, i + 4] where farben.indices.contains(j) {
                    if j == i + 1 && j.isMultiple(of: 4) { continue }
                    if let b = farben[j].hell, a != b { paare.append((i, j)) }
                }
            }
            return paare
        }
        public var papieridee: Papieridee {
            switch kanten.count {
            case 0:
                let beide = farben.contains { $0.hell == true } && farben.contains { $0.hell == false }
                return beide ? .ecke : .paar
            case 1...3: return .winkel
            case 4...7: return .insel
            case 8...15: return .streifen
            default: return .wechsel
            }
        }

        /// Die Lupe am verglichenen Bild zählt jede gemeinsame Seite
        /// einmal. Sie ändert weder Raster noch Bericht.
        public var kantenwege: [String] {
            kanten.map { a, b in
                let richtung = b == a + 1 ? "rechts davon" : "darunter"
                return "\(Kontrasttafel.ort(a)) ist \(farben[a].rawValue). \(Kontrasttafel.ort(b)) \(richtung) ist \(farben[b].rawValue)."
            }
        }

        /// Bei fehlendem Kontrast möglichst an eine freie Stelle anknüpfen.
        /// Haben Hell und Dunkel nur eine Ecke gemeinsam, ist das Feld
        /// zwischen ihnen zwingend frei, sonst gäbe es bereits eine Kante.
        public var lupentipp: String {
            if erfüllt { return "Fahre mit dem Finger eine gemeinsame Seite nach. Wo beginnt sie? Wo endet sie?" }
            if leer { return "Male A1 hell und B1 dunkel. Fahre die Seite zwischen beiden entlang." }
            for a in farben.indices where farben[a].hell == true {
                for b in farben.indices where farben[b].hell == false {
                    if abs(a % 4 - b % 4) == 1 && abs(a / 4 - b / 4) == 1 {
                        let mitte = a / 4 * 4 + b % 4
                        return "\(Kontrasttafel.ort(a)) und \(Kontrasttafel.ort(b)) treffen sich nur an einer Ecke. Probiere \(farben[b].rawValue) auf \(Kontrasttafel.ort(mitte)) neben \(Kontrasttafel.ort(a))."
                    }
                }
            }
            for a in farben.indices {
                guard let hell = farben[a].hell else { continue }
                if let b = farben.indices.first(where: {
                    farben[$0] == .frei && abs(a % 4 - $0 % 4) + abs(a / 4 - $0 / 4) == 1
                }) {
                    let farbe: Farbe = hell ? .nacht : .sonne
                    return "Schau auf \(Kontrasttafel.ort(a)). Probiere \(farbe.rawValue) im freien Feld \(Kontrasttafel.ort(b)). Welche Seite teilen sie?"
                }
            }
            let farbe: Farbe = farben[0].hell == true ? .nacht : .sonne
            return "Alle Felder sind belegt. Vergleiche A1 und B1. Wie verändert sich die Seite dazwischen, wenn du B1 mit \(farbe.rawValue) übermalst?"
        }
        public var erfüllt: Bool { !kanten.isEmpty }
        public var urheberschaft: Truth { .unknown }
        public var kreativität: Truth { .unknown }
        public var hinweis: String {
            if let (a, b) = kanten.first {
                return "Hell berührt dunkel, zum Beispiel bei \(Kontrasttafel.ort(a)) und \(Kontrasttafel.ort(b))."
            }
            if leer { return "Setze zuerst zwei Farben." }
            if !farben.contains(where: { $0.hell == false }) { return "Setze ein dunkles Feld direkt neben ein helles." }
            if !farben.contains(where: { $0.hell == true }) { return "Setze ein helles Feld direkt neben ein dunkles." }
            return "Hell und dunkel sind da. Rücke sie zusammen, bis sie eine Seite teilen. Eine Ecke genügt nicht."
        }
        public var text: String { [herkunft.rawValue + ".", hinweis, wirkung.rawValue].joined(separator: " ") }
    }
    public static func ort(_ i: Int) -> String {
        guard (0..<16).contains(i) else { return "Ausserhalb" }
        return ["A", "B", "C", "D"][i % 4] + String(i / 4 + 1)
    }
    /// Eine normalisierte Fremdarbeit lässt sich als Vergleich betrachten.
    /// Sie kann keinen eigenen Arbeitsschritt oder eine Abgabe erzeugen.
    public static func fremdbild(_ farben: [Farbe]) -> Bild? {
        guard farben.count == 16 else { return nil }
        return Bild(farben: farben, herkunft: .fremd, wirkung: .offen, grund: nil)
    }
    static let beispiel: [Farbe] = [
        .nacht, .nacht, .eis, .eis,
        .nacht, .sonne, .sonne, .eis,
        .beere, .sonne, .sonne, .eis,
        .beere, .beere, .nacht, .nacht
    ]
    private struct Stand: Equatable, Sendable {
        var farben = [Farbe](repeating: .frei, count: 16)
        var herkunft = Herkunft.raster
    }
    private var stand = Stand()
    private var vorher = [Stand]()
    public private(set) var erster, letzter: Bild?
    public private(set) var grund: Grund?
    public private(set) var anzahl = 0
    public private(set) var vorlageGeöffnet = false
    public private(set) var bearbeitet = true
    public var begonnen: Bool {
        // Nach 32 Rücknahmen kann das älteste noch erreichbare Bild farbig sein.
        vorlageGeöffnet || erster != nil || !vorher.isEmpty || stand.herkunft != .raster
            || stand.farben.contains { $0 != .frei }
    }
    public var kannZurück: Bool { bearbeitet && !vorher.isEmpty }
    public var kannVorlage: Bool { bearbeitet && farben != Self.beispiel }
    public var vergleichbar: Bool {
        bearbeitet && stand.farben.contains { $0 != .frei } && stand.farben != letzter?.farben
    }
    public var farben: [Farbe] { stand.farben }
    public var herkunft: Herkunft { stand.herkunft }
    public var bericht: String {
        var teile = ["Hell und Dunkel."]
        if vorlageGeöffnet { teile.append("Vorlage im Verlauf geöffnet.") }
        if let erster { teile.append("Erstes Bild · " + erster.text) }
        if let letzter, anzahl > 1 {
            let anders = zip(erster?.farben ?? [], letzter.farben).filter { $0 != $1 }.count
            teile.append("Geänderte Felder gegenüber dem ersten Bild · \(anders).")
            if let g = letzter.grund { teile.append("Letzter gewählter Grund · " + g.rawValue) }
            teile.append("Letztes Bild · " + letzter.text)
        }
        if bearbeitet { teile.append("Entwurf noch offen.") }
        teile.append("Wirkung ist persönlich. Urheberschaft und Kreativität bleiben offen.")
        return teile.joined(separator: " ")
    }

    mutating func anwenden(_ zug: Zug) -> Bool {
        switch zug {
        case .malen(let i, let farbe) where bearbeitet && farben.indices.contains(i) && farben[i] != farbe:
            sichern()
            stand.farben[i] = farbe
            if stand.herkunft != .raster { stand.herkunft = .gemischt }
        case .leeren where bearbeitet && farben.contains(where: { $0 != .frei }):
            sichern()
            stand.farben = Stand().farben
            if stand.herkunft != .raster { stand.herkunft = .gemischt }
        case .vorlage where kannVorlage:
            sichern()
            vorlageGeöffnet = true
            stand.farben = Self.beispiel
            stand.herkunft = .vorlage
        case .zurück where kannZurück:
            stand = vorher.removeLast()
        case .vergleichen(let wirkung) where vergleichbar && anzahl < Int.max:
            let bild = Bild(farben: farben, herkunft: stand.herkunft, wirkung: wirkung, grund: grund)
            if erster == nil { erster = bild }
            letzter = bild
            anzahl += 1
            bearbeitet = false
            vorher = []
        case .überarbeiten(let g) where !bearbeitet:
            grund = g
            bearbeitet = true
        default: return false
        }
        return true
    }

    private mutating func sichern() {
        if vorher.count == 32 { vorher.removeFirst() }
        vorher.append(stand)
    }
}
