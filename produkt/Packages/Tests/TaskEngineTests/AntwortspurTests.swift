import Foundation
import Testing
@testable import TaskEngine

struct AntwortspurTests {
    @Test func neueWortformenSindKollisionsfreiUndNurImEigenenAuftragGueltig() throws {
        var anzahl = 0
        for (id, zusatz) in Antwortspur.wortvergleich {
            let v = try #require(Antwortspur.vorgaben[id])
            let f = try #require(Freifrage.finden(id))
            #expect(v.art == .wort && v.passend.first == zusatz.ziel)
            let bisher = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            var gesehen = Set(bisher.compactMap { Freifrage.norm($0, .wort) })
            for wort in zusatz.formen {
                let norm = try #require(Freifrage.norm(wort, .wort))
                let neu = gesehen.insert(norm).inserted
                #expect(neu)
                #expect(f.prüfen("  " + wort.uppercased() + "!") == f.prüfen(zusatz.ziel))
                #expect(f.prüfen("nicht " + wort) == .offen)
                #expect(f.prüfen(wort + " oder etwas anderes") == .offen)
                #expect(!Antwortspur.weitereForm(norm, für: "deutsch-1-laute-zusatz"))
                anzahl += 1
            }
        }
        #expect(Antwortspur.wortvergleich.count == 11 && anzahl == 32)
    }

