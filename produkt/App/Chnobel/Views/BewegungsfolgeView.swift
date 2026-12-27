import SwiftUI
import TaskEngine

@MainActor
struct BewegungsfolgeView<Ton: View>: View {
    let plan: Bewegungsfolge
    let senden: (Bewegungsfolge.Schritt) -> Void
    let hören: (Stationsstimme.Ziel) -> Ton
    @AccessibilityFocusState private var ergebnis: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Mein Plan").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Ordne die drei Karten. Wähle zuerst, was am Anfang passiert.")
            reihe
            if !plan.gelegt.isEmpty { hören(.plan) }
            if !plan.fertig { auswahl }
            if let text = plan.rückmeldung {
                Text(text).font(.headline).padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(.blue.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                    .accessibilityIdentifier("plan-ergebnis")
                    .accessibilityFocused($ergebnis)
                if !plan.ausgelassen && plan.letzter?.passt == false {
                    Button("Plan überarbeiten") { senden(.verbessern) }
                        .accessibilityIdentifier("plan-verbessern")
                }
            }
            if let erster = plan.erster, plan.anzahl > 1 || plan.bearbeitet {
                DisclosureGroup("Mein erster Vergleich") {
                    Text(erster.zusammenfassung).accessibilityIdentifier("plan-erster")
                }.accessibilityIdentifier("plan-verlauf")
            }
            eigeneAngabe
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onChange(of: plan.anzahl) { ergebnis = true }
    }

    private var reihe: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(0..<3, id: \.self) { i in
                let gewählt = plan.entwurf.indices.contains(i)
                HStack(alignment: .firstTextBaseline) {
                    Text(String(i + 1)).font(.headline.monospacedDigit())
                        .padding(9).background(.blue.opacity(0.15), in: Circle())
                    Text(gewählt ? plan.entwurf[i] : "Noch frei")
                        .fixedSize(horizontal: false, vertical: true)
                        .foregroundStyle(gewählt ? Color.primary : Color.secondary)
                }
                .frame(minHeight: 44).accessibilityElement(children: .combine)
                .accessibilityIdentifier("plan-platz-" + String(i))
            }
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private var auswahl: some View {
        if plan.gelegt.count < 3 {
            Text("Karte für Platz \(plan.gelegt.count + 1)").font(.headline)
            ForEach(plan.angebot.indices, id: \.self) { i in
                let markiert = plan.gelegt.contains(i)
                Button { senden(.legen(i)) } label: {
                    Label(plan.angebot[i], systemImage: markiert ? "checkmark.circle.fill" : "plus.circle")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }.disabled(markiert).accessibilityIdentifier("plan-karte-" + String(i))
                hören(.karte(i))
            }
        } else {
            Button("Reihenfolge prüfen") { senden(.prüfen) }
                .buttonStyle(.borderedProminent).accessibilityIdentifier("plan-pruefen")
        }
        if !plan.gelegt.isEmpty {
            Button("Letzte Karte zurücknehmen") { senden(.zurück) }
                .accessibilityIdentifier("plan-zurueck")
            Button("Nochmals ordnen") { senden(.leeren) }
                .accessibilityIdentifier("plan-leeren")
        }
        Button("Planvergleich auslassen") { senden(.auslassen) }
            .accessibilityIdentifier("plan-auslassen")
    }

    private var eigeneAngabe: some View {
        DisclosureGroup("Meine Angabe · freiwillig") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Nur wenn du möchtest, kannst du etwas zum Unterricht sagen. Du musst hier nichts vormachen. Chnobel sieht deine Bewegung nicht und braucht keine Kamera. Das Heft merkt sich auch Änderungen. Nur die letzte Wahl steht im Bericht.")
                ForEach(Bewegungsfolge.Angabe.allCases, id: \.self) { a in
                    Button { senden(.angeben(a)) } label: {
                        Label(a.text, systemImage: plan.angabe == a ? "checkmark.circle.fill" : "circle")
                            .frame(minHeight: 44).multilineTextAlignment(.leading)
                    }
                    .disabled(plan.angabe == a)
                    .accessibilityAddTraits(plan.angabe == a ? .isSelected : [])
                    .accessibilityIdentifier("plan-angabe-" + a.rawValue)
                }
                if plan.angabe != nil {
                    Button("Im Bericht keine Angabe zeigen") { senden(.angeben(nil)) }
                        .accessibilityIdentifier("plan-ohne-angabe")
                }
            }
        }.accessibilityIdentifier("plan-selbstauskunft")
    }
}
