import Foundation
import Testing
@testable import TaskEngine

struct FreifrageTests {
    // Drei getrennte Durchgänge mit Aufgabentext und Eingabeformat.
    // Die Gegenprobe prüft auch, wo Inhalt und Abschrift auseinanderfallen.
    private let wortpaare: [(String, String, String)] = [
        ("deutsch-1-laute-zusatz", "F", "V"),
        ("deutsch-2-nomen-zusatz", "Bäume", "bäume"),
        ("deutsch-2-ablauf-v1", "schält", "schälen"),
        ("deutsch-3-verb-v1", "baut", "bauen"),
        ("deutsch-3-perspektive-v1", "Ich", "Wir"),
        ("deutsch-3-wortbau-v1", "Lampe", "Tasche"),
        ("deutsch-4-hinweis-v1", "blau", "gelb"),
        ("deutsch-4-zeit-v1", "lief", "läuft"),
        ("deutsch-5-bezug-v1", "Wir warten, weil der Bus Verspätung hat.", "Wir warten weil der Bus Verspätung hat."),
        ("deutsch-6-quellen-zusatz", "Musikzimmer", "Aula"),
        ("deutsch-6-sicht-v1", "Vermutlich", "vermutlich"),
        ("englisch-3-farbe-v1", "grün", "grünen"),
        ("englisch-3-gruss-v1", "Good evening", "Good night"),
        ("englisch-4-lage-v1", "hinter", "vor"),
        ("englisch-5-help-zusatz", "links", "rechts"),
        ("englisch-5-days-zusatz", "Mittwoch", "Mittwochs"),
        ("englisch-6-ausnahme-v1", "Freitag", "Donnerstag"),
        ("englisch-6-zeitfolge-v1", "washed", "wash"),
        ("franzoesisch-3-gruss-v1", "Schwester", "Cousine"),
        ("franzoesisch-3-animaux-zusatz", "Katze", "Katzen"),
        ("franzoesisch-4-gout-zusatz", "Äpfel", "Bananen"),
        ("franzoesisch-4-ecole-zusatz", "crayon", "cahier"),
        ("franzoesisch-4-semaine-zusatz", "Februar", "November"),
        ("franzoesisch-5-ville-zusatz", "rechts", "links"),
        ("franzoesisch-6-verneinung-v1", "Sonntag", "Samstag"),
        ("franzoesisch-6-meteo-zusatz", "schneit", "schneien"),
        ("nmg-1-sinn-v1", "Raupe", "Biene"),
        ("nmg-1-pflanze-v1", "Mittag", "am Abend"),
        ("nmg-2-karte-v1", "Brunnen", "Schule"),
        ("nmg-3-beruf-v1", "Bretter", "Brett"),
        ("nmg-4-vergleich-v2", "Flügellänge", "Flügelbreite"),
        ("nmg-4-richtung-v1", "Süden", "Osten"),
        ("nmg-4-gemeinde-v1", "Bibliothek", "Feuerwehr"),
        ("nmg-5-versuch-v1", "Dienstag", "Di."),
        ("informatik-1-muster-v2", "rot", "blau"),
        ("informatik-1-sortieren-v1", "Ring", "Kugel"),
        ("informatik-1-vertiefung-ton-v1", "läuft", "stoppt"),
        ("informatik-2-medium-v1", "gelb", "rot"),
        ("informatik-3-quelle-v2", "Bibliothek", "Nino"),
        ("informatik-4-pixel-v2", "0101", "1010"),
        ("informatik-4-verzweigung-v1", "Dreieck", "Kreis"),
        ("informatik-4-daten-v1", "Wald.txt", "Wald.jpg"),
        ("informatik-6-schleifen-v1", "RRRKAUU", "RRRKAUUU"),
        ("bne-1-reden-v1", "Ali", "Lou"),
        ("bne-1-nochmal-v1", "grün", "blau"),
        ("bne-2-wunsch-v1", "tanzen", "tanzt"),
        ("bne-3-verpackung-v1", "Dienstag", "Montag"),
        ("bne-3-platz-v1", "Bänke", "Bank"),
        ("bne-4-nachfragen-zusatz", "Linde", "Ahorn"),
        ("bne-4-wege-v1", "November", "Dezember"),
        ("bne-4-reparatur-v1", "Tür", "Türen"),
        ("bne-5-vergleich-v1", "Mohn", "Klee"),
        ("musik-1-paar-v2", "Flo", "Lu"),
        ("musik-3-melodie-v1", "SKKS", "SKSK"),
        ("musik-3-lautstaerke-v1", "leiser", "lauter"),
        ("musik-4-vertiefung-zeichen-v1", "in der Mitte", "oben"),
        ("gestalten-1-linie-v1", "gerade", "gebogen"),
        ("gestalten-2-bildteil-v2", "Eis", "Boot"),
        ("gestalten-2-spur-v1", "Herz", "Kreis"),
        ("gestalten-3-vertiefung-spielzeug-v1", "Bank", "Korb"),
        ("gestalten-4-vertiefung-himmel-v1", "Nacht", "Nebel"),
        ("gestalten-5-druck-v1", "rechts", "links"),
        ("technik-1-stoff-v1", "Tim", "Pia"),
        ("technik-1-rollen-v1", "Stern", "Herz"),
        ("technik-2-vertiefung-bahn-v1", "links", "rechts"),
        ("technik-2-faden-v1", "rot", "blau"),
        ("technik-4-vertiefung-rad-v1", "rechts", "links"),
        ("technik-4-schnitt-v1", "rechts", "links"),
        ("sport-1-richtung-v2", "rechts", "links"),
        ("sport-1-folge-v1", "Klatschen", "Winken"),
        ("sport-2-signal-v1", "Noa", "Mia"),
        ("sport-5-taktik-v1", "Birne", "Apfel"),
        ("sport-5-orientierung-v1", "unten", "oben"),
    ]

