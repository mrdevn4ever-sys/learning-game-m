import Foundation

/// Bestätigte Wahlen und getrennt davon ausdrücklich eingetragene
/// Selbstauskünfte. Keine Entwürfe, Profilnamen, Fotos oder Aufnahmen.
public extension Lernreise {
    /// Journalreihenfolge der letzten Abgabe oder des eigenen Vergleichs.
    /// Weder die Öffnungsreihenfolge noch eine verstellte Uhr sortiert um.
    var kurzberichte: [Freiheft.Blatt] {
        let erfasst = freiheft.blätter.filter { !$0.abgaben.isEmpty || $0.selbstVerglichen }
        guard erfasst.count > 1 else { return erfasst }
        var offen = Dictionary(uniqueKeysWithValues: erfasst.map { ($0.id, $0) })
        var neueste = [Freiheft.Blatt]()
        for eintrag in schritte.reversed() {
            guard case .freiversuchV1(let id, let schritt) = eintrag.aktion else { continue }
            switch schritt {
            case .abgeben, .vergleichen:
                if let b = offen.removeValue(forKey: id) { neueste.append(b) }
            default: continue
            }
            if offen.isEmpty { break }
        }
        return erfasst.filter { offen[$0.id] != nil } + neueste.reversed()
    }

    func bericht() -> String {
        var zeilen = [
            "Chnobel · Lernreise",
            "Auswahlaufgaben · Version 1",
            "Die Daten stammen von der Geräteuhr. Die Auswahl belegt weder eine freie Antwort noch eine praktische Ausführung.",
            "Tipp und Vorlesewunsch beziehen sich auf diese einzelne Abgabe."
        ]
        let freie = kurzberichte
        let reisen = album.ausflüge.compactMap(\.bericht)
        if reisen.isEmpty && bildheft.einträge.isEmpty && tagesheft.blätter.isEmpty && freie.isEmpty && jahresmappe.blätter.allSatisfy({ $0.abgabe == nil }) && verlauf.isEmpty && zieljournal.belege.isEmpty && laborjournal.belege.isEmpty && stationen.belege.isEmpty && sprache.einträge.isEmpty {
            zeilen.append(legeeinträge.isEmpty ? "Noch keine bestätigten Antworten." : "Noch keine bestätigten Auswahlantworten.")
        }
        let format = ISO8601DateFormatter()
        for a in verlauf {
            let k = a.karte
            let zeit = a.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(a.zeit)))
            zeilen.append("")
            zeilen.append("\(zeit) · \(a.kanton.rawValue) · \(k.stufe). Klasse · \(k.fach.titel) · \(k.id)")
            if let frage = Modulfrage.finden(k.id) {
                zeilen.append("Modultest · " + frage.titel + " · Frage " + frage.variante)
                zeilen.append(a.mitTipp ? "Mit Kartentipp." : "Ohne geöffneten Kartentipp. Andere Hilfen sind unbekannt.")
            }
            zeilen.append(k.frage)
            zeilen.append("Gewählt wurde «" + k.antworten[a.wahl] + "».")
            zeilen.append(a.passt ? "Die Wahl passt." : "Hier passt «" + k.antworten[k.richtig] + "».")
            zeilen.append(k.grund)
            if let schritt = Modulfrage.finden(k.id)?.prüfschritt(für: a) {
                zeilen.append("Zum Nachprüfen · " + schritt)
            }
            if a.mitTipp { zeilen.append("Tipp geöffnet.") }
            if a.tonAngefordert {
                zeilen.append("Vorlesen angefordert.")
                zeilen.append(a.kartenstimme.bericht)
            }
        }
        if !lektionen.einträge.isEmpty {
            zeilen += ["", "Lektionschecks · Freiwillige Angaben nach dem Vergleich"]
            for e in lektionen.einträge {
                let datum = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", datum, e.bericht]
            }
        }
        if !reisen.isEmpty {
            zeilen += ["", "Nach Luzern · Spielpläne und bestätigte Wahlen",
                       "Die Halte und Zeiten sind erfunden. Alle Wege und Orte stehen auch mit Hilfe offen."]
            zeilen += reisen
        }
        if !bildheft.einträge.isEmpty {
            zeilen += ["", "Bilder entdecken · bestätigte Wahlen"]
            for e in bildheft.einträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", zeit, e.bericht]
            }
        }
        if !tagesheft.blätter.isEmpty {
            zeilen += ["", "Tagesziele · Offene Aufgaben und freiwillige Angaben"]
            for b in tagesheft.blätter {
                let t = b.ende ?? b.beginn
                let zeit = t == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(t)))
                zeilen += ["", (b.ende == nil ? "Beginn · " : "Ende · ") + zeit, b.bericht]
            }
        }
        if !freie.isEmpty {
            zeilen += ["", "Kurzaufgaben ohne Antwortvorschläge",
                       "Die App vergleicht kurze Eingaben mit hinterlegten Lösungen. Der eingegebene Text bleibt ausserhalb des Hefts."]
            for b in freie {
                let t = b.berichtszeit
                let zeit = t == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(t)))
                zeilen += ["", b.zeitbezug + " · " + zeit, b.bericht]
            }
        }
        if !sprache.einträge.isEmpty {
            zeilen += ["", "Wortkarten und Nachrichten",
                       "Ein Wortvergleich erfasst die Form auf der Karte. Ein Tonstart belegt kein Zuhören. Weitere Hilfen sind unbekannt."]
            for e in sprache.einträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", zeit, e.bericht]
            }
        }
        if !stationen.belege.isEmpty {
            zeilen += ["", "Lernstationen · Kontrollfragen",
                       "Das Heft unterscheidet Eingabe und Auswahl. Werkzeugnutzung, eigener Lösungsweg und Übertragung bleiben offen."]
            for b in stationen.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if !laborjournal.belege.isEmpty {
            zeilen += ["", "Medienlabor · Verständnisfragen",
                       "Die Wahl belegt keine praktische Ausführung. Hilfen beziehen sich auf dieses Blatt."]
            for b in laborjournal.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if !zieljournal.belege.isEmpty {
            zeilen += ["", "Meine Übungswege · Version 1",
                "Eine passende Eingabe oder Wahl belegt keine freie Erklärung, praktische Ausführung oder dauerhafte Beherrschung. Andere Hilfen sind unbekannt."]
            for b in zieljournal.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, zieljournal.bericht(b)]
            }
        }
        if !legeeinträge.isEmpty {
            zeilen.append("")
            zeilen.append("Rechnen mit Plättchen · Bestätigte Zahlen und Bilder")
            for e in legeeinträge {
                let zeit = format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen.append("")
                zeilen.append("\(zeit) · \(e.kanton.rawValue) · 1. Klasse · \(e.aufgabe.titel)")
                zeilen.append(e.aufgabe.runde.auftrag)
                zeilen.append(e.text)
                zeilen.append("Zum Besprechen · " + e.rückfrage)
            }
        }
        if !jahresmappe.blätter.isEmpty {
            zeilen += ["", "Jahresaufträge · Praktische Arbeit und getrennte Kontrollfrage"]
            for b in jahresmappe.blätter {
                let datum = b.zeitangabe { format.string(from: $0) }
                zeilen += ["", (b.abgabe == nil ? "Beginn · " : "Abgabe · ") + datum, b.bericht]
            }
        }
        if !kapitelnotizen.isEmpty {
            zeilen.append("")
            zeilen.append("Kapitelaufgaben · Eigene Angaben des Kindes")
            zeilen.append("Die App hat die Arbeit und ihren Inhalt nicht bewertet.")
            for n in kapitelnotizen {
                let zeit = format.string(from: Date(timeIntervalSince1970: TimeInterval(n.zeit)))
                zeilen.append("")
                zeilen.append("\(zeit) · \(n.kanton.rawValue) · \(n.aufgabe.stufe). Klasse · \(n.aufgabe.fach.titel) · \(n.aufgabe.id)")
                zeilen.append(n.aufgabe.titel)
                zeilen.append("Selbstauskunft · «" + n.angabe.art.text + "»")
                zeilen.append(n.angabe.hilfen)
            }
        }
        if !vormerkungen.isEmpty {
            zeilen.append("")
            zeilen.append("Wiedervorlage · selbst gewählte Termine laut Geräteuhr. Daraus folgt keine Aussage über die Ausführung oder das Behalten.")
            for v in vormerkungen {
                let wann = v.uhrUnsicher ? "Frist nach Uhrwechsel offen" :
                    format.string(from: Date(timeIntervalSince1970: TimeInterval(v.fälligAb)))
                zeilen.append("\(wann) · \(v.kanton.rawValue) · \(v.klasse). Klasse · \(v.id)")
            }
        }
        return zeilen.joined(separator: "\n")
    }
}

