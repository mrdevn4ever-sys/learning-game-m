import Foundation

/// Die eigentliche Eingabe bleibt in der Ansicht. Abgelegt wird nach
/// ausdrücklicher Abgabe nur eine Kennung aus dem geschlossenen Vergleich.
public struct Freiheft: Sendable, Equatable {
    public struct Kennung: Codable, Sendable, Hashable, Identifiable {
        public let ort: Reisekanton
        public let ziel: String
        public let nummer: Int
        public var id: String { "\(ort.rawValue)-\(ziel)-\(nummer)" }
    }

    public enum Eindruck: String, Sendable, Codable, CaseIterable {
        case erklärt, versucht, unsicher
        public var text: String {
            switch self {
            case .erklärt: "Ich habe meinen Weg erklärt."
            case .versucht: "Ich habe die zweite Aufgabe ausprobiert."
            case .unsicher: "Ich möchte noch einmal üben."
            }
        }
    }

    public enum Schritt: Codable, Sendable, Equatable {
        case beginnen
        case hilfe(Int)
        case frageHören
        case sprachfrageHörenV1
        case formhinweisV1
        case formhilfeV1
        case rückfrageV1(Klärung.Schritt)
        case abgeben(Freifrage.Befund)
        case vergleichen
        case zeigen
        case einschätzen(Eindruck)
    }

    public struct Abgabe: Sendable, Equatable {
        public let befund: Freifrage.Befund
        public let hilfen: Int
        public let vorlesen: Bool
        public let formhinweis: Bool
        public let formhilfe: Bool
        public var ohneHilfe: Bool { hilfen == 0 && !vorlesen && !formhinweis && !formhilfe }
        public let zeit: Int64
        public var beschreibung: String {
            let befund = self.befund.passt ? "Der Eintrag passt zu einer hinterlegten Lösung." :
                "Der Eintrag passt hier noch nicht."
            let stufe = ["Weder Tipp noch Beispiel geöffnet.", "Tipp geöffnet.", "Tipp und Beispiel geöffnet."][hilfen]
            let form = (formhinweis ? " Hinweis zur Antwortform angefragt." : "") +
                (formhilfe ? " Übung zur Antwortform angefragt." : "")
            return befund + " " + stufe + form + (vorlesen ? " Vorlesen angefragt." : "")
        }
    }

    public struct Blatt: Sendable, Equatable, Identifiable {
        public let id: Kennung
        public let frage: Freifrage
        public let beginn: Int64
        public let schonBearbeitet: Bool
        fileprivate let epoche: Int
        public fileprivate(set) var hilfen = 0
        public fileprivate(set) var vorlesen = false
        public fileprivate(set) var formhinweis = false
        public fileprivate(set) var formhilfe = false
        public fileprivate(set) var abgaben = [Abgabe]()
        public fileprivate(set) var klärung = Klärung()
        /// Eine Abgabe behält ihren damaligen Hilfestand. Nachträglich
        /// geöffnete Hilfen bis zum nächsten Entscheid separat ausweisen.
        var nachtrag: String? {
            guard !fertig, let erste = abgaben.last else { return nil }
            var änderung = [String]()
            if hilfen > erste.hilfen {
                if erste.hilfen == 0 { änderung.append("Tipp geöffnet") }
                if hilfen == 2 { änderung.append("Beispiel geöffnet") }
            }
            if vorlesen && !erste.vorlesen { änderung.append("Vorlesen angefragt") }
            guard !änderung.isEmpty else { return nil }
            return "Nach der ersten Abgabe · " + änderung.joined(separator: " · ") + "."
        }

        public var darfNachfragen: Bool {
            !fertig && abgaben.count == 1 && abgaben.first?.befund.passt == false
        }
        public fileprivate(set) var selbstVerglichen = false
        public fileprivate(set) var wechsel = false
        public fileprivate(set) var eindruck: Eindruck?
        public fileprivate(set) var abschluss: Int64?
        fileprivate var zeitabschnitt: Int?
        fileprivate var beibehaltenerTermin: Int64?
        fileprivate var formtermin: Int64?
        public var fertig: Bool { abschluss != nil }
        public var üben: Bool {
            abgaben.first?.befund.passt != true || abgaben.first?.hilfen != 0 || vorlesen || formhinweis || formhilfe || eindruck == .unsicher
        }

