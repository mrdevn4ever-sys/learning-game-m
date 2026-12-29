import Foundation
import Testing
@testable import TaskEngine

struct FreiheftTests {
    @Test func sprachtonNurAufOffenemSprachblattMitBelegUndWiederholung() throws {
        let daten = try JSONEncoder().encode(Freiheft.Schritt.sprachfrageHörenV1)
        let anfrage = try JSONDecoder().decode(Freiheft.Schritt.self, from: daten)
        #expect(anfrage == .sprachfrageHörenV1)
        var aufträge = Set<String>()
        var durchgänge = 0
        for f in Freifrage.alle.values {
            for ort in Reisekanton.allCases where ort.fächer(stufe: f.klasse).contains(f.fach) {
                var h = Freiheft()
                let id = h.nächste(f.id, ort: ort)
                let erlaubt = f.fach == .englisch || f.fach == .franzoesisch
                func anwenden(_ s: Freiheft.Schritt) -> Bool {
                    h.anwenden(id, s, ort: ort, klasse: f.klasse, zeit: 10)
                }
                #expect(anwenden(anfrage) == false)
                try #require(anwenden(.beginnen) == true)
                let vorher = h
                let ton = anwenden(anfrage)
                #expect(ton == erlaubt)
                if !erlaubt {
                    #expect(h == vorher)
                    continue
                }
                durchgänge += 1
                aufträge.insert(f.id)
                #expect(anwenden(anfrage) == false)
                #expect(anwenden(.frageHören) == false)
                let v = try #require(Antwortspur.vorgaben[f.id])
                guard case .erkannt(let wert) = f.prüfen(v.passend[0]) else {
                    Issue.record("Antwort fehlt")
                    continue
                }
                try #require(anwenden(.abgeben(wert)) == true)
                let b = try #require(h.letztes(f.id, ort: ort))
                let a = try #require(b.abgaben.first)
                #expect(a.vorlesen && !a.ohneHilfe && a.hilfen == 0)
                #expect(b.fertig && b.üben && a.beschreibung.contains("Vorlesen angefragt"))
                #expect(anwenden(anfrage) == false)
                let neu = h.nächste(f.id, ort: ort)
                let beginn = h.anwenden(neu, .beginnen, ort: ort, klasse: f.klasse, zeit: 12)
                #expect(beginn && h.blätter.last?.vorlesen == false)
                #expect(anwenden(anfrage) == false)
            }
        }
        #expect(aufträge.count == 17 && durchgänge > 17)
    }

    private let ziel = "mathematik-1-paare-zusatz"

    @Test func alleFragenOeffnenFehlerKorrigierenVergleichenUndWiederholen() throws {
        let inhalte = try JSONDecoder().decode([Freifrage.Inhalt].self, from: Data(Freifrage.inhalt.utf8))
        var h = Freiheft()
        for d in inhalte {
            let f = try #require(Freifrage.finden(d.abschnitt))
            guard case .erkannt(let erst) = f.prüfen(d.abweichend[0]),
                  case .erkannt(let dann) = f.prüfen(d.passend[0]) else {
                Issue.record("Vergleich fehlt für \(d.abschnitt)")
                continue
            }
            for ort in Reisekanton.allCases {
                let id = h.nächste(f.id, ort: ort)
                let da = ort.fächer(stufe: f.klasse).contains(f.fach)
                let start = h.anwenden(id, .beginnen, ort: ort, klasse: f.klasse, zeit: 10)
                #expect(start == da)
                if !da { continue }
                let ton = h.anwenden(id, .frageHören, ort: ort, klasse: f.klasse, zeit: 10)
                #expect(ton == (f.fach != .englisch && f.fach != .franzoesisch))
                let folge: [Freiheft.Schritt] = [
                    .abgeben(erst), .hilfe(1), .hilfe(2), .abgeben(dann), .zeigen, .einschätzen(.versucht)
                ]
                for aktion in folge {
                    try #require(h.anwenden(id, aktion, ort: ort, klasse: f.klasse, zeit: 10) == true)
                }
                let b = try #require(h.letztes(f.id, ort: ort))
                #expect(b.üben && b.wechsel && b.fertig && b.eindruck == .versucht)
                #expect(b.abgaben.map(\.hilfen) == [0, 2])
                #expect(b.abgaben.map(\.befund.passt) == [false, true])
                #expect(b.abgaben.allSatisfy { $0.vorlesen == ton })
                let neu = h.nächste(f.id, ort: ort)
                #expect(h.anwenden(neu, .beginnen, ort: ort, klasse: f.klasse, zeit: 10) == true)
                #expect(h.blätter.last?.schonBearbeitet == true && h.blätter.last?.hilfen == 0)
                #expect(h.anwenden(neu, .vergleichen, ort: ort, klasse: f.klasse, zeit: 10) == true)
                #expect(h.blätter.last?.abgaben.isEmpty == true)
            }
        }
        #expect(h.blätter.count == 570)
    }

