import TaskEngine
import Testing

struct BlattzahlTests {
    @Test func freieZiffernNurNachBestaetigungUndOhneUmwandlung() {
        for text: String? in [nil, "", " 1", "1 ", "0\n", "١", "１", "1×", "+5", "75=", "9a", "000", "100"] {
            var abfragen = 0
            let zahl = Blattzahl(bestätigt: text, ausVorschau: [false, false]) { _ in
                abfragen += 1
                return nil
            }
            #expect(zahl == nil && abfragen == 0)
        }
        var folgen = [String]()
        for a in 0...9 {
            folgen.append(String(a))
            for b in 0...9 { folgen.append(String(a) + String(b)) }
        }
        for text in folgen {
            let zahl = Blattzahl(bestätigt: text, ausVorschau: Array(repeating: false, count: text.count)) { _ in nil }
            #expect(zahl?.text == text)
            #expect(zahl?.vorschlagBestätigt == false && zahl?.vorschlagKorrigiert == false)
        }
    }

    @Test func korrekturNurMitAbweichendemVorschlagImSelbenFeld() throws {
        let gemischt = try #require(Blattzahl(bestätigt: "15", ausVorschau: [true, false]) { $0 == 0 ? "1" : "6" })
        #expect(gemischt.text == "15" && gemischt.vorschlagBestätigt && gemischt.vorschlagKorrigiert)
        let nurTaste = try #require(Blattzahl(bestätigt: "15", ausVorschau: [false, false]) { _ in nil })
        #expect(nurTaste.text == "15" && !nurTaste.vorschlagBestätigt && !nurTaste.vorschlagKorrigiert)
        let dieselbe = try #require(Blattzahl(bestätigt: "5", ausVorschau: [false]) { _ in "5" })
        #expect(!dieselbe.vorschlagBestätigt && !dieselbe.vorschlagKorrigiert)
        let anders = try #require(Blattzahl(bestätigt: "5", ausVorschau: [false]) { _ in "6" })
        #expect(!anders.vorschlagBestätigt && anders.vorschlagKorrigiert)
        let gelesen = try #require(Blattzahl(bestätigt: "15", ausVorschau: [true, true]) { $0 == 0 ? "1" : "5" })
        #expect(gelesen.vorschlagBestätigt && !gelesen.vorschlagKorrigiert)
    }

    @Test func unvollstaendigeOderWiderspruechlicheFelderBleibenOffen() {
        #expect(Blattzahl(bestätigt: "15", ausVorschau: [true]) { _ in "1" } == nil)
        #expect(Blattzahl(bestätigt: "1", ausVorschau: [true, false]) { _ in "1" } == nil)
        for wert: String? in [nil, "6", "15", "!", "٥", "５"] {
            #expect(Blattzahl(bestätigt: "5", ausVorschau: [true]) { _ in wert } == nil)
        }
        for wert in ["", "+", "15", "x", "٥"] {
            #expect(Blattzahl(bestätigt: "5", ausVorschau: [false]) { _ in wert } == nil)
        }
    }
}
