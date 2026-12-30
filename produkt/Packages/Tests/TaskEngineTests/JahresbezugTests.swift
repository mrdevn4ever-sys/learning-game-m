import Foundation
import Testing
@testable import TaskEngine

struct JahresbezugTests {
    @Test func alleKapitelBeiderKantoneTrennenPruefpunktUndKapitelziel() throws {
        for ort in Reisekanton.allCases {
            let plan = try #require(Primarstufen.für(ort))
            var anzahl = 0, codes = 0
            for a in Jahresauftrag.alle {
                guard ort.fächer(stufe: a.stufe).contains(a.fach) else {
                    #expect(a.nachweis(ort) == nil && a.einordnung(ort) == nil)
                    continue
                }
                let n = try #require(a.nachweis(ort))
                #expect(n.titel == a.titel && n.prüfpunkt == a.kriterium)
                #expect(n.kapitel == a.kapitel?.titel && n.kapitel != n.titel)
                #expect(n.kapitelziel != n.prüfpunkt && !n.kapitelgrenze.isEmpty)
                #expect(n.kanton == ort && n.klasse == a.stufe)
                #expect(n.einordnung == a.einordnung(ort))
                #expect(n.hinweis.contains("bleibt offen") && !n.funde.isEmpty)
                let basis = ort == .luzern ? "https://lu.lehrplan.ch/" : "https://be.lehrplan.ch/"
                for q in n.quellen {
                    #expect(q.url.hasPrefix(basis))
                    #expect(q.ausgabe.count == 10 && q.abruf.count == 10)
                }
                if let code = n.code {
                    let aufbau = try #require(plan.zeilen.first { z in z.stufen.contains { z.verweis($0) == code } })
                    #expect(n.quellen.contains { $0.url == aufbau.url && $0.ausgabe == aufbau.ausgabe })
                    #expect(n.einordnung.contains(code) && n.einordnung.contains("PDF-Blatt"))
                    #expect(n.marken.contains(aufbau.grundtext(a.stufe <= 2 ? 1 : 2)))
                    codes += 1
                } else {
                    #expect(a.bezug == "bne-3-praxis-v1" && n.marken.isEmpty)
                    #expect(n.einordnung.contains("Kein eigener Stufencode"))
                }
                anzahl += 1
            }
            #expect(anzahl == 62 && codes == 61)
        }
    }

    @Test func sechsThemenMitFuenfZusaetzlichenTeilbezuegen() throws {
        let soll: [String?] = ["NMG.10.1.a", "NMG.10.1.c", nil, "NMG.10.1.f", "NMG.6.5.g", "NMG.10.1.e"]
        for k in Reisekanton.allCases {
            for (i, code) in soll.enumerated() {
                let a = try #require(Jahresauftrag.finden("jahr-v1-bne-\(i + 1)-praxis-v1"))
                let n = try #require(a.nachweis(k))
                #expect(n.code == code && n.einordnung.contains("Themenbezug"))
                #expect(n.einordnung.contains("Teilbezug des Kapitels") == (code != nil))
                if i == 2 {
                    #expect(n.titel.contains("Papiereule") && a.auftrag.contains("Leihmappe"))
                    #expect(a.kapitel?.frage.contains("Papiertüte") == true)
                    #expect(!a.auftrag.contains("Papiertüte"))
                }
            }
        }
    }