public extension Reisekarte {
    /// Rechenzeichen sind bei Systemstimmen und VoiceOver abhängig von der
    /// Einstellung für Satzzeichen. Auch die Leerstelle muss hörbar bleiben.
    func sprechtext(_ text: String) -> String {
        Self.sprechtext(text, fach: fach)
    }

    static func sprechtext(_ text: String, fach: Reisefach) -> String {
        guard fach == .mathematik else { return text }
        var satz = text.replacingOccurrences(of: "'", with: "")
        for (zeichen, wort) in [("= ?", "gleich wie viel?"), ("□", "Lücke"), ("+", "plus"), ("−", "minus"), ("=", "gleich"),
                                ("÷", "geteilt durch"), ("×", "mal"), (" · ", " mal "), (" : ", " geteilt durch "),
                                (" < ", " kleiner als "), (" > ", " grösser als "), ("cm²", "Quadratzentimeter"),
                                ("mm²", "Quadratmillimeter"), ("km²", "Quadratkilometer"), ("m²", "Quadratmeter"),
                                (" %", " Prozent")] {
            satz = satz.replacingOccurrences(of: zeichen, with: wort)
        }
        satz = satz.replacingOccurrences(of: #"(\d+)/(\d+)"#, with: "$1 von $2 Teilen",
                                         options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"Fr\. (\d+)\.(\d\d)"#, with: "$1 Franken und $2 Rappen",
                                         options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"Fr\. (\d+)"#, with: "$1 Franken", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"\b(\d{1,2})[.:](\d\d) Uhr"#, with: "$1 Uhr $2", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) cm\b"#, with: "$1 Zentimeter", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) mm\b"#, with: "$1 Millimeter", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) m\b"#, with: "$1 Meter", options: .regularExpression)
        satz = satz.replacingOccurrences(of: #"(\d+) km\b"#, with: "$1 Kilometer", options: .regularExpression)
        return satz.replacingOccurrences(of: #"(\d+) min\b"#, with: "$1 Minuten", options: .regularExpression)
    }

    var vorlesetext: String {
        let optionen = antworten.enumerated().map { "Antwort \($0.offset + 1). " + $0.element + "." }
        return sprechtext(([frage] + optionen).joined(separator: " "))
    }
}