    @Test func fehlerhafteReihenfolgeUndUngueltigeZeitenBleibenFolgenlos() throws {
        var h = Freiheft()
        let id = h.nächste(ziel, ort: .luzern)
        let f = try #require(Freifrage.finden(ziel))
        let fremd = try #require(Freifrage.finden("ma-1-doppelt"))
        guard case .erkannt(let b) = f.prüfen("5"), case .erkannt(let z) = fremd.prüfen("6") else {
            Issue.record("Befund fehlt")
            return
        }
        func weiter(_ s: Freiheft.Schritt, _ möglich: Bool, _ zeit: Int64 = 10) {
            let vor = h
            let kann = h.anwenden(id, s, ort: .luzern, klasse: 1, zeit: zeit)
            #expect(kann == möglich)
            if !möglich { #expect(h == vor) }
        }
        weiter(.beginnen, false, -1)
        weiter(.beginnen, false, 253_402_300_800)
        weiter(.vergleichen, false)
        weiter(.beginnen, true)
        weiter(.beginnen, false)
        weiter(.hilfe(0), false)
        weiter(.hilfe(2), false)
        weiter(.hilfe(1), true)
        weiter(.hilfe(1), false)
        weiter(.frageHören, true)
        weiter(.frageHören, false)
        weiter(.abgeben(z), false)
        weiter(.zeigen, false)
        weiter(.abgeben(b), true)
        #expect(h.hinweis(ziel, ort: .luzern).contains("fortsetzen"))
        let zweite = h.nächste(ziel, ort: .luzern)
        #expect(h.anwenden(zweite, .beginnen, ort: .luzern, klasse: 1, zeit: 11) == false)
        weiter(.abgeben(b), true)
        #expect(h.blätter.first?.fertig == true)
        weiter(.abgeben(b), false)
        weiter(.hilfe(2), false)
        weiter(.vergleichen, false)
        weiter(.einschätzen(.erklärt), false)
        weiter(.zeigen, true)
        weiter(.zeigen, false)
        weiter(.einschätzen(.unsicher), true)
        weiter(.einschätzen(.versucht), false)
        #expect(h.blätter.first?.üben == true)
    }

    @Test func fristErstAbEindeutigerAbgabeUndNurBeiVerlaesslicherGeraetezeit() throws {
        let f = try #require(Freifrage.finden(ziel))
        guard case .erkannt(let b) = f.prüfen("1") else {
            Issue.record("Befund fehlt")
            return
        }
        var h = Freiheft()
        let id = h.nächste(ziel, ort: .luzern)
        #expect(h.anwenden(id, .beginnen, ort: .luzern, klasse: 1, zeit: 5) == true)
        #expect(h.anwenden(id, .abgeben(b), ort: .luzern, klasse: 1, zeit: 100) == true)
        #expect(h.hinweis(ziel, ort: .luzern, jetzt: 86_499).contains("nach einem Tag"))
        #expect(h.hinweis(ziel, ort: .luzern, jetzt: 86_500).contains("mindestens ein Tag"))
        for t in [Int64.min, 0, 99, Int64.max] {
            #expect(h.hinweis(ziel, ort: .luzern, jetzt: t).contains("unklar"))
        }
        var kopie = h
        kopie.gerätezeit(0)
        #expect(kopie.hinweis(ziel, ort: .luzern, jetzt: 86_500).contains("unklar"))
        #expect(h.anwenden(id, .zeigen, ort: .luzern, klasse: 1, zeit: 200) == true)
        #expect(h.anwenden(id, .einschätzen(.unsicher), ort: .luzern, klasse: 1, zeit: 220) == true)
        #expect(h.hinweis(ziel, ort: .luzern, jetzt: 86_500).contains("Lösungsweg"))
    }
}
