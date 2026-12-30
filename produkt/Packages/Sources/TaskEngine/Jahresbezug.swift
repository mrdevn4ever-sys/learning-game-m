import Foundation

/// Angaben für das Familiengespräch. Der Bezug gilt dem verwandten
/// Kapitel. Die Aufgabe des Kindes und das Kapitel bleiben unterscheidbar.
public struct Jahresbezug: Equatable, Sendable {
    public let kanton: Reisekanton
    public let klasse: Int
    public let titel: String
    public let prüfpunkt: String
    public let kapitel: String
    public let kapitelziel: String
    public let kapitelgrenze: String
    public let code: String?
    public let einordnung: String
    public let marken: [String]
    public let quellen: [Lehrplanbezug.Quelle]

    public var hinweis: String {
        "\(kanton.rawValue) · \(klasse). Klasse laut Chnobel. Die Kontrollfrage prüft nur die bestätigte Wahl. Ob die praktische Arbeit gelingt, bleibt offen."
    }

    public var funde: [String] {
        quellen.map { "Ausgabe " + $0.ausgabe + " · Abruf " + $0.abruf + "\n" + $0.url }
    }
}

public extension Jahresauftrag {
    func nachweis(_ ort: Reisekanton) -> Jahresbezug? {
        guard ort.fächer(stufe: stufe).contains(fach), let kapitel,
              let verwandt = Lehrplanbezug.für(bezug, kanton: ort), !verwandt.quellen.isEmpty else { return nil }
        let thema = "Zusammenleben und Umwelt · fächerübergreifender Themenbezug"
        var marken = [String]()
        var quellen = verwandt.quellen
        let einordnung: String
        if let code = verwandt.code {
            let aufbau: Primarstufen.Aufbau
            if fach == .bne {
                guard let fund = Primarstufen.für(ort)?.zeilen.first(where: { zeile in
                    zeile.stufen.contains(where: { zeile.verweis($0) == code })
                }) else { return nil }
                aufbau = fund
                let blätter = fund.seiten.map(String.init).joined(separator: ", ")
                einordnung = thema + "\nTeilbezug des Kapitels · " + code + " · PDF-Blatt " + blätter
                if !quellen.contains(where: { $0.url == fund.url }) {
                    quellen.insert(.init(ausgabe: fund.ausgabe, abruf: "2026-12-27", url: fund.url), at: 0)
                }
            } else {
                guard let k = Kapitelbezug.für(bezug, kanton: ort), k.code == code else { return nil }
                aufbau = k.aufbau
                einordnung = "Verwandtes Kapitel · \(k.fundstelle) · \(k.einordnung)"
            }
            guard let buchstabe = aufbau.stufen.first(where: { aufbau.verweis($0) == code }) else { return nil }
            marken = aufbau.markierungen(buchstabe)
            marken.append(aufbau.grundtext(stufe <= 2 ? 1 : 2))
            if stufe >= 3 { marken.append(aufbau.orientierungstext) }
            if let grenze = aufbau.geltung(in: ort) { marken.append(grenze) }
        } else {
            guard fach == .bne else { return nil }
            einordnung = thema + " · Kein eigener Stufencode"
        }
        return Jahresbezug(kanton: ort, klasse: stufe, titel: titel, prüfpunkt: kriterium,
                           kapitel: kapitel.titel, kapitelziel: verwandt.ziel, kapitelgrenze: verwandt.grenze,
                           code: verwandt.code, einordnung: einordnung, marken: marken, quellen: quellen)
    }
}

/// Zusätzlicher Vergleich nach dem Jahresauftrag. Weder das Apfel-Kapitel
/// noch die Antwort im Heft erhalten dadurch einen neuen Nachweis.
public struct Mappenvergleich: Equatable, Sendable {
    public let code: String
    public let quelle: String
    public let seiten: [Int]
    public let ausgabe: String
    public let lage = "Eine feste Mappe kannst du bis Freitag gratis ausleihen. Eine dünne Hülle kostet 2 Franken. Nach dem Ausflug wirfst du sie weg."
    public private(set) var nummer = 1
    public private(set) var fertig = false
    public private(set) var wahl: Int?

