import AVFoundation
import Combine
import PencilKit
import SwiftUI
import TaskEngine

@MainActor
private struct Heftschalter: View {
    let titel, symbol, kennung: String
    @Binding var offen: Bool

    var body: some View {
        Button { offen.toggle() } label: {
            HStack(spacing: 12) {
                Label(titel, systemImage: symbol).font(.headline).multilineTextAlignment(.leading)
                Spacer(minLength: 4)
                Image(systemName: offen ? "chevron.up" : "chevron.down")
                    .foregroundStyle(Color.accentColor).accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(Text(offen ? "Geöffnet" : "Geschlossen"))
        .accessibilityIdentifier(kennung)
    }
}

/// Das Prüfheft liegt in der Lernreise und teilt deren Schreibsperre, Pausen,
/// Gerätezeit, Abbruch bei Speicherfehlern und das lokale Bildprofil.
@MainActor
struct PrüfheftView: View {
    let heft: Lernreise
    let ton: Lernstimmen
    let üben: (String) -> Void
    let starten: (Lernreise.Aktion) -> Void
    let lernen: (Lernlektion) -> Void
    let anwenden: (Transferaufgabe) -> Void
    let prüfen: (Jahresauftrag) -> Void
    @State private var offen = false
    let frei: (Freifrage) -> Void
    @State private var fach: Reisefach?

    private func fachübersicht(_ fach: Reisefach) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { t in
            let jetzt = Int64(t.date.timeIntervalSince1970)
            if let bilanz = Jahresbilanz(heft: heft, fach: fach, jetzt: jetzt, auswahl: .mitAnwendung) {
                FachbilanzView(bilanz: bilanz, ton: ton, üben: üben,
                               termine: heft.lektionen.plan(heft.kanton, heft.stufe, jetzt: jetzt), starten: starten, lernen: lernen, anwenden: anwenden,
                               mappe: heft.jahresmappe, prüfen: prüfen, frei: frei, protokoll: heft.freiheft) {
                    if let aktuell = Jahresbilanz(heft: heft, fach: fach, auswahl: .mitAnwendung) {
                        starten(aktuell.start)
                    }
                }
            } else {
                Text("Diese Fragen konnten nicht geladen werden. Du kannst die Lernseiten weiter benutzen.")
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Heftschalter(titel: "Lernchecks und Jahresbilanz", symbol: "list.clipboard",
                         kennung: "pruefheft-oeffnen", offen: $offen)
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
                            fachübersicht(f)
                        }
                    }
                }
                .padding(.top, 10)
            }
        }
        .padding(14)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .privacySensitive()
    }
}

@MainActor
private struct FachbilanzView: View {
    let bilanz: Jahresbilanz
    let ton: Lernstimmen
    let üben: (String) -> Void
    let termine: [Lektionsheft.Vorschlag]
    let starten: (Lernreise.Aktion) -> Void
    let lernen: (Lernlektion) -> Void
    let anwenden: (Transferaufgabe) -> Void
    let mappe: Jahresmappe
    let prüfen: (Jahresauftrag) -> Void
    let frei: (Freifrage) -> Void
    let protokoll: Freiheft
    let modulstart: () -> Void

    @State private var eingabenOffen = false
    @State private var abschnitte = Set<String>()

    @ViewBuilder private var eigeneAntwort: some View {
        Heftschalter(titel: "Selbst antworten · ohne Auswahl", symbol: "text.cursor",
                     kennung: "frei-fach-" + bilanz.pfad.fach.rawValue, offen: $eingabenOffen)
        if eingabenOffen {
            VStack(alignment: .leading, spacing: 12) {
                Text("Schreibe eine Zahl oder ein Wort. Du kannst Tipps holen. Diese Aufgabe zählt getrennt vom Modultest.")
                ForEach(Freifrage.angebot(bilanz.pfad)) { frage in
                    let ort = bilanz.pfad.kanton
                    Button { frei(frage) } label: {
                        Label(frage.titel, systemImage: "pencil.line")
                            .multilineTextAlignment(.leading).frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("frei-oeffnen-" + frage.id)
                    if let b = protokoll.letztes(frage.id, ort: ort) {
                        Text(b.text).font(.callout)
                    }
                    Text(protokoll.hinweis(frage.id, ort: ort)).font(.callout)
                }
            }
        }
    }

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
                if let plan = bilanz.vorschlag.plan {
                    Text(plan.wechsel).font(.callout).accessibilityIdentifier("modul-wechsel")
                }
            }
            Button {
                modulstart()
            } label: {
                Text(bilanz.pause == nil ? "Modultest starten" : "Modultest fortsetzen").frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("pruefheft-start-" + bilanz.pfad.fach.rawValue)
            ForEach(bilanz.abschnitte) { stand in
                abschnitt(stand)
            }
            Divider()
            eigeneAntwort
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
            Divider()
            Jahresliste(pfad: bilanz.pfad, mappe: mappe, prüfen: prüfen)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
    }

    @ViewBuilder private func abschnitt(_ stand: Jahresbilanz.Abschnitt) -> some View {
        let offen = Binding(get: { abschnitte.contains(stand.id) }, set: { wert in
            if wert { abschnitte.insert(stand.id) }
            else { ton.stoppen(); abschnitte.remove(stand.id) }
        })
        Heftschalter(titel: stand.ziel.titel, symbol: "list.bullet.rectangle",
                     kennung: "pruefheft-abschnitt-" + stand.id, offen: offen)
        if offen.wrappedValue {
            VStack(alignment: .leading, spacing: 12) {
                Text(stand.hinweis)
                if let blick = Modulrückblick(stand) {
                    if bilanz.pause?.karte?.id == blick.frage.id && bilanz.pause?.abgabe == nil {
                        Text("Diese Frage ist gerade offen. Nach dem Antworten kannst du deine frühere Wahl vergleichen.")
                    } else {
                        Modulrückschau(blick: blick, ausgelassen: stand.plan?.zuletztÜbersprungen == true, ton: ton)
                            .id("blick-" + blick.frage.id + "-" + String(stand.abgaben))
                    }
                }
                if let plan = stand.plan, plan.übersprungen > 0 {
                    Text("Hier übersprungen · \(plan.übersprungen). Das zählt nicht als Antwort.")
                }
                if let früher = stand.ausAnderemKanton {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Auch geübt · " + früher.kanton.rawValue).font(.headline)
                        if früher.zeit > 0 {
                            Text(Date(timeIntervalSince1970: TimeInterval(früher.zeit)), style: .date)
                        } else { Text("Zeit unbekannt") }
                        Text(früher.karte.frage)
                        Text(früher.mitTipp ? "Der Kartentipp war offen." : "Der Kartentipp blieb zu.")
                        Text("Diese frühere Wahl bleibt im anderen Kanton und zählt hier nicht mit.")
                    }.font(.callout)
                }
                if stand.abgaben > 0 {
                    Text("Verschiedene Fragen \(stand.varianten) · Bestätigte Wahlen \(stand.abgaben)")
                    Text("Passende Wahlen mit Kartentipp \(stand.passendMitTipp) · Ohne Kartentipp \(stand.passendOhneKartentipp)")
                }
                if Zielweg.finden(stand.id) != nil {
                    Button { üben(stand.id) } label: {
                        Label("Diesen Abschnitt üben", systemImage: "signpost.right.and.left.fill")
                            .frame(minHeight: 44).multilineTextAlignment(.leading)
                    }.accessibilityIdentifier("modul-ueben-" + stand.id)
                }
                Text("Lektionscheck").font(.headline)
                Text("Probiere «Selbst probieren» auf einer Lernseite aus. Halte deinen Weg fest, bevor du vergleichst.")
                ForEach(stand.ziel.lektionen) { lektion in
                    Button {
                        lernen(lektion)
                    } label: {
                        let teil = termine.first { $0.id == lektion.id }?.eintrag.angabe.einstieg.titel
                        Label(lektion.titel + (teil.map { " · " + $0 } ?? ""), systemImage: "book").frame(minHeight: 44)
                            .multilineTextAlignment(.leading)
                    }
                    .accessibilityIdentifier("pruefheft-lektion-" + lektion.id)
                    if let punkt = termine.first(where: { $0.id == lektion.id }) {
                        Text("Deine letzte Angabe · " + punkt.eintrag.angabe.text).font(.headline)
                        Text(punkt.einstiegstext).font(.callout)
                        Text(punkt.text).font(.callout)
                    }
                }
                if let aktion = bilanz.einzelfrage(stand.id) {
                    Text(stand.grund)
                    if let plan = stand.plan {
                        Text(plan.wechsel).font(.callout)
                        if let ab = plan.fälligAb {
                            let termin = Date(timeIntervalSince1970: TimeInterval(ab))
                            Text("Wiederholen ab " + termin.formatted(date: .abbreviated, time: .standard)).font(.callout)
                        }
                    }
                    Button(stand.schonGezeigt ? "Eine Frage wiederholen" : "Eine Frage ausprobieren") {
                        starten(aktion)
                    }.buttonStyle(.bordered).frame(minHeight: 44)
                    .accessibilityIdentifier("pruefheft-einzeln-" + stand.id)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 10)
        }
    }
}

@MainActor
private struct Modulrückschau: View {
    let blick: Modulrückblick
    let ausgelassen: Bool
    let ton: Lernstimmen
    @State private var offen = false

    var body: some View {
        let a = blick.antwort
        let karte = a.karte
        Heftschalter(titel: "Letzte bestätigte Wahl anschauen", symbol: "clock.arrow.circlepath",
                     kennung: "modul-rueckblick-" + blick.frage.abschnitt, offen: $offen)
        if offen {
            VStack(alignment: .leading, spacing: 12) {
                if ausgelassen { Text("Du hast danach eine Frage ausgelassen. Hier siehst du die Antwort von davor.") }
                Text(karte.frage).font(.headline)
                Text("Deine Wahl · " + blick.wahl).accessibilityIdentifier("modul-alte-wahl")
                if !a.passt {
                    Text("Passende Antwort · " + blick.lösung).font(.headline)
                        .accessibilityIdentifier("modul-alte-loesung")
                }
                ModulantwortTon(a: a, ton: ton)
                Text(karte.grund).accessibilityLabel(Text(karte.sprechtext(karte.grund)))
                ton.tasten("Erklärung hören", karte.grund, karte)
                GegenfrageView(frage: blick.frage, antwort: a, ton: ton)
            }
            .onDisappear { ton.stoppen() }
        }
    }
}

@MainActor
struct ModulantwortTon: View {
    let a: Lernreise.Antwort
    let ton: Lernstimmen
    @State private var stimmwahl = false

    var body: some View {
        let plätze: [Kartenstimme.Teil] = [.erste, .zweite, .dritte]
        let felder = a.karte.lesefelder(tipp: false).filter {
            $0.id == .auftrag || $0.id == .lesetext ||
            $0.id == plätze[a.wahl] || $0.id == plätze[a.karte.richtig]
        }
        return DisclosureGroup(isExpanded: $stimmwahl) {
            ForEach(felder) { feld in
                let titel = feld.id == plätze[a.wahl] ? "Deine Wahl" :
                    (feld.id == plätze[a.karte.richtig] ? "Passende Antwort" : feld.id.titel)
                ton.taste(titel + " hören", feld.gesprochen, feld.sprache)
            }
            Button("Ton stoppen", action: ton.stoppen).frame(minHeight: 44)
            if ton.fehlt { Tonhinweis() }
        } label: {
            Label("Frage und Wahl hören", systemImage: "ear").frame(minHeight: 44)
        }.onChange(of: stimmwahl) { if !stimmwahl { ton.stoppen() } }
    }
}

// Diese Erklärung kommt vom Kind. Sie bleibt in der View und verändert weder
// die bestätigte Wahl noch die Empfehlung für den nächsten Modultest.
@MainActor
struct GegenfrageView: View {
    let frage: Modulfrage
    let antwort: Lernreise.Antwort
    let ton: Lernstimmen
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
                if let schritt = frage.prüfschritt(für: antwort) {
                    Text("Prüfe deine Wahl").font(.headline).accessibilityAddTraits(.isHeader)
                    Text(schritt)
                        .accessibilityLabel(Text(antwort.karte.sprechtext(schritt)))
                        .accessibilityIdentifier("modul-pruefschritt")
                    ton.tasten("Hinweis hören", schritt, antwort.karte)
                }
                Text("Was ist passiert?").font(.headline)
                Text("Du darfst wählen oder die kleine Frage direkt probieren. Diese Angabe bleibt hier.")
                ForEach(Anlass.allCases, id: \.self) { wahl in
                    Button {
                        ton.stoppen()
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
            ton.tasten("Kleine Frage hören", frage.anschluss, antwort.karte)
            Lernentwurf(notiz: $notiz)
            Button(vergleich ? "Vergleich zudecken" : "Meinen Weg vergleichen") {
                ton.stoppen()
                vergleich.toggle()
            }
            .frame(minHeight: 44).accessibilityIdentifier("modul-vergleichen")
            if vergleich {
                Text(frage.vergleich).font(.title3)
                    .accessibilityLabel(Text(antwort.karte.sprechtext(frage.vergleich)))
                    .accessibilityIdentifier("modul-vergleich")
                Text("Vergleiche selbst. Deine Erklärung kann auch anders lauten.")
                ton.tasten("Vergleich hören", frage.vergleich, antwort.karte)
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
            ton.tasten("Tipp hören", antwort.karte.tipp, antwort.karte)
        case .schritt:
            Text(antwort.karte.tipp)
            ton.tasten("Tipp hören", antwort.karte.tipp, antwort.karte)
            if let hilfe = frage.hilfe {
                Text(hilfe.beispiel).font(.headline)
                ton.tasten("Beispiel hören", hilfe.beispiel, antwort.karte)
            }
        case .zeigen:
            Text("Probiere die kleine Frage, bevor du den Vergleich öffnest.")
        }
    }
}

/// Ein Jahresauftrag ist eine eigene Tätigkeit. Frühere Modulwahlen und
/// Selbstauskünfte zum Kapitel bleiben in ihren ursprünglichen Abschnitten.
@MainActor
private struct Jahresliste: View {
    let pfad: Lernpfad
    let mappe: Jahresmappe
    let prüfen: (Jahresauftrag) -> Void

