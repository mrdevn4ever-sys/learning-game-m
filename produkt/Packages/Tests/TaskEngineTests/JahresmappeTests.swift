import Foundation
import Testing
@testable import TaskEngine

struct JahresmappeTests {
    typealias K = Jahresmappe.Kennung
    typealias S = Jahresmappe.Schritt
    private let tag: Int64 = 86_400

    private func tun(_ heft: inout Lernreise, _ id: K, _ s: S, _ zeit: Int64 = 100) {
        let ok = heft.anwenden(.jahresauftragV1(id, s), zeit: zeit)
        #expect(ok, "\(id.id) · \(s)")
    }

    private func abweisen(_ heft: inout Lernreise, _ id: K, _ s: S, _ zeit: Int64 = 100) {
        let alt = heft
        let ok = heft.anwenden(.jahresauftragV1(id, s), zeit: zeit)
        #expect(!ok && alt == heft, "\(id.id) · \(s)")
    }

    @Test func einschaetzungUndVergleichNachNeustart() throws {
        let hinweis = "Deine Einschätzung zum ersten Auftrag ist noch offen."
        let grenze = "Die praktische Arbeit und ihre Ausführung bleiben ungeprüft. Weitere Hilfen sind unbekannt."
        var profile = 0, offen = 0, abgeschlossen = 0, geladen = 0, eulen = 0
        for a in Jahresauftrag.alle {
            let karte = try #require(Jahreshilfe.karten[a.bezug])
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                profile += 1
                for richtig in [false, true] {
                    let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                    defer { try? FileManager.default.removeItem(at: basis) }
                    func speicher() throws -> Reisespeicher {
                        try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
                    }
                    let datei = try speicher()
                    var h = try datei.laden()
                    let id = K(ort, a.id, 1)
                    func sichern(_ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
                        let alt = h
                        try #require(h.anwenden(aktion, zeit: zeit) == true)
                        try datei.speichern(h, nach: alt)
                    }
                    func lesen() throws -> Jahresmappe.Blatt {
                        let neu = try speicher().laden()
                        try #require(neu == h)
                        h = neu
                        let b = try #require(h.jahresmappe.letzter(a, in: ort))
                        let auszug = try #require(h.bericht(teile: [.jahr]))
                        #expect(auszug.contains(b.bericht) && h.bericht().contains(b.bericht))
                        #expect(b.bericht.hasSuffix(grenze))
                        geladen += 1
                        return b
                    }
                    if ort != h.kanton || a.stufe != h.stufe {
                        try sichern(.profil(ort, a.stufe), 1)
                    }
                    let wahl = richtig ? a.richtig : 1 - a.richtig
                    for s: S in [.öffnen, .vorgehen(.planen, nil), .wählen(wahl)] {
                        try sichern(.jahresauftragV1(id, s), 100)
                    }
                    let davor = try #require(h.jahresmappe.blätter.last)
                    #expect(davor.offeneErsteEinschätzung == nil && davor.passt == nil)
                    #expect(!davor.bericht.contains(a.frage) && !davor.bericht.contains(hinweis))
                    try sichern(.jahresauftragV1(id, .bestätigen), 100)
                    let erstes = try lesen()
                    #expect(erstes.offeneErsteEinschätzung == hinweis && erstes.angabe == nil)
                    #expect(erstes.bericht.components(separatedBy: hinweis).count == 2)
                    #expect(erstes.passt == richtig && !erstes.bericht.contains("Eigener Vergleich · "))
                    offen += 1

                    let eigene: Jahresmappe.Eindruck = richtig ? .passt : .offen
                    try sichern(.jahresauftragV1(id, .einschätzen(eigene)), 100)
                    let pause = try #require(h.jahresmappe.blätter.last)
                    #expect(pause.offeneErsteEinschätzung == nil && !pause.bericht.contains(hinweis))
                    #expect(pause.bericht.contains("Eigener Vergleich · " + eigene.text))
                    let start = richtig ? 100 + 3 * tag : 100
                    try sichern(.jahresauftragV1(id, .übertragen), start)
                    let zweites = try #require(h.jahresmappe.blätter.last)
                    #expect(zweites.frühGeöffnet == !richtig)
                    try sichern(.jahresauftragV1(id, .vergleichen), start)
                    let vergleich = try #require(h.jahresmappe.blätter.last)
                    #expect(vergleich.weitererVergleich == karte.vergleich && vergleich.rückblick == nil)
                    for b in [davor, erstes, pause, zweites, vergleich] {
                        #expect(b.vergleichImRückblick == nil)
                        #expect(!b.bericht.contains(a.probe) && !b.bericht.contains(karte.vergleich))
                        #expect(!b.bericht.contains("Erster Auftrag · "))
                    }
                    let zweite: Jahresmappe.Eindruck = richtig ? .offen : .unsicher
                    try sichern(.jahresauftragV1(id, .rückblick(zweite)), start)
                    let ende = try lesen()
                    let texte = try #require(ende.vergleichImRückblick)
                    #expect(texte.beispiel == a.probe && texte.prüfung == karte.vergleich)
                    #expect(ende.weitererVergleich == nil && ende.ergebnis == erstes.ergebnis)
                    #expect(ende.angabe == eigene && ende.rückblick == zweite)
                    #expect(!ende.bericht.contains(hinweis) && !ende.bericht.contains("Der Rückblick ist noch offen."))
                    for zeile in ["Erster Auftrag · " + a.auftrag, "Beispiel zum zweiten Auftrag · " + a.probe,
                                  "Prüfe deinen Weg · " + karte.vergleich,
                                  "Eigene Angabe zur zweiten Aufgabe · " + zweite.text] {
                        #expect(ende.bericht.components(separatedBy: zeile).count == 2)
                    }
                    for text in [a.wechsel, texte.beispiel, texte.prüfung] {
                        let teile = try #require(a.sprechstücke(text))
                        #expect(teile.map(\.text).joined() == text)
                    }
                    if a.bezug == "bne-3-praxis-v1" {
                        #expect(ende.bericht.contains("Nachbartisch") && ende.bericht.contains("Rahmen"))
                        #expect(!ende.bericht.contains("3 Franken") && !ende.bericht.contains("zwei Gruppen"))
                        #expect(!ende.bericht.contains("Tonvogel"))
                        eulen += 1
                    }
                    abgeschlossen += 1
                }
            }
        }
        #expect(profile == 124 && offen == 248 && abgeschlossen == 248 && geladen == 496 && eulen == 4)
        print("JAHRESRUECKBLICK-V1", profile, offen, abgeschlossen, geladen, eulen)
    }

    @Test func allePruefplaeneUndFachverweise() throws {
        #expect(Jahresauftrag.alle.count == 64)
        var alle = Set<String>()
        for ort in Reisekanton.allCases {
            var proKanton = Set<String>()
            var bezüge = 0
            for klasse in 1...6 {
                for fach in ort.fächer(stufe: klasse) {
                    let p = try #require(Lernpfad(fach: fach, stufe: klasse, kanton: ort))
                    let aufträge = Jahresauftrag.angebote(p)
                    #expect(aufträge.map(\.bezug) == p.anwendungen.map(\.id))
                    #expect(!aufträge.isEmpty)
                    for a in aufträge {
                        let kapitel = try #require(a.kapitel)
                        #expect(kapitel.fach == fach && a.stufe == klasse)
                        #expect(kapitel.frage != a.auftrag && kapitel.frage != a.frage && kapitel.beispiel != a.beispiel)
                        #expect(kapitel.weiter != a.wechsel && a.wechsel != a.auftrag)
                        let quelle = try #require(a.einordnung(ort))
                        if fach == .bne {
                            #expect(quelle.contains("Themenbezug"))
                        } else {
                            let fund = try #require(Kapitelbezug.für(a.bezug, kanton: ort))
                            #expect(quelle.contains(fund.code))
                            bezüge += 1
                        }
                        alle.insert(a.id)
                        proKanton.insert(a.id)
                    }
                }
            }
            #expect(proKanton.count == 62 && bezüge == 56)
        }
        #expect(alle.count == 64)
        #expect(Jahresauftrag.finden("mathematik-1-praxis-v1") == nil)
    }

    @Test func jedeWahlBeideKantoneAlleHilfestufenUndVerdeckterWechsel() {
        var anzahl = 0
        for a in Jahresauftrag.alle {
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                for wahl in 0...1 {
                    for stufe in 0...3 {
                        var heft = Lernreise()
                        if ort != .luzern || a.stufe != 1 { heft.anwenden(.profil(ort, a.stufe)) }
                        let id = K(ort, a.id, 1)
                        tun(&heft, id, .öffnen)
                        for i in 0..<stufe { tun(&heft, id, .hilfe(i + 1)) }
                        tun(&heft, id, .vorgehen(.planen, nil))
                        tun(&heft, id, .wählen(wahl))
                        #expect(heft.jahresmappe.blätter.last?.passt == nil)
                        tun(&heft, id, .bestätigen)
                        #expect(heft.jahresmappe.blätter.last?.passt == (wahl == a.richtig))
                        #expect(heft.jahresmappe.blätter.last?.hilfe == stufe)
                        tun(&heft, id, .einschätzen(.passt))
                        let tage = wahl == a.richtig && stufe == 0 ? 3 : 1
                        #expect(heft.jahresmappe.empfehlung(id, jetzt: 100) == .inTagen(tage))
                        let ziel = 100 + tag * Int64(tage)
                        #expect(heft.jahresmappe.empfehlung(id, jetzt: ziel - 1) == .inTagen(1))
                        #expect(heft.jahresmappe.empfehlung(id, jetzt: ziel) == .fällig)
                        tun(&heft, id, .übertragen, ziel)
                        #expect(heft.jahresmappe.blätter.last?.phase == .übertragen)
                        #expect(heft.jahresmappe.blätter.last?.abstand == ziel - 100)
                        tun(&heft, id, .vergleichen, ziel)
                        tun(&heft, id, .rückblick(.unsicher), ziel)
                        let b = heft.jahresmappe.blätter.last
                        #expect(b?.phase == .fertig && b?.rückblick == .unsicher && b?.angabe == .passt)
                        #expect(b?.passt == (wahl == a.richtig))
                        #expect(heft.verlauf.isEmpty && heft.kapitelnotizen.isEmpty)
                        #expect(heft.jahresmappe.nächsteKennung(a, in: ort) == K(ort, a.id, 2))
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 992)
    }

    @Test func schutzVorSpruengenDoppelabgabenUndFalschenKennungen() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let id = K(.luzern, a.id, 1)
        var heft = Lernreise()
        for falsch in [K(.bern, a.id, 1), K(.luzern, a.id, 0), K(.luzern, a.id, Int.max),
                       K(.luzern, a.bezug, 1), K(.luzern, "jahr-v1-mathematik-2-praxis-v1", 1),
                       K(.luzern, "jahr-v1-franzoesisch-3-praxis-v1", 1)] {
            abweisen(&heft, falsch, .öffnen)
        }
        abweisen(&heft, id, .bestätigen)
        tun(&heft, id, .öffnen)
        let andere: [S] = [.öffnen, .hilfe(0), .hilfe(2), .hilfe(Int.max), .mitlesen, .wählen(0),
                           .bestätigen, .einschätzen(.passt), .übertragen, .vergleichen, .rückblick(.üben)]
        for s in andere { abweisen(&heft, id, s) }
        var ton = Kapitelton()
        ton.stimmeFehlt()
        abweisen(&heft, id, .vorgehen(.erzählen, ton.stand))
        tun(&heft, id, .hilfe(1))
        abweisen(&heft, id, .hilfe(1))
        tun(&heft, id, .vorgehen(.offen, nil))
        for s in [S.hilfe(2), .wählen(2), .wählen(-1), .bestätigen, .vorgehen(.legen, nil)] {
            abweisen(&heft, id, s)
        }
        tun(&heft, id, .wählen(1-a.richtig))
        tun(&heft, id, .wählen(a.richtig))
        abweisen(&heft, id, .wählen(a.richtig))
        tun(&heft, id, .bestätigen)
        for s in [S.wählen(1-a.richtig), .bestätigen, .hilfe(2), .übertragen, .vergleichen] {
            abweisen(&heft, id, s)
        }
        tun(&heft, id, .einschätzen(.offen))
        abweisen(&heft, id, .vergleichen)
        tun(&heft, id, .übertragen)
        abweisen(&heft, id, .rückblick(.passt))
        tun(&heft, id, .vergleichen)
        tun(&heft, id, .rückblick(.offen))
        abweisen(&heft, id, .rückblick(.passt))
        abweisen(&heft, id, .öffnen)
        tun(&heft, K(.luzern, a.id, 2), .öffnen)
        let neu = try #require(heft.jahresmappe.blätter.last)
        #expect(neu.hilfe == 0 && neu.weg == nil && neu.wahl == nil && neu.abstand == nil)
    }

    @Test func zeitgrenzeAuchNachUhrwechselInAnderemFach() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-deutsch-1-praxis-v1"))
        let id = K(.luzern, a.id, 1)
        for modus in 0...4 {
            var heft = Lernreise()
            for s in [S.öffnen, .vorgehen(.schreiben, nil), .wählen(a.richtig), .bestätigen] {
                tun(&heft, id, s)
            }
            tun(&heft, id, .einschätzen(.unsicher), modus == 0 ? 0 : 200)
            #expect(heft.jahresmappe.empfehlung(id, jetzt: 200 + tag, uhrUnsicher: true) == .zeitOffen)
            if modus == 1 || modus == 2 {
                heft.anwenden(.profil(.bern, 3), zeit: 210)
                heft.anwenden(.profil(.luzern, 1), zeit: modus == 1 ? 205 : 0)
            }
            let jetzt = modus == 3 ? 199 : 200 + tag
            let plan: Jahresmappe.Empfehlung = modus == 4 ? .fällig : .zeitOffen
            #expect(heft.jahresmappe.empfehlung(id, jetzt: jetzt) == plan)
            tun(&heft, id, .übertragen, jetzt)
            let b = try #require(heft.jahresmappe.blätter.last)
            #expect(b.abstand == (modus == 4 ? tag : nil))
            #expect(b.bericht.contains("Abstand unklar") == (modus != 4))
        }
    }

    @Test func alleSprachjahreMitLesefassungUndGetrenntemTon() throws {
        let sprachfälle = Jahresauftrag.alle.filter(\.sprache)
        #expect(sprachfälle.count == 8)
        for a in sprachfälle {
            let hörtext = try #require(a.hörtext)
            #expect(!a.anleitung.contains(hörtext))
            let stücke = try #require(a.sprechstücke(a.auftrag))
            #expect(stücke.first?.sprache == a.fach && stücke.last?.sprache == .deutsch)
            #expect(stücke.map(\.text).joined() == a.auftrag)
            let deutsch = a.bezug == "englisch-4-praxis-v1" || a.bezug == "franzoesisch-5-praxis-v1"
            #expect(a.antwortsprache == (deutsch ? Reisefach.deutsch : a.fach))
            let ort: Reisekanton = a.fach == .englisch ? .luzern : .bern
            for fall in 0...4 {
                var heft = Lernreise()
                heft.anwenden(.profil(ort, a.stufe))
                let id = K(ort, a.id, 1)
                tun(&heft, id, .öffnen)
                var ton = Kapitelton()
                if fall == 0 { ton.stimmeFehlt() }
                if (1...3).contains(fall), let anfrage = ton.beginnen(), fall != 3 {
                    ton.antwort(anfrage, gestartet: fall == 1)
                }
                if fall % 2 == 0 {
                    tun(&heft, id, .mitlesen)
                    abweisen(&heft, id, .mitlesen)
                }
                tun(&heft, id, .vorgehen(.erzählen, ton.stand))
                let b = try #require(heft.jahresmappe.blätter.last)
                #expect(b.ton == ton.stand && b.mitgelesen == (fall % 2 == 0))
                #expect((b.ton?.start == true) == (fall == 1))
                #expect((b.ton?.ungeklärt == true) == (fall == 3))
                abweisen(&heft, id, .mitlesen)
            }
        }
    }

    @Test func inaktivesFachOffeneSpielrundeUndFalscherZeitraum() throws {
        var heft = Lernreise()
        let fr = K(.luzern, "jahr-v1-franzoesisch-3-praxis-v1", 1)
        heft.anwenden(.profil(.luzern, 3), zeit: 50)
        abweisen(&heft, fr, .öffnen)
        let en = K(.luzern, "jahr-v1-englisch-3-praxis-v1", 1)
        abweisen(&heft, en, .öffnen, -1)
        abweisen(&heft, en, .öffnen, Int64.max)
        let b = try #require(Jahresbilanz(heft: heft, fach: .englisch))
        heft.anwenden(b.start)
        #expect(heft.runde != nil)
        abweisen(&heft, en, .öffnen)
    }
}

