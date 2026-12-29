/// Lokaler Bildwortschatz und kurze Bildfolgen. Nur die ausdrückliche
/// Bestätigung ergibt einen Vergleich. Aufnahmen sind nie erforderlich.
public extension Bildwort {
    static func sprachen(_ ort: Reisekanton, _ klasse: Int) -> [Reisefach] {
        guard (1...6).contains(klasse) else { return [] }
        let sprachen: [Reisefach] = ort == .luzern ? [.deutsch, .englisch, .franzoesisch] : [.deutsch, .franzoesisch, .englisch]
        return sprachen.filter { ort.fächer(stufe: klasse).contains($0) }
    }

    func name(_ fach: Reisefach) -> String {
        switch fach {
        case .englisch: englisch
        case .franzoesisch: französisch
        default: wort
        }
    }

    func beispiel(_ fach: Reisefach) -> String {
        switch fach {
        case .englisch: englischSatz
        case .franzoesisch: französischSatz
        default: satz
        }
    }
}

public struct Bildheft: Equatable, Sendable {
    public enum Spiel: Codable, Equatable, Sendable {
        case paar, menge, reihe, wort(Reisefach), rätsel, satz(Reisefach)

        public var titel: String {
            switch self {
            case .paar: "Gleiches Bild finden"
            case .menge: "Gleich viele finden"
            case .reihe: "Reihe fortsetzen"
            case .wort(let fach): "Wort und Bild · " + fach.titel
            case .satz(let fach): "Satz und Bild · " + fach.titel
            case .rätsel: "Bilderrätsel"
            }
        }

        public var sprache: Reisefach {
            if case .wort(let fach) = self { return fach }
            if case .satz(let fach) = self { return fach }
            return .deutsch
        }

        public var auftrag: String {
            switch self {
            case .paar: "Tippe auf das gleiche Bild."
            case .menge: "Wie viele Punkte sind es? Finde das Bild mit gleich vielen Dingen."
            case .reihe: "Die Bilder wiederholen sich. Was kommt als Nächstes?"
            case .wort: "Welches Bild passt zum Wort?"
            case .satz: "Hör zu oder lies. Welches Bild passt zum ganzen Satz?"
            case .rätsel: "Welches Bild passt zur Beschreibung?"
            }
        }
    }

    public enum Zug: Codable, Equatable, Sendable {
        case starten(Int, Spiel), wählen(Int), hilfe, vorlesen, prüfen, weiter, auslassen, schliessen
    }

    public struct Ort: Hashable, Sendable {
        public let kanton: Reisekanton
        public let klasse: Int
        public init(_ kanton: Reisekanton, _ klasse: Int) {
            self.kanton = kanton
            self.klasse = klasse
        }
    }

    public struct Wahl: Equatable, Sendable, Identifiable {
        public let bild: Bildwort
        public let anzahl: Int
        public var id: String { "\(bild.id)-\(anzahl)" }
        public var beschreibung: String {
            anzahl == 1 ? bild.wort : "Anzahl \(anzahl) · Motiv \(bild.wort)"
        }
    }

    public struct Karte: Equatable, Sendable {
        public let spiel: Spiel
        public let motiv: Bildwort
        public let auswahl: [Wahl]
        public let richtig: Int
        public let folge: [Bildwort]
        public let punkte: Int
        public let wiederholt: Bool
        public let takt: Int

        public var bildsatz: Bildsatz? {
            guard case .satz(let sprache) = spiel else { return nil }
            return Bildsatz.finden(motiv, sprache, erneut: wiederholt)
        }

        public var vorlage: String {
            switch spiel {
            case .paar: motiv.wort
            case .menge: punkte == 1 ? "Ein Punkt" : "\(punkte) Punkte"
            case .reihe: folge.map(\.wort).joined(separator: ", ") + ", Fragezeichen"
            case .wort(let sprache): motiv.name(sprache)
            case .satz: bildsatz?.text ?? ""
            case .rätsel: motiv.merkmal
            }
        }

        public var sprechtext: String {
            switch spiel {
            case .wort, .satz: vorlage
            case .paar, .menge: spiel.auftrag
            case .reihe, .rätsel: spiel.auftrag + " " + vorlage
            }
        }

