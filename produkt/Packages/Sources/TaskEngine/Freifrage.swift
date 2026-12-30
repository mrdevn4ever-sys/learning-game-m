import Foundation

/// Die Frage ist für eine kurze eigene Eingabe geschrieben. Es werden
/// keine Antwortmöglichkeiten vorgelesen oder vor der Abgabe eingeblendet.
public struct Freifrage: Sendable, Equatable, Identifiable {
    public enum Art: String, Decodable, Sendable { case zahl, wort, genau }

    struct Inhalt: Sendable, Decodable, Equatable {
        let abschnitt, basis: String
        let art: Art
        let frage, format: String
        let passend, abweichend: [String]
        let hinweis, tipp, beispiel, grund, zeigen, vergleich: String
    }

    public struct Befund: Codable, Sendable, Equatable {
        fileprivate enum Wert: String, Codable, Sendable {
            case passend, abweichend, andereZahl
        }

        fileprivate let abschnitt: String
        fileprivate let wert: Wert
        fileprivate let position: Int
        public var passt: Bool { wert == .passend }
        fileprivate init(_ id: String, _ wert: Wert, _ position: Int) {
            abschnitt = id
            self.wert = wert
            self.position = position
        }
    }

    public enum Prüfung: Equatable, Sendable {
        case erkannt(Befund)
        case zurück(String)
        case offen
    }

    private let daten: Inhalt
    public let titel: String
    public let seite: Lernlektion
    public var id: String { daten.abschnitt }
    public var fach: Reisefach { seite.fach }
    public var klasse: Int { seite.stufe }
    public var art: Art { daten.art }
    public var frage: String { daten.frage }
    public var format: String { daten.format }
    public var tipp: String { daten.tipp }
    public var beispiel: String { daten.beispiel }
    public var zeigen: String { daten.zeigen }
    public var vergleich: String { daten.vergleich }
    public var auflösung: String { "Ein passender Eintrag ist «" + daten.passend[0] + "». " + daten.grund }

    /// Auf dem Blatt steht auch Deutsch in Anführungszeichen. Nur die
    /// redaktionell benannten Stellen erhalten die Stimme der Fremdsprache.
    private static let originalton: [String: [String]] = [
        "englisch-3-farbe-v1": ["«Find the green box.»"],
        "englisch-3-gruss-v1": ["«Good»"],
        "englisch-4-zahl-v1": ["«We need sixteen stickers and six cards.»", "«Stickers»"],
        "englisch-4-lage-v1": ["«The key is behind the clock.»"],
        "englisch-5-help-zusatz": ["«Go straight to the tree, then turn left.»"],
        "englisch-5-days-zusatz": ["«Choir on Wednesday at half past six in the evening.»"],
        "englisch-6-ausnahme-v1": ["«The library closes at five every school day except Friday. On Friday it closes at three.»"],
        "englisch-6-zeitfolge-v1": ["«Before we opened the box, we washed our hands. Then we painted the lid.»"],
        "franzoesisch-3-gruss-v1": ["«Voici ma sœur.»"],
        "franzoesisch-3-animaux-zusatz": ["«Dessine un chat blanc.»", "«Dessine»", "«blanc»"],
        "franzoesisch-4-gout-zusatz": ["«J’aime les pommes, mais je n’aime pas les bananes.»", "«Mais»"],
        "franzoesisch-4-ecole-zusatz": ["«Prends ton crayon, puis ouvre ton cahier.»", "«Puis»"],
        "franzoesisch-4-semaine-zusatz": ["«novembre»", "«février»"],
        "franzoesisch-5-menge-v1": ["«Il reste dix-sept cartes et sept enveloppes.»", "«Il reste»", "«Enveloppes»"],
        "franzoesisch-5-ville-zusatz": ["«Va tout droit. Après la poste, tourne à droite.»", "«La poste»"],
        "franzoesisch-6-verneinung-v1": ["«Nous ne jouons pas samedi. Nous jouons dimanche matin.»"],
        "franzoesisch-6-meteo-zusatz": ["«Je ferme la fenêtre parce qu’il neige.»", "«Je ferme la fenêtre»"],
    ]