    @Test func neueFormenHinterlassenNurDenBisherigenBefund() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        for (id, zusatz) in Antwortspur.wortvergleich {
            let f = try #require(Freifrage.finden(id))
            guard case .erkannt(let muster) = f.prüfen(zusatz.ziel) else {
                Issue.record("Grundform fehlt bei \(id)")
                continue
            }
            let vorher = try encoder.encode(Freiheft.Schritt.abgeben(muster))
            for form in zusatz.formen {
                guard case .erkannt(let wert) = f.prüfen(form), wert.passt else {
                    Issue.record("Wortform fehlt bei \(id)")
                    continue
                }
                let nachher = try encoder.encode(Freiheft.Schritt.abgeben(wert))
                #expect(nachher == vorher)
                #expect(f.schreibvergleich(form) == nil)
            }
        }
    }

    @Test func jedeAbweichendeZahlMitGegenprobeUndJedeLoesungOhne() {
        var geprüft = 0
        var ziele = 0
        for (id, v) in Antwortspur.vorgaben where v.art == .zahl {
            ziele += 1
            let ziel = Int(v.passend[0])
            #expect(Antwortspur.zahl(id, -1) == nil && Antwortspur.zahl(id, 10_000) == nil)
            #expect(Antwortspur.zahl(id, .min) == nil && Antwortspur.zahl(id, .max) == nil)
            for n in 0...9999 {
                let text = Antwortspur.zahl(id, n)
                if n == ziel {
                    #expect(text == nil)
                    continue
                }
                guard let text, text.contains(String(n)), (25...210).contains(text.count),
                      !text.contains("\n"), !text.contains("://") else {
                    Issue.record("Ungültige Zahlenspur für \(id) bei \(n)")
                    return
                }
                geprüft += 1
            }
        }
        #expect(ziele == 74 && geprüft == 739_926)
        #expect(Antwortspur.zahl("deutsch-1-laute-zusatz", 0) == nil)
        #expect(Antwortspur.zahl("unbekannt", 1) == nil)
    }

    @Test func alleProfileAlleErkanntenAbweichungenUndAlleLoesungen() throws {
        var durchgänge = 0
        var gesehen = Set<String>()
        var stellen = Set<String>()
        var arten = Set<String>()
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    let pfad = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    for f in Freifrage.angebot(pfad) {
                        let v = try #require(Antwortspur.vorgaben[f.id])
                        var h = Freiheft()
                        let id = h.nächste(f.id, ort: ort)
                        try #require(h.anwenden(id, .beginnen, ort: ort, klasse: klasse, zeit: 10) == true)
                        let b = try #require(h.letztes(f.id, ort: ort))
                        for w in v.passend + v.weitere {
                            guard case .erkannt(let befund) = f.prüfen(w), befund.passt else {
                                Issue.record("Fehlender Treffer \(f.id) · \(w)")
                                continue
                            }
                            #expect(Antwortspur(blatt: b, eingabe: w) == nil)
                            #expect(f.hinweis(befund) == nil)
                        }
                        for w in v.abweichend {
                            var kopie = h
                            let spur = try #require(Antwortspur(blatt: b, eingabe: w))
                            guard case .erkannt(let wert) = f.prüfen(w), !wert.passt else {
                                Issue.record("Kein Gegenbeleg \(f.id)")
                                continue
                            }
                            try #require(kopie.anwenden(id, .abgeben(wert), ort: ort, klasse: klasse, zeit: 20) == true)
                            let neu = try #require(kopie.letztes(f.id, ort: ort))
                            let hinweis = try #require(spur.anzeigen(auf: neu))
                            #expect(neu.darfNachfragen && neu.hilfen == 0 && neu.abgaben.count == 1)
                            #expect(!hinweis.impuls.contains(f.tipp) && !hinweis.impuls.contains(f.beispiel))
                            #expect(!neu.bericht.contains(hinweis.impuls))
                            if f.art == .zahl {
                                #expect(hinweis.stelle == nil && hinweis.impuls.contains(w))
                            } else {
                                let wort = try #require(hinweis.stelle)
                                #expect(!wort.isEmpty && f.frage.contains(wort))
                                #expect(hinweis.impuls == (v.variante[w] ?? v.impuls))
                                stellen.insert(f.id)
                            }
                        }
                        gesehen.insert(f.id)
                        arten.insert(f.fach.rawValue)
                        durchgänge += 1
                    }
                }
            }
        }
        #expect(durchgänge == 285 && gesehen.count == 147 && arten.count == 11 && stellen.count == 73)
    }

    @Test func weitereSchreibweisenSindEngAnDieFrageGebunden() throws {
        var anzahl = 0
        for (id, v) in Antwortspur.vorgaben {
            let f = try #require(Freifrage.finden(id))
            for kurz in v.weitere {
                let form = "  " + kurz.uppercased() + " ! "
                #expect(f.art == .wort)
                #expect(f.prüfen(form) == f.prüfen(v.passend[0]))
                #expect(f.prüfen("nicht " + kurz) == .offen)
                anzahl += 1
            }
        }
        #expect(anzahl == 94)
        let bibliothek = try #require(Freifrage.finden("nmg-4-gemeinde-v1"))
        #expect(bibliothek.prüfen("Bücherei") == bibliothek.prüfen("Bibliothek"))
        let ton = try #require(Freifrage.finden("musik-3-lautstaerke-v1"))
        #expect(ton.prüfen("ruhiger") == .offen)
        #expect(ton.prüfen("Bücherei") == .offen)
        #expect(ton.prüfen("lauter oder leiser") == .offen)
        let pixel = try #require(Freifrage.finden("informatik-4-pixel-v2"))
        #expect(pixel.prüfen("101") == .offen)
        #expect(pixel.prüfen("0101!") == .offen)
    }

    @Test func endungenUndRichtungenBleibenBeiUnklarerFormOhneWertung() throws {
        var anzahl = 0
        for (id, v) in Antwortspur.vorgaben where !v.erneut.isEmpty {
            let f = try #require(Freifrage.finden(id))
            for (wort, satz) in v.erneut {
                #expect(f.prüfen(wort) == .zurück(satz))
                #expect(f.prüfen("   " + wort.uppercased() + "!") == .zurück(satz))
                #expect(satz.contains("Versuch bleibt offen"))
                anzahl += 1
            }
        }
        #expect(anzahl == 9)
        let farbe = try #require(Freifrage.finden("englisch-3-farbe-v1"))
        for eingabe in ["grüner", "gruenen", "grünes"] {
            guard case .zurück(let text) = farbe.prüfen(eingabe) else {
                Issue.record("Ungesicherte Wortform bewertet")
                continue
            }
            #expect(text.contains("die … Kiste") && !text.contains("grün"))
        }
        #expect(farbe.prüfen("grau") == .offen)
        let andere = try #require(Freifrage.finden("bne-1-nochmal-v1"))
        guard case .erkannt(let passend) = andere.prüfen("gruener") else {
            Issue.record("Form zum Rahmen fehlt")
            return
        }
        #expect(passend.passt)
    }

    @Test func schreibschutzGehtImmerVorUndUnbekanntesBleibtOffen() throws {
        for (ziel, teste) in [("deutsch-1-laute-zusatz", ["Fisch", "F oder i", "iv"]),
                             ("mathematik-1-paare-zusatz", ["6 Kinder", "−1", "1,0", "12345"])] {
            var h = Freiheft()
            let id = h.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(id, .beginnen, ort: .luzern, klasse: 1, zeit: 1) == true)
            let b = try #require(h.letztes(ziel, ort: .luzern))
            for s in teste + ["", "name@example.org", "+41 79 123 45 67", String(repeating: "1", count: 81)] {
                #expect(Antwortspur(blatt: b, eingabe: s) == nil)
            }
        }
    }

    @Test func fachlicheStichprobenMitRechenwegen() throws {
        let fälle: [(String, Int, String)] = [
            ("mathematik-1-paare-zusatz", 5, "5 + 5 = 10"),
            ("ma-3-summe", 55, "435 + 55 = 490"),
            ("ma-5-teilen", 42, "54 Fotos"),
            ("ma-5-reihen", 0, "21 + 14 + 0 = 35"),
            ("ma-6-mittelwert", 9, "1 Weg ist kürzer"),
            ("ma-6-preise", 17, "Fr. 183"),
            ("nmg-6-versuchgrenze-v1", 2, "× 8 = 32"),
            ("informatik-6-bedingung-v1", 21, "Auch B lässt sie durch"),
            ("bne-6-konflikt-v1", 24, "64"),
            ("musik-6-tempozahl-v2", 25, "schon früher"),
            ("gestalten-5-vertiefung-film-v1", 11, "Marke 26"),
            ("technik-6-test-v1", 70, "7 cm"),
            ("sport-4-zeit-v1", 25, "52 Sekunden"),
            ("sport-6-vertiefung-folge-v1", 11, "auf 4")
        ]
        for (id, n, erwartung) in fälle {
            let text = try #require(Antwortspur.zahl(id, n))
            #expect(text.contains(erwartung), "\(id) · \(text)")
        }
    }

    @Test func nurPassendeTextbindungenErlaubt() throws {
        let daten = Data(Antwortspur.inhalt.utf8)
        let liste = try #require(JSONSerialization.jsonObject(with: daten) as? [[String: Any]])
        #expect(Antwortspur.lesen(daten).count == 147)
        for (feld, wert) in [("stelle", "fremder Text" as Any), ("frage", "Andere Frage"),
                             ("passend", ["0"]), ("abweichend", ["0"]), ("weitere", ["Hallo"]),
                             ("impuls", "Eine Wortspur"), ("variante", ["X": "falsch"])] {
            var falsch = liste
            falsch[0][feld] = wert
            let data = try JSONSerialization.data(withJSONObject: falsch)
            #expect(Antwortspur.lesen(data).isEmpty)
        }
        let idx = try #require(liste.firstIndex { $0["abschnitt"] as? String == "deutsch-1-laute-zusatz" })
        var falsch = liste
        falsch[idx]["weitere"] = ["I!"]
        let data = try JSONSerialization.data(withJSONObject: falsch)
        #expect(Antwortspur.lesen(data).isEmpty)
    }

    @Test func kommaFehltOderStehtHinterDerKonjunktion() throws {
        let ziel = "deutsch-5-bezug-v1"
        let f = try #require(Freifrage.finden(ziel))
        for (eingabe, text) in [("Wir warten weil der Bus Verspätung hat.", "fehlt"),
                                ("Wir warten weil, der Bus Verspätung hat.", "nach «weil»")] {
            var h = Freiheft()
            let id = h.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(id, .beginnen, ort: .luzern, klasse: 5, zeit: 10) == true)
            let b = try #require(h.letztes(ziel, ort: .luzern))
            let spur = try #require(Antwortspur(blatt: b, eingabe: eingabe))
            guard case .erkannt(let a) = f.prüfen(eingabe) else { Issue.record("Komma"); return }
            try #require(h.anwenden(id, .abgeben(a), ort: .luzern, klasse: 5, zeit: 20) == true)
            let neu = try #require(h.letztes(ziel, ort: .luzern))
            let hinweis = try #require(spur.anzeigen(auf: neu))
            #expect(hinweis.impuls.contains(text) && hinweis.stelle == "fehlenden Komma")
        }
    }
}
