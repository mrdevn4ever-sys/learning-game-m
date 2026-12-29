import Foundation

public extension Ausflug.Halt {
    enum Ton: Sendable {
        case frage, zeile(Int), antwort(Int), tipp, ergebnis
    }

    var zeilen: [String] { aufgabe.frage.components(separatedBy: "\n") }

    func ansage(_ teil: Ton) -> String? {
        let text: String
        switch teil {
        case .frage: text = aufgabe.ort + ". " + aufgabe.frage
        case .zeile(let i):
            guard zeilen.indices.contains(i) else { return nil }
            text = zeilen[i]
        case .antwort(let i):
            guard aufgabe.antworten.indices.contains(i) else { return nil }
            text = "Antwort \(i + 1). " + aufgabe.antworten[i]
        case .tipp:
            guard hilfe else { return nil }
            text = "Tipp. " + aufgabe.tipp
        case .ergebnis:
            guard let wahl, let rückmeldung else { return nil }
            text = "Deine Wahl. " + aufgabe.antworten[wahl] + ". " + rückmeldung
        }
        return Lernansage.fahrplan(text)
    }
}

public extension Ausflug {
    /// Nur die tatsächlich sichtbaren Möglichkeiten auf der Karte nennen.
    var kartenansage: String {
        if eintrag != nil { return seitentitel }
        if angekommen {
            if let weg = vorgemerkt {
                if let ort {
                    return seitentitel + ". " + ort.idee + " Deine Seite ist noch offen. Tippe auf «Seite ins Reisebuch eintragen»."
                }
                return "Du hast den Weg mit dem \(weg.name) gewählt. Was möchtest du entdecken? " +
                    ortswahl.map(\.name).joined(separator: ", ") + "."
            }
            if let weg = fahrten.first?.weg, fahrten.count == 1 {
                let anderer: Weg = weg == .zug ? .schiff : .zug
                return "Mit dem \(weg.name) bist du in Luzern. Nimm den Weg ins Buch oder probiere auch die Fahrt mit dem \(anderer.name)."
            }
            return "Beide Wege führen nach Luzern. Wähle den Zug oder das Schiff für dein Buch."
        }
        let reihenfolge = fahrten.map(\.weg) + Weg.allCases.filter { weg in !fahrten.contains { $0.weg == weg } }
        return reihenfolge.map { weg in
            guard let f = fahrten.first(where: { $0.weg == weg }) else {
                return "Oder starte mit dem \(weg.name)."
            }
            guard let h = f.halt else { return "Mit dem \(weg.name) bist du schon angekommen." }
            let stand = h.bestätigt ? "Die Erklärung ist offen." :
                h.wahl == nil ? "Wähle eine Antwort." : "Deine Wahl kannst du ändern oder prüfen."
            return "Weiter mit dem \(weg.name). Halt \(f.position + 1) von 3. \(h.aufgabe.ort). " + stand
        }.joined(separator: " ")
    }
}

/// Ein frei beweglicher Zeitstrahl oder zwei Zählreihen. Diese Zeichen
/// verändern weder die gespeicherte Antwort noch die Zeit im Spiel.
public struct Reisematerial: Equatable, Sendable {
    public struct Gruppe: Equatable, Sendable {
        public let name, symbol: String
        public let zahl: Int
        init(_ name: String, _ symbol: String, _ zahl: Int = 1) {
            self.name = name
            self.symbol = symbol
            self.zahl = zahl
        }
    }

    public let gruppen: [Gruppe]
    public let zeiten: [Int]
    public private(set) var start: Int
    public private(set) var schritte: [Int] = []
    public private(set) var markiert: Set<Int> = []
    public var jetzt: Int { start + schritte.reduce(0, +) }
    public var anzahl: Int { gruppen.reduce(0) { $0 + $1.zahl } }

    /// Das Bild kennt die beiden Zustände, aber keine Sollmenge.
    private struct Wegnahme: Equatable, Sendable {
        let name, markiert, übrig, anleitung: String
    }
    private var wechsel: Wegnahme?
    public var wegnahme: Bool { wechsel != nil }

