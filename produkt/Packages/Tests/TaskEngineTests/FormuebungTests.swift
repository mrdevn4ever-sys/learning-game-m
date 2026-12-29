import Foundation
import Testing
@testable import TaskEngine

struct FormuebungTests {
    private let ziel = "mathematik-1-paare-zusatz"

    private func öffnen(_ h: inout Freiheft, _ id: String, ort: Reisekanton = .luzern) throws -> Freiheft.Blatt {
        let f = try #require(Freifrage.finden(id))
        let n = h.nächste(id, ort: ort)
        try #require(h.anwenden(n, .beginnen, ort: ort, klasse: f.klasse, zeit: 10) == true)
        return try #require(h.letztes(id, ort: ort))
    }

    private func weiter(_ h: inout Freiheft, _ b: Freiheft.Blatt, _ schritt: Freiheft.Schritt) throws -> Freiheft.Blatt {
        try #require(h.anwenden(b.id, schritt, ort: b.id.ort, klasse: b.frage.klasse, zeit: 10) == true)
        return try #require(h.letztes(b.id.ziel, ort: b.id.ort))
    }

    private func befund(_ f: Freifrage, _ wert: String) throws -> Freifrage.Befund {
        guard case .erkannt(let b) = f.prüfen(wert) else { throw Fehler.fehlt }
        return b
    }
    private enum Fehler: Error { case fehlt }

    @Test func eigeneBeispieleFuerAlleAuftraegeUndBeideKantone() throws {
        #expect(Formübung.beispiele.count == 147)
        var profile = 0, entscheidungen = 0
        for ort in Reisekanton.allCases {
            for f in Freifrage.alle.values where ort.fächer(stufe: f.klasse).contains(f.fach) {
                var h = Freiheft()
                let vor = try öffnen(&h, f.id, ort: ort)
                #expect(Formübung(auf: vor) == nil && f.hatFormübung)
                let nach = try weiter(&h, vor, .formhilfeV1)
                #expect(nach.abgaben.isEmpty && nach.hilfen == 0 && !nach.fertig && !nach.vorlesen)
                let v = try #require(Formübung.beispiele[f.id])
                #expect(v.auftrag == f.frage && v.format == f.format && v.frage != f.frage)
                for text in [v.passt, v.anders] {
                    if f.art == .zahl, let n = Int(text) {
                        let passend = try #require(Antwortspur.vorgaben[f.id])
                        #expect(!(passend.passend + passend.abweichend).compactMap { Int($0) }.contains(n))
                        // «08» ist absichtlich eine unvollständige Jahreszahl.
                        // Der reine Wert bleibt auch mit vier Stellen eine
                        // andere Zahl. Nur dann darf ein Befund entstehen.
                        let jahrKurz = f.id == "nmg-3-zeit-v1" && text == "08"
                        if jahrKurz {
                            #expect(v.anders == text && v.passt == "2008")
                            #expect(f.prüfen(text) == .zurück("Hier ist eine Jahreszahl mit genau vier Ziffern gefragt."))
                            #expect(Freifrage.norm(text, .zahl) == Freifrage.norm("0008", .zahl))
                            #expect(f.eingabehinweis(text) != nil)
                        }
                        let abgabe = try befund(f, jahrKurz ? "0008" : text)
                        #expect(!abgabe.passt)
                        #expect(f.prüfschritt(abgabe) == "Prüfe noch einmal die gesuchte Grösse und deine Zahl.")
                    } else if case .erkannt = f.prüfen(text) {
                        Issue.record("Beispiel enthält Eintrag zu \(f.id)")
                    }
                }
                for getauscht in [false, true] {
                    for i in 0...1 {
                        var r = try #require(Formübung(auf: nach, tauschen: getauscht))
                        #expect(r.gilt(auf: nach) && !r.gilt(auf: vor))
                        #expect(r.angebote == (getauscht ? [v.anders, v.passt] : [v.passt, v.anders]))
                        r.prüfen()
                        r.wählen(-1)
                        r.wählen(2)
                        #expect(!r.bestätigt && r.wahl == nil && r.rückmeldung == nil)
                        #expect(r.lesart(2) == nil && r.lesart(-1) == nil)
                        #expect(r.lesart(0) != r.lesart(1))
                        r.wählen(1 - i)
                        r.wählen(i)
                        #expect(r.wahl == i && r.passt(i) == nil && r.rückmeldung == nil)
                        r.prüfen()
                        let sollte = r.angebote[i] == v.passt
                        #expect(r.bestätigt && r.passt(i) == sollte && r.passt(1 - i) == !sollte)
                        #expect(r.passt(2) == nil && r.rückmeldung?.hasSuffix(v.grund) == true)
                        let vorher = r
                        r.wählen(1 - i)
                        r.prüfen()
                        #expect(r == vorher)
                        entscheidungen += 1
                    }
                }
                #expect(h.letztes(f.id, ort: ort) == nach)
                profile += 1
            }
        }
        #expect(profile == 285 && entscheidungen == 1140)
    }

