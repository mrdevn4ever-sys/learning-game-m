import CoreDomain
import Foundation

/// Ein Tipp ist ein ausgelöstes Bedienelement. Lautstärke, Fingerkraft,
/// Stimme und Identität der spielenden Person werden nicht erfasst.
public struct Pulswerkstatt: Sendable {
    public enum Zeichen: String, Sendable, CaseIterable {
        case stark = "Stark", leicht = "Leicht", still = "Lücke"
    }

    public enum Tempo: Int, Sendable, CaseIterable {
        case ruhig = 60, mittel = 80, rasch = 100
    }

    public enum Weg: Sendable { case tippen, legen }
    public enum Herkunft: Sendable { case tasten, plan, fremdeSpur }
    public enum Tempovergleich: Sendable {
        case wieBeispiel, langsamer, schneller, offen
    }

    public struct Muster: Sendable {
        public let felder: [Zeichen]
        public let teilung: Int
        public let auftrag, merkvers, tipp, erklärung: String

        fileprivate init(_ teilung: Int, _ spur: [Zeichen], _ auftrag: String, _ merkvers: String,
                         _ tipp: String, _ erklärung: String) {
            self.teilung = teilung
            felder = spur
            self.auftrag = auftrag
            self.merkvers = merkvers
            self.tipp = tipp
            self.erklärung = erklärung
        }

        public var einsätze: [Int] { felder.indices.filter { felder[$0] != .still } }
        public var legende: String {
            raster + " Ein Stern steht für Stark, ein Punkt für Leicht. Ein Strich heisst, dass kein neuer Ton beginnt. Zähle das Feld mit."
        }
        public var raster: String {
            switch teilung {
            case 2: "Zwei Felder füllen einen Puls."
            case 3: "Drei gleiche Felder füllen einen Puls."
            case 4: "Vier gleiche Felder füllen einen Puls."
            default: "Ein Feld dauert einen Puls."
            }
        }

        public func klang(_ tempo: Tempo) -> Data {
            Pulswerkstatt.wav(felder, teilung: teilung, tempo: tempo)
        }
    }

    public static let angebote: [Praxisangebot] = [
        .init(fach: .musik, klasse: 1, code: "MU.6.A.1.1c", titel: "Bum und ta",
              ziel: "Sprich die Silben im gewählten Tempo und tippe dazu.",
              grenze: "Die Folge der Tasten und ihre Zeitpunkte lassen sich vergleichen. Das Sprechen bleibt offen."),
        .init(fach: .musik, klasse: 2, code: "MU.6.A.1.1d", titel: "Der stille Schritt",
              ziel: "Halte den Puls in den Lücken und betone beim Wiederholen den Anfang.",
              grenze: "Ein gelegter Plan zeigt die Position der Lücken. Nur beim Tippen gibt es Zeitabstände."),
        .init(fach: .musik, klasse: 3, code: "MU.6.A.1.1e", titel: "Zwei oder drei im Takt?",
              ziel: "Zeige mit betonten Einsätzen den Wechsel vom Dreier- zum Zweiertakt.",
              grenze: "Verglichen wird die Folge von zwei Tasten. Gemeinsames Musizieren wird nicht geprüft."),
        .init(fach: .musik, klasse: 4, code: "MU.6.A.1.1f", titel: "Ta und ti-ti",
              ziel: "Übertrage Rhythmussilben in ganze und halbe Pulsabstände.",
              grenze: "Ein passendes Raster zeigt die Verteilung der Einsätze. Aussprache und Dauer gesungener Töne bleiben offen."),
        .init(fach: .musik, klasse: 5, code: "MU.6.B.1.g", titel: "Der Punkt verlängert",
              ziel: "Lies die Werte einer punktierten Achtel und einer Sechzehntel und setze ihre Einsätze ins Raster.",
              grenze: "Die Felder zeigen Einsatzabstände. Eine selbst geschriebene Notenschrift wird nicht geprüft."),
        .init(fach: .musik, klasse: 6, code: "MU.6.A.1.1g", titel: "Drei in einem Puls",
              ziel: "Wechsle zwischen drei gleichmässigen Einsätzen einer Triole und einzelnen Schlägen.",
              grenze: "Ein passender Zeitverlauf auf dem Bildschirm belegt keine eigene Instrumentalaufnahme.")
    ]

