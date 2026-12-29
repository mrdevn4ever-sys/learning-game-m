import SwiftUI
import TaskEngine

/// Das Suchergebnis enthält ausschliesslich Katalogtexte. Eine neue Suche
/// erhält im Suchblatt eine eigene Identität, auch bei gleicher Korrektur.
@MainActor
struct BildfundView: View {
    enum Seite: Equatable { case vorschlag, wörter, raten(Reisefach), vergleichen(Reisefach) }
    let fund: Bildfund
    @Binding var seite: Seite
    let bestätigen: () -> Void

    var body: some View {
        Section("Bilderwörterbuch") {
            Bildfundkarte(fund: fund, seite: $seite, bestätigen: bestätigen)
                .id([fund.bild.id, fund.stichwort, fund.istVorschlag ? "fragen" : "zeigen",
                     fund.ziel?.rawValue ?? ""] + fund.sprachen.map(\.rawValue))
        }
    }
}

@MainActor
private struct Bildfundkarte: View {
    let fund: Bildfund
    @Binding var seite: BildfundView.Seite
    let bestätigen: () -> Void
    private enum Stelle: Hashable { case merkmal, frage, wort(Reisefach) }

    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: Stelle?
    @State private var ton = Vorleseauftrag()
    @State private var stimmen = [Reisefach: String]()
    @State private var bereit = false
    @State private var zuletzt: String?
    @State private var tonFehlt = false

    private var sichtbar: Bool { seite != .vorschlag }
    private var bild: Bildwort { fund.bild }
    private var sprachen: [Reisefach] {
        guard let ziel = fund.ziel, fund.sprachen.contains(ziel) else { return fund.sprachen }
        return [ziel] + fund.sprachen.filter { $0 != ziel }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if sichtbar {
                inhalt
            } else {
                Text("Meinst du dieses Wort?").font(.headline)
                Button {
                    guard phase == .active, !sichtbar else { return }
                    bestätigen()
                } label: {
                    Text(fund.stichwort).font(.title3.bold()).frame(minHeight: 44)
                }
                .accessibilityHint("Öffnet die Bildkarte.")
                .accessibilityIdentifier("bildfund-vorschlag")
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
        .buttonStyle(.bordered)
        .disabled(phase != .active)
        .multilineTextAlignment(.leading)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .task(id: sichtbar) {
            guard sichtbar else { return }
            for fach in sprachen {
                let id = await ton.stimme(für: fach.sprachstimmen)
                guard !Task.isCancelled else { return }
                stimmen[fach] = id
            }
            bereit = true
        }
        .onChange(of: seite) {
            switch seite {
            case .vorschlag: fokus = nil
            case .wörter: fokus = .merkmal
            case .raten: fokus = .frage
            case .vergleichen(let fach): fokus = .wort(fach)
            }
        }
        .onChange(of: phase) { if phase != .active { stoppen() } }
        .onDisappear { stoppen() }
    }

    @ViewBuilder private var inhalt: some View {
        Bildmotiv(id: bild.id, seite: 192).frame(maxWidth: .infinity)
        Text(bild.merkmal).font(.title3)
            .accessibilityFocused($fokus, equals: .merkmal)
            .accessibilityIdentifier("bildfund-merkmal")
        switch seite {
        case .vorschlag: EmptyView()
        case .wörter:
            ForEach(sprachen, id: \.self) { fach in
                Divider()
                wortkarte(fach)
                üben(fach, titel: "Auf " + fach.titel + " üben")
            }
            Text(fund.quelle).font(.footnote).foregroundStyle(.secondary)
                .accessibilityIdentifier("bildfund-quelle")
        case .raten(let fach):
            Text("Wie heisst das auf " + fach.titel + "?").font(.headline)
                .accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: .frage)
            Text("Sag das Wort oder denke es dir. Decke es auf und vergleiche selbst. Es gibt keine Punkte.")
            Button {
                wechseln(.vergleichen(fach))
            } label: {
                Label("Wort aufdecken", systemImage: "eye").frame(minHeight: 44)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("bildfund-aufdecken")
            zurück
        case .vergleichen(let fach):
            wortkarte(fach)
            üben(fach, titel: "Noch einmal probieren")
            zurück
        }
    }

    private func üben(_ fach: Reisefach, titel: String) -> some View {
        Button {
            wechseln(.raten(fach))
        } label: {
            Label(titel, systemImage: "eye.slash").frame(minHeight: 44)
        }
        .accessibilityHint("Deckt die Wörter und Sätze zu.")
        .accessibilityIdentifier("bildfund-ueben-" + fach.rawValue)
    }

    private var zurück: some View {
        Button("Zurück zur Bildkarte") { wechseln(.wörter) }
            .frame(minHeight: 44)
            .accessibilityIdentifier("bildfund-zurueck")
    }

    private func wechseln(_ neu: BildfundView.Seite) {
        stoppen()
        seite = neu
    }

    private func wortkarte(_ fach: Reisefach) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(fach.titel).font(.subheadline.bold()).accessibilityAddTraits(.isHeader)
            Text(bild.name(fach)).font(.title2.bold())
                .environment(\.locale, fach.sprachort)
                .accessibilityFocused($fokus, equals: .wort(fach))
                .accessibilityIdentifier("bildfund-name-" + fach.rawValue)
            if fach == .deutsch && !bild.mehrzahl.isEmpty {
                Text("Mehrzahl · " + bild.mehrzahl).accessibilityIdentifier("bildfund-mehrzahl")
            }
            hören(bild.name(fach), fach, wort: true)
            Text(bild.beispiel(fach)).font(.title3).lineSpacing(3)
                .environment(\.locale, fach.sprachort)
                .accessibilityIdentifier("bildfund-satz-" + fach.rawValue)
            hören(bild.beispiel(fach), fach, wort: false)
            if bereit && stimmen[fach] == nil {
                Label("Für " + fach.titel + " ist keine Stimme verfügbar. Du kannst das Wort auch lesen.",
                      systemImage: "speaker.slash").font(.callout)
            }
        }
    }

    @ViewBuilder private func hören(_ text: String, _ fach: Reisefach, wort: Bool) -> some View {
        if let stimme = stimmen[fach] {
            let taste = (wort ? "wort-" : "satz-") + fach.rawValue
            let titel = wort ? "Wort hören" : "Satz hören"
            Button {
                guard phase == .active else { return }
                zuletzt = taste
                tonFehlt = false
                ton.sprich(text, stimmenID: stimme) { tonFehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
            }
            .accessibilityLabel(Text(titel + " · " + fach.titel))
            .accessibilityIdentifier("bildfund-ton-" + taste)
            if zuletzt == taste {
                if tonFehlt {
                    Tonhinweis()
                } else {
                    Button {
                        stoppen()
                    } label: {
                        Label("Ton stoppen", systemImage: "stop.circle").frame(minHeight: 44)
                    }.accessibilityIdentifier("bildfund-ton-stopp")
                }
            }
        }
    }

    private func stoppen() {
        guard zuletzt != nil else { return }
        ton.stoppe()
        zuletzt = nil
        tonFehlt = false
    }
}

