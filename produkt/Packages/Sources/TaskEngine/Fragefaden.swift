import Foundation

/// Feste, redaktionelle Texte. Die Quellenadresse wird ausschliesslich als
/// Text für den geschützten Bericht ausgeliefert. Keine Abfrage im Netz.
public struct Wissenskarte: Decodable, Sendable, Identifiable, Equatable {
    public let id, titel, frage, kurz, anders, warum, irrtum, richtig, probiere, probe: String
    public let begriffe, weiter: [String]
    public let quelle, url, beleg, stand: String

    /// Beide datierten Bestände werden getrennt versiegelt und zusammen
    /// nachgeschlagen. Jeder Themenkreis besteht aus drei verknüpften Karten.
    public static let fassung = "Wissen 2"
    public var ausgabe: String {
        if Wissensbibliothek.register[id]?.karte == self { return "Wissen 3" }
        return stand == "27.12.2026" ? "Wissen 1" : Self.fassung
    }

    public struct Thema: Sendable, Identifiable, Equatable {
        public let id, titel: String
        public let karten: [Wissenskarte]
    }

    private static let gruppen = [
        ("natur-tag", "Erde und Himmel"), ("natur-verdunstung", "Wasser"),
        ("natur-fuchs", "Vom Ei zum Schmetterling"), ("natur-licht", "Licht und Schatten"),
        ("kultur-wasserleitung", "Augusta Raurica"), ("kultur-landessprachen", "Sprachen der Schweiz"),
        ("kultur-alphorn", "Klang und Tradition"), ("kultur-bildausschnitt", "Bilder und Meinungen"),
        ("technik", "Kraft und Maschinen"), ("weltall", "Sonne und Planeten"),
        ("wetter", "Wetter und Klima"), ("erde", "Die Erde in Bewegung"),
        ("schweiz", "Mitbestimmen in der Schweiz"), ("geschichte", "Spuren der Vergangenheit"),
        ("karte", "Karten lesen"), ("kunst", "Kunst und Gestaltung"),
        ("pflanzen", "Pflanzen"), ("wald", "Lebensraum Wald"), ("tierwelt", "Tierwelt"),
        ("stoffe", "Material und Wiederverwendung")
    ]

    static func ordnen(_ alt: String, _ neu: String) -> [Thema] {
        guard let a = try? JSONDecoder().decode([Self].self, from: Data(alt.utf8)),
              let b = try? JSONDecoder().decode([Self].self, from: Data(neu.utf8)),
              a.count == 24, b.count == 36,
              a.allSatisfy({ $0.stand == "27.12.2026" }),
              b.allSatisfy({ $0.stand == "28.12.2026" }) else { return [] }
        let alle = a + b
        guard Set(alle.map(\.url)).count == alle.count,
              Set(alle.map(\.id)).count == alle.count,
              Set(alle.map(\.titel)).count == alle.count,
              alle.allSatisfy({ $0.url.hasPrefix("https://") && !$0.beleg.isEmpty }) else { return [] }
        let register = Dictionary(uniqueKeysWithValues: alle.map { ($0.id, $0) })
        var benutzt = Set<String>()
        var themen = [Thema]()
        for (id, titel) in gruppen {
            let gruppe: [Self]
            if let alt = register[id] {
                gruppe = [alt] + alt.weiter.compactMap { register[$0] }
            } else {
                gruppe = b.filter { $0.id.hasPrefix(id + "-") }
            }
            let namen = Set(gruppe.map(\.id))
            guard gruppe.count == 3, namen.count == 3, namen.isDisjoint(with: benutzt),
                  gruppe.allSatisfy({ $0.weiter.count == 2 && Set($0.weiter) == namen.subtracting([$0.id]) })
            else { return [] }
            benutzt.formUnion(namen)
            themen.append(Thema(id: id, titel: titel, karten: gruppe))
        }
        return benutzt.count == alle.count ? themen : []
    }

    /// Versiegelter Doppelband. Die aktive Suche verwendet die gesamte Wissensbibliothek.
    public static let themen = ordnen(inhalt, bandZwei)
    public static let alle: [Self] = themen.flatMap(\.karten)

    public var verwandte: [Self] {
        weiter.compactMap { Wissensbibliothek.nachID[$0] }
    }

    public var herkunft: String { "\(quelle) · \(ausgabe) · \(stand)" }

    /// Zusätzliche Formen mit derselben Bedeutung. Keine freie Stamm-
    /// kürzung. Einträge werden auch für den Vergleich zweier Karten benutzt.
    static let wortformen: [String: [String]] = [
        "wortart-nomen": ["Substantive", "Namenwörter"],
        "wortart-verb": ["Verben", "Tunwort", "Tunwörter", "Personalformen", "Verbendungen"],
        "wortart-adjektiv": ["Adjektive", "Wiewörter", "Eigenschaftswörter"],
        "wortbau-stamm": ["Wortfamilien", "Wortstämme"],
        "wortbau-grundwort": ["Grundwörter", "Bestimmungswörter", "Komposita"],
        "wortbau-chen": ["Verkleinerungsformen", "Verkleinerungen"],
        "sinn-gegenteil": ["Gegenteile", "Antonyme", "Gegenwörter"],
        "sinn-doppelt": ["Doppelbedeutungen"],
        "zeichen-komma": ["Kommas", "Kommata"],
        "zahlen-nachbarn": ["Nachbarzahl"],
        "zahlen-buendel": ["Stellenwerte", "Stellenwerttafeln"],
        "rund-kreis": ["Kreislinien", "Kreismittelpunkte"],
        "natur-raupe": ["Raupen"],
        "technik-rampe": ["Rampen"],
        "technik-seilrolle": ["Seilrollen"],
        "kultur-kuhglocke": ["Kuhglocken"]
    ]

