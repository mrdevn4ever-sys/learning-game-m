import Foundation

/// Ein Wegweiser zu einem vorhandenen Versuch im aktuellen Bildprofil.
/// Er enthält nur feste Überschriften und den Arbeitsstand. Entwürfe,
/// Antworten und Angaben der Kinder werden hier nie angezeigt.
public struct Weiterstelle: Identifiable, Equatable, Sendable {
    public enum Weg: Equatable, Sendable {
        case runde(Int)
        case denk(Denkkennung)
        case tag(Tagesheft.Kennung)
        case bild(Int)
        case ausflug(Int)
        case ziel(Zielkennung)
        case frei(Freiheft.Kennung)
        case jahr(Jahresmappe.Kennung)
        case forschen(Forscherjournal.Kennung)
        case satz(String, Int)
        case deutschpaar(Paarjournal.Kennung)
        case mathepaar(Mathejournal.Kennung)
        case zahlenaufgabe(Zahlenheft.Kennung)
        case klassenrat(Ratsbuch.Kennung)
        case medienfolge(Medienmappe.Kennung)
        case fallprobe(Fallheft.ID)
        case station(Stationsjournal.Kennung, Reisefach)
        case labor(String, Int)
    }

    /// Ohne erreichbares Suchfeld darf kein alter Filter die letzte Aufgabe verstecken.
    public static func sichtbar(_ stellen: [Self], ausgeklappt: Bool, suche: String, fach: Reisefach? = nil) -> [Self] {
        guard ausgeklappt, stellen.count > 1 else { return stellen }
        let auswahl: [Self]
        if let fach, stellen.contains(where: { $0.fach == fach }) {
            auswahl = stellen.filter { $0.fach == fach }
        } else {
            auswahl = stellen
        }
        return treffer(in: auswahl, suche: suche)
    }

    public static func fächer(in stellen: [Self]) -> [Reisefach] {
        let offen = Set(stellen.compactMap(\.fach))
        return Reisefach.allCases.filter { offen.contains($0) }
    }

    public static func treffer(in stellen: [Self], suche: String) -> [Self] {
        let wort = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        return wort.isEmpty ? stellen : stellen.filter {
            $0.titel.localizedStandardContains(wort) ||
                $0.satzcode?.localizedStandardContains(wort) == true ||
                $0.teilname?.localizedStandardContains(wort) == true ||
                $0.fach?.titel.localizedStandardContains(wort) == true ||
                $0.fach?.rawValue.localizedStandardContains(wort) == true
        }
    }

    private var satzcode: String? {
        guard case .satz(let code, _) = weg else { return nil }
        return code
    }

    private var teilname: String? {
        guard case .ziel(let id) = weg else { return nil }
        return id.teil.titel
    }

    /// Vier Teile desselben Ziels können gleichzeitig offen sein.
    /// Die Titelansage enthält nur Bezeichnungen aus dem Katalog.
    public var ansage: String {
        guard let teilname else { return bezeichnung }
        return bezeichnung + ". " + teilname
    }

    /// Der Hinweis nennt den Teil bereits. VoiceOver liest ihn hier nur einmal.
    public var bedienlabel: String { bezeichnung + ". " + hinweis }

    private var bezeichnung: String {
        let name: String
        switch weg {
        case .satz: name = titel + " · Zweiter Satz"
        case .deutschpaar(let k): name = Lernstation.finden(k.code)?.titel ?? "Zwei Deutschaufgaben"
        default: name = titel
        }
        if let fach, !name.localizedStandardContains(fach.titel) {
            return fach.titel + ". " + name
        }
        return name
    }

    public let fach: Reisefach?
    public let weg: Weg
    public let kanton: Reisekanton
    public let klasse: Int
    public let titel, hinweis: String
    fileprivate let reihenfolge: Int

