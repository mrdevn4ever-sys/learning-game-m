import CryptoKit
import SwiftUI
import TaskEngine

private extension Schreibrahmen {
    @MainActor func forschermappe() throws -> Forschermappe {
        try Forschermappe(basis: Profilverwaltung.basis(), profil: profil) {
            Data(SHA256.hash(data: $0)).base64EncodedString()
        }
    }
}

@MainActor
struct Forschertisch<Ton: View>: View {
    let blatt: Stationsjournal.Blatt
    let nurSichern: Bool
    @Binding var ungesichert: Bool
    @Binding var arbeitet: Bool
    @Binding var brauchtKorrektur: Bool
    let senden: (Stationsjournal.Schritt) -> Void
    let hören: (Stationsstimme.Ziel) -> Ton

    @Environment(\.schreibrahmen) private var rahmen
    @Environment(\.scenePhase) private var phase
    @State private var notiz: Forschernotiz?
    @State private var mappe: Forschermappe?
    @State private var stand: Forschermappe.Stand?
    @State private var meldung = ""
    @State private var ersetzen = false
    @State private var bereit = false
    @FocusState private var schreibt: Int?
    @AccessibilityFocusState private var spur: Bool

    private var s: Lernstation { blatt.station }
    private var entwurf: Forschernotiz { notiz ?? Forschernotiz(blatt) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if nurSichern {
                Label("Schritt nicht bestätigt", systemImage: "exclamationmark.triangle")
                    .font(.headline).accessibilityIdentifier("nmg-schritt-ungewiss")
                if ungesichert { Text("Deine Notiz ist noch hier. Prüfe sie vor dem Sichern.") }
                Text("Schliesse danach die Stationen und lade die Lernreise erneut.")
                if entwurf.gehört(zu: blatt) {
                    forschungsentwurf
                    sichern
                }
            } else if !blatt.prüft {
                Text(s.ziel).font(.headline)
                if let vorher = s.vorwissen {
                    Label("Das hilft dir", systemImage: "backpack").font(.headline)
                    Text(vorher)
                }
                Text(s.wissen).padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.teal.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                hören(.auftrag)
                Text("1 · Zuerst vermuten").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                Text(s.impuls ?? "").font(.title3).accessibilityIdentifier("nmg-start")
                hören(.vorlage)
                if !bereit { ProgressView("Forscherheft prüfen …") }
                else if let start = blatt.ersteIdee { beobachten(start) }
                else { vermuten }
            } else if ungesichert {
                Text("Deine Notiz ist noch offen. Du kannst sie auch hier sichern.").font(.headline)
                sichern
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .disabled(arbeitet)
        .task { if !bereit { await laden(erstmals: true) } }
        .onChange(of: blatt.ersteIdee) { spur = blatt.ersteIdee != nil }
        .alert("Bisheriges Blatt zu dieser Station ersetzen?", isPresented: $ersetzen) {
            Button("Ersetzen", role: .destructive) { speichern() }
            Button("Behalten", role: .cancel) {}
        } message: {
            Text("Pro Station und Kanton bleibt ein Blatt im Forscherheft. Die bisherige Notiz wird ersetzt.")
        }
    }

    @ViewBuilder private var forschungsentwurf: some View {
        // Eine schon aufgedeckte Vermutung bleibt auch nach einem
        // Schreibfehler gesperrt. Noch offene Felder lassen sich kürzen.
        ForEach([Forschernotiz.Feld.vermutung, .beobachtung, .erklärung], id: \.rawValue) { teil in
            if !blatt.prüft && (teil == .vermutung) == (blatt.ersteIdee == nil) {
                feld(teil)
            } else if !entwurf[teil].isEmpty {
                Text(teil.titel).font(.headline)
                Text(entwurf[teil]).privacySensitive()
            }
        }
    }

    @ViewBuilder private var vermuten: some View {
        Text("Was denkst du? Schreibe eine Idee oder sage sie laut. Nach dem Aufdecken bleibt die erste Idee so stehen.").font(.callout)
        feld(.vermutung)
        sichern
        if entwurf.hatIdee {
            Button("Meine Idee steht · Spur öffnen") { öffnen(.notiz) }
                .buttonStyle(.borderedProminent).disabled(entwurf.brauchtKorrektur)
                .accessibilityIdentifier("nmg-aufdecken")
        } else {
            Button("Ich habe eine Idee im Kopf · Spur öffnen") { öffnen(.ohneText) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("nmg-kopf")
            Button("Ohne Vermutung weiter") { öffnen(.ausgelassen) }.accessibilityIdentifier("nmg-auslassen")
        }
    }

    private func öffnen(_ wert: Forscherstart) {
        guard !entwurf.brauchtKorrektur else { return }
        schreibt = nil
        senden(.aufdecken(wert))
    }

    @ViewBuilder private func beobachten(_ start: Forscherstart) -> some View {
        if entwurf.hatIdee {
            Text("Meine Vermutung").font(.headline)
            Text(entwurf.vermutung).accessibilityIdentifier("nmg-erste-idee")
        } else if start == .notiz {
            Text("Beim Aufdecken war eine Notiz da. Ihr Text ist hier nicht mehr verfügbar.")
        } else { Text(start.bericht).font(.callout) }
        VStack(alignment: .leading, spacing: 10) {
            Label("2 · Die neue Spur", systemImage: "eye").font(.title2.bold())
                .accessibilityAddTraits(.isHeader).accessibilityFocused($spur)
            Text(s.befund ?? "").font(.title3).accessibilityIdentifier("nmg-befund")
            Text(s.auftrag).accessibilityIdentifier("station-auftrag")
            hören(.befund)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 14)).id("nmg-spur")
        feld(.beobachtung)
        Text("3 · Erklären").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        if let entscheid = blatt.vergleich {
            Text(entscheid.titel).font(.headline).accessibilityIdentifier("nmg-entscheidung")
            Text(entscheid.frage)
        } else if start != .ausgelassen {
            Text("Was denkst du jetzt? Deine Wahl steht im Reisebuch. Du darfst die Wahl auch weglassen.")
            ForEach(Forschervergleich.allCases, id: \.self) { v in
                Button(v.titel) { schreibt = nil; senden(.einschätzen(v)) }
                    .accessibilityIdentifier("nmg-vergleich-" + v.rawValue)
            }
        } else {
            Text("Was erklärt die neue Spur? Was möchtest du noch herausfinden?")
        }
        feld(.erklärung)
        if let frage = entwurf.denkfrage {
            Text(frage).font(.callout).accessibilityIdentifier("nmg-denkfrage")
        }
        Text("Vergleiche deine Erklärung mit der Spur. Chnobel kann deine Gedanken nicht beurteilen.").font(.callout)
        sichern
    }

    private func feld(_ feld: Forschernotiz.Feld) -> some View {
        let bindung = Binding<String>(
            get: { entwurf[feld] },
            set: { wert in
                var neu = entwurf
                guard neu.notieren(feld, wert, bei: blatt) else {
                    meldung = "Kürze den Text. Jedes Feld hat Platz für höchstens 400 Zeichen."
                    return
                }
                notiz = neu
                brauchtKorrektur = neu.brauchtKorrektur
                let gespeichert = stand?.eintrag(blatt.id)
                let passend = gespeichert.flatMap { $0.gehört(zu: blatt) ? $0 : nil }
                ungesichert = neu != (passend ?? Forschernotiz(blatt))
                meldung = ""
            }
        )
        return VStack(alignment: .leading, spacing: 6) {
            Text(feld.titel).font(.headline)
            TextField(feld.titel, text: bindung, axis: .vertical)
                .lineLimit(2...8).focused($schreibt, equals: feld.rawValue)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .textFieldStyle(.roundedBorder).privacySensitive().accessibilityLabel(feld.titel)
                .accessibilityIdentifier("nmg-text-\(feld.rawValue)")
            Text("\(entwurf[feld].count) von 400 Zeichen").font(.caption)
        }
    }

    @ViewBuilder private var sichern: some View {
        Text("Speichere nur Gedanken zur Aufgabe. Wer dein Bildprofil öffnet, kann die Texte lesen. Im Bericht stehen keine Notiztexte.").font(.callout)
        if let hinweis = entwurf.hinweis, ungesichert {
            Text(hinweis).accessibilityIdentifier("nmg-hinweis")
            if entwurf.brauchtKorrektur {
                Text("Ändere die Stelle oder leere das Feld. Dann kannst du weitergehen.")
                    .accessibilityIdentifier("nmg-korrigieren")
            }
        }
        if stand == nil {
            Button("Speicherstand neu prüfen") { Task { await laden(erstmals: false) } }
        } else if stand?.beschädigt == true {
            Text("Das Forscherheft lässt sich nicht lesen. Dein Text bleibt hier offen. Das Heft kann über die Stationsliste gelöscht werden.")
        } else {
            Button {
                schreibt = nil
                if stand?.eintrag(blatt.id) != nil { ersetzen = true } else { speichern() }
            } label: {
                Label("Im Forscherheft sichern", systemImage: "book.closed")
            }.disabled(!ungesichert || entwurf.hinweis != nil).accessibilityIdentifier("nmg-speichern")
        }
        if !meldung.isEmpty { Text(meldung).font(.callout.bold()).accessibilityIdentifier("nmg-status") }
    }

    private func laden(erstmals: Bool) async {
        arbeitet = true
        defer { bereit = true; arbeitet = false }
        do {
            guard let rahmen else { throw Hausablage.Fehler.profil }
            let ort = try rahmen.forschermappe()
            let neu = try await Reiseablage.gemeinsam.forscherheft(ort)
            stand = neu
            mappe = ort
            if erstmals, let alt = neu.eintrag(blatt.id), alt.gehört(zu: blatt) {
                notiz = alt
            }
            meldung = ""
        } catch {
            meldung = "Das Forscherheft ist gerade nicht erreichbar. Du kannst ohne Speichern weiterarbeiten."
        }
    }

    private func speichern() {
        guard phase == .active, let stand, let mappe, !arbeitet, entwurf.gehört(zu: blatt),
              entwurf.hinweis == nil else { return }
        let neu = entwurf
        arbeitet = true
        Task {
            defer { arbeitet = false }
            do {
                self.stand = try await Reiseablage.gemeinsam.forscherheft(mappe, notiz: neu, nach: stand)
                ungesichert = false
                meldung = "Dein Blatt ist gesichert."
            } catch {
                self.stand = nil
                meldung = "Speichern nicht bestätigt. Prüfe den Speicherstand. Dein Entwurf bleibt hier offen."
            }
        }
    }
}

@MainActor
struct Forscherarchiv: View {
    @Environment(\.schreibrahmen) private var rahmen
    @Environment(\.scenePhase) private var phase
    @State private var mappe: Forschermappe?
    @State private var stand: Forschermappe.Stand?
    @State private var arbeitet = false
    @State private var meldung = ""
    @State private var rückfrage = false
    @State private var entfernen: Stationsjournal.Kennung?
    @State private var geöffnet: Set<Stationsjournal.Kennung> = []

