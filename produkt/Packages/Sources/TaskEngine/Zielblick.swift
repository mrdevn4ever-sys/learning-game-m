import Foundation

/// Redaktionelles Material ohne Bezug zu einem gespeicherten Profil.
public struct Familienübung: Identifiable, Decodable, Sendable, Equatable {
    public let id, idee, beobachten: String

    private static let register: [String: Self] = {
        guard let zeilen = try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8)),
              zeilen.count == 147 else { return [:] }
        var liste = [String: Self]()
        for z in zeilen {
            guard liste[z.id] == nil, Zielweg.finden(z.id) != nil,
                  !z.idee.isEmpty, z.beobachten.hasSuffix("?") else { return [:] }
            liste[z.id] = z
        }
        return liste
    }()

    public static func finden(_ id: String) -> Self? { register[id] }
}

/// Letzte Beobachtungen im ausgewählten Profil, getrennt nach Aufgabe,
/// Eingabeart und Kanton der Abgabe. Die Journalreihenfolge bleibt auch
/// dann massgeblich, wenn die Geräteuhr zurückgestellt wurde.
public struct Zielblick: Identifiable, Sendable, Equatable {
    public var id: String { ziel.id }
    public let ziel: Zielweg
    public let kanton: Reisekanton
    public var daheim: Familienübung? { Familienübung.finden(id) }
    public let letzte: Zielweg.Beobachtung?
    public let eingetippt: Zielweg.Beobachtung?
    public let vomSchreibblatt: Zielweg.Beobachtung?
    public let anwendung: Zielweg.Beobachtung?
    public let zusatz: Zielprobe?
    public let eigeneAngabe: Zielweg.Beobachtung?
    public let einschätzung: Zielprobe.Angabe?
    public let modul: Lernreise.Antwort?
    public let aufgaben: Int
    public let teile: [Zielweg.Beobachtung]
    let abstände: [Zielkennung: Int64]
    let zusatzverlauf: [Zielkennung: String]
    public let kurz: Freiheft.Blatt?
    public let kurzOhneTipp: Freiheft.Blatt?
    public let tagesangabe: Tagesheft.Blatt?
    public let station: Stationsjournal.Beleg?

    public var hatEintrag: Bool { letzte != nil || modul != nil }
    public var hatVerlauf: Bool { hatEintrag || kurz != nil || tagesangabe != nil || station != nil }

    public var fortschritt: String { Self.fortschritt(aufgaben) }

    public static func fortschritt(_ aufgaben: Int) -> String {
        switch aufgaben {
        case 0: "Du kannst mit einer kleinen Frage starten."
        case 1: "Du hast eine von vier Aufgaben ausprobiert."
        case 2: "Du hast zwei verschiedene Aufgaben ausprobiert."
        case 3: "Du hast drei verschiedene Aufgaben ausprobiert."
        default: "Du hast alle vier Aufgaben ausprobiert."
        }
    }

    /// Eine eigene Angabe bezieht sich nur auf den genannten Auftrag.
    /// Für den zweiten Auftrag muss auch die Ausgangsfrage sichtbar sein.
    public struct Gespräch: Identifiable, Sendable, Equatable {
        public let id, titel, angabe, aufgabe, rat: String
        public var vorlesen: String {
            [titel, "Eigene Angabe. " + angabe, aufgabe, rat].joined(separator: " ")
        }
    }