extension JahresmappeTests {
    private func bisZumSchluss(_ a: Jahresauftrag, _ ort: Reisekanton, wahl: Int,
                               davor: Jahresmappe.Eindruck = .passt, danach: Jahresmappe.Eindruck = .passt,
                               hilfe: Bool = false, weg: Jahresmappe.Vorgehen = .erzählen) -> Lernreise {
        var h = Lernreise()
        if ort != .luzern || a.stufe != 1 { h.anwenden(.profil(ort, a.stufe), zeit: 99) }
        let id = K(ort, a.id, 1)
        tun(&h, id, .öffnen)
        if hilfe { tun(&h, id, .hilfe(1)) }
        tun(&h, id, .vorgehen(weg, nil))
        tun(&h, id, .wählen(wahl))
        tun(&h, id, .bestätigen)
        tun(&h, id, .einschätzen(davor))
        tun(&h, id, .übertragen, 110)
        tun(&h, id, .vergleichen, 120)
        tun(&h, id, .rückblick(danach), 130)
        return h
    }

    @Test func neuerVergleichFuerJedenJahresauftrag() throws {
        var fragen = Set<String>(), gründe = Set<String>(), links = 0
        for a in Jahresauftrag.alle {
            let k = try #require(a.ideenvergleich)
            #expect(k.ideen.count == 2 && k.ideen.indices.contains(k.richtig))
            #expect(k.frage.hasSuffix("?") && k.weiter.hasSuffix("?"))
            #expect(k.ideen.allSatisfy { $0.count <= 88 })
            #expect(k.texte.allSatisfy { (5...200).contains($0.count) && $0 == $0.trimmingCharacters(in: .whitespacesAndNewlines) })
            #expect(Set(k.texte).count == 8)
            // Dieselben Feldgrenzen wie in der eigenständigen Inhaltsprüfung.
            let kurz = [k.frage, k.tipp, k.schritt, k.weiter, k.beispiel]
            for text in kurz {
                #expect(text.count <= 155, "\(a.id) · \(text.count) Zeichen · \(text)")
            }
            let vor = [a.auftrag, a.frage, a.wechsel, a.zusatzfrage?.frage ?? ""]
            #expect(!vor.contains(k.frage) && !vor.contains(k.weiter))
            if k.richtig == 0 { links += 1 }
            fragen.formUnion([k.frage, k.weiter])
            gründe.insert(k.grund)
        }
        #expect(fragen.count == 128 && gründe.count == 64 && links == 32)
    }

