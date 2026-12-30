import Foundation

/// Eine Rückmeldung für genau eine Abgabe auf der noch sichtbaren Seite.
/// Weder die Zahl noch der daraus gebildete Text gehen in das Journal ein.
/// Die Anzeige hält die Spur ausschliesslich für ihren eigenen Sendevorgang.
public struct Antwortspur: Sendable {
    public struct Hinweis: Sendable, Equatable {
        public let stelle: String?
        public let impuls: String
    }

    struct Vorgabe: Decodable, Sendable {
        let abschnitt: String
        let art: Freifrage.Art
        let frage, format: String
        let passend, abweichend: [String]
        let stelle, impuls: String?
        let variante, erneut: [String: String]
        let weitere: [String]
        let präzisierung: String?
    }

    static func lesen(_ daten: Data) -> [String: Vorgabe] {
        guard let zeilen = try? JSONDecoder().decode([Vorgabe].self, from: daten),
              zeilen.count == 147 else { return [:] }
        var alle = [String: Vorgabe]()
        for v in zeilen {
            guard alle[v.abschnitt] == nil, let f = Freifrage.finden(v.abschnitt), f.entspricht(v),
                  v.präzisierung.map({ (1...150).contains($0.count) }) ?? true else { return [:] }
            if v.art == .zahl {
                guard v.stelle == nil, v.impuls == nil, v.variante.isEmpty else { return [:] }
            } else {
                guard let stelle = v.stelle, !stelle.isEmpty, v.frage.contains(stelle),
                      let impuls = v.impuls, (1...210).contains(impuls.count),
                      v.variante.allSatisfy({ v.abweichend.contains($0.key) && (1...210).contains($0.value.count) })
                    else { return [:] }
            }
            guard v.art == .wort || (v.weitere.isEmpty && v.erneut.isEmpty),
                  v.erneut.values.allSatisfy({ (1...180).contains($0.count) }) else { return [:] }
            let formen = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            guard Set(formen.compactMap { Freifrage.norm($0, v.art) }).count == formen.count else { return [:] }
            alle[v.abschnitt] = v
        }
        return alle
    }

    static let vorgaben = lesen(Data(inhalt.utf8))

    // Ergänzungen aus dem zweiten Wortvergleich. Eine Türe ist hier ein
    // Ersatzteil. Die Form darf weder bei anderen Fragen noch bei einer
    // geänderten Musterlösung oder einer exakten Abschrift durchrutschen.
    static let wortvergleich: [String: (ziel: String, formen: [String])] = [
        "englisch-5-help-zusatz": ("links", ["linkswärts", "linkswaerts"]),
        "nmg-1-pflanze-v1": ("Mittag", ["um die Mittagszeit", "Mittagszeit"]),
        "nmg-2-karte-v1": ("Brunnen", ["an dem Brunnen"]),
        "nmg-4-vergleich-v2": ("Flügellänge", ["Länge eines Flügels", "die Länge eines Flügels", "Laenge eines Fluegels", "die Laenge eines Fluegels",
            "die Länge der beiden Flügel", "die Länge beider Flügel", "die Laenge der beiden Fluegel", "die Laenge beider Fluegel"]),
        "franzoesisch-6-verneinung-v1": ("Sonntag", ["Sonntagvormittag", "am Sonntagvormittag"]),
        "nmg-4-richtung-v1": ("Süden", ["gen Süden", "gen Sueden"]),
        "bne-3-platz-v1": ("Bänke", ["Sitzbänke", "die Sitzbänke", "Sitzbaenke", "die Sitzbaenke"]),
        "bne-4-reparatur-v1": ("Tür", ["Türe", "die Türe", "eine Türe", "Tuere", "die Tuere", "eine Tuere", "Autotüre", "die Autotüre", "eine Autotüre", "Autotuere", "die Autotuere", "eine Autotuere"]),
        "gestalten-1-linie-v1": ("gerade", ["linealgerade"]),
        "gestalten-2-spur-v1": ("Herz", ["das Herz"]),
        "technik-1-rollen-v1": ("Stern", ["der Stern"]),
        "sport-5-orientierung-v1": ("unten", ["abwärts", "abwaerts"]),
    ]

