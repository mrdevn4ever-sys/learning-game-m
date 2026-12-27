import SwiftUI
import TaskEngine

/// Die Ansicht bleibt ein Kind des zeitlich begrenzten Reisebuchs.
/// Keine Navigation ausserhalb des geschützten Bereichs, keine Profilwerte.
@MainActor
struct PrimarstufenView: View {
    let kanton: Reisekanton
    @State private var offen = false
    @State private var fach = Reisefach.mathematik
    @State private var zyklus = 0
    @State private var lücken = false
    @State private var suche = ""
    @State private var plan: Primarstufen?
    @State private var fehlend = false

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 12) {
                    if let plan {
                        Text("Alle Klassen · \(kanton.rawValue)").font(.headline)
                        Text("Die Übersicht zeigt, welche Teilaufgaben Chnobel zu einer Stufe nennt. Sie bewertet kein Kind. Ergänzende Vorschläge beziehen sich auf einzelne Aufträge und sind fachlich noch zu prüfen. Für Stufen ohne Zuordnung können verwandte Aufgaben vorhanden sein.")
                        Picker("Fach", selection: $fach) {
                            ForEach(Reisefach.allCases, id: \.self) { f in Text(f.titel).tag(f) }
                        }
                        .onChange(of: fach) { suche = ""; zyklus = 0; lücken = false }
                        if fach == .bne {
                            querschnitt(plan)
                        } else {
                            auswahl(plan)
                        }
                    } else if fehlend {
                        Text("Das Stufenregister ist nicht verfügbar.")
                    } else {
                        ProgressView("Stufen ordnen …")
                    }
                }
                .task(id: kanton) {
                    let ort = kanton
                    let daten = await Task.detached(priority: .medium) { Primarstufen.für(ort) }.value
                    guard !Task.isCancelled else { return }
                    plan = daten
                    fehlend = daten == nil
                }
            }
        } label: {
            Label("Lehrplan durchsuchen", systemImage: "list.bullet.rectangle")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("reisebuch-primarstufen")
    }

    @ViewBuilder private func auswahl(_ plan: Primarstufen) -> some View {
        let filter: Int? = zyklus == 0 ? nil : zyklus
        let gruppe = plan.aufbauten(fach: fach, zyklus: filter, nurLücken: lücken, suche: suche)
        let ergänzungen = plan.allgemein(fach: fach, zyklus: filter, suche: suche)
        Picker("Zyklus", selection: $zyklus) {
            Text("Beide Zyklen").tag(0)
            Text("Kindergarten bis 2. Klasse").tag(1)
            Text("3. bis 6. Klasse").tag(2)
        }
        TextField("Thema oder Code", text: $suche)
            .textInputAutocapitalization(.never).autocorrectionDisabled()
            .textFieldStyle(.roundedBorder).privacySensitive()
            .accessibilityIdentifier("stufen-suche")
        Toggle("Nur Aufbauten mit offenen Stufen", isOn: $lücken)
        if gruppe.isEmpty && (lücken || ergänzungen.isEmpty) {
            Text("Kein passender Aufbau. Prüfe Fach, Zyklus und Suchbegriff.")
        }
        Text("Bei gemeinsamen Stufen zeigen wir die Aufgaben beider Zyklen. Der Grundanspruch gilt zum Ende des jeweiligen Zyklus. Der Orientierungspunkt betrifft das Ende der 4. Klasse.")
            .font(.subheadline)
        ForEach(gruppe) { z in
            Aufbauzeile(kanton: kanton, plan: plan, aufbau: z, zyklus: filter)
        }
        if !lücken && !ergänzungen.isEmpty {
            Text("Weitere Verweise ausserhalb der einzelnen Stufen").font(.headline)
            Text("Hier gilt die Klassenempfehlung der Redaktion. Diese Verweise betreffen die Kompetenz oder den Bereich. Eine Zuordnung zu allen Strängen oder Stufen lässt sich daraus nicht ableiten.").font(.subheadline)
            allgemeineVerweise(ergänzungen)
        }
        if fach == .informatik && suche.isEmpty && !lücken {
            Text("Digitale Anwendungen in den Fächern").font(.headline)
            ForEach(plan.anwendungen.filter { zyklus == 0 || $0.zyklen.contains(zyklus) }) { anwendung in
                DisclosureGroup {
                    Text("Querverweise im Lehrplan, teils bis Zyklus 3").font(.subheadline.bold())
                    Text(anwendung.verweise.joined(separator: " · "))
                    Text("PDF-Blatt " + anwendung.seiten.map { String($0) }.joined(separator: ", "))
                    Text(verbatim: anwendung.url).font(.footnote)
                } label: {
                    Text(anwendung.bereich + " · " + anwendung.thema).frame(minHeight: 44)
                }
            }
        }
    }

    @ViewBuilder private func allgemeineVerweise(_ gruppen: [Primarstufen.Verweisgruppe]) -> some View {
        ForEach(gruppen) { gruppe in
            DisclosureGroup {
                ForEach(gruppe.kennungen, id: \.self) { id in
                    Teilbezug(id: id, kanton: kanton)
                }
            } label: {
                Text(gruppe.titel).frame(minHeight: 44)
            }
        }
    }

    @ViewBuilder private func querschnitt(_ plan: Primarstufen) -> some View {
        Text("Sieben Themen über die Fächer hinweg. Zu 40 der 42 Lernseiten und Anwendungen gibt es thematische Bezüge. Zwei bleiben ohne eindeutige Zuordnung. Zwölf zusätzliche Geschichten ergänzen die Themen. Hier werden keine Kompetenzstufen gezählt.")
        allgemeineVerweise(plan.allgemein(fach: .bne, zyklus: nil))
        ForEach(plan.bne) { thema in
            DisclosureGroup {
                Text(thema.grenze)
                if let art = thema.geschichte {
                    ForEach(1...6, id: \.self) { klasse in
                        if let g = Entscheidungsgeschichte.für(klasse).first(where: { $0.thema == art }) {
                            DisclosureGroup {
                                Text(g.wissen)
                                Text(g.grenze)
                                Text(verbatim: g.id).font(.footnote)
                            } label: {
                                Text("Geschichte · \(klasse). Klasse · " + g.titel).frame(minHeight: 44)
                            }
                        }
                    }
                }
                ForEach(thema.ids, id: \.self) { id in
                    Teilbezug(id: id, kanton: kanton)
                }
                Text("Ausgabe \(thema.ausgabe) · Abruf 27.12.2026").font(.footnote)
                Text(verbatim: thema.url).font(.footnote)
            } label: {
                Text(thema.thema).frame(minHeight: 44)
            }
        }
    }
}

