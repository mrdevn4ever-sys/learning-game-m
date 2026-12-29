import Foundation

/// Ein externer Vergleich am eingefrorenen Quellenstand, ohne UI,
/// Mikrofon, Netz, echte Aufnahmen oder Zugriff auf das Lernjournal.
@main
struct Klangprobe {
    struct Eintrag: Decodable {
        let code, motiv: String
    }

    static func prüfen(_ daten: Data, erwartet: [Klangraster.Ton]) {
        let bytes = [UInt8](daten)
        precondition(bytes.count == 44 + 96_000 && erwartet.count == 4)
        func wort(_ i: Int) -> UInt16 { UInt16(bytes[i]) | (UInt16(bytes[i + 1]) << 8) }
        func wert(_ i: Int) -> Int { Int(wort(i)) + Int(wort(i + 2)) * 65_536 }
        func text(_ i: Int, _ n: Int) -> String { String(decoding: bytes[i..<(i+n)], as: UTF8.self) }
        precondition(text(0, 4) == "RIFF" && wert(4) == 96_036 && text(8, 8) == "WAVEfmt ")
        precondition(wert(16) == 16 && wort(20) == 1 && wort(22) == 1)
        precondition(wert(24) == 16_000 && wert(28) == 32_000 && wort(32) == 2 && wort(34) == 16)
        precondition(text(36, 4) == "data" && wert(40) == 96_000)
        let referenz: [Klangraster.Ton: Double] = [.c: 261.63, .d: 293.66, .e: 329.63, .f: 349.23, .g: 392.00]
        for (i, note) in erwartet.enumerated() {
            var alt = 0, anstiege = 0, spitze = 0
            for n in 0..<12_000 {
                let x = Int(Int16(bitPattern: wort(44 + 2 * (i * 12_000 + n))))
                if x > 0 && alt <= 0 { anstiege += 1 }
                if n >= 9_000 || note == .pause { precondition(x == 0) }
                spitze = max(spitze, abs(x))
                alt = x
            }
            if let hz = referenz[note] {
                let frequenz = Double(anstiege) * 16_000 / 9_000
                precondition(abs(frequenz - hz) < 2 && (1000..<32_767).contains(spitze))
            } else { precondition(note == .pause && spitze == 0) }
        }
    }

