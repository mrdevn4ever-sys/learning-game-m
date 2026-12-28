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
}
