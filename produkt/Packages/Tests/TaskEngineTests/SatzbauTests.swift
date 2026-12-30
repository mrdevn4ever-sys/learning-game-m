import Foundation
import Testing
@testable import TaskEngine

struct SatzbauTests {
    private let code = "FS1E.1.A.1.a"

    private func karte() throws -> Lernstation {
        try #require(Lernstation.finden(code))
    }

    private func beginn() throws -> Satzrunde {
        let s = try karte()
        return try #require(Sprachjournal().satzbeginn(s))
    }

    private func abschliessen(_ r: inout Satzrunde, _ text: String = "",
                               zeigen: Bool = false) throws -> Sprachjournal.Inhalt {
        let a = r.abschliessen(text, nachschauen: zeigen)
        return try #require(a)
    }

    private func paar(_ h: inout Lernreise, _ s: Lernstation, zeit: Int64,
                      hilfe: Bool = false, zeigen: Bool = false, teile: Bool = false) throws {
        let ort = try #require(s.kanton)
        var r = try #require(h.sprache.satzbeginn(s))
        if hilfe { r.helfen() }
        for i in r.teile.indices { r.wählen(i) }
        let a = try abschliessen(&r, zeigen: zeigen)
        let nr = h.sprache.einträge.count + 1
        let ok = h.anwenden(.spracheV1(ort, s.klasse, nr, a), zeit: zeit)
        try #require(ok)
        var z = try #require(h.sprache.satzbeginn(s))
        if teile { z.wechseln(); z.wechseln() }
        let lösung = z.vorlage
        let b = try abschliessen(&z, lösung)
        let fertig = h.anwenden(.spracheV1(ort, s.klasse, nr + 1, b), zeit: zeit + 5)
        try #require(fertig)
    }

    @Test func alleKartenInBeidenSprachenUndVierProfilen() throws {
        let karten = Lernstation.wortschatz
        try #require(karten.count == 248)
        var sätze = Set<String>()
        for s in karten {
            let ort = try #require(s.kanton)
            var h = Lernreise()
            let bereit = h.anwenden(.profil(ort, s.klasse), zeit: 100)
            try #require(bereit)
            let b = try #require(Satzbau.finden(s.code))
            #expect(b.deutsch != b.wechsel)
            for zweite in [false, true] {
                let t = b.teile(zweiter: zweite)
                #expect((3...7).contains(t.count) && Set(t).count == t.count)
                let satz = t.joined(separator: " ")
                #expect(Satzrunde.vergleichen(satz, mit: satz) == .vorlage)
                sätze.insert(satz)
            }
            try paar(&h, s, zeit: 101)
            #expect(h.sprache.satzstand(s, jetzt: 110) == .warten(259_306))
            #expect(h.sprache.satzstand(s, jetzt: 259_306) == .fällig)
            #expect(h.sprache.stand(s, .verstehen, jetzt: 259_306) == .neu)
            #expect(h.sprache.stand(s, .schreiben, jetzt: 259_306) == .neu)
            #expect(h.stationen.stand(ort, s.code, jetzt: 259_306) == .neu)
            #expect(h.verlauf.isEmpty)
        }
        #expect(sätze.count == 496)
        #expect(Satzbau.finden("D.4.A.1.e") == nil)
    }

    @Test func jedeAuslageIstVollstaendigUndVerdecktDieReihenfolge() throws {
        for s in Lernstation.wortschatz {
            let b = try #require(Satzbau.finden(s.code))
            for nr in 1...12 {
                let r = Satzrunde(b, nummer: nr, vorher: nil)
                let ordnung = Array(r.teile.indices)
                #expect(r.auslage.sorted() == ordnung)
                #expect(r.auslage != ordnung)
                #expect(r.legen != r.zweiter)
            }
        }
    }

    @Test func falscherIndexDoppelteWahlRuecknahmeUndUnvollstaendigerSatz() throws {
        var r = try beginn()
        r.zurück()
        r.wählen(-1)
        r.wählen(Int.max)
        r.wählen(0)
        r.wählen(0)
        #expect(r.reihe == [0])
        let leer = r.abschliessen("Ein Freitext gilt beim Legen nicht.")
        #expect(leer == nil)
        r.zurück()
        for i in r.teile.indices.reversed() { r.wählen(i) }
        #expect(r.befund("") == .folge)
        let a = try abschliessen(&r)
        guard case .satzV1(_, 1, let v) = a else { Issue.record("Erster Vergleich fehlt"); return }
        #expect(v.gelegt && v.teileGesehen && v.befund == .folge)
        let alt = r
        r.helfen()
        r.wechseln()
        r.zurück()
        let erneut = r.abschliessen("", nachschauen: true)
        #expect(erneut == nil && r == alt)
    }