    @Test func keinVergleichVorDemRueckblick() throws {
        var heft = Lernreise()
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let id = K(.luzern, a.id, 1)
        let schritte: [S] = [.öffnen, .vorgehen(.zeichnen, nil), .wählen(1), .bestätigen,
                             .einschätzen(.offen), .übertragen, .vergleichen]
        for schritt in schritte {
            tun(&heft, id, schritt)
            let b = try #require(heft.jahresmappe.blätter.last)
            #expect(Jahresvergleich(b) == nil)
        }
        tun(&heft, id, .rückblick(.offen))
        let b = try #require(heft.jahresmappe.blätter.last)
        #expect(Jahresvergleich(b)?.id == id)
    }

    @Test func vergleichJeNachWahlUndEigenerAngabe() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        for vorher in Jahresmappe.Eindruck.allCases {
            for nachher in Jahresmappe.Eindruck.allCases {
                for i in 0...1 {
                    for hilfe in [false, true] {
                        let h = bisZumSchluss(a, .luzern, wahl: i, davor: vorher, danach: nachher, hilfe: hilfe)
                        let b = try #require(h.jahresmappe.blätter.last)
                        let r = try #require(Jahresvergleich(b))
                        let mitTipp = [vorher, nachher].contains(.unsicher) || [vorher, nachher].contains(.üben)
                        if i != a.richtig { #expect(r.weg == .unterschied && r.hilfe == 1) }
                        else if mitTipp { #expect(r.weg == .mitTipp && r.hilfe == 1) }
                        else if hilfe || vorher == .offen || nachher == .offen {
                            #expect(r.weg == .eigenerVersuch && r.hilfe == 0)
                        } else { #expect(r.weg == .begründen && r.hilfe == 0) }
                    }
                }
            }
        }
    }

    @Test func neuesBeispielHaeltTerminUndBerichtUnveraendert() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for a in Jahresauftrag.alle where ort.fächer(stufe: a.stufe).contains(a.fach) {
                for wahl in [0, 1] {
                    let heft = bisZumSchluss(a, ort, wahl: wahl)
                    let b = try #require(heft.jahresmappe.blätter.last)
                    let alt = b.bericht
                    let ziel = try #require(heft.jahresmappe.termin(b.id, jetzt: 131))
                    for i in [0, 1] {
                        var r = try #require(Jahresvergleich(b))
                        #expect(r.wahl == nil && r.passt == nil && r.rückmeldung == nil)
                        let start = r.anwenden(.wählen(1 - i))
                        let neu = r.anwenden(.wählen(i))
                        #expect(start && neu && r.wahl == i && r.passt == nil && r.rückmeldung == nil)
                        let bestätigt = r.anwenden(.bestätigen)
                        #expect(bestätigt && r.passt == (i == r.karte.richtig))
                        #expect(r.rückmeldung?.contains("noch nicht") == (i != r.karte.richtig))
                        let wechsel = r.anwenden(.wechseln)
                        #expect(wechsel && r.phase == .selber)
                        let gezeigt = r.anwenden(.aufdecken)
                        #expect(gezeigt && r.phase == .aufgedeckt)
                        #expect(heft.jahresmappe.termin(b.id, jetzt: 131) == ziel)
                        #expect(heft.jahresmappe.blätter.last?.bericht == alt)
                        #expect(heft.jahresmappe.empfehlung(b.id, jetzt: ziel) == .fällig)
                        #expect(Jahresvergleich(b)?.wahl == nil)
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 496)
    }

    @Test func hilfeUndVorzeigenLoeschenNurDieOffeneAuswahl() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let h = bisZumSchluss(a, .luzern, wahl: a.richtig)
        let b = try #require(h.jahresmappe.blätter.last)
        for i in [-1, 0, 1] {
            var r = try #require(Jahresvergleich(b))
            if i >= 0 { _ = r.anwenden(.wählen(i)) }
            for stufe in [1, 2] {
                let vorher = r.anwenden(.vorzeigen)
                let ok = r.anwenden(.hilfe)
                #expect(!vorher && ok && r.hilfe == stufe && r.rückmeldung == nil)
            }
            let voll = r.anwenden(.hilfe)
            let zeigen = r.anwenden(.vorzeigen)
            #expect(!voll && zeigen && r.wahl == nil && r.passt == nil)
            #expect(r.rückmeldung?.contains("keine Wahl bestätigt") == true)
            #expect(r.phase == .erklären && b.passt == true)
        }
    }

    @Test func keinSprungUndKeineNachtraeglicheWertung() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let h = bisZumSchluss(a, .luzern, wahl: 1)
        let b = try #require(h.jahresmappe.blätter.last)
        var r = try #require(Jahresvergleich(b))
        func kein(_ aktion: Jahresvergleich.Aktion) {
            let alt = r
            let angenommen = r.anwenden(aktion)
            #expect(!angenommen && r == alt)
        }
        kein(.wählen(-1)); kein(.wählen(2)); kein(.wählen(Int.max))
        kein(.bestätigen); kein(.wechseln); kein(.aufdecken)
        r.anwenden(.wählen(1)); kein(.wählen(1))
        r.anwenden(.hilfe)
        r.anwenden(.bestätigen)
        #expect(r.rückmeldung?.contains("Teilschritt") == true)
        for phase in [Jahresvergleich.Phase.erklären, .selber, .aufgedeckt] {
            #expect(r.phase == phase)
            kein(.hilfe); kein(.wählen(0)); kein(.bestätigen); kein(.vorzeigen)
            if phase == .erklären { kein(.aufdecken); r.anwenden(.wechseln) }
            else if phase == .selber { kein(.wechseln); r.anwenden(.aufdecken) }
            else { kein(.wechseln); kein(.aufdecken) }
        }
    }

    @Test func neueIdeenMitSprachwechselOhneHoerurteil() throws {
        var anzahl = 0, einleitungen = 0
        let wege: [Jahresvergleich.Weg] = [.unterschied, .mitTipp, .eigenerVersuch, .begründen]
        for a in Jahresauftrag.alle {
            let k = try #require(a.ideenvergleich)
            for weg in wege {
                let teile = try #require(a.sprechstücke(weg.einleitung))
                #expect(teile.count == 1 && teile.first?.sprache == .deutsch)
                #expect(teile.first?.text == weg.einleitung)
                einleitungen += 1
            }
            for text in k.texte {
                let teile = try #require(a.sprechstücke(text))
                #expect(teile.map(\.text).joined() == text)
                for teil in teile {
                    if a.sprache && teil.text.contains("«") {
                        #expect(teil.sprache == a.fach && teil.text.contains("»"))
                    } else { #expect(teil.sprache == .deutsch) }
                }
            }
            if a.sprache {
                let ort: Reisekanton = a.fach == .englisch ? .luzern : .bern
                let h = bisZumSchluss(a, ort, wahl: a.richtig)
                let b = try #require(h.jahresmappe.blätter.last)
                #expect(Jahresvergleich(b)?.weg == .eigenerVersuch)
                #expect(k.frage.contains("«") || k.ideen.contains { $0.contains("«") })
                anzahl += 1
            }
        }
        #expect(anzahl == 8)
        #expect(einleitungen == 256)
    }

    @Test func neueZehnerfrageRechnetBeideWegeNach() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let k = try #require(a.ideenvergleich)
        let rest = 9 + 6 - 10
        #expect(k.frage.contains("9 braune") && k.frage.contains("6 weisse") && k.frage.contains("10 Eier"))
        #expect(k.ideen[k.richtig] == "\(rest) Eier bleiben im Nest.")
        #expect(k.ideen[1 - k.richtig] == "6 Eier bleiben im Nest.")
        #expect(k.grund.contains("1 weisses") && k.grund.contains("\(rest) übrig"))
        #expect(k.weiter.contains("8 blaue") && k.weiter.contains("3 rote") && k.beispiel.contains("Eine Perle"))
        let zweite = 8 + 3 - 10
        #expect(zweite == 1 && k.beispiel.contains("noch 2 rote"))
    }
}

extension JahresmappeTests {
    @Test func zweiterAuftragHatZweiHilfenUndEigenenVergleich() throws {
        var alle = Set<String>()
        #expect(Jahreshilfe.karten.count == 64)
        for a in Jahresauftrag.alle {
            let k = try #require(Jahreshilfe.karten[a.bezug])
            for text in [k.tipp, k.schritt, k.vergleich] {
                #expect(!text.isEmpty && text.count <= 200)
                #expect(!text.contains(a.probe) && !text.contains(a.beispiel))
                #expect(![a.tipp, a.schritt, a.wechsel, a.grund].contains(text))
                alle.insert(text)
            }
        }
        #expect(alle.count == 192)
    }

