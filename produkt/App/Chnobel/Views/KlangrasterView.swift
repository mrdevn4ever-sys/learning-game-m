import SwiftUI
import TaskEngine

/// Ein Raster bleibt auch bei ausgefallenem Ton über die Zeichen benutzbar.
/// Die App führt die Schläge aus. Die Wahl eines Tempos ist kein Spieltempo.
@MainActor
struct KlangrasterView: View {
    let r: Klangraster
    let senden: (Klangraster.Schritt) -> Void
    let spielen: (Klangraster.Spur?, Bool, Bool) -> Void
    let stoppen: () -> Void
    let meldung: String
    var rückblick = false
    var fortsetzen = false
    var gewählteSpur: Klangraster.Spur? = nil
    @State private var platz: Int?
    @State private var schnell = false
    @Environment(\.dynamicTypeSize) private var schrift
    @AccessibilityFocusState private var leseziel: Klangraster.Lesestelle?
    private var schlag: Int { platz ?? r.raster.firstIndex(of: nil) ?? 0 }
    private var spalten: [GridItem] {
        Array(repeating: GridItem(.flexible(minimum: 44), spacing: 6), count: schrift.isAccessibilitySize ? 2 : 4)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            if rückblick {
                archiv
            } else if r.ausgelassen {
                Text("Du hast das Klangraster ausgelassen. Die Frage zum Thema kannst du trotzdem lösen.")
            } else {
                vergleich
                if let text = r.vergleichstext {
                    Text(text).font(.headline).accessibilityIdentifier("klang-wahl")
                        .accessibilityFocused($leseziel, equals: .wahl)
                        .id(Klangraster.Lesestelle.wahl)
                    editor
                }
                if r.letzter == nil {
                    Button("Raster diesmal auslassen") { senden(.auslassen) }
                        .accessibilityIdentifier("klang-auslassen")
                }
            }
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
            .onAppear {
                if fortsetzen && !rückblick { leseziel = r.lesestelle(nach: nil) }
            }
            .onChange(of: r) { alt, neu in
                if !rückblick, let ort = neu.lesestelle(nach: alt) { leseziel = ort }
            }
    }

    @ViewBuilder private var archiv: some View {
        if let f = r.letzter?.felder {
            Label("Dein letzter Vergleich", systemImage: "music.note.list")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text("Jede Zeile dauert vier Schläge. Ein Strich ist eine Pause.")
            notation("Vergleich", f)
            wiedergabe
            Button("Vorlage abspielen") { spielen(.vorlage, false, false) }
                .accessibilityIdentifier("klang-rueckblick-vorlage")
            variante
        }
    }

    @ViewBuilder private var vergleich: some View {
        Text("Beginne leise. " + Klangraster.frage)
        Text(Klangraster.zeichenhilfe).font(.callout)
        ForEach(Klangraster.Spur.allCases, id: \.rawValue) { s in
            Button { spielen(s, false, false) } label: {
                Label(s.rawValue + " · \(s.tempo) Schläge pro Minute", systemImage: "play.fill")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
            }.accessibilityIdentifier("klang-spielen-" + s.rawValue)
            if gewählteSpur == s { tonleiste }
            if let töne = r.bild(s) { notation(s.rawValue, töne) }
        }
        if gewählteSpur == nil { tonleiste }
        if !r.sichtbar {
            Button("Alle Folgen als Zeichen zeigen") { senden(.zeichen) }
                .accessibilityIdentifier("klang-zeichen")
            Text("Das Heft merkt sich, ob du die Zeichen vor der Wahl geöffnet hast.")
                .font(.callout)
        }
        if r.wahl == nil {
            if r.wählbar {
                ForEach([Klangraster.Spur.a, .b], id: \.rawValue) { s in
                    Button("Die Pausen passen bei " + s.rawValue) { senden(.wählen(s)) }
                        .accessibilityIdentifier("klang-wahl-" + s.rawValue)
                }
            } else {
                Text("\(r.starts.count) von 3 Folgen gestartet. Spiele jede Folge oder öffne die Zeichen.")
                    .accessibilityIdentifier("klang-starts")
            }
        }
    }

    @ViewBuilder private var tonleiste: some View {
        Button("Ton stoppen", action: stoppen)
            .frame(minHeight: 44)
            .accessibilityIdentifier("klang-stopp")
        if !meldung.isEmpty {
            Text(meldung).font(.callout).accessibilityIdentifier("klang-status")
        }
    }

