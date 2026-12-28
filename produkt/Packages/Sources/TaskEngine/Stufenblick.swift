import Foundation

/// Lehrplanmarken beschreiben die Unterrichtsplanung. Eine Klassenangabe bei
/// einer Station bleibt eine Empfehlung von Chnobel, auch an einer Marke.
public extension Primarstufen.Aufbau {
    /// Der Berner Gesamtband behält die Blattnummern des Registers.
    /// Die separat abgerufenen Teildrucke haben eine eigene Paginierung.
    struct Teilquelle: Equatable, Sendable {
        public let url: String
        public let blatt: Int
    }

    private static let deutschBlatt = [
        "D.1.A.1": 1,
        "D.1.B.1": 2,
        "D.1.C.1": 3,
        "D.1.D.1": 4,
        "D.2.A.1": 1,
        "D.2.B.1": 2,
        "D.2.C.1": 4,
        "D.2.D.1": 6,
        "D.3.A.1": 1,
        "D.3.B.1": 2,
        "D.4.B.1": 2,
        "D.4.C.1": 3,
        "D.4.D.1": 4,
        "D.4.E.1": 5,
        "D.4.F.1": 6,
        "D.4.G.1": 7,
        "D.5.A.1": 1,
        "D.5.B.1": 2,
        "D.5.C.1": 3,
        "D.5.D.1": 4,
        "D.5.E.1": 5,
        "D.6.A.1": 1,
        "D.6.A.2": 2,
        "D.6.B.1": 3,
        "D.6.C.1": 4
    ]

    var teilquellen: [Teilquelle] {
        guard fach == "D" && url == "https://be.lehrplan.ch/container/BE_DE_Fachbereich_SPR.pdf",
              ausgabe == "2016-06-23" else { return [] }
        let basis = "https://be.lehrplan.ch/lehrplan_printout.php?"
        if code == "D.3.C.1" || code == "D.3.D.1" {
            let id = code == "D.3.C.1" ? "3" : "4"
            return [.init(url: basis + "f_id=11&fb_id=1&ha_id=" + id + "&k=1&k_id=1&kb_id=3", blatt: 1)]
        }
        if code == "D.4.A.1" {
            return [1, 2].map { z in
                Teilquelle(url: basis + "ekalias=0&f_id=11&fb_id=1&k=1&z=\(z)", blatt: 16)
            }
        }
        guard let blatt = Self.deutschBlatt[code], let nr = code.split(separator: ".").dropFirst().first else { return [] }
        return [.init(url: basis + "f_id=11&fb_id=1&k=1&kb_id=" + String(nr), blatt: blatt)]
    }

    func geltung(in kanton: Reisekanton) -> String? {
        guard kanton == .bern && code.hasPrefix("BS.6.") else { return nil }
        return "Im Kanton Bern gilt dieser Aufbau nur für Schulen, die Zugang zu den dafür nötigen Anlagen haben. Chnobel kennt die Ausstattung der Schule nicht."
    }

    var informatikbeginn: Bool {
        ["MI.2.1", "MI.2.2", "MI.2.3"].contains(code) &&
        orientierung == "fachlich_nicht_vorgesehen" && seiten.contains(9)
    }

    var orientierungstext: String {
        if informatikbeginn {
            return "Der Pfeil steht vor dem Orientierungspunkt. Im zweiten Zyklus beginnt Informatik in der 5. Klasse. Die Aufgaben des ersten Zyklus gehören schon zum Unterricht."
        }
        if (fach == "BG" || fach == "TTG") && orientierung == "fachlich_nicht_vorgesehen" {
            return "In den beiden Gestaltungsfächern ist kein Orientierungspunkt gesetzt. Die Aufgaben beider Zyklen bleiben Teil des Unterrichts."
        }
        if fach == "MA" && orientierung == "fachlich_nicht_vorgesehen" {
            return "Kein Orientierungspunkt markiert. An diesem Aufbau kann auch erst nach der 4. Klasse gearbeitet werden."
        }
        return "Orientierung · " + marke(orientierung)
    }

    func grundtext(_ zyklus: Int) -> String {
        guard zyklus == 1 || zyklus == 2 else { return "Zyklus offen" }
        let stufe = zyklus == 1 ? grund1 : grund2
        let titel = "Grundanspruch \(zyklus) · "
        if fach == "MA" && stufe == "fachlich_nicht_vorgesehen" {
            return titel + "Keine Zielstufe vorgegeben. Die Kinder sollen an den Stufen dieses Zyklus arbeiten können."
        }
        return titel + marke(stufe)
    }

    func markierungen(_ buchstabe: String) -> [String] {
        var teile = [String]()
        if stufen1.contains(buchstabe) && buchstabe == grund1 { teile.append("Grundanspruch Ende 2. Klasse") }
        if stufen2.contains(buchstabe) && buchstabe == orientierung { teile.append("Orientierung Ende 4. Klasse") }
        if stufen2.contains(buchstabe) && buchstabe == grund2 { teile.append("Grundanspruch Ende 6. Klasse") }
        return teile
    }
}

