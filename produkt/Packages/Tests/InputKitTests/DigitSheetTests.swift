import InputKit
import Testing

@Test func digitSheetRequiresConfirmationBeforeAddingAnotherField() {
    var sheet = DigitSheet()
    sheet.confirm()
    sheet.addSecond()
    #expect(sheet.fields.count == 1)
    sheet.preview(1)
    sheet.addSecond()
    #expect(sheet.fields.count == 1)
    #expect(sheet.confirmedText == nil)
    sheet.confirm()
    #expect(sheet.confirmedText == "1")
    sheet.addSecond()
    #expect(sheet.active == 1)
    #expect(sheet.current.choice == nil)
    #expect(sheet.confirmedText == nil)
    sheet.choose(5)
    #expect(sheet.confirmedText == nil)
    sheet.confirm()
    sheet.addSecond()
    #expect(sheet.fields.count == 2)
    #expect(sheet.confirmedText == "15")
}

@Test func digitSheetAllPairsKeepOrderAndLeadingZeros() {
    for first in 0...9 {
        for second in 0...9 {
            var sheet = DigitSheet()
            sheet.choose(first)
            sheet.confirm()
            sheet.addSecond()
            sheet.preview(second)
            sheet.confirm()
            #expect(sheet.confirmedText == String(first) + String(second))
        }
    }
}

@Test func digitSheetCorrectionReplacesOnlyTheEditedPosition() {
    var sheet = DigitSheet()
    sheet.choose(1)
    sheet.confirm()
    sheet.addSecond()
    sheet.choose(5)
    sheet.confirm()
    sheet.select(0)
    #expect(sheet.confirmedText == "15")
    sheet.choose(5)
    #expect(sheet.confirmedText == nil)
    #expect(sheet.fields[1].confirmed)
    sheet.confirm()
    #expect(sheet.confirmedText == "55")
    sheet.drawingChanged(at: 1)
    #expect(sheet.confirmedText == nil)
    #expect(sheet.active == 1)
    #expect(sheet.current.choice == nil)
    #expect(sheet.fields[0].confirmed)
    sheet.preview(nil)
    sheet.confirm()
    #expect(sheet.current.previewed)
    #expect(sheet.confirmedText == nil)
    sheet.choose(1)
    #expect(!sheet.current.previewed)
    sheet.confirm()
    #expect(sheet.confirmedText == "51")
}

@Test func digitSheetRejectsForeignDigitsAndFieldIndices() {
    var sheet = DigitSheet()
    sheet.select(-1)
    sheet.drawingChanged(at: 1)
    sheet.choose(10)
    sheet.choose(-1)
    sheet.confirm()
    #expect(sheet == DigitSheet())
    sheet.choose(3)
    sheet.confirm()
    sheet.preview(42)
    sheet.confirm()
    #expect(sheet.confirmedText == nil)
    #expect(sheet.current.choice == nil)
}
