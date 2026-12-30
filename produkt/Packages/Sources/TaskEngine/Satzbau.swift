import Foundation

/// Kurze Szenen aus den Stationen. Der volle Stationstitel kann das
/// gesuchte Wort enthalten. In der zweiten Aufgabe bleibt er verdeckt.
extension Lernstation {
    public var kartenthema: String { Self.kartenthemen[code] ?? bereich }

    public func passtZurKarte(_ suche: String) -> Bool {
        suche.isEmpty || kartenthema.localizedStandardContains(suche)
            || bereich.localizedStandardContains(suche) || code.localizedStandardContains(suche)
    }

    private static let kartenthemen: [String: String] = [
        // FS1E
        "FS1E.1.A.1.a": "Bewegungsspiel",
        "FS1E.1.A.1.b": "Ring und Karte",
        "FS1E.1.A.1.c": "Konzert mit Planänderung",
        "FS1E.1.A.2.a": "Die Nacht im Schuh",
        "FS1E.1.B.1.a": "Der bunte Vogel",
        "FS1E.1.B.1.b": "Musik auf der Bühne",
        "FS1E.1.B.1.c": "Vor dem Match",
        "FS1E.1.C.1.a": "Nachricht ans Team",
        "FS1E.2.A.1.a": "Beim Bücherbus",
        "FS1E.2.A.1.b": "Picknick im Freien",
        "FS1E.2.A.1.c": "Verwechselte Mappen",
        "FS1E.2.A.2.a": "Die schicke Katze",
        "FS1E.2.A.2.b": "Das Papierschiff",
        "FS1E.2.B.1.a": "Zelten im Park",
        "FS1E.2.B.1.b": "Im Museum",
        "FS1E.2.B.1.c": "Winterrätsel",
        "FS1E.2.C.1.a": "Am Eingang",
        "FS1E.3.A.1.a": "Getränke bestellen",
        "FS1E.3.A.1.b": "Ein Fundstück",
        "FS1E.3.A.1.c": "Spielzeug kaufen",
        "FS1E.3.B.1.a": "Beim Zeichnen",
        "FS1E.3.B.1.b": "Der hungrige Drache",
        "FS1E.3.B.1.c": "Ein Tier vorstellen",
        "FS1E.3.B.2.a": "Ein schneller Reim",
        "FS1E.3.B.2.b": "Wetter im Theater",
        "FS1E.3.C.1.a": "Um Hilfe bitten",
        "FS1E.3.C.1.b": "Himmelspuzzle",
        "FS1E.3.C.1.c": "Einen Fehler verbessern",
        "FS1E.3.D.1.a": "Ein neuer Malraum",
        "FS1E.4.A.1.a": "Für den Malkurs packen",
        "FS1E.4.A.1.b": "Rucksack gesucht",
        "FS1E.4.A.2.a": "Drachen im Regen",
        "FS1E.4.B.1.a": "Ein Tier erfinden",
        "FS1E.4.B.1.b": "Geheime Post",
        "FS1E.4.C.1.a": "Ein Picknick planen",
        "FS1E.5.A.1.a": "Jemanden einladen",
        "FS1E.5.A.2.a": "Die passende Begrüssung",
        "FS1E.5.B.1.a": "Am Spieltisch",
        "FS1E.5.B.1.b": "Beim Frühstück",
        "FS1E.5.B.2.a": "Kleider für den Winter",
        "FS1E.5.B.2.b": "Im Gemüsegarten",
        "FS1E.5.C.1.a": "In der Hundeschule",
        "FS1E.5.C.1.b": "Korb auf Wanderschaft",
        "FS1E.5.C.2.a": "Stöcke und Bäume",
        "FS1E.5.C.2.b": "Eine Überraschung",
        "FS1E.5.C.2.c": "Ein kniffliger Laut",
        "FS1E.5.D.1.a": "Dinge am Himmel zählen",
        "FS1E.5.D.1.b": "Warten am Eingang",
        "FS1E.5.D.2.a": "Boote zählen",
        "FS1E.5.E.1.a": "Im Kleiderladen",
        "FS1E.5.E.1.b": "Auf dem Zeltplatz",
        "FS1E.5.E.2.a": "Singen und Tanzen",
        "FS1E.5.E.2.b": "Der Wochenplan",
        "FS1E.5.F.1.a": "Tiere benennen",
        "FS1E.5.F.1.b": "Nach dem Weg fragen",
        "FS1E.6.A.1.a": "Eine Brücke beschreiben",
        "FS1E.6.A.1.b": "Am Morgen in der Schule",
        "FS1E.6.A.1.c": "Frühstück in London",
        "FS1E.6.B.1.a": "Grüssen ohne Worte",
        "FS1E.6.C.1.a": "Der geschmückte Baum",
        "FS1E.6.C.1.b": "Auf dem Pausenplatz",
        "FS1E.6.C.1.c": "Eine Klasse in Wales",
        // FS1F
        "FS1F.1.A.1.a": "Zaubern lernen",
        "FS1F.1.A.1.b": "Das verlorene Velo",
        "FS1F.1.A.1.c": "Am Schiffsteg",
        "FS1F.1.A.2.a": "Das Geheimnis der Nuss",
        "FS1F.1.B.1.a": "Im Irrgarten",
        "FS1F.1.B.1.b": "Ein tierisches Fest",
        "FS1F.1.B.1.c": "Wetter in den Bergen",
        "FS1F.1.C.1.a": "Post am Dienstag",
        "FS1F.2.A.1.a": "An der Eingangstür",
        "FS1F.2.A.1.b": "Puppen auf der Bühne",
        "FS1F.2.A.1.c": "Den Krümeln folgen",
        "FS1F.2.A.2.a": "Ein Wal in der Stadt",
        "FS1F.2.A.2.b": "Schatten an der Wand",
        "FS1F.2.B.1.a": "Am Treffpunkt",
        "FS1F.2.B.1.b": "Früchte im Becher",
        "FS1F.2.B.1.c": "An der Garderobe",
        "FS1F.2.C.1.a": "Zu Besuch im Museum",
        "FS1F.3.A.1.a": "Früchte einkaufen",
        "FS1F.3.A.1.b": "Die nächste Runde",
        "FS1F.3.A.1.c": "Preise im Papierladen",
        "FS1F.3.B.1.a": "Eine Zaubershow",
        "FS1F.3.B.1.b": "Den Roboter bemalen",
        "FS1F.3.B.1.c": "Im Zirkus",
        "FS1F.3.B.2.a": "In der Pfanne",
        "FS1F.3.B.2.b": "Ein kleines Theater",
        "FS1F.3.C.1.a": "Nach dem Namen fragen",
        "FS1F.3.C.1.b": "An der Kasse",
        "FS1F.3.C.1.c": "Ein Getränk am Kiosk",
        "FS1F.3.D.1.a": "Auf dem Eis",
        "FS1F.4.A.1.a": "Der Obstkorb",
        "FS1F.4.A.1.b": "Etwas wiederfinden",
        "FS1F.4.A.2.a": "Schreiben im Regen",
        "FS1F.4.B.1.a": "Beutel und Schachtel",
        "FS1F.4.B.1.b": "Theater mit Schatten",
        "FS1F.4.C.1.a": "Ein Kleidungsstück fehlt",
        "FS1F.5.A.1.a": "Beim Brettspiel",
        "FS1F.5.A.2.a": "Farben benennen",
        "FS1F.5.B.1.a": "Ein Spiel kaufen",
        "FS1F.5.B.1.b": "Für den Ausflug packen",
        "FS1F.5.B.2.a": "Früchte merken",
        "FS1F.5.B.2.b": "Das Eichhörnchen",
        "FS1F.5.C.1.a": "Höflich antworten",
        "FS1F.5.C.1.b": "Laute verbinden",
        "FS1F.5.C.2.a": "Beim König",
        "FS1F.5.C.2.b": "Die Stimme hebt sich",
        "FS1F.5.C.2.c": "Ein Laut aus zwei Zeichen",
        "FS1F.5.D.1.a": "Kleider beschreiben",
        "FS1F.5.D.1.b": "Die Bandprobe",
        "FS1F.5.D.2.a": "Den Tisch decken",
        "FS1F.5.E.1.a": "Das Znünietikett",
        "FS1F.5.E.1.b": "Gemeinsam verreisen",
        "FS1F.5.E.2.a": "Akzente entdecken",
        "FS1F.5.E.2.b": "Ein kleines Zeichen",
        "FS1F.5.F.1.a": "Hund und Katze grüssen",
        "FS1F.5.F.1.b": "Beim Einkaufen fragen",
        "FS1F.6.A.1.a": "Grüsse vom Genfersee",
        "FS1F.6.A.1.b": "Abschied in der Klasse",
        "FS1F.6.A.1.c": "Sport und Vorlieben",
        "FS1F.6.B.1.a": "Ein neues Sprachspiel",
        "FS1F.6.C.1.a": "Ein Fest mit Spielsachen",
        "FS1F.6.C.1.b": "Der Wochenmarkt",
        "FS1F.6.C.1.c": "Post an den Zeichenkurs",
        // FS2E
        "FS2E.1.A.1.a": "In der Znünipause",
        "FS2E.1.A.1.b": "Eine Karte suchen",
        "FS2E.1.A.1.c": "Vor dem Auftritt",
        "FS2E.1.A.2.a": "Ein Glas voller Sterne",
        "FS2E.1.B.1.a": "Unterwegs im Bus",
        "FS2E.1.B.1.b": "Auf ins All",
        "FS2E.1.B.1.c": "Oben unterm Dach",
        "FS2E.1.C.1.a": "Vor der Chorprobe",
        "FS2E.2.A.1.a": "Den Weg finden",
        "FS2E.2.A.1.b": "Eintritt am Kunsttag",
        "FS2E.2.A.1.c": "Ein Ball auf Reisen",
        "FS2E.2.A.2.a": "Es klopft",
        "FS2E.2.A.2.b": "Ein Buch öffnet sich",
        "FS2E.2.B.1.a": "Ein Titel verrät viel",
        "FS2E.2.B.1.b": "Im Restaurant",
        "FS2E.2.B.1.c": "Das königliche Rennen",
        "FS2E.2.C.1.a": "An der Haltestelle",
        "FS2E.3.A.1.a": "Im Spielmuseum",
        "FS2E.3.A.1.b": "Beim Spielen abwechseln",
        "FS2E.3.A.1.c": "Ein Plakat gestalten",
        "FS2E.3.B.1.a": "Schulsachen einpacken",
        "FS2E.3.B.1.b": "In der Garderobe",
        "FS2E.3.B.1.c": "Ein Bild aus Papier",
        "FS2E.3.B.2.a": "Ruf in den Bergen",
        "FS2E.3.B.2.b": "Ein lustiger Roboter",
        "FS2E.3.C.1.a": "Um mehr Zeit bitten",
        "FS2E.3.C.1.b": "Gross oder klein",
        "FS2E.3.C.1.c": "Ein Satz beginnt neu",
        "FS2E.3.D.1.a": "Das Team plant",
        "FS2E.4.A.1.a": "Die erfundene Insel",
        "FS2E.4.A.1.b": "Schatzsuche in Bildern",
        "FS2E.4.A.2.a": "Ein Reim bei Nacht",
        "FS2E.4.B.1.a": "Auf dem Wunschzettel",
        "FS2E.4.B.1.b": "Am Pausenkiosk",
        "FS2E.4.C.1.a": "Material zum Malen",
        "FS2E.5.A.1.a": "Sprachen im Museum",
        "FS2E.5.A.2.a": "Wörter zusammensetzen",
        "FS2E.5.B.1.a": "Beim Zvieri",
        "FS2E.5.B.1.b": "Spielen bei Regen",
        "FS2E.5.B.2.a": "Der Wetterbericht",
        "FS2E.5.B.2.b": "Nachts im Wald",
        "FS2E.5.C.1.a": "Im Takt sprechen",
        "FS2E.5.C.1.b": "Eine Farbe wechseln",
        "FS2E.5.C.2.a": "Im Winter unterwegs",
        "FS2E.5.C.2.b": "Auf der Fahrt",
        "FS2E.5.C.2.c": "Ein langer Vokal",
        "FS2E.5.D.1.a": "Ein Foto der Gruppe",
        "FS2E.5.D.1.b": "In der Manege",
        "FS2E.5.D.2.a": "Tiere in Bewegung",
        "FS2E.5.E.1.a": "Auf dem Spielplatz",
        "FS2E.5.E.1.b": "Erfolg beim Basteln",
        "FS2E.5.E.2.a": "Vier Fragen",
        "FS2E.5.E.2.b": "Sprechen in Kurzform",
        "FS2E.5.F.1.a": "Bewegungen nachmachen",
        "FS2E.5.F.1.b": "Nach dem Preis fragen",
        "FS2E.6.A.1.a": "Am Flussufer",
        "FS2E.6.A.1.b": "Nach dem Auftritt",
        "FS2E.6.A.1.c": "Sport in der Stadt",
        "FS2E.6.B.1.a": "Eine Stimme im Chor",
        "FS2E.6.C.1.a": "Lesen im Schulhaus",
        "FS2E.6.C.1.b": "Nach dem Regen",
        "FS2E.6.C.1.c": "Post an die Mannschaft",
        // FS2F
        "FS2F.1.A.1.a": "Verkleidete Tiere",
        "FS2F.1.A.1.b": "Formen in der Luft",
        "FS2F.1.A.1.c": "Beim Gruppenlauf",
        "FS2F.1.A.2.a": "Wetter im Badezimmer",
        "FS2F.1.B.1.a": "Der Zahlentresor",
        "FS2F.1.B.1.b": "Sportnachrichten",
        "FS2F.1.B.1.c": "Beim Kochen zuhören",
        "FS2F.1.C.1.a": "Neuer Probentermin",
        "FS2F.2.A.1.a": "Ein Markttag",
        "FS2F.2.A.1.b": "Einkaufen am Stand",
        "FS2F.2.A.1.c": "Das Meerschweinchen Pipo",
        "FS2F.2.A.2.a": "Die Raupe",
        "FS2F.2.A.2.b": "Wellen aus Papier",
        "FS2F.2.B.1.a": "Ein Abend im Zelt",
        "FS2F.2.B.1.b": "Bauen mit Klötzen",
        "FS2F.2.B.1.c": "Das Korbrätsel",
        "FS2F.2.C.1.a": "Bei den Vögeln",
        "FS2F.3.A.1.a": "Eine Glace bestellen",
        "FS2F.3.A.1.b": "Mit Farben spielen",
        "FS2F.3.A.1.c": "Kinobesuch zu zweit",
        "FS2F.3.B.1.a": "Den Tisch vorbereiten",
        "FS2F.3.B.1.b": "Kleider für den Auftritt",
        "FS2F.3.B.1.c": "Hoch zum Baumhaus",
        "FS2F.3.B.2.a": "Ein hungriger Gast",
        "FS2F.3.B.2.b": "Mit dem Lift ins All",
        "FS2F.3.C.1.a": "Einkaufen mit Gesten",
        "FS2F.3.C.1.b": "Am Basteltisch",
        "FS2F.3.C.1.c": "Vor dem Mikrofon",
        "FS2F.3.D.1.a": "Bücher umräumen",
        "FS2F.4.A.1.a": "Im Zoo",
        "FS2F.4.A.1.b": "Kino über den Wolken",
        "FS2F.4.A.2.a": "Musik im Reim",
        "FS2F.4.B.1.a": "Tiere sammeln",
        "FS2F.4.B.1.b": "Ein Gesicht zeichnen",
        "FS2F.4.C.1.a": "Tiere im Wald",
        "FS2F.5.A.1.a": "Das Radioprogramm",
        "FS2F.5.A.2.a": "Beim Konzert",
        "FS2F.5.B.1.a": "Hilfe beim Zeichnen",
        "FS2F.5.B.1.b": "Regen in der Pause",
        "FS2F.5.B.2.a": "Verstecken und suchen",
        "FS2F.5.B.2.b": "In der Küche",
        "FS2F.5.C.1.a": "Tiernamen hören",
        "FS2F.5.C.1.b": "Durchsage im Zug",
        "FS2F.5.C.2.a": "Ein Summen im Grünen",
        "FS2F.5.C.2.b": "Eine Begegnung",
        "FS2F.5.C.2.c": "Auf dem Wasser",
        "FS2F.5.D.1.a": "Den Ball finden",
        "FS2F.5.D.1.b": "Tauschen und sammeln",
        "FS2F.5.D.2.a": "Das Gegenteil sagen",
        "FS2F.5.E.1.a": "Meine Familie",
        "FS2F.5.E.1.b": "Plötzlich dunkel",
        "FS2F.5.E.2.a": "Ein Häkchen am Buchstaben",
        "FS2F.5.E.2.b": "Die Wochentage",
        "FS2F.5.F.1.a": "Ein Zug aus Wörtern",
        "FS2F.5.F.1.b": "Mit verteilten Rollen lesen",
        "FS2F.6.A.1.a": "Unterwegs in der Stadt",
        "FS2F.6.A.1.b": "Zum Geburtstag",
        "FS2F.6.A.1.c": "Zwei Orte mit gleichem Namen",
        "FS2F.6.B.1.a": "Bewegung zur Musik",
        "FS2F.6.C.1.a": "Märkte vergleichen",
        "FS2F.6.C.1.b": "Unterwegs mit Büchern",
        "FS2F.6.C.1.c": "Post aus der Schule",
    ]
}

