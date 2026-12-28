/// Die zweite Situation hat ein eigenes Blatt. Im Protokoll bleiben nur
/// die bewusst gewählten Schritte, keine Texte, Zeichnungen oder Aufnahmen.
public extension Stationsjournal {
    enum Abruf: String, Codable, Equatable, Sendable {
        case zuerst, nachPause
        public var titel: String {
            self == .zuerst ? "Meine zweite Aufgabe" : "Noch einmal nach einer Pause"
        }
    }

    enum Arbeitsform: String, Codable, CaseIterable, Equatable, Sendable {
        case entwurf, erklärt, papier, offen
        public var titel: String {
            switch self {
            case .entwurf: "Meinen Entwurf vergleichen"
            case .erklärt: "Ich habe es laut erklärt."
            case .papier: "Ich habe es auf Papier oder mit Dingen versucht."
            case .offen: "Noch kein Versuch"
            }
        }
        public var meldung: String {
            switch self {
            case .entwurf: "Entwurf auf dem Blatt bestätigt."
            case .erklärt: "Eigene Angabe · laut erklärt."
            case .papier: "Eigene Angabe · auf Papier oder mit Dingen versucht."
            case .offen: "Ohne eigenen Versuch weiter."
            }
        }
    }

    enum Eigenzug: Codable, Equatable, Sendable {
        case beginnen, vorlage, hilfe(Int), festhalten(Arbeitsform), vergleichen
        case einschätzen(Anwendung), ohneAngabe
    }

    struct Eigenweg: Equatable, Sendable {
        public let abruf: Abruf
        public private(set) var hilfen = 0
        public private(set) var mitVorlage = false
        public private(set) var form: Arbeitsform?
        public private(set) var vergleich: ZweiteAufgabe = .verdeckt
        public private(set) var fertig = false

        mutating func anwenden(_ zug: Eigenzug) -> Bool {
            guard !fertig else { return false }
            switch zug {
            case .vorlage where !mitVorlage && form == nil:
                mitVorlage = true
            case .hilfe(let nr) where nr == hilfen + 1 && nr <= 2 && form == nil:
                hilfen = nr
            case .festhalten(let wahl) where form == nil:
                form = wahl
            case .vergleichen where form != nil && vergleich == .verdeckt:
                vergleich = .verglichen
            case .einschätzen(let wert) where vergleich == .verglichen:
                guard form != .offen || wert == .offen else { return false }
                vergleich = .eigeneAngabe(wert)
                fertig = true
            case .ohneAngabe where vergleich == .verglichen:
                fertig = true
            default: return false
            }
            return true
        }

        public var bericht: String {
            var teile = [abruf.titel, "Geöffnete Hilfen vor dem Vergleich · \(hilfen) von 2.",
                         form?.meldung ?? "Keine Arbeitsform bestätigt."]
            if mitVorlage { teile.append("Ausgangsmaterial vor dem Vergleich geöffnet.") }
            if !vergleich.sichtbar { teile.append("Vergleich noch geschlossen.") }
            else if abruf == .nachPause { teile.append(vergleich.beschreibung) }
            teile.append("Inhalt und Ausführung wurden nicht geprüft.")
            return teile.joined(separator: " ")
        }

        /// Ältere Journale bleiben lesbar. Für neue Angaben sind
        /// «versucht» und «noch nicht versucht» unvereinbar.
        public var angaben: [Anwendung] {
            guard !fertig, vergleich == .verglichen, let form, form != .offen else { return [] }
            return [.passt, .unsicher, .üben]
        }

        public var fortsetzung: String {
            if vergleich.sichtbar && form == .offen {
                return "Der Vergleich ist offen. Du kannst ohne Einschätzung abschliessen."
            }
            if vergleich.sichtbar { return "Der Vergleich ist offen. Du kannst noch eine Angabe machen." }
            if form != nil { return "Deine Wahl ist vermerkt. Der Vergleich ist noch zu." }
            return hilfen == 0 ? "Der Vergleich ist noch zu." : "Hilfe \(hilfen) ist offen. Der Vergleich ist noch zu."
        }
    }

