import SwiftUI
import TaskEngine

/// Die Auswahl bleibt frei. Der Start läuft über dieselbe Warteschlange wie
/// die normalen Fachrunden, inklusive Speichern, Zeitlimit und Fehlerdialog.
@MainActor
struct LernkompassView: View {
    let heft: Lernreise
    private let starten: (Lernreise.Aktion) -> Void
    private let beispiel: (Lernlektion) -> Void
    @State private var offen = false

    init(heft: Lernreise, starten: @escaping (Lernreise.Aktion) -> Void,
         beispiel: @escaping (Lernlektion) -> Void) {
        self.heft = heft
        self.starten = starten
        self.beispiel = beispiel
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 300)) { zeit in
            let kompass = Lernkompass(heft: heft, jetzt: Int64(zeit.date.timeIntervalSince1970))
            if let ziel = kompass.vorschlag {
                VStack(alignment: .leading, spacing: 12) {
                    Label(kurzesZiel(ziel), systemImage: "location.north.circle.fill")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    Text(ziel.thema?.lektion.titel ?? ziel.fach.titel)
                        .font(.title2.bold()).fixedSize(horizontal: false, vertical: true)
                    Text(grund(ziel)).fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("lernkompass-grund")
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 12) { knöpfe(ziel) }.fixedSize(horizontal: true, vertical: false)
                        VStack(alignment: .leading, spacing: 6) { knöpfe(ziel) }
                    }
                    if !kompass.themen.isEmpty {
                        Divider()
                        fortschritt(kompass)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(.background, in: RoundedRectangle(cornerRadius: 18))
            }
        }
        .onChange(of: heft.stufe) { offen = false }
        .onChange(of: heft.kanton) { offen = false }
    }

    private func kurzesZiel(_ ziel: Lernkompass.Vorschlag) -> String {
        if ziel.grund == .pause { return "Deine offene Runde" }
        return ziel.thema == nil ? "Dein nächster Halt · 3 Karten" : "Dein nächster Halt · 1 Karte"
    }

    private func grund(_ ziel: Lernkompass.Vorschlag) -> String {
        let jung = heft.stufe <= 2
        switch ziel.grund {
        case .pause:
            return jung ? "Hier hast du Pause gemacht." : "Diese Runde ist noch offen. Mach an derselben Stelle weiter."
        case .entdecken:
            return jung ? "Willst du dieses Fach entdecken?" : "Probiere in diesem Fach die Runde mit drei Spielkarten aus. Modulfragen findest du in der Jahresbilanz."
        case .vertiefen:
            return jung ? "Hier warten drei weitere Karten." : "In diesem Fach kannst du die zusätzlichen Karten ausprobieren."
        case .abwechseln:
            return jung ? "Wie wäre es mit einem anderen Fach?" : "Dieses Fach wäre als Abwechslung wieder an der Reihe."
        case .nochEinmal:
            return jung ? "Schau dir das Beispiel an. Versuch es noch einmal." : "Deine letzte Wahl zu diesem Thema hat nicht gepasst. Schau dir den Weg im Beispiel an oder versuche es gleich nochmals."
        case .mitTipp:
            return jung ? "Deine Wahl hat mit Tipp gepasst. Magst du es nochmals versuchen?" : "Bei der letzten passenden Wahl war der Kartentipp offen. Probiere es noch einmal. Der Tipp bleibt erreichbar."
        case .nachAbstand:
            return jung ? "Zeit für eine kleine Wiederholung." : "Nach der Geräteuhr liegt die letzte Antwort eine Weile zurück. Erinnerst du dich noch an den Weg?"
        }
    }

    @ViewBuilder private func knöpfe(_ ziel: Lernkompass.Vorschlag) -> some View {
        Button { starten(ziel.aktion) } label: {
            let titel = ziel.grund == .pause ? "Weiterlernen" : (ziel.thema == nil
                ? "Runde starten" : (ziel.weitereFrage ? "Andere Zahlen" : "Karte wiederholen"))
            Label(titel, systemImage: ziel.fach.symbol)
                .frame(minHeight: 44).multilineTextAlignment(.leading)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityHint(Text(ziel.fach.titel))
        .accessibilityIdentifier("lernkompass-start")
        if let thema = ziel.thema {
            Button { beispiel(thema.lektion) } label: {
                Label("Beispiel öffnen", systemImage: "book.fill").frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("lernkompass-beispiel")
        }
    }

    private func fortschritt(_ kompass: Lernkompass) -> some View {
        DisclosureGroup(isExpanded: $offen) {
            VStack(alignment: .leading, spacing: 12) {
                Text("\(heft.kanton.rawValue) · \(heft.stufe). Klasse · Aktuelle Spielkarten")
                    .font(.subheadline.bold())
                Text(heft.stufe <= 2
                     ? "Hier siehst du deine Antworten. Du kannst jedes Thema öffnen."
                     : "Hier zählen bestätigte Antworten. Die gleiche Frage bleibt auch bei vertauschten Antworten eine Wiederholung. Ein Tipp gilt nur für die jeweilige Karte.")
                    .font(.callout)
                if kompass.zeitUnklar {
                    Label("Ein Teil der Zeiten ist unklar. Dafür planen wir keinen festen Abstand.",
                          systemImage: "clock.badge.questionmark").font(.callout)
                }
                ForEach(heft.fächer, id: \.self) { fach in
                    let themen = kompass.themen.filter { $0.lektion.fach == fach }
                    if !themen.isEmpty {
                        DisclosureGroup {
                            ForEach(themen) { thema in
                                zeile(thema, üben: kompass.vorschlag?.grund != .pause)
                            }
                        } label: {
                            Label(fach.titel, systemImage: fach.symbol)
                                .font(.headline).frame(minHeight: 44)
                        }
                    }
                }
                Text("Die Geräteuhr hilft nur beim Planen. Eine passende Auswahl zeigt noch nicht, wie du zu deiner Antwort gekommen bist.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .padding(.top, 10)
        } label: {
            Label("Meine Themen", systemImage: "map")
                .frame(minHeight: 44).accessibilityIdentifier("lernkompass-stand")
        }
    }

    private func zeile(_ thema: Lernkompass.Thema, üben: Bool) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(thema.lektion.titel).font(.headline)
            Text("Bestätigt \(thema.abgaben) · Davon passend \(thema.passendeWahlen) · Verschiedene Fragen \(thema.verschiedeneFragen)")
                .font(.callout)
            Text(letzteWahl(thema)).font(.callout)
            if thema.fällig {
                Label("Du kannst das Thema wiederholen.", systemImage: "arrow.clockwise")
                    .font(.callout)
            }
            if üben {
                Button { starten(.kompass(thema.letzte.karte.id)) } label: {
                    Label("Eine Karte üben", systemImage: "play.fill").frame(minHeight: 44)
                }
                .accessibilityLabel(Text("Eine Karte üben für " + thema.lektion.titel))
                .accessibilityIdentifier("lernkompass-ueben-" + thema.id)
            }
            Button { beispiel(thema.lektion) } label: {
                Label("Beispiel und eigene Aufgabe", systemImage: "book").frame(minHeight: 44)
            }
            .accessibilityLabel(Text("Beispiel und eigene Aufgabe für " + thema.lektion.titel))
            .accessibilityIdentifier("lernkompass-lesen-" + thema.id)
            Divider()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private func letzteWahl(_ thema: Lernkompass.Thema) -> String {
        var text: String
        switch thema.begegnung {
        case .ersteFrage: text = "Erste Frage."
        case .andereFrage: text = "Andere Frage zum gleichen Thema."
        case .gleicheFrage: text = "Diese Frage kam schon einmal vor."
        }
        text += thema.letzte.passt ? " Die letzte Wahl passte." : " Die letzte Wahl passte noch nicht."
        if thema.letzte.mitTipp { text += " Der Kartentipp war offen." }
        if thema.letzte.tonAngefordert { text += " Vorlesen angefragt." }
        if let sekunden = thema.abstand, sekunden >= 86_400 {
            text += " Mindestens ein Tag Abstand laut Geräteuhr."
        }
        return text
    }
}
