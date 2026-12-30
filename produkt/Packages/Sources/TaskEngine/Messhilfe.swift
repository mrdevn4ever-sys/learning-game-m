import Foundation

/// Rechnet mit Rappen, Minuten oder ganzen Millimetern, Milligramm und Millilitern.
/// Angenommen wird ein Rechentag von 24 Stunden ohne Zeitumstellung.
/// Eine Prüfung betrifft nur den gerade eingegebenen Wert.
public struct Messhilfe: Sendable, Equatable {
    public enum Art: String, CaseIterable, Sendable {
        case dauer, ankunft, zusammen, wechsel, laenge, gewicht, inhalt

        public var titel: String {
            switch self {
            case .dauer: "Wie lange?"
            case .ankunft: "Wann komme ich an?"
            case .zusammen: "Zwei Preise zusammenzählen"
            case .wechsel: "Rückgeld oder Fehlbetrag"
            case .laenge: "Längen umrechnen"
            case .gewicht: "Gewichte umrechnen"
            case .inhalt: "Füllmengen umrechnen"
            }
        }

        public var einheiten: [Einheit] {
            switch self {
            case .laenge: [.km, .m, .dm, .cm, .mm]
            case .gewicht: [.t, .kg, .g, .mg]
            case .inhalt: [.l, .dl, .cl, .ml]
            default: []
            }
        }
    }

    public enum Einheit: String, CaseIterable, Sendable {
        case km, m, dm, cm, mm, t, kg, g, mg, l, dl, cl, ml

        public var name: String {
            switch self {
            case .km: "Kilometer"
            case .m: "Meter"
            case .dm: "Dezimeter"
            case .cm: "Zentimeter"
            case .mm: "Millimeter"
            case .t: "Tonne"
            case .kg: "Kilogramm"
            case .g: "Gramm"
            case .mg: "Milligramm"
            case .l: "Liter"
            case .dl: "Deziliter"
            case .cl: "Zentiliter"
            case .ml: "Milliliter"
            }
        }

        fileprivate var grösse: Int {
            switch self {
            case .mm, .mg, .ml: 1
            case .cm, .cl: 10
            case .dm, .dl: 100
            case .m, .g, .l: 1_000
            case .km, .kg: 1_000_000
            case .t: 1_000_000_000
            }
        }

        fileprivate var familie: Art {
            switch self {
            case .km, .m, .dm, .cm, .mm: .laenge
            case .t, .kg, .g, .mg: .gewicht
            case .l, .dl, .cl, .ml: .inhalt
            }
        }

        /// Bei den Kurzzeichen kann ein Grossbuchstabe den Zahlenwert
        /// verändern. Für Liter sind sowohl l als auch L gebräuchlich.
        fileprivate func bezeichnetDurch(_ wort: String) -> Bool {
            if wort == rawValue { return true }
            if familie == .inhalt && wort == String(rawValue.dropLast()) + "L" { return true }
            let lang = wort.lowercased()
            return lang == name.lowercased() || (self == .t && lang == "tonnen")
        }

        fileprivate func zeigen(_ wert: Int) -> String {
            let ganz = Messhilfe.zahl(wert / grösse)
            let rest = wert % grösse
            guard rest != 0 else { return ganz }
            var stellen = String(String(grösse + rest).dropFirst())
            while stellen.last == "0" { stellen.removeLast() }
            return ganz + "," + stellen
        }
    }

    public enum Fehler: Error, Sendable, Equatable {
        case zeit(String), betrag(String), dauer, tag, reihenfolge, einheit, mass(String)

        public var hilfe: String {
            switch self {
            case .zeit(let feld):
                "\(feld) als Uhrzeit von 00:00 bis 23:59 eingeben. Nach 59 Minuten beginnt eine neue Stunde."
            case .betrag(let feld):
                "\(feld) in Franken bis 99'999.99 eingeben. Zum Beispiel 3.50 oder 3 Fr. 50 Rp."
            case .dauer:
                "Die Fahrt darf bis 1'440 Minuten dauern. Für eine Stunde und 15 Minuten schreibst du 75 oder 1 h 15 min."
            case .tag:
                "Liegen beide Uhrzeiten am selben Tag oder endet die Aufgabe erst am nächsten Tag?"
            case .reihenfolge:
                "Am selben Tag kann das Ende nicht vor dem Start liegen. Prüfe die Zeiten oder wähle den nächsten Tag."
            case .einheit:
                "Wähle zwei verschiedene Einheiten für dieselbe Art von Grösse."
            case .mass(let klein):
                "Schreibe nur den Wert in der gewählten Einheit. Höchstens sechs Stellen vor dem Komma. Die Menge muss in ganzen \(klein) messbar sein."
            }
        }
    }