/// Zwei feste Beispiele zur Wortkarte. Die Stufenkennung bezeichnet die
/// Quelle des Ausdrucks. Der Satzvergleich misst keine ganze Sprachkompetenz.
public struct Satzbau: Decodable, Sendable, Equatable {
    public let code, erst, deutsch, tipp, dann, wechsel, frage: String

    public func teile(zweiter: Bool) -> [String] {
        (zweiter ? dann : erst).components(separatedBy: "|")
    }

    public static func finden(_ code: String) -> Self? { karten[code] }

    private static let karten: [String: Self] = {
        var ergebnis = [String: Self]()
        for (profil, block) in [("FS1E", fs1e), ("FS1F", fs1f), ("FS2E", fs2e), ("FS2F", fs2f)] {
            guard let daten = try? JSONDecoder().decode([Self].self, from: Data(block.utf8)),
                  daten.count == 62 else { return [:] }
            for b in daten {
                guard b.code.hasPrefix(profil + "."), ergebnis[b.code] == nil,
                      [b.deutsch, b.tipp, b.wechsel, b.frage].allSatisfy({ !$0.isEmpty }),
                      b.deutsch != b.wechsel, b.erst != b.dann else { return [:] }
                for zweiter in [false, true] {
                    let teile = b.teile(zweiter: zweiter)
                    guard (3...7).contains(teile.count), Set(teile).count == teile.count,
                          teile.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) })
                    else { return [:] }
                }
                ergebnis[b.code] = b
            }
        }
        return ergebnis
    }()
}

