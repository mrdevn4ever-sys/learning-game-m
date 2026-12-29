import SwiftUI
import TaskEngine

/// Ein Raster bleibt auch bei ausgefallenem Ton über die Zeichen benutzbar.
/// Die App führt die Schläge aus. Die Wahl eines Tempos ist kein Spieltempo.
@MainActor
struct KlangrasterView: View {
    let r: Klangraster
    let code: String
    let zählweise: Klangraster.Zählweise?
    let probe: (Klangfrage, Bool) -> Void
    let lesen: (String) -> Void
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
            if !r.ausgelassen, let zählweise {
                if zählweise == .noten { Notendauer() }
                Text(zählweise.text).font(.callout)
            }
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
            if !r.klangfragen.isEmpty {
                DisclosureGroup("Hördetektiv · vier Schläge vergleichen") {
                    Text("Freiwillig. Deine Antworten bleiben nur hier auf dem Bildschirm.").font(.callout)
                    ForEach(r.klangfragen, id: \.teil) { frage in
                        Hörvergleich(f: frage, probe: probe, lesen: lesen, stoppen: stoppen, meldung: meldung)
                    }
                }
                .accessibilityIdentifier("klang-detektiv")
            }
        }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 18))
            .onAppear {
                if fortsetzen && !rückblick { leseziel = r.lesestelle(nach: nil) }
            }
            .onChange(of: schnell) { stoppen() }
            .onChange(of: r) { alt, neu in
                if !rückblick, let ort = neu.lesestelle(nach: alt) { leseziel = ort }
            }
    }

    @ViewBuilder private var archiv: some View {
        if let f = r.letzter?.felder {
            Label("Dein letzter Vergleich", systemImage: "music.note.list")
                .font(.headline).accessibilityAddTraits(.isHeader)
            Text("Jede Zeile dauert vier Schläge. Beim Strich bleibt die App still.")
            notation("Vergleich", f)
            nachbau
            wiedergabe
            Button("Vorlage abspielen") { spielen(.vorlage, false, false) }
                .accessibilityIdentifier("klang-rueckblick-vorlage")
            variante
        }
    }

    @ViewBuilder private var vergleich: some View {
        Text("Beginne leise. " + Klangraster.frage)
        if zählweise == nil { Text(Klangraster.zeichenhilfe).font(.callout) }
        else { Text("Von tief nach hoch · C, D, E, F, G. Vergleiche die stillen Plätze der App.").font(.callout) }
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
                    Button((zählweise == nil ? "Die Pausen passen bei " : "Die Einsätze passen bei ") + s.rawValue) { senden(.wählen(s)) }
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
        .accessibilityLabel(Text(name + " · " + töne.enumerated().map { "\($0.offset + 1) " + r.bezeichnung($0.element) }.joined(separator: ", ")))
        .accessibilityIdentifier("klang-bild-" + name)
    }

    @ViewBuilder private var editor: some View {
        Divider()
        Text(r.gestaltet ? "Deine Variante" : "Baue die Vorlage nach").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text("Von tief nach hoch · C, D, E, F, G. Beim Strich bleibt die App still. Jede Zeile im Tonbild dauert vier Schläge.")
        if r.bearbeitet {
            Text(zählweise == nil
                 ? "Wähle einen Schlag und setze darunter einen Ton oder eine Pause. Danach springt die Auswahl weiter."
                 : "Setze für einen neuen Ton einen Buchstaben. Sonst wähle «Kein neuer Einsatz». Danach springt die Auswahl weiter.")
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
            nachbau
            Button("Im Raster verbessern") { platz = 0; senden(.verbessern) }
                .accessibilityIdentifier("klang-verbessern")
            Button("Eine eigene Variante erfinden") { platz = 0; senden(.abwandeln) }
                .accessibilityIdentifier("klang-erfinden")
        }
        variante
    }

    @ViewBuilder private var nachbau: some View {
        if let blick = r.nachbau, !blick.unterschiede.isEmpty {
            DisclosureGroup("Alle Unterschiede zur Vorlage") {
                Text(blick.text).fixedSize(horizontal: false, vertical: true)
                Button("Unterschiede vorlesen") { lesen(blick.text) }
            }
        }
    }

    @ViewBuilder private var variante: some View {
        if let töne = r.variante {
            Text("Gespeicherte Variante").font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($leseziel, equals: .variante)
                .id(Klangraster.Lesestelle.variante)
            notation("Variante", töne)
            if !r.gestaltet, let blick = r.gestaltung(code) {
                Text(blick.text).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("klang-veraenderung")
                Button("Vergleich mit der Vorlage vorlesen") { lesen(blick.text) }
            }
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
                    .accessibilityLabel("Schlag \(i + 1), " + (r.raster[i].map { r.bezeichnung($0) } ?? "leer"))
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
                    Text(r.bezeichnung(t)).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.borderedProminent)
                    .accessibilityLabel(r.bezeichnung(t) + " auf Schlag \(schlag + 1)")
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
            Text("Deine Variante soll anders als die Vorlage klingen. Sie ersetzt beim Speichern eine frühere Variante. Sie wird nicht bewertet.")
            if r.folge != nil {
                if r.folge == r.variante { Text("Diese Variante ist schon gespeichert.") }
                else if !r.alsVariante { Text("Das ist die Vorlage. Ändere mindestens einen Platz.") }
                else if !r.verändert { Text("Dein Nachbau klingt schon anders als die Vorlage. Du kannst ihn als eigene Variante speichern.") }
            }
            if let impuls = r.gestaltung(code)?.auftrag {
                Text(impuls).font(.headline).accessibilityIdentifier("klang-impuls")
                Button("Hinweis zur Variante hören") { lesen(impuls) }
            }
            Button("Variante speichern") { senden(.behalten) }
                .disabled(!r.alsVariante).accessibilityIdentifier("klang-behalten")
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

@MainActor
private struct Hörvergleich: View {
    let f: Klangfrage
    let probe: (Klangfrage, Bool) -> Void
    let lesen: (String) -> Void
    let stoppen: () -> Void
    let meldung: String
    @State private var wahl: Int?
    @State private var zeichen = false
    @AccessibilityFocusState private var antwort: Bool
    private var kennung: String { "hoerprobe-\(f.teil)-" }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Divider()
            Text(f.teil == 1 ? "Erste Hälfte" : "Zweite Hälfte").font(.headline).accessibilityAddTraits(.isHeader)
            Text(f.frage)
            Button("Frage hören") { lesen(f.frage) }
            ForEach([false, true], id: \.self) { zweite in
                Button { probe(f, zweite) } label: {
                    Label(zweite ? "Zweite Folge" : "Erste Folge", systemImage: "play.fill")
                        .frame(minHeight: 44)
                }
                .accessibilityIdentifier(kennung + (zweite ? "zwei" : "eins"))
            }
            if !meldung.isEmpty {
                Text(meldung).font(.callout)
                Button("Ton stoppen", action: stoppen)
            }
            Toggle("Zeichen mitlesen", isOn: $zeichen)
            if zeichen {
                Text(f.bilder).fixedSize(horizontal: false, vertical: true)
                Button("Beide Reihen vorlesen") { lesen(f.bilder) }
            }
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 54))], spacing: 8) {
                ForEach(1...4, id: \.self) { i in
                    Button {
                        stoppen()
                        wahl = i
                        antwort = true
                    } label: {
                        Text(String(i)).font(.headline).frame(maxWidth: .infinity, minHeight: 44)
                    }.buttonStyle(.bordered)
                        .accessibilityLabel("Schlag \(i)")
                        .accessibilityAddTraits(wahl == i ? .isSelected : [])
                        .accessibilityIdentifier(kennung + "schlag-\(i)")
                }
            }
            if let wahl, let text = f.antwort(wahl) {
                Text(text).font(.headline).accessibilityFocused($antwort)
                    .accessibilityIdentifier(kennung + "antwort")
                Button("Antwort hören") { lesen(text) }
                Button("Noch einmal vergleichen") { stoppen(); self.wahl = nil; zeichen = false }
            }
        }.padding(.vertical, 6)
    }
}