    public struct Eingabe: Sendable, Equatable {
        public let art: Art
        public var eins = ""
        public var zwei = ""
        public var morgen: Bool?
        public var von: Einheit
        public var nach: Einheit

        public init(_ art: Art) {
            self.art = art
            switch art {
            case .gewicht: (von, nach) = (.kg, .g)
            case .inhalt: (von, nach) = (.l, .dl)
            default: (von, nach) = (.m, .cm)
            }
        }

        public func aufgabe() throws -> Messhilfe {
            switch art {
            case .dauer, .ankunft:
                guard let start = Matheatelier.Format.uhrzeit.lesen(eins) else { throw Fehler.zeit("Start") }
                let ende: Int
                if art == .dauer {
                    guard let zeit = Matheatelier.Format.uhrzeit.lesen(zwei) else { throw Fehler.zeit("Ende") }
                    guard let morgen else { throw Fehler.tag }
                    ende = zeit + (morgen ? 1_440 : 0)
                    guard ende >= start else { throw Fehler.reihenfolge }
                } else {
                    guard let minuten = Messhilfe.minuten(zwei), minuten <= 1_440 else { throw Fehler.dauer }
                    ende = start + minuten
                }
                return Messhilfe(zeit: start, bis: ende, art: art)
            case .zusammen, .wechsel:
                let geld = Matheatelier.Format.hundertstel("Franken")
                guard let a = geld.lesen(eins), a <= 9_999_999 else {
                    throw Fehler.betrag(art == .wechsel ? "Preis" : "Ersten Preis")
                }
                guard let b = geld.lesen(zwei), b <= 9_999_999 else {
                    throw Fehler.betrag(art == .wechsel ? "Gegebenen Betrag" : "Zweiten Preis")
                }
                return Messhilfe(preis: a, zweitwert: b, art: art)
            case .laenge, .gewicht, .inhalt:
                guard von != nach, von.familie == art, nach.familie == art else { throw Fehler.einheit }
                guard let (wert, einheit) = Messhilfe.menge(eins, einheit: von), einheit == von,
                      wert / von.grösse <= 999_999 else {
                    throw Fehler.mass(art == .laenge ? "Millimetern" : art == .gewicht ? "Milligramm" : "Millilitern")
                }
                return Messhilfe(wert: wert, von: von, nach: nach)
            }
        }

        /// Überträgt dieselbe Frage auf andere Werte oder die andere Richtung.
        /// Eine leere Eingabe erhält ein erstes Beispiel.
        public func andere() -> Self {
            var neu = Eingabe(art)
            switch art {
            case .dauer, .ankunft:
                if let vorher = Matheatelier.Format.uhrzeit.lesen(eins) {
                    let start = (vorher + 537) % 1_440
                    let minuten = 20 + start % 107
                    neu.eins = Messhilfe.uhr(start)
                    if art == .dauer {
                        neu.zwei = Messhilfe.uhr((start + minuten) % 1_440)
                        neu.morgen = start + minuten >= 1_440
                    } else {
                        neu.zwei = String(minuten)
                    }
                } else if art == .dauer {
                    neu.eins = "23:45"; neu.zwei = "00:20"; neu.morgen = true
                } else {
                    neu.eins = "16:48"; neu.zwei = "37"
                }
            case .zusammen, .wechsel:
                let vorher = Matheatelier.Format.hundertstel("Franken").lesen(eins)
                let preis = vorher.map { (($0 / 5 + 87) % 390 + 10) * 5 } ?? 375
                neu.eins = Matheatelier.Format.hundertstel("Franken").zeigen(preis)
                neu.zwei = art == .wechsel ? "10" : "2.60"
            case .laenge, .gewicht, .inhalt:
                if von != nach && von.familie == art && nach.familie == art {
                    let drehen = (try? aufgabe()) != nil
                    neu.von = drehen ? nach : von
                    neu.nach = drehen ? von : nach
                }
                let schritte = Messhilfe.menge(eins, einheit: von).map { $0.0 / von.grösse } ?? 0
                let n = (schritte + 7) % 47 + 1
                neu.eins = neu.von.grösse < neu.nach.grösse ? String(n * 10 + 5) : "\(n),5"
            }
            return neu
        }
    }

