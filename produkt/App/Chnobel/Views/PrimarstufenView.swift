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
    @State private var beleg = 0
    @State private var gezielt = false
    @State private var auswahlziel: Werkstattregister.Auswahl = .klasse(1)
    private var lücken: Bool { beleg == 1 }
    @State private var suche = ""
    @State private var register: Werkstattregister?
    @State private var fehlend = false

    var body: some View {
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 12) {
                    if let register, register.kanton == kanton {
                        Text(kanton.rawValue).font(.headline)
                        Text("Die Übersicht zeigt, welche Teilaufgaben Chnobel zu einer Stufe nennt. Sie bewertet kein Kind. Ergänzende Vorschläge beziehen sich auf einzelne Aufträge und sind fachlich noch zu prüfen. Für Stufen ohne Zuordnung können verwandte Aufgaben vorhanden sein.")
                        Picker("Fach", selection: $fach) {
                            ForEach(Reisefach.allCases, id: \.self) { f in Text(f.titel).tag(f) }
                        }
                        .onChange(of: fach) { suche = ""; zyklus = 0; beleg = 0 }
                        if fach == .bne {
                            querschnitt(register.plan)
                        } else {
                            Toggle("Stationen nach Klasse oder Lehrplanmarke", isOn: $gezielt)
                                .accessibilityIdentifier("stufen-gezielt")
                            if gezielt {
                                stationen(register)
                            } else {
                                auswahl(register)
                            }
                        }
                    } else if fehlend {
                        Text("Das Stufenregister ist nicht verfügbar.")
                    } else {
                        ProgressView("Stufen ordnen …")
                    }
                }
                .task(id: kanton) {
                    let ort = kanton
                    let daten = await Task.detached(priority: .medium) { Werkstattregister(ort) }.value
                    guard !Task.isCancelled else { return }
                    register = daten
                    fehlend = daten == nil
                }
            }
        } label: {
            Label("Lehrplan durchsuchen", systemImage: "list.bullet.rectangle")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("reisebuch-primarstufen")
    }

    @ViewBuilder private func stationen(_ register: Werkstattregister) -> some View {
        let ergebnis = register.stationen(fach: fach, auswahl: auswahlziel, suche: suche)
        let marken: [Werkstattregister.Auswahl] = [.grund1, .orientierung, .grund2]
        Picker("Klasse oder Marke", selection: $auswahlziel) {
            ForEach(1...6, id: \.self) { k in
                Text("\(k). Klasse").tag(Werkstattregister.Auswahl.klasse(k))
            }
            ForEach(marken, id: \.self) { m in Text(m.titel).tag(m) }
        }
        .accessibilityIdentifier("stufen-auswahlziel")
        TextField("Thema, Aufgabentitel oder Code", text: $suche)
            .textInputAutocapitalization(.never).autocorrectionDisabled()
            .textFieldStyle(.roundedBorder).privacySensitive()
            .accessibilityIdentifier("stufen-gezielt-suche")
        Text("Die Klasse ist eine Empfehlung von Chnobel. Bei einer Lehrplanmarke erscheint nur die jeweils markierte Stufe. Der Orientierungspunkt hilft bei der Unterrichtsplanung. Er bewertet kein Kind.")
            .font(.subheadline)
        if fach == .informatik && auswahlziel == .orientierung {
            Text("Im Bereich Informatik bezeichnet ein Pfeil den Beginn in der 5. Klasse. Hier erscheinen deshalb nur die Buchstabenstufen des Bereichs Medien.")
        }
        if case .klasse(let k) = auswahlziel, !kanton.fächer(stufe: k).contains(fach) {
            if let beginn = (1...6).first(where: { kanton.fächer(stufe: $0).contains(fach) }) {
                Text("\(fach.titel) beginnt im gewählten Kanton in der \(beginn). Klasse.")
            }
        } else if ergebnis.isEmpty {
            if auswahlziel == .orientierung && (fach == .gestalten || fach == .technik) {
                Text("Für die beiden Gestaltungsfächer ist kein Orientierungspunkt gesetzt. Wähle eine Klasse, um die Aufgaben anzuzeigen.")
            } else if auswahlziel == .orientierung && (fach == .englisch || fach == .franzoesisch) && !kanton.fächer(stufe: 4).contains(fach) {
                Text("Die zweite Fremdsprache beginnt in der 5. Klasse. Wähle die 5. oder 6. Klasse für passende Aufgaben.")
            } else {
                Text("Kein Treffer. Prüfe die Auswahl oder sieh dir den ganzen Aufbau an. Es gibt auch Stufen ohne Marke.")
            }
        } else {
            Text("Gefundene Stationen · \(ergebnis.count)").font(.headline)
                .accessibilityIdentifier("stufen-treffer")
            ForEach(ergebnis) { fund in
                Stufenfund(fund: fund, kanton: kanton)
            }
        }
    }

    @ViewBuilder private func auswahl(_ register: Werkstattregister) -> some View {
        let plan = register.plan
        let filter: Int? = zyklus == 0 ? nil : zyklus
        let gruppe = register.aufbauten(fach: fach, zyklus: filter, nurLücken: lücken, suche: suche, aktuell: true, nurVorschläge: beleg == 2, nurZusätze: beleg == 3, nurParallel: beleg == 4)
        let ergänzungen = plan.allgemein(fach: fach, zyklus: filter, suche: suche)
        Picker("Zyklus", selection: $zyklus) {
            Text("Beide Zyklen").tag(0)
            Text("Kindergarten bis 2. Klasse").tag(1)
            Text("3. bis 6. Klasse").tag(2)
        }
        TextField("Thema, Aufgabentitel oder Code", text: $suche)
            .textInputAutocapitalization(.never).autocorrectionDisabled()
            .textFieldStyle(.roundedBorder).privacySensitive()
            .accessibilityIdentifier("stufen-suche")
        Picker("Aufbauten", selection: $beleg) {
            Text("Alle").tag(0)
            Text("Mit zusätzlichen Lernstationen").tag(3)
            Text("Mit Station und früherem Lernangebot").tag(4)
            Text("Mit offenen Stufen").tag(1)
            Text("Mit Stufen, die nur einen Vorschlag haben").tag(2)
        }.accessibilityIdentifier("stufen-bezug")
        if beleg == 4 {
            Text("Hier gibt es zu einem früheren Eintrag, einer Werkstatt, einer Kapitelaufgabe oder einem Laborauftrag eine eigene Station. Die anderen Stufen im selben Aufbau bleiben zum Vergleichen sichtbar.").font(.subheadline)
        }
        if beleg == 3 {
            Text("Die ergänzenden Stationen haben einen eigenen Auftrag und eine Kontrollfrage. Auch hier bleibt die fachliche Prüfung der ganzen Stufe offen.").font(.subheadline)
        }
        if beleg == 2 {
            Text("Gezeigt werden Aufbauten, in denen mindestens eine Stufe ausschliesslich einen redaktionellen Vorschlag hat. Die übrigen Stufen bleiben zum Vergleichen sichtbar.")
                .font(.subheadline)
        }
        zusätze(register, gruppe, filter)
        if gruppe.isEmpty && (beleg != 0 || ergänzungen.isEmpty) {
            if suche.isEmpty && beleg == 2 {
                Text("Keine Stufe hat hier ausschliesslich einen Vorschlag. Die vorhandenen Aufgaben decken jeweils einen Teil ab.")
            } else if suche.isEmpty && beleg == 1 {
                Text("Jede Stufe in dieser Auswahl hat mindestens einen Verweis. Das sagt noch nichts über die Lerntiefe aus.")
            } else {
                Text("Kein passender Aufbau. Prüfe Fach, Zyklus und Suchbegriff.")
            }
        }
        Text("Bei gemeinsamen Stufen zeigen wir die Aufgaben beider Zyklen. Der Grundanspruch gilt zum Ende des jeweiligen Zyklus. Der Orientierungspunkt betrifft das Ende der 4. Klasse.")
            .font(.subheadline)
        ForEach(gruppe) { z in
            Aufbauzeile(register: register, aufbau: z, zyklus: filter)
        }
        if beleg == 0 && !ergänzungen.isEmpty {
            Text("Weitere Verweise ausserhalb der einzelnen Stufen").font(.headline)
            Text("Hier gilt die Klassenempfehlung der Redaktion. Diese Verweise betreffen die Kompetenz oder den Bereich. Eine Zuordnung zu allen Strängen oder Stufen lässt sich daraus nicht ableiten.").font(.subheadline)
            allgemeineVerweise(ergänzungen)
        }
        if fach == .informatik && suche.isEmpty && beleg == 0 {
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

    @ViewBuilder private func zusätze(_ register: Werkstattregister, _ gruppe: [Primarstufen.Aufbau], _ zyklus: Int?) -> some View {
        let angebote = gruppe.flatMap { z in
            register.plan.stufen(z, zyklus: zyklus).flatMap { register.werkstätten(z.verweis($0)) }
        }
        let aufgaben = gruppe.flatMap { z in
            register.plan.stufen(z, zyklus: zyklus).flatMap { register.anwendungen(z.verweis($0)) }
        }
        if fach == .informatik {
            let labor = gruppe.flatMap { z in
                register.plan.stufen(z, zyklus: zyklus).compactMap { register.labor(z.verweis($0)) }
            }
            if Medienauftrag.alle.isEmpty {
                Text("Die Aufgaben aus dem Medienlabor fehlen. Die Übersicht ist unvollständig.")
            } else if !labor.isEmpty {
                Text("Medienlabor · \(labor.count) Teilaufträge").font(.headline)
                Text("Die Vorschläge beziehen sich jeweils auf eine einzelne Handlung. Auch bei einem Eintrag kann ein Teil der Stufe fehlen.")
            }
        }
        if fach != .bne {
            let stationen = gruppe.flatMap { z in
                register.plan.stufen(z, zyklus: zyklus).compactMap { register.zuordnung(z.verweis($0)) }
            }
            if Lernstation.liste(fach).isEmpty {
                Text("Die Lernstationen fehlen. Die Übersicht ist unvollständig.")
            } else if !stationen.isEmpty {
                Text("\(fach.titel) · \(stationen.count) Lernstationen").font(.headline)
                Text("Die Klasse ist eine Empfehlung. Der Auftrag greift eine Teilhandlung auf. Die Kontrollfrage erfasst einen Ausschnitt.")
            }
        }
        if register.kapitel.isEmpty {
            Text("Die zusätzlichen Kapitelverweise konnten nicht geladen werden. Die Übersicht ist unvollständig.")
        } else if !aufgaben.isEmpty {
            Text("Offene Kapitelaufgaben · \(aufgaben.count)").font(.headline)
            Text("Verweise in den angezeigten Aufbauten. Ein Titel kann eine bereits mehrfach genannte Stufe aufgreifen.")
                .font(.subheadline)
        }
        if !angebote.isEmpty {
            let meldungen = angebote.reduce(0) { $0 + $1.nachrichten }
            let art = angebote.allSatisfy(\.praxis) ? "Praktische Reihen" : "Forscherfälle"
            let umfang = meldungen == 0 ? art + " · \(angebote.count)" : "Nachrichtenpaare · \(angebote.count) mit insgesamt \(meldungen) Nachrichten"
            Text(umfang).font(.headline)
            Text("Diese Werkstätten in den angezeigten Aufbauten zählen separat und können sich mit dem Register überschneiden. Offen sind Stufen ohne Eintrag, Vorschlag, Werkstatt, Kapitelaufgabe, Laborauftrag oder Lernstation.")
                .font(.subheadline)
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
    let register: Werkstattregister
    let aufbau: Primarstufen.Aufbau
    let zyklus: Int?
    @State private var offen = false

    var body: some View {
        let plan = register.plan
        let stufen = plan.stufen(aufbau, zyklus: zyklus)
        let zahl = stufen.filter { !plan.kennungen(aufbau.verweis($0)).isEmpty }.count
        let ergänzend = stufen.filter { register.nurVorschlag(aufbau.verweis($0)) }.count
        let werkstätten = stufen.filter { !register.werkstätten(aufbau.verweis($0)).isEmpty }.count
        let kapitel = stufen.filter { !register.anwendungen(aufbau.verweis($0)).isEmpty }.count
        let labor = stufen.filter { register.labor(aufbau.verweis($0)) != nil }.count
        let stationen = stufen.filter { register.zuordnung(aufbau.verweis($0)) != nil }.count
        let lücken = stufen.filter { register.ohneZuordnung(aufbau.verweis($0)) }.count
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 8) {
                    if let bedingung = aufbau.geltung(in: register.kanton) {
                        Label(bedingung, systemImage: "info.circle")
                    }
                    if zyklus != 2 {
                        Text(aufbau.grundtext(1))
                    }
                    if zyklus != 1 {
                        Text(aufbau.orientierungstext)
                        Text(aufbau.grundtext(2))
                    }
                    ForEach(stufen, id: \.self) { stufe in
                        let code = aufbau.verweis(stufe)
                        let ids = plan.kennungen(code)
                        let zyklen = [aufbau.stufen1.contains(stufe) ? "1" : "",
                                      aufbau.stufen2.contains(stufe) ? "2" : ""].filter { !$0.isEmpty }
                        Divider()
                        Text(code + " · Zyklus " + zyklen.joined(separator: " und ")).font(.subheadline.bold())
                        if register.ohneZuordnung(code) { Text("Ohne genaue Zuordnung").foregroundStyle(.secondary) }
                        if register.nurVorschlag(code) {
                            Text("Nur ein Vorschlag · fachliche Zuordnung offen").font(.subheadline.bold())
                                .accessibilityIdentifier("stufe-vorschlag-" + code)
                        }
                        if let s = register.zuordnung(code) {
                            DisclosureGroup {
                                if s.ergänzt { Label("Zusätzliche Lernstation", systemImage: "book.closed") }
                                if s.parallel { Label("Station zum früheren Lernangebot", systemImage: "books.vertical") }
                                Text(s.ziel).font(.headline)
                                Text(s.wissen)
                                if let voraussetzung = s.vorwissen { Text("Voraussetzung · " + voraussetzung) }
                                if let impuls = s.impuls { Text(impuls).italic() }
                                if let befund = s.befund { Text("Beispielbeobachtung · " + befund) }
                                Text(s.auftrag)
                                Text("Kontrollfrage").font(.headline)
                                Text(s.kontrollfrage)
                                Text(s.grenze)
                                Text("Zweite Anwendung").font(.headline)
                                Text(s.wechsel)
                            } label: {
                                Text("\(s.fach.titel) · \(s.klasse). Klasse · " + s.titel).frame(minHeight: 44)
                            }
                        }
                        if let a = register.labor(code) {
                            DisclosureGroup {
                                Text(a.ziel)
                                Text(a.auftrag)
                                Text(a.grenze)
                                Text("Die Wahl zur Verständnisfrage ist getrennt vom Tun im Labor.")
                            } label: {
                                Text("Medienlabor · \(a.klasse). Klasse · " + a.titel).frame(minHeight: 44)
                            }
                        }
                        ForEach(register.anwendungen(code)) { aufgabe in
                            Kapitelzeile(bezug: aufgabe)
                        }
                        ForEach(register.werkstätten(code)) { angebot in
                            Werkstattzeile(angebot: angebot)
                        }
                        ForEach(plan.vorschläge(code)) { v in
                            Vorschlagzeile(vorschlag: v)
                        }
                        ForEach(ids, id: \.self) { id in Teilbezug(id: id, kanton: register.kanton) }
                    }
                    Text("Ausgabe \(aufbau.ausgabe) · Abruf 27.12.2026").font(.footnote)
                    Text("PDF-Blatt " + aufbau.seiten.map { String($0) }.joined(separator: ", "))
                    Text(verbatim: aufbau.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
                    Teildrucke(aufbau: aufbau)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(aufbau.thema).font(.headline)
                Text(aufbau.code + (aufbau.strang.map { " · Strang " + $0 } ?? ""))
                Text("\(zahl) im Grundregister · \(ergänzend) nur mit Vorschlag · \(lücken) ohne Bezug")
                    .font(.subheadline)
                if stationen > 0 { Text("Stufen mit Lernstationen · \(stationen)").font(.subheadline) }
                if labor > 0 { Text("Stufen mit Medienlabor · \(labor)").font(.subheadline) }
                if kapitel > 0 {
                    Text("Stufen mit Kapitelaufgaben · \(kapitel)").font(.subheadline)
                }
                if werkstätten > 0 {
                    Text("Stufen mit Werkstätten · \(werkstätten)").font(.subheadline)
                }
            }.padding(.vertical, 6)
        }
        .accessibilityIdentifier("stufen-" + aufbau.id)
    }
}

struct Kapitelzeile: View {
    let bezug: Kapitelbezug

    var body: some View {
        DisclosureGroup {
            Text(bezug.ziel)
            Text(bezug.grenze)
            Text("In der Lernreise die \(bezug.aufgabe.stufe). Klasse wählen, das Prüfheft öffnen und «\(bezug.aufgabe.fach.titel)» auswählen. Die Aufgabe steht unter «Zeig deinen Weg».")
            Text(bezug.fundstelle).font(.footnote)
            Text(verbatim: bezug.aufbau.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
            Text(verbatim: bezug.id).font(.footnote).foregroundStyle(.secondary)
        } label: {
            Text("Kapitelaufgabe · \(bezug.einordnung) \(bezug.aufgabe.stufe). Klasse · \(bezug.aufgabe.titel)")
                .frame(minHeight: 44)
        }
        .accessibilityIdentifier("kapitelbezug-" + bezug.id)
    }
}

private struct Werkstattzeile: View {
    let angebot: Werkstattregister.Angebot

    var body: some View {
        DisclosureGroup {
            Text(angebot.ziel)
            Text(angebot.grenze)
            Text("Im Kinderbereich unter «Lernen mit Beispielen» die \(angebot.klasse). Klasse und «\(angebot.fach.titel)» wählen. Dort steht «\(angebot.titel)».")
            Text(verbatim: angebot.id).font(.footnote).foregroundStyle(.secondary)
        } label: {
            let art = angebot.praxis ? "Praktische Reihe" : angebot.nachrichten == 0 ? "Forscherfall" : "Nachrichtenpaar"
            let status = angebot.vorgriff ? "Vorgriff" : "Empfehlung"
            Text("\(art) · \(status) \(angebot.klasse). Klasse · \(angebot.titel)").frame(minHeight: 44)
        }
        .accessibilityIdentifier("werkstatt-" + angebot.id)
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

private struct Stufenfund: View {
    let fund: Werkstattregister.Fundstelle
    let kanton: Reisekanton
    @State private var offen = false

    var body: some View {
        let s = fund.station
        let z = fund.aufbau
        DisclosureGroup(isExpanded: $offen) {
            if offen {
                VStack(alignment: .leading, spacing: 10) {
                    if let hinweis = z.geltung(in: kanton) {
                        Label(hinweis, systemImage: "info.circle")
                    }
                    if z.informatikbeginn { Text(z.orientierungstext) }
                    ForEach(fund.markierungen, id: \.self) { marke in
                        Label(marke, systemImage: "bookmark")
                    }
                    Text(s.ziel).font(.headline)
                    Text(s.wissen)
                    Text("Erster Versuch").font(.subheadline.bold())
                    Text(s.auftrag)
                    Text("Bei Bedarf").font(.subheadline.bold())
                    Text(s.tipp)
                    Text("In einer anderen Situation").font(.subheadline.bold())
                    Text(s.wechsel)
                    Text(s.grenze).font(.callout)
                    if let b = Deutschvertiefung.finden(s.code) {
                        DisclosureGroup("Deutsch vertiefen · " + b.bereich) {
                            Text(b.ziel).bold()
                            Text(b.stoff)
                            Text(b.auftrag)
                            Text(b.stoff2)
                            Text(b.wechsel)
                            Text(b.grenze).font(.callout)
                            Text("In den Lernstationen unter «Deutsch vertiefen» findest du Hilfen und einen Vergleich zu beiden Aufgaben.")
                        }.accessibilityIdentifier("stufe-deutschpaar")
                    }
                    if let b = Mathevertiefung.finden(s.code) {
                        DisclosureGroup("Mathe vertiefen · zwei weitere Aufgaben") {
                            Text(b.ziel).bold()
                            Text(b.auftrag)
                            Text(b.wechsel)
                            Text(b.grenze).font(.callout)
                            Text("Unter «Mathe vertiefen» findest du zu beiden Aufgaben Hilfen und einen Lösungsweg.")
                        }.accessibilityIdentifier("stufe-mathepaar")
                    }
                    Text("Wähle in der Lernreise die \(s.klasse). Klasse und das Fach \(s.fach.titel). Suche in den Stationen nach \(fund.id).")
                    Text("Ausgabe \(z.ausgabe) · Abruf 27.12.2026").font(.footnote)
                    Text("PDF-Blatt " + z.seiten.map { String($0) }.joined(separator: ", "))
                    Text(verbatim: z.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
                    Teildrucke(aufbau: z)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }
        } label: {
            VStack(alignment: .leading, spacing: 4) {
                Text(s.titel).font(.headline)
                Text("\(fund.id) · Empfehlung für die \(s.klasse). Klasse")
            }.frame(minHeight: 44)
        }.accessibilityIdentifier("stufen-fund-" + fund.id)
    }
}

private struct Teildrucke: View {
    let aufbau: Primarstufen.Aufbau

    var body: some View {
        if !aufbau.teilquellen.isEmpty {
            Text("Zum Nachschlagen in der Berner Einzelausgabe · Abruf 28.12.2026").font(.subheadline.bold())
            ForEach(aufbau.teilquellen, id: \.url) { q in
                Text("PDF-Blatt \(q.blatt) im Teildruck").font(.footnote)
                Text(verbatim: q.url).font(.footnote).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