    // Nur redaktionelle Stichwörter, deren Kurztext den Begriff erklärt.
    // «Marsstaub» führt etwa zur Farbe, aber nicht zu einer Definition.
    static let begriffskarten: [String: Wissenskarte] = {
        let namen: Set<String> = [
            "Verdunstung", "Verdunsten", "Kondensation", "Kondensieren", "Regen", "Kleiner Fuchs", "Raupe",
            "Raupen", "Schmetterlingsraupe", "Schmetterlingsraupen", "Verpuppung", "Lichtquelle",
            "Lichtquellen", "Schatten", "Schattenwurf", "Spiegel", "Hypokaust", "römische Bodenheizung",
            "römische Fussbodenheizung", "Römerbad", "Schweizer Landessprachen", "Schweizerdeutsch",
            "Schwiizerdütsch", "Naturjodel", "Kuhglocke", "Kuhglocken", "Bildausschnitt", "Bildausschnitte",
            "Fotoausschnitt", "Fotoausschnitte", "Klickköder", "Clickbait", "Clickbaiting", "Klickbait",
            "Fakt", "Fakten", "Meinung", "Meinungen", "Fakt und Meinung", "Feste Rolle", "Lose Rolle",
            "Rampe", "Rampen", "Schiefe Ebene", "Wind", "Wetter", "Klima", "Faltengebirge", "Erdbeben",
            "Magma", "Lava", "Föderalismus", "Nationalrat", "Ständerat", "Volksabstimmung", "Abstimmung",
            "Wahlen und Abstimmungen", "Historische Quelle", "Geschichtsquelle", "Frauenstimmrecht",
            "Massstab", "Kartenmassstab", "Höhenlinie", "Höhenlinien", "Kartenlegende", "Legende einer Karte",
            "Collage", "Komplementärfarben", "Komplementärfarbe", "Gegenfarben", "Hochdruck in der Kunst",
            "Keimung", "Samenkeimung", "Bestäubung", "Totholz", "Mykorrhiza", "Laubzersetzung",
            "Winterschlaf", "Altpapier", "Papierrecycling", "Mehrweg", "Mehrwegflasche", "Mehrwegflaschen",
            "Zahlenstrahl", "Nachbarzahl", "Nachbarzahlen", "Vorgänger einer Zahl", "Nachfolger einer Zahl",
            "Zahlennachbarn", "Stellenwerttafel", "Stellentafel", "Zehnerbündel", "Zehner und Einer",
            "Stellenwert", "Teiler", "Teiler einer Zahl", "Vielfache", "kleinstes gemeinsames Vielfaches",
            "kgV", "Primzahl", "Primzahlen", "Umfang eines Rechtecks", "Rechteckumfang", "Umfang",
            "Rechtecksfläche", "Fläche eines Rechtecks", "Flächeninhalt eines Rechtecks",
            "Diagonale im Rechteck", "Kreislinie", "Kreislinien", "Kreismittelpunkt", "Kreisrand",
            "Mittelpunkt eines Kreises", "Radius", "Kreisradius", "Radien", "Halbmesser",
            "Radius eines Kreises", "Durchmesser", "Kreisdurchmesser", "Durchmesser eines Kreises",
            "absolute Häufigkeit", "Strichliste", "relative Häufigkeit", "Trefferanteil", "Trefferquote",
            "Durchschnitt", "Mittelwert", "arithmetisches Mittel", "Nomen", "Substantiv", "Substantive",
            "Namenwort", "Namenwörter", "Verb", "Verben", "Tunwort", "Tunwörter", "Adjektiv", "Adjektive",
            "Eigenschaftswort", "Eigenschaftswörter", "Wiewort", "Wiewörter", "Satzschlusszeichen",
            "Fragezeichen", "Ausrufezeichen", "Anführungszeichen", "direkte Rede", "wörtliche Rede",
            "Begleitsatz", "Wortfamilie", "Wortfamilien", "Wortstamm", "Wortstämme", "Grundwort",
            "Grundwörter", "Verkleinerungsform", "Nachsilbe -chen", "Endung -chen", "Verbzweitsatz",
            "Ja-Nein-Frage", "Entscheidungsfrage", "Satzklammer", "trennbare Verben", "Synonym", "Synonyme",
            "sinnverwandte Wörter", "Gegenteil", "Gegenteile", "Gegenwort", "Gegenwörter", "Antonym",
            "Antonyme", "Gegensätze", "Homonym", "Homonyme", "Doppelbedeutung", "Nadelwehr", "Berner Lauben",
            "Säumer", "Zahnstange", "Zahnradbahn", "Eisschrank", "Eiskasten", "grosse Wäsche",
            "Schiefertafel", "Kolophonium", "Bogenharz", "Klarinettenblatt", "Posaunenzug", "Schnarrteppich",
            "Xylophonwirbel", "Spiegeltanz", "Tanzkanon", "Bewegungskanon", "Tanzhöhe", "Wolle spinnen",
            "Leinwandbindung", "Kettfäden", "Schussfaden", "Stricken", "Strickmaschen"
        ]
        var karten = [String: Wissenskarte]()
        for karte in Wissensbibliothek.karten {
            let formen = karte.begriffe + (wortformen[karte.id] ?? [])
            for wort in formen where namen.contains(wort) {
                let schlüssel = wort.lowercased()
                if let alt = karten[schlüssel], alt.id != karte.id { return [:] }
                karten[schlüssel] = karte
            }
        }
        return karten
    }()

    private static let fragen: [String: [Fragefaden]] = {
        var werte = [String: [Fragefaden]]()
        func eintragen(_ text: String, _ karte: Self, _ sicht: Fragefaden.Sicht) {
            let f = Fragefaden(karte, sicht: sicht)
            let satz = Lernsuche.teile(text).joined(separator: " ")
            // Ein ausdrücklich hinterlegter Fragesatz kann auch aus einer
            // Wortgruppe samt Artikel entstehen. Dieselbe Karte nur einmal
            // anbieten, mit Vorrang für die ausführliche Frage.
            if sicht == .kurz && werte[satz, default: []].contains(where: { $0.karte == karte }) { return }
            if sicht != .kurz {
                werte[satz, default: []].removeAll { $0.karte == karte && $0.sicht == .kurz }
            }
            if !werte[satz, default: []].contains(f) { werte[satz, default: []].append(f) }
        }
        for karte in Wissensbibliothek.karten {
            let formen = karte.begriffe + [karte.titel] + (wortformen[karte.id] ?? [])
            for wort in formen {
                let wörter = Lernsuche.teile(wort)
                if Wissensbibliothek.register[karte.id] != nil && wort.hasSuffix("?") && wörter.first != "warum" {
                    eintragen(wort, karte, .warum)
                    continue
                }
                if let erstes = wörter.first, ["warum", "wie", "was", "welche"].contains(erstes) {
                    let sicht: Fragefaden.Sicht = erstes == "welche" ? .kurz : .warum
                    eintragen(wort, karte, sicht)
                    if erstes == "warum" {
                        for synonym in ["wieso", "weshalb"] {
                            eintragen(([synonym] + wörter.dropFirst()).joined(separator: " "), karte, sicht)
                        }
                    }
                    continue
                }
                for anfang in ["", "was bedeutet ", "was ist ", "was sind ", "erkläre ", "erkläre mir ",
                               "was ist ein ", "was ist eine ", "was ist der ", "was ist die ", "was ist das ",
                               "was sind die ", "was heisst "] {
                    eintragen(anfang + wort, karte, .kurz)
                }
            }
            var sätze = [(karte.frage, Fragefaden.Sicht.warum), (karte.irrtum, .irrtum)]
            if let neben = indirekt[karte.id] {
                sätze += [(neben.frage, .warum), (neben.irrtum, .irrtum)]
            }
            if let zusatz = weitereFragen[karte.id] {
                sätze.append(contentsOf: zusatz)
            }
            for (frage, sicht) in sätze {
                eintragen(frage, karte, sicht)
                let wörter = Lernsuche.teile(frage)
                if let erstes = wörter.first, ["warum", "wieso", "weshalb"].contains(erstes) {
                    for synonym in ["warum", "wieso", "weshalb"] {
                        eintragen(([synonym] + wörter.dropFirst()).joined(separator: " "), karte, sicht)
                    }
                }
            }
        }
        return werte
    }()


    /// Ein vollständiger Satz darf eine Höflichkeitsform haben. Keine Suche
    /// nach enthaltenen Teilfragen und keine Entfernung einer Verneinung.
    fileprivate static func kern(_ text: String) -> [String] {
        var teile = Lernsuche.teile(text)
        if teile.first == "bitte" { teile.removeFirst() }
        if teile.last == "bitte" { teile.removeLast() }
        for anfang in [["kannst", "du", "mir", "bitte", "erklaren"], ["kannst", "du", "mir", "bitte", "sagen"],
                       ["kannst", "du", "mir", "erklaren"], ["kannst", "du", "mir", "sagen"],
                       ["ich", "mochte", "wissen"], ["ich", "wurde", "gern", "wissen"],
                       ["ich", "wurde", "gerne", "wissen"], ["ich", "frage", "mich"],
                       ["weisst", "du"], ["weiss", "jemand"],
                       ["erklare", "mir", "bitte"], ["erklare", "mir"], ["erklar", "mir", "bitte"], ["erklar", "mir"],
                       ["sag", "mir", "bitte"], ["sag", "mir"]] {
            if teile.count > anfang.count && teile.starts(with: anfang) {
                teile.removeFirst(anfang.count)
                break
            }
        }
        return teile
    }

    /// «Blüte» und «blute» fallen bei der Suchnormalisierung zusammen.
    /// Nur vollständige, hinterlegte Sachfragen mit wirklichem Umlaut
    /// erlauben eine Unterscheidung. Kein Durchwinken eines Satzanhangs.
    static func bestäubungsfrage(_ text: String) -> Bool {
        let original = text.lowercased().split { !$0.isLetter && !$0.isNumber }
        guard original.contains("blüte"), !original.contains("blute"),
              text.allSatisfy({ $0.isLetter || $0.isWhitespace || "?!.,«»„“”\"".contains($0) }),
              let pflanze = alle.first(where: { $0.id == "pflanzen-bestaeubung" }) else { return false }
        let satz = kern(text)
        var formen = [pflanze.frage, pflanze.irrtum] + pflanze.begriffe
        if pflanze.begriffe.contains("Blüte") {
            formen += ["Was bedeutet Blüte", "Was ist die Blüte", "Was ist Blüte",
                       "Was heisst Blüte", "Erkläre Blüte", "Erkläre mir Blüte"]
        }
        if let neben = indirekt[pflanze.id] { formen += [neben.frage, neben.irrtum] }
        return formen.contains {
            $0.contains("Blüte") && Lernsuche.teile($0) == satz
        }
    }

