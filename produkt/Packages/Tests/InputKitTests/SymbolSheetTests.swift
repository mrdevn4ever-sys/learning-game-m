import InputKit
import Testing

struct SymbolSheetTests {
    @Test func allAllowedSymbolsRequireConfirmationOnBothPaths() {
        let allowed = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "+", "−", "×", "=", "÷"]
        #expect(SymbolSheet.symbols == allowed)
        for symbol in allowed {
            var sheet = SymbolSheet()
            #expect(sheet.fields.count == 1)
            #expect(sheet.active == 0)
            #expect(sheet.current.choice == nil)
            sheet.confirm()
            sheet.add()
            #expect(sheet == SymbolSheet())
            sheet.preview(symbol)
            #expect(sheet.current.previewed)
            #expect(sheet.current.choice == symbol)
            #expect(!sheet.current.confirmed)
            #expect(sheet.confirmedText == nil)
            sheet.add()
            #expect(sheet.fields.count == 1)
            sheet.confirm()
            #expect(sheet.confirmedText == symbol)
            sheet.choose(symbol)
            #expect(!sheet.current.previewed)
            #expect(!sheet.current.confirmed)
            #expect(sheet.confirmedText == nil)
            sheet.confirm()
            #expect(sheet.confirmedText == symbol)
        }
    }

    @Test func fullSheetKeepsAnArbitrarySequenceWithoutEvaluation() {
        var sheet = SymbolSheet()
        let symbols = ["0", "1", "×", "÷", "=", "−", "5", "+"]
        for (i, symbol) in symbols.enumerated() {
            if i > 0 { sheet.add() }
            #expect(sheet.active == i)
            #expect(sheet.fields.count == i + 1)
            #expect(sheet.current.choice == nil)
            #expect(sheet.confirmedText == nil)
            sheet.choose(symbol)
            sheet.confirm()
        }
        #expect(sheet.confirmedText == "01×÷=−5+")
        #expect(SymbolSheet.maximumFields == 8)
        sheet.select(2)
        let full = sheet
        sheet.add()
        #expect(sheet == full)
        sheet.removeLast()
        #expect(sheet.fields.count == 7)
        #expect(sheet.active == 6)
        #expect(sheet.confirmedText == "01×÷=−5")
        sheet.add()
        #expect(sheet.active == 7)
        #expect(sheet.current.choice == nil)
        #expect(sheet.confirmedText == nil)
    }

    @Test func correctionsKeepOtherFieldsAndBlockAddingAcrossAGap() {
        var sheet = SymbolSheet()
        for symbol in ["1", "+", "6"] {
            sheet.add()
            sheet.preview(symbol)
            sheet.confirm()
        }
        #expect(sheet.confirmedText == "1+6")
        let original = sheet
        sheet.drawingChanged(at: 1)
        #expect(sheet.active == 1)
        #expect(sheet.current == SymbolSheet().current)
        #expect(sheet.fields[0] == original.fields[0])
        #expect(sheet.fields[2] == original.fields[2])
        sheet.preview(nil)
        sheet.confirm()
        #expect(sheet.current.previewed)
        #expect(!sheet.current.confirmed)
        sheet.select(2)
        #expect(sheet.current.confirmed)
        #expect(sheet.confirmedText == nil)
        sheet.add()
        #expect(sheet.fields.count == 3)
        sheet.select(1)
        sheet.choose("−")
        #expect(!sheet.current.previewed)
        #expect(sheet.confirmedText == nil)
        sheet.confirm()
        #expect(sheet.confirmedText == "1−6")
        sheet.select(2)
        sheet.choose("5")
        #expect(sheet.confirmedText == nil)
        sheet.confirm()
        #expect(sheet.confirmedText == "1−5")
        #expect(original.confirmedText == "1+6")
    }

    @Test func unknownSymbolsCannotReuseAnOldConfirmation() {
        for invalid in ["", " ", "1 ", "00", "1+2", "-1", "-", "*", "x", "/", "１", "١", "🖊️", "1\u{FE0F}"] {
            var sheet = SymbolSheet()
            sheet.choose(invalid)
            sheet.confirm()
            #expect(sheet == SymbolSheet())
            sheet.choose("7")
            sheet.confirm()
            sheet.choose(invalid)
            #expect(sheet.confirmedText == "7")
            sheet.preview(invalid)
            #expect(sheet.current.previewed)
            #expect(sheet.current.choice == nil)
            sheet.confirm()
            #expect(!sheet.current.confirmed)
            #expect(sheet.confirmedText == nil)
        }
    }

    @Test func invalidIndicesAndRemovingTheOnlyFieldAreHarmless() {
        var sheet = SymbolSheet()
        sheet.choose("0")
        sheet.confirm()
        let single = sheet
        sheet.removeLast()
        #expect(sheet == single)
        sheet.add()
        sheet.preview("9")
        let pending = sheet
        for i in [Int.min, -1, 2, 8, Int.max] {
            sheet.select(i)
            sheet.drawingChanged(at: i)
            #expect(sheet == pending)
        }
        sheet.removeLast()
        #expect(sheet == single)
        sheet.add()
        #expect(sheet.current == SymbolSheet().current)
    }
}
