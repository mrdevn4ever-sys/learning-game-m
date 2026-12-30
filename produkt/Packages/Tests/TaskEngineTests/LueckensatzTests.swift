import Foundation
import Testing
@testable import TaskEngine

struct LueckensatzTests {
    @Test func alleKartenthemenSindEindeutigUndLassenDenZweitenSatzOffen() throws {
        var gesehen = Set<String>()
        for s in Lernstation.wortschatz {
            let ort = try #require(s.kanton)
            let wort = try #require(s.wort)
            let sinn = try #require(s.sinn)
            let thema = s.kartenthema
            let neu = gesehen.insert(thema.lowercased()).inserted
            #expect(neu && !thema.isEmpty && thema != s.bereich && thema != s.titel)
            #expect(!thema.contains(s.code) && !thema.localizedStandardContains(wort))
            #expect(!thema.localizedStandardContains(sinn))
            var j = Sprachjournal()
            #expect(j.satztreffer(s, suche: thema, jetzt: 100))
            var runde = try #require(j.satzbeginn(s))
            let abgabe = runde.abschliessen("", nachschauen: true)
            let aktion = try #require(abgabe)
            let ok = j.eintragen(aktion, ort: ort, klasse: s.klasse, nummer: 1, zeit: 100)
            try #require(ok)
            for feld in [thema.uppercased(), s.bereich, s.code] {
                #expect(j.satztreffer(s, suche: feld, jetzt: 101))
            }
            #expect(!j.satztreffer(s, suche: wort, jetzt: 101))
            #expect(!j.satztreffer(s, suche: sinn, jetzt: 101))
        }
        #expect(gesehen.count == 248)
    }

    private func diktat() throws -> Satzdiktat {
        var r = try probe()
        r.zeigen()
        return try #require(Satzdiktat.nach(r))
    }

    @Test func beideSaetzeJederKarteVerdecktUndInGenauIhrenTeilen() throws {
        var anzahl = 0
        for s in Lernstation.wortschatz {
            let k = try #require(Satzbau.finden(s.code))
            for i in 1...2 {
                var r = Satzrunde(k, nummer: i, vorher: nil)
                #expect(Satzdiktat.nach(r) == nil)
                _ = r.abschliessen("", nachschauen: true)
                var d = try #require(Satzdiktat.nach(r))
                #expect(d.hörtext == r.vorlage && d.anzahl == r.teile.count && d.fach == s.fach)
                for (n, teil) in r.teile.enumerated() {
                    d.wählen(n)
                    #expect(d.hörtext == teil && d.lesetext == nil)
                }
                d.prüfen(r.vorlage)
                #expect(d.ende == .getroffen && d.lesetext == r.vorlage && d.teil == nil)
                anzahl += 1
            }
        }
        #expect(anzahl == 496)
    }

