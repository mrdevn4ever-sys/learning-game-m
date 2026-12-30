import Foundation

public enum Berichtsteil: String, CaseIterable, Sendable, Hashable {
    case auswahl = "Auswahlaufgaben und Modultests"
    case lektionen = "Lektionschecks"
    case ausflüge = "Fahrten nach Luzern"
    case bilder = "Bilder entdecken"
    case tage = "Tagesziele"
    case kurz = "Kurzaufgaben"
    case sprachen = "Wortkarten und Nachrichten"
    case stationen = "Lernstationen"
    case medien = "Medienlabor"
    case wege = "Übungswege"
    case plättchen = "Rechnen mit Plättchen"
    case jahr = "Jahresaufträge"
    case kapitel = "Kapitelaufgaben"
    case termine = "Wiedervorlage"
}

public struct Berichtsposten: Identifiable, Sendable, Equatable {
    public let id: Berichtsteil
    public let anzahl: Int

    /// Zählt die Einträge der ausgewählten Bereiche vor der Gerätefreigabe.
    /// Die Vorschau liest weder Antworttexte noch das vollständige Heft.
    public static func vorschau(_ posten: [Self], für teile: Set<Berichtsteil>) -> String? {
        guard !teile.isEmpty else { return nil }
        var gesehen = Set<Berichtsteil>()
        var summe = 0
        for eintrag in posten {
            guard eintrag.anzahl > 0, gesehen.insert(eintrag.id).inserted else { return nil }
            if teile.contains(eintrag.id) {
                let (neu, überlauf) = summe.addingReportingOverflow(eintrag.anzahl)
                guard !überlauf else { return nil }
                summe = neu
            }
        }
        guard teile.isSubset(of: gesehen) else { return nil }
        let namen = Berichtsteil.allCases.filter { teile.contains($0) }.map(\.rawValue)
        let umfang = summe == 1 ? "1 Eintrag" : "\(summe) Einträge"
        return "In der Datei · \(umfang)\n" + namen.joined(separator: ", ")
    }
}

private extension Freiheft.Blatt {
    var imKurzbericht: Bool { !abgaben.isEmpty || selbstVerglichen }
}

private extension Ausflug {
    /// Ein Ausflug ergibt genau einen Eintrag, auch bei mehreren Halten.
    /// Für die Vorschau sind weder die gewählte Antwort noch die Erklärung nötig.
    var imReisebericht: Bool {
        fahrten.contains { fahrt in
            fahrt.halte.contains { $0.bestätigt && $0.wahl != nil }
        }
    }
}

