import SwiftUI
import TaskEngine

@MainActor
struct WasserprobeView: View {
    @State private var probe = Wasserprobe()
    @Environment(\.dynamicTypeSize) private var schrift
    @AccessibilityFocusState private var fokus: Stelle?
    private enum Stelle: Hashable { case oben, spur, schluss }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Label(probe.frei ? "Freier Vergleich" : "Versuch \(probe.nummer + 1) von 3", systemImage: "drop.fill")
                        .font(.headline).id(Stelle.oben).accessibilityFocused($fokus, equals: .oben)
                    Text(probe.frage).font(.title.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("wasser-frage")
                    Text("Die geschlossenen Pakete bleiben aufrecht. Wir lassen sie unter Wasser ruhig los. Beide Becken sind gleich.")
                    DisclosureGroup("Was bedeuten die Zahlen?") {
                        Text("Gramm, kurz g, geben die Masse an. Kubikzentimeter, kurz cm³, sagen, wie viel Platz das Paket braucht. Das ist sein Volumen. Ein kleiner Würfel mit Kanten von je 1 cm braucht 1 cm³.")
                        Text("Im Modell wiegt 1 cm³ Wasser genau 1 g. Ein Paket mit 80 cm³ kann höchstens 80 g Wasser verdrängen. Kein Wasser dringt ein.")
                    }
                    if let vergleich = probe.vergleich {
                        beobachtung(vergleich)
                    } else {
                        if probe.frei { Text("Wenn du einen Wert änderst, wählst du beide Vermutungen neu.") }
                        auswahl(true)
                        auswahl(false)
                        Button("Pakete ins Wasser geben") {
                            probe.eintauchen()
                        }.disabled(probe.ideeA == nil || probe.ideeB == nil)
                            .buttonStyle(.borderedProminent).accessibilityIdentifier("wasser-los")
                        if let alt = probe.davor {
                            DisclosureGroup("Vorheriger Versuch") {
                                Text("A · " + alt.a.daten + " · " + alt.a.lage.titel)
                                Text("B · " + alt.b.daten + " · " + alt.b.lage.titel)
                                Text(alt.schluss)
                            }
                        }
                    }
                    Button("Von vorne beginnen") {
                        probe = Wasserprobe()
                        gehe(.oben, proxy)
                    }.accessibilityIdentifier("wasser-reset")
                    Text("Ein Modell von Chnobel. Die Ansicht zeigt nur die Endlage in ruhigem Süsswasser. Formwechsel, Strömung und Luftblasen bleiben ausser Betracht. Beim Schliessen verschwinden deine Versuche.")
                        .font(.footnote)
                }.buttonStyle(.bordered).controlSize(.large)
                    .frame(maxWidth: 700, alignment: .leading).padding(20).frame(maxWidth: .infinity)
            }.onChange(of: probe.vergleich) {
                gehe(probe.vergleich == nil ? .oben : .spur, proxy)
            }.onChange(of: probe.einschätzung) {
                if probe.einschätzung != nil { gehe(.schluss, proxy) }
            }
        }.navigationTitle("Das Wasserbecken").navigationBarTitleDisplayMode(.inline)
    }

    private func gehe(_ stelle: Stelle, _ proxy: ScrollViewProxy) {
        proxy.scrollTo(stelle, anchor: .top)
        fokus = stelle
    }

    private func auswahl(_ links: Bool) -> some View {
        let name = links ? "A" : "B"
        let paket = links ? probe.a : probe.b
        let grund: Color = links ? .orange : .indigo
        let titel = "Paket \(name)"
        let beschreibung = "\(paket.masse) Gramm, \(paket.raum) Kubikzentimeter"
        return VStack(alignment: .leading, spacing: 10) {
            Label(titel, systemImage: "shippingbox.fill").font(.title2.bold())
            Text(paket.daten).font(.title2.monospacedDigit()).accessibilityLabel(beschreibung)
            if probe.frei {
                regler(true, links, paket)
                regler(false, links, paket)
            }
            Text("Was vermutest du?").font(.headline)
            ForEach(Wasserprobe.Lage.allCases, id: \.self) { wert in
                vermutung(wert, links: links, name: name)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(14)
        .background(grund.opacity(0.1), in: RoundedRectangle(cornerRadius: 16))
    }

    private func vermutung(_ wert: Wasserprobe.Lage, links: Bool, name: String) -> some View {
        let tipp: Wasserprobe.Lage? = links ? probe.ideeA : probe.ideeB
        let gewählt = tipp == wert
        let symbol = gewählt ? "checkmark.circle.fill" : "circle"
        let beschreibung = "Paket \(name) · \(wert.titel)"
        let kennung = "wasser-\(name)-\(wert.rawValue)"
        let merkmale: AccessibilityTraits = gewählt ? .isSelected : []
        return Button {
            probe.vermuten(wert, links: links)
        } label: {
            Label(wert.titel, systemImage: symbol).frame(minHeight: 44)
        }
        .accessibilityLabel(beschreibung)
        .accessibilityAddTraits(merkmale)
        .accessibilityIdentifier(kennung)
    }

    private func regler(_ masse: Bool, _ links: Bool, _ paket: Wasserprobe.Paket) -> some View {
        let titel = masse ? "Masse" : "Volumen"
        let name = links ? "A" : "B"
        let wert = Binding<Int>(
            get: { masse ? paket.masse : paket.raum },
            set: { zahl in
                let aktuell = links ? probe.a : probe.b
                if let neu = Wasserprobe.Paket(gramm: masse ? zahl : aktuell.masse,
                                               kubikzentimeter: masse ? aktuell.raum : zahl) {
                    probe.einstellen(neu, links: links)
                }
            }
        )
        return Picker(titel, selection: wert) {
            ForEach(Wasserprobe.werte, id: \.self) { w in
                Text(String(w) + (masse ? " g" : " cm³")).tag(w)
            }
        }.pickerStyle(.menu).accessibilityLabel(titel + " von Paket " + name)
            .accessibilityIdentifier("wasser-" + name + "-" + titel)
    }

    @ViewBuilder private func beobachtung(_ v: Wasserprobe.Vergleich) -> some View {
        Text("Was ist passiert?").font(.title2.bold()).id(Stelle.spur).accessibilityAddTraits(.isHeader)
            .accessibilityFocused($fokus, equals: .spur)
        beideBecken(v)
        Text(v.rückmeldung).font(.headline).accessibilityIdentifier("wasser-rueckmeldung")
        Text("Erkläre den Unterschied mit deinen Worten.")
        if let wahl = probe.einschätzung {
            erklärung(v, wahl)
        } else {
            ForEach(Forschervergleich.allCases, id: \.self) { wahl in
                Button(wahl.titel) { probe.vergleichen(wahl) }
                    .accessibilityIdentifier("wasser-vergleich-\(wahl.rawValue)")
            }
        }
        Zielton(text: v.vorlesetext(probe.einschätzung), fach: .nmg, freigegeben: true, anfragen: {})
    }

    private func beideBecken(_ v: Wasserprobe.Vergleich) -> some View {
        let reihe: AnyLayout = schrift.isAccessibilitySize
            ? AnyLayout(VStackLayout()) : AnyLayout(HStackLayout(alignment: .top))
        return reihe {
            becken("A", v.a, v.ideeA, .orange)
            becken("B", v.b, v.ideeB, .indigo)
        }
    }

    @ViewBuilder private func erklärung(_ v: Wasserprobe.Vergleich, _ wahl: Forschervergleich) -> some View {
        Text(v.nachfragen(wahl)).id(Stelle.schluss).accessibilityFocused($fokus, equals: .schluss)
        Text(v.schluss).font(.headline).accessibilityIdentifier("wasser-schluss")
        DisclosureGroup("Warum liegt das Paket dort?") {
            Text("A · \(v.a.erklärung)")
            Text("B · \(v.b.erklärung)")
            Text("Die Masse pro Volumen heisst Dichte. Vergleiche jedes Paket mit Wasser von gleichem Volumen.")
        }
        let weiter = probe.nummer < 2 ? "Nächster Versuch" : "Selbst einstellen"
        Button(weiter) { probe.weiter() }
            .buttonStyle(.borderedProminent).accessibilityIdentifier("wasser-weiter")
    }

    private func becken(_ name: String, _ paket: Wasserprobe.Paket, _ idee: Wasserprobe.Lage, _ farbe: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Paket " + name).font(.headline)
            Text(paket.daten).font(.body.monospacedDigit())
            Beckenbild(paket: paket, farbe: farbe)
                .aspectRatio(0.8, contentMode: .fit).frame(maxHeight: 260).accessibilityHidden(true)
            Text("Vermutung · " + idee.titel)
            Text("Modell · " + paket.lage.titel).font(.headline).accessibilityIdentifier("wasser-lage-" + name)
            Text("\(paket.unterWasser) cm³ unter Wasser, \(paket.sichtbar) cm³ darüber.").font(.callout)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

private struct Beckenbild: View {
    let paket: Wasserprobe.Paket
    let farbe: Color

    var body: some View {
        Canvas { k, grösse in
            let mass = min(grösse.width / 240, grösse.height / 300)
            k.translateBy(x: (grösse.width - mass * 240) / 2, y: (grösse.height - mass * 300) / 2)
            k.scaleBy(x: mass, y: mass)
            let höhe = CGFloat(paket.raum) / 2
            let oben: CGFloat = switch paket.lage {
            case .oben: 100 - CGFloat(paket.sichtbar) / 2
            case .mitte: 192 - höhe / 2
            case .unten: 284 - höhe
            }
            let becken = CGRect(x: 12, y: 100, width: 216, height: 184)
            k.fill(Path(becken), with: .color(.cyan.opacity(0.18)))
            let form = Path(CGRect(x: 65, y: oben, width: 110, height: höhe))
            k.fill(form, with: .color(farbe))
            var band = Path()
            band.move(to: CGPoint(x: 120, y: oben))
            band.addLine(to: CGPoint(x: 120, y: oben + höhe))
            k.stroke(band, with: .color(.white.opacity(0.85)), lineWidth: 12)
            k.stroke(form, with: .color(.primary), lineWidth: 2)
            k.fill(Path(becken), with: .color(.blue.opacity(0.14)))
            var wasser = Path()
            wasser.move(to: CGPoint(x: 12, y: 100))
            wasser.addLine(to: CGPoint(x: 228, y: 100))
            k.stroke(wasser, with: .color(.blue), lineWidth: 3)
            var rand = Path()
            rand.move(to: CGPoint(x: 12, y: 85))
            rand.addLine(to: CGPoint(x: 12, y: 284))
            rand.addLine(to: CGPoint(x: 228, y: 284))
            rand.addLine(to: CGPoint(x: 228, y: 85))
            k.stroke(rand, with: .color(.primary), lineWidth: 4)
        }
    }
}