    static func main() throws {
        let basis = URL(fileURLWithPath: "/src", isDirectory: true)
        var liste = [Eintrag]()
        for name in ["Musikinhalt1", "Musikinhalt2", "Musikinhalt3", "Zusatzinhalt3", "Parallelangebot7"] {
            let text = try String(contentsOf: basis.appendingPathComponent(name + ".swift"), encoding: .utf8)
            for zeile in text.split(separator: "\n") where zeile.contains("\"code\":\"MU.") {
                let json = zeile.trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: ",")))
                liste.append(try JSONDecoder().decode(Eintrag.self, from: Data(json.utf8)))
            }
        }
        precondition(liste.count == 128 && Set(liste.map(\.code)).count == 128 && Set(liste.map(\.motiv)).count == 128)
        var fragen = 0, spuren = 0, optionen = 0, wechsel = 0, beweglich = 0, aufträge = 0, zählweisen = 0
        // Erwartung aus den beiden Aufgaben. Alle übrigen Raster verwenden echte Pausen.
        let halten = ["MU.6.B.1.c": "E---G-DC", "MU.6.A.1.1f": "EFD-G-CE"]
        var weiter = 0, ohneAuftrag = 0, wortlaut = 0
        for e in liste {
            let gebunden = halten[e.code] != nil
            if gebunden { precondition(halten[e.code] == e.motiv) }
            let a = e.motiv.compactMap { Klangraster.Ton(rawValue: String($0)) }
            guard var r = Klangraster(motiv: e.motiv, versuch: 1) else { fatalError(e.code) }
            precondition(r.klangfragen.isEmpty && r.anwenden(.zeichen, hilfen: 0))
            precondition(r.anwenden(.wählen(.a), hilfen: 0))
            for i in a.indices { precondition(r.anwenden(.legen(i, a[i]), hilfen: 0)) }
            precondition(r.anwenden(.prüfen, hilfen: 0))
            let alt = r
            guard var mitAuftrag = Klangraster(motiv: e.motiv, versuch: 1, code: e.code) else { fatalError(e.code) }
            precondition((mitAuftrag.lesart != nil) == gebunden)
            precondition(mitAuftrag.anwenden(.zeichen, hilfen: 0))
            precondition(mitAuftrag.anwenden(.wählen(.a), hilfen: 0))
            for i in a.indices { precondition(mitAuftrag.anwenden(.legen(i, a[i]), hilfen: 0)) }
            precondition(mitAuftrag.anwenden(.prüfen, hilfen: 0))
            precondition(mitAuftrag.klangfragen.count == 2)
            precondition(r.klangfragen.count == 2)
            if Klangraster.zählweise(e.code, e.motiv) != nil { zählweisen += 1 }
            if Klangblick(a, a, code: e.code).auftrag != nil { aufträge += 1 }
            for (nr, f) in r.klangfragen.enumerated() {
                let g = mitAuftrag.klangfragen[nr]
                precondition(g.erste == f.erste && g.zweite == f.zweite && g.stelle == f.stelle)
                precondition(g.klang(zweite: false) == f.klang(zweite: false))
                precondition(g.klang(zweite: true) == f.klang(zweite: true))
                if gebunden {
                    precondition(g.bilder.contains("Kein neuer Einsatz") && !g.bilder.contains("Pause"))
                    for n in 1...4 {
                        guard let meldung = g.antwort(n) else { fatalError(e.code) }
                        precondition(!meldung.contains("Pause") && meldung.hasPrefix("Genau.") == (n == g.stelle))
                    }
                } else {
                    precondition(g.bilder == f.bilder)
                    for n in 1...4 { precondition(g.antwort(n) == f.antwort(n)) }
                }
                wortlaut += 1
                let s = 4 * nr
                precondition(f.erste == Array(a[s..<(s + 4)]) && f.teil == nr + 1)
                let diff = f.erste.indices.filter { f.erste[$0] != f.zweite[$0] }
                if nr == 1 && f.erste.contains(.pause) {
                    var zurück = f.zweite
                    precondition(diff.count == 2 && diff[1] == diff[0] + 1)
                    zurück.swapAt(diff[0], diff[1])
                    precondition(zurück == f.erste)
                    beweglich += 1
                } else {
                    precondition(diff.count == 1 && f.erste[diff[0]] != .pause && f.zweite[diff[0]] != .pause)
                }
                for i in 1...4 {
                    let richtig = i == diff[0] + 1
                    precondition(f.antwort(i)?.hasPrefix("Genau.") == richtig)
                    optionen += 1
                }
                prüfen(f.klang(zweite: false), erwartet: f.erste)
                prüfen(f.klang(zweite: true), erwartet: f.zweite)
                fragen += 1
                spuren += 2
            }
            let proben = r.klangfragen.map { f in
                f.zweite.map(\.rawValue).joined() + ":" + String(f.stelle)
            }
            print("KLANGZEILE-V1", e.code, e.motiv, proben[0], proben[1])
            for i in a.indices {
                for t in Klangraster.Ton.allCases where a[i] != t {
                    var b = a
                    b[i] = t
                    let v = Klangblick(a, b, code: e.code)
                    precondition(v.unterschiede.count == 1 && v.text.hasPrefix("Schlag \(i + 1) · "))
                    let reihe: [Klangraster.Ton] = [.pause, .c, .d, .e, .f, .g]
                    let frei = Klangblick(a, b, code: nil)
                    precondition(frei.unterschiede.count == 1)
                    if t == .pause || a[i] == .pause {
                        precondition(frei.unterschiede[0].contains("Pause"))
                        if gebunden {
                            let text = v.unterschiede[0]
                            precondition(!text.contains("Pause") && text.contains("Strich"))
                            if a[i] == .pause {
                                precondition(text.hasSuffix("In der zweiten beginnt hier " + t.rawValue + "."))
                            } else {
                                precondition(text.contains("beginnt " + a[i].rawValue + ".") && text.hasSuffix("kein neuer Einsatz."))
                            }
                            weiter += 1
                        } else {
                            precondition(v.unterschiede[0].contains("Pause") && v.unterschiede == frei.unterschiede)
                        }
                    } else {
                        precondition(v.unterschiede == frei.unterschiede)
                        let hoch = reihe.firstIndex(of: t)! > reihe.firstIndex(of: a[i])!
                        precondition(v.unterschiede[0].contains(hoch ? "höher" : "tiefer"))
                    }
                    ohneAuftrag += 1
                    wechsel += 1
                }
            }
            precondition(alt == r)
        }
        precondition(fragen == 256 && spuren == 512 && optionen == 1024 && wechsel == 5120)
        precondition(beweglich == 115 && aufträge == 6 && zählweisen == 2)
        precondition(weiter == 40 && ohneAuftrag == 5120 && wortlaut == 256)
        print("KLANGHALT-V1", weiter, ohneAuftrag, wortlaut)
        print("KLANGPROBE-V1", liste.count, fragen, spuren, optionen, wechsel, beweglich, aufträge, zählweisen)
    }
}