    public var bildanleitung: String {
        guard !gruppen.isEmpty else { return "" }
        guard let wechsel else { return "Tippe auf die Bilder. Ein zweites Tippen nimmt das Häkchen weg." }
        return wechsel.anleitung + " Tippe noch einmal, um das rückgängig zu machen."
    }

    public var bildstand: String {
        guard !gruppen.isEmpty else { return "" }
        guard let wechsel else { return "Markiert · \(markiert.count)" }
        return "\(markiert.count) \(wechsel.markiert) · \(anzahl - markiert.count) \(wechsel.übrig)"
    }

    public var bildansage: String {
        guard let gruppe = gruppen.first else { return "" }
        guard let wechsel else {
            let reihe = gruppen.map { $0.zahl == 1 ? $0.name : "\($0.name). \($0.zahl)" }
            return bildanleitung + " " + reihe.joined(separator: ". ") + ". Markiert sind \(markiert.count)."
        }
        let weg = markiert.count, rest = anzahl - weg
        let fort = weg == 1 ? "ist 1 \(wechsel.name)" : "sind \(weg) \(gruppe.name)"
        let da = rest == 1 ? "1 \(wechsel.name) ist" : "\(rest) \(gruppe.name) sind"
        return "Am Anfang sind \(anzahl) \(gruppe.name) \(wechsel.übrig). " +
            "In deinem Bild \(fort) \(wechsel.markiert). \(da) \(wechsel.übrig). " + bildanleitung
    }

    public func bildname(_ i: Int) -> String? {
        guard let wechsel, (0..<anzahl).contains(i) else { return nil }
        let stand = markiert.contains(i) ? wechsel.markiert : wechsel.übrig
        return "\(wechsel.name) \(i + 1), \(stand)"
    }

    public static func uhr(_ minute: Int) -> String {
        guard (0..<1440).contains(minute) else { return "" }
        let h = minute / 60, m = minute % 60
        return (h < 10 ? "0" : "") + String(h) + ":" + (m < 10 ? "0" : "") + String(m)
    }

    @discardableResult public mutating func beginnen(_ minute: Int) -> Bool {
        guard zeiten.contains(minute) else { return false }
        start = minute
        schritte = []
        return true
    }

    @discardableResult public mutating func gehen(_ zahl: Int) -> Bool {
        guard !zeiten.isEmpty, [-60, -10, -5, -1, 1, 5, 10, 60].contains(zahl),
              schritte.count < 120, (0..<1440).contains(jetzt + zahl) else { return false }
        schritte.append(zahl)
        return true
    }

    public mutating func zurück() { _ = schritte.popLast() }

    public mutating func markieren(_ i: Int) {
        guard (0..<anzahl).contains(i) else { return }
        if !markiert.insert(i).inserted { markiert.remove(i) }
    }

    public mutating func leeren() {
        markiert = []
        schritte = []
        start = zeiten.first ?? 0
    }