    @Test func alleZusatzfragenMitZweiGetrenntenHilfenUndSprechstuecken() throws {
        var texte = Set<String>()
        for a in Jahresauftrag.alle {
            let q = try #require(a.zusatzfrage)
            var sprachen = Set<Reisefach>()
            for text in [q.frage, q.hinweis, q.beispiel] {
                let neu = texte.insert(text).inserted
                #expect(neu && text.count > 12 && text.count <= 155)
                #expect(text != a.frage && text != a.auftrag && text != a.wechsel && text != a.probe)
                let teile = try #require(a.sprechstücke(text))
                #expect(teile.map(\.text).joined() == text)
                sprachen.formUnion(teile.map(\.sprache))
            }
            #expect(sprachen.contains(.deutsch))
            if a.sprache { #expect(sprachen.contains(a.fach)) }
        }
        #expect(texte.count == 192)
    }

    @Test func bilderErstImRichtigenAbschnittUndMitBeschreibung() {
        let tiere = "nmg-1-praxis-v1", wasser = "nmg-2-praxis-v1"
        #expect(Jahresbild.folge(tiere, bei: .arbeiten) == [.falter, .schnecke, .amsel])
        #expect(Jahresbild.folge(tiere, bei: .wählen) == [.roterFisch, .roterKäfer, .blauerFisch])
        #expect(Jahresbild.folge(tiere, bei: .übertragen) == [.falter, .schnecke, .amsel, .käfer])
        #expect(Jahresbild.folge(wasser, bei: .arbeiten) == [.schnee, .beides])
        #expect(Jahresbild.folge(wasser, bei: .wählen) == [.butter])
        #expect(Jahresbild.folge(wasser, bei: .übertragen) == [.schnee, .beides, .wasser])
        for bild in Jahresbild.allCases {
            #expect(!bild.name.isEmpty && !bild.beschreibung.isEmpty)
            #expect(!bild.beschreibung.contains("geschmolzen"))
        }
        for a in Jahresauftrag.alle where a.bezug != tiere && a.bezug != wasser {
            #expect(Jahresbild.folge(a.bezug, bei: .arbeiten).isEmpty)
            #expect(Jahresbild.folge(a.bezug, bei: .wählen).isEmpty)
            #expect(Jahresbild.folge(a.bezug, bei: .übertragen).isEmpty)
        }
    }

    @Test func eindeutigeAuftraegeUndGegenbeispiele() throws {
        func finde(_ bezug: String) throws -> Jahresauftrag {
            try #require(Jahresauftrag.finden("jahr-v1-" + bezug + "-v1"))
        }
        #expect(try finde("mathematik-1-zug").wechsel.contains("zuerst die obere Reihe"))
        #expect(try finde("mathematik-5-garten").auftrag.contains("ganzen Schnur"))
        #expect(try finde("mathematik-6-praxis").beispiel.contains("16 Minuten"))
        #expect(try finde("nmg-5-praxis").auftrag.contains("Quelle"))
        #expect(try finde("nmg-6-praxis").auftrag.contains("Mittelwert"))
        #expect(try finde("bne-1-praxis").wechsel.contains("Ändere den Plan"))
        #expect(try finde("bne-6-praxis").auftrag.contains("7 Kinder"))
        #expect(try finde("musik-5-praxis").wechsel.contains("Reiben, Tippen und Summen"))
        let bild = try finde("gestalten-5-praxis")
        #expect(bild.kriterium.contains("Sand") && bild.beispiel.contains("Sand"))
        #expect(try finde("sport-5-praxis").auftrag.contains("Starte beide Male"))
    }

    @Test func mappenvergleichHatEineEigeneQuelleUndAendertDenThemenbezugNicht() throws {
        try #require(Jahresauftrag.alle.count == 64)
        for ort in [Reisekanton.luzern, .bern] {
            let plan = try #require(Primarstufen.für(ort))
            let code = "TTG.3.B.1.a"
            let zeile = try #require(plan.zeilen.first { z in z.stufen2.contains { z.verweis($0) == code } })
            let basis = ort == .luzern ? "https://lu.lehrplan.ch/" : "https://be.lehrplan.ch/"
            let quelle = basis + "index.php?code=a%7C7%7C2%7C3%7C2%7C1"
            let pdf = basis + (ort == .luzern ? "container/LU_DE_Fachbereich_GES.pdf" : "container/BE_DE_Fachbereich_GES.pdf")
            #expect(zeile.url == pdf && zeile.seiten == [44])
            var registriert = 0
            for a in Jahresauftrag.alle {
                guard a.bezug == "bne-3-praxis-v1" else {
                    #expect(Mappenvergleich(a, ort: ort) == nil)
                    continue
                }
                let n = try #require(a.nachweis(ort))
                let thema = try #require(Lehrplanbezug.für(a.bezug, kanton: ort))
                let m = try #require(Mappenvergleich(a, ort: ort))
                #expect(a.fach == .bne && a.stufe == 3 && a.titel.contains("Papiereule"))
                #expect(m.pdf == pdf && m.pdf != m.quelle)
                #expect(m.code == code && m.quelle == quelle && m.ausgabe == zeile.ausgabe && m.seiten == zeile.seiten)
                #expect(thema.code == nil && n.code == nil && n.marken.isEmpty)
                #expect(n.einordnung.contains("Themenbezug") && !n.einordnung.contains(code))
                #expect(a.einordnung(ort) == n.einordnung && n.prüfpunkt == a.kriterium)
                registriert += 1
            }
            #expect(registriert == 1)
        }
    }

    @Test func mappenvergleichPrueftAlleAchtWegeUndSprichtAuchDieRueckmeldung() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        func vorlesbar(_ text: String) throws {
            #expect(!text.isEmpty && text == text.trimmingCharacters(in: .whitespacesAndNewlines))
            let teile = try #require(a.sprechstücke(text))
            #expect(teile.map(\.text).joined() == text)
            #expect(!teile.isEmpty && teile.allSatisfy { $0.sprache == .deutsch })
        }
        func keineWahl(_ m: inout Mappenvergleich, _ werte: [Int]) {
            let vor = m
            for wert in werte {
                let ok = m.wählen(wert)
                #expect(!ok && m == vor)
            }
        }
        let lösungen = [1, 0, 1]
        for ort in [Reisekanton.luzern, .bern] {
            let thema = try #require(a.nachweis(ort))
            for pfad in 0..<8 {
                var m = try #require(Mappenvergleich(a, ort: ort))
                var fragen = Set<String>()
                for (i, lösung) in lösungen.enumerated() {
                    #expect(m.nummer == i + 1 && !m.fertig && m.wechsel.isEmpty)
                    #expect(m.passt == nil && m.erklärung == nil)
                    #expect(m.möglichkeiten.count == 2 && Set(m.möglichkeiten).count == 2)
                    fragen.insert(m.frage)
                    for text in [m.lage, m.frage] + m.möglichkeiten { try vorlesbar(text) }
                    let vor = m
                    let zuFrüh = m.weiter()
                    #expect(!zuFrüh && m == vor)
                    keineWahl(&m, [Int.min, -1, 2, Int.max])
                    let wahl = (pfad >> i) & 1
                    let ok = m.wählen(wahl)
                    try #require(ok)
                    #expect(m.passt == (wahl == lösung) && m.nummer == i + 1)
                    #expect(!m.fertig && m.wechsel.isEmpty)
                    let erklärung = try #require(m.erklärung)
                    try vorlesbar(erklärung)
                    #expect(erklärung != vor.frage && !vor.möglichkeiten.contains(erklärung))
                    keineWahl(&m, [wahl, 1 - wahl, -1, 2])
                    let weiter = m.weiter()
                    try #require(weiter)
                    #expect(m.fertig == (i == 2))
                }
                #expect(fragen.count == 3 && m.nummer == 3 && m.möglichkeiten.isEmpty)
                #expect(m.passt == nil && m.erklärung == nil)
                try vorlesbar(m.wechsel)
                try vorlesbar(m.beispiel)
                #expect(m.beispiel.contains("Beide Gruppen") && m.frage.isEmpty)
                #expect(!fragen.contains(m.wechsel))
                keineWahl(&m, [-1, 0, 1, 2])
                let ende = m
                let erneut = m.weiter()
                #expect(!erneut && m == ende)
                #expect(a.nachweis(ort) == thema && thema.code == nil)
            }
        }
    }
}