    public var sprachabschnitte: [Transferaufgabe.Sprechstück] {
        guard fach == .englisch || fach == .franzoesisch, let zitate = Self.originalton[id] else { return [] }
        var rest = frage[...]
        var teile = [Transferaufgabe.Sprechstück]()
        for zitat in zitate {
            guard let ort = rest.range(of: zitat) else { return [] }
            let davor = String(rest[..<ort.lowerBound])
            if davor.contains(where: { $0.isLetter || $0.isNumber }) {
                teile.append(.init(text: davor, sprache: .deutsch))
                teile.append(.init(text: String(rest[ort]), sprache: fach))
            } else {
                // Ein Leerzeichen zwischen zwei Zitaten erhält keine eigene Taste.
                teile.append(.init(text: davor + String(rest[ort]), sprache: fach))
            }
            rest = rest[ort.upperBound...]
        }
        // Das Eingabeformat gehört zur Frage. Hinweise, Antworten,
        // Lösung und selbst geschriebene Texte bleiben ausgeschlossen.
        let ende = ([String(rest)] + [präzisierung, format].compactMap { $0 }).joined(separator: " ")
        teile.append(.init(text: ende, sprache: .deutsch))
        return teile
    }

    /// Nur für bestätigte inhaltliche Treffer. Der Hinweis zitiert nie
    /// eine Eingabe und ändert den vorhandenen Befund im Journal nicht.
    public func schreibvergleich(_ roh: String) -> String? {
        guard art == .wort, case .erkannt(let b) = prüfen(roh), b.passt,
              let ziel = daten.passend.first else { return nil }
        var form = roh.trimmingCharacters(in: .whitespacesAndNewlines)
        if let z = form.last, ".!?".contains(z) { form.removeLast() }
        form = form.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard form != ziel else { return nil }
        switch id {
        case "deutsch-3-perspektive-v1" where ziel == "Ich":
            return "Das Fürwort stimmt. Es steht am Satzanfang. Bei «Ich» ist nur das I gross."
        case "englisch-4-lage-v1" where ziel == "hinter" && form.contains(" "):
            return "Der Ort stimmt. Nach der Lücke steht schon «der Uhr». Setze nur «hinter» ein."
        case "franzoesisch-3-gruss-v1" where ziel == "Schwester" && form.contains(" "):
            return "Du hast die Person erkannt. Vor der Lücke steht schon «Lous». Danach passt «Schwester» allein."
        case "franzoesisch-5-ville-zusatz" where ziel == "rechts" && form.contains(" "):
            return "Die Richtung stimmt. «nach» steht schon vor der Lücke. Ergänze nur «rechts»."
        case "franzoesisch-6-meteo-zusatz" where ziel == "schneit" && form.contains(" "):
            return "Das Wetter stimmt. Vor der Lücke steht schon «weil es». Es fehlt nur das Verb «schneit»."
        case "deutsch-3-wortbau-v1":
            return "Du hast das Grundwort erkannt. Schreib es ohne Artikel und mit grossem Anfangsbuchstaben · «Lampe»."
        case "franzoesisch-4-ecole-zusatz":
            return "Der Gegenstand stimmt. Gefragt ist das Nomen allein. Im Auftrag steht nach «ton» das Wort «crayon»."
        case "deutsch-2-ablauf-v1", "deutsch-3-verb-v1", "englisch-6-zeitfolge-v1":
            return "Die Handlung stimmt. Achte beim Abschreiben auf die grossen und kleinen Buchstaben. Im Satz steht «" + ziel + "»."
        case "deutsch-6-sicht-v1":
            return "Du hast das Signalwort gefunden. Es beginnt hier einen Satz. Schreib beim Abschreiben das V in «Vermutlich» gross."
        case "englisch-5-days-zusatz", "englisch-6-ausnahme-v1",
             "franzoesisch-6-verneinung-v1", "nmg-5-versuch-v1", "bne-3-verpackung-v1":
            let ohneAm = form.hasPrefix("am ") || form.hasPrefix("Am ") ? String(form.dropFirst(3)) : form
            if ohneAm == ziel { return nil }
            if id == "franzoesisch-6-verneinung-v1" &&
                ["Sonntagmorgen", "Sonntagvormittag"].contains(ohneAm) { return nil }
            return "Der Tag stimmt. Im Kalender steht der einzelne Wochentag so geschrieben · «" + ziel + "»."
        case "informatik-1-vertiefung-ton-v1" where ziel == "läuft":
            let verb: String
            switch form.lowercased() {
            case "läuft weiter", "laeuft weiter": verb = "läuft"
            case "spielt weiter": verb = "spielt"
            default: return nil
            }
            return "Das stimmt. «weiter» steht schon da. Schreib nur «" + verb + "» in die Lücke."
        case "informatik-4-daten-v1":
            return "Die Textdatei stimmt. Schau beim Abschreiben auch auf die grossen und kleinen Buchstaben und den Punkt in «Wald.txt»."
        default: return nil
        }
    }

