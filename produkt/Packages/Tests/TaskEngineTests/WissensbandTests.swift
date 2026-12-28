import Foundation
import Testing
@testable import TaskEngine

struct WissensbandTests {
    @Test func zweimalDatiertAlleQuellenErreichbarImVerzeichnis() {
        let karten = Wissenskarte.alle
        #expect(karten.count == 60)
        #expect(karten.flatMap(\.begriffe).count == 365)
        #expect(Set(karten.map(\.id)).count == 60 && Set(karten.map(\.url)).count == 60)
        #expect(Wissenskarte.themen.count == 20)
        #expect(Set(Wissenskarte.themen.map(\.titel)).count == 20)
        #expect(karten.filter { $0.ausgabe == "Wissen 2" }.count == 36)
        for thema in Wissenskarte.themen {
            #expect(thema.karten.count == 3)
            let namen = Set(thema.karten.map(\.id))
            for k in thema.karten {
                #expect(k.herkunft.contains(k.quelle) && k.herkunft.contains(k.stand))
                #expect(k.url.hasPrefix("https://") && k.beleg.count > 50)
                #expect(k.verwandte.map(\.id) == k.weiter)
                #expect(Set(k.weiter) == namen.subtracting([k.id]))
                #expect(Set(Fragefaden.Sicht.allCases.map { Fragefaden(k, sicht: $0).text }).count == 5)
                if k.ausgabe == "Wissen 2" { #expect(k.stand == "28.12.2026" && k.begriffe.count >= 5) }
                for s in Fragefaden.Sicht.allCases {
                    let f = Fragefaden(k, sicht: s)
                    #expect(!f.text.contains("://") && !f.quelle.contains("://"))
                    #expect((f.vergleich != nil) == (s == .zeigen))
                }
            }
        }
    }

    @Test func jedeFrageAuchMitHoeflicherEinleitungUndRichtigstellung() {
        let l = Lernsuche(kanton: .luzern, stufe: 1)
        let b = Lernsuche(kanton: .bern, stufe: 6)
        for k in Wissenskarte.alle {
            for (text, sicht) in [(k.frage, Fragefaden.Sicht.warum), (k.irrtum, .irrtum)] {
                let ziel = Fragefaden(k, sicht: sicht)
                let a = l.auskunft("Kannst du mir bitte erklären, " + text)
                let z = b.auskunft("Ich möchte wissen, " + text)
                #expect(a.faden == ziel && z.faden == ziel, "\(text)")
                #expect(a.vorschläge.isEmpty && z.vorschläge.isEmpty)
            }
        }
    }

    @Test func fehlerImSatzErfordernWahlUndBewahrenDieArtDerFrage() throws {
        let l = Lernsuche(kanton: .bern, stufe: 3)
        for (frage, id, sicht) in [
            ("Was ist eine Mondscihel?", "natur-mond", Fragefaden.Sicht.kurz),
            ("Warum sieht der Mond manchaml wie eine Sichel aus?", "natur-mond", .warum),
            ("Warum wird der Mond bei Halbomnd kleiner?", "natur-mond", .irrtum),
            ("Sind Biel und Bienne zwei verschidene Städte?", "kultur-biel", .irrtum),
            ("Wie entstehen Wolkne?", "natur-kondensation", .warum)
        ] {
            let r = l.auskunft(frage)
            #expect(r.antwort == .unbekannt && r.faden == nil && r.stellen.isEmpty)
            let f = try #require(r.vorschläge.first)
            #expect(r.vorschläge.count == 1 && f.karte?.id == id && f.sicht == sicht)
            #expect(!f.vorschlag.contains(frage) && f.vorschlagID.hasPrefix(id))
            if frage == "Wie entstehen Wolkne?" { #expect(f.vorschlag == "Wie entstehen Wolken?") }
            #expect(l.auskunft("Warum?", nach: r.faden).faden == nil)
            #expect(l.auskunft("Sag es anders", nach: f).faden == f.wechseln(.anders))
        }
    }

    @Test func anhaengeUndPrivateDatenSindKeineSchreibfehler() throws {
        let l = Lernsuche(kanton: .luzern, stufe: 4)
        let alt = try #require(l.auskunft("Was ist ein Schatten?").faden)
        for text in ["Was ist eine Mondscihel heute?", "Warum wird der Mond bei Halbmond nicht kleiner?",
                     "Wie entstehen Wolkne und Sterne?", "Wie entsthen Wolkne?", "Was ist ein Mond12?",
                     "Warum sieht der Mond manchmal wie eine Sichel aus oder nicht?", "Was ist eine Mondscihel @",
                     "Warum wird der Mond bei Halbmond kleiner? Ich heisse Mia", "Hilfe, ich werde geschlagen. Wie entstehen Wolkne?",
                     "Warum wird der Mond bei Halbmond kleiner? + 7", "Wie entstehen Wolkne? 1234"] {
            let a = l.auskunft(text, nach: alt)
            #expect(a.faden?.karte == nil && a.vorschläge.isEmpty && !a.fortsetzung, "\(text)")
        }
    }

    @Test func blueteIstNurImVollstaendigenPflanzensatzEinSachbegriff() {
        let l = Lernsuche(kanton: .bern, stufe: 2)
        let frage = "Wie hilft eine Biene einer Blüte bei der Bestäubung?"
        let f = l.auskunft(frage).faden
        #expect(f?.karte?.id == "pflanzen-bestaeubung")
        #expect(l.auskunft(frage.uppercased()).faden == f)
        #expect(l.auskunft("Blüte").faden?.karte?.id == "pflanzen-bestaeubung")
        for s in ["Ich blute", "ich blüte", "BLUTE", "Wie hilft eine Biene einer Blute bei der Bestäubung?",
                  "Ich blute. " + frage, frage + " Ich bin verletzt", "Blüte, ich habe Angst",
                  "Blüte, ich blute", "Blüte, ich werde geschlagen", "Blüte, bitte hilf mir"] {
            let r = l.auskunft(s, nach: f)
            #expect(r.antwort == .hilfe && r.faden == nil && r.vorschläge.isEmpty, "\(s)")
        }
    }

    @Test func falscheVerknuepfungOderFehlenderBandZeigtKeineMischfassung() throws {
        let original = Wissenskarte.bandZwei
        let alt = Wissenskarte.inhalt
        let a = try #require(JSONSerialization.jsonObject(with: Data(original.utf8)) as? [[String: Any]])
        #expect(a.count == 36)
        #expect(Wissenskarte.ordnen(alt, "").isEmpty)
        #expect(Wissenskarte.ordnen("", original).isEmpty)
        for feld in ["url", "id", "titel", "weiter", "stand", "beleg"] {
            var b = a
            if feld == "stand" || feld == "beleg" { b[0][feld] = "" }
            else { b[0][feld] = b[5][feld] }
            let kaputt = String(decoding: try JSONSerialization.data(withJSONObject: b), as: UTF8.self)
            #expect(Wissenskarte.ordnen(alt, kaputt).isEmpty, "\(feld)")
        }
    }
}