    @Test func alleWortfragenAusDreiGetrenntenDurchgaengen() throws {
        let erwartet = Set(Freifrage.alle.values.filter { $0.art != .zahl }.map(\.id))
        #expect(wortpaare.count == 73)
        #expect(Set(wortpaare.map { $0.0 }) == erwartet)
        for (id, wort, _) in wortpaare {
            let f = try #require(Freifrage.finden(id))
            guard case .erkannt(let b) = f.prüfen(wort), b.passt, f.gültig(b) else {
                Issue.record("Lösung aus der Gegenlesung fehlt bei \(id)")
                continue
            }
            #expect(f.schreibvergleich(wort) == nil)
        }
    }

    @Test func offeneGegenprobenHabenKonkreteFreiwilligeRueckfragen() throws {
        var offen = Set<String>()
        var abweichend = 0
        var zurück = 0
        for (id, richtig, eingabe) in wortpaare {
            let f = try #require(Freifrage.finden(id))
            switch f.prüfen(eingabe) {
            case .erkannt(let b):
                if !b.passt { abweichend += 1 }
            case .zurück:
                zurück += 1
            case .offen:
                offen.insert(id)
                let probe = try #require(Antwortspur.nachsehen[id])
                #expect(probe.eingabe == eingabe)
                let hinweis = try #require(f.eingabehinweis(" " + eingabe + "\n"))
                #expect(hinweis == probe.impuls)
                #expect((35...160).contains(hinweis.count))
                #expect(f.eingabehinweis(richtig) == nil)
                #expect(f.eingabehinweis(eingabe + " 12345") == nil)
                #expect(f.eingabehinweis("nicht " + eingabe) != hinweis)
                #expect(f.prüfen(eingabe) == .offen)
            }
        }
        #expect(offen.count == 20 && offen == Set(Antwortspur.nachsehen.keys))
        #expect(Set(Antwortspur.nachsehen.values.map { $0.impuls }).count == 20)
        #expect(abweichend == 49 && zurück == 1)
    }

    @Test func nachlesenBrauchtKeineAbgabeUndErlaubtDieErsteLoesung() throws {
        for (id, probe) in Antwortspur.nachsehen {
            let f = try #require(Freifrage.finden(id))
            let v = try #require(Antwortspur.vorgaben[id])
            guard case .erkannt(let wert) = f.prüfen(v.passend[0]), wert.passt else {
                Issue.record("Grundform fehlt")
                continue
            }
            for ort in Reisekanton.allCases where ort.fächer(stufe: f.klasse).contains(f.fach) {
                var h = Freiheft()
                let blatt = h.nächste(id, ort: ort)
                let start = h.anwenden(blatt, .beginnen, ort: ort, klasse: f.klasse, zeit: 10)
                try #require(start)
                let vorher = h
                #expect(f.eingabehinweis(probe.eingabe) == probe.impuls)
                #expect(h == vorher)
                let tipp = h.anwenden(blatt, .formhinweisV1, ort: ort, klasse: f.klasse, zeit: 12)
                #expect(tipp && h.blätter.last?.abgaben.isEmpty == true)
                let abgabe = h.anwenden(blatt, .abgeben(wert), ort: ort, klasse: f.klasse, zeit: 15)
                let b = try #require(h.letztes(id, ort: ort))
                #expect(abgabe && b.fertig && b.abgaben.count == 1)
                let a = try #require(b.abgaben.first)
                #expect(a.befund.passt && a.formhinweis && !a.ohneHilfe)
            }
        }
    }

    @Test func gegenprobenTrennenInhaltUndAbschrift() throws {
        let feedback: Set<String> = ["deutsch-6-sicht-v1", "englisch-5-days-zusatz", "nmg-5-versuch-v1"]
        var getroffen = Set<String>()
        for (id, wort, variante) in wortpaare {
            let f = try #require(Freifrage.finden(id))
            if case .erkannt(let b) = f.prüfen(variante), b.passt {
                getroffen.insert(id)
                let tipp = try #require(f.schreibvergleich(variante))
                #expect(tipp.contains("«" + wort + "»"))
            } else {
                #expect(f.schreibvergleich(variante) == nil)
            }
        }
        #expect(getroffen == feedback)
    }

    @Test func nurEinPassenderEintragKannEinenSchreibvergleichAusloesen() throws {
        let beispiele = [
            ("informatik-4-daten-v1", "wald.TXT", "Wald.txt"),
            ("englisch-6-ausnahme-v1", "Fr.", "Freitag"),
            ("franzoesisch-6-verneinung-v1", "sonntags", "Sonntag"),
            ("bne-3-verpackung-v1", "am Di.", "Dienstag")
        ]
        for (id, form, ziel) in beispiele {
            let f = try #require(Freifrage.finden(id))
            let text = try #require(f.schreibvergleich(form))
            #expect(text.contains(ziel))
            #expect(!text.contains(form))
            #expect(f.schreibvergleich(" " + ziel + "\n") == nil)
            #expect(f.schreibvergleich("nicht " + form) == nil)
            #expect(f.schreibvergleich(form + " 12345") == nil)
        }
    }

