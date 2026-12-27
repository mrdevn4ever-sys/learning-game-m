import Foundation

extension Praxisangebot {
    public static let alle = Pulswerkstatt.angebote + Bildatelier.angebote + Bauatelier.angebote + Sportplan.angebote

    public static func auswahl(_ ort: Reisekanton, klasse: Int) -> [Self] {
        let aktiv = ort.fächer(stufe: klasse)
        return alle.filter { $0.klasse == klasse && aktiv.contains($0.fach) }
    }
}

/// Eine gemeinsame Suche für das unveränderte Stufenregister und die
/// zusätzlichen Teilaufgaben. Kein Zugriff auf Hefte oder Lernstände.
public struct Werkstattregister: Sendable {
    public struct Angebot: Identifiable, Sendable {
        public let id, code, titel, ziel, grenze: String
        public let klasse: Int
        public let fach: Reisefach
        public let nachrichten: Int

        public let vorgriff: Bool
        public var praxis: Bool { id.hasSuffix("-praxisweg-v1") }
    }

    public let kanton: Reisekanton
    public let plan: Primarstufen
    public let angebote: [Angebot]
    private let gruppen: [String: [Angebot]]
    public let kapitel: [Kapitelbezug]
    private let aufträge: [String: [Kapitelbezug]]

    public init?(_ kanton: Reisekanton) {
        guard let plan = Primarstufen.für(kanton) else { return nil }
        self.plan = plan
        let aufgaben = Kapitelbezug.alle(kanton)
        kapitel = aufgaben
        aufträge = Dictionary(grouping: aufgaben, by: \.code)
        self.kanton = kanton
        var auswahl = [Angebot]()
        for fall in Forscherfall.alle where kanton.fächer(stufe: fall.klasse).contains(fall.fach) {
            auswahl.append(.init(id: fall.id, code: fall.code, titel: fall.titel, ziel: fall.ziel,
                                 grenze: fall.grenze, klasse: fall.klasse, fach: fall.fach,
                                 nachrichten: 0, vorgriff: fall.vorgriff))
        }
        for serie in Sprachmittlung.alle {
            guard let fach = Reisefach(rawValue: serie.fach),
                  let code = serie.code(kanton),
                  kanton.fächer(stufe: serie.stufe).contains(fach) else { continue }
            auswahl.append(.init(
                id: serie.id, code: code, titel: serie.titel, ziel: serie.ziel,
                grenze: "Chnobel vergleicht bekannte deutsche Formulierungen. Mit der Lesefassung lässt sich Hörverstehen allein nicht beurteilen. Ein Tonstart belegt kein Zuhören. Die Aussprache bleibt offen.",
                klasse: serie.stufe, fach: fach, nachrichten: serie.meldungen.count, vorgriff: false
            ))
        }
        for p in Praxisangebot.alle where kanton.fächer(stufe: p.klasse).contains(p.fach) {
            auswahl.append(.init(id: p.id, code: p.code, titel: p.titel, ziel: p.ziel, grenze: p.grenze,
                                 klasse: p.klasse, fach: p.fach, nachrichten: 0, vorgriff: false))
        }
        angebote = auswahl
        gruppen = Dictionary(grouping: auswahl, by: \.code)
    }

    public func werkstätten(_ code: String) -> [Angebot] { gruppen[code] ?? [] }

    public func anwendungen(_ code: String) -> [Kapitelbezug] { aufträge[code] ?? [] }

    public func ohneBezug(_ code: String) -> Bool {
        plan.ohneZuordnung(code) && werkstätten(code).isEmpty && anwendungen(code).isEmpty
    }

    /// Vorschläge können neben einer praktischen Werkstatt oder einem
    /// Kapitel stehen. Nur ein alleinstehender Vorschlag zählt hier.
    public func nurVorschlag(_ code: String) -> Bool {
        !plan.vorschläge(code).isEmpty && plan.kennungen(code).isEmpty &&
        werkstätten(code).isEmpty && anwendungen(code).isEmpty && labor(code) == nil && zuordnung(code) == nil
    }

    public func mitZusatz(_ code: String) -> Bool { zuordnung(code)?.ergänzt == true }