public extension Werkstattregister {
    enum Auswahl: Hashable, Sendable {
        case klasse(Int), grund1, orientierung, grund2

        public var titel: String {
            switch self {
            case .klasse(let k): "\(k). Klasse"
            case .grund1: "Grundanspruch Ende 2. Klasse"
            case .orientierung: "Orientierung Ende 4. Klasse"
            case .grund2: "Grundanspruch Ende 6. Klasse"
            }
        }
    }

    struct Fundstelle: Sendable, Identifiable {
        public let aufbau: Primarstufen.Aufbau
        public let stufe: String
        public let station: Lernstation
        public var id: String { aufbau.verweis(stufe) }
        public var markierungen: [String] { aufbau.markierungen(stufe) }
    }

    /// Nur die einzelne bezeichnete Stufe, kein vollständiger Aufbau als Treffer.
    func stationen(fach: Reisefach, auswahl: Auswahl, suche: String = "") -> [Fundstelle] {
        if case .klasse(let k) = auswahl, !(1...6).contains(k) || !kanton.fächer(stufe: k).contains(fach) { return [] }
        let text = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        let präfix = text.uppercased()
        let codeSuche = text.contains(".") && text.first?.isLetter == true && !text.contains(where: \.isWhitespace)
        var ausgabe = [Fundstelle]()
        for z in plan.zeilen where plan.passt(z.fach, zu: fach) {
            for b in z.stufen {
                switch auswahl {
                case .grund1: guard z.grund1 == b && z.stufen1.contains(b) else { continue }
                case .grund2: guard z.grund2 == b && z.stufen2.contains(b) else { continue }
                case .orientierung: guard z.orientierung == b && z.stufen2.contains(b) else { continue }
                case .klasse: break
                }
                let code = z.verweis(b)
                guard let s = zuordnung(code), s.fach == fach else { continue }
                if case .klasse(let k) = auswahl, k != s.klasse { continue }
                if codeSuche {
                    let key = code.uppercased()
                    guard key == präfix || key.hasPrefix(präfix.hasSuffix(".") ? präfix : präfix + ".") else { continue }
                } else if !text.isEmpty && !z.thema.localizedStandardContains(text) && !s.enthält(text) {
                    continue
                }
                ausgabe.append(.init(aufbau: z, stufe: b, station: s))
            }
        }
        return ausgabe
    }
}

extension Lernstation {
    /// Innerhalb desselben Lehrplanstrangs bleiben. Keine Querverbindung aus
    /// dem anderen Sprachprofil und kein Vorgriff auf eine höhere Klasse.
    func davor(in ort: Reisekanton, gesperrt: (String) -> Bool) -> Lernstation? {
        guard passt(in: ort), ort.fächer(stufe: klasse).contains(fach),
              let plan = Primarstufen.für(ort),
              let z = plan.zeilen.first(where: { z in z.code == aufbau && z.stufen.contains(where: { z.verweis($0) == code }) }),
              let index = z.stufen.firstIndex(where: { z.verweis($0) == code }) else { return nil }
        for b in z.stufen.prefix(index).reversed() {
            let key = z.verweis(b)
            guard let s = Lernstation.finden(key), s.strang == strang, s.fach == fach,
                  s.klasse <= klasse, s.passt(in: ort), ort.fächer(stufe: s.klasse).contains(fach),
                  !gesperrt(key) else { continue }
            return s
        }
        return nil
    }
}

public extension Stationsjournal {
    /// Lesekarte nach der Abgabe. Sie kann weder einen Versuch öffnen noch eine
    /// Schülerantwort, einen Termin oder den Klassenfilter verändern.
    struct Rückblick: Equatable, Sendable {
        public let code, titel, idee, ziel, impuls: String
        public var text: String { [titel, idee, ziel, impuls].joined(separator: " ") }
    }

    func rückblick(_ id: Kennung) -> Rückblick? {
        guard istAktuell(id), let b = letzter(id.kanton, id.code), b.arbeitsblatt == nil else { return nil }
        let angabe = (b.erneuterWeg?.vergleich ?? b.zweite).angabe
        let wunsch = angabe == .unsicher || angabe == .üben || angabe == .offen
        guard !b.passt || wunsch || b.hilfeGenutzt || b.praxisErneut ||
              b.eigenerWeg?.form == .offen || (b.eigenerWeg?.hilfen ?? 0) > 0 else { return nil }
        let s = b.blatt.station
        let vorher = s.davor(in: id.kanton) { code in
            blatt(id.kanton, code) != nil || letzter(id.kanton, code)?.arbeitsblatt != nil
        }
        let start = vorher ?? s
        let frage = vorher == nil
            ? "Erkläre die Idee mit eigenen Worten. Was hilft dir bei der Aufgabe?"
            : "Was ist bei beiden Ideen ähnlich? Was ist bei deiner Aufgabe anders?"
        return Rückblick(code: start.code, titel: start.titel, idee: start.wissen,
                         ziel: "Deine Aufgabe · " + s.ziel, impuls: frage)
    }
}
