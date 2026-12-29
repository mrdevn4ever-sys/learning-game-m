import Foundation
import Testing
@testable import TaskEngine

struct FreifrageTests {
    @Test func farbeStandUndLiftHabenAlleBenoetigtenAngaben() throws {
        let schild = try #require(Freifrage.finden("technik-1-stoff-v1"))
        let lift = try #require(Freifrage.finden("gestalten-5-vertiefung-film-v1"))
        let farbe = try #require(Freifrage.finden("englisch-3-farbe-v1"))
        #expect(schild.frage.contains("gleich gross") && schild.frage.contains("Kästchen"))
        #expect(lift.frage.contains("1, 2, 3") && lift.frage.contains("gleichen Abständen"))
        #expect(farbe.frage.contains("Farbe allein") && farbe.frage.contains("die … Kiste"))
        let schritt = (22 - 6) / (5 - 1)
        for (frage, lösungen) in [(schild, ["Tim"]), (lift, [String(6 + schritt)]),
                                  (farbe, ["Grün", "gruen", "grüne", "gruene"])] {
            for text in lösungen {
                guard case .erkannt(let b) = frage.prüfen(text) else {
                    Issue.record("Erwartete Antwort nicht erkannt")
                    continue
                }
                #expect(b.passt && frage.gültig(b))
            }
        }
        for (frage, antwort) in [(schild, "Pia"), (lift, "4"), (farbe, "gelbe")] {
            guard case .erkannt(let b) = frage.prüfen(antwort) else {
                Issue.record("Gegenbeispiel nicht erkannt")
                continue
            }
            #expect(!b.passt && frage.hinweis(b) != nil)
        }
    }