    private static let paare: [[Muster]] = [
        [
            Muster(1, [.stark, .leicht, .stark, .leicht],
                   "Sprich mit. Tippe bei Bum auf Stark und bei ta auf Leicht.", "Bum ta · Bum ta",
                   "Bum klingt kräftiger. Du brauchst nicht fester zu drücken.",
                   "Bum steht auf Platz eins und drei. Zwischen allen Silben ist gleich viel Zeit."),
            Muster(1, [.stark, .leicht, .leicht, .stark],
                   "Sprich die neue Folge im gleichen Schritt. Wo kommt das zweite Bum?", "Bum ta ta Bum",
                   "In der Mitte kommen zwei kleine ta.",
                   "Das zweite Bum kommt ganz am Schluss. Wechsle das Tempo und sage die Silben noch einmal.")
        ], [
            Muster(1, [.stark, .leicht, .still, .leicht, .stark, .leicht, .still, .leicht],
                   "Zähle zweimal bis vier. Auf drei bleibt die Taste frei.", "Eins zwei (drei) vier · Eins zwei (drei) vier",
                   "Zähle die drei im Kopf weiter.",
                   "Von zwei bis vier wartest du zwei Schritte. Auf eins kommt der starke Schlag."),
            Muster(1, [.stark, .still, .leicht, .leicht, .stark, .still, .leicht, .leicht],
                   "Jetzt wandert die Lücke. Betone wieder die Eins.", "Eins (zwei) drei vier · Eins (zwei) drei vier",
                   "Warte diesmal gleich nach dem ersten Schlag.",
                   "Von eins bis drei vergehen zwei Schritte. Drei und vier folgen dicht aufeinander.")
        ], [
            Muster(1, [.stark, .leicht, .leicht, .stark, .leicht, .leicht],
                   "Zeige zwei Takte im Dreivierteltakt. Jeder Schlag dauert gleich lang.", "Eins zwei drei · Eins zwei drei",
                   "Ein neuer Takt beginnt hier kräftig.",
                   "Jede Gruppe hat drei Schläge. Betone den ersten und den vierten Schlag der Folge."),
            Muster(1, [.stark, .leicht, .stark, .leicht, .stark, .leicht],
                   "Gleiche Anzahl, neues Muster. Zeige drei Takte im Zweivierteltakt.", "Eins zwei · Eins zwei · Eins zwei",
                   "Nach zwei geht es wieder mit eins los.",
                   "Dreimal zwei ergibt auch sechs. Diesmal ist jeder zweite Schlag leicht.")
        ], [
            Muster(2, [.stark, .still, .leicht, .leicht, .stark, .still, .leicht, .leicht],
                   "Sprich Ta für einen Puls und ti-ti für zwei gleich schnelle Einsätze in einem Puls.",
                   "Ta · ti-ti · Ta · ti-ti", "Auf Ta kommt nur ein Tipp, der nächste erst einen Puls danach.",
                   "Ta hat zwei Felder. Das erste Feld bekommt den Einsatz, das zweite bleibt frei. Jedes ti erhält ein Feld."),
            Muster(2, [.stark, .leicht, .leicht, .still, .stark, .still, .leicht, .leicht],
                   "Beginne mit zwei kurzen Silben. Betone weiter den ersten und dritten Puls.",
                   "Ti-ti · ta · Ta · ti-ti", "Auch ein kurzes ti kann betont sein.",
                   "Das erste Ti ist stark und das zweite leicht. Der zweite Puls und der dritte Puls haben je einen Einsatz.")
        ], [
            Muster(4, [.stark, .still, .still, .leicht, .stark, .leicht, .leicht, .leicht],
                   "Ein Puls entspricht einer Viertelnote. Setze eine punktierte Achtel, eine Sechzehntel und danach vier Sechzehntel.",
                   "Drei Felder, eins · eins, eins, eins, eins",
                   "Eine Achtel füllt zwei Felder. Der Punkt fügt die Hälfte dieses Werts hinzu.",
                   "Die punktierte Achtel beginnt auf Feld eins und reicht über drei Felder. Erst auf Feld vier setzt die Sechzehntel ein."),
            Muster(4, [.stark, .leicht, .leicht, .leicht, .stark, .still, .still, .leicht],
                   "Dreh die beiden Gruppen um. Beginne mit vier Sechzehnteln und schliesse mit der punktierten Achtel und einer Sechzehntel.",
                   "Eins, eins, eins, eins · drei Felder, eins",
                   "Die punktierte Achtel beginnt mit dem zweiten Puls.",
                   "Auf Feld fünf startet der Wert mit Punkt. Darum bleiben Feld sechs und sieben ohne neuen Einsatz.")
        ], [
            Muster(3, [.stark, .leicht, .leicht, .stark, .still, .still, .stark, .leicht, .leicht],
                   "Teile den ersten und dritten Puls in je drei gleiche Teile. Spiele im mittleren nur einen Schlag.",
                   "Tri-o-le · Ta · Tri-o-le", "Alle drei Silben von Tri-o-le zusammen dauern so lang wie ein Ta.",
                   "Die Einsätze auf den Feldern eins, vier und sieben bilden den Grundpuls. Die Triole teilt einen Puls in drei gleich grosse Teile."),
            Muster(3, [.stark, .still, .still, .stark, .leicht, .leicht, .stark, .leicht, .leicht],
                   "Beginne mit einem einzelnen Schlag und schliesse zwei Triolen direkt aneinander an.",
                   "Ta · Tri-o-le · Tri-o-le", "Die drei starken Schläge haben dieselben Abstände wie vorher.",
                   "Zwischen den ersten zwei Einsätzen liegen drei Felder. Danach folgt bis zum Schluss auf jedem Feld ein neuer Einsatz.")
        ]
    ]

