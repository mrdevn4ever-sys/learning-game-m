import Foundation
import Testing
@testable import TaskEngine

struct ZielwegTests {
    typealias Teil = Zielweg.Teil
    typealias Eingabe = Zielweg.Eingabe
    private let id = "ma-1-doppelt"
    private let tag: Int64 = 86_400

    private func anwenden(_ heft: inout Lernreise, _ nr: Zielkennung, _ schritt: Zielweg.Schritt, _ zeit: Int64) -> Bool {
        heft.anwenden(.zielwegV1(nr, schritt), zeit: zeit)
    }

    @discardableResult private func lösen(_ heft: inout Lernreise, _ teil: Teil, _ jetzt: Int64,
            _ art: Zielweg.Fall.Vergleich = .ziel, mit: Zielweg.Schritt? = nil) throws -> Zielweg.Beobachtung {
        let nr = heft.zieljournal.nächste(id, teil)
        if heft.zieljournal.versuch(nr) == nil {
            let eröffnet = anwenden(&heft, nr, .beginnen, jetzt)
            try #require(eröffnet)
        }
        if let mit {
            let erfolgt = anwenden(&heft, nr, mit, jetzt)
            try #require(erfolgt)
        }
        let ok = anwenden(&heft, nr, .abgeben(.tastatur(art)), jetzt)
        try #require(ok)
        return try #require(heft.zieljournal.beobachtung(nr))
    }

    @Test func alleZieleUndAlleAntwortwegeInBeidenProfilen() throws {
        var ziele = Set<String>(), fragen = Set<String>()
        var fachklassen = 0
        var positionen = Set<Int>()
        for ort in Reisekanton.allCases {
            var proOrt = Set<String>()
            for klasse in 1...6 {
                var heft = Lernreise()
                heft.anwenden(.profil(ort, klasse), zeit: 1)
                let auswahl = Zielweg.angebot(ort, klasse)
                #expect(Set(auswahl.map(\.fach)) == Set(heft.fächer))
                fachklassen += heft.fächer.count
                for fach in heft.fächer {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    let ids = auswahl.filter { $0.fach == fach }.map(\.id)
                    #expect(ids == pfad.abschnitte.map(\.id))
                }
                for weg in auswahl {
                    proOrt.insert(weg.id)
                    ziele.insert(weg.id)
                    #expect(!weg.vorwissen.isEmpty && !weg.darstellung.isEmpty)
                    #expect(weg.klasse == klasse)
                    for teil in Teil.allCases {
                        let fall = weg.fall(teil)
                        fragen.insert(fall.frage)
                        #expect(!fall.grund.isEmpty && !fall.tipp.isEmpty && !fall.schritt.isEmpty)
                        #expect(fall.vergleichen("") == nil)
                        #expect(fall.vergleichen("Antwort ausserhalb des Vergleichs") == nil)
                        let nr = heft.zieljournal.nächste(weg.id, teil)
                        let a = anwenden(&heft, nr, .beginnen, 10)
                        let b = anwenden(&heft, nr, .auswahl, 11)
                        try #require(a && b)
                        let v = try #require(heft.zieljournal.versuch(nr))
                        let werte = v.möglichkeiten.map { fall.vergleichen($0) }
                        #expect(Set(werte) == Set([.ziel, .alternative]))
                        let gut = try #require(werte.firstIndex(of: .ziel))
                        positionen.insert(gut)
                        var gegenprobe = heft
                        let abweichung = anwenden(&gegenprobe, nr, .abgeben(.auswahl(1-gut)), 12)
                        #expect(abweichung && gegenprobe.zieljournal.beobachtung(nr)?.passt == false)
                        let bestätigt = anwenden(&heft, nr, .abgeben(.auswahl(gut)), 12)
                        #expect(bestätigt && heft.zieljournal.beobachtung(nr)?.passt == true)
                        let neu = heft.zieljournal.nächste(weg.id, teil)
                        let c = anwenden(&heft, neu, .beginnen, 12)
                        let d = anwenden(&heft, neu, .auswahl, 12)
                        #expect(c && d && heft.zieljournal.versuch(neu)?.möglichkeiten.first == v.möglichkeiten.last)
                    }
                }
                #expect(heft.verlauf.isEmpty && heft.kapitelnotizen.isEmpty && heft.legeeinträge.isEmpty)
                #expect(heft.zieljournal.belege.count == auswahl.count * 4)
            }
            #expect(proOrt.count == (ort == .luzern ? 142 : 143))
        }
        #expect(fachklassen == 120)
        #expect(ziele.count == 147 && fragen.count == 588)
        #expect(positionen == [0, 1])
    }