    @Test func ungeklaerteEndungenUndRichtungenBleibenOffen() throws {
        var zahl = 0
        for (id, v) in Antwortspur.vorgaben where !v.erneut.isEmpty {
            let f = try #require(Freifrage.finden(id))
            for (text, hinweis) in v.erneut {
                #expect(f.prüfen(text) == .zurück(hinweis))
                let extra = try #require(f.eingabehinweis(text.uppercased() + "!"))
                #expect(extra.contains(id.hasPrefix("franzoesisch") ? "Richtung" : "Farbe"))
                #expect(!extra.lowercased().contains(text))
                zahl += 1
            }
        }
        #expect(zahl == 9)
    }

    @Test func zuPersoenlichenAngabenOderErkanntenAntwortenKeinZusatz() throws {
        for (id, v) in Antwortspur.vorgaben {
            let f = try #require(Freifrage.finden(id))
            for s in ["", "  ", "meine Adresse", "ich habe Angst", "Telefonnummer", "123456",
                      "Mein Name ist X", "ich blute", "aaa@b.ch", String(repeating: "x", count: 81)] {
                #expect(f.eingabehinweis(s) == nil)
            }
            for s in v.passend + v.abweichend + v.weitere {
                #expect(f.eingabehinweis(s) == nil)
            }
            let unklar = "Platzhalterzeichen"
            let hinweis = try #require(f.eingabehinweis(unklar))
            #expect(!hinweis.contains(unklar))
        }
    }

    @Test func genauDieEingabeformBesprechenOhneStillZuVerbessern() throws {
        for (id, wert, stichwort) in [
            (ziel, "5 cm", "Einheit"), (ziel, "fünf", "Buchstaben"), (ziel, "2 1", "Leerstellen"),
            (ziel, "5,2", "vier Ziffern"), ("deutsch-1-laute-zusatz", "Fisch", "Buchstaben"),
            ("deutsch-2-nomen-zusatz", "Bäume.", "Wortanfang"),
            ("deutsch-5-bezug-v1", "Wörter", "Komma"),
            ("informatik-4-pixel-v2", "0 1 0 1", "Lampe"),
            ("informatik-6-schleifen-v1", "RRR KA UU", "Grossbuchstaben")
        ] {
            let f = try #require(Freifrage.finden(id))
            let vor = f.prüfen(wert)
            #expect(f.eingabehinweis(wert)?.contains(stichwort) == true)
            #expect(f.prüfen(wert) == vor)
            if case .erkannt = vor { Issue.record("Keine Umwandlung für \(wert)") }
        }
    }

