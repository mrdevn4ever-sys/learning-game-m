import Foundation
import InputKit

/// Nachträgliche Diagnose ausschliesslich für offene gemischte Einzelfelder.
/// Misst ausgewählte, im festen Quellstand sichtbare Ausschlussbedingungen.
/// Die Messung beeinflusst weder Erzeugung noch Lesart.
enum Befund {
    static func beschreibe(_ name: String, _ eingabe: StrokeInput) -> String {
        let striche = eingabe.strokes
        let punkte = striche.flatMap { $0 }
        let y = punkte.map(\.y)
        let hoehe = y.max()! - y.min()!
        if name == "8" && striche.count == 2 { return "acht_zwei_schleifen" }
        if name == "0" {
            let x = punkte.map(\.x)
            let mitte = (x.max()! + x.min()!) / 2
            let oben = y.min()!
            let schritte = abstaende(punkte)
            let weg = schritte.reduce(0,+)
            var messung = [(Double,Double)]()
            for i in 0...32 {
                var rest = weg * Double(i) / 32
                for (j, d) in schritte.enumerated() {
                    if rest <= d || j == schritte.count - 1 {
                        let a = punkte[j], b = punkte[j+1]
                        let t = d > 0 ? min(1,rest/d) : 0
                        messung.append((a.x + t*(b.x-a.x) - mitte, (a.y + t*(b.y-a.y) - oben) / hoehe))
                        break
                    }
                    rest -= d
                }
            }
            let radius = messung.map { abs($0.0) }.max()!
            if messung.contains(where: { p in
                let r = hypot(p.0/radius, 2*p.1-1)
                return r*r < 0.66 || r*r > 1.30
            }) { return "null_ausserhalb_ovaltoleranz" }
        }
        if name == "1" && striche.count == 2 {
            let fuss = striche.min { a,b in
                abs(a.first!.y-a.last!.y) < abs(b.first!.y-b.last!.y)
            }!
            if abstaende(fuss).reduce(0,+) > 0.49 * 1.38 * hoehe {
                return "eins_fussweg_zu_lang"
            }
        }
        if ["+","−","×","=","÷"].contains(name) {
            var hinweis = Set<String>()
            for s in striche {
                let a = s.first!, b = s.last!
                let dx = b.x-a.x, dy = b.y-a.y
                let laenge = hypot(dx,dy)
                if name == "÷" && laenge < 18 { continue } // Punkte auslassen
                if abstaende(s).reduce(0,+) > 1.20 * laenge { hinweis.insert("strichweg") }
                if s.contains(where: { p in
                    abs((p.x-a.x)*dy - (p.y-a.y)*dx) > 0.08 * laenge * laenge
                }) { hinweis.insert("querabweichung") }
            }
            if !hinweis.isEmpty { return hinweis.sorted().joined(separator: "+") }
        }
        return "nicht_zugeordnet"
    }

    private static func abstaende(_ strich: [StrokePoint]) -> [Double] {
        zip(strich, strich.dropFirst()).map { a,b in hypot(a.x-b.x, a.y-b.y) }
    }
}
