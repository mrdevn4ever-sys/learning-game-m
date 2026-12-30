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

    @Test func technikkarteLiestAuftragAntwortUndRueckmeldungMitEinheiten() throws {
        let k = try #require(ReiseKarten.aktuell.first { $0.id == "technik-6-verbrauch-v2" })
        let felder = k.lesefelder(tipp: false)
        let auftrag = try #require(felder.first { $0.id == .auftrag })
        let zweite = try #require(felder.first { $0.id == .zweite })
        let ganze = try #require(felder.first { $0.id == .ganzeKarte })
        #expect(auftrag.gesprochen.contains("40 Zentimeter lang"))
        #expect(auftrag.gesprochen.contains("um 4 Zentimeter"))
        #expect(zweite.gesprochen.hasPrefix("Zweimal 22 Zentimeter,"))
        #expect(ganze.gesprochen.contains(zweite.gesprochen))
        #expect(!ganze.gesprochen.contains(k.tipp))
        #expect(k.sprechtext(k.grund).contains("44 Zentimeter"))
        #expect(k.antworten[1].hasPrefix("Zweimal 22 cm,"))
    }

    @Test func auchImAltenHeftBleibtDasDezimalkommaBisZumSprechenErhalten() throws {
        let k = try #require(ReiseKarten.alle.first { $0.id == "technik-5-massstab-v1" })
        let felder = k.lesefelder(tipp: true)
        let dritte = try #require(felder.first { $0.id == .dritte })
        let ganze = try #require(felder.first { $0.id == .ganzeKarte })
        #expect(k.antworten[2] == "1,2 cm")
        #expect(dritte.text == "1,2 Zentimeter")
        #expect(dritte.gesprochen == "1 Komma 2 Zentimeter")
        #expect(ganze.gesprochen.contains(dritte.gesprochen))
        #expect(Reisekarte.sprechtext(k.antworten[2], fach: k.fach) == dritte.gesprochen)
    }

    @Test func sachtexteLesenTemperaturZeitTempoUndFlaecheImZusammenhang() {
        #expect(Reisekarte.sprechtext("In St. Gallen: −2,5 °C.", fach: .nmg) ==
                "In Sankt Gallen: minus 2 Komma 5 Grad Celsius.")
        #expect(Reisekarte.sprechtext("400-m-Runde: 1 min, 1 s und 11 s.", fach: .sport) ==
                "400-Meter-Runde: 1 Minute, 1 Sekunde und 11 Sekunden.")
        #expect(Reisekarte.sprechtext("3,6 km/h oder 1 m/s", fach: .sport) ==
                "3 Komma 6 Kilometer pro Stunde oder 1 Meter pro Sekunde")
        #expect(Reisekarte.sprechtext("1,005 kg und 2 g", fach: .bne) ==
                "1 Komma 0 0 5 Kilogramm und 2 Gramm")
        #expect(Reisekarte.sprechtext("0.0025m²", fach: .gestalten) ==
                "0 Komma 0 0 2 5 Quadratmeter")
        #expect(mathe("1,1 s") == "1 Komma 1 Sekunden")
    }

    @Test func sachtexteVerwechselnKennungenUndSatzzeichenNichtMitMesswerten() {
        let zeile = "A2m, T3.5m: 3mal + 2 minütlich, 4:3, 1,2 Parameter und 12.10."
        #expect(Reisekarte.sprechtext(zeile, fach: .technik) == zeile)
        for fach in [Reisefach.deutsch, .englisch, .franzoesisch, .informatik, .musik] {
            let text = "1,2 cm + 8 m/s in St. Gallen"
            #expect(Reisekarte.sprechtext(text, fach: fach) == text)
        }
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

    @Test func startansageTrenntSeiteUndProfilwechsel() {
        let basis = Heftanleitung.start(weiter: false, geschützt: false).bilder
        for weiter in [true, false] {
            for schutz in [true, false] {
                let b = Heftanleitung.start(weiter: weiter, geschützt: schutz).bilder
                #expect(b.count == 8)
                #expect(b.first?.satz.contains("letzten Seite") == weiter)
                #expect(b.last?.satz.contains("erwachsene Person") == schutz)
                #expect(b.map(\.id) == basis.map(\.id))
                #expect(b.dropFirst().dropLast().elementsEqual(basis.dropFirst().dropLast()))
                #expect(!b.contains { $0.satz.contains("Fuchs") || $0.satz.contains("Hase") || $0.satz.contains("Vogel") })
            }
        }
    }

    @Test func bildhilfeErklaertDenWechselInsHeft() throws {
        #expect(Heftanleitung.bildhilfe.contains("Bilder erklären die Tasten"))
        #expect(Heftanleitung.bildhilfe.contains("Schliesse die Hilfe mit dem Kreuz"))
        #expect(Heftanleitung.bildhilfe.count <= 115)
        for weiter in [false, true] {
            let bilder = Heftanleitung.start(weiter: weiter, geschützt: false).bilder
            let anfang = try #require(bilder.first)
            #expect(anfang.satz.hasPrefix("Schliesse die Hilfe mit dem Kreuz."))
            #expect(anfang.satz.count <= 115)
            let karte = try #require(bilder.first { $0.id == "faecher" })
            #expect(karte.symbole == ["map.fill"])
            #expect(karte.satz.contains("im Heft auf die Landkarte"))
            #expect(karte.satz.contains("in der Lernreise «Zu den Fächern»"))
        }
    }

    @Test func wahlImHeftUndFahrtInDerLernreiseBleibenGetrennt() throws {
        for weiter in [false, true] {
            let bilder = Heftanleitung.start(weiter: weiter, geschützt: true).bilder
            let wahl = try #require(bilder.first { $0.id == "reise" })
            #expect(wahl.symbole == ["tram.fill", "ferry.fill"])
            #expect(wahl.satz == Heftanleitung.wegZurFahrt)
            #expect(wahl.satz.contains("Im Heft wählst du Zug oder Schiff"))
            #expect(wahl.satz.contains("In der Lernreise findest du Luzern unter «Etwas entdecken»"))
            let pfeil = try #require(bilder.first { $0.id == "anfang" })
            #expect(pfeil.symbole == ["arrow.right.circle.fill"])
            #expect(pfeil.satz.contains("zum Rechnen") == !weiter)
            #expect(pfeil.satz.contains("letzten Seite") == weiter)
            #expect(!pfeil.satz.contains("Luzern"))
        }
    }

    @Test func lernreiseZeigtBeimSuchenUndOhneStimmeEinenWegMitPfeilen() {
        for stufe in 1...6 {
            let sucht = Lernansage.lernreise(stufe: stufe, geprüft: false, mitStimme: false)
            let stumm = Lernansage.lernreise(stufe: stufe, geprüft: true, mitStimme: false)
            let hörbar = Lernansage.lernreise(stufe: stufe, geprüft: true, mitStimme: true)
            #expect(!sucht.contains("Keine deutsche Stimme"))
            #expect(stumm == "Keine deutsche Stimme verfügbar. " + sucht)
            for text in [sucht, stumm] {
                #expect(text.contains("Kopfhörer"))
                #expect(text.contains("Pfeilen"))
                #expect(text.contains("runden Pfeil"))
                #expect(text.contains("Lupe") == (stufe <= 2))
                #expect(!text.contains("Lautsprecher"))
                #expect(!text.contains("hörst"))
                #expect(!text.contains("anhören"))
            }
            #expect(!hörbar.contains("Keine deutsche Stimme"))
            #expect(hörbar.contains(stufe <= 2 ? "hörst du die Fächer" : "Wiederholungen anhören"))
        }
    }

    @Test func bildanleitungOhneLoesungOderRichtung() {
        let b = Heftanleitung.rechnen.bilder
        #expect(b.map(\.id) == ["frage", "waehlen", "legen", "zurueck", "eingabe", "uebernehmen", "abgabe", "tipp", "vormachen"])
        #expect(b.first?.satz == "Wie viel ist acht plus sieben? Du kannst Plättchen legen oder eine Zahl eintippen.")
        let text = b.map(\.satz).joined(separator: " ").lowercased()
        for wort in ["zwei", "zehn", "fünf", "verdopp", "ergänz", "von b", "feld a", "feld b", "links", "rechts", "richtig", "falsch"] {
            #expect(!text.contains(wort))
        }
        #expect(!text.contains { $0.isNumber })
        #expect(b[1].symbole == ["circle.fill", "hand.tap", "checkmark.circle.fill"])
        #expect(b[2].symbole == ["checkmark.circle.fill", "tray.and.arrow.down"])
        #expect(b[5].symbole != b[6].symbole)
    }

    @Test func eineBildzeileProBedienhandlung() {
        let wege: [Heftanleitung] = [.start(weiter: true, geschützt: true), .rechnen]
        for weg in wege {
            let bilder = weg.bilder
            #expect(!bilder.isEmpty)
            #expect(Set(bilder.map(\.id)).count == bilder.count)
            #expect(Set(bilder.map(\.satz)).count == bilder.count)
            for bild in bilder {
                #expect((1...3).contains(bild.symbole.count))
                #expect(!bild.symbole.contains(""))
                #expect((1...115).contains(bild.satz.count))
            }
        }
    }

    @Test func spaeterTonNachStoppOderNeustartBleibtStill() throws {
        let b = Heftanleitung.rechnen.bilder
        for alt in b {
            for neu in b {
                var w = Heftwiedergabe()
                w.wählen(alt)
                let a = try #require(w.auftrag)
                w.stoppen()
                #expect((w.melde(.spielt, für: a)) == false)
                w.wählen(neu)
                let n = try #require(w.auftrag)
                #expect(a != n)
                #expect((w.melde(.stumm, für: a)) == false)
                #expect((w.melde(.fehler, für: a)) == false)
                #expect((w.melde(.spielt, für: a)) == false)
                #expect(w.ohneTon == nil)
                #expect(w.auftrag?.bild == neu)
                #expect((w.melde(.spielt, für: n)) == true)
                #expect((w.melde(.ruhe, für: a)) == false)
                #expect(w.stand == .spielt)
                #expect((w.melde(.ruhe, für: n)) == true)
                #expect(w.stand == .ruhe)
                #expect(w.auftrag == nil)
            }
        }
    }

    @Test func fehlerUndFehlendeStimmeErlaubenNeuenVersuch() throws {
        var w = Heftwiedergabe()
        let bild = Heftanleitung.start(weiter: false, geschützt: false).bilder[0]
        for stand in [Heftwiedergabe.Stand.stumm, .fehler] {
            w.wählen(bild)
            let a = try #require(w.auftrag)
            #expect((w.melde(.ruhe, für: a)) == false)
            #expect((w.melde(stand, für: a)) == true)
            #expect(w.auftrag == nil)
            #expect(w.stand == stand)
            #expect(w.ohneTon == a)
            #expect((w.melde(.spielt, für: a)) == false)
            w.wählen(bild)
            let neu = try #require(w.auftrag)
            #expect(w.ohneTon == nil)
            #expect(a != neu)
            #expect((w.melde(.spielt, für: neu)) == true)
            #expect((w.melde(.fehler, für: neu)) == false)
            w.stoppen()
            #expect(w.stand == .ruhe)
            #expect((w.melde(.ruhe, für: neu)) == false)
        }
    }

    @Test func nurDieZuletztAngetippteBildzeileMeldetDenTonausfall() throws {
        let alle = Heftanleitung.start(weiter: false, geschützt: false).bilder + Heftanleitung.rechnen.bilder
        for erstes in alle {
            for zweites in alle {
                var w = Heftwiedergabe()
                w.wählen(erstes)
                let a = try #require(w.auftrag)
                #expect((w.melde(.stumm, für: a)) == true)
                #expect(w.ohneTon == a)
                w.wählen(zweites)
                let b = try #require(w.auftrag)
                #expect(a != b)
                #expect(w.ohneTon == nil)
                #expect((w.melde(.stumm, für: a)) == false)
                #expect((w.melde(.stumm, für: b)) == true)
                #expect((w.melde(.fehler, für: a)) == false)
                #expect(w.ohneTon == b)
                #expect(w.ohneTon?.bild == zweites)
                w.stoppen()
                #expect(w.ohneTon == nil)
                #expect((w.melde(.stumm, für: b)) == false)
                #expect(w.ohneTon == nil)
            }
        }
    }
}
