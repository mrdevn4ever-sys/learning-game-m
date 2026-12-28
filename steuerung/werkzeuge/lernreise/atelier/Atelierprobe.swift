import Foundation

/// Eigene Kontrollrechnung für die gedruckten Situationen. Die Werte für
/// Geld und Längen mit Komma stehen in Hundertsteln, Zeiten in Minuten.
@main struct Atelierprobe {
    static func vorgabe(_ klasse: Int, _ thema: Int, _ i: Int) -> [Int] {
        let d = i % 3
        switch (klasse, thema) {
        case (1, 0): return [2 + 3 * (i / 3), 2 + d, 3 + 3 * (i / 3)]
        case (1, 1): return [8 + i, 7 + i, 14 + i]
        case (1, 2): return [2 + i, 4 + i, 1 + i]
        case (2, 0): return [28 + 9 * i, 20 + 10 * i, 18 - i]
        case (2, 1): return [10 - i, 3 + i, 12 - i]
        case (2, 2): return [5 + 2 * i, 2 + i, 7 + 2 * i]
        case (3, 0): return [365 - i * 25, 135 + i * 25, 265 - i * 25]
        case (3, 1): return [(i + 3) * (d + 2), d + 2, (i + 4) * (d + 2)]
        case (3, 2): return [12 + d, 11, 14 + d]
        case (4, 0): return [485 + i * 64, 17, 495 + i * 64]
        case (4, 1): return [(i + 2) * (d + 2), d + 2, (i + 2) * (d + 3)]
        case (4, 2):
            let einzeln = 250 + 50 * i
            var anzahl = 0
            while (3 + anzahl) * einzeln < 2_000 { anzahl += 1 }
            return [1_250 - 150 * i, 750 + 150 * i, anzahl]
        case (5, 0): return [12 + 2 * (i + d), 6 + i + d, 14 + 2 * (i + d)]
        case (5, 1): return [170 + 17 * i, 125 + 13 * i, 1700 + 170 * i]
        case (5, 2): return [6 + i, 18 + 3 * i, 8 + i]
        case (6, 0):
            let proCM = [50, 100, 150][d]
            return [(i + 2) * proCM, proCM, (i + 3) * proCM]
        case (6, 1):
            var werte = [9 + i, 40 + 4 * i, 5 + i, 8 + i, 7 + i]
            let sortiert = werte.sorted()
            werte[1] *= 2
            return [sortiert[2], sortiert[0], werte.sorted()[2]]
        case (6, 2): return [10 + 10 * i, 10, 5 + 5 * i]
        default: preconditionFailure("Unbekannte Reihe")
        }
    }

    static func feld(_ format: Matheatelier.Format, _ n: Int) -> String {
        func paar(_ i: Int) -> String { String(format: "%02d", i) }
        switch format {
        case .zahl: return String(n)
        case .hundertstel: return String(n / 100) + "," + paar(n % 100)
        case .uhrzeit: return paar(n / 60) + ":" + paar(n % 60)
        }
    }

    static func main() {
        var ids = Set<String>()
        var kontraste = 0
        var texte = 0
        var signale = 0
        var muster = Set<String>()
        for klasse in 1...6 {
            let serien = Matheatelier.serien(klasse)
            precondition(serien.count == 3)
            for (thema, serie) in serien.enumerated() {
                precondition(serie.count == 6)
                for (i, fall) in serie.enumerated() {
                    let id = "atelier-\(klasse)-\(thema)-\(i)-v1"
                    precondition(fall.id == id && ids.insert(id).inserted)
                    let zahlen = vorgabe(klasse, thema, i)
                    let nah = fall.hilfe.zwischen
                    let fern = fall.hilfe.weiter
                    let formate = [fall.format, nah.format, fern.format]
                    let werte = [fall.lösung, nah.lösung, fern.lösung]
                    for j in 0..<3 {
                        let f = formate[j]
                        let n = zahlen[j]
                        precondition(feld(f, n) == werte[j], id)
                        for delta in -1...1 {
                            let eingabe = feld(f, n + delta)
                            let status = [fall.abgleich(eingabe), nah.prüfen(eingabe), fern.prüfen(eingabe)][j]
                            precondition(status == (delta == 0 ? .passt : .prüfen), id)
                            if j == 0 { precondition((fall.denkanstoss(eingabe) == nil) == (delta == 0)) }
                            kontraste += 1
                        }
                    }
                    for text in [fall.frage, fall.tipp, fall.weg, fall.vertiefung, fall.hilfe.rückfrage,
                                 nah.frage, nah.tipp, nah.weg, fern.frage, fern.tipp, fern.weg] {
                        let hörtext = Lernansage.rechnung(text)
                        precondition(!hörtext.isEmpty && !hörtext.contains("Optional("), id)
                        texte += 1
                    }
                    for spur in fall.hilfe.spuren {
                        let eingabe = feld(fall.format, spur.zahl)
                        let hinweis = fall.denkanstoss(eingabe)
                        if spur.zahl == zahlen[0] {
                            precondition(hinweis == nil)
                        } else if muster.insert(id + "/" + eingabe).inserted {
                            precondition(hinweis == spur.text)
                            signale += 1
                        }
                    }
                }
            }
        }
        precondition(ids.count == 108 && kontraste == 972 && texte == 1188 && signale >= 280)
        print("ATELIER-V1", ids.count, kontraste, texte, signale)
    }
}
