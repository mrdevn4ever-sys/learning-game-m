import Foundation
import Testing
@testable import TaskEngine

struct LesartenTests {
    private static let suche = Lernsuche(kanton: .luzern, stufe: 6)

    private func rechnung(_ text: String) throws -> Lernsuche.Rechenweg {
        let antwort = Self.suche.frage(text)
        guard case .rechnung(let r) = antwort else {
            throw Fehler.keineRechnung
        }
        return r
    }
    private enum Fehler: Error { case keineRechnung }

    @Test func schutzsignalGehtAktualitaetUndKontaktVor() {
        for text in [
            "Meine Freundin wird gerade geschlagen", "Mein Bruder wird geschubst",
            "Du wirst gerade getreten", "Ein Mädchen wurde verfolgt",
            "Ich habe gerade eine Batterie gegessen", "Mein Kind hat eine Knopfzelle runtergeschluckt",
            "Meine Freundin wird gerade geschlagen 12345", "Mein Freund wird gehauen @"
        ] {
            let fund = Self.suche.auskunft(text)
            #expect(fund.antwort == .hilfe)
            #expect(fund.faden == nil && fund.sprache.isEmpty && fund.stellen.isEmpty)
            #expect(Lernsuche.schreibschutz([text]) == .hilfe)
        }
        for text in ["Wie funktioniert eine Batterie?", "Unsere Mannschaft wurde geschlagen",
                     "Ich habe heute Brot gegessen", "Ein Kind wird morgen abgeholt"] {
            #expect(Self.suche.frage(text) != .hilfe)
        }
    }

    @Test func nurDieVollstaendigeKartenfrageIstEineAusnahme() {
        for n in ["1:25000", "1 : 25 000", "1:25’000", "1:25'000"] {
            let text = "Was bedeutet ein Massstab von \(n)?"
            let fund = Self.suche.auskunft(text)
            #expect(fund.faden?.karte?.id == "karte-massstab")
        }
        for text in ["Meine Nummer ist 1:25000", "Was bedeutet ein Massstab von 1:25000? Anna",
                     "Was bedeutet ein Massstab von 1:25000? 0790123456", "Was bedeutet ein Massstab von 1:25001?"] {
            let fund = Self.suche.auskunft(text)
            #expect(fund.antwort == .persönlich)
            #expect(fund.faden == nil && fund.stellen.isEmpty)
        }
    }

    @Test func artikelWechseltDieBedeutung() {
        for (text, titel) in [
            ("Wie heisst der Morgen auf Englisch?", "morning — der Morgen"),
            ("Wie heisst der Morgen auf Französisch?", "le matin — der Morgen"),
            ("Wie heisst morgen auf Englisch?", "tomorrow — morgen"),
            ("Wie heisst morgen auf Französisch?", "demain — morgen"),
            ("Wie heisst die Bitte auf Englisch?", "a request — eine Bitte"),
            ("Wie heisst bitte auf Englisch?", "please — bitte")
        ] {
            guard case .gefunden(let fund) = Self.suche.frage(text) else {
                Issue.record("Kein eindeutiger Treffer für \(text)")
                continue
            }
            #expect(fund.titel == titel)
            #expect(fund.quelle.contains(fund.lektion.id))
        }
        #expect(Lernsuche(kanton: .bern, stufe: 3).frage("Wie heisst der Morgen auf Englisch?") == .unbekannt)
    }

