import Foundation
import TaskEngine
import Testing

struct ReiseVertiefungTests {
    @Test func jedeKlasseBekommtDreiNeueKartenJeFach() {
        let fächer: Set<Reisefach> = [.musik, .gestalten, .technik, .sport, .informatik, .nmg]
        let neu = ReiseVertiefung.alle
        let gesamt = ReiseKarten.alle + neu
        #expect(Set(gesamt.map(\.id)).count == gesamt.count)
        #expect(Set(gesamt.map(\.frage)).count == gesamt.count)
        #expect(neu.count == fächer.count * 6 * 3)
        for fach in fächer {
            for stufe in 1...6 {
                let runde = neu.filter { $0.fach == fach && $0.stufe == stufe }
                #expect(runde.count == 3)
                for kanton in Reisekanton.allCases {
                    #expect(kanton.fächer(stufe: stufe).contains(fach))
                }
            }
        }
    }

    @Test func antwortenUndHilfenSindEigenstaendig() throws {
        let alle = ReiseVertiefung.alle
        #expect(Set(alle.map(\.tipp)).count == alle.count)
        #expect(Set(alle.map(\.grund)).count == alle.count)
        for karte in alle {
            #expect(karte.id.hasPrefix("\(karte.fach.rawValue)-\(karte.stufe)-vertiefung-"))
            #expect(karte.id.hasSuffix("-v1"))
            #expect(karte.antworten.count == 3)
            try #require(karte.antworten.indices.contains(karte.richtig))
            let texte = [karte.frage, karte.tipp, karte.grund] + karte.antworten
            let normalisiert = texte.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            #expect(texte == normalisiert)
            #expect(!texte.contains(""))
            #expect(Set(texte.map { $0.lowercased() }).count == texte.count)
            let ziel = karte.antworten[karte.richtig].lowercased()
            #expect(!karte.tipp.lowercased().contains(ziel))
        }
    }

    @Test func loesungenDerErgaenzungenZuOffenenFachbezuegen() throws {
        let erwartungen = [
            "musik-1-vertiefung-klangspur-v1": "Lang, kurz",
            "musik-5-vertiefung-dynamik-v1": "Gleich schnell und immer sanfter",
            "musik-6-vertiefung-puls-v1": "Das Verhältnis von kurz zu lang",
            "musik-6-vertiefung-vergleich-v1": "Zwei verschiedene Stimmen erklingen gleichzeitig.",
            "gestalten-2-vertiefung-fenster-v1": "Den Mond hinter das Loch kleben",
            "gestalten-6-vertiefung-berge-v1": "Die graue Kette",
            "gestalten-6-vertiefung-plakate-v1": "Weisses Boot auf Schwarz und hellgelbes Boot auf Dunkelblau",
            "technik-3-vertiefung-saum-v1": "Ein Stück unter der Markierung",
            "technik-3-vertiefung-bruecke-v1": "Ein Pfeiler bis zur Fahrbahn",
            "technik-5-vertiefung-stoff-v1": "Beide Öffnungen zu den Spitzen",
            "technik-5-vertiefung-bank-v1": "Eine feste Strebe quer von Ecke zu Ecke",
            "technik-6-vertiefung-verschnitt-v1": "Die langen schrägen Kanten aneinanderlegen",
            "sport-1-vertiefung-ball-v1": "Viele kleine Stupser",
            "sport-1-vertiefung-treffer-v1": "Der Ball durch die Mitte",
            "sport-2-vertiefung-fangen-v1": "Sie fängt die anderen.",
            "sport-3-vertiefung-stab-v1": "Die Hand zur Übergabe bereithalten",
            "sport-3-vertiefung-foto-v1": "Die am Tor mit je einem Baum links und rechts",
            "sport-4-vertiefung-duett-v1": "Beide starten die Drehung beim ersten Schlag.",
            "sport-5-vertiefung-akzent-v1": "Gross, klein, klein, klein",
            "sport-6-vertiefung-felder-v1": "Zwei Felder mit je einem Spiel einrichten",
            "sport-6-vertiefung-folge-v1": "Beim Schlussklang anhalten und die Pose halten",
            "informatik-1-vertiefung-kisten-v1": "Zum blauen Stern",
            "informatik-3-vertiefung-werbung-v1": "Lust auf ihr Brot wecken",
            "informatik-4-vertiefung-raster-v1": "Null, eins, null",
            "nmg-4-vertiefung-bohnen-v1": "Der trockenen Bohne könnte Wasser fehlen."
        ]
        #expect(erwartungen.count == 25)
        for (id, lösung) in erwartungen {
            let karte = try #require(ReiseVertiefung.alle.first { $0.id == id })
            try #require(karte.antworten.indices.contains(karte.richtig))
            #expect(karte.antworten[karte.richtig] == lösung)
        }
    }
}