    var body: some View {
        Text("Jahresauftrag · Ausprobieren und erklären")
            .font(.headline).accessibilityAddTraits(.isHeader)
        Text("Zeig deinen Weg. Kontrolliere eine andere Situation und probiere nach einer Pause eine neue Aufgabe.")
        ForEach(Jahresauftrag.angebote(pfad)) { a in
            VStack(alignment: .leading, spacing: 10) {
                Text(a.titel).font(.headline)
                Text(a.kriterium)
                if let b = mappe.letzter(a, in: pfad.kanton) {
                    Text(b.ergebnis).font(.callout)
                        .accessibilityIdentifier("jahr-stand-" + a.bezug)
                    if let offen = b.offeneErsteEinschätzung { Text(offen).font(.callout) }
                    if let note = b.angabe { Text("Dein Vergleich · " + note.text) }
                    let jetzt = Int64(Date().timeIntervalSince1970)
                    if let schritt = b.zweiterSchritt { Text(schritt).font(.callout) }
                    if let rat = mappe.terminhinweis(b.id, jetzt: jetzt) {
                        if let ab = rat.zeit {
                            Text("Wieder ab " + Date(timeIntervalSince1970: TimeInterval(ab))
                                .formatted(date: .abbreviated, time: .standard)).font(.callout)
                        } else { Text(rat.text).font(.callout) }
                    }
                    if let zweite = b.rückblick { Text("Beim neuen Auftrag · " + zweite.text) }
                }
                Button { prüfen(a) } label: {
                    Label("Jahresauftrag öffnen", systemImage: "text.badge.checkmark")
                        .frame(minHeight: 44)
                }
                .accessibilityLabel("Jahresauftrag öffnen · " + a.titel)
                .accessibilityIdentifier("jahr-öffnen-" + a.bezug)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(pfad.fach.farbe.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

@MainActor
struct Jahresbericht: View {
    let mappe: Jahresmappe
    var body: some View {
        DisclosureGroup("Jahresaufträge · \(mappe.blätter.count) begonnene Versuche") {
            Text("Hier stehen die letzten 20 begonnenen Versuche. Wenn du «Jahresaufträge» auswählst, enthält die Datei alle begonnenen Versuche. Ein eigener Weg, eine Zeichnung oder ein Vortrag werden nicht automatisch geprüft.")
                .font(.callout)
            ForEach(mappe.blätter.suffix(20).reversed()) { b in
                VStack(alignment: .leading, spacing: 8) {
                    Divider()
                    Text(b.abgabe == nil ? "Begonnen" : "Kontrollfrage bestätigt").font(.headline)
                    Text(b.zeitangabe { $0.formatted() })
                    Text(b.bericht).lineSpacing(4)
                    if let bezug = b.aufgabe.nachweis(b.id.ort) {
                        Text(bezug.einordnung).font(.footnote)
                        DisclosureGroup("Woher kommt der Bezug?") {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(bezug.hinweis)
                                Text("Jahresauftrag · " + bezug.titel).font(.headline)
                                Text(bezug.prüfpunkt)
                                Text("Verwandtes Kapitel · " + bezug.kapitel).font(.headline)
                                Text(bezug.kapitelziel)
                                Text(bezug.kapitelgrenze)
                                if let m = Mappenvergleich(b.aufgabe, ort: b.id.ort) {
                                    Text("Freiwillige Zusatzübung · Eine Mappe für zwei Gruppen").font(.headline)
                                    Text("Im Jahresauftrag geht es um den Schutz der Karte und die Wiederverwendung eines Rahmens. In der Zusatzübung vergleicht ihr zwei Transportpläne. Wie viel Geld bleibt übrig? Was landet im Abfall? Wer braucht die Mappe als Nächstes? Diese drei Fragen gehören zum Teilbezug \(m.code) im 2. Zyklus. Die App speichert weder die Teilnahme noch das Ergebnis dieser Übung.")
                                    Text(verbatim: "Kompetenz im Lehrplan\n" + m.quelle).font(.footnote)
                                    Text(verbatim: "Ausgabe " + m.ausgabe + " · Abruf 2026-12-30 · PDF-Blatt " +
                                         m.seiten.map(String.init).joined(separator: ", ") + "\n" + m.pdf).font(.footnote)
                                }
                                ForEach(bezug.marken.indices, id: \.self) { i in Text(bezug.marken[i]) }
                                Text("Lehrplanquellen").font(.headline)
                                ForEach(bezug.funde.indices, id: \.self) { i in
                                    Text(verbatim: bezug.funde[i]).font(.footnote)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }.accessibilityIdentifier("jahr-bezug-" + b.id.id)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }.accessibilityIdentifier("jahr-bericht")
    }
}

@MainActor
struct JahresblattView: View {
    let aufgabe: Jahresauftrag
    let heft: Lernreise
    let beschäftigt: Bool
    let verfügbar: Bool
    let senden: (Jahresmappe.Kennung, Jahresmappe.Schritt) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @Environment(\.dynamicTypeSize) private var schrift
    @State private var rückkehr: Jahresmappe.Kennung?
    @State private var generation = UUID()
    @State private var entwurf = Lernnotiz()
    @State private var ideenrunde: Jahresvergleich?
    @State private var mappenrunde: Mappenvergleich?
    @State private var mappenbeispiel = false
    @AccessibilityFocusState private var ideenFokus: String?
    @State private var später = Lernnotiz()
    @State private var rückschauOffen = false
    @State private var rückblickTonOffen = false
    @State private var rückfrage = false
    @State private var hinweisOffen = false
    @State private var lösungOffen = false
    @State private var ausgangOffen = false
    @State private var lesetextOffen = false
    @State private var vortrag = Vorleseauftrag()
    @State private var ton = Kapitelton()
    @State private var deutsch: String?
    @State private var sprache: String?
    @State private var fehlt = false
    @State private var bereit = false
    @AccessibilityFocusState private var titelFokus: Bool

    private var blatt: Jahresmappe.Blatt? {
        heft.jahresmappe.letzter(aufgabe, in: heft.kanton)
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(aufgabe.titel).font(.title.bold())
                            .accessibilityAddTraits(.isHeader)
                            .accessibilityFocused($titelFokus)
                            .accessibilityIdentifier("jahr-titel")
                            .id("jahr-oben")
                        if !verfügbar {
                            Text("Der Speicherstand ist unklar. Schliesse den Auftrag und lade das Reiseheft neu.")
                        } else if let b = blatt {
                            abschnitt(b)
                        } else {
                            einstieg
                        }
                    }
                    .frame(maxWidth: 660, alignment: .leading)
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .disabled(beschäftigt)
                }
                .onChange(of: mappenrunde) { alt, neu in
                    guard phase == .active, blatt?.phase == .fertig, verfügbar else { return }
                    let ziel: String
                    if let neu, alt?.fertig == true && neu.fertig {
                        if neu.plan(.zimmer) == nil { ziel = "mappe-zimmer" }
                        else if neu.plan(.rucksack) == nil { ziel = "mappe-rucksack" }
                        else { ziel = "mappe-folgen" }
                    } else {
                        ziel = neu == nil ? "jahr-rueckblick" : (neu?.wahl == nil ? "mappe-kopf" : "mappe-grund")
                    }
                    scroll.scrollTo(ziel, anchor: .top)
                    ideenFokus = ziel
                }
                .onChange(of: mappenbeispiel) { _, offen in
                    guard phase == .active, verfügbar, offen, mappenrunde?.fertig == true else { return }
                    scroll.scrollTo("mappe-vorschlag", anchor: .top)
                    ideenFokus = "mappe-vorschlag"
                }
                .onChange(of: ideenrunde) { alt, runde in
                    guard phase == .active, blatt?.phase == .fertig, verfügbar else { return }
                    let ziel: String
                    if alt?.phase == runde?.phase {
                        guard let runde, runde.phase == .selber else { return }
                        ziel = "ideen-impuls-" + String(runde.denkhilfen.count)
                    } else {
                        switch runde?.phase {
                        case nil: ziel = "jahr-rueckblick"
                        case .wählen: ziel = "ideen-kopf"
                        case .erklären: ziel = "ideen-erklaerung"
                        case .selber: ziel = "ideen-selber"
                        case .aufgedeckt: ziel = "ideen-beispiel"
                        }
                    }
                    scroll.scrollTo(ziel, anchor: .top)
                    ideenFokus = ziel
                }
                .onChange(of: blatt?.hilfe) { alt, neu in
                    guard phase == .active, verfügbar, blatt?.phase == .arbeiten,
                          let alt, let neu, neu > alt else { return }
                    let ziel = "jahr-hilfe-" + String(neu)
                    scroll.scrollTo(ziel, anchor: .top)
                    ideenFokus = ziel
                }
                .onChange(of: blatt?.wechselhilfe) { alt, neu in
                    guard phase == .active, verfügbar, blatt?.phase == .übertragen,
                          let alt, let neu, neu > alt else { return }
                    let ziel = "jahr-hilfe-zwei-" + String(neu)
                    scroll.scrollTo(ziel, anchor: .top)
                    ideenFokus = ziel
                }
                .onChange(of: ideenrunde?.hilfe) { alt, neu in
                    guard phase == .active, let alt, let neu, neu > alt else { return }
                    let ziel = neu == 1 ? "ideen-tipp" : "ideen-schritt"
                    scroll.scrollTo(ziel, anchor: .top)
                    ideenFokus = ziel
                }
                .onChange(of: phase) {
                    if phase != .active {
                        anhalten()
                        if let id = ideenrunde?.id { rückkehr = id }
                        if mappenrunde != nil { rückkehr = blatt?.id }
                        mappenrunde = nil
                        mappenbeispiel = false
                        ideenrunde = nil
                        ideenFokus = nil
                    } else if let id = rückkehr {
                        rückkehr = nil
                        guard verfügbar, blatt?.id == id, blatt?.phase == .fertig else { return }
                        scroll.scrollTo("jahr-rueckblick", anchor: .top)
                        ideenFokus = "jahr-rueckblick"
                    }
                }
                .onChange(of: blatt?.phase) {
                    rückkehr = nil
                    mappenrunde = nil
                    mappenbeispiel = false
                    ideenrunde = nil
                    anhalten()
                    scroll.scrollTo("jahr-oben", anchor: .top)
                    titelFokus = true
                    rückschauOffen = false
                    rückblickTonOffen = false
                    rückfrage = false
                    hinweisOffen = false
                    lösungOffen = false
                    ausgangOffen = false
                    lesetextOffen = false
                    if blatt?.phase == .arbeiten {
                        entwurf = Lernnotiz()
                        später = Lernnotiz()
                        ton = Kapitelton()
                        if bereit && sprache == nil && aufgabe.sprache { ton.stimmeFehlt() }
                    }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Jahresauftrag · " + aufgabe.fach.titel)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { anhalten(); schliessen() }
                        .disabled(beschäftigt)
                        .accessibilityIdentifier("jahr-schliessen")
                }
            }
        }
        .privacySensitive()
        .interactiveDismissDisabled(beschäftigt)
        .task { await stimmen() }
        .beiTonunterbruch { anhalten() }
        .onDisappear { anhalten() }
        .onChange(of: phase) {
            if phase == .background { generation = UUID(); entwurf = Lernnotiz(); später = Lernnotiz() }
        }
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }

    private var einstieg: some View {
        Group {
            Text("Du probierst etwas aus und erklärst deinen Weg. Dann beantwortest du eine andere Frage. Im Jahresauftrag prüft Chnobel nur diese Wahl. Nach dem Rückblick kannst du ohne Eintrag weiterüben.")
            Text("Das Reisebuch behält deine Schritte, Hilfen und Angaben. Erwachsene können sie lesen und exportieren. Text und Zeichnung bleiben nur auf diesem Blatt und verschwinden beim Schliessen oder im Hintergrund.")
            Text("Lass Namen und persönliche Angaben weg.").font(.callout)
            Button("Auftrag beginnen") { starten() }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("jahr-start")
        }
    }

    @ViewBuilder
    private func abschnitt(_ b: Jahresmappe.Blatt) -> some View {
        Text("Versuch \(b.id.nummer) · \(aufgabe.stufe). Klasse").font(.callout)
        if b.phase == .arbeiten || b.phase == .übertragen {
            Text("Die Schritte bleiben im Heft. Dein Text und deine Zeichnung verschwinden beim Schliessen und im Hintergrund.").font(.footnote)
        }
        if fehlt || (bereit && deutsch == nil) {
            Tonhinweis().accessibilityIdentifier("jahr-tonhinweis")
        }
        if bereit && aufgabe.sprache && sprache == nil {
            Text("Für " + aufgabe.fach.titel + " fehlt die Stimme auf diesem Gerät. Du kannst den Text mitlesen.")
                .font(.callout).accessibilityIdentifier("jahr-fremdstimme-fehlt")
        }
        switch b.phase {
        case .arbeiten: arbeit(b)
        case .wählen: kontrolle(b)
        case .abgleichen: vergleich(b)
        case .pause: pause(b)
        case .übertragen, .vergleichen: wechsel(b)
        case .fertig:
            if let m = mappenrunde { mappenwahl(m) }
            else if let r = ideenrunde, r.id == b.id { ideen(r) }
            else { schluss(b) }
        }
    }

    private func starten() {
        guard phase == .active, !beschäftigt, verfügbar else { return }
        let id = heft.jahresmappe.nächsteKennung(aufgabe, in: heft.kanton)
        senden(id, .öffnen)
    }

    private func ändern(_ b: Jahresmappe.Blatt, _ schritt: Jahresmappe.Schritt) {
        guard phase == .active, !beschäftigt, verfügbar, b.id == blatt?.id else { return }
        anhalten()
        senden(b.id, schritt)
    }

    @ViewBuilder
    private func arbeit(_ b: Jahresmappe.Blatt) -> some View {
        Text("1 · Dein Weg").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        auftragstext(b)
        rahmen(aufgabe.ersterRahmen, "Erster Auftrag")
        jahresbilder(.arbeiten)
        Text("Darauf achte ich").font(.headline)
        Text(aufgabe.kriterium)
        hören(aufgabe.kriterium, "Prüfpunkt")
        if aufgabe.fach == .mathematik && aufgabe.stufe <= 2 {
            PunktefeldView(mitZehnern: aufgabe.stufe == 2)
        }
        Lernentwurf(notiz: $entwurf, mitSchreibknopf: false).id(generation)
        hilfen(b)
        Text("Wie hast du gearbeitet?").font(.headline)
        Text("Wähle einen Weg oder lass die Angabe offen. Deine Wahl führt zur Kontrollfrage.")
        ForEach(Jahresmappe.Vorgehen.allCases, id: \.rawValue) { weg in
            Button {
                ändern(b, .vorgehen(weg, aufgabe.sprache ? ton.stand : nil))
            } label: {
                Label(weg.text, systemImage: "arrow.right.circle").frame(minHeight: 44)
            }
            .accessibilityIdentifier("jahr-weg-" + weg.rawValue)
        }
    }

    @ViewBuilder
    private func auftragstext(_ b: Jahresmappe.Blatt) -> some View {
        Text(aufgabe.anleitung).font(.title3).lineSpacing(4)
            .accessibilityIdentifier("jahr-auftrag")
        hören(aufgabe.anleitung, "Erster Auftrag")
        if let text = aufgabe.hörtext {
            if let sprache {
                Button {
                    guard phase == .active, let id = ton.beginnen() else { return }
                    fehlt = false
                    vortrag.sprich(text, stimmenID: sprache, gestartet: {
                        ton.antwort(id, gestartet: true)
                    }, fehlt: {
                        ton.antwort(id, gestartet: false)
                        fehlt = true
                    })
                } label: {
                    Label(aufgabe.fach.titel + " hören", systemImage: "speaker.wave.2")
                        .frame(minHeight: 44)
                }
                .disabled(ton.wartet)
                .accessibilityIdentifier("jahr-sprache")
                Button("Ton stoppen") { anhalten() }.frame(minHeight: 44)
            }
            if let stand = ton.stand { Text(stand.anzeige).font(.callout) }
            if b.mitgelesen {
                Text(text).font(.title2).environment(\.locale, aufgabe.fach.sprachort)
                    .accessibilityIdentifier("jahr-lesetext")
            } else {
                Button("Mitlesen") { ändern(b, .mitlesen) }
                    .frame(minHeight: 44).accessibilityIdentifier("jahr-mitlesen")
            }
        }
    }

    @ViewBuilder
    private func hilfen(_ b: Jahresmappe.Blatt) -> some View {
        let texte = [aufgabe.tipp, aufgabe.schritt, aufgabe.beispiel]
        let titel = ["Hinweis", "Ein Teilschritt", "Ein möglicher Weg"]
        ForEach(0..<b.hilfe, id: \.self) { i in
            let ziel = "jahr-hilfe-" + String(i + 1)
            Text(titel[i]).font(.headline)
            Text(texte[i]).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(ziel).id(ziel)
                .accessibilityFocused($ideenFokus, equals: ziel)
            hören(texte[i], titel[i])
        }
        if b.hilfe < 3 {
            Button(titel[b.hilfe] + " anzeigen") { ändern(b, .hilfe(b.hilfe + 1)) }
                .frame(minHeight: 44).accessibilityIdentifier("jahr-weiterhelfen")
        }
    }

    @ViewBuilder
    private func kontrolle(_ b: Jahresmappe.Blatt) -> some View {
        Text("2 · Eine andere Frage").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text(aufgabe.frage).font(.title3).accessibilityIdentifier("jahr-frage")
        hören(aufgabe.frage, "Prüffrage")
        rahmen(aufgabe.kontrollrahmen, "Prüffrage")
        jahresbilder(.wählen)
        ForEach(aufgabe.antworten.indices, id: \.self) { i in
            Button {
                if b.wahl != i { ändern(b, .wählen(i)) }
            } label: {
                Label(aufgabe.antworten[i], systemImage: b.wahl == i ? "checkmark.circle.fill" : "circle")
                    .environment(\.locale, aufgabe.antwortsprache.sprachort)
                    .multilineTextAlignment(.leading)
                    .frame(minHeight: 44)
            }
            .accessibilityAddTraits(b.wahl == i ? .isSelected : [])
            .accessibilityIdentifier("jahr-wahl-\(i)")
            if aufgabe.antwortsprache != .deutsch {
                fremdHören(aufgabe.antworten[i], "Antwort \(i + 1)")
            } else { hören(aufgabe.antworten[i], "Antwort \(i + 1)") }
        }
        Text("Bis zur Bestätigung kannst du deine Wahl ändern.").font(.callout)
        Button("Wahl bestätigen") { ändern(b, .bestätigen) }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .disabled(b.wahl == nil)
            .accessibilityIdentifier("jahr-bestätigen")
    }

    @ViewBuilder
    private func vergleich(_ b: Jahresmappe.Blatt) -> some View {
        Text("3 · Vergleiche selbst").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text(aufgabe.frage).font(.title3).accessibilityIdentifier("jahr-vergleich-frage")
        hören(aufgabe.frage, "Prüffrage")
        rahmen(aufgabe.kontrollrahmen, "Prüffrage")
        Text(b.ergebnis).font(.headline).accessibilityIdentifier("jahr-ergebnis")
        if let antwort = b.bestätigteAntwort {
            if let stimme = antwort.sprache == .deutsch ? deutsch : sprache {
                sprechtaste(antwort.text, stimme, "Deine Wahl hören", "Gewählte Antwort", teil: 0)
            }
            if let deutsch {
                sprechtaste(antwort.urteil, deutsch, "Ergebnis hören", "Ergebnis der Prüffrage", teil: 0)
            }
        }
        Text(aufgabe.grund).accessibilityIdentifier("jahr-vergleich-grund")
        hören(aufgabe.grund, "Erklärung der Prüffrage")
        Divider()
        Text("Zurück zu deinem Weg").font(.headline)
        Text(aufgabe.auftrag).lineSpacing(4).accessibilityIdentifier("jahr-vergleich-auftrag")
        hören(aufgabe.auftrag, "Erster Auftrag")
        rahmen(aufgabe.ersterRahmen, "Erster Auftrag")
        jahresbilder(.arbeiten)
        Text(b.hilfetext).font(.callout)
        Text(aufgabe.kriterium).font(.headline).accessibilityIdentifier("jahr-vergleich-prüfpunkt")
        hören(aufgabe.kriterium, "Prüfpunkt")
        Text(aufgabe.beispiel).lineSpacing(4)
        hören(aufgabe.beispiel, "Beispiel zum ersten Auftrag")
        Lernentwurf(notiz: $entwurf, mitSchreibknopf: false).id(generation)
        einschätzung(b, zweite: false)
    }

    @ViewBuilder
    private func pause(_ b: Jahresmappe.Blatt) -> some View {
        Text("4 · Deine nächste Aufgabe").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text(b.vorschlag)
        hören(b.vorschlag, "Vorschlag")
        pauseAnzeigen(b)
        rückschau(b)
        kleineFrage(b)
        Text("Du kannst schliessen und wiederkommen. Beim Schliessen verschwinden Text und Zeichnung.")
        Button("Pause machen") { schliessen() }.frame(minHeight: 44)
            .accessibilityIdentifier("jahr-pausieren")
        Button("Anderen Auftrag jetzt öffnen") { ändern(b, .übertragen) }
            .frame(minHeight: 44).accessibilityIdentifier("jahr-wechsel")
    }

    @ViewBuilder
    private func pauseAnzeigen(_ b: Jahresmappe.Blatt) -> some View {
        TimelineView(.periodic(from: .now, by: 60)) { zeit in
            let jetzt = Int64(zeit.date.timeIntervalSince1970)
            if let rat = heft.jahresmappe.terminhinweis(b.id, jetzt: jetzt) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(rat.text).font(.headline).accessibilityIdentifier("jahr-pause")
                    if let ab = rat.zeit {
                        Text("Weiter ab " + Date(timeIntervalSince1970: TimeInterval(ab))
                            .formatted(date: .abbreviated, time: .standard) + " laut Geräteuhr.")
                            .accessibilityIdentifier("jahr-termin")
                    }
                }
            }
        }
    }

    private func rückschau(_ b: Jahresmappe.Blatt) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                anhalten()
                rückschauOffen.toggle()
            } label: {
                Label(rückschauOffen ? "Rückschau schliessen" : "Kontrollfrage und Prüfpunkt anschauen",
                      systemImage: rückschauOffen ? "chevron.up" : "book")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("jahr-rueckschau")
            if rückschauOffen {
                Text("Dein Prüfpunkt").font(.headline)
                Text(aufgabe.kriterium).accessibilityIdentifier("jahr-rueckschau-ziel")
                hören(aufgabe.kriterium, "Prüfpunkt")
                Text(aufgabe.frage).font(.headline)
                hören(aufgabe.frage, "Prüffrage")
                rahmen(aufgabe.kontrollrahmen, "Prüffrage")
                jahresbilder(.wählen)
                ForEach(aufgabe.antworten.indices, id: \.self) { i in
                    let gewählt = b.wahl == i
                    let passt = i == aufgabe.richtig
                    let beschriftung = gewählt
                        ? (passt ? "Deine Wahl passt." : "Deine Wahl passt noch nicht.")
                        : (passt ? "Diese Antwort passt." : "Die andere Antwort")
                    Text(beschriftung).font(.callout.bold())
                        .accessibilityIdentifier("jahr-rueckschau-wahl-\(i)")
                    Text(aufgabe.antworten[i]).environment(\.locale, aufgabe.antwortsprache.sprachort)
                        .accessibilityIdentifier("jahr-rueckschau-antwort-\(i)")
                    if aufgabe.antwortsprache == .deutsch { hören(aufgabe.antworten[i], "Antwort \(i + 1)") }
                    else { fremdHören(aufgabe.antworten[i], "Antwort \(i + 1)") }
                }
                Text(aufgabe.grund).accessibilityIdentifier("jahr-rueckschau-grund")
                hören(aufgabe.grund, "Erklärung der Prüffrage")
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private func kleineFrage(_ b: Jahresmappe.Blatt) -> some View {
        if let weg = b.übungsweg, let übung = aufgabe.zusatzfrage {
            VStack(alignment: .leading, spacing: 12) {
                Button {
                    anhalten()
                    rückfrage.toggle()
                    hinweisOffen = false
                    lösungOffen = false
                } label: {
                    Label(rückfrage ? "Kleine Frage schliessen" : "Eine kleine Frage ausprobieren",
                          systemImage: rückfrage ? "chevron.up" : "lightbulb")
                        .frame(minHeight: 44)
                }.accessibilityIdentifier("jahr-vertiefen")
                if rückfrage {
                    Text(weg.titel).font(.headline).accessibilityIdentifier("jahr-denkweg")
                    Text(weg.hinweis)
                    hören(weg.hinweis, "Übungsweg")
                    Text(übung.frage).font(.title3.bold()).accessibilityIdentifier("jahr-klein")
                    hören(übung.frage, "Zusatzfrage")
                    Text("Sag oder zeige deine Idee. Hier bleibt im Heft alles wie zuvor.").font(.callout)
                    if !hinweisOffen && !lösungOffen {
                        Button("Hinweis anschauen") { anhalten(); hinweisOffen = true }
                            .frame(minHeight: 44).accessibilityIdentifier("jahr-klein-tipp")
                    }
                    if hinweisOffen {
                        Text(übung.hinweis).accessibilityIdentifier("jahr-klein-hinweis")
                        hören(übung.hinweis, "Tipp zur Zusatzfrage")
                    }
                    if lösungOffen {
                        Text("Zum Vergleichen").font(.headline)
                        Text(übung.beispiel).accessibilityIdentifier("jahr-klein-beispiel")
                        hören(übung.beispiel, "Beispiel zur Zusatzfrage")
                    } else {
                        Button("Meine Idee vergleichen") { anhalten(); lösungOffen = true }
                            .frame(minHeight: 44).accessibilityIdentifier("jahr-klein-vergleich")
                    }
                }
            }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        }
    }

    private var ausgang: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button {
                anhalten()
                ausgangOffen.toggle()
                lesetextOffen = false
            } label: {
                Label(ausgangOffen ? "Ersten Auftrag schliessen" : "Ersten Auftrag nochmals anschauen",
                      systemImage: ausgangOffen ? "chevron.up" : "book")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("jahr-ausgang")
            if ausgangOffen {
                Text(aufgabe.anleitung).accessibilityIdentifier("jahr-ausgang-text")
                hören(aufgabe.anleitung, "Erster Auftrag")
                rahmen(aufgabe.ersterRahmen, "Erster Auftrag")
                jahresbilder(.arbeiten, ausgang: true)
                if let text = aufgabe.hörtext {
                    fremdHören(text, "Erster Auftrag")
                    Button(lesetextOffen ? "Lesefassung schliessen" : "Lesefassung nochmals öffnen") {
                        anhalten()
                        lesetextOffen.toggle()
                    }.frame(minHeight: 44).accessibilityIdentifier("jahr-ausgang-mitlesen")
                    if lesetextOffen {
                        Text(text).environment(\.locale, aufgabe.fach.sprachort)
                            .accessibilityIdentifier("jahr-ausgang-sprache")
                    }
                }
                Text("Die erste Lösung bleibt hier verdeckt. Deine frühere Wahl bleibt im Heft.").font(.callout)
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func rahmen(_ text: String?, _ titel: String) -> some View {
        if let text {
            Text(text).font(.callout).fixedSize(horizontal: false, vertical: true)
            hören(text, titel + " · Zusatz zur Aufgabe")
        }
    }

    @ViewBuilder
    private func wechselhilfen(_ b: Jahresmappe.Blatt) -> some View {
        ForEach(Array(b.wechselTipps.enumerated()), id: \.offset) { index, text in
            let ziel = "jahr-hilfe-zwei-" + String(index + 1)
            Text(text).fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(ziel).id(ziel)
                .accessibilityFocused($ideenFokus, equals: ziel)
            hören(text, index == 0 ? "Tipp zum zweiten Auftrag" : "Teilschritt zum zweiten Auftrag")
        }
        if let n = b.nächsterTipp {
            Button(n == 1 ? "Einen Tipp holen" : "Den nächsten Schritt zeigen") {
                ändern(b, .wechselhilfe(n))
            }
            .frame(minHeight: 44)
            .accessibilityIdentifier("jahr-wechselhilfe-" + String(n))
        }
    }

    @ViewBuilder
    private func wechsel(_ b: Jahresmappe.Blatt) -> some View {
        Text("5 · Noch einmal anders").font(.title2.bold()).accessibilityAddTraits(.isHeader)
        Text(aufgabe.wechsel).font(.title3).lineSpacing(4)
            .accessibilityIdentifier("jahr-anderer-auftrag")
        hören(aufgabe.wechsel, "Zweiter Auftrag")
        rahmen(aufgabe.zweiterRahmen, "Zweiter Auftrag")
        jahresbilder(.übertragen)
        ausgang
        Lernentwurf(notiz: $später, mitSchreibknopf: false).id(generation)
        wechselhilfen(b)
        if b.phase == .übertragen {
            Button("Mit einem Beispiel vergleichen") { ändern(b, .vergleichen) }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("jahr-vergleichen")
        } else {
            Text(aufgabe.probe).font(.headline).accessibilityIdentifier("jahr-probe")
            hören(aufgabe.probe, "Beispiel zum zweiten Auftrag")
            if let text = b.weitererVergleich {
                Text("Prüfe deinen Weg").font(.headline)
                Text(text).fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("jahr-weiterer-vergleich")
                hören(text, "Ein weiterer Blick auf den zweiten Auftrag")
            }
            einschätzung(b, zweite: true)
        }
    }

    @ViewBuilder
    private func einschätzung(_ b: Jahresmappe.Blatt, zweite: Bool) -> some View {
        Text("Wie schätzt du deinen Weg ein?").font(.headline)
        Text("Das ist deine eigene Angabe. Chnobel kann die praktische Arbeit nicht prüfen.").font(.callout)
        ForEach(Jahresmappe.Eindruck.allCases, id: \.rawValue) { art in
            Button(art.text) { ändern(b, zweite ? .rückblick(art) : .einschätzen(art)) }
                .frame(minHeight: 44)
                .accessibilityIdentifier((zweite ? "jahr-zweiter-" : "jahr-erster-") + art.rawValue)
        }
    }

    @ViewBuilder
    private func schluss(_ b: Jahresmappe.Blatt) -> some View {
        Text("Dein Rückblick").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .id("jahr-rueckblick").accessibilityFocused($ideenFokus, equals: "jahr-rueckblick")
        Text(b.bericht).lineSpacing(5).accessibilityIdentifier("jahr-fertig")
        if let vergleich = b.vergleichImRückblick, deutsch != nil || sprache != nil {
            DisclosureGroup("Zweiten Auftrag noch einmal hören", isExpanded: $rückblickTonOffen) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Auftrag").font(.headline)
                    hören(b.aufgabe.wechsel, "Auftrag im Rückblick")
                    if let rahmen = b.aufgabe.zweiterRahmen {
                        hören(rahmen, "Zusatz zum Auftrag im Rückblick")
                    }
                    Text("Beispiel").font(.headline)
                    hören(vergleich.beispiel, "Beispiel im Rückblick")
                    Text("Prüfe deinen Weg").font(.headline)
                    hören(vergleich.prüfung, "Prüfe deinen Weg im Rückblick")
                }
            }
            .onChange(of: rückblickTonOffen) { _, offen in
                if !offen { anhalten() }
            }
        }
        pauseAnzeigen(b)
        if let r = Jahresvergleich(b) {
            Button {
                anhalten()
                ideenrunde = r
            } label: {
                Label("Zwei Ideen vergleichen", systemImage: "lightbulb").frame(minHeight: 44)
            }.buttonStyle(.borderedProminent).accessibilityIdentifier("jahr-ideen")
        }
        if let m = Mappenvergleich(aufgabe, ort: b.id.ort) {
            Button {
                guard phase == .active, verfügbar, !beschäftigt else { return }
                anhalten()
                mappenbeispiel = false
                mappenrunde = m
            } label: {
                Label("Eine Mappe für zwei Gruppen", systemImage: "folder").frame(minHeight: 44)
            }.accessibilityIdentifier("jahr-mappe")
        }
        Button("Zur Jahresbilanz") { schliessen() }.frame(minHeight: 44)
        Button("Gleichen Jahresauftrag erneut beginnen") { starten() }
            .frame(minHeight: 44).accessibilityIdentifier("jahr-neu")
    }

    private func mappeÄndern(_ alt: Mappenvergleich, wahl: Int? = nil) {
        guard phase == .active, verfügbar, !beschäftigt, blatt?.phase == .fertig,
              mappenrunde == alt else { return }
        var neu = alt
        if let wahl {
            guard neu.wählen(wahl) else { return }
        } else {
            guard neu.weiter() else { return }
        }
        anhalten()
        mappenrunde = neu
    }

    @ViewBuilder private func mappenwahl(_ m: Mappenvergleich) -> some View {
        Button {
            anhalten()
            mappenrunde = nil
            mappenbeispiel = false
        } label: {
            Label("Zurück zum Rückblick", systemImage: "chevron.left").frame(minHeight: 44)
        }.accessibilityIdentifier("mappe-zurueck")
        Text(m.fertig ? "Jetzt seid ihr dran" : "Die Leihmappe · Frage \(m.nummer) von 3")
            .font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .id("mappe-kopf").accessibilityFocused($ideenFokus, equals: "mappe-kopf")
        Text("Übe ohne Eintrag. Beim Verlassen der App verschwindet deine Auswahl.").font(.callout)
        Text(m.lage).lineSpacing(4)
        hören(m.lage, "Die Leihmappe")
        if m.fertig {
            Text(m.wechsel).font(.headline).accessibilityIdentifier("mappe-wechsel")
            hören(m.wechsel, "Eine Mappe teilen")
            transportplan(m)
            Button(mappenbeispiel ? "Beispiel schliessen" : "Eine mögliche Lösung anschauen") {
                guard phase == .active, mappenrunde == m else { return }
                anhalten()
                mappenbeispiel.toggle()
            }.frame(minHeight: 44).accessibilityIdentifier("mappe-beispiel")
            if mappenbeispiel {
                Text(m.beispiel).accessibilityIdentifier("mappe-vorschlag")
                    .id("mappe-vorschlag").accessibilityFocused($ideenFokus, equals: "mappe-vorschlag")
                hören(m.beispiel, "Eine mögliche Lösung")
            }
        } else {
            Text(m.frage).font(.headline).accessibilityIdentifier("mappe-frage")
            hören(m.frage, "Frage zur Leihmappe")
            ForEach(m.möglichkeiten.indices, id: \.self) { i in
                Button {
                    mappeÄndern(m, wahl: i)
                } label: {
                    Label(m.möglichkeiten[i], systemImage: m.wahl == i ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                }
                .accessibilityIdentifier("mappe-wahl-" + String(i))
                .accessibilityAddTraits(m.wahl == i ? .isSelected : [])
                .disabled(m.wahl != nil)
                hören(m.möglichkeiten[i], "Vorschlag " + String(i + 1))
            }
            if let grund = m.erklärung {
                Text(grund).font(.headline).accessibilityIdentifier("mappe-grund")
                    .id("mappe-grund").accessibilityFocused($ideenFokus, equals: "mappe-grund")
                hören(grund, "Zur Auswahl")
                Button(m.nummer == 3 ? "Gemeinsam eine Lösung finden" : "Nächste Frage") {
                    mappeÄndern(m)
                }.frame(minHeight: 44).accessibilityIdentifier("mappe-weiter")
            }
        }
    }

    @ViewBuilder private func transportplan(_ m: Mappenvergleich) -> some View {
        ForEach(Mappenvergleich.Weg.allCases, id: \.rawValue) { weg in
            let ziel = "mappe-" + weg.rawValue
            Text(weg.titel).font(.headline).accessibilityAddTraits(.isHeader)
                .id(ziel).accessibilityFocused($ideenFokus, equals: ziel)
            ForEach(Mappenvergleich.Schutz.allCases, id: \.rawValue) { art in
                let gewählt = m.plan(weg) == art
                Button {
                    guard phase == .active, verfügbar, !beschäftigt, blatt?.phase == .fertig,
                          mappenrunde == m else { return }
                    var neu = m
                    guard neu.planen(art, für: weg) else { return }
                    anhalten()
                    mappenbeispiel = false
                    mappenrunde = neu
                } label: {
                    Label(art.titel, systemImage: gewählt ? "checkmark.circle.fill" : "circle")
                        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                        .frame(minHeight: 44)
                }
                .accessibilityLabel(weg.titel + " · " + art.titel)
                .accessibilityAddTraits(gewählt ? .isSelected : [])
                .accessibilityIdentifier(ziel + "-" + art.rawValue)
            }
        }
        if !m.vergleich.isEmpty {
            Text("Das bedeutet euer Plan").font(.headline).accessibilityAddTraits(.isHeader)
                .id("mappe-folgen").accessibilityFocused($ideenFokus, equals: "mappe-folgen")
            ForEach(m.vergleich.indices, id: \.self) { i in
                Text(m.vergleich[i]).lineSpacing(4).accessibilityIdentifier("mappe-folge-" + String(i))
                hören(m.vergleich[i], "Euer Plan, Teil " + String(i + 1))
            }
        }
    }

    private func reagieren(_ runde: Jahresvergleich, _ aktion: Jahresvergleich.Aktion) {
        guard phase == .active, verfügbar, !beschäftigt, blatt?.id == runde.id,
              blatt?.phase == .fertig, ideenrunde == runde else { return }
        var neu = runde
        guard neu.anwenden(aktion) else { return }
        anhalten()
        ideenrunde = neu
    }

    @ViewBuilder private func ideen(_ r: Jahresvergleich) -> some View {
        Button {
            anhalten()
            ideenrunde = nil
        } label: {
            Label("Zurück zum Rückblick", systemImage: "chevron.left").frame(minHeight: 44)
        }.accessibilityIdentifier("ideen-zurueck")
        Text("Üben ohne Eintrag").font(.title2.bold()).accessibilityAddTraits(.isHeader)
            .id("ideen-kopf").accessibilityFocused($ideenFokus, equals: "ideen-kopf")
        Text("Die Übung ändert nichts im Heft. Beim Verlassen der App verschwindet die Auswahl.")
            .font(.callout)
        switch r.phase {
        case .wählen: ideenWahl(r)
        case .erklären: ideenVergleich(r)
        case .selber, .aufgedeckt: ideenWechsel(r)
        }
    }

    @ViewBuilder private func ideenWahl(_ r: Jahresvergleich) -> some View {
        Text(r.weg.einleitung).accessibilityIdentifier("ideen-weg")
        hören(r.weg.einleitung, "Einleitung")
        Text(r.karte.frage).font(.title3.bold()).accessibilityIdentifier("ideen-frage")
        hören(r.karte.frage, "Frage zu den Ideen")
        if r.hilfe >= 1 { ideenHilfe("Tipp", r.karte.tipp, "ideen-tipp") }
        if r.hilfe >= 2 { ideenHilfe("Teilschritt", r.karte.schritt, "ideen-schritt") }
        if r.hilfe < 2 {
            Button(r.hilfe == 0 ? "Tipp anschauen" : "Teilschritt anschauen") {
                reagieren(r, .hilfe)
            }.frame(minHeight: 44).accessibilityIdentifier("ideen-hilfe")
        }
        ForEach(r.karte.ideen.indices, id: \.self) { i in
            Button { reagieren(r, .wählen(i)) } label: {
                Label(r.karte.ideen[i], systemImage: r.wahl == i ? "checkmark.circle.fill" : "circle")
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.bordered)
            .accessibilityAddTraits(r.wahl == i ? .isSelected : [])
            .accessibilityIdentifier("ideen-wahl-\(i)")
            hören(r.karte.ideen[i], "Idee \(i + 1)")
        }
        Button("Wahl prüfen") { reagieren(r, .bestätigen) }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .disabled(r.wahl == nil).accessibilityIdentifier("ideen-pruefen")
        if r.hilfe == 2 {
            Button("Lösung ohne Wertung zeigen") { reagieren(r, .vorzeigen) }
                .frame(minHeight: 44).accessibilityIdentifier("ideen-vorzeigen")
        }
    }

    private func ideenHilfe(_ titel: String, _ text: String, _ ziel: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
                .accessibilityFocused($ideenFokus, equals: ziel)
            Text(text).accessibilityIdentifier(ziel)
            hören(text, titel)
        }
        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
        .background(.teal.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        .id(ziel)
    }

    @ViewBuilder private func ideenVergleich(_ r: Jahresvergleich) -> some View {
        if let meldung = r.rückmeldung {
            Text(meldung).font(.headline).accessibilityIdentifier("ideen-urteil")
                .id("ideen-erklaerung").accessibilityFocused($ideenFokus, equals: "ideen-erklaerung")
            hören(meldung, "Rückmeldung")
        }
        Text(r.karte.frage).font(.title3.bold())
        hören(r.karte.frage, "Frage zu den Ideen")
        ForEach(r.karte.ideen.indices, id: \.self) { i in
            let titel = (r.wahl == i ? "Deine Wahl · " : "") + (i == r.karte.richtig ? "Passt hier" : "Passt hier nicht")
            Text(titel).font(.headline)
            Text(r.karte.ideen[i]).accessibilityIdentifier("ideen-vergleich-\(i)")
            hören(titel + ". " + r.karte.ideen[i], "Vergleich von Idee \(i + 1)")
        }
        Text(r.karte.grund).font(.headline).accessibilityIdentifier("ideen-grund")
        hören(r.karte.grund, "Begründung")
        Button("Eine neue Frage probieren") { reagieren(r, .wechseln) }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .accessibilityIdentifier("ideen-weiter")
    }

    @ViewBuilder private func ideenWechsel(_ r: Jahresvergleich) -> some View {
        Text(r.karte.weiter).font(.title3.bold()).accessibilityIdentifier("ideen-neu")
            .id("ideen-selber").accessibilityFocused($ideenFokus, equals: "ideen-selber")
        hören(r.karte.weiter, "Neue Frage")
        Text("Sag oder zeig deine Idee. Du vergleichst selbst.").font(.callout)
        ForEach(r.denkhilfen.indices, id: \.self) { i in
            ideenHilfe(i == 0 ? "So kannst du anfangen" : "Probiere diesen Schritt",
                       r.denkhilfen[i], "ideen-impuls-" + String(i + 1))
        }
        if let stufe = r.nächsterImpuls {
            Button(stufe == 1 ? "Wie fange ich an?" : "Zeig mir einen Schritt") {
                reagieren(r, .vertiefen(stufe))
            }.buttonStyle(.bordered).frame(minHeight: 44)
                .accessibilityIdentifier("ideen-vertiefen-" + String(stufe))
        }
        if r.phase == .selber {
            Button("Meine Idee vergleichen") { reagieren(r, .aufdecken) }
                .buttonStyle(.borderedProminent).frame(minHeight: 44)
                .accessibilityIdentifier("ideen-aufdecken")
        } else {
            ideenHilfe("Ein mögliches Beispiel", r.karte.beispiel, "ideen-beispiel")
            Button("Übung beenden") { anhalten(); ideenrunde = nil }
                .frame(minHeight: 44).accessibilityIdentifier("ideen-fertig")
        }
    }

    private func stimmen() async {
        let d = await vortrag.stimme(für: ["de-CH", "de-DE"])
        guard !Task.isCancelled else { return }
        deutsch = d
        if aufgabe.sprache {
            let namen = aufgabe.fach == .englisch ? ["en-GB", "en-US"] : ["fr-CH", "fr-FR"]
            let s = await vortrag.stimme(für: namen)
            guard !Task.isCancelled else { return }
            sprache = s
            if s == nil { ton.stimmeFehlt() }
        }
        bereit = true
    }

    @ViewBuilder
    private func hören(_ text: String, _ bereich: String) -> some View {
        if let teile = aufgabe.sprechstücke(text) {
            ForEach(teile.indices, id: \.self) { i in
                let teil = teile[i]
                if teil.text.contains(where: { $0.isLetter || $0.isNumber }) {
                    let stimme = teil.sprache == .deutsch ? deutsch : sprache
                    if let stimme {
                        let titel = teile.count == 1 ? "Vorlesen" : "Teil \(i + 1) · \(teil.sprache.titel) hören"
                        sprechtaste(teil.text, stimme, titel, bereich, teil: i)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func fremdHören(_ text: String, _ bereich: String) -> some View {
        if let sprache { sprechtaste(text, sprache, aufgabe.fach.titel + " hören", bereich + " im Original", teil: 0) }
    }

    private func sprechtaste(_ text: String, _ stimme: String, _ titel: String,
                             _ bereich: String, teil: Int) -> some View {
        let anordnung = schrift.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 16))
        let kennung = bereich + "-" + String(teil)
        return anordnung {
            Button {
                guard phase == .active else { return }
                anhalten()
                fehlt = false
                vortrag.sprich(Reisekarte.sprechtext(text, fach: aufgabe.fach), stimmenID: stimme) { fehlt = true }
            } label: {
                Label(titel, systemImage: "speaker.wave.2")
                    .fixedSize(horizontal: false, vertical: true).frame(minHeight: 44)
            }
            .accessibilityLabel(Text(titel + " · " + bereich))
            .accessibilityIdentifier("jahr-ton-" + kennung)
            Button { anhalten() } label: {
                Text("Stopp").frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(Text("Stopp · " + bereich + " · " + titel))
            .accessibilityIdentifier("jahr-stopp-" + kennung)
        }
    }

    @ViewBuilder private func jahrespläne(_ schritt: Jahresmappe.Phase) -> some View {
        let pläne = Jahresplan.folge(aufgabe.bezug, bei: schritt)
        if !pläne.isEmpty {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 228, maximum: 360), spacing: 12)], spacing: 12) {
                ForEach(pläne, id: \.self) { plan in
                    Jahresplanzeichen(plan: plan)
                }
            }.environment(\.layoutDirection, .leftToRight)
            hören(pläne.map(\.vorlesetext).joined(separator: " "), schritt == .übertragen ? "Neue Pläne" : "Pläne")
        }
    }

    @ViewBuilder private func jahresbilder(_ schritt: Jahresmappe.Phase, ausgang: Bool = false) -> some View {
        jahrespläne(schritt)
        let folge = Jahresbild.folge(aufgabe.bezug, bei: schritt)
        if !folge.isEmpty {
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 124, maximum: 230), spacing: 10)], spacing: 12) {
                ForEach(folge, id: \.self) { bild in
                    VStack(spacing: 6) {
                        Bildzeichen(bild: bild)
                            .aspectRatio(1.5, contentMode: .fit)
                            .background(Color(red: 0.94, green: 0.96, blue: 0.96), in: RoundedRectangle(cornerRadius: 14))
                            .accessibilityHidden(true)
                        Text(bild.name).font(.callout.bold()).multilineTextAlignment(.center)
                    }.accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(bild.name + ". " + bild.beschreibung))
                        .accessibilityIdentifier((ausgang ? "jahr-ausgang-bild-" : "jahr-bild-") + bild.rawValue)
                }
            }
            hören(folge.map { $0.name + ". " + $0.beschreibung }.joined(separator: " "),
                  ausgang ? "Bilder zum ersten Auftrag" : "Bilder")
        }
    }

