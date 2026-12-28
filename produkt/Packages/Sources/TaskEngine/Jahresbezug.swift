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