    init(klasse: Int, weg: Ausflug.Weg, halt: Int, neu: Bool, frage: String) {
        var uhren: [Int] = []
        for wort in frage.split(whereSeparator: { !$0.isNumber && $0 != ":" }) {
            let teile = wort.split(separator: ":")
            guard teile.count == 2, let h = Int(teile[0]), let m = Int(teile[1]),
                  (0..<24).contains(h), (0..<60).contains(m) else { continue }
            let z = h * 60 + m
            if !uhren.contains(z) { uhren.append(z) }
        }
        zeiten = uhren
        start = uhren.first ?? 0
        let kind = "person.fill"
        let kreis = "circle"
        switch (klasse, weg, halt) {
        case (1, .zug, 0):
            gruppen = [Gruppe("Schon da", kind, neu ? 3 : 2), Gruppe("Neu dabei", "person.badge.plus", neu ? 2 : 1)]
        case (1, .zug, 1):
            gruppen = neu ? [Gruppe("Blatt", "leaf"), Gruppe("Blume", "camera.macro"), Gruppe("Baum", "tree")] :
                [Gruppe("Fuchs", "🦊"), Gruppe("Hase", "🐰"), Gruppe("Bär", "🐻")]
        case (1, .zug, 2):
            let a = neu ? Gruppe("Stern", "star") : Gruppe("Rot", "triangle.fill")
            let b = neu ? Gruppe("Ring", kreis) : Gruppe("Gelb", "square")
            gruppen = neu ? [a, b, a, b, a] : [a, b, a, b]
        case (1, .schiff, 0):
            gruppen = [Gruppe(neu ? "Enten" : "Möwen", "bird", neu ? 6 : 4)]
            wechsel = neu
                ? Wegnahme(name: "Ente", markiert: "weggeschwommen", übrig: "am Steg",
                           anleitung: "Tippe auf jede Ente, die wegschwimmt.")
                : Wegnahme(name: "Möwe", markiert: "weggeflogen", übrig: "auf dem Steg",
                           anleitung: "Tippe auf jede Möwe, die wegfliegt.")
        case (1, .schiff, 1):
            gruppen = neu ? [Gruppe("Ente", "🦆"), Gruppe("Schwan", "🦢"), Gruppe("Küken", "🐥")] :
                [Gruppe("Stern", "star"), Gruppe("Mond", "moon"), Gruppe("Sonne", "sun.max")]
        case (1, .schiff, 2):
            let a = neu ? Gruppe("Laut", "speaker.wave.3") : Gruppe("Kurz", "circle.fill")
            let b = neu ? Gruppe("Leise", "speaker.wave.1") : Gruppe("Lang", "minus")
            gruppen = neu ? [a, b, a, b] : [a, b, a]
        case (2, .zug, 0):
            gruppen = [Gruppe("Plätze", "chair", neu ? 10 : 8)]
            wechsel = Wegnahme(name: "Platz", markiert: "besetzt", übrig: "frei",
                               anleitung: "Tippe für jede Person, die sich setzt, auf einen freien Platz.")
        case (2, .zug, 1): gruppen = (neu ? ["3", "6", "9"] : ["2", "4", "6"]).map { Gruppe($0, "tram") }
        case (2, .zug, 2):
            gruppen = [Gruppe(neu ? "Rote Koffer" : "Erste Familie", "suitcase", neu ? 9 : 7),
                       Gruppe(neu ? "Blaue Koffer" : "Zweite Familie", "suitcase.fill", neu ? 7 : 6)]
        case (2, .schiff, 0):
            gruppen = [Gruppe("Kinder", kind, neu ? 12 : 9)]
            wechsel = Wegnahme(name: "Kind", markiert: "an Bord", übrig: neu ? "am Ufer" : "am Steg",
                               anleitung: "Tippe auf jedes Kind, das an Bord geht.")
        case (2, .schiff, 1): gruppen = (neu ? ["14", "11", "8"] : ["9", "7", "5"]).map { Gruppe($0, "water.waves") }
        case (2, .schiff, 2):
            gruppen = [Gruppe(neu ? "Vorne" : "Oben", "hand.raised", neu ? 6 : 8),
                       Gruppe(neu ? "Hinten" : "Unten", "hand.raised.fill", neu ? 9 : 5)]
        default: gruppen = []
        }
    }
}

/// Eine zweite Situation zum selben Lernziel, nur nach dem Reiseentscheid.
/// Es entstehen keine neuen Heftaktionen und keine Bewertung der Fahrt.
public struct Reiseprobe: Sendable {
    public enum Aktion: Sendable {
        case wählen(Int), prüfen, neu
    }
    public let frage: String
    public let antworten: [String]
    public let material: Reisematerial
    private let richtig: Int
    private let hilfen: [String]
    private let weg: String
    public private(set) var wahl: Int?
    public private(set) var ersterVersuch: Int?
    public private(set) var fertig = false

    public var hinweis: String? {
        guard let ersterVersuch, !fertig else { return nil }
        return hilfen[ersterVersuch]
    }