        public var tipp: String {
            switch spiel {
            case .paar: motiv.bildhinweis
            case .menge: "Zähle die Punkte zuerst oben und dann unten. Tippe jeden einzeln an."
            case .reihe: "Eine Gruppe hat \(takt) Bilder. Die nächste Gruppe beginnt wieder gleich."
            case .wort: motiv.bildhinweis
            case .rätsel: buchstabenhilfe
            case .satz(let fach):
                fach == .deutsch ? motiv.bildhinweis :
                    "Auf Deutsch heisst der Satz so. " + (Bildsatz.finden(motiv, .deutsch, erneut: wiederholt)?.text ?? "")
            }
        }

        private var buchstabenhilfe: String {
            func anfang(_ bild: Bildwort) -> String {
                String(bild.wort.split(separator: " ").last?.prefix(1) ?? "")
            }
            let buchstabe = anfang(motiv)
            let beginn = "Achte auf den Anfang des Wortes. Es beginnt mit " + buchstabe + "."
            if auswahl.contains(where: { $0.bild.id != motiv.id && anfang($0.bild) == buchstabe }) {
                return beginn + " " + motiv.bildhinweis
            }
            return beginn
        }

        public var grund: String {
            switch spiel {
            case .menge: "Beide Gruppen haben \(punkte) " + (punkte == 1 ? "Element." : "Elemente.")
            case .reihe:
                "Immer \(takt) Bilder bilden eine Gruppe. Es fehlt Bild \(folge.count % max(1, takt) + 1) der nächsten Gruppe."
            case .satz: (Bildsatz.finden(motiv, .deutsch, erneut: wiederholt)?.text ?? "") + " " + motiv.merkmal
            case .paar, .wort, .rätsel: motiv.wort + " · " + motiv.merkmal
            }
        }
    }

    public struct Eintrag: Equatable, Sendable {
        public let ort: Ort
        public let karte: Karte
        public let wahl: Int
        public let hilfe: Bool
        public let vorlesen: Bool
        public let zeit: Int64
        public var passt: Bool { wahl == karte.richtig }
        /// Die Zeilen verbinden die Punkte der Vorlage mit den wirklich
        /// gewählten Bildern. Erst nach der ausdrücklichen Prüfung verfügbar.
        public enum Paar: Equatable, Sendable {
            case zusammen, punktAllein, bildAllein
            public var beschreibung: String {
                switch self {
                case .zusammen: "Ein Punkt und ein Bild"
                case .punktAllein: "Ein Punkt ohne Bild"
                case .bildAllein: "Ein Bild ohne Punkt"
                }
            }
        }

        public var paare: [Paar] {
            guard karte.spiel == .menge else { return [] }
            let bilder = karte.auswahl[wahl].anzahl
            return (0..<max(karte.punkte, bilder)).map { i in
                if i >= bilder { return Paar.punktAllein }
                if i >= karte.punkte { return Paar.bildAllein }
                return Paar.zusammen
            }
        }

        public var erklärung: String {
            guard !passt else { return karte.grund }
            let andere = karte.auswahl[wahl]
            let bild = andere.bild
            switch karte.spiel {
            case .menge:
                let punkte = karte.punkte
                let bilder = andere.anzahl
                let start = (punkte == 1 ? "Ein Punkt" : "\(punkte) Punkte")
                    + (bilder == 1 ? " und ein Bild. " : " und \(bilder) Bilder. ")
                let differenz = punkte - bilder
                if differenz > 0 {
                    let rest = differenz == 1 ? "Einem Punkt fehlt ein Bild." :
                        "\(differenz) Punkten fehlt noch je ein Bild."
                    return start + rest + " Gib jedem Punkt genau ein Bild."
                }
                let rest = differenz == -1 ? "Ein Bild bleibt übrig." : "\(-differenz) Bilder bleiben übrig."
                return start + rest + " Lege die Bilder ohne Punkt zur Seite."
            case .reihe:
                return "Du hast «" + bild.wort + "» gewählt. " + karte.grund
                    + " Schau an dieser Stelle in der ersten Gruppe nach. Dort findest du «" + karte.motiv.wort + "»."
            case .satz:
                return "Du hast dieses Bild gewählt. " + bild.wort + ". " + bild.merkmal
                    + " Im Satz geht es um ein anderes Bild. " + karte.motiv.wort + ". " + karte.grund
            case .paar, .wort, .rätsel:
                return "Deine Wahl war «" + bild.wort + "». " + bild.merkmal
                    + " Vergleiche das mit «" + karte.motiv.wort + "». " + karte.motiv.merkmal
            }
        }
        public var bericht: String {
            let k = karte
            var zeilen = [
                "\(ort.kanton.rawValue) · \(ort.klasse). Klasse · " + k.spiel.titel + " · bild-v1-" + k.auswahl[k.richtig].bild.id,
                k.wiederholt ? "Zweiter Durchgang mit geänderter Anordnung." : "Erster Durchgang der Runde.",
                k.vorlage + " → " + k.auswahl[wahl].beschreibung,
                passt ? "Diese Wahl passte." : "Diese Wahl passte noch nicht.",
                hilfe ? "Hilfe geöffnet." : "Keine Hilfe in dieser Aufgabe geöffnet."
            ]
            if k.spiel == .menge && k.motiv != k.auswahl[k.richtig].bild {
                zeilen.append("Dieselbe Menge mit anderem Motiv. Zuerst gezeigt · " + k.motiv.wort)
            }
            if case .satz = k.spiel {
                zeilen.append("Bild zum Satz ausgewählt. Das Nachbauen von Sätzen wird nicht gespeichert. Die Wahl allein belegt kein Hörverständnis.")
            }
            if vorlesen { zeilen.append("Ton angefordert. Ob das Kind zugehört hat, bleibt offen.") }
            zeilen.append("Die Auswahl belegt weder selbstständiges Lesen noch freies Benennen.")
            return zeilen.joined(separator: "\n")
        }
    }