    @Test func alleSprachabschnitteGebenGenauDenSichtbarenAuftragWieder() {
        var sprachen = 0
        var teile = 0
        var original = 0
        for f in Freifrage.alle.values {
            let abschnitte = f.sprachabschnitte
            if f.fach != .englisch && f.fach != .franzoesisch {
                #expect(abschnitte.isEmpty)
                continue
            }
            sprachen += 1
            teile += abschnitte.count
            let vorlage = [f.frage, f.präzisierung, f.format].compactMap { $0 }.joined(separator: " ")
            #expect(abschnitte.map(\.text).joined() == vorlage)
            #expect(abschnitte.last?.sprache == .deutsch)
            #expect(abschnitte.contains { $0.sprache == f.fach })
            for teil in abschnitte {
                #expect(teil.text.contains { $0.isLetter || $0.isNumber })
                guard teil.sprache != .deutsch else { continue }
                original += 1
                #expect(teil.sprache == f.fach)
                let zitat = teil.text.trimmingCharacters(in: .whitespacesAndNewlines)
                #expect(zitat.hasPrefix("«") && zitat.hasSuffix("»"))
                #expect(f.frage.contains(zitat))
            }
        }
        #expect(sprachen == 17 && teile == 61 && original == 27)
    }

    @Test func deutscheZitateInSprachaufgabenBehaltenDieDeutscheStimme() {
        let deutsch: Set<String> = ["die … Kiste", "Guten Abend", "Der Schlüssel liegt … der Uhr.",
            "Das ist Lous …", "es sind noch da", "Nach der Post biege ich nach … ab.",
            "Ich schliesse das Fenster", "Ich schliesse das Fenster, weil es …"]
        var gefunden = Set<String>()
        for f in Freifrage.alle.values where !f.sprachabschnitte.isEmpty {
            let zitate = f.frage.components(separatedBy: "«").dropFirst().map {
                $0.components(separatedBy: "»")[0]
            }
            for zitat in zitate {
                let erwartet: Reisefach = deutsch.contains(zitat) ? .deutsch : f.fach
                if erwartet == .deutsch { gefunden.insert(zitat) }
                let teile = f.sprachabschnitte.filter { $0.text.contains("«" + zitat + "»") }
                #expect(teile.count == 1 && teile.first?.sprache == erwartet)
            }
        }
        #expect(gefunden == deutsch)
    }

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

    @Test func freieThemenInBeidenProfilenGenauEinmalAngeboten() throws {
        var besuche = 0, fächer = 0
        var alle = Set<String>()
        for ort in Reisekanton.allCases {
            var imKanton = Set<String>()
            for klasse in 1...6 {
                var liste = FreieThemenwahl(ort: ort, klasse: klasse)
                let fragen = Freifrage.alle.values.filter { $0.klasse == klasse && ort.fächer(stufe: klasse).contains($0.fach) }
                #expect(liste.anzahl == fragen.count && liste.sichtbar == ort.fächer(stufe: klasse))
                for fach in liste.fächer {
                    fächer += 1
                    try #require(liste.filtern(fach) == true)
                    let soll = fragen.filter { $0.fach == fach }
                    let sichtbar = liste.fragen(fach)
                    #expect(liste.sichtbar == [fach] && liste.anzahl == soll.count)
                    #expect(Set(sichtbar.map(\.id)) == Set(soll.map(\.id)))
                    for f in sichtbar {
                        try #require(liste.öffnen(f.id) == true)
                        let b = try #require(liste.offen)
                        let neu = imKanton.insert(f.id).inserted
                        #expect(b.ziel == f.id && neu)
                        try #require(liste.zurück(b) == true)
                        #expect(liste.zuletzt == f.id && liste.fach == fach)
                        besuche += 1
                    }
                }
            }
            #expect(imKanton.count == (ort == .luzern ? 142 : 143))
            alle.formUnion(imKanton)
        }
        #expect(besuche == 285 && fächer == 120 && alle.count == 147)
    }

    @Test func freieThemenVerwerfenVeralteteRueckkehrUndFremdeKlasse() throws {
        let id = "deutsch-1-laute-zusatz"
        var a = FreieThemenwahl(ort: .luzern, klasse: 1)
        var b = FreieThemenwahl(ort: .bern, klasse: 1)
        try #require(a.öffnen(id) == true)
        try #require(b.öffnen(id) == true)
        let alt = try #require(a.offen)
        #expect(b.zurück(alt) == false)
        #expect(b.offen?.ziel == id && b.zuletzt == nil)
        #expect(a.öffnen(id) == false)
        #expect(a.filtern(.mathematik) == false)
        try #require(a.zurück(alt) == true)
        try #require(a.öffnen(id) == true)
        #expect(a.zurück(alt) == false)
        let neu = try #require(a.offen)
        #expect(neu.nummer == alt.nummer + 1 && neu.ziel == alt.ziel)
        try #require(a.zurück(neu) == true)
        for klasse in [Int.min, 0, 2, 6, 7, Int.max] {
            var liste = FreieThemenwahl(ort: .luzern, klasse: klasse)
            #expect(liste.öffnen(id) == false)
            #expect(liste.offen == nil && liste.zuletzt == nil)
        }
    }

