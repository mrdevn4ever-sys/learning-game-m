import Testing
import TaskEngine

struct BruchhinweisTests {
    private typealias Schritt = Bruchwerkstatt.Schritt

    private func schritt(_ text: String, _ i: Int) throws -> Schritt {
        let aufgabe = try Bruchwerkstatt(text)
        try #require(aufgabe.schritte.indices.contains(i))
        return aufgabe.schritte[i]
    }

    @Test func verschiedeneErsteSchritteZurGleichenAufgabe() throws {
        let n = try schritt("1/4 + 1/3", 0)
        for (text, teil) in [("7", "zusammengezählt"), ("6", "Rest 2"), ("9", "Rest 1"),
                             ("24", "kleinere"), ("0", "positive Zahl"), ("−12", "positive Zahl")] {
            #expect(n.prüfe(text) == .anders)
            #expect(n.hinweis(zu: text).contains(teil))
        }
        #expect(n.hinweis(zu: "12").contains("Dein Schritt stimmt"))
        let gleich = try schritt("1/2 + 1/2", 0)
        #expect(gleich.hinweis(zu: "4").contains("kleinere"))
        let passt = try schritt("1/3 + 1/6", 0)
        #expect(passt.prüfe("6") == .passt)
        #expect(!passt.hinweis(zu: "6").contains("kleinere"))
    }

    @Test func erweiternUndVorzeichen() throws {
        let obenzahl = try schritt("1/4 + 1/3", 1)
        for (text, teil) in [("1", "alte Zahl"), ("12", "steht unten"), ("9", "Betrag"),
                             ("−3", "Vorzeichen"), ("4", "mal 3")] {
            #expect(obenzahl.prüfe(text) == .anders)
            #expect(obenzahl.hinweis(zu: text).contains(teil))
        }
        let negativ = try schritt("−1/4 + 1/3", 1)
        #expect(negativ.hinweis(zu: "3").contains("Vorzeichen"))
        #expect(negativ.prüfe("-3") == .passt)
        let z = try schritt("1/4 + 1/3", 3)
        #expect(z.hinweis(zu: "-1").contains("anderen Rechenzeichen"))
        #expect(z.hinweis(zu: "12").contains("Einteilung"))
        #expect(z.hinweis(zu: "8").contains("4 Schritte nach rechts"))
        #expect(try schritt("1/5 − 1/5", 1).hinweis(zu: "4").contains("einen Schritt nach links"))
        #expect(try schritt("1/5 − (−1/5)", 1).hinweis(zu: "4").contains("einen Schritt nach rechts"))
        #expect(try schritt("1/5 + 0/5", 1).hinweis(zu: "4").contains("null Schritten"))
    }

    @Test func gleichwertigAberNochNichtGekuerzt() throws {
        let k = try schritt("1/8 + 5/8", 2)
        #expect(k.prüfe("3/4") == .passt)
        for (antwort, teiler) in [("6/8", 2), ("9/12", 3), ("75/100", 25), ("300/400", 100)] {
            #expect(k.prüfe(antwort) == .kürzen)
            #expect(k.hinweis(zu: antwort).contains("beide durch \(teiler) teilen"))
        }
        for (wert, teil) in [("6/4", "Zähler"), ("3/8", "Nenner"), ("2/3", "über Kreuz")] {
            #expect(k.prüfe(wert) == .anders)
            #expect(k.hinweis(zu: wert).contains(teil))
        }
        let null = try schritt("1/4 - 1/4", 2)
        #expect(null.hinweis(zu: "0/7").contains("beide durch 7"))
        #expect(null.prüfe("0") == .passt)
        let negativ = try schritt("1/8 − 7/8", 2)
        #expect(negativ.hinweis(zu: "−9/12").contains("beide durch 3"))
    }

    @Test func produktKehrwertUndVergleichen() throws {
        let mal = try Bruchwerkstatt("2/3 × (−3/4)")
        #expect(mal.schritte[0].hinweis(zu: "7").contains("Summe"))
        #expect(mal.schritte[0].hinweis(zu: "5").contains("unteren Zahlen"))
        #expect(mal.schritte[1].hinweis(zu: "6").contains("negativen Zahl"))
        #expect(mal.schritte[1].hinweis(zu: "-5").contains("oberen Zahlen"))
        #expect(try schritt("0/3 × 1/2", 1).hinweis(zu: "2").contains("Faktor ist null"))
        let k = try schritt("−4/5 ÷ (−6/8)", 0)
        #expect(k.hinweis(zu: "−3/4").contains("Tausche"))
        #expect(k.hinweis(zu: "4/3").contains("Vorzeichen"))
        #expect(k.hinweis(zu: "−6/7").contains("Multipliziere"))
        #expect(k.prüfe("−4/3") == .passt)
        #expect(k.hinweis(zu: "−8/6").contains("beide durch 2"))
        let gleich = try schritt("1/2 ? 3/6", 2)
        #expect(gleich.hinweis(zu: ">").contains("dieselbe Zahl"))
        let kleiner = try schritt("−3/6 ? −2/6", 1)
        #expect(kleiner.hinweis(zu: ">").contains("Zahlengeraden"))
        #expect(kleiner.hinweis(zu: "=").contains("Zähler"))
        #expect(kleiner.prüfe("<") == .passt)
    }

    @Test func keineEingaberesteOderUngeprueftenBestaetigungen() throws {
        for text in ["1/4 + 1/3", "7/9 − 3/4", "2/3 × 3/2", "1/2 ÷ (−1/4)", "3/4 ? 2/4"] {
            for s in try Bruchwerkstatt(text).schritte {
                #expect(s.hinweis(zu: s.antwort).contains("Dein Schritt stimmt"))
                for unklar in [" ", "Mond", "jemand@example.invalid", "1/0", "5x2", "3..4",
                               String(repeating: "9", count: 65)] {
                    let antwort = s.hinweis(zu: unklar)
                    #expect(s.prüfe(unklar) == (unklar == " " ? .leer : .ungültig))
                    #expect(!antwort.contains("stimmt"))
                    if unklar != " " { #expect(!antwort.contains(unklar)) }
                }
            }
        }
    }
}