    @Test func inkonsistenteSchritteHinterlassenKeineSpur() throws {
        var heft = Lernreise()
        let nr = heft.zieljournal.nächste(id, .üben)
        func abgelehnt(_ nr: Zielkennung, _ aktion: Zielweg.Schritt) {
            let alt = heft
            let ok = anwenden(&heft, nr, aktion, 1)
            #expect(!ok && heft == alt)
        }
        abgelehnt(nr, .tipp)
        abgelehnt(.init(ziel: "fremd", teil: .üben, nummer: 1), .beginnen)
        abgelehnt(.init(ziel: id, teil: .üben, nummer: 2), .beginnen)
        abgelehnt(.init(ziel: "ma-2-doppelt", teil: .üben, nummer: 1), .beginnen)
        let start = anwenden(&heft, nr, .beginnen, 100)
        #expect(start)
        abgelehnt(nr, .beginnen)
        abgelehnt(nr, .abgeben(.auswahl(0)))
        for schritt in [Zielweg.Schritt.tipp, .tipp, .tipp, .darstellung, .vorlesen, .auswahl] {
            let ok = anwenden(&heft, nr, schritt, 101)
            #expect(ok)
        }
        for schritt in [Zielweg.Schritt.tipp, .darstellung, .vorlesen, .auswahl, .abgeben(.auswahl(-1)),
                        .abgeben(.auswahl(2)), .abgeben(.tastatur(.ziel))] { abgelehnt(nr, schritt) }
        let fertig = anwenden(&heft, nr, .abgeben(.auswahl(1)), 102)
        #expect(fertig)
        abgelehnt(nr, .abgeben(.auswahl(1)))
        abgelehnt(nr, .beginnen)
        let eintrag = try #require(heft.zieljournal.beobachtung(nr))
        #expect(eintrag.versuch.hilfe && eintrag.versuch.tipps == 3 && eintrag.versuch.vorlesen)
        #expect(eintrag.versuch.darstellung && !eintrag.früherBearbeitet)
        let zweiter = try lösen(&heft, .üben, 103)
        #expect(zweiter.früherBearbeitet && !zweiter.versuch.hilfe)
        #expect(!zweiter.versuch.auswahl)
        abgelehnt(nr, .abgeben(.tastatur(.ziel)))
    }

    @Test func keineUebungInLaufenderRundeOderAufOffenemLegeblatt() throws {
        var heft = Lernreise()
        let nr = heft.zieljournal.nächste(id, .üben)
        let startet = heft.anwenden(.klassenmathe, zeit: 4)
        #expect(startet)
        let ok = anwenden(&heft, nr, .beginnen, 5)
        #expect(!ok)
        heft.anwenden(.beenden, zeit: 6)
        let aufgabe = try #require(Legeweg.Aufgabe.allCases.first)
        let blatt = heft.anwenden(.legewegV1(.öffnen(aufgabe)), zeit: 7)
        let parallel = anwenden(&heft, nr, .beginnen, 8)
        #expect(blatt && !parallel && heft.zieljournal.versuch(nr) == nil)
    }

    @Test func echteAbstaendeNurAbWechselUndOhneGeoeffneteHilfen() throws {
        var heft = Lernreise()
        var t: Int64 = 40
        let start = try lösen(&heft, .üben, t)
        #expect(start.pause == nil && start.tage == 1)
        for (i, tage) in [3, 7, 14, 28, 28].enumerated() {
            let wann = try #require(heft.zieljournal.empfehlung(id, jetzt: t).ab)
            #expect(!heft.zieljournal.empfehlung(id, jetzt: wann - 1).fällig)
            #expect(heft.zieljournal.empfehlung(id, jetzt: wann).fällig)
            let neu = try lösen(&heft, i % 2 == 0 ? .anwenden : .wiederholen, wann)
            #expect(neu.pause == wann - t && neu.tage == tage)
            t = wann
        }
        let hilfe = try lösen(&heft, .wiederholen, t + tag * 28, mit: .darstellung)
        #expect(hilfe.tage == 1 && hilfe.versuch.hilfe)
        let zurück = try lösen(&heft, .anwenden, t + tag * 29)
        #expect(zurück.tage == 1)
        let gleiche = try lösen(&heft, .anwenden, t + tag * 31)
        #expect(gleiche.tage == 1 && gleiche.früherBearbeitet)
        let daneben = try lösen(&heft, .wiederholen, t + tag * 33, .alternative)
        #expect(daneben.tage == 1 && !daneben.passt)
    }