    public struct Runde: Equatable, Sendable {
        public let gruppe: Int
        public let spiel: Spiel
        public let nummer: Int
        private let wörter: [Bildwort]
        private var nochmals: [Int] = []
        public fileprivate(set) var position = 0
        public fileprivate(set) var wahl: Int?
        public fileprivate(set) var hilfe = false
        public fileprivate(set) var vorlesen = false
        public fileprivate(set) var abgabe: Eintrag?
        public fileprivate(set) var antworten: [Eintrag] = []
        public fileprivate(set) var ausgelassen = 0

        fileprivate init?(gruppe: Int, spiel: Spiel, nummer: Int) {
            let gruppeWörter = Bildwort.alle.filter { $0.gruppe == gruppe }
            guard Bildwort.gruppen.indices.contains(gruppe), gruppeWörter.count == 6 else { return nil }
            if case .satz(let fach) = spiel {
                guard gruppeWörter.allSatisfy({ bild in
                    [true, false].allSatisfy {
                        Bildsatz.finden(bild, fach, erneut: $0) != nil && Bildsatz.finden(bild, .deutsch, erneut: $0) != nil
                    }
                }) else { return nil }
            }
            self.gruppe = gruppe
            self.spiel = spiel
            self.nummer = nummer
            wörter = gruppeWörter
        }

        public var umfang: Int { 6 + nochmals.count }
        public var fertig: Bool { position == umfang }
        public var zweiterDurchgang: Bool { position >= 6 && !fertig }

        private var stelle: Int {
            let rang = position < 6 ? position : nochmals[position - 6]
            return (rang * (nummer % 2 == 0 ? 5 : 1) + (nummer - 1) % 6) % 6
        }