    private static let formen: [Int: [([String], [Fragefaden])]] = {
        var liste = [Int: [([String], [Fragefaden])]]()
        for satz in fragen.keys.sorted() {
            let wörter = satz.split(separator: " ").map(String.init)
            guard (2...18).contains(wörter.count), let fund = fragen[satz] else { continue }
            liste[wörter.count, default: []].append((wörter, fund))
        }
        return liste
    }()

    private static func vertippt(_ teile: [String]) -> [Fragefaden] {
        let gesperrt: Set<String> = ["nicht", "nichts", "keine", "keinen", "keiner", "keines", "niemals", "immer", "heute"]
        var treffer = [Fragefaden]()
        for (wörter, fund) in formen[teile.count] ?? [] {
            var unterschied = 0
            for i in teile.indices where teile[i] != wörter[i] {
                unterschied += 1
                let a = teile[i], b = wörter[i]
                guard unterschied == 1, a.count >= 4, b.count >= 5,
                      !gesperrt.contains(a), !gesperrt.contains(b),
                      a.allSatisfy(\.isLetter), b.allSatisfy(\.isLetter),
                      Lernsuche.ähnlich(a, b) else {
                    unterschied = 2
                    break
                }
            }
            if unterschied == 1 {
                for f in fund where !treffer.contains(where: { $0.vorschlagID == f.vorschlagID }) {
                    treffer.append(f.mitVorschlag(wörter))
                }
            }
        }
        return treffer
    }

    fileprivate static func exakterEintrag(_ text: String) -> Bool {
        fragen[kern(text).joined(separator: " ")] != nil
    }

    /// Die Wortsuche allein entfernt auch Vorzeichen und Dezimalzeichen.
    /// Darum muss nach einer höflichen Einleitung der ganze Fragesatz
    /// einschliesslich der Zahl unverändert vorliegen.
    private static func primzahlfrage(_ text: String, kern: String) -> Fragefaden? {
        var original = text.lowercased().split(whereSeparator: \.isWhitespace).joined(separator: " ")
        while let letztes = original.last, " .!?".contains(letztes) { original.removeLast() }
        if original.hasSuffix(" bitte") { original.removeLast(6) }
        guard original == kern || original.hasSuffix(" " + kern) || original.hasSuffix("," + kern),
              let karte = Wissensbibliothek.nachID["zahlreihe-primzahl"] else { return nil }

        for zahl in ["1", "die 1", "eins", "die eins"] {
            if kern == "ist " + zahl + " eine primzahl" || kern == "ob " + zahl + " eine primzahl ist" {
                guard let frage = Quellenweg.direkt("Ist die Eins eine Primzahl?") else { return nil }
                return Fragefaden(karte).nachlesen(frage)
            }
            for wort in ["warum", "wieso", "weshalb"] {
                if kern == wort + " ist " + zahl + " keine primzahl" ||
                   kern == wort + " " + zahl + " keine primzahl ist" {
                    return Fragefaden(karte, sicht: .warum)
                }
            }
        }
        return nil
    }

    // «Ist eine Meinung kein Beweis?» kann eine Bitte um Bestätigung
    // oder ein Einwand sein. Nur die passende Frage der Karte anbieten.
    // Nie ein Ja oder Nein auf die umformulierte Behauptung übertragen.
    private static func medienvorschlag(_ text: String) -> Fragefaden? {
        let id: String
        let sicht: Fragefaden.Sicht
        switch Quellenweg.anfrage(text) {
        case "ist eine meinung ein beweis", "ist eine meinung kein beweis",
             "ist eine meinung nicht auch ein beweis", "warum ist eine meinung ein beweis",
             "stimmt es, dass eine meinung ein beweis ist", "stimmt es, dass eine meinung kein beweis ist":
            id = "kultur-fakt"
            sicht = .warum
        case "ist alles wahr, was man nachzählen kann", "stimmt jede zahl, die man nachzählen kann",
             "ist alles, was ich nachzählen kann, nicht automatisch wahr",
             "stimmt es, dass alles wahr ist, was man nachzählen kann":
            id = "kultur-fakt"
            sicht = .irrtum
        case "kann ein echter bildausschnitt täuschen", "kann ein echter bildausschnitt nicht täuschen",
             "kann ein echtes foto durch den ausschnitt täuschen",
             "stimmt es, dass ein echter bildausschnitt nie täuschen kann":
            id = "kultur-bildausschnitt"
            sicht = .warum
        case "ist der spielplatz leer, wenn die bank auf dem foto leer ist",
             "beweist eine leere bank auf dem foto, dass der spielplatz leer ist",
             "ist auf dem spielplatz niemand, wenn das foto nur eine leere bank zeigt":
            id = "kultur-bildausschnitt"
            sicht = .irrtum
        case "warum machen klickköder neugierig", "wie machen klickköder neugierig",
             "warum macht clickbait neugierig", "warum machen manche schlagzeilen neugierig":
            id = "kultur-klickkoeder"
            sicht = .warum
        case "hält ein aufregender titel immer, was er verspricht",
             "hält ein aufregender titel nicht immer, was er verspricht",
             "muss im text etwas unglaubliches stehen, wenn der titel aufregend klingt":
            id = "kultur-klickkoeder"
            sicht = .irrtum
        default: return nil
        }
        guard let karte = Wissensbibliothek.nachID[id] else { return nil }
        return Fragefaden(karte, sicht: sicht)
    }

    static func suche(_ text: String, ähnlich: Bool) -> (funde: [Fragefaden], fragen: [Fragefaden]) {
        guard text.utf8.count <= 600, text.count <= 160,
              text.allSatisfy({ $0.isLetter || $0.isWhitespace || $0.isNumber || "?!.,-«»’'/„“”\"".contains($0) })
        else { return ([], []) }
        let teile = kern(text)
        let satz = teile.joined(separator: " ")
        if teile.contains("primzahl"), teile.contains("1") || teile.contains("eins") {
            guard let f = primzahlfrage(text, kern: satz) else { return ([], []) }
            return ([f], [])
        }
        if let wert = fragen[satz] {
            // Die Wortfolge allein würde einen anderen Beispielsatz oder
            // eine Zahl mit anderem Vorzeichen als dieselbe Frage lesen.
            let minus = text.range(of: #"-\s*[0-9]"#, options: .regularExpression) != nil
            let liste = satz.contains("hut schal und jacke")
            if minus || (liste && text.range(of: #"(?i)\bhut\s*,\s*schal\s+und\s+jacke\b"#,
                                               options: .regularExpression) == nil) {
                return ([], wert)
            }
            return (wert, [])
        }
        if teile.count > 1 {
            if let vorschlag = medienvorschlag(text) { return ([], [vorschlag]) }
            return ([], vertippt(teile))
        }
        guard ähnlich, (4...32).contains(satz.count) else { return ([], []) }
        return ([], Wissensbibliothek.karten.filter { k in
            k.begriffe.contains { wort in
                let kürzel = Lernsuche.teile(wort).joined(separator: " ")
                return !kürzel.contains(" ") && Lernsuche.ähnlich(kürzel, satz)
            }
        }.map { Fragefaden($0) })
    }

}

/// Behält genau einen gewählten Inhalt. Kein Suchtext, kein Verlauf,
/// kein Schreibzugriff auf Lernstand, Aufgaben oder Journal.
public struct Fragefaden: Sendable, Equatable {
    public enum Sicht: String, Sendable, CaseIterable {
        case kurz, anders, warum, irrtum, zeigen
        public var titel: String {
            switch self {
            case .kurz: "Kurz gesagt"
            case .anders: "Sag es anders"
            case .warum: "Warum?"
            case .irrtum: "Stimmt das?"
            case .zeigen: "Zeig es mir"
            }
        }
        public var symbol: String {
            switch self {
            case .kurz: "text.quote"
            case .anders: "bubble.left.and.bubble.right"
            case .warum: "questionmark.circle"
            case .irrtum: "checkmark.circle"
            case .zeigen: "hand.draw"
            }
        }
    }