public struct Satzrunde: Equatable, Sendable {
    public enum Befund: String, Codable, Sendable {
        case vorlage, folge, gross, zeichen, ende, verneinung, kürzer, länger, offen, gezeigt

        public var text: String {
            switch self {
            case .vorlage: "Dein Satz stimmt mit dem Beispiel überein."
            case .folge: "Die Wörter stehen in einer anderen Reihenfolge. Vergleiche, wo das Verb steht."
            case .gross: "Schau auf die grossen und kleinen Buchstaben."
            case .zeichen: "Schau auf die Zeichen über oder unter den Buchstaben. Sie können die Bedeutung ändern."
            case .ende: "Vergleiche das Satzzeichen am Schluss. Ist der Satz eine Frage, eine Aussage oder ein Ausruf?"
            case .verneinung: "Vergleiche die Verneinung. Bedeutet der Satz jetzt das Gegenteil oder gilt etwas nicht mehr?"
            case .kürzer: "Im Beispiel steht ein Wort mehr. Vergleiche, was es am Sinn ändert."
            case .länger: "In deinem Satz steht ein Wort mehr. Was ändert sich dadurch?"
            case .offen: "Du hast es anders formuliert. Auch andere Sätze können passen. Vergleicht die Bedeutung zusammen."
            case .gezeigt: "Du hast das Beispiel nachgeschaut. Lies es und versuche es dann aus dem Kopf."
            }
        }
    }

