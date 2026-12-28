import InputKit
import Testing

struct BruchschriftTests {
    private func ausfüllen(_ text: String, als art: Stellenblatt.Art) -> Stellenblatt {
        var blatt = Stellenblatt(art)
        for (i, c) in text.enumerated() {
            if i > 0 { blatt.add() }
            #expect(blatt.active == i)
            blatt.choose(String(c))
            #expect(blatt.confirmedText == nil)
            blatt.confirm()
        }
        return blatt
    }

    @Test func aufgabeUndWertGetrenntBestaetigen() {
        for text in ["1/4÷2", "1/4+1/3", "1/1?0", "−4/7−(−1/3)", "5×2/3", "0/1+99/24",
                     "−00099/00024−(−00099/00024)"] {
            let blatt = ausfüllen(text, als: .bruchaufgabe)
            #expect(blatt.confirmedText == text)
            #expect(!blatt.canSplit)
        }
        for text in ["−99999/99999", "99999", "01/2", "0", "1/2", "−12", "99999/1"] {
            let blatt = ausfüllen(text, als: .bruchwert)
            #expect(blatt.confirmedText == text)
            #expect(!blatt.canSplit)
        }
    }

    @Test func unvollstaendigeFormenBleibenImBlatt() {
        for text in ["1", "1/2", "1/2+","3+4", "2//3", "1/2/1/3", "1/2/3", "1/0?2",
                     "1/3÷2/0", "(1/3)+4", "1/2÷(4", "1/4+2)", "1/3−−−2", "100/4+2",
                     "1/25+1/2", "2+3+1/3", "000001/2−1/2", "1/2?3/4?5/6"] {
            let blatt = ausfüllen(text, als: .bruchaufgabe)
            #expect(blatt.hinweis != nil && blatt.confirmedText == nil, "\(text)")
        }
        for text in ["−", "1/", "/2", "1/0", "1/00000", "123456", "3/111111", "1/2/3", "−/1"] {
            let blatt = ausfüllen(text, als: .bruchwert)
            #expect(blatt.hinweis != nil && blatt.confirmedText == nil, "\(text)")
        }
    }

    @Test func bruchstrichUndVergleichKommenNurVonDenTasten() {
        for art in [Stellenblatt.Art.bruchwert, .bruchaufgabe] {
            var blatt = Stellenblatt(art)
            for zeichen in ["/", "?", "(", ")", "1/2", "-", "⁄", ":", ",", "."] {
                blatt.preview(zeichen)
                blatt.confirm()
                #expect(blatt.current.previewed && blatt.current.choice == nil)
                #expect(blatt.confirmedText == nil && !blatt.canAdd)
            }
            blatt.preview("1")
            blatt.confirm()
            blatt.add()
            blatt.preview("/")
            #expect(blatt.current.choice == nil)
            blatt.choose("/")
            blatt.confirm()
            blatt.add()
            blatt.preview("2")
            blatt.confirm()
            #expect(blatt.confirmedText == (art == .bruchwert ? "1/2" : nil))
            blatt.disablePreview()
            #expect(blatt.confirmedText == nil)
            #expect(blatt.fields[1].confirmed && blatt.fields[1].choice == "/")
            #expect(!blatt.fields[0].confirmed && !blatt.fields[2].confirmed)
        }
        var wert = Stellenblatt(.bruchwert)
        for c in ["+", "×", "÷", "(", ")", "?"] {
            wert.choose(c)
            #expect(wert.current.choice == nil)
        }
        wert.preview("−")
        wert.confirm()
        wert.add()
        wert.choose("−")
        #expect(wert.current.choice == nil)
    }

    @Test func lokaleKorrekturUndLoeschenOhneAlteFreigabe() {
        var blatt = ausfüllen("1/4?1/3", als: .bruchaufgabe)
        blatt.select(3)
        blatt.preview("÷")
        #expect(blatt.confirmedText == nil)
        blatt.confirm()
        #expect(blatt.confirmedText == "1/4÷1/3")
        blatt.select(1)
        blatt.drawingChanged(at: 1)
        blatt.confirm()
        #expect(blatt.confirmedText == nil)
        blatt.choose("/")
        blatt.confirm()
        #expect(blatt.confirmedText == "1/4÷1/3")
        blatt.removeLast()
        #expect(blatt.confirmedText == nil)
        blatt.removeLast()
        #expect(blatt.confirmedText == "1/4÷1")
        blatt.select(3)
        blatt.choose("?")
        blatt.confirm()
        #expect(blatt.confirmedText == "1/4?1")
    }
}
