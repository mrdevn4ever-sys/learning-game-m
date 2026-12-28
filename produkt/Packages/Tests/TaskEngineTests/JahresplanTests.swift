import Foundation
import Testing
import TaskEngine

struct JahresplanTests {
    private let korb = "nmg-3-praxis-v1"
    private let bahnhof = "nmg-5-praxis-v1"

    @Test func dieAchtPlaeneGehoerenNurZuDenPassendenAuftraegen() {
        var gesehen = Set<Jahresplan>()
        for a in Jahresauftrag.alle {
            let arbeit = Jahresplan.folge(a.bezug, bei: .arbeiten)
            let frage = Jahresplan.folge(a.bezug, bei: .wählen)
            switch a.bezug {
            case korb:
                #expect(arbeit == [.morgen, .nachmittag])
                #expect(frage == [.buschZuerst, .buschSpäter])
            case bahnhof:
                #expect(arbeit == [.bahnhof2010, .bahnhof2025])
                #expect(frage == [.dorfA, .dorfB])
            default:
                #expect(arbeit.isEmpty && frage.isEmpty)
            }
            #expect(Jahresplan.folge(a.bezug, bei: .abgleichen) == arbeit)
            // Die andere Aufgabe bringt keine alten Pläne mit. Beim
            // Aufklappen des ersten Auftrags wird .arbeiten angefordert.
            for phase in [Jahresmappe.Phase.pause, .übertragen, .vergleichen, .fertig] {
                #expect(Jahresplan.folge(a.bezug, bei: phase).isEmpty)
            }
            gesehen.formUnion(arbeit + frage)
        }
        #expect(gesehen.count == 8)
        #expect(gesehen == Set(Jahresplan.allCases))
        #expect(Jahresplan.folge("nmg-3-praxis-v2", bei: .arbeiten).isEmpty)
    }

    @Test func richtungUndLaengeDesSchattensStimmenMitDerAufgabeUeberein() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-" + korb))
        #expect(a.auftrag.contains("vier Felder nach Westen"))
        #expect(a.auftrag.contains("zwei nach Osten"))
        #expect(Jahresplan.morgen.inhalt == .korb(felder: 4, richtung: .westen))
        #expect(Jahresplan.nachmittag.inhalt == .korb(felder: 2, richtung: .osten))
        #expect(Jahresplan.morgen.beschreibung.contains("4 Felder nach Westen"))
        #expect(Jahresplan.nachmittag.beschreibung.contains("2 Felder nach Osten"))
        #expect(a.frage.contains("drei Felder"))
        #expect(Jahresplan.buschZuerst.inhalt == .busch(felder: 3))
        #expect(Jahresplan.buschSpäter.inhalt == .richtungswechsel)
        #expect(Jahresplan.buschSpäter.beschreibung == "Der Schatten des Buschs zeigt jetzt in eine andere Richtung.")
    }

    @Test func bahnhofUndDorfplaeneZeigenNurDieGenanntenMerkmale() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-" + bahnhof))
        #expect(a.auftrag.contains("2010 einen Garten, Gleise und einen Kiosk"))
        #expect(a.auftrag.contains("2025 einen Veloplatz, Gleise und ein Café"))
        #expect(Jahresplan.bahnhof2010.inhalt == .bahnhof(nord: "Garten", süd: "Kiosk"))
        #expect(Jahresplan.bahnhof2025.inhalt == .bahnhof(nord: "Veloplatz", süd: "Café"))
        #expect(Jahresplan.bahnhof2010.beschreibung.contains("Garten, Gleise und Kiosk"))
        #expect(Jahresplan.bahnhof2025.beschreibung.contains("Veloplatz, Gleise und Café"))
        #expect(a.frage.contains("acht Kästchen"))
        for plan in [Jahresplan.dorfA, .dorfB] {
            #expect(plan.inhalt == .bibliothek(spalten: 4, reihen: 2))
            #expect(plan.beschreibung == "Die Bibliothek bedeckt 2 Reihen mit je 4 Kästchen.")
        }
    }

    @Test func jedeKarteHatEinenEigenenVorlesetextOhneAntwortOderDeutung() throws {
        var texte = Set<String>()
        for bezug in [korb, bahnhof] {
            let a = try #require(Jahresauftrag.finden("jahr-v1-" + bezug))
            for phase in [Jahresmappe.Phase.arbeiten, .wählen] {
                let folge = Jahresplan.folge(bezug, bei: phase)
                for plan in folge {
                    #expect(!plan.name.isEmpty && !plan.beschreibung.isEmpty)
                    #expect(plan.vorlesetext == plan.name + ". " + plan.beschreibung)
                    for wort in ["Sonnenstand", "Fahrgast", "Quelle", "Massstab", "fehlt"] {
                        #expect(!plan.vorlesetext.contains(wort))
                    }
                    texte.insert(plan.vorlesetext)
                }
                let text = folge.map(\.vorlesetext).joined(separator: " ")
                let teile = try #require(a.sprechstücke(text))
                #expect(teile.map(\.text).joined() == text)
                #expect(teile.allSatisfy { $0.sprache == .deutsch })
            }
        }
        #expect(texte.count == 8)
    }
}