    @Test func jedeLueckeUndJedeZweiteFassungAlsGanzesUndInTeilen() throws {
        var anzahl = 0
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            var formen = [l.ausdruck]
            if let v = Lückenvariante.für(l) { formen.append(v.alternative) }
            for x in formen {
                let ziel = l.davor + x + l.danach
                var r = Lückenrunde(l)
                #expect(Satzdiktat.nach(r) == nil && r.auftragssprache == .deutsch)
                let rahmen = l.davor + (s.fach == .englisch ? "… blank …" : "… un blanc …") + l.danach
                #expect(r.hörlücke == rahmen)
                r.vergleichen(x)
                #expect(r.hörlücke == nil)
                var d = try #require(Satzdiktat.nach(r))
                #expect(d.hörtext == ziel && d.lesetext == nil && d.fach == s.fach)
                var teile = [String]()
                for i in 0..<d.anzahl {
                    d.wählen(i)
                    teile.append(d.hörtext)
                }
                #expect(Lernstation.schreibform(teile.joined(separator: " ")) == Lernstation.schreibform(ziel))
                d.prüfen(ziel)
                #expect(d.ende == .getroffen)
                anzahl += 1
            }
        }
        #expect(anzahl == 298)
    }

    @Test func sprachwahlVomAuftragGetrenntUndKeineWortkarteAlsDiktat() throws {
        for s in Lernstation.wortschatz {
            for art in Sprachjournal.Richtung.allCases {
                var r = Lückenrunde(s, richtung: art, abgleich: .gleich)
                #expect(r.auftragssprache == (art == .verstehen ? s.fach : .deutsch))
                r.zeigen()
                #expect(r.hörlücke == nil && Satzdiktat.nach(r) == nil)
            }
            let k = try #require(Satzbau.finden(s.code))
            var p = Lückenrunde(Satzrunde(k, nummer: 1, vorher: nil), fach: s.fach)
            p.zeigen()
            #expect(p.auftragssprache == .deutsch && Satzdiktat.nach(p) == nil)
        }
    }

    @Test func keineVertauschtenOderFreiErfundenenVorlesetexte() throws {
        let l = try #require(Lückensatz.finden(code))
        var r = Lückenrunde(Lückensatz(code: code, davor: l.davor, ausdruck: l.ausdruck,
                                     danach: " privat!", deutsch: l.deutsch, tipp: l.tipp))
        r.zeigen()
        #expect(Satzdiktat.nach(r) == nil)
        let k = try #require(Satzbau.finden(code))
        let fremd = Satzbau(code: k.code, erst: "Meine|private|Notiz.", deutsch: k.deutsch, tipp: k.tipp,
                            dann: k.dann, wechsel: k.wechsel, frage: k.frage)
        var p = Satzrunde(fremd, nummer: 1, vorher: nil)
        _ = p.abschliessen("", nachschauen: true)
        #expect(Satzdiktat.nach(p) == nil)
    }

    @Test func einTeilGelesenZaehltAuchNachVerdecken() throws {
        var d = try diktat()
        d.wählen(0)
        d.lesen()
        #expect(d.lesetext == "Touch" && d.gelesen)
        d.wählen(1)
        #expect(d.lesetext == nil && d.gelesen)
        d.wählen(nil)
        d.prüfen("Touch your nose.")
        #expect(d.hinweis?.contains("Satzzeichen") == true && d.ende == nil)
        d.ändern()
        #expect(d.lesetext == nil && d.hinweis == nil)
        d.prüfen("  Touch your   nose! ")
        #expect(d.ende == .mitLesen && d.rückmeldung?.contains("eingeblendet") == true)
    }

    @Test func falscheTeileLeereUndZuLangeTexteAendernNichts() throws {
        var d = try diktat()
        let vorher = d
        for i in [-1, d.anzahl, Int.max] { d.wählen(i) }
        for text in ["", "\n", "🙃", "?!", String(repeating: "a", count: 241),
                     "A" + String(repeating: "\u{0301}", count: 600)] {
            #expect(!d.möglich(text))
            d.prüfen(text)
        }
        #expect(d == vorher)
        #expect(d.möglich(String(repeating: "ü", count: 240)))
        #expect(Satzdiktat.eingabehinweis("") == nil)
        #expect(Satzdiktat.eingabehinweis("…")?.contains("Buchstaben") == true)
    }

    @Test func aufloesungEndgueltigOhneEigeneWoerterImZustand() throws {
        var d = try diktat()
        let privat = "EigenerGeheimerSatz"
        d.prüfen(privat)
        #expect(d.ende == nil && d.hinweis != nil && d.lesetext == nil)
        #expect(!String(reflecting: d).contains(privat))
        d.zeigen()
        #expect(d.ende == .aufgedeckt && d.lesetext == "Touch your nose!")
        let vorher = d
        d.lesen()
        d.wählen(0)
        d.ändern()
        d.prüfen("Touch your nose!")
        #expect(d == vorher)
    }

    @Test func diktatVergleichtDieGanzeVorlageUndNichtNurDenAbschnitt() throws {
        var d = try diktat()
        d.wählen(0)
        let abschnitt = d.hörtext
        d.prüfen(abschnitt)
        #expect(d.ende == nil && d.lesetext == nil && d.hinweis != nil)
        d.prüfen("Touch your nose!")
        #expect(d.ende == .getroffen && !d.gelesen)
        d.zeigen()
        #expect(d.ende == .getroffen)
    }

    @Test func grossKleinImTatsaechlichenSatzFuerAlleVierProfile() throws {
        var anders = [0, 0]
        let v = Satzrunde.Versuch(befund: .folge, gelegt: true, teileGesehen: true, hilfen: 0)
        for s in Lernstation.wortschatz {
            let k = try #require(Satzbau.finden(s.code))
            let wort = Lernstation.schreibform(try #require(s.wort))
            for i in 1...2 {
                let r = Satzrunde(k, nummer: i, vorher: v)
                let ausdruck = try #require(r.ausdruckImSatz)
                #expect(ausdruck.lowercased() == wort.lowercased())
                #expect(r.ersteHilfe.contains("«" + ausdruck + "»"))
                if wort != ausdruck { anders[i - 1] += 1 }
            }
        }
        #expect(anders == [58, 70])
    }

    @Test func zweiterFehlerBestimmtDenNeuenTipp() throws {
        let k = try #require(Satzbau.finden(code))
        let v = Satzrunde.Versuch(befund: .folge, gelegt: true, teileGesehen: true, hilfen: 0)
        var r = Satzrunde(k, nummer: 2, vorher: v)
        #expect(r.ersteHilfe.contains("Gruppen"))
        _ = r.abschliessen("Please touch the blue star")
        #expect(r.ergebnis?.befund == .ende)
        var p = Lückenrunde(r, fach: .englisch)
        #expect(p.tipp.contains("Satzzeichen"))
        p.vergleichen("Please touch blue the star.")
        #expect(p.hinweis?.contains("Reihenfolge") == true)
        p.vergleichen("Please touch the blue star.")
        #expect(p.ende == .gleich)
    }

    @Test func offeneZeileNenntNurBereichUndCode() throws {
        let s = try #require(Lernstation.finden(code))
        var j = Sprachjournal()
        #expect(j.satztreffer(s, suche: "touch", jetzt: 99))
        var r = try #require(j.satzbeginn(s))
        let zug = r.abschliessen("", nachschauen: true)
        let wert = try #require(zug)
        let ok = j.eintragen(wert, ort: .luzern, klasse: 3, nummer: 1, zeit: 100)
        try #require(ok)
        #expect(j.satzstand(s, jetzt: 101) == .offen)
        #expect(!j.satztreffer(s, suche: "touch", jetzt: 101))
        #expect(!j.satztreffer(s, suche: "berühren", jetzt: 101))
        for feld in ["", s.bereich, code] { #expect(j.satztreffer(s, suche: feld, jetzt: 101)) }
    }

    @Test func schreibfehlerZurNaechstenBelegtenLueckenform() throws {
        let l = try #require(Lückensatz.finden("FS1E.3.C.1.a"))
        var r = Lückenrunde(l)
        for x in ["Once more", "once mroe", "once mor"] {
            r.vergleichen(x)
            #expect(r.ende == nil && r.hinweis?.contains("zweiten möglichen Ausdruck") == true)
        }
        r.vergleichen("once more")
        #expect(r.ende == .anders)
    }

    @Test func einzelneZeichenUndApostrophGetrennt() {
        let f = Schreibstelle.hinweis
        #expect(f("touc", "touch")?.contains("noch ein Zeichen") == true)
        #expect(f("touchh", "touch")?.contains("Zeichen mehr") == true)
        #expect(f("tocuh", "touch")?.contains("Reihenfolge") == true)
        #expect(f("jai", "j’ai")?.contains("Apostroph") == true)
        #expect(f("egale", "égale")?.contains("kleinen Zeichen") == true)
    }

    @Test func hinweiseZurVerneinungBleibenSprachspezifisch() {
        let f = Schreibstelle.zumSatz
        #expect(f("I sing.", "I never sing.", .englisch)?.contains("never") == true)
        #expect(f("Il danse.", "Il ne danse pas.", .franzoesisch)?.contains("pas") == true)
        #expect(f("Il danse.", "Il danse.", .franzoesisch) == nil)
        #expect(f("Il danse.", "Il chante.", .franzoesisch)?.contains("Verneinung") == false)
    }

    @Test func nurBereitsVorgegebeneSatzzeichenBleibenDraussen() throws {
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            guard let zeichen = l.danach.first(where: { !$0.isWhitespace }), ".!?,:;".contains(zeichen) else { continue }
            var formen = [l.ausdruck]
            if let v = Lückenvariante.für(l) { formen.append(v.alternative) }
            for x in formen {
                var r = Lückenrunde(l)
                r.vergleichen(x + " " + String(zeichen))
                #expect(r.ende == nil && r.hinweis?.contains("schon hinter der Lücke") == true)
                r.vergleichen(x)
                #expect(r.ende != nil)
            }
        }
    }

    @Test func verneinungenInDenTatsaechlichenDiktaten() throws {
        for (code, lücke, gegenteil, merkmal) in [
            ("FS2E.2.B.1.b", "on the menu", "I can find soup on the menu.", "can’t"),
            ("FS1F.2.A.1.b", "ton billet", "Oublie ton billet pour le cirque !", "n’"),
            ("FS1F.2.A.1.b", "ton ticket", "Oublie ton ticket pour le cirque !", "n’"),
            ("FS2F.1.B.1.c", "plus de sucre", "Il reste du sucre dans le pot.", "plus")
        ] {
            var r = Lückenrunde(try #require(Lückensatz.finden(code)))
            r.vergleichen(lücke)
            var d = try #require(Satzdiktat.nach(r))
            let original = d.hörtext
            #expect(Satzrunde.vergleichen(original, mit: gegenteil) == .verneinung)
            d.prüfen(gegenteil)
            #expect(d.hinweis?.contains(merkmal) == true && d.ende == nil && d.lesetext == nil)
            d.prüfen(original)
            #expect(d.ende == .getroffen)
        }
    }

    @Test func plusUndCanOhneIsoliertenWechselBleibenOffen() {
        let v = Satzrunde.vergleichen
        #expect(v("Le tambour est plus grand que moi.", "Le tambour est grand que moi.") == .länger)
        #expect(v("I can’t find soup.", "I can find sugar.") == .offen)
        #expect(v("I cannot swim.", "I can swim.") == .verneinung)
        #expect(v("Il ne reste plus de sucre.", "Il reste du sel.") == .offen)
        #expect(v("I can find two cans.", "I can find two cans.") == .vorlage)
    }

    @Test func abstandVorPunktAendertNichtDieFolge() throws {
        let k = try #require(Satzbau.finden(code))
        var r = Satzrunde(k, nummer: 2, vorher: nil)
        let text = "Please touch the blue star ."
        #expect(r.befund(text) == .ende)
        _ = r.abschliessen("", nachschauen: true)
        var d = try #require(Satzdiktat.nach(r))
        d.prüfen(text)
        #expect(d.hinweis?.contains("direkt ans letzte Wort") == true)
        #expect(d.ende == nil)
    }

    @Test func bringWirdImDeutschenAuftragNichtVorgesagt() throws {
        let k = try #require(Satzbau.finden("FS2E.4.C.1.a"))
        let l = try #require(Lückensatz.finden(k.code))
        for text in [k.deutsch, k.wechsel, l.deutsch] {
            #expect(!text.lowercased().contains("bring"))
            #expect(text.hasPrefix("Nimm "))
        }
        var r = Lückenrunde(l)
        r.vergleichen("Bring")
        #expect(r.ende == .gleich)
    }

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

    @Test func nebenformenGeltenNurFuerIhrenSatzUndMachenKeinenErstversuch() throws {
        var anzahl = 0
        var formen = Set<String>()
        var andereZahl = 0, andererStart = 0, abweichend = 0
        func wortzahl(_ text: String) -> Int {
            text.split(whereSeparator: \.isWhitespace).filter { $0.contains(where: \.isLetter) }.count
        }
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            guard let v = Lückenvariante.für(l) else { continue }
            anzahl += 1
            var r = Lückenrunde(l)
            #expect(r.variante == nil && r.weitererSatz == nil)
            let zahl = wortzahl(l.ausdruck) != wortzahl(v.alternative)
            let start = l.ausdruck.first != v.alternative.first
            if zahl { andereZahl += 1 }
            if start { andererStart += 1 }
            if zahl || start { abweichend += 1 }
            r.helfen()
            #expect(r.tipp.hasPrefix("Tipp zur Wortkarte") && r.tipp.contains("andere Form"))
            r.helfen()
            #expect(r.starthilfe.hasPrefix("Für den Ausdruck auf der Karte"))
            #expect(r.hilfen == 2 && r.ende == nil && r.variante == nil)
            if s.code == "FS1E.2.A.1.c" {
                #expect(v.vergleich.contains("Mantel") && !v.vergleich.contains("Jacke"))
            }
            r.vergleichen(v.alternative.replacingOccurrences(of: "’", with: "'"))
            #expect(r.ende == .anders && r.variante == v && r.hinweis == nil)
            let ganz = try #require(r.weitererSatz)
            #expect(ganz == l.davor + v.alternative + l.danach)
            #expect(ganz != l.beispiel && !v.vergleich.isEmpty)
            formen.insert(ganz)
            let vor = r
            r.zeigen()
            r.vergleichen(l.ausdruck)
            #expect(r == vor)
            var wort = Lückenrunde(s, richtung: .schreiben, abgleich: .aufgedeckt)
            wort.vergleichen(v.alternative)
            #expect(wort.ende == nil && wort.variante == nil)
        }
        #expect(anzahl == 50 && formen.count == 50)
        #expect(andereZahl == 28 && andererStart == 21 && abweichend == 37)
    }

    @Test func alleFuenfzigVariantenGegenJedeFremdeLuecke() throws {
        let werte = Lernstation.wortschatz.compactMap { Lückensatz.finden($0.code) }
        let varianten = werte.compactMap { Lückenvariante.für($0) }
        var geprüft = 0, fremd = 0
        for v in varianten {
            for l in werte where v.code != l.code {
                var r = Lückenrunde(l)
                r.vergleichen(v.alternative)
                if r.ende == .anders || r.variante != nil { fremd += 1 }
                if r.ende == .gleich && Lernstation.schreibform(v.alternative) != Lernstation.schreibform(l.ausdruck) {
                    Issue.record("Fremde Bestätigung in \(l.code)")
                }
                geprüft += 1
            }
        }
        #expect(geprüft == 12_350 && fremd == 0)
    }

    @Test func zusaetzeVerneinungUndVollsatzErhaltenKeineBestaetigung() throws {
        var geprüft = 0
        for s in Lernstation.wortschatz {
            let l = try #require(Lückensatz.finden(s.code))
            guard let v = Lückenvariante.für(l) else { continue }
            var r = Lückenrunde(l)
            for fremd in [v.alternative + " Privatwort", "not " + v.alternative,
                          "ne " + v.alternative + " pas", l.davor + v.alternative + l.danach] {
                r.vergleichen(fremd)
                #expect(r.ende == nil && r.variante == nil && r.hinweis != nil)
                geprüft += 1
            }
            #expect(r.hinweis?.contains("ganzen Beispielsatz") == true)
            r.zeigen()
            #expect(r.ende == .nachgeschaut && r.weitererSatz == nil)
        }
        #expect(geprüft == 200)
    }

    @Test func manipulierterKontextOderGleicherAusdruckBleibtGesperrt() {
        let roh = Lückenvariante.daten
        for falsch in [roh.replacingOccurrences(of: "[by mistake]", with: "[by accident]"),
                       roh.replacingOccurrences(of: "by accident", with: "by mistake"),
                       roh.replacingOccurrences(of: "by accident", with: ""),
                       roh.replacingOccurrences(of: "FS1E.2.A.1.c", with: "ausserhalb"), "[]"] {
            #expect(falsch != roh && Lückenvariante.lesen(falsch).isEmpty)
        }
    }

    @Test func offeneAntwortenAusDreiGetrenntenDurchgaengenVorDerErweiterung() throws {
        // Bei der Erhebung waren nur Lücke, Übersetzung und Hinweis sichtbar.
        // Die Daten sind jetzt bekannt. Dies ist eine Regression, kein neuer Blindtest.
        let antworten: [String: String] = [
            "FS1E.1.A.1.a": "Touch",
            "FS1E.1.A.1.b": "pick up",
            "FS1E.1.A.1.c": "instead",
            "FS1E.1.A.2.a": "a warm bed",
            "FS1E.1.B.1.a": "wings",
            "FS1E.1.B.1.b": "guitar",
            "FS1E.1.B.1.c": "after lunch",
            "FS1E.1.C.1.a": "three balls",
            "FS1E.2.A.1.a": "Friday",
            "FS1E.2.A.1.b": "grapes",
            "FS1E.2.A.1.c": "by mistake",
            "FS1E.2.A.2.a": "hat",
            "FS1E.2.A.2.b": "on board",
            "FS1E.2.B.1.a": "red tent",
            "FS1E.2.B.1.b": "The little robot",
            "FS1E.2.B.1.c": "tracks",
            "FS1E.2.C.1.a": "at the door",
            "FS1E.3.A.1.a": "apple juice",
            "FS1E.3.A.1.b": "cap",
            "FS1E.3.A.1.c": "I’m looking for",
            "FS1E.3.B.1.a": "a ruler",
            "FS1E.3.B.1.b": "eggs",
            "FS1E.3.B.1.c": "a long tail",
            "FS1E.3.B.2.a": "snails",
            "FS1E.3.B.2.b": "Thunder rumbles",
            "FS1E.3.C.1.a": "again",
            "FS1E.3.C.1.b": "next to",
            "FS1E.3.C.1.c": "I mean",
            "FS1E.3.D.1.a": "art class",
            "FS1E.4.A.1.a": "a bag",
            "FS1E.4.A.1.b": "two compartments",
            "FS1E.4.A.2.a": "down",
            "FS1E.4.B.1.a": "I see",
            "FS1E.4.B.1.b": "tree house",
            "FS1E.4.C.1.a": "What do we need",
            "FS1E.5.A.1.a": "Please come in",
            "FS1E.5.A.2.a": "Good evening",
            "FS1E.5.B.1.a": "my turn",
            "FS1E.5.B.1.b": "Would you like",
            "FS1E.5.B.2.a": "a pair of gloves",
            "FS1E.5.B.2.b": "pick the beans",
            "FS1E.5.C.1.a": "Sit down",
            "FS1E.5.C.1.b": "is carrying",
            "FS1E.5.C.2.a": "thin",
            "FS1E.5.C.2.b": "You found it",
            "FS1E.5.C.2.c": "bright light",
            "FS1E.5.D.1.a": "one star",
            "FS1E.5.D.1.b": "by the door",
            "FS1E.5.D.2.a": "three stars",
            "FS1E.5.E.1.a": "yellow socks",
            "FS1E.5.E.1.b": "blanket",
            "FS1E.5.E.2.a": "Sometimes",
            "FS1E.5.E.2.b": "on Tuesday",
            "FS1E.5.F.1.a": "I can name four animals",
            "FS1E.5.F.1.b": "How far is it",
            "FS1E.6.A.1.a": "two towers",
            "FS1E.6.A.1.b": "in a circle",
            "FS1E.6.A.1.c": "never",
            "FS1E.6.B.1.a": "a silent wave",
            "FS1E.6.C.1.a": "paper stars",
            "FS1E.6.C.1.b": "draw with chalk",
            "FS1E.6.C.1.c": "together",
            "FS2F.1.A.1.a": "un lion",
            "FS2F.1.A.1.b": "une étoile",
            "FS2F.1.A.1.c": "devant la fontaine",
            "FS2F.1.A.2.a": "Il pleut",
            "FS2F.1.B.1.a": "Je répète",
            "FS2F.1.B.1.b": "du judo",
            "FS2F.1.B.1.c": "plus de sucre",
            "FS2F.1.C.1.a": "cette semaine",
            "FS2F.2.A.1.a": "la place du village",
            "FS2F.2.A.1.b": "un carnet",
            "FS2F.2.A.1.c": "une petite tache noire",
            "FS2F.2.A.2.a": "une feuille",
            "FS2F.2.A.2.b": "mon verre d’eau",
            "FS2F.2.B.1.a": "un tour de magie",
            "FS2F.2.B.1.b": "une banque",
            "FS2F.2.B.1.c": "le panier est vide",
            "FS2F.2.C.1.a": "parler doucement",
            "FS2F.3.A.1.a": "s’il vous plaît",
            "FS2F.3.A.1.b": "Et toi ?",
            "FS2F.3.A.1.c": "tout au fond",
            "FS2F.3.B.1.a": "une fourchette",
            "FS2F.3.B.1.b": "Je préfère le pantalon blanc",
            "FS2F.3.B.1.c": "Suis le chemin",
            "FS2F.3.B.2.a": "une horloge",
            "FS2F.3.B.2.b": "troisième étage",
            "FS2F.3.C.1.a": "deux pommes",
            "FS2F.3.C.1.b": "les ciseaux",
            "FS2F.3.C.1.c": "notre émission",
            "FS2F.3.D.1.a": "la salle de classe",
            "FS2F.4.A.1.a": "un zèbre",
            "FS2F.4.A.1.b": "Tu viens ?",
            "FS2F.4.A.2.a": "Le tambour",
            "FS2F.4.B.1.a": "Le canard",
            "FS2F.4.B.1.b": "D’abord",
            "FS2F.4.C.1.a": "Le hérisson",
            "FS2F.5.A.1.a": "À midi",
            "FS2F.5.A.2.a": "un violon",
            "FS2F.5.B.1.a": "un crayon",
            "FS2F.5.B.1.b": "bonne idée",
            "FS2F.5.B.2.a": "sous la boîte",
            "FS2F.5.B.2.b": "Je mélange",
            "FS2F.5.C.1.a": "une souris",
            "FS2F.5.C.1.b": "Restez ici",
            "FS2F.5.C.2.a": "Le jardin",
            "FS2F.5.C.2.b": "C’est toi ?",
            "FS2F.5.C.2.c": "Le bateau",
            "FS2F.5.D.1.a": "Où",
            "FS2F.5.D.1.b": "Combien de cartes",
            "FS2F.5.D.2.a": "Je ne danse pas",
            "FS2F.5.E.1.a": "Ma tante",
            "FS2F.5.E.1.b": "Qui est là",
            "FS2F.5.E.2.a": "un glaçon",
            "FS2F.5.E.2.b": "Le jeudi",
            "FS2F.5.F.1.a": "un vélo",
            "FS2F.5.F.1.b": "Un dragon",
            "FS2F.6.A.1.a": "je prends le métro",
            "FS2F.6.A.1.b": "Chaque enfant",
            "FS2F.6.A.1.c": "sans jardin",
            "FS2F.6.B.1.a": "à gauche",
            "FS2F.6.C.1.a": "dans des paniers",
            "FS2F.6.C.1.b": "deux livres",
            "FS2F.6.C.1.c": "À la cantine",
            "FS1F.1.A.1.a": "un balai",
            "FS1F.1.A.1.b": "le jardin",
            "FS1F.1.A.1.c": "devant la caisse",
            "FS1F.1.A.2.a": "Une étoile",
            "FS1F.1.B.1.a": "encore à gauche",
            "FS1F.1.B.1.b": "Le kangourou",
            "FS1F.1.B.1.c": "dans la vallée",
            "FS1F.1.C.1.a": "une règle",
            "FS1F.2.A.1.a": "mercredi",
            "FS1F.2.A.1.b": "ton billet",
            "FS1F.2.A.1.c": "derrière le canapé",
            "FS1F.2.A.2.a": "dans la fontaine",
            "FS1F.2.A.2.b": "deux longues oreilles",
            "FS1F.2.B.1.a": "devant la maison",
            "FS1F.2.B.1.b": "salade du soleil",
            "FS1F.2.B.1.c": "vos manteaux",
            "FS1F.2.C.1.a": "entrée gratuite",
            "FS1F.3.A.1.a": "une banane",
            "FS1F.3.A.1.b": "le jeu",
            "FS1F.3.A.1.c": "c’est trop cher",
            "FS1F.3.B.1.a": "Voici",
            "FS1F.3.B.1.b": "Je préfère",
            "FS1F.3.B.1.c": "Je sais jongler",
            "FS1F.3.B.2.a": "papa prépare du pop-corn",
            "FS1F.3.B.2.b": "dans le tiroir",
            "FS1F.3.C.1.a": "comment ça s’appelle ?",
            "FS1F.3.C.1.b": "deux billets",
            "FS1F.3.C.1.c": "un jus de poire",
            "FS1F.3.D.1.a": "L’entrée coûte",
            "FS1F.4.A.1.a": "une poire",
            "FS1F.4.A.1.b": "j’ai trouvé",
            "FS1F.4.A.2.a": "Une fleur",
            "FS1F.4.B.1.a": "une plume",
            "FS1F.4.B.1.b": "On commence",
            "FS1F.4.C.1.a": "bonnet bleu",
            "FS1F.5.A.1.a": "Lance le dé",
            "FS1F.5.A.2.a": "une voiture rouge",
            "FS1F.5.B.1.a": "Je voudrais",
            "FS1F.5.B.1.b": "une gourde",
            "FS1F.5.B.2.a": "un citron",
            "FS1F.5.B.2.b": "une noisette",
            "FS1F.5.C.1.a": "Merci beaucoup",
            "FS1F.5.C.1.b": "les oiseaux",
            "FS1F.5.C.2.a": "trois chats noirs",
            "FS1F.5.C.2.b": "avec nous",
            "FS1F.5.C.2.c": "Une poule rouge",
            "FS1F.5.D.1.a": "Le chapeau",
            "FS1F.5.D.1.b": "dans la salle de musique",
            "FS1F.5.D.2.a": "les verres",
            "FS1F.5.E.1.a": "du thé",
            "FS1F.5.E.1.b": "Tu viens aussi",
            "FS1F.5.E.2.a": "en été",
            "FS1F.5.E.2.b": "l’île",
            "FS1F.5.F.1.a": "Bonne nuit",
            "FS1F.5.F.1.b": "Combien ça coûte",
            "FS1F.6.A.1.a": "au bord du lac",
            "FS1F.6.A.1.b": "une grande affiche",
            "FS1F.6.A.1.c": "il préfère le vélo",
            "FS1F.6.B.1.a": "on joue avec les mots",
            "FS1F.6.C.1.a": "nous échangeons les jouets",
            "FS1F.6.C.1.b": "avec mon oncle",
            "FS1F.6.C.1.c": "on dessine dehors",
            "FS2E.1.A.1.a": "Do you like",
            "FS2E.1.A.1.b": "is missing",
            "FS2E.1.A.1.c": "the stage",
            "FS2E.1.A.2.a": "small light",
            "FS2E.1.B.1.a": "goes home",
            "FS2E.1.B.1.b": "rocket",
            "FS2E.1.B.1.c": "a noise",
            "FS2E.1.C.1.a": "a bottle of water",
            "FS2E.2.A.1.a": "the blue line",
            "FS2E.2.A.1.b": "included",
            "FS2E.2.A.1.c": "pushes it back",
            "FS2E.2.A.2.a": "Who’s there",
            "FS2E.2.A.2.b": "between my toes",
            "FS2E.2.B.1.a": "on the farm",
            "FS2E.2.B.1.b": "on the menu",
            "FS2E.2.B.1.c": "wins",
            "FS2E.2.C.1.a": "at the swimming pool",
            "FS2E.3.A.1.a": "See you soon",
            "FS2E.3.A.1.b": "Is it my turn?",
            "FS2E.3.A.1.c": "write the title",
            "FS2E.3.B.1.a": "my pencil case",
            "FS2E.3.B.1.b": "trainers",
            "FS2E.3.B.1.c": "a smile",
            "FS2E.3.B.2.a": "Can you hear me",
            "FS2E.3.B.2.b": "You did it",
            "FS2E.3.C.1.a": "more slowly",
            "FS2E.3.C.1.b": "Which",
            "FS2E.3.C.1.c": "something to draw with",
            "FS2E.3.D.1.a": "When do we play",
            "FS2E.4.A.1.a": "a hill",
            "FS2E.4.A.1.b": "a chest",
            "FS2E.4.A.2.a": "the moon",
            "FS2E.4.B.1.a": "I wish for",
            "FS2E.4.B.1.b": "We sell",
            "FS2E.4.C.1.a": "Bring",
            "FS2E.5.A.1.a": "The film",
            "FS2E.5.A.2.a": "school bag",
            "FS2E.5.B.1.a": "Thank you",
            "FS2E.5.B.1.b": "How about a game of cards",
            "FS2E.5.B.2.a": "snow",
            "FS2E.5.B.2.b": "An owl",
            "FS2E.5.C.1.a": "a ruler",
            "FS2E.5.C.1.b": "a blue bike",
            "FS2E.5.C.2.a": "west",
            "FS2E.5.C.2.b": "Get in",
            "FS2E.5.C.2.c": "green",
            "FS2E.5.D.1.a": "ready",
            "FS2E.5.D.1.b": "They clap",
            "FS2E.5.D.2.a": "The horse",
            "FS2E.5.E.1.a": "climbing frame",
            "FS2E.5.E.1.b": "is ready",
            "FS2E.5.E.2.a": "When",
            "FS2E.5.E.2.b": "We’re ready",
            "FS2E.5.F.1.a": "Clap your hands",
            "FS2E.5.F.1.b": "How much",
            "FS2E.6.A.1.a": "flows through",
            "FS2E.6.A.1.b": "we bow",
            "FS2E.6.A.1.c": "I love swimming",
            "FS2E.6.B.1.a": "We sing",
            "FS2E.6.C.1.a": "we swap books",
            "FS2E.6.C.1.b": "I put on slippers",
            "FS2E.6.C.1.c": "at break",
        ]
        var gleich = 0, anders = 0
        for (code, text) in antworten {
            let l = try #require(Lückensatz.finden(code))
            var r = Lückenrunde(l)
            r.vergleichen(text)
            if r.ende == .gleich { gleich += 1 }
            if r.ende == .anders { anders += 1 }
            #expect(r.ende != nil, "Offener Vergleich bei \(code)")
        }
        #expect(antworten.count == 248 && gleich == 237 && anders == 11)
    }
}
