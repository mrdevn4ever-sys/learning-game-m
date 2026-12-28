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
}
