import InputKit
import Testing

struct FreieSkizzeTests {
    @Test func leererEntwurfOhneWirkung() {
        var b = FreieSkizze<Int>()
        let id = b.fassung
        let zurück = b.zurück()
        let vor = b.vor()
        #expect(!zurück && !vor && !b.kannVor && !b.kannZurück)
        #expect(b.fassung == id && b.beschreibung == "Leeres Blatt")
    }

    @Test func mehrereMeldungenDerselbenGeste() {
        var b = FreieSkizze<String>()
        let id = b.fassung
        for zeichen in ["Anfang", "Mitte", "Ende"] {
            let übernommen = b.zeichnen([zeichen], von: id, erlaubt: true)
            #expect(übernommen && b.striche == [zeichen] && b.beschreibung == "1 Strich")
        }
        b.zurück()
        #expect(b.striche.isEmpty && b.kannVor)
        b.vor()
        #expect(b.striche == ["Ende"])
    }

    @Test func jederZwischenstandInBeidenRichtungen() {
        var b = FreieSkizze<Int>()
        let zahlen = Array(0..<100)
        b.zeichnen(zahlen, von: b.fassung, erlaubt: true)
        #expect(b.beschreibung == "100 Striche")
        for i in (0..<100).reversed() {
            b.zurück()
            #expect(b.striche == Array(zahlen.prefix(i)))
            #expect(b.kannVor && b.kannZurück == (i > 0))
        }
        for i in 1...100 {
            b.vor()
            #expect(b.striche == Array(zahlen.prefix(i)))
            #expect(b.kannZurück && b.kannVor == (i < 100))
        }
    }

    @Test func neuerStrichNachRuecknahmeVerwirftNurDenAltenZweig() {
        var b = FreieSkizze<Int>()
        b.zeichnen([1, 2, 3], von: b.fassung, erlaubt: true)
        b.zurück()
        b.zurück()
        b.zeichnen([1, 4], von: b.fassung, erlaubt: true)
        let angenommen = b.vor()
        #expect(!angenommen && b.striche == [1, 4])
        b.zurück()
        #expect(b.striche == [1])
    }

    @Test func verspaeteterStrichNachLeeren() {
        var b = FreieSkizze<Int>()
        let alt = b.fassung
        b.zeichnen([7], von: alt, erlaubt: true)
        b.zurück()
        let leer = b.fassung
        b = FreieSkizze()
        for id in [alt, leer] {
            let zurück = b.zeichnen([7], von: id, erlaubt: true)
            #expect(!zurück && b.striche.isEmpty && !b.kannVor)
        }
    }

    @Test func alteFlaecheDarfRuecknahmeNichtUeberschreiben() {
        var b = FreieSkizze<Int>()
        let vor = b.fassung
        b.zeichnen([4, 8], von: vor, erlaubt: true)
        b.zurück()
        let leer = b.fassung
        let angenommen = b.zeichnen([4, 9], von: vor, erlaubt: true)
        #expect(!angenommen && b.striche == [4] && b.kannVor)
        b.vor()
        let spät = b.zeichnen([4], von: leer, erlaubt: true)
        #expect(!spät && b.striche == [4, 8] && !b.kannVor)
    }

    @Test func gesperrterEntwurfBehaeltBeideRichtungen() {
        var b = FreieSkizze<String>()
        b.zeichnen(["links", "rechts"], von: b.fassung, erlaubt: true)
        b.zurück()
        let id = b.fassung
        let gelesen = b.zeichnen([], von: id, erlaubt: false)
        #expect(!gelesen && b.striche == ["links"] && b.kannVor && b.fassung == id)
        b.vor()
        #expect(b.striche == ["links", "rechts"])
    }

    @Test func schliessenUndOeffnenBewahrtDenEntwurf() {
        var b = FreieSkizze<Int>()
        b.zeichnen([6, 7], von: b.fassung, erlaubt: true)
        b.zurück()
        let id = b.fassung
        b.wechseln()
        let spät = b.zeichnen([9], von: id, erlaubt: true)
        #expect(!spät && b.striche == [6] && b.kannVor)
        b.vor()
        #expect(b.striche == [6, 7])
    }

    @Test func verschiedeneBlaetterNehmenKeineFremdenStricheAn() {
        var a = FreieSkizze<Int>()
        var b = FreieSkizze<Int>()
        a.zeichnen([1], von: b.fassung, erlaubt: true)
        b.zeichnen([2], von: a.fassung, erlaubt: true)
        #expect(a.striche.isEmpty && b.striche.isEmpty)
        a.zeichnen([1], von: a.fassung, erlaubt: true)
        b.zeichnen([2], von: b.fassung, erlaubt: true)
        #expect(a.striche == [1] && b.striche == [2])
    }

    @Test func identischeStricheHabenEigenePositionen() {
        var b = FreieSkizze<Int>()
        b.zeichnen([5, 5, 5], von: b.fassung, erlaubt: true)
        b.zurück()
        #expect(b.striche == [5, 5])
        b.vor()
        #expect(b.striche == [5, 5, 5])
    }