    /// Ausschliesslich diese Beobachtung wird gespeichert, weder die Folge
    /// der Berührungen noch ein eingegebener oder gesprochener Satz.
    public struct Versuch: Equatable, Codable, Sendable {
        public let befund: Befund
        public let gelegt, teileGesehen: Bool
        public let hilfen: Int

        var plausibel: Bool {
            (0...2).contains(hilfen) && (!gelegt || (teileGesehen && [.vorlage, .folge].contains(befund)))
        }

        var kurzerAbstand: Bool { hilfen > 0 || befund != .vorlage }

        var bericht: String {
            let art = befund == .gezeigt ? "Nachgeschaut" : (gelegt ? "Gelegt" : "Getippt")
            let teile = teileGesehen ? "Satzteile eingeblendet" : "Satzteile nicht eingeblendet"
            return "\(art) · \(teile) · \(hilfen) Hilfen. " + befund.text
        }
    }

    public let karte: Satzbau
    public let nummer: Int
    public let vorher: Versuch?
    public var zweiter: Bool { nummer.isMultiple(of: 2) }
    public var ziel: String { zweiter ? karte.wechsel : karte.deutsch }
    public var teile: [String] { karte.teile(zweiter: zweiter) }
    public var vorlage: String { teile.joined(separator: " ") }

    public private(set) var legen: Bool
    public private(set) var teileGesehen: Bool
    public private(set) var reihe = [Int]()
    public private(set) var hilfen = 0
    public private(set) var ergebnis: Versuch?

    init(_ karte: Satzbau, nummer: Int, vorher: Versuch?) {
        self.karte = karte
        self.nummer = nummer
        self.vorher = vorher
        legen = !nummer.isMultiple(of: 2)
        teileGesehen = legen
    }

    /// Wechselt bei der Wiederholung in fester Folge zwischen den Lagen.
    /// Die zweite Aufgabe zeigt zunächst gar keine Satzteile.
    public var auslage: [Int] {
        let n = teile.count
        let start = 1 + ((nummer - 1) / 2 + (zweiter ? 1 : 0)) % (n - 1)
        var lage = (0..<n).map { (start + $0) % n }
        if n > 3 { lage.swapAt(1, n - 1) }
        return lage
    }

    public var gelegt: String {
        let wörter = teile
        return reihe.map { wörter[$0] }.joined(separator: " ")
    }

    public mutating func wechseln() {
        guard ergebnis == nil else { return }
        legen.toggle()
        if legen { teileGesehen = true }
    }

    public mutating func wählen(_ i: Int) {
        guard ergebnis == nil, legen, teile.indices.contains(i), !reihe.contains(i) else { return }
        reihe.append(i)
    }

    public mutating func zurück() {
        guard ergebnis == nil, legen else { return }
        _ = reihe.popLast()
    }

    public mutating func helfen() {
        guard ergebnis == nil, hilfen < 2 else { return }
        hilfen += 1
    }