    var body: some View {
        List {
            Section {
                Text("Hier liegen deine selbst gesicherten Blätter aus allen Klassen und beiden Kantonen in diesem Bildprofil. Die Texte bleiben auf diesem Gerät.")
                if !meldung.isEmpty { Text(meldung).accessibilityIdentifier("nmg-archiv-status") }
                if arbeitet { ProgressView("Forscherheft prüfen …") }
                if stand == nil { Button("Heft neu laden") { Task { await laden() } } }
            }
            if let stand {
                if stand.beschädigt {
                    Text("Das Forscherheft ist beschädigt. Beim Löschen gehen alle gespeicherten Forschungsnotizen dieses Bildprofils verloren.")
                    Button("Beschädigtes Forscherheft löschen", role: .destructive) { fragen(nil) }
                } else if stand.blätter.isEmpty {
                    Text("Noch kein Blatt gesichert.").accessibilityIdentifier("nmg-leer")
                } else {
                    ForEach(stand.blätter) { b in
                        if let s = Lernstation.finden(b.id.code) {
                            Section {
                                archivknopf(b, s)
                                if geöffnet.contains(b.id) {
                                    Text(s.impuls ?? "").font(.headline)
                                    if b.hatIdee {
                                        Text("Meine Vermutung").font(.headline).accessibilityAddTraits(.isHeader)
                                        Text(b.vermutung).accessibilityIdentifier("nmg-idee-" + s.code)
                                    }
                                    if !b.beobachtung.isEmpty || !b.erklärung.isEmpty { Text(s.befund ?? "").font(.headline) }
                                    if !b.beobachtung.isEmpty {
                                        Text("Was ich beobachte").font(.headline).accessibilityAddTraits(.isHeader)
                                        Text(b.beobachtung).accessibilityIdentifier("nmg-beobachtung-" + s.code)
                                    }
                                    if !b.erklärung.isEmpty {
                                        Text("Meine Erklärung").font(.headline).accessibilityAddTraits(.isHeader)
                                        Text(b.erklärung).accessibilityIdentifier("nmg-erklaert-" + s.code)
                                    }
                                    Button("Dieses Blatt löschen", role: .destructive) { fragen(b.id) }
                                        .accessibilityIdentifier("nmg-entfernen-" + s.code)
                                }
                            } header: {
                                Text("\(b.id.kanton.rawValue) · \(b.klasse). Klasse · Versuch \(b.id.nummer)")
                            }
                        }
                    }
                }
            }
        }.navigationTitle("Mein Forscherheft").navigationBarTitleDisplayMode(.inline)
        .privacySensitive().disabled(arbeitet)
        .task { await laden() }
        .alert(entfernen == nil ? "Beschädigtes Forscherheft löschen?" : "Dieses Blatt dauerhaft löschen?", isPresented: $rückfrage) {
            Button("Löschen", role: .destructive) { löschen() }
            Button("Abbrechen", role: .cancel) {}
        }
    }