    @Test func hausfragenBleibenBeiFachwechselAufDasAngebotBegrenzt() throws {
        let id = "deutsch-1-laute-zusatz"
        var leer = FreieThemenwahl(ort: .luzern, klasse: 1, laden: { _ in [] })
        #expect(!leer.verfügbar && leer.anzahl == 0)
        #expect(leer.öffnen(id) == false)
        var teilweise = FreieThemenwahl(ort: .luzern, klasse: 1, laden: { pfad in
            Freifrage.angebot(pfad).filter { $0.fach == .mathematik }
        })
        try #require(teilweise.filtern(.deutsch) == true)
        #expect(teilweise.verfügbar && teilweise.anzahl == 0)
        #expect(teilweise.öffnen(id) == false)
        try #require(teilweise.filtern(.mathematik) == true)
        #expect(teilweise.anzahl > 0)
        var liste = FreieThemenwahl(ort: .luzern, klasse: 1)
        try #require(liste.filtern(.deutsch) == true)
        try #require(liste.öffnen(id) == true)
        let erstes = try #require(liste.offen)
        let frage = try #require(Freifrage.finden(id))
        #expect(frage.prüfen("Fisch") == .offen)
        try #require(liste.zurück(erstes) == true)
        try #require(liste.filtern(.mathematik) == true)
        #expect(liste.fragen(.deutsch).isEmpty)
        #expect(liste.öffnen(id) == false)
        #expect(liste.filtern(.franzoesisch) == false)
        #expect(liste.fach == .mathematik)
        try #require(liste.öffnen("ma-1-doppelt") == true)
        let lift = try #require(liste.offen)
        try #require(liste.zurück(lift) == true)
        try #require(liste.filtern(nil) == true)
        #expect(liste.zuletzt == lift.ziel)
        try #require(liste.öffnen(id) == true)
        #expect(liste.offen?.nummer == 3)
    }

    @Test func richtigeBillettzahlUndBerichtigteStockzahlBegruendenVerschiedeneVorschlaege() throws {
        for (ziel, eingaben) in [("mathematik-1-paare-zusatz", ["1"]), ("ma-1-doppelt", ["7", "6"])] {
            var h = Lernreise()
            let wege = Tagesweg.angebot(.luzern, klasse: 1)
            let w = try #require(wege.first { $0.id == ziel })
            let id = h.freiheft.nächste(ziel, ort: .luzern)
            try #require(h.anwenden(.freiversuchV1(id, .beginnen), zeit: 20) == true)
            for text in eingaben {
                guard case .erkannt(let b) = w.frage.prüfen(text) else {
                    Issue.record("Kurzantwort nicht erkannt")
                    return
                }
                try #require(h.anwenden(.freiversuchV1(id, .abgeben(b)), zeit: 21) == true)
            }
            let blatt = try #require(h.freiheft.letztes(ziel, ort: .luzern))
            #expect(blatt.fertig && blatt.abgaben.count == eingaben.count)
            #expect(blatt.abgaben.last?.befund.passt == true)
            #expect(blatt.abgaben.first?.befund.passt == (eingaben.count == 1))
            let ideen = h.tagesideen(wege, jetzt: 22)
            let frei = Tagesauswahl(ideen, fach: .mathematik, wiederholen: false, auswahl: ziel, jetzt: 22)
            let thema = try #require(frei.gewählt)
            #expect(thema.weg == w && thema.anlass == .kurz)
            if eingaben.count == 1 {
                #expect(thema.art == .knacknuss)
                #expect(thema.grund == "Deine erste gewertete Antwort in der Kurzaufgabe passte. Versuche eine andere Anwendung.")
            } else {
                #expect(thema.art == .einstieg && thema.grund.contains("erster Eintrag mit Wertung ab"))
            }
            let später = Tagesauswahl(ideen, fach: .mathematik, wiederholen: true, auswahl: ziel, jetzt: 22)
            #expect(später.gewählt == nil && später.nächste == 21 + 86_400)
        }
    }

