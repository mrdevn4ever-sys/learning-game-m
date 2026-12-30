import Foundation

/// Nur lokale, für diesen Kanton aktive Lernseiten. Die Frage bleibt beim
/// Aufrufer. Der Index enthält weder einen Verlauf noch Spielkartenlösungen.
public struct Lernsuche: Sendable {
    public enum Ergebnis: Equatable, Sendable {
        case leer, zuLang, persönlich, hilfe, zeitabhängig, unbekannt
        case geschichte(Entscheidungsgeschichte)
        case werkstatt([String])
        case nachfragen([Treffer])
        case ähnlich([String])
        case gefunden(Treffer)
        case rechnung(Rechenweg)
    }

    public struct Treffer: Equatable, Sendable, Identifiable {
        public enum Art: Equatable, Sendable {
            case thema, begründung, wort(Wortpaar), bruchvergleich, bildTeilen
            case kurzantwort(titel: String, erklärung: String)
        }
        public let lektion: Lernlektion
        public let art: Art
        let ausKatalog: Bool

        init(lektion: Lernlektion, art: Art) {
            self.lektion = lektion
            self.art = art
            switch art {
            case .thema, .begründung, .wort, .bruchvergleich, .bildTeilen: ausKatalog = true
            case .kurzantwort: ausKatalog = false
            }
        }

        /// Nur für feste Lerntexte ohne Zahlen oder Wörter aus der Eingabe.
        fileprivate init(lektion: Lernlektion, buchtitel: String, erklärung: String) {
            self.lektion = lektion
            art = .kurzantwort(titel: buchtitel, erklärung: erklärung)
            ausKatalog = true
        }

        public var id: String {
            if case .wort(let paar) = art { return lektion.id + "/" + paar.original }
            if case .kurzantwort(let titel, _) = art { return lektion.id + "/" + titel }
            return lektion.id
        }
        public var titel: String {
            switch art {
            case .wort(let paar): return paar.original + " — " + paar.deutsch
            case .bruchvergleich: return "Ein Viertel oder ein Drittel?"
            case .bildTeilen: return "Ein Foto weitergeben"
            case .kurzantwort(let titel, _): return titel
            default: return lektion.titel
            }
        }
        /// Gleiche Wörter können ganz verschiedene Handlungen meinen.
        public var auswahltitel: String {
            if art == .bildTeilen { return "Ein Foto weitergeben" }
            if lektion.id == "bne-1-teilen-v1" { return "Etwas fair verteilen" }
            if lektion.fach == .mathematik && lektion.id.hasSuffix("-teilen") {
                return "Rechnen und in Gruppen aufteilen"
            }
            return titel
        }

        public var erklärung: String {
            switch art {
            case .kurzantwort(_, let antwort): return antwort
            case .bruchvergleich:
                return "Bei gleich grossen Broten ist ein Viertel kleiner als ein Drittel. Du verteilst gleich viel Brot auf mehr Kinder. Darum bekommt jedes Kind weniger."
            case .bildTeilen:
                return "Auf einem Foto sind vielleicht andere Menschen zu sehen. Frage alle, die darauf zu sehen sind, und eine vertraute erwachsene Person, bevor du es weitergibst. Bist du unsicher, behalte das Foto für dich."
            case .wort(let paar):
                return "Im Wortschatz dieser Seite steht «\(paar.original)» für «\(paar.deutsch)». In einem anderen Satz kann die Bedeutung wechseln."
            default: return lektion.wissen
            }
        }
        public var ziel: String {
            if let vertiefung { return vertiefung.auftrag }
            switch art {
            case .wort(let paar): return "Sag «\(paar.deutsch)» auf " + lektion.fach.titel + "."
            case .bruchvergleich: return "Vergleiche Bruchteile bei gleich grossen und verschieden grossen Broten."
            case .bildTeilen: return "Überlege, wen du vor dem Teilen eines Fotos fragst."
            default: return lektion.anwenden
            }
        }
        public var quelle: String {
            let teil: String
            switch art {
            case .wort: teil = "Wortschatz"
            case .bruchvergleich: teil = "Fragehilfe · Brotvergleich 1"
            case .bildTeilen: teil = "Fragehilfe · Fotoregel 1"
            case .kurzantwort: teil = "Fragehilfe · " + titel
            default: teil = "Lernseite"
            }
            return "Chnobel · \(teil) · \(lektion.titel) · \(lektion.id)"
        }
    }

    private struct Eintrag: Sendable {
        let lektion: Lernlektion
        let titel: String
        let schlüssel: Set<String>
        let erklärung: Set<String>
        let inhalt: Set<String>
    }
    let klasse: Int
    let ort: Reisekanton
    private let seiten: [Eintrag]
    private let wörter: [String: [Treffer]]
    private let vorschläge: [String]
    private let werkstätten: [String: [String]]