    @Test func fruehesOeffnenUndUhrsprungErzeugenKeineLaengerePause() throws {
        var heft = Lernreise()
        try lösen(&heft, .üben, 100)
        let nr = heft.zieljournal.nächste(id, .anwenden)
        let angefangen = anwenden(&heft, nr, .beginnen, 101)
        #expect(angefangen)
        let spät = try lösen(&heft, .anwenden, tag + 200)
        #expect(spät.pause == 1 && spät.tage == 1)
        #expect(heft.zieljournal.empfehlung(id, jetzt: tag).zeitOffen)
        #expect(heft.zieljournal.empfehlung(id, jetzt: tag * 5, uhrUnsicher: true).ab == nil)
        heft.anwenden(.profil(.bern, 1), zeit: 10)
        #expect(heft.zieljournal.empfehlung(id, jetzt: 3 * tag).zeitOffen)
        let nachher = try lösen(&heft, .wiederholen, tag * 4)
        #expect(nachher.pause == nil && nachher.tage == 1)
        let null = try lösen(&heft, .üben, 0)
        #expect(null.pause == nil && heft.zieljournal.empfehlung(id, jetzt: 3 * tag).ab == nil)
    }

    @Test func tageszielTrenntModulUebungUndWiederholung() throws {
        var heft = Lernreise()
        let alle = Zielweg.angebot(.luzern, 1)
        let paar = try #require(Modulfrage.paar(id).first)
        let start = heft.anwenden(.modultestV1(.mathematik, [paar.id]), zeit: 4)
        try #require(start)
        let karte = try #require(heft.runde?.karte)
        heft.anwenden(.wählen((karte.richtig + 1) % 3), zeit: 5)
        heft.anwenden(.prüfen, zeit: 6)
        heft.anwenden(.weiter, zeit: 6)
        heft.anwenden(.beenden, zeit: 7)
        let nachTest = try #require(heft.zieljournal.tagesziel(alle, jetzt: 10, modul: heft.verlauf))
        #expect(nachTest.id == id && nachTest.hinweis.contains("Modultests"))
        #expect(nachTest.wahl.teil == .einstieg)
        let vorher = heft.verlauf
        try lösen(&heft, .einstieg, 10)
        #expect(heft.zieljournal.empfehlung(id, jetzt: 10).teil == .üben)
        try lösen(&heft, .üben, 11)
        #expect(heft.zieljournal.empfehlung(id, jetzt: 11).teil == .anwenden)
        try lösen(&heft, .anwenden, 12)
        let fällig = try #require(heft.zieljournal.tagesziel(alle, jetzt: tag + 12, modul: heft.verlauf))
        #expect(fällig.wahl.fällig && fällig.wahl.teil == .wiederholen && fällig.id == id)
        try lösen(&heft, .wiederholen, tag + 12, .alternative)
        #expect(heft.zieljournal.empfehlung(id, jetzt: tag + 12).teil == .einstieg)
        #expect(heft.verlauf == vorher && heft.zieljournal.belege.count == 4)
        let offener = heft.zieljournal.nächste("nmg-1-sinn-v1", .anwenden)
        let geöffnet = anwenden(&heft, offener, .beginnen, tag + 40)
        #expect(geöffnet)
        #expect(heft.zieljournal.tagesziel(alle, jetzt: 4 * tag)?.id == offener.ziel)
    }

    @Test func direkteRueckfrageHatVorrangVorEinerAnderenOffenenAufgabe() throws {
        var heft = Lernreise()
        let nr = heft.zieljournal.nächste(id, .wiederholen)
        let geöffnet = anwenden(&heft, nr, .beginnen, 1)
        #expect(geöffnet)
        let b = try lösen(&heft, .üben, 2, .alternative)
        #expect(b.ergebnis == "Diese Eingabe passt hier noch nicht.")
        #expect(heft.zieljournal.empfehlung(id, jetzt: 2).teil == .wiederholen)
        let direkt = heft.zieljournal.empfehlung(id, jetzt: 2, fortsetzen: false)
        #expect(direkt.teil == .einstieg)
        #expect(heft.zieljournal.versuch(nr) != nil)
    }