    public var gespräche: [Gespräch] {
        var liste = [Gespräch]()
        if let b = kurz, let eindruck = b.eindruck {
            let rat: String
            switch eindruck {
            case .unsicher:
                rat = "Fragt, was an der zweiten Aufgabe schon klar ist. Probiert dann gemeinsam einen Schritt."
            case .versucht:
                rat = "Lasst euch den ersten Versuch zeigen. Was hat sich von der ersten zur zweiten Aufgabe geändert?"
            case .erklärt:
                rat = "Erzählt den Weg mit eigenen Worten nach. Lasst das Kind ergänzen, was ihr ausgelassen habt."
            }
            liste.append(Gespräch(id: "kurz", titel: "Kurzaufgabe · Zweiter Auftrag", angabe: eindruck.text,
                aufgabe: b.frage.frage + "\n" + b.frage.zeigen, rat: rat))
        }
        if let b = tagesangabe, let angabe = b.angabe {
            let rat: String
            switch angabe {
            case .unsicher:
                rat = "Lest den Auftrag zusammen. Lasst das Kind zeigen, wo es unsicher war. Klärt nur diese Stelle."
            case .üben:
                rat = "Probiert den Auftrag noch einmal. Lasst das Kind wählen, bei welchem Schritt es Hilfe möchte."
            case .erklärt:
                rat = "Tauscht die Rollen. Das Kind erklärt den Weg und ihr probiert ihn aus. Wo müsst ihr nachfragen?"
            }
            liste.append(Gespräch(id: "tag", titel: "Tagesziel · " + b.id.art.titel, angabe: angabe.text,
                aufgabe: b.aufgabe, rat: rat))
        }
        return liste
    }

    /// Jeweils nur das jüngste Blatt berücksichtigen. Eine alte
    /// Unsicherheit ist keine Einschätzung der heutigen Antwort.
    public var gemeinsam: String {
        guard let letzte else {
            if let modul, !modul.passt || modul.mitTipp {
                return "Beginnt mit der Idee unten. Lasst das Kind zuerst in eigenen Worten sagen, was es herausfinden möchte."
            }
            return "Lasst das Kind zuerst selbst eine Idee zeigen. Fragt erst danach nach seinem Weg."
        }
        if let angabe = zusatz?.angabe {
            switch angabe {
            case .eingabe: return "Fragt, was das Kind eigentlich eingeben wollte. Vergleicht danach seine Idee mit dem Ergebnis."
            case .auftrag: return "Lasst das Kind den Auftrag in eigenen Worten sagen und zeigen, was gesucht ist."
            case .schritt: return "Haltet nach dem ersten Schritt an. Lasst euch zeigen, wie es von dort aus weitergehen könnte."
            case .unsicher: return "Fragt, welcher Teil schon klar ist. Probiert gemeinsam nur den nächsten Schritt."
            }
        }
        if let b = zusatz?.blätter.last(where: { $0.vergleich != nil && $0.vergleich != .ziel }) {
            switch b.art {
            case .auftrag: return "Klärt zuerst, welche Information für die Aufgabe wichtig ist."
            case .schritt: return "Lasst euch den ersten Schritt zeigen und vergleicht ihn mit der Frage."
            case .wechsel: return "Legt beide Situationen nebeneinander. Was bleibt gleich, was ändert sich?"
            }
        }
        if let probe = letzte.versuch.vorübung, probe.passt == false, let beispiel = probe.alternative {
            return "In der Vorübung wich die Wahl ab. Probiert das gemeinsam. " + beispiel + " Was fällt euch auf?"
        }
        if letzte.vergleich == .andererWert { return "Lasst die Zahl vorlesen. Prüft dann gemeinsam, wie sie zustande kam." }
        if !letzte.passt { return "Lasst euch zuerst den Auftrag zeigen. Besprecht eine Stelle, an der ihr anders vorgehen könnt." }
        if letzte.versuch.hilfe || zusatz?.früherÜben == true {
            return "Gebt bei der gemeinsamen Aufgabe zuerst Zeit für eine eigene Idee. Bietet bei Bedarf einen Hinweis an."
        }
        if case .auswahl = letzte.eingabe {
            return "Probiert es einmal ohne Antwortmöglichkeiten. Lasst euch den Weg zeigen."
        }
        return "Ändert ein Detail der Übung. Fragt, was das für den Lösungsweg bedeutet."
    }
}