    /// Die Positionen der Einsätze und die gewählten Tasten werden getrennt
    /// geprüft. Ein Tempovergleich gehört nur zu einer vollständigen Zeitspur.
    public struct Vergleich: Sendable, Equatable {
        public let herkunft: Herkunft
        public let abstände, betonungen: Truth
        public let tempo: Tempovergleich
        public let zieltempo: Tempo
        public let pulsProMinute: Int?
        public let hinweis: String
        public let hilfen: Int
        public let hilfenDanach: Int
        public let nachVergleich: Bool
        public var eigeneAusführung: Truth { .unknown }

        public var text: String {
            var sätze = [String]()
            switch herkunft {
            case .plan: sätze.append("Dein gelegtes Muster.")
            case .tasten: sätze.append("Deine Tastenfolge.")
            case .fremdeSpur: sätze.append("Fremde Vorlage. Keine Aussage über dein Spiel.")
            }
            if abstände == .yes { sätze.append("Die Abstände passen.") }
            if betonungen == .yes {
                sätze.append(abstände == .yes ? "Die Betonungen passen." : "Die Reihenfolge von Stark und Leicht passt.")
            }
            if abstände == .no { sätze.append("Die Abstände weichen ab.") }
            if betonungen == .no { sätze.append("Die Betonungen weichen ab.") }
            if !hinweis.isEmpty { sätze.append(hinweis) }
            if let bpm = pulsProMinute {
                sätze.append("Etwa \(bpm) Schläge pro Minute. Das Beispiel hat \(zieltempo.rawValue).")
                switch tempo {
                case .wieBeispiel: sätze.append("Ähnliches Tempo.")
                case .langsamer: sätze.append("Die Folge ist langsamer.")
                case .schneller: sätze.append("Die Folge ist schneller.")
                case .offen: break
                }
            } else if herkunft == .plan {
                sätze.append("Beim Legen gibt es keine Zeitmessung.")
            } else {
                sätze.append("Das Tempo bleibt offen.")
            }
            if hilfen > 0 { sätze.append("Bis zur letzten Eingabe war eine Hilfe geöffnet.") }
            if hilfenDanach > 0 { sätze.append("Nach der letzten Eingabe hast du noch Hilfe geöffnet.") }
            if nachVergleich { sätze.append("Es gab schon einen Vergleich zu dieser Aufgabe.") }
            return sätze.joined(separator: " ")
        }
    }

