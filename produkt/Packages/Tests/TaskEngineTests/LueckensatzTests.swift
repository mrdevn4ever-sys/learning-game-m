import Foundation
import Testing
@testable import TaskEngine

struct LueckensatzTests {
    private let code = "FS1E.1.A.1.a"

    private func probe() throws -> Lückenrunde {
        Lückenrunde(try #require(Lückensatz.finden(code)))
    }

    @Test func alleVierProfileMitGetrenntemDrittemBeispiel() throws {
        var alle = Set<String>(), gruppen = [String: Int]()
        let vorrat = Lernstation.wortschatz
        for s in vorrat {
            let l = try #require(Lückensatz.finden(s.code))
            let duo = try #require(Satzbau.finden(s.code))
            #expect(l.code == s.code)
            #expect(l.aufgabe.replacingOccurrences(of: "____", with: l.ausdruck) == l.beispiel)
            #expect(l.aufgabe.components(separatedBy: "____").count == 2)
            #expect(!l.tipp.isEmpty && !l.deutsch.isEmpty)
            #expect(Lernstation.schreibform(l.ausdruck).lowercased() == Lernstation.schreibform(s.wort ?? "").lowercased())
            #expect(Lückenrunde(l).sprache == s.fach)
            gruppen[String(s.code.prefix(4)), default: 0] += 1
            for text in [duo.erst.replacingOccurrences(of: "|", with: " "),
                         duo.dann.replacingOccurrences(of: "|", with: " "), l.beispiel] {
                alle.insert(Lernstation.schreibform(text).lowercased())
            }
        }
        #expect(alle.count == 744)
        #expect(gruppen == ["FS1E": 62, "FS1F": 62, "FS2E": 62, "FS2F": 62])
        #expect(Lückensatz.finden("MA.1.A.1.a") == nil)
    }

    @Test func ganzeSaetzeErkanntAberNurDasPassendeTeilstueckBestaetigt() throws {
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            var r = Lückenrunde(l)
            r.vergleichen(l.beispiel)
            #expect(r.ende == nil && r.hinweis?.contains("ganzen Beispielsatz") == true)
            r.ändern()
            #expect(r.hinweis == nil)
            r.vergleichen("  " + l.ausdruck.replacingOccurrences(of: "’", with: "'") + "\n")
            #expect(r.ende == .gleich && r.hinweis == nil)
        }
    }