    @Test func alleZweitenAuftraegeMitFreiwilligerHilfeInBeidenKantonen() throws {
        var anzahl = 0
        for a in Jahresauftrag.alle {
            let k = try #require(Jahreshilfe.karten[a.bezug])
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                for stufe in 0...2 {
                    for wahl in 0...1 {
                        var heft = Lernreise()
                        if ort != .luzern || a.stufe != 1 { heft.anwenden(.profil(ort, a.stufe), zeit: 99) }
                        let id = K(ort, a.id, 1)
                        for s in [S.öffnen, .vorgehen(.planen, nil), .wählen(wahl), .bestätigen, .einschätzen(.passt)] {
                            tun(&heft, id, s)
                        }
                        let alt = try #require(heft.jahresmappe.blätter.last)
                        #expect(alt.wechselTipps.isEmpty && alt.nächsterTipp == nil && alt.weitererVergleich == nil)
                        let zeit = 100 + Int64(alt.tage) * tag
                        tun(&heft, id, .übertragen, zeit)
                        for i in 0..<stufe { tun(&heft, id, .wechselhilfe(i + 1), zeit) }
                        let b = try #require(heft.jahresmappe.blätter.last)
                        #expect(b.wechselTipps == Array([k.tipp, k.schritt].prefix(stufe)))
                        #expect(b.weitererVergleich == nil && !b.bericht.contains(k.vergleich))
                        #expect(b.nächsterTipp == (stufe < 2 ? stufe + 1 : nil))
                        #expect(b.hilfe == 0 && b.wechselhilfe == stufe && b.ergebnis == alt.ergebnis)
                        #expect(b.abstand == Int64(alt.tage) * tag && b.tage == alt.tage)
                        tun(&heft, id, .vergleichen, zeit)
                        let sichtbar = try #require(heft.jahresmappe.blätter.last)
                        #expect(sichtbar.weitererVergleich == k.vergleich && sichtbar.nächsterTipp == nil)
                        tun(&heft, id, .rückblick(.passt), zeit)
                        let ende = try #require(heft.jahresmappe.blätter.last)
                        #expect(ende.wechselTipps.isEmpty && ende.weitererVergleich == nil)
                        #expect(ende.bericht.contains("Zum zweiten Auftrag") == (stufe > 0))
                        #expect(ende.passt == (a.richtig == wahl) && ende.hilfetext == alt.hilfetext)
                        if a.richtig != wahl { #expect(Jahresvergleich(ende)?.weg == .unterschied) }
                        else if stufe > 0 { #expect(Jahresvergleich(ende)?.weg == .eigenerVersuch) }
                        anzahl += 1
                    }
                }
            }
        }
        #expect(anzahl == 744)
    }

    @Test func hilfenNurInDerUebertragungUndNurInReihenfolge() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let id = K(.luzern, a.id, 1)
        var h = Lernreise()
        for s in [S.öffnen, .hilfe(1), .vorgehen(.legen, nil), .wählen(0), .bestätigen, .einschätzen(.passt)] {
            tun(&h, id, s)
            abweisen(&h, id, .wechselhilfe(1))
        }
        tun(&h, id, .übertragen)
        for n in [Int.min, -1, 0, 2, 3, Int.max] { abweisen(&h, id, .wechselhilfe(n)) }
        abweisen(&h, K(.bern, a.id, 1), .wechselhilfe(1))
        abweisen(&h, K(.luzern, a.id, 2), .wechselhilfe(1))
        tun(&h, id, .wechselhilfe(1))
        abweisen(&h, id, .wechselhilfe(1))
        abweisen(&h, id, .hilfe(2))
        tun(&h, id, .wechselhilfe(2))
        abweisen(&h, id, .wechselhilfe(2))
        abweisen(&h, id, .wechselhilfe(3))
        tun(&h, id, .vergleichen)
        abweisen(&h, id, .wechselhilfe(1))
        tun(&h, id, .rückblick(.offen))
        tun(&h, K(.luzern, a.id, 2), .öffnen)
        abweisen(&h, id, .wechselhilfe(2))
        let b = try #require(h.jahresmappe.blätter.last)
        #expect(b.wechselhilfe == 0 && b.hilfe == 0 && b.wechselTipps.isEmpty)
    }

    @Test func frueherZweiterVersuchMitTippVerschiebtKeinenTermin() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-zug-v1"))
        let id = K(.luzern, a.id, 1)
        var h = Lernreise()
        for s in [S.öffnen, .vorgehen(.legen, nil), .wählen(a.richtig), .bestätigen, .einschätzen(.passt)] {
            tun(&h, id, s)
        }
        let ziel = try #require(h.jahresmappe.termin(id, jetzt: 100))
        for s in [S.übertragen, .wechselhilfe(1), .vergleichen, .rückblick(.passt)] { tun(&h, id, s, 110) }
        let b = try #require(h.jahresmappe.blätter.last)
        #expect(b.frühGeübt && b.bericht.contains("ein Tipp geöffnet"))
        #expect(h.jahresmappe.termin(id, jetzt: 110) == ziel && ziel == 100 + 3 * tag)
        #expect(Jahresvergleich(b)?.weg == .eigenerVersuch)
    }

    @Test func wechselhilfenLassenSichOhneSprachverlustVorlesen() throws {
        var aufträge = 0
        for a in Jahresauftrag.alle {
            let k = try #require(Jahreshilfe.karten[a.bezug])
            for zeile in [k.tipp, k.schritt, k.vergleich, a.ersterRahmen, a.zweiterRahmen].compactMap({ $0 }) {
                let teile = try #require(a.sprechstücke(zeile))
                #expect(teile.map(\.text).joined() == zeile)
                for teil in teile where teil.sprache != .deutsch {
                    #expect(teil.sprache == a.fach && teil.text.hasPrefix("«") && teil.text.hasSuffix("»"))
                }
                if a.sprache && zeile.contains("«") { #expect(teile.contains { $0.sprache == a.fach }) }
            }
            aufträge += 1
        }
        #expect(aufträge == 64)
    }

    @Test func weitereLoesungenZuSteinenUndVierPaessen() throws {
        let a = try #require(Jahreshilfe.karten["mathematik-1-praxis-v1"])
        let hell = (0...5).filter { (0...7).contains(10 - $0) }
        #expect(hell == [3, 4, 5])
        #expect(a.vergleich.contains("4 helle und 6 dunkle"))
        let b = try #require(Jahresauftrag.finden("jahr-v1-sport-6-praxis-v1"))
        #expect(b.ersterRahmen?.contains("nach dem vierten Pass") == true)
        let k = try #require(Jahreshilfe.karten[b.bezug])
        let weg = ["A", "C", "B", "A", "B"]
        let pässe = zip(weg, weg.dropFirst()).map { $0 + " zu " + $1 }
        #expect(pässe.count == 4 && k.vergleich.contains(pässe[0] + ", " + pässe[1]))
        #expect(k.vergleich.contains(pässe[2] + " und " + pässe[3]))
        #expect(weg.last == "B" && Set(weg).count == 3)
    }
}

extension JahresmappeTests {
    @Test func jedeNeueIdeeHatZweiEigeneVorlesbareSchritte() throws {
        var texte = Set<String>()
        var fächer = Set<Reisefach>()
        for a in Jahresauftrag.alle {
            let karte = try #require(a.ideenvergleich)
            fächer.insert(a.fach)
            try #require(karte.vertiefung.count == 2)
            for text in karte.vertiefung {
                let neu = texte.insert(text).inserted
                #expect(neu && !karte.texte.contains(text))
                #expect((20...180).contains(text.count))
                #expect(!text.contains(karte.beispiel) && !text.contains(karte.grund))
                let teile = try #require(a.sprechstücke(text))
                #expect(teile.map(\.text).joined() == text)
                #expect(teile.allSatisfy { $0.sprache == .deutsch })
            }
        }
        #expect(texte.count == 128 && fächer.count == 11)
    }

    @Test func auswahlLenktNurDenAnfangDerNeuenFrage() throws {
        var fälle = 0
        for ort in Reisekanton.allCases {
            for a in Jahresauftrag.alle where ort.fächer(stufe: a.stufe).contains(a.fach) {
                let h = bisZumSchluss(a, ort, wahl: a.richtig)
                let blatt = try #require(h.jahresmappe.blätter.last)
                let termin = try #require(h.jahresmappe.termin(blatt.id, jetzt: 131))
                let bericht = blatt.bericht
                for wahl in [0, 1] {
                    var r = try #require(Jahresvergleich(blatt))
                    r.anwenden(.wählen(wahl))
                    r.anwenden(.bestätigen)
                    let urteil = r.rückmeldung
                    let stimmt = wahl == r.karte.richtig
                    #expect(r.denkhilfen.isEmpty && r.nächsterImpuls == nil)
                    r.anwenden(.wechseln)
                    #expect(r.denkhilfen == (stimmt ? [] : [r.karte.anstoss]))
                    #expect(r.nächsterImpuls == (stimmt ? 1 : 2))
                    if stimmt { r.anwenden(.vertiefen(1)) }
                    r.anwenden(.vertiefen(2))
                    #expect(r.phase == .selber && r.denkhilfen == r.karte.vertiefung)
                    r.anwenden(.aufdecken)
                    #expect(r.phase == .aufgedeckt && r.nächsterImpuls == nil)
                    #expect(r.rückmeldung == urteil && r.passt == stimmt)
                    #expect(h.jahresmappe.termin(blatt.id, jetzt: 131) == termin)
                    #expect(h.jahresmappe.blätter.last?.bericht == bericht)
                    fälle += 1
                }
            }
        }
        #expect(fälle == 248)
    }