    // Nur bei diesen Sachfragen ist die Tastaturschreibung mit ae, oe oder ue
    // gleichwertig. Ausgewertet wird immer der ganze bereits geprüfte Ausdruck.
    // Für Abschriften, Fremdsprachen und Übungen zur Rechtschreibung gilt das nicht.
    private static let ersatzformen: [String: Set<String>] = {
        let ziele = [
            "nmg-4-vergleich-v2": "Flügellänge", "nmg-4-richtung-v1": "Süden",
            "nmg-4-gemeinde-v1": "Bibliothek", "informatik-1-vertiefung-ton-v1": "läuft",
            "bne-3-platz-v1": "Bänke", "bne-4-wege-v1": "November", "bne-4-reparatur-v1": "Tür",
            "gestalten-2-spur-v1": "Herz", "technik-1-rollen-v1": "Stern",
            "technik-2-vertiefung-bahn-v1": "links"
        ]
        var liste = [String: Set<String>]()
        for (id, ziel) in ziele {
            guard let v = vorgaben[id], v.art == .wort, v.passend.first == ziel else { continue }
            let anerkannt = v.passend + v.weitere
            let belegt = anerkannt + v.abweichend + Array(v.erneut.keys) + (wortvergleich[id]?.formen ?? [])
            let vorhanden = Set(belegt.compactMap { Freifrage.norm($0, .wort) })
            for wort in anerkannt {
                guard let norm = Freifrage.norm(wort, .wort) else { continue }
                let ersatz = norm.replacingOccurrences(of: "ä", with: "ae")
                    .replacingOccurrences(of: "ö", with: "oe").replacingOccurrences(of: "ü", with: "ue")
                if !vorhanden.contains(ersatz) { liste[id, default: []].insert(ersatz) }
            }
        }
        return liste
    }()

    static func weitereForm(_ norm: String, für id: String) -> Bool {
        guard let v = vorgaben[id], v.art == .wort else { return false }
        if v.weitere.contains(where: { Freifrage.norm($0, .wort) == norm }) { return true }
        if ersatzformen[id]?.contains(norm) == true { return true }
        if id == "franzoesisch-6-verneinung-v1", v.passend.first == "Sonntag", norm == "am so" { return true }
        if id == "nmg-5-versuch-v1", v.passend.first == "Dienstag", norm == "am di" { return true }
        guard let zusatz = wortvergleich[id], v.passend.first == zusatz.ziel else { return false }
        return zusatz.formen.contains { Freifrage.norm($0, .wort) == norm }
    }