    @Test func sprachwechselErhaeltBeobachtungOhneUebertragung() throws {
        let englisch = "englisch-3-farbe-v1", französisch = "franzoesisch-3-gruss-v1"
        var heft = Lernreise()
        heft.anwenden(.profil(.luzern, 3), zeit: 1)
        let en = heft.zieljournal.nächste(englisch, .üben)
        let fr = heft.zieljournal.nächste(französisch, .üben)
        var ok = anwenden(&heft, en, .beginnen, 2)
        #expect(ok)
        heft.anwenden(.profil(.bern, 3), zeit: 3)
        ok = anwenden(&heft, en, .abgeben(.tastatur(.ziel)), 4)
        #expect(!ok)
        ok = anwenden(&heft, fr, .beginnen, 4)
        #expect(ok)
        ok = anwenden(&heft, fr, .abgeben(.tastatur(.alternative)), 5)
        #expect(ok)
        heft.anwenden(.profil(.luzern, 3), zeit: 6)
        ok = anwenden(&heft, en, .abgeben(.tastatur(.ziel)), 7)
        #expect(ok)
        #expect(heft.zieljournal.spur(englisch).letzte?.passt == true)
        #expect(heft.zieljournal.spur(französisch).letzte?.passt == false)
        #expect(heft.zieljournal.belege.map(\.kanton) == [.bern, .luzern])
        let fächer = Zielweg.angebot(.luzern, 3).map(\.fach)
        #expect(!fächer.contains(.franzoesisch) && fächer.contains(.englisch))
    }

    @Test func kurzeZahlenOhneRatenBeiFremdemWortlaut() throws {
        let frage = try #require(Zielweg.finden(id)).fall(.üben)
        #expect(frage.ganzeZahlen && frage.vergleichen("006") == .ziel)
        #expect(frage.vergleichen("5") == .alternative)
        #expect(frage.vergleichen("3") == .andererWert)
        for text in ["", "6,0", "6 und 5", "0 6", "6 Fenster", "Sechs", "6x", "6.000", "6\u{200B}",
                     "6\n5", "6 / 2", String(repeating: "7", count: 2000)] {
            #expect(frage.vergleichen(text) == nil)
        }
        let wort = try #require(Zielweg.finden("nmg-1-sinn-v1")).fall(.einstieg)
        #expect(!wort.ganzeZahlen)
        #expect(wort.vergleichen(" Der   Hase ") == .ziel)
        for text in ["der hase", "6", "Nicht der Hase", "Hase", "Der Fuchs oder der Hase"] {
            #expect(wort.vergleichen(text) == nil)
        }
    }

