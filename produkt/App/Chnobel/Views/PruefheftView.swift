import SwiftUI
import TaskEngine

/// Das Prüfheft liegt in der Lernreise und teilt deren Schreibsperre, Pausen,
/// Gerätezeit, Abbruch bei Speicherfehlern und das lokale Bildprofil.
@MainActor
struct PrüfheftView: View {
    let heft: Lernreise
    let starten: (Lernreise.Aktion) -> Void
    let lernen: (Lernlektion) -> Void
    let anwenden: (Transferaufgabe) -> Void
    @State private var offen = false
    @State private var fach: Reisefach?

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse").font(.headline)
                    Text("Wähle ein Fach. Du kannst ein Beispiel ausprobieren, mehrere Fragen lösen oder deinen Weg zeigen. Es gibt keine Noten.")
                    ForEach(heft.fächer, id: \.self) { f in
                        Button {
                            fach = fach == f ? nil : f
                        } label: {
                            HStack {
                                Label(f.titel, systemImage: f.symbol).multilineTextAlignment(.leading)
                                Spacer()
                                Image(systemName: fach == f ? "chevron.up" : "chevron.down").accessibilityHidden(true)
                            }
                            .frame(minHeight: 44).padding(.horizontal, 14)
                            .background(f.farbe.opacity(0.13), in: RoundedRectangle(cornerRadius: 12))
                        }
                        .accessibilityValue(fach == f ? "geöffnet" : "geschlossen")
                        .accessibilityIdentifier("pruefheft-" + f.rawValue)
                        if fach == f {
                            if let bilanz = Jahresbilanz(heft: heft, fach: f) {
                                FachbilanzView(bilanz: bilanz, starten: starten, lernen: lernen, anwenden: anwenden)
                            } else {
                                Text("Diese Fragen konnten nicht geladen werden. Du kannst die Lernseiten weiter benutzen.")
                            }
                        }
                    }
                }
                .padding(.top, 10)
            }
        } label: {
            Label("Lernchecks und Jahresbilanz", systemImage: "list.clipboard")
                .font(.headline).frame(minHeight: 44)
                .accessibilityIdentifier("pruefheft-oeffnen")
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
    }
}

