import Foundation

/// Nur die feste Passage wird an die lokale Stimme übergeben. Das Journal
/// enthält weder den abgespielten Text noch eine Aufnahme oder eine Stimme.
public struct Stationsstimme: Sendable, Equatable {
    public enum Passage: Codable, Hashable, Sendable {
        case auftrag, hilfe(Int), frage
        public var ziel: Ziel {
            switch self {
            case .auftrag: .auftrag
            case .hilfe(let i): .hilfe(i)
            case .frage: .frage
            }
        }
    }

    public enum Ziel: Codable, Hashable, Sendable {
        case auftrag, vorlage, hilfe(Int), frage, antwort(Int)

        case abschnitt(Passage, Int), wort, befund, karte(Int), plan, werkzeug

        public var titel: String {
            switch self {
            case .abschnitt(let p, let i): p.ziel.titel + " · Teil \(i + 1)"
            case .wort: "Ausdruck"
            case .befund: "Beobachtung und Auftrag"
            case .karte(let i): (0..<3).contains(i) ? "Karte " + String(i + 1) : "Unbekannte Karte"
            case .plan: "Mein Plan"
            case .werkzeug: "Anleitung zur Zusatzaufgabe"
            case .auftrag: "Auftrag"
            case .vorlage: "Textvorlage"
            case .hilfe(let i): "Hilfe \(i)"
            case .frage: "Kontrollfrage"
            case .antwort(let i): i == 0 ? "Erste Antwort" : "Zweite Antwort"
            }
        }
    }
    public enum Status: String, Codable, Hashable, Sendable {
        case gestartet, ausfall, keineStimme, ungeklärt
        public var text: String {
            switch self {
            case .gestartet: "Ton gestartet"
            case .ausfall: "Tonstart fehlgeschlagen"
            case .keineStimme: "Keine passende Stimme verfügbar"
            case .ungeklärt: "Start nicht bestätigt"
            }
        }
    }

    public private(set) var nummer = 0
    public private(set) var wartet: Ziel?
    private var belege = [Ziel: Set<Status>]()
    private var folge = [Ziel]()

    mutating func beginnen(_ ziel: Ziel) {
        abbrechen()
        if !folge.contains(ziel) { folge.append(ziel) }
        nummer += 1
        wartet = ziel
    }

    mutating func abbrechen() {
        if let wartet { belege[wartet, default: []].insert(.ungeklärt) }
        wartet = nil
    }

    mutating func melden(_ nr: Int, _ status: Status) -> Bool {
        guard let ziel = wartet, nr == nummer else { return false }
        belege[ziel, default: []].insert(status)
        wartet = nil
        return true
    }

    public func stand(_ ziel: Ziel) -> Set<Status> {
        var belege = belege[ziel, default: []]
        if wartet == ziel { belege.insert(.ungeklärt) }
        return belege
    }

    public func bericht(antworten: [String]) -> String {
        if folge.isEmpty { return "Im Blatt wurde keine Textwiedergabe angefordert." }
        return folge.map { ziel in
            var titel = ziel.titel
            if case .antwort(let index) = ziel, antworten.indices.contains(index) {
                titel += " «" + antworten[index] + "»"
            }
            let werte = stand(ziel)
            let ergebnisse: [Status] = [.gestartet, .ausfall, .keineStimme, .ungeklärt]
            return titel + " · " + ergebnisse.filter(werte.contains).map(\.text).joined(separator: ", ") + "."
        }.joined(separator: " ")
    }
}

public struct Sprachstück: Equatable, Sendable {
    public let text: String
    public let fach: Reisefach

    /// Ein Sprachvergleich kann auch eine deutsche Übersetzung oder die
    /// andere Schulsprache zitieren. Nur ausdrücklich geprüfte Zitate umstellen.
    private static func zitat(_ text: String, fach: Reisefach) -> Reisefach {
        guard fach == .englisch || fach == .franzoesisch else { return fach }
        switch text {
        case "Bring bitte drei Bälle in die Turnhalle. Wir brauchen sie für unser Spiel.": return .deutsch
        case "Bring am Dienstag bitte ein Buch und ein Lineal mit.": return .deutsch
        case "Bring am Montag ein Buch mit.": return .deutsch
        case "Bringt bitte eine Flasche Wasser mit. Wir singen heute draussen, weil die Halle geschlossen ist.": return .deutsch
        case "Du bist dran": return .deutsch
        case "Hier ist": return .deutsch
        case "ich mag": return .deutsch
        case "ich möchte": return .deutsch
        case "ich trage nicht": return .deutsch
        case "Ich trage den Mantel nicht": return .deutsch
        case "Wir sind müde": return .deutsch
        case "Plus lentement, s’il vous plaît": return .franzoesisch
        case "two apples, please": return .englisch
        default: return fach
        }
    }