    private func anhalten() {
        ton.unterbrechen()
        vortrag.stoppe()
    }
}

/// Die beiden Pläne teilen sich ein Raster. Beschreibungen und Darstellung
/// verwenden dieselben Daten, auch wenn die Spalten untereinander stehen.
private struct Jahresplanzeichen: View {
    let plan: Jahresplan

    var body: some View {
        VStack(spacing: 8) {
            Text(plan.name).font(.headline)
            switch plan.inhalt {
            case .korb(let felder, let richtung):
                Label("Norden", systemImage: "arrow.up").font(.callout.bold())
                schatten(felder, richtung: richtung)
                HStack {
                    Text("Westen")
                    Spacer()
                    Text("Osten")
                }.font(.callout)
            case .busch(let felder):
                Text("Schatten")
                HStack(spacing: 3) {
                    ForEach(0..<felder, id: \.self) { _ in
                        Rectangle().fill(.primary).aspectRatio(1, contentMode: .fit)
                    }
                }.frame(maxWidth: 114)
            case .richtungswechsel:
                Text("Schatten")
                Label("Andere Richtung", systemImage: "arrow.turn.up.right")
            case .bahnhof(let nord, let süd):
                Label("Norden", systemImage: "arrow.up").font(.callout.bold())
                bahnhof(nord, süd)
            case .bibliothek(let spalten, let reihen):
                Text("Bibliothek")
                bibliothek(spalten, reihen)
            }
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 14))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(plan.vorlesetext))
        .accessibilityIdentifier("jahr-plan-" + plan.rawValue)
    }

    private func bahnhof(_ nord: String, _ süd: String) -> some View {
        VStack(spacing: 0) {
            Label(nord, systemImage: nord == "Garten" ? "leaf" : "bicycle")
                .padding(8).frame(maxWidth: .infinity, minHeight: 54)
                .background(Color.green.opacity(0.16))
            ZStack {
                Canvas { ctx, size in
                    var gleise = Path()
                    for x in stride(from: CGFloat(6), to: size.width, by: 12) {
                        gleise.move(to: CGPoint(x: x, y: 1))
                        gleise.addLine(to: CGPoint(x: x, y: size.height - 1))
                    }
                    for y in [CGFloat(5), size.height - 5] {
                        gleise.move(to: CGPoint(x: 0, y: y))
                        gleise.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    ctx.stroke(gleise, with: .color(.primary), lineWidth: 2)
                }.frame(height: 24)
                Text("Gleise").font(.callout.bold()).padding(6)
                    .background(Color(uiColor: .secondarySystemGroupedBackground))
            }
            Label(süd, systemImage: süd == "Kiosk" ? "storefront" : "cup.and.saucer")
                .padding(8).frame(maxWidth: .infinity, minHeight: 54)
                .background(Color.orange.opacity(0.16))
        }
        .overlay(Rectangle().strokeBorder(.primary, lineWidth: 1))
    }

    /// Zehn Spalten und vier Reihen in beiden Skizzen. Der Fuss des
    /// Korbs liegt immer auf derselben senkrechten Gitterlinie.
    private func schatten(_ felder: Int, richtung: Jahresplan.Richtung) -> some View {
        Canvas { ctx, size in
            let z = size.width / 10
            let x = 5 * z, y = 2.5 * z
            Self.raster(&ctx, z: z)
            let links = richtung == .westen ? 5 - felder : 5
            for i in links..<(links + felder) {
                let feld = CGRect(x: CGFloat(i) * z + 1, y: y - z * 0.21,
                                  width: z - 2, height: z * 0.42)
                ctx.fill(Path(feld), with: .color(.primary))
            }
            var pfosten = Path()
            pfosten.move(to: CGPoint(x: x, y: y))
            pfosten.addLine(to: CGPoint(x: x, y: 0.5 * z))
            ctx.stroke(pfosten, with: .color(.primary), lineWidth: 3)
            let brett = CGRect(x: 4.28 * z, y: 0.22 * z, width: 1.44 * z, height: 0.78 * z)
            ctx.fill(Path(brett), with: .color(.white))
            ctx.stroke(Path(brett), with: .color(.black), lineWidth: 1.5)
            let ring = CGRect(x: 4.58 * z, y: 0.74 * z, width: 0.84 * z, height: 0.34 * z)
            ctx.stroke(Path(ellipseIn: ring), with: .color(.red), lineWidth: 2)
            let fuss = CGRect(x: x - 3, y: y - 3, width: 6, height: 6)
            ctx.fill(Path(ellipseIn: fuss), with: .color(.primary))
        }.aspectRatio(2.5, contentMode: .fit)
    }

    private func bibliothek(_ spalten: Int, _ reihen: Int) -> some View {
        Canvas { ctx, size in
            let z = size.width / 10
            let breite = CGFloat(spalten) * z, höhe = CGFloat(reihen) * z
            let ort = CGRect(x: (size.width - breite) / 2, y: (size.height - höhe) / 2,
                             width: breite, height: höhe)
            ctx.fill(Path(ort), with: .color(.blue.opacity(0.30)))
            Self.raster(&ctx, z: z)
            ctx.stroke(Path(ort), with: .color(.primary), lineWidth: 3)
        }.aspectRatio(2.5, contentMode: .fit)
    }

    private nonisolated static func raster(_ ctx: inout GraphicsContext, z: CGFloat) {
        var linien = Path()
        for i in 0...10 {
            let x = CGFloat(i) * z
            linien.move(to: CGPoint(x: x, y: 0))
            linien.addLine(to: CGPoint(x: x, y: 4 * z))
        }
        for i in 0...4 {
            let y = CGFloat(i) * z
            linien.move(to: CGPoint(x: 0, y: y))
            linien.addLine(to: CGPoint(x: 10 * z, y: y))
        }
        ctx.stroke(linien, with: .color(.primary.opacity(0.5)), lineWidth: 1)
    }
}

