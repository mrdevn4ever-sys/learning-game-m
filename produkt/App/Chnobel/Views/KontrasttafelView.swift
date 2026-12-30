import SwiftUI
import TaskEngine

@MainActor
struct KontrasttafelView: View {
    typealias Farbe = Kontrasttafel.Farbe
    let tafel: Kontrasttafel
    let rückblick: Bool
    let senden: (Kontrasttafel.Zug) -> Void
    @State private var farbe = Farbe.sonne
    @State private var wahl: Kontrasttafel.Wirkungswahl?
    private var eindruck: Kontrasttafel.Wirkung? { wahl?.aktuell(tafel) }
    @State private var grund: Kontrasttafel.Grund?
    @State private var lupeOffen = false
    @State private var papier: Kontrasttafel.Papieridee?
    @State private var stufe = 0
    @State private var nummer = 1

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(Kontrasttafel.auftrag)
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text(Kontrasttafel.legende)
            if !rückblick && tafel.bearbeitet {
                malen
            } else if rückblick && tafel.bearbeitet {
                Text("Letzter Entwurf · noch offen").font(.headline)
                tafelbild(tafel.farben, name: "Entwurf")
            }
            if let erstes = tafel.erster {
                Text("Erstes Bild").font(.headline)
                tafelbild(erstes.farben, name: "Anfang")
                Text(erstes.text).accessibilityIdentifier("hell-anfang")
            }
            if let letztes = tafel.letzter, tafel.anzahl > 1 {
                Text("Letzter Vergleich").font(.headline)
                tafelbild(letztes.farben, name: "Letztes Bild")
                if let grund = letztes.grund { Text(grund.rawValue).italic() }
                Text(letztes.text).accessibilityIdentifier("hell-ende")
                Text(tafel.rückfrage)
            }
            if tafel.vorlageGeöffnet {
                Text("Die Vorlage wurde geöffnet. Was du selbst gestaltet hast, besprichst du mit einer Person.")
                    .font(.callout)
            }
            if !tafel.bearbeitet, let bild = tafel.letzter {
                lupe(bild)
                if !rückblick { versuch(bild) }
            }
            if !rückblick && !tafel.bearbeitet { überarbeitung }
            Text("Der Vergleich sucht gemeinsame Kanten. Deine Idee und deine Wirkung werden nicht benotet.").font(.callout)
        }.padding(.vertical, 10)
    }

    private func zeichne(_ zug: Kontrasttafel.Zug) {
        // Eine Rücknahme darf die frühere Auswahl nicht wieder aktivieren.
        wahl = nil
        senden(zug)
    }

    private func lupe(_ bild: Kontrasttafel.Bild) -> some View {
        let wege = bild.kantenwege
        let titel = wege.isEmpty ? "Noch keine gemeinsame Seite" :
            wege.count == 1 ? "1 gemeinsame Seite" : "\(wege.count) gemeinsame Seiten"
        return VStack(alignment: .leading, spacing: 12) {
            Button {
                lupeOffen.toggle()
            } label: {
                Label("Hell und dunkel · " + titel, systemImage: lupeOffen ? "chevron.up" : "magnifyingglass")
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.bordered)
            .accessibilityValue(Text(lupeOffen ? "Geöffnet" : "Geschlossen"))
            .accessibilityIdentifier("hell-lupe")
            if lupeOffen {
                Text(bild.lupentipp).accessibilityIdentifier("hell-lupentipp")
                ForEach(wege.indices, id: \.self) { i in
                    Text(wege[i]).accessibilityIdentifier("hell-kante-\(i)")
                }
            }
        }
    }

    @ViewBuilder private func versuch(_ bild: Kontrasttafel.Bild) -> some View {
        if let idee = papier {
            let blatt = idee.blatt
            Text("Auf Papier · \(nummer) von 6 · " + blatt.titel)
                .font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("hell-papiertitel")
            Text("Zeichne vier Reihen mit je vier Kästchen. Oben stehen A bis D, links 1 bis 4. Du kannst auch auf die Felder zeigen und die Farben nennen.")
            Text(blatt.auftrag).accessibilityIdentifier("hell-papierauftrag")
            if stufe > 0 { Text(blatt.tipp).accessibilityIdentifier("hell-papiertipp") }
            if stufe > 1 {
                Text("Ein Beispiel auf Papier").font(.headline)
                tafelbild(idee.beispiel, name: "Beispiel")
                Text(blatt.vergleich).accessibilityIdentifier("hell-papierbeispiel")
                Text(blatt.weiter).font(.headline)
            }
            if stufe > 2 {
                Text(idee.auflösung).accessibilityIdentifier("hell-papierantwort")
            } else {
                Button(stufe == 0 ? "Einen Tipp holen" : stufe == 1 ? "Mit einem Beispiel vergleichen" : "Zweite Frage auflösen") {
                    stufe = min(3, stufe + 1)
                }
                .buttonStyle(.bordered).accessibilityIdentifier("hell-papierhilfe")
            }
            if nummer < Kontrasttafel.Papieridee.allCases.count {
                Button("Andere Papieridee") {
                    stufe = 0
                    nummer += 1
                    papier = idee.nächste
                }
                .buttonStyle(.bordered).accessibilityIdentifier("hell-papierweiter")
            } else {
                Text("Das war die letzte Idee. Welches Bild möchtest du jemandem zeigen?")
            }
            Button("Zurück zu meinem Bild") { papier = nil }
                .buttonStyle(.bordered).accessibilityIdentifier("hell-papierzu")
        } else {
            Button("Auf Papier weiterprobieren") {
                stufe = 0
                nummer = 1
                papier = bild.papieridee
            }
            .buttonStyle(.bordered).accessibilityIdentifier("hell-papier")
        }
    }

    private func auswahl(_ titel: String, gewählt: Bool, id: String, tippen: @escaping () -> Void) -> some View {
        Button(action: tippen) {
            Label(titel, systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(titel))
        .accessibilityAddTraits(gewählt ? .isSelected : [])
        .accessibilityIdentifier(id)
    }

    private func hintergrund(_ f: Farbe) -> Color {
        switch f {
        case .frei: Color(uiColor: .secondarySystemBackground)
        case .sonne: Color(red: 1.0, green: 0.87, blue: 0.33)
        case .eis: Color(red: 0.72, green: 0.91, blue: 1.0)
        case .nacht: Color(red: 0.06, green: 0.14, blue: 0.34)
        case .beere: Color(red: 0.46, green: 0.10, blue: 0.23)
        }
    }
    private func kachel(_ f: Farbe) -> some View {
        Text(f.zeichen).font(.title2.bold())
            .foregroundStyle(f == .frei ? Color.primary : f.hell == true ? Color.black : Color.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(hintergrund(f))
    }
    private func tafelbild(_ felder: [Farbe], name: String, änderbar: Bool = false) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 44), spacing: 2), count: 4), spacing: 2) {
            ForEach(felder.indices, id: \.self) { i in
                let ort = Kontrasttafel.ort(i)
                let info = name + " · " + ort + " · " + felder[i].rawValue
                if änderbar {
                    Button {
                        if felder[i] != farbe { zeichne(.malen(i, farbe)) }
                    } label: { kachel(felder[i]) }
                        .buttonStyle(.plain).accessibilityLabel(Text(info))
                        .accessibilityHint(Text("Setzt " + farbe.rawValue))
                        .accessibilityIdentifier("hell-feld-" + ort)
                } else {
                    kachel(felder[i]).accessibilityLabel(Text(info))
                }
            }
        }.frame(maxWidth: 360)
    }

    @ViewBuilder private var malen: some View {
        if let g = tafel.grund { Text(g.rawValue).italic() }
        Text(Kontrasttafel.anleitung)
        ForEach(Farbe.allCases, id: \.self) { f in
            Button {
                farbe = f
            } label: {
                HStack {
                    kachel(f).frame(width: 48)
                    Text(f.rawValue).multilineTextAlignment(.leading)
                    Spacer(minLength: 2)
                    Image(systemName: farbe == f ? "checkmark.circle.fill" : "circle")
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
                .buttonStyle(.bordered)
                .accessibilityLabel(Text(f.zeichen + " · " + f.rawValue))
                .accessibilityValue(Text(f == farbe ? "Gewählt" : ""))
                .accessibilityAddTraits(f == farbe ? .isSelected : [])
                .accessibilityIdentifier("hell-farbe-" + f.zeichen)
        }
        Text("Gewählt · " + farbe.rawValue).font(.headline).accessibilityIdentifier("hell-auswahl")
        tafelbild(tafel.farben, name: "Mein Bild", änderbar: true)
        Button("Zurück um ein Feld oder eine Aktion") { zeichne(.zurück) }
            .disabled(!tafel.kannZurück).accessibilityIdentifier("hell-zurueck")
        Button("Raster leeren") { zeichne(.leeren) }
            .disabled(!tafel.farben.contains { $0 != .frei })
        Button("Mit einer Vorlage probieren") {
            if tafel.kannVorlage { zeichne(.vorlage) }
        }.disabled(!tafel.kannVorlage).accessibilityIdentifier("hell-vorlage")
        Text("Wie wirkt das Bild auf dich?").font(.headline)
        ForEach(Kontrasttafel.Wirkung.allCases, id: \.rawValue) { w in
            auswahl(w.rawValue, gewählt: eindruck == w, id: "hell-wirkung-" + w.rawValue) {
                wahl = Kontrasttafel.Wirkungswahl(w, für: tafel)
            }.disabled(!tafel.vergleichbar)
        }
        Text(eindruck?.rawValue ?? "Noch keine Wirkung gewählt.")
            .font(.headline).accessibilityIdentifier("hell-eindruck")
        if !tafel.vergleichbar {
            Text(tafel.erster == nil ? "Setze zuerst eine Farbe." : "Ändere mindestens ein Feld. Lass etwas vom Bild stehen.")
        }
        Button("Kanten vergleichen") {
            if let w = eindruck { senden(.vergleichen(w)) }
        }.buttonStyle(.borderedProminent)
            .disabled(!tafel.vergleichbar || eindruck == nil)
            .accessibilityIdentifier("hell-pruefen")
    }

    @ViewBuilder private var überarbeitung: some View {
        Text("Warum willst du etwas verändern?").font(.headline)
        ForEach(Kontrasttafel.Grund.allCases, id: \.rawValue) { g in
            auswahl(g.rawValue, gewählt: grund == g, id: "hell-grund-" + g.rawValue) {
                grund = g
            }
        }
        Text(grund?.rawValue ?? "Noch kein Grund gewählt.")
            .font(.headline).accessibilityIdentifier("hell-grundwahl")
        Button("Mein Bild überarbeiten") {
            if let g = grund {
                wahl = nil
                grund = nil
                lupeOffen = false
                papier = nil
                senden(.überarbeiten(g))
            }
        }.disabled(grund == nil).accessibilityIdentifier("hell-aendern")
    }
}