    /// Die Redaktion setzt Zitate und zielsprachliche Teile paarweise in «…».
    public static func teilen(_ s: String, fach: Reisefach) -> [Self] {
        let teile = s.split(omittingEmptySubsequences: false) { $0 == "«" || $0 == "»" }
        return teile.enumerated().compactMap { i, teil in
            let text = String(teil).trimmingCharacters(in: .whitespacesAndNewlines)
            guard text.contains(where: { $0.isLetter || $0.isNumber }) else { return nil }
            return Self(text: text, fach: i.isMultiple(of: 2) ? .deutsch : zitat(text, fach: fach))
        }
    }
}

public extension Stationsjournal.Blatt {
    /// Der Matheauftrag wird zusammenhängend vorgelesen. Der Ton folgt
    /// dem sichtbaren Stand. Freie Eingaben gehören nie zur Vorlage.
    var mathematischerLesetext: String? {
        let s = station
        guard s.fach == .mathematik else { return nil }
        var zeilen = [s.titel]
        if prüft {
            zeilen.append(fragestellung)
            if auswahl { zeilen += antworten }
        } else {
            zeilen += [s.ziel, s.wissen, s.auftrag]
            zeilen += [s.tipp, s.schritt, s.beispiel].prefix(tipps)
        }
        return zeilen.joined(separator: " … ")
    }

    private func grundtext(_ ziel: Stationsstimme.Ziel) -> String? {
        guard station.fach != .mathematik else { return nil }
        switch ziel {
        case .karte(let i) where !prüft:
            guard let plan, plan.angebot.indices.contains(i) else { return nil }
            return plan.angebot[i]
        case .plan where !prüft:
            guard let plan, !plan.gelegt.isEmpty || plan.ausgelassen else { return nil }
            return (plan.entwurf + [plan.rückmeldung].compactMap { $0 }).joined(separator: " … ")
        case .werkzeug where !prüft && werk?.falten != nil:
            return Faltprobe.anleitung.joined(separator: " … ")
        case .werkzeug where !prüft && werk?.bild != nil:
            return [Kontrasttafel.auftrag, Kontrasttafel.legende, Kontrasttafel.anleitung].joined(separator: " … ")
        case .auftrag where station.werkstation && !prüft:
            guard let werk else { return nil }
            return ([station.titel, station.werkhinweis, station.ziel, station.wissen, station.auftrag] +
                    werk.ideen + [werk.merkmal]).joined(separator: " … ")
        case .auftrag where station.musikstation && !prüft:
            return [station.titel, station.ziel, station.wissen, station.auftrag,
                    "Beginne leise.", Klangraster.frage,
                    Klangraster.zählweise(station.code, station.motiv)?.text ?? Klangraster.zeichenhilfe,
                    Klangraster.anleitung].joined(separator: " … ")
        case .auftrag where station.sportplanung && !prüft:
            return [station.titel, station.planhinweis, station.ziel, station.wissen, station.auftrag, Bewegungsfolge.anleitung].joined(separator: " … ")
        case .befund where station.forschen && !prüft && ersteIdee != nil:
            return [station.befund, station.auftrag].compactMap { $0 }.joined(separator: " … ")
        case .auftrag where station.forschen && !prüft:
            return [station.titel, station.ziel, station.vorwissen, station.wissen].compactMap { $0 }.joined(separator: " … ")
        case .auftrag where !prüft:
            return [station.titel, station.ziel, station.wissen, station.auftrag].joined(separator: " … ")
        case .vorlage where !prüft: return station.impuls
        case .wort where worthilfe && !prüft: return station.wort
        case .hilfe(let nummer) where !prüft && nummer > 0 && nummer <= tipps:
            return [station.tipp, station.schritt, station.beispiel][nummer - 1]
        case .frage where prüft: return fragestellung
        case .antwort(let i) where prüft && auswahl && antworten.indices.contains(i): return antworten[i]
        default: return nil
        }
    }