/// Feste Ansicht derselben Karten und Schälchen in beiden Grössenklassen.
private struct Bildzeichen: View {
    let bild: Jahresbild

    var body: some View {
        Canvas { ctx, size in
            let faktor = min(size.width / 150, size.height / 100)
            ctx.translateBy(x: (size.width - 150 * faktor) / 2, y: (size.height - 100 * faktor) / 2)
            ctx.scaleBy(x: faktor, y: faktor)
            let tinte = Color(red: 0.12, green: 0.19, blue: 0.24)
            let gold = Color(red: 1, green: 0.79, blue: 0.17)
            let braun = Color(red: 0.58, green: 0.33, blue: 0.19)
            let rot = Color(red: 0.94, green: 0.24, blue: 0.24)
            let blau = Color(red: 0.11, green: 0.49, blue: 0.85)
            func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ farbe: Color, rand: CGFloat = 2) {
                let p = Path(ellipseIn: CGRect(x: x, y: y, width: w, height: h))
                ctx.fill(p, with: .color(farbe))
                if rand > 0 { ctx.stroke(p, with: .color(tinte), lineWidth: rand) }
            }
            func linie(_ werte: [CGFloat], _ farbe: Color? = nil) {
                var p = Path()
                p.move(to: CGPoint(x: werte[0], y: werte[1]))
                for i in stride(from: 2, to: werte.count, by: 2) {
                    p.addLine(to: CGPoint(x: werte[i], y: werte[i + 1]))
                }
                if let farbe { p.closeSubpath(); ctx.fill(p, with: .color(farbe)) }
                ctx.stroke(p, with: .color(tinte), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
            switch bild {
            case .falter:
                for x: CGFloat in [22, 77] {
                    oval(x, 12, 51, 48, gold)
                    oval(x + 6, 50, 39, 36, gold)
                    oval(x + 16, 24, 15, 15, .orange, rand: 1)
                    oval(x + 20, 62, 9, 9, .white, rand: 1)
                }
                linie([62, 13, 75, 33, 88, 13])
                oval(70, 28, 10, 48, tinte)
            case .schnecke:
                linie([106, 53, 107, 29])
                linie([114, 53, 127, 32])
                oval(104, 26, 6, 6, tinte)
                oval(124, 29, 6, 6, tinte)
                oval(22, 65, 99, 16, gold)
                oval(98, 45, 24, 33, gold)
                oval(34, 19, 60, 54, gold)
                oval(49, 29, 34, 33, .orange)
                oval(57, 38, 15, 14, gold)
            case .amsel:
                linie([65, 66, 63, 84, 71, 84])
                linie([83, 64, 82, 84, 91, 84])
                linie([55, 48, 14, 35, 40, 64, 55, 64], braun)
                oval(41, 30, 71, 43, braun)
                linie([112, 29, 136, 36, 112, 40], gold)
                oval(84, 15, 34, 35, braun)
                oval(103, 25, 6, 6, .white)
                linie([45, 45, 82, 40, 91, 52, 75, 61, 46, 56], Color(red: 0.74, green: 0.5, blue: 0.31))
            case .käfer, .roterKäfer:
                for y: CGFloat in [31, 48, 65] { linie([42, y + 5, 75, y - 2, 108, y + 5]) }
                oval(60, 11, 30, 25, tinte)
                oval(49, 23, 52, 63, bild == .käfer ? braun : rot)
                linie([75, 24, 75, 85])
                for x: CGFloat in [60, 82] {
                    oval(x, 39, 8, 8, tinte)
                    oval(x, 59, 8, 8, tinte)
                }
            case .blauerFisch, .roterFisch:
                let farbe = bild == .blauerFisch ? blau : rot
                linie([20, 25, 58, 49, 20, 75], farbe)
                oval(40, 25, 87, 49, farbe)
                linie([77, 48, 63, 58, 79, 59], .white)
                oval(102, 38, 11, 11, .white)
                oval(107, 41, 4, 4, tinte)
            case .schnee, .beides, .wasser:
                linie([16, 44, 37, 82, 113, 82, 134, 44], .white)
                oval(16, 30, 118, 30, .white)
                if bild != .schnee {
                    oval(23, 35, 104, 21, Color(red: 0.48, green: 0.81, blue: 0.94), rand: 1)
                }
                if bild == .schnee {
                    oval(31, 23, 75, 29, .white)
                    oval(62, 14, 52, 35, .white)
                    oval(40, 17, 43, 24, .white)
                } else if bild == .beides {
                    oval(45, 28, 43, 22, .white)
                    oval(55, 22, 24, 17, .white)
                }
            case .butter:
                oval(62, 45, 67, 34, gold)
                linie([23, 36, 75, 36, 75, 70, 23, 70], Color(red: 1, green: 0.91, blue: 0.55))
                linie([23, 36, 40, 23, 92, 23, 75, 36], .yellow)
                linie([75, 36, 92, 23, 92, 55, 75, 70], gold)
            }
        }
    }
}

/// In der Hausaufgabenhilfe lebt das Heft nur im geöffneten Ziel.
/// Der Inhalt des eigenen Hausblatts wird hier weder gelesen noch verändert.
@MainActor
struct FreieThemen: View {
    @State private var liste: FreieThemenwahl
    @State private var ziel: FreieThemenwahl.Besuch?
    @AccessibilityFocusState private var fokus: String?

