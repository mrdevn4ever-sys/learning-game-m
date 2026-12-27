import Foundation
import TaskEngine

/// Ein Datensatz je Stufe und Profil, ausschliesslich aus den App-Registern.
/// Identische Stufen in beiden Zyklen bleiben in derselben Zeile.
struct Zeile {
    let code: String
    let spalten: [String]
}

func schreiben(_ k: Reisekanton, _ verzeichnis: URL) throws {
    let ort = k == .luzern ? "LU" : "BE"
    guard let r = Werkstattregister(k) else { fatalError("Register fehlt") }
    var zeilen = [Zeile]()
    for z in r.plan.zeilen {
        for stufe in z.stufen {
            let code = z.verweis(stufe)
            var zyklen = [String]()
            if z.stufen1.contains(stufe) { zyklen.append("1") }
            if z.stufen2.contains(stufe) { zyklen.append("2") }
            let register = r.plan.kennungen(code)
            let vorschläge = r.plan.vorschläge(code).map(\.id)
            let werk = r.werkstätten(code).map(\.id)
            let kapitel = r.anwendungen(code).map(\.id)
            let labor = r.labor(code).map { [$0.id] } ?? []
            let station = r.zuordnung(code)
            let direkt = register + werk + kapitel + labor + (station.map { [$0.id] } ?? [])
            let status = !direkt.isEmpty ? "Teilbezug" : !vorschläge.isEmpty ? "Nur Vorschlag" : "Offen"
            precondition((status == "Offen") == r.ohneZuordnung(code), code)
            let felder = [ort, code, zyklen.joined(separator: "+"), z.thema, status, z.ausgabe,
                          z.url, z.seiten.map(String.init).joined(separator: " ")]
            let belege = [register, vorschläge, werk, kapitel, labor].map { $0.sorted().joined(separator: " ") }
            let detail = [station?.id ?? "", station.map { String($0.klasse) } ?? "", station?.titel ?? ""]
            zeilen.append(Zeile(code: code, spalten: felder + belege + detail))
        }
    }
    precondition(zeilen.count == 1281 && Set(zeilen.map(\.code)).count == zeilen.count)
    let kopf = ["Kanton", "Stufencode", "Zyklen", "Aufbau", "Zuordnung", "Ausgabe", "Quelle", "PDF-Blatt",
                "Grundregister", "Vorschlag", "Werkstatt", "Kapitel", "Medienlabor", "Station", "Stationsklasse", "Stationstitel"]
    let daten = [kopf] + zeilen.sorted { $0.code < $1.code }.map(\.spalten)
    for z in daten {
        precondition(z.count == kopf.count)
        for spalte in z {
            precondition(!spalte.contains("\t") && !spalte.contains("\n") && !spalte.contains("\r"))
            if let erstes = spalte.first { precondition(!"=+-@".contains(erstes), spalte) }
        }
    }
    let text = daten.map { $0.joined(separator: "\t") }.joined(separator: "\n") + "\n"
    let ziel = verzeichnis.appendingPathComponent("stufen-" + ort + ".tsv")
    try Data(text.utf8).write(to: ziel, options: .atomic)
}

precondition(CommandLine.arguments.count == 2)
let ziel = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
for k in Reisekanton.allCases { try schreiben(k, ziel) }