    /// Dieselbe Entscheidung für den direkten Einstieg und den Rückblick.
    /// Vor der Wahl wird weder die vorige Lösung angezeigt noch vorgelesen.
    func abrufBereit(_ id: Kennung, jetzt: Int64) -> Bool {
        guard let ab = zweittermin(id, jetzt: jetzt) else { return false }
        return jetzt >= ab
    }

    /// Die normale Wiederholung der Kontrollfrage bleibt erhalten. Zum
    /// erneuten Abruf gehört mindestens ein Tag seit dem ersten Vergleich.
    func zweittermin(_ id: Kennung, jetzt: Int64) -> Int64? {
        guard istAktuell(id), let alt = letzter(id.kanton, id.code),
              alt.erneuterWeg == nil, alt.ersterWeg?.fertig != false, alt.zweite.sichtbar,
              let zeit = alt.vergleichszeit, zeit >= alt.zeit, zeit <= 253_402_214_399,
              let frage = termin(id.kanton, id.code, jetzt: jetzt) else { return nil }
        return max(zeit + 86_400, frage)
    }
}

public extension Stationsjournal.Beleg {
    var eigenerWeg: Stationsjournal.Eigenweg? { erneuterWeg ?? ersterWeg }

    var einschätzungen: [String] {
        guard let erneut = erneuterWeg else {
            return zweite.angabe.map { ["Deine Einschätzung · " + $0.titel] } ?? []
        }
        return ["Erster Vergleich · " + (zweite.angabe?.titel ?? "Ohne Einschätzung."),
                "Nach der Pause · " + (erneut.vergleich.angabe?.titel ?? "Ohne Einschätzung.")]
    }

    var fortsetzungZweitauftrag: String? {
        if let weg = eigenerWeg {
            return weg.fertig ? nil : weg.abruf.titel + " · " + weg.fortsetzung
        }
        return zweite == .verglichen ? "Du kannst die zweite Aufgabe noch einschätzen." : nil
    }

    /// Die zurückgestellte Aufgabe zeigt bei einem erneuten Abruf weder
    /// die vorige Kontrollfrage noch eine frühere Selbsteinschätzung.
    var arbeitsblatt: Eigenblatt? {
        guard let weg = eigenerWeg, !weg.fertig else { return nil }
        return Eigenblatt(blatt.station, weg)
    }

    struct Eigenblatt: Equatable, Sendable {
        public let titel, auftrag: String
        public let begleitung: String?
        public let ausgang: [String]
        public let hilfen: [String]
        public let kontrolle: String?
        public let weg: Stationsjournal.Eigenweg
        public let sprechfolge: [Sprachstück]

        fileprivate init(_ s: Lernstation, _ weg: Stationsjournal.Eigenweg) {
            self.weg = weg
            titel = weg.abruf.titel
            auftrag = s.wechsel
            begleitung = s.sportplanung ? s.planhinweis : (s.werkstation ? s.werkhinweis : nil)
            // Hintergrundwissen kann bereits einen Lösungsweg erklären.
            // Es erscheint erst mit der ausdrücklich geöffneten zweiten Hilfe.
            let erklärung = weg.hilfen == 2 ? s.wissen : nil
            ausgang = weg.mitVorlage ? [s.impuls, s.befund, erklärung, s.auftrag].compactMap { $0 } : []
            hilfen = Array(s.hilfenZumWechsel.prefix(weg.hilfen))
            kontrolle = weg.vergleich.sichtbar ? s.pruefen : nil

            var teile = [Sprachstück(text: titel, fach: .deutsch)]
            if let begleitung { teile.append(Sprachstück(text: begleitung, fach: .deutsch)) }
            teile += Sprachstück.anweisung(auftrag, fach: s.fach)
            for (index, text) in ausgang.enumerated() {
                if s.fremdsprache && index == 0 && s.impuls != nil {
                    // Die vollständige Nachricht trägt keine Anführungszeichen.
                    teile.append(Sprachstück(text: text, fach: s.fach))
                } else {
                    teile += Sprachstück.anweisung(text, fach: s.fach)
                }
            }
            for text in hilfen { teile += Sprachstück.anweisung(text, fach: s.fach) }
            if let kontrolle { teile += Sprachstück.anweisung(kontrolle, fach: s.fach) }
            sprechfolge = teile
        }