@MainActor
private struct Notendauer: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Wie lange klingt die Note?").font(.headline).accessibilityAddTraits(.isHeader)
            // Die farbigen Bänder zeigen die Dauer. Notenköpfe markieren nur
            // den Einsatz, ohne eine bestimmte Tonhöhe vorzugeben.
            Canvas { context, size in
                let schritt = size.width / 8
                let radius = min(9, schritt * 0.35)
                for (i, breite) in [(0, 4), (4, 2), (6, 1), (7, 1)] {
                    let x = CGFloat(i) * schritt + schritt / 2
                    let band = CGRect(x: CGFloat(i) * schritt + 2, y: 56, width: CGFloat(breite) * schritt - 4, height: 8)
                    let balken = Path(roundedRect: band, cornerRadius: 4)
                    context.fill(balken, with: .color(.teal))
                    context.stroke(balken, with: .foreground, lineWidth: 1)
                    let kopf = Path(ellipseIn: CGRect(x: x - radius, y: 38, width: radius * 2, height: 12))
                    if i == 0 { context.stroke(kopf, with: .foreground, lineWidth: 2.5) }
                    else { context.fill(kopf, with: .foreground) }
                    var hals = Path()
                    hals.move(to: CGPoint(x: x + radius - 1, y: 44))
                    hals.addLine(to: CGPoint(x: x + radius - 1, y: 8))
                    context.stroke(hals, with: .foreground, lineWidth: 2)
                    if i == 6 {
                        let quer = CGRect(x: x + radius - 2, y: 7, width: schritt + 2, height: 5)
                        context.fill(Path(quer), with: .foreground)
                    }
                }
            }.frame(height: 68)
            HStack(spacing: 0) {
                ForEach(1...8, id: \.self) { i in
                    Text(String(i)).font(.body.monospacedDigit()).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Halbe Note auf eins bis vier. Viertelnote auf fünf und sechs. Eine Achtelnote auf sieben, eine auf acht.")
        .accessibilityIdentifier("klang-notenwerte")
    }
}