    /// Schreibweise und Stellung im aktuellen Satz. Eine Wortkarte kann
    /// beispielsweise am Satzanfang gross und in der Mitte klein beginnen.
    var ausdruckImSatz: String? {
        guard let wort = Lernstation.finden(karte.code)?.wort else { return nil }
        let text = Lernstation.schreibform(vorlage)
        let gesucht = Lernstation.schreibform(wort)
        guard !gesucht.isEmpty else { return nil }
        var ab = text.startIndex
        while ab < text.endIndex,
              let treffer = text.range(of: gesucht, options: .caseInsensitive, range: ab..<text.endIndex) {
            let vor = text[..<treffer.lowerBound].last
            let nach = text[treffer.upperBound...].first
            if vor?.isLetter != true && vor?.isNumber != true && nach?.isLetter != true && nach?.isNumber != true {
                return String(text[treffer])
            }
            ab = text.index(after: treffer.lowerBound)
        }
        return nil
    }

    var hinweisZurWiederholung: String {
        guard let v = ergebnis else { return ersteHilfe }
        switch v.befund {
        case .folge: return "Sprich die Satzteile der Reihe nach. Was gehört an den Anfang, was kommt danach?"
        case .gross: return "Schau auf den Satzanfang und auf Namen. Welche Buchstaben schreibst du gross?"
        case .zeichen: return "Prüfe die kleinen Zeichen über und unter den Buchstaben."
        case .ende: return "Was für ein Satz ist das? Welches Satzzeichen passt am Schluss?"
        case .verneinung:
            if Lernstation.finden(karte.code)?.fach == .franzoesisch {
                if Lernstation.schreibform(vorlage).lowercased().split(separator: " ").contains(where: { $0.hasPrefix("j'") }) {
                    return "Suche «j’» im Beispiel. Vor «n’» wird daraus wieder «je». Brauchst du hier «n’» und «pas»?"
                }
                return "Vergleiche den Sinn. Brauchst du «ne» oder «n’» mit «pas» oder «plus»?"
            }
            let wörter = vorlage.split(separator: " ")
            for (wort, kurz) in [("is", "isn’t"), ("are", "aren’t"), ("will", "won’t"), ("would", "wouldn’t")]
                where !wörter.contains("never") && wörter.contains(where: { $0.lowercased() == wort }) {
                return "Vergleiche «" + wort + "» und «" + kurz + "». «n’t» steht für «not». Welche Form passt zum Auftrag?"
            }
            return "Vergleiche den Sinn. Brauchst du hier «not», «never» oder eine Kurzform mit «n’t»?"
        case .kürzer: return "Das Beispiel hatte ein Wort mehr. Prüfe jede Wortgruppe einzeln."
        case .länger: return "Dein erster Satz hatte ein Wort mehr. Vergleiche die Wortgruppen."
        case .vorlage, .gezeigt, .offen: return "Lies den Auftrag nochmals. Sprich den Satz leise vor dich hin und schreibe ihn dann."
        }
    }

    public var ersteHilfe: String {
        guard let vorher else { return karte.tipp }
        let rahmen = ausdruckImSatz.map { "Auch hier brauchst du «" + $0 + "». " } ?? ""
        switch vorher.befund {
        case .folge: return rahmen + "Welche Wörter gehören zusammen? Sprich sie in Gruppen."
        case .gross: return rahmen + "Prüfe den Satzanfang und die Namen."
        case .zeichen: return rahmen + "Schau auf die kleinen Zeichen an den Buchstaben."
        case .ende: return rahmen + "Welches Zeichen beendet diesmal den Satz?"
        case .verneinung: return rahmen + "Suche im deutschen Satz nach «nicht», «nie» oder einer Form von «kein». Brauchst du eine Verneinung?"
        case .kürzer, .länger: return rahmen + "Gehe die Aussage Stück für Stück durch. Wer macht was?"
        case .offen, .gezeigt: return rahmen + "Lies zuerst den deutschen Satz laut. Was hat sich geändert?"
        case .vorlage:
            return rahmen + (vorlage.hasSuffix("?")
                ? "Diesmal suchst du eine Frage. Wie kannst du sie beginnen?"
                : "Wer spricht oder handelt? Finde den passenden Anfang.")
        }
    }

    /// Bei sechs zweiten Sätzen würde der ganze erste Baustein mit
    /// dem schon sichtbaren Kartenausdruck alle Wörter verraten.
    private static let kurzerAnfang: [String: String] = [
        "FS1F.3.B.2.a": "Beginne mit «Dans» und nenne den Raum mit seinem Begleiter. Nach dem Komma kommt Papa an die Reihe.",
        "FS1F.3.C.1.a": "Beginne mit «Et». Stell dir vor, du zeigst auf etwas. Welches kurze Wort steht für «das»? Danach kommt ein Komma.",
        "FS1F.5.A.1.a": "Starte mit «À». Nenne erst, auf wessen Zeichen gewartet wird. Nach dem Komma gibst du den Befehl.",
        "FS1F.5.F.1.b": "Beginne mit «Et». Nenne die Lieferung mit dem Wort für «mit», bevor du nach dem Preis fragst.",
        "FS2E.2.A.2.a": "Beginne mit «It’s». Beschreibe, wie hell es ist, und setze einen Punkt. Danach stellst du die Frage.",
        "FS2E.3.A.1.b": "Beginne mit «Now». Sage zuerst, was dein Gegenüber schon erledigt hat. Setze vor der eigentlichen Frage ein Komma."
    ]

