import SwiftUI
import TaskEngine

@MainActor
struct LegeangebotView: View {
    let heft: Lernreise
    let starten: (Legeweg.Aufgabe) -> Void
    @Environment(\.scenePhase) private var phase
    @State private var jetzt = Date()

    var body: some View {
        if let ziel = Legevorschlag(heft: heft, jetzt: Int64(jetzt.timeIntervalSince1970)) {
            VStack(alignment: .leading, spacing: 10) {
                Label("Dein Rechenweg", systemImage: "circle.grid.3x3.fill")
                    .font(.headline).accessibilityAddTraits(.isHeader)
                Text(ziel.grund).fixedSize(horizontal: false, vertical: true)
                Button("Probiere «" + ziel.aufgabe.titel + "»") {
                    let zeit = Date()
                    jetzt = zeit
                    guard phase == .active, ziel == Legevorschlag(heft: heft, jetzt: Int64(zeit.timeIntervalSince1970)) else { return }
                    starten(ziel.aufgabe)
                }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .accessibilityIdentifier("legeweg-vorschlag")
                DisclosureGroup {
                    ForEach(Legeweg.Aufgabe.allCases, id: \.rawValue) { aufgabe in
                        Button(aufgabe.titel) { starten(aufgabe) }
                            .frame(minHeight: 44)
                            .accessibilityLabel(Text(aufgabe.runde.auftrag))
                            .accessibilityIdentifier("legeweg-wahl-" + aufgabe.rawValue)
                    }
                } label: {
                    Text("Rechnung selbst wählen").accessibilityIdentifier("legeweg-rechnungen")
                }.frame(minHeight: 44)
                Text("Das Heft merkt sich die Plättchen und die geöffneten Hilfen. Erst «Prüfen und eintragen» speichert deine Antwort.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.background, in: RoundedRectangle(cornerRadius: 20))
            .privacySensitive()
            .task {
                while !Task.isCancelled {
                    jetzt = Date()
                    do { try await Task.sleep(for: .seconds(60)) } catch { return }
                }
            }
            .onChange(of: phase) { if phase == .active { jetzt = Date() } }
        }
    }
}

@MainActor
struct LegewegView: View {
    let weg: Legeweg
    let senden: (Legeweg.Aktion, String?) -> Void
    let hören: (String) -> Void
    let ton: Bool
    let fehlt: Bool
    let stoppen: () -> Void
    @State private var zahl = ""
    @State private var quelle: Legeweg.Eingabe = .tastatur
    @State private var schreibt = false
    @FocusState private var tippt: Bool
    @AccessibilityFocusState private var fokus: Bool
    @Environment(\.scenePhase) private var phase

    private var bild: Legeprobe { weg.bild }
    private var auftrag: String { weg.aufgabe.runde.auftrag }

    private var wert: Int? {
        guard !zahl.isEmpty, zahl.utf8.count <= 2,
              zahl.allSatisfy({ $0.isASCII && $0.isNumber }) else { return nil }
        return Int(zahl)
    }

    private var abgeben: Bool {
        zahl.isEmpty ? bild.kreise + bild.ecken > 0 : wert != nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let eintrag = weg.abgabe {
                rückmeldung(eintrag)
            } else {
                Text(auftrag).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($fokus).accessibilityIdentifier("legeweg-frage")
                if ton {
                    Button {
                        if weg.vorlesen { hören(auftrag) }
                        else { senden(.vorlesen, auftrag) }
                    } label: {
                        Label("Aufgabe hören", systemImage: "speaker.wave.2.fill").frame(minHeight: 44)
                    }
                }
                Text("Du kannst eine Zahl geben, etwas legen oder beides zeigen.")
                eingabefeld
                material
                hilfen
                Button("Prüfen und eintragen") {
                    tippt = false
                    guard abgeben else { return }
                    senden(.bestätigen(wert, zahl.isEmpty ? .ohneZahl : quelle), nil)
                }
                .disabled(!abgeben).buttonStyle(.borderedProminent).controlSize(.large)
                .accessibilityIdentifier("legeweg-bestaetigen")
                Text("Erst beim Prüfen wird deine Zahl eingetragen. Beim Verlassen geht eine noch nicht bestätigte Zahl verloren.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            if fehlt { Tonhinweis() }
            Button(weg.abgabe == nil ? "Ohne Abgabe schliessen" : "Zurück zur Lernreise") {
                tippt = false
                senden(.schliessen, nil)
            }
            .frame(minHeight: 44).accessibilityIdentifier("legeweg-schliessen")
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
        .onAppear { fokus = true }
        .onChange(of: weg.abgabe != nil) {
            if weg.abgabe == nil { zahl = ""; quelle = .tastatur }
            fokus = true
        }
        .fullScreenCover(isPresented: $schreibt) {
            Rechenblatt(frage: auftrag, frageGesprochen: auftrag, zahlÜbernehmen: { text, vorschlag, berichtigt in
                guard weg.abgabe == nil else { return false }
                zahl = text
                quelle = berichtigt ? .korrigiert : (vorschlag ? .vorschlag : .blatt)
                return true
            })
        }
    }

    private var eingabefeld: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Deine Zahl", text: Binding(get: { zahl }, set: {
                let neu = String($0.prefix(3))
                guard neu != zahl else { return }
                zahl = neu
                if quelle != .tastatur { quelle = .nachBlattBearbeitet }
            }))
            .keyboardType(.numberPad).font(.title.bold()).monospacedDigit()
            .textFieldStyle(.roundedBorder).focused($tippt)
            .accessibilityIdentifier("legeweg-zahl")
            if !zahl.isEmpty && wert == nil {
                Text("Gib eine oder zwei Ziffern ein. Du kannst das Feld auch ganz leer lassen.")
            } else if !zahl.isEmpty && quelle != .tastatur {
                Text(quelle.text + " Prüfe die Zahl im Feld.").font(.callout)
            }
            Button {
                stoppen()
                tippt = false
                schreibt = true
            } label: {
                Label("Zahl auf dem Blatt schreiben", systemImage: "pencil.and.scribble").frame(minHeight: 44)
            }.accessibilityIdentifier("legeweg-blatt")
        }
    }

    private var material: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Deine Plättchen").font(.headline)
            if !bild.mengenPassen {
                let (a, b) = weg.aufgabe.runde.mengen
                Button("\(a) Kreise und \(b) Vierecke hinlegen") {
                    sende(.bereitstellen)
                }.frame(minHeight: 44).accessibilityIdentifier("legeweg-mengen")
            }
            Stepper("Kreise am Anfang · \(bild.kreise)", value: Binding(
                get: { bild.kreise }, set: { sende(.mengen($0, bild.ecken)) }
            ), in: 0...10)
            Stepper("Vierecke am Anfang · \(bild.ecken)", value: Binding(
                get: { bild.ecken }, set: { sende(.mengen(bild.kreise, $0)) }
            ), in: 0...10)
            darstellung
            Button {
                sende(.rückgängig)
            } label: {
                Label("Letzten Schritt mit Plättchen zurücknehmen", systemImage: "arrow.uturn.backward")
                    .frame(minHeight: 44)
            }
            .disabled(!weg.kannRückgängig).accessibilityIdentifier("legeweg-undo")
            if bild.mengenPassen {
                Group {
                    Button("Eins nach oben") { sende(.hoch) }.disabled(!bild.kannHoch)
                        .accessibilityIdentifier("legeweg-hoch")
                    Button("Eins nach unten") { sende(.runter) }.disabled(!bild.kannRunter)
                        .accessibilityIdentifier("legeweg-runter")
                    Button("Einen Kreis danebenlegen") { sende(.daneben) }.disabled(!bild.kannTrennen)
                        .accessibilityIdentifier("legeweg-daneben")
                    Button("Zurück zu den beiden Mengen") { sende(.zurück) }
                        .disabled(bild.verschoben == 0 && bild.daneben == 0)
                }
                .buttonStyle(.bordered).controlSize(.large)
            }
        }
    }

    private var darstellung: some View {
        VStack(alignment: .leading, spacing: 10) {
            Legefeld(ort: "Oben", anzahl: bild.oben, kreise: min(bild.oben, bild.kreise), markiert: 0)
            Legefeld(ort: "Unten", anzahl: bild.unten, kreise: max(0, -bild.verschoben), markiert: 0)
            if bild.daneben != 0 {
                Legefeld(ort: "Daneben", anzahl: bild.daneben, kreise: bild.daneben, markiert: 0)
            }
        }
    }

    private func anhören(_ text: String) {
        if weg.vorlesen || weg.abgabe != nil { hören(text) }
        else { senden(.vorlesen, text) }
    }

    private func sende(_ a: Legeweg.Aktion) {
        tippt = false
        senden(a, nil)
    }

    private var hilfen: some View {
        VStack(alignment: .leading, spacing: 10) {
            if weg.tipp {
                Text(weg.aufgabe.hinweis)
                if ton { Button("Tipp hören") { anhören(weg.aufgabe.hinweis) }.frame(minHeight: 44) }
            } else {
                Button("Tipp zeigen") { sende(.tipp) }.frame(minHeight: 44)
                    .accessibilityIdentifier("legeweg-tipp")
            }
            anleitung(.zehn)
            anleitung(.gleich)
            if weg.vorgezeigt {
                let (a, b) = weg.aufgabe.runde.mengen
                Text("So geht ein Weg").font(.headline)
                Text("Die umrandeten Vierecke wechseln von unten nach oben.")
                Legefeld(ort: "Oben im Beispiel", anzahl: 10, kreise: a, markiert: 10 - a)
                Legefeld(ort: "Unten im Beispiel", anzahl: b - (10 - a), kreise: 0, markiert: 0)
                Text(weg.aufgabe.beispiel).accessibilityIdentifier("legeweg-demo")
                if ton { Button("Beispiel hören") { anhören(weg.aufgabe.beispiel) }.frame(minHeight: 44) }
            } else {
                Button("Einen Weg vormachen") { sende(.vormachen) }.frame(minHeight: 44)
                    .accessibilityIdentifier("legeweg-vormachen")
            }
            anleitung(.paarbeispiel)
        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.teal.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder private func anleitung(_ art: Legeweg.Hilfe) -> some View {
        if weg.hilfen.contains(art) {
            let p = art.vorlage(weg.aufgabe)
            let rand = art.umrandet(weg.aufgabe)
            let text = art.text(weg.aufgabe)
            VStack(alignment: .leading, spacing: 8) {
                Text(art == .paarbeispiel ? "Zwei gleiche Gruppen im Beispiel" :
                        (art == .gleich ? "So beginnst du mit zwei gleichen Gruppen" : "So beginnst du mit der Zehn"))
                    .font(.headline).accessibilityAddTraits(.isHeader)
                Text("Das ist ein Beispiel. Auf deinem Blatt ändert sich nichts.")
                    .font(.callout)
                Legefeld(ort: "Oben im Beispiel", anzahl: p.oben, kreise: min(p.oben, p.kreise), markiert: rand.oben)
                Legefeld(ort: "Unten im Beispiel", anzahl: p.unten, kreise: max(0, -p.verschoben), markiert: rand.unten)
                if p.daneben > 0 {
                    Legefeld(ort: "Daneben im Beispiel", anzahl: p.daneben, kreise: p.daneben, markiert: 0)
                }
                Text(verbatim: text).accessibilityIdentifier("legeweg-hilfe-" + art.rawValue)
                if ton {
                    Button("Diesen Schritt hören") { anhören(text) }
                        .accessibilityLabel("Diesen Schritt hören · " + art.titel).frame(minHeight: 44)
                }
            }
            .padding(10).background(.background, in: RoundedRectangle(cornerRadius: 10))
        } else {
            Button(art.titel) { sende(.hilfe(art)) }
                .frame(minHeight: 44).accessibilityIdentifier("legeweg-zeigen-" + art.rawValue)
        }
    }

    private func rückmeldung(_ e: Legeweg.Eintrag) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(e.aufgabe.runde.auftrag).font(.headline).accessibilityAddTraits(.isHeader)
            Text(e.kindtext).font(.title2.bold()).accessibilityFocused($fokus)
                .accessibilityIdentifier("legeweg-ergebnis")
            if bild.oben + bild.unten + bild.daneben > 0 { darstellung }
            if let frage = e.frageZumBild {
                Text(frage).font(.headline).accessibilityIdentifier("legeweg-rueckfrage")
            }
            Button("Diese Aufgabe nochmals") { sende(.nochmals) }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .accessibilityIdentifier("legeweg-nochmals")
            DisclosureGroup("Eintrag im Reisebuch") { Text(e.text) }.frame(minHeight: 44)
            if ton {
                Button("Rückmeldung hören") { hören(e.ansage) }
                    .frame(minHeight: 44)
            }
        }
    }
}

private struct Legefeld: View {
    let ort: String
    let anzahl: Int
    let kreise: Int
    let markiert: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(ort).font(.callout)
            ForEach(0..<2, id: \.self) { zeile in
                HStack(spacing: 6) {
                    ForEach(0..<5, id: \.self) { spalte in
                        let index = 5 * zeile + spalte
                        Image(systemName: index >= anzahl ? "square.dashed" :
                              (index < kreise ? "circle.fill" : "square.fill"))
                            .resizable().scaledToFit().frame(width: 22, height: 22)
                            .foregroundStyle(index >= anzahl ? Color.secondary : index < kreise ? .red : .blue)
                            .padding(4)
                            .overlay {
                                if index >= anzahl - markiert && index < anzahl {
                                    RoundedRectangle(cornerRadius: 6).stroke(Color.primary, lineWidth: 2)
                                }
                            }
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("\(ort) · \(anzahl) Plättchen, \(kreise) Kreise und \(anzahl - kreise) Vierecke. \(markiert) umrandet."))
    }
}