    public enum Abgleich: Sendable, Equatable {
        case leer, format(String), andereEinheit(String), prüfen(String), passt(String)

        public var text: String {
            switch self {
            case .leer: "Trage zuerst einen Wert ein."
            case .format(let s), .andereEinheit(let s), .prüfen(let s), .passt(let s): s
            }
        }
        public var passend: Bool { if case .passt = self { true } else { false } }
    }

    public struct Schritt: Sendable, Equatable {
        /// Legt nur die verfügbaren Trennzeichen fest. Werte, Anzahl der
        /// Lösungsstellen und Vergleiche bleiben dem Schreibblatt unbekannt.
        public enum Schreibart: Sendable, Equatable { case ganz, geld, uhr, mass }

        public var schreibart: Schreibart {
            switch feld {
            case .rappen, .minuten, .tage: .ganz
            case .franken: .geld
            case .uhr: .uhr
            case .mass: .mass
            }
        }

        fileprivate enum Feld: Sendable, Equatable {
            case rappen, franken, minuten, uhr, tage, mass(Einheit, von: Einheit?)
        }

        public let frage, tipp, ansatz, lösung: String
        fileprivate let feld: Feld
        fileprivate let wert: Int
        fileprivate let verwechslung: Int?

        fileprivate init(_ frage: String, _ feld: Feld, _ wert: Int, _ tipp: String, _ ansatz: String,
                         _ lösung: String, verwechslung: Int? = nil) {
            self.frage = frage
            self.feld = feld
            self.wert = wert
            self.tipp = tipp
            self.ansatz = ansatz
            self.lösung = lösung
            self.verwechslung = verwechslung
        }

        public var einheit: String {
            switch feld {
            case .rappen: "Rappen"
            case .franken: "Franken"
            case .minuten: "Minuten"
            case .uhr: "Uhrzeit"
            case .tage: "Tageswechsel"
            case .mass(let e, _): e.name + " (\(e.rawValue))"
            }
        }

        /// Nur beim Umrechnen der Ausgangsmenge. Beide Werte sind ganze
        /// Millimeter, Milligramm oder Milliliter. Ein Zahlenverhältnis
        /// belegt keine bestimmte Rechenstrategie.
        private func masshinweis(_ n: Int, von: Einheit?, nach: Einheit) -> String {
            let allgemein = "Vergleiche die Einheiten. Für die gleiche Menge brauchst du mehr kleine Einheiten als grosse, ausser bei null."
            guard let von, wert > 0, n > 0, n != wert else { return allgemein }

            // Alle Einheitengrössen sind Zehnerpotenzen. Nur ein exakter
            // Faktor kommt infrage. Auch bei Tonnen keine grossen Produkte bilden.
            let (faktor, rest) = max(wert, n).quotientAndRemainder(dividingBy: min(wert, n))
            guard rest == 0 else { return allgemein }
            let zuKlein = n < wert
            if let passend = nach.familie.einheiten.first(where: { e in
                (zuKlein ? e.grösse / nach.grösse : nach.grösse / e.grösse) == faktor
            }) {
                let vergleich = passend == von ? "Die Zahl ist gleich geblieben." :
                    "Deine Zahl würde zur Einheit «\(passend.name)» passen."
                let richtung = zuKlein ? "kleiner" : "grösser"
                return "\(vergleich) Von \(passend.name) zu \(nach.name) wird die Einheit \(richtung). Brauchst du dann mehr oder weniger davon?"
            }
            // Etwa zwischen Kilogramm und Gramm gibt es in der Leiter
            // keine eigene Einheit für jede einzelne Zehnerstelle.
            if faktor == 10 {
                let lage = zuKlein ? "zu klein" : "zu gross"
                return "Die Zahl ist \(lage). Prüfe die Stelle des Kommas. Wie viele Nullen hat der Faktor bei jedem Schritt auf der Leiter?"
            }
            return allgemein
        }