    /// Der Anfang steckt schon in der ersten Hilfe. Jeder Tipp gibt
    /// deshalb einen Hinweis zum Weiterbauen genau dieses Satzes.
    private static let weiterbauen: [String: String] = [
        "FS1E.3.A.1.c": "Hinter dem Anfang kommt zuerst der Weg. Wohin führt er? Setze das Ziel ans Ende.",
        "FS1E.4.C.1.a": "Nenne nach der Frage zuerst die Tätigkeit. Das kleine Wort vor dem Verb zeigt, wozu ihr die Sachen braucht.",
        "FS1E.5.A.1.a": "Denke an den Weg durch die Tür. Setze das Wort für «durch» vor die ganze Wortgruppe mit der Farbe.",
        "FS1E.5.A.2.a": "An wen geht der Gruss? Richte ihn mit einem kurzen Wort an die ganze Gruppe. Schliesse mit einem Ausrufezeichen.",
        "FS1E.5.B.1.b": "Starte mit der höflichen Frage. Vor dem Verb für «mitmachen» steht noch ein kleines Wort. Dann kommt das Team.",
        "FS1E.5.F.1.b": "Nach der Frage nach der Entfernung fehlt noch das Ziel. Bei der Haltestelle gehört «nächste» vor das Hauptwort.",
        "FS1E.6.B.1.a": "Nach dem Winken kommen zwei Verben. Beginne dabei mit dem Wort für «kann». Das Grusswort steht ganz am Schluss.",
        "FS1F.1.B.1.b": "Was tut das Känguru? Beim Spielen eines Instruments braucht es noch ein kurzes Wort zwischen Verb und Klavier.",
        "FS1F.2.A.1.a": "Setze nach dem Wochentag ein Komma. Nenne dann zuerst die Person und erst danach das Verb für «gehen».",
        "FS1F.2.B.1.c": "Es sind mehrere Mäntel. Wähle die Form für «sind». Das Wort für «noch» steht direkt danach.",
        "FS1F.3.B.1.a": "Was zeigst du? Nenne das Foto mit seinem Begleiter. Dann verbindest du es mit deiner Klasse.",
        "FS1F.3.B.1.b": "Was magst du lieber? Nenne das zuerst. Vor der zweiten Frucht verschmelzen «à» und «les» zu einem Wort.",
        "FS1F.3.B.1.c": "Setze nach dem Jonglieren ein Komma. Leite den Gegensatz ein und verneine im zweiten Teil das Können.",
        "FS1F.3.B.2.b": "Beschreibe zuerst den Ort. Nach dem Komma kommt die Schwester, dann ihre Tätigkeit und zuletzt das, was sie versorgt.",
        "FS1F.3.C.1.c": "Setze nach dem Saft das Verb für «kostet». Zeige beim Vergleich zuerst, dass der Saft billiger ist. Vor einem Vokal wird «que» kürzer.",
        "FS1F.4.A.1.a": "Was tut die Birne? Setze das Verb an die zweite Stelle. Vor dem Baum werden «de» und «le» zu einem Wort.",
        "FS1F.5.B.1.a": "Was möchtest du tun? Ergänze das Verb in der Grundform. Mit wem du spielen willst, kommt danach.",
        "FS1F.5.B.2.b": "Was ist mit der Haselnuss geschehen? Das Wort für «gefallen» bekommt hier ein zusätzliches e, weil die Nuss im Französischen weiblich ist.",
        "FS1F.5.C.1.a": "Wofür bedankst du dich? Schreibe zuerst den Grund und dann die Zeit. Das Wort für «Hilfe» beginnt mit einem Vokal.",
        "FS1F.5.D.1.b": "Schreibe nach dem Musikzimmer ein Komma. Wer probt? Setze die Person vor das Verb und denke bei der Wir-Form an die Endung.",
        "FS1F.5.E.1.b": "Nach dem Anfang sagst du, mit wem die Person mitkommen soll. Das Schwimmbad ist das Ziel. Setze es ans Ende der Frage.",
        "FS1F.5.F.1.a": "Wer soll gut schlafen? Setze nach dem Gruss ein kurzes Wort mit Akzent. Dann nenne alle Kinder zusammen.",
        "FS1F.6.A.1.a": "Nach der Ortsangabe folgt ein Komma. Nenne dann die Person, das Verb für «sehen» und mehrere Schwäne.",
        "FS1F.6.A.1.b": "Was kündigt das Plakat an? Nenne nach dem Verb zuerst das Konzert und verbinde es dann mit dem Wochentag.",
        "FS1F.6.A.1.c": "Die Vorliebe steht am Anfang. Verbinde sie mit dem Grund. Vor dem Wort für «er» fällt dabei ein e weg.",
        "FS1F.6.B.1.a": "Mit welchen zwei Dingen spielt ihr? Ergänze nach den Wörtern noch die Laute. Verbinde beides mit dem Wort für «und».",
        "FS1F.6.C.1.b": "Setze nach dem Onkel ein Komma. Wer kocht was? Nenne ganz am Schluss, für wen die Crêpes bestimmt sind.",
        "FS2E.1.A.1.a": "Welche Tätigkeit magst du? Verwende nach der Frage das Verb für «lesen» mit der Endung «-ing». Zum Schluss nennst du den Ort.",
        "FS2E.3.B.2.a": "Nach der Frage zum Hören fehlt noch der Ort. Nenne zuerst den hinteren Teil und dann den Raum, zu dem er gehört.",
        "FS2E.3.B.2.b": "Wie lange hast du gebraucht? Ergänze nach dem Lob die Zeitangabe. Du bleibst unter einer Minute.",
        "FS2E.3.C.1.b": "Nach dem Frageausdruck kommt das Hilfsverb vor die Person. Ganz am Ende sagst du, was ihr als Erstes vorhabt.",
        "FS2E.3.D.1.a": "Was spielt ihr? Das Wort für «erstes» gehört vor das Lied. Schreibe zum Schluss, wo ihr auftretet.",
        "FS2E.5.B.1.a": "Wofür bedankst du dich? Nach dem englischen Wort für «für» bekommt das Verb für «helfen» die Endung «-ing».",
        "FS2E.5.B.1.b": "Was ersetzt das Kartenspiel? Verbinde den Vorschlag mit der anderen Möglichkeit. Der Ausdruck für «statt» besteht aus zwei Wörtern.",
        "FS2E.5.C.2.b": "Auf welcher Seite soll jemand einsteigen? Nenne nach der Aufforderung die Seite mit dem Wort für «andere» vor dem Hauptwort.",
        "FS2E.5.E.2.a": "Wer möchte zu Besuch kommen? Das Wort für «können» steht in dieser Frage vor der Person. Nenne zuletzt, wen ihr besuchen wollt.",
        "FS2E.5.F.1.b": "Nach der Preisfrage steht das Verb im Singular. Du fragst nach einem Billett, auch wenn es für zwei Personen gilt.",
        "FS2F.1.A.1.b": "Was macht der Stern? Setze das Verb für «leuchten» vor den Ort. Denke an den Bindestrich im Wort für «über».",
        "FS2F.1.B.1.a": "Was wiederholst du? Nenne die Frage mit ihrem Begleiter. Zum Schluss beschreibst du, wie sich das Tempo ändert.",
        "FS2F.2.A.1.a": "Achte auf den Platz am Satzanfang. Das Wort für «voll» passt sich an das weibliche Wort für Platz an.",
        "FS2F.2.B.1.c": "Wie voll ist die Tasche im Vergleich zum Korb? Setze ein Komma und leite den Gegensatz mit dem Wort für «aber» ein.",
        "FS2F.3.B.1.b": "Womit vergleichst du die Hose? Vor dem Rock stehen zwei kurze Wörter. Das Farbwort kommt im Französischen hier hinter den Rock.",
        "FS2F.3.C.1.a": "Wie viele Äpfel rollen? Das Verb bekommt die Endung für die Mehrzahl. Nenne danach den Ort unter dem Möbelstück.",
        "FS2F.4.B.1.b": "Setze nach dem Wort für «zuerst» ein Komma. Wer wählt? Nenne zuerst die Person, dann die Tätigkeit und dann das Spiel.",
        "FS2F.5.A.2.a": "Wo liegt die Geige? Das Wort für «Etui» beginnt mit einem Vokal. Denke daran, wenn du den Begleiter für «ihrem» wählst.",
        "FS2F.5.B.1.a": "Was passiert mit dem Bleistift? Ergänze das Verb und nenne dann, woher er fällt. Die Tasche gehört dir.",
        "FS2F.5.B.2.b": "Wann mischst du die Karten? Hänge die Zeitangabe hinten an. Findet das Mischen vor oder nach der Runde statt?",
        "FS2F.5.D.1.a": "Was suchst du? Die Stiefel stehen in der Mehrzahl. Du brauchst dazu die passende Form des Verbs für «sein».",
        "FS2F.5.D.2.a": "Womit geht es nach der verneinten Tätigkeit weiter? Setze ein Komma und leite mit «aber» ein, was du doch tust.",
        "FS2F.6.A.1.a": "Mit wem fährst du? Ergänze nach der Metro deinen Begleiter und nenne zuletzt den Zeitpunkt der Fahrt.",
        "FS2F.6.C.1.b": "Was ragt heraus? Das Verb bezieht sich auf zwei Bücher. Ergänze nach dem Verb, woraus sie hervorschauen."
    ]

