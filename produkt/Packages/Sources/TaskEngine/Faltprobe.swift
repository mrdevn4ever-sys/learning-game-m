import CoreDomain

/// Nur ein Vergleich eigener, freiwillig eingetragener Beobachtungen.
/// Die App simuliert weder Kräfte noch eine Tragfähigkeit.
public struct Faltprobe: Equatable, Sendable {
    public static let anleitung = [
        "Baue eine kleine Papierbrücke für Spielkarten.",
        "Zeichne den Querschnitt zuerst auf Papier. Die Linie zeigt die Faltung von vorne. Du kannst auch nur planen.",
        "Probiere es mit einer erwachsenen Person am Tisch. Nimm zwei gleich dicke Bücher als Ufer und für jede Brücke ein neues, gleich grosses Blatt derselben Sorte.",
        "Falte längs. Lege die Enden auf die Bücher. Nimm immer dieselben leichten Karten, lege sie mittig auf und schau nach fünf Sekunden hin. Ändere nur die Faltung."
    ]
    public enum Schnitt: String, CaseIterable, Codable, Sendable {
        case dach = "Ein Dach", rinne = "Eine Rinne", zickzack = "Zickzack", doppel = "Zwei Dächer"
    }
    public enum Papier: String, CaseIterable, Codable, Sendable {
        case schreiben = "Schreibpapier", zeichnen = "Zeichenpapier"
    }
    public enum Beobachtung: String, CaseIterable, Codable, Sendable {
        case oben = "Bleibt oben"
        case biegt = "Biegt sich durch"
        case unten = "Berührt den Tisch"
        case offen = "Nicht sicher"
        case plan = "Nur geplant"
        var stufe: Int? {
            switch self {
            case .oben: 2
            case .biegt: 1
            case .unten: 0
            case .offen, .plan: nil
            }
        }
    }
    public enum Grund: String, CaseIterable, Codable, Sendable {
        case lage = "Ich will die Last anders verteilen."
        case knick = "Ich will die Wirkung der Faltkanten sehen."
        case formen = "Ich möchte zwei Querschnitte vergleichen."
        case offen = "Mein Grund bleibt offen."
    }
    public struct Plan: Codable, Equatable, Sendable {
        public let form: Schnitt
        public let papier: Papier
        public let karten: Int
        public let abstand: Int
        public init(_ form: Schnitt, _ papier: Papier, karten: Int, abstand: Int) {
            self.form = form
            self.papier = papier
            self.karten = karten
            self.abstand = abstand
        }
        var gültig: Bool { (1...4).contains(karten) && [6, 8, 10].contains(abstand) }
        public var beschreibung: String {
            let last = karten == 1 ? "1 Karte" : "\(karten) Karten"
            return "\(form.rawValue) · \(papier.rawValue) · \(last) · \(abstand) cm"
        }
    }
    public struct Eintrag: Equatable, Sendable {
        public let plan: Plan
        public let grund: Grund?
        public fileprivate(set) var beobachtung: Beobachtung?
        public var text: String {
            let status = beobachtung?.rawValue ?? "Eintrag offen"
            return plan.beschreibung + " · " + status + "." + (grund.map { " " + $0.rawValue } ?? "")
        }
    }
    public enum Zug: Codable, Sendable, Equatable {
        case planen(Plan, Grund?)
        case melden(Beobachtung)
        case zurück
    }
    public private(set) var reihe = [Eintrag]()
    public var werkzeuggebrauch: Truth { .unknown }
    public var belastbarkeit: Truth { .unknown }
    public var wartet: Bool { !reihe.isEmpty && reihe.last?.beobachtung == nil }
    public var ergänzbar: Bool { !wartet && reihe.count < 3 }
    public var vergleichbar: Bool { reihe.count >= 2 && !wartet && reihe.allSatisfy { $0.beobachtung?.stufe != nil } }

    public func einwand(_ plan: Plan) -> String? {
        if !plan.gültig { return "Wähle eine bis vier Karten und einen angebotenen Abstand." }
        if wartet { return "Trage zuerst ein, was du gesehen hast, oder wähle «Nur geplant»." }
        if reihe.count >= 3 { return "Die drei Plätze sind belegt." }
        guard let erster = reihe.first?.plan else { return nil }
        var teile = [String]()
        if reihe.contains(where: { $0.plan.form == plan.form }) { teile.append("Wähle eine neue Faltung.") }
        if erster.karten != plan.karten { teile.append("Nimm gleich viele Karten wie bei A.") }
        if erster.abstand != plan.abstand { teile.append("Lass den Abstand wie bei A.") }
        if erster.papier != plan.papier { teile.append("Verwende dasselbe Papier wie bei A.") }
        return teile.isEmpty ? nil : teile.joined(separator: " ")
    }

    mutating func anwenden(_ zug: Zug) -> Bool {
        switch zug {
        case .planen(let plan, let grund) where einwand(plan) == nil && (grund != nil) == (reihe.count == 2):
            reihe.append(Eintrag(plan: plan, grund: grund))
        case .melden(let b) where wartet:
            reihe[reihe.count - 1].beobachtung = b
        case .zurück where !reihe.isEmpty:
            if wartet { reihe.removeLast() }
            else { reihe[reihe.count - 1].beobachtung = nil }
        default: return false
        }
        return true
    }

    private func paar(_ i: Int, _ j: Int) -> String {
        let namen = ["A", "B", "C"]
        let links = namen[i], rechts = namen[j]
        let beide = links + " und " + rechts
        guard let a = reihe[i].beobachtung?.stufe, let b = reihe[j].beobachtung?.stufe else {
            return beide + " · Ohne zwei klare Beobachtungen bleibt der Vergleich offen."
        }
        if a == b { return "Für \(beide) hast du dasselbe eingetragen." }
        let stärker = a > b ? rechts : links
        return beide + " · Bei gleicher angegebener Last hat sich " + stärker + " nach deiner Angabe stärker durchgebogen."
    }
    public var vergleich: String {
        guard reihe.count >= 2 else { return "Vergleiche zwei Faltungen bei gleicher Last." }
        if wartet && reihe.count == 2 { return "Trage deine Beobachtung zu B ein oder wähle «Nur geplant»." }
        let erster = paar(0, 1)
        if wartet { return erster + " Trage deine Beobachtung zu C ein oder wähle «Nur geplant»." }
        guard reihe.count == 3 else { return erster + " Ändere die Faltung von A. Begründe, warum du das probieren willst." }
        let paare = [(0, 1), (0, 2), (1, 2)].filter {
            reihe[$0.0].beobachtung?.stufe != nil && reihe[$0.1].beobachtung?.stufe != nil
        }
        guard !paare.isEmpty else {
            return "Ohne zwei klare Angaben bleibt der Vergleich offen. Welche Kanten liegen in deinen Plänen anders? Welche zwei Faltungen möchtest du vergleichen?"
        }
        var texte = paare.map { paar($0.0, $0.1) }
        if paare.count < 3 { texte.append("Für die übrigen Paare bleibt der Vergleich offen.") }
        texte.append("Welche Kanten liegen anders? Wie könnte das zu deinen Angaben passen?")
        return texte.joined(separator: " ")
    }
    public var bericht: String {
        let pläne = zip(["A", "B", "C"], reihe).map { $0 + " · " + $1.text }
        return (["Papierbrücke · eigene Angaben."] + pläne + [vergleich,
                "Die App kennt weder die tatsächliche Belastbarkeit noch die Ausführung."]).joined(separator: " ")
    }
}
