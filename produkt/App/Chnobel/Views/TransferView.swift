import SwiftUI
import TaskEngine

/// Kein automatisches Urteil über eine Zeichnung, ein Gespräch oder eine
/// praktische Tätigkeit. Entwurf und Selbsteinschätzung bleiben auf der Seite.
@MainActor
struct TransferView: View {
    let aufgabe: Transferaufgabe
    var eintragen: ((Kapitelnotiz.Angabe) -> Void)? = nil
    @State private var lesefassungGeöffnet = false
    @State private var eigeneAngabe: Kapitelnotiz.Art?
    @State private var entwurf = Lernnotiz()
    @State private var weiter = Lernnotiz()
    @State private var garten = Gartenvergleich()
    @State private var prüfung = Transfervergleich()
    @State private var tippOffen = false
    @State private var lösungOffen = false
    @State private var schrift = false
    @State private var ton = Vorleseauftrag()
    @State private var wiedergabe: UUID?
    @State private var deutsch: String?
    @State private var sprache: String?
    @State private var fehlt = false
    @State private var hörprobe = Kapitelton()
    @State private var folge = Kapitelversuch()
    @State private var fragetipp = KapitelFragetipp()
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var fokus: String?

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text(aufgabe.titel).font(.largeTitle.bold()).accessibilityAddTraits(.isHeader)
                    Text(aufgabe.frage).font(.title3).lineSpacing(5)
                        .accessibilityIdentifier("transfer-frage")
                    sprechtasten(aufgabe.frage, titel: "Auftrag", id: "auftrag")
                    hörbeispiel
                    if fehlt { Tonhinweis() }
                    Bildhinweis(id: aufgabe.id)
                    if aufgabe.fach == .mathematik && aufgabe.stufe == 1 {
                        LegeprobeView(punkte: aufgabe.id == "mathematik-1-praxis-v1")
                    } else if aufgabe.fach == .mathematik && aufgabe.stufe == 2 {
                        PunktefeldView(mitZehnern: true)
                    }
                    Lernentwurf(notiz: $entwurf, abschnitt: .ersteIdee)
                    vergleich
                    rückblick
                    if let eintragen { eintrag(eintragen) }
                }
                .frame(maxWidth: 680, alignment: .leading).padding(20)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: tippOffen) { if tippOffen { verschiebe(scroll, "tipp") } }
            .onChange(of: lösungOffen) { if lösungOffen { verschiebe(scroll, "lösung") } }
            .onChange(of: fragetipp.sichtbar) {
                if fragetipp.sichtbar { verschiebe(scroll, "fragetipp") }
            }
            .onChange(of: prüfung.einschätzung) {
                fragetipp.zudecken()
                if prüfung.einschätzung == .selbst { verschiebe(scroll, "zweite") }
                else if prüfung.einschätzung != nil { verschiebe(scroll, "idee") }
            }
            .onChange(of: folge.begonnen) {
                if folge.begonnen { verschiebe(scroll, "zweite") }
            }
            .onChange(of: folge.sichtbar) {
                if let stufe = folge.sichtbar { verschiebe(scroll, "folge-" + String(stufe.rawValue)) }
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .safeAreaInset(edge: .bottom) {
            if wiedergabe != nil {
                Button(action: anhalten) {
                    Label(hörprobe.wartet ? "Ton wird vorbereitet · Abbrechen" : "Ton stoppen", systemImage: "stop.fill")
                        .frame(maxWidth: .infinity, minHeight: 44)
                }.buttonStyle(.bordered).padding(.horizontal).background(.regularMaterial)
                    .accessibilityIdentifier("transfer-stopp")
            }
        }
        .task(id: wiedergabe) {
            guard let nr = wiedergabe else { return }
            await ton.bisTonende()
            guard !Task.isCancelled, nr == wiedergabe else { return }
            hörprobe.unterbrechen()
            wiedergabe = nil
        }
        .navigationTitle(aufgabe.fach.titel)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            let id = await ton.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            deutsch = id
            if aufgabe.hörtext != nil {
                let sprachen = aufgabe.fach == .englisch ? ["en-GB", "en-US"] : ["fr-CH", "fr-FR"]
                let zweite = await ton.stimme(für: sprachen)
                guard !Task.isCancelled else { return }
                sprache = zweite
                if zweite == nil { hörprobe.stimmeFehlt() }
            }
        }
        .onDisappear { anhalten(); fragetipp.zudecken(); folge.zudecken() }
        .onChange(of: schrift) { if schrift { lesefassungGeöffnet = true } }
        .onChange(of: phase) { if phase != .active { anhalten(); fragetipp.zudecken(); folge.zudecken() } }
    }

    private func eintrag(_ speichern: @escaping (Kapitelnotiz.Angabe) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Divider()
            Text("Deine Jahresbilanz").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Du kannst eine eigene Angabe ins Reisebuch eintragen. Erwachsene können sie und die unten angezeigten Hilfen zu beiden Fragen lesen und exportieren. Deine Zeichnungen und Texte bleiben auf dieser Seite.")
            ForEach(Kapitelnotiz.Art.allCases, id: \.self) { art in
                Button {
                    eigeneAngabe = eigeneAngabe == art ? nil : art
                } label: {
                    Label(art.text, systemImage: eigeneAngabe == art ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }
                .accessibilityAddTraits(eigeneAngabe == art ? .isSelected : [])
                .accessibilityIdentifier("kapitel-angabe-" + art.rawValue)
            }
            if let art = eigeneAngabe {
                let eintrag = Kapitelnotiz.Angabe(id: aufgabe.id, art: art, tipp: prüfung.tippGenutzt,
                      beispiel: prüfung.beispielGesehen, mitgelesen: lesefassungGeöffnet || schrift,
                      ton: hörprobe.stand, folgehilfe: folge.genutzt,
                      fragetipp: fragetipp.geöffnet)
                Text(eintrag.hilfen).font(.callout)
                Button("Angabe eintragen und schliessen") {
                    anhalten()
                    speichern(eintrag)
                }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("kapitel-eintragen")
            }
        }
        .privacySensitive()
    }

    private func verschiebe(_ scroll: ScrollViewProxy, _ ziel: String) {
        scroll.scrollTo(ziel, anchor: .center)
        fokus = ziel
    }

    private func vorlesen(_ text: String, _ id: String) {
        guard phase == .active else { return }
        fehlt = false
        hörprobe.unterbrechen()
        let nr = UUID()
        wiedergabe = nr
        ton.sprich(text, stimmenID: id) {
            guard wiedergabe == nr else { return }
            fehlt = true
            wiedergabe = nil
        }
    }

    private func anhalten() {
        hörprobe.unterbrechen()
        wiedergabe = nil
        ton.stoppe()
    }

    // Einzelne Abschnitte sind auch dann bedienbar, wenn nur eine der
    // beiden Sprachen installiert ist. Kein Wechsel zur falschen Stimme.
    @ViewBuilder private func sprechtasten(_ text: String, titel: String, id: String) -> some View {
        let teile = aufgabe.sprechstücke(text)
        ForEach(teile.indices, id: \.self) { i in
            let teil = teile[i]
            let stimme = teil.sprache == .deutsch ? deutsch : sprache
            let beginn = teile.count == 1 ? titel : "\(titel) · Teil \(i + 1) · \(teil.sprache.titel)"
            if let stimme, teil.text.contains(where: { $0.isLetter || $0.isNumber }) {
                Button {
                    vorlesen(Reisekarte.sprechtext(teil.text, fach: aufgabe.fach), stimme)
                } label: {
                    Label(beginn + " hören", systemImage: "speaker.wave.2")
                        .multilineTextAlignment(.leading)
                }
                .frame(minHeight: 44)
                .accessibilityIdentifier("transfer-ton-\(id)-\(i)")
            }
        }
    }

    private func beispielton(_ text: String?, _ stimme: String?, _ klang: Musikbeispiel?) {
        guard phase == .active, let id = hörprobe.beginnen() else { return }
        fehlt = false
        wiedergabe = id
        let start: @MainActor @Sendable () -> Void = {
            guard wiedergabe == id else { return }
            hörprobe.antwort(id, gestartet: true)
        }
        let fehler: @MainActor @Sendable () -> Void = {
            guard wiedergabe == id else { return }
            hörprobe.antwort(id, gestartet: false)
            wiedergabe = nil
            fehlt = true
        }
        if let text, let stimme {
            ton.sprich(text, stimmenID: stimme, gestartet: start, fehlt: fehler)
        } else if let klang {
            ton.spielen({ klang.wav }, gestartet: start, fehlt: fehler)
        } else {
            fehler()
        }
    }

    @ViewBuilder private var hörbeispiel: some View {
        if let text = aufgabe.hörtext {
            if let sprache {
                Button(aufgabe.fach.titel + " hören") { beispielton(text, sprache, nil) }
                    .disabled(hörprobe.wartet)
                    .buttonStyle(.bordered).accessibilityIdentifier("transfer-sprache")
                    .frame(minHeight: 44)
            }
            DisclosureGroup("Mitlesen", isExpanded: $schrift) {
                Text(text).font(.title3).fixedSize(horizontal: false, vertical: true)
                    .environment(\.locale, Locale(identifier: aufgabe.fach == .englisch ? "en_GB" : "fr_CH"))
            }.frame(minHeight: 44).accessibilityIdentifier("transfer-mitlesen")
        } else if let klang = Musikbeispiel.beispiel(id: aufgabe.id) {
            Button("Klangfolge hören") {
                beispielton(nil, nil, klang)
            }.buttonStyle(.bordered).frame(minHeight: 44)
                .disabled(hörprobe.wartet).accessibilityIdentifier("transfer-klang")
            DisclosureGroup("Klangfolge lesen", isExpanded: $schrift) {
                Text(klang.spur).font(.title3).fixedSize(horizontal: false, vertical: true)
            }.frame(minHeight: 44).accessibilityIdentifier("transfer-mitlesen")
        }
        if !hörprobe.wartet, let beleg = hörprobe.stand {
            Text(beleg.anzeige).font(.callout).accessibilityIdentifier("transfer-tonstatus")
        }
    }

    private var vergleich: some View {
        VStack(alignment: .leading, spacing: 14) {
            Button(tippOffen ? "Tipp zudecken" : "Tipp öffnen") {
                anhalten()
                prüfung.tipp()
                tippOffen.toggle()
            }.frame(minHeight: 44).accessibilityIdentifier("transfer-tipp-taste")
            if tippOffen {
                hinweis("Tipp", aufgabe.tipp, "tipp")
                if aufgabe.id == "mathematik-5-garten-v1" {
                    GartenView(entwurf: $garten, zaun: true)
                }
            }
            Text("Prüfe deinen Weg").font(.headline).accessibilityAddTraits(.isHeader)
            Text(aufgabe.prüfpunkt).font(.title3)
            sprechtasten(aufgabe.prüfpunkt, titel: "Prüfpunkt", id: "pruefpunkt")
            Button(lösungOffen ? "Beispiel zudecken" : "Mit einem Beispiel vergleichen") {
                anhalten()
                prüfung.vergleichen()
                lösungOffen.toggle()
            }
            .frame(minHeight: 44).buttonStyle(.borderedProminent)
            .accessibilityIdentifier("transfer-lösung-taste")
            if lösungOffen { hinweis("Ein möglicher Weg", aufgabe.beispiel, "lösung") }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }

    private func hinweis(_ titel: String, _ text: String, _ id: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(titel).font(.headline)
            Text(text).font(.title3).lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityFocused($fokus, equals: id)
                .accessibilityIdentifier("transfer-" + id)
            sprechtasten(text, titel: titel, id: id)
        }.id(id)
    }

    private var rückblick: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Wie ging es dir?").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            Text("Du entscheidest selbst. Chnobel vergibt hier keine Punkte. Deine Wahl bleibt nur auf dieser Seite.")
                .foregroundStyle(.secondary)
            ForEach(Transfervergleich.Einschätzung.allCases, id: \.self) { wahl in
                let aktiv = prüfung.einschätzung == wahl
                Button {
                    anhalten()
                    prüfung.wählen(wahl)
                    if wahl == .selbst { folge.beginnen() }
                } label: {
                    Label(wahl.rawValue, systemImage: aktiv ? "checkmark.circle.fill" : "circle")
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
                .accessibilityAddTraits(aktiv ? .isSelected : [])
                .accessibilityIdentifier(wahl == .selbst ? "transfer-selbst" :
                    wahl == .gestützt ? "transfer-gestuetzt" :
                    wahl == .unsicher ? "transfer-unsicher" : "transfer-ueben")
            }
            if prüfung.einschätzung != .selbst,
               let idee = prüfung.vorschlag(zu: aufgabe, tippOffen: tippOffen, beispielOffen: lösungOffen) {
                hinweis("Probier das", idee, "idee")
            }
            if let frage = aufgabe.fragetipp {
                Button(fragetipp.sichtbar ? "Frage zudecken" : "Tipp als Frage öffnen") {
                    guard phase == .active else { return }
                    anhalten()
                    fragetipp.wechseln(für: aufgabe)
                    if !fragetipp.sichtbar { fokus = "fragetipp-taste" }
                }
                .frame(minHeight: 44).buttonStyle(.bordered)
                .accessibilityFocused($fokus, equals: "fragetipp-taste")
                .accessibilityIdentifier("transfer-fragetipp-taste")
                if fragetipp.sichtbar {
                    hinweis("Tipp als Frage", frage, "fragetipp")
                }
            }
            if folge.begonnen {
                neueFrage
            } else {
                Button {
                    anhalten()
                    folge.beginnen()
                } label: {
                    Label("Neue Frage ausprobieren", systemImage: "arrow.right.circle")
                        .frame(minHeight: 44)
                }.buttonStyle(.bordered).accessibilityIdentifier("transfer-neu")
            }
        }
        .privacySensitive()
    }

    private var neueFrage: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Neue Frage").font(.title2.bold()).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($fokus, equals: "zweite").id("zweite")
            if prüfung.tippGenutzt || prüfung.beispielGesehen || fragetipp.geöffnet {
                Text("Bei der ersten Aufgabe war eine Hilfe offen. Probier jetzt deinen eigenen Weg.")
            }
            Text(aufgabe.weiter).font(.title3).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("transfer-folgefrage")
            sprechtasten(aufgabe.weiter, titel: "Neue Frage", id: "folgefrage")
            Lernentwurf(notiz: $weiter, abschnitt: .weitereIdee)
            if let s = Kapitelschritt.für(aufgabe) {
                if folge.zeigt(.tipp) { hinweis("Tipp zur neuen Frage", s.tipp, "folge-1") }
                if folge.zeigt(.schritt) { hinweis("Erster Schritt", s.schritt, "folge-2") }
                if folge.zeigt(.beispiel) {
                    hinweis("Ein möglicher Weg", s.beispiel, "folge-3")
                    Text("So prüfst du deinen Weg").font(.headline)
                    Text(s.prüfpunkt).font(.body).accessibilityIdentifier("transfer-folge-pruefen")
                    sprechtasten(s.prüfpunkt, titel: "Neue Prüffrage", id: "folge-pruefen")
                    Text("Deine Idee darf anders aussehen. Vergleiche sie mit der Prüffrage.")
                }
                if let nächste = folge.nächste {
                    Button {
                        guard phase == .active, nächste == folge.nächste else { return }
                        anhalten()
                        folge.weiter()
                    } label: {
                        Text(nächste == .tipp ? "Tipp zur neuen Frage" :
                                nächste == .schritt ? "Ersten Schritt anschauen" : "Mit einem Weg vergleichen")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }.buttonStyle(.bordered).accessibilityIdentifier("transfer-folge-hilfe")
                }
                if folge.sichtbar != nil {
                    Button("Hilfen zudecken") {
                        anhalten()
                        folge.zudecken()
                        fokus = "zweite"
                    }.frame(minHeight: 44).accessibilityIdentifier("transfer-folge-zu")
                }
            }
        }
        .padding(16).frame(maxWidth: .infinity, alignment: .leading)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct Bildhinweis: View {
    let id: String
    @ViewBuilder var body: some View {
        switch id {
        case "nmg-2-praxis-v1":
            HStack(spacing: 22) {
                eis(klein: false)
                eis(klein: true)
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Zuerst ein grosser Eiswürfel. Dann ein kleiner Eiswürfel mit einer Wasserpfütze.")
        case "nmg-3-praxis-v1":
            HStack(spacing: 12) {
                schatten(früh: true)
                schatten(früh: false)
            }.accessibilityElement(children: .ignore)
                .accessibilityLabel("Um 9 Uhr langer Schatten links, um 12 Uhr kurzer Schatten rechts.")
        case "nmg-5-praxis-v1":
            karte("Früher", ["Wiese", "Weg", "Schule"])
            karte("Heute", ["Haus", "Weg", "Grössere Schule"])
        case "sport-3-praxis-v1":
            karte("Ballübergabe", ["Start", "Wechselzone", "Ziel"])
        case "sport-4-praxis-v1", "sport-1-praxis-v1":
            let pass = id == "sport-4-praxis-v1"
            GeometryReader { feld in
                let breite = feld.size.width
                let höhe = feld.size.height
                let mitte = breite * 0.5
                let rand = breite * 0.18
                let y = höhe * 0.16
                if pass {
                    Path { weg in
                        weg.move(to: CGPoint(x: rand, y: y))
                        weg.addLine(to: CGPoint(x: mitte, y: höhe - y))
                        weg.addLine(to: CGPoint(x: breite - rand, y: y))
                    }
                    .stroke(.secondary, style: StrokeStyle(lineWidth: 2, dash: [5, 5]))
                }
                marker(pass ? "B" : "Insel").position(x: rand, y: y)
                marker(pass ? "C" : "Insel").position(x: breite - rand, y: y)
                marker(pass ? "D" : "Stein")
                    .position(x: pass ? (rand + mitte) / 2 : mitte, y: höhe / 2)
                marker(pass ? "A" : "Start").position(x: mitte, y: höhe - y)
            }
            .frame(height: 200)
            .background(.background, in: RoundedRectangle(cornerRadius: 12))
            .accessibilityHidden(true)
        default: EmptyView()
        }
    }

    private func marker(_ text: String) -> some View {
        Text(text).font(.system(size: 19, weight: .bold)).padding(7)
            .background(.background, in: Capsule())
            .overlay(Capsule().stroke(.primary, lineWidth: 2))
    }

    private func eis(klein: Bool) -> some View {
        VStack {
            ZStack(alignment: .bottom) {
                Ellipse().stroke(.primary, lineWidth: 2).frame(height: 32)
                if klein { Ellipse().fill(.blue.opacity(0.5)).frame(width: 64, height: 19) }
                RoundedRectangle(cornerRadius: 6).fill(.cyan.opacity(0.4))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(.primary, lineWidth: 2))
                    .frame(width: klein ? 24 : 50, height: klein ? 24 : 50).padding(.bottom, 12)
            }.frame(height: 75, alignment: .bottom)
            Text(klein ? "Danach" : "Zuerst")
        }
    }

    private func schatten(früh: Bool) -> some View {
        VStack {
            ZStack(alignment: .bottom) {
                Rectangle().fill(.primary).frame(width: 5, height: 64)
                Rectangle().fill(.secondary).frame(width: früh ? 55 : 25, height: 6)
                    .offset(x: früh ? -27.5 : 12.5)
            }.frame(maxWidth: .infinity)
            Text(früh ? "9 Uhr" : "12 Uhr")
        }
    }

    private func karte(_ titel: String, _ felder: [String]) -> some View {
        VStack(alignment: .leading) {
            Text(titel).font(.headline)
            HStack(spacing: 2) {
                ForEach(felder, id: \.self) { name in
                    Text(name).font(.body.bold()).multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .padding(.vertical, 6)
                        .background(Color.accentColor.opacity(name == "Wechselzone" ? 0.3 : 0.1))
                        .overlay(Rectangle().stroke(Color.primary, lineWidth: 1))
                }
            }
        }
    }
}
