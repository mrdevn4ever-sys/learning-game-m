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
}