    @Test func sprachzeichenAkzenteGrossschreibungUndSatzende() {
        let v = Satzrunde.vergleichen
        #expect(v("  J'ai \n trouvé !", "J’ai trouvé!") == .vorlage)
        #expect(v("J’ai trouve\u{301} !", "J’ai trouvé !") == .vorlage)
        #expect(v("J'ai trouve !", "J’ai trouvé !") == .zeichen)
        #expect(v("j’ai trouvé !", "J’ai trouvé !") == .gross)
        #expect(v("Is it my turn.", "Is it my turn?") == .ende)
        #expect(v("Tu viens", "Tu viens ?") == .ende)
        #expect(v("ou", "où") == .zeichen)
        #expect(v("ou", "où") != .vorlage)
    }

    @Test func mehrdeutigeSaetzeBleibenOffenUndVerneinungIstNieEinTreffer() {
        let v = Satzrunde.vergleichen
        #expect(v("She likes milk.", "She likes milk.") == .vorlage)
        #expect(v("I do not sing.", "I do sing.") == .verneinung)
        #expect(v("I do sing.", "I do not sing.") == .verneinung)
        #expect(v("Je ne chante pas.", "Je chante.") == .verneinung)
        #expect(v("Il marche.", "Il ne marche pas.") == .verneinung)
        #expect(v("I sing.", "I can sing.") == .kürzer)
        #expect(v("I sing sing.", "I sing.") == .länger)
        #expect(v("I can hardly see.", "I hardly can see.") == .folge)
        #expect(v("I like to swim.", "I like swimming.") == .offen)
        #expect(v("Le chat mange.", "Le chien mange.") == .offen)
        #expect(v("!??", "Un chat.") == nil)
        #expect(v("  ", "I sing.") == nil)
        #expect(v(String(repeating: "a", count: 241), "I sing.") == nil)
        #expect(v("a" + String(repeating: "\u{301}", count: 600), "a") == nil)
    }

    @Test func verneinungMitDoInBeidenRichtungen() {
        let v = Satzrunde.vergleichen
        for (positiv, negativ) in [
            ("I need a ruler.", "I don’t need a ruler."),
            ("We swim on Friday.", "We do not swim on Friday."),
            ("They clap when the music stops.", "They don't clap when the music stops."),
            ("You pick up my pencil.", "You do not pick up my pencil.")
        ] {
            #expect(v(negativ, positiv) == .verneinung)
            #expect(v(positiv, negativ) == .verneinung)
        }
    }

    @Test func englischeSatzkartenAusBeidenKantonenMitUndOhneDo() throws {
        var erkannt = [String: Int]()
        for s in Lernstation.wortschatz where s.fach == .englisch {
            let b = try #require(Satzbau.finden(s.code))
            for zweiter in [false, true] {
                let text = b.teile(zweiter: zweiter).joined(separator: " ")
                let worte = text.components(separatedBy: " ")
                guard worte.count >= 2, ["I", "We", "You", "They"].contains(worte[0]) else { continue }
                // Gegenproben aus dem Kartensatz mit Vergangenheit, Modalverb,
                // «to be» oder bereits verneinter Aussage.
                let passt = !["opened", "found", "did", "can", "am", "never"].contains(worte[1])
                for zusatz in ["do not", "don’t"] {
                    var anders = worte
                    anders.insert(zusatz, at: 1)
                    let befund = Satzrunde.prüfen(anders.joined(separator: " "), mit: text, fach: s.fach)
                    #expect((befund == .verneinung) == passt)
                    #expect(befund != nil && befund != .vorlage)
                    if zusatz == "do not" && befund == .verneinung {
                        erkannt[String(s.code.prefix(4)), default: 0] += 1
                    }
                }
            }
        }
        #expect(erkannt == ["FS1E": 16, "FS2E": 14])
    }