    @Test func schreibhinweiseFuerZielUndZusatzfrageOhneWertung() throws {
        let zahl = Zielweg.Fall.schreibhilfe(ganzeZahlen: true)
        let wort = Zielweg.Fall.schreibhilfe(ganzeZahlen: false)
        #expect(zahl.contains("Ziffern") && zahl.contains("Einheit"))
        #expect(wort.contains("Buchstaben") && wort.contains("Satzzeichen"))
        let fenster = try #require(Zielweg.finden(id)).fall(.üben)
        let nüsse = try #require(Zielprobe.aufgabe(id, .schritt))
        let hase = try #require(Zielweg.finden("nmg-1-sinn-v1")).fall(.einstieg)
        let auftrag = try #require(Zielprobe.aufgabe(id, .auftrag))
        var eingabe = Zielentwurf()
        var formen = 0
        for (text, erwartet) in [
            ("6 oder 12", "Skizze"), ("6 + 5", "Ergebnis"), ("6 Fenster", "Wörter"),
            ("6,0", "Runde nicht"), ("6/2", "Runde nicht"), ("?", "Stift"),
            (String(repeating: "ü", count: 481), "zu lang")
        ] {
            eingabe.text = text
            #expect(eingabe.vergleichen(fenster) == nil && eingabe.vergleichen(nüsse) == nil)
            let hinweis = Zielweg.Fall.schreibhilfe(ganzeZahlen: true, nachOffenerEingabe: text)
            #expect(hinweis.contains(erwartet) && !hinweis.contains(text))
            #expect(hinweis.allSatisfy { !$0.isNumber })
            formen += 1
        }
        for text in ["der hase", "Der Fuchs oder der Hase", "Meine eigene Idee"] {
            eingabe.text = text
            #expect(eingabe.vergleichen(hase) == nil && eingabe.vergleichen(auftrag) == nil)
            let hinweis = Zielweg.Fall.schreibhilfe(ganzeZahlen: false, nachOffenerEingabe: text)
            #expect(hinweis.contains("nicht als Fehler") && hinweis.contains("Skizze"))
            #expect(!hinweis.contains(text) && !hinweis.contains("Hase"))
            formen += 1
        }
        eingabe.text = "6"
        #expect(eingabe.vergleichen(fenster) == .tastatur(.ziel))
        #expect(eingabe.vergleichen(nüsse) == .tastatur(.ziel))
        eingabe.text = "Der Hase"
        #expect(eingabe.vergleichen(hase) == .tastatur(.ziel))
        var ziele = Set<String>()
        var fragen = 0, zusätze = 0, zahlen = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for weg in Zielweg.angebot(ort, klasse) where ziele.insert(weg.id).inserted {
                    for teil in Teil.allCases {
                        let f = weg.fall(teil)
                        let regel = Zielweg.Fall.schreibhilfe(ganzeZahlen: f.ganzeZahlen)
                        #expect(f.vergleichen(regel) == nil)
                        if f.ganzeZahlen { zahlen += 1 }
                        fragen += 1
                    }
                    for art in Zielprobe.Art.allCases {
                        let f = try #require(Zielprobe.aufgabe(weg.id, art))
                        let regel = Zielweg.Fall.schreibhilfe(ganzeZahlen: f.ganzeZahlen)
                        #expect(f.vergleichen(regel) == nil)
                        if f.ganzeZahlen { zahlen += 1 }
                        zusätze += 1
                    }
                }
            }
        }
        #expect(fragen == 588 && zusätze == 441 && zahlen == 176 && formen == 10)
        print("ZIELFORMAT-V1", fragen, zusätze, zahlen, formen)
    }

    @Test func feldUndHilfeBleibenBeiNeustartKeinFreitextImBericht() throws {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        let ort = try Reisespeicher(basis: basis, profileID: "original") { $0.base64EncodedString() }
        var heft = Lernreise()
        let nr = heft.zieljournal.nächste(id, .üben)
        for schritt in [Zielweg.Schritt.beginnen, .darstellung, .tipp, .tipp, .vorlesen] {
            let alt = heft
            let ok = anwenden(&heft, nr, schritt, 100)
            #expect(ok)
            try ort.speichern(heft, nach: alt)
            #expect(try ort.laden() == heft)
        }
        var neu = try ort.laden()
        let v = try #require(neu.zieljournal.versuch(nr))
        #expect(v.tipps == 2 && v.vorlesen && v.darstellung && !v.auswahl)
        let text = "834561"
        let art = try #require(Zielweg.finden(id)?.fall(.üben).vergleichen(text))
        let ok = anwenden(&neu, nr, .abgeben(.tastatur(art)), 150)
        #expect(ok)
        try ort.speichern(neu, nach: heft)
        let bericht = try ort.laden().bericht()
        #expect(bericht.contains("Hilfe 2 von 3") && bericht.contains("Vorlesen angefordert"))
        #expect(bericht.contains("Tastatureingabe") && bericht.contains("anderen Wert"))
        #expect(!bericht.contains(text))
        #expect(!String(decoding: try JSONEncoder().encode(neu.schritte), as: UTF8.self).contains(text))
        #expect(try ort.laden() == neu)
    }
}

