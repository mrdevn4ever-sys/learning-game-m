import Foundation

/// Drei benannte Plätze und eine überzählige Karte. Der Katalog ist Teil der
/// ersten Journalversion. Keine Änderung der Reihenfolge bei alten Einträgen.
public struct Medienfolge: Equatable, Identifiable, Sendable {
    public let code: String
    public let klasse: Int
    public let titel, szene, auftrag, tipp, schritt, grund, wechsel, beispiel: String
    public let plätze: [String]
    private let texte: [String]
    private let folge: [Int]
    public var id: String { "medienfolge-" + code }

    public static let alle = lesen(daten)
    public static func finden(_ code: String) -> Self? { alle.first { $0.code == code } }
    public static func angebot(_ ort: Reisekanton, _ klasse: Int) -> [Self] {
        guard (1...6).contains(klasse), ort.fächer(stufe: klasse).contains(.informatik) else { return [] }
        return alle.filter { $0.klasse == klasse }
    }

    static func lesen(_ daten: String) -> [Self] {
        var liste = [Self]()
        for zeile in daten.split(separator: "\n") {
            let r = zeile.components(separatedBy: "|")
            guard r.count == 18, r.allSatisfy({ !$0.trimmingCharacters(in: .whitespaces).isEmpty }),
                  r[0].hasPrefix("MI."), let k = Int(r[1]), (1...6).contains(k) else { return [] }
            let p = [r[5], r[7], r[9]], a = [r[6], r[8], r[10], r[11]]
            let f = r[17].compactMap(\.wholeNumberValue)
            guard Set(p).count == 3, Set(a).count == 4, r[17].count == 4,
                  f.sorted() == [0, 1, 2, 3] else { return [] }
            liste.append(Self(code: r[0], klasse: k, titel: r[2], szene: r[3], auftrag: r[4],
                              tipp: r[12], schritt: r[13], grund: r[14], wechsel: r[15], beispiel: r[16],
                              plätze: p, texte: a, folge: f))
        }
        guard liste.count == 20, Set(liste.map(\.code)).count == 20,
              Set(liste.map(\.titel)).count == 20 else { return [] }
        return liste
    }

    private func reihe(_ nr: Int) -> [Int] {
        let i = nr > 0 ? (nr - 1) % 4 : 0
        return Array(folge.dropFirst(i)) + Array(folge.prefix(i))
    }

    public func karten(_ nr: Int) -> [String] { reihe(nr).map { texte[$0] } }
    fileprivate func abweichungen(_ nr: Int, _ wahl: [Int]) -> [Int] {
        let r = reihe(nr)
        return plätze.indices.filter { r[wahl[$0]] != $0 }
    }
    public var zuordnung: [String] { plätze.indices.map { plätze[$0] + " · " + texte[$0] } }

    public func anzeige(_ index: Int, nr: Int) -> String {
        guard (0...3).contains(index) else { return "" }
        return karten(nr)[index]
    }
}

public struct Medienmappe: Equatable, Sendable {
    public struct Kennung: Codable, Hashable, Sendable {
        public let kanton: Reisekanton
        public let code: String
        public let nr: Int
    }

    public enum Angabe: String, Codable, CaseIterable, Sendable {
        case gezeigt, üben, offen
        public var text: String {
            switch self {
            case .gezeigt: "Ich habe meinen Weg gezeigt."
            case .üben: "Ich möchte weiter üben."
            case .offen: "Ich lasse das offen."
            }
        }
    }

    public enum Zug: Equatable, Codable, Sendable {
        case start, legen(Int, Int), entfernen(Int, Int), hilfe(Int), hören
        case prüfen(Int), zeigen, wechseln, beispiel, abschliessen(Angabe)
    }

    public struct Versuch: Equatable, Sendable {
        public let wahl, abweichungen: [Int]
        public let hilfen: Int
        public let ton: Bool
    }

    public struct Blatt: Identifiable, Equatable, Sendable {
        public let id: Kennung
        public let beginn: Int64
        fileprivate let zeitfolge: Int
        fileprivate let früher: Int64?
        public fileprivate(set) var karten: [Int?] = [nil, nil, nil]
        public fileprivate(set) var hilfen = 0
        public fileprivate(set) var ton = false
        public fileprivate(set) var versuche = [Versuch]()
        public fileprivate(set) var geöffnet = false
        public fileprivate(set) var übertragen = false
        public fileprivate(set) var beispiel = false
        public fileprivate(set) var angabe: Angabe?
        public fileprivate(set) var ende: Int64?
        public var fertig: Bool { angabe != nil }
        public var vergleich: Bool { geöffnet || versuche.last?.abweichungen.isEmpty == true || versuche.count == 2 }
        public var frei: Int? { karten.firstIndex(of: nil) }
        public var prüfbar: Bool {
            !vergleich && frei == nil && karten.compactMap { $0 } != versuche.last?.wahl
        }
        public enum Ort: Hashable, Sendable {
            case titel, hilfe, schritt, platz, prüfen, meldung, wechsel, beispiel, ende
        }