    public let angebot: Praxisangebot
    public private(set) var nummer = 0
    public private(set) var weg: Weg = .tippen
    public private(set) var tempo: Tempo = .mittel
    public private(set) var zeichen = [Zeichen]()
    private var zeitpunkte = [Double]()
    private var hilfenBisEingabe = 0
    public private(set) var hilfen = 0
    public private(set) var unterbrochen = false
    public private(set) var erster: Vergleich?
    public private(set) var letzter: Vergleich?
    public private(set) var vorher: Vergleich?

    public init?(klasse: Int) {
        guard let angebot = Self.angebote.first(where: { $0.klasse == klasse }) else { return nil }
        self.angebot = angebot
    }

    public var muster: Muster { Self.paare[angebot.klasse - 1][nummer] }
    public var länge: Int { weg == .legen ? muster.felder.count : muster.einsätze.count }
    public var vollständig: Bool { zeichen.count == länge }
    public var läuft: Bool { weg == .tippen && !zeichen.isEmpty && !vollständig }
    public var hinweis: String {
        switch hilfen {
        case 1: return muster.tipp
        case 2:
            let start = muster.felder.prefix(min(4, muster.felder.count / 2)).map(\.rawValue)
            return "Beginne so. " + start.joined(separator: ", ") + "."
        case 3: return muster.erklärung
        default: return ""
        }
    }

    public mutating func helfen() {
        guard !läuft else { return }
        hilfen = min(3, hilfen + 1)
    }

    public mutating func wechseln(_ neu: Weg) {
        guard neu != weg else { return }
        vonVorn()
        weg = neu
    }

    public mutating func wählen(_ neu: Tempo) {
        guard neu != tempo else { return }
        if weg == .tippen { vonVorn() }
        tempo = neu
    }

    public mutating func legen(_ z: Zeichen) {
        guard weg == .legen, !vollständig else { return }
        zeichen.append(z)
        hilfenBisEingabe = hilfen
    }

    public mutating func zurück() {
        guard weg == .legen, !zeichen.isEmpty else { return }
        zeichen.removeLast()
        letzter = nil
    }

    /// Eine Tippfolge beginnt mit der ersten Betätigung. Abbruch, Stillstand
    /// der Uhr oder ein Wechsel in den Hintergrund beendet diesen Versuch.
    public mutating func tippen(_ z: Zeichen, sekunden: Double) {
        guard weg == .tippen, !vollständig, z != .still else { return }
        guard sekunden.isFinite && sekunden >= 0 && (zeitpunkte.last.map { sekunden > $0 } ?? true)
        else { vonVorn(); unterbrochen = true; return }
        unterbrochen = false
        zeichen.append(z)
        zeitpunkte.append(sekunden)
        hilfenBisEingabe = hilfen
    }

    public mutating func unterbrechen() {
        guard läuft else { return }
        vonVorn()
        unterbrochen = true
    }

    public mutating func vonVorn() {
        zeichen.removeAll()
        zeitpunkte.removeAll()
        hilfenBisEingabe = 0
        unterbrochen = false
        letzter = nil
    }

    public mutating func prüfen() {
        guard vollständig, letzter == nil else { return }
        let ergebnis = auswerten(zeichen, zeiten: zeitpunkte, quelle: weg == .legen ? .plan : .tasten)
        if erster == nil { erster = ergebnis }
        letzter = ergebnis
    }

    public mutating func weiter() {
        guard nummer == 0, letzter != nil else { return }
        vorher = erster
        erster = nil
        nummer = 1
        hilfen = 0
        vonVorn()
    }

