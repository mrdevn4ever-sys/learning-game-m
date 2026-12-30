import Foundation
import Testing
@testable import TaskEngine

struct KartenvergleichTests {
    @Test func rueckkehrBehaeltReihenfolgeHilfenUndUrsprungNurAufDerGeoeffnetenKarte() throws {
        let kreis = try #require(Wissensbibliothek.nachID["rund-kreis"])
        let radius = try #require(Wissensbibliothek.nachID["rund-radius"])
        let durchmesser = try #require(Wissensbibliothek.nachID["rund-durchmesser"])
        let paar = try #require(Kartenvergleich(radius, durchmesser))
        let start = Fragefaden(radius, sicht: .zeigen)
        let ziel = Fragefaden(durchmesser, sicht: .warum)
        let vorher = Fragefaden(kreis, sicht: .anders)
        var weg = Wissensrückweg()
        weg.wechseln(von: vorher, zu: start)
        var hilfen = Kartenvergleich.Hilfen()
        hilfen.tipps = true
        hilfen.ersterBeleg = true
        let zurück = try #require(Kartenvergleich.Rückkehr(paar.getauscht, zu: ziel, hilfen: hilfen,
                                                          start: start, rückweg: weg))
        weg.wechseln(von: start, zu: ziel)
        hilfen.antwort = true
        #expect(zurück.start == start && zurück.rückweg.vorher == vorher)
        #expect(zurück.paar.erste == [durchmesser] && zurück.paar.zweite == [radius])
        #expect(zurück.hilfen.tipps && zurück.hilfen.ersterBeleg)
        #expect(!zurück.hilfen.antwort && !zurück.hilfen.zweiterBeleg)
        #expect(zurück.gilt(für: ziel.wechseln(.anders)))
        #expect(!zurück.gilt(für: start) && !zurück.gilt(für: vorher))

        let direkt = try #require(Kartenvergleich.Rückkehr(paar, zu: ziel, hilfen: hilfen,
                                                           start: nil, rückweg: Wissensrückweg()))
        #expect(direkt.start == nil && direkt.paar == paar && direkt.hilfen.antwort)
        #expect(Kartenvergleich.Rückkehr(paar, zu: vorher, hilfen: hilfen, start: nil, rückweg: weg) == nil)
        let gleich = try #require(paar.wählen(durchmesser, zuerst: true))
        #expect(Kartenvergleich.Rückkehr(gleich, zu: ziel, hilfen: hilfen, start: nil, rückweg: weg) == nil)
    }

    @Test func allePaareInBeidenRichtungenInJedemProfil() throws {
        var zähler = 0
        for ort in [Reisekanton.luzern, .bern] {
            for stufe in 1...6 {
                let suche = Lernsuche(kanton: ort, stufe: stufe)
                for a in Wissensbibliothek.karten {
                    for b in a.verwandte {
                        let text = "Vergleiche \(a.begriffe[0]) mit \(b.begriffe[0])"
                        let fund = suche.auskunft(text)
                        let paar = try #require(fund.vergleich, "\(text) · \(ort) \(stufe)")
                        #expect(paar.erste == [a] && paar.zweite == [b])
                        #expect(fund.antwort == .unbekannt && fund.faden == nil && fund.bild == nil)
                        #expect(fund.sprache.isEmpty && fund.sachwissen.isEmpty && fund.stellen.isEmpty)
                        #expect(fund.vorschläge.isEmpty && !fund.fortsetzung)
                        #expect(paar.aufgabe != nil && paar.getauscht.aufgabe == paar.aufgabe)
                        zähler += 1
                    }
                }
            }
        }
        #expect(zähler == 2880)
    }

    @Test func jedesThemaHatDreiEigeneTransferfragen() throws {
        let alle = Kartenvergleich.aufgaben
        #expect(alle.count == 120)
        var benutzt = Set<String>()
        for thema in Wissensbibliothek.themen() {
            var fragen = Set<String>()
            for k in thema.karten {
                for b in k.verwandte {
                    let direkt = try #require(Kartenvergleich(k, b))
                    let a = try #require(direkt.aufgabe)
                    #expect(Set([a.eins, a.zwei]) == Set([k.id, b.id]))
                    #expect(direkt.getauscht == Kartenvergleich(b, k))
                    #expect(k.url != b.url && k.beleg != b.beleg)
                    #expect(a.frage != k.frage && a.frage != k.probiere)
                    #expect(![k.kurz, k.warum, k.probe].contains(a.lösung))
                    fragen.insert(a.frage)
                }
                #expect(Kartenvergleich(k, k) == nil)
            }
            #expect(fragen.count == 3 && benutzt.isDisjoint(with: fragen))
            benutzt.formUnion(fragen)
        }
        #expect(benutzt.count == 120)
    }

    @Test func fragenInAlltagsspracheUndMitArtikeln() throws {
        let suche = Lernsuche(kanton: .bern, stufe: 4)
        for frage in ["Was ist der Unterschied zwischen Radius und Durchmesser?",
                      "Vergleiche den Radius mit dem Durchmesser", "Radius vs Durchmesser",
                      "Vergleich zwischen Radius und Durchmesser", "Radius oder Durchmesser?",
                      "Was unterscheidet den Radius vom Durchmesser?",
                      "Wie unterscheiden sich Radius und Durchmesser?", "Bitte vergleiche Radius und Durchmesser!"] {
            let paar = try #require(suche.auskunft(frage).vergleich, "\(frage)")
            #expect(paar.erste.first?.id == "rund-radius" && paar.zweite.first?.id == "rund-durchmesser")
            #expect(paar.aufgabe?.lösung.contains("100 cm") == true)
        }
    }

    @Test func zweiBegriffeMitVerbindungswortImTitel() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 2)
        let a = try #require(suche.auskunft("Vergleiche Tag und Nacht mit den Jahreszeiten").vergleich)
        #expect(a.erste.first?.id == "natur-tag" && a.zweite.first?.id == "natur-jahreszeiten")
        let b = try #require(suche.auskunft("Vergleiche Fakt und Meinung und Bildausschnitt").vergleich)
        #expect(b.erste.first?.id == "kultur-fakt" && b.zweite.first?.id == "kultur-bildausschnitt")
        let c = try #require(suche.auskunft("Umfang und Flaeche").vergleich)
        #expect(c.aufgabe?.lösung.contains("14 m") == true)
        let d = try #require(suche.auskunft("Nomen und Verben").vergleich)
        #expect(d.aufgabe?.lösung.contains("winkst") == true)
    }

    @Test func genauerTitelOeffnetDieLektionUndExpliziterVergleichDieKarte() throws {
        for ort in [Reisekanton.luzern, .bern] {
            let suche = Lernsuche(kanton: ort, stufe: 6)
            let seite = suche.auskunft("Wetter oder Klima?")
            #expect(seite.vergleich == nil)
            let treffer: [Lernsuche.Treffer]
            switch seite.antwort {
            case .gefunden(let t): treffer = [t]
            case .nachfragen(let t): treffer = t
            default: treffer = []
            }
            #expect(treffer.contains { $0.lektion.id == "nmg-6-daten-v1" })
            let paar = try #require(suche.auskunft("Vergleiche Wetter mit Klima").vergleich)
            #expect(paar.gleicheKarte && paar.erste.first?.id == "wetter-klima")
        }
    }

    @Test func bekannteEinzelfragenHabenVorrang() {
        var n = 0
        let suche = Lernsuche(kanton: .luzern, stufe: 4)
        for k in Wissensbibliothek.karten {
            for b in k.begriffe + [k.titel, k.frage, k.irrtum] {
                #expect(suche.auskunft(b).vergleich == nil, "\(b)")
            }
            n += k.begriffe.count
        }
        #expect(n == 717)
        #expect(suche.auskunft("Was ist der Unterschied zwischen Wetter und Klima?").faden?.karte?.id == "wetter-klima")
        #expect(suche.auskunft("Radius und Durchmesser").faden?.karte?.id == "rund-durchmesser")
    }

    @Test func mehrdeutigErstNachAuswahlUndBeideSeitenErsetzbar() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 6)
        let a = try #require(suche.auskunft("Vergleiche Kreis mit Wasser").vergleich)
        #expect(a.erste.count == 3 && a.zweite.count == 3 && a.aufgabe == nil && !a.eindeutig)
        let b = try #require(a.wählen(a.erste[1], zuerst: true))
        #expect(b.erste.count == 1 && b.zweite.count == 3 && !b.eindeutig)
        let c = try #require(b.wählen(a.erste[2], zuerst: false))
        #expect(c.eindeutig && c.aufgabe != nil)
        let d = try #require(c.wählen(a.erste[1], zuerst: false))
        #expect(d.gleicheKarte && !d.eindeutig && d.aufgabe == nil)
    }

    @Test func gleichesZielUndFachwechselOhneGemeinsameLoesung() throws {
        let suche = Lernsuche(kanton: .bern, stufe: 3)
        let a = try #require(suche.auskunft("Vergleiche Magma mit Lava").vergleich)
        #expect(a.gleicheKarte && a.aufgabe == nil)
        let b = try #require(suche.auskunft("Vergleiche Gitarre mit Verdunstung").vergleich)
        #expect(b.eindeutig && b.aufgabe == nil)
        #expect(b.erste.first?.id == "saiten-gitarre" && b.zweite.first?.id == "natur-verdunstung")
        #expect(b.erste.first?.ausgabe == "Wissen 3" && b.zweite.first?.ausgabe == "Wissen 1")
    }

    @Test func lueckeOderZusatzDarfKeineAntwortErzeugen() throws {
        let suche = Lernsuche(kanton: .luzern, stufe: 5)
        let vorher = try #require(suche.auskunft("Mond").faden)
        for s in ["Vergleiche unbekannteswort mit Regen", "Vergleiche Radiuz mit Durchmesser",
                  "Vergleiche nicht Radius mit Durchmesser", "Vergleiche Radius mit Durchmesser und Mars",
                  "Vergleiche Radius mit", "Vergleiche Radius? mit Durchmesser", "Radius vs"] {
            let fund = suche.auskunft(s, nach: vorher)
            let paar = try #require(fund.vergleich)
            #expect(!paar.eindeutig && paar.aufgabe == nil)
            #expect(!fund.fortsetzung && fund.faden == nil && fund.bild == nil && fund.stellen.isEmpty)
            #expect(!String(describing: paar).contains("unbekannteswort"))
        }
    }

    @Test func schutzVorVergleichUndKeineFortsetzung() throws {
        let suche = Lernsuche(kanton: .bern, stufe: 3)
        let vorher = try #require(suche.auskunft("Regen").faden)
        let fälle: [(String, Lernsuche.Ergebnis)] = [
            ("Vergleiche Radius und Durchmesser ich blute", .hilfe),
            ("Vergleiche Regen mit Angst", .hilfe),
            ("Vergleiche meine Adresse mit Regen", .persönlich),
            ("Vergleiche mein Passwort mit Mond", .persönlich),
            ("Vergleiche Sonne mit a@b.ch", .persönlich),
            ("Vergleiche Regen mit " + String(repeating: "a", count: 150), .zuLang)
        ]
        for (s, erwartet) in fälle {
            let a = suche.auskunft(s, nach: vorher)
            #expect(a.antwort == erwartet)
            #expect(a.vergleich == nil && a.faden == nil && a.bild == nil && a.vorschläge.isEmpty)
        }
        for klasse in [0, 7] {
            let s = Lernsuche(kanton: .bern, stufe: klasse)
            #expect(s.auskunft("Vergleiche Mond mit Regen").vergleich == nil)
        }
    }

    @Test func defekteZusammenstellungWirdGanzVerworfen() throws {
        let original = Kartenvergleich.inhalt
        var a = try #require(JSONSerialization.jsonObject(with: Data(original.utf8)) as? [[String: String]])
        func prüfen(_ reihen: [[String: String]]) throws -> Bool {
            let daten = try JSONSerialization.data(withJSONObject: reihen)
            return Kartenvergleich.prüfen(String(decoding: daten, as: UTF8.self)).isEmpty
        }
        #expect(Kartenvergleich.prüfen(original).count == 120)
        #expect(Kartenvergleich.prüfen("[]").isEmpty)
        #expect(try prüfen(Array(a.dropFirst())))
        var doppelt = a
        doppelt[0] = a[1]
        #expect(try prüfen(doppelt))
        for (feld, wert) in [("eins", "fremd"), ("zwei", "saiten-geige"), ("frage", "Was?"),
                            ("lösung", "Die Antwort steht unter https://beispiel.invalid/.")] {
            let alt = a[0][feld]
            a[0][feld] = wert
            #expect(try prüfen(a))
            a[0][feld] = alt
        }
    }

    @Test func einGanzerTitelHatVorrangVorEinerLeerenTeilung() throws {
        for ort in Reisekanton.allCases {
            let suche = Lernsuche(kanton: ort, stufe: 6)
            for (name, id) in [("Tag und Nacht", "natur-tag"), ("Sommer und Winter", "natur-jahreszeiten")] {
                for frage in ["Vergleiche " + name, "Was ist der Unterschied zwischen " + name + "?"] {
                    let v = try #require(suche.auskunft(frage).vergleich)
                    #expect(v.gleicheKarte && v.erste.first?.id == id)
                    #expect(!v.eindeutig && v.aufgabe == nil)
                }
            }
            let beide = try #require(suche.auskunft("Vergleiche Tag und Nacht mit den Jahreszeiten").vergleich)
            #expect(beide.eindeutig && !beide.gleicheKarte)
            let mehr = try #require(suche.auskunft("Vergleiche Radius mit Durchmesser und Mars").vergleich)
            #expect(!mehr.eindeutig && !mehr.gleicheKarte)
            #expect(suche.auskunft("Vergleiche Tag und Nacht meine Adresse").vergleich == nil)
        }
    }
}
