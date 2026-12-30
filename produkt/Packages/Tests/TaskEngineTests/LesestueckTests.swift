import Foundation
import TaskEngine
import Testing

struct LesestueckTests {
    @Test func sprachlektionenInEnglischUndFranzoesisch() {
        for fach in [Reisefach.englisch, .franzoesisch] { alleSprachlektionenUndNurDieGeoeffnetenHilfen(fach) }
    }

    @Test func modulfragenInEnglischUndFranzoesisch() throws {
        for fach in [Reisefach.englisch, .franzoesisch] { try alleModulfragenMitBeispielUndBeidenPruefschritten(fach) }
    }

    @Test func uebersetzungenUndEinzelneOrtsnamenBleibenDeutsch() {
        let satz = "«What’s your name?» heisst «Wie heisst du?» Antworte mit «My name is …»."
        let en = Lesestück.aufteilen(satz, fach: .englisch)
        #expect(en.map(\.fach) == [.englisch, .deutsch, .englisch])
        #expect(en.map(\.text) == ["«What’s your name?»", " heisst «Wie heisst du?» Antworte mit ", "«My name is …»."])
        let ort = Lesestück.aufteilen("Lies «It’s cloudy in Zug.» Was zeichnest du neben «Zug»?", fach: .englisch)
        #expect(ort.map(\.fach) == [.deutsch, .englisch, .deutsch])
        #expect(ort.last?.text == " Was zeichnest du neben «Zug»?")
        let fr = Lesestück.aufteilen("«Je voudrais» heisst «Ich hätte gern». «Février» kommt zuerst.", fach: .franzoesisch)
        #expect(fr.map(\.fach) == [.franzoesisch, .deutsch, .franzoesisch, .deutsch])
        #expect(fr.map(\.text) == ["«Je voudrais»", " heisst «Ich hätte gern». ", "«Février»", " kommt zuerst."])
    }

    @Test func satzzeichenStartenKeineEigeneWiedergabe() {
        for text in ["", " \n", "«…» – …"] {
            #expect(Lesestück.aufteilen(text, fach: .englisch).isEmpty)
        }
        let dialog = "«Tu t’appelles comment ?» – «Je m’appelle Zoé.»"
        let teile = Lesestück.aufteilen(dialog, fach: .franzoesisch)
        #expect(teile.map(\.fach) == [.franzoesisch])
        #expect(teile.first?.text == dialog)
        for text in ["«Hello!», dann «Goodbye!", "Lies «a «b» c»", "Erst » und «Hello!»", "12"] {
            let deutsch = Lesestück.aufteilen(text, fach: .englisch)
            #expect(deutsch.map(\.fach) == [.deutsch])
            #expect(deutsch.first?.text == text)
        }
        for fach in Reisefach.allCases where fach != .englisch && fach != .franzoesisch {
            #expect(Lesestück.aufteilen("Sage «Hallo».", fach: fach).map(\.fach) == [.deutsch])
        }
    }

    private func fremdeZitate(_ text: String, fach: Reisefach) -> Int {
        let teile = Lesestück.aufteilen(text, fach: fach)
        #expect(teile.map(\.text).joined() == text)
        var anzahl = 0
        var zuletzt: Reisefach?
        for teil in teile {
            #expect(teil.fach != zuletzt)
            #expect(teil.text.contains { $0.isLetter || $0.isNumber })
            zuletzt = teil.fach
            if teil.fach != .deutsch {
                #expect(teil.fach == fach)
                let rest = teil.text.replacingOccurrences(of: "«[^«»]+»", with: "", options: .regularExpression)
                #expect(!rest.contains { $0.isLetter || $0.isNumber })
                anzahl += teil.text.filter { $0 == "«" }.count
            }
        }
        return anzahl
    }

