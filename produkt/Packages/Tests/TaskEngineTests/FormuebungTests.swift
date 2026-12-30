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

    @Test func formuebungNachEigenerAngabeBisZurWiederholung() throws {
        let daten = try JSONDecoder().decode([Freifrage.Inhalt].self, from: Data(Freifrage.inhalt.utf8))
        let entwurf = "EntwurfZumWeiterarbeiten"
        var profile = 0, angaben = 0, anfragen = 0, korrekturen = 0, neustarts = 0
        for d in daten {
            let f = try #require(Freifrage.finden(d.abschnitt))
            let falsch = try befund(f, d.abweichend[0])
            let richtig = try befund(f, d.passend[0])
            try #require(!falsch.passt && richtig.passt)
            for ort in Reisekanton.allCases where ort.fächer(stufe: f.klasse).contains(f.fach) {
                let weg = try #require(Tagesweg.finden(f.id, ort: ort))
                var basis = Lernreise()
                if basis.kanton != ort || basis.stufe != f.klasse {
                    try #require(basis.anwenden(.profil(ort, f.klasse), zeit: 10) == true)
                }
                let id = basis.freiheft.nächste(f.id, ort: ort)
                func tun(_ h: inout Lernreise, _ s: Freiheft.Schritt) throws -> Freiheft.Blatt {
                    try #require(h.anwenden(.freiversuchV1(id, s), zeit: 100) == true)
                    return try #require(h.freiheft.letztes(f.id, ort: ort))
                }
                let start = try tun(&basis, .beginnen)
                let erste = try tun(&basis, .abgeben(falsch))
                #expect(!start.darfFormübungNachAngabe(entwurf: ""))
                #expect(!erste.darfFormübungNachAngabe(entwurf: "") && !erste.formhilfe)
                #expect(f.eingabehinweis(d.abweichend[0]) == nil)
                profile += 1
                for angabe in Klärung.EigeneAngabe.allCases {
                    var h = basis
                    let b = try tun(&h, .rückfrageV1(.angeben(angabe)))
                    #expect(b.darfFormübungNachAngabe(entwurf: "") == (angabe == .eingabe))
                    #expect(b.abgaben == erste.abgaben && !b.formhilfe && !b.formhinweis)
                    #expect(Formübung(auf: b) == nil)
                    angaben += 1
                    guard angabe == .eingabe else { continue }
                    #expect(b.darfFormübungNachAngabe(entwurf: entwurf))
                    for text in ["meine Adresse", "ich habe Angst", "a@b.ch", String(repeating: "x", count: 81)] {
                        #expect(!b.darfFormübungNachAngabe(entwurf: text))
                    }
                    var frage = h
                    let blockiert = try tun(&frage, .rückfrageV1(.öffnen(.auftrag)))
                    #expect(!blockiert.darfFormübungNachAngabe(entwurf: entwurf))
                    let weiter = try tun(&frage, .rückfrageV1(.auslassen(.auftrag)))
                    #expect(weiter.darfFormübungNachAngabe(entwurf: entwurf))
                    let offen = try #require(h.tagesideen([weg], jetzt: 100).first)
                    #expect(offen.grund.contains("Korrektur ist noch offen") && offen.wiederaufnahme == nil)
                    for mitHilfe in [false, true] {
                        var versuch = h
                        if mitHilfe {
                            let neu = try tun(&versuch, .formhilfeV1)
                            #expect(neu.formhilfe && !neu.formhinweis && neu.abgaben == erste.abgaben)
                            #expect(neu.darfFormübungNachAngabe(entwurf: entwurf))
                            let vorher = versuch
                            var runde = try #require(Formübung(auf: neu, tauschen: false))
                            runde.wählen(1)
                            runde.prüfen()
                            #expect(runde.bestätigt && runde.frage != f.frage && versuch == vorher)
                            #expect(versuch.tagesideen([weg], jetzt: 100).first == offen)
                            anfragen += 1
                        }
                        let ende = try tun(&versuch, .abgeben(richtig))
                        #expect(!ende.darfFormübungNachAngabe(entwurf: entwurf))
                        #expect(ende.abgaben.first == erste.abgaben.first && ende.abgaben.count == 2)
                        #expect(ende.abgaben.last?.formhilfe == mitHilfe && ende.abgaben.last?.befund == richtig)
                        #expect(ende.bericht.contains("Die Anfrage zur Antwortform") == mitHilfe)
                        #expect(ende.bericht.contains("Die Ursache der ersten Abweichung bleibt offen."))
                        let idee = try #require(versuch.tagesideen([weg], jetzt: 86_500).first)
                        let plan = try #require(idee.wiederaufnahme)
                        #expect(idee.grund.contains("etwas anderes eingeben") && idee.grund == plan.grund)
                        #expect(plan.fällig && plan.ab == 86_500)
                        #expect(versuch.tagesideen([weg], jetzt: 86_499).first?.fällig == false)
                        korrekturen += 1
                    }
                    if f.id == ziel {
                        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                        defer { try? FileManager.default.removeItem(at: ordner) }
                        let datei = try Reisespeicher(basis: ordner, profileID: "hase") { $0.base64EncodedString() }
                        _ = try tun(&h, .formhilfeV1)
                        var stand = Lernreise()
                        for s in h.schritte {
                            let alt = stand
                            try #require(stand.anwenden(s.aktion, zeit: s.zeit) == true)
                            try datei.speichern(stand, nach: alt)
                        }
                        let neu = try datei.laden()
                        let wieder = try #require(neu.freiheft.letztes(f.id, ort: ort))
                        let erneut = try #require(Formübung(auf: wieder))
                        #expect(neu == h && wieder.darfFormübungNachAngabe(entwurf: ""))
                        #expect(erneut.wahl == nil && !erneut.bestätigt && wieder.abgaben == erste.abgaben)
                        let journal = try JSONEncoder().encode(neu.schritte)
                        #expect(!String(decoding: journal, as: UTF8.self).contains(entwurf))
                        neustarts += 1
                    }
                }
            }
        }
        #expect(profile == 285 && angaben == 1140 && anfragen == 285 && korrekturen == 570 && neustarts == 2)
        print("FORMANGABE-V1", profile, angaben, anfragen, korrekturen, neustarts)
    }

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

    @Test func satzendeAbstandUndGrossschreibungBleibenOffen() throws {
        let f = try #require(Freifrage.finden("deutsch-5-bezug-v1"))
        let muster = "Wir warten, weil der Bus Verspätung hat."
        let allgemein = try #require(f.eingabehinweis("Ein anderer Satz"))
        for (eingabe, ort) in [
            ("Wir warten, weil der Bus Verspätung hat", "Schau auf das Satzende"),
            ("Wir warten, weil der Bus Verspätung hat?", "Schau auf das Satzende"),
            ("wir warten, weil der Bus Verspätung hat.", "ersten Buchstaben"),
            ("Wir warten, weil der bus Verspätung hat.", "Nomen"),
            ("Wir warten , weil der Bus Verspätung hat.", "vor dem Komma"),
            ("Wir warten,weil der Bus Verspätung hat.", "nach dem Komma"),
            ("Wir warten, weil der Bus Verspätung hat .", "vor dem Punkt"),
            ("Wir warten, weil der  Bus Verspätung hat.", "einziges Leerzeichen")
        ] {
            let tipp = try #require(f.eingabehinweis(eingabe))
            #expect(tipp.contains(ort) && !tipp.contains(muster) && !tipp.contains(eingabe))
            #expect(f.prüfen(eingabe) == .offen)
            #expect(f.eingabehinweis("Nicht " + eingabe) == allgemein)
        }
        #expect(f.eingabehinweis(muster) == nil)
        #expect(f.eingabehinweis("Wir warten weil, der Bus Verspätung hat.") == nil)
        #expect(f.eingabehinweis("Wir warten, weil der Bus keine Verspätung hat") == allgemein)
        #expect(f.eingabehinweis("Mein Name ist X. " + muster) == nil)
    }

    @Test func lampenReihePrueftDieFormOhneVerratDerSchaltfolge() throws {
        let f = try #require(Freifrage.finden("informatik-4-pixel-v2"))
        for (eingabe, ort) in [("101", "weniger Ziffern"), ("1 0", "weniger Ziffern"),
                              ("0 1 0 1", "Abstände"), ("1 0 1 0", "Abstände"),
                              ("0121", "beiden Ziffern"), ("0002", "beiden Ziffern")] {
            let tipp = try #require(f.eingabehinweis(eingabe))
            #expect(tipp.contains(ort) && !tipp.contains("0101") && !tipp.contains(eingabe))
            #expect(f.prüfen(eingabe) == .offen)
        }
        #expect(f.eingabehinweis("0101") == nil && f.eingabehinweis("1010") == nil)
        #expect(f.eingabehinweis("01010") == nil)
        #expect(f.eingabehinweis("1 oder 0") == f.eingabehinweis("Unklar"))
        #expect(f.eingabehinweis("Ich habe Angst. 101") == nil)
    }

    @Test func schleifenHinweisZaehltAlsHilfeUndNieAlsAbgabe() throws {
        for ort in Reisekanton.allCases {
            var h = Freiheft()
            let b = try öffnen(&h, "informatik-6-schleifen-v1", ort: ort)
            let f = b.frage
            for (eingabe, stelle) in [("rrrKAuu", "mitten"), ("rrrkauuu", "mitten"),
                                      ("RRR KA UU", "Leerstellen"), ("RRR KA UUU", "Leerstellen")] {
                let tipp = try #require(f.eingabehinweis(eingabe))
                #expect(tipp.contains(stelle) && !tipp.contains(eingabe) && !tipp.contains("RRRKAUU"))
                #expect(f.prüfen(eingabe) == .offen)
            }
            #expect(f.eingabehinweis("nicht RRR KA UU") == f.eingabehinweis("Unklar"))
            #expect(f.eingabehinweis("RRRKAUU") == nil && f.eingabehinweis("RRRKAUUU") == nil)
            let t = try weiter(&h, b, .formhinweisV1)
            #expect(t.formhinweis && t.abgaben.isEmpty && !t.fertig)
            let gut = try befund(f, "RRRKAUU")
            let ende = try weiter(&h, t, .abgeben(gut))
            let a = try #require(ende.abgaben.first)
            #expect(ende.fertig && ende.abgaben.count == 1 && a.befund.passt)
            #expect(a.formhinweis && !a.ohneHilfe && !ende.bericht.contains("rrrKAuu"))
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

    @Test func jederSchreibauftragHatZweiEigeneHilfenOhneAntwortwort() throws {
        let alle = Formschreibprobe.hilfen
        #expect(Set(alle.keys) == Set(Formschreibprobe.aufgaben.keys))
        #expect(Set(alle.values.flatMap { $0 }).count == 294)
        for (id, aufgabe) in Formschreibprobe.aufgaben {
            let paar = try #require(alle[id])
            #expect(paar.count == 2)
            for hilfe in paar {
                #expect((24...160).contains(hilfe.count))
                #expect(hilfe.last.map { ".!?".contains($0) } == true)
                #expect(!hilfe.contains("@") && !hilfe.contains("://") && !hilfe.contains("\n"))
                #expect(hilfe != aufgabe.frage && hilfe != aufgabe.grund)
                let wörter = hilfe.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
                let satz = " " + wörter.joined(separator: " ") + " "
                for antwort in aufgabe.loesungen {
                    let teile = antwort.lowercased().split { !$0.isLetter && !$0.isNumber }
                    let folge = " " + teile.joined(separator: " ") + " "
                    #expect(!satz.contains(folge), "Lösung im Tipp für \(id)")
                }
            }
        }
    }

    @Test func hilfenErstNachEinemVersuchUndInReihenfolge() throws {
        for (id, daten) in Formschreibprobe.aufgaben {
            var p = try #require(Formschreibprobe(für: id))
            p.helfen(1, von: p.fassung, aktiv: true)
            #expect(p.tipps.isEmpty && p.nächsteHilfe == nil)
            p.prüfen(daten.art == .zahl ? "9999" : "ProbeXYZ")
            let zeiger = p.fassung
            #expect(p.stand == .offen && p.nächsteHilfe == 1)
            p.helfen(2, von: zeiger, aktiv: true)
            p.helfen(1, von: zeiger, aktiv: false)
            #expect(p.tipps.isEmpty)
            p.helfen(1, von: zeiger, aktiv: true)
            p.helfen(1, von: zeiger, aktiv: true)
            #expect(p.tipps.count == 1 && p.nächsteHilfe == 2)
            p.helfen(2, von: zeiger, aktiv: true)
            #expect(p.tipps == Formschreibprobe.hilfen[id] && p.nächsteHilfe == nil)
            #expect(p.stand == .offen && p.rückmeldung?.contains(daten.grund) == false)
        }
    }

    @Test func gleicheTastaturmeldungLoeschtKeineRueckmeldung() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "2"
        let alt = p.fassung
        p.kontrollieren(&text, von: alt, aktiv: true)
        let geprüft = p.fassung
        #expect(alt != geprüft)
        p.ändern(&text, auf: "", von: alt, aktiv: true)
        p.ändern(&text, auf: "2", von: geprüft, aktiv: true)
        #expect(text == "2" && p.stand == .passt && p.kannVergleichen)
        p.ändern(&text, auf: "4", von: geprüft, aktiv: true)
        #expect(text == "4" && p.rückmeldung == nil && !p.kannVergleichen)
        p.vergleichen()
        #expect(p.stand == .bereit)
    }

    @Test func nachHilfeNochEinmalSelbstLoesenBeiAllenSchreibaufgaben() throws {
        for (id, daten) in Formschreibprobe.aufgaben {
            var p = try #require(Formschreibprobe(für: id))
            var text = daten.art == .zahl ? "9999" : "ProbeXYZ"
            p.kontrollieren(&text, von: p.fassung, aktiv: true)
            let alt = p.fassung
            p.helfen(1, von: alt, aktiv: true)
            p.erneut(&text, von: alt, aktiv: true)
            #expect(text.isEmpty && p.stand == .bereit && p.tipps.count == 1)
            #expect(p.fassung != alt && !p.kannVergleichen && p.nächsteHilfe == nil)
            p.ändern(&text, auf: "9999", von: alt, aktiv: true)
            #expect(text.isEmpty)
            let lösung = try #require(daten.loesungen.first)
            p.ändern(&text, auf: lösung, von: p.fassung, aktiv: true)
            p.kontrollieren(&text, von: p.fassung, aktiv: true)
            #expect(p.stand == .passt && !p.kannErneut && p.nächsteHilfe == nil)
            p.vergleichen()
            #expect(p.rückmeldung?.contains(daten.grund) == true)
            p.neu()
            #expect(p.tipps.isEmpty && p.rückmeldung == nil)
        }
    }

    @Test func schutzLeertEintragUndHilfenUndSperrtAlteEingabe() throws {
        for wert in ["123456", "ich habe Angst", "aaa@b.ch", String(repeating: "b", count: 2049)] {
            var p = try #require(Formschreibprobe(für: ziel))
            p.prüfen("4")
            let alt = p.fassung
            p.helfen(1, von: alt, aktiv: true)
            var text = "4"
            p.ändern(&text, auf: wert, von: alt, aktiv: true)
            p.kontrollieren(&text, von: alt, aktiv: true)
            p.ändern(&text, auf: wert, von: alt, aktiv: true)
            guard case .geschützt = p.stand else { Issue.record("Schutzmeldung fehlt"); continue }
            #expect(text.isEmpty && p.tipps.isEmpty && !p.kannVergleichen && !p.kannErneut)
            #expect(p.hörteile.allSatisfy { !$0.text.contains(wert) })
        }
    }

    @Test func schreibformatVorLernhilfeAuchOhneTastaturwechsel() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "2 cm"
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        guard case .form = p.stand else { Issue.record("Formhinweis fehlt"); return }
        p.helfen(1, von: p.fassung, aktiv: true)
        #expect(text == "2 cm" && p.kannErneut && p.tipps.isEmpty && !p.kannVergleichen)
        p.erneut(&text, von: p.fassung, aktiv: true)
        #expect(text.isEmpty && p.stand == .bereit)
        text = "  "
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        #expect(p.stand == .bereit)
    }

    @Test func inaktiveSchreibprobeNimmtKeineAktionAn() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4"
        let alt = p.fassung
        p.ändern(&text, auf: "2", von: alt, aktiv: false)
        p.kontrollieren(&text, von: alt, aktiv: false)
        #expect(text == "4" && p.stand == .bereit && p.fassung == alt)
        p.kontrollieren(&text, von: alt, aktiv: true)
        p.erneut(&text, von: p.fassung, aktiv: false)
        p.helfen(1, von: alt, aktiv: true)
        #expect(text == "4" && p.stand == .offen && p.tipps.isEmpty)
        p.neu()
        p.kontrollieren(&text, von: alt, aktiv: true)
        #expect(p.rückmeldung == nil)
    }

    @Test func vergleichBleibtBisZumBewusstenNeustartErhalten() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4"
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        let alt = p.fassung
        p.vergleichen()
        for id in [alt, p.fassung] {
            p.ändern(&text, auf: "2", von: id, aktiv: true)
            p.erneut(&text, von: id, aktiv: true)
            p.helfen(1, von: id, aktiv: true)
            p.kontrollieren(&text, von: id, aktiv: true)
        }
        #expect(p.stand == .verglichen && text == "4" && p.tipps.isEmpty)
        #expect(p.rückmeldung?.contains("Plätzen") == true)
    }

    @Test func schreibcodeBleibtBeimKorrigierenStellengenau() throws {
        var p = try #require(Formschreibprobe(für: "informatik-4-pixel-v2"))
        var text = "110"
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        p.helfen(1, von: p.fassung, aktiv: true)
        p.ändern(&text, auf: "0110", von: p.fassung, aktiv: true)
        #expect(p.stand == .bereit && p.tipps.count == 1)
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        #expect(p.stand == .passt && text == "0110")
    }

    @Test func nurGeoeffneteTippsInDerSprachauswahlOhneKindereingabe() throws {
        for (id, daten) in Formschreibprobe.aufgaben {
            var p = try #require(Formschreibprobe(für: id))
            let start = p.hörteile.map(\.text)
            let fremd = daten.art == .zahl ? "9999" : "ProbeXYZ"
            p.prüfen(fremd)
            let meldung = p.hörteile.map(\.text)
            let hilfen = try #require(Formschreibprobe.hilfen[id])
            for nummer in 1...2 {
                p.helfen(nummer, von: p.fassung, aktiv: true)
                let gesprochen = p.hörteile.map(\.text)
                #expect(gesprochen == meldung + Array(hilfen.prefix(nummer)))
                #expect(p.hörteile.suffix(nummer).allSatisfy { $0.fach == .deutsch })
                #expect(!gesprochen.contains { $0.contains(fremd) })
            }
            var text = fremd
            p.erneut(&text, von: p.fassung, aktiv: true)
            #expect(p.hörteile.map(\.text) == start + hilfen)
            p.neu()
            #expect(p.hörteile.map(\.text) == start)
        }
    }

    @Test func schreibtippsAendernWederAbgabeNochAuswahl() throws {
        var h = Freiheft()
        let blatt = try öffnen(&h, ziel)
        let übung = try weiter(&h, blatt, .formhilfeV1)
        let vorher = h
        var wahl = try #require(Formübung(auf: übung, tauschen: false))
        wahl.wählen(0)
        wahl.prüfen()
        let teile = wahl.hörteile.map(\.text)
        var p = try #require(wahl.schreibprobe)
        p.prüfen("4")
        p.helfen(1, von: p.fassung, aktiv: true)
        p.helfen(2, von: p.fassung, aktiv: true)
        #expect(p.tipps.count == 2)
        #expect(wahl.schreibprobe?.tipps.isEmpty == true)
        #expect(wahl.hörteile.map(\.text) == teile && h == vorher && übung.abgaben.isEmpty)
    }

    @Test func letzterTippHatVorrangVorVerzoegerterAntwort() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        #expect(p.lesewunsch == nil)
        p.prüfen("4")
        let antwort = try #require(p.lesewunsch)
        #expect(antwort.ziel == .antwort && p.erlaubt(antwort, aktiv: true))
        p.helfen(2, von: p.fassung, aktiv: true)
        #expect(p.lesewunsch == antwort)
        p.helfen(1, von: p.fassung, aktiv: true)
        let erster = try #require(p.lesewunsch)
        #expect(erster.ziel == .hilfe(1) && erster.fassung == antwort.fassung)
        #expect(!p.erlaubt(antwort, aktiv: true))
        p.helfen(2, von: p.fassung, aktiv: true)
        let zweiter = try #require(p.lesewunsch)
        #expect(zweiter.ziel == .hilfe(2) && p.erlaubt(zweiter, aktiv: true))
        #expect(!p.erlaubt(erster, aktiv: true))
        #expect(!p.erlaubt(zweiter, aktiv: false))
    }

    @Test func neuerVersuchLenktZumFrischenFeldBeiJederHilfestufe() throws {
        for (id, daten) in Formschreibprobe.aufgaben {
            for stufe in 0...2 {
                var p = try #require(Formschreibprobe(für: id))
                var text = daten.art == .zahl ? "9999" : "ProbeXYZ"
                p.kontrollieren(&text, von: p.fassung, aktiv: true)
                for i in 0..<stufe { p.helfen(i + 1, von: p.fassung, aktiv: true) }
                let alt = try #require(p.lesewunsch)
                p.erneut(&text, von: alt.fassung, aktiv: true)
                let feld = try #require(p.lesewunsch)
                #expect(feld.ziel == .eingabe && feld.fassung == p.fassung && feld.fassung != alt.fassung)
                #expect(!p.erlaubt(alt, aktiv: true))
                #expect(p.erlaubt(feld, aktiv: true) && text.isEmpty && p.tipps.count == stufe)
                p.ändern(&text, auf: "alt", von: alt.fassung, aktiv: true)
                #expect(p.lesewunsch == feld && text.isEmpty)
                let passend = try #require(daten.loesungen.first)
                p.ändern(&text, auf: passend, von: feld.fassung, aktiv: true)
                #expect(!p.erlaubt(feld, aktiv: true))
                p.kontrollieren(&text, von: feld.fassung, aktiv: true)
                #expect(p.lesewunsch?.ziel == .antwort && p.stand == .passt)
                let frage = try #require(p.rückmeldung)
                #expect(frage.contains("einen Tipp geöffnet") == (stufe == 1))
                #expect(frage.contains("beide Tipps geöffnet") == (stufe == 2))
                #expect(!frage.contains(daten.grund))
            }
        }
    }

    @Test func nurVergleichDarfZurAufgabeZurueckfuehren() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4"
        p.prüfen(text)
        let alt = try #require(p.lesewunsch)
        p.vonVorn(&text, von: p.fassung, aktiv: true)
        #expect(p.lesewunsch == alt && text == "4")
        p.helfen(1, von: p.fassung, aktiv: true)
        p.vergleichen()
        let vergleich = try #require(p.lesewunsch)
        #expect(vergleich.ziel == .vergleich && vergleich.fassung != alt.fassung)
        p.vonVorn(&text, von: alt.fassung, aktiv: true)
        p.vonVorn(&text, von: vergleich.fassung, aktiv: false)
        #expect(p.lesewunsch == vergleich && text == "4" && p.tipps.count == 1)
        p.vonVorn(&text, von: vergleich.fassung, aktiv: true)
        #expect(p.lesewunsch?.ziel == .aufgabe && p.stand == .bereit)
        #expect(text.isEmpty && p.tipps.isEmpty && !p.erlaubt(vergleich, aktiv: true))
    }

    @Test func nachVerlassenKeinVerspaeteterSprungZurTastatur() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4 cm"
        p.prüfen(text)
        let form = try #require(p.lesewunsch)
        #expect(form.ziel == .antwort && p.nächsteHilfe == nil)
        p.erneut(&text, von: form.fassung, aktiv: true)
        let feld = try #require(p.lesewunsch)
        p.neu()
        #expect(p.lesewunsch == nil && p.stand == .bereit)
        #expect(!p.erlaubt(feld, aktiv: true))
        p.ändern(&text, auf: "2", von: feld.fassung, aktiv: true)
        #expect(text.isEmpty && p.lesewunsch == nil)
    }

    @Test func schutzUeberschreibtTippUndVerrateneAngaben() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4"
        p.prüfen(text)
        p.helfen(1, von: p.fassung, aktiv: true)
        let tipp = try #require(p.lesewunsch)
        p.ändern(&text, auf: "aaa@b.ch", von: tipp.fassung, aktiv: true)
        p.kontrollieren(&text, von: tipp.fassung, aktiv: true)
        #expect(p.lesewunsch?.ziel == .antwort && p.tipps.isEmpty && text.isEmpty)
        #expect(!p.erlaubt(tipp, aktiv: true))
        #expect(p.hörteile.allSatisfy { !$0.text.contains("aaa@b.ch") })
        p.prüfen("2")
        #expect(p.rückmeldung?.contains("Tipp") == false)
    }

    @Test func neueWorteLoeschenLeseauftragIdentischeTastaturmeldungNicht() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4"
        p.prüfen(text)
        let alt = try #require(p.lesewunsch)
        p.ändern(&text, auf: "4", von: alt.fassung, aktiv: true)
        #expect(p.erlaubt(alt, aktiv: true))
        p.ändern(&text, auf: "2", von: alt.fassung, aktiv: true)
        #expect(p.lesewunsch == nil && p.fassung == alt.fassung)
        p.kontrollieren(&text, von: alt.fassung, aktiv: true)
        #expect(p.stand == .passt && p.lesewunsch?.ziel == .antwort)
        #expect(!p.erlaubt(alt, aktiv: true))
    }

    @Test func schreibprobeZahlenformErklaertDenEintragOhneLoesungsabgleich() throws {
        var anzahl = 0
        for (id, daten) in Formschreibprobe.aufgaben where daten.art == .zahl {
            var p = try #require(Formschreibprobe(für: id))
            anzahl += 1
            for (eintrag, wort) in [("3 cm", "Einheit"), ("17Fr.", "Einheit"), ("3 + 4", "Rechenweg"),
                                     ("8:4", "Rechenweg"), ("2,5", "ganze Zahl"), ("12.0", "ganze Zahl"),
                                     ("3xyz", "eine bis vier"), ("m", "eine bis vier"), ("-3", "eine bis vier")] {
                var text = eintrag
                p.kontrollieren(&text, von: p.fassung, aktiv: true)
                guard case .form(let hinweis) = p.stand else { Issue.record("Antwortform fehlt"); continue }
                #expect(text == eintrag && hinweis.contains(wort))
                if eintrag.count > 1 { #expect(!hinweis.contains(eintrag)) }
                #expect(p.nächsteHilfe == nil && !p.kannVergleichen && p.kannErneut)
                #expect(p.hörteile.first?.text == hinweis)
            }
            let lösung = try #require(daten.loesungen.first)
            p.prüfen(lösung)
            #expect(p.stand == .passt)
        }
        #expect(anzahl == 74)
    }

    @Test func schreibprobeNurBeobachteteZeichenBenennen() throws {
        let fälle = [
            ("informatik-4-pixel-v2", "11", "vier Lichter", "1010"),
            ("informatik-4-pixel-v2", "0102", "Null oder eine Eins", "1010"),
            ("informatik-4-pixel-v2", "0 1 1 0", "nebeneinander", "1010"),
            ("informatik-6-schleifen-v1", "lax", "Grossbuchstaben", "XAX"),
            ("informatik-6-schleifen-v1", "LA Z", "Abstand", "XAX"),
            ("deutsch-2-nomen-zusatz", "bälle", "Grossbuchstaben", "Kugeln"),
            ("deutsch-2-nomen-zusatz", "Ball.", "Punkt", "Kugeln"),
            ("deutsch-5-bezug-v1", "Ein Satz.", "Komma", "Etwas, das fehlt."),
            ("deutsch-5-bezug-v1", "Ein Satz, der endet", "Schlusspunkt", "Etwas, das fehlt.")
        ]
        for (id, eingabe, hinweis, andere) in fälle {
            var p = try #require(Formschreibprobe(für: id))
            let lösung = try #require(Formschreibprobe.aufgaben[id]?.loesungen.first)
            p.prüfen(eingabe)
            let text = try #require(p.rückmeldung)
            #expect(p.stand == .offen && text.contains(hinweis) && p.tipps.isEmpty && p.nächsteHilfe == 1)
            #expect(!text.contains(eingabe) && !text.contains(lösung))
            #expect(p.hörteile.first?.text == text)
            p.prüfen(andere)
            #expect(p.stand == .offen && p.rückmeldung?.contains(hinweis) == false)
            p.prüfen(lösung)
            #expect(p.stand == .passt && p.rückmeldung?.contains(hinweis) == false)
        }
    }

    @Test func einfuegenUeberDerGrenzeLeertSofortOhneTeilantwort() throws {
        let bis = String(repeating: "a", count: 80)
        let unicode = "a" + String(repeating: "\u{0300}", count: 160)
        #expect(unicode.count == 1 && unicode.utf8.count == 321)
        for wert in [bis + "x", unicode, "2" + String(repeating: " ", count: 3000)] {
            var p = try #require(Formschreibprobe(für: ziel))
            p.prüfen("4")
            let alt = p.fassung
            p.helfen(1, von: alt, aktiv: true)
            var text = "4"
            p.ändern(&text, auf: wert, von: alt, aktiv: false)
            #expect(p.fassung == alt && text == "4" && p.tipps.count == 1)
            p.ändern(&text, auf: wert, von: alt, aktiv: true)
            guard case .geschützt = p.stand else { Issue.record("Lange Eingabe übernommen"); continue }
            #expect(p.fassung != alt && text.isEmpty && p.tipps.isEmpty && p.lesewunsch?.ziel == .antwort)
            #expect(!p.kannVergleichen && p.hörteile.allSatisfy { !$0.text.contains(wert) })
            p.ändern(&text, auf: "2", von: alt, aktiv: true)
            #expect(text.isEmpty)
            p.ändern(&text, auf: bis, von: p.fassung, aktiv: true)
            #expect(text == bis && p.stand == .bereit && p.lesewunsch == nil)
        }
    }

    @Test func beimEinfuegenGehtSchutzVorFormUndLaenge() throws {
        for (wert, grund) in [("ich habe Angst ", Hausblatt.Hinweis.hilfe), ("aaa@b.ch ", .privat)] {
            var p = try #require(Formschreibprobe(für: ziel))
            var text = ""
            p.ändern(&text, auf: wert + String(repeating: "a", count: 80), von: p.fassung, aktiv: true)
            #expect(p.stand == .geschützt(grund.text) && text.isEmpty)
            #expect(p.hörteile.allSatisfy { !$0.text.contains(wert) })
            if grund == .hilfe {
                p.ändern(&text, auf: wert + String(repeating: "ä", count: 1600), von: p.fassung, aktiv: true)
                #expect(p.stand == .geschützt(grund.text) && text.isEmpty)
            }
            p.prüfen("123456 cm")
            #expect(p.stand == .geschützt(Hausblatt.Hinweis.privat.text))
        }
    }

    @Test func eintragVerbessernMitAllenGeoeffnetenHilfenUndOhneAlteTastatur() throws {
        var geprüft = 0
        for (id, daten) in Formschreibprobe.aufgaben {
            for zahl in 0...2 {
                var p = try #require(Formschreibprobe(für: id))
                var text = daten.art == .zahl ? "9999" : "ProbeXYZ"
                let vorher = text
                p.kontrollieren(&text, von: p.fassung, aktiv: true)
                let alt = p.fassung
                for i in 0..<zahl { p.helfen(i + 1, von: alt, aktiv: true) }
                let hilfen = p.tipps
                let lesen = try #require(p.lesewunsch)
                p.überarbeiten(von: alt, aktiv: false)
                #expect(p.stand == .offen && p.lesewunsch == lesen)
                p.überarbeiten(von: alt, aktiv: true)
                let feld = try #require(p.lesewunsch)
                #expect(p.fassung != alt && p.erlaubt(feld, aktiv: true))
                #expect(feld.ziel == .eingabe && !p.erlaubt(lesen, aktiv: true))
                #expect(p.stand == .bereit && p.rückmeldung == nil && !p.kannVergleichen)
                p.ändern(&text, auf: "", von: alt, aktiv: true)
                p.erneut(&text, von: alt, aktiv: true)
                p.kontrollieren(&text, von: alt, aktiv: true)
                p.überarbeiten(von: feld.fassung, aktiv: true)
                #expect(p.lesewunsch == feld && text == vorher && p.tipps == hilfen)
                let passend = try #require(daten.loesungen.first)
                p.ändern(&text, auf: passend, von: feld.fassung, aktiv: true)
                p.kontrollieren(&text, von: feld.fassung, aktiv: true)
                let angenommen = p.fassung
                p.überarbeiten(von: angenommen, aktiv: true)
                #expect(p.stand == .passt && p.fassung == angenommen && p.tipps == hilfen)
                p.vergleichen()
                p.überarbeiten(von: p.fassung, aktiv: true)
                #expect(p.stand == .verglichen && p.lesewunsch?.ziel == .vergleich)
                geprüft += 1
            }
        }
        #expect(geprüft == 441)
    }

    @Test func formfehlerLaesstSichVerbessernSchutzmeldungBleibtGesperrt() throws {
        var p = try #require(Formschreibprobe(für: ziel))
        var text = "4 cm"
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        let alt = p.fassung
        p.überarbeiten(von: alt, aktiv: true)
        let feld = p.fassung
        #expect(feld != alt && text == "4 cm" && p.lesewunsch?.ziel == .eingabe)
        p.ändern(&text, auf: "4", von: feld, aktiv: true)
        p.kontrollieren(&text, von: feld, aktiv: true)
        p.überarbeiten(von: alt, aktiv: true)
        #expect(p.stand == .offen && p.lesewunsch?.ziel == .antwort)
        p.helfen(1, von: p.fassung, aktiv: true)
        #expect(p.tipps.first?.contains("insgesamt") == true)
        p.ändern(&text, auf: "aaa@b.ch", von: p.fassung, aktiv: true)
        p.kontrollieren(&text, von: p.fassung, aktiv: true)
        let gesperrt = p.fassung
        p.überarbeiten(von: gesperrt, aktiv: true)
        #expect(text.isEmpty && p.tipps.isEmpty && p.fassung == gesperrt)
        #expect(!p.kannErneut && p.lesewunsch?.ziel == .antwort)
        #expect(!p.hörteile.contains { $0.text.contains("aaa@b.ch") || $0.text.contains("insgesamt") })
    }

    @Test func richtigeDenkfrageErstNachTippOhneAuswertungDesRechenwegs() throws {
        let aufgaben = Formschreibprobe.aufgaben.filter {
            $0.key.hasPrefix("ma-") || $0.key.hasPrefix("mathematik-")
        }
        #expect(aufgaben.count == 18)
        #expect(Set(aufgaben.keys) == Set(Formschreibprobe.denkfragen.keys))
        var fragen = Set<String>()
        for (id, daten) in aufgaben {
            let linien = try #require(Formschreibprobe.denkfragen[id])
            let standard = try #require(Formschreibprobe.hilfen[id])
            #expect(linien.count == 2 && daten.art == .zahl)
            for (wert, tipp) in linien {
                let neu = fragen.insert(tipp).inserted
                #expect(neu && tipp.hasSuffix("?") && !tipp.contains(where: \.isNumber))
                #expect(!daten.loesungen.contains(wert) && !standard.contains(tipp))
                var p = try #require(Formschreibprobe(für: id))
                var text = String(repeating: "0", count: 4 - wert.count) + wert
                p.kontrollieren(&text, von: p.fassung, aktiv: true)
                #expect(p.stand == .offen && p.tipps.isEmpty)
                #expect(!p.hörteile.contains { $0.text.contains(tipp) })
                p.helfen(1, von: p.fassung, aktiv: true)
                #expect(p.tipps == [tipp] && p.hörteile.last?.text == tipp)
                p.überarbeiten(von: p.fassung, aktiv: true)
                p.ändern(&text, auf: "9999", von: p.fassung, aktiv: true)
                p.kontrollieren(&text, von: p.fassung, aktiv: true)
                p.helfen(2, von: p.fassung, aktiv: true)
                #expect(p.tipps == [tipp, standard[1]])
                p.erneut(&text, von: p.fassung, aktiv: true)
                #expect(text.isEmpty && p.tipps == [tipp, standard[1]])
                p.neu()
                p.prüfen(wert)
                p.überarbeiten(von: p.fassung, aktiv: true)
                p.prüfen("9999")
                p.helfen(1, von: p.fassung, aktiv: true)
                #expect(p.tipps == [standard[0]])
            }
        }
        #expect(fragen.count == 36)
    }
}