    public var erklärung: String? {
        guard fertig, let wahl else { return nil }
        let text = wahl == richtig ? "Deine Wahl passt." : "Sieh dir den Weg noch einmal an."
        return text + " " + weg
    }

    public var lesetext: String {
        var teile = [frage] + antworten.enumerated().map { "Antwort \($0.offset + 1). " + $0.element + "." }
        if let wahl { teile.append("Deine Wahl. " + antworten[wahl] + ".") }
        if let hinweis { teile.append(hinweis) }
        if let erklärung { teile.append(erklärung) }
        return Lernansage.fahrplan(teile.joined(separator: " "))
    }

    @discardableResult public mutating func ausführen(_ aktion: Aktion) -> Bool {
        switch aktion {
        case .wählen(let i):
            guard !fertig, antworten.indices.contains(i), wahl != i else { return false }
            wahl = i
        case .prüfen:
            guard !fertig, let wahl else { return false }
            if ersterVersuch == nil {
                ersterVersuch = wahl
                if wahl != richtig {
                    self.wahl = nil
                    return true
                }
            }
            fertig = true
        case .neu:
            guard fertig else { return false }
            wahl = nil
            ersterVersuch = nil
            fertig = false
        }
        return true
    }

    public static func für(_ f: Ausflug.Fahrt, klasse: Int, halt: Int) -> Self? {
        guard f.halte.indices.contains(halt), f.halte[halt].bestätigt,
              f.halte.map(\.aufgabe) == Fahrplan.karten(f.weg, klasse: klasse) else { return nil }
        return aufgaben["\(klasse)|\(f.weg.rawValue)|\(halt)"]
    }

    public static func hilfe(_ f: Ausflug.Fahrt, klasse: Int) -> Reisematerial? {
        guard let h = f.halt, h.hilfe || h.bestätigt,
              f.halte.map(\.aufgabe) == Fahrplan.karten(f.weg, klasse: klasse) else { return nil }
        return Reisematerial(klasse: klasse, weg: f.weg, halt: f.position, neu: false, frage: h.aufgabe.frage)
    }

