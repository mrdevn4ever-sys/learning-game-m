import Foundation
import Testing
import TaskEngine

/// Die zweite Aufgabe wechselt jeweils die Ausgangslage. Prüfen, dass
/// die Vergleichshilfe mit den neuen Angaben tatsächlich lösbar ist.
struct StationswechselTests {
    @Test func wochenzahlBrauchtVollstaendigeTageslisten() throws {
        let s = try #require(Lernstation.finden("MI.1.2.e"))
        #expect(s.befund?.contains("23, 17 und 30") == true)
        #expect(s.frage.contains("80 Starts") && s.frage.contains("63 gestartete"))
        #expect(s.lesen("Die Liste des Zählteams.") == .wort(s.richtig))
        #expect(s.wechsel.contains("fehlen die Daten eines ganzen Tages"))
        #expect(s.wechsel.contains("farbiger Bericht enthält alle datierten Tageslisten"))
        #expect(s.pruefen.contains("datierten Listen im farbigen Bericht"))
        #expect(s.pruefen.contains("alle Tage der Woche") && s.pruefen.contains("Farbe ist kein Beweis"))
        #expect(!s.pruefen.contains("Bücher") && !s.pruefen.contains("Starts"))
    }

    @Test func gleicheGesamtzahlBeiVertauschterBuendelgroesse() throws {
        let s = try #require(Lernstation.finden("MA.1.A.4.e"))
        #expect(s.auftrag.contains("32 Hefte") && s.beispiel.contains("4 · 8 = 32"))
        #expect(s.frage.contains("45 Hefte") && s.frage.contains("je neun"))
        #expect(s.lesen(String(45 / 9)) == .zahl(.passend))
        #expect(s.wechsel.contains("45 Hefte") && s.wechsel.contains("je neun und zu je fünf"))
        for grösse in [9, 5] {
            let anzahl = 45 / grösse
            #expect(anzahl * grösse == 45)
            #expect(s.pruefen.contains("\(anzahl) · \(grösse) = 45"))
        }
    }

    @Test func neueRundeAendertAnzahlDerBonuskarten() throws {
        let s = try #require(Lernstation.finden("MA.1.A.4.h"))
        #expect(s.auftrag.contains("3 · (x + 2) = 27"))
        let proPäckli = 27 / 3 - 2
        #expect(s.beispiel.contains("3 · (\(proPäckli) + 2) = 27"))
        #expect(s.frage.contains("4 · (x + 3) = 36"))
        #expect(s.lesen(String(36 / 4 - 3)) == .zahl(.passend))
        #expect(s.wechsel.contains("neuen Runde") && s.wechsel.contains("insgesamt zwei Bonuskarten"))
        #expect(s.wechsel.contains("3 · x + 2 = 26"))
        let neu = (26 - 2) / 3
        #expect(3 * neu + 2 == 26)
        #expect(s.pruefen.contains("nur einmal") && s.pruefen.contains("3 · \(neu) + 2 = 26"))
    }

    @Test func trommelpunktVerschiebtNurDenGemeinsamenEinsatz() throws {
        let s = try #require(Lernstation.finden("MU.4.B.1.1e"))
        #expect(s.frage.contains("Flöte") && s.lesen("Beide spielen auf drei.") == .wort(s.richtig))
        #expect(s.wechsel.contains("Trommel und Rassel nur auf vier zusammen"))
        #expect(s.wechsel.contains("Auf acht spielt nur die Rassel"))
        let motiv = try #require(s.motiv)
        let klänge = Set(motiv.enumerated().compactMap { i, ton in ton == "-" ? nil : i + 1 })
        var trommel: Set<Int> = [1, 4, 6]
        let rassel: Set<Int> = [2, 4, 5, 8]
        #expect(trommel.union(rassel) == klänge && trommel.intersection(rassel) == [4])
        #expect(s.pruefen.contains("Trommelpunkt von vier nach acht"))
        trommel.remove(4)
        trommel.insert(8)
        #expect(trommel.union(rassel) == klänge && trommel.intersection(rassel) == [8])
        #expect(s.pruefen.contains("Auf vier spielt jetzt nur die Rassel"))
    }

    @Test func zweiAchtelUndEineTrioleFuellenJeEinenGrundschlag() throws {
        let s = try #require(Lernstation.finden("MU.6.A.1.1g"))
        #expect(s.wissen.contains("einen ganzen Schlag") && s.wissen.contains("wie eine Viertelnote"))
        #expect(s.frage.contains("Zwei normale Achtel") && s.lesen("Drei Töne.") == .wort(s.richtig))
        #expect(s.wechsel.contains("eins und vier je eine Triole") && s.wechsel.contains("je zwei"))
        #expect(s.pruefen.contains("drei, zwei, zwei und drei Silben"))
        // In Sechsteln eines Schlags dauern Achtel drei und Triolentöne zwei Einheiten.
        let silben = [3, 2, 2, 3]
        let dauern = silben.map { n in n * (n == 3 ? 2 : 3) }
        #expect(dauern == [6, 6, 6, 6])
        #expect(s.pruefen.contains("Alle vier Felder dauern gleich lang"))
    }
}