    @Test func ersatzschreibungNurBeiVollstaendigenSachantworten() throws {
        let beispiele: [(String, [String])] = [
            ("nmg-4-vergleich-v2", ["die Laenge der Fluegel", "Fluegellaengen", "Laenge der beiden Fluegel",
                                  "Laenge des Fluegels", "die Laenge des Fluegels", "Laenge beider Fluegel"]),
            ("nmg-4-richtung-v1", ["gegen Sueden", "in Richtung Sueden", "Richtung Sueden"]),
            ("nmg-4-gemeinde-v1", ["Team der Buecherei"]),
            ("informatik-1-vertiefung-ton-v1", ["laeuft wieder"]),
            ("bne-3-platz-v1", ["die sieben Baenke", "die 7 Baenke"]),
            ("bne-4-wege-v1", ["fuer November"]),
            ("bne-4-reparatur-v1", ["Wagentuer", "eine Wagentuer", "die Wagentuer"]),
            ("gestalten-2-spur-v1", ["herzfoermig", "ein gefuelltes Herz", "ein ausgefuelltes Herz",
                                   "gefuelltes Herz", "ausgefuelltes Herz", "vollflaechiges Herz"]),
            ("technik-1-rollen-v1", ["ein sternfoermiges Teil"]),
            ("technik-2-vertiefung-bahn-v1", ["abwaerts nach links", "nach links abwaerts", "links abwaerts"])
        ]
        var geprüft = 0
        for (id, formen) in beispiele {
            let f = try #require(Freifrage.finden(id))
            let v = try #require(Antwortspur.vorgaben[id])
            let beispiel = try #require(Formübung.beispiele[id])
            let bekannt = v.passend + v.abweichend + v.weitere + Array(v.erneut.keys)
            let bisher = Set(bekannt.compactMap { Freifrage.norm($0, .wort) })
            let ziel = f.prüfen(v.passend[0])
            try #require(f.art == .wort)
            for wort in formen {
                let norm = try #require(Freifrage.norm(wort, .wort))
                #expect(!bisher.contains(norm) && Antwortspur.weitereForm(norm, für: id))
                #expect(f.prüfen("  " + wort.uppercased() + "!") == ziel, "\(id) · \(wort)")
                #expect(f.prüfen("nicht " + wort) == .offen && f.prüfen(wort + " oder etwas anderes") == .offen)
                #expect(f.eingabehinweis(wort) == nil && f.schreibvergleich(wort) == nil)
                #expect(!Antwortspur.weitereForm(norm, für: "deutsch-1-laute-zusatz"))
                geprüft += 1
            }
            for form in [beispiel.passt, beispiel.anders] {
                let norm = try #require(Freifrage.norm(form, .wort))
                #expect(!Antwortspur.weitereForm(norm, für: id))
            }
        }
        #expect(geprüft == 27)
    }

    @Test func formhinweisTrenntMehrzahlFallUndAbschriftOhneWertung() throws {
        let beispiele = [
            ("nmg-3-beruf-v1", "aus diesen Brettern", "nach «aus diesen»"),
            ("nmg-3-beruf-v1", "Holzbrett", "mehrere Stücke"),
            ("bne-4-reparatur-v1", "die Tueren", "nur eines"),
            ("bne-3-platz-v1", "die Sitzbank", "mehrere"),
            ("franzoesisch-3-animaux-zusatz", "die Katzen", "nur ein Tier"),
            ("deutsch-2-ablauf-v1", "schaelt", "zwei Punkte"),
            ("deutsch-2-nomen-zusatz", "Baeume", "Umlaut"),
            ("deutsch-2-nomen-zusatz", "Bäume.", "Zeichen am Ende"),
            ("deutsch-3-verb-v1", "baust", "Endung"),
            ("englisch-6-zeitfolge-v1", "washing", "Vergangenheit"),
            ("franzoesisch-6-meteo-zusatz", "schneite", "gerade passiert")
        ]
        for (id, wort, kern) in beispiele {
            let f = try #require(Freifrage.finden(id))
            #expect(f.prüfen(wort) == .offen && f.schreibvergleich(wort) == nil)
            let hinweis = try #require(f.eingabehinweis(wort))
            #expect(hinweis.lowercased().contains(kern.lowercased()) && (35...160).contains(hinweis.count), "\(id)")
            #expect(f.eingabehinweis("nicht " + wort) != hinweis && f.eingabehinweis(wort + " oder etwas anderes") != hinweis)
            #expect(f.eingabehinweis(wort + " 12345") == nil && f.eingabehinweis("Ich habe Angst. " + wort) == nil)
        }
    }

    // Ganze Wortgruppen, auch aus dem falschen Teil des Auftrags.
    private let sprachwechsel: [(String, [String], String)] = [
        ("englisch-3-farbe-v1", ["green", "green box", "the green box"], "Gras"),
        ("englisch-3-gruss-v1", ["Guten Abend", "Abend"], "Nachmittag"),
        ("englisch-4-lage-v1", ["behind", "behind the clock"], "verdeckt"),
        ("englisch-5-help-zusatz", ["left", "turn left"], "Rand"),
        ("englisch-5-help-zusatz", ["straight", "go straight"], "then"),
        ("englisch-5-days-zusatz", ["Wednesday", "on Wednesday"], "Wochentage"),
        ("englisch-6-ausnahme-v1", ["Friday", "on Friday"], "except"),
        ("englisch-6-zeitfolge-v1", ["waschen", "wuschen", "gewaschen", "Hände waschen",
                                    "Hände gewaschen", "wir wuschen unsere Hände"], "our hands"),
        ("franzoesisch-3-gruss-v1", ["sœur", "soeur", "ma sœur", "ma soeur"], "Geschwister"),
        ("franzoesisch-3-animaux-zusatz", ["chat", "un chat", "chat blanc", "un chat blanc"], "miaut"),
        ("franzoesisch-3-animaux-zusatz", ["blanc"], "Farbe"),
        ("franzoesisch-4-gout-zusatz", ["pommes", "les pommes"], "Kerngehäuse"),
        ("franzoesisch-4-gout-zusatz", ["bananes", "les bananes"], "nicht mag"),
        ("franzoesisch-4-ecole-zusatz", ["Bleistift", "der Bleistift", "den Bleistift",
                                        "ein Bleistift", "einen Bleistift", "dein Bleistift"], "ersten «ton»"),
        ("franzoesisch-4-ecole-zusatz", ["Heft", "das Heft", "dein Heft"], "zweiten Auftrag"),
        ("franzoesisch-4-semaine-zusatz", ["février", "fevrier"], "ab Januar"),
        ("franzoesisch-4-semaine-zusatz", ["novembre"], "kleinere Monatszahl"),
        ("franzoesisch-5-ville-zusatz", ["droite", "à droite", "a droite", "tourne à droite", "tourne a droite"], "Zeile endet"),
        ("franzoesisch-5-ville-zusatz", ["droit", "tout droit", "va tout droit"], "bis zur Post"),
        ("franzoesisch-6-verneinung-v1", ["dimanche", "dimanche matin"], "Spieltag"),
        ("franzoesisch-6-verneinung-v1", ["samedi"], "nicht gespielt"),
        ("franzoesisch-6-meteo-zusatz", ["neige", "il neige", "qu’il neige"], "Flocken")
    ]