    @Test func geladenesBildStrichweiseEntfernenUndZurueckholen() {
        let original = ["Rand", "Punkt", "Punkt", "Kreis"]
        var b = FreieSkizze(striche: original)
        #expect(b.beschreibung == "4 Striche" && !b.kannVor)
        for i in (0..<original.count).reversed() {
            let id = b.fassung
            let ok = b.berichtigen(.zurück, von: id, erlaubt: true)
            #expect(ok && b.fassung != id && b.striche == Array(original.prefix(i)))
        }
        #expect(b.beschreibung == "Leeres Blatt" && b.kannVor && !b.kannZurück)
        for i in 1...original.count {
            let id = b.fassung
            let ok = b.berichtigen(.vor, von: id, erlaubt: true)
            #expect(ok && b.fassung != id && b.striche == Array(original.prefix(i)))
        }
        #expect(!b.kannVor)
    }

    @Test func berichtigungNurAufDemOffenenBlatt() {
        var b = FreieSkizze(striche: [1, 2])
        b.zurück()
        let alt = b.fassung
        b.wechseln()
        let jetzt = b.fassung
        for richtung in [FreieSkizze<Int>.Richtung.zurück, .vor] {
            let gesperrt = b.berichtigen(richtung, von: jetzt, erlaubt: false)
            let spät = b.berichtigen(richtung, von: alt, erlaubt: true)
            #expect(!gesperrt && !spät && b.fassung == jetzt && b.striche == [1] && b.kannVor)
        }
        b.berichtigen(.vor, von: jetzt, erlaubt: true)
        #expect(b.striche == [1, 2])
    }

    @Test func doppelteTasteKannNichtZweiStricheAendern() {
        var b = FreieSkizze(striche: [3, 4, 5])
        let id = b.fassung
        b.berichtigen(.zurück, von: id, erlaubt: true)
        let zweiter = b.berichtigen(.zurück, von: id, erlaubt: true)
        let fremder = b.berichtigen(.vor, von: id, erlaubt: true)
        let strich = b.zeichnen([8], von: id, erlaubt: true)
        #expect(!zweiter && !fremder && !strich && b.striche == [3, 4])
        b.berichtigen(.vor, von: b.fassung, erlaubt: true)
        #expect(b.striche == [3, 4, 5])
    }

    @Test func gespeicherteStricheOhneVerworfenenRest() {
        var b = FreieSkizze(striche: [1, 2, 3])
        b.zurück()
        let id = b.fassung
        let sichtbar = b.striche
        b = FreieSkizze(striche: sichtbar)
        let fremd = b.berichtigen(.zurück, von: id, erlaubt: true)
        let rest = b.berichtigen(.vor, von: b.fassung, erlaubt: true)
        #expect(!fremd && !rest && !b.kannVor && b.striche == [1, 2])
        b.berichtigen(.zurück, von: b.fassung, erlaubt: true)
        #expect(b.striche == [1])
    }

    @Test func nachNeustartAuchLeereZeichnungOhneVerlauf() {
        var b = FreieSkizze(striche: [7])
        b.zurück()
        let alt = b.fassung
        b = FreieSkizze(striche: [])
        let id = b.fassung
        let falsch = b.berichtigen(.vor, von: alt, erlaubt: true)
        let leer = b.berichtigen(.zurück, von: id, erlaubt: true)
        let vor = b.berichtigen(.vor, von: id, erlaubt: true)
        #expect(!falsch && !leer && !vor && id != alt && id == b.fassung)
        #expect(b.striche.isEmpty && !b.kannVor && !b.kannZurück)
    }

    @Test func alleKurzenWegeGegenEineListeMitLeseposition() {
        // Das Vergleichsmodell verschiebt nur die Grenze einer Liste.
        // 6 mögliche Aktionen, jede der 6 hoch 5 Folgen wird geprüft.
        for folge in 0..<7_776 {
            var code = folge
            var liste = [1, 2], ende = liste.count
            var b = FreieSkizze(striche: liste)
            for schritt in 0..<5 {
                let id = b.fassung
                switch code % 6 {
                case 0:
                    b.berichtigen(.zurück, von: id, erlaubt: true)
                    ende = max(0, ende - 1)
                case 1:
                    b.berichtigen(.vor, von: id, erlaubt: true)
                    ende = min(liste.count, ende + 1)
                case 2:
                    b.zeichnen(b.striche + [10 + schritt], von: id, erlaubt: true)
                    liste = Array(liste.prefix(ende)) + [10 + schritt]
                    ende += 1
                case 3:
                    b.wechseln()
                    b.zeichnen([99], von: id, erlaubt: true)
                    b.berichtigen(.vor, von: id, erlaubt: true)
                case 4:
                    b = FreieSkizze(striche: b.striche)
                    liste = Array(liste.prefix(ende))
                default:
                    b.berichtigen(.zurück, von: id, erlaubt: false)
                    b.berichtigen(.vor, von: id, erlaubt: false)
                }
                code /= 6
                guard b.striche == Array(liste.prefix(ende)), b.kannVor == (ende < liste.count),
                      b.kannZurück == (ende > 0) else {
                    Issue.record("Abweichung bei Folge \(folge) nach Schritt \(schritt + 1)")
                    return
                }
            }
        }
    }
}