    @Test func alleZieleBeiderKantoneUndDieZugehoerigenLernseiten() throws {
        var alle = Set<String>()
        var anzahl = 0
        for ort in Reisekanton.allCases {
            var bezüge = Set<String>()
            var seiten = Set<String>()
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    anzahl += 1
                    let p = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    let fragen = Freifrage.angebot(p)
                    #expect(fragen.map(\.id) == p.abschnitte.map(\.id))
                    for (a, f) in zip(p.abschnitte, fragen) {
                        #expect(f.klasse == klasse && f.fach == fach && a.lektionen.contains(f.seite))
                        #expect(!Modulfrage.familie(f.id).contains { $0.karte.frage == f.frage })
                        #expect(bezüge.insert(f.id).inserted)
                        for seite in a.lektionen {
                            #expect(Freifrage.zumThema(seite, ort: ort) == f)
                            seiten.insert(seite.id)
                        }
                    }
                }
            }
            #expect(bezüge.count == (ort == .luzern ? 142 : 143))
            #expect(seiten.count == 378)
            alle.formUnion(bezüge)
        }
        #expect(anzahl == 120)
        #expect(alle == Set(Freifrage.alle.keys) && alle.count == 147)
    }

    @Test func alleSchluesselUndTypischenAbweichungenErgebenGetrennteHinweise() throws {
        let inhalte = try JSONDecoder().decode([Freifrage.Inhalt].self, from: Data(Freifrage.inhalt.utf8))
        var passend = 0
        var anders = 0
        for d in inhalte {
            let f = try #require(Freifrage.finden(d.abschnitt))
            for w in d.passend + d.abweichend {
                let stimmt = d.passend.contains(w)
                guard case .erkannt(let b) = f.prüfen(" " + w + "\n") else {
                    Issue.record("Fehlender Vergleich für \(f.id), \(w)")
                    continue
                }
                #expect(f.gültig(b) && b.passt == stimmt)
                #expect(f.hinweis(b) == (stimmt ? nil : d.hinweis))
                if stimmt { passend += 1 } else { anders += 1 }
            }
            #expect(f.auflösung.contains(d.grund))
            for w in ["", "    ", "ich heisse Test", "12345", "x@x.ch", "www.beispiel.ch", String(repeating: "ö", count: 81)] {
                guard case .zurück = f.prüfen(w) else {
                    Issue.record("Unzulässige Eingabe zugelassen bei \(d.abschnitt)")
                    continue
                }
            }
        }
        #expect(passend == 345 && anders == 295)
    }

    @Test func ziffernAlsAnzahlUndAlsPosition() throws {
        let menge = try #require(Freifrage.finden("mathematik-1-paare-zusatz"))
        #expect(menge.prüfen("0001") == menge.prüfen("1"))
        for s in ["-1", "+1", "1.0", "1,0", "1e0", "1 Billett", "1/1", "1 0", "١"] {
            if case .zurück = menge.prüfen(s) {} else { Issue.record("Zahlformat \(s)") }
        }
        guard case .erkannt(let ab) = menge.prüfen("9999") else {
            Issue.record("Unerwartete Zahl fehlt")
            return
        }
        #expect(!ab.passt && menge.hinweis(ab)?.contains(menge.tipp) == true)
        let erster = try #require(menge.prüfschritt(ab))
        #expect(!erster.contains(menge.tipp) && !erster.isEmpty)
        #expect(menge.hinweis(ab) == erster + " " + menge.tipp)
        let reihe = try #require(Freifrage.finden("informatik-4-pixel-v2"))
        #expect(reihe.prüfen("101") == .offen)
        #expect(reihe.prüfen("0101") != .offen)
        #expect(reihe.hinweis(ab) == nil)
    }

    @Test func wortformenUndExakteSchreibweise() throws {
        let f = try #require(Freifrage.finden("franzoesisch-4-gout-zusatz"))
        #expect(f.prüfen("  DIE   A\u{308}pfel!") == f.prüfen("die Äpfel"))
        #expect(f.prüfen("Früchte") == .offen)
        #expect(f.prüfen("keine Äpfel") == .offen)
        #expect(Freifrage.norm("  L’eau! ", .wort) == "l'eau")
        #expect(Freifrage.norm("  Zwei  Wörter.  ", .genau) == "Zwei  Wörter.")
        #expect(Freifrage.norm("?", .wort) == nil)
    }

    @Test func defekteKatalogeLiefernKeineTeilmenge() throws {
        var a = try #require(JSONSerialization.jsonObject(with: Data(Freifrage.inhalt.utf8)) as? [[String: Any]])
        for (feld, wert) in ["frage": a[1]["frage"]!, "passend": ["1", "01"], "abweichend": ["1"],
                             "basis": "C", "abschnitt": "fremd", "tipp": a[0]["grund"]!] as [String: Any] {
            var b = a
            b[0][feld] = wert
            let daten = try JSONSerialization.data(withJSONObject: b)
            #expect(Freifrage.lesen(daten).isEmpty)
        }
        a.removeLast()
        let gekürzt = try JSONSerialization.data(withJSONObject: a)
        #expect(Freifrage.lesen(gekürzt).isEmpty)
    }

    @Test func stellenzahlNurBeiAusdruecklicherFormvorgabe() throws {
        let fest: Set<String> = ["informatik-5-testfall-v1", "musik-1-klang-v1", "musik-2-tempo-v1", "musik-2-saite-v1",
            "gestalten-1-form-v1", "gestalten-3-vertiefung-schablone-v2", "gestalten-4-sicht-v1",
            "technik-2-plan-v1", "technik-3-weben-v1", "technik-6-vertiefung-wechsel-v1",
            "sport-1-punkte-v2", "sport-2-muster-v1", "sport-3-staffel-v2", "sport-3-bogen-v2",
            "sport-4-vertiefung-freilauf-v1", "sport-4-choreo-v1", "sport-6-teilung-v2", "sport-6-vergleich-v1"]
        for id in fest {
            let f = try #require(Freifrage.finden(id))
            // Eine Folge ab fünf Ziffern fällt schon unter den Kontaktschutz.
            #expect(f.prüfen("12345") == .zurück(Hausblatt.Hinweis.privat.text))
            #expect(f.eingabehinweis("12345") == nil)
            for z in ["12", "12 3", "1234"] {
                let hilfe = try #require(f.eingabehinweis(z))
                #expect(!hilfe.contains("bis zu vier") && !hilfe.contains("Nullen"))
            }
            #expect(f.stellenhinweis("12") == "Hier ist genau eine Ziffer gefragt.")
            #expect(f.stellenhinweis("8") == nil && f.stellenhinweis("1 kg") == nil)
            #expect(f.eingabehinweis("008")?.contains("Nullen") == true)
            for zahl in 0...9 {
                if case .erkannt = f.prüfen(String(zahl)) {} else { Issue.record("Einzelziffer fehlt") }
                guard case .zurück(let text) = f.prüfen("00\(zahl)") else {
                    Issue.record("Stellenzahl übergangen · \(id)")
                    continue
                }
                #expect(text.contains("eine Ziffer"))
            }
        }
        let jahr = try #require(Freifrage.finden("nmg-3-zeit-v1"))
        for z in ["1", "19", "197"] {
            guard case .zurück(let t) = jahr.prüfen(z) else { Issue.record("Jahreszahl zu kurz"); continue }
            #expect(t.contains("vier Ziffern") && !t.contains("1970"))
            #expect(jahr.stellenhinweis(z) == t)
            #expect(jahr.eingabehinweis(z)?.contains("bis zu vier") == false)
        }
        guard case .erkannt(let befund) = jahr.prüfen("1970") else { Issue.record("Jahr fehlt"); return }
        #expect(befund.passt)
        let mengen = Freifrage.alle.values.filter { $0.art == .zahl && !fest.contains($0.id) && $0.id != jahr.id }
        #expect(mengen.count == 55)
        for f in mengen { #expect(f.prüfen("0001") == f.prüfen("1")) }
    }
}