        /// Bei einem abgeschlossenen Blatt soll «Vergleich öffnen» zur
        /// Auswertung führen. Das Abschliessen selbst bleibt bei der Angabe.
        public var einstieg: Ort {
            if fertig { return .meldung }
            if beispiel { return .beispiel }
            if übertragen { return .wechsel }
            if vergleich { return .meldung }
            if frei == nil { return prüfbar ? .prüfen : .meldung }
            if karten.contains(where: { $0 != nil }) || !versuche.isEmpty { return .platz }
            if hilfen == 2 { return .schritt }
            return hilfen == 1 ? .hilfe : .titel
        }
        public var nächsterSchritt: String {
            if fertig { return "Schau dir deinen Vergleich an." }
            if übertragen { return "Probiere die Änderung aus." }
            if vergleich { return "Vergleiche die Karten und öffne die Änderung." }
            if let frei { return "Lege eine Karte auf Platz \(frei + 1)." }
            return prüfbar ? "Prüfe deine drei Karten." : "Ändere deine Wahl oder öffne die Lösung."
        }
        public var meldung: String? {
            if geöffnet { return "Du hast die Lösung selbst geöffnet." }
            guard let v = versuche.last, let a = Medienfolge.finden(id.code) else { return nil }
            guard let i = v.abweichungen.first else {
                return versuche.count == 1 ? "Alle drei Karten passen." : "Jetzt passen alle drei Karten."
            }
            let start = "Bei deiner letzten Prüfung passten \(3 - v.abweichungen.count) von 3 Karten."
            if vergleich { return start + " Vergleiche «" + a.plätze[i] + "» mit der Lösung." }
            let art = v.abweichungen.count == 1 ? "Schau auch auf die übrige Karte." : "Vergleiche die Plätze miteinander."
            return start + " Prüfe «" + a.plätze[i] + "» nochmals. " + art
        }

        public var bericht: String {
            guard let a = Medienfolge.finden(id.code) else { return "Auftrag nicht verfügbar." }
            var text = ["\(id.kanton.rawValue) · \(a.klasse). Klasse · \(id.code) · \(a.titel) · Runde \(id.nr)"]
            for (n, v) in versuche.enumerated() {
                let ab = v.abweichungen.map { a.plätze[$0] }.joined(separator: ", ")
                text.append("Versuch \(n + 1) · \(3 - v.abweichungen.count) von 3 Karten passend." +
                            (ab.isEmpty ? "" : " Abweichung bei «" + ab + "».") +
                            " Hilfen \(v.hilfen) von 2." + (v.ton ? " Vorlesen angefragt." : ""))
            }
            if versuche.isEmpty { text.append("Keine Zuordnung geprüft.") }
            if geöffnet { text.append("Lösung selbst geöffnet.") }
            text.append("Insgesamt \(hilfen) von 2 Hilfen." + (ton ? " Vorlesen vor der Lösung angefragt." : ""))
            if übertragen { text.append("Änderung geöffnet." + (beispiel ? " Beispiel geöffnet." : "")) }
            text.append(angabe.map { "Eigene Angabe · " + $0.text } ?? "Noch offen.")
            text.append("Die App prüft nur die Zuordnung. Die praktische Arbeit und weitere Hilfen bleiben unbekannt.")
            return text.joined(separator: "\n")
        }
        fileprivate var pause: Int64 {
            if versuche.count == 1, versuche[0].abweichungen.isEmpty, versuche[0].hilfen == 0,
               !beispiel, angabe == .gezeigt { return 259200 }
            return 86400
        }
    }

    public private(set) var blätter = [Blatt]()
    private var zeitfolge = 0
    private var zuletzt: Int64?
    public init() {}

    public func letztes(_ ort: Reisekanton, _ code: String) -> Blatt? {
        blätter.last { $0.id.kanton == ort && $0.id.code == code }
    }
    public func nächste(_ ort: Reisekanton, _ code: String) -> Kennung {
        Kennung(kanton: ort, code: code, nr: (letztes(ort, code)?.id.nr ?? 0) + 1)
    }
    mutating func gerätezeit(_ zeit: Int64) {
        if zeit == 0 || zeit < (zuletzt ?? 0) { zeitfolge += 1 }
        zuletzt = zeit
    }
    public func termin(_ id: Kennung, jetzt: Int64) -> Int64? {
        guard let b = letztes(id.kanton, id.code), b.id == id, b.beginn > 0, b.zeitfolge == zeitfolge,
              let ende = b.ende, ende >= b.beginn, ende <= 253402300799 - b.pause,
              jetzt >= (zuletzt ?? ende), jetzt <= 253402300799 else { return nil }
        let ziel = ende + b.pause
        return min(ziel, b.früher ?? ziel)
    }