    /// Bei einer Zahl gibt es keine Einheitenumwandlung. «3 m» ist darum
    /// kein überprüfter Gegenbeleg zu 3. Die genaue Schreibweise von
    /// Lernwörtern wird nur dann verlangt, wenn der Auftrag das vorsieht.
    static func norm(_ roh: String, _ art: Art) -> String? {
        guard roh.utf8.count <= 320, roh.count <= 80 else { return nil }
        var s = roh.trimmingCharacters(in: .whitespacesAndNewlines).precomposedStringWithCanonicalMapping
        guard !s.isEmpty else { return nil }
        switch art {
        case .zahl:
            guard s.utf8.count <= 4, s.utf8.allSatisfy({ (48...57).contains($0) }), let n = Int(s) else { return nil }
            return String(n)
        case .genau:
            return s
        case .wort:
            if let z = s.last, ".!?".contains(z) { s.removeLast() }
            s = s.split(whereSeparator: \.isWhitespace).joined(separator: " ")
                .replacingOccurrences(of: "’", with: "'").lowercased()
            return s.isEmpty ? nil : s
        }
    }

    /// Nur feste Redaktionsdaten vergleichen. Keine Lösung nach aussen geben.
    func gleicheAntwort(_ wert: String, bei fall: Zielweg.Fall) -> Bool {
        let normiert = Self.norm(wert, art)
        if art == .wort, let normiert, Antwortspur.weitereForm(normiert, für: id) { return true }
        return daten.passend.contains { eintrag in
            if let normiert, Self.norm(eintrag, art) == normiert { return true }
            return fall.vergleichen(eintrag) == .ziel
        }
    }

    /// Eine Menge darf führende Nullen haben. Nur eine ausdrücklich
    /// geforderte Stellenzahl gehört zur Antwortform.
    private static func ziffern(_ d: Inhalt) -> Int? {
        guard d.art == .zahl else { return nil }
        if d.format == "Schreibe die vier Ziffern der Jahreszahl." { return 4 }
        let teile = d.format.split { !$0.isLetter }
        return teile.contains("Ziffer") ? 1 : nil
    }

    var geforderteZiffern: Int? { Self.ziffern(daten) }

    /// Beschreibt nur das Eingabeformat. Verrät keine Ziffer der Lösung.
    public func stellenhinweis(_ roh: String) -> String? {
        guard roh.utf8.count <= 320, roh.count <= 80, let breite = Self.ziffern(daten) else { return nil }
        let wert = roh.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !wert.isEmpty, wert.utf8.count <= 4, wert.utf8.allSatisfy({ (48...57).contains($0) }),
              wert.utf8.count != breite else { return nil }
        return breite == 4 ? "Hier ist eine Jahreszahl mit genau vier Ziffern gefragt." :
            "Hier ist genau eine Ziffer gefragt."
    }