    @Test func fremdsprachigeWortauftraegeHelfenBeimSprachwechselOhneWertung() throws {
        let aufträge = Freifrage.alle.values.filter { $0.art == .wort && ($0.fach == .englisch || $0.fach == .franzoesisch) }
        #expect(aufträge.count == 15 && Set(aufträge.map(\.id)) == Set(sprachwechsel.map { $0.0 }))
        var anzahl = 0
        var texte = Set<String>()
        for (id, formen, merkmal) in sprachwechsel {
            let f = try #require(Freifrage.finden(id))
            let ziel = try #require(Antwortspur.vorgaben[id]?.passend.first)
            for wort in formen {
                let tipp = try #require(f.eingabehinweis(wort))
                #expect(f.prüfen(wort) == .offen && f.schreibvergleich(wort) == nil)
                #expect(tipp.contains(merkmal) && (35...160).contains(tipp.count))
                #expect(!tipp.lowercased().contains(ziel.lowercased()) && !tipp.lowercased().contains(wort.lowercased()))
                let anders = wort.uppercased().replacingOccurrences(of: " ", with: "  ").replacingOccurrences(of: "’", with: "'")
                #expect(f.eingabehinweis(" " + anders + "!\n") == tipp)
                texte.insert(tipp)
                anzahl += 1
            }
        }
        #expect(anzahl == 60 && texte.count == 22)
    }

    @Test func sprachwechselBrauchtDenGanzenAusdruckUndDenPassendenAuftrag() throws {
        let andere = try #require(Freifrage.finden("deutsch-4-zeit-v1"))
        let ohneBezug = try #require(andere.eingabehinweis("unklar"))
        for (id, formen, _) in sprachwechsel {
            let f = try #require(Freifrage.finden(id))
            let allgemein = try #require(f.eingabehinweis("unklar"))
            for wort in formen {
                #expect(andere.eingabehinweis(wort) == ohneBezug)
                for länger in ["nicht " + wort, wort + " oder anders", wort + "x"] {
                    #expect(f.prüfen(länger) == .offen && f.eingabehinweis(länger) == allgemein)
                }
                #expect(f.eingabehinweis("Ich habe Angst. " + wort) == nil)
                #expect(f.eingabehinweis("Mein Name ist " + wort) == nil)
                #expect(f.eingabehinweis(wort + " 12345") == nil)
            }
        }
    }

    @Test func sprachwechselUnterscheidetBeideTextstellenOhneRaten() throws {
        for (id, kombination, erster, zweiter) in [
            ("englisch-5-help-zusatz", "go straight then turn left", "go straight", "turn left"),
            ("franzoesisch-4-gout-zusatz", "pommes et bananes", "pommes", "bananes"),
            ("franzoesisch-4-ecole-zusatz", "Bleistift und Heft", "Bleistift", "Heft"),
            ("franzoesisch-4-semaine-zusatz", "février ou novembre", "février", "novembre"),
            ("franzoesisch-5-ville-zusatz", "tout droit à droite", "tout droit", "à droite"),
            ("franzoesisch-6-verneinung-v1", "samedi dimanche", "samedi", "dimanche")
        ] {
            let f = try #require(Freifrage.finden(id))
            let a = try #require(f.eingabehinweis(erster))
            let b = try #require(f.eingabehinweis(zweiter))
            let c = try #require(f.eingabehinweis(kombination))
            #expect(a != b && a != c && b != c && c == f.eingabehinweis("unklar"))
            #expect(f.prüfen(kombination) == .offen)
        }
    }