        public var vorlesen: String {
            var teile = [titel, begleitung, auftrag].compactMap { $0 }
            teile += ausgang
            teile += hilfen
            if let kontrolle { teile.append(kontrolle) }
            return teile.joined(separator: " … ")
        }
    }
}

extension Lernstation {
    /// Erst die neue Aufgabe untersuchen, dann einen möglichen Weg
    /// ausprobieren. Die ursprüngliche Musterlösung bleibt geschlossen.
    var hilfenZumWechsel: [String] {
        switch code {
        case "MA.1.A.1.b":
            return ["Zeige zuerst nur die Vögel, die am Anfang auf dem Ast sitzen.",
                    "Beuge für jeden Vogel, der wegfliegt, einen Finger. Was machst du, wenn einer landet?"]
        case "MA.1.A.4.h":
            return ["Wie oft bekommst du die beiden Bonuskarten in dieser Runde?",
                    "Lege die Bonuskarten zur Seite. Teile die übrigen Karten gleichmässig auf die Päckli auf."]
        case "MI.1.4.a":
            return ["Welches kleine Wort in der Frage des Hasen hat sich geändert?",
                    "Stelle dir vor, du willst mitspielen. Welche Nachricht hilft dir, rechtzeitig zu kommen?"]
        case "MI.2.1.g":
            return ["Zeichne die beiden erlaubten Reihen untereinander.",
                    "Vergleiche jede Reihe mit der Nachricht. Male für jede andere Stelle einen Punkt. Wie viele Punkte sind jetzt erlaubt?"]
        default: break
        }
        let erster: String
        let zweiter: String
        switch fach {
        case .mathematik:
            erster = "Was kennst du schon? Was sollst du herausfinden?"
            zweiter = "Zeichne oder lege die Angaben. Zeige bei jedem Schritt, was sich verändert und was gleich bleibt."
        case .deutsch:
            erster = "Sag mit eigenen Worten, was du diesmal tun sollst."
            zweiter = "Wähle ein wichtiges Wort aus dem Auftrag. Prüfe an einem Satz, ob deine Idee dazu passt."
        case .englisch, .franzoesisch:
            erster = "Wer sagt oder schreibt hier etwas? Wem soll die Nachricht helfen?"
            zweiter = "Suche ein bekanntes Wort. Nimm die Situation dazu. Welche Bedeutung passt hier?"
        case .nmg, .bne:
            erster = "Was kannst du beobachten? Was vermutest du nur?"
            zweiter = "Nenne eine Spur für deine Idee. Was müsstest du noch wissen, um sicher zu sein?"
        case .informatik:
            erster = "Welche Angabe oder Regel brauchst du für die neue Aufgabe?"
            zweiter = "Probiere deine Idee an einem kleinen Beispiel. Ändere eine Sache. Passt deine Idee noch?"
        case .sport:
            erster = "Wie kannst du den neuen Plan mit Zeichen oder Figuren zeigen?"
            zweiter = "Zeige zuerst den Start, dann die nächste Bewegung. Wo braucht es Platz oder ein Zeichen zum Stoppen?"
        case .musik:
            erster = "Achte zuerst nur auf eine Sache, etwa den Einsatz, die Höhe oder die Pausen."
            zweiter = "Zeige das Gehörte oder deine Idee mit Punkten und Lücken. Wo ändert sich etwas?"
        case .gestalten:
            erster = "Welche Stelle im Bild ist dir diesmal wichtig?"
            zweiter = "Skizziere zwei kleine Möglichkeiten. Zeige, was sich bei Form, Farbe oder Abstand ändert."
        case .technik:
            erster = "Was soll dein Entwurf leisten? Zeichne die wichtigste Stelle."
            zweiter = "Verändere nur einen Teil der Skizze. Erkläre, was das für die Aufgabe bedeutet."
        }
        return [erster, zweiter]
    }
}

public extension Sprachstück {
    static func anweisung(_ text: String, fach: Reisefach) -> [Self] {
        guard fach == .englisch || fach == .franzoesisch else {
            return [Self(text: text, fach: .deutsch)]
        }
        return teilen(text, fach: fach)
    }
}