    init(ort: Reisekanton, klasse: Int) {
        _liste = State(initialValue: FreieThemenwahl(ort: ort, klasse: klasse))
    }

    private var filter: some View {
        Menu {
            Button("Alle Fächer") { _ = liste.filtern(nil) }
                .accessibilityAddTraits(liste.fach == nil ? .isSelected : [])
            ForEach(liste.fächer, id: \.self) { fach in
                Button(fach.titel) { _ = liste.filtern(fach) }
                    .accessibilityAddTraits(liste.fach == fach ? .isSelected : [])
            }
        } label: {
            Label(liste.fach?.titel ?? "Alle Fächer", systemImage: "line.3.horizontal.decrease.circle")
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        }
        .buttonStyle(.bordered)
        .accessibilityHint("Zeigt die Aufgaben eines Fachs oder aller Fächer.")
        .accessibilityIdentifier("haus-frei-fach")
    }

    private func thema(_ frage: Freifrage) -> some View {
        let zuletzt = liste.zuletzt == frage.id
        return Button {
            guard ziel == nil, liste.öffnen(frage.id) else { return }
            fokus = nil
            ziel = liste.offen
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                Text(frage.titel).font(.headline)
                if zuletzt {
                    Label("Zuletzt geöffnet · wieder mit leerem Blatt", systemImage: "arrow.counterclockwise")
                        .font(.callout)
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.bordered)
        .accessibilityLabel(Text(frage.titel))
        .accessibilityValue(Text(zuletzt ? "Zuletzt geöffnet. Du beginnst mit einem leeren Blatt." : ""))
        .accessibilityFocused($fokus, equals: frage.id)
        .accessibilityIdentifier("haus-frei-" + frage.id)
        .id(frage.id)
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !liste.verfügbar {
                        Label("Die Kurzaufgaben konnten nicht geladen werden. Gehe zurück zu den Hausaufgaben.", systemImage: "exclamationmark.triangle")
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityIdentifier("haus-frei-ladefehler")
                    } else {
                        Text("\(liste.ort.rawValue) · \(liste.klasse). Klasse · Wähle einen Abschnitt. Diese Übung wird nicht gespeichert.")
                        filter.id("haus-filter")
                        Text(liste.anzahl == 1 ? "Eine Kurzaufgabe" : "\(liste.anzahl) Kurzaufgaben")
                            .font(.callout).accessibilityIdentifier("haus-frei-anzahl")
                        ForEach(liste.sichtbar, id: \.self) { fach in
                            let fragen = liste.fragen(fach)
                            Text(fach.titel).font(.title3.bold()).accessibilityAddTraits(.isHeader)
                            if fragen.isEmpty {
                                Text("Hier sind gerade keine Kurzaufgaben verfügbar. Wähle ein anderes Fach.")
                            }
                            ForEach(fragen) { frage in thema(frage) }
                        }
                    }
                }
                .frame(maxWidth: 680, alignment: .leading)
                .padding(20)
            }
            .navigationTitle("Selbst antworten")
            .navigationDestination(item: $ziel) { besuch in
                if let frage = Freifrage.finden(besuch.ziel) {
                    FreifrageView.zuhause(frage, ort: liste.ort).id(besuch)
                }
            }
            .onChange(of: liste.fach) {
                fokus = nil
                scroll.scrollTo("haus-filter", anchor: .top)
            }
            .onChange(of: ziel) { alt, neu in
                if neu == nil, let alt { liste.zurück(alt) }
            }
            .task(id: ziel) {
                guard ziel == nil else { return }
                // Auch beim Zurückwischen kann die Liste bereits wieder da
                // sein, bevor die Navigation den Wechsel gemeldet hat.
                if let offen = liste.offen { liste.zurück(offen) }
                guard let id = liste.zuletzt else { return }
                await Task.yield()
                guard !Task.isCancelled, ziel == nil,
                      let f = Freifrage.finden(id), liste.fragen(f.fach).contains(f) else { return }
                scroll.scrollTo(id, anchor: .center)
                fokus = id
            }
        }
    }
}

@MainActor
struct Freibericht: View {
    let heft: Lernreise
    var body: some View {
        let werte = heft.kurzberichte
        if !werte.isEmpty {
            DisclosureGroup("Kurzaufgaben ohne Auswahl · \(werte.count) Einträge") {
                Text("Bis zu 20 Einträge in der Reihenfolge der letzten Abgabe oder des eigenen Vergleichs, die jüngsten zuerst. Eine Übereinstimmung betrifft nur den kurzen Eintrag. Wenn du «Kurzaufgaben» auswählst, enthält die Datei alle Einträge mit einer Abgabe oder einem eigenen Vergleich. Die Hausaufgabenhilfe führt kein solches Heft.")
                    .font(.callout)
                ForEach(werte.suffix(20).reversed()) { b in
                    let t = b.berichtszeit
                    let zeit = t > 0 ? Date(timeIntervalSince1970: TimeInterval(t)).formatted() : "Zeit offen"
                    Divider()
                    Text(b.zeitbezug + " · " + zeit)
                    Text(b.bericht).lineSpacing(4)
                }
            }.accessibilityIdentifier("frei-bericht")
        }
    }
}

@MainActor
struct FreifrageView: View {
    var vonHausblatt = false
    let frage: Freifrage
    let ort: Reisekanton
    let protokoll: Freiheft?
    let beschäftigt: Bool
    let verfügbar: Bool
    let speichern: (Freiheft.Kennung, Freiheft.Schritt) -> Void
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @State private var übung = Freiheft()
    @State private var rückblick: Freiheft.Kennung?
    @State private var offen: Freiheft.Kennung?
    @State private var verlassen: Wechsel?
    @AccessibilityFocusState private var startfokus: Bool

    private enum Wechsel { case schliessen, wiederholen }

    private var hatEntwurf: Bool {
        guard let offen else { return false }
        return offen == buch.letztes(frage.id, ort: ort)?.id
    }

    private func wechseln(_ ziel: Wechsel) {
        guard !beschäftigt, phase == .active else { return }
        if hatEntwurf { verlassen = ziel }
        else { ausführen(ziel) }
    }

