import Foundation
import InputKit
import RecognitionKit
#if canImport(Glibc)
import Glibc
#elseif canImport(Darwin)
import Darwin
#endif

// Offene technische Gegenproben aus Geraden und parametrischen Kurven.
// Alle Formen und Sollwerte stehen vor dem Aufruf der beiden Leser fest.
private struct Fall {
    let familie: String
    let soll: String?
    let eingabe: StrokeInput
}

private func faelle(_ nummer: Int) -> [Fall] {
    typealias Spuren = [[StrokePoint]]
    let hoehe = [64.0, 88.0, 112.0][nummer % 3]
    let neigung = [-0.024, 0.024][(nummer / 3) % 2]
    let schnitt = [32, 41, 59, 68][nummer / 6]
    let dauer = 0.51 + 0.04 * Double(nummer % 5)
    func zeichne(_ geteilt: Bool, _ n: Int, _ kurve: (Double) -> (Double, Double)) -> Spuren {
        let k = n * schnitt / 100
        let bereiche = geteilt ? [0...(k - 1), (k + 1)...n] : [0...n]
        return bereiche.map { bereich in
            bereich.map { i in
                let t = Double(i) / Double(n)
                let (x, y) = kurve(t)
                let u = Double(i - bereich.lowerBound) / Double(n)
                return StrokePoint(x: 17 + hoehe * (x + neigung * y), y: 9 + hoehe * y,
                                   elapsed: dauer * (0.8 * u + 0.2 * u * u))
            }
        }
    }
    func linie(_ x: Double, _ y: Double, _ a: Double, _ b: Double, _ teilen: Bool = false) -> Spuren {
        zeichne(teilen, 100) { t in (x + t * (a - x), y + t * (b - y)) }
    }
    func punkt(_ x: Double, _ y: Double) -> Spuren {
        zeichne(false, 32) { t in
            let winkel = 2 * Double.pi * t
            return (x + 0.008 * sin(winkel), y + 0.008 * cos(winkel))
        }
    }
    var liste = [Fall]()
    func fallEintragen(_ name: String, _ soll: String?, _ spuren: Spuren) {
        liste.append(Fall(familie: name, soll: soll, eingabe: StrokeInput(strokes: spuren)))
    }
    let senkrecht = linie(0.5, 0, 0.5, 1)
    let waagrecht = linie(0, 0.5, 1, 0.5)
    for teil in [false, true] {
        let art = teil ? "unterbrochen/" : "durchgehend/"
        let strich = linie(0, 0.5, 1, 0.5, teil)
        fallEintragen(art + "1", "1", linie(0.5, 0, 0.5, 1, teil))
        fallEintragen(art + "0", "0", zeichne(teil, 320) { t in
            let winkel = 2 * Double.pi * t
            return (0.5 + 0.33 * sin(winkel), 0.5 - 0.5 * cos(winkel))
        })
        fallEintragen(art + "8", "8", zeichne(teil, 480) { t in
            let winkel = 2 * Double.pi * t
            return (0.5 - 0.28 * sin(2 * winkel), 0.5 - 0.5 * sin(winkel))
        })
        fallEintragen(art + "−", "−", strich)
        fallEintragen(art + "+", "+", strich + senkrecht)
        fallEintragen(art + "×", "×", linie(0.1, 0.1, 0.9, 0.9, teil) + linie(0.1, 0.9, 0.9, 0.1))
        fallEintragen(art + "=", "=", linie(0, 0.3, 1, 0.3, teil) + linie(0, 0.7, 1, 0.7))
    }
    fallEintragen("durchgehend/÷", "÷", punkt(0.5, 0.2) + waagrecht + punkt(0.5, 0.8))
    let l = Double(schnitt) / 100 - 0.12
    let r = l + 0.24
    fallEintragen("zweiEinsen", nil, linie(0.15, 0, 0.15, 1) + linie(0.85, 0, 0.85, 1))
    fallEintragen("zweiMinus", nil, linie(0, 0.5, l, 0.5) + linie(r, 0.5, 1, 0.5))
    fallEintragen("grosseLuecke", nil, linie(0.5, 0, 0.5, l) + linie(0.5, r, 0.5, 1))
    fallEintragen("zweiPunkte", nil, punkt(0.2, 0.5) + punkt(0.8, 0.5))
    fallEintragen("diagonale", nil, linie(0, 0, 1, 1, true))
    fallEintragen("gegendiagonale", nil, linie(0, 1, 1, 0, true))
    fallEintragen("kehre", nil, linie(0, 0, 0.49, 0.98) + linie(0.51, 0.98, 1, 0))
    fallEintragen("knick", nil, linie(0, 0, 0, 0.98) + linie(0.02, 1, 1, 1))
    fallEintragen("versatz", nil, linie(0.35, 0, 0.35, 0.49) + linie(0.65, 0.51, 0.65, 1))
    for (name, zeit) in [("ruecklauf", 0.0), ("zeitUeberlauf", 31.0), ("zeitNichtEndlich", Double.nan)] {
        var defekt = linie(0.5, 0, 0.5, 1, true)
        let i = defekt[1].count / 2
        let p = defekt[1][i]
        defekt[1][i] = StrokePoint(x: p.x, y: p.y, elapsed: zeit)
        fallEintragen(name, nil, defekt)
    }
    return liste
}

