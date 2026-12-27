import Foundation
import TaskEngine
import Testing

struct ModulhilfeTests {
    @Test func alleBeispieleUndSeitenPassenInDenEigenenAbschnitt() throws {
        var hilfen = [String: Modulfrage.Hilfe]()
        for kanton in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in kanton.fächer(stufe: klasse) {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: kanton))
                    for ziel in pfad.abschnitte {
                        for frage in Modulfrage.paar(ziel.id) {
                            let h = try #require(frage.hilfe)
                            #expect(ziel.lektionen.contains(h.seite))
                            #expect(h.seite.fach == fach && h.seite.stufe == klasse)
                            #expect(h.beispiel != frage.vergleich && h.beispiel != frage.karte.tipp)
                            #expect((15...165).contains(h.beispiel.count))
                            if let vor = hilfen[frage.id] { #expect(vor == h) }
                            hilfen[frage.id] = h
                        }
                    }
                }
            }
        }
        #expect(hilfen.count == 294)
        #expect(Set(hilfen.values.map(\.beispiel)).count == 294)
        #expect(hilfen["modul-v1-A-ma-1-doppelt"]?.seite.id == "ma-1-doppelt")
        #expect(hilfen["modul-v1-B-ma-1-doppelt"]?.seite.id == "ma-1-differenz")
        #expect(hilfen["modul-v1-B-mathematik-5-komma-zusatz"]?.seite.id == "ma-5-uhr")
        #expect(hilfen["modul-v1-B-ma-6-mittelwert"]?.seite.titel == "Die Mitte einer Zahlenreihe")
    }

    @Test func ohneAbgabeWeiterUndNachNeustartNochPruefbar() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let datei = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
        var h = try datei.laden()
        func schritt(_ aktion: Lernreise.Aktion) throws {
            let alt = h
            try #require(h.anwenden(aktion, zeit: 120) == true)
            try datei.speichern(h, nach: alt)
            h = try datei.laden()
        }
        #expect(h.anwenden(.modulAuslassenV1) == false)
        try schritt(.profil(.luzern, 6))
        let liste = ["modul-v1-B-ma-6-mittelwert", "modul-v1-A-ma-6-reihen", "modul-v1-A-ma-6-preise"]
        try schritt(.modultestV1(.mathematik, liste))
        try schritt(.tipp)
        try schritt(.vorlesen)
        try schritt(.wählen(1))
        try schritt(.modulAuslassenV1)
        #expect(h.verlauf.isEmpty && h.runde?.ausgelassen == 1)
        #expect(h.runde?.wahl == nil && h.runde?.ton == false && h.runde?.tipp == false)
        try schritt(.beenden)
        try schritt(.fortsetzen(1))
        let k = try #require(h.runde?.karte)
        #expect(k.id == liste[1])
        try schritt(.wählen(k.richtig))
        try schritt(.prüfen)
        #expect(h.runde?.abgabe?.karte == k && h.runde?.abgabe?.passt == true)
        #expect(h.anwenden(.modulAuslassenV1) == false)
        try schritt(.weiter)
        try schritt(.modulAuslassenV1)
        #expect(h.runde?.fertig == true && h.runde?.ausgelassen == 2)
        #expect(h.verlauf.count == 1 && h.verlauf.first?.karte == k)
        #expect(!h.bericht().contains(liste[0]) && !h.bericht().contains(liste[2]))
        try schritt(.beenden)
        #expect(h.pausen.isEmpty)
        try schritt(.modultestV1(.mathematik, [liste[0]]))
        try schritt(.modulAuslassenV1)
        try schritt(.beenden)
        #expect(h.pausen.isEmpty && h.verlauf.count == 1)
        try schritt(.klassenmathe)
        #expect(h.anwenden(.modulAuslassenV1) == false)
    }

    @Test func beimWechselBleibtEineDatierteSpurOhneDoppelteAnrechnung() throws {
        var h = Lernreise()
        try #require(h.anwenden(.profil(.luzern, 3), zeit: 1) == true)
        for fach: Reisefach in [.deutsch, .englisch] {
            let plan = try #require(Jahresbilanz(heft: h, fach: fach, jetzt: 2))
            let a = try #require(plan.einzelfrage(plan.vorschlag.id))
            for schritt: Lernreise.Aktion in [a, .tipp, .wählen(1), .prüfen, .weiter, .beenden] {
                try #require(h.anwenden(schritt, zeit: 3) == true)
            }
        }
        try #require(h.anwenden(.profil(.bern, 3), zeit: 4) == true)
        let deutsch = try #require(Jahresbilanz(heft: h, fach: .deutsch, jetzt: 5))
        let s = try #require(deutsch.abschnitte.first { $0.ausAnderemKanton != nil })
        #expect(s.ausAnderemKanton == h.verlauf.first)
        #expect(s.ausAnderemKanton?.zeit == 3 && s.ausAnderemKanton?.mitTipp == true)
        #expect(s.abgaben == 0 && s.letzte == nil && s.frage.variante == "B")
        let sprache = try #require(Jahresbilanz(heft: h, fach: .franzoesisch, jetzt: 5))
        #expect(sprache.abschnitte.allSatisfy { $0.ausAnderemKanton == nil && $0.frage.variante == "A" })
        #expect(Jahresbilanz(heft: h, fach: .englisch) == nil)
        #expect(h.verlauf.count == 2)
    }

    @Test func schreibauftraegeHabenEigeneAnweisungenOhneLoesung() throws {
        var texte = Set<String>()
        for k in Reisekanton.allCases {
            for s in 1...6 {
                for f in k.fächer(stufe: s) {
                    for l in Lernmaterial.fachthemen(fach: f, stufe: s, kanton: k) {
                        guard let p = Schreibprobe.aufgabe(l.id) else { continue }
                        let text = try #require(p.höranweisung)
                        #expect(!text.isEmpty && !text.contains("«") && !text.contains(p.muster))
                        #expect(text != p.frage && text != p.erklärung)
                        texte.insert(text)
                    }
                }
            }
        }
        #expect(texte.count == 42)
    }
}