    @Test func vorzeigenBeginntMitAnstossOhneVermeintlichBestaetigteAntwort() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-mathematik-1-praxis-v1"))
        let h = bisZumSchluss(a, .luzern, wahl: 1 - a.richtig)
        let blatt = try #require(h.jahresmappe.blätter.last)
        var r = try #require(Jahresvergleich(blatt))
        r.anwenden(.wählen(1))
        r.anwenden(.hilfe)
        r.anwenden(.vorzeigen)
        r.anwenden(.wechseln)
        #expect(r.phase == .selber && r.passt == nil && r.wahl == nil)
        #expect(r.denkhilfen.count == 1 && r.denkhilfen.first?.contains("Schnur") == true)
        r.anwenden(.vertiefen(2))
        #expect(r.denkhilfen.last?.contains("Punkt") == true)
        #expect(r.passt == nil && r.rückmeldung?.contains("keine Wahl bestätigt") == true)
        let neu = try #require(Jahresvergleich(blatt))
        #expect(neu.denkhilfen.isEmpty && neu.nächsterImpuls == nil)
    }

    @Test func doppeltippenOeffnetWederZweitenImpulsNochLoesung() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-bne-3-praxis-v1"))
        let h = bisZumSchluss(a, .bern, wahl: a.richtig)
        let blatt = try #require(h.jahresmappe.blätter.last)
        var r = try #require(Jahresvergleich(blatt))
        func sperre(_ nummer: Int) {
            let alt = r
            let ok = r.anwenden(.vertiefen(nummer))
            #expect(!ok && r == alt)
        }
        sperre(1)
        r.anwenden(.wählen(r.karte.richtig))
        r.anwenden(.bestätigen)
        sperre(1)
        r.anwenden(.wechseln)
        for i in [Int.min, -1, 0, 2, Int.max] { sperre(i) }
        r.anwenden(.vertiefen(1))
        sperre(1)
        #expect(r.denkhilfen.count == 1 && r.nächsterImpuls == 2)
        r.anwenden(.vertiefen(2))
        sperre(2)
        sperre(3)
        #expect(r.phase == .selber && r.nächsterImpuls == nil)
        r.anwenden(.aufdecken)
        sperre(1)
        sperre(2)
        #expect(r.denkhilfen == r.karte.vertiefung && r.phase == .aufgedeckt)
    }

    /// Die 64 offenen Kontrollfragen wurden von Hand gelöst. Der erwartete
    /// Antworttext bleibt auch bei einer anderen Reihenfolge der Tasten gleich.
    /// Weder die Auswertung noch der Lösungsindex liefert den Sollwert.
    @Test func jahresberichtTrenntPflichtVerbotUndOffeneWahlJeZiel() throws {
        let lösungen: [String: String] = [
            "mathematik-1-praxis-v1": "3 Karten",
            "deutsch-1-praxis-v1": "Ball und Bett",
            "nmg-1-praxis-v1": "Der rote Fisch und der rote Käfer.",
            "informatik-1-praxis-v1": "Rechts, rechts.",
            "musik-1-praxis-v1": "Punkt, Strich, Strich, Punkt",
            "gestalten-1-praxis-v1": "Die Form der Linie",
            "technik-1-praxis-v1": "Eine nach hinten gefaltete Seitenkante",
            "sport-1-praxis-v1": "Den unteren Weg",
            "bne-1-praxis-v1": "Blau, Rot, Gelb.",
            "mathematik-2-praxis-v1": "4 Zehner und 11 Einer",
            "deutsch-2-praxis-v1": "Roten Ball mit Punkten im Sekretariat abholen.",
            "nmg-2-praxis-v1": "Neben der Butter liegt eine gelbe Pfütze.",
            "informatik-2-praxis-v1": "Dieses Heft hat 32 Seiten.",
            "musik-2-praxis-v1": "Die Punkte wachsen und ihre Mitten bleiben gleich weit auseinander.",
            "gestalten-2-praxis-v1": "Zu welchem Gegenstand das Rad gehört.",
            "technik-2-praxis-v1": "Ich halte die Öffnung mit eingelegtem Papierstück nach unten.",
            "sport-2-praxis-v1": "Der Hase",
            "bne-2-praxis-v1": "19 Minuten.",
            "mathematik-3-praxis-v1": "7 Päckchen",
            "deutsch-3-praxis-v1": "Beim Bären gehst du links zum Luchs.",
            "englisch-3-praxis-v1": "A green star.",
            "franzoesisch-3-praxis-v1": "Bonjour ! Je m’appelle Sami. C’est Lina.",
            "nmg-3-praxis-v1": "Wie viele gleich grosse Felder der zweite Schatten lang ist.",
            "informatik-3-praxis-v1": "Zweimal «links, links, hinauf».",
            "musik-3-praxis-v1": "Tief, hoch, tief",
            "gestalten-3-praxis-v1": "Den Rand der Karte hinter dem Stern",
            "technik-3-praxis-v1": "Unten, oben, oben, unten",
            "sport-3-praxis-v1": "Rot wartet, bis beide im Stern sind und Blau bereit ist.",
            "bne-3-praxis-v1": "Die Klasse kann denselben Rahmen wiederverwenden.",
            "mathematik-4-praxis-v1": "Wieder 2 dazuzählen",
            "deutsch-4-praxis-v1": "Noah will das Plakat in der Klasse zeigen.",
            "englisch-4-praxis-v1": "15 Abzeichen.",
            "franzoesisch-4-praxis-v1": "Quatre cahiers verts et deux cahiers jaunes, s’il vous plaît.",
            "nmg-4-praxis-v1": "Beide Gruppen bei gleicher Temperatur vergleichen.",
            "informatik-4-praxis-v1": "01001",
            "musik-4-praxis-v1": "Zwei halbe Schläge",
            "gestalten-4-praxis-v1": "Auf beiden Seiten sieht man dasselbe Streifenmuster am Boot.",
            "technik-4-praxis-v1": "Gegen den Uhrzeigersinn",
            "sport-4-praxis-v1": "Der zu Gelb",
            "bne-4-praxis-v1": "Ja, es bleiben 2 Franken übrig.",
            "mathematik-5-praxis-v1": "27 Steine",
            "deutsch-5-praxis-v1": "Wie oft ist jede Gruppe aufgetreten?",
            "englisch-5-praxis-v1": "Go past the mill to the lake.",
            "franzoesisch-5-praxis-v1": "Samstag, 9 Uhr, zwölf Kinder.",
            "nmg-5-praxis-v1": "Auf den beiden Plänen sind gleich viele Kästchen bedeckt.",
            "informatik-5-praxis-v1": "6 Felder.",
            "musik-5-praxis-v1": "Beide Zwischenteile sind nun gleich.",
            "gestalten-5-praxis-v1": "Vor einer schwarzen Fläche",
            "technik-5-praxis-v1": "8 cm breit und 7 cm hoch",
            "sport-5-praxis-v1": "Spalte 4, Reihe 5",
            "bne-5-praxis-v1": "30 Franken und 20 Punkte.",
            "mathematik-6-praxis-v1": "Um 2 Minuten",
            "deutsch-6-praxis-v1": "Wir messen bei einer Probe die Lesezeit aller Gruppen und vergleichen sie mit der verfügbaren Zeit.",
            "englisch-6-praxis-v1": "The show starts at seven thirty. Use door four.",
            "franzoesisch-6-praxis-v1": "Samedi à onze heures au stade, ça te va ?",
            "nmg-6-praxis-v1": "Diese zwei Abende lagen im Mittel 1 Grad über dem Vergleichswert.",
            "informatik-6-praxis-v1": "90 Prozent der befragten Gäste wünschen einen Tauschstand.",
            "musik-6-praxis-v1": "Das Tempo ist langsamer.",
            "gestalten-6-praxis-v1": "Ich setze die Uhrzeit in ein eigenes Feld ohne Zweige.",
            "technik-6-praxis-v1": "Verschluss X mit drei Stücken",
            "sport-6-praxis-v1": "A zu B, B zu C, C zu B",
            "bne-6-praxis-v1": "Mehr als die Hälfte der 20 Stimmen entfiel auf A.",
            "mathematik-1-zug-v1": "4 ins Heft und 5 daneben",
            "mathematik-5-garten-v1": "5 cm und 2 cm",
        ]
        try #require(lösungen.count == 64)
        try #require(Set(lösungen.keys) == Set(Jahresauftrag.alle.map(\.bezug)))
        let offen = "Noch keine bestätigte Wahl zur Kontrollfrage."
        let ja = "Die Wahl passt."
        let nein = "Die Wahl passt noch nicht."
        let grenze = "Die praktische Arbeit und ihre Ausführung bleiben ungeprüft. Weitere Hilfen sind unbekannt."
        var zielprofile = 0
        for ort in Reisekanton.allCases {
            for a in Jahresauftrag.alle where ort.fächer(stufe: a.stufe).contains(a.fach) {
                let soll = try #require(lösungen[a.bezug])
                try #require(a.antworten.count == 2 && a.antworten.filter { $0 == soll }.count == 1)
                let id = K(ort, a.id, 1)
                var positiv = 0, negativ = 0, unklar = 0
                var unzulässig = 0, ausgelassen = 0
                for hilfen in 0...3 {
                    for wahl in 0...1 {
                        var h = Lernreise()
                        if ort != h.kanton || a.stufe != h.stufe {
                            try #require(h.anwenden(.profil(ort, a.stufe), zeit: 1) == true)
                        }
                        tun(&h, id, .öffnen)
                        for i in 0..<hilfen { tun(&h, id, .hilfe(i + 1)) }
                        let richtig = a.antworten[wahl] == soll
                        // Die Selbstauskunft widerspricht bewusst dem Auswahlergebnis.
                        let angabe: Jahresmappe.Eindruck = richtig ? .üben : .passt
                        let folgen: [[S]] = [
                            [.vorgehen(.planen, nil)], [.wählen(1 - wahl)], [.wählen(wahl)],
                            [.bestätigen], [.einschätzen(angabe)], [.übertragen, .vergleichen, .rückblick(angabe)]
                        ]
                        for (nr, schritte) in folgen.enumerated() {
                            for schritt in schritte { tun(&h, id, schritt) }
                            let b = try #require(h.jahresmappe.letzter(a, in: ort))
                            let bestätigt = nr >= 3
                            let text = b.bericht
                            let erwartet = bestätigt
                                ? "Kontrollfrage · «\(a.antworten[wahl])» " + (richtig ? ja : nein)
                                : offen
                            let zeilen = text.components(separatedBy: "\n")
                            let urteile = zeilen.filter { $0.hasPrefix("Kontrollfrage · ") || $0 == offen }
                            #expect(urteile == [erwartet] && b.ergebnis == erwartet)
                            let wert: Bool? = bestätigt ? richtig : nil
                            #expect(b.passt == wert)
                            #expect(zeilen.last == grenze && b.hilfe == hilfen)
                            #expect(zeilen.contains(a.frage) == bestätigt)
                            #expect(zeilen.contains("Eigener Vergleich · " + angabe.text) == (nr >= 4))
                            #expect(zeilen.contains("Eigene Angabe zur zweiten Aufgabe · " + angabe.text) == (nr == 5))
                            if !bestätigt { unklar += 1 }
                            else if richtig { positiv += 1 }
                            else { negativ += 1 }
                            for (aussage, pflicht) in [(ja, bestätigt && richtig), (nein, bestätigt && !richtig)] {
                                let gefunden = text.components(separatedBy: aussage).count - 1
                                if pflicht && gefunden == 0 { ausgelassen += 1 }
                                if gefunden > (pflicht ? 1 : 0) { unzulässig += 1 }
                            }
                        }
                    }
                }
                #expect(positiv == 12 && negativ == 12 && unklar == 24)
                #expect(unzulässig == 0 && ausgelassen == 0, "\(id.id)")
                print("JAHRESBELEG-V1 \(id.id) \(positiv) \(negativ) \(unklar) \(unzulässig) \(ausgelassen)")
                zielprofile += 1
            }
        }
        #expect(zielprofile == 124)
    }
}

