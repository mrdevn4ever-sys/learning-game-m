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
        var anzahl = 0
        for a in Jahresauftrag.alle {
            let k = try #require(a.ideenvergleich)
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