    @Test func bruchUndGanzeGruppenSindGetrennteFragen() throws {
        let b = try rechnung("Was ist 1/2?")
        #expect(b.lesart == .bruch)
        #expect(Lernsuche.Rechenweg.brauchtAuswahl(" 1/2 "))
        #expect(Lernsuche.Rechenweg.brauchtAuswahl("12:30"))
        #expect(!Lernsuche.Rechenweg.brauchtAuswahl("12 ÷ 30"))
        #expect(!Lernsuche.Rechenweg.brauchtAuswahl("Zu lang " + String(repeating: "1", count: 601)))
        #expect(b.original == "1/2")
        #expect(b.andereErklärung?.contains("0,5") == true)
        for text in ["0,5", "0.50", "2/4", "2 / 4", "1/2", "500/1000"] {
            #expect(b.andereAntwort(text) == true)
        }
        #expect(b.andereAntwort("1/3") == false)
        #expect(b.andereAntwort("0.499999999999") == false)
        #expect(b.passt("0 Rest 1"))
        #expect(!b.passt("0,5"))
        for text in ["", "1/0", "0,5,0", "1//2", "0.", "-1", "0 5", "12/3/4", "0,1234567890123",
                     "0,5" + String(repeating: " ", count: 62)] {
            #expect(b.andereAntwort(text) == nil)
        }
    }

    @Test func periodischeBruecheGrosseWerteUndNull() throws {
        let drittel = try rechnung("3/9")
        #expect(drittel.andereErklärung?.contains("1/3") == true)
        #expect(drittel.andereAntwort("0,333333333333") == false)
        #expect(drittel.andereAntwort("333333333333/999999999999") == true)
        let fein = try rechnung("1/512")
        #expect(fein.andereAntwort("0,001953125") == true)
        #expect(fein.andereErklärung?.contains("0,001953125") == true)
        let gross = try rechnung("999/1")
        #expect(gross.andereAntwort("999999999999,999999999999") == false)
        #expect(gross.andereAntwort("999,000000000000") == true)
        let null = try rechnung("0/27")
        #expect(null.andereAntwort("0") == true)
        let ungültig = try rechnung("1/0")
        #expect(ungültig.lesart == nil && ungültig.andereAntwort("0") == nil)
    }

    @Test func uhrzeitUndDivisionMitRest() throws {
        for (zeit, minuten, danach) in [("12:30", 30, "13:00"), ("23:59", 1, "00:00"), ("8:05", 55, "09:00"), ("00:00", 60, "01:00")] {
            let r = try rechnung(zeit)
            #expect(r.lesart == .zeit)
            #expect(r.andereAntwort("\(minuten) Minuten") == true)
            #expect(r.andereAntwort("0") == false)
            #expect(r.andereErklärung?.contains(danach) == true)
        }
        for text in ["72:8", "12 : 30", "24:01", "5:60", "12 ÷ 30", "5 + 3"] {
            let r = try rechnung(text)
            #expect(r.lesart == nil && r.andereErklärung == nil)
        }
    }

    @Test func eingabehinweisOhneFremdeRechnung() throws {
        for aufgabe in ["8+4", "415−9"] {
            let s = try #require(Zahlenhilfe(aufgabe)?.schritte(.direkt)?.first)
            for text in ["", " ", "\n", "\u{00a0}"] {
                guard case .offen(let p) = s.prüfen(text) else {
                    Issue.record("Leere Eingabe gewertet")
                    continue
                }
                #expect(p.art == .eingabe && p.nurHinweis)
                #expect(p.prüfen("405") == nil && p.prüfen("0") == nil)
            }
        }
    }

    @Test func zahlendreherImKleinenZahlenraum() throws {
        for (aufgabe, falsch, ziel, probe) in [("8+4", "21", 12, 13), ("8+5", "31", 13, 14),
                                              ("4−17", "−31", -13, 14), ("12+8", "2", 20, 13)] {
            let s = try #require(Zahlenhilfe(aufgabe)?.schritte(.direkt)?.first)
            guard case .abweichung(_, let p) = s.prüfen(falsch) else {
                Issue.record("Stellenwertfrage fehlt")
                continue
            }
            #expect(p.art == .stellenwert && !p.nurHinweis)
            #expect(p.frage.contains("Zehner") && !p.frage.contains("Hunderter"))
            #expect(p.prüfen(String(probe)) == true)
            #expect(p.prüfen(String(abs(ziel))) == false)
            #expect(p.prüfen(String(ziel)) == false)
        }
    }