    public init?(_ a: Jahresauftrag, ort: Reisekanton) {
        guard a.bezug == "bne-3-praxis-v1", a.fach == .bne, a.stufe == 3,
              ort.fächer(stufe: a.stufe).contains(a.fach),
              let fund = Primarstufen.für(ort)?.zeilen.first(where: { zeile in
                  zeile.stufen2.contains { zeile.verweis($0) == "TTG.3.B.1.a" }
              }), !fund.seiten.isEmpty else { return nil }
        code = "TTG.3.B.1.a"
        seiten = fund.seiten
        ausgabe = fund.ausgabe
        let kürzel = ort == .luzern ? "lu" : "be"
        quelle = "https://" + kürzel + ".lehrplan.ch/index.php?code=a%7C7%7C2%7C3%7C2%7C1"
    }

    public var frage: String {
        guard !fertig else { return "" }
        switch nummer {
        case 1: return "Du hast 3 Franken. Was bleibt dir nach der Wahl?"
        case 2: return "Welche Aussage zum Abfall kannst du begründen?"
        default: return "Am Montag braucht eine andere Gruppe die Mappe. Was kannst du für sie tun?"
        }
    }

    public var möglichkeiten: [String] {
        guard !fertig else { return [] }
        switch nummer {
        case 1: return ["Bei beiden bleibt mir ein Franken.", "Mit der Mappe bleiben mir 3 Franken. Mit der Hülle bleibt mir ein Franken."]
        case 2: return ["Die Hülle landet nach diesem Weg im Abfall.", "Bei der Herstellung der Mappe entsteht kein Abfall."]
        default: return ["Ich behalte die Mappe bis nach den Ferien.", "Ich bringe sie am Freitag sauber und leer zurück."]
        }
    }

    public var passt: Bool? {
        wahl.map { $0 == (nummer == 2 ? 0 : 1) }
    }

    public var erklärung: String? {
        guard let passt else { return nil }
        switch nummer {
        case 1:
            return passt ? "Ja. Die Ausleihe kostet dich nichts. Nur beim Kauf rechnest du 3 minus 2." :
                "Schau auf das Wort «gratis». Die 2 Franken bezahlst du nur für die Hülle. Mit der Mappe bleiben dir alle 3 Franken."
        case 2:
            return passt ? "Genau. Die Hülle wirfst du weg. Wie viel Abfall beim Herstellen entsteht, wissen wir für beide nicht." :
                "Wiederverwenden und Herstellen sind zwei verschiedene Dinge. Zur Herstellung fehlen Angaben. Nur bei der Hülle ist das Wegwerfen sicher."
        default:
            return passt ? "So kann die nächste Gruppe die Mappe rechtzeitig ausleihen. Das vereinbarte Datum hilft allen." :
                "Auch eine feste Mappe nützt der nächsten Gruppe wenig, wenn sie noch bei dir liegt. Bring sie am Freitag zurück."
        }
    }

    public var wechsel: String {
        fertig ? "Zwei Gruppen brauchen die Mappe am gleichen Tag. Eine trägt die Bilder nur ins Nebenzimmer. Findet eine faire Lösung. Was kostet sie? Was bleibt übrig?" : ""
    }

    public var beispiel: String {
        fertig ? "Für den kurzen Weg tragen wir die Bilder flach in der Hand. Die andere Gruppe leiht die Mappe. Beide Gruppen stimmen zu. Wir kaufen keine Hülle." : ""
    }

    public mutating func wählen(_ index: Int) -> Bool {
        guard !fertig, wahl == nil, möglichkeiten.indices.contains(index) else { return false }
        wahl = index
        return true
    }

    public mutating func weiter() -> Bool {
        guard !fertig, wahl != nil else { return false }
        wahl = nil
        if nummer == 3 { fertig = true } else { nummer += 1 }
        return true
    }
}