        public var karte: Karte? {
            guard !fertig else { return nil }
            let i = stelle
            let ziel = wörter[i]
            let extra = zweiterDurchgang
            let seed = (nummer - 1) % 30
            // Jede Position kommt zweimal vor. Der erste Zug verrät weder
            // die Lage des zweiten noch die Reihenfolge der nächsten Runde.
            let plätze = [[0, 2, 1, 2, 0, 1], [2, 1, 1, 0, 2, 0], [1, 0, 2, 0, 1, 2],
                          [0, 1, 2, 2, 1, 0], [1, 0, 0, 2, 1, 2]]
            let rang = extra ? nochmals[position - 6] : position
            let platz = plätze[(seed + gruppe) % 5][rang]
            let ort = (platz + gruppe + seed + (extra ? 1 : 0)) % 3
            let abstand = (seed + gruppe + i + (extra ? 2 : 0)) % 5
            let links = (i + 1 + abstand) % 6
            let rechts = (i + 1 + (abstand + 1) % 5) % 6
            let takt = (i + seed + gruppe) % 3
            let nachbarn = (wörter[links], wörter[rechts])
            let muster: [Bildwort]
            switch takt {
            case 0: muster = [ziel, nachbarn.0]
            case 1: muster = [ziel, nachbarn.0, nachbarn.0]
            default: muster = [ziel, nachbarn.0, nachbarn.1]
            }
            var optionen: [Wahl]
            let n = [2, 5, 1, 6, 3, 4][(i + gruppe + 5 - seed / 5) % 6]
            if spiel == .menge {
                let ding = extra ? wörter[(i + 3) % 6] : ziel
                let a = n == 1 ? 3 : n - 1
                let b = n == 6 ? 4 : n + 1
                optionen = [a, b].map { Wahl(bild: ding, anzahl: $0) }
                optionen.insert(Wahl(bild: ding, anzahl: n), at: ort)
            } else {
                optionen = [links, rechts].map { Wahl(bild: wörter[$0], anzahl: 1) }
                optionen.insert(Wahl(bild: ziel, anzahl: 1), at: ort)
            }
            // Auch das zweite oder dritte Element kann fehlen. Mindestens
            // zwei vollständige Gruppen stehen immer vor dem Fragezeichen.
            let versatz = (i / 2 + gruppe + seed / 3 + (extra ? 1 : 0)) % muster.count
            let start = muster.count - versatz
            let block = Array(muster[start...]) + Array(muster.prefix(start))
            let reihe = block + block + Array(block.prefix(versatz))
            return Karte(spiel: spiel, motiv: ziel, auswahl: optionen, richtig: ort,
                         folge: spiel == .reihe ? reihe : [], punkte: spiel == .menge ? n : 0,
                         wiederholt: extra, takt: spiel == .reihe ? muster.count : 0)
        }

        fileprivate mutating func bestätigen(ort: Ort, zeit: Int64) -> Eintrag? {
            guard let karte, let wahl else { return nil }
            let eintrag = Eintrag(ort: ort, karte: karte, wahl: wahl, hilfe: hilfe, vorlesen: vorlesen, zeit: zeit)
            abgabe = eintrag
            antworten.append(eintrag)
            // Vorlesen ist ein gleichwertiger Weg zur Aufgabe und löst
            // für sich allein keine zusätzliche Karte aus.
            if position < 6 && (!eintrag.passt || hilfe) { nochmals.append(position) }
            return eintrag
        }

        fileprivate mutating func nächste() {
            position += 1
            abgabe = nil
            wahl = nil
            hilfe = false
            vorlesen = false
        }
    }

    private var offen = [Ort: Runde]()
    private var serien = [Ort: Int]()
    public fileprivate(set) var revision = 0
    public fileprivate(set) var einträge = [Eintrag]()

    public init() {}
    public func runde(_ ort: Ort) -> Runde? { offen[ort] }

    mutating func anwenden(_ zug: Zug, revision: Int, ort: Ort, zeit: Int64) -> Bool {
        guard self.revision == revision, revision < Int.max, (1...6).contains(ort.klasse) else { return false }
        if case .starten(let gruppe, let spiel) = zug {
            guard offen[ort] == nil, Bildwort.sprachen(ort.kanton, ort.klasse).contains(spiel.sprache),
                  let neu = Runde(gruppe: gruppe, spiel: spiel, nummer: serien[ort, default: 0] + 1)
            else { return false }
            offen[ort] = neu
            serien[ort] = neu.nummer
        } else {
            guard var r = offen[ort] else { return false }
            switch zug {
            case .starten: return false
            case .schliessen:
                offen[ort] = nil
                self.revision += 1
                return true
            case .wählen(let index):
                guard r.abgabe == nil, let k = r.karte, k.auswahl.indices.contains(index), r.wahl != index else { return false }
                r.wahl = index
            case .hilfe:
                guard r.karte != nil, r.abgabe == nil, !r.hilfe else { return false }
                r.hilfe = true
            case .vorlesen:
                guard r.karte != nil, r.abgabe == nil, !r.vorlesen else { return false }
                r.vorlesen = true
            case .prüfen:
                guard r.abgabe == nil, let e = r.bestätigen(ort: ort, zeit: zeit) else { return false }
                einträge.append(e)
            case .weiter:
                guard r.abgabe != nil else { return false }
                r.nächste()
            case .auslassen:
                guard r.karte != nil, r.abgabe == nil else { return false }
                r.ausgelassen += 1
                r.nächste()
            }
            offen[ort] = r
        }
        self.revision += 1
        return true
    }
}