    private func ausführen(_ ziel: Wechsel) {
        guard !beschäftigt, phase == .active else { return }
        switch ziel {
        case .schliessen: schliessen()
        case .wiederholen:
            guard buch.letztes(frage.id, ort: ort)?.fertig == true else { return }
            senden(buch.nächste(frage.id, ort: ort), .beginnen)
        }
    }

    static func zuhause(_ f: Freifrage, ort: Reisekanton, vonHausblatt: Bool = false) -> Self {
        Self(vonHausblatt: vonHausblatt, frage: f, ort: ort, protokoll: nil,
             beschäftigt: false, verfügbar: true, speichern: { _, _ in })
    }

    private var buch: Freiheft { protokoll ?? übung }

    private func senden(_ id: Freiheft.Kennung, _ schritt: Freiheft.Schritt) {
        guard verfügbar, !beschäftigt, phase == .active, id.ort == ort, id.ziel == frage.id else { return }
        if schritt == .beginnen {
            guard id == buch.nächste(frage.id, ort: ort), buch.letztes(frage.id, ort: ort)?.fertig != false else { return }
        } else {
            guard id == buch.letztes(frage.id, ort: ort)?.id else { return }
        }
        switch schritt {
        case .abgeben, .vergleichen: rückblick = id
        default: break
        }
        if protokoll == nil {
            übung.anwenden(id, schritt, ort: ort, klasse: frage.klasse)
        } else {
            speichern(id, schritt)
        }
    }

    @ViewBuilder private var abschlussHinweis: some View {
        if protokoll == nil {
            Text("Du kannst sofort noch einmal üben. Beim Verlassen verschwindet dein Versuch. Es wird kein Termin eingetragen.")
                .accessibilityIdentifier("frei-ohne-termin")
        } else {
            Text(buch.hinweis(frage.id, ort: ort)).accessibilityIdentifier("frei-termin")
        }
    }

    private var wiederholen: some View {
        Button {
            wechseln(.wiederholen)
        } label: {
            Label("Dieselbe Frage wiederholen", systemImage: "arrow.counterclockwise").frame(minHeight: 44)
        }
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("frei-nochmal")
    }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Label("\(frage.fach.titel) · \(frage.klasse). Klasse", systemImage: frage.fach.symbol)
                        .font(.headline)
                    Text(frage.titel).font(.title2.bold()).accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("frei-titel")
                        .accessibilityFocused($startfokus)
                    if !verfügbar {
                        Text("Der letzte Schritt ist nicht bestätigt. Du kannst deine Eingaben noch ansehen. Beim Schliessen gehen sie verloren. Öffne danach die Lernreise neu.")
                            .accessibilityIdentifier("frei-fehler")
                    }
                    if let b = buch.letztes(frage.id, ort: ort) {
                        if b.fertig && rückblick != b.id {
                            Text("Du hast diese Aufgabe schon abgeschlossen. Du kannst neu anfangen, ohne die letzte Lösung anzusehen.")
                                .accessibilityIdentifier("frei-rueckkehr")
                            abschlussHinweis
                            wiederholen
                            Button {
                                rückblick = b.id
                            } label: {
                                let offen = b.wechsel && b.eindruck == nil
                                Label(offen ? "Letzte Lösung und zweite Aufgabe einschätzen" : "Letzten Versuch mit Lösung ansehen",
                                      systemImage: "book")
                                    .frame(minHeight: 44)
                            }
                            .accessibilityIdentifier("frei-rueckblick")
                        } else {
                            Freiarbeit(blatt: b, beschäftigt: beschäftigt || !verfügbar, offen: $offen) { senden(b.id, $0) }
                            if b.fertig {
                                Divider()
                                abschlussHinweis
                                wiederholen
                            }
                        }
                    } else if verfügbar {
                        Text("Schreibe selbst. Du kannst dir einen Tipp holen oder direkt mit einer Lösung vergleichen.")
                            .accessibilityIdentifier("frei-einstieg")
                        Text(protokoll == nil
                             ? "Beim Zurückgehen endet die Übung. Sie bleibt ausserhalb deines Hausblatts und Reisebuchs."
                             : "Das Heft merkt sich den Beginn, die Hilfen und das Ergebnis. Dein Text und deine Zeichnung verschwinden beim Schliessen.")
                            .font(.callout)
                        Button { senden(buch.nächste(frage.id, ort: ort), .beginnen) } label: {
                            Label("Aufgabe öffnen", systemImage: "pencil")
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityIdentifier("frei-start")
                        .accessibilityHint("Zeigt dir zuerst die Frage. Deine Antwort prüfst du danach selbst mit der Prüftaste.")
                    }
                }
                .disabled(!verfügbar || beschäftigt || phase != .active)
                .frame(maxWidth: 680, alignment: .leading).padding()
                .id(buch.letztes(frage.id, ort: ort)?.id)
            }
            .onChange(of: buch.letztes(frage.id, ort: ort)?.abgaben.count) {
                if let b = buch.letztes(frage.id, ort: ort), !b.abgaben.isEmpty,
                   phase == .active, !b.fertig || rückblick == b.id {
                    scroll.scrollTo("frei-rückmeldung", anchor: .top)
                }
            }
            .onChange(of: buch.letztes(frage.id, ort: ort)?.fertig) {
                if let b = buch.letztes(frage.id, ort: ort), b.fertig, rückblick == b.id, phase == .active {
                    scroll.scrollTo("frei-rückmeldung", anchor: .top)
                }
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Selbst antworten")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(protokoll == nil && hatEntwurf)
        .toolbar {
            if protokoll != nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { wechseln(.schliessen) }
                        .disabled(beschäftigt).accessibilityIdentifier("frei-schliessen")
                }
            } else {
                ToolbarItem(placement: .confirmationAction) {
                    Button(vonHausblatt ? "Zum Hausblatt" : "Zur Themenliste") { wechseln(.schliessen) }
                        .disabled(beschäftigt).accessibilityIdentifier("frei-themen")
                }
            }
        }
        .interactiveDismissDisabled(beschäftigt || hatEntwurf)
        .onAppear { startfokus = true }
        .onChange(of: buch.letztes(frage.id, ort: ort)?.id) {
            verlassen = nil
            offen = nil
        }
        .onChange(of: phase) { if phase != .active { verlassen = nil } }
        .alert("Offene Eingaben verwerfen?", isPresented: Binding(
            get: { verlassen != nil }, set: { if !$0 { verlassen = nil } }
        ), presenting: verlassen) { ziel in
            Button("Weiterarbeiten", role: .cancel) { verlassen = nil }
            Button("Verwerfen", role: .destructive) { ausführen(ziel) }
        } message: { _ in
            Text("Deine Eingaben und Skizzen auf diesem Blatt gehen dabei verloren.")
        }
        .writingToolsBehavior(.disabled)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .overlay { if phase != .active { Color(uiColor: .systemBackground).ignoresSafeArea() } }
    }
}

@MainActor
private struct Freiarbeit: View {
    let blatt: Freiheft.Blatt
    let beschäftigt: Bool
    @Binding var offen: Freiheft.Kennung?
    let senden: (Freiheft.Schritt) -> Void
    @Environment(\.scenePhase) private var phase
    @State private var text = ""
    @State private var meldung = ""
    @State private var notiz = Lernnotiz()
    @State private var zweiterWeg = Lernnotiz()
    @State private var spur: Antwortspur?
    @State private var formhinweis: String?
    @State private var angefragt = false
    @State private var beispiel: Formübung?
    @State private var vortrag = Vorleseauftrag()
    @State private var stimme: String?
    @State private var tonfehler = false
    @State private var fremdstimme: String?
    @State private var stimmenBereit = false
    @State private var aufgeklappt = false
    @State private var tonwunsch: Int?
    @State private var deutscherTonGewünscht = false
    @State private var schreibvergleich: String?
    @FocusState private var schreibt: Bool
    @AccessibilityFocusState private var fokus: Ziel?

    private enum Ziel: Hashable { case auskunft, rückblick, tipp, beispiel, vergleich, formtipp }
    private var f: Freifrage { blatt.frage }

