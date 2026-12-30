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
    public let pdf: String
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
        pdf = fund.url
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
        fertig ? "Beide Gruppen gehen gleichzeitig los. Eine trägt Bilder ins Nebenzimmer. Die andere nimmt die Papiereule im vollen Rucksack mit. Ihr habt zusammen 3 Franken und eine Leihmappe. Was wählt ihr für jeden Weg?" : ""
    }

    public var beispiel: String {
        fertig ? "Beide Gruppen könnten sich so einigen. Wir tragen die Bilder flach in der Hand ins Nebenzimmer. Dafür brauchen wir freie Hände. Die Mappe schützt die Eule und kommt am Freitag zurück. Alle 3 Franken bleiben übrig. Wir werfen keine Hülle weg." : ""
    }

    public enum Weg: String, CaseIterable, Sendable {
        case zimmer, rucksack

        public var titel: String {
            self == .zimmer ? "Bilder ins Nebenzimmer" : "Papiereule im Rucksack"
        }
    }

    public enum Schutz: String, CaseIterable, Sendable {
        case ohne, mappe, hülle

        public var titel: String {
            switch self {
            case .ohne: "Ohne Verpackung"
            case .mappe: "Mappe ausleihen"
            case .hülle: "Hülle für 2 Franken kaufen"
            }
        }
    }

    private var auswahl = [Weg: Schutz]()

    // Nur in dieser Runde. Ein Engpass ersetzt keinen machbaren Plan.
    private struct Plan: Equatable, Sendable {
        let zimmer, rucksack: Schutz
        var machbar: Bool { zimmer != rucksack || zimmer == .ohne }
        var kauf: Bool { zimmer == .hülle || rucksack == .hülle }

        var gegenprobe: String {
            let ziel = zimmer == (kauf ? .hülle : .ohne) ? "die Bilder" : "die Eule"
            let neu: Schutz = kauf ? .ohne : .hülle
            return "Teste für " + ziel + " «" + neu.titel + "». Was ändert sich bei Geld und Abfall? Frage beide Gruppen, wie gut der Schutz passt."
        }

        func abwägen(nach alt: Plan) -> String {
            let ziel = zimmer == alt.zimmer ? "die Eule" : (rucksack == alt.rucksack ? "die Bilder" : "beide Wege")
            return "Ihr habt für " + ziel + " neu gewählt. Frage beide Gruppen, welchen Plan sie wählen würden. Was spricht dafür und was dagegen?"
        }

        func folgen(nach alt: Plan?) -> String {
            guard let alt else {
                return kauf ? "Eine Hülle kostet 2 Franken. Es bleibt 1 Franken. Nach dem Ausflug landet eine Hülle im Abfall." :
                    "Ihr kauft nichts. Alle 3 Franken bleiben übrig. Es gibt keine Hülle zum Wegwerfen."
            }
            switch (alt.kauf, kauf) {
            case (false, true):
                return "Beim letzten möglichen Plan blieben 3 Franken übrig. Jetzt bleibt 1 Franken und ihr werft eine Hülle mehr weg."
            case (true, false):
                return "Beim letzten möglichen Plan blieb 1 Franken übrig. Jetzt bleiben 3 Franken und ihr werft keine Hülle mehr weg."
            case (true, true):
                return "Wie beim letzten möglichen Plan bleibt 1 Franken übrig. Bei beiden Plänen landet eine Hülle im Abfall."
            case (false, false):
                return "Wie beim letzten möglichen Plan bleiben 3 Franken übrig. Bei beiden Plänen werft ihr keine Hülle weg."
            }
        }
    }

    private var vorher: Plan?
    private var gemeinsam: Plan? {
        guard let kurz = plan(.zimmer), let weit = plan(.rucksack) else { return nil }
        return Plan(zimmer: kurz, rucksack: weit)
    }

    public func plan(_ weg: Weg) -> Schutz? { auswahl[weg] }

    public mutating func planen(_ schutz: Schutz, für weg: Weg) -> Bool {
        guard fertig, auswahl[weg] != schutz else { return false }
        if let alt = gemeinsam, alt.machbar { vorher = alt }
        auswahl[weg] = schutz
        if vorher == gemeinsam { vorher = nil }
        return true
    }

    /// Erst beide Wege zusammen zeigen den Engpass. Kinder dürfen
    /// ihren Plan ändern. Eine Einigung lässt sich daraus nicht ableiten.
    public var vergleich: [String] {
        guard fertig, let neu = gemeinsam else { return [] }
        let kurz = neu.zimmer, weit = neu.rucksack
        if kurz == .mappe && weit == .mappe {
            return ["Ihr plant mit zwei Mappen. Es gibt nur eine und beide Gruppen starten gleichzeitig.",
                    "Welcher Weg kommt mit weniger Schutz aus? Ändere eine Wahl."]
        }
        if kurz == .hülle && weit == .hülle {
            return ["Zwei Hüllen kosten 4 Franken. Euch fehlt 1 Franken. So könnt ihr die Hüllen nicht kaufen.",
                    "Überlege, welche Gruppe ohne Kauf auskommt. Ändere eine Wahl."]
        }
        let schutz: String
        switch weit {
        case .ohne: schutz = "Zwischen den Sachen im Rucksack kann die Eule knicken. Wie könntet ihr sie besser schützen?"
        case .hülle: schutz = "Die dünne Hülle hält die Teile zusammen, kann aber im Rucksack knicken. Was könnte die Eule besser schützen?"
        case .mappe: schutz = "Die feste Mappe schützt die Eule vor Knicken. Wie bringt ihr die Mappe am Freitag zurück?"
        }
        let nah: String
        switch kurz {
        case .ohne: nah = "Für die losen Bilder braucht ihr freie Hände. Geht das auf dem kurzen Weg?"
        case .hülle: nah = "Die Bilder sind in einer Hülle. Könntet ihr sie bis ins Nebenzimmer auch ohne Hülle tragen?"
        case .mappe: nah = "Die Mappe schützt die Bilder und fehlt im Rucksack. Wer bringt sie am Freitag zurück?"
        }
        let frage = vorher.map { neu.abwägen(nach: $0) } ?? neu.gegenprobe
        return [neu.folgen(nach: vorher), schutz, nah, frage]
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