    /// Für fremde Daten liegen höchstens markierte Einsätze vor. Aus einer
    /// Audiodatei allein kann hier kein Ergebnis abgeleitet werden.
    public func fremdvergleich(_ schläge: [Zeichen], zeiten: [Double]) -> Vergleich {
        auswerten(schläge, zeiten: zeiten, quelle: .fremdeSpur)
    }

    private func auswerten(_ eingabe: [Zeichen], zeiten: [Double], quelle: Herkunft) -> Vergleich {
        func wert(_ abstände: Truth, _ betonungen: Truth, _ hinweis: String,
                  bpm: Int? = nil, art: Tempovergleich = .offen) -> Vergleich {
            Vergleich(herkunft: quelle, abstände: abstände, betonungen: betonungen, tempo: art,
                      zieltempo: tempo, pulsProMinute: bpm, hinweis: hinweis,
                      hilfen: quelle == .fremdeSpur ? 0 : hilfenBisEingabe,
                      hilfenDanach: quelle == .fremdeSpur ? 0 : hilfen - hilfenBisEingabe,
                      nachVergleich: quelle != .fremdeSpur && erster != nil)
        }
        let plätze = muster.einsätze
        let soll = plätze.map { muster.felder[$0] }
        let schläge = eingabe.filter { $0 != .still }
        guard schläge.count == soll.count else {
            if quelle == .plan {
                return wert(.no, .unknown, "Dein Plan hat \(schläge.count) Einsätze. Das Beispiel hat \(soll.count).")
            }
            return wert(.unknown, .unknown, "Zu dieser Folge fehlen vergleichbare Einsätze.")
        }
        let akzent = schläge.indices.first { schläge[$0] != soll[$0] }
        let betonung: Truth = akzent == nil ? .yes : .no
        let tipp = akzent.map { "Prüfe Einsatz \($0 + 1). Dort steht im Beispiel «\(soll[$0].rawValue)»." } ?? ""
        if quelle == .plan {
            let abweichung = eingabe.indices.first { (eingabe[$0] == .still) != (muster.felder[$0] == .still) }
            if let i = abweichung {
                return wert(.no, betonung, "Prüfe Feld \(i + 1). Dort \(muster.felder[i] == .still ? "bleibt eine Lücke" : "beginnt ein Ton").")
            }
            return wert(.yes, betonung, tipp)
        }
        guard schläge.count == eingabe.count, zeiten.count == schläge.count,
              let beginn = zeiten.first, let ende = zeiten.last,
              beginn >= 0, zeiten.allSatisfy(\.isFinite),
              let ersterPlatz = plätze.first, let letzterPlatz = plätze.last, letzterPlatz > ersterPlatz
        else { return wert(.unknown, .unknown, "Die Zeitspur ist unvollständig.") }

        let paare = Array(1..<zeiten.count)
        let gültig = paare.allSatisfy { (0.07...5).contains(zeiten[$0] - zeiten[$0 - 1]) }
        guard gültig else {
            return wert(.unknown, quelle == .tasten ? betonung : .unknown,
                        "Die Zeiten liegen zu nah oder zu weit auseinander. Lege die Folge in Ruhe oder tippe erneut.")
        }
        // Den Massstab erst aus Anfang und Ende schätzen. Ein gleichmässig
        // langsameres Spiel verändert damit keinen einzelnen Sollabstand.
        let feld = (ende - beginn) / Double(letzterPlatz - ersterPlatz)
        let rate = 60 / (feld * Double(muster.teilung))
        // Differenzen zweier Zeitstempel können bei gleicher Dauer um wenige
        // letzte Binärstellen abweichen. Nur die geschlossenen Grenzen glätten.
        func grenze(_ x: Double) -> Double {
            abs(rate - x) <= 8 * x.ulp ? x : rate
        }
        guard grenze(40) >= 40 && grenze(150) <= 150 else {
            return wert(.unknown, betonung, "Für diese Geschwindigkeit ist der Zeitvergleich unsicher. Probiere das Beispieltempo.")
        }
        let daneben = paare.first { i in
            let ist = (zeiten[i] - zeiten[i - 1]) / feld
            return abs(ist - Double(plätze[i] - plätze[i - 1])) > 0.34
        }
        if let i = daneben {
            let anzahl = plätze[i] - plätze[i - 1]
            let lage = zeiten[i] - zeiten[i - 1] < Double(anzahl) * feld ? "kürzer" : "länger"
            return wert(.no, betonung, "Der Abstand vor Einsatz \(i + 1) ist im Verhältnis \(lage). Zähle dort \(anzahl == 1 ? "ein Feld" : "\(anzahl) Felder").")
        }
        // Kleine, gleichgerichtete Fehler können sich addieren. Ein
        // Einsatz ab einem halben Feld Versatz liegt nicht mehr sicher
        // auf seinem Platz, selbst wenn alle Nachbarabstände ähnlich sind.
        if let i = paare.first(where: {
            abs((zeiten[$0] - beginn) / feld - Double(plätze[$0] - ersterPlatz)) >= 0.5
        }) {
            let richtung = (zeiten[i] - beginn) / feld > Double(plätze[i] - ersterPlatz) ? "spät" : "früh"
            return wert(.no, betonung, "Einsatz \(i + 1) liegt im Muster zu \(richtung). Zähle vom Anfang an im gleichen Puls.")
        }
        let ziel = Double(tempo.rawValue)
        let unten = ziel * 0.92, oben = ziel * 1.08
        let art: Tempovergleich = grenze(unten) >= unten && grenze(oben) <= oben ? .wieBeispiel :
            (rate < ziel ? .langsamer : .schneller)
        return wert(.yes, betonung, tipp, bpm: Int(rate.rounded()), art: art)
    }