    public var id: String {
        switch weg {
        case .denk(let k): "denk-\(kanton.rawValue)-\(klasse)-\(k.gebiet.rawValue)-\(k.lauf)"
        case .runde(let n): "runde-\(n)"
        case .tag(let k): "tag-\(k.nummer)"
        case .ausflug(let n): "ausflug-\(n)"
        case .bild(let n): "bild-\(kanton.rawValue)-\(klasse)-\(n)"
        case .ziel(let k): "ziel-\(k.ziel)-\(k.teil.rawValue)-\(k.nummer)"
        case .frei(let k): "frei-" + k.id
        case .jahr(let k): "jahr-" + k.id
        case .forschen(let k): "forschen-\(kanton.rawValue)-\(k.fallID)-\(k.nummer)"
        case .satz(let code, let nr): "satz-\(kanton.rawValue)-\(klasse)-\(code)-\(nr)"
        case .deutschpaar(let k): "deutschpaar-\(kanton.rawValue)-\(k.code)-\(k.nummer)"
        case .medienfolge(let k): "medienfolge-\(kanton.rawValue)-\(k.code)-\(k.nr)"
        case .klassenrat(let k): "klassenrat-\(kanton.rawValue)-\(klasse)-\(k.thema.rawValue)-\(k.nr)"
        case .zahlenaufgabe(let k): "zahlenaufgabe-\(kanton.rawValue)-\(k.code)-\(k.nummer)"
        case .mathepaar(let k): "mathepaar-\(kanton.rawValue)-\(k.code)-\(k.nummer)"
        case .fallprobe(let k): "fallprobe-\(kanton.rawValue)-\(k.code)-\(k.nummer)"
        case .station(let k, _): "station-\(kanton.rawValue)-\(k.code)-\(k.nummer)"
        case .labor(let id, let n): "labor-\(kanton.rawValue)-\(id)-\(n)"
        }
    }
}

/// Jeweils nur der letzte erreichbare Versuch zählt. Der Index entsteht
/// beim Abspielen desselben Journals und wird nie separat geschrieben.
enum Unterbruch: Hashable, Sendable {
    case runde(Int), tag(Reisekanton, Int), bild(Reisekanton, Int)
    case denk(Reisekanton, Int, Denkgebiet)
    case ausflug(Reisekanton, Int)
    case ziel(Zielkennung), frei(Reisekanton, String), jahr(Reisekanton, String)
    case forschen(Reisekanton, String)
    case satz(Reisekanton, String)
    case deutschpaar(Reisekanton, String)
    case mathepaar(Reisekanton, String)
    case zahlenaufgabe(Reisekanton, String)
    case klassenrat(Reisekanton, Int, Ratsfall.Thema)
    case medienfolge(Reisekanton, String)
    case fallprobe(Reisekanton, String)
    case station(Reisekanton, String), labor(Reisekanton, String)
}

extension Lernreise {
    public var weiterlernen: [Weiterstelle] {
        guard runde == nil, legeweg == nil else { return [] }
        return unterbrüche.values.filter { $0.klasse == stufe && $0.kanton == kanton }
            .sorted { $0.reihenfolge > $1.reihenfolge }
    }