extension JahresbezugTests {
    private func bisZumPlan(_ ort: Reisekanton) throws -> Mappenvergleich {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        var m = try #require(Mappenvergleich(a, ort: ort))
        for i in 1...3 {
            let früh = m.planen(.mappe, für: .zimmer)
            #expect(!früh && m.vergleich.isEmpty && m.plan(.zimmer) == nil)
            let gewählt = m.wählen(i % 2)
            let weiter = m.weiter()
            try #require(gewählt && weiter)
        }
        try #require(m.fertig && m.wechsel.contains("3 Franken") && m.wechsel.contains("Papiereule"))
        return m
    }

    @Test func zweiWegeBrauchenEineGemeinsameKostenUndMaterialprobe() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            var texte = Set<[String]>()
            for kurz in Mappenvergleich.Schutz.allCases {
                for weit in Mappenvergleich.Schutz.allCases {
                    var m = try bisZumPlan(ort)
                    let z = m.planen(kurz, für: .zimmer)
                    #expect(z && m.vergleich.isEmpty)
                    let r = m.planen(weit, für: .rucksack)
                    let sichtbar = m.vergleich
                    let neu = texte.insert(sichtbar).inserted
                    try #require(r && neu && !sichtbar.isEmpty)
                    if kurz == .mappe && weit == .mappe {
                        #expect(sichtbar.count == 2 && sichtbar[0].contains("nur eine"))
                    } else if kurz == .hülle && weit == .hülle {
                        #expect(sichtbar.count == 2 && sichtbar[0].contains("4 Franken") && sichtbar[0].contains("fehlt 1 Franken"))
                    } else {
                        try #require(sichtbar.count == 4)
                        let kauf = kurz == .hülle || weit == .hülle
                        #expect(sichtbar[0].contains(kauf ? "1 Franken" : "3 Franken"))
                        #expect(sichtbar[0].contains("im Abfall") == kauf)
                        #expect(sichtbar[1].contains("Freitag") == (weit == .mappe))
                        #expect(sichtbar[2].contains("freie Hände") == (kurz == .ohne))
                        #expect(sichtbar[3].contains("beide Gruppen"))
                    }
                    #expect(m.passt == nil && m.wahl == nil && m.erklärung == nil)
                    anzahl += 1
                }
            }
        }
        #expect(anzahl == 18)
    }

    @Test func ueberarbeiteterTransportplanOhneAenderungDesThemenbezugs() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        for ort in Reisekanton.allCases {
            let bezug = try #require(a.nachweis(ort))
            var m = try bisZumPlan(ort)
            let eins = m.planen(.mappe, für: .rucksack)
            #expect(eins && m.vergleich.isEmpty)
            let zwei = m.planen(.mappe, für: .zimmer)
            #expect(zwei && m.vergleich.count == 2)
            let alt = m
            let doppelt = m.planen(.mappe, für: .zimmer)
            #expect(!doppelt && m == alt)
            let drei = m.planen(.ohne, für: .zimmer)
            #expect(drei && m.vergleich.count == 4 && m.plan(.rucksack) == .mappe)
            #expect(m.beispiel.contains("3 Franken") && m.beispiel.contains("Freitag"))
            #expect(bezug.code == nil && a.nachweis(ort) == bezug)
            let neu = try bisZumPlan(ort)
            #expect(neu.vergleich.isEmpty && neu.plan(.zimmer) == nil && neu.plan(.rucksack) == nil)
        }
    }

    @Test func beideWegeUndAllePlanfolgenLassenSichVorlesen() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        var m = try bisZumPlan(.luzern)
        var texte = [m.wechsel, m.beispiel]
        for z in Mappenvergleich.Schutz.allCases {
            _ = m.planen(z, für: .zimmer)
            for r in Mappenvergleich.Schutz.allCases {
                _ = m.planen(r, für: .rucksack)
                texte += m.vergleich
            }
        }
        for text in texte {
            let teile = try #require(a.sprechstücke(text))
            #expect(teile.map(\.text).joined() == text && teile.allSatisfy { $0.sprache == .deutsch })
        }
    }
}