public extension Lernreise {
    /// Rein lesend. Die Filter im Reisebuch verändern die Klassenauswahl
    /// des Kindes und damit offene Aufgaben nicht.
    func zielübersicht(kanton: Reisekanton, klasse: Int) -> [Zielblick] {
        guard (1...6).contains(klasse) else { return [] }
        let angebot = Zielweg.angebot(kanton, klasse)
        let ziele = Set(angebot.map(\.id))
        var gruppen = [String: [Zielweg.Beobachtung]]()
        var zuletzt = [String: Reisekanton]()
        var pausen = [Zielkennung: Int64]()
        for b in zieljournal.belege where ziele.contains(b.id.ziel) {
            if b.kanton == kanton {
                gruppen[b.id.ziel, default: []].append(b)
                if b.versuch.kanton == kanton && zuletzt[b.id.ziel] == kanton, let pause = b.pause {
                    pausen[b.id] = pause
                }
            }
            if b.id.teil != .einstieg { zuletzt[b.id.ziel] = b.kanton }
        }
        // Eine Angabe zu einem früheren Teil kann nach der jüngsten
        // Hauptantwort eintreffen. Entscheidend ist die Reihenfolge der
        // bestätigten Angaben im gewählten Kanton, auch nach Uhrwechsel.
        var letzteAngaben = [String: Zielkennung]()
        for s in schritte {
            switch s.aktion {
            case .zielwegV1(let id, .probeV1(.einschätzen)), .zielwegV2(let id, .probeV1(.einschätzen)):
                if ziele.contains(id.ziel), zieljournal.probe(id)?.kanton == kanton {
                    letzteAngaben[id.ziel] = id
                }
            default: continue
            }
        }
        var module = [String: Lernreise.Antwort]()
        for a in verlauf.reversed() where a.kanton == kanton && a.karte.stufe == klasse {
            if let frage = Modulfrage.finden(a.karte.id), module[frage.abschnitt] == nil {
                module[frage.abschnitt] = a
            }
        }
        var kurz = [String: Freiheft.Blatt]()
        var erster = [String: Freiheft.Blatt]()
        for b in freiheft.blätter where b.id.ort == kanton && ziele.contains(b.id.ziel) {
            if b.selbstVerglichen || !b.abgaben.isEmpty { kurz[b.id.ziel] = b }
            if let a = b.abgaben.first, a.ohneHilfe { erster[b.id.ziel] = b }
        }
        return angebot.map { ziel in
            let reihe = gruppen[ziel.id] ?? []
            let teile = Zielweg.Teil.allCases.compactMap { teil in reihe.last { $0.id.teil == teil } }
            var abstände = [Zielkennung: Int64]()
            var zusatzverlauf = [Zielkennung: String]()
            for b in teile {
                abstände[b.id] = pausen[b.id]
                zusatzverlauf[b.id] = zieljournal.probe(b.id)?.verlaufstext
            }
            let eigen = reihe.last { b in
                if case .tastatur = b.eingabe { return !b.versuch.hilfe }
                return false
            }
            let blatt = reihe.last { b in
                if case .schreibblattV1 = b.eingabe { return !b.versuch.hilfe }
                return false
            }
            let angabe = letzteAngaben[ziel.id].flatMap { id in reihe.last { $0.id == id } }
            return Zielblick(ziel: ziel, kanton: kanton, letzte: reihe.last, eingetippt: eigen,
                vomSchreibblatt: blatt,
                anwendung: reihe.last { $0.id.teil == .anwenden },
                zusatz: reihe.last.flatMap { zieljournal.probe($0.id) },
                eigeneAngabe: angabe,
                einschätzung: angabe.flatMap { zieljournal.probe($0.id)?.angabe },
                modul: module[ziel.id], aufgaben: Set(reihe.map(\.id.teil)).count,
                teile: teile, abstände: abstände, zusatzverlauf: zusatzverlauf,
                kurz: kurz[ziel.id], kurzOhneTipp: erster[ziel.id],
                tagesangabe: tagesheft.letzterEintrag(kanton, ziel: ziel.id),
                station: Tagesweg.finden(ziel.id, ort: kanton).flatMap { stationen.letzter(kanton, $0.station.code) })
        }
    }
}