extension ZielwegTests {
    @Test func tastaturformenImGesamtenZielkatalog() throws {
        struct Reihe: Decodable {
            let id: String
            let fragen: [[String]]
        }
        var original = 0, geaendert = 0, erweitert = 0
        let texte = [Zielweg.inhalt, Zielprobe.inhalt1, Zielprobe.inhalt2, Zielprobe.inhalt3]
        for (band, text) in texte.enumerated() {
            let reihen = try JSONDecoder().decode([Reihe].self, from: Data(text.utf8))
            for reihe in reihen {
                let weg = try #require(Zielweg.finden(reihe.id))
                for (index, paar) in reihe.fragen.enumerated() {
                    for seite in 1...2 {
                        let wortlaut = paar[seite]
                        let erwartet: Eingabe = .tastatur(seite == 1 ? .ziel : .alternative)
                        let gerade = wortlaut.replacingOccurrences(of: "’", with: "'")
                        let kompakt = wortlaut.replacingOccurrences(of: " ?", with: "?")
                            .replacingOccurrences(of: " !", with: "!")
                        let beide = kompakt.replacingOccurrences(of: "’", with: "'")
                        for form in Set([wortlaut, gerade, kompakt, beide]) {
                            var entwurf = Zielentwurf()
                            entwurf.text = form
                            if band == 0 {
                                let fall = weg.fall(Teil.allCases[index])
                                #expect(entwurf.vergleichen(fall) == erwartet)
                            } else {
                                let art = Zielprobe.Art.allCases[index]
                                let frage = try #require(Zielprobe.aufgabe(weg.id, art))
                                #expect(entwurf.vergleichen(frage) == erwartet)
                            }
                            if form == wortlaut { original += 1 }
                            else if band == 0 { geaendert += 1 }
                            else { erweitert += 1 }
                        }
                    }
                }
            }
        }
        #expect(original == 2058 && geaendert == 14 && erweitert == 6)
        print("ZIELTASTEN-V1", original, geaendert, erweitert)
    }

    @Test func tastaturformenOhneRatenOderUebernahmeVonText() throws {
        let en = try #require(Zielweg.finden("englisch-3-gruss-v1")).fall(.üben)
        let fr = try #require(Zielweg.finden("franzoesisch-3-gruss-v1")).fall(.anwenden)
        let essen = try #require(Zielweg.finden("franzoesisch-4-gout-zusatz")).fall(.anwenden)
        #expect(en.vergleichen("Hello, I'm Bo.") == .ziel)
        #expect(en.vergleichen("Hello, you're Bo.") == .alternative)
        #expect(fr.vergleichen("Comment tu t'appelles?") == .ziel)
        #expect(fr.vergleichen("Comment ça va\u{202f}?") == .alternative)
        for text in ["Hello, Im Bo.", "Hello, i'm Bo.", "Hello, I'm not Bo.", "Hello, I‘m Bo."] {
            #expect(en.vergleichen(text) == nil)
        }
        for text in ["Comment ca va?", "Comment tu t'appelles", "Comment tu t'appelles!"] {
            #expect(fr.vergleichen(text) == nil)
        }
        #expect(essen.vergleichen("Je voudrais deux bananes, s'il vous plait.") == nil)
        #expect(essen.vergleichen("Je n'aime pas les bananes.") == nil)
        #expect(Zielweg.Fall.vergleichen("l'eau", lösung: "l’eau", abweichung: "l'eau", fach: .franzoesisch) == nil)
        #expect(Zielweg.Fall.vergleichen("Ja!", lösung: "Ja !", abweichung: "Nein !", fach: .deutsch) == nil)
        #expect(Zielweg.Fall.vergleichen("Hi!", lösung: "Hi !", abweichung: "No !", fach: .englisch) == nil)
        #expect(Zielweg.Fall.vergleichen("2'3", lösung: "2’3", abweichung: "3’2", fach: .englisch) == nil)
        var entwurf = Zielentwurf()
        entwurf.blatt = "Hello, I'm Bo."
        #expect(entwurf.vergleichen(en) == nil)
        entwurf.text = "Hello, I’m Bo."
        entwurf.text = "Hello, I'm Bo."
        let eingabe = try #require(entwurf.vergleichen(en))
        var heft = Lernreise()
        heft.anwenden(.profil(.luzern, 3), zeit: 1)
        let nr = heft.zieljournal.nächste("englisch-3-gruss-v1", .üben)
        let start = anwenden(&heft, nr, .beginnen, 2)
        try #require(start)
        let bestätigt = anwenden(&heft, nr, .abgeben(eingabe), 3)
        try #require(bestätigt)
        #expect(heft.zieljournal.beobachtung(nr)?.passt == true)
        let bytes = try JSONEncoder().encode(eingabe)
        #expect(!String(decoding: bytes, as: UTF8.self).contains("Hello"))
        #expect(try JSONDecoder().decode(Eingabe.self, from: bytes) == .tastatur(.ziel))
    }
}