extension JahresmappeTests {
    @Test func terminUndZweiterSchrittJeAufgabeUndKanton() throws {
        var anzahl = 0
        for ort in Reisekanton.allCases {
            for a in Jahresauftrag.alle where ort.fächer(stufe: a.stufe).contains(a.fach) {
                let id = K(ort, a.id, 1)
                var früh = 0, erreicht = 0, unklar = 0
                for tage in [1, 3] {
                    var h = Lernreise()
                    if ort != h.kanton || a.stufe != h.stufe {
                        try #require(h.anwenden(.profil(ort, a.stufe), zeit: 1) == true)
                    }
                    tun(&h, id, .öffnen)
                    let anfang = try #require(h.jahresmappe.blätter.last)
                    #expect(!anfang.bericht.contains("Kein Tonbeleg bei Übergabe"))
                    tun(&h, id, .vorgehen(tage == 1 ? .offen : .planen, nil))
                    let wahl = try #require(h.jahresmappe.blätter.last)
                    #expect(wahl.bericht.contains("Kein Tonbeleg bei Übergabe") == a.sprache)
                    tun(&h, id, .wählen(a.richtig))
                    tun(&h, id, .bestätigen)
                    tun(&h, id, .einschätzen(tage == 1 ? .offen : .passt))
                    let ab = 100 + Int64(tage) * tag
                    let plan = try #require(h.jahresmappe.terminhinweis(id, jetzt: 100))
                    #expect(plan.zeit == ab && plan.text.contains(tage == 1 ? "einem Tag" : "3 Tagen"))
                    let hinweis = try #require(h.weiterlernen.first)
                    #expect(hinweis.weg == .jahr(id) && hinweis.hinweis.contains("jetzt oder später"))
                    #expect(!hinweis.hinweis.contains("Pause begonnen"))
                    let pause = try #require(h.jahresmappe.blätter.last)
                    #expect(pause.bericht.contains("Zweiter Auftrag noch nicht geöffnet."))
                    #expect(!pause.bericht.contains("Zweiter Auftrag · "))
                    for zeit in [100, ab - 1, ab, ab + 1, 99, 0] {
                        var kopie = h
                        tun(&kopie, id, .übertragen, zeit)
                        let neu = try #require(kopie.jahresmappe.blätter.last)
                        #expect(neu.bericht.contains("Zweiter Auftrag · " + a.wechsel))
                        #expect(neu.bericht.contains("Der Vergleich dazu ist noch zu."))
                        if let rahmen = a.zweiterRahmen {
                            #expect(neu.bericht.contains(rahmen) && !pause.bericht.contains(rahmen))
                        }
                        if tage == 1 && zeit >= ab {
                            #expect(neu.bericht.contains("1 voller Tag laut Gerätezeit."))
                            #expect(!neu.bericht.contains("1 volle Tage"))
                        }
                        #expect(kopie.jahresmappe.terminhinweis(id, jetzt: ab) == nil)
                        tun(&kopie, id, .vergleichen, zeit)
                        let blick = try #require(kopie.jahresmappe.blätter.last)
                        #expect(blick.bericht.contains("Der Rückblick ist noch offen."))
                        #expect(!blick.bericht.contains("Der Vergleich dazu ist noch zu."))
                        tun(&kopie, id, .rückblick(.offen), zeit)
                        let m = kopie.jahresmappe
                        let ende = try #require(m.blätter.last)
                        #expect(ende.zweiterSchritt == nil && ende.rückblick == .offen)
                        #expect(!ende.bericht.contains("Der Rückblick ist noch offen."))
                        if zeit < 100 {
                            let rat = try #require(m.terminhinweis(id, jetzt: ab))
                            #expect(ende.abstand == nil && !ende.frühGeöffnet)
                            #expect(m.empfehlung(id, jetzt: ab) == .zeitOffen && m.termin(id, jetzt: ab) == nil)
                            #expect(rat.zeit == nil && rat.text.contains("unklar"))
                            unklar += 1
                        } else if zeit < ab {
                            let rat = try #require(m.terminhinweis(id, jetzt: zeit))
                            #expect(ende.frühGeöffnet && rat.zeit == ab)
                            #expect(rat.text.contains("vor dem Termin geöffnet") && !rat.text.contains("schon geübt"))
                            #expect(m.empfehlung(id, jetzt: ab) == .fällig)
                            let dann = try #require(m.terminhinweis(id, jetzt: ab))
                            #expect(dann.zeit == nil && dann.text.contains("erneut beginnen"))
                            früh += 1
                        } else {
                            #expect(!ende.frühGeöffnet && m.empfehlung(id, jetzt: zeit) == nil)
                            #expect(m.terminhinweis(id, jetzt: zeit) == nil && m.termin(id, jetzt: zeit) == nil)
                            erreicht += 1
                        }
                    }
                }
                #expect(früh == 4 && erreicht == 4 && unklar == 4)
                print("JAHRESTERMIN-V1 \(id.id) \(früh) \(erreicht) \(unklar)")
                anzahl += 1
            }
        }
        #expect(anzahl == 124)
    }

    @Test func fristGiltAuchBeiSpaeterAngabeUndUhrbruch() throws {
        let a = try #require(Jahresauftrag.finden("jahr-v1-deutsch-1-praxis-v1"))
        let id = K(.luzern, a.id, 1)
        let neu = K(.luzern, a.id, 2)
        let start = [S.öffnen, .vorgehen(.planen, nil), .wählen(a.richtig), .bestätigen]
        var h = Lernreise()
        for s in start { tun(&h, id, s) }
        let grenze: Int64 = 253_402_300_799
        for zeit in [Int64(0), 99, grenze] {
            var kopie = h
            tun(&kopie, id, .einschätzen(.üben), zeit == 99 ? 100 : zeit)
            for s in [S.übertragen, .vergleichen, .rückblick(.offen)] { tun(&kopie, id, s, zeit) }
            let jetzt = max(zeit, 100 + tag)
            let heute = Wiederblick(kopie, jetzt: jetzt)
            #expect(heute.zeitUnklar && !heute.punkte.contains { $0.weg == .jahr(id) })
            #expect(kopie.jahresmappe.empfehlung(id, jetzt: jetzt) == .zeitOffen)
        }
        let erste = 100 + tag
        let termin = erste + tag
        tun(&h, id, .einschätzen(.üben), erste)
        for s in [S.übertragen, .vergleichen, .rückblick(.passt)] { tun(&h, id, s, erste + 1) }
        let b = try #require(h.jahresmappe.blätter.last)
        #expect(b.abstand == 1 && b.bericht.contains("Einschätzung bis zum Öffnen des zweiten Auftrags · 0 volle Tage"))
        #expect(b.vorschlag.contains("nochmals üben") && !b.vorschlag.contains("unsicher"))
        let uhr = try #require(h.jahresmappe.terminhinweis(id, jetzt: termin, uhrUnsicher: true))
        #expect(uhr.zeit == nil && uhr.text.contains("unklar"))
        for s in start { tun(&h, neu, s, erste + 2) }
        #expect(h.jahresmappe.terminhinweis(id, jetzt: termin) == nil)
        for zeit in [termin - 1, termin, termin + 1] {
            var kopie = h
            tun(&kopie, neu, .einschätzen(.passt), zeit)
            let rat = try #require(kopie.jahresmappe.terminhinweis(neu, jetzt: zeit))
            #expect(kopie.jahresmappe.termin(neu, jetzt: zeit) == termin)
            if zeit < termin {
                #expect(rat.zeit == termin && rat.text.contains("frühere Termin"))
            } else {
                #expect(rat.zeit == nil && rat.text.contains("Termin ist laut Geräteuhr erreicht"))
                #expect(!rat.text.contains("Pause"))
            }
        }
    }

