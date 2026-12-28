/// Version 1. Die Klasse und der Startwert bestimmen Aufgabe und Anordnung.
/// Eine Auswahl belegt weder einen Rechenweg noch eine freie Antwort.
public enum ReiseMathe {
    private enum Familie: String {
        case summe, differenz, ergänzen, doppelt, enten
        case reihen, teilen, uhr, geld, umfang, anteil, fläche
        case ausgleich, preise, mittelwert, rabatt
    }

    private static func familien(_ stufe: Int) -> [Familie] {
        switch stufe {
        case 1: [.summe, .enten, .doppelt, .ergänzen, .differenz]
        case 2: [.ergänzen, .reihen, .uhr, .differenz, .teilen, .summe, .doppelt]
        case 3: [.uhr, .reihen, .umfang, .geld, .ergänzen, .anteil, .teilen, .summe, .differenz]
        case 4: [.anteil, .geld, .fläche, .ausgleich, .uhr, .teilen, .umfang, .summe, .reihen, .differenz]
        case 5: [.preise, .uhr, .anteil, .fläche, .ausgleich, .geld, .mittelwert, .umfang, .teilen, .reihen]
        default: [.rabatt, .mittelwert, .anteil, .preise, .fläche, .uhr, .ausgleich, .umfang, .geld, .teilen, .reihen]
        }
    }

    /// Die Materialverweise folgen exakt der gespeicherten Generatorfolge.
    static func lernthema(stufe: Int, seed: UInt64) -> String {
        let plan = familien(stufe)
        return plan[Int(seed % UInt64(plan.count))].rawValue
    }

    private static func zugelassen(_ familie: Familie, stufe: Int) -> Bool {
        switch familie {
        case .rabatt: false
        case .uhr, .umfang, .fläche, .anteil, .ausgleich: stufe >= 5
        default: true
        }
    }

    static func aktiveLernthemen(stufe: Int) -> [String] {
        familien(stufe).filter { zugelassen($0, stufe: stufe) }.map(\.rawValue)
    }

    /// Der bisherige Generator samt Startwerten bleibt für ältere Spielstände
    /// reproduzierbar. Für neue Runden werden Vorgriffe ausgelassen.
    static func klassenfolge(stufe: Int, ab start: UInt64) -> (karten: [Reisekarte], danach: UInt64)? {
        guard (1...6).contains(stufe) else { return nil }
        let plan = familien(stufe)
        var seed = start
        var auswahl = [Reisekarte]()
        // Eine Periode muss mindestens drei geeignete Familien enthalten.
        for _ in plan {
            guard seed < UInt64.max else { return nil }
            let familie = plan[Int(seed % UInt64(plan.count))]
            defer { seed += 1 }
            guard zugelassen(familie, stufe: stufe) else { continue }
            guard let k = karte(stufe: stufe, seed: seed) else { return nil }
            auswahl.append(k)
            if auswahl.count == 3 { return (auswahl, seed + 1) }
        }
        return nil
    }

    // Die obere Hälfte der Folge liefert auch für benachbarte Seeds verschiedene Werte.
    // Kein hashValue und kein Systemzufall, damit alte Seiten reproduzierbar bleiben.
    private struct Folge {
        var wert: UInt64

        mutating func ziehe(_ bereich: ClosedRange<Int>) -> Int {
            wert = wert &* 6_364_136_223_846_793_005 &+ 1_442_695_040_888_963_407
            return bereich.lowerBound + Int((wert >> 32) % UInt64(bereich.count))
        }
    }

    private static func zweistellig(_ n: Int) -> String {
        n < 10 ? "0\(n)" : String(n)
    }

    private static func zahl(_ n: Int) -> String {
        guard n >= 1_000 else { return String(n) }
        let rest = String(n % 1_000)
        return "\(n / 1_000)'" + String(repeating: "0", count: 3 - rest.count) + rest
    }

