import Foundation
import Testing
@testable import TaskEngine

struct LernansageTests {
    private func mathe(_ text: String) -> String {
        Reisekarte.sprechtext(text, fach: .mathematik)
    }

    @Test func apostropheGehoerenNurZuTausendergruppen() {
        #expect(mathe("1'250 + 2’000 = ?") == "1250 plus 2000 gleich wie viel?")
        #expect(mathe("1’000’000") == "1000000")
        #expect(mathe("Wie geht's bei O’Neil?") == "Wie geht's bei O’Neil?")
    }

    @Test func frankenUndRappenVorUndNachDemBetrag() {
        #expect(mathe("3 Fr. 50 Rp.") == "3 Franken und 50 Rappen")
        #expect(mathe("Fr. 3.05") == "3 Franken und 5 Rappen")
        #expect(mathe("CHF 8.40") == "8 Franken und 40 Rappen")
        #expect(mathe("1.10 Fr.") == "1 Franken und 10 Rappen")
        #expect(mathe("Fr. 68.–") == "68 Franken")
        #expect(mathe("05 Rp.") == "5 Rappen")
        #expect(mathe("Gib 12 Fr. zurück.") == "Gib 12 Franken zurück.")
        #expect(mathe("Fr. 4.50 am 12.10.") == "4 Franken und 50 Rappen am 12.10.")
    }

    @Test func fahrplanUndDatumSindVerschieden() {
        #expect(mathe("Um 08:00 Uhr in Luzern.") == "Um 8 Uhr in Luzern.")
        #expect(mathe("Um 14.38 Uhr") == "Um 14 Uhr 38")
        #expect(Lernansage.fahrplan("08:00 – 09:05 Uhr, 12:30") == "8 Uhr – 9 Uhr 5, 12 Uhr 30")
        #expect(Lernansage.fahrplan("Um 00:00.") == "Um 0 Uhr.")
        #expect(Lernansage.fahrplan("12.10. und 25:88") == "12.10. und 25:88")
        #expect(mathe("24 : 3 und 12:30 Uhr") == "24 geteilt durch 3 und 12 Uhr 30")
        #expect(mathe("Drei Felder: 1, 2, 3") == "Drei Felder: 1, 2, 3")
    }

    @Test func mengenMitDezimalstellen() throws {
        let karte = Reisekarte(id: "lesefassung-kilometer", fach: .mathematik, stufe: 6,
                               frage: "Welche Entfernung?", antworten: ["17,5 km", "12.05 m", "4 km"],
                               richtig: 2, tipp: "Vergleiche die Einheiten.", grund: "Eigene Probe.")
        let felder = karte.lesefelder(tipp: false)
        let erste = try #require(felder.first { $0.id == .erste })
        let zweite = try #require(felder.first { $0.id == .zweite })
        let ganze = try #require(felder.first { $0.id == .ganzeKarte })
        #expect(erste.text == "17,5 Kilometer")
        #expect(erste.gesprochen == "17 Komma 5 Kilometer")
        #expect(zweite.text == "12.05 Meter")
        #expect(zweite.gesprochen == "12 Komma 0 5 Meter")
        #expect(ganze.gesprochen.contains(erste.gesprochen))
        #expect(ganze.gesprochen.contains(zweite.gesprochen))
        #expect(mathe("3.85 m") == "3 Komma 8 5 Meter")
        #expect(mathe("1,005 kg") == "1 Komma 0 0 5 Kilogramm")
        #expect(mathe("1.1 min") == "1 Komma 1 Minuten")
        #expect(mathe("2 kg und 2 mg") == "2 Kilogramm und 2 Milligramm")
        #expect(mathe("1 min, 2 min, 1 h, 11 h") == "1 Minute, 2 Minuten, 1 Stunde, 11 Stunden")
        #expect(mathe("1 dl + 30 ml + 2 l") == "1 Deziliter plus 30 Milliliter plus 2 Liter")
        #expect(mathe("120g, 12cm und 5 mm") == "120 Gramm, 12 Zentimeter und 5 Millimeter")
    }

    @Test func flaechenVolumenUndWortgrenzen() {
        #expect(mathe("3 m² und 4 m³, 8 cm³") == "3 Quadratmeter und 4 Kubikmeter, 8 Kubikzentimeter")
        #expect(mathe("2 km² = 200 ha") == "2 Quadratkilometer gleich 200 ha")
        #expect(mathe("4mal 5 minütlich") == "4mal 5 minütlich")
        #expect(mathe("25% und 12,5 %") == "25 Prozent und 12 Komma 5 Prozent")
    }

    @Test func klammernUndKompakteRechenzeichen() {
        #expect(mathe("(9 + 3) · 4 ≠ 9 + 3 · 4") ==
                "Klammer auf 9 plus 3 Klammer zu mal 4 ungleich 9 plus 3 mal 4")
        #expect(mathe("2·(4+6)=?") == "2 mal Klammer auf 4 plus 6 Klammer zu gleich wie viel?")
        #expect(mathe("8+4=□+5") == "8 plus 4 gleich Lücke plus 5")
        #expect(mathe("−2<1≤4") == "minus 2 kleiner als 1 kleiner oder gleich 4")
        #expect(mathe("−2 − 3 = -5") == "minus 2 minus 3 gleich minus 5")
        #expect(mathe("Aufgabe · Teil (links)") == "Aufgabe · Teil (links)")
        #expect(mathe("2 × 5 ÷ 2 = 5.") == "2 mal 5 geteilt durch 2 gleich 5.")
    }

    @Test func schweizerOrteUndBahnenImKontext() {
        #expect(Lernansage.fahrplan("SBB von Zürich HB nach St. Gallen") ==
                "S B B von Zürich Hauptbahnhof nach Sankt Gallen")
        #expect(Lernansage.schweiz("St. Moritz, St. Urban und St. Niklaus") ==
                "Sankt Moritz, Sankt Urban und Sankt Niklaus")
        #expect(Lernansage.schweiz("Bhf. Bern, Nr. 2, z. B. ÖV") ==
                "Bahnhof Bern, Nummer 2, zum Beispiel Ö V")
        #expect(Lernansage.schweiz("SBBild, St. Text, BHB") == "SBBild, St. Text, BHB")
        #expect(Reisekarte.sprechtext("St. Gallen", fach: .nmg) == "Sankt Gallen")
    }

    @Test func fremdsprachenUndDeutscherLerntextUnberuehrt() {
        for fach in [Reisefach.franzoesisch, .englisch, .deutsch] {
            for zeile in ["l’après-midi", "1'250 + □", "St. Gallen", "I’m fine.", "Fr. 3.05"] {
                #expect(Reisekarte.sprechtext(zeile, fach: fach) == zeile)
            }
        }
    }

    @Test func alleReisehalteHabenLesbareUhrzeiten() {
        var alle = 0
        for klasse in 1...6 {
            for weg in Ausflug.Weg.allCases {
                for a in Fahrplan.karten(weg, klasse: klasse) {
                    alle += 1
                    for text in [a.frage, a.tipp, a.erklärung] + a.fehler + a.antworten {
                        let s = Lernansage.fahrplan(text)
                        #expect(s.range(of: #"\d\d:\d\d"#, options: .regularExpression) == nil)
                        #expect(Lernansage.fahrplan(s) == s)
                        #expect(s.isEmpty == text.isEmpty)
                    }
                }
            }
        }
        #expect(alle == 36)
    }
}
