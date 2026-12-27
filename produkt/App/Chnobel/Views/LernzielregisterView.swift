import SwiftUI
import TaskEngine

/// Nur im geöffneten Reisebuch. Eine statische Quellenangabe ist kein Link.
/// Das Register braucht weder Verlauf noch persönliche Profildaten.
@MainActor
struct LernzielregisterView: View {
    let kanton: Reisekanton
    let stufe: Int
    @State private var offen = false

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 14) {
                    Text("Chnobel · Stand 27. Dezember 2026").font(.subheadline.bold())
                    Text("Die Klassenwahl ist eine Empfehlung der Redaktion. Die Lehrplanangaben zeigen, welche Teilhandlungen hier vorkommen. Die fachliche Prüfung ist offen.")
                    Text("Die Texte und Beispiele stammen von Chnobel. Die Quellen belegen die Einordnung im Lehrplan. Eine passende Antwort allein belegt keine Kompetenzstufe.")
                    PrimarstufenView(kanton: kanton)
                    ForEach(kanton.fächer(stufe: stufe), id: \.self) { fach in
                        Registerfach(kanton: kanton, stufe: stufe, fach: fach)
                    }
                }
                .padding(.vertical, 8)
            }
        } label: {
            Label("Lernziele und Quellen · \(kanton.rawValue) · \(stufe). Klasse", systemImage: "books.vertical")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("reisebuch-lernziele")
    }
}

@MainActor
private struct Registerfach: View {
    let kanton: Reisekanton
    let stufe: Int
    let fach: Reisefach
    @State private var offen = false
    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                let seiten = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton)
                ForEach(seiten) { seite in
                    Registerzeile(titel: seite.titel, id: seite.id, kanton: kanton)
                }
                if fach == .mathematik {
                    ForEach(Array(Matheatelier.serien(stufe).enumerated()), id: \.offset) { i, reihe in
                        if let erste = reihe.first {
                            Registerzeile(titel: "Atelier · " + erste.titel,
                                          id: "atelier-\(stufe)-\(i)", kanton: kanton)
                        }
                    }
                }
                if fach == .bne {
                    ForEach(Transferaufgabe.angebote(fach, stufe: stufe)) { a in
                        Registerzeile(titel: "Anwendung · " + a.titel, id: a.id, kanton: kanton)
                    }
                }
            }
        } label: {
            Label(fach.titel, systemImage: fach.symbol).frame(minHeight: 44)
        }
        .accessibilityIdentifier("reisebuch-ziel-" + fach.rawValue)
    }
}

private struct Registerzeile: View {
    let titel: String
    let id: String
    let kanton: Reisekanton

    var body: some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 10) {
                if let bezug = Lehrplanbezug.für(id, kanton: kanton) {
                    Text("Das wird geübt").font(.headline)
                    Text(bezug.ziel)
                    Text("Das bleibt offen").font(.headline)
                    Text(bezug.grenze)
                    if let code = bezug.code {
                        Text("Lehrplan 21 · Teilbezug · " + code).font(.subheadline.bold())
                    } else {
                        Text("Thematischer oder überfachlicher Bezug ohne Kompetenzstufe.")
                    }
                    ForEach(bezug.quellen, id: \.self) { quelle in
                        Text("Ausgabe \(quelle.ausgabe) · Abgerufen \(quelle.abruf)").font(.footnote)
                        Text(verbatim: quelle.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text("Für diese Seite ist hier kein geprüfter Verweis verfügbar.")
                }
                Text(verbatim: id).font(.caption).foregroundStyle(.secondary)
            }
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(titel).frame(minHeight: 44)
        }
        .accessibilityIdentifier("reisebuch-ziel-" + id)
    }
}