        var hilfenBeimVergleich: String? {
            guard selbstVerglichen else { return nil }
            return "Beim Vergleich · Hilfestufe \(hilfen) von 2." + (vorlesen ? " Vorlesen angefragt." : "")
        }

        var angabeZurZweitenAufgabe: String? {
            guard wechsel else { return nil }
            if let eindruck { return "Eigene Angabe · " + eindruck.text }
            return "Zur zweiten Aufgabe ist keine eigene Einschätzung eingetragen."
        }

        public var text: String { beschreibung(mitNachtrag: true) }

        // Die offene Ansicht zeigt später angeforderte Hilfen sofort.
        // Der Export behält den Stand der bestätigten Abgabe.
        private func beschreibung(mitNachtrag: Bool) -> String {
            var sätze = [String]()
            if schonBearbeitet { sätze.append("Die Aufgabe war schon einmal offen.") }
            for (i, a) in abgaben.enumerated() {
                sätze.append((i == 0 ? "Erster Versuch · " : "Nach dem Prüfhinweis · ") + a.beschreibung)
            }
            if mitNachtrag, let nachtrag { sätze.append(nachtrag) }
            if darfNachfragen { sätze.append("Die zweite Eingabe ist noch offen.") }
            if !klärung.blätter.isEmpty {
                sätze.append("Die Rückfragen zählen getrennt von der Kurzantwort.")
            } else if klärung.angabe != nil {
                sätze.append("Deine eigene Angabe zählt getrennt von der Kurzantwort.")
            }
            if selbstVerglichen {
                sätze.append("Lösung zum eigenen Vergleich geöffnet. Keine weitere Eingabe bewertet.")
                if mitNachtrag, let hilfenBeimVergleich { sätze.append(hilfenBeimVergleich) }
            }
            // Anfragen nach der ersten Abgabe gehören erst mit der Korrektur
            // oder dem ausdrücklich geöffneten Vergleich in den Bericht.
            if mitNachtrag || selbstVerglichen {
                let wann = abgaben.isEmpty || selbstVerglichen ? "" : "Nach der ersten Abgabe · "
                if formhinweis && abgaben.last?.formhinweis != true {
                    sätze.append(wann + "Du hast einen Hinweis zur Antwortform angefragt.")
                }
                if formhilfe && abgaben.last?.formhilfe != true {
                    sätze.append(wann + "Du hast die Übung zur Antwortform angefragt.")
                }
            }
            if abgaben.isEmpty && !fertig { sätze.append("Noch keine bestätigte Eingabe.") }
            if wechsel { sätze.append("Vergleich zur zweiten Aufgabe geöffnet.") }
            if let angabeZurZweitenAufgabe { sätze.append(angabeZurZweitenAufgabe) }
            return sätze.joined(separator: " ")
        }

        public var berichtszeit: Int64 { abschluss ?? abgaben.last?.zeit ?? 0 }
        public var zeitbezug: String {
            if selbstVerglichen { return "Lösung zum Vergleich geöffnet" }
            return abgaben.count == 2 ? "Zweite Abgabe" : "Erste Abgabe"
        }

        public var bericht: String {
            var zeilen = ["Kurzaufgabe ohne Auswahl · \(id.ort.rawValue) · \(frage.klasse). Klasse · \(frage.fach.titel) · \(frage.titel)",
                          frage.frage, beschreibung(mitNachtrag: false)]
            if !abgaben.isEmpty {
                zeilen.append("Die Angaben beim Versuch beschreiben die Hilfen bis zu dieser Abgabe. Ein Vorlesewunsch belegt kein Zuhören.")
            }
            if abgaben.last?.formhinweis == true || (selbstVerglichen && formhinweis) {
                zeilen.append("Die Anfrage belegt kein Lesen. Der eingegebene Text wird nicht gespeichert.")
            }
            if abgaben.last?.formhilfe == true || (selbstVerglichen && formhilfe) {
                zeilen.append("Die Anfrage zur Antwortform belegt keine Bearbeitung. Die Wahl in der Übung wird nicht gespeichert.")
            }
            if klärung.benutzt { zeilen.append(klärung.bericht) }
            if let hilfenBeimVergleich { zeilen.append(hilfenBeimVergleich) }
            zeilen.append("Andere Hilfen, Lösungsweg und selbstständige Anwendung bleiben offen.")
            return zeilen.joined(separator: "\n")
        }
    }