private struct Bericht: Encodable {
    let spalten = ["n", "vorRichtig", "vorOffen", "vorFalsch", "vorAbgelehnt", "vorUnerwartet",
                   "nachRichtig", "nachOffen", "nachFalsch", "nachAbgelehnt", "nachUnerwartet",
                   "neuFalsch", "neuUnerwartet", "verloren"]
    var gruppen: [String: [Int]] = [:]
    var wechsel: [String: Int] = [:]
    var fehlerfaelle = 0

    mutating func zaehle(_ gruppe: String, _ soll: String?, _ alt: String?, _ neu: String?) {
        // Positivfälle haben ein Sollzeichen. Negativfälle verlangen eine offene Vorschau.
        func bilanz(_ wert: String?) -> [Int] {
            guard let soll else { return wert == nil ? [0,0,0,1,0] : [0,0,0,0,1] }
            if wert == nil { return [0,1,0,0,0] }
            return wert == soll ? [1,0,0,0,0] : [0,0,1,0,0]
        }
        let neuFehler = neu != nil && neu != alt && neu != soll
        let verlust = soll != nil && alt == soll && neu != soll
        let folgen = [neuFehler && soll != nil ? 1 : 0, neuFehler && soll == nil ? 1 : 0, verlust ? 1 : 0]
        let werte = [1] + bilanz(alt) + bilanz(neu) + folgen
        if neuFehler || verlust { fehlerfaelle += 1 }
        if alt != neu {
            let schluessel = gruppe + "/" + (alt ?? "offen") + "→" + (neu ?? "offen")
            wechsel[schluessel, default: 0] += 1
        }
        for key in ["gesamt", gruppe] {
            var zeile = gruppen[key] ?? Array(repeating: 0, count: spalten.count)
            for i in werte.indices { zeile[i] += werte[i] }
            gruppen[key] = zeile
        }
    }
}

@main @MainActor
enum Grenztest {
    static func main() throws {
        var bericht = Bericht()
        for nummer in 0..<24 {
            let liste = faelle(nummer)
            precondition(liste.count == 27)
            for fall in liste {
                for typ in [ExpectedSymbols.digits, .digitsAndOperators] {
                    let nurZiffern = typ == .digits
                    let soll: String? = nurZiffern ? fall.soll.flatMap { Int($0) == nil ? nil : $0 } : fall.soll
                    let gruppe = (nurZiffern ? "ziffern/" : "gemischt/") + fall.familie
                    let alt = SymbolReader().suggest(fall.eingabe, expected: typ)
                    let neu = Schriftleser.lesen(fall.eingabe, expected: typ)
                    bericht.zaehle(gruppe, soll, alt, neu)
                }
            }
        }
        precondition(bericht.gruppen["gesamt"]?.first == 1296)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        print(String(decoding: try encoder.encode(bericht), as: UTF8.self))
        if bericht.fehlerfaelle > 0 { exit(1) }
    }
}