@MainActor
private struct FachbilanzView: View {
    let bilanz: Jahresbilanz
    let starten: (Lernreise.Aktion) -> Void
    let lernen: (Lernlektion) -> Void
    let anwenden: (Transferaufgabe) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Jahresbilanz · " + bilanz.pfad.fach.titel)
                .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Hier zählen deine bestätigten Wahlen in diesem Kanton und dieser Klasse. Eine Wahl zeigt nur, was du angeklickt hast.")
            Text("Modultest").font(.headline).accessibilityAddTraits(.isHeader)
            if let pause = bilanz.pause {
                Text("Deine Pause · Frage \(pause.index + 1) von \(pause.karten.count)")
            } else {
                Text("Eine Frage pro Abschnitt. Jeder Tipp gilt nur für die aktuelle Frage.")
                Text("Zuerst · " + bilanz.vorschlag.ziel.titel).font(.headline)
                Text(bilanz.vorschlag.grund)
                if bilanz.vorschlag.schonGezeigt { Text("Zu dieser Frage hast du hier schon einmal eine Wahl bestätigt.") }
            }
            Button {
                starten(bilanz.start)
            } label: {
                Text(bilanz.pause == nil ? "Modultest starten" : "Modultest fortsetzen").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("pruefheft-start-" + bilanz.pfad.fach.rawValue)
            ForEach(bilanz.abschnitte) { stand in
                abschnitt(stand)
            }
            Divider()
            Text("Kapiteltest · Zeig deinen Weg").font(.headline).accessibilityAddTraits(.isHeader)
            Text("Erkläre oder gestalte etwas. Vergleiche selbst. Wenn du möchtest, kannst du am Ende eine eigene Angabe eintragen.")
            ForEach(bilanz.pfad.anwendungen) { aufgabe in
                Button {
                    anwenden(aufgabe)
                } label: {
                    Label(aufgabe.titel, systemImage: "square.and.pencil")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .accessibilityIdentifier("pruefheft-kapitel-" + aufgabe.id)
                if let notiz = bilanz.notizen.last(where: { $0.aufgabe.id == aufgabe.id }) {
                    Text("Deine letzte Angabe · " + notiz.angabe.art.text)
                        .accessibilityIdentifier("pruefheft-notiz-" + aufgabe.id)
                    Text(notiz.angabe.hilfen).font(.callout)
                        .accessibilityIdentifier("pruefheft-hilfen-" + aufgabe.id)
                } else {
                    Text("Noch keine eigene Angabe.").font(.callout)
                }
            }
            Text("Chnobel bewertet diese Arbeit nicht. Erzähl jemandem, wie du vorgegangen bist.")
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
    }

    private func abschnitt(_ stand: Jahresbilanz.Abschnitt) -> some View {
        DisclosureGroup {
            VStack(alignment: .leading, spacing: 12) {
                Text(stand.hinweis)
                if let früher = stand.ausAnderemKanton {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Auch geübt · " + früher.kanton.rawValue).font(.headline)
                        Text(Date(timeIntervalSince1970: TimeInterval(früher.zeit)), style: .date)
                        Text(früher.karte.frage)
                        Text(früher.mitTipp ? "Der Kartentipp war offen." : "Der Kartentipp blieb zu.")
                        Text("Diese frühere Wahl bleibt im anderen Kanton und zählt hier nicht mit.")
                    }.font(.callout)
                }
                if stand.abgaben > 0 {
                    Text("Verschiedene Fragen \(stand.varianten) · Bestätigte Wahlen \(stand.abgaben)")
                    Text("Passende Wahlen mit Kartentipp \(stand.passendMitTipp) · Ohne Kartentipp \(stand.passendOhneKartentipp)")
                }
                Text("Lektionscheck").font(.headline)
                Text("Probiere «Selbst probieren» auf einer Lernseite aus. Halte deinen Weg fest, bevor du vergleichst.")
                ForEach(stand.ziel.lektionen) { lektion in
                    Button {
                        lernen(lektion)
                    } label: {
                        Label(lektion.titel, systemImage: "book").frame(minHeight: 44)
                            .multilineTextAlignment(.leading)
                    }
                    .accessibilityIdentifier("pruefheft-lektion-" + lektion.id)
                }
                if let aktion = bilanz.einzelfrage(stand.id) {
                    Text(stand.grund)
                    Button(stand.schonGezeigt ? "Eine Frage wiederholen" : "Eine Frage ausprobieren") {
                        starten(aktion)
                    }.buttonStyle(.bordered).frame(minHeight: 44)
                    .accessibilityIdentifier("pruefheft-einzeln-" + stand.id)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
        } label: {
            Text(stand.ziel.titel).font(.headline).frame(minHeight: 44)
        }
    }
}

// Diese Erklärung kommt vom Kind. Sie bleibt in der View und verändert weder
// die bestätigte Wahl noch die Empfehlung für den nächsten Modultest.
@MainActor
struct GegenfrageView: View {
    let frage: Modulfrage
    let antwort: Lernreise.Antwort
    let hören: ((String) -> Void)?
    @State private var notiz = Lernnotiz()
    @State private var vergleich = false
    @State private var grund: Anlass?

    private enum Anlass: String, CaseIterable {
        case wahl = "Ich habe mich vertippt."
        case auftrag = "Die Frage war unklar."
        case schritt = "Ich brauche einen kleinen Schritt."
        case zeigen = "Ich möchte es noch einmal zeigen."
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !antwort.passt {
                Text("Was ist passiert?").font(.headline)
                Text("Du darfst wählen oder die kleine Frage direkt probieren. Diese Angabe bleibt hier.")
                ForEach(Anlass.allCases, id: \.self) { wahl in
                    Button {
                        grund = grund == wahl ? nil : wahl
                    } label: {
                        Label(wahl.rawValue, systemImage: grund == wahl ? "checkmark.circle.fill" : "circle")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }
                    .accessibilityAddTraits(grund == wahl ? .isSelected : [])
                }
                if let grund { reaktion(grund) }
            }
            Text(antwort.passt && !antwort.mitTipp ? "Und jetzt ohne Auswahl" : "Eine kleine Frage")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text(frage.anschluss).font(.title3).fixedSize(horizontal: false, vertical: true)
                .accessibilityLabel(Text(antwort.karte.sprechtext(frage.anschluss)))
                .accessibilityIdentifier("modul-anschluss")
            if let hören {
                Button("Kleine Frage hören") { hören(frage.anschluss) }.frame(minHeight: 44)
            }
            Lernentwurf(notiz: $notiz)
            Button(vergleich ? "Vergleich zudecken" : "Meinen Weg vergleichen") {
                vergleich.toggle()
            }
            .frame(minHeight: 44).accessibilityIdentifier("modul-vergleichen")
            if vergleich {
                Text(frage.vergleich).font(.title3)
                    .accessibilityLabel(Text(antwort.karte.sprechtext(frage.vergleich)))
                    .accessibilityIdentifier("modul-vergleich")
                Text("Vergleiche selbst. Deine Erklärung kann auch anders lauten.")
                if let hören {
                    Button("Vergleich hören") { hören(frage.vergleich) }.frame(minHeight: 44)
                }
            }
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
    }

    @ViewBuilder private func reaktion(_ grund: Anlass) -> some View {
        switch grund {
        case .wahl:
            Text("Du hast «" + antwort.karte.antworten[antwort.wahl] + "» angetippt. Zeige, was du meintest. Die erste Wahl bleibt im Heft.")
        case .auftrag:
            Text(antwort.karte.frage).font(.headline)
            Text("Was sollst du herausfinden? Sage es in eigenen Worten. " + antwort.karte.tipp)
        case .schritt:
            Text(antwort.karte.tipp)
            if let hilfe = frage.hilfe {
                Text(hilfe.beispiel).font(.headline)
                if let hören {
                    Button("Beispiel hören") { hören(hilfe.beispiel) }.frame(minHeight: 44)
                }
            }
        case .zeigen:
            Text("Probiere die kleine Frage, bevor du den Vergleich öffnest.")
        }
    }
}
