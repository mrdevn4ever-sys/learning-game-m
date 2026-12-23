import Foundation
import InputKit

// Eigene offene Entwürfe im Koordinatensystem des Schreibblatts (y nach unten).
typealias P = (x: Double, y: Double)
typealias Spur = [P]
typealias Zeichen = [Spur]

private func bogen(_ a: P, _ b: P, _ c: P, _ d: P) -> Spur {
    (0...48).map { i in
        let t = Double(i) / 48, u = 1 - t
        let p = u * u * u, q = 3 * u * u * t, r = 3 * u * t * t, s = t * t * t
        return (p*a.x + q*b.x + r*c.x + s*d.x, p*a.y + q*b.y + r*c.y + s*d.y)
    }
}

private func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double) -> Spur {
    (0...96).map { i in
        let t = Double(i) * .pi / 48
        return (x + rx * cos(t), y + ry * sin(t))
    }
}

enum Stil: String, CaseIterable {
    case eckig, rund

    var formen: [String: Zeichen] {
        switch self {
        case .eckig:
            return [
                "0": [[(18,1),(48,1),(66,23),(66,79),(48,100),(18,100),(2,80),(2,22),(18,1)]],
                "1": [[(31,0),(32,100)]],
                "2": [[(1,19),(19,1),(46,1),(65,18),(65,32),(1,99),(69,99)]],
                "3": [[(2,3),(63,3),(28,44),(52,46),(67,58),(67,80),(48,98),(18,98),(0,83)]],
                "4": [[(54,0),(2,69),(71,69)],[(54,0),(54,99)]],
                "5": [[(68,1),(5,1),(5,44),(45,39),(66,56),(66,82),(48,99),(17,99),(2,88)]],
                "6": [[(55,0),(8,42),(1,73),(13,95),(45,100),(63,83),(61,58),(39,45),(6,57)]],
                "7": [[(1,2),(70,2),(24,100)]],
                "8": [[(32,49),(3,26),(13,2),(53,2),(62,25),(32,49),(1,70),(10,98),(54,98),(65,71),(32,49)]],
                "9": [[(62,27),(48,2),(12,2),(1,26),(11,48),(48,48),(62,28),(62,99)]],
                "+": [[(41,5),(41,91)],[(2,47),(80,47)]],
                "−": [[(4,53),(78,53)]],
                "×": [[(7,13),(75,86)],[(75,13),(7,86)]],
                "=": [[(4,32),(76,32)],[(4,66),(76,66)]],
                "÷": [[(41,20)],[(3,49),(80,49)],[(41,80)]]
            ]
        case .rund:
            var z = [String: Zeichen]()
            z["0"] = [oval(41,50,38,49)]
            z["1"] = [[(5,37),(38,2),(37,98)],[(5,99),(68,98)]]
            z["2"] = [bogen((4,27),(6,-12),(72,-6),(61,29)) +
                       bogen((61,29),(56,50),(28,67),(3,97)) + [(68,99)]]
            z["3"] = [bogen((6,14),(56,-29),(93,48),(22,46)) +
                       bogen((22,46),(106,47),(51,131),(2,86))]
            z["4"] = [[(36,2),(0,59)],[(0,60),(76,62)],[(57,24),(54,100)]]
            z["5"] = [[(13,1),(7,43)] + bogen((7,43),(84,2),(82,136),(1,88)),[(10,1),(59,4)]]
            z["6"] = [bogen((58,1),(-14,27),(-12,117),(49,96)) +
                       bogen((49,96),(87,72),(52,17),(4,61))]
            z["7"] = [[(1,3),(68,1)] + bogen((68,1),(38,39),(23,70),(20,100)),[(17,53),(57,51)]]
            z["8"] = [oval(40,24,28,23),oval(40,74,35,27)]
            z["9"] = [bogen((61,32),(43,-44),(-42,41),(28,52)) +
                       bogen((28,52),(89,57),(51,10),(60,30)) +
                       bogen((60,30),(59,69),(48,87),(19,101))]
            z["+"] = [bogen((5,52),(22,46),(54,51),(76,46)),[(39,14),(42,86)]]
            z["−"] = [bogen((10,51),(28,54),(58,44),(82,48))]
            z["×"] = [bogen((74,12),(55,29),(23,57),(5,80)),[(10,14),(71,85)]]
            z["="] = [bogen((8,66),(28,64),(54,68),(79,61)),[(3,35),(74,31)]]
            z["÷"] = [[(5,51),(80,47)],oval(42,73,2.5,2),oval(43,23,2,2.5)]
            return z
        }
    }

