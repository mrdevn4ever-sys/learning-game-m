import Foundation
import TaskEngine

// Jede Zeile stammt aus dem separaten Fragensatz. Die Spalten legen
// das Sollurteil fest, unabhängig von der Reihenfolge in der App.
private struct Fall {
    let karte: Wissenskarte
    let frage: String
    let urteil: Quellenweg.Urteil
    let anweisung: String
}

private struct Bericht: Encodable {
    var karten = 0, fragen = 0, profile = 0, faelle = 0
    var belegt = 0, widerspricht = 0, offen = 0
    var mutationen = 0, abgewiesen = 0, fehler = 0
    var beispiele: [String] = []

    mutating func melden(_ grund: String) {
        fehler += 1
        if beispiele.count < 8 { beispiele.append(grund) }
    }

    mutating func prüfen(_ fall: Fall, mit suche: Lernsuche, profil: String, ändern: Bool) {
        let k = fall.karte
        let id = k.id + "-" + String(fall.urteil.rawValue)
        let ort = profil + " " + id
        if ändern {
            mutationen += 1
            let erweitert = String(fall.frage.dropLast()) + " auch im Märchen?"
            if suche.auskunft(erweitert).faden?.nachfrage == nil { abgewiesen += 1 }
            else { melden(ort + " Zusatzwort übergangen") }
        }

        faelle += 1
        guard let f = suche.auskunft(fall.frage).faden, let n = f.nachfrage else {
            melden(ort + " Nachfrage fehlt")
            return
        }
        guard f.sicht == .irrtum, f.karte == k, n.thema == k.id, n.id == id,
              n.frage == fall.frage, n.urteil == fall.urteil else {
            melden(ort + " falsche Zuordnung")
            return
        }
        guard !n.antwort.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              f.text.contains(n.antwort) else {
            melden(ort + " Antwort fehlt")
            return
        }
        guard fall.urteil != .offen || n.antwort.contains(fall.anweisung) else {
            melden(ort + " Handlung fehlt")
            return
        }
        let begründung = f.wechseln(.warum)
        guard begründung.sicht == .warum, begründung.karte == k,
              begründung.text.contains(k.beleg), f.quelle.contains(k.herkunft) else {
            melden(ort + " Beleg oder Herkunft fehlt")
            return
        }
        switch fall.urteil {
        case .belegt: belegt += 1
        case .widerspricht: widerspricht += 1
        case .offen: offen += 1
        }
    }

    mutating func starten() {
        let katalog = Wissensbibliothek.karten
        guard katalog.count == 120, Set(katalog.map(\.id)).count == 120 else {
            melden("Kartensatz unvollständig oder doppelt")
            return
        }
        let urteile: [Quellenweg.Urteil] = [.belegt, .widerspricht, .offen]
        var ids = Set<String>(), texte = Set<String>()
        var fälle: [Fall] = []
        while let zeile = readLine() {
            let s = zeile.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
            guard s.count == 5, s.allSatisfy({ !$0.isEmpty && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) }),
                  let k = katalog.first(where: { $0.id == s[0] }), ids.insert(k.id).inserted else {
                melden("Ungültige Eingabe in Zeile \(karten + 1)")
                return
            }
            karten += 1
            for (i, urteil) in urteile.enumerated() {
                let frage = s[i + 1]
                guard frage.hasSuffix("?"), texte.insert(frage).inserted else {
                    melden(k.id + " fehlendes Fragezeichen oder doppelte Frage")
                    return
                }
                fälle.append(Fall(karte: k, frage: frage, urteil: urteil, anweisung: s[4]))
            }
        }
        fragen = fälle.count
        guard karten == 120, fragen == 360 else {
            melden("Erwartet werden 120 Zeilen mit je drei Fragen")
            return
        }
        for kanton in [Reisekanton.luzern, .bern] {
            for klasse in 1...6 {
                let suche = Lernsuche(kanton: kanton, stufe: klasse)
                let profil = "\(kanton.rawValue) \(klasse)"
                let ändern = (kanton == .luzern && klasse == 1) || (kanton == .bern && klasse == 6)
                for fall in fälle {
                    prüfen(fall, mit: suche, profil: profil, ändern: ändern)
                }
                profile += 1
            }
        }
        if faelle != 4320 || mutationen != 720 { melden("Prüfumfang verfehlt") }
    }
}

private var bericht = Bericht()
bericht.starten()
private let encoder = JSONEncoder()
encoder.outputFormatting = [.sortedKeys]
print("QUELLENFRAGEN-V1 " + String(decoding: try encoder.encode(bericht), as: UTF8.self))
if bericht.fehler != 0 { exit(1) }