    // Nur die Blattkennung geht an die Navigation. Auch vollständig
    // zurückgenommene Striche lassen sich hier noch wiederherstellen.
    private var hatEntwurf: Bool {
        !text.isEmpty || !notiz.text.isEmpty || notiz.skizze.kannZurück || notiz.skizze.kannVor ||
        !zweiterWeg.text.isEmpty || zweiterWeg.skizze.kannZurück || zweiterWeg.skizze.kannVor
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(f.frage).font(.title3.weight(.medium)).lineSpacing(4)
                .accessibilityIdentifier("frei-frage")
            if let genauer = f.präzisierung {
                Text(genauer).font(.headline).accessibilityIdentifier("frei-genauer")
            }
            Lesefenster(text: auftrag, fach: f.fach, ort: "kurz", beimÖffnen: tonAnhalten)
            if !blatt.fertig && blatt.klärung.offen == nil { vorlesen }
            if !blatt.abgaben.isEmpty || blatt.fertig {
                Text(blatt.text).accessibilityIdentifier("frei-stand").id("frei-rückmeldung")
                    .accessibilityFocused($fokus, equals: .rückblick)
            }
            if blatt.klärung.offen == nil, let a = blatt.abgaben.first, let s = f.prüfschrittImBlatt(a.befund) {
                Text("Zu deinem ersten Versuch · " + s).font(.headline)
                    .accessibilityIdentifier("frei-pruefschritt")
            }
            if phase == .active, let probe = spur?.anzeigen(auf: blatt) {
                VStack(alignment: .leading, spacing: 8) {
                    Label(blatt.abgaben.count == 1 ? "Probe zum ersten Versuch" : "Probe zur Korrektur",
                          systemImage: "magnifyingglass")
                        .font(.headline).accessibilityAddTraits(.isHeader)
                    if let stelle = probe.stelle {
                        Text("Lies noch einmal · «" + stelle + "»")
                            .font(.body.weight(.medium)).accessibilityIdentifier("frei-fundstelle")
                    }
                    Text(probe.impuls).lineSpacing(4)
                        .accessibilityIdentifier("frei-gegenprobe")
                }.padding(14).frame(maxWidth: .infinity, alignment: .leading)
                    .background(f.fach.farbe.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
                    .privacySensitive()
            }
            if blatt.darfNachfragen || blatt.klärung.benutzt {
                Klärhilfe(blatt: blatt) { schritt in
                    schreibt = false
                    tonAnhalten()
                    senden(.rückfrageV1(schritt))
                }
            }
            if blatt.klärung.offen == nil {
                hilfen
                if !blatt.fertig {
                    eingabe
                } else {
                    lösung
                }
            }
        }
        .sheet(item: $beispiel) { runde in
            if phase == .active, runde.gilt(auf: blatt) {
                FormbeispielView(runde: runde)
            }
        }
        .onChange(of: hatEntwurf) {
            if hatEntwurf { offen = blatt.id }
            else if offen == blatt.id { offen = nil }
        }
        .onChange(of: blatt.formhinweis) {
            if phase == .active && blatt.formhinweis && formhinweis != nil { fokus = .formtipp }
        }
        .onChange(of: blatt.formhilfe) {
            guard angefragt, phase == .active, blatt.formhilfe else { return }
            angefragt = false
            beispiel = Formübung(auf: blatt)
        }
        .onChange(of: blatt.abgaben.count) {
            beispiel = nil
            formhinweis = nil
            angefragt = false
            text = ""
            meldung = ""
            fokus = .rückblick
        }
        .onChange(of: blatt.fertig) {
            if blatt.fertig {
                beispiel = nil
                formhinweis = nil
                angefragt = false
                text = ""
                meldung = ""
                tonAnhalten()
                fokus = .rückblick
            }
        }
        .onChange(of: blatt.hilfen) { fokus = blatt.hilfen == 1 ? .tipp : .beispiel }
        .onChange(of: blatt.wechsel) { fokus = .vergleich }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: RunLoop.main)) { _ in
            tonAnhalten()
        }
        .onChange(of: phase) {
            if phase != .active {
                schreibt = false
                tonAnhalten()
                stimmenVergessen()
                spur = nil
                schreibvergleich = nil
                aufgeklappt = false
                beispiel = nil
                angefragt = false
                formhinweis = nil
                // Die Antwort bleibt wie die Notiz nur im offenen, verdeckten
                // Blatt. Abgabe, ausdrückliches Verwerfen oder Schliessen leeren sie.
                meldung = ""
            }
        }
        .onDisappear {
            tonAnhalten()
            stimmenVergessen()
            aufgeklappt = false
            spur = nil
            schreibvergleich = nil
        }
    }

    private func tonAnhalten() {
        deutscherTonGewünscht = false
        tonwunsch = nil
        vortrag.stoppe()
    }

    private func stimmenVergessen() {
        stimme = nil
        fremdstimme = nil
        stimmenBereit = false
        tonfehler = false
    }

    private var auftrag: String {
        [f.frage, f.präzisierung].compactMap { $0 }.joined(separator: " ")
    }

    private func sprechen() {
        guard let stimme, phase == .active, !blatt.fertig, blatt.vorlesen else { return }
        tonfehler = false
        vortrag.sprich(auftrag + " " + f.format, stimmenID: stimme) { tonfehler = true }
    }

    @ViewBuilder private var vorlesen: some View {
        if f.fach != .englisch && f.fach != .franzoesisch {
            Text("Vorlesen zählt als Hilfe.").font(.callout)
            Button {
                guard phase == .active, !beschäftigt, stimme != nil, !blatt.fertig else { return }
                schreibt = false
                if blatt.vorlesen {
                    sprechen()
                } else {
                    deutscherTonGewünscht = true
                    senden(.frageHören)
                }
            } label: {
                Label("Frage vorlesen", systemImage: "speaker.wave.2")
                    .frame(minHeight: 44)
            }
            .accessibilityIdentifier("frei-ton")
            .disabled(stimme == nil || beschäftigt)
            .task(id: phase) {
                guard phase == .active else { return }
                let s = await vortrag.stimme(für: ["de-CH", "de-DE"])
                guard !Task.isCancelled else { return }
                stimme = s
                tonfehler = s == nil
            }
            .onChange(of: blatt.vorlesen) {
                guard blatt.vorlesen, deutscherTonGewünscht else { return }
                deutscherTonGewünscht = false
                sprechen()
            }
            if blatt.vorlesen {
                Button { tonAnhalten() } label: {
                    Label("Vorlesen stoppen", systemImage: "stop.circle").frame(minHeight: 44)
                }.accessibilityIdentifier("frei-ton-stopp")
            }
            if tonfehler { Text("Die deutsche Stimme ist gerade nicht verfügbar.") }
        } else if !f.sprachabschnitte.isEmpty {
            sprachvorlesen
        }
    }

    private func abschnittHören(_ i: Int) {
        let teile = f.sprachabschnitte
        guard phase == .active, aufgeklappt, stimmenBereit, blatt.vorlesen, !blatt.fertig,
              blatt.klärung.offen == nil, teile.indices.contains(i) else { return }
        let teil = teile[i]
        guard let id = teil.sprache == .deutsch ? stimme : fremdstimme else { return }
        tonfehler = false
        vortrag.sprich(teil.text, stimmenID: id) { tonfehler = true }
    }

    @ViewBuilder private var sprachvorlesen: some View {
        let teile = f.sprachabschnitte
        DisclosureGroup(isExpanded: $aufgeklappt) {
            VStack(alignment: .leading, spacing: 12) {
                Text("Wähle einen Teil. Vorlesen zählt als Hilfe.").font(.callout)
                if stimmenBereit {
                    if stimme == nil { Text("Die deutsche Stimme fehlt. Du kannst mitlesen.") }
                    if fremdstimme == nil { Text("Für " + f.fach.titel + " fehlt die Stimme. Du kannst mitlesen.") }
                } else {
                    ProgressView("Stimmen suchen")
                }
                ForEach(teile.indices, id: \.self) { i in
                    let teil = teile[i]
                    if teil.text.contains(where: { $0.isLetter || $0.isNumber }) {
                        let fehlt = teil.sprache == .deutsch ? stimme == nil : fremdstimme == nil
                        Button {
                            guard phase == .active, stimmenBereit, !beschäftigt, !blatt.fertig, !fehlt else { return }
                            schreibt = false
                            if blatt.vorlesen {
                                abschnittHören(i)
                            } else {
                                tonwunsch = i
                                senden(.sprachfrageHörenV1)
                            }
                        } label: {
                            Label("Teil \(i + 1) · \(teil.sprache.titel) hören", systemImage: "speaker.wave.2")
                                .multilineTextAlignment(.leading).frame(minHeight: 44)
                        }
                        .disabled(!stimmenBereit || fehlt || beschäftigt)
                        .accessibilityIdentifier("frei-sprachton-\(i)")
                        Text(teil.text.trimmingCharacters(in: .whitespacesAndNewlines))
                            .font(.callout).environment(\.locale, teil.sprache.sprachort)
                    }
                }
                if tonfehler { Text("Der Ton ist nicht gestartet. Versuch es noch einmal oder lies mit.") }
                if blatt.vorlesen {
                    Button { tonAnhalten() } label: {
                        Label("Vorlesen stoppen", systemImage: "stop.circle").frame(minHeight: 44)
                    }.accessibilityIdentifier("frei-sprachton-stopp")
                }
            }
        } label: {
            Label("Frage in beiden Sprachen hören", systemImage: "speaker.wave.2")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("frei-sprachton")
        .task(id: aufgeklappt) {
            guard aufgeklappt, phase == .active else { return }
            stimmenVergessen()
            let deutsch = await vortrag.stimme(für: ["de-CH", "de-DE"])
            guard !Task.isCancelled else { return }
            let andere = await vortrag.stimme(für: f.fach == .englisch ? ["en-GB", "en-US"] : ["fr-CH", "fr-FR"])
            guard !Task.isCancelled else { return }
            stimme = deutsch
            fremdstimme = andere
            stimmenBereit = true
        }
        .onChange(of: blatt.vorlesen) {
            guard blatt.vorlesen, let i = tonwunsch else { return }
            tonwunsch = nil
            abschnittHören(i)
        }
        .onChange(of: aufgeklappt) {
            if !aufgeklappt {
                tonAnhalten()
                stimmenVergessen()
            }
        }
    }

    @ViewBuilder private var hilfen: some View {
        if blatt.hilfen >= 1 {
            Text("Tipp · " + f.tipp).accessibilityIdentifier("frei-tipp")
                .accessibilityFocused($fokus, equals: .tipp)
        }
        if blatt.hilfen == 2 {
            Text("Beispiel · " + f.beispiel).accessibilityIdentifier("frei-beispiel")
                .accessibilityFocused($fokus, equals: .beispiel)
        }
        if !blatt.fertig && blatt.hilfen < 2 {
            Button {
                schreibt = false
                senden(.hilfe(blatt.hilfen + 1))
            } label: {
                Label(blatt.hilfen == 0 ? "Tipp holen" : "Anderes Beispiel anschauen", systemImage: "lightbulb")
                    .frame(minHeight: 44)
            }.accessibilityIdentifier("frei-hilfe")
        }
    }

    private var offeneForm: String {
        "Diese Form kann ich nicht sicher prüfen. Sie zählt nicht als Fehler. Schreib es anders oder vergleiche selbst."
    }

    private func prüfen() {
        guard phase == .active, !beschäftigt, !blatt.fertig else { return }
        schreibt = false
        switch f.prüfen(text) {
        case .zurück(let grund):
            let tipp = f.eingabehinweis(text)
            // Nur die neutrale Stellenzahl ist sofort sichtbar. Andere
            // Rückgabetexte können die Bedeutung oder die Endung verraten.
            let nurStellen = f.stellenhinweis(text) == grund
            formhinweis = nurStellen ? tipp : tipp.map { $0 + " " + grund }
            meldung = tipp == nil || nurStellen ? grund : offeneForm
            fokus = .auskunft
        case .offen:
            formhinweis = f.eingabehinweis(text)
            meldung = offeneForm
            fokus = .auskunft
        case .erkannt(let b):
            tonAnhalten()
            schreibvergleich = b.passt ? f.schreibvergleich(text) : nil
            spur = Antwortspur(blatt: blatt, eingabe: text)
            senden(.abgeben(b))
        }
    }

    @ViewBuilder private var formhilfe: some View {
        if let formhinweis {
            if blatt.formhinweis {
                Text(formhinweis).lineSpacing(4).accessibilityIdentifier("frei-form-hinweis")
                    .accessibilityFocused($fokus, equals: .formtipp)
                    .privacySensitive()
            } else {
                Button {
                    guard !beschäftigt, phase == .active, !blatt.fertig,
                          blatt.klärung.offen == nil, f.eingabehinweis(text) != nil else { return }
                    schreibt = false
                    tonAnhalten()
                    senden(.formhinweisV1)
                } label: {
                    Label("Hinweis zu deiner Eingabe holen", systemImage: "text.magnifyingglass")
                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                }.accessibilityIdentifier("frei-form-tipp")
            }
        }
        if formhinweis != nil || blatt.darfFormübungNachAngabe(entwurf: text) {
            Button {
                guard !beschäftigt, phase == .active, !blatt.fertig, blatt.klärung.offen == nil,
                      blatt.darfFormübungNachAngabe(entwurf: text) ||
                        (formhinweis != nil && f.eingabehinweis(text) != nil) else { return }
                schreibt = false
                tonAnhalten()
                if blatt.formhilfe {
                    beispiel = Formübung(auf: blatt)
                } else {
                    angefragt = true
                    senden(.formhilfeV1)
                }
            } label: {
                Label("Antwortform am Beispiel üben", systemImage: "square.and.pencil")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .accessibilityIdentifier("frei-form-start")
            Text(formhinweis == nil
                 ? "Du kannst an einer anderen Aufgabe üben. Die Anfrage zählt als Hilfe. Deine Antwort bleibt im Feld. Was du im Beispiel wählst oder schreibst, wird nicht gespeichert."
                 : "Hinweis und Übung zählen jeweils als Hilfe. Deine Antwort bleibt im Feld. Was du im Beispiel wählst oder schreibst, wird nicht gespeichert.")
                .font(.footnote)
        }
    }

    private var eingabe: some View {
        VStack(alignment: .leading, spacing: 12) {
            Lernentwurf(notiz: $notiz, mitSchreibknopf: false)
            Text(f.format).font(.headline)
            if f.art == .genau { Text("Die genaue Schreibweise zählt.") }
            Text("Lass Namen, Adressen und Telefonnummern weg. Geprüft wird nur die Zeile hier.")
                .font(.callout)
            TextField(blatt.abgaben.isEmpty ? "Deine Antwort" : "Dein zweiter Versuch", text: $text)
                .textFieldStyle(.roundedBorder)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .focused($schreibt).submitLabel(.done)
                .onSubmit { schreibt = false }
                .accessibilityIdentifier("frei-antwort")
                .onChange(of: text) {
                    meldung = ""
                    formhinweis = nil
                    angefragt = false
                }
            if f.art == .zahl {
                WertblattTaste(art: .ganz, titel: "Deine Antwort", kennung: "frei-blatt", wert: $text) {
                    schreibt = false
                    tonAnhalten()
                }
            }
            if !meldung.isEmpty || blatt.klärung.angabe == .eingabe {
                if !meldung.isEmpty {
                    Text(meldung).accessibilityIdentifier("frei-offen")
                        .accessibilityFocused($fokus, equals: .auskunft)
                }
                formhilfe
                if !meldung.isEmpty && !text.isEmpty {
                    Button("Eingabe leeren") {
                        text = ""
                        meldung = ""
                        schreibt = true
                    }.frame(minHeight: 44).accessibilityIdentifier("frei-leeren")
                }
            }
            Button { prüfen() } label: {
                Label(blatt.abgaben.isEmpty ? "Antwort prüfen" : "Korrektur prüfen", systemImage: "checkmark.circle")
                    .frame(minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityIdentifier("frei-pruefen")
            Text("Mit dem eigenen Vergleich beendest du den Versuch. Der Text im Feld wird dabei nicht geprüft.")
                .font(.callout)
            Button("Beenden und selbst vergleichen") {
                schreibt = false
                tonAnhalten()
                spur = nil
                senden(.vergleichen)
            }.frame(minHeight: 44).accessibilityIdentifier("frei-selbst")
        }
    }

    private var lösung: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(f.auflösung).padding().frame(maxWidth: .infinity, alignment: .leading)
                .background(f.fach.farbe.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
                .accessibilityIdentifier("frei-loesung")
            if phase == .active, blatt.abgaben.last?.befund.passt == true, let schreibvergleich {
                Label(schreibvergleich, systemImage: "pencil.line").lineSpacing(4)
                    .accessibilityIdentifier("frei-schreibvergleich").privacySensitive()
            }
            // Auch ein leeres Blatt kann noch zurückgenommene Striche enthalten.
            // Beim Löschen des letzten Zeichens bleiben Fokus und Feld erhalten.
            Lernentwurf(notiz: $notiz, mitSchreibknopf: false, abschnitt: .ersteIdee)
            NavigationLink {
                LernlektionView(lektion: f.seite)
            } label: {
                Label("Nachlesen · " + f.seite.titel, systemImage: "book").frame(minHeight: 44)
            }.accessibilityIdentifier("frei-lernen")
            if let kurs = Grundkurs.finden(f.id) {
                GrundkursKnopf(kurs: kurs, kennung: "frei-grundlage", stoppen: { tonAnhalten() })
            }
            Divider()
            Text("Jetzt anders").font(.headline).accessibilityAddTraits(.isHeader)
            Text(f.zeigen).accessibilityIdentifier("frei-transfer")
            Lernentwurf(notiz: $zweiterWeg, mitSchreibknopf: false, abschnitt: .weitereIdee)
            if blatt.wechsel {
                Text(f.vergleich).accessibilityIdentifier("frei-vergleich")
                    .accessibilityFocused($fokus, equals: .vergleich)
                if blatt.eindruck == nil {
                    Text("Wie ist es dir ergangen? Deine Angabe ist freiwillig.")
                    ForEach(Freiheft.Eindruck.allCases, id: \.rawValue) { e in
                        Button(e.text) { senden(.einschätzen(e)) }
                            .frame(minHeight: 44).accessibilityIdentifier("frei-eindruck-" + e.rawValue)
                    }
                } else if let e = blatt.eindruck {
                    Text("Deine Angabe · " + e.text).accessibilityIdentifier("frei-eigen")
                }
            } else {
                Button("Mit einem möglichen Weg vergleichen") { senden(.zeigen) }
                    .frame(minHeight: 44).accessibilityIdentifier("frei-zeigen")
            }
        }
    }
}

/// Beim eigenen Vergleich zu Hause bleiben auch die Rückfragen flüchtig.
/// Eine Wahl wird erst mit der gesonderten Taste ins Heft übernommen.
@MainActor
private struct Klärhilfe: View {
    let blatt: Freiheft.Blatt
    let senden: (Klärung.Schritt) -> Void
    @State private var ausgeklappt = false
    @State private var angabe = false
    @AccessibilityFocusState private var fokus: Bool
    private var hilfe: Klärung { blatt.klärung }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let offen = hilfe.offen {
                Klärblatt(probe: offen, fach: blatt.frage.fach, senden: senden).id(offen.id)
            } else {
                if hilfe.benutzt && blatt.darfNachfragen {
                    Text(hilfe.rückblick).font(.headline)
                        .accessibilityIdentifier("klaer-rat").accessibilityFocused($fokus)
                }
                Heftschalter(titel: hilfe.benutzt ? "Meine Rückfragen" : "Wo hakt es? Zwei kurze Fragen",
                             symbol: "text.magnifyingglass", kennung: "klaer-menue", offen: $ausgeklappt)
                if ausgeklappt {
                    VStack(alignment: .leading, spacing: 12) {
                        if let a = hilfe.angabe {
                            Text("Deine Angabe · " + a.text).accessibilityIdentifier("klaer-eigen")
                        }
                        ForEach(hilfe.blätter) { b in
                            ergebnis(b)
                        }
                        if blatt.darfNachfragen { auswahl }
                    }.padding(.top, 8)
                }
            }
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(blatt.frage.fach.farbe.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        .onChange(of: hilfe.offen?.art) { alt, neu in
            if alt != nil && neu == nil {
                ausgeklappt = true
                fokus = true
            }
        }
        .onChange(of: blatt.fertig) { if blatt.fertig { ausgeklappt = false } }
        .onChange(of: hilfe.angabe) { fokus = true }
    }

    @ViewBuilder private var auswahl: some View {
        if !hilfe.benutzt {
            Text("Die Fragen sind freiwillig. Du kannst auch direkt eine zweite Antwort eingeben.")
            DisclosureGroup("Das wollte ich sagen", isExpanded: $angabe) {
                ForEach(Klärung.EigeneAngabe.allCases, id: \.rawValue) { a in
                    Button(a.text) { senden(.angeben(a)) }
                        .frame(minHeight: 44).accessibilityIdentifier("klaer-angabe-" + a.rawValue)
                }
            }.accessibilityIdentifier("klaer-angaben")
        }
        if let vorschlag = hilfe.vorschlag {
            Text("Mein Vorschlag · " + vorschlag.titel).font(.callout)
        }
        ForEach(hilfe.verbleibend, id: \.rawValue) { art in
            Button {
                senden(.öffnen(art))
            } label: {
                Label(art.titel, systemImage: art == .auftrag ? "text.alignleft" : "pencil")
                    .multilineTextAlignment(.leading).frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("klaer-start-" + art.rawValue)
        }
        Text("Das Ergebnis deines ersten Versuchs bleibt erhalten. Die Fragen geben keine Note.").font(.footnote)
    }

    @ViewBuilder private func ergebnis(_ b: Klärung.Blatt) -> some View {
        Divider()
        Text(b.frage).font(.headline)
        if let w = b.wahl, let erklärung = b.auflösung {
            Text("Deine Wahl · " + b.optionen[w])
            Text(erklärung).accessibilityIdentifier("klaer-antwort-" + b.art.rawValue)
        } else if b.ausgelassen {
            Text("Ausgelassen · ohne Wertung").accessibilityIdentifier("klaer-leer-" + b.art.rawValue)
        }
    }
}

@MainActor
private struct Klärblatt: View {
    let probe: Klärung.Blatt
    let fach: Reisefach
    let senden: (Klärung.Schritt) -> Void
    @State private var auswahl: Int?
    @AccessibilityFocusState private var fokus: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(probe.art.titel).font(.headline).accessibilityAddTraits(.isHeader)
            Text(probe.frage).font(.title3).lineSpacing(4)
                .accessibilityIdentifier("klaer-frage").accessibilityFocused($fokus)
            Lesefenster(text: probe.frage, fach: fach, ort: "rueckfrage")
            if fach != .englisch && fach != .franzoesisch {
                Zielton(text: probe.sprechtext, fach: fach, freigegeben: probe.vorlesen) {
                    senden(.vorlesen(probe.art))
                }
            }
            ForEach(probe.optionen.indices, id: \.self) { i in
                Button {
                    auswahl = i
                } label: {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: auswahl == i ? "checkmark.circle.fill" : "circle")
                            .accessibilityHidden(true)
                        Text(probe.optionen[i]).multilineTextAlignment(.leading)
                    }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.bordered)
                .accessibilityAddTraits(auswahl == i ? .isSelected : [])
                .accessibilityIdentifier("klaer-wahl-\(i)")
            }
            Button("Wahl prüfen") {
                if let auswahl { senden(.bestätigen(probe.art, auswahl)) }
            }
            .buttonStyle(.borderedProminent).disabled(auswahl == nil)
            .frame(minHeight: 44).accessibilityIdentifier("klaer-pruefen")
            Button("Ohne Antwort zurück zur Kurzaufgabe") { senden(.auslassen(probe.art)) }
                .frame(minHeight: 44).accessibilityIdentifier("klaer-auslassen")
            Text("Die Taste «Ohne Antwort zurück zur Kurzaufgabe» lässt diese Frage aus. Eine Wahl zählt erst nach «Wahl prüfen».")
                .font(.footnote)
        }
        .onAppear { fokus = true }
    }
}