    private static func uhr(_ minuten: Int) -> String {
        "\(zweistellig(minuten / 60)):\(zweistellig(minuten % 60)) Uhr"
    }

    private static func geld(_ rappen: Int) -> String {
        "Fr. \(rappen / 100).\(zweistellig(rappen % 100))"
    }

    public static func karte(stufe: Int, seed: UInt64) -> Reisekarte? {
        daten(stufe: stufe, seed: seed)?.karte
    }

    /// Nur nach der bestätigten Wahl zeigen. Eine Abweichung ist beobachtbar,
    /// die Ursache der Abweichung lässt sich daraus nicht ableiten.
    public static func rückfrage(_ karte: Reisekarte, wahl: Int) -> String? {
        let prefix = "ma-v1-\(karte.stufe)-"
        guard karte.fach == .mathematik, karte.id.hasPrefix(prefix),
              let seed = UInt64(karte.id.dropFirst(prefix.count)),
              let satz = daten(stufe: karte.stufe, seed: seed), satz.karte == karte,
              satz.werte.indices.contains(wahl), wahl != karte.richtig else { return nil }
        let abstand = satz.werte[wahl] - satz.werte[karte.richtig]
        let n = abs(abstand)
        let einheit: String
        switch satz.art {
        case .uhr, .mittelwert: einheit = n == 1 ? " Minute" : " Minuten"
        case .geld: einheit = " Rappen"
        case .umfang: einheit = " Meter"
        case .fläche: einheit = " Quadratmeter"
        case .anteil: einheit = " Kilometer"
        case .preise, .rabatt: einheit = " Franken"
        default: einheit = ""
        }
        let blick: String
        switch satz.art {
        case .summe:
            if karte.stufe <= 2 {
                blick = n == 1 ? "Beginne bei der ersten Zahl. Der erste Schritt landet auf der nächsten Zahl." :
                    "Lege beide Mengen mit Plättchen. Bilde immer zuerst einen vollen Zehner, wenn das geht."
            } else {
                blick = "Lege Einer unter Einer und Zehner unter Zehner. Wo entsteht ein neuer Zehner?"
            }
        case .differenz: blick = "Gehe von der kleineren Zahl zur grösseren. Wie viele Schritte machst du?"
        case .enten: blick = "Streiche für jede weggeflogene Ente einen Punkt durch. Zähle nur die übrigen Punkte."
        case .ergänzen: blick = "Setze deine Zahl in die Lücke. Landest du vor oder nach der Zielzahl?"
        case .doppelt: blick = "Teile deine Wahl in zwei gleich grosse Gruppen. Hat jede so viele wie am Anfang?"
        case .reihen: blick = "Zeichne für jeden Wagen einen Strich. Gehe je Strich um die Plätze eines Wagens weiter."
        case .teilen: blick = "Stelle dir vor, jede Gruppe bekommt so viele Karten wie in deiner Wahl. Reichen alle Karten genau?"
        case .uhr: blick = "Gehe von deiner Ankunftszeit um die Fahrtdauer zurück. Wo müsstest du starten?"
        case .geld: blick = "Lege Preis und gewähltes Rückgeld zusammen. Vergleiche die Summe mit dem bezahlten Betrag."
        case .umfang: blick = "Fahre einmal um das Rechteck. Wie oft kommst du an einer langen und an einer kurzen Seite vorbei?"
        case .fläche: blick = "Zähle die Quadrate einer Reihe. Wie oft kommt diese Reihe vor?"
        case .anteil: blick = "Teile die ganze Strecke zuerst durch den Nenner. Wie viele solcher Teile brauchst du?"
        case .ausgleich: blick = "Setze deine Wahl ein. Vergleiche die beiden Summen links und rechts vom Gleichheitszeichen."
        case .preise: blick = "Bestimme zuerst den Preis eines einzigen Heftes. Wie viele Hefte brauchst du?"
        case .mittelwert: blick = "Nimm deine Zeit dreimal. Vergleiche das mit der Summe der drei Fahrzeiten."
        case .rabatt: blick = "Ergänze deinen Preis um den Rabattbetrag. Ergibt das den ursprünglichen Preis?"
        }
        let ort = abstand > 0 ? "zu hoch" : "zu tief"
        return "Deine Wahl liegt um \(n)\(einheit) \(ort). " + blick
    }

