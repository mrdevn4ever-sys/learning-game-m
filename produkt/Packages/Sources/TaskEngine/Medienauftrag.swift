import Foundation

/// Die Aufträge sind an einzelne Teilhandlungen gebunden. Die Klassen sind
/// redaktionelle Empfehlungen. Ein Klick beschreibt nur die Verständnisfrage.
public struct Medienauftrag: Identifiable, Decodable, Equatable, Sendable {
    public let code, titel, ziel, wissen, auftrag, tipp, beispiel, frage, warum, wechsel, pruefen, grenze: String
    public let antworten: [String]
    public let richtig, klasse: Int
    public var id: String { "labor-" + code + "-v1" }

    public static let alle: [Self] = {
        guard let liste = try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8)),
              liste.count == 21, Set(liste.map(\.code)).count == liste.count,
              liste.allSatisfy({ a in
                  (1...6).contains(a.klasse) && a.antworten.count == 2 && a.antworten.indices.contains(a.richtig)
                    && Set(a.antworten).count == 2 && a.code.hasPrefix("MI.")
              }) else { return [] }
        return liste
    }()

    public static func angebot(_ kanton: Reisekanton, _ klasse: Int) -> [Self] {
        guard kanton.fächer(stufe: klasse).contains(.informatik) else { return [] }
        return alle.filter { $0.klasse == klasse }
    }

    public func antworten(versuch: Int) -> [String] {
        versuch.isMultiple(of: 2) ? Array(antworten.reversed()) : antworten
    }
}

/// Der frühere Abgleich bis zu den Kapitelaufgaben bleibt separat prüfbar.
/// Ein fehlendes oder unpassendes Register erzeugt keinen künstlichen Treffer.
public extension Werkstattregister {
    func labor(_ code: String) -> Medienauftrag? {
        guard code.hasPrefix("MI."), let auftrag = Medienauftrag.alle.first(where: { $0.code == code }),
              let zeile = plan.zeilen.first(where: { $0.code == String(code.dropLast(2)) }),
              plan.passt(zeile.fach, zu: .informatik),
              plan.stufen(zeile, zyklus: auftrag.klasse <= 2 ? 1 : 2).contains(where: { zeile.verweis($0) == code }),
              kanton.fächer(stufe: auftrag.klasse).contains(.informatik)
        else { return nil }
        return auftrag
    }

    func ohneLaborbezug(_ code: String) -> Bool { ohneBezug(code) && labor(code) == nil }
}

public struct Laborjournal: Equatable, Sendable {
    public enum Schritt: Codable, Equatable, Sendable {
        case öffnen, tipp, beispiel, vorlesen, bestätigen(Int)
    }
    public struct Blatt: Equatable, Sendable {
        public let aufgabe: Medienauftrag
        public let nummer: Int
        public let ort: Reisekanton
        public fileprivate(set) var tipp = false
        public fileprivate(set) var beispiel = false
        public fileprivate(set) var ton = false
        public var auswahl: [String] { aufgabe.antworten(versuch: nummer) }
    }
    public struct Beleg: Equatable, Sendable {
        public let blatt: Blatt
        public let wahl: Int
        public let zeit: Int64
        public var passt: Bool { blatt.auswahl[wahl] == blatt.aufgabe.antworten[blatt.aufgabe.richtig] }
        public var ergebnis: String { passt ? "Deine Wahl passt." : "Prüfe den Unterschied." }
        public var grund: String {
            let a = blatt.aufgabe
            return "Gewählt wurde «\(blatt.auswahl[wahl])». Hier passt «\(a.antworten[a.richtig])». " + a.warum
        }
        public var bericht: String {
            let a = blatt.aufgabe
            var teile = ["\(blatt.ort.rawValue) · \(a.klasse). Klasse · \(a.code) · \(a.titel) · Versuch \(blatt.nummer)",
                         a.frage, grund]
            if blatt.tipp { teile.append("Tipp geöffnet.") }
            if blatt.beispiel { teile.append("Beispiel geöffnet.") }
            if blatt.ton { teile.append("Vorlesen angefordert.") }
            teile.append("Weitere Hilfen sind unbekannt. " + a.grenze)
            return teile.joined(separator: "\n")
        }
    }
    public private(set) var belege = [Beleg]()
    private var offen = [String: Blatt]()
    private var zuletzt = [String: Int]()

    private func schlüssel(_ ort: Reisekanton, _ id: String) -> String { ort.rawValue + "|" + id }
    public func blatt(_ ort: Reisekanton, _ id: String) -> Blatt? { offen[schlüssel(ort, id)] }
    public func letzter(_ ort: Reisekanton, _ id: String) -> Beleg? {
        zuletzt[schlüssel(ort, id)].map { belege[$0] }
    }
    public func nummer(_ ort: Reisekanton, _ id: String) -> Int {
        (letzter(ort, id)?.blatt.nummer ?? 0) + 1
    }

    mutating func anwenden(_ id: String, ort: Reisekanton, klasse: Int, nummer nr: Int,
                            schritt: Schritt, zeit: Int64) -> Bool {
        guard id.utf8.count <= 60, let a = Medienauftrag.angebot(ort, klasse).first(where: { $0.id == id }),
              nr == nummer(ort, id) else { return false }
        let key = schlüssel(ort, id)
        if schritt == .öffnen {
            guard offen[key] == nil else { return false }
            offen[key] = Blatt(aufgabe: a, nummer: nr, ort: ort)
            return true
        }
        guard var blatt = offen[key] else { return false }
        switch schritt {
        case .tipp where !blatt.tipp: blatt.tipp = true
        case .beispiel where !blatt.beispiel: blatt.beispiel = true
        case .vorlesen where !blatt.ton: blatt.ton = true
        case .bestätigen(let wahl):
            guard blatt.auswahl.indices.contains(wahl) else { return false }
            zuletzt[key] = belege.count
            belege.append(Beleg(blatt: blatt, wahl: wahl, zeit: zeit))
            offen.removeValue(forKey: key)
            return true
        default: return false
        }
        offen[key] = blatt
        return true
    }
}