extension JahresbezugTests {
    private typealias Wahlen = [Mappenvergleich.Weg: Mappenvergleich.Schutz]

    private func möglich(_ w: Wahlen) -> Bool {
        let mappen = w.values.filter { $0 == .mappe }.count
        let kosten = 2 * w.values.filter { $0 == .hülle }.count
        return w.count == 2 && mappen <= 1 && kosten <= 3
    }

    private func prüfeÄnderung(_ m: Mappenvergleich, alt: Wahlen, neu: Wahlen) throws {
        try #require(möglich(alt) && möglich(neu) && alt != neu)
        let texte = m.vergleich
        try #require(texte.count == 4)
        let vorher = alt.values.contains(.hülle), jetzt = neu.values.contains(.hülle)
        let geld = texte[0]
        #expect(geld.contains("letzten möglichen Plan"))
        if vorher == jetzt {
            #expect(geld.contains("Wie beim") && geld.contains(jetzt ? "1 Franken" : "3 Franken"))
            #expect(geld.contains(jetzt ? "eine Hülle im Abfall" : "keine Hülle weg"))
            #expect(!geld.contains(jetzt ? "3 Franken" : "1 Franken"))
        } else {
            let teile = geld.components(separatedBy: "Jetzt")
            try #require(teile.count == 2)
            #expect(teile[0].contains(vorher ? "1 Franken" : "3 Franken"))
            #expect(teile[1].contains(jetzt ? "1 Franken" : "3 Franken"))
            #expect(teile[1].contains(jetzt ? "eine Hülle mehr" : "keine Hülle mehr"))
        }
        #expect(texte[1].contains("Freitag") == (neu[.rucksack] == .mappe))
        #expect(texte[2].contains("Freitag") == (neu[.zimmer] == .mappe))
        let anders = Mappenvergleich.Weg.allCases.filter { alt[$0] != neu[$0] }
        let ziel = anders.count == 2 ? "beide Wege" : (anders.first == .zimmer ? "die Bilder" : "die Eule")
        #expect(texte[3].contains(ziel + " neu gewählt") && texte[3].contains("beide Gruppen"))
        #expect(m.plan(.zimmer) == neu[.zimmer] && m.plan(.rucksack) == neu[.rucksack])
        #expect(m.passt == nil && m.wahl == nil && m.erklärung == nil)
    }