    // Diese Schreibweisen bleiben offen. Der Schritt zum Hinweis wird
    // nur auf Wunsch des Kindes als Hilfe verbucht, nie als Abgabe.
    static let nachsehen: [String: (eingabe: String, impuls: String)] = [
        "deutsch-1-laute-zusatz": ("V",
            "Schau beide Wörter noch einmal an. Ein Laut kann verschieden geschrieben werden. Welchen Buchstaben siehst du hier bei beiden ganz vorne?"),
        "deutsch-2-nomen-zusatz": ("bäume",
            "Du hast an die Mehrzahl gedacht. Ein Nomen beginnt auch mitten im Satz mit einem grossen Buchstaben. Prüfe die erste Stelle."),
        "deutsch-2-ablauf-v1": ("schälen",
            "Die Handlung passt. Sprich den Satz mit «sie» und vergleiche die Endung mit der Stelle vor «sie die Rüben»."),
        "deutsch-3-perspektive-v1": ("Wir",
            "Wie viele Drachen sprechen hier? Sag den Satz laut mit «puste». Passt die Endung zu einer Person oder zu mehreren?"),
        "englisch-4-lage-v1": ("vor",
            "Zeichne die Uhr auf ein Blatt. «Behind» bedeutet, dass die Uhr den Schlüssel verdeckt. Wo liegt der Schlüssel von dir aus gesehen?"),
        "englisch-6-zeitfolge-v1": ("wash",
            "Du hast die Handlung gefunden. Sie ist schon vorbei. Suche das Verb in der Geschichte und übernimm auch die beiden Buchstaben am Schluss."),
        "franzoesisch-3-gruss-v1": ("Cousine",
            "Eine Cousine wäre zum Beispiel das Kind einer Tante. «Ma sœur» bezeichnet hier ein Mädchen, das mit Lou zusammen ein Geschwisterpaar bildet."),
        "franzoesisch-3-animaux-zusatz": ("Katzen",
            "Die Tierart passt. «Un» zeigt, dass du nur ein Tier zeichnen sollst. Wie heisst es allein?"),
        "franzoesisch-6-meteo-zusatz": ("schneien",
            "Die Wetterart passt. Sprich «weil es …» laut. Vergleiche die Endung mit «weil es regnet»."),
        "nmg-3-beruf-v1": ("Brett",
            "Das Material stimmt. Die Schreinerin erhält mehrere Stücke davon. Sprich «ein Stück, viele Stücke» und ändere dann dein Wort."),
        "nmg-4-vergleich-v2": ("Flügelbreite",
            "Die Breite steht bei den Dingen, die gleich bleiben. Suche im ersten Satz den Unterschied zwischen den Fliegern."),
        "informatik-4-daten-v1": ("Wald.jpg",
            "Schau in die Liste über den Dateien. Die Endung nach dem Punkt steht hier für ein Foto. Welche Endung braucht der geschriebene Text?"),
        "bne-1-reden-v1": ("Lou",
            "Lou möchte Fangen spielen. Decke Lou und das Kind mit dem Wunsch nach Verstecken ab. Welcher Name bleibt sichtbar?"),
        "bne-2-wunsch-v1": ("tanzt",
            "Die Tätigkeit stimmt. Nach «möchte» brauchst du die Grundform. Vergleiche mit «Mia möchte trommeln»."),
        "bne-3-platz-v1": ("Bank",
            "Du hast eine Sitzgelegenheit genannt. Auf dem Plakat stehen mehrere. Lies das Wort direkt nach der Zahl noch einmal."),
        "bne-4-reparatur-v1": ("Türen",
            "Das Teil stimmt. Von den beiden fehlt nur eines. Was schreibst du nach «eine» auf die Bestellliste?"),
        "musik-3-melodie-v1": ("SKSK",
            "Schau auf die beiden Plätze in der Mitte. Dort kommen zwei Klatschteile direkt hintereinander. Anfang und Ende sollen gleich sein."),
        "gestalten-2-spur-v1": ("Kreis",
            "Vergleiche den Rand des Stempels mit einem runden Kreis. Bei welcher Form findest du unten eine Spitze und oben zwei Bögen?"),
        "technik-1-rollen-v1": ("Herz",
            "Vergleiche die Ecken des Lochs mit der runden Oberseite deiner Form. Welche Form aus der Aufgabe füllt auch die Zacken?"),
        "technik-4-schnitt-v1": ("links",
            "Links ist schon zugenäht. Streiche die drei geschlossenen Seiten auf einer Skizze durch. Wo kannst du die Karte noch einschieben?"),
    ]