    /// Bei gemeinsamen Stufen bleiben Angebote beider Zyklen sichtbar.
    /// Eine Suche nach einem einzelnen Code prüft die Lücke genau dort.
    public func aufbauten(fach: Reisefach, zyklus: Int?, nurLücken: Bool, suche: String = "", mitLabor: Bool = false,
                          mitStationen: Bool = false, mitDeutsch: Bool = false, mitSprachen: Bool = false, mitForschung: Bool = false, aktuell: Bool = false, nurVorschläge: Bool = false, nurZusätze: Bool = false,
                          nurParallel: Bool = false) -> [Primarstufen.Aufbau] {
        let text = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        if nurLücken || nurVorschläge || nurZusätze || nurParallel {
            if [nurLücken, nurVorschläge, nurZusätze, nurParallel].filter({ $0 }).count > 1 { return [] }
            func fehlt(_ code: String) -> Bool {
                if nurVorschläge { return nurVorschlag(code) }
                if nurZusätze { return mitZusatz(code) }
                if nurParallel { return zuordnung(code)?.parallel == true }
                if aktuell { return ohneZuordnung(code) }
                if mitForschung { return ohneForschungsbezug(code) }
                if mitSprachen { return ohneSprachbezug(code) }
                if mitDeutsch { return ohneLernangebot(code) }
                if mitStationen { return ohneStationsbezug(code) }
                return mitLabor ? ohneLaborbezug(code) : ohneBezug(code)
            }
            return aufbauten(fach: fach, zyklus: zyklus, nurLücken: false, suche: text, mitLabor: mitLabor, mitStationen: mitStationen, mitDeutsch: mitDeutsch, mitSprachen: mitSprachen, mitForschung: mitForschung, aktuell: aktuell).filter { zeile in
                let codes = plan.stufen(zeile, zyklus: zyklus).map(zeile.verweis)
                if let genau = codes.first(where: { $0.uppercased() == text.uppercased() }) {
                    return fehlt(genau)
                }
                return codes.contains(where: fehlt)
            }
        }
        let basis = plan.aufbauten(fach: fach, zyklus: zyklus, nurLücken: false, suche: text)
        let codesuche = text.contains(".") && text.first?.isLetter == true && !text.contains(where: \.isWhitespace)
        guard !text.isEmpty, !codesuche else { return basis }
        var passend = Set(angebote.filter {
            $0.fach == fach && ($0.titel.localizedStandardContains(text) || $0.ziel.localizedStandardContains(text))
        }.map(\.code))
        passend.formUnion(kapitel.filter {
            $0.aufgabe.fach == fach && ($0.aufgabe.titel.localizedStandardContains(text)
                || $0.ziel.localizedStandardContains(text) || $0.id.localizedStandardContains(text))
        }.map(\.code))
        if (mitLabor || mitStationen || mitDeutsch || mitSprachen || mitForschung || aktuell) && fach == .informatik {
            passend.formUnion(Medienauftrag.alle.filter {
                labor($0.code) != nil && ($0.titel.localizedStandardContains(text) || $0.ziel.localizedStandardContains(text))
            }.map(\.code))
        }
        if mitSprachen || mitForschung || aktuell {
            passend.formUnion(Lernstation.liste(fach).filter { s in
                guard s.passt(in: kanton), s.enthält(text) else { return false }
                if aktuell { return zuordnung(s.code) != nil }
                return (mitForschung ? self.mitForschung(s.code) : mitSprachstation(s.code)) != nil
            }.map(\.code))
        } else if mitStationen || mitDeutsch {
            let liste = mitDeutsch && fach == .deutsch ? Lernstation.deutsch : Lernstation.alle
            passend.formUnion(liste.filter {
                $0.fach == fach && $0.enthält(text) && lernangebot($0.code) != nil
            }.map(\.code))
        }
        guard !passend.isEmpty else { return basis }
        let schonGefunden = Set(basis.map(\.id))
        return plan.aufbauten(fach: fach, zyklus: zyklus, nurLücken: false).filter { zeile in
            schonGefunden.contains(zeile.id) || plan.stufen(zeile, zyklus: zyklus).contains {
                passend.contains(zeile.verweis($0))
            }
        }
    }
}