    public var zweiteHilfe: String {
        if zweiter, let kurz = Self.kurzerAnfang[karte.code] { return kurz }
        let anfang = "Unser Beispiel beginnt mit «" + teile[0] + "». "
        if zweiter, let tipp = Self.weiterbauen[karte.code] { return anfang + tipp }
        return anfang + "Sprich erst den Anfang und ergänze dann den Rest."
    }

    public static func vergleichen(_ eingabe: String, mit beispiel: String) -> Befund? {
        prüfen(eingabe, mit: beispiel, fach: nil)
    }

    // Grundformen aus den englischen Satzkarten. So reicht ein zusätzliches
    // «don't» vor einer Vergangenheitsform oder vor «can» nicht als Beleg.
    private static let grundformenNachDo: Set<String> = [
        "bow", "build", "clap", "count", "draw", "eat", "feel", "have", "hope",
        "like", "love", "make", "mean", "need", "pick", "put", "roll", "say",
        "see", "sell", "share", "sing", "sit", "swap", "swim", "wish"
    ]

    private static let ohneNot = [
        "can't": "can", "Can't": "Can", "cannot": "can", "Cannot": "Can",
        "isn't": "is", "Isn't": "Is", "aren't": "are", "Aren't": "Are",
        "won't": "will", "Won't": "Will", "wouldn't": "would", "Wouldn't": "Would"
    ]

    // Nur belegte Wortgruppen der beiden französischen Kartensätze.
    // «de» kann hier zu «un» oder «une» werden. Keine pauschale Ersetzung.
    private static let nachJe: [([String], [String])] = [
        (["n'aime", "pas", "la"], ["aime", "la"]),
        (["n'y", "vais", "pas"], ["y", "vais"]),
        (["n'ai", "pas", "retrouvé", "la"], ["ai", "retrouvé", "la"]),
        (["n'ai", "pas", "trouvé", "de"], ["ai", "trouvé", "une"]),
        (["n'ai", "pas", "de"], ["ai", "un"]),
        (["n'achète", "pas", "de"], ["achète", "un"]),
        (["n'entends", "pas", "de"], ["entends", "un"])
    ]