    /// Nur nach einem akzeptierten Schritt aufrufen. Die Reihenfolge im
    /// Heft bleibt eindeutig, auch wenn die Geräteuhr verstellt wurde.
    mutating func merke(_ aktion: Aktion, karteOffen: Bool) {
        switch aktion {
        case .beenden, .pausenwechselV1:
            if case .pausenwechselV1(_, let zu) = aktion { unterbrüche[.runde(zu)] = nil }
            guard karteOffen, let b = pausen.last, let k = b.karte else { return }
            let art = b.istModultest ? "Modultest" : b.wiederholung ? "Wiederholen" :
                b.vertiefung ? "Vertiefen" : "Karten"
            let stand = "Karte \(b.index + 1) von \(b.karten.count)."
            unterbrüche[.runde(b.nummer)] = stelle(.runde(b.nummer), k.fach, art + " · " + k.fach.titel,
                stand + Self.wahltext(b.tipp, b.wahl, b.abgabe != nil))
        case .fortsetzen(let n):
            unterbrüche[.runde(n)] = nil
        case .ausflugV1(let ort, let klasse, _, _):
            unterbrüche[.ausflug(ort, klasse)] = album.offen(ort, klasse).map {
                stelle(.ausflug($0.nummer), nil, "Meine Reise nach Luzern", $0.hinweis)
            }
        case .bildwegV1(let ort, let klasse, _, _):
            let key = Unterbruch.bild(ort, klasse)
            guard let b = bildheft.runde(.init(ort, klasse)), !b.fertig else {
                unterbrüche[key] = nil
                return
            }
            let stand = b.zweiterDurchgang ? "Noch einmal. Bild \(b.position - 5) von \(b.umfang - 6)." :
                "Bild \(b.position + 1) von 6."
            let fach: Reisefach?
            switch b.spiel {
            case .menge, .reihe: fach = .mathematik
            case .wort(let f), .satz(let f): fach = f
            case .paar, .rätsel: fach = nil
            }
            unterbrüche[key] = stelle(.bild(b.nummer), fach, b.spiel.titel,
                stand + Self.wahltext(b.hilfe, b.wahl, b.abgabe != nil))
        case .tageszielV1(let id, _):
            let b = tagesheft.aktiv(kanton, klasse: stufe)
            unterbrüche[.tag(kanton, stufe)] = b.map {
                stelle(.tag(id), $0.weg.frage.fach, "Tagesziel · " + $0.weg.frage.titel,
                       $0.vergleich ? "Schau dir den Beispielweg noch einmal an." : id.art.titel)
            }
        case .zielwegV1(let id, _), .zielwegV2(let id, _):
            unterbrüche[.ziel(id)] = zielstelle(id)
        case .freiversuchV1(let id, _):
            unterbrüche[.frei(kanton, id.ziel)] = freistelle(id)
        case .jahresauftragV1(let id, _):
            unterbrüche[.jahr(kanton, id.aufgabe)] = jahresstelle(id)
        case .forschenV1(let id, _, _):
            let key = Unterbruch.forschen(kanton, id.fallID)
            guard let b = forschen.letzter(kanton, id.fallID), !b.fertig else {
                unterbrüche[key] = nil
                return
            }
            unterbrüche[key] = stelle(.forschen(b.id), b.runde.fall.fach, "Forscherfall · " + b.runde.fall.titel, b.hinweis)
        case .spracheV1(let ort, _, _, .satzV1(let code, let nr, _)):
            let key = Unterbruch.satz(ort, code)
            if !nr.isMultiple(of: 2), let s = Lernstation.finden(code) {
                unterbrüche[key] = stelle(.satz(code, nr), s.fach, "Satzbau · " + s.fach.titel + " · " + s.kartenthema,
                    "Der erste Satz ist im Heft. Mach mit dem zweiten Satz weiter.")
            } else {
                unterbrüche[key] = nil
            }
        case .deutschpaarV1(let id, _):
            unterbrüche[.deutschpaar(kanton, id.code)] = deutschjournal.blatt(kanton, id.code).map {
                let art = Deutschvertiefung.finden(id.code)?.bereich ?? "Deutsch"
                return stelle(.deutschpaar($0.id), .deutsch, art + " · " + id.code, $0.hinweis)
            }
        case .medienfolgeV1(let id, _):
            let key = Unterbruch.medienfolge(kanton, id.code)
            if let a = Medienfolge.finden(id.code), let b = medienmappe.letztes(kanton, id.code), !b.fertig {
                unterbrüche[key] = stelle(.medienfolge(id), .informatik, "Medienlabor · " + a.titel, b.nächsterSchritt)
            } else {
                unterbrüche[key] = nil
            }
        case .klassenratV1(let id, _):
            let key = Unterbruch.klassenrat(kanton, stufe, id.thema)
            if let r = Ratsfall.finden(stufe, id.thema), let b = ratsbuch.letztes(kanton, r), !b.fertig {
                unterbrüche[key] = stelle(.klassenrat(id), .bne, "Klassenrat · " + r.titel, b.weiter)
            } else {
                unterbrüche[key] = nil
            }
        case .zahlenaufgabeV1(let id, _):
            let key = Unterbruch.zahlenaufgabe(kanton, id.code)
            if let b = zahlenheft.letztes(kanton, id.code), !b.fertig {
                let titel = Zahlenauftrag.finden(id.code)?.titel ?? id.code
                unterbrüche[key] = stelle(.zahlenaufgabe(id), .mathematik, "Zahlenaufgabe · " + titel, b.fortsetzung)
            } else {
                unterbrüche[key] = nil
            }
        case .mathepaarV1(let id, _):
            unterbrüche[.mathepaar(kanton, id.code)] = mathejournal.blatt(kanton, id.code).map {
                stelle(.mathepaar($0.id), .mathematik, "Mathe vertiefen · " + (Lernstation.finden(id.code)?.titel ?? id.code), $0.hinweis)
            }
        case .denkV1(let vorher, _):
            let g = vorher.gebiet
            let key = Unterbruch.denk(kanton, stufe, g)
            let id = denkbuch.kennung(g, ort: kanton.rawValue, klasse: stufe)
            guard !denkbuch.fertig(id) else {
                unterbrüche[key] = nil
                return
            }
            let text: String
            if id.abgegeben { text = "Lies deine Rückmeldung." }
            else if id.hilfen == 3 { text = "Der Lösungsweg ist offen." }
            else if id.hilfen > 0 { text = "Deine Hilfe ist offen." }
            else { text = "Du kannst die Aufgabe jetzt ausprobieren." }
            unterbrüche[key] = stelle(.denk(id), g.fach, "Noch einmal anders · " + g.titel,
                                        "Aufgabe \(id.schritt + 1) von 3. " + text)
        case .fallprobeV1(let id, _):
            unterbrüche[.fallprobe(kanton, id.code)] = fallheft.blatt(kanton, id.code).map {
                let thema = Lernstation.finden(id.code)?.begriff ?? id.code
                let text = $0.hilfen == 0 ? "Die Frage ist noch offen." : "Deine Hilfe ist noch da."
                return stelle(.fallprobe($0.id), Lernstation.finden(id.code)?.fach, "Neuer Fall · " + thema, text)
            }
        case .stationV1(let id, _):
            unterbrüche[.station(kanton, id.code)] = stationsstelle(id)
        case .medienlaborV1(let id, let nr, _):
            unterbrüche[.labor(kanton, id)] = laborjournal.blatt(kanton, id).map {
                let text = $0.beispiel ? "Das Beispiel ist offen." :
                    $0.tipp ? "Dein Tipp ist offen." : "Mach beim Auftrag weiter."
                return stelle(.labor(id, nr), .informatik, "Medienlabor · " + $0.aufgabe.titel,
                              text + " Wähle deine Antwort auf dem Blatt.")
            }
        default: break
        }
    }

