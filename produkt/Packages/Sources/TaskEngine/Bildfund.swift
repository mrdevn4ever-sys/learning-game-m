import Foundation

/// Ein Sprachwunsch kann vor oder nach dem vollständigen Ausdruck stehen.
/// Nur den Rahmen abtrennen. Akzente, Artikel und Wortfolge bleiben erhalten.
struct Sprachziel {
    private static let fächer: [String: Reisefach] = [
        "deutsch": .deutsch, "englisch": .englisch,
        "französisch": .franzoesisch, "franzoesisch": .franzoesisch
    ]
    static let fragen = [
        "wie sagt man ", "wie heisst ", "was heisst ", "wie heissen ", "was heissen ",
        "was bedeutet ", "was bedeuten ", "übersetze "
    ]
    private static let zitate: [Character: Character] = [
        "«": "»", "‹": "›", "„": "“", "“": "”", "\"": "\""
    ]

    let wort: String
    let fach: Reisefach?

    init?(_ text: String) {
        func sprache(_ paar: ArraySlice<Substring>) -> Reisefach? {
            guard paar.count == 2, paar.first == "auf", let name = paar.last else { return nil }
            return Self.fächer[String(name)]
        }
        let teile = text.split(separator: " ")
        let vorn = sprache(teile.prefix(2))
        let hinten = sprache(teile.suffix(2))
        guard vorn == nil || hinten == nil else { return nil }
        fach = vorn ?? hinten
        var rest = teile.dropFirst(vorn == nil ? 0 : 2).dropLast(hinten == nil ? 0 : 2).joined(separator: " ")
        if let anfang = rest.first, let ende = Self.zitate[anfang] {
            guard rest.count >= 2, rest.last == ende else { return nil }
            rest = String(rest.dropFirst().dropLast()).trimmingCharacters(in: .whitespaces)
        }
        guard !rest.isEmpty else { return nil }
        wort = rest
    }
}

/// Ein Treffer bezeichnet ausschliesslich die feste Bildkarte. Die Eingabe
/// verlässt die Suche nicht und eignet sich weder als Antwort noch als Beleg.
public struct Bildfund: Sendable, Equatable {
    public let bild: Bildwort
    public let sprachen: [Reisefach]
    public let ziel: Reisefach?
    public let istVorschlag: Bool
    public let stichwort: String

    public var quelle: String {
        "Chnobel · Bildwörter 1 · " + Bildwort.gruppen[bild.gruppe] + " · " + bild.wort
    }

    private struct Form: Sendable {
        let bild: Bildwort
        let sprache: Reisefach
        let titel: String
    }

    private static let rahmen = Sprachziel.fragen + [
        "was ist ", "was sind ", "zeig mir ", "zeige mir ", "bild von "
    ]

    private static func norm(_ ausdruck: String) -> String {
        ausdruck.lowercased().replacingOccurrences(of: "\u{00df}", with: "ss")
            .replacingOccurrences(of: "’", with: "'")
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Nur vollständige Formen eintragen. So bleiben «le dé» und «de»
    /// verschieden. Bei «the die» ist der Artikel zur Unterscheidung nötig.
    private static let index: [String: [Form]] = {
        var sammlung = [String: [Form]]()
        let weitere = ["karotte": ["das Rüebli", "die Rüebli", "die Möhre", "die Möhren"],
                       "velo": ["das Fahrrad", "die Fahrräder"]]
        for bild in Bildwort.alle {
            for fach in [Reisefach.deutsch, .franzoesisch, .englisch] {
                var namen = [bild.name(fach)]
                if fach == .deutsch {
                    if !bild.mehrzahl.isEmpty { namen.append(bild.mehrzahl) }
                    namen += weitere[bild.id] ?? []
                }
                for name in namen {
                    let lang = norm(name)
                    let kurz = lang.hasPrefix("l'") ? String(lang.dropFirst(2))
                        : String(lang.drop(while: { $0 != " " }).dropFirst())
                    var formen = [lang]
                    if !kurz.isEmpty, kurz != "die" {
                        formen.append(kurz)
                        if fach == .deutsch, name == bild.wort || ["das Rüebli", "die Möhre", "das Fahrrad"].contains(name) {
                            formen.append((lang.hasPrefix("die ") ? "eine " : "ein ") + kurz)
                        }
                        if fach == .englisch, !["brot", "kaese", "regen", "schnee", "schere"].contains(bild.id) {
                            let vokal = kurz.first.map { "aeiou".contains($0) } ?? false
                            formen.append((vokal ? "an " : "a ") + kurz)
                        }
                        if fach == .franzoesisch, !lang.hasPrefix("les "), !["regen", "schnee"].contains(bild.id) {
                            let weiblich = lang.hasPrefix("la ") || ["stern", "uhr"].contains(bild.id)
                            formen.append((weiblich ? "une " : "un ") + kurz)
                        }
                    }
                    if fach == .deutsch {
                        formen += formen.map {
                            $0.replacingOccurrences(of: "ä", with: "ae")
                                .replacingOccurrences(of: "ö", with: "oe")
                                .replacingOccurrences(of: "ü", with: "ue")
                        }
                    }
                    let eintrag = Form(bild: bild, sprache: fach, titel: name)
                    for form in Set(formen) {
                        sammlung[form, default: []].append(eintrag)
                    }
                }
            }
        }
        return sammlung
    }()

    /// Nur von der Fragehilfe nach der Schutz- und Anschlussprüfung benutzt.
    static func nachsehen(_ text: String, ort: Reisekanton, klasse: Int, korrektur: Bool) -> Self? {
        let sprachen = Bildwort.sprachen(ort, klasse)
        guard !sprachen.isEmpty, text.utf8.count <= 600, text.count <= 160 else { return nil }
        var satz = norm(text).trimmingCharacters(in: CharacterSet(charactersIn: "?.! "))
        if let anfang = rahmen.first(where: { satz.hasPrefix($0) }) { satz.removeFirst(anfang.count) }
        guard let anfrage = Sprachziel(satz) else { return nil }
        if let ziel = anfrage.fach, !sprachen.contains(ziel) { return nil }
        let wort = anfrage.wort
        func treffer(_ form: Form, unsicher: Bool) -> Self {
            Self(bild: form.bild, sprachen: sprachen, ziel: anfrage.fach,
                 istVorschlag: unsicher, stichwort: form.titel)
        }
        if let exakt = index[wort] {
            let erlaubt = exakt.filter { sprachen.contains($0.sprache) }
            guard let form = erlaubt.first, erlaubt.allSatisfy({ $0.bild.id == form.bild.id }) else { return nil }
            return treffer(form, unsicher: false)
        }

        // Nur ein langes Einzelwort, höchstens eine Änderung und genau
        // ein passendes Motiv. Gleiche Motivformen werden zusammengeführt.
        guard korrektur, (5...24).contains(wort.count), wort.allSatisfy(\.isLetter) else { return nil }
        var wahl: Form?
        for (name, formen) in index where name.count >= 6 && name.allSatisfy(\.isLetter)
            && Lernsuche.ähnlich(wort, name) {
            for form in formen where sprachen.contains(form.sprache) {
                if let alt = wahl {
                    guard alt.bild.id == form.bild.id else { return nil }
                    if alt.titel <= form.titel { continue }
                }
                wahl = form
            }
        }
        guard let wahl else { return nil }
        return treffer(wahl, unsicher: true)
    }
}