    private struct Ort: Sendable, Equatable, Hashable {
        let kanton: Reisekanton
        let ziel: String
    }

    public private(set) var blätter = [Blatt]()
    private var index = [Ort: Int]()
    private var gezeigt = Set<String>()
    private var epoche = 0
    private var letzteZeit: Int64?

    public init() {}

    public func letztes(_ ziel: String, ort: Reisekanton) -> Blatt? {
        index[Ort(kanton: ort, ziel: ziel)].map { blätter[$0] }
    }

    public func nächste(_ ziel: String, ort: Reisekanton) -> Kennung {
        Kennung(ort: ort, ziel: ziel, nummer: (letztes(ziel, ort: ort)?.id.nummer ?? 0) + 1)
    }

    /// Die Zeit der Kurzaufgabe bleibt von der freiwilligen Einschätzung
    /// im Tagesheft getrennt. Ein bloss begonnener Versuch hat kein Ende.
    func nächsterTag(_ b: Blatt, jetzt: Int64) -> Int64? {
        let maximum: Int64 = 253_402_300_799
        guard let ende = b.abschluss, b.zeitabschnitt == epoche, b.epoche == epoche,
              b.beginn > 0, ende >= b.beginn, jetzt >= ende,
              (1...maximum).contains(jetzt), jetzt >= (letzteZeit ?? ende) else { return nil }
        let neu = ende + 86_400
        let ab = min(neu, b.beibehaltenerTermin ?? neu)
        return ab <= maximum ? ab : nil
    }

    /// Nach einer bestätigten Abgabe mit angefragter Formübung hat die
    /// Übertragung auf eine andere Aufgabe einen eigenen Tagesabstand.
    /// Die Wiederholung derselben Kurzfrage bleibt davon unabhängig.
    func anwendungAb(_ b: Blatt, jetzt: Int64) -> Int64? {
        guard let wiederholung = nächsterTag(b, jetzt: jetzt) else { return nil }
        guard let t = b.formtermin else { return wiederholung }
        return t <= 253_402_300_799 ? t : nil
    }

    public func hinweis(_ ziel: String, ort: Reisekanton, jetzt: Int64 = Int64(Date().timeIntervalSince1970)) -> String {
        guard let b = letztes(ziel, ort: ort) else { return "Probiere eine Kurzaufgabe ohne Antwortvorschläge." }
        guard b.fertig else { return "Du kannst deine offene Kurzaufgabe fortsetzen." }
        let weg: String
        if b.wechsel && b.eindruck == nil {
            weg = "Du kannst die zweite Aufgabe noch einschätzen. Das ist freiwillig. Wenn du neu anfängst, geht das für diesen Versuch nicht mehr. "
        } else {
            weg = b.üben ? "Du kannst den Lösungsweg anschauen oder selbst noch einmal beginnen. " : ""
        }
        guard let ab = nächsterTag(b, jetzt: jetzt) else {
            return weg + "Der Zeitabstand ist unklar. Du kannst frei üben."
        }
        if b.beibehaltenerTermin != nil {
            return weg + (jetzt >= ab
                ? "Du hast vor dem Termin angefangen. Die geplante Wiederholung ist jetzt dran."
                : "Du hast vor dem Termin geübt. Die geplante Wiederholung bleibt.")
        }
        if b.üben {
            return weg + (jetzt >= ab ? "Laut Geräteuhr ist mindestens ein Tag vorbei." : "Probiere es nach einem Tag wieder.")
        }
        return weg + (jetzt >= ab
            ? "Seit der Abgabe ist laut Geräteuhr mindestens ein Tag vorbei. Erkläre deinen Weg noch einmal."
            : "Versuche die Aufgabe nach einem Tag noch einmal. Die Frage bleibt gleich.")
    }

    mutating func gerätezeit(_ zeit: Int64) {
        if zeit == 0 || zeit < (letzteZeit ?? 0) { epoche += 1 }
        letzteZeit = zeit
    }