    static func prüfen(_ eingabe: String, mit beispiel: String, fach: Reisefach?) -> Befund? {
        guard eingabe.utf8.count <= 1024, eingabe.count <= 240 else { return nil }
        let text = Lernstation.schreibform(eingabe)
        let ziel = Lernstation.schreibform(beispiel)
        guard text.contains(where: { $0.isLetter || $0.isNumber }), !ziel.isEmpty else { return nil }
        if text == ziel { return .vorlage }
        if text.lowercased() == ziel.lowercased() { return .gross }
        if text.folding(options: .diacriticInsensitive, locale: nil) ==
           ziel.folding(options: .diacriticInsensitive, locale: nil) { return .zeichen }
        func ohneEnde(_ s: String) -> String {
            guard let c = s.last, ".!?".contains(c) else { return s }
            return String(s.dropLast())
        }
        let a = ohneEnde(text), b = ohneEnde(ziel)
        if a.trimmingCharacters(in: .whitespaces) == b.trimmingCharacters(in: .whitespaces) { return .ende }
        let gleichesEnde = text.dropFirst(a.count) == ziel.dropFirst(b.count)
        let w = a.split(separator: " "), z = b.split(separator: " ")
        if w.sorted() == z.sorted() { return .folge }
        func einsMehr(_ lang: [Substring], _ kurz: [Substring]) -> Bool {
            guard lang.count == kurz.count + 1 else { return false }
            var i = 0
            for wort in lang where i < kurz.count && kurz[i] == wort { i += 1 }
            return i == kurz.count
        }
        // Nur eine isoliert entfernte Form vergleichen. «pas» kann
        // auch Schritte bezeichnen. Ohne «ne» bzw. «n’» bleibt das offen.
        func ohneVerneinung(_ satz: [Substring], wie andere: [Substring]) -> Bool {
            let worte = satz.map(String.init)
            let ziel = andere.map(String.init)
            let klein = worte.map { $0.lowercased() }
            // «I need …» ↔ «I don't need …» / «I do not need …».
            // Person, Verb und alle weiteren Wörter müssen gleich bleiben.
            if fach != .franzoesisch, ziel.count >= 2,
               ["I", "You", "We", "They"].contains(ziel[0]), worte.first == ziel[0],
               Self.grundformenNachDo.contains(ziel[1]) {
                let rest = worte.dropFirst()
                if rest.first == "don't", rest.dropFirst().elementsEqual(ziel.dropFirst()) { return true }
                if rest.starts(with: ["do", "not"]), rest.dropFirst(2).elementsEqual(ziel.dropFirst()) { return true }
            }
            // Bei Kurzformen müssen auch Frageform und Person gleich
            // bleiben. Eine weitere Verneinung lässt den Sinn offen.
            if fach != .franzoesisch, gleichesEnde, worte.count == ziel.count {
                let anders = worte.indices.filter { worte[$0] != ziel[$0] }
                if anders.count == 1, let i = anders.first, i + 1 < worte.count,
                   Self.ohneNot[worte[i]] == ziel[i],
                   !ziel.contains(where: {
                       let wort = $0.lowercased()
                       return ["not", "never", "cannot"].contains(wort) || wort.hasSuffix("n't")
                   }) { return true }
            }
            let englisch = klein.indices.filter { ["not", "never"].contains(klein[$0]) }
            if fach != .franzoesisch, englisch.count == 1, let i = englisch.first,
               i > 0, i + 1 < worte.count,
               !klein.contains("ne"), !klein.contains("pas"),
               !klein.contains(where: { $0.hasPrefix("n'") }) {
                var ohne = worte
                ohne.remove(at: i)
                if ohne == ziel { return true }
            }
            let starts = klein.indices.filter { klein[$0] == "ne" || klein[$0].hasPrefix("n'") }
            let enden = klein.indices.filter { ["pas", "pas,", "plus", "plus,"].contains(klein[$0]) }
            guard fach != .englisch, starts.count == 1, enden.count == 1,
                  let i = starts.first, let j = enden.first, i < j,
                  (klein[i] == "ne" ? j > i + 1 : klein[i].count > 2) else { return false }
            if i > 0, ["Je", "je"].contains(worte[i - 1]), klein[i].hasPrefix("n'"), gleichesEnde {
                for (negativ, positiv) in Self.nachJe where worte[i...].starts(with: negativ) {
                    var vergleich = worte
                    var gruppe = positiv
                    gruppe[0] = (worte[i - 1] == "Je" ? "J'" : "j'") + gruppe[0]
                    vergleich.replaceSubrange((i - 1)..<(i + negativ.count), with: gruppe)
                    if vergleich == ziel { return true }
                }
            }
            var ohne = worte
            if klein[j].hasSuffix(",") { ohne[j - 1].append(",") }
            ohne.remove(at: j)
            if klein[i] == "ne" { ohne.remove(at: i) } else { ohne[i] = String(ohne[i].dropFirst(2)) }
            if i == 0, worte[i].first?.isUppercase == true, let wort = ohne.first, let initiale = wort.first {
                ohne[0] = initiale.uppercased() + String(wort.dropFirst())
            }
            if ohne == ziel { return true }
            // Beim Wechsel von «pas de» zu «du» oder «des» kann auch
            // der Artikel abweichen. Alle übrigen Wörter müssen gleich bleiben.
            let pos = klein[i] == "ne" ? j - 1 : j
            guard ohne.count == ziel.count, pos + 1 < ohne.count, ohne[pos] == "de",
                  ["du", "des"].contains(ziel[pos]) else { return false }
            ohne[pos] = ziel[pos]
            return ohne == ziel
        }
        if ohneVerneinung(z, wie: w) || ohneVerneinung(w, wie: z) { return .verneinung }
        if einsMehr(z, w) { return .kürzer }
        if einsMehr(w, z) { return .länger }
        return .offen
    }

    public func befund(_ eingabe: String) -> Befund? {
        guard ergebnis == nil else { return nil }
        if !legen { return Self.prüfen(eingabe, mit: vorlage, fach: Lernstation.finden(karte.code)?.fach) }
        guard reihe.count == teile.count else { return nil }
        return reihe == Array(teile.indices) ? .vorlage : .folge
    }

    public mutating func abschliessen(_ eingabe: String, nachschauen: Bool = false) -> Sprachjournal.Inhalt? {
        guard ergebnis == nil, let wert = nachschauen ? Befund.gezeigt : befund(eingabe) else { return nil }
        let v = Versuch(befund: wert, gelegt: legen && !nachschauen, teileGesehen: teileGesehen, hilfen: hilfen)
        ergebnis = v
        return .satzV1(karte.code, nummer, v)
    }
}