    private func alleSprachlektionenUndNurDieGeoeffnetenHilfen(_ fach: Reisefach) {
        let ort: Reisekanton = fach == .englisch ? .luzern : .bern
        let liste = (3...6).flatMap { Lernmaterial.fachthemen(fach: fach, stufe: $0, kanton: ort) }
        #expect(Set(liste.map(\.id)).count == 24)
        var anzahl = Array(repeating: 0, count: 8)
        for l in liste {
            let texte = [l.wissen, l.beispiel, l.versuchen, l.tipp, l.schritt, l.lösung, l.anwenden, l.vergleich]
            for (i, text) in texte.enumerated() { anzahl[i] += fremdeZitate(text, fach: fach) }
            var seite = Lernseite()
            func hörbar() -> String {
                let text = seite.lesestoff(l).joined(separator: "\n")
                return Lesestück.aufteilen(text, fach: fach).map(\.text).joined()
            }
            #expect(hörbar() == [l.wissen, l.beispiel].joined(separator: "\n"))
            seite.wechseln(.mitmachen)
            #expect(hörbar() == l.versuchen)
            for i in 3...5 {
                seite.aufdecken()
                #expect(hörbar() == texte[2...i].joined(separator: "\n"))
            }
            seite.wechseln(.selbst)
            #expect(hörbar() == l.anwenden)
            seite.aufdecken()
            #expect(hörbar() == [l.anwenden, l.vergleich].joined(separator: "\n"))
            seite.aufdecken()
            #expect(hörbar() == l.anwenden)
            seite.wechseln(.mitmachen)
            #expect(hörbar() == l.versuchen)
        }
        // Die beiden überarbeiteten Lektionen müssen genau die vorgesehenen
        // Fremdtexte liefern. Die Summe allein entdeckt keinen Tausch.
        func zitate(_ text: String) -> [String] {
            Lesestück.aufteilen(text, fach: fach).filter { $0.fach == fach }.map(\.text)
        }
        if fach == .englisch {
            let farbe = liste.first { $0.id == "englisch-3-farbe-v1" }
            #expect(zitate(farbe?.beispiel ?? "") == ["«A red ball»", "«A blue bag»"])
        } else {
            let menge = liste.first { $0.id == "franzoesisch-5-menge-v1" }
            let zahlen = ["«Six»", "«seize»", "«dix-sept»", "«Douze»", "«quinze»", "«vingt»"]
            #expect(zitate(menge?.wissen ?? "") == zahlen)
            #expect(zitate(menge?.beispiel ?? "") == ["«Douze sacs»", "«Livres»", "«crayons»"])
        }
        let soll = fach == .englisch ? [66, 38, 29, 19, 32, 34, 25, 35] : [80, 40, 29, 18, 30, 32, 27, 39]
        #expect(anzahl == soll)
    }

    private func alleModulfragenMitBeispielUndBeidenPruefschritten(_ fach: Reisefach) throws {
        let ort: Reisekanton = fach == .englisch ? .luzern : .bern
        var ids = Set<String>()
        var anzahl = Array(repeating: 0, count: 8)
        for stufe in 3...6 {
            let pfad = try #require(Lernpfad(fach: fach, stufe: stufe, kanton: ort))
            for f in pfad.abschnitte.flatMap({ Modulfrage.familie($0.id) }) {
                #expect(ids.insert(f.id).inserted)
                let k = f.karte
                let hilfe = try #require(f.hilfe)
                var texte = [k.frage, k.tipp, k.grund, f.anschluss, f.vergleich, hilfe.beispiel]
                for antwort in k.antworten.dropFirst() {
                    var h = Lernreise()
                    h.anwenden(.profil(ort, stufe), zeit: 1)
                    try #require(h.anwenden(.modultestV1(fach, [f.id]), zeit: 2) == true)
                    let wahl = try #require(h.runde?.karte?.antworten.firstIndex(of: antwort))
                    try #require(h.anwenden(.wählen(wahl), zeit: 3) == true)
                    try #require(h.anwenden(.prüfen, zeit: 4) == true)
                    let abgabe = try #require(h.runde?.abgabe)
                    let hinweis = try #require(f.prüfschritt(für: abgabe))
                    texte.append(hinweis)
                }
                for (i, text) in texte.enumerated() { anzahl[i] += fremdeZitate(text, fach: fach) }
            }
        }
        #expect(ids.count == (fach == .englisch ? 24 : 27))
        let soll = fach == .englisch ? [20, 15, 45, 9, 46, 42, 42, 36] : [33, 18, 50, 8, 54, 57, 57, 47]
        #expect(anzahl == soll)
    }
}