    private func notation(_ name: String, _ töne: [Klangraster.Ton]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach([0, 4], id: \.self) { start in
                HStack(spacing: 4) {
                    ForEach(start..<(start + 4), id: \.self) { i in
                        let t = töne[i]
                        Text(t == .pause ? "–" : t.name).font(.headline.monospaced())
                            .frame(maxWidth: .infinity, minHeight: 38)
                            .background(t == .pause ? Color.secondary.opacity(0.08) : Color.teal.opacity(0.18),
                                        in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(name + " · " + töne.enumerated().map { "\($0.offset + 1) " + $0.element.name }.joined(separator: ", ")))
        .accessibilityIdentifier("klang-bild-" + name)
    }

    @ViewBuilder private var editor: some View {
        Divider()
        Text(r.gestaltet ? "Deine Variante" : "Baue die Vorlage nach").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text("Von tief nach hoch · C, D, E, F, G. Der Strich ist eine Pause. Jede Zeile im Tonbild dauert vier Schläge.")
        if r.bearbeitet {
            Text("Wähle einen Schlag und setze darunter einen Ton oder eine Pause. Danach springt die Auswahl weiter.")
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("klang-eingabe")
                .accessibilityFocused($leseziel, equals: .eingabe)
                .id(Klangraster.Lesestelle.eingabe)
            tasten
        } else if let f = r.folge {
            notation("Mein Raster", f)
        }
        if r.folge != nil { wiedergabe }
        if r.bearbeitet { abgeben }
        if let hinweis = r.hinweis {
            Text(hinweis).font(.headline).accessibilityIdentifier("klang-hinweis")
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused($leseziel, equals: .vergleich)
                .id(Klangraster.Lesestelle.vergleich)
            Button("Im Raster verbessern") { platz = 0; senden(.verbessern) }
                .accessibilityIdentifier("klang-verbessern")
            Button("Eine eigene Variante erfinden") { platz = 0; senden(.abwandeln) }
                .accessibilityIdentifier("klang-erfinden")
        }
        variante
    }

    @ViewBuilder private var variante: some View {
        if let töne = r.variante {
            Text("Gespeicherte Variante").font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($leseziel, equals: .variante)
                .id(Klangraster.Lesestelle.variante)
            notation("Variante", töne)
            Button("Variante abspielen") { spielen(nil, schnell, true) }
                .accessibilityIdentifier("klang-variante")
        }
    }

    @ViewBuilder private var tasten: some View {
        LazyVGrid(columns: spalten, spacing: 8) {
            ForEach(0..<8, id: \.self) { i in
                Button { platz = i } label: {
                    VStack(spacing: 5) {
                        Text("\(i + 1)").font(.caption.bold())
                        Text(r.raster[i]?.rawValue ?? "·").font(.title2.bold())
                    }.frame(maxWidth: .infinity, minHeight: 48)
                }.buttonStyle(.bordered).tint(schlag == i ? .accentColor : .secondary)
                    .overlay { if schlag == i { RoundedRectangle(cornerRadius: 12).stroke(Color.accentColor, lineWidth: 3).allowsHitTesting(false) } }
                    .accessibilityLabel("Schlag \(i + 1), " + (r.raster[i]?.name ?? "leer"))
                    .accessibilityAddTraits(schlag == i ? .isSelected : [])
                    .accessibilityIdentifier("klang-feld-\(i)")
            }
        }
        Text("Für Schlag \(schlag + 1)").font(.headline).accessibilityIdentifier("klang-platz")
        LazyVGrid(columns: [GridItem(.adaptive(minimum: schrift.isAccessibilitySize ? 122 : 78))]) {
            ForEach(Klangraster.Ton.allCases, id: \.rawValue) { t in
                Button {
                    let i = schlag
                    if r.raster[i] != t { senden(.legen(i, t)) }
                    platz = ((i + 1)..<8).first { r.raster[$0] == nil } ??
                        (0..<i).first { r.raster[$0] == nil } ?? min(7, i + 1)
                } label: {
                    Text(t.name).frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.borderedProminent)
                    .accessibilityLabel(t.name + " auf Schlag \(schlag + 1)")
                    .accessibilityIdentifier("klang-ton-" + t.rawValue)
            }
        }
        if r.raster.contains(where: { $0 != nil }) {
            Button("Felder leeren") { platz = 0; senden(.leeren) }.accessibilityIdentifier("klang-leeren")
        }
    }

    @ViewBuilder private var wiedergabe: some View {
        Toggle("Schneller spielen · 120 statt 80", isOn: $schnell)
            .accessibilityIdentifier("klang-tempo")
        Button("Mein Raster abspielen") { spielen(nil, schnell, false) }
            .accessibilityIdentifier("klang-eigen")
        Button("Wiedergabe stoppen", action: stoppen)
        if !meldung.isEmpty { Text(meldung).font(.callout) }
    }

    @ViewBuilder private var abgeben: some View {
        if r.gestaltet {
            Text("Ändere mindestens ein Feld. Deine neue Folge ersetzt beim Speichern eine frühere Variante. Sie wird nicht bewertet.")
            Button("Variante speichern") { senden(.behalten) }
                .disabled(!r.verändert).accessibilityIdentifier("klang-behalten")
        } else {
            Button("Mit der Vorlage vergleichen") { senden(.prüfen) }
                .disabled(r.folge == nil).accessibilityIdentifier("klang-pruefen")
        }
        if r.folge == nil { Text("Fülle alle acht Plätze mit mindestens einem klingenden Ton.").font(.callout) }
        if r.letzter != nil {
            Button("Zum letzten Vergleich zurück") { senden(.verwerfen) }.accessibilityIdentifier("klang-zurueck")
        }
    }
}