    mutating func anwenden(_ id: Kennung, _ zug: Zug, ort: Reisekanton, klasse: Int, zeit: Int64) -> Bool {
        guard id.kanton == ort, id.code.utf8.count <= 24, (0...253402300799).contains(zeit),
              let a = Medienfolge.finden(id.code), a.klasse == klasse,
              ort.fächer(stufe: klasse).contains(.informatik) else { return false }
        if zug == .start {
            guard id == nächste(ort, id.code), letztes(ort, id.code)?.fertig != false else { return false }
            let alt = letztes(ort, id.code).flatMap { termin($0.id, jetzt: zeit) }
            gerätezeit(zeit)
            blätter.append(Blatt(id: id, beginn: zeit, zeitfolge: zeitfolge, früher: alt.flatMap { $0 > zeit ? $0 : nil }))
            return true
        }
        guard let i = blätter.lastIndex(where: { $0.id == id }), !blätter[i].fertig else { return false }
        var b = blätter[i]
        switch zug {
        case .start: return false
        case .legen(let p, let k):
            guard !b.vergleich, b.frei == p, (0...3).contains(k), !b.karten.contains(k) else { return false }
            b.karten[p] = k
        case .entfernen(let p, let k):
            guard !b.vergleich, b.karten.indices.contains(p), b.karten[p] == k else { return false }
            b.karten[p] = nil
        case .hilfe(let n):
            guard !b.vergleich, n == b.hilfen + 1, n <= 2 else { return false }
            b.hilfen = n
        case .hören:
            guard !b.ton, !b.vergleich else { return false }
            b.ton = true
        case .prüfen(let n):
            guard b.prüfbar, n == b.versuche.count + 1 else { return false }
            let w = b.karten.compactMap { $0 }
            b.versuche.append(Versuch(wahl: w, abweichungen: a.abweichungen(id.nr, w), hilfen: b.hilfen, ton: b.ton))
        case .zeigen:
            guard !b.vergleich else { return false }
            b.geöffnet = true
        case .wechseln:
            guard b.vergleich, !b.übertragen else { return false }
            b.übertragen = true
        case .beispiel:
            guard b.übertragen, !b.beispiel else { return false }
            b.beispiel = true
        case .abschliessen(let wert):
            guard b.übertragen else { return false }
            b.angabe = wert
            b.ende = zeit
        }
        gerätezeit(zeit)
        blätter[i] = b
        return true
    }
}

extension Medienfolge {
    public func lesetext(_ b: Medienmappe.Blatt) -> String? {
        guard b.id.code == code else { return nil }
        var teile = [titel, szene, auftrag]
        if b.hilfen >= 1 { teile.append(tipp) }
        if b.hilfen >= 2 { teile.append(schritt) }
        for i in plätze.indices {
            let name = b.karten[i].map { anzeige($0, nr: b.id.nr) } ?? "frei"
            teile.append(plätze[i] + " · " + name)
        }
        if let meldung = b.meldung { teile.append(meldung) }
        if b.vergleich {
            teile += zuordnung + [grund]
            if b.übertragen { teile.append(wechsel) }
            if b.beispiel { teile.append(beispiel) }
            if let angabe = b.angabe { teile.append(angabe.text) }
        } else {
            teile.append(b.nächsterSchritt)
            let k = karten(b.id.nr)
            teile += k.indices.filter { !b.karten.contains($0) }.map { k[$0] }
        }
        return teile.joined(separator: " … ")
    }