private struct Aufbauzeile: View {
    let kanton: Reisekanton
    let plan: Primarstufen
    let aufbau: Primarstufen.Aufbau
    let zyklus: Int?
    @State private var offen = false

    var body: some View {
        let stufen = plan.stufen(aufbau, zyklus: zyklus)
        let zahl = stufen.filter { !plan.kennungen(aufbau.verweis($0)).isEmpty }.count
        let lücken = stufen.filter { plan.ohneZuordnung(aufbau.verweis($0)) }.count
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 8) {
                    if zyklus != 2 {
                        Text("Grundanspruch 1 · " + aufbau.marke(aufbau.grund1))
                    }
                    if zyklus != 1 {
                        if aufbau.code.hasPrefix("MI.2.") {
                            Text("Im zweiten Zyklus ist Informatik ab der 5. Klasse vorgesehen. Frühere Aufgaben dazu sind ein Vorgriff.")
                        }
                        Text("Orientierung · " + aufbau.marke(aufbau.orientierung))
                        Text("Grundanspruch 2 · " + aufbau.marke(aufbau.grund2))
                    }
                    ForEach(stufen, id: \.self) { stufe in
                        let code = aufbau.verweis(stufe)
                        let ids = plan.kennungen(code)
                        let zyklen = [aufbau.stufen1.contains(stufe) ? "1" : "",
                                      aufbau.stufen2.contains(stufe) ? "2" : ""].filter { !$0.isEmpty }
                        Divider()
                        Text(code + " · Zyklus " + zyklen.joined(separator: " und ")).font(.subheadline.bold())
                        if plan.ohneZuordnung(code) { Text("Ohne genaue Zuordnung").foregroundStyle(.secondary) }
                        ForEach(plan.vorschläge(code)) { v in
                            Vorschlagzeile(vorschlag: v)
                        }
                        ForEach(ids, id: \.self) { id in Teilbezug(id: id, kanton: kanton) }
                    }
                    Text("Ausgabe \(aufbau.ausgabe) · Abruf 27.12.2026").font(.footnote)
                    Text("PDF-Blatt " + aufbau.seiten.map { String($0) }.joined(separator: ", "))
                    Text(verbatim: aufbau.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(aufbau.thema).font(.headline)
                Text(aufbau.code + (aufbau.strang.map { " · Strang " + $0 } ?? ""))
                Text("\(zahl) im Register · \(stufen.count - zahl - lücken) ergänzend · \(lücken) offen")
                    .font(.subheadline)
            }.padding(.vertical, 6)
        }
        .accessibilityIdentifier("stufen-" + aufbau.id)
    }
}

private struct Teilbezug: View {
    let id: String
    let kanton: Reisekanton

    var body: some View {
        if let fund = Lehrplanbezug.für(id, kanton: kanton) {
            let klasse = id.split(separator: "-").dropFirst().first.map(String.init) ?? "?"
            DisclosureGroup {
                Text(fund.grenze)
                Text(verbatim: id).font(.footnote).foregroundStyle(.secondary)
            } label: {
                Text("Empfehlung \(klasse). Klasse · " + fund.ziel).frame(minHeight: 44)
            }
        }
    }
}

private struct Vorschlagzeile: View {
    let vorschlag: Primarstufen.Teilhandlung

    var body: some View {
        let klasse = vorschlag.id.split(separator: "-").dropFirst().first.map(String.init) ?? "?"
        DisclosureGroup {
            Text(vorschlag.grenze)
            Text(verbatim: vorschlag.id).font(.footnote).foregroundStyle(.secondary)
        } label: {
            Text("Vorschlag · \(klasse). Klasse · " + vorschlag.taetigkeit).frame(minHeight: 44)
        }
    }
}
