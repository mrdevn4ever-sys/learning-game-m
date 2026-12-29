// Öffentliche Einzelprobe. Nur zusammen mit den acht Fallkatalogen und dem
// unveränderten Fallheft kompilieren. Die echten Pakettests laufen separat.
import Foundation

// Kleine Schnittstellen für die Übersetzung ausserhalb des App-Pakets.
// Der fallbezogene Weg darf nie Hilfe aus der anderen Station abrufen.
public enum Reisekanton: String, Codable, Sendable { case luzern, bern }
public enum Stationsjournal {
    public struct Kennung: Codable, Hashable, Sendable {
        public let code: String
        public let kanton: Reisekanton
        public let nummer: Int
        public init(_ c: String, _ k: Reisekanton, _ n: Int) { code = c; kanton = k; nummer = n }
    }
}
struct Lernstation {
    static func finden(_ code: String) -> Self? { fatalError("Fremde Hilfe bei \(code)") }
    var wissen: String { fatalError() }
    var beispiel: String { fatalError() }
}

@main enum Fallvergleich {
    static let tag: Int64 = 86_400
    static let anfang: Int64 = 1_700_000_000

    static func zug(_ heft: inout Fallheft, _ id: Fallheft.ID, _ z: Fallheft.Zug, _ zeit: Int64) {
        precondition(heft.anwenden(id, z, zeit: zeit), "Aktion \(id.code) \(z)")
        heft.gerätezeit(zeit)
    }

    // Das Erwartungsbild ist die öffentliche Tabelle, mit vertauschten
    // Plätzen in der zweiten Reihenfolge. Nie das Ergebnis des Fallhefts.
    static func lesen(_ zeile: [String], _ ort: Reisekanton, _ tausch: Bool, _ modus: Int) {
        let code = zeile[0]
        var heft = Fallheft()
        for n in 1...2 {
            let id = Fallheft.ID(code, ort, n)
            let spalte = n == 1 ? 3 : 6
            let frage = zeile[spalte], passt = zeile[spalte + 1], andere = zeile[spalte + 2]
            let t = anfang + Int64(n - 1) * 3 * tag
            zug(&heft, id, .frageV3(n == 1 ? .ausgang : .wechsel, vertauscht: tausch), t)
            let v = heft.blatt(ort, code)!
            precondition(v.verdeckt && v.vorlesen.contains(frage) && v.hinweise.isEmpty)
            precondition(!v.vorlesen.contains("\nA. ") && !v.vorlesen.contains("\nB. "))
            precondition(v.aufgabe.abschnitte.joined(separator: " ") == frage)
            zug(&heft, id, .ideenV3, t)
            let erwartet = tausch ? [andere, passt] : [passt, andere]
            precondition(heft.blatt(ort, code)!.antworten == erwartet)
            if modus == 3 {
                for h in 1...3 {
                    zug(&heft, id, .hilfe(h), t)
                    let b = heft.blatt(ort, code)!
                    precondition(b.hinweise.count == h && b.hinweise[0] == v.aufgabe.tipp)
                    precondition(b.vorlesen.contains(v.aufgabe.erklärung) == (h == 3))
                    if h == 2 {
                        precondition(b.hinweise[1].contains("A. " + erwartet[0]))
                        precondition(b.hinweise[1].contains("B. " + erwartet[1]))
                    }
                    if h == 3 { precondition(b.hinweise[2].contains(passt)) }
                }
            }
            let wahl = modus == 1 ? andere : passt
            zug(&heft, id, modus == 2 ? .unsicherV2 : .prüfen(erwartet.firstIndex(of: wahl)!), t)
            let e = heft.letzter(ort, code)!
            let soll: [Fallheft.Ergebnis] = [.passend, .abweichend, .unsicher, .mitHilfe]
            precondition(e.ergebnis == soll[modus] && e.selbständig == (modus == 0))
            precondition(e.ab == t + (modus == 0 ? (n == 1 ? 3 : 7) : 1) * tag)
            precondition(e.lesetext.contains(frage) && e.lesetext.contains(passt))
            precondition(e.antwort == (modus == 2 ? nil : wahl))
            precondition((modus == 2) == !e.vergleich.contains("Deine Wahl"))
            precondition(e.denkauftrag.contains(v.aufgabe.tipp) && e.denkauftrag.contains(passt) && e.denkauftrag.contains(andere))
        }
    }

    static func zeiten(_ code: String, _ ort: Reisekanton, _ abstand: Int64, _ grund: Int) {
        var heft = Fallheft()
        let a = Fallheft.ID(code, ort, 1), b = Fallheft.ID(code, ort, 2)
        zug(&heft, a, .frageV3(.ausgang, vertauscht: false), anfang)
        zug(&heft, a, .ideenV3, anfang)
        zug(&heft, a, .unsicherV2, anfang)
        let zeit = anfang + abstand
        zug(&heft, b, .frageV3(.wechsel, vertauscht: true), zeit)
        if grund == 1 { zug(&heft, b, .rückblickV3, zeit) }
        if grund == 2 { heft.gerätezeit(anfang - 1) }
        zug(&heft, b, .ideenV3, zeit + tag)
        zug(&heft, b, .prüfen(1), zeit + tag)
        let e = heft.letzter(ort, code)!
        precondition(e.passt && e.blatt.beginn == zeit)
        precondition(e.selbständig == (grund == 0 && abstand >= tag))
        precondition(e.zeitUnklar == (grund == 2))
        precondition((e.ergebnis == .mitHilfe) == (grund == 1))
        if grund == 2 { precondition(e.ab == nil) }
        else if abstand < tag { precondition(e.ab == anfang + tag) }
        else { precondition(e.ab == zeit + (grund == 1 ? 2 : 4) * tag) }
    }

    static func main() {
        var codes: Set<String> = []
        var abgaben = 0, zeitfälle = 0
        precondition(readLine()?.hasPrefix("Station\tKlasse\tTitel\t") == true)
        while let zeile = readLine() {
            let teile = zeile.components(separatedBy: "\t")
            precondition(teile.count == 9 && codes.insert(teile[0]).inserted)
            for ort in [Reisekanton.luzern, .bern] {
                for tausch in [false, true] {
                    for modus in 0...3 {
                        lesen(teile, ort, tausch, modus)
                        abgaben += 2
                    }
                }
                for abstand in [tag - 1, tag, tag + 1] {
                    for grund in 0...2 {
                        zeiten(teile[0], ort, abstand, grund)
                        zeitfälle += 1
                    }
                }
            }
        }
        precondition(codes.count == 652)
        print("FALLVERGLEICH-V1", codes.count, abgaben, zeitfälle)
    }
}