    @Test func vierGegenprobenZuMengeZuwachsKlangUndPassweg() throws {
        func auftrag(_ kurz: String) throws -> Jahresauftrag {
            try #require(Jahresauftrag.finden("jahr-v1-" + kurz + "-praxis-v1"))
        }
        let mathe = try auftrag("mathematik-3")
        let fotos = try #require(mathe.zusatzfrage)
        let äpfel = try #require(mathe.ideenvergleich)
        let anzahl = 18 / 3
        #expect(fotos.frage.contains("auf 3 Reihen") && fotos.beispiel.contains("\(anzahl) Fotos"))
        #expect(äpfel.frage.contains("je 3 Äpfeln") && äpfel.ideen[äpfel.richtig].contains("\(anzahl) Beutel"))
        let erbsenAuftrag = try auftrag("nmg-4")
        let erbsen = try #require(erbsenAuftrag.ideenvergleich)
        let höhen = [(5, 8), (1, 6)]
        let zunahme = höhen.map { $0.1 - $0.0 }
        #expect(höhen[0].1 > höhen[1].1 && zunahme[0] < zunahme[1])
        #expect(erbsen.beispiel.contains("nur die Wassermenge") && erbsen.beispiel.contains("Endhöhe minus Anfangshöhe"))
        let musikAuftrag = try auftrag("musik-5")
        let musik = try #require(musikAuftrag.ideenvergleich)
        let vorher = Array("ABAC"), nachher = Array("ABAB")
        let doppelt = Set(nachher).filter { k in nachher.filter { $0 == k }.count == 2 }
        let neu = doppelt.filter { k in vorher.filter { $0 == k }.count == 1 }
        #expect(doppelt.count == 2 && neu == Set("B"))
        #expect(musik.anstoss.contains("zweimal statt einmal") && musik.beispiel.contains("A B A B"))
        let passAuftrag = try auftrag("sport-5")
        let pass = try #require(passAuftrag.ideenvergleich)
        let frei = (1...3).filter { schritte in !((4 - schritte)...(6 - schritte)).contains(5) }
        #expect(frei == [2, 3] && pass.weiter.contains("mindestens"))
        #expect(pass.weiter.contains("6 Spalten") && pass.beispiel.hasPrefix("Zwei Schritte."))
    }
}

extension JahresmappeTests {
    @Test func tonanzeigeTrenntFruehereUndUngeklaerteVersuche() throws {
        let offen = "Bei einem weiteren Versuch ist unklar, ob der Ton gestartet ist."
        let ja = "Bei einem Versuch ist der Ton gestartet."
        let nein = "Ein Tonstart hat nicht geklappt."
        for folge in [[false], [true], [true, false], [false, true]] {
            var ton = Kapitelton()
            for start in folge {
                let anfrage = ton.beginnen()
                let id = try #require(anfrage)
                ton.antwort(id, gestartet: start)
            }
            let anfrage = ton.beginnen()
            let ausstehend = try #require(anfrage)
            let erwartet = (folge.contains(true) ? [ja] : []) + (folge.contains(false) ? [nein] : []) + [offen]
            let text = erwartet.joined(separator: " ")
            #expect(ton.stand?.anzeige == text)
            ton.unterbrechen()
            ton.antwort(ausstehend, gestartet: true)
            #expect(ton.stand?.anzeige == text)
            let neu = ton.beginnen()
            let id = try #require(neu)
            ton.antwort(id, gestartet: false)
            #expect(ton.stand?.anzeige.contains(offen) == true)
        }
    }

    /// Der Solltext stammt aus den Player-Ereignissen, ohne Rückgriff auf
    /// Beleg.text, Blatt.bericht oder die vom Journal berechneten Kennzeichen.
    @Test func jahrestonBleibtImElternberichtBeimRichtigenVersuch() throws {
        enum Ereignis { case start, fehler, offen, fehlt }
        let grenze = " Ob das Kind zugehört oder den Inhalt verstanden hat, bleibt offen."
        let ohne = "Kein Tonbeleg bei Übergabe zur Kontrollfrage."
        let ja = "Ton gestartet"
        let nein = "Start fehlgeschlagen"
        let offen = "Anfrage ohne bestätigtes Ergebnis"
        let fälle: [([Ereignis], String)] = [
            ([], ohne), ([.fehlt], "Keine passende Stimme verfügbar."),
            ([.start], ja + "." + grenze), ([.fehler], nein + "."), ([.offen], offen + "."),
            ([.fehler, .start], ja + " · " + nein + "." + grenze),
            ([.start, .offen], ja + " · " + offen + "." + grenze),
            ([.fehler, .offen], nein + " · " + offen + "."),
            ([.start, .fehler, .offen], ja + " · " + nein + " · " + offen + "." + grenze)
        ]
        let gelesen = "Lesefassung vor der Kontrollfrage geöffnet."
        let zu = "Lesefassung vor der Kontrollfrage nicht geöffnet."
        let präfix = "Hörbeispiel · "
        var profile = 0, verläufe = 0, berichte = 0
        func prüfen(_ h: Lernreise, _ erwartet: [String]) throws {
            let auszug = try #require(h.bericht(teile: [.jahr]))
            for text in [auszug, h.bericht()] {
                let zeilen = text.components(separatedBy: "\n").filter {
                    $0.hasPrefix(präfix) || $0.hasPrefix("Lesefassung vor der Kontrollfrage")
                }
                #expect(zeilen == erwartet)
                berichte += 1
            }
        }

        for a in Jahresauftrag.alle where a.fach == .englisch || a.fach == .franzoesisch {
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                profile += 1
                let id = K(ort, a.id, 1)
                let neu = K(ort, a.id, 2)
                for (folge, meldung) in fälle {
                    for lesen in [false, true] {
                        var h = Lernreise()
                        let aktiv = h.anwenden(.profil(ort, a.stufe), zeit: 1)
                        try #require(aktiv)
                        tun(&h, id, .öffnen)
                        if lesen { tun(&h, id, .mitlesen) }
                        var ton = Kapitelton()
                        for e in folge {
                            if e == .fehlt { ton.stimmeFehlt(); continue }
                            let anfrage = ton.beginnen()
                            let nr = try #require(anfrage)
                            if e != .offen { ton.antwort(nr, gestartet: e == .start) }
                        }
                        let lesetext = lesen ? gelesen : zu
                        try prüfen(h, [lesetext])
                        tun(&h, id, .vorgehen(.offen, ton.stand))
                        tun(&h, id, .wählen(0))
                        let soll = [lesetext, präfix + meldung]
                        try prüfen(h, soll)
                        tun(&h, id, .wählen(1))
                        tun(&h, id, .bestätigen)
                        try prüfen(h, soll)
                        for s in [S.einschätzen(.passt), .übertragen, .vergleichen, .rückblick(.üben)] {
                            tun(&h, id, s)
                        }
                        // Die zweite Lesefassung und der Tonbeleg widersprechen
                        // absichtlich den Angaben zum ersten Versuch.
                        tun(&h, neu, .öffnen)
                        if !lesen { tun(&h, neu, .mitlesen) }
                        var zweite = Kapitelton()
                        if folge.isEmpty {
                            let anfrage = zweite.beginnen()
                            let nr = try #require(anfrage)
                            zweite.antwort(nr, gestartet: true)
                        }
                        tun(&h, neu, .vorgehen(.planen, zweite.stand))
                        let zweiterTon = folge.isEmpty ? ja + "." + grenze : ohne
                        try prüfen(h, soll + [lesen ? zu : gelesen, präfix + zweiterTon])
                        verläufe += 1
                    }
                }
            }
        }
        #expect(profile == 12 && verläufe == 216 && berichte == 1728)
        print("JAHRESTON-V1", profile, verläufe, berichte)
    }

    @Test func jahreshilfenNachUnterbrechungUndVorBestaetigung() throws {
        let hilfen = [
            "Keine der drei Hilfen vor der Kontrollfrage geöffnet.",
            "Hinweis geöffnet.",
            "Hinweis und Teilschritt geöffnet.",
            "Hinweis, Teilschritt und Beispiel vor der Kontrollfrage geöffnet."
        ]
        let offen = "Noch keine bestätigte Wahl zur Kontrollfrage."
        let ja = "Die Wahl passt.", nein = "Die Wahl passt noch nicht."
        var aufgaben = Set<String>(), profile = Set<K>()
        var geladen = 0, gewählt = 0, passend = 0, abweichend = 0, getrennt = 0
        for a in Jahresauftrag.alle {
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                let id = K(ort, a.id, 1)
                aufgaben.insert(a.id)
                profile.insert(id)
                let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
                defer { try? FileManager.default.removeItem(at: basis) }
                func speicher() throws -> Reisespeicher {
                    try Reisespeicher(basis: basis, profileID: "hase") { $0.base64EncodedString() }
                }
                let datei = try speicher()
                var h = try datei.laden()
                func sichern(_ aktion: Lernreise.Aktion, _ zeit: Int64) throws {
                    let alt = h
                    try #require(h.anwenden(aktion, zeit: zeit) == true)
                    try datei.speichern(h, nach: alt)
                }
                if h.kanton != ort || h.stufe != a.stufe { try sichern(.profil(ort, a.stufe), 1) }
                let notiz = Lernreise.Aktion.kapitelfrageV1(.init(id: a.bezug, art: .erklärt,
                                                                  tipp: false, beispiel: false, mitgelesen: false))
                var allein = h
                try #require(allein.anwenden(notiz, zeit: 130) == true)
                let kapitel = try #require(allein.bericht(teile: [.kapitel]))
                #expect(kapitel.contains("Selbstauskunft · «") && !kapitel.contains(offen))

                func prüfen(_ stand: Lernreise, _ n: Int, wahl: Int? = nil, bestätigt: Bool = false) throws {
                    let b = try #require(stand.jahresmappe.letzter(a, in: ort))
                    let jahr = try #require(stand.bericht(teile: [.jahr]))
                    #expect(b.id == id && b.wahl == wahl && b.hilfe == n)
                    #expect(b.hilfetext == hilfen[n] && b.angabe == nil && stand.verlauf.isEmpty)
                    #expect(jahr.contains(b.bericht) && !jahr.contains("Selbstauskunft · «"))
                    let zeilen = jahr.components(separatedBy: "\n")
                    let sichtbar = zeilen.filter { zeile in hilfen.contains { zeile.contains($0) } }
                    #expect(sichtbar == [hilfen[n]])
                    #expect(b.bericht.components(separatedBy: "\n").contains(hilfen[n]))
                    let urteile = zeilen.filter { $0.contains(offen) || $0.contains("Kontrollfrage · «") }
                    if bestätigt {
                        let i = try #require(wahl)
                        let richtig = i == a.richtig
                        let soll = "Kontrollfrage · «" + a.antworten[i] + "» " + (richtig ? ja : nein)
                        #expect(b.phase == .abgleichen && b.abgabe == 110 && b.passt == richtig)
                        #expect(b.ergebnis == soll && urteile == [soll] && zeilen.contains(a.frage))
                        #expect(!jahr.contains(richtig ? nein : ja))
                        if richtig { passend += 1 } else { abweichend += 1 }
                    } else {
                        let phase: Jahresmappe.Phase = wahl == nil ? .arbeiten : .wählen
                        #expect(b.phase == phase && b.abgabe == nil && b.passt == nil)
                        #expect(b.ergebnis == offen && urteile == [offen] && !jahr.contains(a.frage))
                        #expect(!jahr.contains(ja) && !jahr.contains(nein))
                        let verraten = a.antworten.contains { b.bericht.contains("«" + $0 + "»") }
                        #expect(!verraten && b.bericht.contains(offen))
                        if wahl != nil { gewählt += 1 }
                    }
                    // Derselbe Kapiteleintrag darf keinen der beiden Einzelauszüge erweitern.
                    var beide = stand
                    try #require(beide.anwenden(notiz, zeit: 130) == true)
                    #expect(beide.bericht(teile: [.jahr]) == jahr)
                    #expect(beide.bericht(teile: [.kapitel]) == kapitel)
                    getrennt += 1
                }

                for n in hilfen.indices {
                    try sichern(.jahresauftragV1(id, n == 0 ? .öffnen : .hilfe(n)), 100)
                    let neu = try speicher().laden()
                    try #require(neu == h)
                    h = neu
                    try prüfen(h, n)
                    geladen += 1
                    // Beide Wahlen starten am selben wiederhergestellten Stand.
                    for i in a.antworten.indices {
                        var versuch = h
                        tun(&versuch, id, .vorgehen(.planen, nil))
                        tun(&versuch, id, .wählen(i))
                        try prüfen(versuch, n, wahl: i)
                        tun(&versuch, id, .bestätigen, 110)
                        try prüfen(versuch, n, wahl: i, bestätigt: true)
                    }
                }
            }
        }
        #expect(aufgaben.count == 64 && profile.count == 124 && geladen == 496)
        #expect(gewählt == 992 && passend == 496 && abweichend == 496 && getrennt == 2480)
        print("JAHRESHILFEPAUSE-V1", aufgaben.count, profile.count, geladen, gewählt, passend, abweichend, getrennt)
    }
}

