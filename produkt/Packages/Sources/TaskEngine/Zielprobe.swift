import Foundation

/// Eine Rückfrage gehört immer zur bestätigten Abgabe, die sie ausgelöst
/// hat. Die Abgabe, ihr Ergebnis und ihre Hilfen bleiben unverändert.
public struct Zielprobe: Equatable, Sendable {
    public enum Art: String, CaseIterable, Codable, Sendable {
        case auftrag, schritt, wechsel

        public var titel: String {
            switch self {
            case .auftrag: "Was ist gefragt?"
            case .schritt: "Einen Schritt prüfen"
            case .wechsel: "Eine neue Situation lösen"
            }
        }
        public var symbol: String {
            switch self {
            case .auftrag: "text.magnifyingglass"
            case .schritt: "stairs"
            case .wechsel: "arrow.triangle.branch"
            }
        }
    }

    public enum Angabe: String, CaseIterable, Codable, Sendable {
        case eingabe, auftrag, schritt, unsicher

        public var text: String {
            switch self {
            case .eingabe: "Ich wollte etwas anderes eingeben oder wählen."
            case .auftrag: "Ich habe den Auftrag anders verstanden."
            case .schritt: "Ich möchte einen Schritt einzeln üben."
            case .unsicher: "Ich bin noch unsicher."
            }
        }
    }

    public enum Schritt: Codable, Equatable, Sendable {
        case einschätzen(Angabe)
        case öffnen(Art)
        case tipp(Art)
        case vorlesen(Art)
        case auswahl(Art)
        case tastatur(Art)
        case auslassen(Art)
        case antwort(Art, Zielweg.Eingabe)
    }

    public struct Aufgabe: Sendable, Equatable {
        public let frage, tipp, grund: String
        private let richtig, anders: String

        private let fach: Reisefach

        fileprivate init(_ daten: [String], fach: Reisefach) {
            self.fach = fach
            frage = daten[0]
            richtig = daten[1]
            anders = daten[2]
            tipp = daten[3]
            grund = daten[4]
        }

        public var ganzeZahlen: Bool { Zielweg.Fall.zahlenpaar(richtig, anders) }
        public func vergleichen(_ text: String) -> Zielweg.Fall.Vergleich? {
            Zielweg.Fall.vergleichen(text, lösung: richtig, abweichung: anders, fach: fach)
        }
        fileprivate var auflösung: String { "Passend ist «" + richtig + "». " + grund }
        fileprivate func optionen(rechts: Bool) -> [String] {
            rechts ? [anders, richtig] : [richtig, anders]
        }
    }

    private struct Eintrag: Decodable {
        let id: String
        let fragen: [[String]]
    }

    private static let aufgaben: [String: [Art: Aufgabe]] = {
        var register = [String: [Art: Aufgabe]]()
        let sammlungen = [(inhalt1, 48), (inhalt2, 43), (inhalt3, 56)]
        for (text, n) in sammlungen {
            guard let zeilen = try? JSONDecoder().decode([Eintrag].self, from: Data(text.utf8)),
                  zeilen.count == n else { return [:] }
            for z in zeilen {
                guard register[z.id] == nil, let ziel = Zielweg.finden(z.id),
                      z.fragen.count == Art.allCases.count,
                      z.fragen.allSatisfy({ $0.count == 5 && !$0.contains("") && $0[1] != $0[2] })
                else { return [:] }
                let fragen = z.fragen.map { Aufgabe($0, fach: ziel.fach) }
                register[z.id] = Dictionary(uniqueKeysWithValues: zip(Art.allCases, fragen))
            }
        }
        return register
    }()

    public static func aufgabe(_ ziel: String, _ art: Art) -> Aufgabe? { aufgaben[ziel]?[art] }

    public struct Blatt: Equatable, Sendable, Identifiable {
        public var id: Art { art }
        public let art: Art
        public let aufgabe: Aufgabe
        public let begegnung: Int
        fileprivate let rechts: Bool
        public fileprivate(set) var tipp = false
        public fileprivate(set) var vorlesen = false
        public fileprivate(set) var auswahl = false
        public fileprivate(set) var zurückZurEingabe = false
        public fileprivate(set) var ausgelassen = false
        public fileprivate(set) var eingabe: Zielweg.Eingabe?
        public fileprivate(set) var vergleich: Zielweg.Fall.Vergleich?

        public var hilfe: Bool { tipp || vorlesen || zurückZurEingabe }
        public var optionen: [String] { auswahl ? aufgabe.optionen(rechts: rechts) : [] }
        public var vorlage: String {
            var texte = [aufgabe.frage] + optionen
            if tipp { texte.append(aufgabe.tipp) }
            return texte.joined(separator: " … ")
        }

