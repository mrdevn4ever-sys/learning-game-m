import Foundation
import TaskEngine

// Eingabe pro Karte aus quellenfragen.tsv und nachfragen.tsv, beide ohne Kopf.
// Nur der getrennte Auswerter baut die erwarteten Antwort- und Belegtexte.
private struct Beobachtung: Encodable {
    let id, kanton: String
    let klasse, urteil: Int
    let frage, antwort, warum, herkunft, quellfassung: String
}

private func fehler(_ grund: String) -> Never {
    FileHandle.standardError.write(Data(("Lesebeleg – " + grund + "\n").utf8))
    exit(1)
}

private func einlesen() -> [[String]] {
    var zeilen = [[String]]()
    var ids = Set<String>(), fragen = Set<String>()
    while let zeile = readLine() {
        let s = zeile.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
        guard zeilen.count < 120, s.count == 18,
              s.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }),
              s[0] == s[13], ids.insert(s[0]).inserted,
              s[12].utf8.count == 64, s[12].allSatisfy({ "0123456789abcdef".contains($0) }) else {
            fehler("Ungültige oder doppelte Kartenzeile \(zeilen.count + 1)")
        }
        for frage in s[14...16] {
            guard frage.hasSuffix("?"), fragen.insert(frage).inserted else {
                fehler("Ungültige oder doppelte Frage bei \(s[0])")
            }
        }
        zeilen.append(s)
    }
    guard zeilen.count == 120 else { fehler("120 Karten erwartet, \(zeilen.count) gelesen") }
    return zeilen
}

private func protokoll() throws -> Data {
    let zeilen = einlesen()
    let profile: [(Reisekanton, String, Int)] = [(.luzern, "LU", 3), (.bern, "BE", 5)]
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    var ausgabe = Data()
    for (kanton, kürzel, klasse) in profile {
        let suche = Lernsuche(kanton: kanton, stufe: klasse)
        for s in zeilen {
            for (index, eingabe) in s[14...16].enumerated() {
                let ort = "\(kürzel) \(klasse) \(s[0])-\(index)"
                guard let f = suche.auskunft(eingabe).faden, f.sicht == .irrtum,
                      let n = f.nachfrage, let k = f.karte,
                      n.thema == k.id, n.id == k.id + "-" + String(index),
                      n.urteil.rawValue == index, n.frage == eingabe else {
                    fehler("\(ort) – keine eindeutig zugeordnete Nachfrage")
                }
                // Die Prüfsumme bezeichnet die dokumentierte Quellfassung. TaskEngine
                // liefert die Karte, keinen Hash und keinen Abruf der externen Seite.
                guard k.id == s[0], k.ausgabe == "Wissen " + s[1], k.stand == s[2],
                      k.titel == s[3], k.quelle == s[4], k.url == s[5], k.beleg == s[6],
                      f.quelle == k.herkunft else {
                    fehler("\(ort) – Karte oder Quelle weicht von der Dokumentation ab")
                }
                let grund = f.wechseln(.warum)
                guard grund.sicht == .warum, grund.nachfrage == n,
                      grund.karte == k, grund.quelle == f.quelle else {
                    fehler("\(ort) – Quellenbezug beim Wechsel verloren")
                }
                let beobachtung = Beobachtung(
                    id: k.id, kanton: kürzel, klasse: klasse, urteil: n.urteil.rawValue,
                    frage: n.frage, antwort: f.text, warum: grund.text,
                    herkunft: f.quelle, quellfassung: s[12])
                ausgabe.append(try encoder.encode(beobachtung))
                ausgabe.append(0x0A)
            }
        }
    }
    return ausgabe
}

// Bei einem Fehler keine unvollständige Serie auf der Standardausgabe.
do {
    try FileHandle.standardOutput.write(contentsOf: protokoll())
} catch {
    fehler("Protokoll konnte nicht erstellt werden. \(error)")
}