    private func stelle(_ weg: Weiterstelle.Weg, _ fach: Reisefach?, _ titel: String, _ text: String,
                         ort: Reisekanton? = nil) -> Weiterstelle {
        Weiterstelle(fach: fach, weg: weg, kanton: ort ?? kanton, klasse: stufe, titel: titel,
                     hinweis: text, reihenfolge: schritte.count)
    }

    private static func wahltext(_ tipp: Bool, _ wahl: Int?, _ bestätigt: Bool) -> String {
        if bestätigt { return " Deine Antwort ist geprüft. Lies die Erklärung." }
        return (tipp ? " Dein Tipp ist offen." : "") +
            (wahl != nil ? " Deine Wahl ist noch nicht bestätigt." : "")
    }

    private func zielstelle(_ id: Zielkennung) -> Weiterstelle? {
        guard let z = Zielweg.finden(id.ziel) else { return nil }
        if let b = zieljournal.rückfrage(id, kanton: kanton)?.offen {
            var text = id.teil.titel + " · " + b.art.titel
            if b.tipp { text += " · Tipp geöffnet" }
            if b.vorlesen { text += " · Vorlesen angefragt" }
            text += Self.eingabehinweis(auswahl: b.auswahl, zurück: b.zurückZurEingabe)
            return stelle(.ziel(id), z.fach, "Zusatzfrage · " + z.titel, text)
        }
        guard let v = zieljournal.versuch(id) else { return nil }
        var text = id.teil.titel
        if let übung = v.vorübung {
            text += übung.offen ? " · Vorübung offen" : " · Vorübung geschlossen"
            if übung.geprüft { text += " · Wahl in der Vorübung bestätigt" }
            else if übung.wahl != nil { text += " · Wahl in der Vorübung noch offen" }
        }
        if v.darstellung { text += " · Beispiel geöffnet" }
        if v.tipps > 0 { text += " · Tipp \(v.tipps)" }
        if v.vorlesen { text += " · Vorlesen angefragt" }
        text += Self.eingabehinweis(auswahl: v.auswahl, zurück: v.zurückZurEingabe)
        return stelle(.ziel(id), z.fach, "Übungsweg · " + z.titel, text, ort: v.kanton)
    }

