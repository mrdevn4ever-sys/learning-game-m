import SwiftUI
import TaskEngine

private struct Faltlinie: Shape {
    let schnitt: Faltprobe.Schnitt
    func path(in rect: CGRect) -> Path {
        let teile: Int
        switch schnitt {
        case .dach, .rinne: teile = 2
        case .doppel: teile = 4
        case .zickzack: teile = 6
        }
        var p = Path()
        for i in 0...teile {
            let oben = i.isMultiple(of: 2) == (schnitt == .rinne)
            let z = CGPoint(x: rect.minX + rect.width * CGFloat(i) / CGFloat(teile),
                            y: oben ? rect.minY : rect.maxY)
            if i == 0 { p.move(to: z) } else { p.addLine(to: z) }
        }
        return p
    }
}

@MainActor
struct FaltprobeView: View {
    let probe: Faltprobe
    let rückblick: Bool
    let senden: (Faltprobe.Zug) -> Void
    @State private var form = Faltprobe.Schnitt.dach
    @State private var papier = Faltprobe.Papier.schreiben
    @State private var karten = 1
    @State private var abstand = 8
    @State private var grund: Faltprobe.Grund?

    private var plan: Faltprobe.Plan { .init(form, papier, karten: karten, abstand: abstand) }
    private var name: String { probe.reihe.isEmpty ? "A" : probe.reihe.count == 1 ? "B" : "C" }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(Faltprobe.anleitung[0]).font(.headline).accessibilityAddTraits(.isHeader)
            Text(Faltprobe.anleitung[1])
            if !rückblick {
                Text(Faltprobe.anleitung[2])
                Text(Faltprobe.anleitung[3])
            }
            ForEach(probe.reihe.indices, id: \.self) { i in
                eintrag(i)
            }
            if probe.reihe.count >= 2 {
                Text(probe.vergleich).font(.headline).accessibilityIdentifier("falt-vergleich")
            }
            if !rückblick {
                if probe.wartet { beobachten }
                else if probe.ergänzbar { planen }
                if !probe.reihe.isEmpty {
                    Button("Letzten Eintrag zurücknehmen") { senden(.zurück) }
                        .accessibilityIdentifier("falt-zurueck")
                }
            }
            Text("Du trägst ein, was du gesehen hast. Wie viel deine Brücke tragen kann, wird hier nicht gemessen.").font(.callout)
        }.padding(.vertical, 12)
            .onAppear { vorbesetzen() }
            .onChange(of: probe.reihe) { vorbesetzen() }
    }

    private func vorbesetzen() {
        if let a = probe.reihe.first?.plan {
            papier = a.papier
            karten = a.karten
            abstand = a.abstand
        }
        grund = nil
        if let frei = Faltprobe.Schnitt.allCases.first(where: { f in !probe.reihe.contains { $0.plan.form == f } }) {
            form = frei
        }
    }
    private func linie(_ schnitt: Faltprobe.Schnitt) -> some View {
        Faltlinie(schnitt: schnitt)
            .stroke(Color.primary, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            .frame(width: 94, height: 28).padding(.vertical, 6).accessibilityHidden(true)
    }
    private func formname(_ schnitt: Faltprobe.Schnitt) -> String {
        switch schnitt {
        case .dach: "Ein Dach, eine Spitze nach oben"
        case .rinne: "Eine Rinne, eine Spitze nach unten"
        case .doppel: "Zwei Dächer mit zwei Spitzen nach oben"
        case .zickzack: "Zickzack mit drei Spitzen nach oben"
        }
    }
    private func eintrag(_ i: Int) -> some View {
        let eintrag = probe.reihe[i]
        let titel = ["A", "B", "C"][i]
        return VStack(alignment: .leading, spacing: 6) {
            Text("Brücke " + titel).font(.headline)
            linie(eintrag.plan.form)
            Text(eintrag.text)
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("falt-plan-" + titel)
    }

    @ViewBuilder private var planen: some View {
        Text("Plane Brücke " + name).font(.title3.bold())
        ForEach(Faltprobe.Schnitt.allCases, id: \.rawValue) { f in
            Button { form = f } label: {
                HStack {
                    Image(systemName: form == f ? "checkmark.circle.fill" : "circle")
                    linie(f)
                    Text(f.rawValue)
                }.frame(minHeight: 44)
            }.accessibilityLabel(Text(formname(f)))
                .accessibilityAddTraits(f == form ? .isSelected : [])
                .accessibilityIdentifier("falt-form-" + f.rawValue)
        }
        Picker("Papier", selection: $papier) {
            ForEach(Faltprobe.Papier.allCases, id: \.rawValue) { p in Text(p.rawValue).tag(p) }
        }.pickerStyle(.menu).accessibilityIdentifier("falt-papier")
        Stepper("Spielkarten · \(karten)", value: $karten, in: 1...4).accessibilityIdentifier("falt-last")
        Picker("Zwischen den Büchern", selection: $abstand) {
            ForEach([6, 8, 10], id: \.self) { cm in Text("\(cm) cm").tag(cm) }
        }.pickerStyle(.menu).accessibilityIdentifier("falt-abstand")
        Text(plan.beschreibung).font(.headline)
        if probe.reihe.count == 2 {
            Text("Warum änderst du A? Zeige in deiner Skizze, was du ändern möchtest.")
            ForEach(Faltprobe.Grund.allCases, id: \.rawValue) { g in
                Button { grund = g } label: {
                    Label(g.rawValue, systemImage: grund == g ? "checkmark.circle.fill" : "circle")
                }.accessibilityAddTraits(grund == g ? .isSelected : [])
                    .accessibilityIdentifier("falt-grund-" + g.rawValue)
            }
        }
        if let einwand = probe.einwand(plan) {
            Label(einwand, systemImage: "arrow.left.arrow.right")
                .accessibilityIdentifier("falt-einwand")
        }
        Button("Plan " + name + " festhalten") {
            senden(.planen(plan, probe.reihe.count == 2 ? grund : nil))
        }.buttonStyle(.borderedProminent)
            .disabled(probe.einwand(plan) != nil || (probe.reihe.count == 2 && grund == nil))
            .accessibilityIdentifier("falt-sichern-" + name)
    }

    @ViewBuilder private var beobachten: some View {
        Text("Was hast du beobachtet?").font(.headline)
        ForEach(Faltprobe.Beobachtung.allCases, id: \.rawValue) { b in
            Button(b.rawValue) { senden(.melden(b)) }.accessibilityIdentifier("falt-blick-" + b.rawValue)
        }
    }
}
