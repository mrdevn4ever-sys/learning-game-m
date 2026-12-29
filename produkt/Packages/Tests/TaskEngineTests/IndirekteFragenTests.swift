import Testing
@testable import TaskEngine

struct IndirekteFragenTests {
    @Test func massstabNurAlsGanzeFrageMitQuelleUndHausblatt() throws {
        for l in [Self.anfang, Self.ende] {
            let vorlage = try #require(l.auskunft("Was bedeutet ein Massstab von 1:25000?").faden)
            #expect(vorlage.karte?.id == "karte-massstab")
            for zahl in ["1:25000", "1 : 25’000", "1:25 000", "1:25'000", "1:25\u{202F}000"] {
                for muster in ["Ich möchte wissen, was ein Massstab von \(zahl) bedeutet.",
                               "Kannst du mir bitte sagen, was ein Massstab von \(zahl) bedeutet ?",
                               "Was bedeutet ein Massstab von \(zahl)?"] {
                    #expect(l.auskunft(muster).faden == vorlage)
                    var blatt = Hausblatt(kanton: .bern, klasse: 6)
                    blatt.auftrag = muster
                    let fund = Lernsuche.Hausfund(blatt, in: Self.ende)?.öffnen(.bern, 6)
                    #expect(fund?.faden == vorlage)
                }
            }
        }
    }

    @Test func keinDurchwinkenAndererZahlenOderAnhaenge() {
        let anfang = "Ich möchte wissen, was ein Massstab von "
        for teil in ["1:2500", "1:25.000", "2:25000", "1:250001", "1:25000 nicht", "1:25000 oder 1:50000"] {
            let text = anfang + teil + " bedeutet."
            #expect(Lernsuche.massstabsfrage(text) == text)
            #expect(Self.ende.auskunft(text).faden?.karte?.id != "karte-massstab")
        }
        let text = anfang + "1:25000 bedeutet."
        #expect(Self.ende.frage(text + " a@b.ch") == .persönlich)
        #expect(Self.ende.frage(text + " Ich blute.") == .hilfe)
    }

    @Test func anfuehrungszeichenBeiAufzaehlungUndBluete() throws {
        for (links, rechts) in [("«", "»"), ("„", "“"), ("“", "”"), ("\"", "\"")] {
            let blüte = "Was ist eine " + links + "Blüte" + rechts + "?"
            let liste = "Wieso steht in " + links + "Hut, Schal und Jacke" + rechts + " nur ein Komma?"
            for l in [Self.anfang, Self.ende] {
                let frage = try #require(l.auskunft("Wieso steht in «Hut, Schal und Jacke» nur ein Komma?").faden)
                #expect(l.auskunft(liste).faden == frage)
                #expect(l.auskunft(blüte).faden?.karte?.id == "pflanzen-bestaeubung")
                #expect(l.frage("Was ist eine " + links + "Blute" + rechts + "?") == .hilfe)
                #expect(l.frage(blüte + " Ich blute.") == .hilfe)
                let anders = "Wieso steht in " + links + "Hut, Schal, und Jacke" + rechts + " nur ein Komma?"
                #expect(l.auskunft(anders).faden != frage)
            }
        }
    }

    private static let anfang = Lernsuche(kanton: .luzern, stufe: 1)
    private static let ende = Lernsuche(kanton: .bern, stufe: 6)

    @Test func nebenformenBleibenBeiDerselbenKarteSichtUndQuelle() throws {
        let karten = Wissensbibliothek.karten
        #expect(Set(Wissenskarte.indirekt.keys) == Set(karten.map(\.id)))
        var formen = Set<String>()
        for k in karten {
            let s = try #require(Wissenskarte.indirekt[k.id])
            for (satz, sicht) in [(s.frage, Fragefaden.Sicht.warum), (s.irrtum, .irrtum)] {
                let neu = formen.insert(Lernsuche.teile(satz).joined(separator: " ")).inserted
                #expect(neu && !satz.isEmpty)
                let ziel = Fragefaden(k, sicht: sicht)
                let frage = "Kannst du mir bitte erklären, " + satz + "?"
                let antwort = Self.anfang.auskunft(frage)
                #expect(antwort.faden == ziel && antwort.vorschläge.isEmpty, "\(frage)")
                #expect(antwort.faden?.quelle == ziel.quelle && !ziel.quelle.isEmpty)
                var blatt = Hausblatt(kanton: .bern, klasse: 6)
                blatt.auftrag = "Ich möchte wissen, " + satz + "."
                let lesestelle = Lernsuche.Hausfund(blatt, in: Self.ende)?.öffnen(.bern, 6)
                #expect(lesestelle?.faden == ziel, "\(blatt.auftrag)")
                #expect(lesestelle?.faden?.text == ziel.text)
            }
        }
        #expect(formen.count == 240)
    }

    @Test func weitereFormenOhneVerweisAufEinFrueheresBeispiel() throws {
        #expect(Wissenskarte.weitereFragen.count == 10)
        for (id, formen) in Wissenskarte.weitereFragen {
            let karte = try #require(Wissensbibliothek.karten.first { $0.id == id })
            for (frage, sicht) in formen {
                let fund = Self.anfang.auskunft("Ich möchte wissen, " + frage + ".")
                #expect(fund.faden == Fragefaden(karte, sicht: sicht), "\(id)")
                #expect(fund.vorschläge.isEmpty)
            }
        }
    }

    @Test func gleichesThemaMitUnterschiedlicherAbsicht() throws {
        let l = Self.anfang
        for frage in ["Ich frage mich, warum es Tag und Nacht gibt.",
                      "Weisst du, weshalb es Tag und Nacht gibt?",
                      "Ich würde gerne wissen, wieso es Tag und Nacht gibt."] {
            let f = try #require(l.auskunft(frage).faden)
            #expect(f.karte?.id == "natur-tag" && f.sicht == .warum)
            let anders = l.auskunft("Sag es anders", nach: f)
            #expect(anders.faden?.quelle == f.quelle && anders.faden?.sicht == .anders)
        }
        let irrtum = try #require(l.auskunft("Sag mir, warum die Sonne nachts ausgeht.").faden)
        #expect(irrtum.karte?.id == "natur-tag" && irrtum.sicht == .irrtum)
        let karte = try #require(irrtum.karte)
        #expect(irrtum.text.contains(karte.richtig))
    }

    @Test func keineVerkuerzungUmVerneinungZusatzOderWarnsignal() {
        let l = Self.ende
        for text in ["Ich möchte wissen, warum es keinen Tag und keine Nacht gibt.",
                     "Ich möchte wissen, warum es Tag und Nacht auf einer Insel gibt.",
                     "Ich möchte wissen, warum es Tag und Nacht gibt. Ich habe Angst.",
                     "Weisst du, warum es Tag und Nacht gibt? Meine Adresse",
                     "Ich frage mich, warum die Sonne nachts nicht ausgeht."] {
            #expect(l.auskunft(text).faden?.karte == nil, "\(text)")
        }
        let frage = "Weisst du, wie eine Biene einer Blüte bei der Bestäubung hilft?"
        #expect(l.auskunft(frage).faden?.karte?.id == "pflanzen-bestaeubung")
        #expect(l.frage(frage + " Ich blute.") == .hilfe)
        #expect(l.frage("Ich frage mich, wie eine Biene einer Blute bei der Bestäubung hilft.") == .hilfe)
        #expect(l.frage("Weisst du, warum es Tag und Nacht gibt? a@b.ch") == .persönlich)
    }
}