    private static func eingabehinweis(auswahl: Bool, zurück: Bool) -> String {
        if auswahl { return " · Antworten zur Auswahl" }
        return zurück ? " · Zurück zur eigenen Eingabe" : ""
    }

    private func freistelle(_ id: Freiheft.Kennung) -> Weiterstelle? {
        guard let b = freiheft.letztes(id.ziel, ort: kanton), b.id == id else { return nil }
        let text: String
        if b.fertig {
            guard b.wechsel, b.eindruck == nil else { return nil }
            text = "Du kannst die zweite Aufgabe noch einschätzen."
        } else if b.klärung.offen != nil {
            text = "Mach bei der Rückfrage weiter."
        } else if !b.abgaben.isEmpty {
            text = "Lies den Prüfhinweis. Du kannst es noch einmal versuchen."
        } else {
            text = "Schreibe deine Antwort. Dein Entwurf wurde nicht gespeichert."
        }
        if b.klärung.offen != nil {
            let später = b.hilfen == 2 ? " Danach siehst du Tipp und Beispiel wieder." :
                b.hilfen == 1 ? " Danach siehst du deinen Tipp wieder." : ""
            return stelle(.frei(id), b.frage.fach, "Selbst antworten · " + b.frage.titel, text + später)
        }
        let tipps = b.hilfen == 2 ? " Tipp und Beispiel sind offen." : b.hilfen == 1 ? " Dein Tipp ist offen." : ""
        return stelle(.frei(id), b.frage.fach, "Selbst antworten · " + b.frage.titel, text + (b.fertig ? "" : tipps))
    }

    private func jahresstelle(_ id: Jahresmappe.Kennung) -> Weiterstelle? {
        guard let a = Jahresauftrag.finden(id.aufgabe),
              let b = jahresmappe.letzter(a, in: kanton), b.id == id else { return nil }
        let text: String
        switch b.phase {
        case .arbeiten: text = b.hilfe > 0 ? b.hilfetext : "Mach beim Auftrag weiter."
        case .wählen: text = b.wahl == nil ? "Wähle eine Antwort." : "Deine Wahl ist noch nicht bestätigt."
        case .abgleichen: text = "Vergleiche deinen Weg mit dem Beispiel."
        case .pause: text = "Dein erster Vergleich ist gespeichert. Du kannst den zweiten Auftrag jetzt oder später öffnen."
        case .übertragen: text = "Probiere den zweiten Auftrag."
        case .vergleichen: text = "Wie ging es dir beim zweiten Auftrag?"
        case .fertig: return nil
        }
        return stelle(.jahr(id), a.fach, "Jahresauftrag · " + a.titel, text)
    }

    private func stationsstelle(_ id: Stationsjournal.Kennung) -> Weiterstelle? {
        if let b = stationen.blatt(kanton, id.code), b.id == id {
            let text = b.prüft ? "Mach bei der Frage weiter." : "Mach beim Auftrag weiter."
            return stelle(.station(id, b.station.fach), b.station.fach, "Station · " + b.station.titel,
                          text + (b.tipps > 0 ? " Hilfe \(b.tipps) ist offen." : ""))
        }
        guard stationen.istAktuell(id), let alt = stationen.letzter(kanton, id.code),
              let hinweis = alt.fortsetzungZweitauftrag else { return nil }
        return stelle(.station(id, alt.blatt.station.fach), alt.blatt.station.fach, "Station · " + alt.blatt.station.titel, hinweis)
    }
}
