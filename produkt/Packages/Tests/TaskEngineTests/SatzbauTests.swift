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
}