    private func archivknopf(_ b: Forschernotiz, _ s: Lernstation) -> some View {
        let offen = geöffnet.contains(b.id)
        return Button {
            if offen { _ = geöffnet.remove(b.id) } else { _ = geöffnet.insert(b.id) }
        } label: {
            HStack {
                Text(s.titel).font(.headline).multilineTextAlignment(.leading)
                Spacer(minLength: 8)
                Image(systemName: offen ? "chevron.up" : "chevron.down").accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(s.titel + " · " + b.id.kanton.rawValue))
        .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
        .accessibilityHint(Text(offen ? "Notiz schliessen" : "Notiz lesen"))
        .accessibilityIdentifier("nmg-archiv-" + s.code)
    }

    private func fragen(_ id: Stationsjournal.Kennung?) {
        entfernen = id
        rückfrage = true
    }

    private func laden() async {
        arbeitet = true
        defer { arbeitet = false }
        do {
            guard let rahmen else { throw Hausablage.Fehler.profil }
            let ort = try rahmen.forschermappe()
            stand = try await Reiseablage.gemeinsam.forscherheft(ort)
            geöffnet.removeAll()
            mappe = ort
            meldung = ""
        } catch {
            stand = nil
            meldung = "Das Heft ist gerade nicht erreichbar."
        }
    }

    private func löschen() {
        guard !arbeitet, phase == .active, let stand, let mappe else { return }
        arbeitet = true
        let id = entfernen
        Task {
            defer { arbeitet = false }
            do {
                self.stand = try await Reiseablage.gemeinsam.forscherheft(mappe, notiz: nil, entfernen: id, nach: stand)
                if let id { _ = geöffnet.remove(id) } else { geöffnet.removeAll() }
                meldung = "Löschen bestätigt."
            } catch {
                self.stand = nil
                meldung = "Löschen nicht bestätigt. Lade das Heft neu."
            }
        }
    }
}