    public func prüfen(_ roh: String) -> Prüfung {
        guard roh.utf8.count <= 320, roh.count <= 80 else { return .zurück("Schreibe höchstens 80 Zeichen.") }
        if let schutz = Lernsuche.schreibschutz([roh]) { return .zurück(schutz.text) }
        if let hinweis = stellenhinweis(roh) { return .zurück(hinweis) }
        guard let n = Self.norm(roh, art) else {
            if let breite = Self.ziffern(daten) {
                return .zurück(breite == 4 ? "Schreibe die Jahreszahl mit vier Ziffern." : "Schreibe genau eine Ziffer.")
            }
            return .zurück(art == .zahl ? "Gib nur eine ganze Zahl mit bis zu vier Ziffern ein." : "Schreibe zuerst deine Antwort.")
        }
        if let i = daten.passend.firstIndex(where: { Self.norm($0, art) == n }) {
            return .erkannt(Befund(id, .passend, i))
        }
        if let i = daten.abweichend.firstIndex(where: { Self.norm($0, art) == n }) {
            return .erkannt(Befund(id, .abweichend, i))
        }
        if art == .zahl { return .erkannt(Befund(id, .andereZahl, -1)) }
        if art == .wort, let hinweis = Antwortspur.formfrage(n, für: id) { return .zurück(hinweis) }
        if art == .wort, Antwortspur.weitereForm(n, für: id) { return .erkannt(Befund(id, .passend, 0)) }
        return .offen
    }

    public var präzisierung: String? { Antwortspur.hinweisZumAuftrag(id) }

    func entspricht(_ v: Antwortspur.Vorgabe) -> Bool {
        id == v.abschnitt && art == v.art && frage == v.frage && format == v.format
            && daten.passend == v.passend && daten.abweichend == v.abweichend
    }

    func gültig(_ b: Befund) -> Bool {
        guard b.abschnitt == id else { return false }
        switch b.wert {
        case .passend: return daten.passend.indices.contains(b.position)
        case .abweichend: return daten.abweichend.indices.contains(b.position)
        case .andereZahl: return art == .zahl && b.position == -1
        }
    }

    /// Komplette Hilfefassung. Bei einer unbekannten Zahl enthält sie auch den Tipp.
    public func hinweis(_ b: Befund) -> String? {
        guard let text = prüfschritt(b) else { return nil }
        return b.wert == .andereZahl ? text + " " + tipp : text
    }

    /// Für die automatische Rückmeldung bleibt der optionale Tipp noch geschlossen.
    public func prüfschritt(_ b: Befund) -> String? {
        guard gültig(b) else { return nil }
        switch b.wert {
        case .passend: return nil
        case .abweichend: return daten.hinweis
        case .andereZahl:
            return "Prüfe noch einmal die gesuchte Grösse und deine Zahl."
        }
    }

    /// Im Aufgabenblatt kennt das Kind den Bildtext. In der Formübung fehlt dieser Bezug.
    public func prüfschrittImBlatt(_ b: Befund) -> String? {
        guard let allgemein = prüfschritt(b) else { return nil }
        if b.wert == .andereZahl && geforderteZiffern == 4 {
            return "Suche im Text das passende Bild und prüfe die Jahreszahl dazu."
        }
        return allgemein
    }

    static func lesen(_ quelle: Data) -> [String: Self] {
        guard let liste = try? JSONDecoder().decode([Inhalt].self, from: quelle),
              liste.count == 147, Set(liste.map(\.frage)).count == 147 else { return [:] }
        var ergebnis = [String: Self]()
        for d in liste {
            let texte = [d.hinweis, d.tipp, d.beispiel, d.grund, d.zeigen, d.vergleich]
            let wörter = d.passend + d.abweichend
            guard ergebnis[d.abschnitt] == nil, d.basis == "A" || d.basis == "B",
                  let bezug = Modulfrage.finden("modul-v1-" + d.basis + "-" + d.abschnitt),
                  let seite = bezug.hilfe?.seite, (1...230).contains(d.frage.count),
                  (1...85).contains(d.format.count), Set(texte).count == texte.count,
                  texte.allSatisfy({ (1...210).contains($0.count) }),
                  (1...6).contains(d.passend.count), (1...6).contains(d.abweichend.count),
                  d.art != .zahl || d.passend.count == 1,
                  wörter.allSatisfy({ (1...65).contains($0.count) }),
                  Set(wörter.compactMap { norm($0, d.art) }).count == wörter.count else { return [:] }
            if let breite = ziffern(d), !wörter.allSatisfy({ $0.utf8.count == breite }) { return [:] }
            ergebnis[d.abschnitt] = Self(daten: d, titel: bezug.titel, seite: seite)
        }
        return ergebnis
    }

