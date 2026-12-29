import Foundation
import Testing
@testable import TaskEngine

struct TextregisterTests {
    @Test func jederStufencodeBeiderProfileLiefertGenauDenHinterlegtenText() throws {
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let suche = Lernsuche(kanton: k, stufe: 6)
            var anzahl = 0
            for z in r.plan.zeilen {
                for stufe in z.stufen {
                    let code = z.verweis(stufe)
                    let s = try #require(r.zuordnung(code))
                    let treffer = suche.nachschlagen(code).stellen
                    try #require(treffer.count == 1, "\(k) · \(code)")
                    let t = treffer[0]
                    #expect(t.titel == s.titel && t.text == s.wissen && t.fach == s.fach)
                    #expect(t.quelle.contains(code) && t.quelle.contains(s.fach.titel))
                    #expect(t.id == code && t.klasse == s.klasse)
                    anzahl += 1
                }
            }
            #expect(anzahl == 1281)
        }
    }

    @Test func wortbelegeSindFachUndKantonsgebunden() throws {
        for k in Reisekanton.allCases {
            for klasse in 1...6 {
                let suche = Lernsuche(kanton: k, stufe: klasse)
                for s in Lernstation.wortschatz {
                    let fund = Textregister.gemeinsam.finden(s.code, ort: k, klasse: klasse, auslassen: [])
                    #expect(!fund.isEmpty == (s.kanton == k && s.klasse <= klasse))
                }
                let anfang = k == .luzern ? "FS1E.1.A.1.b" : "FS1F.1.A.1.b"
                #expect(suche.nachschlagen(anfang).stellen.isEmpty == (klasse < 3))
                let nichtHier = k == .luzern ? "FS1F.1.A.1.b" : "FS1E.1.A.1.b"
                #expect(suche.nachschlagen(nichtHier).stellen.isEmpty)
            }
        }
        #expect(Lernsuche(kanton: .luzern, stufe: 7).nachschlagen("MI.1.2.a").stellen.isEmpty)
    }

    @Test func eineStelleMussDieAnfrageAlleinTragen() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 2)
        let genau = suche.nachschlagen("Das rollende Plakat")
        #expect(genau.sachwissen.first?.code == "MI.1.2.a")
        #expect(!genau.stellen.contains { $0.code == "MI.1.2.a" })
        let mathe = suche.nachschlagen("Am Teich")
        #expect(mathe.stellen.first?.code == "MA.1.A.1.b")
        #expect(mathe.stellen.first?.text.contains("Enten") == true)
        let frage = suche.nachschlagen("Warum Werbung Ruf?")
        #expect(frage.stellen.contains { $0.code == "MI.1.2.a" })
        #expect(frage.stellen.allSatisfy { $0.text.contains("Werbung") && $0.text.lowercased().contains("ruf") })
        #expect(!suche.nachschlagen("Warum rollende Plakat?").stellen.contains { $0.code == "MI.1.2.a" })
        for s in ["Was ist ein Merkmal?", "Was ist ein Signal?", "Was ist Werbung?", "Muster"] {
            let fund = suche.nachschlagen(s)
            let wo = Set(fund.stellen.map(\.code))
            #expect(wo.count == fund.stellen.count && wo.count <= 5)
            #expect(wo.isDisjoint(with: fund.sachwissen.map(\.code)))
            #expect(wo.isDisjoint(with: fund.sprache.map(\.code)))
            #expect(fund.stellen == suche.nachschlagen(s).stellen)
        }
    }

    @Test func alleWegeLeitenDieselbenHilferufeUndKontaktangabenUm() {
        let suche = Lernsuche(kanton: .luzern, stufe: 6)
        for s in ["Ich will mich umbringen", "Ich will mir etwas antun", "Ich will mir was antun",
                  "Angst · WWW.beispiel.ch", "jemand tut mir weh", "Ich will nicht mehr leben"] {
            let e = suche.nachschlagen(s)
            #expect(e.antwort == .hilfe)
            #expect(e.stellen.isEmpty && e.sachwissen.isEmpty && e.sprache.isEmpty)
            #expect(Lernsuche.schreibschutz([s]) == .hilfe)
        }
        for s in ["WWW.beispiel.ch", "Werbung WwW.beispiel.ch", "56789", "Was ist eine Adresse?"] {
            let e = suche.nachschlagen(s)
            #expect(e.antwort == .persönlich)
            #expect(e.stellen.isEmpty && e.sachwissen.isEmpty && e.sprache.isEmpty)
            #expect(Lernsuche.schreibschutz([s]) == .privat)
        }
    }

    @Test func ungueltigesProfilLiefertKeineKartenOderTexte() {
        for k in Reisekanton.allCases {
            for i in [-1, 0, 7, 100] {
                let suche = Lernsuche(kanton: k, stufe: i)
                for s in ["touch", "Werbung", "MI.1.2.a", "Am Teich", "Merci !", "FS1E.1.A.1.a"] {
                    let e = suche.nachschlagen(s)
                    #expect(e.sprache.isEmpty && e.sachwissen.isEmpty && e.stellen.isEmpty)
                    #expect(suche.sprachkarten(s).isEmpty && suche.sachbegriffe(s).isEmpty)
                }
            }
        }
    }

    @Test func geschuetzteEingabenUndVerneinungErgebenKeineErsatzantwort() {
        let suche = Lernsuche(kanton: .bern, stufe: 4)
        for text in ["", "   ", "Werbung und Adresse", "Werbung @ test", "Werbung oder Ruf",
                     "Werbung 0792223333", "Werbung und Angst", "Werbung und mein Passwort",
                     "Werbung ist nicht Werbung", "Heute Werbung", "48 ÷ 6", "MA.1.A.1.b @ Name",
                     "Mein Name ist Werbung", "Warum Enten und Schmetterlingsmuseum?",
                     String(repeating: "Werbung ", count: 24)] {
            #expect(suche.nachschlagen(text).stellen.isEmpty, "\(text)")
        }
    }

    @Test func alleFundstellenMitAuftragHilfenUndVergleichImEigenenProfil() throws {
        var alle = Set<String>()
        var belege = 0
        for k in Reisekanton.allCases {
            let suche = Lernsuche(kanton: k, stufe: 6)
            let register = try #require(Werkstattregister(k))
            for z in register.plan.zeilen {
                for stufe in z.stufen {
                    let code = z.verweis(stufe)
                    let s = try #require(register.zuordnung(code))
                    let fund = try #require(suche.nachschlagen(code).stellen.first)
                    var b = try #require(Lernsuche.Nachleseblatt(fund, kanton: k, stufe: 6))
                    var weg = [String]()
                    var texte = [String: String]()
                    while true {
                        let a = b.jetzt
                        weg.append(a.id)
                        texte[a.id] = a.text
                        #expect(!a.stimmen.isEmpty && !a.text.isEmpty, "\(code) · \(a.id)")
                        if b.nächsterTitel == nil { break }
                        let neu = b.blättern(von: a.id, vorwärts: true)
                        try #require(neu)
                    }
                    #expect(texte["ziel"]?.contains(s.ziel) == true)
                    #expect(texte["auftrag"]?.contains(s.auftrag) == true)
                    #expect(texte["vorlage"] == s.impuls && texte["beobachtung"] == s.befund)
                    #expect(texte["tipp"] == s.tipp && texte["schritt"] == s.schritt)
                    #expect(texte["beispiel"] == s.beispiel)
                    #expect(texte["wechsel"] == s.wechsel && texte["vergleich"] == s.pruefen)
                    #expect(weg.count == b.anzahl && weg.count == Set(weg).count)
                    #expect(Array(weg.suffix(6)) == ["auftrag", "tipp", "schritt", "beispiel", "wechsel", "vergleich"])
                    if s.sportplanung { #expect(texte["ziel"]?.contains(s.planhinweis) == true) }
                    if s.werkstation { #expect(texte["ziel"]?.contains(s.werkhinweis) == true) }
                    alle.insert(code)
                    belege += 1
                }
            }
        }
        #expect(alle.count == 1405 && belege == 2562)
    }

    @Test func vorUndZurueckOhneUebersprungeneLoesung() throws {
        let s = try #require(Lernstation.finden("MA.1.A.1.b"))
        for id in ["auftrag", "tipp", "schritt"] {
            var b = try #require(Lernsuche.Nachleseblatt(.init(s), kanton: .luzern, stufe: 1))
            let vor = b.blättern(von: "ziel", vorwärts: false)
            #expect(!vor && b.index == 0)
            while b.jetzt.id != id {
                let alt = b.jetzt.id
                let ok = b.blättern(von: alt, vorwärts: true)
                try #require(ok)
                let doppelt = b.blättern(von: alt, vorwärts: true)
                #expect(!doppelt && b.jetzt.text != s.beispiel)
            }
            let sprung = b.selbstVersuchen(von: id)
            #expect(sprung && b.jetzt.text == s.wechsel)
            let wiederholt = b.selbstVersuchen(von: id)
            #expect(!wiederholt && b.jetzt.text != s.pruefen)
            b.blättern(von: "wechsel", vorwärts: true)
            #expect(b.jetzt.text == s.pruefen && b.nächsterTitel == nil)
            b.blättern(von: "vergleich", vorwärts: false)
            b.blättern(von: "wechsel", vorwärts: false)
            #expect(b.jetzt.id == id)
        }
    }

    @Test func keineErfundeneFundstelleUndKeineFremdeSprachstufe() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let f = Lernsuche.Lesestelle(s)
        let falsch = Lernsuche.Lesestelle(code: s.code, fach: s.fach, klasse: s.klasse, titel: s.titel, text: "Anderer Text")
        #expect(Lernsuche.Nachleseblatt(falsch, kanton: .luzern, stufe: 6) == nil)
        #expect(Lernsuche.Nachleseblatt(f, kanton: .bern, stufe: 6) == nil)
        for n in [0, 1, 2, 7] { #expect(Lernsuche.Nachleseblatt(f, kanton: .luzern, stufe: n) == nil) }
        var b = try #require(Lernsuche.Nachleseblatt(f, kanton: .luzern, stufe: 3))
        b.blättern(von: "ziel", vorwärts: true)
        #expect(b.jetzt.stimmen.count == 1 && b.jetzt.stimmen.first?.fach == .englisch)
        #expect(b.jetzt.stimmen.first?.text == s.impuls)
    }

    @Test func dieTonfolgeGehoertNurZumAuftrag() throws {
        let s = try #require(Lernstation.finden("MU.1.A.1.a"))
        var b = try #require(Lernsuche.Nachleseblatt(.init(s), kanton: .bern, stufe: 1))
        #expect(!b.mitMusik && b.klang() == nil)
        b.blättern(von: "ziel", vorwärts: true)
        #expect(b.mitMusik && b.jetzt.text.contains("C · E · Pause"))
        let motiv = try #require(s.motiv)
        let raster = try #require(Klangraster(motiv: motiv, versuch: 1))
        let gleich = b.klang() == raster.klang(.vorlage)
        #expect(gleich)
        b.blättern(von: "auftrag", vorwärts: true)
        #expect(b.klang() == nil)
    }
}