extension JahresmappeTests {
    @Test func angabenBeiKontrollfrageUndBeimWechsel() throws {
        let regeln = [
            "mathematik-2-praxis-v1": "ganz aus",
            "informatik-4-praxis-v1": "0 steht für ein leeres Feld",
            "sport-4-praxis-v1": "geradeaus",
            "mathematik-5-praxis-v1": "Anzahl aller Steine",
            "sport-5-praxis-v1": "ihr Feld auf der Passlinie",
            "englisch-6-praxis-v1": "am Morgen"
        ]
        var kontrollen = 0, rückwege = 0, profile = 0, bestätigt = 0
        for a in Jahresauftrag.alle {
            #expect((a.kontrollrahmen != nil) == (regeln[a.bezug] != nil))
            if let merkmal = regeln[a.bezug] {
                let text = try #require(a.kontrollrahmen)
                #expect(text.contains(merkmal))
                for antwort in a.antworten { #expect(!text.contains(antwort)) }
                kontrollen += 1
            }
            if a.zweiterRahmen != nil { rückwege += 1 }
            for text in [a.kontrollrahmen, a.zweiterRahmen].compactMap({ $0 }) {
                let teile = try #require(a.sprechstücke(text))
                #expect(teile.map(\.text).joined() == text)
                #expect(!text.isEmpty && text != a.probe && text != a.grund)
                if a.sprache && text.contains("«") {
                    #expect(teile.contains { $0.sprache == a.fach })
                }
            }
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                profile += 1
                for nummer in a.antworten.indices {
                    let id = K(ort, a.id, 1)
                    var h = Lernreise()
                    if ort != h.kanton || a.stufe != h.stufe {
                        let gewählt = h.anwenden(.profil(ort, a.stufe), zeit: 1)
                        try #require(gewählt)
                    }
                    tun(&h, id, .öffnen)
                    tun(&h, id, .vorgehen(.offen, nil))
                    tun(&h, id, .wählen(1 - nummer))
                    tun(&h, id, .wählen(nummer))
                    let offen = try #require(h.jahresmappe.blätter.last)
                    let vorsatz = "Angabe im aktuellen Heft · "
                    #expect(offen.passt == nil && !offen.bericht.contains(vorsatz))
                    tun(&h, id, .bestätigen)
                    let abgabe = try #require(h.jahresmappe.blätter.last)
                    let zeilen = abgabe.bericht.components(separatedBy: "\n")
                    let angaben = zeilen.filter { $0.hasPrefix(vorsatz) }
                    let soll = a.kontrollrahmen.map { [vorsatz + $0] } ?? []
                    #expect(angaben == soll)
                    #expect(abgabe.passt == (nummer == a.richtig))
                    #expect(abgabe.hilfe == 0 && abgabe.wechselhilfe == 0)
                    tun(&h, id, .einschätzen(.offen))
                    let pause = try #require(h.jahresmappe.blätter.last)
                    tun(&h, id, .übertragen, 100 + tag)
                    let weiter = try #require(h.jahresmappe.blätter.last)
                    if let text = a.zweiterRahmen {
                        #expect(!pause.bericht.contains(text))
                        let treffer = weiter.bericht.components(separatedBy: "\n").filter { $0 == text }
                        #expect(treffer.count == 1)
                    }
                    #expect(weiter.wechselhilfe == 0 && weiter.wahl == nummer)
                    #expect(weiter.passt == abgabe.passt && weiter.vergleichImRückblick == nil)
                    bestätigt += 1
                }
            }
        }
        #expect(kontrollen == 6 && rückwege == 51 && profile == 124 && bestätigt == 248)
        print("JAHRESANGABEN-V1", kontrollen, rückwege, profile, bestätigt)
    }
}

extension JahresmappeTests {
    @Test func antwortUndUrteilErstNachBestaetigungMitPassenderSprache() throws {
        var geprüft = 0
        for a in Jahresauftrag.alle {
            let zahlen = ["englisch-4-praxis-v1", "franzoesisch-5-praxis-v1"].contains(a.bezug)
            let sprache: Reisefach = a.sprache && !zahlen ? a.fach : .deutsch
            for ort in Reisekanton.allCases where ort.fächer(stufe: a.stufe).contains(a.fach) {
                for i in a.antworten.indices {
                    var heft = Lernreise()
                    if ort != heft.kanton || a.stufe != heft.stufe {
                        let gewechselt = heft.anwenden(.profil(ort, a.stufe), zeit: 1)
                        try #require(gewechselt)
                    }
                    let id = K(ort, a.id, 1)
                    tun(&heft, id, .öffnen)
                    tun(&heft, id, .vorgehen(.offen, nil))
                    tun(&heft, id, .wählen(1 - i))
                    tun(&heft, id, .wählen(i))
                    let offen = try #require(heft.jahresmappe.blätter.last)
                    #expect(offen.bestätigteAntwort == nil)
                    #expect(offen.ergebnis == "Noch keine bestätigte Wahl zur Kontrollfrage.")
                    tun(&heft, id, .bestätigen)
                    let blatt = try #require(heft.jahresmappe.blätter.last)
                    let antwort = try #require(blatt.bestätigteAntwort)
                    let urteil = i == a.richtig ? "Die Wahl passt." : "Die Wahl passt noch nicht."
                    #expect(antwort.text == a.antworten[i] && antwort.sprache == sprache)
                    #expect(antwort.urteil == urteil)
                    #expect(blatt.ergebnis == "Kontrollfrage · «\(a.antworten[i])» \(urteil)")
                    geprüft += 1
                }
            }
        }
        #expect(geprüft == 248)
    }
}