    /// Für das flüchtige Üben und das Reiseheft gelten dieselben Regeln.
    @discardableResult
    public mutating func anwenden(_ id: Kennung, _ schritt: Schritt, ort: Reisekanton, klasse: Int,
                                  zeit: Int64 = Int64(Date().timeIntervalSince1970)) -> Bool {
        guard (0...253_402_300_799).contains(zeit), id.ort == ort, let f = Freifrage.finden(id.ziel),
              klasse == f.klasse, ort.fächer(stufe: klasse).contains(f.fach) else { return false }
        let key = Ort(kanton: ort, ziel: id.ziel)
        let takt = epoche + ((zeit == 0 || zeit < (letzteZeit ?? 0)) ? 1 : 0)
        if schritt == .beginnen {
            guard id == nächste(id.ziel, ort: ort), letztes(id.ziel, ort: ort)?.fertig != false else { return false }
            var neu = Blatt(id: id, frage: f, beginn: zeit, schonBearbeitet: gezeigt.contains(f.id), epoche: takt)
            if let alt = letztes(id.ziel, ort: ort), let ab = nächsterTag(alt, jetzt: zeit) {
                if zeit < ab { neu.beibehaltenerTermin = ab }
                if let t = alt.formtermin, zeit < t { neu.formtermin = t }
            }
            index[key] = blätter.count
            blätter.append(neu)
            gezeigt.insert(f.id)
            gerätezeit(zeit)
            return true
        }
        guard let i = index[key], blätter[i].id == id else { return false }
        var b = blätter[i]
        if b.klärung.offen != nil {
            guard case .rückfrageV1 = schritt else { return false }
        }
        switch schritt {
        case .beginnen: return false
        case .rückfrageV1(let aktion):
            guard b.darfNachfragen, b.klärung.anwenden(aktion, id: id, frage: f) else { return false }
        case .hilfe(let stufe):
            guard !b.fertig, stufe == b.hilfen + 1, stufe <= 2 else { return false }
            b.hilfen = stufe
        case .formhinweisV1:
            guard !b.fertig, !b.formhinweis else { return false }
            b.formhinweis = true
        case .formhilfeV1:
            // Die Anforderung allein bleibt nachvollziehbar. Das Wiederlesen
            // eines alten Journals darf nicht vom heutigen Katalog abhängen.
            guard !b.fertig, !b.formhilfe else { return false }
            b.formhilfe = true
        case .sprachfrageHörenV1:
            // Wie beim deutschen Vorlesewunsch gilt beim Wiederlesen
            // das Fach. Änderungen an den Zitaten oder Stimmen dürfen
            // einen bereits gespeicherten Wunsch nicht ungültig machen.
            guard !b.fertig, !b.vorlesen, f.fach == .englisch || f.fach == .franzoesisch else { return false }
            b.vorlesen = true
        case .frageHören:
            guard !b.fertig, !b.vorlesen, f.fach != .englisch, f.fach != .franzoesisch else { return false }
            b.vorlesen = true
        case .abgeben(let befund):
            guard !b.fertig, b.abgaben.count < 2, f.gültig(befund) else { return false }
            b.abgaben.append(Abgabe(befund: befund, hilfen: b.hilfen, vorlesen: b.vorlesen,
                                    formhinweis: b.formhinweis, formhilfe: b.formhilfe, zeit: zeit))
            if befund.passt || b.abgaben.count == 2 { b.abschluss = zeit; b.zeitabschnitt = takt }
        case .vergleichen:
            guard !b.fertig else { return false }
            b.selbstVerglichen = true
            b.abschluss = zeit
            b.zeitabschnitt = takt
        case .zeigen:
            guard b.fertig, !b.wechsel else { return false }
            b.wechsel = true
        case .einschätzen(let eindruck):
            guard b.wechsel, b.eindruck == nil else { return false }
            b.eindruck = eindruck
        }
        // Die Anfrage allein löst keine Frist aus. Ein schon früher
        // begonnener Versuch lässt auch die Anwendungsfrist stehen.
        if b.fertig, !blätter[i].fertig, b.formtermin == nil,
           b.abgaben.contains(where: { $0.formhilfe }) {
            b.formtermin = zeit + 86_400
        }
        blätter[i] = b
        gerätezeit(zeit)
        return true
    }
}