    public let karte: Wissenskarte?
    public let seite: Lernsuche.Treffer?
    public let sicht: Sicht
    public var istHeftfrage: Bool {
        sicht == .irrtum && (wahlfrage != nil || aussage != nil)
    }
    // Nur die direkte Suche oder eine Heftnummer führt zur Wahlfrage.
    // Eine freie Anschlussfrage «Stimmt das?» behält ihre bisherige Bedeutung.
    public private(set) var wahlfrage: Heftfrage?
    public private(set) var nachfrage: Quellenweg.Nachfrage?
    /// Der Vorschlag führt zu einer oder zwei weiteren Fragen der sichtbaren
    /// Karte. Vor der Antwort wird der vollständige Wortlaut gewählt.
    public var kurzeRückfrage: String? {
        guard let karte, let teile = Quellenweg.anschlusswörter[karte.id] else { return nil }
        for teil in teile.reversed() {
            let kurz = "Und " + teil + "?"
            if let fragen = Quellenweg.anschlussfragen(kurz, nach: self),
               !fragen.isEmpty, fragen.allSatisfy({ $0 != nachfrage }) { return kurz }
        }
        return nil
    }

    private var nurLesetext = false
    public var überschrift: String {
        if nurLesetext { return "Woher weiss Chnobel das?" }
        if nachfrage != nil && sicht == .irrtum { return "Was sagt der Text?" }
        return wahlfrage == nil ? sicht.titel : "Welche Idee passt?"
    }

    // Nur Daten aus dem gebundenen Fragenbuch übernehmen. Eine andere
    // Karte oder ein Blatt aus dem Unterricht erhält keine fremde Frage.
    public func nachlesen(_ frage: Quellenweg.Nachfrage) -> Self? {
        guard let karte, karte.id == frage.thema,
              Quellenweg.nachfragen(karte).contains(frage) else { return nil }
        var f = Self(karte, sicht: .irrtum)
        f.nachfrage = frage
        return f
    }
    public var titel: String {
        if let wahlfrage { return "Ideen prüfen · " + wahlfrage.lektion.fach.titel }
        // Der Titel der Leseseite kann die Antwort schon nennen.
        if sicht == .irrtum, let s = seite, aussage != nil { return "Aussage prüfen · " + s.lektion.fach.titel }
        if let seite, case .wort(let paar) = seite.art, sicht == .anders || sicht == .zeigen {
            return seite.lektion.fach.titel + " · " + paar.deutsch
        }
        return karte?.titel ?? seite?.titel ?? ""
    }
    // Der Vorschlag enthält ausschliesslich die feste Frage aus dem
    // Katalog. Keine Teile der ursprünglichen Eingabe übernehmen.
    private var formulierungsindex: Int?

    fileprivate func mitVorschlag(_ wörter: [String]) -> Self {
        guard let karte, sicht == .warum else { return self }
        var f = self
        func normal(_ teile: [String]) -> [String] {
            guard let erstes = teile.first, ["wieso", "weshalb"].contains(erstes) else { return teile }
            return ["warum"] + teile.dropFirst()
        }
        let satz = normal(wörter)
        f.formulierungsindex = karte.begriffe.firstIndex {
            normal(Lernsuche.teile($0)) == satz && $0.contains(" ")
        }
        return f
    }

    public var vorschlag: String {
        guard let karte else { return titel }
        if let i = formulierungsindex {
            let satz = karte.begriffe[i]
            return satz.hasSuffix("?") ? satz : satz + "?"
        }
        switch sicht {
        case .warum: return karte.frage
        case .irrtum: return "Frage prüfen · " + karte.irrtum
        default: return karte.titel
        }
    }
    public var vorschlagID: String {
        let id = karte?.id ?? ""
        return sicht == .kurz ? id : id + "-" + sicht.rawValue
    }
    public var aussage: Aussageprobe? {
        guard let s = seite, s.art == .thema || s.art == .begründung else { return nil }
        return Aussageprobe.für(s.lektion)
    }
    public var quelle: String {
        if let wahlfrage { return "Chnobel · " + wahlfrage.code }
        if sicht == .irrtum, let s = seite, aussage != nil { return "Chnobel · Aussageprobe · " + s.lektion.id }
        return karte?.herkunft ?? seite?.quelle ?? ""
    }
    public var fach: Reisefach {
        guard let karte, let e = Wissensbibliothek.register[karte.id] else { return seite?.lektion.fach ?? .nmg }
        switch e.bereich {
        case "rechnen": return .mathematik
        case "sprache": return .deutsch
        case "klang":
            if karte.id.hasPrefix("textil-") { return .technik }
            if karte.id.hasPrefix("tanz-") { return .sport }
            return .musik
        default: return .nmg
        }
    }
    public var lesefach: Reisefach {
        if istHeftfrage { return .deutsch }
        if let seite, case .wort = seite.art { return .deutsch }
        if seite?.vertiefung != nil && (fach == .englisch || fach == .franzoesisch) { return .deutsch }
        return fach
    }
    public var antwortsprache: Reisefach {
        if sicht == .anders, let seite, case .wort = seite.art { return seite.lektion.fach }
        return lesefach
    }
    public var auswahl: [Sicht] {
        if wahlfrage != nil { return [.irrtum] }
        if karte != nil { return Sicht.allCases }
        var sichten: [Sicht] = [.kurz, .anders]
        if seite?.vertiefung != nil { sichten.append(.warum) }
        if aussage != nil { sichten.append(.irrtum) }
        return sichten + [.zeigen]
    }

    /// Die reine Textstelle belegt die Herkunft. Die Erklärung zum Thema
    /// bleibt auch dann über «Warum?» erreichbar, wenn beide die Sicht teilen.
    public var weitereSichten: [Sicht] {
        nurLesetext ? auswahl : auswahl.filter { $0 != sicht }
    }

    /// Bei einer gewählten Frage erklärt der Schalter genau diese Frage.
    /// Ist die Quelle schon sichtbar, kann der Lesetext einzeln geübt werden.
    public var quellenfenster: (titel: String, text: String)? {
        guard let karte else { return nil }
        if nurLesetext || (nachfrage != nil && sicht == .warum) {
            return ("Nur den Text lesen und üben", karte.beleg)
        }
        return ("Woher weiss Chnobel das?", nachfrage?.mitQuelle(karte) ?? karte.beleg)
    }

    public init(_ karte: Wissenskarte, sicht: Sicht = .kurz) {
        self.karte = karte
        self.sicht = sicht
        seite = nil
    }

    public init(_ seite: Lernsuche.Treffer) {
        self.init(seite, sicht: .kurz)
    }

    private init(_ seite: Lernsuche.Treffer, sicht: Sicht) {
        self.seite = seite
        self.sicht = sicht
        karte = nil
    }

    fileprivate static func übung(_ t: Lernsuche.Treffer) -> Self? {
        guard t.art == .thema, let frage = Heftfrage.für(t.lektion) else { return nil }
        var f = Self(t, sicht: .irrtum)
        if f.aussage == nil { f.wahlfrage = frage }
        return f
    }

    public func wechseln(_ sicht: Sicht) -> Self {
        if wahlfrage != nil { return self }
        if let karte {
            var f = Self(karte, sicht: sicht)
            f.nachfrage = nachfrage
            return f
        }
        if let seite { return Self(seite, sicht: sicht) }
        return self
    }