    @Test func alleFremdenAntwortenMitEinemZusaetzlichenWortBleibenOffen() throws {
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            var r = Lückenrunde(l)
            for x in ["Privattext " + l.ausdruck, l.ausdruck + " Privattext", "Privattext"] {
                r.vergleichen(x)
                #expect(r.ende == nil && r.hinweis != nil)
                #expect(r.hinweis?.contains("Privattext") == false)
                r.ändern()
            }
        }
    }

    @Test func neuSchreibenInBeidenRichtungen() throws {
        for s in Lernstation.wortschatz {
            for art in Sprachjournal.Richtung.allCases {
                var r = Lückenrunde(s, richtung: art, abgleich: .aufgedeckt)
                #expect(r.auftrag == art.aufgabe(s))
                #expect(r.sprache == (art == .verstehen ? .deutsch : s.fach))
                r.vergleichen(art.erwartung(s))
                #expect(r.ende == .gleich)
            }
        }
    }

    @Test func alleSatzpaareErneutTippenOhneNeueSatzspur() throws {
        for s in Lernstation.wortschatz {
            let b = try #require(Satzbau.finden(s.code))
            for i in 1...2 {
                let vorlage = Satzrunde(b, nummer: i, vorher: nil)
                var p = Lückenrunde(vorlage, fach: s.fach)
                #expect(p.auftrag == vorlage.ziel)
                #expect(!p.möglich(String(repeating: "a", count: 241)))
                p.vergleichen("Andere Möglichkeit")
                #expect(p.ende == nil)
                p.vergleichen(vorlage.vorlage)
                #expect(p.ende == .gleich && p.lesetext == vorlage.vorlage)
                #expect(vorlage.ergebnis == nil)
            }
        }
    }

    @Test func nurZweiHilfenUndEigeneLoesungBleibtStehen() throws {
        var r = try probe()
        for _ in 0...4 { r.helfen() }
        #expect(r.hilfen == 2)
        #expect(r.starthilfe.contains("«T»"))
        r.vergleichen("touch")
        #expect(r.hinweis?.contains("Gross-") == true)
        r.vergleichen("Touch")
        #expect(r.ende == .gleich && r.hinweis == nil)
        let vor = r
        r.zeigen()
        r.vergleichen("open")
        r.ändern()
        r.helfen()
        #expect(r == vor)
    }

    @Test func nachschauenBleibtNachschauen() throws {
        var r = try probe()
        r.vergleichen("show")
        r.zeigen()
        r.vergleichen("Touch")
        r.helfen()
        #expect(r.ende == .nachgeschaut && r.hilfen == 0 && r.hinweis == nil)
    }

    @Test func leerUndZuLangVerbrauchenNichts() throws {
        var r = try probe()
        let alt = r
        for t in ["", " ", "???", "👋", String(repeating: "ü", count: 301), "\t\n"] {
            #expect(!r.möglich(t))
            r.vergleichen(t)
            #expect(r == alt)
        }
        #expect(r.möglich(String(repeating: "ü", count: 300)))
    }

    @Test func stelleNenntErstesAbweichendesZeichenOhneEingabe() {
        let f = Schreibstelle.hinweis
        #expect(f("beruhren", "berühren")?.contains("Wort 1, Zeichen 4") == true)
        #expect(f("une regle", "une règle")?.contains("Wort 2, Zeichen 2") == true)
        #expect(f("un ballon", "Un ballon")?.contains("Gross-") == true)
        #expect(f("je dis oui", "je oui dis")?.contains("Reihenfolge") == true)
        #expect(f("une", "une fleur")?.contains("weiter") == true)
        #expect(f("une fleur", "une")?.contains("früher") == true)
        #expect(f("wieso", "un mot")?.contains("Wörter") == true)
        #expect(f("begru\u{308}ssen", "begrüssen") == nil)
        #expect(f("J'ai    trouvé ?", "J’ai trouvé?") == nil)
        #expect(f("!!!", "Haus") == nil && f("Haus", "") == nil)
        #expect(f(String(repeating: "a", count: 1025), "xyz") == nil)
    }

    @Test func abweichungInDenBeidenKonkretenWortformen() throws {
        let s = try #require(Lernstation.finden(code))
        var wort = Lückenrunde(s, richtung: .verstehen, abgleich: .zeichen)
        #expect(wort.tipp.contains("Zeichen"))
        wort.vergleichen("beruhren")
        #expect(wort.hinweis?.contains("Zeichen 4") == true)
        wort.vergleichen("berühren")
        #expect(wort.ende == .gleich)
        var lücke = try probe()
        lücke.vergleichen("touch")
        #expect(lücke.ende == nil && lücke.hinweis?.contains("Zeichen 1") == true)
        lücke.vergleichen("Touch")
        #expect(lücke.ende == .gleich)
    }

    @Test func ergebnisNurAmNeuenIndexImRichtigenProfil() throws {
        let a = Sprachjournal.Inhalt.karte(code, .verstehen, .zeichen)
        var j = Sprachjournal()
        #expect(!j.bestätigt(a, an: 0, ort: .luzern, klasse: 6))
        let ok = j.eintragen(a, ort: .luzern, klasse: 6, nummer: 1, zeit: 100)
        try #require(ok)
        #expect(j.bestätigt(a, an: 0, ort: .luzern, klasse: 6))
        for i in [-1, 1, Int.max] { #expect(!j.bestätigt(a, an: i, ort: .luzern, klasse: 6)) }
        #expect(!j.bestätigt(a, an: 0, ort: .bern, klasse: 6))
        #expect(!j.bestätigt(a, an: 0, ort: .luzern, klasse: 3))
        #expect(!j.bestätigt(.karte(code, .schreiben, .zeichen), an: 0, ort: .luzern, klasse: 6))
        #expect(!j.bestätigt(.karte(code, .verstehen, .gleich), an: 0, ort: .luzern, klasse: 6))
        let nochmals = j.eintragen(a, ort: .luzern, klasse: 6, nummer: 2, zeit: 101)
        #expect(nochmals && j.bestätigt(a, an: 1, ort: .luzern, klasse: 6))
    }

    @Test func probierenOhneEinflussAufBerichtTerminUndNeustart() throws {
        let s = try #require(Lernstation.finden(code))
        var h = Lernreise()
        let p = h.anwenden(.profil(.luzern, 3), zeit: 100)
        let nachProfil = h
        let k = h.anwenden(.spracheV1(.luzern, 3, 1, .karte(code, .verstehen, .zeichen)), zeit: 101)
        try #require(p && k)
        let alt = h
        let privat = "EigenerProbeausdruck"
        var r = try probe()
        r.helfen()
        r.vergleichen(privat)
        r.vergleichen("Touch")
        #expect(r.ende == .gleich && h == alt)
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: basis) }
        let speicher = try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
        // Der Speicher erwartet pro Schreibvorgang genau eine neue Aktion.
        #expect(throws: Reisespeicher.Fehler.geändert) { try speicher.speichern(h, nach: Lernreise()) }
        try speicher.speichern(nachProfil, nach: Lernreise())
        try speicher.speichern(h, nach: nachProfil)
        let kopie = try speicher.laden()
        #expect(kopie == alt && kopie.sprache.einträge.count == 1)
        #expect(kopie.sprache.stand(s, .verstehen, jetzt: 86_501) == .fällig)
        #expect(kopie.sprache.stand(s, .schreiben, jetzt: 86_501) == .neu)
        #expect(!kopie.bericht().contains(privat))
        let daten = try JSONEncoder().encode(kopie.schritte)
        #expect(!String(decoding: daten, as: UTF8.self).contains(privat))
    }

    @Test func verneinungBeiAdverbApostrophArtikelUndKomma() {
        for (a, b) in [
            ("My cousin is never late for school.", "My cousin is late for school."),
            ("I never eat breakfast on the bus.", "I eat breakfast on the bus."),
            ("Il n’y a pas de sucre dans ce verre.", "Il y a de sucre dans ce verre."),
            ("Il n’y a pas de sucre dans ce verre.", "Il y a du sucre dans ce verre."),
            ("Je ne danse pas, mais je chante.", "Je danse, mais je chante."),
            ("Je sais jongler, mais je ne sais pas faire la roue.", "Je sais jongler, mais je sais faire la roue.")
        ] {
            #expect(Satzrunde.vergleichen(a, mit: b) == .verneinung)
            #expect(Satzrunde.vergleichen(b, mit: a) == .verneinung)
        }
    }

    @Test func schritteUndAndereAenderungenBleibenOffen() throws {
        let v = Satzrunde.vergleichen
        #expect(v("Le petit robot fait deux pas à gauche.", "Le petit robot fait deux à gauche.") == .länger)
        #expect(v("Je ne danse pas.", "Je chante.") == .offen)
        #expect(v("Il n’y a pas de sucre.", "Il y a du sel.") == .offen)
        #expect(v("I never sing.", "I never swim.") == .offen)
        let k = try #require(Satzbau.finden("FS1F.1.A.1.a"))
        var r = Satzrunde(k, nummer: 1, vorher: nil)
        r.wechseln()
        var teile = r.vorlage.split(separator: " ").map(String.init)
        teile.insert("not", at: 1)
        #expect(r.befund(teile.joined(separator: " ")) == .länger)
    }

    @Test func geaenderteDatenUndFalscheKartenGesperrt() {
        let daten = Lückensatz.texte
        for falsch in ["[]", daten.replacingOccurrences(of: "[Touch]", with: "[Look]"),
                       daten.replacingOccurrences(of: "[Touch]", with: "Touch"),
                       daten.replacingOccurrences(of: "[Touch]", with: "[[Touch]]"),
                       daten.replacingOccurrences(of: code, with: "FS1E.1.A.1.b"),
                       daten.replacingOccurrences(of: code, with: "MA.1.A.1.a")] {
            #expect(Lückensatz.lesen(falsch).isEmpty)
        }
    }

    @Test func satzbestaetigungNurFuerDenselbenVergleichUndDasRichtigePaar() throws {
        let s = try #require(Lernstation.finden(code))
        var j = Sprachjournal()
        var start = try #require(j.satzbeginn(s))
        for i in start.teile.indices { start.wählen(i) }
        let ersterWert = start.abschliessen("")
        let zug = try #require(ersterWert)
        #expect(!j.bestätigt(zug, an: 0, ort: .luzern, klasse: 3))
        let gespeichert = j.eintragen(zug, ort: .luzern, klasse: 3, nummer: 1, zeit: 100)
        try #require(gespeichert)
        #expect(j.bestätigt(zug, an: 0, ort: .luzern, klasse: 3))
        #expect(!j.bestätigt(zug, an: 0, ort: .bern, klasse: 3))
        #expect(!j.bestätigt(zug, an: 0, ort: .luzern, klasse: 6))
        #expect(!j.bestätigt(zug, an: 1, ort: .luzern, klasse: 3))
        var andere = Satzrunde(start.karte, nummer: 1, vorher: nil)
        let alternative = andere.abschliessen("", nachschauen: true)
        let aufgedeckt = try #require(alternative)
        #expect(!j.bestätigt(aufgedeckt, an: 0, ort: .luzern, klasse: 3))
        var folge = try #require(j.satzbeginn(s))
        let text = folge.vorlage
        let zweiterWert = folge.abschliessen(text)
        let zweiter = try #require(zweiterWert)
        #expect(!j.bestätigt(zweiter, an: 0, ort: .luzern, klasse: 3))
        let ok = j.eintragen(zweiter, ort: .luzern, klasse: 3, nummer: 2, zeit: 101)
        #expect(ok && j.bestätigt(zweiter, an: 1, ort: .luzern, klasse: 3))
    }
}
