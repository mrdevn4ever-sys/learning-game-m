import Foundation

/// Grundpaar und Anwendungsfrage je Abschnitt. Die Anschlussfrage ist offen. Sie wird
/// getrennt von der vorherigen Wahl bearbeitet und erhält keine automatische Note.
public struct Modulfrage: Equatable, Sendable, Identifiable {
    public var id: String { karte.id }
    public let abschnitt: String
    public let variante: String
    public let karte: Reisekarte
    public let anschluss: String
    public let vergleich: String
    public let titel: String
    public let lektion: Lernlektion

    public static func finden(_ id: String) -> Self? {
        if id.hasPrefix("modul-v1-C-") { return anwendungen[id] }
        return id.hasPrefix("modul-v1-") ? bestand[id] : nil
    }

    public static func paar(_ abschnitt: String) -> [Self] {
        ["A", "B"].compactMap { finden("modul-v1-\($0)-" + abschnitt) }
    }

    // Eingebauter, versionierter Inhalt. Nur tatsächlich angebotene Abschnitte
    // besitzen Fragen. Ein defekter Satz erzeugt keine teilweise gültige Runde.
    private static let bestand: [String: Self] = {
        var zuordnung = [String: (String, Lernlektion)]()
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in kanton.fächer(stufe: klasse) {
                    guard let pfad = Lernpfad(fach: fach, stufe: klasse, kanton: kanton) else { return [:] }
                    for abschnitt in pfad.abschnitte {
                        guard let l = abschnitt.lektionen.first, l.id == abschnitt.id else { return [:] }
                        if let alt = zuordnung[l.id], alt.1 != l || alt.0 != abschnitt.titel { return [:] }
                        zuordnung[l.id] = (abschnitt.titel, l)
                    }
                }
            }
        }
        var fragen = [String: Self]()
        for daten in [modulfragenSpracheZahl, modulfragenWelt, modulfragenPraxis] {
            for zeile in daten.split(whereSeparator: \.isNewline) {
                let f = zeile.split(separator: "|", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                guard f.count == 9, f.allSatisfy({ !$0.isEmpty }), f[1] == "A" || f[1] == "B",
                      let (titel, l) = zuordnung[f[0]], Set(f[3...5]).count == 3 else { return [:] }
                let probe = f[8].split(separator: "~", omittingEmptySubsequences: false)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                let id = "modul-v1-" + f[1] + "-" + l.id
                guard fragen[id] == nil, probe.count == 2, !probe[0].isEmpty, !probe[1].isEmpty else { return [:] }
                let k = Reisekarte(id: id, fach: l.fach, stufe: l.stufe, frage: f[2],
                                   antworten: Array(f[3...5]), richtig: 0, tipp: f[6], grund: f[7])
                fragen[id] = Self(abschnitt: l.id, variante: f[1], karte: k, anschluss: probe[0],
                                  vergleich: probe[1], titel: titel, lektion: l)
            }
        }
        guard fragen.count == zuordnung.count * 2 else { return [:] }
        return fragen
    }()

    /// Speichere bei der Ziehung die genauen Kennungen im Journal. Spätere
    /// Änderungen der Wiederholungsregel dürfen bestehende Runden nicht ändern.
    static func kartenV1(_ ids: [String], fach: Reisefach, stufe: Int, kanton: Reisekanton) -> [Reisekarte]? {
        guard kanton.fächer(stufe: stufe).contains(fach), (1...4).contains(ids.count) else { return nil }
        let felder = ids.compactMap(finden)
        guard felder.count == ids.count, Set(felder.map(\.abschnitt)).count == ids.count,
              felder.allSatisfy({ $0.karte.fach == fach && $0.karte.stufe == stufe }) else { return nil }
        return felder.map(\.karte)
    }
}

/// Im Journal steht nur die ausdrücklich bestätigte Selbstauskunft mit den
/// auf dieser Aufgabenseite angezeigten Hilfen. Keine Freitexte oder Bilder.
public struct Kapitelnotiz: Sendable, Equatable {
    public enum Art: String, CaseIterable, Codable, Sendable {
        case erklärt, gezeichnet, gezeigt, offen
        public var text: String {
            switch self {
            case .erklärt: "Ich habe meinen Weg erklärt."
            case .gezeichnet: "Ich habe eine Skizze gemacht."
            case .gezeigt: "Ich habe etwas gezeigt oder gelegt."
            case .offen: "Ich möchte hier weiterüben."
            }
        }
    }
    public struct Angabe: Sendable, Equatable, Codable {
        public let id: String
        public let art: Art
        public let tipp: Bool
        public let beispiel: Bool
        public let mitgelesen: Bool
        // nil bleibt bei alten Journalen bytegleich und erlaubt keine Aussage zum Hören.
        public let ton: Kapitelton.Beleg?
        /// Nur die höchste tatsächlich geöffnete Stufe zur Zusatzfrage.
        /// Frühere Angaben enthalten keine Information über diese Hilfen.
        public let folgehilfe: Kapitelhilfe?
        // nil belässt ältere Einträge unverändert und behauptet keine Nutzung.
        public let fragetipp: Bool?
        public init(id: String, art: Art, tipp: Bool, beispiel: Bool, mitgelesen: Bool,
                    ton: Kapitelton.Beleg? = nil, folgehilfe: Kapitelhilfe? = nil, fragetipp: Bool = false) {
            self.id = id
            self.art = art
            self.tipp = tipp
            self.beispiel = beispiel
            self.mitgelesen = mitgelesen
            self.ton = ton
            self.folgehilfe = folgehilfe
            self.fragetipp = fragetipp ? true : nil
        }
        public var hilfen: String {
            var teile = [String]()
            if tipp { teile.append("Tipp") }
            if fragetipp == true { teile.append("Tipp als Frage") }
            if beispiel { teile.append("Beispiel") }
            if mitgelesen { teile.append("Lesefassung") }
            // Die Angabe kennt nur diesen Besuch. Früher geöffnete Hilfen können fehlen.
            let seite = teile.isEmpty ? "Erste Aufgabe · Für diesen Eintrag ist kein Tipp, Beispiel oder Lesetext vermerkt." :
                "Auf dieser Seite geöffnet · " + teile.joined(separator: ", ") + " (erste Aufgabe)."
            let andere = folgehilfe.map { "Neue Frage · Geöffnet bis zur Stufe «" + $0.text + "»." }
            return [seite, ton?.text, andere].compactMap { $0 }.joined(separator: " ")
        }
    }

    public let kanton: Reisekanton
    public let aufgabe: Transferaufgabe
    public let angabe: Angabe
    public let zeit: Int64

    init?(_ angabe: Angabe, heft: Lernreise, zeit: Int64) {
        let kandidaten = heft.fächer.flatMap { Transferaufgabe.angebote($0, stufe: heft.stufe) }
        guard let aufgabe = kandidaten.first(where: { $0.id == angabe.id }),
              (!angabe.mitgelesen && angabe.ton == nil) || aufgabe.hörtext != nil || Musikbeispiel.beispiel(id: angabe.id) != nil
        else { return nil }
        if let geöffnet = angabe.fragetipp {
            guard geöffnet, aufgabe.fragetipp != nil else { return nil }
        }
        if let ton = angabe.ton {
            guard ton.gültig, !ton.ohneStimme || aufgabe.hörtext != nil else { return nil }
        }
        self.kanton = heft.kanton
        self.aufgabe = aufgabe
        self.angabe = angabe
        self.zeit = zeit
    }
}