    /// Die Herkunft einer Karte lässt sich auch ohne eine ausgewählte
    /// Aussage zeigen. Für ein Urteil braucht es die genaue Lesefrage.
    fileprivate enum Textbezug {
        case herkunft, aussage

        // Die Hilfsfrage allein verrät nicht, welche Aussage das Kind meint.
        // Nur die gewählte Lesefrage liefert das Urteil und den Beleg.
        private static let prüffragen = Set(Quellenweg.Urteil.allCases.map { $0.prüffrage.lowercased() })

        init?(_ text: String) {
            guard text.utf8.count <= 600, text.count <= 160 else { return nil }
            var satz = text.lowercased().replacingOccurrences(of: "\u{00df}", with: "ss")
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
            if let ende = satz.last, "?!.".contains(ende) {
                satz.removeLast()
                if satz.last == " " { satz.removeLast() }
            }
            // Nur eine Bitte am Rand. Keine Satzteile, Zahlen oder
            // Verneinungen entfernen und keine blosse Ähnlichkeit verwenden.
            if satz.hasPrefix("bitte, ") { satz.removeFirst(7) }
            else if satz.hasPrefix("bitte ") { satz.removeFirst(6) }
            else if satz.hasSuffix(" bitte") { satz.removeLast(6) }
            if Self.prüffragen.contains(satz) {
                self = .aussage
                return
            }
            switch satz {
            case "woher weiss chnobel das", "woher weisst du das", "woher kommt diese antwort",
                 "aus welcher quelle stammt das", "welche quelle hast du benutzt",
                 "wo steht das", "wo steht das im text", "wo steht das im lesetext",
                 "zeig mir die textstelle", "zeig mir die stelle im text":
                self = .herkunft
            case "steht das so im text", "steht das wirklich im text", "ist das belegt",
                 "ist das eine vermutung", "ist das nur eine vermutung", "was fehlt im text",
                 "wie kann ich das prüfen", "wie kann ich das überprüfen", "wie finde ich das heraus":
                self = .aussage
            default: return nil
            }
        }
    }

    fileprivate func nachlesen(_ bezug: Textbezug) -> Self? {
        guard let karte, Wissensbibliothek.nachID[karte.id] == karte else { return nil }
        if nachfrage != nil { return wechseln(.warum) }
        guard bezug == .herkunft else { return nil }
        var f = Self(karte, sicht: .warum)
        f.nurLesetext = true
        return f
    }

    static func anschluss(_ text: String) -> Sicht? {
        guard text.utf8.count <= 600, text.count <= 160,
              text.allSatisfy({ $0.isLetter || $0.isWhitespace || "?!.,’'".contains($0) }) else { return nil }
        if Textbezug(text) != nil { return .warum }
        let satz = Lernsuche.teile(text).filter { $0 != "bitte" }.joined(separator: " ")
        switch satz {
        case "kurz", "kurzer", "nochmal kurz", "kurz gesagt", "einfach erklaren", "sag es kurz",
             "noch einfacher", "erklar es einfacher", "erklare es einfacher": return .kurz
        case "anders", "sag es anders", "sags anders", "sag s anders", "sag das anders", "sag es mir anders",
             "anders erklaren", "erklare es anders", "erklare mir das anders", "erklar es anders", "erklar mir das anders",
             "ich verstehe es nicht", "ich verstehe das nicht", "ein beispiel", "zum beispiel",
             "zeig mir ein beispiel", "nenn mir ein beispiel": return .anders
        case "warum", "wieso", "weshalb", "warum denn", "warum ist das so", "wieso ist das so",
             "wie kommt das", "genauer", "erzahl mir mehr": return .warum
        case "stimmt das", "stimmt das wirklich", "gegenbeispiel", "was stimmt nicht": return .irrtum
        case "zeig es mir", "zeig mir das", "zeigs mir", "zeig s mir", "wie kann ich das sehen", "ausprobieren",
             "selbst probieren", "zeig mir wie", "wie geht das": return .zeigen
        default: return nil
        }
    }

    public var text: String {
        if let k = karte {
            if nurLesetext { return "Chnobels Lesetext\n" + k.beleg + "\n\nQuelle des Lesetexts\n" + k.quelle }
            if let n = nachfrage {
                // Alle Sichten beziehen sich zuerst auf die gewählte Textfrage.
                // Nur die anschliessende Themenübung gehört zum Vergleich k.probe.
                switch sicht {
                case .irrtum: return n.antwort
                case .warum: return n.mitQuelle(k)
                case .kurz: return n.kurzantwort
                case .anders: return n.lesehilfe
                case .zeigen: return n.auftrag(k)
                }
            }
            switch sicht {
            case .kurz: return k.kurz
            case .anders: return k.anders
            case .warum:
                return k.frage + "\n\n" + k.kurz + "\n\n" + k.warum
            case .irrtum: return k.irrtum + "\n\n" + k.richtig
            case .zeigen: return k.probiere
            }
        }
        guard let s = seite else { return "" }
        if let wahlfrage { return wahlfrage.frage }
        if let v = s.vertiefung {
            switch sicht {
            case .anders: return v.beispiel
            case .warum: return s.erklärung + "\n\n" + v.grund
            case .zeigen: return v.auftrag
            case .kurz, .irrtum: break
            }
        }
        switch sicht {
        case .kurz: return s.erklärung
        case .anders:
            switch s.art {
            case .bildTeilen:
                return "Ein Kind möchte sein Gesicht nicht im Gruppenchat sehen. Das Klassenfoto bleibt bei dir."
            case .bruchvergleich:
                return "Nimm zwölf gleich grosse Stücke. Ein Drittel davon sind vier Stücke. Ein Viertel sind nur drei."
            case .wort(let wort):
                return "Versuche die andere Richtung. Wie sagst du «\(wort.deutsch)» auf \(s.lektion.fach.titel)?"
            case .kurzantwort:
                return "Zum Weiterlesen aus «\(s.lektion.titel)»\n\n" + s.lektion.beispiel
            default: return s.lektion.beispiel
            }
        case .zeigen: return s.ziel
        case .warum:
            if s.art == .begründung || s.art == .bruchvergleich { return s.erklärung }
            return "Die Seite begründet das nicht ausdrücklich. Schau mit deiner Lehrperson nach, welche Erklärung zum Beispiel passt.\n\n" + s.erklärung
        case .irrtum:
            if let probe = aussage {
                return probe.kurzfrage + "\n\nPrüfe diese Aussage selbst.\n" + probe.aussage
            }
            return "Das kann ich hier nicht sicher beurteilen. Vergleiche deine Vermutung mit diesem Text und frage deine Lehrperson.\n\n" + s.erklärung
        }
    }

    public var vergleich: String? {
        if sicht == .zeigen, let karte { return karte.probe }
        if sicht == .zeigen, let v = seite?.vertiefung { return v.probe }
        if sicht == .anders, let seite, case .wort(let wort) = seite.art { return wort.original }
        return nil
    }
}

private extension Quellenweg.Urteil {
    var prüffrage: String {
        switch self {
        case .belegt: "Welche Wörter im Lesetext bestätigen das"
        case .widerspricht: "Wie müsstest du die Frage ändern, damit sie zum Lesetext passt"
        case .offen: "Welche Angabe fehlt"
        }
    }
}

// Die Kurzform unterscheidet eine fehlende Angabe von einem Widerspruch.
// Auch bei verneinten Fragen bleibt der belegte Satz in seiner ursprünglichen
// Richtung erhalten. Ein blosses Ja oder Nein könnte das Gegenteil bedeuten.
private extension Quellenweg.Nachfrage {
    /// Der Lesetext und die Erklärung sind verschieden. Ein Beispiel
    /// für eine Regel kann von Chnobel stammen und im Text selbst fehlen.
    func mitQuelle(_ karte: Wissenskarte) -> String {
        let erklärung: String
        switch urteil {
        case .belegt, .widerspricht:
            erklärung = urteil.titel + ". " + belegt
        case .offen:
            erklärung = "Das bleibt eine Vermutung. Der Text verrät nicht, ob sie stimmt.\n\nSo kannst du es prüfen\n" + nachsehen
        }
        return begründung(karte) + "\n\nQuelle des Lesetexts\n" + karte.quelle +
            "\n\nChnobels Erklärung\n" + erklärung
    }