public extension Bildwort {
    /// Diese Hinweise beziehen sich auf die eigenen Vektorbilder. Auch ohne
    /// Ton gibt es ein sichtbares Merkmal. Die Wortaufgabe verwendet für die
    /// drei Alternativen andere Beschreibungen als für diesen Tipp.
    var bildhinweis: String {
        switch id {
        case "katze": "Suche die spitzen Ohren und die langen Haare neben der Nase."
        case "hund": "Suche die hängenden Ohren und die herausgestreckte Zunge."
        case "fisch": "Suche die Flossen und die kleinen Bögen auf den Schuppen."
        case "vogel": "Schau nach dem Schnabel und den zwei dünnen Beinen."
        case "hase": "Schau nach den sehr langen Ohren und den zwei Zähnen."
        case "schmetterling": "Suche die beiden Fühler und die vier grossen Flecken auf den Flügeln."
        case "apfel": "Schau nach der runden Frucht mit einem kleinen Blatt oben am Stiel."
        case "birne": "Unten ist die Frucht breit. Oben wird sie schmal."
        case "banane": "Suche die lange Frucht, die wie ein Bogen aussieht."
        case "karotte": "Suche die spitze Wurzel mit einem Büschel am breiten Ende."
        case "brot": "Oben auf der Kruste siehst du drei schräge Kerben."
        case "kaese": "Suche eine Ecke mit vielen runden Löchern."
        case "sonne": "Suche den Kreis mit Strahlen rundherum."
        case "mond": "Schau nach der Sichel mit den runden Vertiefungen."
        case "stern": "Fahre mit den Augen aussen herum. Du findest fünf Zacken."
        case "wolke": "Oben siehst du weiche Rundungen. Unten hängen keine Tropfen."
        case "regen": "Schau nach den drei Tropfen unter der Wolke."
        case "schnee": "Suche sechs Arme mit kleinen Ästen."
        case "baum": "Suche den Stamm mit einer grossen runden Krone."
        case "blume": "Fünf runde Blätter umgeben einen Kreis. Darunter ist ein Stiel."
        case "blatt": "Von der Mitte gehen mehrere Linien nach beiden Seiten."
        case "pilz": "Auf dem grossen runden Hut siehst du vier helle Tupfen."
        case "berg": "Suche zwei spitze Gipfel mit einer Schneekappe."
        case "fluss": "Zwischen zwei Tannen schlängelt sich Wasser hindurch."
        case "buch": "Suche die aufgeschlagenen Seiten und das Band mit einer Spitze nach innen."
        case "stift": "Vorne ist eine dunkle Spitze, hinten ein Radiergummi."
        case "schere": "Suche die beiden Löcher für die Finger und zwei gekreuzte Klingen."
        case "lineal": "Schau nach der langen Kante mit vielen kurzen Strichen."
        case "rucksack": "Suche die Tasche mit einem Griff und einem Reissverschluss."
        case "pinsel": "Die breiten Borsten sind in Farbe getaucht."
        case "haus": "Schau nach dem Dach mit dem kleinen Schornstein."
        case "stuhl": "Über der Sitzfläche steht eine breite Rückenlehne."
        case "tisch": "Suche eine leere Platte mit vier Beinen darunter."
        case "bett": "Schau nach dem Kopfkissen und der Decke."
        case "lampe": "Suche den geknickten Arm mit den kleinen Lichtstrahlen am Ende."
        case "uhr": "In einem Kreis zeigen Zeiger in verschiedene Richtungen."
        case "velo": "Suche die grossen Speichenräder und den kleinen Sattel."
        case "bus": "Neben den Seitenfenstern siehst du eine hohe Doppeltür."
        case "zug": "Schau nach den Schienen und dem Bügel auf dem Dach."
        case "auto": "Zwei Räder und zwei Seitenfenster sitzen unter einem niedrigen Dach."
        case "schiff": "Unter den runden Fenstern siehst du Wellen."
        case "flugzeug": "Die langen Tragflächen ragen weit auf beide Seiten."
        case "ball": "Suche den Kreis mit einem dunklen Fünfeck in der Mitte."
        case "trommel": "Schau nach zwei Stöcken mit runden Köpfen und dem Zickzack am Rand."
        case "gitarre": "Suche den langen Hals und die Saiten über einem runden Loch."
        case "drachen": "An der langen Schnur siehst du zwei kleine Schleifen."
        case "puzzle": "Vier kleine Teile haben passende Rundungen und Lücken."
        case "wuerfel": "Du siehst drei Flächen mit einem, drei und fünf Punkten."
        default: ""
        }
    }
}
