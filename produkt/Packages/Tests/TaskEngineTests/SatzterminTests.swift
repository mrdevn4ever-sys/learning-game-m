import Foundation
import Testing
@testable import TaskEngine

struct SatzterminTests {
    @Test func faelligeAnsageNachDemZweitenSatzUndUnklareZeit() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = try start(s)
        try satz(&h, s, 120, vertauscht: true)
        try satz(&h, s, 130)
        let t = try #require(h.sprache.satztermin(s, jetzt: 130))
        #expect(t.ansage(jetzt: t.ab - 1) == t.hinweis)
        #expect(t.ansage(jetzt: t.ab).contains("jetzt fällig"))
        #expect(h.sprache.leereAuswahl([s], richtung: nil, jetzt: 110).contains("unklar"))
        try satz(&h, s, 86_529)
        try satz(&h, s, 86_531)
        let neu = try #require(h.sprache.satztermin(s, jetzt: 86_531))
        #expect(neu.ansage(jetzt: 86_531).contains("jetzt fällig"))
    }

    private func start(_ s: Lernstation) throws -> Lernreise {
        var h = Lernreise()
        let ort = try #require(s.kanton)
        let ok = h.anwenden(.profil(ort, s.klasse), zeit: 100)
        try #require(ok)
        return h
    }

    // Jede Abgabe entsteht über dieselben Eingabewege wie in der Satzübung.
    private func satz(_ h: inout Lernreise, _ s: Lernstation, _ zeit: Int64,
                      hilfe: Bool = false, teile: Bool = false, vertauscht: Bool = false) throws {
        var r = try #require(h.sprache.satzbeginn(s))
        if hilfe { r.helfen() }
        if teile && r.zweiter {
            r.wechseln()
            r.wechseln()
        }
        if r.legen {
            var ordnung = Array(r.teile.indices)
            if vertauscht { ordnung.swapAt(0, 1) }
            for i in ordnung { r.wählen(i) }
        }
        let text = r.legen ? "" : r.vorlage
        let ergebnis = r.abschliessen(text)
        let inhalt = try #require(ergebnis)
        let a = Lernreise.Aktion.spracheV1(h.kanton, h.stufe, h.sprache.einträge.count + 1, inhalt)
        let ok = h.anwenden(a, zeit: zeit)
        try #require(ok)
        if !r.zweiter {
            #expect(h.sprache.satzstand(s, jetzt: zeit) == .offen)
            #expect(h.sprache.satztermin(s, jetzt: zeit) == nil)
        }
    }

    @Test func beginnDesPaarsEntscheidetAufAllen248Karten() throws {
        var zahl = 0
        for s in Lernstation.wortschatz {
            for kurz in [false, true] {
                var basis = try start(s)
                try satz(&basis, s, 101, hilfe: kurz)
                try satz(&basis, s, 110)
                let alt = try #require(basis.sprache.satztermin(s, jetzt: 110))
                let ab: Int64 = kurz ? 86_510 : 259_310
                try #require(alt.ab == ab && alt.bald == kurz && alt.anlass == .erster)
                // Vor dem Termin abgeschlossen, über den Termin hinweg,
                // genau am Termin begonnen und nach dem Termin begonnen.
                let zeiten: [(Int64, Int64)] = [(200, 220), (ab - 1, ab + 1),
                                                (ab, ab + 1), (ab + 1, ab + 2)]
                for (beginn, ende) in zeiten {
                    var h = basis
                    try satz(&h, s, beginn)
                    try satz(&h, s, ende)
                    let neu = try #require(h.sprache.satztermin(s, jetzt: ende))
                    if beginn < ab {
                        #expect(neu.ab == ab && neu.bald == kurz && neu.anlass == .beibehalten)
                    } else {
                        #expect(neu.ab == ende + 259_200 && !neu.bald && neu.anlass == .wiederholt)
                    }
                    #expect(h.sprache.satzstand(s, jetzt: neu.ab) == (neu.ab < ende ? .zeitUnklar : .fällig))
                    #expect(h.sprache.satzstand(s, jetzt: max(ende, neu.ab)) == .fällig)
                    zahl += 1
                }
            }
        }
        #expect(zahl == 1_984)
    }

    @Test func begonneneWiederholungIstErstFortsetzungDannSofortFaellig() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = try start(s)
        try satz(&h, s, 120, vertauscht: true)
        let zweite = try #require(h.sprache.satzbeginn(s))
        #expect(zweite.vorher?.befund == .folge)
        try satz(&h, s, 130)
        #expect(h.sprache.satzstand(s, jetzt: 130) == .nochmals)
        try satz(&h, s, 86_529)
        #expect(h.sprache.satztermin(s, jetzt: 86_530) == nil)
        let fortsetzen = Wiederblick(h, jetzt: 86_530).punkte
        #expect(fortsetzen.map(\.weg) == [.satz(s.code)])
        #expect(fortsetzen.first?.fortsetzen == true)
        try satz(&h, s, 86_531)
        let fällig = Wiederblick(h, jetzt: 86_531).punkte
        #expect(fällig.map(\.weg) == [.satz(s.code)])
        #expect(fällig.first?.fortsetzen == false)
        #expect(h.sprache.satztermin(s, jetzt: 86_531)?.ab == 86_530)
        try satz(&h, s, 86_532)
        try satz(&h, s, 86_533)
        #expect(Wiederblick(h, jetzt: 86_533).punkte.isEmpty)
        #expect(h.sprache.satzstand(s, jetzt: 86_533) == .warten(345_733))
    }

    @Test func eingeblendeteTeileZiehenTerminVorUndFrueheKorrekturErhaeltIhn() throws {
        let s = try #require(Lernstation.finden("FS1F.1.A.1.a"))
        var h = try start(s)
        try satz(&h, s, 100)
        try satz(&h, s, 110)
        try satz(&h, s, 200)
        try satz(&h, s, 220, teile: true)
        let kurz = try #require(h.sprache.satztermin(s, jetzt: 220))
        #expect(kurz.anlass == .vorgezogen && kurz.ab == 86_620 && kurz.bald)
        try satz(&h, s, 230)
        try satz(&h, s, 240)
        let gleich = try #require(h.sprache.satztermin(s, jetzt: 240))
        #expect(gleich.anlass == .beibehalten && gleich.ab == 86_620 && gleich.bald)
        #expect(h.sprache.satzstand(s, jetzt: 86_619) == .nochmals)
        #expect(h.sprache.satzstand(s, jetzt: 86_620) == .fällig)
        #expect(h.sprache.worttermin(s, .verstehen, jetzt: 86_620) == nil)
    }

    @Test func zeitkorrekturZwischenDenSaetzenVerwirftAuchVerdecktenAlttermin() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = try start(s)
        try satz(&h, s, 110)
        try satz(&h, s, 120, hilfe: true)
        try satz(&h, s, 700)
        let korrigiert = h.anwenden(.werkstattzeitNeuV1, zeit: 500)
        try #require(korrigiert)
        #expect(h.sprache.satzstand(s, jetzt: 500) == .offen)
        #expect(h.sprache.satztermin(s, jetzt: 500) == nil)
        try satz(&h, s, 750)
        #expect(h.sprache.satzstand(s, jetzt: 200_000) == .zeitUnklar)
        #expect(h.sprache.satztermin(s, jetzt: 200_000) == nil)
        let plan = Wiederblick(h, jetzt: 200_000)
        #expect(plan.zeitUnklar && plan.punkte.isEmpty)
        try satz(&h, s, 800)
        try satz(&h, s, 810)
        let nächster = try #require(h.sprache.satztermin(s, jetzt: 810))
        #expect(nächster.anlass == .erster && !nächster.bald && nächster.ab == 260_010)
        #expect(h.sprache.satzstand(s, jetzt: 86_520) == .warten(260_010))
    }

    @Test func andererEintragUndNeustartZwischenBeidenSaetzen() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: basis) }
        func speicher() throws -> Reisespeicher {
            try Reisespeicher(basis: basis, profileID: "vogel") { $0.base64EncodedString() }
        }
        var h = try start(s)
        try speicher().speichern(h, nach: Lernreise())
        var alt = h
        try satz(&h, s, 120)
        try speicher().speichern(h, nach: alt)
        alt = h
        try satz(&h, s, 140, hilfe: true)
        try speicher().speichern(h, nach: alt)
        alt = h
        try satz(&h, s, 86_539)
        try speicher().speichern(h, nach: alt)
        alt = h
        let aktion = Lernreise.Aktion.spracheV1(h.kanton, h.stufe, 4, .karte(s.code, .schreiben, .gleich))
        let ok = h.anwenden(aktion, zeit: 86_550)
        try #require(ok)
        try speicher().speichern(h, nach: alt)
        var neu = try speicher().laden()
        #expect(neu == h)
        #expect(neu.sprache.satzstand(s, jetzt: 86_550) == .offen)
        #expect(neu.sprache.satztermin(s, jetzt: 86_550) == nil)
        try satz(&neu, s, 86_560)
        try speicher().speichern(neu, nach: h)
        let gelesen = try speicher().laden()
        #expect(gelesen.sprache.satzstand(s, jetzt: 86_560) == .fällig)
        #expect(gelesen.sprache.satztermin(s, jetzt: 86_560)?.ab == 86_540)
        #expect(gelesen.sprache.worttermin(s, .schreiben, jetzt: 86_560)?.ab == 345_750)
    }

    @Test func satzlistePlantNurFuerAbgeschlossenePaareMitKuenftigerFrist() throws {
        let s = try #require(Lernstation.finden("FS1E.1.A.1.a"))
        var h = try start(s)
        try satz(&h, s, 110, hilfe: true)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 110) == nil)
        try satz(&h, s, 121)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 120) == nil)
        #expect(h.sprache.nächsterWechsel([s], richtung: .verstehen, jetzt: 121) == nil)
        #expect(h.sprache.wiederAb(s, richtung: nil, jetzt: 121) == 86_521)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 86_520) == 86_521)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 86_521) == nil)

        // Ein offenes Paar verdeckt die alte Frist. Beim Abschluss über
        // diese Frist hinweg ist die Wiederholung schon fällig.
        try satz(&h, s, 86_520)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 86_520) == nil)
        try satz(&h, s, 86_522)
        #expect(h.sprache.satzstand(s, jetzt: 86_522) == .fällig)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 86_522) == nil)
        try satz(&h, s, 86_523)
        try satz(&h, s, 86_524)
        #expect(h.sprache.nächsterWechsel([s], richtung: nil, jetzt: 86_524) == 345_724)
    }
}
