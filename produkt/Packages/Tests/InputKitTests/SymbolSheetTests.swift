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

    @Test func correctedDigitKeepsExactlyTheProposalThatWasShown() {
        var sheet = SymbolSheet()
        sheet.preview("1")
        sheet.confirm()
        sheet.add()
        sheet.preview("6")
        sheet.choose("5")
        #expect(sheet.confirmedText == nil)
        #expect(sheet.fields.map(\.shownProposal) == ["1", "6"])
        sheet.confirm()
        #expect(sheet.confirmedText == "15")
        #expect(sheet.fields.map(\.previewed) == [true, false])
        sheet.choose("4")
        sheet.confirm()
        #expect(sheet.current.shownProposal == "6" && sheet.confirmedText == "14")
    }

    @Test func newDrawingInvalidatesOnlyItsOwnProposalAndConfirmation() {
        var sheet = SymbolSheet()
        sheet.preview("8")
        sheet.confirm()
        sheet.add()
        sheet.preview("2")
        sheet.confirm()
        sheet.drawingChanged(at: 0)
        #expect(sheet.current.shownProposal == nil && sheet.confirmedText == nil)
        #expect(sheet.fields[1].shownProposal == "2" && sheet.fields[1].confirmed)
        sheet.choose("0")
        sheet.confirm()
        #expect(sheet.confirmedText == "02" && sheet.current.shownProposal == nil)
    }

    @Test func rereadingReplacesEvenAnUnclearOrRejectedProposal() {
        var sheet = SymbolSheet()
        sheet.preview("0")
        sheet.choose("1")
        sheet.confirm()
        sheet.preview("2")
        #expect(sheet.current.shownProposal == "2" && !sheet.current.confirmed)
        for wert: String? in [nil, "", "16", "５", " 6"] {
            sheet.preview("6")
            sheet.preview(wert)
            sheet.choose("5")
            sheet.confirm()
            #expect(sheet.current.shownProposal == nil && sheet.confirmedText == "5")
        }
    }

    @Test func switchingOffReadingPreservesOnlyConfirmedManualChoicesAndFocus() {
        var sheet = SymbolSheet()
        sheet.preview("1")
        sheet.confirm()
        sheet.add()
        sheet.preview("6")
        sheet.choose("5")
        sheet.confirm()
        sheet.discardPreviews()
        #expect(sheet.active == 1 && sheet.current.choice == "5" && sheet.current.confirmed)
        #expect(sheet.fields.allSatisfy { $0.shownProposal == nil && !$0.previewed })
        #expect(sheet.fields[0].choice == nil && sheet.confirmedText == nil)
        sheet.select(0)
        sheet.choose("1")
        sheet.confirm()
        sheet.discardPreviews()
        #expect(sheet.confirmedText == "15" && sheet.active == 0)
    }

    @Test func removingAndRecreatingTheLastFieldCannotReplayItsOldProposal() {
        var sheet = SymbolSheet()
        sheet.choose("1")
        sheet.confirm()
        sheet.add()
        sheet.preview("6")
        sheet.confirm()
        sheet.removeLast()
        sheet.add()
        sheet.choose("5")
        sheet.confirm()
        #expect(sheet.confirmedText == "15")
        #expect(sheet.fields.allSatisfy { $0.shownProposal == nil })
    }

    @Test func sameAndDifferentKeysRequireNewConfirmationForEveryDigit() {
        for a in 0...9 {
            for b in 0...9 {
                var sheet = SymbolSheet()
                sheet.preview(String(a))
                sheet.confirm()
                sheet.choose(String(b))
                #expect(sheet.confirmedText == nil && !sheet.current.previewed)
                sheet.confirm()
                #expect(sheet.confirmedText == String(b) && sheet.current.shownProposal == String(a))
            }
        }
    }

    @Test func manualInputNeverInventsAnUnseenFirstDigit() {
        var sheet = SymbolSheet()
        sheet.choose("1")
        sheet.confirm()
        sheet.add()
        sheet.preview("6")
        sheet.choose("5")
        sheet.confirm()
        #expect(sheet.confirmedText == "15")
        #expect(sheet.fields[0].shownProposal == nil && sheet.fields[1].shownProposal == "6")
        sheet.select(0)
        sheet.preview("1")
        sheet.confirm()
        #expect(sheet.fields.map(\.shownProposal) == ["1", "6"])
    }

    @Test func bothSheetsRetainTheFirstDigitWhenTheSecondFieldIsRemoved() {
        for first in 0...9 {
            for second in 0...9 {
                for read in [true, false] {
                    var digits = DigitSheet()
                    var symbols = SymbolSheet()
                    if read {
                        digits.preview(first)
                        symbols.preview(String(first))
                    } else {
                        digits.choose(first)
                        symbols.choose(String(first))
                    }
                    digits.confirm()
                    symbols.confirm()
                    let originalDigits = digits
                    let originalSymbols = symbols
                    digits.addSecond()
                    symbols.add()
                    digits.preview(second)
                    symbols.preview(String(second))
                    digits.confirm()
                    symbols.confirm()
                    #expect(digits.confirmedText == String(first) + String(second))
                    #expect(symbols.confirmedText == digits.confirmedText)
                    digits.removeSecond()
                    symbols.removeLast()
                    #expect(digits == originalDigits && symbols == originalSymbols)
                    digits.removeSecond()
                    digits.drawingChanged(at: 1)
                    #expect(digits == originalDigits)
                    digits.addSecond()
                    symbols.add()
                    #expect(digits.active == 1 && symbols.active == 1)
                    #expect(digits.current == DigitSheet().current && symbols.current == SymbolSheet().current)
                    #expect(digits.confirmedText == nil && symbols.confirmedText == nil)
                }
            }
        }
    }

    @Test func removingAnExtraFieldNeverConfirmsAnOpenFirstCorrection() {
        for correction: Int? in [nil, 0, 7] {
            var digits = DigitSheet()
            var symbols = SymbolSheet()
            digits.choose(6)
            symbols.choose("6")
            digits.confirm()
            symbols.confirm()
            digits.addSecond()
            symbols.add()
            digits.select(0)
            symbols.select(0)
            digits.preview(correction)
            symbols.preview(correction.map(String.init))
            let pending = digits.current
            let pendingSymbol = symbols.current
            digits.removeSecond()
            symbols.removeLast()
            #expect(digits.active == 0 && symbols.active == 0)
            #expect(digits.current == pending && symbols.current == pendingSymbol)
            #expect(digits.confirmedText == nil && symbols.confirmedText == nil)
            digits.addSecond()
            symbols.add()
            #expect(digits.fields.count == 1 && symbols.fields.count == 1)
        }
    }
}