    @Test func lesartUnterscheidetLeerstellenGrossbuchstabenUndKomma() throws {
        for (id, wort) in [("informatik-4-pixel-v2", "Leerstelle"),
                           ("informatik-6-schleifen-v1", "gross B"),
                           ("musik-3-melodie-v1", "Leerstelle"),
                           ("deutsch-5-bezug-v1", "Komma"),
                           ("deutsch-2-nomen-zusatz", "klein ü")] {
            var h = Freiheft()
            let vor = try öffnen(&h, id)
            let b = try weiter(&h, vor, .formhilfeV1)
            let r = try #require(Formübung(auf: b))
            #expect([0, 1].compactMap { r.lesart($0) }.joined().contains(wort))
        }
    }

    @Test func nichtBeiRueckfrageUndNieNachAbschluss() throws {
        var h = Freiheft()
        let vor = try öffnen(&h, ziel)
        let falsch = try befund(vor.frage, "5")
        let a = try weiter(&h, vor, .abgeben(falsch))
        let b = try weiter(&h, a, .rückfrageV1(.öffnen(.auftrag)))
        #expect(b.klärung.offen != nil)
        let zustand = h
        #expect(h.anwenden(b.id, .formhilfeV1, ort: .luzern, klasse: 1, zeit: 10) == false)
        #expect(h == zustand)
        var neu = Freiheft()
        let start = try öffnen(&neu, ziel)
        let fertig = try weiter(&neu, start, .vergleichen)
        #expect(neu.anwenden(fertig.id, .formhilfeV1, ort: .luzern, klasse: 1, zeit: 20) == false)
        #expect(Formübung(auf: fertig) == nil)
    }

    @Test func abgabeVorDerHilfeBleibtEigenstaendigUndSpurWechselt() throws {
        var h = Freiheft()
        let vor = try öffnen(&h, ziel)
        let a = try weiter(&h, vor, .abgeben(befund(vor.frage, "5")))
        let vorher = try #require(Antwortspur(blatt: a, eingabe: "2"))
        let b = try weiter(&h, a, .formhilfeV1)
        #expect(b.abgaben[0].ohneHilfe && !b.abgaben[0].formhilfe)
        #expect(b.hilfen == 0 && !b.vorlesen)
        #expect(h.anwenden(b.id, .formhilfeV1, ort: .luzern, klasse: 1, zeit: 10) == false)
        let aktuell = try #require(Antwortspur(blatt: b, eingabe: "2"))
        let r = try #require(Formübung(auf: b))
        let c = try weiter(&h, b, .abgeben(befund(b.frage, "2")))
        #expect(c.fertig && c.abgaben[1].formhilfe && !c.abgaben[1].ohneHilfe)
        #expect(vorher.anzeigen(auf: c) == nil && aktuell.anzeigen(auf: c) != nil)
        let d = try öffnen(&h, ziel)
        let e = try weiter(&h, d, .formhilfeV1)
        #expect(!r.gilt(auf: c) && !r.gilt(auf: e))
        #expect(!d.formhilfe && d.abgaben.isEmpty)
    }

    @Test func andereZahlenErlaubenAberVorgegebeneWerteAuchMitNullenSperren() throws {
        let roh = try #require(JSONSerialization.jsonObject(with: Data(Formübung.inhalt.utf8)) as? [[String: String]])
        let f = try #require(Freifrage.finden(ziel))
        #expect(roh[0]["abschnitt"] == f.id)
        for (zahl, zulässig) in [("0001", false), ("0005", false), ("3", true), ("9999", true)] {
            var neu = roh
            neu[0]["passt"] = zahl
            let daten = try JSONSerialization.data(withJSONObject: neu)
            let probe = Formübung.lesen(String(decoding: daten, as: UTF8.self))
            #expect(probe.count == (zulässig ? 147 : 0))
            let b = try befund(f, zahl)
            #expect(b.passt == (zahl == "0001"))
        }
    }