/// Nur im zeitlich begrenzten Reisebuch. Die Liste ist bei allen Kindern
/// gleich und hängt weder vom Suchtext noch von den gespielten Runden ab.
@MainActor
struct BildquellenView: View {
    var body: some View {
        DisclosureGroup("Bilderwörterbuch · \(Bildwort.alle.count) Einträge") {
            Text("Chnobel · Bildwörter 1 · 28. Dezember 2026").font(.headline)
            Text("Die Zeichnungen, Wortformen, Merkmale und Beispielsätze stammen aus dem Projekt. Eine unabhängige sprachliche und fachliche Prüfung steht aus.")
            Text("Hier stehen alle Karten. Bei einer Rückmeldung genügt die Kennung. Lass Namen und persönliche Angaben weg.")
            ForEach(Bildwort.gruppen.indices, id: \.self) { gruppe in
                DisclosureGroup(Bildwort.gruppen[gruppe]) {
                    ForEach(Bildwort.alle.filter { $0.gruppe == gruppe }) { bild in
                        eintrag(bild)
                    }
                }
            }
        }
        .accessibilityIdentifier("bildwort-quellen")
    }

    private func eintrag(_ bild: Bildwort) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 8) {
                Text("Kennung · bildwort-" + bild.id + "-v1")
                    .font(.footnote.monospaced()).accessibilityIdentifier("bildwort-kennung-" + bild.id)
                Bildmotiv(id: bild.id, seite: 144)
                Text(bild.merkmal)
                ForEach([Reisefach.deutsch, .englisch, .franzoesisch], id: \.self) { fach in
                    Text(fach.titel).font(.headline)
                    Text(bild.name(fach)).environment(\.locale, fach.sprachort)
                    if fach == .deutsch && !bild.mehrzahl.isEmpty {
                        Text("Mehrzahl · " + bild.mehrzahl)
                    }
                    Text(bild.beispiel(fach)).environment(\.locale, fach.sprachort)
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(bild.wort).frame(minHeight: 44)
        }
    }
}