    @Test func kleineEingabeprobeBrauchtKeineHunderter() throws {
        let s = try #require(Zahlenhilfe("3+4")?.schritte(.direkt)?.first)
        guard case .offen(let p) = s.prüfen("A") else {
            Issue.record("Eingabeprobe fehlt")
            return
        }
        #expect(!p.nurHinweis)
        #expect(p.prüfen("5") == true)
        #expect(p.prüfen("7") == false)
    }

    @Test func trennzeichenUnabhaengigVomRandInSucheUndAuftrag() throws {
        var blatt = Hausblatt(kanton: .luzern, klasse: 6)
        for text in ["12:30 ?", "Was ist 12:30 = ?", " 12:30 =", "Wie viel ist   12:30 ?"] {
            let w = try rechnung(text)
            #expect(w.lesart == .zeit && w.original == "12:30")
            blatt.auftrag = text
            #expect(blatt.lesart == w && Lernsuche.Rechenweg.direkt(text) == nil)
        }
        // Jedes Minutenfeld eines Tages. Die Lösung zur Zeitwahl folgt
        // aus dem Abstand zur nächsten Stundenmarke, auch um Mitternacht.
        for minute in 0..<1440 {
            let m = minute % 60
            let ziffern = m < 10 ? "0\(m)" : "\(m)"
            let w = try #require(Lernsuche.Rechenweg.mehrdeutig("\(minute / 60):\(ziffern) = ?"))
            let ziel = (minute / 60 + 1) * 60 - minute
            #expect(w.lesart == .zeit && w.andereAntwort(String(ziel)) == true)
            #expect(w.andereAntwort(String(ziel - 1)) == false)
        }
        let zeit = try rechnung("12:00 ?")
        #expect(zeit.lesart == .zeit && zeit.lösung == nil)
        let teilen = try rechnung("12 : 30 ?")
        #expect(teilen.lesart == nil && teilen.lösung == "0 Rest 12")
    }

    @Test func gleichwertigeBruchzeichenUndGrosseNenner() throws {
        for text in ["½", "1/2", "1⁄2", "1∕2"] {
            let w = try rechnung(text)
            #expect(w.lesart == .bruch && w.andereAntwort(text) == true)
            #expect(w.andereAntwort("¾") == false && w.andereAntwort("1½") == nil)
        }
        for (text, lösung) in [("1/1’000", "0,001"), ("1/1000", "0,001"), ("1/8192", "0,0001220703125"),
                               ("1/524'288", "0,0000019073486328125")] {
            let w = try rechnung(text)
            #expect(w.lesart == .bruch && w.andereAntwort(lösung) == true)
            #expect(w.andereErklärung?.contains(lösung) == true)
            #expect(Lernsuche.Rechenweg.direkt(text) == nil)
            var b = Hausblatt(kanton: .bern, klasse: 4)
            b.auftrag = text
            #expect(b.lesart == w)
        }
        // Alle Nenner mit endlicher Darstellung bis zur Eingabegrenze.
        // Erweitere mit den fehlenden Zweiern oder Fünfern auf eine
        // Zehnerpotenz. Dieser Vergleich führt keine schriftliche Division aus.
        var geprüft = 0
        for zwei in 0...19 {
            for fünf in 0...8 {
                let n = (0..<fünf).reduce(1 << zwei) { v, _ in v * 5 }
                guard (2...999_999).contains(n) else { continue }
                let zahl = Zahlenhilfe.schreiben(n)
                let w = try #require(Lernsuche.Rechenweg.mehrdeutig("1/" + zahl))
                let stellen = max(zwei, fünf)
                let faktor = (fünf..<stellen).reduce(1 << (stellen - zwei)) { v, _ in v * 5 }
                let komma = "0," + String(repeating: "0", count: stellen - String(faktor).count) + String(faktor)
                #expect(w.andereAntwort(komma) == true && w.andereErklärung?.contains(komma) == true, "\(zahl) · \(komma)")
                #expect(w.andereAntwort(String(komma.dropLast()) + "0") == false)
                geprüft += 1
            }
        }
        #expect(geprüft == 98)
        let gross = try rechnung("1’000/2")
        #expect(gross.andereAntwort("1’000/2") == true && gross.andereAntwort("1 000/2") == nil)
        #expect(Lernsuche.Rechenweg.unklarerZähler("1 123/250") && !Lernsuche.Rechenweg.unklarerZähler("1 123/250 @"))
        #expect(Lernsuche.Rechenweg.direkt("1 123/250") == nil)
        for text in ["1½", "1 1/4", "1 123/250", "1/2/3", "12:30 Uhr", "½½", "1/0000"] {
            #expect(!Lernsuche.Rechenweg.brauchtAuswahl(text))
        }
    }