    @Test func ungueltigeVorlageSperrtNurDasFormbeispiel() throws {
        let roh = try #require(JSONSerialization.jsonObject(with: Data(Formübung.inhalt.utf8)) as? [[String: String]])
        for (key, falsch) in [("auftrag", "Andere Frage"), ("format", "Andere Form"), ("passt", "1"),
                              ("anders", "5"), ("frage", "Zu kurz?"), ("grund", "https://beispiel.invalid/."),
                              ("abschnitt", "unbekannt"), ("anders", "3")] {
            var kopie = roh
            kopie[0][key] = falsch
            let data = try JSONSerialization.data(withJSONObject: kopie)
            #expect(Formübung.lesen(String(decoding: data, as: UTF8.self)).isEmpty)
        }
        #expect(Formübung.lesen("[]").isEmpty)
        let f = try #require(Freifrage.finden(ziel))
        #expect(try befund(f, "1").passt)
    }

    @Test func schreibprobeErstNachWahlUndGetrenntVonDerHauptaufgabe() throws {
        #expect(Formschreibprobe.aufgaben.count == 147)
        var geprüft = 0
        for f in Freifrage.alle.values {
            var h = Freiheft()
            let ort = try #require(Reisekanton.allCases.first { $0.fächer(stufe: f.klasse).contains(f.fach) })
            let alt = try öffnen(&h, f.id, ort: ort)
            let b = try weiter(&h, alt, .formhilfeV1)
            let vorher = h
            let daten = try #require(Formschreibprobe.aufgaben[f.id])
            for index in [0, 1] {
                var r = try #require(Formübung(auf: b, tauschen: false))
                #expect(r.schreibprobe == nil)
                r.wählen(index)
                #expect(r.schreibprobe == nil)
                r.prüfen()
                var p = try #require(r.schreibprobe)
                #expect(p.frage != r.frage && p.frage != f.frage)
                #expect(p.stand == .bereit && !p.kannVergleichen)
                p.vergleichen()
                #expect(p.rückmeldung == nil)
                for lösung in daten.loesungen {
                    p.prüfen(lösung)
                    #expect(p.stand == .passt && p.kannVergleichen)
                    #expect(p.rückmeldung?.contains(daten.grund) == false)
                    p.vergleichen()
                    #expect(p.stand == .verglichen && p.rückmeldung?.contains(daten.grund) == true)
                    p.prüfen("Überschreiben")
                    #expect(p.stand == .verglichen)
                    p.neu()
                    #expect(p.rückmeldung == nil)
                    geprüft += 1
                }
                for fremd in r.angebote {
                    p.prüfen(fremd)
                    #expect(p.stand != .passt)
                }
                #expect(h == vorher && b.abgaben.isEmpty)
            }
        }
        #expect(geprüft == 374)
    }

    @Test func schreibprobeKeineDatenKeineEinheitUndKeinLoesungsleck() throws {
        for f in Freifrage.alle.values {
            var p = try #require(Formschreibprobe(für: f.id))
            for text in ["meine Adresse", "123456", "ich habe Angst", "aaa@b.ch",
                         "ich habe Angst " + String(repeating: "a", count: 80), String(repeating: "b", count: 2049)] {
                p.prüfen(text)
                guard case .geschützt = p.stand else { Issue.record("Schutz fehlt"); continue }
                p.vergleichen()
                #expect(!p.kannVergleichen && p.stand != .verglichen)
            }
            for text in ["", "  ", String(repeating: "a", count: 81)] {
                p.prüfen(text)
                #expect(!p.kannVergleichen)
            }
            if f.art == .zahl {
                let zahl = try #require(Formschreibprobe.aufgaben[f.id]?.loesungen.first)
                p.prüfen(zahl + " cm")
                #expect(!p.kannVergleichen && p.stand != .passt)
            }
        }
        var code = try #require(Formschreibprobe(für: "informatik-4-pixel-v2"))
        code.prüfen("110")
        #expect(code.stand == .offen)
        code.prüfen("0110")
        #expect(code.stand == .passt)
        var wort = try #require(Formschreibprobe(für: "englisch-3-farbe-v1"))
        for text in ["rot", "nicht rote", "rot oder rote", "grüne", "grünes"] {
            wort.prüfen(text)
            #expect(wort.stand == .offen)
        }
        wort.prüfen(" ROTE! ")
        #expect(wort.stand == .passt)
    }