    @Test func keineIsolierteVerneinungBeiWeiterenAbweichungen() {
        let v = Satzrunde.vergleichen
        #expect(v("We don’t need a ruler.", "I need a ruler.") == .offen)
        #expect(v("I do not need a pencil.", "I need a ruler.") == .offen)
        #expect(v("I don’t not need a ruler.", "I need a ruler.") == .offen)
        #expect(v("I don’t found a pair of gloves.", "I found a pair of gloves.") == .länger)
        #expect(v("I don’t can sing.", "I can sing.") == .länger)
        #expect(Satzrunde.prüfen("I don’t need a ruler.", mit: "I need a ruler.", fach: .franzoesisch) == .länger)
    }

    @Test func verneinungLenktHilfeUndKurzeWiederholungAuchOhneGeoeffneteTipps() throws {
        for (code, nummer, eingabe) in [
            ("FS1E.3.B.1.a", 1, "I don’t need a ruler."),
            ("FS1E.5.C.2.a", 2, "We do not need a thin brush.")
        ] {
            let s = try #require(Lernstation.finden(code))
            let ort = try #require(s.kanton)
            var h = Lernreise()
            let bereit = h.anwenden(.profil(ort, s.klasse), zeit: 100)
            try #require(bereit)
            for nr in 1...2 {
                var r = try #require(h.sprache.satzbeginn(s))
                if nr == 2 && nummer == 1 { #expect(r.ersteHilfe.contains("Verneinung")) }
                if nr == nummer && r.legen { r.wechseln() }
                if r.legen { for i in r.teile.indices { r.wählen(i) } }
                let text = nr == nummer ? eingabe : r.vorlage
                let inhalt = try abschliessen(&r, text)
                let versuch = try #require(r.ergebnis)
                #expect(versuch.befund == (nr == nummer ? .verneinung : .vorlage))
                #expect(versuch.hilfen == 0 && versuch.teileGesehen == (nr == 1))
                if nr == nummer { #expect(r.hinweisZurWiederholung.contains("n’t")) }
                let ok = h.anwenden(.spracheV1(ort, s.klasse, nr, inhalt), zeit: 100 + Int64(nr))
                try #require(ok)
            }
            let termin = try #require(h.sprache.satztermin(s, jetzt: 102))
            #expect(termin.bald && termin.ab == 86_502)
            #expect(h.sprache.satzstand(s, jetzt: 86_501) == .nochmals)
            #expect(h.sprache.satzstand(s, jetzt: 86_502) == .fällig)
        }
    }

    @Test func englischeKurzformenAufDenKartenBeiderProfile() throws {
        let formen = ["is": "isn’t", "are": "aren’t", "Is": "Isn’t", "Are": "Aren’t",
                      "Will": "Won’t", "Would": "Wouldn’t"]
        var anzahl = [String: Int]()
        for s in Lernstation.wortschatz where s.fach == .englisch {
            let karte = try #require(Satzbau.finden(s.code))
            for zweite in [false, true] {
                let text = karte.teile(zweiter: zweite).joined(separator: " ")
                let wörter = text.components(separatedBy: " ")
                guard !wörter.contains("never") else { continue }
                for i in wörter.indices {
                    guard let kurz = formen[wörter[i]] else { continue }
                    var anders = wörter
                    anders[i] = kurz
                    let eingabe = anders.joined(separator: " ")
                    #expect(Satzrunde.prüfen(eingabe, mit: text, fach: s.fach) == .verneinung)
                    #expect(Satzrunde.vergleichen(text, mit: eingabe) == .verneinung)
                    #expect(Satzrunde.prüfen(eingabe, mit: text, fach: .franzoesisch) == .offen)
                    anzahl[String(s.code.prefix(4)), default: 0] += 1
                }
            }
        }
        #expect(anzahl == ["FS1E": 28, "FS2E": 23])
    }

    @Test func franzoesischeVerneinungMitJeUndArtikelwechsel() throws {
        for (code, zweite, eingabe) in [
            ("FS1F.2.A.1.c", false, "Derrière le canapé, je n’ai pas retrouvé la télécommande."),
            ("FS1F.4.A.1.b", false, "Je n'ai pas trouvé de clé sous le banc."),
            ("FS1F.4.A.1.b", true, "Ce matin, je n’ai pas trouvé de pièce dans ma poche."),
            ("FS2F.2.A.1.b", true, "Je n’achète pas de carnet pour mes dessins."),
            ("FS2F.3.A.1.b", false, "Je n’aime pas la neige. Et toi ?"),
            ("FS2F.3.A.1.b", true, "Je n’y vais pas à pied. Et toi ?"),
            ("FS2F.5.A.2.a", false, "Mon cousin a un piano et moi, je n’ai pas de violon."),
            ("FS2F.5.E.1.b", true, "Je n’entends pas de bruit. Qui est là ?")
        ] {
            let karte = try #require(Satzbau.finden(code))
            let text = karte.teile(zweiter: zweite).joined(separator: " ")
            #expect(Satzrunde.prüfen(eingabe, mit: text, fach: .franzoesisch) == .verneinung)
            #expect(Satzrunde.vergleichen(text, mit: eingabe) == .verneinung)
            #expect(Satzrunde.prüfen(eingabe, mit: text, fach: .englisch) == .offen)
        }
    }

    @Test func weitererUnterschiedUndDoppelteVerneinungBleibenOffen() {
        for (eingabe, text) in [
            ("My hat isn't too big.", "My cap is too big."),
            ("My cap isn’t too big?", "My cap is too big."),
            ("My cousin isn’t never late for school.", "My cousin is never late for school."),
            ("Aren’t you ready?", "Is he ready?"),
            ("Won’t you help me?", "Would you help me?"),
            ("Je n’aime pas la pluie.", "J’aime la neige."),
            ("Je n’aime pas la neige.", "J’aime la neige ?"),
            ("Je n’ai pas trouvé de clé.", "J’ai trouvé la clé."),
            ("Je n’achète pas de carnet.", "J’achète deux carnets."),
            ("Je n’y vais pas en train.", "J’y vais à pied.")
        ] {
            #expect(Satzrunde.vergleichen(eingabe, mit: text) == .offen)
            #expect(Satzrunde.vergleichen(text, mit: eingabe) == .offen)
        }
    }

    @Test func kurzformFuehrtZurSprachhilfeUndWiederholungNachEinemTag() throws {
        for (code, eingabe, merkmal) in [
            ("FS1E.3.A.1.b", "My cap isn’t too big.", "isn’t"),
            ("FS2E.3.B.1.b", "These trainers aren’t too small for me.", "aren’t"),
            ("FS1F.4.A.1.b", "Je n’ai pas trouvé de clé sous le banc.", "Vor «n’»"),
            ("FS2F.3.A.1.b", "Je n’aime pas la neige. Et toi ?", "Vor «n’»")
        ] {
            let s = try #require(Lernstation.finden(code))
            let ort = try #require(s.kanton)
            var h = Lernreise()
            try #require(h.anwenden(.profil(ort, s.klasse), zeit: 100) == true)
            var r = try #require(h.sprache.satzbeginn(s))
            r.wechseln()
            let a = try abschliessen(&r, eingabe)
            #expect(r.ergebnis?.befund == .verneinung && r.ergebnis?.hilfen == 0)
            #expect(r.hinweisZurWiederholung.contains(merkmal))
            try #require(h.anwenden(.spracheV1(ort, s.klasse, 1, a), zeit: 101) == true)
            var z = try #require(h.sprache.satzbeginn(s))
            #expect(z.ersteHilfe.contains("Verneinung") && !z.teileGesehen)
            let text = z.vorlage
            let b = try abschliessen(&z, text)
            try #require(h.anwenden(.spracheV1(ort, s.klasse, 2, b), zeit: 102) == true)
            #expect(z.ergebnis?.befund == .vorlage && z.ergebnis?.hilfen == 0)
            #expect(h.sprache.satzstand(s, jetzt: 86_501) == .nochmals)
            #expect(h.sprache.satzstand(s, jetzt: 86_502) == .fällig)
        }
    }

    @Test func hilfenBleibenBegrenztUndDerZweiteAuftragReagiertAufDenErsten() throws {
        let s = try karte()
        var h = Lernreise()
        h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
        var r = try beginn()
        for _ in 0...5 { r.helfen() }
        #expect(r.hilfen == 2 && r.ersteHilfe == r.karte.tipp)
        #expect(r.zweiteHilfe.contains(r.teile[0]))
        for i in r.teile.indices.reversed() { r.wählen(i) }
        let a = try abschliessen(&r)
        #expect(h.anwenden(.spracheV1(.luzern, s.klasse, 1, a), zeit: 101) == true)
        var z = try #require(h.sprache.satzbeginn(s))
        #expect(z.zweiter && !z.legen && !z.teileGesehen && z.hilfen == 0)
        #expect(z.ersteHilfe.contains("Gruppen"))
        #expect(z.ziel == r.karte.wechsel)
        z.wechseln()
        z.wählen(1)
        z.wechseln()
        z.wählen(0)
        #expect(z.teileGesehen && z.reihe == [1] && !z.legen)
        #expect(z.befund(z.vorlage) == .vorlage)
    }

    @Test func nachschauenHilfenUndSichtbareTeileFuehrenZurKurzenFrist() throws {
        let s = try karte()
        for variante in 0...3 {
            var h = Lernreise()
            h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
            try paar(&h, s, zeit: 200, hilfe: variante == 0, zeigen: variante == 1, teile: variante == 2)
            let kurz = variante != 3
            let termin: Int64 = 205 + (kurz ? 86_400 : 259_200)
            #expect(h.sprache.satzstand(s, jetzt: termin - 1) == (kurz ? .nochmals : .warten(termin)))
            #expect(h.sprache.satzstand(s, jetzt: termin) == .fällig)
            try paar(&h, s, zeit: termin + 1)
            #expect(h.sprache.satzstand(s, jetzt: termin + 7) == .warten(termin + 6 + 259_200))
        }
    }

    @Test func keinUeberspringenUndKeineFremdeZuordnung() throws {
        let s = try karte()
        var r = try beginn()
        let a = try abschliessen(&r, zeigen: true)
        var h = Lernreise()
        h.anwenden(.profil(.bern, 6), zeit: 100)
        #expect(h.anwenden(.spracheV1(.bern, 6, 1, a), zeit: 100) == false)
        h.anwenden(.profil(.luzern, 2), zeit: 100)
        #expect(h.anwenden(.spracheV1(.luzern, 2, 1, a), zeit: 100) == false)
        h.anwenden(.profil(.luzern, 6), zeit: 100)
        let v = try #require(r.ergebnis)
        for nr in [Int.min, -1, 0, 2, 3, Int.max] {
            #expect(h.anwenden(.spracheV1(.luzern, 6, 1, .satzV1(code, nr, v)), zeit: 100) == false)
        }
        for fremd in ["D.1.A.1.a", "FS1E.0.A.1.a", "FS1F.1.A.1.a"] {
            #expect(h.anwenden(.spracheV1(.luzern, 6, 1, .satzV1(fremd, 1, v)), zeit: 100) == false)
        }
        #expect(h.anwenden(.spracheV1(.luzern, 6, 2, a), zeit: 100) == false)
        #expect(h.anwenden(.spracheV1(.luzern, 6, 1, a), zeit: 100) == true)
        #expect(h.anwenden(.spracheV1(.luzern, 6, 2, a), zeit: 100) == false)
        #expect(h.sprache.einträge.count == 1 && h.sprache.satzstand(s, jetzt: 120) == .offen)
    }

    @Test func abweisungUnmoeglicherHilfenUndEingabewege() {
        var h = Lernreise()
        h.anwenden(.profil(.luzern, 6), zeit: 100)
        let versuche: [Satzrunde.Versuch] = [
            .init(befund: .vorlage, gelegt: true, teileGesehen: true, hilfen: -1),
            .init(befund: .gezeigt, gelegt: false, teileGesehen: true, hilfen: 3),
            .init(befund: .gezeigt, gelegt: true, teileGesehen: true, hilfen: 1),
            .init(befund: .vorlage, gelegt: true, teileGesehen: false, hilfen: 0),
            .init(befund: .offen, gelegt: false, teileGesehen: false, hilfen: 0),
            .init(befund: .zeichen, gelegt: true, teileGesehen: true, hilfen: 1)
        ]
        let alt = h
        for v in versuche {
            #expect(h.anwenden(.spracheV1(.luzern, 6, 1, .satzV1(code, 1, v)), zeit: 100) == false)
        }
        #expect(h == alt)
    }

    @Test func uhrRuecksprungZwischenDenSaetzenUndZeitobergrenze() throws {
        let s = try karte()
        var h = Lernreise()
        h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
        var r = try beginn()
        let a = try abschliessen(&r, zeigen: true)
        h.anwenden(.spracheV1(.luzern, s.klasse, 1, a), zeit: 500)
        var z = try #require(h.sprache.satzbeginn(s))
        let b = try abschliessen(&z, zeigen: true)
        h.anwenden(.spracheV1(.luzern, s.klasse, 2, b), zeit: 200)
        #expect(h.sprache.satzstand(s, jetzt: 300_000) == .zeitUnklar)
        try paar(&h, s, zeit: 600)
        #expect(h.sprache.satzstand(s, jetzt: 599) == .zeitUnklar)
        #expect(h.sprache.satzstand(s, jetzt: 606) == .warten(259_805))
        try paar(&h, s, zeit: 253_402_300_790)
        #expect(h.sprache.satzstand(s, jetzt: 253_402_300_799) == .zeitUnklar)
    }

    @Test func fortsetzungVorWiederholungVorNeuerKarte() throws {
        let erste = try karte()
        let liste = Sprachjournal.vorrat(.luzern, 3, .englisch)
        let andere = try #require(liste.first { $0.code != code })
        var h = Lernreise()
        h.anwenden(.profil(.luzern, 3), zeit: 100)
        try paar(&h, erste, zeit: 101)
        var r = try #require(h.sprache.satzbeginn(andere))
        let a = try abschliessen(&r, zeigen: true)
        #expect(h.anwenden(.spracheV1(.luzern, 3, 3, a), zeit: 200) == true)
        let sortiert = h.sprache.satzfolge(liste, jetzt: 300_000)
        #expect(sortiert.first == andere)
        #expect(sortiert.dropFirst().first == erste)
        #expect(h.sprache.satzstand(erste, jetzt: 300_000) == .fällig)
    }

    @Test func entwurfBleibtAusEreignisUndAusgewaehltemBericht() throws {
        let privat = "MeinGeheimerEntwurf"
        var r = try beginn()
        r.wechseln()
        let a = try abschliessen(&r, privat)
        let aktion = Lernreise.Aktion.spracheV1(.luzern, 3, 1, a)
        var h = Lernreise()
        h.anwenden(.profil(.luzern, 3), zeit: 100)
        #expect(h.anwenden(aktion, zeit: 101) == true)
        let json = String(decoding: try JSONEncoder().encode(aktion), as: UTF8.self)
        let bericht = try #require(h.bericht(teile: [.sprachen]))
        #expect(!json.contains(privat) && !bericht.contains(privat))
        #expect(bericht.contains("Satzbau") && bericht.contains("Getippt"))
        #expect(bericht.contains("Andere Formulierungen bleiben offen"))
        #expect(h.bericht(teile: [.stationen])?.contains("Satzbau") != true)
    }

    @Test func neustartUndBildprofilMitAeltererWortkarteUndZweiSaetzen() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func laden(_ profil: Bildprofil) throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: profil.rawValue) { $0.base64EncodedString() }
        }
        let s = try karte()
        let ort = Reisekanton.luzern
        var h = try laden(.fuchs).laden()
        func sende(_ a: Lernreise.Aktion) throws {
            let vorher = h
            let ok = h.anwenden(a, zeit: 110)
            try #require(ok)
            try laden(.fuchs).speichern(h, nach: vorher)
            let neu = try laden(.fuchs).laden()
            #expect(neu == h)
            h = neu
        }
        try sende(.profil(ort, 6))
        try sende(.spracheV1(ort, 6, 1, .karte(code, .verstehen, .gleich)))
        var r = try beginn()
        r.helfen()
        try sende(.spracheV1(ort, 6, 2, abschliessen(&r, zeigen: true)))
        try sende(.profil(.bern, 6))
        let andere = try #require(Lernstation.finden("FS1F.1.A.1.a"))
        #expect(h.sprache.satzstand(andere, jetzt: 200) == .neu)
        try sende(.profil(ort, 6))
        var z = try #require(h.sprache.satzbeginn(s))
        #expect(z.zweiter && z.vorher == r.ergebnis)
        let v = z.vorlage
        try sende(.spracheV1(ort, 6, 3, abschliessen(&z, v)))
        #expect(h.sprache.satzstand(s, jetzt: 200) == .nochmals)
        #expect(h.sprache.stand(s, .verstehen, jetzt: 200) == .warten(259_310))
        #expect(try laden(.hase).laden() == Lernreise())
    }

    @Test func exportZeigtSatzhilfeUndEingabeartAberKeinenEntwurf() throws {
        let privat = "UnveröffentlichterProbeentwurf"
        var anzahl = 0
        for n in 0...2 {
            var runde = try beginn()
            runde.wechseln()
            for _ in 0..<n { runde.helfen() }
            let vergleich = try abschliessen(&runde, privat)
            var h = Lernreise()
            try #require(h.anwenden(.profil(.luzern, 3), zeit: 100) == true)
            try #require(h.anwenden(.spracheV1(.luzern, 3, 1, vergleich), zeit: 101) == true)
            let text = try #require(h.bericht(teile: [.sprachen]))
            #expect(text.contains("Eigene Sätze stehen nicht in der Datei."))
            #expect(text.contains("Getippt · Satzteile eingeblendet · \(n) Hilfen."))
            #expect(text.contains("Satz 1 · " + runde.vorlage))
            #expect(!text.contains(privat))
            let umfang = Berichtsposten.vorschau(h.berichtsposten, für: [.sprachen])
            #expect(umfang == "In der Datei · 1 Eintrag\nWortkarten und Nachrichten")
            anzahl += 1
        }
        #expect(anzahl == 3)
        print("SATZAUSZUG-V1", anzahl)
    }

    @Test func beideHilfenLassenImZweitenSatzEigeneWoerterOffen() throws {
        func wörter(_ text: String) -> [String] {
            Lernstation.schreibform(text).lowercased()
                .split(whereSeparator: { !$0.isLetter && !$0.isNumber }).map(String.init)
        }
        let v = Satzrunde.Versuch(befund: .vorlage, gelegt: true, teileGesehen: true, hilfen: 0)
        var kurz = Set<String>(), fortsetzung = Set<String>()
        for s in Lernstation.wortschatz {
            let k = try #require(Satzbau.finden(s.code))
            var r = Satzrunde(k, nummer: 2, vorher: v)
            r.helfen()
            r.helfen()
            #expect(r.hilfen == 2 && !r.teileGesehen && r.ergebnis == nil)
            let karte = try #require(r.ausdruckImSatz)
            let anfang = wörter(r.teile[0])
            var offen = wörter(r.vorlage)
            if wörter(karte).starts(with: anfang) {
                #expect(!r.zweiteHilfe.contains("ergänze dann den Rest"))
                fortsetzung.insert(s.code)
            }
            let zitate = r.zweiteHilfe.split(separator: "«").dropFirst().flatMap {
                wörter(String($0.prefix(while: { $0 != "»" })))
            }
            // In «Et ça, comment ça s’appelle ?» steht «ça» zweimal.
            for wort in wörter(karte) + zitate {
                if let i = offen.firstIndex(of: wort) { offen.remove(at: i) }
            }
            #expect(!offen.isEmpty)
            if !r.zweiteHilfe.contains("«" + r.teile[0] + "»") {
                kurz.insert(s.code)
                #expect(r.zweiteHilfe.contains("«" + String(r.teile[0].prefix(while: { !$0.isWhitespace })) + "»"))
            }
        }
        let erwartet: Set<String> = ["FS1F.3.B.2.a", "FS1F.3.C.1.a", "FS1F.5.A.1.a",
                                     "FS1F.5.F.1.b", "FS2E.2.A.2.a", "FS2E.3.A.1.b"]
        #expect(kurz == erwartet)
        #expect(fortsetzung.count == 51)
    }

    @Test func kurzerAnfangBleibtBeimWiederholenErhalten() throws {
        let v = Satzrunde.Versuch(befund: .folge, gelegt: true, teileGesehen: true, hilfen: 0)
        for (code, anfang, wort) in [("FS1F.3.C.1.a", "Et", "Komma"),
                                      ("FS2E.2.A.2.a", "It’s", "Punkt")] {
            let k = try #require(Satzbau.finden(code))
            for nr in [2, 4] {
                let r = Satzrunde(k, nummer: nr, vorher: v)
                #expect(r.ersteHilfe.contains("Gruppen"))
                #expect(r.zweiteHilfe.contains("«" + anfang + "»"))
                #expect(r.zweiteHilfe.contains(wort))
                #expect(!r.zweiteHilfe.contains(r.teile[0]))
            }
        }
    }
}