        public var ergebnis: String? {
            guard let eingabe, let vergleich else { return nil }
            let art: String
            switch eingabe {
            case .auswahl(let i): art = "Deine Wahl «" + optionen[i] + "»"
            case .tastatur: art = "Deine Eingabe"
            case .schreibblattV1: art = "Deine Zahl vom Schreibblatt"
            }
            switch vergleich {
            case .ziel: return art + " passt hier."
            case .alternative: return art + " passt hier noch nicht."
            case .andererWert: return "Deine Zahl hat einen anderen Wert."
            }
        }
        public var erklärung: String? { vergleich != nil ? aufgabe.auflösung : nil }
        public var hilfetext: String {
            var details = [String]()
            if zurückZurEingabe { details.append("Antworten vor der Rückkehr zur Eingabe gesehen") }
            if tipp { details.append("Tipp geöffnet") }
            if vorlesen { details.append("Vorlesen angefordert") }
            if details.isEmpty { details.append("Kein Tipp oder Vorlesen auf diesem Blatt") }
            if case .schreibblattV1 = eingabe { details.append("Zahl vom Schreibblatt übernommen") }
            if begegnung > 1 { details.append("Frage schon einmal geöffnet") }
            return details.joined(separator: " · ")
        }

        fileprivate mutating func abgeben(_ antwort: Zielweg.Eingabe) -> Bool {
            switch antwort {
            case .auswahl(let i):
                guard auswahl, optionen.indices.contains(i) else { return false }
                vergleich = ((i == 1) == rechts) ? .ziel : .alternative
            case .schreibblattV1(let wert):
                guard !auswahl, aufgabe.ganzeZahlen else { return false }
                vergleich = wert
            case .tastatur(let wert):
                guard !auswahl, wert != .andererWert || aufgabe.ganzeZahlen else { return false }
                vergleich = wert
            }
            eingabe = antwort
            return true
        }
    }

    public let id: Zielkennung
    public let kanton: Reisekanton
    private let ursprünglich: Zielweg.Fall.Vergleich
    private let mitHilfe: Bool
    public private(set) var angabe: Angabe?
    public private(set) var blätter = [Blatt]()
    public var offen: Blatt? { blätter.last.flatMap { !$0.ausgelassen && $0.vergleich == nil ? $0 : nil } }
    public var verfügbar: [Art] {
        Art.allCases.filter { art in !blätter.contains(where: { $0.art == art }) }
    }
    public var darfEinschätzen: Bool { angabe == nil && blätter.isEmpty }
    /// Kein Nachweis von Können aus einer einzelnen Kontrollantwort.
    public var früherÜben: Bool {
        angabe != nil || blätter.contains { $0.hilfe || ($0.vergleich != nil && $0.vergleich != .ziel) }
    }

    init(_ b: Zielweg.Beobachtung) {
        id = b.id
        kanton = b.kanton
        ursprünglich = b.vergleich
        mitHilfe = b.versuch.hilfe
    }

    mutating func anwenden(_ aktion: Schritt, begegnung: Int) -> Bool {
        switch aktion {
        case .einschätzen(let a):
            guard darfEinschätzen else { return false }
            angabe = a
            return true
        case .öffnen(let art):
            guard offen == nil, verfügbar.contains(art), begegnung > 0,
                  let frage = Self.aufgabe(id.ziel, art) else { return false }
            // Reproduzierbar auch nach einem Neustart, unabhängig von der
            // Position der Antwort in der ursprünglichen Übung.
            var wert = UInt64(begegnung)
            for c in (id.ziel + "." + art.rawValue).utf8 { wert = wert &* 131 &+ UInt64(c) }
            let rechts = (wert & 1) == 1
            blätter.append(Blatt(art: art, aufgabe: frage, begegnung: begegnung, rechts: rechts))
            return true
        default: break
        }
        guard let b = offen else { return false }
        let i = blätter.count - 1
        switch aktion {
        case .tipp(let art) where b.art == art && !b.tipp: blätter[i].tipp = true
        case .vorlesen(let art) where b.art == art && !b.vorlesen: blätter[i].vorlesen = true
        case .auswahl(let art) where b.art == art && !b.auswahl: blätter[i].auswahl = true
        case .tastatur(let art) where b.art == art && b.auswahl:
            blätter[i].auswahl = false
            blätter[i].zurückZurEingabe = true
        case .auslassen(let art) where b.art == art: blätter[i].ausgelassen = true
        case .antwort(let art, let e) where b.art == art: return blätter[i].abgeben(e)
        default: return false
        }
        return true
    }