    @Test func sprachwechselImHeftBelegtNurDieAngeforderteHilfe() throws {
        var profile = 0
        for id in Set(sprachwechsel.map { $0.0 }).sorted() {
            let f = try #require(Freifrage.finden(id))
            let v = try #require(Antwortspur.vorgaben[id])
            let wort = try #require(sprachwechsel.first { $0.0 == id }?.1.first)
            guard case .erkannt(let gut) = f.prüfen(v.passend[0]), gut.passt,
                  case .erkannt(let falsch) = f.prüfen(v.abweichend[0]), !falsch.passt else {
                Issue.record("Bestehender Befund fehlt")
                continue
            }
            #expect(f.eingabehinweis(v.passend[0]) == nil && f.eingabehinweis(v.abweichend[0]) == nil)
            for ort in Reisekanton.allCases where ort.fächer(stufe: f.klasse).contains(f.fach) {
                var h = Freiheft()
                let nr = h.nächste(id, ort: ort)
                try #require(h.anwenden(nr, .beginnen, ort: ort, klasse: f.klasse, zeit: 10) == true)
                let start = try #require(h.letztes(id, ort: ort))
                let tipp = try #require(f.eingabehinweis(wort))
                #expect(Antwortspur(blatt: start, eingabe: wort) == nil && h.letztes(id, ort: ort) == start)
                try #require(h.anwenden(nr, .formhinweisV1, ort: ort, klasse: f.klasse, zeit: 11) == true)
                let offen = try #require(h.letztes(id, ort: ort))
                #expect(offen.abgaben.isEmpty && !offen.fertig && offen.formhinweis)
                try #require(h.anwenden(nr, .abgeben(gut), ort: ort, klasse: f.klasse, zeit: 12) == true)
                let fertig = try #require(h.letztes(id, ort: ort))
                let a = try #require(fertig.abgaben.first)
                #expect(fertig.fertig && fertig.abgaben.count == 1 && a.befund == gut)
                #expect(a.formhinweis && !a.ohneHilfe && !fertig.bericht.contains(tipp))
                profile += 1
            }
        }
        #expect(profile == 22)
    }

    @Test func lueckenwortNachTrefferErklaerenOhneNeueWertung() throws {
        let fälle: [(String, String, String, [String])] = [
            ("deutsch-3-perspektive-v1", "Ich", "Satzanfang", ["ich"]),
            ("englisch-4-lage-v1", "hinter", "«der Uhr»", ["hinter der Uhr"]),
            ("franzoesisch-3-gruss-v1", "Schwester", "«Lous»",
             ["die Schwester", "ihre Schwester", "seine Schwester", "Lous Schwester"]),
            ("franzoesisch-5-ville-zusatz", "rechts", "«nach»", ["nach rechts"]),
            ("franzoesisch-6-meteo-zusatz", "schneit", "«weil es»", ["es schneit", "weil es schneit"])
        ]
        var formen = 0, abgaben = 0
        for (id, ziel, bezug, varianten) in fälle {
            let f = try #require(Freifrage.finden(id))
            let v = try #require(Antwortspur.vorgaben[id])
            #expect(f.frage.contains("…") && v.passend.first == ziel)
            #expect(f.schreibvergleich("  " + ziel + ". ") == nil)
            for wort in v.abweichend + Array(v.erneut.keys) {
                #expect(f.schreibvergleich(wort) == nil)
            }
            for wort in varianten {
                guard case .erkannt(let gut) = f.prüfen(wort), gut.passt else {
                    Issue.record("Passende Form fehlt bei \(id)")
                    continue
                }
                let tipp = try #require(f.schreibvergleich(wort))
                #expect(tipp.contains(bezug) && tipp.contains("«" + ziel + "»"))
                #expect(f.eingabehinweis(wort) == nil && f.hinweis(gut) == nil)
                let anders = "  " + wort.uppercased().replacingOccurrences(of: " ", with: "  ") + "! "
                #expect(f.prüfen(anders) == .erkannt(gut) && f.schreibvergleich(anders) == tipp)
                #expect(f.schreibvergleich("nicht " + wort) == nil && f.schreibvergleich(wort + " 12345") == nil)
                formen += 1
                for ort in Reisekanton.allCases where ort.fächer(stufe: f.klasse).contains(f.fach) {
                    var h = Freiheft()
                    let nr = h.nächste(id, ort: ort)
                    try #require(h.anwenden(nr, .beginnen, ort: ort, klasse: f.klasse, zeit: 10) == true)
                    try #require(h.anwenden(nr, .abgeben(gut), ort: ort, klasse: f.klasse, zeit: 11) == true)
                    let blatt = try #require(h.letztes(id, ort: ort))
                    let a = try #require(blatt.abgaben.first)
                    #expect(blatt.fertig && blatt.abgaben.count == 1 && a.befund == gut)
                    #expect(a.ohneHilfe && !blatt.bericht.contains(tipp))
                    abgaben += 1
                }
            }
        }
        #expect(formen == 9 && abgaben == 13)
        print("FREILUECKE-V1", fälle.count, "Aufgaben", formen, "Formen", abgaben, "Abgaben")
    }

    @Test func liedErklaertDasDoppelteWeiterOhneWeitereHilfeOderWertung() throws {
        let id = "informatik-1-vertiefung-ton-v1"
        let f = try #require(Freifrage.finden(id))
        #expect(f.frage.hasSuffix("Das Lied … weiter.") && f.format == "Schreibe nur das fehlende Wort.")
        for (form, verb) in [("läuft weiter", "läuft"), ("laeuft weiter", "läuft"), ("spielt weiter", "spielt")] {
            guard case .erkannt(let gut) = f.prüfen(form), gut.passt else {
                Issue.record("Inhaltlich richtige Antwort fehlt bei \(form)")
                continue
            }
            let hinweis = try #require(f.schreibvergleich(form))
            #expect(hinweis.contains("«weiter»") && hinweis.contains("«" + verb + "»"))
            #expect(f.eingabehinweis(form) == nil && f.hinweis(gut) == nil)
            let gross = "  " + form.uppercased().replacingOccurrences(of: " ", with: "  ") + "! "
            #expect(f.schreibvergleich(gross) == hinweis && f.prüfen(gross) == .erkannt(gut))
            for ort in Reisekanton.allCases {
                var h = Freiheft()
                let nr = h.nächste(id, ort: ort)
                try #require(h.anwenden(nr, .beginnen, ort: ort, klasse: 1, zeit: 10) == true)
                try #require(h.anwenden(nr, .abgeben(gut), ort: ort, klasse: 1, zeit: 11) == true)
                let blatt = try #require(h.letztes(id, ort: ort))
                let a = try #require(blatt.abgaben.first)
                #expect(blatt.fertig && blatt.abgaben.count == 1 && a.befund == gut)
                #expect(a.ohneHilfe && !a.formhinweis && !blatt.bericht.contains(hinweis))
            }
        }
    }