    func teile(_ p: Stationsstimme.Passage) -> [Sprachstück] {
        guard station.fremdsprache, let text = grundtext(p.ziel), text.contains("«") else { return [] }
        return Sprachstück.teilen(text, fach: station.fach)
    }

    func passage(_ ziel: Stationsstimme.Ziel) -> Sprachstück? {
        if case .abschnitt(let p, let i) = ziel {
            let gruppe = teile(p)
            return gruppe.indices.contains(i) ? gruppe[i] : nil
        }
        guard let text = grundtext(ziel) else { return nil }
        switch ziel {
        case .wort, .vorlage: return Sprachstück(text: text, fach: station.forschen ? .deutsch : station.fach)
        case .antwort: return Sprachstück(text: text, fach: station.zielsprache == true ? station.fach : .deutsch)
        default:
            guard !station.fremdsprache || !text.contains("«") else { return nil }
            return Sprachstück(text: text, fach: .deutsch)
        }
    }

    func vorlesetext(_ ziel: Stationsstimme.Ziel) -> String? { passage(ziel)?.text }

    /// Erst freigegebene Texte um neutrale Angaben zur Schreibweise ergänzen.
    /// Im Journal bleibt derselbe Platz mit dem unveränderten Wortlaut.
    func sprechfassung(_ ziel: Stationsstimme.Ziel) -> String? {
        guard let text = vorlesetext(ziel) else { return nil }
        if case .antwort = ziel { return mitSchreibweise(text) }
        return text
    }

    /// Neutrale Ansagen zu beiden Schreibungen. Die Stimme bleibt in der Zielsprache.
    private func fremdeSchreibweise(_ text: String) -> String {
        let s = station
        guard fragtAktuell, s.zielsprache == true, let h = Lernstation.sprachhilfen[s.code],
              h.gehört(zu: s, frage: fragestellung), h.antworten.contains(text) else { return text }
        switch (s.code, text) {
        case ("FS1E.5.E.1.a", "A red belt."): return text + " Last word, B, E, L, T."
        case ("FS1E.5.E.1.a", "A red bell."): return text + " Last word, B, E, L, L."
        case ("FS1E.5.E.1.b", "Can you see the stars?"): return text + " Question mark."
        case ("FS1E.5.E.1.b", "You can see the stars."): return text + " Full stop."
        case ("FS1F.5.E.1.a", "du lait"): return text + ". L, A, I, T."
        case ("FS1F.5.E.1.a", "du café"): return text + ". C, A, F, E accent aigu."
        case ("FS1F.5.E.1.b", "On part demain ?"): return text + " Point d’interrogation."
        case ("FS1F.5.E.1.b", "On part demain !"): return text + " Point d’exclamation."
        case ("FS1F.5.E.2.a", "vélo"): return text + ". V, E accent aigu, L, O."
        case ("FS1F.5.E.2.a", "bébé"): return text + ". B, E accent aigu, B, E accent aigu."
        case ("FS1F.5.E.2.b", "l’orange"): return text + ". L, apostrophe, orange."
        case ("FS1F.5.E.2.b", "la banane"): return text + ". L, A, espace, banane."
        case ("FS2E.5.E.1.a", "snow globe"): return text + ". S, N, O, W, space, G, L, O, B, E."
        case ("FS2E.5.E.1.a", "snowball"): return text + ". S, N, O, W, B, A, L, L."
        case ("FS2E.5.E.1.b", "You can play too."): return text + " Full stop."
        case ("FS2E.5.E.1.b", "Can I play too?"): return text + " Question mark."
        case ("FS2E.5.E.2.a", "Who"): return text + ". W, H, O."
        case ("FS2E.5.E.2.a", "How"): return text + ". H, O, W."
        case ("FS2E.5.E.2.b", "They’ve"): return text + ". They, apostrophe, V, E."
        case ("FS2E.5.E.2.b", "They’re"): return text + ". They, apostrophe, R, E."
        case ("FS2F.5.E.1.a", "cerf-volant"): return text + ". Cerf, trait d’union, volant."
        case ("FS2F.5.E.1.a", "corde"): return text + ". C, O, R, D, E."
        case ("FS2F.5.E.1.b", "Il est caché."): return text + " Point."
        case ("FS2F.5.E.1.b", "Qui est caché ?"): return text + " Point d’interrogation."
        case ("FS2F.5.E.2.a", "façade"): return text + ". F, A, C cédille, A, D, E."
        case ("FS2F.5.E.2.a", "leçon"): return text + ". L, E, C cédille, O, N."
        default: return text
        }
    }