    var kurzantwort: String {
        let kern = urteil == .offen ? lücke : belegt
        return frage + "\n\n" + urteil.titel + ". " + kern
    }

    var lesehilfe: String {
        let hilfe: String
        switch urteil {
        case .belegt:
            hilfe = "Suche die Stelle «" + stelle + "». Welche Wörter bedeuten hier dasselbe wie im nächsten Satz?\n\n" + belegt
        case .widerspricht:
            hilfe = "Vergleiche die Frage mit der Stelle «" + stelle + "». Was müsste sich in der Frage ändern, damit sie zu diesem Satz passt?\n\n" + belegt
        case .offen:
            hilfe = "Das wissen wir noch nicht. " + lücke + "\n\n" + nachsehen
        }
        return frage + "\n\n" + hilfe
    }

    func auftrag(_ karte: Wissenskarte) -> String {
        let schritt = urteil.prüffrage + "?" + (urteil == .offen ? " " + nachsehen : "")
        return frage + "\n\n" + karte.beleg + "\n\n" + schritt +
            "\n\nEine andere Aufgabe zum Thema\n\n" + karte.probiere
    }
}

public extension Lernsuche {
    struct Lesefrage: Equatable, Sendable {
        public let frage: String
        fileprivate let ort: Reisekanton
        fileprivate let klasse: Int
    }

    struct Auskunft: Equatable, Sendable {
        // Dieselbe Auskunft wird in der Suche und im Hausblatt mehrfach als
        // Wert weitergegeben. Die umfangreichen, unveränderlichen Daten liegen
        // nur einmal im Speicher, auch bei mehreren offenen Nachschlagewegen.
        private struct Inhalt: Equatable, Sendable {
            let antwort: Ergebnis
            let sprache, sachwissen: [Lernstation]
            let stellen: [Lesestelle]
            let faden: Fragefaden?
            let vorschläge: [Fragefaden]
            let fortsetzung: Bool
            let bild: Bildfund?
            let vergleich: Kartenvergleich?
            let lesefragen: [Lesefrage]
            let leseursprung: Fragefaden?
            let waage: Rechenwaage?
        }

        private final class Speicher: Equatable, Sendable {
            let wert: Inhalt

            init(_ wert: Inhalt) { self.wert = wert }

            static func == (lhs: Speicher, rhs: Speicher) -> Bool {
                lhs === rhs || lhs.wert == rhs.wert
            }
        }

        private let speicher: Speicher
        public var antwort: Ergebnis { speicher.wert.antwort }
        public var sprache: [Lernstation] { speicher.wert.sprache }
        public var sachwissen: [Lernstation] { speicher.wert.sachwissen }
        public var stellen: [Lesestelle] { speicher.wert.stellen }
        public var faden: Fragefaden? { speicher.wert.faden }
        public var vorschläge: [Fragefaden] { speicher.wert.vorschläge }
        public var auswahl: [Wissenskarte] { vorschläge.compactMap(\.karte) }
        public var fortsetzung: Bool { speicher.wert.fortsetzung }
        public var bild: Bildfund? { speicher.wert.bild }
        public var vergleich: Kartenvergleich? { speicher.wert.vergleich }
        public var lesefragen: [Lesefrage] { speicher.wert.lesefragen }
        /// Die letzte gelesene Karte ist ein Rückweg, keine Antwort.
        /// Bei einer blossen Wortkorrektur bleibt der Rückweg leer.
        public var leseursprung: Fragefaden? { speicher.wert.leseursprung }
        public var waage: Rechenwaage? { speicher.wert.waage }

        fileprivate init(_ antwort: Ergebnis, sprache: [Lernstation] = [], sachwissen: [Lernstation] = [],
                         stellen: [Lesestelle] = [], faden: Fragefaden? = nil, vorschläge: [Fragefaden] = [],
                         fortsetzung: Bool = false, bild: Bildfund? = nil, vergleich: Kartenvergleich? = nil,
                         waage: Rechenwaage? = nil, lesefragen: [Lesefrage] = [],
                         leseursprung: Fragefaden? = nil) {
            speicher = Speicher(Inhalt(
                antwort: antwort, sprache: sprache, sachwissen: sachwissen, stellen: stellen,
                faden: faden, vorschläge: vorschläge, fortsetzung: fortsetzung, bild: bild,
                vergleich: vergleich, lesefragen: lesefragen, leseursprung: leseursprung, waage: waage
            ))
        }
    }

    /// Die Hausaufgabe bleibt auf ihrem Blatt. Der Übergang enthält nur
    /// geprüfte Kataloginhalte, keine Rechnung, eigene Aussage oder Skizze.
    struct Hausfund: Equatable, Sendable {
        private let ort: Reisekanton
        private let stufe: Int
        private let fund: Auskunft

        /// Nur Treffer aus dem Buch dürfen auf die Nachschlagseite.
        /// Eine Auswahl bleibt eine Auswahl, auch wenn einzelne Treffer
        /// nicht übernommen werden dürften.
        private static func lernseiten(_ ergebnis: Ergebnis) -> Ergebnis {
            switch ergebnis {
            case .gefunden(let t) where t.ausKatalog: return .gefunden(t)
            case .nachfragen(let liste) where liste.count > 1 && liste.allSatisfy(\.ausKatalog):
                return .nachfragen(liste)
            default: return .unbekannt
            }
        }

        public init?(_ blatt: Hausblatt, in suche: Lernsuche) {
            guard blatt.hinweis == nil, blatt.kanton == suche.ort, blatt.klasse == suche.klasse,
                  !blatt.auftrag.isEmpty else { return nil }
            var antwort = suche.auskunft(blatt.auftrag)
            if !antwort.lesefragen.isEmpty {
                ort = blatt.kanton
                stufe = blatt.klasse
                fund = Auskunft(.unbekannt, lesefragen: antwort.lesefragen)
                return
            }
            // Eine höfliche Einleitung darf zur selben Karte nicht andere
            // Begleitbilder oder Belegstellen liefern. Erst die ganze Eingabe
            // prüfen, dann nur einen genau passenden Katalogbegriff einsetzen.
            if let f = antwort.faden, f.sicht == .kurz, let k = f.karte {
                let kern = Wissenskarte.kern(blatt.auftrag)
                if kern != Lernsuche.teile(blatt.auftrag),
                   let wort = k.begriffe.first(where: { Lernsuche.teile($0) == kern }) {
                    let direkt = suche.auskunft(wort)
                    if direkt.faden == f { antwort = direkt }
                }
            }
            switch antwort.antwort {
            case .werkstatt(let ids) where !ids.isEmpty:
                // Die lokale Suche liefert nur Kennungen des aktiven Profils.
                ort = blatt.kanton
                stufe = blatt.klasse
                fund = Auskunft(.werkstatt(ids))
                return
            case .geschichte(let g):
                ort = blatt.kanton
                stufe = blatt.klasse
                fund = Auskunft(.geschichte(g))
                return
            case .gefunden, .nachfragen, .unbekannt, .ähnlich: break
            default: return nil
            }
            let karte = antwort.faden?.karte == nil ? nil : antwort.faden
            let ideen = antwort.vorschläge.filter { $0.karte != nil }
            let paar: Kartenvergleich? = antwort.vergleich.flatMap { p in
                p.erste.isEmpty && p.zweite.isEmpty ? nil : p
            }
            // Neben einer Wissenskarte kommen nur ausdrücklich passende
            // Seitentitel dazu. Die Karte behält ihren eigenen Gesprächsfaden.
            let titelPasst = suche.exakteLernseite(blatt.auftrag, in: antwort.antwort)
            let seiten: Ergebnis = paar == nil && (titelPasst || (karte == nil && ideen.isEmpty))
                ? Self.lernseiten(antwort.antwort) : .unbekannt
            let faden: Fragefaden?
            if karte == nil, case .gefunden(let t) = seiten {
                let blattseite = Fragefaden(t)
                // Aus dem Blatt nur den Modus derselben Katalogseite übernehmen.
                if let a = antwort.faden, a.seite == t, a.istHeftfrage {
                    faden = Fragefaden.übung(t)
                } else { faden = blattseite }
            } else { faden = karte }
            guard seiten != .unbekannt || karte != nil || !ideen.isEmpty || paar != nil || antwort.bild != nil ||
                    !antwort.sprache.isEmpty || !antwort.sachwissen.isEmpty || !antwort.stellen.isEmpty else { return nil }
            ort = blatt.kanton
            stufe = blatt.klasse
            fund = Auskunft(seiten, sprache: antwort.sprache, sachwissen: antwort.sachwissen,
                            stellen: antwort.stellen, faden: faden, vorschläge: ideen,
                            bild: antwort.bild, vergleich: paar)
        }