    static func frageZumVergleich(_ text: String, für id: String) -> String? {
        guard let v = vorgaben[id], v.art != .zahl, let norm = Freifrage.norm(text, v.art) else { return nil }
        if id == "sport-5-taktik-v1", v.passend.first == "Birne",
           v.frage.contains("Die Linie zu Kiwi ist gesperrt."),
           ["kiwi", "feld kiwi", "bei kiwi", "das feld kiwi"].contains(norm) {
            return "Bei Kiwi ist Platz zum Fangen. Fahre die Linie dorthin nach. Hat der Ball auch einen freien Weg?"
        }
        // Nur das genau bekannte Wort führt zum passenden Hinweis. Auch
        // eine erkennbare Wortwurzel ist noch kein gewerteter Versuch.
        switch (id, norm) {
        case ("nmg-3-beruf-v1", "brettern"), ("nmg-3-beruf-v1", "diesen brettern"),
             ("nmg-3-beruf-v1", "aus diesen brettern"), ("nmg-3-beruf-v1", "holzbrettern"):
            return "Nach «aus diesen» endet die Mehrzahl hier auf n. Sprich nun «Die Schreinerin erhält viele …». Brauchst du das n am Schluss noch?"
        case ("deutsch-2-ablauf-v1", "schaelt"), ("deutsch-2-ablauf-v1", "schalt"):
            return "Vergleiche die Buchstaben zwischen «sch» und «lt» mit dem Wort im Satz. Wo stehen im Text zwei Punkte über einem Buchstaben?"
        case ("deutsch-2-nomen-zusatz", "Baeume"), ("deutsch-2-nomen-zusatz", "baeume"):
            return "Für diese Schreibaufgabe brauchst du den Umlaut. Suche auf der Tastatur das a mit zwei Punkten. Prüfe auch den Wortanfang."
        case ("deutsch-2-nomen-zusatz", "Bäume."):
            return "Prüfe den Wortanfang. Du setzt ein einzelnes Nomen in die Lücke. Welches Zeichen am Ende kannst du weglassen?"
        case ("deutsch-3-verb-v1", "baue"), ("deutsch-3-verb-v1", "baust"),
             ("deutsch-3-verb-v1", "gebaut"):
            return "Suche die Stelle mit Lina. Sprich den Satz mit «sie» für ein einzelnes Kind und vergleiche die Endung des Verbs."
        case ("englisch-6-zeitfolge-v1", "washes"), ("englisch-6-zeitfolge-v1", "washing"):
            return "Die Handlung passt. Suche im Text das Verb vor «our hands» und übernimm die Endung für die Vergangenheit."
        case ("franzoesisch-6-meteo-zusatz", "schneite"):
            return "Der Satz erzählt davon, was gerade passiert. Sage «weil es jetzt …» und prüfe die Endung des Verbs."
        case ("nmg-3-beruf-v1", "ein brett"), ("nmg-3-beruf-v1", "das brett"),
             ("nmg-3-beruf-v1", "holzbrett"), ("nmg-3-beruf-v1", "ein holzbrett"),
             ("bne-3-platz-v1", "die bank"), ("bne-3-platz-v1", "sitzbank"),
             ("bne-3-platz-v1", "die sitzbank"), ("bne-4-reparatur-v1", "tueren"),
             ("bne-4-reparatur-v1", "die türen"), ("bne-4-reparatur-v1", "die tueren"),
             ("bne-4-reparatur-v1", "autotüren"), ("bne-4-reparatur-v1", "autotueren"),
             ("franzoesisch-3-animaux-zusatz", "die katzen"), ("deutsch-2-ablauf-v1", "schaelen"):
            return nachsehen[id]?.impuls
        default: break
        }
        guard let probe = nachsehen[id], Freifrage.norm(probe.eingabe, v.art) == norm else { return nil }
        return probe.impuls
    }

    static func formfrage(_ norm: String, für id: String) -> String? {
        vorgaben[id]?.erneut.first { Freifrage.norm($0.key, .wort) == norm }?.value
    }

    static func hinweisZumAuftrag(_ id: String) -> String? { vorgaben[id]?.präzisierung }

    private let id: Freiheft.Kennung
    private let beginn: Int64
    private let davor: [Freiheft.Abgabe]
    private let befund: Freifrage.Befund
    private let hilfen: Int
    private let vorlesen: Bool
    private let formhinweis: Bool
    private let formhilfe: Bool
    private let hinweis: Hinweis

    public init?(blatt b: Freiheft.Blatt, eingabe: String) {
        guard !b.fertig, b.abgaben.count < 2, b.klärung.offen == nil,
              case .erkannt(let wert) = b.frage.prüfen(eingabe), !wert.passt,
              let norm = Freifrage.norm(eingabe, b.frage.art),
              let v = Self.vorgaben[b.frage.id] else { return nil }
        if v.art == .zahl {
            guard let n = Int(norm), let text = Self.zahl(v.abschnitt, n) else { return nil }
            hinweis = Hinweis(stelle: nil, impuls: text)
        } else {
            guard let wort = v.abweichend.first(where: { Freifrage.norm($0, v.art) == norm }),
                  let text = v.variante[wort] ?? v.impuls else { return nil }
            hinweis = Hinweis(stelle: v.stelle, impuls: text)
        }
        id = b.id
        beginn = b.beginn
        davor = b.abgaben
        befund = wert
        hilfen = b.hilfen
        vorlesen = b.vorlesen
        formhinweis = b.formhinweis
        formhilfe = b.formhilfe
    }

    public func anzeigen(auf b: Freiheft.Blatt) -> Hinweis? {
        guard b.id == id, b.beginn == beginn, !b.selbstVerglichen, !b.wechsel, b.klärung.offen == nil,
              b.abgaben.count == davor.count + 1, b.abgaben.starts(with: davor),
              let a = b.abgaben.last, a.befund == befund, a.hilfen == hilfen, a.vorlesen == vorlesen,
              a.formhinweis == formhinweis, a.formhilfe == formhilfe
            else { return nil }
        return hinweis
    }
}
