import Foundation
#if !VORHER
import TaskEngine
#endif

/// Die Standdateien stammen vom alten Code, nicht vom neuen Decoder.
/// Beide Prozesse verwenden dieselbe deterministische Testprüfsumme.
@main
struct Lesefortsetzung {
    @MainActor static func main() throws {
        let basis = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        var anzahl = 0
        for karte in Leseprobe.Aufgabe.allCases {
            for tipp in [false, true] {
                for lesen in (karte.anlaut ? [false] : [false, true]) {
                    for wahl in [nil] + karte.wörter.map(Optional.some) {
                        guard karte != .maus || tipp || wahl != nil else { continue }
                        anzahl += 1
                        let store = try Lesespeicher(basis: basis, profileID: "probe-\(anzahl)") {
                            $0.base64EncodedString()
                        }
                        var modell = Leseprobe()
                        while modell.aufgabe != karte { modell.weiter() }
                        if tipp { modell.zeigeTipp() }
                        if lesen { _ = modell.lesetextAnfordern() }
                        if let wahl { modell.wähle(wahl) }
                        #if VORHER
                        try store.speichern(modell, nach: Leseprobe())
                        #else
                        let alt = try store.laden()
                        precondition(alt == modell && alt.gestarteteTöne.isEmpty)
                        precondition(alt.hilfen.contains(.vorlesenAngefordert) == lesen)
                        var neu = alt
                        _ = neu.anfordern(.auswahl)
                        neu.wiedergabestart(.auswahl, karte: karte)
                        if wahl == nil { neu.wähle(karte.wörter[0]) }
                        neu.prüfe()
                        try store.speichern(neu, nach: alt)
                        let gelesen = try store.laden()
                        precondition(gelesen == neu && gelesen.abgabe?.gestarteteTöne == [.auswahl])
                        precondition(gelesen.abgabe?.zugang.contains("Lesetext – angefordert, Start offen") == lesen)
                        #endif
                    }
                }
            }
        }
        precondition(anzahl == 47)
        print("\(anzahl) synthetische Lesestände geprüft.")
    }
}
