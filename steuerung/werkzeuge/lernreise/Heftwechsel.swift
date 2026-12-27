import Foundation
import TaskEngine

// Zwei getrennte Programme und ausschliesslich künstliche Profile.
// Der Test vergleicht auch unbeantwortete Teile der jeweils alten Runde.
enum Abbruch: Error { case schritt, zustand, alteKarten, anzahl }

func abbild(_ heft: Lernreise) throws -> Data {
    var zeilen = [heft.bericht(), heft.kanton.rawValue, String(heft.stufe)]
    for r in heft.pausen {
        zeilen += [String(r.nummer), String(r.index), String(r.wahl ?? -1),
                   String(r.tipp), String(r.ton), String(r.antworten.count)]
        for k in r.karten {
            zeilen += [k.id, k.fach.rawValue, String(k.stufe), k.frage, k.grund,
                       k.tipp, String(k.richtig)] + k.antworten
        }
    }
    return try JSONEncoder().encode(zeilen)
}

func wechsel(_ ordner: URL, _ ort: Reisekanton, _ klasse: Int,
             _ fach: Reisefach, _ start: Lernreise.Aktion) throws {
    let speicher = try Reisespeicher(basis: ordner, profileID: "original") { $0.base64EncodedString() }
    var heft = try speicher.laden()
    let datei = ordner.appendingPathComponent("vergleich.json")
    func schritt(_ aktion: Lernreise.Aktion) throws {
        let zuvor = heft
        guard heft.anwenden(aktion, zeit: 1_750_000_000 + Int64(heft.verlauf.count)) else {
            throw Abbruch.schritt
        }
        try speicher.speichern(heft, nach: zuvor)
    }
    #if VORHER
    guard heft == Lernreise() else { throw Abbruch.zustand }
    if ort != heft.kanton || klasse != heft.stufe { try schritt(.profil(ort, klasse)) }
    for aktion: Lernreise.Aktion in [start, .tipp, .wählen(1), .prüfen, .weiter,
                                     .vorlesen, .wählen(2), .beenden] {
        try schritt(aktion)
    }
    try abbild(heft).write(to: datei, options: .withoutOverwriting)
    #else
    guard try abbild(heft) == Data(contentsOf: datei), heft.verlauf.count == 1,
          heft.pausen.count == 1, heft.kanton == ort, heft.stufe == klasse,
          heft.pausen[0].karte?.fach == fach else { throw Abbruch.alteKarten }
    for aktion: Lernreise.Aktion in [.fortsetzen(1), .prüfen, .weiter, .wählen(0),
                                     .prüfen, .weiter, .beenden,
                                     fach == .mathematik ? .klassenmathe : .fachrunde(fach),
                                     .wählen(0), .prüfen] {
        try schritt(aktion)
    }
    guard heft.verlauf.count == 4, heft.verlauf[1].tonAngefordert,
          heft.verlauf[1].wahl == 2, heft.pausen.isEmpty else { throw Abbruch.zustand }
    #endif
    guard try speicher.laden() == heft else { throw Abbruch.zustand }
}

let basis = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
var anzahl = 0
for ort in Reisekanton.allCases {
    for klasse in 1...6 {
        var probe = Lernreise()
        if ort != probe.kanton || klasse != probe.stufe { probe.anwenden(.profil(ort, klasse)) }
        for fach in probe.fächer {
            var arten: [Lernreise.Aktion] = [.starten(fach)]
            if probe.vertiefungsfächer.contains(fach) { arten += [.vertiefen(fach), .zusatzrunde(fach)] }
            if fach == .mathematik { arten.append(.klassenmathe) }
            for (n, start) in arten.enumerated() {
                let name = "\(ort.rawValue)-\(klasse)-\(fach.rawValue)-\(n)"
                let ordner = basis.appendingPathComponent(name, isDirectory: true)
                #if VORHER
                try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: false)
                #endif
                do { try wechsel(ordner, ort, klasse, fach, start) }
                catch { print("Abbruch bei \(name)"); throw error }
                anzahl += 1
            }
        }
    }
}
guard anzahl == 276 else { throw Abbruch.anzahl }
print("\(anzahl) synthetische Hefte geprüft.")