    @Test func liedFormhinweisGiltNurFuerPassendeAntwortenMitWeiter() throws {
        let f = try #require(Freifrage.finden("informatik-1-vertiefung-ton-v1"))
        for form in ["läuft", "laeuft", "spielt", "klingt", "geht", "tönt", "toent", "erklingt",
                     "läuft wieder", "laeuft wieder", "klingt wieder"] {
            guard case .erkannt(let gut) = f.prüfen(form), gut.passt else {
                Issue.record("Bisher passende Antwort fehlt bei \(form)")
                continue
            }
            #expect(f.schreibvergleich(form) == nil)
        }
        for form in ["stoppt", "hält an", "weiter", "geht weiter", "nicht läuft weiter",
                     "läuft weiter weiter", "spielt weiter oder stoppt", "läuft weiter 12345",
                     "spielt weiter a@b.ch", "Ich habe Angst. Läuft weiter"] {
            #expect(f.schreibvergleich(form) == nil)
            if case .erkannt(let befund) = f.prüfen(form) { #expect(!befund.passt) }
        }
    }

    @Test func einPassendesWortDarfEineAndereAbschriftHaben() throws {
        for (id, form, ziel) in [
            ("deutsch-2-ablauf-v1", "Schält", "schält"), ("deutsch-3-verb-v1", "BAUT", "baut"),
            ("deutsch-3-wortbau-v1", "die Lampe", "Lampe"), ("franzoesisch-4-ecole-zusatz", "ton crayon", "crayon"),
            ("englisch-6-zeitfolge-v1", "Washed", "washed")
        ] {
            let f = try #require(Freifrage.finden(id))
            guard case .erkannt(let befund) = f.prüfen(form) else { Issue.record("Wortform fehlt bei \(id)"); continue }
            #expect(befund.passt && f.hinweis(befund) == nil)
            let tipp = try #require(f.schreibvergleich(form))
            #expect(tipp.contains("«" + ziel + "»") && f.schreibvergleich(ziel) == nil)
            #expect(f.schreibvergleich("nicht " + form) == nil && f.schreibvergleich(form + " 12345") == nil)
        }
    }

    @Test func zahlenhinweisUnterscheidetRechnungVorzeichenUndEinheit() throws {
        let f = try #require(Freifrage.finden("mathematik-1-paare-zusatz"))
        for (text, wort) in [
            ("6 − 5", "Rechnung"), ("3 × 2", "Rechnung"), ("2x3", "Rechnung"), ("1/1", "Rechnung"),
            ("+1", "Vorzeichen"), ("−1", "Vorzeichen"), ("1,0", "Komma"), ("1.0", "Punkt"),
            ("١", "0 bis 9"), ("3 cm", "Einheit"), ("1 0", "Leerstellen")
        ] {
            guard case .zurück = f.prüfen(text) else { Issue.record("Zahl umgedeutet"); continue }
            let hinweis = try #require(f.eingabehinweis(text))
            #expect(hinweis.contains(wort) && !hinweis.contains(text), "\(text)")
        }
        #expect(f.eingabehinweis("0001") == nil && f.eingabehinweis("12345 + 2") == nil)
        #expect(f.eingabehinweis("Ich habe Angst. 3 × 2") == nil)
    }

    @Test func jahreszahlBehaeltAuchInDerGegenprobeVierStellen() throws {
        let f = try #require(Freifrage.finden("nmg-3-zeit-v1"))
        for text in ["0000", "0007", "0075", "0197"] {
            guard case .erkannt(let b) = f.prüfen(text) else { Issue.record("Jahreszahl fehlt"); continue }
            #expect(!b.passt && f.prüfschrittImBlatt(b)?.contains("Jahreszahl") == true)
            #expect(f.prüfschritt(b) == "Prüfe noch einmal die gesuchte Grösse und deine Zahl.")
            let zahl = try #require(Int(text))
            let hinweis = try #require(Antwortspur.zahl(f.id, zahl))
            #expect(hinweis.contains("Jahreszahl") && hinweis.contains(text) && !hinweis.contains("1970"))
        }
        #expect(f.stellenhinweis("12345") == nil && f.eingabehinweis("12345") == nil)
        #expect(f.prüfen("12345") == .zurück(Hausblatt.Hinweis.privat.text))
        let weben = try #require(Antwortspur.zahl("technik-3-weben-v1", 7))
        #expect(weben.contains("nicht zum Plan") && weben.contains("zum ersten Mal"))
        let start = try #require(Antwortspur.zahl("sport-6-vertiefung-folge-v1", 0))
        #expect(start.contains("Schlag 0 gehört nicht zum Plan"))
    }
}
