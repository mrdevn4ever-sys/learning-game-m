import Foundation

/// Die Beschreibung bleibt ohne Wiedergabe nutzbar. Erst der Abruf von wav
/// rendert die wenigen Sekunden Musik, vollständig im Arbeitsspeicher.
public struct Musikbeispiel: Sendable {
    public let spur: String
    public let anleitung: String
    private let töne: [Ton]

    private enum Farbe: Sendable {
        case flöte, saite, glocke, holz, trommel
    }

    private struct Ton: Sendable {
        let note: Int
        let start: Double
        let dauer: Double
        let farbe: Farbe
        let pegel: Double
        let ziel: Double
    }

    public static func beispiel(id: String) -> Musikbeispiel? {
        var töne = [Ton]()

        // MIDI-Tonhöhen, Einsatz und Dauer in Sekunden. Null steht für eine Pause.
        func ton(_ note: Int, _ start: Double, _ dauer: Double, _ farbe: Farbe = .flöte,
                 _ pegel: Double = 0.6, bis ziel: Double? = nil) {
            guard note != 0 else { return }
            töne.append(Ton(note: note, start: start, dauer: dauer, farbe: farbe,
                            pegel: pegel, ziel: ziel ?? pegel))
        }
        func reihe(_ noten: [Int], _ start: Double, _ schlag: Double,
                   _ farbe: Farbe = .flöte, _ pegel: Double = 0.6) {
            for (i, note) in noten.enumerated() {
                ton(note, start + Double(i) * schlag, schlag, farbe, pegel)
            }
        }
        func stück(_ spur: String, _ anleitung: String) -> Musikbeispiel {
            Musikbeispiel(spur: spur, anleitung: anleitung, töne: töne)
        }

        switch id {
        case "musik-1-praxis-v1":
            ton(65, 0, 0.25)
            ton(65, 0.55, 0.25)
            ton(65, 1.10, 0.90)
            ton(65, 2.3, 0.25)
            return stück("Kurz · kurz · lang · kurz", "Achte auf die Dauer jedes Tons.")
        case "musik-2-praxis-v1":
            reihe([64, 64, 64, 64], 0, 0.52, .flöte, 0.38)
            for i in 0..<4 { ton(64, 2.86 + Double(i) * 0.52, 0.52, .flöte, 0.14 + Double(i) * 0.19) }
            return stück("Vier gleich starke Töne. Pause. Leise, etwas lauter, mittel, kräftig. Gleiche Abstände.",
                         "Vergleiche beide Folgen.")
        case "musik-3-praxis-v1":
            reihe([60, 64, 67], 0, 0.4)
            reihe([67, 64, 60], 1.48, 0.4)
            reihe([60, 64, 67], 2.96, 0.4)
            return stück("Tief, mittel, hoch. Hoch, mittel, tief. Tief, mittel, hoch.", "Höre die Dreiergruppen.")
        case "musik-4-praxis-v1":
            reihe([65, 65, 0, 65], 0, 0.57, .holz)
            reihe([65, 65, 65, 65], 2.85, 0.57, .holz)
            reihe([65, 65], 5.7, 0.57, .holz)
            reihe([65, 65], 6.84, 0.285, .holz)
            ton(65, 7.41, 0.57, .holz)
            return stück("Dritter Schlag zuerst still, dann einmal, dann zweimal kurz. Die vier Schläge dauern gleich lang.",
                         "Spiele mit der Lücke im ersten Takt.")
        case "musik-5-praxis-v1":
            for start in [0.0, 2.8, 5.6] { reihe([60, 67, 60], start, 0.34) }
            reihe([63, 63, 63], 1.4, 0.34, .holz)
            reihe([72, 69, 65], 4.2, 0.34, .glocke)
            return stück("Tief, hoch, tief. Dreimal gleich. Tief, hoch, tief. Drei abwärts. Tief, hoch, tief.",
                         "Finde die gleichen Teile.")
        case "musik-6-praxis-v1":
            let motiv = [60, 64, 67, 62, 60]
            reihe(motiv, 0, 0.44, .flöte)
            reihe(motiv, 2.85, 0.44, .saite)
            return stück("Beide Male C, E, G, D, C im gleichen Puls. Zuerst gehalten, dann gezupft.",
                         "Was ändert sich beim zweiten Hören?")
        case "musik-1-paar-v2":
            reihe([67, 67, 0, 67, 67, 0, 67, 67], 0, 0.51, .holz)
            return stück("Ton · Ton · still · Ton, dann Ton · still · Ton · Ton",
                         "Zähle zweimal bis vier. Zeige bei der Pause deine offene Hand.")
        case "musik-5-begriffe-v2":
            let melodie = [60, 64, 67, 64]
            reihe(melodie, 0, 0.48, .flöte, 0.42)
            for (i, note) in melodie.enumerated() {
                ton(note, 2.4 + Double(i) * 0.48, 0.48, .flöte, 0.15 + Double(i) * 0.19)
            }
            return stück("Vier gleich starke Töne. Dieselbe Melodie im gleichen Tempo, leise bis kräftig.",
                         "Zeichne für jeden Ton einen Punkt. Wie verändern sich Grösse und Abstand?")
        case "musik-6-tempozahl-v2":
            for (start, puls) in [(0.0, 0.64), (3.2, 0.32)] {
                reihe([69, 67], start, puls)
                ton(64, start + 2 * puls, 2 * puls)
            }
            return stück("Ein Schlag, ein Schlag, zwei Schläge. Dann dieselbe Figur im doppelten Tempo.",
                         "Tippe unter jeder Gruppe den Puls. Wie viele Schläge dauert ihr letzter Ton?")
        case "musik-6-aufnahme-v2":
            for start in [0.0, 3.0] {
                ton(62, start, 0.6)
                ton(65, start + 0.6, start == 0 ? 0.6 : 0.2)
                reihe([69, 67], start + 1.2, 0.6)
            }
            return stück("Vier verbundene Töne. Drei Sekunden nach dem ersten Ton beginnt die Folge erneut, diesmal mit einer Lücke nach Ton zwei.",
                         "Achte in beiden Gruppen auf den Übergang vom zweiten zum dritten Ton.")
        case "sport-5-rhythmus-v2":
            for i in 0..<8 {
                ton(51, Double(i) * 0.52, 0.35, .trommel, i == 0 || i == 6 ? 0.74 : 0.21)
            }
            return stück("Stark · leicht · leicht · leicht, dann leicht · leicht · stark · leicht",
                         "Zeige für jeden kräftigen Schlag eine grosse Bewegung im Raster.")
        case "musik-1-klang-v1":
            ton(76, 0, 2.8, .glocke)
            return stück("Kling … immer leiser … still", "Zeige mit der Hand, wie der Klang kleiner wird.")
        case "musik-1-pause-v1":
            reihe([67, 0, 67, 67, 67, 0, 67, 67], 0, 0.55, .holz)
            return stück("Ton · still · Ton · Ton, dann noch einmal", "Zähle bis vier. Zähle in der Lücke im Kopf weiter.")
        case "musik-1-paar-v1":
            ton(64, 0, 0.3)
            ton(69, 0.4, 0.9)
            ton(67, 1.4, 0.3)
            ton(60, 1.8, 1)
            return stück("ti · taaa · ti · tuuu", "Tippe einmal für jeden neuen Ton.")
        case "musik-1-vertiefung-klangspur-v1":
            ton(72, 0, 1)
            reihe([72, 72], 1.15, 0.32)
            ton(72, 1.9, 1)
            return stück("lang · kurz · kurz · lang", "Male für jeden Ton einen Strich in die Luft. Wie lang wird er?")
        case "musik-1-vertiefung-berg-v2":
            reihe([60, 64, 67, 64, 60], 0, 0.51, .saite)
            return stück("tief · Mitte · hoch · Mitte · tief", "Fahre mit dem Finger auf den Berg und wieder hinab.")
        case "musik-1-vertiefung-regen-v2":
            reihe([74, 79, 76], 0, 0.75, .holz)
            reihe([74, 79, 76, 72, 79, 74, 76, 72, 74, 79], 2.25, 0.16, .holz)
            return stück("Einzelne Tropfen, dann ein dichter Schauer", "Zeige mit den Fingern, wann viele Tropfen fallen.")
        case "musik-2-tempo-v1":
            var zeit = 0.0
            for abstand in [0.75, 0.69, 0.6, 0.52, 0.44, 0.36, 0.29, 0.24, 0.22, 0.22] {
                ton(54, zeit, 0.21, .trommel)
                zeit += abstand
            }
            return stück("Die Schläge rücken immer näher zusammen.", "Denke dir einen Zug, der losfährt. Tippe im Tempo der Räder.")
        case "musik-2-saite-v1":
            ton(55, 0, 1.45, .saite)
            ton(62, 1.55, 1.45, .saite)
            return stück("Zupf und Nachklang · Zupf und Nachklang", "Stell dir vor, wann der Finger die Saite loslässt.")
        case "musik-2-echo-v1":
            for (start, pegel) in [(0.0, 0.65), (1.9, 0.32)] {
                reihe([69, 72], start, 0.36, .flöte, pegel)
                ton(67, start + 0.72, 0.72, .flöte, pegel)
            }
            return stück("ti · ti · taaa, dann leiser ti · ti · taaa", "Vergleiche beim Echo die Längen der Töne mit dem Ruf.")
        case "musik-2-vertiefung-schritte-v2":
            reihe([50, 50, 50, 50], 0, 0.43, .trommel)
            reihe([50, 50, 50, 50], 1.72, 0.72, .trommel)
            return stück("Vier rasche Schritte, dann vier langsame", "Lass einen Finger mit der Trommel spazieren.")
        case "musik-2-vertiefung-punkte-v2":
            for (i, pegel) in [0.24, 0.7, 0.7, 0.24].enumerated() {
                ton(67, Double(i) * 0.6, 0.48, .saite, pegel)
            }
            return stück("leise · kräftig · kräftig · leise", "Zeige kleine Töne mit einem Punkt und kräftige mit einem Stern.")
        case "musik-2-vertiefung-rassel-v1":
            ton(48, 0, 0.55, .trommel)
            ton(48, 0.7, 0.55, .trommel)
            ton(72, 1.45, 1.8, .glocke)
            return stück("Zweimal dumpfes Bumm, dann ein helles Kling", "Denke an Trommel und Glocke. Was kommt jeweils ins Schwingen?")
        case "musik-3-melodie-v1":
            reihe([64, 69, 69, 62, 67], 0, 0.46)
            return stück("Start · höher · gleich · tiefer · höher", "Zeichne mit einem Finger die Linie der fünf Töne.")
        case "musik-3-lautstaerke-v1":
            ton(65, 0, 2.8, .flöte, 0.13, bis: 0.72)
            return stück("Ein Ton bleibt gleich hoch und wird kräftiger.", "Zeige die Tonhöhe mit einer Hand und die Lautstärke mit der anderen.")
        case "musik-3-form-v1":
            reihe([67, 69, 64], 0, 0.33)
            reihe([60, 62, 60], 1.25, 0.33, .saite)
            reihe([60, 62, 60], 2.5, 0.33, .saite)
            reihe([67, 69, 64], 3.75, 0.33)
            return stück("Flöte · Saite · Saite · Flöte", "Nenne den ersten Teil A und den zweiten B. Wie geht es weiter?")
        case "musik-3-vertiefung-antwort-v1":
            reihe([65, 67, 69, 67], 0, 0.43)
            reihe([65, 63, 61, 63], 2, 0.43)
            return stück("Hinauf, hinauf, hinab. Dann hinab, hinab, hinauf.", "Folge dem Ruf mit dem Finger. Wo geht die Antwort andersherum?")
        case "musik-3-vertiefung-begleitung-v1":
            for (start, pegel) in [(0.0, 0.67), (2.3, 0.16)] {
                reihe([67, 72, 69, 67], start, 0.5, .flöte, 0.39)
                reihe([60, 55, 60, 55, 53, 57, 55, 59], start, 0.25, .saite, pegel)
            }
            return stück("Die hohe Melodie bleibt gleich. Die tiefen Saiten werden im zweiten Teil leiser.", "Wann kannst du der hohen Stimme leichter folgen?")
        case "musik-3-vertiefung-ruf-v1":
            reihe([60, 64, 65], 0, 0.35, .saite)
            reihe([72, 67, 72], 1.15, 0.35)
            reihe([65, 62, 64], 2.3, 0.35, .saite)
            reihe([72, 67, 72], 3.45, 0.35)
            return stück("Strophe · hoher Ruf · neue Strophe · gleicher Ruf", "Hebe einen Finger, wenn der vertraute Ruf zurückkommt.")
        case "musik-4-puls-v1":
            reihe([50, 50, 50, 50, 50, 50, 50, 50], 0, 0.52, .trommel, 0.35)
            for start in [0.0, 2.08] {
                ton(67, start, 1.04)
                reihe([69, 64], start + 1.04, 0.52)
            }
            return stück("Vier Schläge unter lang · kurz · kurz. Dann nochmals.", "Zähle die Schläge der Trommel unter dem langen Ton.")
        case "musik-4-kanon-v1":
            let thema = [60, 64, 67, 72, 64, 60, 67, 64]
            reihe(thema, 0, 0.45, .flöte, 0.46)
            reihe(thema, 1.8, 0.45, .saite, 0.57)
            return stück("Die Flöte beginnt. Nach vier Schlägen setzt die Saite mit derselben Melodie ein.", "Verfolge zuerst die Flöte, dann den zweiten Einsatz.")
        case "musik-4-rhythmus-v1":
            for (start, kurz) in [(0.0, 0.32), (1.7, 0.54)] {
                ton(67, start, 2 * kurz)
                reihe([64, 62], start + 2 * kurz, kurz)
            }
            return stück("lang · kurz · kurz, dann dieselbe Folge langsamer", "Sprich beide Male «taa ti ti» mit. Wie viele kurze Töne passen auf den langen?")
        case "musik-4-vertiefung-takt-v1":
            for i in 0..<9 {
                ton(52, Double(i) * 0.48, 0.36, .trommel, i % 3 == 0 ? 0.78 : 0.27)
            }
            return stück("Dreimal stark · leicht · leicht", "Zähle bei jedem kräftigen Schlag wieder ab eins.")
        case "musik-4-vertiefung-zeichen-v1":
            reihe([69, 69, 64, 67, 67, 60], 0, 0.5, .saite)
            return stück("hoch · hoch · tief · Mitte · Mitte · ganz tief", "Setze in Gedanken für jeden Ton einen Punkt. Welche liegen gleich hoch?")
        case "musik-4-vertiefung-wald-v1":
            for (i, pegel) in [0.75, 0.62, 0.5, 0.38, 0.27, 0.2, 0.13].enumerated() {
                ton(58, Double(i) * 0.51, 0.3, .holz, pegel)
            }
            return stück("Gleiche Abstände, immer leisere Schritte", "Wohin geht die Figur im Hörspiel wohl? Achte auf die Lautstärke.")
        case "musik-5-werte-v1":
            reihe([64, 64], 0, 0.64, .saite)
            reihe([64, 64, 64, 64], 1.28, 0.32, .saite)
            reihe([48, 48, 48, 48], 0, 0.64, .trommel, 0.37)
            return stück("Viertel · Viertel · zwei Achtel · zwei Achtel", "Tippe den tiefen Puls und zähle die Saitentöne pro Schlag.")
        case "musik-5-gruppe-v1":
            for i in 0..<12 {
                ton(64, Double(i) * 0.38, 0.3, .holz, i % 4 == 0 ? 0.8 : 0.29)
            }
            return stück("Dreimal kräftig · leicht · leicht · leicht", "Auf welchen Plätzen liegen die Akzente, wenn du bis zwölf zählst?")
        case "musik-5-begriffe-v1":
            ton(60, 0, 2.1, .flöte, 0.13, bis: 0.72)
            ton(60, 2.1, 2.1, .flöte, 0.72, bis: 0.13)
            return stück("Ein Ton wird lauter, der nächste wieder leiser.", "Welche Hälfte passt zu Crescendo, welche zu Decrescendo?")
        case "musik-5-vertiefung-dynamik-v1":
            for i in 0..<8 {
                ton(57, Double(i) * 0.52, 0.46, .saite, 0.14 + Double(i) * 0.09)
            }
            return stück("Acht gleichmässige Schläge mit wachsender Lautstärke", "Halte den Puls mit kleinen Bewegungen. Bleiben die Abstände gleich?")
        case "musik-5-vertiefung-noten-v1":
            ton(62, 0, 1.2)
            reihe([62, 62], 1.5, 0.6)
            reihe([62, 62, 62, 62], 3, 0.3)
            return stück("Eine Halbe, zwei Viertel, vier Achtel. Jede Gruppe ist gleich lang.", "Zähle bei jeder Gruppe zwei gleich lange Schläge mit.")
        case "musik-5-vertiefung-rondo-v1":
            for start in [0.0, 2.4, 4.8] {
                reihe([67, 72, 69, 67], start, 0.27)
            }
            reihe([55, 60, 64], 1.2, 0.36, .saite)
            reihe([76, 72], 3.6, 0.54, .glocke)
            return stück("Ruf · Saiten · Ruf · Glocken · Ruf", "Gib jedem neuen Teil einen Buchstaben. Wo taucht A wieder auf?")
        case "musik-6-tempozahl-v1":
            reihe([60, 60, 60, 60], 0, 1, .holz)
            reihe([60, 60, 60, 60], 4, 0.5, .holz)
            return stück("Vier Schläge bei Tempo 60, dann vier bei Tempo 120", "Vergleiche den Abstand zwischen zwei Schlägen in beiden Gruppen.")
        case "musik-6-aufnahme-v1":
            for start in [0.0, 2.1] {
                reihe([65, 69, 67, 60, 64], start, 0.36, .saite)
            }
            return stück("Zweimal dieselben fünf gezupften Töne", "Was erkennst du am Klang und was müsstest du über die Entstehung nachlesen?")
        case "musik-6-variation-v1":
            reihe([62, 69, 65], 0, 0.6)
            ton(62, 2.2, 0.3)
            ton(69, 2.5, 0.9)
            ton(65, 3.4, 0.6)
            return stück("Drei gleich lange Töne. Dann kurz · lang · mittel bei denselben Höhen.", "Vergleiche den Rhythmus und die Gesamtdauer beider Fassungen.")
        case "musik-6-vertiefung-puls-v1":
            for (start, zeit) in [(0.0, 0.64), (3.0, 0.32)] {
                ton(69, start, zeit)
                ton(64, start + 2 * zeit, 2 * zeit)
            }
            return stück("kurz · Pause · lang, dann alles im doppelten Tempo", "Achte auf die Lücke. Wie verändert sich ihre Dauer?")
        case "musik-6-vertiefung-vergleich-v1":
            for start in [0.0, 2.5] {
                reihe([60, 64, 67, 72], start, 0.56, .flöte, 0.43)
            }
            reihe([60, 64, 67, 72], 0, 0.56, .saite, 0.5)
            reihe([72, 67, 64, 60], 2.5, 0.56, .saite, 0.5)
            return stück("Erst steigen beide Stimmen gemeinsam. Dann steigt eine, die andere fällt.", "Zeige mit je einem Finger den Verlauf einer Stimme.")
        case "musik-6-vertiefung-muster-v1":
            for start in [0.0, 1.8, 3.6] {
                ton(67, start, 0.36)
                ton(64, start + 0.36, 0.72)
                ton(60, start + 1.08, 0.36)
                ton(62, start + 1.44, 0.36)
            }
            return stück("Dreimal ohne Lücke kurz · lang · kurz · kurz", "Zähle die kurzen Töne zwischen zwei langen über die Grenze hinweg.")
        default:
            return nil
        }
    }