@MainActor
private struct FormbeispielView: View {
    @State var runde: Formübung
    @State private var lesestopp = 0
    @State private var selbstSchreiben = false
    @Environment(\.dismiss) private var schliessen
    @Environment(\.scenePhase) private var phase
    @AccessibilityFocusState private var erklärt: Bool

    var body: some View {
        NavigationStack {
            ScrollViewReader { scroll in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Ein anderes Beispiel").font(.headline).accessibilityAddTraits(.isHeader)
                        Text(runde.frage).font(.title3).lineSpacing(4)
                            .accessibilityIdentifier("form-frage")
                        Lesefenster(text: runde.frage, fach: runde.fach, ort: "form-frage", beimÖffnen: { lesestopp &+= 1 })
                        ForEach(runde.angebote.indices, id: \.self) { i in
                            wahl(i)
                        }
                        if let grund = runde.rückmeldung {
                            Text(grund).font(.headline).lineSpacing(4)
                                .accessibilityFocused($erklärt)
                                .accessibilityIdentifier("form-grund").id("grund")
                            Lesefenster(text: grund, fach: runde.fach, ort: "form-grund", beimÖffnen: { lesestopp &+= 1 })
                            if runde.schreibprobe != nil {
                                Button { selbstSchreiben = true } label: {
                                    Label("Jetzt selbst schreiben", systemImage: "pencil.line")
                                        .multilineTextAlignment(.leading).frame(minHeight: 44)
                                }
                                .buttonStyle(.borderedProminent)
                                .accessibilityIdentifier("form-selbst")
                                Text("Neue Frage ohne Auswahl. Auch hier wird deine Eingabe nicht gespeichert.")
                                    .font(.callout)
                            }
                        } else {
                            Button("Wahl prüfen") { runde.prüfen() }
                                .buttonStyle(.borderedProminent)
                                .frame(minHeight: 44)
                                .disabled(runde.wahl == nil).accessibilityIdentifier("form-pruefen")
                        }
                        Formleser(teile: runde.hörteile, kennung: "form-ton", stoppSignal: lesestopp)
                            .id(runde.bestätigt)
                        Button("Zurück zu meiner Antwort") { schliessen() }
                            .frame(minHeight: 44).accessibilityIdentifier("form-zurueck")
                        Text("Ändere deine Antwort im eigenen Feld, wenn du möchtest. Dort kannst du sie prüfen lassen.")
                            .font(.callout)
                    }
                    .frame(maxWidth: 640, alignment: .leading).padding()
                }
                .onChange(of: runde.bestätigt) {
                    if runde.bestätigt {
                        scroll.scrollTo("grund", anchor: .center)
                        erklärt = true
                    }
                }
            }
            .navigationDestination(isPresented: $selbstSchreiben) {
                if let probe = runde.schreibprobe, phase == .active {
                    FormschreibprobeView(probe: probe, zurück: { schliessen() })
                }
            }
            .navigationTitle("Antwortform üben")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Schliessen") { schliessen() }
                }
            }
        }
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .onChange(of: phase) { if phase != .active { schliessen() } }
    }

    private func wahl(_ i: Int) -> some View {
        let markiert = runde.wahl == i
        let urteil = runde.passt(i)
        let beschreibung = urteil.map { $0 ? "Passt zum Beispiel" : "Passt hier nicht" } ?? ""
        return Button {
            runde.wählen(i)
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Image(systemName: markiert ? "checkmark.circle.fill" : "circle").accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(runde.angebote[i]).font(.title3.weight(.medium))
                        .multilineTextAlignment(.leading)
                    if urteil != nil {
                        Label(beschreibung, systemImage: urteil == true ? "checkmark" : "xmark")
                            .font(.callout)
                    }
                }
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(12).contentShape(Rectangle())
            .background(runde.fach.farbe.opacity(markiert ? 0.16 : 0.06), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(.primary, lineWidth: markiert ? 2 : 1))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Eingabe \(i + 1). " + (runde.lesart(i) ?? ""))
        .accessibilityValue(beschreibung)
        .accessibilityAddTraits(markiert ? .isSelected : [])
        .disabled(runde.bestätigt)
        .accessibilityIdentifier("form-wahl-\(i)")
    }
}

@MainActor
private struct FormschreibprobeView: View {
    @State var probe: Formschreibprobe
    @State private var lesestopp = 0
    let zurück: () -> Void
    @State private var text = ""
    @Environment(\.scenePhase) private var phase
    @FocusState private var schreibfeld: UUID?
    @State private var sichtbar = false
    @AccessibilityFocusState private var leseziel: Formschreibprobe.Leseziel?
    private var aktiv: Bool { sichtbar && phase == .active }

    var body: some View {
        let stand = probe.fassung
        let wunsch = probe.lesewunsch
        ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Ein neuer Versuch zum Üben").font(.headline).accessibilityAddTraits(.isHeader)
                        .accessibilityFocused($leseziel, equals: .aufgabe)
                        .id("aufgabe")
                    Text(probe.frage).font(.title3).lineSpacing(4).accessibilityIdentifier("schreib-frage")
                    Lesefenster(text: probe.frage, fach: probe.fach, ort: "schreib-frage", beimÖffnen: { lesestopp &+= 1 })
                    Text(probe.format).font(.headline)
                    Text("Lass persönliche Angaben weg. Dein Eintrag bleibt nur in dieser Übung.")
                        .font(.callout)
                    eingabe(stand)
                    if let meldung = probe.rückmeldung {
                        Text(meldung).font(.headline).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                            .accessibilityFocused($leseziel, equals: probe.stand == .verglichen ? .vergleich : .antwort)
                            .accessibilityIdentifier("schreib-antwort").id("antwort")
                    }
                    if probe.stand == .verglichen {
                        Button("Noch einmal selbst schreiben") {
                            probe.vonVorn(&text, von: stand, aktiv: aktiv)
                        }.frame(minHeight: 44).accessibilityIdentifier("schreib-neu")
                    }
                    hilfen(stand)
                    if probe.kannVergleichen {
                        Button("Lösung und Erklärung vergleichen") {
                            guard aktiv, stand == probe.fassung else { return }
                            schreibfeld = nil
                            probe.vergleichen()
                        }
                        .frame(minHeight: 44).accessibilityIdentifier("schreib-vergleich")
                    }
                    Formleser(teile: probe.hörteile, kennung: "schreib-ton", stoppSignal: lesestopp,
                              tipps: probe.tipps.count)
                        .id(probe.hörteile.map(\.text))
                    Button("Zurück zu meiner Antwort", action: zurück)
                        .frame(minHeight: 44).accessibilityIdentifier("schreib-zurueck")
                }
                .frame(maxWidth: 640, alignment: .leading).padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .task(id: wunsch) {
                guard let wunsch else { return }
                await Task.yield()
                guard !Task.isCancelled, probe.erlaubt(wunsch, aktiv: aktiv) else { return }
                switch wunsch.ziel {
                case .aufgabe:
                    scroll.scrollTo("aufgabe", anchor: .top)
                case .eingabe:
                    scroll.scrollTo(wunsch.fassung, anchor: .center)
                    schreibfeld = wunsch.fassung
                case .antwort, .vergleich:
                    scroll.scrollTo("antwort", anchor: .top)
                case .hilfe(let nummer):
                    scroll.scrollTo("schreib-tipp-\(nummer)", anchor: .top)
                }
                leseziel = wunsch.ziel
            }
        }
        .navigationTitle("Selbst schreiben").navigationBarTitleDisplayMode(.inline)
        .privacySensitive()
        .accessibilityHidden(phase != .active)
        .onAppear { sichtbar = true }
        .onChange(of: phase) {
            if phase != .active { leeren() }
        }
        .onDisappear { sichtbar = false; leeren() }
    }

    @ViewBuilder private func eingabe(_ stand: UUID) -> some View {
        TextField("Dein Eintrag", text: Binding(get: { text }, set: { wert in
            probe.ändern(&text, auf: wert, von: stand, aktiv: aktiv)
        }), axis: .vertical)
            .lineLimit(1...4).textFieldStyle(.roundedBorder)
            .autocorrectionDisabled().textInputAutocapitalization(.never)
            .writingToolsBehavior(.disabled)
            .focused($schreibfeld, equals: stand)
            .accessibilityFocused($leseziel, equals: .eingabe)
            .accessibilityIdentifier("schreib-eingabe")
            .disabled(probe.stand == .verglichen)
            .id(stand)
        if probe.stand != .verglichen {
            Button("Eintrag prüfen") {
                guard aktiv, stand == probe.fassung else { return }
                probe.kontrollieren(&text, von: stand, aktiv: aktiv)
                schreibfeld = nil
            }
            .buttonStyle(.borderedProminent).frame(minHeight: 44)
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityIdentifier("schreib-pruefen")
        }
    }

    @ViewBuilder private func hilfen(_ stand: UUID) -> some View {
        ForEach(Array(probe.tipps.enumerated()), id: \.offset) { index, tipp in
            let nummer = index + 1
            let titel = index == 0 ? "Denkanstoss" : "Anderer Weg"
            VStack(alignment: .leading, spacing: 8) {
                Text(titel).font(.headline).accessibilityAddTraits(.isHeader)
                Text(tipp).lineSpacing(4).fixedSize(horizontal: false, vertical: true)
                    .accessibilityFocused($leseziel, equals: .hilfe(nummer))
                    .accessibilityIdentifier("schreib-tipp-\(nummer)")
            }
            .padding(12).frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            .id("schreib-tipp-\(nummer)")
        }
        if let nummer = probe.nächsteHilfe {
            Button(nummer == 1 ? "Gib mir einen Tipp" : "Zeig mir einen anderen Weg") {
                probe.helfen(nummer, von: stand, aktiv: aktiv)
            }
            .buttonStyle(.bordered).frame(minHeight: 44)
            .accessibilityIdentifier("schreib-hilfe-\(nummer)")
        }
        if probe.kannErneut {
            Button {
                guard aktiv, stand == probe.fassung, probe.kannErneut else { return }
                lesestopp &+= 1
                leseziel = nil
                schreibfeld = nil
                probe.überarbeiten(von: stand, aktiv: aktiv)
            } label: {
                Label("Eintrag verbessern", systemImage: "pencil")
                    .frame(minHeight: 44)
            }
            .buttonStyle(.bordered)
            .accessibilityHint("Dein Eintrag und die geöffneten Tipps bleiben stehen.")
            .accessibilityIdentifier("schreib-verbessern")
            Button("Feld leeren und neu versuchen") {
                guard aktiv, stand == probe.fassung, probe.kannErneut else { return }
                lesestopp &+= 1
                probe.erneut(&text, von: stand, aktiv: aktiv)
                leseziel = nil
                schreibfeld = nil
            }.frame(minHeight: 44).accessibilityIdentifier("schreib-erneut")
        }
    }

    private func leeren() {
        schreibfeld = nil
        leseziel = nil
        probe.neu()
        text = ""
    }
}

/// Die Taste zeigt nur während einer echten Anfrage oder laufenden
/// Wiedergabe Stopp. Ein Fehler bleibt beim betroffenen Teil lesbar.
struct Formton {
    struct Anfrage: Equatable, Sendable {
        let id = UUID()
        let teil: Int
    }

    private(set) var anfrage: Anfrage?
    private(set) var meldung = ""
    private(set) var meldeteil: Int?

    mutating func tippen(_ teil: Int) {
        let wieder = anfrage?.teil == teil
        self = Formton()
        if !wieder { anfrage = Anfrage(teil: teil) }
    }

    mutating func gestartet(_ wunsch: Anfrage) {
        guard anfrage == wunsch else { return }
        meldeteil = wunsch.teil
        meldung = "Ton gestartet."
    }

    mutating func abschliessen(_ wunsch: Anfrage, fehler: String? = nil) {
        guard anfrage == wunsch else { return }
        anfrage = nil
        meldeteil = fehler == nil ? nil : wunsch.teil
        meldung = fehler ?? ""
    }
}

@MainActor
private struct Formleser: View {
    let teile: [Sprachstück]
    let kennung: String
    let stoppSignal: Int
    var tipps = 0
    @State private var dienst = Vorleseauftrag()
    @State private var offen = false
    @State private var ton = Formton()
    private var auswahl: Int? { ton.anfrage?.teil }
    @Environment(\.scenePhase) private var phase

    var body: some View {
        if teile.count == 1, let teil = teile.first, teil.fach == .deutsch {
            Zielton(text: teil.text, fach: .deutsch, freigegeben: true, kennung: kennung,
                    stoppSignal: stoppSignal, anfragen: {})
        } else if !teile.isEmpty {
            DisclosureGroup(tipps == 0 ? "In Teilen hören" : "Text und Tipps anhören", isExpanded: $offen) {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(teile.indices, id: \.self) { i in
                        let teil = teile[i]
                        let hilfe = i - (teile.count - tipps)
                        Button {
                            guard phase == .active else { return }
                            dienst.stoppe()
                            ton.tippen(i)
                        } label: {
                            Label(hilfe < 0 ? "Teil \(i + 1) · " + teil.fach.titel
                                            : (hilfe == 0 ? "Denkanstoss" : "Anderer Weg"),
                                  systemImage: auswahl == i ? "stop.circle" : "speaker.wave.2")
                                .frame(minHeight: 44)
                        }
                        .accessibilityValue(auswahl == i ? "Ausgewählt, tippen zum Stoppen" : "Vorlesen")
                        .accessibilityIdentifier(kennung + "-" + String(i))
                        Text(teil.text).environment(\.locale, teil.fach.sprachort)
                        if ton.meldeteil == i {
                            Text(ton.meldung).font(.callout).accessibilityIdentifier(kennung + "-status")
                        }
                    }
                    Button("Ton stoppen") { stoppen() }.frame(minHeight: 44)
                        .accessibilityIdentifier(kennung + "-stopp")
                }.padding(.vertical, 8)
            }
            .accessibilityIdentifier(kennung)
            .task(id: ton.anfrage) {
                guard let ziel = ton.anfrage, teile.indices.contains(ziel.teil),
                      offen, phase == .active, !Task.isCancelled else { return }
                let teil = teile[ziel.teil]
                let stimme = await dienst.stimme(für: teil.fach.sprachstimmen)
                guard !Task.isCancelled, ton.anfrage == ziel, offen, phase == .active else { return }
                guard let stimme else {
                    ton.abschliessen(ziel, fehler: "Für diesen Teil ist keine passende Stimme verfügbar.")
                    return
                }
                dienst.sprich(teil.text, stimmenID: stimme, gestartet: {
                    ton.gestartet(ziel)
                }, fehlt: {
                    ton.abschliessen(ziel, fehler: "Der Ton fehlt. Du kannst den Abschnitt hier lesen.")
                })
                await dienst.bisTonende()
                guard !Task.isCancelled else { return }
                ton.abschliessen(ziel)
            }
            .beiTonunterbruch { stoppen() }
            .onChange(of: stoppSignal) { stoppen() }
            .onChange(of: offen) { if !offen { stoppen() } }
            .onChange(of: phase) { if phase != .active { stoppen() } }
            .onDisappear { stoppen() }
        }
    }

    private func stoppen() {
        ton = Formton()
        dienst.stoppe()
    }
}