    private static let aufgaben: [String: Self] = {
        var liste: [String: Self] = [:]
        for zeile in daten.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 11, !f.contains(""), let k = Int(f[0]), let weg = Ausflug.Weg(rawValue: f[1]),
                  let stelle = Int(f[2]), let ziel = Int(f[7]), (1...6).contains(k),
                  (0..<3).contains(stelle), (0..<3).contains(ziel) else { return [:] }
            let key = f.prefix(3).joined(separator: "|")
            guard liste[key] == nil else { return [:] }
            var tipps = [f[8], f[9]]
            tipps.insert("", at: ziel)
            let werkzeug = Reisematerial(klasse: k, weg: weg, halt: stelle, neu: true, frage: f[3])
            liste[key] = Self(frage: f[3], antworten: Array(f[4...6]), material: werkzeug,
                              richtig: ziel, hilfen: tipps, weg: f[10])
        }
        return liste
    }()

    private static let daten = #"""
    1|zug|0|Drei Kinder sitzen im Zug. Zwei steigen ein. Wie viele sind es jetzt?|3 Kinder|4 Kinder|5 Kinder|2|Das waren die Kinder vor dem Halt.|Vier wären es bei einem neuen Kind. Wie viele steigen ein?|Zähle ab drei zweimal weiter. Vier, fünf. Jetzt sind es fünf Kinder.
    1|zug|1|Der Wagen mit dem Blatt fährt vorne. Der Wagen mit der Blume kommt danach. Der Wagen mit dem Baum fährt zuletzt. Was siehst du in der Mitte?|Die Blume|Das Blatt|Den Baum|0|Das Blatt fährt ganz vorne.|Der Baum fährt ganz hinten.|Die Blume hat das Blatt vor und den Baum hinter sich.
    1|zug|2|Die Wimpel zeigen Stern, Ring, Stern, Ring, Stern. Was kommt danach, wenn es so weitergeht?|Ring|Stern|Herz|0|Dann käme der Stern zweimal hintereinander.|Das Herz kommt im Muster noch gar nicht vor.|Auf jeden Stern folgt ein Ring. So entsteht das nächste Paar.
    1|schiff|0|Sechs Enten schwimmen am Steg. Zwei schwimmen weg. Wie viele bleiben?|8 Enten|4 Enten|5 Enten|1|Wird die Gruppe grösser, wenn Enten wegschwimmen?|Eine zweite Ente schwimmt auch noch weg.|Zähle von sechs zwei Schritte zurück. Fünf, vier. Vier Enten bleiben.
    1|schiff|1|Vorne schwimmt die Ente. Hinter ihr kommt der Schwan. Ganz hinten schwimmt das Küken. Wer ist direkt hinter der Ente?|Das Küken|Die Ente|Der Schwan|2|Zwischen Ente und Küken schwimmt noch ein Tier.|Beginne bei der Ente und gehe ein Tier weiter.|Der Schwan schwimmt zwischen Ente und Küken. Er folgt direkt auf die Ente.
    1|schiff|2|Die Glocke klingt laut, leise, laut, leise. Wie klingt der nächste Schlag, wenn es so weitergeht?|Leise|Laut|Laut und leise zugleich|1|Das letzte Mal war es schon leise.|Ein Schlag hat hier nur eine Lautstärke.|Das Paar beginnt laut und endet leise. Nach zwei Paaren geht es wieder laut los.
    2|zug|0|Zehn Sitzplätze sind frei. Sechs Personen setzen sich. Wie viele Plätze sind noch frei?|6 Plätze|4 Plätze|16 Plätze|1|Das sind die neu besetzten Plätze.|Wer sich setzt, braucht einen freien Platz.|Von zehn Plätzen streichst du sechs weg. Die anderen vier bleiben frei.
    2|zug|1|Die Schilder tragen die Zahlen 3, 6 und 9. Der Abstand bleibt gleich. Welche Zahl folgt?|10|11|12|2|Die bisherigen Sprünge gehen weiter als einen Schritt.|Zähle von drei bis sechs. Ist das ein Sprung von zwei?|Von drei auf sechs und von sechs auf neun sind es je drei. Neun und drei gibt zwölf.
    2|zug|2|Vom Zug kommen neun rote und sieben blaue Koffer. Wie viele sind es zusammen?|16 Koffer|15 Koffer|17 Koffer|0|Ergänze neun mit einem blauen Koffer auf zehn. Wie viele blaue bleiben?|Jeder Koffer zählt genau einmal, auch der bei der Zehn.|Einen der sieben Koffer brauchst du für die Zehn. Zehn und die übrigen sechs sind sechzehn.
    2|schiff|0|Zwölf Kinder warten am Ufer. Fünf gehen an Bord. Wie viele warten weiter am Ufer?|5 Kinder|17 Kinder|7 Kinder|2|Die fünf Kinder sind jetzt an Bord.|Schau nur auf die kleiner werdende Gruppe am Ufer.|Von zwölf nimmst du zuerst zwei weg, dann drei. Sieben bleiben am Ufer.
    2|schiff|1|Die Nummern der Bojen sind 14, 11 und 8. Die Sprünge bleiben gleich. Welche Nummer folgt?|6|5|11|1|Vergleiche deinen Schritt mit dem von vierzehn zu elf.|Die Zahlen werden bei jedem Schritt kleiner.|Es geht immer drei zurück. Acht, sieben, sechs, fünf. Die nächste Boje trägt die Fünf.
    2|schiff|2|Vorne winken sechs Personen, hinten neun. Wie viele Personen winken insgesamt?|15 Personen|14 Personen|16 Personen|0|Ergänze neun zu zehn. Was bleibt von den sechs?|Wer die Zehn voll macht, zählt vorne nicht noch einmal.|Eine Person von vorne ergänzt die neun zu zehn. Die restlichen fünf machen zusammen fünfzehn.
    3|zug|0|Abfahrten zum Wald sind um 07:10 und 07:40. Um 07:25 fährt ein Zug zum See. Du bist um 07:15 bereit. Wann fährt dein nächster Zug zum Wald?|07:10|07:25|07:40|2|Vergleiche die Abfahrt mit deiner Ankunft am Gleis.|Prüfe das Ziel dieses Zuges.|Um 07:10 bist du noch nicht da. Um 07:25 geht es zum See. Erst um 07:40 fährst du zum Wald.
    3|zug|1|Der Zug fährt um 07:40 ab. Um 08:05 bist du im Wald. Wie lange dauert die Fahrt?|15 Minuten|25 Minuten|20 Minuten|1|Bis zur vollen Stunde brauchst du schon mehr als eine Viertelstunde.|Nach 20 Minuten ist es acht Uhr. Ist die Fahrt dann zu Ende?|Von 07:40 bis 08:00 sind es 20 Minuten. Bis 08:05 sind es 5 weitere, zusammen 25 Minuten.
    3|zug|2|Du fährst um 11:48 los. Die Fahrt dauert 17 Minuten. Wann kommst du an?|12:05|12:17|11:55|0|Ein Teil der Fahrt liegt vor der vollen Stunde.|Wie weit kommst du in den ersten zehn Minuten?|Zwölf Minuten bringen dich bis 12:00. Fünf bleiben übrig. Du kommst um 12:05 an.
    3|schiff|0|Um 10:05 und 10:35 geht es zur Insel. Das Schiff um 10:20 fährt zur Bucht. Du bist um 10:08 bereit. Wann kannst du zur Insel fahren?|10:35|10:20|10:05|0|Dieses Schiff hat ein anderes Ziel.|Dieses Schiff ist bei deiner Ankunft schon weg.|Die erste Inselfahrt ist vorbei. Das nächste Schiff zur Insel fährt um 10:35.
    3|schiff|1|Die Überfahrt beginnt um 10:35 und endet um 11:10. Wie lange dauert sie?|25 Minuten|35 Minuten|45 Minuten|1|25 Minuten bringen dich bis elf Uhr. Wie weit ist es dann noch?|Prüfe deine Minuten bis elf Uhr.|Bis 11:00 sind es 25 Minuten, danach noch 10. Zusammen sind es 35 Minuten.
    3|schiff|2|Das Boot legt um 08:54 ab. Nach 19 Minuten erreicht es den Hafen. Wann ist das?|09:19|09:03|09:13|2|Die Fahrt hat schon vor neun Uhr begonnen.|Prüfe, ob der Zehner der Fahrzeit fehlt.|Sechs Minuten bis 09:00 und noch dreizehn Minuten ergeben 09:13.
    4|zug|0|Alle drei Züge erreichst du. Linde fährt von 09:04 bis 09:36, Ahorn von 09:12 bis 09:32 und Tanne von 09:15 bis 09:33. Welcher ist zuerst am Ziel?|Ahorn|Linde|Tanne|0|Der erste Start ist nicht immer die erste Ankunft.|Die kürzeste Fahrt kann später enden. Schau nur auf die Zielzeiten.|Vergleiche 09:36, 09:32 und 09:33. Ahorn ist um 09:32 zuerst da.
    4|zug|1|Du kommst um 09:32 an und brauchst 7 Minuten zum Umsteigen. Anschlüsse fahren um 09:37, 09:40 und 09:50. Welchen erreichst du zuerst?|09:37|09:40|09:50|1|Bis zu diesem Zug bleiben nur fünf Minuten.|Prüfe, ob schon der Zug davor nach deinem Fussweg abfährt.|Um 09:39 bist du am Gleis. Eine Minute später fährt der erste erreichbare Zug um 09:40.
    4|zug|2|Du startest um 09:12, steigst zwischen 09:32 und 09:40 um und kommst um 10:02 an. Wie lange dauert die Reise mit Umsteigen?|42 Minuten|50 Minuten|58 Minuten|1|Die Wartezeit gehört dazu.|Beim Vergleich von Start und Ziel ist die Pause schon dabei.|Von 09:12 bis 10:00 sind es 48 Minuten. Bis 10:02 werden es 50 Minuten.
    4|schiff|0|Boot Blau fährt von 13:10 bis 13:44, Grün von 13:20 bis 13:47 und Weiss von 13:16 bis 13:46. Welches fährt am kürzesten?|Blau|Weiss|Grün|2|Vergleiche die Dauer, nicht nur die erste Ankunft.|Berechne auch die Fahrzeit des zuletzt gestarteten Boots.|Blau fährt 34 Minuten, Grün 27 und Weiss 30. Grün ist am kürzesten unterwegs.
    4|schiff|1|Ankunft um 13:47. Du brauchst 9 Minuten bis zum nächsten Steg. Boote fahren um 13:55, 14:00 und 14:12. Welches erreichst du zuerst?|14:00|14:12|13:55|0|Gehe von der Ankunft neun Minuten weiter. Welche Abfahrt liegt danach am nächsten?|Bis zu diesem Boot sind es nur acht Minuten.|Du bist um 13:56 bereit. Das Boot um 14:00 erreichst du zuerst.
    4|schiff|2|Die Reise beginnt um 13:20. Von 13:47 bis 14:00 wechselst du das Boot. Deine Fahrt endet um 14:25. Wie lange bist du insgesamt unterwegs?|52 Minuten|75 Minuten|65 Minuten|2|Deine Zeit an Land zählt mit.|Gehe zuerst von 13:20 genau eine Stunde weiter.|Von 13:20 bis 14:20 ist es eine Stunde. Noch fünf Minuten ergeben 65 Minuten.
    5|zug|0|Ankunft laut Plan um 16:52. Der Zug startet 14 Minuten zu spät und holt 4 Minuten auf. Wann hält er am Ziel?|17:06|17:02|17:10|1|Die Verspätung wird unterwegs kleiner.|Aufholen verkürzt den Rückstand.|Von 14 Minuten Rückstand bleiben 10. Zehn Minuten nach 16:52 ist es 17:02.
    5|zug|1|Du kommst um 17:02 an. Der Fussweg dauert 9 Minuten. Ab 16:54 fährt alle 15 Minuten ein Zug. Welchen erreichst du zuerst?|17:24|17:09|17:39|0|Wie viele Minuten bleiben dir von der Ankunft bis zu dieser Abfahrt?|Gehe in der Abfahrtsreihe einen Takt zurück und vergleiche.|Ab 17:11 bist du bereit. Nach 16:54 folgen 17:09 und 17:24. Um 17:24 kannst du mitfahren.
    5|zug|2|Geplant war die Abfahrt um 17:09. Du fährst um 17:24. Die geplante Fahrt dauert 31 Minuten, deine nur 26 Minuten. Wie viel später bist du am Ziel?|15 Minuten|20 Minuten|10 Minuten|2|Die zweite Fahrt ist kürzer. Berücksichtige auch das.|Überlege, ob die kürzere Fahrzeit den Abstand vergrössert.|Geplant war die Ankunft um 17:40. Du kommst um 17:50 an. Das sind zehn Minuten später.
    5|schiff|0|Planmässig wärst du um 11:56 im Hafen. Das Boot startet 11 Minuten zu spät. Die Überfahrt dauert 4 Minuten weniger. Wann kommst du an?|12:03|12:07|12:11|0|Die kürzere Überfahrt gleicht einen Teil der Verspätung aus.|Vier Minuten weniger auf dem Wasser verkleinern den Rückstand.|Elf Minuten später los und vier Minuten kürzer unterwegs ergeben sieben Minuten Verspätung. Es wird 12:03.
    5|schiff|1|Ankunft um 12:03. Für den Wechsel brauchst du 6 Minuten. Die Boote legen ab 11:55 alle 8 Minuten ab. Welches erreichst du zuerst?|12:03|12:19|12:11|2|Du musst noch zum neuen Steg gehen.|Prüfe auch das Boot einen Takt davor.|Ab 12:09 bist du bereit. Nach 11:55 folgen 12:03 und 12:11. Das Boot um 12:11 passt.
    5|schiff|2|Abfahrt um 12:11. Du fährst 32 Minuten und gehst dann 9 Minuten. Die Vorstellung beginnt um 13:00. Wie viele Minuten bleiben davor?|17 Minuten|8 Minuten|9 Minuten|1|17 Minuten liegen zwischen Anlegen und Beginn. Was braucht noch Zeit?|Der Fussweg und die Zeit nach dem Fussweg sind zwei verschiedene Zeiten.|Ankunft am Steg um 12:43. Am Eingang bist du um 12:52. Bis 13:00 bleiben acht Minuten.
    6|zug|0|Der Anschluss fährt um 18:05. Der erste Zug braucht 28 Minuten, der Gleiswechsel 9 Minuten. Genau 9 Minuten reichen. Wann musst du spätestens abfahren?|17:37|17:56|17:28|2|Rechne auch die Zeit für den Gleiswechsel ein.|Das wäre die späteste Ankunft vor dem Wechsel.|Rechne rückwärts. Neun Minuten vor 18:05 ist es 17:56. Weitere 28 Minuten zurück ergeben 17:28.
    6|zug|1|Ankunft laut Plan um 17:50. Der Anschluss fährt um 18:05. Der Weg dauert mindestens 9 Minuten. Wie viel Verspätung darf der erste Zug höchstens haben?|6 Minuten|15 Minuten|9 Minuten|0|Ein Teil der verfügbaren Zeit gehört dem Fussweg.|Das ist die benötigte Wegzeit. Gesucht ist der übrige Teil.|Zwischen 17:50 und 18:05 liegen 15 Minuten. Nach Abzug von neun Minuten bleiben sechs Minuten Reserve.
    6|zug|2|Du erreichst beide Züge. Rot kommt um 18:32 an, danach gehst du 11 Minuten. Blau kommt um 18:27 an, danach gehst du 19 Minuten. Wer ist früher beim Markt und um wie viel?|Blau um 5 Minuten|Rot um 3 Minuten|Rot um 8 Minuten|1|Am Bahnhof ist Blau früher. Rechne beide Fusswege hinzu.|Acht Minuten trennen nur die Fusswege. Vergleiche die Ankunft am Markt.|Mit Rot bist du um 18:43 da, mit Blau um 18:46. Rot ist drei Minuten früher.
    6|schiff|0|Dein Anschluss legt um 16:12 ab. Die erste Fahrt dauert 29 Minuten und der Weg zum Steg 8 Minuten. Genau 8 Minuten reichen. Wann musst du spätestens ablegen?|15:43|16:04|15:35|2|Der Wechsel am Steg braucht auch Zeit.|Dann müsstest du bereits aus dem ersten Boot steigen.|Um 16:04 musst du am ersten Steg sein. Ziehe 29 Minuten ab. Die späteste Abfahrt ist um 15:35.
    6|schiff|1|Laut Plan kommst du um 15:58 an. Der Anschluss geht um 16:12. Du kommst 3 Minuten später als geplant und gehst 8 Minuten. Wie viel Reserve bleibt?|6 Minuten|3 Minuten|11 Minuten|1|Vergleiche die tatsächliche Ankunft mit der geplanten.|Nach dem Anlegen braucht es noch Zeit für den Fussweg.|Du kommst um 16:01 an und bist um 16:09 am neuen Steg. Drei Minuten bleiben.
    6|schiff|2|Du erreichst beide Schiffe. Stern legt um 16:34 an, dann gehst du 6 Minuten. Mond legt um 16:30 an, dann gehst du 12 Minuten. Wer ist früher beim Konzert und um wie viel?|Stern um 2 Minuten|Mond um 4 Minuten|Stern um 6 Minuten|0|Am Steg ist Mond früher. Beachte die Wege zum Konzert.|Sechs Minuten trennen die Fusswege. Vergleiche die Ankunftszeiten beim Konzert.|Mit Stern kommst du um 16:40 zum Konzert, mit Mond um 16:42. Stern ist zwei Minuten früher.
    """#
}