    /// Ein gemeinsames Monosignal mit Reserve für überlappende Stimmen.
    public var wav: Data {
        let rate = 16_000
        let ende = töne.map { $0.start + $0.dauer }.max() ?? 0
        var signal = [Double](repeating: 0, count: Int((ende + 0.15) * Double(rate)))
        for ton in töne {
            let start = Int(((ton.start + 0.05) * Double(rate)).rounded())
            let länge = Int((ton.dauer * Double(rate)).rounded())
            let frequenz = 440 * pow(2.0, Double(ton.note - 69) / 12)
            let winkel = 2 * Double.pi * frequenz
            for i in 0..<länge {
                let t = Double(i) / Double(rate)
                let phase = winkel * t
                let klang: Double
                switch ton.farbe {
                case .flöte:
                    klang = 0.86 * sin(phase) + 0.14 * sin(2 * phase)
                case .saite:
                    let oberton = 0.25 * sin(2 * phase) + 0.15 * sin(3 * phase)
                    klang = exp(-2.6 * t) * (0.6 * sin(phase) + exp(-5 * t) * oberton)
                case .glocke:
                    let schimmer = 0.25 * sin(2.01 * phase) + 0.15 * sin(3.17 * phase)
                    klang = 0.6 * exp(-1.6 * t) * sin(phase) + exp(-3 * t) * schimmer
                case .holz:
                    klang = exp(-22 * t) * (0.74 * sin(phase) + 0.26 * sin(2.76 * phase))
                case .trommel:
                    let schlag = phase + 3.0 * (1 - exp(-50 * t))
                    klang = exp(-13 * t) * (0.7 * sin(schlag) + 0.3 * sin(1.59 * schlag))
                }
                // Sanfte Ränder verhindern Knackser auch bei direkt folgenden Tönen.
                let rand = min(1, t / 0.008, Double(länge - i - 1) / (0.022 * Double(rate)))
                let pegel = ton.pegel + (ton.ziel - ton.pegel) * t / ton.dauer
                signal[start + i] += klang * pegel * rand
            }
        }

        var daten = Data(capacity: 44 + signal.count * 2)
        func schreiben<T: FixedWidthInteger>(_ wert: T) {
            withUnsafeBytes(of: wert.littleEndian) { daten.append(contentsOf: $0) }
        }
        let bytes = UInt32(signal.count * 2)
        daten.append(contentsOf: "RIFF".utf8)
        schreiben(36 + bytes)
        daten.append(contentsOf: "WAVEfmt ".utf8)
        schreiben(UInt32(16))
        schreiben(UInt16(1)) // PCM
        schreiben(UInt16(1)) // Mono
        schreiben(UInt32(rate))
        schreiben(UInt32(rate * 2))
        schreiben(UInt16(2))
        schreiben(UInt16(16))
        daten.append(contentsOf: "data".utf8)
        schreiben(bytes)
        let pcm = signal.map { Int16(clamping: Int(($0 * 16_000).rounded())).littleEndian }
        pcm.withUnsafeBytes { daten.append(contentsOf: $0) }
        return daten
    }
}