    /// Die eigene Legefolge kann auch bei nicht passender Lösung erklingen.
    /// Die originale Tippgeschwindigkeit wird dabei nie vorgetäuscht.
    public var legespur: Data? {
        guard weg == .legen, vollständig, zeichen.contains(where: { $0 != .still }) else { return nil }
        return Self.wav(zeichen, teilung: muster.teilung, tempo: tempo)
    }

    // Eigene, kurze Holzklänge, mono PCM 16 kHz. Keine Aufzeichnung.
    private static func wav(_ reihe: [Zeichen], teilung: Int, tempo: Tempo) -> Data {
        let rate = 16_000
        let feld = Double(rate * 60) / Double(tempo.rawValue * teilung)
        let dauer = min(Int(feld), rate / 6)
        var samples = [Int16](repeating: 0, count: Int((feld * Double(reihe.count)).rounded()) + 1)
        for (i, z) in reihe.enumerated() where z != .still {
            let start = Int((Double(i) * feld).rounded())
            for j in 0..<dauer {
                let t = Double(j) / Double(rate)
                let phase = 2 * Double.pi * 460 * t
                let klang = sin(phase) * 0.68 + sin(phase * 1.52) * 0.32
                let fenster = min(1, t * 500) * exp(-31 * t) * min(1, Double(dauer - 1 - j) / 64)
                let amplitude = z == .stark ? 16_000.0 : 6_000.0
                samples[start + j] = Int16(klang * fenster * amplitude).littleEndian
            }
        }
        var out = Data()
        func zahl(_ x: Int, _ länge: Int = 4) {
            for i in 0..<länge { out.append(UInt8(truncatingIfNeeded: x >> (8 * i))) }
        }
        let länge = samples.count * 2
        out.append(contentsOf: "RIFF".utf8)
        zahl(36 + länge)
        out.append(contentsOf: "WAVEfmt ".utf8)
        zahl(16)
        zahl(1, 2)
        zahl(1, 2)
        zahl(rate)
        zahl(2 * rate)
        zahl(2, 2)
        zahl(16, 2)
        out.append(contentsOf: "data".utf8)
        zahl(länge)
        samples.withUnsafeBytes { out.append(contentsOf: $0) }
        return out
    }
}