    /// Empfohlen wird eine konkrete Handlung. Die Ursache einer
    /// abweichenden Antwort ist durch den Vergleich allein unbekannt.
    public var vorschlag: Art? {
        guard offen == nil else { return nil }
        let reihenfolge: [Art]
        if let b = blätter.last {
            if b.art == .auftrag { reihenfolge = [.schritt, .wechsel] }
            else if b.vergleich != .ziel || b.hilfe { reihenfolge = [.schritt, .auftrag, .wechsel] }
            else { reihenfolge = [.wechsel, .schritt, .auftrag] }
        } else if angabe == .auftrag {
            reihenfolge = [.auftrag, .schritt, .wechsel]
        } else if angabe != nil || ursprünglich == .andererWert || mitHilfe {
            reihenfolge = [.schritt, .auftrag, .wechsel]
        } else if ursprünglich == .alternative {
            reihenfolge = [.auftrag, .schritt, .wechsel]
        } else {
            reihenfolge = [.wechsel, .schritt, .auftrag]
        }
        return reihenfolge.first(where: verfügbar.contains)
    }

    public var hinweis: String {
        if offen != nil { return "Hier ist noch eine Frage offen. Du kannst pausieren und später an derselben Stelle weitermachen." }
        if let b = blätter.last {
            if b.ausgelassen { return "Du hast diese Frage ausgelassen. Sie bleibt ohne Ergebnis." }
            switch (b.art, b.vergleich) {
            case (.auftrag, .ziel):
                return "Du hast den passenden Auftrag gefunden. Prüfe jetzt, wie ein Schritt davon geht."
            case (.auftrag, _):
                return "Sag den Auftrag in eigenen Worten. Was ist gegeben und was sollst du herausfinden?"
            case (.schritt, .ziel):
                return "Der einzelne Schritt passt. Probiere ihn in einer neuen Situation aus und erkläre deinen Weg."
            case (.schritt, _):
                return "Zeige den ersten Schritt mit einer Skizze. Vergleiche ihn mit der Erklärung. Was ist anders?"
            case (.wechsel, .ziel):
                return "Deine Antwort in dieser Situation passt. Erkläre jemandem, warum. Versuche es nach einer Pause noch einmal."
            case (.wechsel, _):
                return "In dieser Situation ist etwas anders. Was ist gleich geblieben? Prüfe einen einzelnen Schritt."
            }
        }
        switch angabe {
        case .eingabe: return "Deine erste Antwort bleibt stehen. Prüfe beim nächsten Schritt vor dem Abschicken, was du eingegeben hast."
        case .auftrag: return "Schau bei der nächsten Frage zuerst auf das Wort, das dir sagt, was du tun sollst."
        case .schritt: return "Wir nehmen einen Schritt für sich. Du kannst ihn zuerst ohne Tipp versuchen."
        case .unsicher: return "Beginne mit einem kleinen Schritt. Wenn du stecken bleibst, öffne den Tipp."
        case nil: break
        }
        if ursprünglich == .andererWert { return "Prüfe die Zahl, die du eingeben wolltest. Mit einer kleineren Frage kannst du einen Schritt einzeln versuchen." }
        if mitHilfe { return "Du hattest eine Hilfe geöffnet. Probiere einen Schritt an einem anderen Beispiel. Der Tipp ist zuerst zu." }
        if ursprünglich == .alternative { return "Was war gefragt? Eine kurze Frage hilft dir, den Auftrag zu klären." }
        return "Probiere eine andere Situation aus. Entscheide selbst, welche Idee dazu passt."
    }

    /// Ein gemeinsamer Text für den einzigen Tonauftrag im Rückblick.
    /// Keine Optionen oder Auflösungen zu einer nicht bestätigten Frage.
    public var rückblickZumHören: String {
        var teile = [String]()
        if let angabe { teile.append("Deine Angabe. " + angabe.text) }
        for b in blätter {
            if let ergebnis = b.ergebnis, let erklärung = b.erklärung {
                teile += [b.art.titel, b.aufgabe.frage, ergebnis, erklärung, b.hilfetext]
            } else if b.ausgelassen {
                teile += [b.art.titel, "Ohne Antwort ausgelassen."]
            }
        }
        teile.append(hinweis)
        return teile.joined(separator: " … ")
    }

    public var bericht: String {
        var zeilen = ["Zusatzfragen zur Übung · " + kanton.rawValue]
        if let angabe { zeilen.append("Eigene Angabe · " + angabe.text) }
        for b in blätter {
            zeilen += [b.art.titel + " · Begegnung \(b.begegnung)", b.aufgabe.frage, b.hilfetext]
            if let ergebnis = b.ergebnis {
                let eingabe = b.auswahl ? "Wahl" : "Eingabe ohne gespeicherten Wortlaut"
                zeilen.append(eingabe + " · " + ergebnis)
            } else { zeilen.append(b.ausgelassen ? "Ohne Antwort ausgelassen." : "Keine Antwort bestätigt.") }
        }
        zeilen.append("Die ursprüngliche Antwort bleibt erhalten. Fehlerursache, freier Lösungsweg und Ausführung sind offen.")
        return zeilen.joined(separator: "\n")
    }
}