    private struct Kartendaten {
        let karte: Reisekarte
        let werte: [Int]
        let art: Familie
    }

    private static func daten(stufe: Int, seed: UInt64) -> Kartendaten? {
        guard (1...6).contains(stufe) else { return nil }
        let plan = familien(stufe)
        let familie = plan[Int(seed % UInt64(plan.count))]
        let maximum = [20, 100, 1_000, 10_000, 100_000, 100_000][stufe - 1]
        var folge = Folge(wert: seed &+ UInt64(stufe) &* 47)

        // Alle Werte in ganzen Einheiten, bei Geld in Rappen und bei der Uhr in Minuten.
        // Zwei verschiedene nahe Alternativen auch am Rand des Zahlenraums.
        func auswahl(
            _ frage: String, _ wert: Int, _ tipp: String, _ grund: String,
            schritt: Int = 1, bereich: ClosedRange<Int>? = nil,
            format: (Int) -> String = ReiseMathe.zahl
        ) -> Kartendaten {
            let grenzen = bereich ?? 0...maximum
            var varianten: [Int] = []
            for abstand in [1, -1, 2, -2, 5, -5] {
                let v = wert + abstand * schritt
                if grenzen.contains(v) { varianten.append(v) }
            }
            let a = varianten.remove(at: folge.ziehe(0...(varianten.count - 1)))
            let b = varianten[folge.ziehe(0...(varianten.count - 1))]
            let position = folge.ziehe(0...2)
            var antworten = [format(a), format(b)]
            antworten.insert(format(wert), at: position)
            var werte = [a, b]
            werte.insert(wert, at: position)
            let karte = Reisekarte(id: "ma-v1-\(stufe)-\(seed)", fach: .mathematik,
                              stufe: stufe, frage: frage, antworten: antworten,
                              richtig: position, tipp: tipp, grund: grund)
            return Kartendaten(karte: karte, werte: werte, art: familie)
        }

        switch familie {
        case .summe, .differenz, .ergänzen, .enten, .ausgleich:
            let ganz = folge.ziehe((maximum / 3)...maximum)
            let a = folge.ziehe(2...(ganz - 2))
            let b = ganz - a
            let x = zahl(a), y = zahl(b), z = zahl(ganz)
            let schritt = stufe <= 2 ? 1 : 10
            if familie == .summe {
                return auswahl("\(x) + \(y) = ?", ganz, "Beginne bei der grösseren Zahl. Zerlege die andere in einfache Schritte.",
                               "Die Umkehrprobe passt. Von \(z) bleiben nach Abzug von \(y) noch \(x).", schritt: schritt)
            }
            if familie == .differenz {
                return auswahl("\(z) − \(x) = ?", b, "Wie weit ist es von der kleineren zur grösseren Zahl?",
                               "Zur Probe rechnest du zurück. \(y) + \(x) = \(z).", schritt: schritt)
            }
            if familie == .enten {
                return auswahl("Am See sind \(z) Enten. \(x) fliegen weg. Wie viele bleiben?", b,
                               "Lege für jede Ente einen Stein. Nimm die fliegenden Enten weg.",
                               "\(z) − \(x) = \(y). So viele Enten bleiben am See.", bereich: 1...(ganz - 1))
            }
            if familie == .ausgleich {
                let c = folge.ziehe(1...(ganz - 1))
                let d = zahl(ganz - c)
                return auswahl("\(x) + \(y) = □ + \(zahl(c)). Welche Zahl fehlt?", ganz - c,
                               "Beide Seiten sollen gleich viel ergeben. Rechne zuerst links.",
                               "Beide Seiten ergeben \(z), denn \(d) + \(zahl(c)) = \(z).", schritt: schritt)
            }
            return auswahl("\(x) + □ = \(z). Welche Zahl fehlt?", b, "Ergänze von der ersten Zahl bis zum Ziel.",
                           "Die Lücke ist der Abstand. \(z) − \(x) = \(y).", schritt: schritt)

        case .doppelt:
            let n = folge.ziehe(2...(maximum / 2))
            return auswahl("Wie viel ist das Doppelte von \(n)?", 2 * n,
                           "Nimm noch einmal gleich viel dazu.", "\(n) + \(n) = \(2 * n).")

        case .reihen, .teilen:
            let reihen = stufe == 2 ? [2, 5, 10] : Array(2...(stufe + 6))
            let gruppen = reihen[folge.ziehe(0...(reihen.count - 1))]
            let anzahl = folge.ziehe(2...[10, 10, 10, 24, 48, 72][stufe - 1])
            let total = gruppen * anzahl
            if familie == .teilen {
                return auswahl("\(total) Karten werden gleichmässig auf \(gruppen) Gruppen verteilt. Wie viele Karten bekommt jede Gruppe?",
                               anzahl, "Welche Zahl ergibt mit der Anzahl Gruppen multipliziert die Gesamtzahl?",
                               "\(gruppen) Gruppen mit je \(anzahl) Karten ergeben \(gruppen) × \(anzahl) = \(total) Karten.")
            }
            return auswahl("Im Zug gibt es \(gruppen) Wagen mit je \(anzahl) Plätzen. Wie viele Plätze sind es zusammen?",
                           total, "Jeder Wagen hat gleich viele Plätze. Rechne mit gleich grossen Gruppen.",
                           "Du nimmst die Anzahl Plätze \(gruppen)-mal. \(gruppen) × \(anzahl) = \(total).")

        case .uhr:
            let schritt = stufe == 2 ? 30 : (stufe == 3 ? 15 : 5)
            let abfahrt = folge.ziehe((420 / schritt)...(1_080 / schritt)) * schritt
            let dauer = folge.ziehe(1...((stufe < 4 ? 90 : 115) / schritt)) * schritt
            let ankunft = abfahrt + dauer
            return auswahl("Das Schiff startet um \(uhr(abfahrt)) in Luzern. Die Fahrt dauert \(dauer) Minuten. Wann kommst du an?",
                           ankunft, "Eine Stunde hat 60 Minuten. Gehe auf der Uhr in Schritten vorwärts.",
                           "Ab \(uhr(abfahrt)) gehst du in Schritten von \(schritt) Minuten weiter. Nach \(dauer) Minuten ist es \(uhr(ankunft)).",
                           schritt: schritt, bereich: (abfahrt + schritt)...1_439, format: uhr)

        case .geld:
            let schritt = stufe == 3 ? 50 : (stufe == 4 ? 10 : 5)
            let bezahlt = [500, 1_000, 2_000][folge.ziehe(0...2)]
            let preis = folge.ziehe((100 / schritt)...(bezahlt / schritt - 1)) * schritt
            let rückgeld = bezahlt - preis
            return auswahl("Dein Billett kostet \(geld(preis)). Du bezahlst mit \(geld(bezahlt)). Wie viel erhältst du zurück?",
                           rückgeld, "Ergänze zuerst bis zum nächsten ganzen Franken und dann bis zum bezahlten Betrag.",
                           "Preis und Rückgeld ergeben zusammen \(geld(bezahlt)). \(geld(preis)) + \(geld(rückgeld)) = \(geld(bezahlt)).",
                           schritt: schritt, bereich: 1...(bezahlt - 1), format: geld)

        case .umfang, .fläche:
            let a = folge.ziehe(4...(stufe * 5))
            let b = folge.ziehe(2...(a - 1))
            if familie == .umfang {
                let umfang = 2 * (a + b)
                return auswahl("Der rechteckige Garten ist \(a) m lang und \(b) m breit. Wie lang ist eine Runde am Rand?",
                               umfang, "Gehe alle vier Seiten ab. Gegenüberliegende Seiten sind gleich lang.",
                               "\(a) m + \(b) m + \(a) m + \(b) m ergeben \(umfang) m.",
                               schritt: 2, format: { "\($0) m" })
            }
            return auswahl("Ein rechteckiges Beet ist \(a) m lang und \(b) m breit. Wie gross ist seine Fläche?",
                           a * b, "Stell dir Reihen aus Quadraten mit einem Meter Seitenlänge vor.",
                           "\(b) Reihen mit je \(a) Quadraten ergeben \(a * b) m².", format: { "\($0) m²" })

        case .anteil:
            let nenner = stufe == 3 ? (folge.ziehe(1...2) * 2) : folge.ziehe(3...(stufe + 2))
            let zähler = stufe <= 4 ? 1 : folge.ziehe(1...(nenner - 1))
            let einTeil = folge.ziehe(2...(stufe * 4))
            let länge = nenner * einTeil
            let strecke = zähler * einTeil
            return auswahl("Die Velotour ist \(länge) km lang. Du hast \(zähler)/\(nenner) des Weges geschafft. Wie weit bist du schon gefahren?",
                           strecke, "Teile den Weg in gleich lange Stücke. Die obere Zahl sagt, wie viele du brauchst.",
                           "Ein Stück ist \(länge) ÷ \(nenner) = \(einTeil) km lang. \(zähler) × \(einTeil) km ergeben \(strecke) km.",
                           bereich: 1...(länge - 1), format: { "\($0) km" })

        case .preise:
            let stückpreis = folge.ziehe(2...9)
            let anzahl = folge.ziehe(3...7)
            let ziel = anzahl + folge.ziehe(1...5)
            return auswahl("\(anzahl) gleiche Hefte kosten zusammen Fr. \(anzahl * stückpreis). Was kosten \(ziel) solche Hefte bei gleichem Stückpreis?",
                           ziel * stückpreis, "Berechne zuerst, wie viel ein einziges Heft kostet.",
                           "Ein Heft kostet Fr. \(stückpreis). Für \(ziel) Hefte rechnest du \(ziel) × \(stückpreis) = \(ziel * stückpreis).",
                           format: { "Fr. \($0)" })

        case .mittelwert:
            let a = folge.ziehe(10...60)
            let b = folge.ziehe(10...60)
            let c = folge.ziehe(4...19) * 3 - (a + b) % 3
            let summe = a + b + c
            return auswahl("In Bern dauert die erste Busfahrt \(a) Minuten, die zweite \(b) und die dritte \(c). Wie viele Minuten dauert eine Fahrt im Durchschnitt?",
                           summe / 3, "Stelle dir vor, alle drei Fahrten würden gleich lange dauern. Die Gesamtzeit bleibt gleich.",
                           "Die Fahrten dauern zusammen \(summe) Minuten. \(summe) ÷ 3 = \(summe / 3).",
                           format: { "\($0) min" })

        case .rabatt:
            let prozent = [10, 20, 25, 50][folge.ziehe(0...3)]
            let preis = folge.ziehe(2...10) * 20
            let weniger = preis * prozent / 100
            return auswahl("Ein Rucksack kostet Fr. \(preis). Du erhältst \(prozent) % Rabatt. Wie viel bezahlst du?",
                           preis - weniger, "Berechne zuerst den Rabatt und ziehe ihn vom alten Preis ab.",
                           "\(prozent) % von Fr. \(preis) sind Fr. \(weniger). Du bezahlst Fr. \(preis - weniger).",
                           schritt: 5, bereich: 1...(preis - 1), format: { "Fr. \($0)" })
        }
    }
}