/// Bestätigte Wahlen und getrennt davon ausdrücklich eingetragene
/// Selbstauskünfte. Keine Entwürfe, Profilnamen, Fotos oder Aufnahmen.
public extension Lernreise {
    /// Journalreihenfolge der letzten Abgabe oder des eigenen Vergleichs.
    /// Weder die Öffnungsreihenfolge noch eine verstellte Uhr sortiert um.
    var kurzberichte: [Freiheft.Blatt] {
        let erfasst = freiheft.blätter.filter(\.imKurzbericht)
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

    /// Nur Bereiche, die tatsächlich Zeilen zum Bericht beitragen. Die
    /// Anzahl bezeichnet Einträge, keine richtige Antwort und keine Note.
    var berichtsposten: [Berichtsposten] {
        Berichtsteil.allCases.compactMap { teil in
            let n = switch teil {
            case .auswahl: verlauf.count
            case .lektionen: lektionen.einträge.count
            case .ausflüge: album.ausflüge.lazy.filter(\.imReisebericht).count
            case .bilder: bildheft.einträge.count
            case .tage: tagesheft.blätter.count
            case .kurz: freiheft.blätter.lazy.filter(\.imKurzbericht).count
            case .sprachen: sprache.einträge.count
            case .stationen: atelier.blätter.count + denkbuch.belege.count + stationen.belege.count
                + mathejournal.einträge.count + deutschjournal.einträge.count + forschen.abschlüsse.count
                + zahlenheft.blätter.count + ratsbuch.blätter.count
            case .medien: laborjournal.belege.count + medienmappe.blätter.count
            case .wege: zieljournal.belege.count
            case .plättchen: legeeinträge.count
            case .jahr: jahresmappe.blätter.count
            case .kapitel: kapitelnotizen.count
            case .termine: vormerkungen.count
            }
            return n > 0 ? Berichtsposten(id: teil, anzahl: n) : nil
        }
    }

    /// Eine leere oder veraltete Auswahl darf keinen Vollbericht ergeben.
    func bericht(teile: Set<Berichtsteil>) -> String? {
        guard !teile.isEmpty, teile.isSubset(of: Set(berichtsposten.map(\.id))) else { return nil }
        return formatieren(teile)
    }

    func bericht() -> String { formatieren(nil) }

    private func formatieren(_ auswahl: Set<Berichtsteil>?) -> String {
        let teile = auswahl ?? Set(Berichtsteil.allCases)
        var zeilen = [
            "Chnobel · Lernreise",
            "Auswahlaufgaben · Version 1",
            "Die Daten stammen von der Geräteuhr. Die Auswahl belegt weder eine freie Antwort noch eine praktische Ausführung.",
            "Tipp und Vorlesewunsch beziehen sich auf diese einzelne Abgabe."
        ]
        if auswahl != nil {
            zeilen = ["Chnobel · Lernreise", "Ausgewählte Bereiche · " +
                Berichtsteil.allCases.filter { teile.contains($0) }.map(\.rawValue).joined(separator: ", "),
                "Zeiten laut Geräteuhr. Die Einträge belegen keine dauerhafte Beherrschung."]
            if teile.contains(.auswahl) {
                zeilen.append("Tipp und Vorlesewunsch beziehen sich auf die einzelne Abgabe. Eine Wahl belegt weder eine freie Antwort noch die praktische Ausführung.")
            }
        }
        let freie = teile.contains(.kurz) ? kurzberichte : []
        let reisen = teile.contains(.ausflüge) ? album.ausflüge.compactMap(\.bericht) : []
        if auswahl == nil && reisen.isEmpty && bildheft.einträge.isEmpty && tagesheft.blätter.isEmpty && freie.isEmpty && jahresmappe.blätter.allSatisfy({ $0.abgabe == nil }) && verlauf.isEmpty && zieljournal.belege.isEmpty && laborjournal.belege.isEmpty && medienmappe.blätter.isEmpty && stationen.belege.isEmpty && zahlenheft.blätter.isEmpty && ratsbuch.blätter.isEmpty && mathejournal.einträge.isEmpty && deutschjournal.einträge.isEmpty && sprache.einträge.isEmpty && forschen.abschlüsse.isEmpty && denkbuch.belege.isEmpty && atelier.blätter.isEmpty {
            zeilen.append(legeeinträge.isEmpty ? "Noch keine bestätigten Antworten." : "Noch keine bestätigten Auswahlantworten.")
        }
        let format = ISO8601DateFormatter()
        for a in verlauf where teile.contains(.auswahl) {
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
        if teile.contains(.lektionen), !lektionen.einträge.isEmpty {
            zeilen += ["", "Lektionschecks · Freiwillige Angaben nach dem Vergleich"]
            for e in lektionen.einträge {
                let datum = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", datum, e.bericht]
            }
        }
        if teile.contains(.ausflüge), !reisen.isEmpty {
            zeilen += ["", "Nach Luzern · Spielpläne und bestätigte Wahlen",
                       "Die Halte und Zeiten sind erfunden. Alle Wege und Orte stehen auch mit Hilfe offen."]
            zeilen += reisen
        }
        if teile.contains(.bilder), !bildheft.einträge.isEmpty {
            zeilen += ["", "Bilder entdecken · bestätigte Wahlen"]
            for e in bildheft.einträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", zeit, e.bericht]
            }
        }
        if teile.contains(.tage), !tagesheft.blätter.isEmpty {
            zeilen += ["", "Tagesziele · Offene Aufgaben und freiwillige Angaben"]
            for b in tagesheft.blätter {
                let t = b.ende ?? b.beginn
                let zeit = t == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(t)))
                zeilen += ["", (b.ende == nil ? "Beginn · " : "Ende · ") + zeit, b.bericht]
            }
        }
        if teile.contains(.kurz), !freie.isEmpty {
            zeilen += ["", "Kurzaufgaben ohne Antwortvorschläge",
                       "Die App vergleicht kurze Eingaben mit hinterlegten Lösungen. Der eingegebene Text bleibt ausserhalb des Hefts."]
            for b in freie {
                let t = b.berichtszeit
                let zeit = t == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(t)))
                zeilen += ["", b.zeitbezug + " · " + zeit, b.bericht]
            }
        }
        if teile.contains(.sprachen), !sprache.einträge.isEmpty {
            zeilen += ["", "Wortkarten und Nachrichten · einschliesslich Satzbau",
                       "Ein Wortvergleich erfasst die Form auf der Karte. Beim Satzbau sind das Beispiel, der Vergleich, die Art der Eingabe und die Zahl der geöffneten Hilfen vermerkt. Der Eintrag zeigt, ob Satzteile eingeblendet waren. Eigene Sätze stehen nicht in der Datei. Ein Tonstart belegt kein Zuhören. Hilfen ausserhalb der App sind unbekannt."]
            // Der gleiche Heftstand ergibt nach dem Laden denselben Bericht.
            // Das Datum beschreibt den Vorschlag im Heft, keine heutige Fälligkeit.
            let standzeit = schritte.last?.zeit ?? 0
            let mitNachrichten = sprache.einträge.contains { e in
                if case .nachricht = e.inhalt { return true }
                return false
            }
            if mitNachrichten {
                zeilen.append("Je Nachricht und Runde ist nur der erste Vergleich erfasst. Hörverstehen, Aussprache, selbstständiges Formulieren und Behalten bleiben offen.")
                zeilen.append("Die App plant die Wiederholung für jede Nachricht und jeden Kanton getrennt. Passen alle Angaben und ist vor dem Vergleich weder eine Hilfe noch ein Beispiel vermerkt, sind drei Tage vorgesehen. Sonst ist es ein Tag. Frühes Üben kann den Termin vorziehen.")
            }
            for (index, e) in sprache.einträge.enumerated() {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen += ["", zeit, e.bericht]
                // Nur der letzte Eintrag je Übung trägt den aktuellen Vorschlag.
                // Ein Satzpaar und beide Richtungen derselben Wortkarte laufen getrennt.
                let termin: Sprachjournal.Termin?
                let vorschlag: String
                switch e.inhalt {
                case .karte(let code, let richtung, _):
                    guard let s = Lernstation.finden(code),
                          sprache.letzterIndex(s, richtung: richtung) == index else { continue }
                    termin = sprache.worttermin(s, richtung, jetzt: standzeit)
                    vorschlag = "Wortkarte in dieser Richtung erneut üben ab "
                case .satzV1(let code, _, _):
                    guard let s = Lernstation.finden(code),
                          sprache.letzterIndex(s) == index else { continue }
                    if sprache.satzstand(s, jetzt: standzeit) == .offen {
                        zeilen.append("Satz 2 steht noch aus. Nach dem zweiten Vergleich plant die App die Wiederholung.")
                        continue
                    }
                    termin = sprache.satztermin(s, jetzt: standzeit)
                    vorschlag = "Beide Beispielsätze erneut üben ab "
                case .nachricht(let id, let nr, _):
                    guard sprache.poststand(id, nummer: nr, ort: e.kanton, jetzt: standzeit)?.index == index else { continue }
                    termin = sprache.nachrichtentermin(id, nummer: nr, ort: e.kanton, jetzt: standzeit)
                    vorschlag = "Dieselbe Nachricht erneut üben ab "
                }
                if let t = termin {
                    let datum = format.string(from: Date(timeIntervalSince1970: TimeInterval(t.ab)))
                    zeilen.append(vorschlag + datum)
                } else {
                    zeilen.append("Übungstermin offen. Aus der Gerätezeit lässt sich kein verlässlicher Termin ableiten.")
                }
            }
        }
        if teile.contains(.stationen), !atelier.blätter.isEmpty {
            zeilen += ["", "Matheatelier · freiwillig gemerkte Vergleiche",
                       "Nur die geprüften Felder auf dem jeweiligen Blatt. Rechenweg, weitere Hilfe und Behalten bleiben offen."]
            for b in atelier.blätter {
                let zeit = format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen.append(zeit + " · " + b.bericht)
            }
        }
        if teile.contains(.stationen), !denkbuch.belege.isEmpty {
            zeilen += ["", denkbuch.berichtstitel, denkbuch.berichtszahlen,
                       "Die Einschätzung stammt vom Kind. Gründe, praktische Ausführung und Behalten bleiben offen. Wiederholt wird dieselbe Reihe."]
            for b in denkbuch.belege {
                let zeit = format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen.append(zeit + " · " + b.bericht)
            }
        }
        if teile.contains(.stationen), !ratsbuch.blätter.isEmpty {
            zeilen += ["", "Lernstationen · Klassenrat"]
            for b in ratsbuch.blätter {
                let zeit = b.beginn == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.beginn)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if teile.contains(.stationen), !zahlenheft.blätter.isEmpty {
            zeilen += ["", "Lernstationen · Zahlenaufgaben"]
            for b in zahlenheft.blätter {
                let zeit = b.beginn == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.beginn)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if teile.contains(.stationen), !stationen.belege.isEmpty {
            zeilen += ["", "Lernstationen · Kontrollfragen",
                       "Das Heft unterscheidet Eingabe und Auswahl. Werkzeugnutzung, eigener Lösungsweg und Übertragung bleiben offen."]
            for b in stationen.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if teile.contains(.stationen), !forschen.abschlüsse.isEmpty {
            zeilen += ["", "Lernstationen · abgeschlossene Forscherfälle",
                       "Die Spur war vorgegeben. Der Vergleich zeigt eine Auswahl in der App. Eine praktische Durchführung, eine eigene Erklärung und frühere Begegnungen mit dem Fall sind nicht überprüft."]
            for b in forschen.abschlüsse {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if teile.contains(.stationen), !deutschjournal.einträge.isEmpty {
            zeilen += ["", "Deutsch vertiefen · abgeschlossene Aufgabenpaare",
                       "Selbstauskünfte und geöffnete Hilfen. Eine Tonanfrage belegt weder Wiedergabe noch Hörverstehen. Eigene Texte, Aussprache und Gesprächsverhalten sind ungeprüft. Für die Pause zählt die Gerätezeit beim Start."]
            for e in deutschjournal.einträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen.append(zeit + " · " + e.rückblick)
                if let b = Deutschvertiefung.finden(e.blatt.id.code) {
                    zeilen += [b.ziel, "Zweite Vorlage · " + b.stoff2, b.wechsel, "Zum Besprechen · " + b.rueckfrage, b.grenze]
                }
            }
        }
        if teile.contains(.stationen), !mathejournal.einträge.isEmpty {
            zeilen += ["", "Mathe vertiefen · abgeschlossene Aufgabenpaare",
                       "Selbstauskünfte und geöffnete Hilfen. Keine Prüfung der eigenen Wege. Die Pause bezieht sich auf die Gerätezeit beim Start."]
            for e in mathejournal.einträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen.append(zeit + " · " + e.rückblick)
                if let b = Mathevertiefung.finden(e.blatt.id.code) {
                    zeilen += ["Frage zur zweiten Aufgabe · " + b.wechsel, b.rueckfrage, b.grenze]
                }
            }
        }
        if teile.contains(.medien), !medienmappe.blätter.isEmpty {
            zeilen += ["", "Medienlabor · Karten zuordnen"]
            for b in medienmappe.blätter {
                let beginn = b.beginn == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.beginn)))
                zeilen += ["", "Beginn · " + beginn, b.bericht]
            }
        }
        if teile.contains(.medien), !laborjournal.belege.isEmpty {
            zeilen += ["", "Medienlabor · Verständnisfragen",
                       "Die Wahl belegt keine praktische Ausführung. Hilfen beziehen sich auf dieses Blatt."]
            for b in laborjournal.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, b.bericht]
            }
        }
        if teile.contains(.wege), !zieljournal.belege.isEmpty {
            zeilen += ["", "Meine Übungswege · Version 1",
                "Eine passende Eingabe oder Wahl belegt keine freie Erklärung, praktische Ausführung oder dauerhafte Beherrschung. Andere Hilfen sind unbekannt."]
            for b in zieljournal.belege {
                let zeit = b.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(b.zeit)))
                zeilen += ["", zeit, zieljournal.bericht(b)]
            }
        }
        if teile.contains(.plättchen), !legeeinträge.isEmpty {
            zeilen.append("")
            zeilen.append("Rechnen mit Plättchen · Bestätigte Zahlen und Bilder")
            for e in legeeinträge {
                let zeit = e.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(e.zeit)))
                zeilen.append("")
                zeilen.append("\(zeit) · \(e.kanton.rawValue) · 1. Klasse · \(e.aufgabe.titel)")
                zeilen.append(e.aufgabe.runde.auftrag)
                zeilen.append(e.text)
                zeilen.append("Zum Besprechen · " + e.rückfrage)
            }
        }
        if teile.contains(.jahr), !jahresmappe.blätter.isEmpty {
            zeilen += ["", "Jahresaufträge · Praktische Arbeit und getrennte Kontrollfrage"]
            for b in jahresmappe.blätter {
                let datum = b.zeitangabe { format.string(from: $0) }
                zeilen += ["", (b.abgabe == nil ? "Beginn · " : "Abgabe · ") + datum, b.bericht]
                if let bezug = b.aufgabe.nachweis(b.id.ort) {
                    zeilen += ["Zugehöriges Kapitel · " + bezug.kapitel, bezug.einordnung, bezug.hinweis]
                }
            }
        }
        if teile.contains(.kapitel), !kapitelnotizen.isEmpty {
            zeilen.append("")
            zeilen.append("Kapitelaufgaben · Eigene Angaben des Kindes")
            zeilen.append("Die App hat die Arbeit und ihren Inhalt nicht bewertet.")
            for n in kapitelnotizen {
                let zeit = n.zeit == 0 ? "Zeit offen" : format.string(from: Date(timeIntervalSince1970: TimeInterval(n.zeit)))
                zeilen.append("")
                zeilen.append("\(zeit) · \(n.kanton.rawValue) · \(n.aufgabe.stufe). Klasse · \(n.aufgabe.fach.titel) · \(n.aufgabe.id)")
                zeilen.append(n.aufgabe.titel)
                zeilen.append("Selbstauskunft · «" + n.angabe.art.text + "»")
                zeilen.append(n.angabe.hilfen)
            }
        }
        if teile.contains(.termine), !vormerkungen.isEmpty {
            zeilen.append("")
            zeilen.append("Wiedervorlage · selbst gewählte Termine laut Geräteuhr. Daraus folgt keine Aussage über die Ausführung oder das Behalten.")
            // Wie bei den Nachrichten zählt der Stand des gespeicherten Hefts.
            // Ein Rücksprung sperrt die Datumsanzeige bis zur Klärung. Erst
            // nach dem ausdrücklichen Neustart muss die Frist neu gewählt werden.
            let uhrGültig = werkstattzeitGültig(schritte.last?.zeit ?? 0)
            if !uhrGültig {
                zeilen.append("Gerätezeit beim letzten Eintrag unklar. Bitte die Uhr prüfen.")
            }
            for v in vormerkungen {
                let wann: String
                if v.uhrUnsicher {
                    wann = "Frist nach Uhrwechsel offen"
                } else if !uhrGültig {
                    wann = "Frist bis zur Uhrprüfung offen"
                } else {
                    wann = format.string(from: Date(timeIntervalSince1970: TimeInterval(v.fälligAb)))
                }
                zeilen.append("\(wann) · \(v.kanton.rawValue) · \(v.klasse). Klasse · \(v.id)")
            }
        }
        return zeilen.joined(separator: "\n")
    }
}

extension Reisefach {
    var liestMesswerte: Bool {
        switch self {
        case .mathematik, .nmg, .bne, .technik, .gestalten, .sport: true
        case .deutsch, .englisch, .franzoesisch, .musik, .informatik: false
        }
    }
}

public extension Reisekarte {
    /// Auf Karten liest erst das einzelne Feld die Nachkommastellen vor.
    func sprechtext(_ text: String) -> String {
        Self.lesefassung(text, fach: fach)
    }

    private static func lesefassung(_ text: String, fach: Reisefach) -> String {
        guard fach.liestMesswerte else { return text }
        if fach == .mathematik { return Lernansage.kartenfassung(text) }
        let s = fach == .nmg || fach == .bne ? Lernansage.schweiz(text) : text
        return Lernansage.messwerte(s)
    }

    static func sprechtext(_ text: String, fach: Reisefach) -> String {
        let s = lesefassung(text, fach: fach)
        return fach.liestMesswerte ? Lernansage.dezimalstellen(s) : s
    }

    var vorlesetext: String {
        let optionen = antworten.enumerated().map { "Antwort \($0.offset + 1). " + $0.element + "." }
        return sprechtext(([frage] + optionen).joined(separator: " "))
    }
}