    var unklar: [String: Zeichen] {
        switch self {
        case .eckig:
            return [
                "schraeg": [[(4,100),(70,0)]],
                "doppelstrich": [[(2,1),(2,96)],[(55,1),(55,96)]],
                "abgesetzt": [[(0,30),(51,30)],[(43,61),(93,61)]],
                "winkel": [[(0,0),(0,98),(64,98)]],
                "abgebrochen": [[(72,0),(11,0),(0,43)]]
            ]
        case .rund:
            return [
                "schraeg": [bogen((12,95),(33,61),(58,29),(68,5))],
                "doppelstrich": [[(12,5),(9,82)],[(60,8),(57,86)]],
                "abgesetzt": [[(2,22),(48,20)],[(43,50),(90,51)]],
                "winkel": [bogen((6,2),(7,95),(-12,99),(61,97))],
                "abgebrochen": [bogen((59,4),(10,-3),(3,19),(2,61))]
            ]
        }
    }
}

enum Werkzeug: String, CaseIterable { case stift, finger }

struct Variante {
    let stil: Stil
    let werkzeug: Werkzeug
    let groesse: Int
    let umgekehrt: Bool
    let luecken: Bool

    var id: String {
        [stil.rawValue, werkzeug.rawValue, String(groesse), umgekehrt ? "zurueck" : "vor",
         luecken ? "aussetzer" : "dicht"].joined(separator: "/")
    }

    func schreiben(_ form: Zeichen) -> StrokeInput {
        let striche: Zeichen = umgekehrt ? form.reversed().map { Array($0.reversed()) } : form
        return StrokeInput(strokes: striche.enumerated().map { index, spur in
            abtasten(spur, index)
        })
    }

    // Gleichmässige Zeit, variable Geschwindigkeit über der Bogenlänge.
    // Die Parameter illustrieren Störungen und sind keine Gerätemessungen.
    private func abtasten(_ spur: Spur, _ index: Int) -> [StrokePoint] {
        var weg = [0.0]
        for (a,b) in zip(spur, spur.dropFirst()) {
            weg.append(weg.last! + hypot(b.x - a.x, b.y - a.y))
        }
        let faktor = Double(groesse) / 100
        let hz = werkzeug == .stift ? 120.0 : 60.0
        let amplit = werkzeug == .stift ? 0.20 : 1.30
        let n = spur.count == 1 ? 0 : max(6, Int(hz * (0.09 + weg.last! / 245)))
        var punkte = [StrokePoint]()
        var j = 1
        for i in 0...n {
            if luecken && i > 0 && i < n && [4,5].contains(i % 11) { continue }
            let t = Double(i) / Double(max(1,n))
            let ziel = weg.last! * t * t * (3 - 2*t)
            var p = spur[0]
            if n > 0 {
                while j < weg.count - 1 && weg[j] < ziel { j += 1 }
                let a = spur[j-1], b = spur[j]
                let w = (ziel - weg[j-1]) / max(weg[j] - weg[j-1], 1e-10)
                p = (a.x + (b.x-a.x)*w, a.y + (b.y-a.y)*w)
            }
            let phase = Double(index) * 1.7
            let x = 13 + p.x * faktor + amplit * sin(29*t + phase)
            let y = 16 + p.y * faktor + amplit * cos(37*t + phase)
            punkte.append(StrokePoint(x: x, y: y, elapsed: Double(i)/hz))
        }
        return punkte
    }
}