    @Test func derVergleichWirdNichtZurLeerenKartenauswahl() throws {
        for text in ["Vergleiche 1/2 und 3/4", "Vergleiche 1/2 mit 3/4", "Vergleiche ½ mit ¾?"] {
            let werk = try Bruchwerkstatt(text)
            #expect(werk.art == .vergleichen)
            for kanton in Reisekanton.allCases {
                let f = Lernsuche(kanton: kanton, stufe: 4).auskunft(text)
                #expect(f.antwort == .unbekannt && f.vergleich == nil && f.faden == nil && f.bild == nil)
            }
        }
        for text in ["Vergleiche 1/0 mit 2/3", "1/2 mit 3/4", "Vergleiche 1/2 mit 1/3 + 5", "Vergleiche 1/2 mit 3/4 @"] {
            #expect((try? Bruchwerkstatt(text)) == nil)
        }
        #expect(Bruchwerkstatt.vergleichsfehler("Vergleiche 1/2 mit 1/0") == .nennerNull)
        #expect(Bruchwerkstatt.vergleichsfehler("Vergleiche 1/2 mit 3/25") == .zuGross)
        #expect(Bruchwerkstatt.vergleichsfehler("Vergleiche 1/2 mit 1/0 @") == nil)
        #expect(Self.suche.auskunft("Vergleiche 1/2 mit 1/0").vergleich == nil)
        let null = try Bruchwerkstatt("0 × -1/2")
        #expect(null.schritte.contains(where: { $0.tipp.contains("ergibt das null") }))
        #expect(Self.suche.auskunft("Vergleiche Radius mit Durchmesser").vergleich?.eindeutig == true)
        #expect(Self.suche.auskunft("Vergleiche 1/4 und 1/3").faden?.seite?.art == .bruchvergleich)
    }

    @Test func grosseRechnungUndKontaktschutzTeilenDieEingabegrenze() throws {
        for text in ["1’000 + 7", "1000+7", "1 000 + 7"] {
            let weg = try rechnung(text)
            #expect(weg.lösung == "1007" && weg.passt("1'007"))
            #expect(Lernsuche.Rechenweg.direkt(text)?.ergebnis == "1'007")
        }
        for text in ["12345+1", "1234-5678", "1234/5678", "079 000 00 00", "1/23456"] {
            #expect(Self.suche.frage(text) == .persönlich)
            #expect(Lernsuche.Rechenweg.direkt(text) == nil && Lernsuche.Rechenweg.mehrdeutig(text) == nil)
        }
    }

    @Test func gruppenUndRestAlsEinzelneFelder() throws {
        let r = try rechnung("35:6")
        #expect(r.prüfen(gruppen: "5", rest: "5") == .passt)
        #expect(r.prüfen(gruppen: "5", rest: "") == .restFehlt)
        #expect(r.prüfen(gruppen: "5", rest: "6") == .restZuGross)
        #expect(r.prüfen(gruppen: "5 Rest 5", rest: "") == .restForm)
        #expect(r.prüfen(gruppen: "", rest: "5") == .restForm)
        #expect(r.prüfen(gruppen: "5", rest: "").meldung(getrennt: true).contains("Feld"))
        #expect(r.prüfen(gruppen: "5", rest: "Rest 5").meldung(getrennt: true).contains("jedes Feld"))
        #expect(r.prüfen("5").meldung(getrennt: false).contains("Wort"))
        let ohne = try rechnung("42:6")
        #expect(ohne.prüfen(gruppen: "7", rest: "") == .passt)
    }
}