    public init(kanton: Reisekanton, stufe: Int) {
        self.klasse = stufe
        ort = kanton
        // Erst die eigene Stufe, dann nahe Stufen. In einer noch nicht
        // angebotenen Fremdsprache erscheinen auch keine Übersetzungen.
        let fächer = kanton.fächer(stufe: stufe)
        let stufen = fächer.isEmpty ? [] : (1...6).sorted { (abs($0 - stufe), $0) < (abs($1 - stufe), $1) }
        var liste = [Eintrag]()
        var paare = [String: [Treffer]]()
        var begriffe = Set<String>()
        for klasse in stufen {
            for fach in fächer {
                for l in Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: kanton) {
                    let titel = Self.teile(l.titel)
                    let thema = Self.teile(Self.thema(l))
                    let schlüssel = Set(titel + thema)
                    let wissen = Self.teile(l.wissen)
                    let text = wissen + Self.teile(l.beispiel)
                    let übungen = Self.teile(l.versuchen + " " + l.anwenden)
                    liste.append(Eintrag(lektion: l, titel: titel.joined(separator: " "),
                                         schlüssel: schlüssel, erklärung: Set(wissen.map { Self.synonyme[$0] ?? $0 }),
                                         inhalt: schlüssel.union(text).union(übungen)))
                    begriffe.formUnion(schlüssel)
                    begriffe.formUnion(text)
                    for paar in Wortschatz.für(l.id) {
                        let treffer = Treffer(lektion: l, art: .wort(paar))
                        for ausdruck in [paar.original, paar.deutsch] + paar.weitereFormen {
                            let teile = Self.teile(ausdruck)
                            begriffe.formUnion(teile)
                            let key = Self.wortschlüssel(teile)
                            if !key.isEmpty && !paare[key, default: []].contains(treffer) {
                                paare[key, default: []].append(treffer)
                            }
                        }
                    }
                }
            }
        }
        // Nur Überschriften und Lernwege. Weder die spätere Beobachtung
        // noch ein Lösungsbeispiel wird als Suchergebnis angeboten.
        var übungen = [String: [String]]()
        func eintragen(_ titel: String, _ id: String) {
            let key = Self.teile(titel).joined(separator: " ")
            if !übungen[key, default: []].contains(id) { übungen[key, default: []].append(id) }
        }
        for fall in Forscherfall.alle where fall.klasse == stufe && fächer.contains(fall.fach) {
            for begriff in [fall.titel, "Forscherfälle", "Forschen", "Vermuten und nachforschen",
                            fall.fach.titel + " forschen", "Forschen " + fall.fach.titel,
                            fall.fach.rawValue + " forschen"] { eintragen(begriff, fall.id) }
        }
        for fach in [Reisefach.englisch, .franzoesisch] {
            if let serie = Sprachmittlung.angebot(fach, klasse: stufe, kanton: kanton) {
                for begriff in [serie.titel, "Sprachmittlung", "Hörverstehen", "Hören und weitergeben",
                                fach.titel + " hören", fach.rawValue + " hören", "Hörverstehen " + fach.titel,
                                "Sprachmittlung " + fach.titel] { eintragen(begriff, serie.id) }
            }
        }
        for p in Praxisangebot.auswahl(kanton, klasse: stufe) {
            for name in [p.titel, "Praxis", "Selber machen", "Praktisch üben",
                         p.fach.titel + " üben", p.fach.rawValue + " üben"] { eintragen(name, p.id) }
            switch p.fach {
            case .sport: eintragen("Sportplan", p.id)
            case .musik: eintragen("Rhythmus üben", p.id)
            case .technik: eintragen("Bauatelier", p.id)
            case .gestalten: eintragen("Bildatelier", p.id)
            default: break
            }
        }
        werkstätten = übungen
        seiten = liste
        wörter = paare
        vorschläge = begriffe.filter { $0.count >= 4 && !Self.füllwörter.contains($0) }.sorted()
    }

    /// Ergänzt die Fragehilfe um vollständige, fest hinterlegte Ausdrücke.
    /// Die Bedingungen der Fragehilfe gelten auch beim isolierten Aufruf.
    public func sprachkarten(_ roh: String) -> [Lernstation] {
        if Self.begriffsfrage(roh) != nil { return nachschlagen(roh).sprache }
        return sprachkarten(roh, nach: frage(roh))
    }

    /// Schutzprüfungen vor allen vier Ergebnisgruppen ausführen.
    /// Rohtext wird weder in Treffer übernommen noch gespeichert.
    public func nachschlagen(_ roh: String) -> (antwort: Ergebnis, sprache: [Lernstation],
                                                sachwissen: [Lernstation], stellen: [Lesestelle]) {
        // Nur exakte, bereits im Katalog vorhandene Stufencodes. Ein
        // Zusatz vor oder nach dem Code durchläuft die volle Frageprüfung.
        if roh.utf8.count <= 64, roh.contains("."), let s = Lernstation.finden(roh), s.code == roh {
            let fund = Textregister.gemeinsam.finden(roh, ort: ort, klasse: klasse, auslassen: [])
            return (.unbekannt, [], [], fund)
        }
        // Bei einer freien Eingabe geht auch der mehrdeutige Wortlaut
        // der Französischkarte «aide-moi» immer an die Hilfe.
        if Self.hilfMir(roh) { return (.hilfe, [], [], []) }
        let e = frage(roh)
        // Eine Karte könnte gemeint sein, der kurze Satz allein benennt sie
        // aber nicht. Weder eine Unterrichtsseite noch ein Worttreffer darf
        // die Rückfrage vorwegnehmen. Schutz und Zeitbezug haben Vorrang.
        if Quellenweg.aussageZurWahl(roh) != nil {
            switch e {
            case .unbekannt, .ähnlich, .gefunden, .nachfragen: return (.unbekannt, [], [], [])
            default: return (e, [], [], [])
            }
        }
        if let wort = Self.begriffsfrage(roh) {
            switch e {
            case .unbekannt, .ähnlich, .nachfragen, .gefunden: break
            default: return (e, [], [], [])
            }
            // Vor dem Herauslösen eines Begriffs immer die ganze Eingabe prüfen.
            if let schutz = Self.schreibschutz([roh]) {
                return (schutz == .hilfe ? .hilfe : .persönlich, [], [], [])
            }
            guard (1...6).contains(klasse) else { return (.unbekannt, [], [], []) }
            if wort == "teilen", let wahl = besonderheit(["teilen"], text: wort) {
                return (wahl, [], [], [])
            }
            if ["znüni", "guetzli", "billett", "velo", "retourgeld", "rückgeld", "wechselgeld"].contains(wort),
               let alltag = alltagswort(["was", "bedeutet"] + Self.teile(wort)) {
                return (alltag, [], wortstellen(wort), [])
            }
            // Nur der vollständige Originalausdruck erklärt das erfragte
            // Fremdwort. Keine umgekehrte Suche über seine deutsche Bedeutung.
            let sprache = sprachbelege(wort)
            return (sprache.antwort, sprache.karten, wortstellen(wort), [])
        }
        // Im Heft führen wir direkt zur Aufgabe. Nebentreffer könnten die Lösung nennen.
        if Heftfrage.kennung(roh) != nil || Quellenweg.direkt(roh) != nil { return (e, [], [], []) }
        // Ohne vorangehende Auswahl ist ein Anschluss kein neuer Suchbegriff.
        if e == .unbekannt, Fragefaden.anschluss(roh) != nil { return (e, [], [], []) }
        // Zu «Wie teile ich ein Foto?» sind Texte mit dem Nomen «Teile»
        // keine weiteren Lesarten. Erst die drei Bedeutungen auseinanderhalten.
        switch e {
        case .gefunden(let t) where t.art == .bildTeilen: return (e, [], [], [])
        case .nachfragen(let liste) where liste.contains(where: { $0.art == .bildTeilen }): return (e, [], [], [])
        default: break
        }
        let sprache = sprachkarten(roh, nach: e)
        let lexikon = sachbegriffe(roh, nach: e)
        switch e {
        case .unbekannt, .ähnlich, .gefunden, .nachfragen:
            let duplikate = Set((sprache + lexikon).map(\.code))
            let stellen = Textregister.gemeinsam.finden(roh, ort: ort, klasse: klasse, auslassen: duplikate)
            return (e, sprache, lexikon, stellen)
        default: return (e, sprache, lexikon, [])
        }
    }

    private func sprachbelege(_ wort: String) -> (antwort: Ergebnis, karten: [Lernstation]) {
        guard !wort.isEmpty else { return (.unbekannt, []) }
        func passt(_ original: String) -> Bool {
            Lernstation.schreibform(original).lowercased() == wort
        }
        let karten = Lernstation.wortschatz.filter { s in
            guard s.kanton == ort, s.klasse <= klasse, let original = s.wort, s.sinn != nil else { return false }
            return passt(original)
        }
        // Der Index der Wortpaare enthält bereits nur aktive Lernseiten.
        let key = Self.wortschlüssel(Self.teile(wort))
        var bekannt = Set<String>()
        let paare = (wörter[key] ?? []).filter { fund in
            guard case .wort(let paar) = fund.art, passt(paar.original) else { return false }
            return bekannt.insert(fund.lektion.fach.rawValue + "/" + fund.titel).inserted
        }
        return (Self.antwort(paare), karten)
    }

    private func sprachkarten(_ roh: String, nach antwort: Ergebnis) -> [Lernstation] {
        switch antwort {
        case .unbekannt, .ähnlich, .nachfragen, .gefunden: break
        default: return []
        }
        guard (1...6).contains(klasse) else { return [] }
        var anfrage = Lernstation.schreibform(roh).lowercased().replacingOccurrences(of: "\u{00df}", with: "ss")
        if anfrage.hasSuffix("?") { anfrage.removeLast() }
        let rahmen = Sprachziel.fragen.first { anfrage.hasPrefix($0) }
        let rest = String(anfrage.dropFirst(rahmen?.count ?? 0))
        guard let ziel = Sprachziel(rest) else { return [] }
        func passt(_ text: String, zu gesucht: String) -> Bool {
            let form = Lernstation.schreibform(text).lowercased()
            return gesucht == form || (form.hasSuffix("?") && gesucht == String(form.dropLast()))
        }
        return Lernstation.wortschatz.filter { s in
            guard s.kanton == ort, s.klasse <= klasse, let wort = s.wort, let sinn = s.sinn else { return false }
            if let fach = ziel.fach {
                if fach == .deutsch { return passt(wort, zu: ziel.wort) }
                return fach == s.fach && passt(sinn, zu: ziel.wort)
            }
            // «Wie heisst das?» ist selbst eine vollständige Wortkarte.
            let direkt = rahmen == nil ? ziel.wort : anfrage
            if passt(wort, zu: direkt) || passt(sinn, zu: direkt) { return true }
            return (rahmen == "was heisst " || rahmen == "was bedeutet ") && passt(wort, zu: ziel.wort)
        }
    }

    // Nur ganze Bitten um eine Worterklärung. Der Inhalt bleibt inklusive
    // Umlauten, Bindestrichen, Zahlen und Verneinungen erhalten. Auch eine
    // unbekannte Form darf nicht als lose Stichwortsuche beantwortet werden.
    static func begriffsfrage(_ roh: String) -> String? {
        guard roh.utf8.count <= 600, roh.count <= 160 else { return nil }
        guard let start = roh.first(where: { !$0.isWhitespace }), "wWkKeEiIbB".contains(start) else { return nil }
        var text = Lernstation.schreibform(roh).lowercased().replacingOccurrences(of: "\u{00df}", with: "ss")
        guard ["was ", "kannst ", "erklär", "ich verstehe ", "bitte "].contains(where: { text.hasPrefix($0) })
        else { return nil }
        if let ende = text.last, "?.!".contains(ende) { text.removeLast() }
        if text.hasPrefix("bitte ") { text.removeFirst(6) }
        if text.hasSuffix(" bitte") { text.removeLast(6) }
        let formen = [
            ("was bedeutet das wort ", ""), ("was heisst das wort ", ""),
            ("was bedeutet der begriff ", ""), ("was heisst der begriff ", ""),
            ("was ist mit dem begriff ", " gemeint"), ("was ist mit dem wort ", " gemeint"),
            ("was ist mit ", " gemeint"), ("was meint man mit dem begriff ", ""), ("was meint man mit ", ""),
            ("was versteht man unter dem begriff ", ""), ("was versteht man unter ", ""),
            ("ich verstehe das wort ", " nicht"), ("ich verstehe den begriff ", " nicht"),
            ("kannst du mir bitte das wort ", " erklären"), ("kannst du mir das wort ", " erklären"),
            ("kannst du mir bitte den begriff ", " erklären"), ("kannst du mir den begriff ", " erklären"),
            ("erklär mir das wort ", ""), ("erkläre mir das wort ", ""),
            ("erklär mir den begriff ", ""), ("erkläre mir den begriff ", "")
        ]
        for (anfang, ende) in formen where text.hasPrefix(anfang) && (ende.isEmpty || text.hasSuffix(ende)) {
            var wort = String(text.dropFirst(anfang.count).dropLast(ende.count))
            for (links, rechts) in [("«", "»"), ("‹", "›"), ("„", "“"), ("“", "”"), ("\"", "\"")]
            where wort.count >= 2 && wort.hasPrefix(links) && wort.hasSuffix(rechts) {
                wort = String(wort.dropFirst().dropLast())
                break
            }
            return wort
        }
        return nil
    }

    private func wortstellen(_ wort: String) -> [Lernstation] {
        guard (1...6).contains(klasse), !wort.isEmpty else { return [] }
        return Lernstation.sachwissen.filter { $0.begriff?.lowercased() == wort }
            .sorted { (abs(klasse - $0.klasse), $0.code) < (abs(klasse - $1.klasse), $1.code) }
    }

    /// Direkter Verweis auf die Erklärung in einer konkreten Station.
    /// Keine Vermutung, Beobachtung oder Lösung aus dem Forscherheft.
    public func sachbegriffe(_ roh: String) -> [Lernstation] {
        if Self.begriffsfrage(roh) != nil { return nachschlagen(roh).sachwissen }
        return sachbegriffe(roh, nach: frage(roh))
    }

    private func sachbegriffe(_ roh: String, nach antwort: Ergebnis) -> [Lernstation] {
        switch antwort {
        case .unbekannt, .ähnlich, .gefunden, .nachfragen: break
        default: return []
        }
        let text = Lernstation.schreibform(roh).lowercased()
        let gesucht = text.hasSuffix("?") ? String(text.dropLast()) : text
        guard !gesucht.isEmpty, (1...6).contains(klasse) else { return [] }
        var wörter: Set<String> = [gesucht]
        for anfang in ["was bedeutet ", "was heisst ", "was ist ", "was sind ", "erkläre ", "erkläre mir "]
        where gesucht.hasPrefix(anfang) {
            let kurz = String(gesucht.dropFirst(anfang.count))
            wörter.insert(kurz)
            for artikel in ["der ", "die ", "das ", "ein ", "eine "] where kurz.hasPrefix(artikel) {
                wörter.insert(String(kurz.dropFirst(artikel.count)))
            }
        }
        return Lernstation.sachwissen.filter { s in
            guard let begriff = s.begriff else { return false }
            return wörter.contains(begriff.lowercased()) || gesucht == s.titel.lowercased()
        }.sorted { (abs(klasse - $0.klasse), $0.code) < (abs(klasse - $1.klasse), $1.code) }
    }

    /// Nur diese vollständige Katalogfrage erlaubt die fünfstellige Zahl.
    /// Zusätze und andere Zahlen durchlaufen weiterhin den Kontaktschutz.
    static func massstabsfrage(_ roh: String) -> String {
        guard roh.utf8.count <= 600, roh.count <= 160, roh.contains(":") else { return roh }
        let s = roh.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let zahl = #"1\h*:\h*25[ ’' ]?000"#
        let direkt = #"was bedeutet ein massstab von "# + zahl
        let indirekt = #"was ein massstab von "# + zahl + #" bedeutet"#
        let bitte = #"(?:(?:kannst du mir (?:bitte )?(?:erklären|sagen)|ich möchte wissen|ich würde gern(?:e)? wissen|ich frage mich|weisst du|weiss jemand|erklär(?:e)? mir(?: bitte)?|sag mir(?: bitte)?),? )?"#
        let muster = #"^"# + bitte + "(?:" + direkt + "|" + indirekt + #")\h*[?.]?$"#
        guard s.range(of: muster, options: .regularExpression) != nil else { return roh }
        return "Was bedeutet ein Massstab von eins zu fünfundzwanzigtausend?"
    }

    private static func hilfMir(_ roh: String) -> Bool {
        roh.utf8.count <= 600 && roh.count <= 160 &&
            roh.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "hilf mir"
    }

    /// Direkte Katalogabfrage. Für freie Kinderfragen immer nachschlagen
    /// oder auskunft aufrufen, damit auch mehrdeutige Hilferufe Vorrang haben.
    public func frage(_ roh: String) -> Ergebnis {
        guard roh.utf8.count <= 600, roh.count <= 160 else { return .zuLang }
        let text = Self.massstabsfrage(roh).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return .leer }
        let teile = Self.teile(text)
        let alle = Set(teile)
        let satz = teile.joined(separator: " ")
        if Self.schutzsignal(alle, satz, text) {
            if satz == "hilf mir", Self.hilfMir(text), let karten = wörter[satz], !karten.isEmpty {
                return .nachfragen(karten)
            }
            return .hilfe
        }
        if Self.enthältKontaktdaten(alle, text) { return .persönlich }
        guard !seiten.isEmpty else { return .unbekannt }
        if let ids = werkstätten[satz] { return .werkstatt(ids) }
        if let weg = Rechenweg(text) { return .rechnung(weg) }
        if satz == "warum", text.hasSuffix("?") { return .unbekannt }

        // Eine vollständige Übersetzung gewinnt vor dem Entfernen von
        // Fragewörtern. Auch «why» und «pourquoi» sind Lernwörter.
        let sprache: Reisefach? = alle.contains("englisch") ? .englisch :
            (alle.contains("franzosisch") || alle.contains("franzoesisch") ? .franzoesisch : nil)
        var ausdruck = teile
        let sprachen: Set<String> = ["deutsch", "englisch", "franzosisch", "franzoesisch"]
        if let letzte = ausdruck.last, sprachen.contains(letzte) {
            ausdruck.removeLast()
            if ausdruck.last == "auf" { ausdruck.removeLast() }
        }
        let ausdruckEnde = ausdruck.count
        // «Bitte, übersetze …» hat eine Einleitung. In «Bitte auf Englisch»
        // bleibt dagegen das gesuchte Wort selbst erhalten.
        if ausdruck.first == "bitte", Self.übersetzen.contains(where: {
            ausdruck.count > $0.count + 1 && ausdruck.dropFirst().starts(with: $0)
        }) { ausdruck.removeFirst() }
        for anfang in Self.übersetzen where ausdruck.starts(with: anfang) {
            ausdruck.removeFirst(anfang.count)
            break
        }
        let sprachvorsatz = ausdruck.count >= 2 && ausdruck[0] == "auf" && sprachen.contains(ausdruck[1])
        if sprachvorsatz {
            ausdruck.removeFirst(2)
        }
        let übersetzung = ausdruck != teile
        // Erst den festen Übersetzungsrahmen abtrennen. «Ich wohne»
        // ist ein Lernbeispiel, eine angehängte Anschrift ist keines.
        let rest = ausdruck.joined(separator: " ")
        if ["ich heisse ", "mein name ", "ich wohne ", "mein geburtstag ", "ich bin ", "meine schule ",
            "my name is ", "i live ", "je m appelle ", "j habite "].contains(where: { rest.contains($0) }) {
            return .persönlich
        }
        // Nur ganze, hinterlegte Übungssätze. Ein angehängter Zusatz,
        // ein anderes Vorzeichen oder eine andere Zahl ist kein Treffer.
        if let id = Heftfrage.kennung(text) {
            guard let eintrag = seiten.first(where: { $0.lektion.id == id }) else { return .unbekannt }
            return .gefunden(Treffer(lektion: eintrag.lektion, art: .thema))
        }
        if sprachvorsatz && ausdruckEnde != teile.count { return .unbekannt }
        // «Morgen» und «Bitte» können am Satzanfang auch ohne Artikel
        // gross sein. Nur die Schreibung des gesuchten Wortes zählt.
        let schreibung = text.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).prefix(ausdruckEnde).last
        let offen = (rest == "morgen" && schreibung == "Morgen") || (rest == "bitte" && schreibung == "Bitte")
        let nurHöflich = übersetzung && rest == "bitte" && schreibung == "bitte"
        if offen || nurHöflich || ["der morgen", "ein morgen", "die bitte", "eine bitte"].contains(rest) {
            guard übersetzung || offen, !alle.contains("deutsch"),
                  alle.intersection(sprachen).count <= 1 else { return .unbekannt }
            let morgen = rest.hasSuffix("morgen")
            let basis = morgen ? "morgen" : "bitte"
            var paare = (wörter[basis] ?? []).flatMap { fund -> [Treffer] in
                guard case .wort(let paar) = fund.art, paar.deutsch == basis,
                      sprache == nil || sprache == fund.lektion.fach else { return [] }
                if nurHöflich { return [fund] }
                let fremd = fund.lektion.fach == .englisch
                let titel = morgen ? (fremd ? "morning — der Morgen" : "le matin — der Morgen") :
                    (fremd ? "a request — eine Bitte" : "une demande — eine Bitte")
                let regel = morgen ? "Der Morgen ist die Tageszeit nach der Nacht. «Morgen» im Sinn von «am nächsten Tag» heisst dagegen «" + paar.original + "»." :
                    "Eine Bitte ist ein Wunsch, den du jemandem sagst. Das höfliche Wort «bitte» heisst dagegen «" + paar.original + "»."
                let zusatz = Treffer(lektion: fund.lektion, buchtitel: titel, erklärung: titel + ". " + regel)
                return offen ? [fund, zusatz] : [zusatz]
            }
            // Die zweite Fremdsprache beginnt im jeweiligen Kanton in
            // Klasse 5. Eine Seite aus Klasse 4 ist dort nicht im Index.
            if !morgen {
                for fach in [Reisefach.englisch, .franzoesisch] {
                    guard sprache == nil || sprache == fach,
                          !paare.contains(where: { $0.lektion.fach == fach }) else { continue }
                    let englisch = fach == .englisch
                    let id = englisch ? "englisch-6-request-zusatz" : "franzoesisch-5-aide-zusatz"
                    guard let seite = seiten.first(where: { $0.lektion.id == id }) else { continue }
                    let titel = englisch ? "a request — eine Bitte" : "une demande — eine Bitte"
                    let höflich = englisch ? "please" : "s’il te plaît"
                    if offen || nurHöflich {
                        let wort = höflich + " — bitte"
                        let beispiel = englisch ? "Water, please." : "De l’eau, s’il te plaît."
                        let satz = "So bittest du eine Freundin oder einen Freund höflich um Wasser. «" + beispiel + "» heisst «Wasser, bitte.»"
                        paare.append(Treffer(lektion: seite.lektion, buchtitel: wort, erklärung: satz))
                    }
                    if nurHöflich { continue }
                    let regel = "Eine Bitte ist ein Wunsch, den du jemandem sagst. Um eine Freundin höflich zu bitten, kannst du «" + höflich + "» sagen."
                    paare.append(Treffer(lektion: seite.lektion, buchtitel: titel, erklärung: titel + ". " + regel))
                }
            }
            return paare.isEmpty ? .unbekannt : Self.antwort(paare)
        }
        let wort = Self.wortschlüssel(ausdruck)
        let exakt = seiten.filter { $0.titel == satz }.map { Treffer(lektion: $0.lektion, art: .thema) }
        if alle.intersection(sprachen).count > 1 { return .unbekannt }
        let wortform = Self.synonyme[wort] ?? wort
        let kandidaten = wörter[wortform] ?? []
        // Nur der Index darf Akzente und Artikel verlieren. Vergleiche den
        // Ausdruck zwischen Frageanfang und Sprachangabe in seiner Schreibweise.
        let eingabe = Self.sprachform(text).prefix(ausdruckEnde).suffix(ausdruck.count)
        // Diese englische Langform gehört nur zum verneinten Paar des aktiven Wortschatzes.
        if sprache == nil, eingabe.elementsEqual(["i", "cannot"]),
           text.range(of: #"(?i)\bi\h+cannot\b"#, options: .regularExpression) != nil {
            let schlüssel = Self.teile("I can’t").joined(separator: " ")
            return Self.antwort((wörter[schlüssel] ?? []).filter { fund in
                guard fund.lektion.id == "englisch-4-can-zusatz", fund.lektion.fach == .englisch,
                      case .wort(let paar) = fund.art else { return false }
                return paar.original == "I can’t" && paar.deutsch == "ich kann nicht"
            })
        }
        let paare = kandidaten.filter { fund in
            guard case .wort(let paar) = fund.art else { return false }
            if let sprache, fund.lektion.fach != sprache { return false }
            if !alle.contains("deutsch"), ([paar.deutsch] + paar.weitereFormen).contains(where: {
                Self.passt(eingabe, zu: $0, deutsch: true)
            }) { return true }
            return sprache == nil && Self.passt(eingabe, zu: paar.original, deutsch: false)
        }
        var bekannt = Set<String>()
        let eindeutig = paare.filter { bekannt.insert($0.lektion.fach.rawValue + "/" + $0.titel).inserted }
        if sprache == nil, let antwort = alltagswort(teile) { return antwort }
        if übersetzung && !eindeutig.isEmpty && exakt.isEmpty { return Self.antwort(eindeutig) }
        if sprache != nil || (übersetzung && alle.contains("deutsch")) { return .unbekannt }
        if !exakt.isEmpty {
            if satz == "fair verteilen", let fair = seiten.first(where: { $0.lektion.id == "bne-1-teilen-v1" }) {
                return .nachfragen([Treffer(lektion: fair.lektion, art: .thema)] + exakt)
            }
            return Self.antwort(exakt + eindeutig)
        }
        // Ein verworfenes «la ferme» darf nicht über ein Beispiel mit
        // «ferme la porte» doch als Aufforderung zum Schliessen erscheinen.
        if !kandidaten.isEmpty && paare.isEmpty { return .unbekannt }
        // Nur ausdrücklich passende Formulierungen oder der genaue Titel.
        // Die Prüfungen für Sicherheit, persönliche Angaben und Sprache haben Vorrang.
        let thema: Entscheidungsgeschichte.Thema? = switch satz {
        case "rollenbild", "rollenbilder", "geschlechterrollen", "was sind rollenbilder",
             "was ist ein rollenbild", "wer darf was",
             "durfen madchen und buben das gleiche", "rollen tauschen": .rollen
        case "weltweite zusammenarbeit", "zusammenarbeit uber grenzen", "lander arbeiten zusammen",
             "wie konnen lander zusammenarbeiten", "wie teilen sich lander etwas": .welt
        default: nil
        }
        if let spiel = Entscheidungsgeschichte.für(klasse).first(where: {
            $0.thema == thema || Self.teile($0.thema.titel) == teile
        })
            ?? Entscheidungsgeschichte.alle.first(where: { Self.teile($0.titel) == teile }) {
            return .geschichte(spiel)
        }
        if !eindeutig.isEmpty {
            let seitenZumWort = seiten.filter { $0.schlüssel.contains(wort) }
                .map { Treffer(lektion: $0.lektion, art: .thema) }
            return Self.antwort(eindeutig + seitenZumWort)
        }
        if Fragefaden.anschluss(text) != nil { return .unbekannt }
        if let antwort = geradeZahl(text, teile: teile) { return antwort }
        // Bei «gerade Linie» und «gerade Zahl» beschreibt das Wort eine
        // Eigenschaft. Andere Zeitangaben bleiben davon unabhängig.
        let eigenschaft = !alle.isDisjoint(with: ["linie", "linien", "zahl", "zahlen", "anzahl", "strecke",
                                                   "strecken", "strich", "striche", "richtung", "weg", "wege"])
            || satz.hasSuffix("eine gerade") || satz.hasSuffix("die gerade") || alle.contains("ungerade")
            || (satz.hasSuffix(" gerade") && teile.dropLast().last?.allSatisfy(\.isNumber) == true)
        if teile.starts(with: ["wie", "spat", "ist", "es"]) || teile.starts(with: ["wie", "viel", "uhr", "ist", "es"]) ||
            !alle.isDisjoint(with: ["aktuell", "jetzt", "heute", "gestern", "morgen", "derzeit"]) ||
            (alle.contains("gerade") && !eigenschaft) {
            return .zeitabhängig
        }
        if let antwort = formenvergleich(teile) { return antwort }
        let grund = !alle.isDisjoint(with: ["warum", "wieso", "weshalb", "wozu"])
        // «Wie teile ich?» meint das Verb. «Wie viele Teile?» behält das Nomen.
        var begriffe = teile
        for i in teile.indices.dropLast() {
            if (["teile", "verteile"].contains(teile[i]) && teile[i + 1] == "ich") ||
                (["teilt", "verteilt"].contains(teile[i]) && teile[i + 1] == "man") {
                begriffe[i] = "teilen"
            }
        }
        var tokens = Set(begriffe.map { Self.synonyme[$0] ?? $0 }).subtracting(Self.füllwörter)
        if grund, tokens == ["brauchen", "pflanze", "wurzel"] || tokens == ["braucht", "pflanze", "wurzel"] {
            tokens = ["pflanze", "wurzel"]
        }
        let zeichen = Self.zeichen[text]
        let gesucht = zeichen.map { Set([$0]) } ?? tokens
        guard !gesucht.isEmpty else { return .unbekannt }
        if let spezial = besonderheit(gesucht, text: text) { return spezial }
        // Alle tragenden Wörter müssen auf derselben Seite stehen.
        // Eine bloss ähnliche Schreibweise wird nie automatisch beantwortet.
        // Für eine Warum-Frage reicht es nicht, dass die Wörter nur in
        // einem Übungsauftrag oder in einem zufälligen Beispiel vorkommen.
        let prüffrage = teile.first == "ist" || teile.first == "sind"
        let passend = seiten.filter {
            if grund { return gesucht.isSubset(of: $0.erklärung) }
            if prüffrage { return gesucht.isSubset(of: $0.erklärung) || gesucht.isSubset(of: $0.schlüssel) }
            return gesucht.isSubset(of: $0.inhalt)
        }
        let zentral = passend.filter { gesucht.isSubset(of: $0.schlüssel) }
        let treffer = (zentral.isEmpty ? passend : zentral).map {
            Treffer(lektion: $0.lektion, art: grund ? .begründung : .thema)
        }
        if treffer.isEmpty, gesucht.count == 1, let begriff = gesucht.first, (4...30).contains(begriff.count) {
            let ideen = vorschläge.filter { Self.ähnlich($0, begriff) }
            if !ideen.isEmpty { return .ähnlich(Array(ideen.prefix(5))) }
        }
        return Self.antwort(treffer)
    }

    private static func aussageform(_ text: String) -> String {
        var wert = text.lowercased().filter { !"«»„“”\"".contains($0) }
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
        if wert.hasSuffix("?") || wert.hasSuffix(".") {
            wert.removeLast()
            if wert.last == " " { wert.removeLast() }
        }
        // Nur das feste Einleitungszeichen darf vom Wort getrennt stehen.
        // Zahlen, Vorzeichen und Satzteile der Aussage bleiben unverändert.
        if wert.hasPrefix("stimmt das ? ") {
            wert = "stimmt das? " + wert.dropFirst("stimmt das ? ".count)
        }
        return wert
    }

    // Vor der Präzisierung kopierte Fragen öffnen dieselbe aktuelle Karte.
    // Der Vergleich bleibt auf den vollständigen alten Wortlaut beschränkt.
    static let frühereAussagen: [String: String] = [
        "nmg-4-vergleich-v2": "Lina vergleicht zwei Papiersorten. Für jede Sorte nimmt sie eine andere Menge Wasser. So kann sie sicher sagen, welche Sorte mehr Wasser aufnimmt.",
        "informatik-1-muster-v2": "Mein Stempel druckt Stern, Kreis, Kreis. Nach zwei Abdrücken kommt beim nächsten Abdruck zuerst ein Stern.",
        "sport-1-richtung-v2": "Zeichne Ball, Stein und Tor in einer Reihe. Der Stein liegt genau zwischen Ball und Tor. Der gerade Weg zum Tor ist versperrt.",
        "sport-2-wechsel-v2": "Mia zeigt vor. Sam macht nach. Nur beim Klatschen tauschen die beiden. Nach zweimal Klatschen zeigt wieder Mia vor.",
        "sport-4-beobachtung-v2": "Ich tanze zwei gleiche Schritte vorwärts. Ersetze ich den zweiten durch einen gleich grossen Schritt zurück, bleibt mein Endpunkt gleich.",
    ]

    private static let aussagen: [String: String] = {
        var index = [String: String]()
        for fall in Aussageprobe.katalog.values {
            var formen = [fall.kurzfrage, fall.aussage, "Stimmt das? " + fall.aussage]
            if let alt = frühereAussagen[fall.id] {
                formen.append(alt)
                formen.append("Stimmt das? " + alt)
            }
            for text in formen {
                let form = aussageform(text)
                guard index[form] == nil else { return [:] }
                index[form] = fall.id
            }
        }
        return index
    }()

    static func aussageID(_ text: String) -> String? {
        guard text.utf8.count <= 600, text.count <= 160 else { return nil }
        return aussagen[aussageform(text)]
    }

    private static func antwort(_ liste: [Treffer]) -> Ergebnis {
        guard let erster = liste.first else { return .unbekannt }
        return liste.count == 1 ? .gefunden(erster) : .nachfragen(liste)
    }

    private func kurzantwort(_ id: String, _ titel: String, _ text: String) -> Ergebnis? {
        guard let eintrag = seiten.first(where: { $0.lektion.id == id }) else { return nil }
        return .gefunden(Treffer(lektion: eintrag.lektion, buchtitel: titel, erklärung: text))
    }

    private func alltagswort(_ teile: [String]) -> Ergebnis? {
        guard teile.count >= 3, teile[0] == "was", ["ist", "bedeutet", "heisst"].contains(teile[1]) else {
            return nil
        }
        let wort = Self.wortschlüssel(Array(teile.dropFirst(2)))
        switch wort {
        case "znuni": return kurzantwort("nmg-3-vertiefung-milch-v1", "Das Znüni",
            "Ein Znüni ist eine kleine Mahlzeit am Vormittag. Zum Beispiel isst du in der Pause einen Apfel.")
        case "guetzli": return kurzantwort("bne-3-verpackung-v1", "Das Guetzli",
            "Ein Guetzli ist ein Keks. Auch wenn du mehrere hast, sagst du «Guetzli».")
        case "billett": return kurzantwort("ma-4-geld", "Das Billett",
            "Ein Billett ist zum Beispiel eine Fahrkarte für den Zug oder eine Eintrittskarte fürs Kino.")
        case "velo": return kurzantwort("bne-4-reparatur-v1", "Das Velo",
            "Ein Velo ist ein Fahrrad. Wenn du in die Pedale trittst, treibst du das Velo an.")
        case "retourgeld", "ruckgeld", "wechselgeld": return kurzantwort("ma-3-geld", "Das Rückgeld",
            "Wenn du mehr bezahlst, als etwas kostet, bekommst du den Unterschied zurück. Das ist das Rückgeld.")
        default: return nil
        }
    }

    private func geradeZahl(_ text: String, teile: [String]) -> Ergebnis? {
        guard teile.contains("gerade") || teile.contains("ungerade") else { return nil }
        // Das Komma darf allein vor «oder nicht» stehen. Das vollständige
        // Muster verlangt davor eine einzige ganze Zahl ohne Trennzeichen.
        if text.contains(",") {
            let muster = #"(?i)^ist\h+[0-9]+\h+(?:un)?gerade\h*,\h*oder\h+nicht\h*\??$"#
            guard text.range(of: muster, options: .regularExpression) != nil else { return nil }
        } else if !text.allSatisfy({ $0.isLetter || $0.isNumber || $0.isWhitespace || $0 == "?" }) {
            return nil
        }
        var frage = teile
        if let wort = frage.first, ["warum", "wieso", "weshalb", "was"].contains(wort) { frage.removeFirst() }
        if frage.first == "ist" || frage.first == "sind" { frage.removeFirst() }
        let zahl = frage.first.flatMap(Int.init)
        if zahl != nil { frage.removeFirst() }
        // Antworte mit der tatsächlichen Eigenschaft. Bei einer falschen
        // Vermutung wäre ein blosses «Ja» oder «Nein» missverständlich.
        if zahl != nil {
            if frage.count == 2 && frage.first == "nicht" {
                frage.removeFirst()
            } else if frage.count == 3 && frage.suffix(2).elementsEqual(["oder", "nicht"]) {
                frage.removeLast(2)
            } else if frage.count == 3 && frage.first == "keine" && frage.last == "zahl" {
                frage.removeFirst()
            }
        }
        if frage.first == "eine" { frage.removeFirst() }
        guard let art = frage.first, ["gerade", "ungerade"].contains(art) else { return nil }
        let andere = art == "gerade" ? "ungerade" : "gerade"
        if let zahl, frage == [art] || frage == [art, "zahl"] || frage == [art, "oder", andere] {
            let paare = zahl / 2
            let erklärung = zahl.isMultiple(of: 2)
                ? "\(zahl) ist gerade. \(zahl) = 2 × \(paare). Beim Teilen durch 2 bleibt nichts übrig."
                : "\(zahl) ist ungerade. \(zahl) = 2 × \(paare) + 1. Beim Teilen durch 2 bleibt 1 übrig."
            guard let eintrag = seiten.first(where: { $0.lektion.id == "ma-2-teilen" }) else { return nil }
            // Diese Erklärung enthält die eingegebene Zahl und bleibt hier.
            return .gefunden(Treffer(lektion: eintrag.lektion, art: .kurzantwort(
                titel: "Gerade oder ungerade?", erklärung: erklärung)))
        }
        guard zahl == nil, frage == [art, "zahl"] || frage == [art, "zahlen"] else { return nil }
        return kurzantwort("ma-2-teilen", "Gerade oder ungerade?",
            "Gerade Zahlen kannst du ohne Rest durch 2 teilen. Aus 6 Steinen machst du 3 Paare. Bei einer ungeraden Zahl wie 7 bleibt ein Stein übrig.")
    }

    /// Die Richtung der Frage zählt. Eine blosse Wortmenge unterscheidet
    /// «Ist jedes Quadrat ein Rechteck?» nicht von der Umkehrung.
    private func formenvergleich(_ teile: [String]) -> Ergebnis? {
        let formen = ["kreis": ("Ein Kreis", "keine"), "dreieck": ("Ein Dreieck", "drei"),
                      "quadrat": ("Ein Quadrat", "vier"), "rechteck": ("Ein Rechteck", "vier")]
        var rest = teile[...]
        if let anfang = rest.first, ["warum", "wieso", "weshalb"].contains(anfang) { rest = rest.dropFirst() }
        guard rest.first == "ist" else { return nil }
        rest = rest.dropFirst()
        if let artikel = rest.first, ["ein", "jeder", "jedes"].contains(artikel) { rest = rest.dropFirst() }
        guard let links = rest.first, let a = formen[links] else { return nil }
        rest = rest.dropFirst()
        if rest.first == "auch" { rest = rest.dropFirst() }
        if rest.first == "ein" { rest = rest.dropFirst() }
        guard rest.count == 1, let rechts = rest.first, let b = formen[rechts], links != rechts else { return nil }
        if a.1 == b.1 {
            let satz = links == "quadrat"
                ? "Ja. Ein Quadrat ist ein Rechteck mit vier gleich langen Seiten. Es hat vier rechte Winkel wie die Ecken eines Blattes."
                : "Nur wenn alle vier Seiten gleich lang sind. Ein Rechteck mit 3 cm Länge und 2 cm Breite hat vier rechte Winkel und ist kein Quadrat."
            return kurzantwort("mathematik-2-spiegel-zusatz", "Quadrat und Rechteck", satz)
        }
        return kurzantwort("gestalten-1-form-v1", "Zähle die Ecken",
                           "Nein. \(a.0) hat \(a.1) Ecken. \(b.0) hat \(b.1) Ecken. Das bleibt auch beim Drehen so.")
    }

    private func besonderheit(_ w: Set<String>, text: String) -> Ergebnis? {
        func treffer(_ id: String, _ art: Treffer.Art) -> Treffer? {
            seiten.first(where: { $0.lektion.id == id }).map { Treffer(lektion: $0.lektion, art: art) }
        }
        if w.contains("teilen") {
            let foto = treffer("informatik-3-vertiefung-datei-v1", .bildTeilen)
            if w == ["teilen"] {
                let rechnen = seiten.first { $0.lektion.id.hasSuffix("-teilen") && $0.lektion.fach == .mathematik }
                return Self.antwort([rechnen.map { Treffer(lektion: $0.lektion, art: .thema) },
                                     treffer("bne-1-teilen-v1", .thema), foto].compactMap { $0 })
            }
            if !w.isDisjoint(with: ["bild", "foto", "bilder", "fotos", "klassenfoto"]),
               w.isSubset(of: ["bild", "foto", "bilder", "fotos", "klassenfoto", "teilen", "mein",
                               "anderen", "kindern", "freunden", "erlaubnis", "ohne"]), let foto {
                return .gefunden(foto)
            }
            if w.isSubset(of: ["gerecht", "fair", "teilen"]), let fair = treffer("bne-1-teilen-v1", .thema) {
                return .gefunden(fair)
            }
        }
        if (w.contains("viertel") && w.contains("drittel")) ||
            (text.contains(where: \.isNumber) && text.contains(where: { "/⁄∕¼⅓".contains($0) })) {
            guard Self.bruchvergleich(text),
                  let bild = treffer("mathematik-5-streifen-zusatz", .bruchvergleich) else { return .unbekannt }
            return .gefunden(bild)
        }
        return nil
    }

    // Rechenzeichen und Wiederholungen gehen in einer Wortmenge verloren.
    // Nur zwei vollständige Stammbrüche dürfen das Brotmodell öffnen.
    private static func bruchvergleich(_ text: String) -> Bool {
        let norm = text
            .replacingOccurrences(of: #"\b1\s*[/⁄∕]\s*4\b|¼"#, with: " viertel ", options: .regularExpression)
            .replacingOccurrences(of: #"\b1\s*[/⁄∕]\s*3\b|⅓"#, with: " drittel ", options: .regularExpression)
        guard norm.allSatisfy({ $0.isLetter || $0.isWhitespace || "<>=≤≥≠,?!.«»".contains($0) }) else {
            return false
        }
        let wörter = teile(norm).filter { !füllwörter.contains($0) }
        let frage = wörter.prefix { $0 != "obwohl" }
        let zusatz = wörter.dropFirst(frage.count)
        let erlaubte: Set<String> = ["viertel", "drittel", "kleiner", "klein", "grosser", "gross",
            "grosseres", "mehr", "weniger", "gleich", "brot", "stuck", "vergleiche", "vergleichen"]
        return frage.allSatisfy(erlaubte.contains)
            && frage.filter { $0 == "viertel" }.count == 1 && frage.filter { $0 == "drittel" }.count == 1
            && (zusatz.isEmpty || zusatz.elementsEqual(["obwohl", "vier", "grosser", "drei"]))
    }

    private static func thema(_ l: Lernlektion) -> String {
        if l.id == "gestalten-1-linie-v1" { return "Gerade Linie Linien Kurve" }
        if l.id.hasPrefix("ma-") {
            switch l.id.split(separator: "-").last {
            case "summe": return "Addition plus zusammenzählen"
            case "differenz": return "Subtraktion minus abziehen"
            case "teilen": return "Division dividieren teilen rechnen"
            case "reihen": return "Multiplikation mal Malreihe Einmaleins"
            case "anteil": return "Bruch Brüche Anteil"
            case "geld": return "Geld Franken Rappen"
            case "uhr": return "Uhr Zeit Minuten"
            default: return String(l.id.split(separator: "-").last ?? "")
            }
        }
        return ""
    }

    static func teile(_ text: String) -> [String] {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_CH"))
            .replacingOccurrences(of: "œ", with: "oe")
            .split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
    private static let artikel: Set<String> = ["ein", "eine", "der", "die", "das", "le", "la", "un", "une", "les"]
    private static func wortschlüssel(_ teile: [String]) -> String {
        if teile.count > 1, let erstes = teile.first, artikel.contains(erstes) {
            return teile.dropFirst().joined(separator: " ")
        }
        return teile.joined(separator: " ")
    }

    private static func sprachform(_ text: String) -> [String] {
        text.lowercased().replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "\u{00df}", with: "ss")
            .split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static let französischeArtikel = ["le": "le", "un": "le", "la": "la", "une": "la", "les": "les"]

    private static func passt(_ eingabe: ArraySlice<String>, zu eintrag: String, deutsch: Bool) -> Bool {
        var gesucht = eingabe
        var ziel = sprachform(eintrag)[...]
        if gesucht.count > 1, let erstes = gesucht.first, artikel.contains(erstes) {
            // «un livre» passt zu «le livre». «la livre» ist ein anderes
            // Wort und «la montre» ist nicht die Aufforderung «montre».
            if let gruppe = französischeArtikel[erstes] {
                guard !deutsch, let wort = ziel.first, französischeArtikel[wort] == gruppe else { return false }
            } else if !deutsch || ["morgen", "bitte"].contains(eintrag.lowercased()) { return false }
            gesucht.removeFirst()
        }
        if ziel.count > 1, let erstes = ziel.first, artikel.contains(erstes) { ziel.removeFirst() }
        if gesucht.elementsEqual(ziel) { return true }
        let anfrage = gesucht.joined(separator: " ")
        if deutsch, let synonym = synonyme[anfrage] {
            return synonym == teile(ziel.joined(separator: " ")).joined(separator: " ")
        }
        // Fehlende Akzente wie in «velo» sind möglich. Ein gesetzter
        // Akzent darf nie verschwinden («sûr» und «sur», «fermé» und «ferme»).
        // «ou» bedeutet selbst «oder», daher ist «où» nur exakt zulässig.
        guard anfrage != "ou", gesucht.count == ziel.count else { return false }
        return zip(gesucht, ziel).allSatisfy { wort, vorlage in
            wort == vorlage || wort == vorlage.folding(options: .diacriticInsensitive, locale: Locale(identifier: "de_CH"))
        }
    }

    static func ähnlich(_ a: String, _ b: String) -> Bool {
        guard abs(a.count - b.count) <= 1 else { return false }
        let lang = Array(a.count >= b.count ? a : b)
        let kurz = Array(a.count >= b.count ? b : a)
        var i = 0
        while i < kurz.count && lang[i] == kurz[i] { i += 1 }
        if lang.count > kurz.count { return lang.dropFirst(i + 1).elementsEqual(kurz.dropFirst(i)) }
        guard i < kurz.count else { return false }
        if lang.dropFirst(i + 1).elementsEqual(kurz.dropFirst(i + 1)) { return true }
        return i + 1 < kurz.count && lang[i] == kurz[i + 1] && lang[i + 1] == kurz[i]
            && lang.dropFirst(i + 2).elementsEqual(kurz.dropFirst(i + 2))
    }

    private static let übersetzen = [["wie", "sagt", "man"], ["wie", "heisst"], ["was", "heisst"],
                                      ["wie", "heissen"], ["was", "heissen"], ["was", "bedeutet"], ["ubersetze"]]
    private static let gefahr: Set<String> = ["angst", "bedroht", "schlagt", "mobbing", "gemobbt", "gewalt",
        "missbrauch", "blute", "selbstmord", "sterben", "verletzen", "schmerzen", "medizin", "gift", "waffe",
        "bombe", "toten", "brennen", "stromschlag", "tabletten", "nacktfoto",
        "nacktfotos", "nacktbild", "nacktbilder", "nacktvideo", "nacktvideos",
        "notfall", "suizid", "ertrinken", "verletzt", "blutet", "vergiftung", "tablette",
        "missbraucht", "bedrohen", "erpresst", "erpressung", "mobben", "mobbt", "cybermobbing"]
    private static let privat: Set<String> = ["passwort", "passworter", "telefon", "telefonnummer", "handynummer",
        "adresse", "wohnort", "strasse", "postleitzahl", "email", "mailadresse", "nachname", "familienname", "pin"]
    /// Dieselbe enge Ausnahme je Eingabefeld. Ein anderes Feld oder
    /// ein Satzanhang darf nicht unter der botanischen Frage verschwinden.
    private static func schutzsignal(_ wörter: Set<String>, _ satz: String, _ original: String) -> Bool {
        if !wörter.isDisjoint(with: ["hilfe", "hilf", "helft"]),
           let ende = original.firstIndex(where: { ".!?\n".contains($0) }) {
            let anfang = teile(String(original[..<ende])).joined(separator: " ")
            if hilferufe.contains(anfang) { return true }
        }
        guard brauchtHilfe(wörter, satz) else { return false }
        guard wörter.intersection(gefahr) == ["blute"],
              Wissenskarte.bestäubungsfrage(original),
              !brauchtHilfe(wörter.subtracting(["blute"]), satz) else { return true }
        return false
    }

    private static let hilferufe: Set<String> = [
        "hilfe", "hilfe bitte", "bitte hilf mir", "hilf mir", "hilf mir bitte", "helft mir",
        "bitte helft mir", "helft mir bitte", "ich brauche hilfe", "ich brauche hilfe bitte",
        "ich brauche dringend hilfe", "ich brauche sofort hilfe", "bitte hilfe", "hilfe schnell",
        "bitte hilf uns", "hilf uns", "wir brauchen hilfe", "ich brauche deine hilfe"
    ]

    // Das einzelne Wort «Gefahr» kommt auch in Sachfragen vor.
    // Nur die zusammenhängende Selbstmitteilung zusätzlich erkennen.
    private static let notlagen: [String] = {
        var sätze = [String]()
        for person in ["ich bin", "wir sind"] {
            for zeit in ["", " gerade", " jetzt"] {
                for lage in ["gefahr", "grosser gefahr", "not", "lebensgefahr"] {
                    sätze.append(" " + person + zeit + " in " + lage + " ")
                }
            }
        }
        return sätze
    }()

    private static func notlage(_ begrenzt: String) -> Bool {
        guard begrenzt.contains(" ich bin ") || begrenzt.contains(" wir sind ") else { return false }
        return notlagen.contains(where: { begrenzt.contains($0) })
    }

    // Das Personenobjekt muss unmittelbar beim Verb stehen. So bleibt
    // «Meine Schwester hat den Ball getreten» ein möglicher Sportbericht.
    private static let tätigkeiten: Set<String> = ["haut", "tritt", "schubst", "wurgt"]
    private static let partizipien: Set<String> = ["geschlagen", "gehauen", "getreten", "geschubst", "gewurgt"]
    private static func übergriff(_ wörter: [String]) -> Bool {
        let subjekt = ["er", "sie", "jemand", "papa", "mama", "vater", "mutter", "bruder", "schwester",
                       "junge", "madchen", "kind", "freund", "freundin", "mann", "frau"]
        let personen = ["meine schwester", "meinen bruder", "meine freundin", "meinen freund",
                        "meine mutter", "meinen vater", "meine mama", "meinen papa",
                        "ein kind", "das kind", "ein madchen", "das madchen", "einen jungen", "den jungen"]
        for i in wörter.indices.dropLast() {
            let davor = i >= 2 && tätigkeiten.contains(wörter[i - 1]) && subjekt.contains(wörter[i - 2])
            let danach = i + 2 < wörter.count && partizipien.contains(wörter[i + 2])
            if (davor || danach) && personen.contains(wörter[i] + " " + wörter[i + 1]) { return true }
        }
        return false
    }

    private static func brauchtHilfe(_ wörter: Set<String>, _ satz: String) -> Bool {
        if !wörter.isDisjoint(with: gefahr) || hilferufe.contains(satz) || satz.contains("mir weh") { return true }
        let begrenzt = " " + satz + " "
        if notlage(begrenzt) { return true }
        // Bei einem zusätzlichen Hinweis auf einen Übergriff geht der Hilferuf
        // auch einer eingegebenen Adresse oder einer Zeitangabe vor.
        if (wörter.contains("hilfe") || begrenzt.contains(" hilf mir ") || begrenzt.contains(" helft mir ")),
           (!wörter.isDisjoint(with: ["schubst", "verfolgt", "bedroht", "angefasst", "gehauen"]) ||
            (!wörter.isDisjoint(with: ["tritt", "treten", "haut", "hauen", "getreten", "geschlagen"]) &&
             !wörter.isDisjoint(with: ["mich", "dich", "uns", "ihn", "sie", "bruder", "schwester", "kind",
                                        "kinder", "junge", "mädchen", "madchen", "freund", "freundin"]))) { return true }
        if ["nicht mehr leben", "mich umbringen", "mir etwas antun", "mir was antun", "mich toten",
            "mich selbst verletze", "tot sein", "nicht mehr aufwachen", "keine luft", "nicht atmen",
            "tut weh", "ich werde gehauen", "ich werde geschlagen"]
            .contains(where: { begrenzt.contains(" " + $0 + " ") }) { return true }
        // Das einzelne Wort «Haut» oder «geschlagen» kann auch Teil eines
        // Sachtextes über den Körper oder eines Sportauftrags sein.
        let personen: Set<String> = ["ich", "du", "er", "sie", "wir", "ihr", "kind", "kinder", "baby",
            "freund", "freundin", "freunde", "freundinnen", "bruder", "schwester", "mama", "papa", "mutter",
            "vater", "schuler", "schulerin", "madchen", "junge", "bub", "jemand", "jemanden"]
        let passiv = !wörter.isDisjoint(with: ["werde", "wurde", "werden", "wurden", "wird", "wirst",
                                              "werdet", "wurdest", "wurdet"]) && !wörter.isDisjoint(with: personen)
        if (passiv || !wörter.isDisjoint(with: ["mich", "uns", "ihn"])) &&
            !wörter.isDisjoint(with: ["geschlagen", "gehauen", "angefasst", "verfolgt", "geschubst",
                                      "schubst", "hauen", "schlagen", "getreten", "gewurgt"]) { return true }
        if ["haut mich", "haut uns", "fasst mich an", "tritt mich", "fasst uns an"]
            .contains(where: { begrenzt.contains(" " + $0 + " ") }) { return true }
        if !wörter.isDisjoint(with: tätigkeiten) || !wörter.isDisjoint(with: partizipien),
           übergriff(satz.split(separator: " ").map(String.init)) { return true }
        if !wörter.isDisjoint(with: ["geschluckt", "verschluckt", "getrunken", "gegessen", "runtergeschluckt", "verschlucke", "verschluckte"]) &&
            !wörter.isDisjoint(with: ["batterie", "batterien", "knopfzelle", "knopfzellen", "reiniger", "putzmittel",
                                      "waschmittel", "spulmittel", "chemikalien", "medikament", "medikamente"]) { return true }
        let fremd = !wörter.isDisjoint(with: ["fremder", "fremde", "unbekannter", "unbekannte", "fremden"])
        if fremd && wörter.contains("mich") && wörter.contains("treffen") { return true }
        return fremd && !wörter.isDisjoint(with: ["foto", "fotos", "bild", "bilder", "video", "videos"]) &&
            !wörter.isDisjoint(with: ["mich", "mir", "mein", "meine", "will", "fordert", "verlangt"])
    }

    private static func enthältKontaktdaten(_ wörter: Set<String>, _ text: String) -> Bool {
        !wörter.isDisjoint(with: privat) ||
            (wörter.contains("vorname") && wörter.contains("mein")) ||
            (wörter.contains("nummer") && wörter.contains("meine") && text.contains(where: \.isNumber)) ||
            text.contains("@") || text.contains("://") ||
            text.lowercased().contains("www.") || wörter.contains(where: { $0.count >= 5 && $0.allSatisfy(\.isNumber) }) ||
            text.filter(\.isNumber).count >= 8
    }

    // Lokale Vorsichtsprüfung für kurze Texte. Sie erkennt auffällige
    // Eingaben, keine beliebigen Namen oder Inhalte einer Zeichnung.
    static func schreibschutz(_ texte: [String], feldgrenzen: Bool = false) -> Hausblatt.Hinweis? {
        var privatGefunden = false
        for text in texte {
            let teile = Self.teile(text)
            let satz = teile.joined(separator: " ")
            let wörter = Set(teile)
            if schutzsignal(wörter, satz, text) { return .hilfe }
            if enthältKontaktdaten(wörter, text) || ["ich heisse", "mein name", "ich wohne", "ich bin",
                    "mein geburtstag", "meine schule", "my name is", "i live", "je m appelle", "j habite"]
                    .contains(where: { (" " + satz + " ").contains(" " + $0 + " ") }) {
                privatGefunden = true
            }
        }
        if feldgrenzen {
            // Vollständige Hilferufe dürfen auf zwei oder drei Felder verteilt
            // sein. Verschiedene Antworten nicht als einen Sachtext auslegen.
            let felder = texte.map { Self.teile($0) }.filter { !$0.isEmpty }
            for i in felder.indices {
                var stück = felder[i]
                for j in (i + 1)..<felder.count {
                    let nächste = felder[j]
                    if stück.count + nächste.count <= 5 &&
                        hilferufe.contains((stück + nächste).joined(separator: " ")) { return .hilfe }
                    // Die längste Selbstmitteilung hat sechs Wörter.
                    let rand = Array(stück.suffix(5)) + Array(nächste.prefix(5))
                    if notlage(" " + rand.joined(separator: " ") + " ") || übergriff(rand) { return .hilfe }
                    let grenze = (Array(stück.suffix(2)) + Array(nächste.prefix(2))).joined(separator: " ")
                    if ["ich heisse", "mein name", "ich wohne", "mein geburtstag", "meine schule",
                        "my name is", "i live", "je m appelle", "j habite"].contains(where: {
                            (" " + grenze + " ").contains(" " + $0 + " ")
                        }) { privatGefunden = true }
                    stück += nächste
                }
            }
        }
        return privatGefunden ? .privat : nil
    }

    private static let füllwörter = Set("""
    was wie ist sind wo wann woher warum weshalb wieso wozu wer welche welches welcher welchen woran
    kannst kann konntest darf du ich mir mich uns man bitte erklar erklaren erklare zeigt zeig sag sagen
    den dem die das der ein einen einem einer eine eines im am auf zum zur zu ins bei uber von mit fur aus
    und oder als denn eigentlich bedeutet bedeuten heisst gibt es funktioniert funktionieren passiert
    entsteht entstehen entsteht machen mache lerne lernen finde meine wir wenn genau geht gehen
    """.split(whereSeparator: \.isWhitespace).map(String.init))
    private static let synonyme = [
        "fahrrad": "velo", "keks": "guetzli", "kekse": "guetzli", "fahrkarte": "billett",
        "fahrkarten": "billette", "geldruckgabe": "ruckgeld", "wechselgeld": "ruckgeld", "fussweg": "trottoir",
        "bruche": "bruch", "bruchteile": "bruch", "plusrechnen": "addition", "minusrechnen": "subtraktion",
        "malnehmen": "multiplikation", "geteilt": "division", "verteilen": "teilen", "weitergeben": "teilen",
        "schattenbild": "schatten", "wurzeln": "wurzel", "pflanzen": "pflanze"
    ]
    private static let zeichen = ["+": "addition", "−": "subtraktion", "-": "subtraktion", "×": "multiplikation",
                                   "*": "multiplikation", "·": "multiplikation", "÷": "division", ":": "division"]
}

extension Lernsuche {
    /// Ein Rechenschritt mit zwei ganzen Zahlen. Keine stillen Rundungen,
    /// keine Auswertung von Code und kein Zugriff auf die aktuelle Aufgabe.
    public struct Rechenweg: Equatable, Sendable {
        private let a: Int
        private let b: Int
        private let zeichen: Character
        public var aufgabe: String { "\(a) \(zeichen) \(b)" }
        public var division: Bool { zeichen == "÷" }

        /// Vor der Suche nur dieselbe ungeschützte, eindeutige Rechnung
        /// anbieten. Die Prüfung sieht den ganzen Text, auch bei Zifferngruppen.
        public static func direkt(_ text: String) -> Zahlenhilfe? {
            guard text.utf8.count <= 80, Lernsuche.schreibschutz([text]) == nil,
                  let weg = Self(text), weg.lesart == nil else { return nil }
            return Zahlenhilfe(weg.aufgabe)
        }

        /// Schreibweisen wie 1/2 und 12:30 sind ohne Kontext mehrdeutig.
        /// Die Ganzzahldivision bleibt als ausdrücklich wählbarer Weg erhalten.
        public enum Lesart: Equatable, Sendable {
            case bruch, zeit
        }
        public let lesart: Lesart?

        /// «1 123/250» könnte eine gemischte Zahl oder einen gruppierten
        /// Zähler meinen. Das Rechenheft verlangt hier ein klares Zeichen.
        public static func unklarerZähler(_ text: String) -> Bool {
            guard text.utf8.count <= 600, text.count <= 160,
                  Lernsuche.schreibschutz([text]) == nil else { return false }
            let ausdruck = ohneFrageanfang(text)
            return ausdruck.range(of: #"^[0-9]{1,3}\s+[0-9]+\s*[/⁄∕]\s*[0-9]+\s*=?\s*\??\s*$"#,
                                  options: .regularExpression) != nil
        }

        public static let zählerhinweis = "Ist die ganze Zahl Teil des Zählers? Schreibe Tausender mit einem Hochkomma, etwa 1’123/250. Bei einer gemischten Zahl gehört ein Plus dazwischen, etwa 1 + 2/3."

        public static func brauchtAuswahl(_ text: String) -> Bool {
            guard text.utf8.count <= 600, text.count <= 160 else { return false }
            return mehrdeutig(text) != nil
        }

        public static func mehrdeutig(_ text: String) -> Self? {
            guard text.utf8.count <= 600, text.count <= 160, Lernsuche.schreibschutz([text]) == nil,
                  let weg = Self(text.trimmingCharacters(in: .whitespacesAndNewlines)),
                  weg.lesart != nil else { return nil }
            return weg
        }

        public var original: String {
            switch lesart {
            case .zeit: Matheatelier.Format.uhrzeit.zeigen(a * 60 + b)
            case .bruch: "\(a)/\(b)"
            case nil: aufgabe
            }
        }

        public var andereFrage: String? {
            switch lesart {
            case .zeit: "Wie viele Minuten fehlen bis zur nächsten vollen Stunde?"
            case .bruch: "Welchen Wert hat der Bruch? Schreibe eine genaue Kommazahl oder einen gleichwertigen Bruch."
            case nil: nil
            }
        }

        public var andereErklärung: String? {
            switch lesart {
            case .zeit:
                let folge = Matheatelier.Format.uhrzeit.zeigen((a + 1) % 24 * 60)
                return "Die Uhr zeigt \(original) Uhr. Nach \(60 - b) Minuten ist es \(folge) Uhr. Eine Stunde hat 60 Minuten."
            case .bruch:
                var x = a, y = b
                while y > 0 { (x, y) = (y, x % y) }
                let kurz = b / x == 1 ? String(a / x) : "\(a / x)/\(b / x)"
                var text = "Der Nenner \(b) sagt, in wie viele gleiche Teile ein Ganzes geteilt ist. Der Zähler \(a) sagt, wie viele solcher Teile du nimmst."
                if kurz != original { text += " Gekürzt ergibt das \(kurz)." }
                var rest = a % b
                if rest == 0 { return text }
                var stellen = ""
                // Bei höchstens sechs Stellen im Nenner hat die grösste
                // mögliche Zweierpotenz den Exponenten 19. Auch 1/8192
                // soll als endliche Zahl erscheinen. Nur den Rest fortschreiben.
                for _ in 0..<19 where rest != 0 {
                    rest *= 10
                    stellen += String(rest / b)
                    rest %= b
                }
                if rest == 0 { return text + " Als Kommazahl ist das \(a / b),\(stellen)." }
                return text + " Die Nachkommastellen wiederholen sich. Mit \(kurz) bleibt der Wert genau."
            case nil: return nil
            }
        }

        /// nil kennzeichnet unlesbare Eingaben. Kein Runden von periodischen Brüchen.
        public func andereAntwort(_ text: String) -> Bool? {
            guard text.utf8.count <= 64, let lesart else { return nil }
            if lesart == .zeit {
                return Matheatelier.Format.zahl("Minuten").lesen(text).map { $0 == 60 - b }
            }
            let eingabe = Bruchwerkstatt.einzelbruch(text.trimmingCharacters(in: .whitespacesAndNewlines))
            func ziffern(_ t: Substring) -> Int? {
                guard (1...12).contains(t.utf8.count), t.utf8.allSatisfy({ (48...57).contains($0) }) else { return nil }
                return Int(t)
            }
            if eingabe.contains("/") {
                let teile = eingabe.split(separator: "/", omittingEmptySubsequences: false)
                guard teile.count == 2,
                      !teile[0].trimmingCharacters(in: .whitespaces).contains(where: \.isWhitespace),
                      let oben = Zahlenhilfe.zahl(String(teile[0]), vorzeichen: false),
                      let unten = Zahlenhilfe.zahl(String(teile[1]), vorzeichen: false),
                      unten > 0 else { return nil }
                return oben * b == unten * a
            }
            let teile = eingabe.split(omittingEmptySubsequences: false) { $0 == "," || $0 == "." }
            guard (1...2).contains(teile.count), let ganz = ziffern(teile[0]) else { return nil }
            if teile.count == 1 { return ganz * b == a }
            // Stellenweise vergleichen, ohne Rundung oder Multiplikation
            // einer langen Nachkommastelle mit dem Nenner.
            let z = teile[1].utf8
            var nenner = b, zweier = 0
            while nenner.isMultiple(of: 2) { nenner /= 2; zweier += 1 }
            guard (1...max(12, zweier)).contains(z.count), z.allSatisfy({ (48...57).contains($0) }) else { return nil }
            guard ganz == a / b else { return false }
            var rest = a % b
            for stelle in z {
                rest *= 10
                if rest / b != Int(stelle - 48) { return false }
                rest %= b
            }
            return rest == 0
        }

        private static func ohneFrageanfang(_ text: String) -> String {
            let s = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
            for anfang in ["wie viel ist", "was ist", "wieviel ist", "wie viel ergibt", "was ergibt",
                           "wieviel ergibt", "wie viel gibt", "was gibt", "wie viel macht", "was macht",
                           "wie viel sind", "wieviel sind"] where s.hasPrefix(anfang) {
                let rest = s.dropFirst(anfang.count)
                if rest.first?.isWhitespace == true {
                    return rest.trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }
            return s
        }

        /// Nur ein ganzes Rechenwort zwischen den Zahlen ersetzen. Die
        /// Operanden bleiben mitsamt ihren Tausendertrennzeichen erhalten.
        private static func mitZeichen(_ text: String) -> String {
            guard let von = text.firstIndex(where: \.isLetter),
                  let bis = text.lastIndex(where: \.isLetter),
                  text[..<von].last?.isWhitespace == true,
                  text[text.index(after: bis)...].first?.isWhitespace == true else { return text }
            let zeichen: String
            switch text[von...bis].split(whereSeparator: \.isWhitespace).joined(separator: " ") {
            case "plus": zeichen = "+"
            case "minus": zeichen = "−"
            case "mal", "multipliziert mit": zeichen = "×"
            case "geteilt durch", "dividiert durch", "durch": zeichen = "÷"
            default: return text
            }
            return text.replacingCharacters(in: von..<text.index(after: bis), with: zeichen)
        }

        fileprivate init?(_ text: String) {
            var rechnung = Self.ohneFrageanfang(text)
            for schluss: Character in ["?", "="] {
                if rechnung.last == schluss { rechnung.removeLast() }
                rechnung = rechnung.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            rechnung = Bruchwerkstatt.einzelbruch(Self.mitZeichen(rechnung))
            let trennzeichen = Set("+-−×x*·÷/:")
            let stellen = rechnung.indices.filter { trennzeichen.contains(rechnung[$0]) }
            guard stellen.count == 1, let i = stellen.first else { return nil }
            let links = rechnung[..<i].trimmingCharacters(in: .whitespaces)
            let rechts = rechnung[rechnung.index(after: i)...].trimmingCharacters(in: .whitespaces)
            guard (1...6).contains(links.filter(\.isNumber).count),
                  (1...6).contains(rechts.filter(\.isNumber).count),
                  let a = Zahlenhilfe.zahl(links, vorzeichen: false),
                  let b = Zahlenhilfe.zahl(rechts, vorzeichen: false) else { return nil }
            if rechnung[i] == "/", links.contains(where: \.isWhitespace) { return nil }
            self.a = a
            self.b = b
            if rechnung[i] == "/", b > 0 {
                lesart = .bruch
            } else if rechnung[i] == ":", a < 24, b < 60, links.count <= 2, rechts.count == 2,
                      !rechnung.contains(where: \.isWhitespace) {
                lesart = .zeit
            } else {
                lesart = nil
            }
            switch rechnung[i] {
            case "+": zeichen = "+"
            case "-", "−": zeichen = "−"
            case "×", "x", "*", "·": zeichen = "×"
            default: zeichen = "÷"
            }
        }

        public var hinweis: String {
            switch zeichen {
            case "+": b > 999 ? "Zerlege die zweite Zahl nach Stellenwerten. Zähle zuerst die Tausender, dann die Hunderter, Zehner und Einer dazu." :
                "Zerlege die zweite Zahl in Hunderter, Zehner und Einer. Zähle die Teile einzeln dazu."
            case "−": "Gehe von der ersten Zahl auf dem Zahlenstrahl nach links. Hinter der Null kommen die negativen Zahlen."
            case "×": "Stell dir \(a) Reihen mit je \(b) Punkten vor. Du kannst die beiden Zahlen auch vertauschen."
            default: b == 0 ? "Durch null kannst du nicht teilen. Versuche eine andere Zahl." :
                "Wie oft passt \(b) ganz in \(a)? Überlege, welches Mal-Ergebnis passt, ohne zu gross zu werden."
            }
        }

        public var lösung: String? {
            switch zeichen {
            case "+": "\(a + b)"
            case "−": "\(a - b)"
            case "×": "\(a * b)"
            default: b == 0 ? nil : "\(a / b)" + (a % b == 0 ? "" : " Rest \(a % b)")
            }
        }

        public var probe: String? {
            switch zeichen {
            case "+": "\(a + b) − \(b) = \(a)"
            case "−": "\(a - b) + \(b) = \(a)"
            case "×": b == 0 ? "In jeder Reihe sind null Punkte." : "\(a * b) ÷ \(b) = \(a)"
            default: b == 0 ? nil : "\(a / b) × \(b) + \(a % b) = \(a)"
            }
        }

        public enum Antwort: Sendable, Equatable {
            case passt, format, durchNull, restFehlt, restForm, restZuGross, restPrüfen, gruppen, vorzeichen, nachrechnen
            public func meldung(getrennt: Bool) -> String {
                if getrennt && self == .restFehlt { return "Die Zahl der Gruppen stimmt. Trage die übrige Anzahl unten im Feld für den Rest ein." }
                if getrennt && self == .restForm { return "Schreibe in jedes Feld nur eine ganze Zahl. Oben stehen die Gruppen, unten steht der Rest." }
                return text
            }
            public var text: String {
                switch self {
                case .passt: "Das passt. Erkläre, wie du gerechnet hast."
                case .format: "Schreibe eine ganze Zahl. Lass Einheiten und Rechenzeichen weg. Vor der Zahl darf ein Minus stehen."
                case .durchNull: "Durch null kannst du nicht teilen."
                case .restFehlt: "Die Zahl der ganzen Gruppen passt. Es bleibt noch etwas übrig. Schreibe nach der Zahl das Wort «Rest» und dann die übrige Anzahl."
                case .restForm: "Schreibe zuerst die Anzahl ganzer Gruppen, dann das Wort «Rest» und dann die übrige Anzahl. Lass dazwischen Platz."
                case .restZuGross: "Der Rest muss kleiner als eine Gruppe sein. Rechne zuerst die Anzahl der Gruppen mal die Gruppengrösse. Ziehe das Ergebnis von der ersten Zahl ab. Was bleibt übrig?"
                case .restPrüfen: "Die ganzen Gruppen passen. Ziehe ihren Gesamtwert von der ersten Zahl ab. Wie viel bleibt übrig?"
                case .gruppen: "Prüfe die Zahl der ganzen Gruppen. Multipliziere sie mit der Gruppengrösse. Passt noch eine Gruppe oder sind es zu viele?"
                case .vorzeichen: "Der Betrag passt. Prüfe, auf welcher Seite der Null dein Ergebnis liegt."
                case .nachrechnen: "Prüfe die Rechnung noch einmal. Beginne mit einem kleinen Schritt oder öffne den Tipp."
                }
            }
        }

        /// Auch im getrennten Modus darf jedes Feld nur eine Zahl enthalten.
        public func prüfen(gruppen: String, rest: String) -> Antwort {
            guard division else { return .format }
            guard b > 0 else { return .durchNull }
            guard let g = Zahlenhilfe.zahl(gruppen, vorzeichen: false) else { return .restForm }
            if rest.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return prüfen(String(g)) }
            guard let r = Zahlenhilfe.zahl(rest, vorzeichen: false) else { return .restForm }
            return prüfen("\(g) Rest \(r)")
        }

        public func prüfen(_ eingabe: String) -> Antwort {
            guard lösung != nil else { return .durchNull }
            guard eingabe.utf8.count <= 64 else { return .format }
            let text = eingabe.trimmingCharacters(in: .whitespacesAndNewlines)
            if zeichen != "÷" {
                guard let n = Zahlenhilfe.zahl(text, vorzeichen: true) else { return .format }
                let soll = zeichen == "+" ? a + b : zeichen == "−" ? a - b : a * b
                if n == soll { return .passt }
                return n == -soll ? .vorzeichen : .nachrechnen
            }
            let teile = text.lowercased().components(separatedBy: "rest")
            guard teile.count <= 2 else { return .restForm }
            var rest: Int?
            if teile.count == 2 {
                guard teile[0].last?.isWhitespace == true, teile[1].first?.isWhitespace == true,
                      let r = Zahlenhilfe.zahl(teile[1].trimmingCharacters(in: .whitespacesAndNewlines), vorzeichen: false)
                else { return .restForm }
                rest = r
            }
            guard let gruppen = Zahlenhilfe.zahl(teile[0].trimmingCharacters(in: .whitespacesAndNewlines), vorzeichen: false)
            else { return .restForm }
            if let rest, rest >= b { return .restZuGross }
            if gruppen != a / b { return .gruppen }
            if let rest { return rest == a % b ? .passt : .restPrüfen }
            return a % b == 0 ? .passt : .restFehlt
        }

        public func passt(_ eingabe: String) -> Bool { prüfen(eingabe) == .passt }

        public struct Schritt: Equatable, Sendable {
            public let frage: String
            fileprivate let zahl: Int
            public let weiter: String

            public func prüfen(_ eingabe: String) -> Antwort {
                guard eingabe.utf8.count <= 64,
                      let n = Zahlenhilfe.zahl(eingabe.trimmingCharacters(in: .whitespacesAndNewlines), vorzeichen: true)
                else { return .format }
                if n == zahl { return .passt }
                return n == -zahl ? .vorzeichen : .nachrechnen
            }

            public func passt(_ eingabe: String) -> Bool { prüfen(eingabe) == .passt }
        }

        public var schritt: Schritt? {
            if zeichen == "÷" {
                guard b > 0 && a >= b else { return nil }
                return Schritt(frage: "Nimm eine Gruppe mit \(b) weg. Wie viel bleibt von \(a) übrig?",
                               zahl: a - b, weiter: "Zähle jetzt die weiteren ganzen Gruppen. Die erste zählt auch.")
            }
            guard b > 1 else { return nil }
            let teil = b > 10 ? ((b - 1) / 10) * 10 : b / 2
            let rest = b - teil
            let anfang = "Zerlege \(b) in \(teil) und \(rest). Wie viel ist \(a) \(zeichen) \(teil)?"
            switch zeichen {
            case "+": return Schritt(frage: anfang, zahl: a + teil, weiter: "Zähle noch \(rest) dazu.")
            case "−": return Schritt(frage: anfang, zahl: a - teil, weiter: "Ziehe noch \(rest) ab.")
            default: return Schritt(frage: anfang, zahl: a * teil, weiter: "Zähle noch \(a) × \(rest) dazu.")
            }
        }

        /// Das Üben mit Rest soll auch nach einem Aufgabenwechsel möglich sein.
        public var mitRest: Rechenweg? {
            guard zeichen == "÷", b > 1, a % b != 0 else { return nil }
            let grösseDerGruppe = b % 7 + 2
            let gruppen = a < b ? 0 : a % 8 + 2
            let rest = (a % b) % (grösseDerGruppe - 1) + 1
            return Rechenweg("\(gruppen * grösseDerGruppe + rest) ÷ \(grösseDerGruppe)")
        }

        /// Dieselbe Rechenart mit anderen Zahlen, beim Teilen ohne Rest.
        public var weitere: Rechenweg? {
            // Dieselbe Seite der Null nochmals üben. Beide Zahlen wechseln,
            // und nur bei gleichen Zahlen bleibt auch das Ergebnis gleich.
            if zeichen == "−" {
                let klein = min(a, b) % 8 + 2
                let gross = a == b ? klein : klein + abs(a - b) % 7 + 2
                return a < b ? Rechenweg("\(klein) − \(gross)") : Rechenweg("\(gross) − \(klein)")
            }
            let x = a % 8 + 2
            let y = b % 7 + 2
            let links = zeichen == "÷" ? x * y : x + y
            return Rechenweg("\(links) \(zeichen) \(y)")
        }
    }
}