        public func öffnen(_ kanton: Reisekanton, _ klasse: Int) -> Auskunft? {
            guard kanton == ort, klasse == stufe else { return nil }
            return fund
        }

        public var titel: String {
            if case .werkstatt(let ids) = fund.antwort {
                return ids.count == 1 ? "Zur passenden Übung" : "Eine von \(ids.count) Übungen wählen"
            }
            if case .geschichte(let g) = fund.antwort { return "Geschichte · " + g.titel }
            if let p = fund.vergleich {
                if p.eindeutig, let a = p.erste.first, let b = p.zweite.first {
                    return a.titel + " und " + b.titel + " vergleichen"
                }
                return "Begriffe für den Vergleich wählen"
            }
            if !fund.lesefragen.isEmpty { return "Frage im Lernmaterial prüfen" }
            if !fund.vorschläge.isEmpty || fund.bild?.istVorschlag == true { return "Vorschläge im Lernmaterial prüfen" }
            if let f = fund.faden, f.istHeftfrage { return f.titel }
            if let k = fund.faden?.karte { return "Nachlesen · " + k.titel }
            if case .nachfragen = fund.antwort { return "Was meinst du genau? Bedeutung wählen" }
            if fund.bild != nil { return "Bild und Wörter anschauen" }
            if !fund.sprache.isEmpty { return "Im Wortschatz nachschlagen" }
            if !fund.sachwissen.isEmpty { return "Im Sachlexikon nachschlagen" }
            if case .gefunden(let treffer) = fund.antwort { return "Nachlesen · " + treffer.titel }
            return "Textstellen zum Vergleichen lesen"
        }
    }

    /// Persönliche, zeitabhängige und sensible Eingaben beenden den alten
    /// Zusammenhang vor jeder Fortsetzung. Mehrdeutigkeit erfordert Auswahl.
    func auskunft(_ eingabe: String, nach vorher: Fragefaden? = nil) -> Auskunft {
        let text = Self.massstabsfrage(eingabe)
        let basis = grundauskunft(text, nach: vorher)
        if Self.begriffsfrage(text) != nil { return basis }
        // Vollständig erkannte Lückenrechnungen erhalten eine eigene Karte.
        // Schutzmeldungen und normale Rechnungen haben weiterhin Vorrang.
        if (1...6).contains(klasse), text.contains("="), let waage = Rechenwaage(text) {
            switch basis.antwort {
            case .unbekannt, .ähnlich, .nachfragen, .gefunden, .werkstatt:
                return Auskunft(.unbekannt, waage: waage)
            default: return basis
            }
        }
        if !basis.lesefragen.isEmpty || basis.faden?.nachfrage != nil || Heftfrage.kennung(text) != nil { return basis }
        // «Was bedeutet teilen?» liegt nur einen Buchstaben neben
        // «Was bedeutet Teiler?». Die drei ausdrücklichen Lesarten des
        // Verbs gehen einem Tippvorschlag und einem ähnlichen Bild vor.
        if case .nachfragen(let liste) = basis.antwort, liste.contains(where: { $0.art == .bildTeilen }) {
            return basis
        }
        let korrektur: Bool
        guard basis.vergleich == nil, !basis.fortsetzung, (1...6).contains(klasse) else { return basis }
        switch basis.antwort {
        case .ähnlich, .unbekannt:
            korrektur = basis.faden == nil && basis.sprache.isEmpty && basis.sachwissen.isEmpty
                && basis.stellen.isEmpty
        case .gefunden, .nachfragen: korrektur = false
        default: return basis
        }
        guard let bild = Bildfund.nachsehen(text, ort: ort, klasse: klasse, korrektur: korrektur) else {
            return basis
        }
        return Auskunft(basis.antwort, sprache: basis.sprache, sachwissen: basis.sachwissen,
                        stellen: basis.stellen, faden: basis.faden, vorschläge: basis.vorschläge, bild: bild)
    }

    /// Erst nach Antippen das bestätigte Katalogwort wie einen genauen
    /// Treffer öffnen. Das ursprüngliche Suchfeld bleibt leer.
    func bestätigen(_ vorschlag: Bildfund) -> Auskunft? {
        guard vorschlag.istVorschlag, vorschlag.sprachen == Bildwort.sprachen(ort, klasse),
              vorschlag.ziel.map({ vorschlag.sprachen.contains($0) }) ?? true else { return nil }
        let neu = auskunft(vorschlag.stichwort)
        guard let exakt = neu.bild, !exakt.istVorschlag, exakt.bild == vorschlag.bild,
              exakt.sprachen == vorschlag.sprachen, exakt.stichwort == vorschlag.stichwort else { return nil }
        let bild = Bildfund(bild: exakt.bild, sprachen: exakt.sprachen, ziel: vorschlag.ziel,
                            istVorschlag: false, stichwort: exakt.stichwort)
        return Auskunft(neu.antwort, sprache: neu.sprache, sachwissen: neu.sachwissen,
                        stellen: neu.stellen, faden: neu.faden, vorschläge: neu.vorschläge,
                        bild: bild, vergleich: neu.vergleich)
    }

    func bestätigen(_ vorschlag: Lesefrage) -> Auskunft? {
        guard vorschlag.ort == ort, vorschlag.klasse == klasse,
              Quellenweg.direkt(vorschlag.frage)?.frage == vorschlag.frage else { return nil }
        let neu = auskunft(vorschlag.frage)
        guard neu.faden?.nachfrage?.frage == vorschlag.frage else { return nil }
        return neu
    }