    static let daten = #"""
    MI.1.2.a|2|Murmelzauber|Am Kiosk wirbt ein Plakat für einen Beutel Murmeln. Darauf stehen vier Sätze.|Drei Sätze locken zum Kauf. Wie machen sie das?|Ruft zum Kauf auf|Hol dir den Beutel!|Macht Zeitdruck|Nur noch heute im Angebot!|Verspricht Freude|Jeder Wurf ein Riesenspass!|Im Beutel sind sechs Murmeln.|Was sollst du tun, wann und mit welchem Gefühl?|Zeige mit den Händen das Zugreifen, die Eile und die Freude. Welche Wörter passen dazu?|«Hol dir» fordert zum Kauf auf. «Nur noch heute» drängt zur Eile. «Riesenspass» verspricht Freude. Sechs Murmeln gibt bloss die Menge an.|Male ein Plakat für einen Kreisel. Locke mit Spass und Eile.|Ein Wirbel voller Spass! Nur bis heute Abend!|2031
    MI.1.2.c|3|Wo tanzt der Drache?|Plakat am Tor · Das Drachenspiel beginnt um 15 Uhr im Hof. Festheft · Bei Regen spielen wir in der Halle. Der Eintritt ist frei.|Finde zu jeder Frage die Antwort mit der richtigen Fundstelle.|Wann geht es los?|Um 15 Uhr laut Plakat.|Wo ist es bei Regen?|In der Halle laut Festheft.|Was kostet der Eintritt?|Er ist gratis laut Festheft.|Um 15 Uhr laut Festheft.|Prüfe auch, in welchem Text du die Antwort findest.|Zeichne für jeden Text ein Blatt und trage die Angaben ein.|Die Zeit steht nur auf dem Plakat. Halle bei Regen und freier Eintritt stehen im Festheft. Auf der übrigen Karte stimmt die Uhrzeit, aber die Fundstelle ist falsch.|Schreib für einen trockenen Tag auf, wo das Spiel ist und wo du das gelesen hast.|Bei trockenem Wetter ist das Spiel im Hof. Das steht auf dem Plakat.|0312
    MI.1.2.d|4|Der Frosch im Tonstudio|Im Hörstück rülpst ein Frosch ins Mikrofon. Er zupft ein Gummiband erst locker, dann straff. Man hört zwei Töne. Er sagt, dass das straffe Band höher klingt.|Wie bringt dich das Hörstück zum Lachen und zum Lernen?|Was soll lustig sein?|Der Frosch rülpst ins Mikrofon.|Was er zweimal zupft|Das Gummiband, locker und straff.|Welcher Ton ist höher?|Das straffe Band klingt höher.|Das lockere Band klingt höher.|Was hörst du selbst und was erklärt dir der Frosch?|Zeichne eine Lachmaske, ein Ohr und eine Sprechblase. Was passt wohin?|Der Rülpser soll zum Lachen bringen. Beim Zupfen kannst du die Töne vergleichen. Der Frosch ordnet den höheren Ton dem straffen Band zu. Die übrige Karte vertauscht die Töne.|Erfinde einen anderen lustigen Anfang. Spiele beide Töne mit der Stimme vor und erkläre sie.|Der Frosch quakt sich heiser. Dann piepst er hoch wie das straffe Band und brummt tief wie das lockere.|3201
    MI.1.2.e|5|Wie viele Becher fehlen?|Alle Becher fürs Fest stammen aus einer Lieferung. Die Rechnung nennt 50 Stück. Die Strichliste der Ausgabe zeigt 8 Gruppen zu je 5 Bechern. 34 Becher sind zurück.|Belege mit den passenden Zahlen, wie viele ausgegebene Becher noch fehlen.|Ausgabe laut Strichliste|8 mal 5 ergibt 40 Becher.|Zurück laut Zählung|34 Becher sind zurück.|Noch ausstehend|40 minus 34 ergibt 6 Becher.|50 minus 34 ergibt 16 fehlende Becher.|Sind alle gekauften Becher über die Theke gegangen?|Zeichne für jede ausgegebene Gruppe fünf Punkte. Streiche die Rückgaben durch.|Die Strichliste belegt 40 Ausgaben. Die Rückgabe zählt 34. Es fehlen 6. Die Rechnung enthält auch die 10 Becher, die gar nie ausgegeben wurden.|Drei weitere Becher kommen zurück. Aktualisiere die Zählung und berechne, wie viele noch fehlen.|Jetzt sind 37 zurück. 40 minus 37 ergibt 3 fehlende Becher.|0123
    MI.1.3.b|2|Ein Hut geht baden|Drei Bilder erzählen eine Geschichte. Erst trägt eine Ente einen roten Hut. Dann weht er in den Teich. Zuletzt schiebt ein Frosch ihn ans Ufer.|Finde zu jedem Bild einen Satz. Stell damit die Bilder der Reihe nach vor.|Ente im Hut|Die Ente trägt einen roten Hut.|Fliegender Hut|Der Wind bläst den Hut in den Teich.|Helfer am Ufer|Ein Frosch schiebt den Hut ans Ufer.|Die Ente holt den Hut selbst aus dem Wasser.|Wer macht am Schluss etwas?|Zeige mit der Hand, wie der Hut sitzt, fliegt und zum Ufer gleitet.|Zuerst trägt die Ente den Hut. Dann bläst ihn der Wind ins Wasser. Am Ende hilft der Frosch. Die Ente holt den Hut also nicht selbst.|Zeichne ein viertes Bild und stell es mit einem Satz vor.|Die Ente setzt dem Frosch den Hut auf.|1302
    MI.1.3.d|4|Das Geheimnis im Bastelfilm|Ein erfundener Film für alle zeigt ein Floss aus Zapfen. Im Bild liegt ein Brief mit der Wohnadresse. Im Ton fällt eine private Handynummer. Im Abspann steht der volle Name des Kindes.|Entferne die drei privaten Angaben. Lass die Basteltipps im Film.|Im Bild ändern|Den Brief aus dem Bild schneiden.|Im Ton ändern|Die Stelle mit der Handynummer stumm schalten.|Im Abspann ändern|Den vollen Namen durch «Bastelteam» ersetzen.|Die Anleitung zum Binden der Zapfen löschen.|Wo kann man etwas Privates sehen, hören oder lesen?|Zeichne ein Auge, ein Ohr und ein Blatt für den Abspann. Markiere je eine Art privater Angabe.|Der Brief verrät die Adresse, der Ton die Nummer und der Abspann den Namen. Die Anleitung zeigt nur, wie das Floss hält. Sie darf bleiben.|Plane eine neue Aufnahme, bei der du nichts mehr entfernen musst.|Ich zeige nur Zapfen und Schnur, erkläre die Knoten und schreibe am Ende «Bastelteam».|0132
    MI.1.3.e|5|Wer summt im Schulgarten?|Im Gartenheft auf Seite 4 unter Montag steht, dass am Lavendel 12 Hummeln und 5 Honigbienen gezählt wurden. Auf Seite 5 unter Dienstag stehen 8 Hummeln.|Baue für die Schulzeitung eine Meldung zur Hummelzählung vom Montag. Gib die genaue Fundstelle an.|Meldung in eigenen Worten|Am Montag sah das Team am Lavendel ein Dutzend Hummeln.|Name der Quelle|Gartenheft|Seite und Eintrag|Seite 4, Eintrag vom Montag|Seite 5, Eintrag vom Dienstag|Ein Dutzend sind zwölf. Wo findest du diese Zahl bei den Hummeln?|Schreib die Meldung auf einen Zettel. Zeichne einen Pfeil von der Zahl zur Stelle im Heft.|Ein Dutzend gibt die 12 Hummeln in eigenen Worten wieder. Die Zahl steht im Gartenheft auf Seite 4 unter Montag. Seite 5 belegt nur die 8 Hummeln vom Dienstag.|Verfasse eine Meldung zum Dienstag mit genauer Quelle.|Am Dienstag zählte das Team acht Hummeln. Quelle ist das Gartenheft, Seite 5, Eintrag vom Dienstag.|0231
    MI.1.3.f|6|Wohin mit dem Pinsel?|Auf einem Schild steht, man solle nach dem Malen die Utensilien reinigen und deponieren. Kinder der ersten Klasse fragen, was Utensilien sind, wie man sie reinigt und wohin sie gehören. Pinsel werden im Wasserbecher ausgespült und ins blaue Glas gestellt.|Ersetze den alten Text durch drei kurze Zeilen. Beantworte jede Frage genau.|Was ist gemeint?|Nimm deinen Pinsel.|Wie geht das Reinigen?|Spüle ihn im Wasserbecher aus.|Wohin danach?|Stell ihn ins blaue Glas.|Deponiere ihn im vorgesehenen Gefäss.|Was können die Kinder im Raum direkt erkennen?|Skizziere drei Bilder für Gegenstand, Handlung und Ziel.|Pinsel nennt den Gegenstand. Ausspülen im Wasserbecher zeigt den Handgriff. Das blaue Glas ist leicht zu finden. «Vorgesehenes Gefäss» lässt offen, welches gemeint ist.|Das Glas ist jetzt grün. Einige Kinder lesen erst einzelne Wörter. Gestalte die letzte Zeile mit Bild und Text neu.|Ich zeichne einen Pinsel im grünen Glas. Darunter steht «Ins grüne Glas».|2031
    MI.2.1.a|1|Das Tierlotto|Fisch, Ente, Hund und Spinne sind auf vier Karten. Der Fisch hat keine Beine. Die Ente hat zwei, der Hund vier und die Spinne acht.|Lege in jedes Fach ein Tier. So findest du es schnell wieder.|Keine Beine|Fisch|Zwei Beine|Ente|Vier Beine|Hund|Spinne|Schau bei jedem Tier nur auf die Beine.|Male für jedes Bein einen Punkt neben das Tier. Beim Fisch bleibt die Reihe leer.|Der Fisch hat keine Beine, die Ente zwei und der Hund vier. Für die acht Beine der Spinne fehlt ein Fach.|Zeichne ein neues Fach für die übrige Karte. Male ein weiteres Tier mit vier Beinen und sortiere es ein.|Das neue Fach heisst «Acht Beine». Dort liegt die Spinne. Eine Katze kommt zum Hund.|3012
    MI.2.1.b|5|Früchte am Pausenkiosk|Auf der Verkaufsliste stehen 4 Äpfel, 2 Birnen und 6 Zwetschgen. Im Schaubild steht jeder Punkt für 2 verkaufte Früchte.|Ordne jeder Zeile der Liste die passende Punktreihe zu.|4 Äpfel|Zwei Punkte|2 Birnen|Ein Punkt|6 Zwetschgen|Drei Punkte|Vier Punkte|Bilde zuerst Paare aus den Früchten.|Zeichne für die Äpfel vier Striche. Kreise immer zwei Striche zusammen ein.|Vier Äpfel ergeben zwei Paare, zwei Birnen ein Paar und sechs Zwetschgen drei Paare. Vier Punkte würden für acht Früchte stehen. So viele hat keine Sorte.|Verkaufe auf dem Papier noch zwei Birnen und vier Äpfel. Schreibe die neue Liste und zeichne die Punktreihen.|8 Äpfel bekommen vier Punkte, 4 Birnen zwei Punkte und 6 Zwetschgen drei Punkte.|2013
    MI.2.1.d|5|Ein Gewitter im Schuhkarton|Für dein Papiertheater hast du vier Dateien. Hier steht JPG für ein Foto, MP3 für Ton, MP4 für einen Film und PDF für einen Bastelbogen.|Ordne jedem Teil der Aufführung die passende Datei zu.|Foto für die Rückwand|Gewitter.jpg|Donner zum Abspielen|Gewitter.mp3|Film mit zuckenden Blitzen|Gewitter.mp4|Gewitter.pdf|Schau auf die Zeichen nach dem Punkt.|Falte ein Blatt in drei Spalten. Zeichne als Überschriften ein Foto, ein Ohr und einen Filmstreifen.|Das Foto für die Rückwand steckt in der JPG-Datei. Die MP3-Datei lässt den Donner hören. Die MP4-Datei zeigt die Blitze in Bewegung. Den Bastelbogen im PDF braucht es hier noch nicht.|Du willst den Bastelbogen ausdrucken und statt Donner neu aufgenommenen Regen abspielen. Schreibe zwei passende Dateinamen auf.|Gewitter.pdf liefert den Bastelbogen. Regen.mp3 enthält das Regengeräusch.|1302
    MI.2.1.f|6|Zwei Wege zur Hütte|Im Ordner Lager liegen Wald und See. Nur Wald enthält den Ordner Hütte. Auf dem Wanderplan führen vom Lager Wege zum Wald und zum See. Von beiden Orten führt je ein Weg zur Hütte.|Finde die Ordnerfolge. Ordne dann die beiden Zeichenaufträge zu und zeichne das Wegenetz auf Papier.|Ordnerfolge bis zur Hütte|Lager, Wald, Hütte|Zwei Wege ab Lager|Verbinde Lager mit Wald und Lager mit See.|Zwei Wege zur Hütte|Verbinde Wald mit Hütte und See mit Hütte.|Lager, See, Hütte|Prüfe für jeden Schritt, ob du einen Ordner öffnest oder einen Wanderweg gehst.|Zeichne für den Ordnerbaum Lager oben und Wald und See darunter. Ergänze Hütte nur einmal.|Im Ordnerbaum kommst du über Wald zur Hütte. Lager, See, Hütte scheidet als Ordnerfolge aus. Im Wegenetz verbindest du das Lager mit Wald und See und beide mit derselben Hütte.|Verschiebe den Ordner Hütte von Wald nach See. Zeichne den neuen Baum und daneben das unveränderte Wegenetz.|Im Baum führt nur Lager, See, Hütte zum Ziel. Im Netz führen weiterhin zwei Wege vom Lager zur Hütte, einer über Wald und einer über See.|2301
    MI.2.2.a|1|Der kleine Teich|Male erst einen Teich. Male dann einen Frosch hinein. Male zuletzt eine Krone auf seinen Kopf.|Was malst du wann?|Zuerst|Ich male den Teich.|Danach|Ich male den Frosch.|Zuletzt|Ich male die Krone.|Ich male eine Blume ans Ufer.|Was braucht der Frosch zum Schwimmen?|Zeige mit dem Finger auf den Kopf, der die Krone bekommt.|Zuerst kommt der Teich, dann der Frosch hinein und zuletzt die Krone auf seinen Kopf. Eine Blume kommt in der Anleitung gar nicht vor.|Male statt der Krone einen Hut. Sage beim Malen die Schritte auf.|Ich male den Teich. Dann male ich den Frosch hinein. Zuletzt male ich ihm einen Hut.|0123
    MI.2.2.b|5|Hüpfen zum Schatz|Auf dem Boden liegen die Zahlen 1 bis 12 in einer Reihe. Der Schatz liegt auf 7. Rot hüpft 3 vor und 2 vor. Blau hüpft 4 vor und 1 zurück. Vor geht zu grösseren Zahlen.|Probiere von jedem Start beide Wege aus. Wer landet am Schluss auf 7?|Start auf 2|Nur Rot erreicht den Schatz.|Start auf 4|Nur Blau erreicht den Schatz.|Start auf 6|Keiner der beiden Wege führt zum Schatz.|Beide Wege führen zum Schatz.|Prüfe auch den zweiten Sprung, selbst wenn du schon auf 7 bist.|Zeichne zwölf Felder. Setze von 4 aus für Blau einen Pfeil bis 8. Wohin zeigt der nächste Pfeil?|Von 2 landet Rot auf 7 und Blau auf 5. Von 4 landet Rot auf 9 und Blau auf 7. Von 6 landet Rot auf 11 und Blau auf 9. Nie treffen beide den Schatz.|Lege den Schatz auf 8. Teste beide Wege von 3 und 5 aus.|Von 3 landet Rot auf 8 und Blau auf 6. Von 5 landet Rot auf 10 und Blau auf 8.|3201
    MI.2.2.c|5|Nüsse für den Winter|Ein Eichhörnchen trägt immer eine Nuss vom Korb ins Versteck. Es prüft vor jedem Gang, ob noch eine Nuss im Korb liegt. Erst beim leeren Korb hört es auf.|Ordne die Karten für den Ablaufplan. Zeichne dann die Frage in eine Raute und die Wege als Pfeile.|Frage in der Raute|Liegt noch eine Nuss im Korb?|Weg bei Ja|Bring eine Nuss ins Versteck. Geh zurück zur Frage.|Weg bei Nein|Hör auf.|Bring eine Nuss ins Versteck. Hör gleich danach auf.|Welcher Pfeil muss auch bei einem vollen Korb funktionieren?|Zeichne drei Nüsse in einen Korb. Streiche eine durch. Was musst du jetzt prüfen?|Die Raute fragt nach einer Nuss. Bei Ja folgt ein Gang und dann wieder die Frage. Bei Nein ist Schluss. Nach nur einem Gang könnten noch Nüsse übrig sein.|Zeichne einen Plan für zwei Nüsse pro Gang. Eine einzelne Nuss darf liegen bleiben.|Liegen noch mindestens zwei Nüsse im Korb? Bei Ja bringe zwei weg und kehre zur Frage zurück. Bei Nein höre auf.|1023
    MI.2.2.d|5|Sprünge im Mondstaub|Ein Mondhase startet auf Feld 0. Er springt zuerst 2 Felder vor. Nach jedem Sprung erhöht er die Sprungweite um 1 Feld. Er springt viermal.|Ordne jedem Zeitpunkt das Feld zu, auf dem der Hase landet.|Nach dem zweiten Sprung|Der Hase steht auf Feld 5.|Nach dem dritten Sprung|Der Hase steht auf Feld 9.|Nach dem vierten Sprung|Der Hase steht auf Feld 14.|Der Hase steht auf Feld 8.|Merke dir den Standort und die nächste Sprungweite getrennt.|Zeichne vier Bögen über einen Zahlenstrahl. Der erste reicht von 0 bis 2. Der nächste ist ein Feld länger.|Der Hase springt 2, 3, 4 und 5 Felder weit. Er landet auf 2, 5, 9 und 14. Auf 8 käme er mit vier gleich langen Sprüngen von je 2 Feldern.|Starte wieder auf 0. Springe zuerst 1 Feld und erhöhe die Weite jedes Mal um 2. Markiere vier Landungen.|Die Sprünge sind 1, 3, 5 und 7 Felder lang. Die Landungen liegen auf 1, 4, 9 und 16.|3201
    MI.2.2.e|5|Punkte für den Papierdrachen|Ein Stempelwagen steht auf Feld 1 eines Streifens mit fünf Feldern. «Schritt» fährt ein Feld nach rechts. «Tupf» druckt einen Punkt am Standort. Der Drache möchte je einen Punkt auf Feld 1, 3 und 4.|Baue das Programm aus den Karten. Der Wagen fährt nach jedem Tupf vom selben Feld aus weiter.|Bis zum ersten Punkt|Tupf|Danach bis zum zweiten Punkt|Schritt, Schritt, Tupf|Danach bis zum dritten Punkt|Schritt, Tupf|Schritt, Schritt, Schritt, Tupf|Zähle die Abstände zwischen den Punkten.|Zeichne fünf Kästchen und kreise die Wunschfelder ein. Stelle eine Figur ins erste Kästchen.|Auf Feld 1 genügt Tupf. Bis Feld 3 braucht es zwei Schritte und bis Feld 4 noch einen. Drei Schritte am Stück würden ein Wunschfeld überspringen.|Lege einen neuen Streifen hin. Schreibe die Befehle für Punkte auf Feld 2 und 5. Starte auf Feld 1.|Schritt, Tupf, Schritt, Schritt, Schritt, Tupf|2103
    MI.2.2.f|6|Perlen für die Quasten|Für jede Quaste brauchst du genau 3 Perlen. Du machst so viele ganze Quasten wie möglich. Jede Runde verbraucht 3 Perlen. Zu Beginn hast du noch keine Quaste.|Wähle die passende Schleife und ordne die beiden Testergebnisse zu. Schreibe die Schleife auf und spiele beide Tests durch.|Schleife|Solange mindestens 3 Perlen da sind, mache eine Quaste.|Eingabe mit 8 Perlen|2 Quasten und 2 Perlen übrig|Eingabe mit 9 Perlen|3 Quasten und keine Perle übrig|Solange mehr als 3 Perlen da sind, mache eine Quaste.|Bei welchem Test liegen vor der letzten Runde genau 3 Perlen da?|Schreibe die Restmengen untereinander. Beim Start mit 9 folgen zuerst 6 und dann 3. Prüfe die Bedingung erneut.|Mindestens 3 schliesst genau 3 ein. Bei 8 bleiben nach zwei Runden 2 übrig. Bei 9 bleibt nach drei Runden nichts übrig. Mehr als 3 würde bei 9 schon nach zwei Runden stoppen.|Ändere die Schleife für Quasten mit je 4 Perlen. Teste sie mit 11 und 12 Perlen.|Solange mindestens 4 Perlen da sind, verbrauche 4 für eine Quaste. Bei 11 entstehen 2 Quasten mit 3 Perlen Rest. Bei 12 entstehen 3 ohne Rest.|1203
    MI.2.3.c|2|Dem Drachen fehlen Flügel|Im Ordner Bilder gibt es zwei Fächer. Sie heissen Fertig und In Arbeit. Deinem Drachen fehlen noch die Flügel. Das Bild soll Drache heissen.|Wähle den Speicherort und den Namen. Finde dann den Weg, um das Bild morgen zu öffnen.|Ort zum Speichern|Im Ordner Bilder im Fach In Arbeit|Name für das Bild|Drache|Morgen wieder öffnen|Öffne Bilder, dann In Arbeit und dann Drache.|Im Ordner Bilder im Fach Fertig|Kannst du das Bild schon abgeben?|Zeichne einen grossen Rahmen für Bilder. Male darin zwei kleine Rahmen für die Fächer.|Die Flügel fehlen. Darum speicherst du das Bild in Bilder im Fach In Arbeit unter dem Namen Drache. Morgen öffnest du Bilder, In Arbeit und Drache. Das Fach Fertig wäre zu früh.|Male die Flügel dazu. Verschiebe das fertige Bild auf deinem Blatt. Zeige den neuen Weg mit dem Finger.|Das Bild Drache liegt jetzt im Fach Fertig. Ich öffne Bilder, dann Fertig und dann Drache.|1230
    MI.2.3.i|6|Die verschwundene Ente|Das Foto Steg trägt die Suchwörter See und Holz. Das Foto Boot trägt See und Segel. Auf beiden Fotos schwimmt eine Ente. Die Suche liest nur das Verzeichnis der Suchwörter.|Ordne jedem Suchwort alle passenden Fotonamen zu. Erkläre auch, warum die Suche nach Ente leer bleibt.|Eintrag für See|Steg und Boot|Eintrag für Segel|Nur Boot|Grund für den fehlenden Fund|Ente fehlt bei beiden Fotos als Suchwort.|Nur Steg|Trenne das, was du auf dem Foto siehst, von den Wörtern, die jemand eingetragen hat.|Zeichne für jedes Foto einen Kreis. Schreibe gemeinsame Suchwörter in die Mitte, wo sich die Kreise überlappen.|See steht bei Steg und Boot. Segel steht nur bei Boot. Nur Steg wäre der Eintrag für Holz. Die Suche findet keine Ente, weil das Wort im Verzeichnis fehlt.|Ergänze Ente nur beim Foto Steg. Schreibe das ganze Suchverzeichnis neu. Welches Foto fehlt bei der Suche nach Ente noch?|Ente führt zu Steg, Holz zu Steg, See zu Steg und Boot, Segel zu Boot. Bei Ente fehlt weiterhin Boot, weil dort das Suchwort fehlt.|1320
    """#
}