    internal func mitSchreibweise(_ text: String) -> String {
        let s = station
        if s.fremdsprache { return fremdeSchreibweise(text) }
        guard fragtAktuell, s.fach == .deutsch, let h = Lernstation.deutschhilfen[s.code],
              h.gehört(zu: s, frage: fragestellung), h.antworten.contains(text) else { return text }
        switch (s.code, text) {
        case ("D.5.E.1.d", "Hände"): return "Hände, zweiter Buchstabe A mit zwei Punkten"
        case ("D.5.E.1.d", "Hende"): return "Hende, zweiter Buchstabe E wie Emil"
        case ("D.4.A.1.e", "Direkt hinter das letzte l von «Insel»."):
            return "Direkt hinter das letzte L wie Löwe, also hinter das ganze Wort Insel."
        case ("D.4.A.1.e", "Direkt vor das grosse I von «Insel»."):
            return "Direkt vor das grosse I wie Igel, also vor das ganze Wort Insel."
        case ("D.5.E.1.b", "Ich schreibe S und dann p."):
            return "Ich schreibe S wie Sonne und dann P wie Post."
        case ("D.5.E.1.b", "Ich schreibe S, c, h und dann p."):
            return "Ich schreibe S wie Sonne, C wie Clown, H wie Haus und dann P wie Post."
        case ("D.4.F.1.b", "Ich schreibe die beiden Buchstaben S und t."):
            return "Ich schreibe die beiden Buchstaben S wie Sonne und T wie Tisch."
        case ("D.4.F.1.b", "Ich schreibe die vier Buchstaben S, c, h und t."):
            return "Ich schreibe die vier Buchstaben S wie Sonne, C wie Clown, H wie Haus und T wie Tisch."
        default: return text
        }
    }
}

public extension Stationsjournal.Beleg {
    var passendeAntwortZumHören: String {
        let s = blatt.station
        return blatt.mitSchreibweise(s.antworten[s.richtig])
    }

    /// Bei der Auflösung genau die gehörten Antwortfassungen wiedergeben.
    /// Frage, Begründung, freie Eingaben und gespeicherter Bericht bleiben unberührt.
    var hörbareRückmeldeteile: [Sprachstück] {
        rückmeldung(mitLesehilfe: true)
    }


    /// Nur die hinterlegten Formulierungen und die gespeicherte Wahl.
    /// Eine freie Eingabe wird weder gespeichert noch der Stimme übergeben.
    var rückmeldeteile: [Sprachstück] {
        rückmeldung(mitLesehilfe: false)
    }

    private func rückmeldung(mitLesehilfe: Bool) -> [Sprachstück] {
        let s = blatt.station
        func wortlaut(_ text: String) -> String {
            mitLesehilfe ? blatt.mitSchreibweise(text) : text
        }
        guard s.fremdsprache else { return [] }
        let antwortfach: Reisefach = s.zielsprache == true ? s.fach : .deutsch
        var folge = Sprachstück.anweisung(blatt.fragestellung, fach: s.fach)
        folge.append(Sprachstück(text: ergebnis, fach: .deutsch))
        if case .wahl(let i) = eingabe {
            folge.append(Sprachstück(text: "Gewählt wurde", fach: .deutsch))
            folge.append(Sprachstück(text: wortlaut(blatt.antworten[i]), fach: antwortfach))
        }
        folge.append(Sprachstück(text: "Hier passt", fach: .deutsch))
        folge.append(Sprachstück(text: wortlaut(s.antworten[s.richtig]), fach: antwortfach))
        folge += Sprachstück.anweisung(grund, fach: s.fach)
        if let andererVorschlag {
            folge.append(Sprachstück(text: "Der andere Vorschlag lautet", fach: .deutsch))
            folge.append(Sprachstück(text: wortlaut(andererVorschlag), fach: antwortfach))
        }
        if let weitere = s.varianten, !weitere.isEmpty {
            folge.append(Sprachstück(text: "Auch möglich", fach: .deutsch))
            folge += weitere.map { Sprachstück(text: $0, fach: antwortfach) }
        }
        if let anregung = vergleichstipp {
            folge.append(Sprachstück(text: anregung, fach: .deutsch))
        }
        return folge
    }
}