    private func grundauskunft(_ text: String, nach vorher: Fragefaden?) -> Auskunft {
        let fund = nachschlagen(text)
        switch fund.antwort {
        case .gefunden, .unbekannt, .nachfragen, .ähnlich: break
        default: return Auskunft(fund.antwort)
        }
        guard (1...6).contains(klasse) else { return Auskunft(.unbekannt) }
        if case .nachfragen(let liste) = fund.antwort, liste.contains(where: { $0.art == .bildTeilen }) {
            return Auskunft(fund.antwort)
        }
        if let wort = Self.begriffsfrage(text) {
            let faden: Fragefaden?
            switch fund.antwort {
            case .gefunden(let seite): faden = Fragefaden(seite)
            case .nachfragen: faden = nil
            default: faden = Wissenskarte.begriffskarten[wort].map { Fragefaden($0) }
            }
            return Auskunft(fund.antwort, sprache: fund.sprache, sachwissen: fund.sachwissen, faden: faden)
        }
        // Die Eingabe hat bereits alle Schutzprüfungen durchlaufen.
        // Nur die im aktiven Profil gefundene Unterrichtsseite öffnen.
        if let id = Heftfrage.kennung(text) {
            guard case .gefunden(let t) = fund.antwort, id == t.lektion.id,
                  let f = Fragefaden.übung(t) else { return Auskunft(.unbekannt) }
            return Auskunft(fund.antwort, faden: f)
        }
        // Hier sind Schutz, Tagesbezug und gültige Klasse bereits geprüft.
        // Bei den Textfragen dürfen keine ähnlichen Antworten einspringen.
        if let frage = Quellenweg.aussageZurWahl(text) {
            let wahl = Lesefrage(frage: frage, ort: ort, klasse: klasse)
            return Auskunft(.unbekannt, lesefragen: [wahl])
        }
        if let frage = Quellenweg.direkt(text), let k = Wissensbibliothek.nachID[frage.thema],
           let f = Fragefaden(k).nachlesen(frage) {
            return Auskunft(.unbekannt, faden: f)
        }
        if let fragen = Quellenweg.anschlussfragen(text, nach: vorher) {
            guard let vorher, !fragen.isEmpty else { return Auskunft(.unbekannt) }
            let wahl = fragen.map { Lesefrage(frage: $0.frage, ort: ort, klasse: klasse) }
            return Auskunft(.unbekannt, lesefragen: wahl, leseursprung: vorher)
        }
        if let bezug = Fragefaden.Textbezug(text) {
            if let f = vorher?.nachlesen(bezug) {
                return Auskunft(.unbekannt, faden: f, fortsetzung: true)
            }
            // Ein allgemeines «Ist das belegt?» bestimmt noch keine
            // Aussage. Die drei Fragen gehören genau zu dieser Quelle.
            guard bezug == .aussage, let vorher, vorher.nachfrage == nil,
                  let karte = vorher.karte else { return Auskunft(.unbekannt) }
            let fragen = Quellenweg.nachfragen(karte)
            guard fragen.count == 3 else { return Auskunft(.unbekannt) }
            let wahl = fragen.map { Lesefrage(frage: $0.frage, ort: ort, klasse: klasse) }
            return Auskunft(.unbekannt, lesefragen: wahl, leseursprung: vorher)
        }
        // Der Brotvergleich hat beide Brüche bereits vollständig geprüft.
        // «Vergleiche» allein soll ihn nicht zur freien Kartenauswahl machen.
        if case .gefunden(let treffer) = fund.antwort, treffer.art == .bruchvergleich {
            return Auskunft(fund.antwort, faden: Fragefaden(treffer))
        }
        // Nur vollständig gelesene Bruchaufgaben. «Vergleiche» allein
        // bleibt die Kartenauswahl. Der Brotvergleich steht weiter oben.
        if (try? Bruchwerkstatt(text)) != nil || Bruchwerkstatt.vergleichsfehler(text) != nil {
            return Auskunft(.unbekannt)
        }
        if let vergleich = Kartenvergleich.suchen(text),
           !Wissenskarte.exakterEintrag(text), !exakteLernseite(text, in: fund.antwort) {
            return Auskunft(.unbekannt, vergleich: vergleich)
        }
        let fragen = Quellenweg.fragevorschläge(text)
        if !fragen.isEmpty, !Wissenskarte.exakterEintrag(text), !exakteLernseite(text, in: fund.antwort) {
            let wahl = fragen.map { Lesefrage(frage: $0, ort: ort, klasse: klasse) }
            return Auskunft(.unbekannt, lesefragen: wahl)
        }
        // Ohne aktiven Faden bleibt «Ich verstehe nicht» im Wortschatz.
        let anders = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let wiederholen = ["ich verstehe nicht", "ich verstehe nicht.", "ich verstehe nicht!"].contains(anders)
        if let vorher, let sicht = wiederholen ? Fragefaden.Sicht.anders : Fragefaden.anschluss(text) {
            if let seite = vorher.seite,
               !kantonsseite(seite.lektion) { return Auskunft(.unbekannt) }
            if vorher.wahlfrage != nil { return Auskunft(.unbekannt) }
            return Auskunft(.unbekannt, faden: vorher.wechseln(sicht), fortsetzung: true)
        }
        let unsicher: Bool
        switch fund.antwort {
        case .unbekannt, .ähnlich: unsicher = fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty
        default: unsicher = false
        }
        let wissen = Wissenskarte.suche(text, ähnlich: unsicher)
        if wissen.funde.count == 1, let faden = wissen.funde.first {
            // Eine vollständige Warum- oder Irrtumsfrage hat einen präzisen
            // Beleg. Kein zusätzlicher Zufallstreffer aus der Volltextsuche.
            if faden.sicht != .kurz { return Auskunft(.unbekannt, faden: faden) }
            // Ein genauer Sachbegriff verdrängt beiläufige Treffer aus
            // Aufträgen. Wortpaare und exakte Titel bleiben erreichbar.
            let kandidaten: [Treffer]
            switch fund.antwort {
            case .gefunden(let t): kandidaten = [t]
            case .nachfragen(let t): kandidaten = t
            default: kandidaten = []
            }
            let passend = kandidaten.filter {
                if case .wort = $0.art { return true }
                return Self.teile($0.lektion.titel) == Self.teile(text)
            }
            let antwort: Ergebnis
            if passend.count == 1, let t = passend.first { antwort = .gefunden(t) }
            else if passend.isEmpty { antwort = .unbekannt }
            else { antwort = .nachfragen(passend) }
            return Auskunft(antwort, sprache: fund.sprache, sachwissen: fund.sachwissen, faden: faden)
        }
        // Eine Korrektur ist immer ein Vorschlag. Eine zufällige Fundstelle
        // aus der Lektion darf dabei keine unbestätigte Antwort vortäuschen.
        if !wissen.fragen.isEmpty && Self.teile(text).count > 1 {
            return Auskunft(.unbekannt, vorschläge: wissen.fragen)
        }
        if !wissen.fragen.isEmpty || wissen.funde.count > 1 {
            return Auskunft(fund.antwort, sprache: fund.sprache, sachwissen: fund.sachwissen,
                            stellen: fund.stellen, vorschläge: wissen.fragen + wissen.funde)
        }
        let faden: Fragefaden?
        if case .gefunden(let seite) = fund.antwort { faden = Fragefaden(seite) } else { faden = nil }
        return Auskunft(fund.antwort, sprache: fund.sprache, sachwissen: fund.sachwissen,
                        stellen: fund.stellen, faden: faden)
    }

    // Der Titel «Wetter oder Klima?» öffnet in beiden Kantonen die
    // Lernseite. Ein ausdrücklicher Vergleich bleibt zusätzlich möglich.
    private func exakteLernseite(_ text: String, in antwort: Ergebnis) -> Bool {
        let treffer: [Treffer]
        switch antwort {
        case .gefunden(let t): treffer = [t]
        case .nachfragen(let t): treffer = t
        default: return false
        }
        let titel = Self.teile(text)
        return treffer.contains { Self.teile($0.lektion.titel) == titel }
    }

    private func kantonsseite(_ seite: Lernlektion) -> Bool {
        ort.fächer(stufe: klasse).contains(seite.fach) &&
        Lernmaterial.fachthemen(fach: seite.fach, stufe: seite.stufe, kanton: ort).contains(seite)
    }
}

/// Kurzlebige Navigation ausschliesslich zwischen redaktionellen Karten.
/// Hält keine Suchanfragen, Antworten oder Zeichnungen fest.
public struct Wissensrückweg: Sendable {
    private var pfad = [Fragefaden]()
    public init() {}
    public var vorher: Fragefaden? { pfad.last }
    public var anzahl: Int { pfad.count }

    public mutating func wechseln(von alt: Fragefaden?, zu neu: Fragefaden) {
        guard let alt, let quelle = alt.karte, let ziel = neu.karte,
              Wissensbibliothek.nachID[quelle.id] == quelle,
              Wissensbibliothek.nachID[ziel.id] == ziel else {
            pfad = []
            return
        }
        guard quelle.id != ziel.id else { return }
        if let i = pfad.lastIndex(where: { $0.karte?.id == ziel.id }) {
            pfad.removeSubrange(i...)
        } else {
            pfad.append(alt)
        }
    }

    public mutating func zurück() -> Fragefaden? { pfad.popLast() }
}