        public func prüfen(_ eingabe: String) -> Abgleich {
            guard eingabe.utf8.count <= 64 else { return .format("Bitte gib nur einen kurzen Wert ein.") }
            let text = eingabe.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return .leer }
            let gelesen: Int
            let antwort: String
            let hinweis: String
            switch feld {
            case .rappen:
                let klein = text.lowercased()
                let zahl = Messhilfe.ohneEinheit(klein, ["rappen", "rp.", "rp"])
                guard let n = Messhilfe.ganz(zahl) else {
                    if (klein.contains("fr") || klein.contains("chf")),
                       let fr = Matheatelier.Format.hundertstel("Franken").lesen(text) {
                        let gleich = fr == wert ? "Der Geldbetrag stimmt. " : ""
                        return .andereEinheit(gleich + "Schreibe den Betrag jetzt ganz in Rappen.")
                    }
                    return .format("Hier sind ganze Rappen gefragt, zum Beispiel 125 Rp.")
                }
                gelesen = n
                antwort = Messhilfe.zahl(n) + " Rp."
                hinweis = "Ein Franken hat 100 Rappen. Prüfe zuerst die ganzen Franken, dann die restlichen Rappen."
            case .franken:
                guard let n = Matheatelier.Format.hundertstel("Franken").lesen(text) else {
                    return .format("Nutze Franken und Rappen, zum Beispiel 3.05 oder 3 Fr. 5 Rp.")
                }
                let klein = text.lowercased()
                if klein.contains("rp") || klein.contains("rappen"), !klein.contains("fr"), !klein.contains("chf") {
                    let gleich = n == wert ? "Der Geldbetrag stimmt. " : ""
                    return .andereEinheit(gleich + "Du hast Rappen angegeben. Wie schreibst du den Betrag in Franken?")
                }
                gelesen = n
                antwort = Messhilfe.geld(n)
                hinweis = "Vergleiche in ganzen Rappen. Zwei Stellen nach dem Punkt zeigen die Rappen."
            case .minuten:
                guard let n = Messhilfe.minuten(text) else {
                    return .format("Gib die Dauer in ganzen Minuten ein. Eine Stunde hat 60 Minuten.")
                }
                gelesen = n
                antwort = Messhilfe.zahl(n) + " min"
                hinweis = "Prüfe die Stunden und Minuten getrennt. Ein Sprung von einer vollen Stunde zur nächsten dauert 60 Minuten."
            case .uhr:
                guard let n = Matheatelier.Format.uhrzeit.lesen(text) else {
                    return .format("Schreibe eine Uhrzeit von 00:00 bis 23:59. Nach Minute 59 wechselt die Stunde.")
                }
                gelesen = n
                antwort = Messhilfe.uhr(n) + " Uhr"
                hinweis = "Nach 23:59 kommt 00:00. Teile die Minuten seit Mitternacht durch 60. Der Rest steht rechts vom Doppelpunkt."
            case .tage:
                guard let tage = Messhilfe.ganz(text), tage <= 1 else {
                    return .format("0 heisst am selben Tag, 1 am nächsten Tag.")
                }
                gelesen = tage
                antwort = gelesen == 1 ? "Am nächsten Tag" : "Am selben Tag"
                hinweis = "Ein ganzer Tag hat 24 mal 60 Minuten. Prüfe, ob die Fahrt über Mitternacht führt."
            case .mass(let e, let von):
                guard let (n, geschrieben) = Messhilfe.menge(text, einheit: e) else {
                    return .format("Schreibe den Wert in \(e.rawValue). Prüfe die Gross- und Kleinschreibung der Einheit und die Nachkommastellen.")
                }
                if geschrieben != e {
                    let gleich = n == wert ? "Die Menge stimmt. " : ""
                    return .andereEinheit(gleich + "Du hast \(geschrieben.rawValue) angegeben. Wie schreibst du die Menge in \(e.rawValue)?")
                }
                gelesen = n
                antwort = e.zeigen(n) + " " + e.rawValue
                hinweis = masshinweis(n, von: von, nach: e)
            }
            if gelesen == wert { return .passt("\(antwort) passt zu diesem Schritt.") }
            if gelesen == verwechslung {
                switch feld {
                case .rappen: return .prüfen("Deine Zahl passt zu 60 Rappen je Franken. Prüfe mit einem Franken. Zu ihm gehören 100 Rappen.")
                case .minuten: return .prüfen("Deine Zahl passt zu einem Sprung von 100 je Stunde. Zeige auf der Uhr, wie viele Minuten eine Stunde hat.")
                default: break
                }
            }
            return .prüfen(hinweis)
        }
    }

    public let art: Art
    public let frage: String
    public let schritte: [Schritt]
    public let bild: [String]
    public let regel: String

    /// Der reine Abstand zweier Preise sagt noch nicht, wer wem Geld gibt.
    /// Dieselbe Uhrzeit kann heute oder morgen liegen. Erst beide Antworten
    /// zusammen schliessen die jeweilige Sachaufgabe ab.
    public struct Deutung: Sendable, Equatable {
        public enum Wahl: String, CaseIterable, Sendable {
            case zurück, fehlt, genau, heute, morgen

            public var text: String {
                switch self {
                case .zurück: "Ich bekomme Geld zurück."
                case .fehlt: "Ich muss noch etwas bezahlen."
                case .genau: "Ich habe genau bezahlt."
                case .heute: "Ich komme am selben Tag an."
                case .morgen: "Ich komme am nächsten Tag an."
                }
            }
        }

        public let frage: String
        public let auswahl: [Wahl]
        fileprivate let richtig: Wahl
        fileprivate let vergleich: String

        public func prüfen(_ antwort: Wahl?) -> Abgleich {
            guard let antwort, auswahl.contains(antwort) else {
                return .prüfen("Die Zahl passt. " + frage + " Wähle einen Satz aus.")
            }
            if antwort == richtig {
                return .passt("Zahl und Satz passen zusammen. " + vergleich + " " + antwort.text)
            }
            switch antwort {
            case .heute, .morgen:
                return .prüfen("Die Uhrzeit passt. Prüfe noch den Tag. Rechne aus, wie viele Minuten bis zur nächsten Mitternacht fehlen. Wenn die Fahrt genau so lange oder länger dauert, erreichst du den nächsten Tag.")
            case .genau:
                return .prüfen("Der Unterschied stimmt. Wäre genau bezahlt, müsste der Unterschied null sein. Vergleiche die beiden Beträge.")
            case .zurück:
                return .prüfen("Der Unterschied stimmt. Geld gibt es nur zurück, wenn du mehr gibst, als die Ware kostet. Vergleiche deinen Betrag mit dem Preis.")
            case .fehlt:
                return .prüfen("Der Unterschied stimmt. Etwas fehlt nur dann, wenn der Preis höher ist als dein Betrag. Lege für beides gleich viele Rappen zur Seite. Wo bleiben Rappen übrig?")
            }
        }
    }

    public let deutung: Deutung?

    public func abschliessen(_ text: String, mit wahl: Deutung.Wahl?) -> Abgleich {
        guard let letzter = schritte.last else { return .leer }
        let zahl = letzter.prüfen(text)
        guard zahl.passend, let deutung else { return zahl }
        return deutung.prüfen(wahl)
    }

    private init(preis a: Int, zweitwert b: Int, art: Art) {
        self.art = art
        let links = Self.geld(a), rechts = Self.geld(b)
        let plus = art == .zusammen
        let ziel = plus ? a + b : abs(a - b)
        let verhältnis = a == b ? "gleich hoch wie" : (b > a ? "höher als" : "tiefer als")
        deutung = plus ? nil : Deutung(frage: "Was bedeutet der Unterschied an der Kasse?",
            auswahl: [.zurück, .fehlt, .genau], richtig: a == b ? .genau : (b > a ? .zurück : .fehlt),
            vergleich: "Dein Betrag von \(rechts) ist \(verhältnis) der Preis von \(links).")
        frage = plus ? "Wie viel kosten \(links) und \(rechts) zusammen?" :
            "Der Preis ist \(links). Du gibst \(rechts). Wie viel bekommst du zurück oder wie viel fehlt?"
        regel = "Ein Franken besteht aus 100 Rappen. Der Punkt trennt die Franken von den Rappen."
        bild = ["1 Fr.", "2 × 50 Rp.", "5 × 20 Rp.", "10 × 10 Rp."]
        func umtausch(_ n: Int, _ text: String) -> Schritt {
            let fr = n / 100, rp = n % 100
            return Schritt("Wie viele Rappen sind \(text)?", .rappen, n,
                           "Stell dir jeden Franken als Rolle mit 100 Rappen vor.",
                           "Du hast \(fr) ganze Franken und \(rp) einzelne Rappen.",
                           "\(fr) × 100 + \(rp) = \(Self.zahl(n)) Rappen.",
                           verwechslung: fr * 60 + rp)
        }
        let rechnung = plus ? "\(Self.zahl(a)) + \(Self.zahl(b))" : "\(Self.zahl(max(a,b))) − \(Self.zahl(min(a,b)))"
        let ergebnis = plus ? "Der Gesamtpreis beträgt" :
            a == b ? "Genau bezahlt. Der Unterschied beträgt" : a > b ? "Es fehlen" : "Zurück gibt es"
        schritte = [
            umtausch(a, links), umtausch(b, rechts),
            Schritt(plus ? "Wie hoch ist der Gesamtpreis in Rappen?" : "Wie gross ist der Unterschied in Rappen?", .rappen, ziel,
                    plus ? "Lege beide Mengen zusammen." : "Vergleiche Preis und gegebenen Betrag. Nimm vom grösseren Betrag den kleineren weg.",
                    "Rechne \(rechnung).",
                    "\(rechnung) = \(Self.zahl(ziel)) Rappen."),
            Schritt(plus ? "Wie viel kosten beide Dinge zusammen in Franken?" : "Wie gross ist der Unterschied in Franken?", .franken, ziel,
                    "Tausche je 100 Rappen in einen Franken um.",
                    "Bilde aus deinem Ergebnis in Rappen volle Hunderter. Was bleibt für die beiden Stellen nach dem Punkt?",
                    "\(ergebnis) \(Self.geld(ziel)).")
        ]
    }

    private init(zeit start: Int, bis ende: Int, art: Art) {
        self.art = art
        let von = Self.uhr(start), bis = Self.uhr(ende % 1_440)
        let dauer = ende - start, wechsel = ende / 1_440
        let tag = wechsel == 1 ? "am nächsten Tag" : "am selben Tag"
        let reise = art == .ankunft
        let abstand = 1_440 - start
        let vergleich = dauer == abstand ? "genau so lange wie" : (dauer < abstand ? "kürzer als" : "länger als")
        deutung = reise ? Deutung(frage: "An welchem Tag kommst du an?",
            auswahl: [.heute, .morgen], richtig: wechsel == 1 ? .morgen : .heute,
            vergleich: "Bis Mitternacht sind es \(abstand) Minuten. Die Fahrt dauert \(vergleich) die Zeit bis Mitternacht.") : nil
        frage = reise ? "Du startest um \(von) Uhr. Wann kommst du nach \(dauer) Minuten an?" :
            "Start um \(von) Uhr. Ende \(tag) um \(bis) Uhr. Wie viele Minuten vergehen?"
        regel = "Eine Stunde hat 60 Minuten. Hier rechnen wir mit 24 Stunden pro Tag ohne Zeitumstellung."
        let volleStunde = (start / 60 + 1) * 60
        var strahl = ["\(von) Uhr"]
        if volleStunde < ende {
            let zwischenzeit = Self.uhr(volleStunde % 1_440)
            strahl.append("Bis \(zwischenzeit) Uhr sind es \(volleStunde - start) Minuten.")
            if volleStunde < 1_440 {
                if reise {
                    strahl.append("Vom Start bis Mitternacht sind es \(abstand) Minuten.")
                } else if wechsel == 1 {
                    strahl.append("Mitternacht um 00:00 Uhr")
                }
            }
        }
        strahl.append(reise ? "Ankunft nach insgesamt \(dauer) Minuten?" : "\(bis) Uhr \(tag)")
        bild = strahl
        let anfang = Schritt("Wie viele Minuten nach Mitternacht startest du?", .minuten, start,
                              "Zähle erst die vollen Stunden und dann die Minuten.",
                              "Jede der \(start / 60) ganzen Stunden dauert 60 Minuten.",
                              "\(start / 60) × 60 + \(start % 60) = \(start) Minuten.",
                              verwechslung: start / 60 * 100 + start % 60)
        if reise {
            let rest = ende % 1_440
            schritte = [
                anfang,
                Schritt("Wie viele Minuten sind von der ersten Mitternacht bis zur Ankunft vergangen?", .minuten, ende,
                        "Zum Startwert kommt die Dauer dazu.", "Zähle \(dauer) zu \(start) hinzu.",
                        "\(start) + \(dauer) = \(ende) Minuten."),
                Schritt("Wie oft erreichst du unterwegs eine neue Mitternacht?", .tage, wechsel,
                        "Eine Ankunft genau um Mitternacht zählt schon zum neuen Tag.",
                        "Vergleiche \(ende) Minuten mit einem ganzen Tag von 1'440 Minuten.",
                        "Du kommst \(tag) an."),
                Schritt("Um welche Uhrzeit kommst du an?", .uhr, rest,
                        "Bilde aus 60 Minuten immer eine Stunde.",
                        "Sind es seit dem Tagesbeginn mindestens 1'440 Minuten? Dann ziehe 1'440 ab. Teile die Minuten des Ankunftstags durch 60.",
                        "\(rest) Minuten sind \(rest / 60) Stunden und \(rest % 60) Minuten. Du kommst \(tag) um \(bis) Uhr an.")
            ]
        } else {
            let sprung = wechsel == 1 ? "1'440 + " : ""
            let endzeit = ende % 1_440
            schritte = [
                anfang,
                Schritt("Wie viele Minuten sind von der ersten Mitternacht bis zum Ende vergangen?", .minuten, ende,
                        wechsel == 1 ? "Zähle den ganzen ersten Tag mit." : "Zähle vom Tagesbeginn bis zur zweiten Uhrzeit.",
                        "\(sprung)\(endzeit / 60) × 60 + \(endzeit % 60).",
                        "\(sprung)\(endzeit / 60) × 60 + \(endzeit % 60) = \(ende) Minuten.",
                        verwechslung: endzeit / 60 * 100 + endzeit % 60 + 1_440 * wechsel),
                Schritt("Wie viele Minuten dauert der Weg?", .minuten, dauer,
                        "Der Start und das Ende beziehen sich auf dieselbe erste Mitternacht.",
                        "Ziehe die \(start) Minuten bis zum Start vom Endwert \(ende) ab.",
                        "\(ende) − \(start) = \(dauer) Minuten. Das sind \(dauer / 60) Stunden und \(dauer % 60) Minuten.",
                        verwechslung: dauer + 40 * (ende / 60 - start / 60))
            ]
        }
    }

    private init(wert: Int, von: Einheit, nach: Einheit) {
        art = von.familie
        deutung = nil
        let kleiner = von.grösse > nach.grösse
        let gross = kleiner ? von : nach, klein = kleiner ? nach : von
        let faktor = gross.grösse / klein.grösse
        let start = von.zeigen(wert), ziel = nach.zeigen(wert)
        frage = "Wie schreibst du \(start) \(von.rawValue) in \(nach.rawValue)?"
        regel = "Eine grosse Einheit besteht aus mehreren kleinen. Die Menge bleibt beim Umrechnen gleich."
        let staffel = art.einheiten
        let weg = staffel.filter { (klein.grösse...gross.grösse).contains($0.grösse) }
        let leiter = kleiner ? weg : Array(weg.reversed())
        var stationen = [String]()
        for (a, b) in zip(leiter, leiter.dropFirst()) {
            let schritt = max(a.grösse, b.grösse) / min(a.grösse, b.grösse)
            stationen.append("\(a.rawValue) \(kleiner ? "×" : "÷") \(Self.zahl(schritt)) → \(b.rawValue)")
        }
        bild = stationen
        let rechnung = "\(start) \(kleiner ? "×" : "÷") \(Self.zahl(faktor))"
        schritte = [
            Schritt("Wie viele \(klein.rawValue) sind 1 \(gross.rawValue)?", .mass(klein, von: nil), gross.grösse,
                    "Gehe von der grösseren Einheit zur kleineren.",
                    kleiner ? "Folge der Leiter. Multipliziere alle Faktoren auf dem Weg." :
                        "Gehe die Leiter rückwärts. Multipliziere dabei mit den Zahlen, durch die du auf dem Hinweg teilst.",
                    "1 \(gross.rawValue) = \(Self.zahl(faktor)) \(klein.rawValue)."),
            Schritt("Welcher Wert gehört zu \(nach.rawValue)?", .mass(nach, von: von), wert,
                    kleiner ? "Die Zieleinheit ist kleiner. Wie viele kleine Einheiten ergeben eine grosse?" :
                        "Die Zieleinheit ist grösser. Wie viele kleine Einheiten gehören zu einer Gruppe?",
                    "Rechne \(rechnung).",
                    "\(rechnung) = \(ziel). Also sind \(start) \(von.rawValue) gleich \(ziel) \(nach.rawValue).")
        ]
    }

    private static func geld(_ rp: Int) -> String {
        "Fr. " + zahl(rp / 100) + "." + String(String(100 + rp % 100).dropFirst())
    }

    private static func uhr(_ n: Int) -> String { Matheatelier.Format.uhrzeit.zeigen(n) }

    private static func zahl(_ n: Int) -> String {
        guard n >= 1_000 else { return String(n) }
        return zahl(n / 1_000) + "'" + String(String(1_000 + n % 1_000).dropFirst())
    }

    private static func ohneEinheit(_ text: String, _ endungen: [String]) -> String {
        guard let e = endungen.first(where: { text.hasSuffix($0) }) else { return text }
        return text.dropLast(e.count).trimmingCharacters(in: .whitespaces)
    }

    private static func ganz(_ text: String) -> Int? {
        let teile = text.split(omittingEmptySubsequences: false) { "'’ \u{00A0}\u{202F}\u{2009}".contains($0) }
        guard !teile.isEmpty, teile.count <= 5 else { return nil }
        let ziffern = teile.joined()
        guard (1...15).contains(ziffern.utf8.count), ziffern.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
        if teile.count > 1 {
            guard (1...3).contains(teile[0].count), teile.dropFirst().allSatisfy({ $0.count == 3 }) else { return nil }
        }
        return Int(ziffern)
    }

    private static func minuten(_ roh: String) -> Int? {
        guard roh.utf8.count <= 64 else { return nil }
        let text = roh.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ohne = ohneEinheit(text, ["minuten", "minute", "min.", "min"])
        if let h = text.firstIndex(of: "h") {
            let links = text[..<h].trimmingCharacters(in: .whitespaces)
            let rechts = text[text.index(after: h)...].trimmingCharacters(in: .whitespaces)
            guard let stunden = ganz(links), stunden <= 48 else { return nil }
            if rechts.isEmpty { return stunden * 60 }
            let rest = ohneEinheit(rechts, ["minuten", "minute", "min.", "min"])
            guard rechts != rest, let m = ganz(rest), m < 60 else { return nil }
            return stunden * 60 + m
        }
        return ganz(ohne)
    }

    private static func menge(_ roh: String, einheit: Einheit) -> (Int, Einheit)? {
        guard roh.utf8.count <= 64 else { return nil }
        var text = roh.trimmingCharacters(in: .whitespacesAndNewlines)
        var e = einheit
        if let ende = text.last, ende.isLetter {
            let wort = String(text.reversed().prefix(while: \.isLetter).reversed())
            guard let gewählt = einheit.familie.einheiten.first(where: { $0.bezeichnetDurch(wort) }) else { return nil }
            e = gewählt
            text = text.dropLast(wort.count).trimmingCharacters(in: .whitespaces)
        }
        let teile = text.split(omittingEmptySubsequences: false) { $0 == "." || $0 == "," }
        guard (1...2).contains(teile.count), let ganzzahl = ganz(String(teile[0])),
              ganzzahl <= (999_999_999_999_999 / e.grösse) else { return nil }
        var wert = ganzzahl * e.grösse
        if teile.count == 2 {
            guard (1...9).contains(teile[1].utf8.count),
                  teile[1].utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
            var stelle = e.grösse
            for ziffer in teile[1].utf8 {
                stelle /= 10
                if stelle == 0 && ziffer != 48 { return nil }
                wert += Int(ziffer - 48) * stelle
            }
        }
        return (wert, e)
    }
}