    @Test func schreibprobeAbweichendeZuordnungOderFremderSchluesselSperrtKatalog() throws {
        let zeilen = try #require(JSONSerialization.jsonObject(with: Data(Formschreibprobe.inhalt.utf8)) as? [[String: Any]])
        for (feld, wert): (String, Any) in [
            ("bezug", "Fremde Frage"), ("art", "genau"), ("loesungen", ["1"]),
            ("loesungen", ["3"]), ("loesungen", ["2", "02"]), ("loesungen", ["12345"]),
            ("loesungen", [String]()), ("grund", "Siehe https://example.org/ueben.")
        ] {
            var probe = zeilen
            probe[0][feld] = wert
            let daten = try JSONSerialization.data(withJSONObject: probe)
            #expect(Formschreibprobe.lesen(String(decoding: daten, as: UTF8.self)).isEmpty)
        }
    }

    @Test func alleSprachstellenNachAktuellemTextUndNieAusFreierEingabe() throws {
        var erfasst = [String: Set<String>]()
        for f in Freifrage.alle.values {
            var h = Freiheft()
            let ort = try #require(Reisekanton.allCases.first { $0.fächer(stufe: f.klasse).contains(f.fach) })
            let b = try öffnen(&h, f.id, ort: ort)
            let offen = try weiter(&h, b, .formhilfeV1)
            for getauscht in [false, true] {
                var r = try #require(Formübung(auf: offen, tauschen: getauscht))
                var folgen = [r.hörteile]
                r.wählen(0)
                r.prüfen()
                folgen.append(r.hörteile)
                var p = try #require(r.schreibprobe)
                folgen.append(p.hörteile)
                let fremd = "EinzelwortZZ"
                p.prüfen(fremd)
                folgen.append(p.hörteile)
                p.neu()
                let antwort = try #require(Formschreibprobe.aufgaben[f.id]?.loesungen.first)
                p.prüfen(antwort)
                folgen.append(p.hörteile)
                p.vergleichen()
                folgen.append(p.hörteile)
                for folge in folgen {
                    #expect(!folge.isEmpty)
                    for teil in folge {
                        #expect(!teil.text.isEmpty && !teil.text.contains(fremd))
                        if teil.fach != .deutsch {
                            #expect(teil.fach == f.fach)
                            erfasst[f.id, default: []].insert(teil.text)
                        }
                    }
                }
            }
        }
        #expect(erfasst == Formlesetext.fremd)
        #expect(erfasst.count == 17 && erfasst.values.reduce(0) { $0 + $1.count } == 88)
    }

    @Test func deutscheLueckeNebenFremderStimmeUndZiffernEinzeln() throws {
        var p = try #require(Formschreibprobe(für: "franzoesisch-6-meteo-zusatz"))
        let französisch = p.hörteile.filter { $0.fach == .franzoesisch }.map { $0.text }
        #expect(französisch == ["Le chien se cache parce qu’il tonne.", "Le chien se cache"])
        #expect(p.hörteile.contains { $0.fach == .deutsch && $0.text.contains("Der Hund versteckt sich") })
        #expect(!p.hörteile.contains { $0.text.contains("donnert") })
        p.prüfen("donnert")
        #expect(p.hörteile.allSatisfy { $0.fach == .deutsch && !$0.text.contains("donnert") })
        p.vergleichen()
        #expect(p.hörteile.contains { $0.fach == .franzoesisch && $0.text == "Il tonne" })
        #expect(p.hörteile.contains { $0.fach == .deutsch && $0.text.contains("donnert") })
        var code = try #require(Formschreibprobe(für: "informatik-4-pixel-v2"))
        code.prüfen("0110")
        code.vergleichen()
        #expect(code.hörteile.contains { $0.text.contains("0, 1, 1, 0") })
    }
}