    static let alle = lesen(Data(inhalt.utf8))

    public static func finden(_ id: String) -> Self? { alle[id] }

    public static func angebot(_ pfad: Lernpfad) -> [Self] {
        pfad.abschnitte.compactMap { finden($0.id) }
    }

    public static func zumThema(_ lektion: Lernlektion, ort: Reisekanton) -> Self? {
        guard let pfad = Lernpfad(fach: lektion.fach, stufe: lektion.stufe, kanton: ort),
              let ziel = pfad.abschnitte.first(where: { $0.lektionen.contains(lektion) }) else { return nil }
        return finden(ziel.id)
    }
}

/// Die Themenliste im Hausbereich merkt sich nur das Thema für die Rückkehr.
/// Eingaben, Vergleiche und Skizzen gehören ausschliesslich ins offene Blatt.
public struct FreieThemenwahl: Sendable {
    public struct Besuch: Hashable, Sendable {
        public let ziel: String
        public let nummer: Int
        fileprivate let ort: Reisekanton
        fileprivate let klasse: Int
    }

    public let ort: Reisekanton
    public let klasse: Int
    public let fächer: [Reisefach]
    private let angebot: [Reisefach: [Freifrage]]
    public private(set) var fach: Reisefach?
    public private(set) var offen: Besuch?
    public private(set) var zuletzt: String?
    private var nummer = 0

    public init(ort: Reisekanton, klasse: Int) {
        self.init(ort: ort, klasse: klasse, laden: Freifrage.angebot)
    }

    init(ort: Reisekanton, klasse: Int, laden: (Lernpfad) -> [Freifrage]) {
        self.ort = ort
        self.klasse = klasse
        let hier = ort.fächer(stufe: klasse)
        fächer = hier
        var fragen = [Reisefach: [Freifrage]]()
        for f in hier {
            guard let pfad = Lernpfad(fach: f, stufe: klasse, kanton: ort) else { continue }
            fragen[f] = laden(pfad).filter { $0.klasse == klasse && $0.fach == f }
        }
        angebot = fragen
    }

    public var verfügbar: Bool { angebot.values.contains { !$0.isEmpty } }
    public var sichtbar: [Reisefach] { fach.map { [$0] } ?? fächer }
    public func fragen(_ f: Reisefach) -> [Freifrage] {
        guard fach == nil || fach == f else { return [] }
        return angebot[f] ?? []
    }
    public var anzahl: Int { sichtbar.reduce(0) { $0 + fragen($1).count } }

    @discardableResult public mutating func filtern(_ neu: Reisefach?) -> Bool {
        guard offen == nil, neu.map({ fächer.contains($0) }) ?? true else { return false }
        fach = neu
        return true
    }

    @discardableResult public mutating func öffnen(_ id: String) -> Bool {
        guard offen == nil, nummer < Int.max, let f = Freifrage.finden(id),
              fragen(f.fach).contains(where: { $0.id == id }) else { return false }
        nummer += 1
        offen = Besuch(ziel: id, nummer: nummer, ort: ort, klasse: klasse)
        return true
    }

    @discardableResult public mutating func zurück(_ besuch: Besuch) -> Bool {
        guard offen == besuch else { return false }
        zuletzt = besuch.ziel
        offen = nil
        return true
    }
}