    @Test func vergleichMitDemLetztenMachbarenPlanBeiJederUmwahl() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        var direkt = 0, engpass = 0, anders = 0, zurück = 0
        for ort in Reisekanton.allCases {
            let grund = try bisZumPlan(ort)
            let nachweis = try #require(a.nachweis(ort))
            for z in Mappenvergleich.Schutz.allCases {
                for r in Mappenvergleich.Schutz.allCases {
                    let alt: Wahlen = [.zimmer: z, .rucksack: r]
                    guard möglich(alt) else { continue }
                    var start = grund
                    _ = start.planen(z, für: .zimmer)
                    _ = start.planen(r, für: .rucksack)
                    for weg in Mappenvergleich.Weg.allCases {
                        for art in Mappenvergleich.Schutz.allCases where art != alt[weg] {
                            var m = start, neu = alt
                            neu[weg] = art
                            let ok = m.planen(art, für: weg)
                            try #require(ok)
                            if möglich(neu) {
                                try prüfeÄnderung(m, alt: alt, neu: neu)
                                direkt += 1
                                continue
                            }
                            engpass += 1
                            try #require(m.vergleich.count == 2)
                            #expect(m.vergleich[0].contains(art == .mappe ? "nur eine" : "4 Franken"))
                            for ziel in Mappenvergleich.Weg.allCases {
                                for wahl in Mappenvergleich.Schutz.allCases where wahl != neu[ziel] {
                                    var korrigiert = m, ende = neu
                                    ende[ziel] = wahl
                                    let geändert = korrigiert.planen(wahl, für: ziel)
                                    try #require(geändert && möglich(ende))
                                    if ende == alt {
                                        try #require(korrigiert == start && korrigiert.vergleich == start.vergleich)
                                        zurück += 1
                                    } else {
                                        try prüfeÄnderung(korrigiert, alt: alt, neu: ende)
                                        anders += 1
                                    }
                                }
                            }
                        }
                    }
                }
            }
            #expect(a.nachweis(ort) == nachweis && nachweis.code == nil && grund.code == "TTG.3.B.1.a")
        }
        try #require(direkt == 40 && engpass == 16 && anders == 48 && zurück == 16)
        print("MAPPENWECHSEL-V1", direkt, engpass, anders, zurück)
    }

    @Test func vorgeschlagenerGegenplanIstKaufbarUndAendertGeldUndAbfall() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        var gezählt = 0
        for ort in Reisekanton.allCases {
            let grund = try bisZumPlan(ort)
            for z in Mappenvergleich.Schutz.allCases {
                for r in Mappenvergleich.Schutz.allCases {
                    let alt: Wahlen = [.zimmer: z, .rucksack: r]
                    guard möglich(alt) else { continue }
                    var m = grund
                    _ = m.planen(r, für: .rucksack)
                    _ = m.planen(z, für: .zimmer)
                    let vorher = m.vergleich
                    try #require(vorher.count == 4)
                    let anstoss = vorher[3]
                    let bilder = anstoss.contains("für die Bilder")
                    try #require(bilder != anstoss.contains("für die Eule"))
                    let weg: Mappenvergleich.Weg = bilder ? .zimmer : .rucksack
                    let auswahl = Mappenvergleich.Schutz.allCases.filter { anstoss.contains("«" + $0.titel + "»") }
                    try #require(auswahl.count == 1 && anstoss.contains("Geld und Abfall"))
                    var neu = alt
                    neu[weg] = auswahl[0]
                    let ok = m.planen(auswahl[0], für: weg)
                    try #require(ok && alt.values.contains(.hülle) != neu.values.contains(.hülle))
                    try prüfeÄnderung(m, alt: alt, neu: neu)
                    for text in vorher + m.vergleich {
                        let teile = try #require(a.sprechstücke(text))
                        #expect(teile.map(\.text).joined() == text && teile.allSatisfy { $0.sprache == .deutsch })
                    }
                    gezählt += 1
                }
            }
        }
        #expect(gezählt == 14)
    }

    @Test func mehrfacherWechselErsetztAltePlaeneUndBeginntWiederLeer() throws {
        var m = try bisZumPlan(.bern)
        _ = m.planen(.mappe, für: .zimmer)
        _ = m.planen(.mappe, für: .rucksack)
        _ = m.planen(.ohne, für: .zimmer)
        try #require(m.vergleich.count == 4 && m.vergleich[3].hasPrefix("Teste"))
        _ = m.planen(.hülle, für: .zimmer)
        let alt = m
        let doppelt = m.planen(.hülle, für: .zimmer)
        #expect(!doppelt && m == alt)
        _ = m.planen(.hülle, für: .rucksack)
        try #require(m.vergleich.count == 2)
        _ = m.planen(.mappe, für: .zimmer)
        try prüfeÄnderung(m, alt: [.zimmer: .hülle, .rucksack: .mappe],
                         neu: [.zimmer: .mappe, .rucksack: .hülle])
        _ = m.planen(.ohne, für: .rucksack)
        try prüfeÄnderung(m, alt: [.zimmer: .mappe, .rucksack: .hülle],
                         neu: [.zimmer: .mappe, .rucksack: .ohne])
        let frisch = try bisZumPlan(.bern)
        #expect(frisch.vergleich.isEmpty && frisch.plan(.zimmer) == nil && frisch.plan(.rucksack) == nil)
    }
}
