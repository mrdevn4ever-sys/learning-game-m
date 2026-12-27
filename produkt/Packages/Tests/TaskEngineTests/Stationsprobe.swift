import Foundation
import Testing
@testable import TaskEngine

protocol Stationsprobe {}

extension Stationsprobe {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    func setze(_ h: inout Lernreise, _ id: ID, _ schritt: Schritt, ok: Bool = true) throws {
        let vor = h
        let angenommen = h.anwenden(.stationV1(id, schritt), zeit: 100)
        try #require(angenommen == ok, "\(id.code) · \(schritt)")
        if !ok { #expect(h == vor) }
    }

    func vorbereiten(_ h: inout Lernreise, _ id: ID, _ s: Lernstation) throws {
        if s.forschen {
            try setze(&h, id, .öffnen, ok: false)
            try setze(&h, id, .forschen(UUID()))
            try setze(&h, id, .zurFrage, ok: false)
            try setze(&h, id, .hilfe(1), ok: false)
            try setze(&h, id, .anfragen(.befund), ok: false)
            try setze(&h, id, .aufdecken(.ohneText))
            try setze(&h, id, .einschätzen(.ändern))
        } else {
            try setze(&h, id, .öffnen)
        }
        let b = try #require(h.stationen.blatt(id.kanton, id.code))
        if s.impuls != nil { #expect(b.vorlesetext(.vorlage) == s.impuls) }
        if s.forschen {
            let befund = try #require(s.befund)
            #expect(b.vorlesetext(.befund)?.contains(befund) == true)
            #expect(b.passage(.vorlage)?.fach == .deutsch)
        }
        if s.werkstation {
            try setze(&h, id, .zurFrage, ok: false)
            try setze(&h, id, .werk(.beginnen(1)))
            try setze(&h, id, .werk(.einschätzen(.offen)))
            try setze(&h, id, .werk(.ändern(2, .eigener)))
            try setze(&h, id, .werk(.einschätzen(.ja)))
            try setze(&h, id, .werk(.beenden))
        }
        if s.musikstation {
            let raster = try #require(b.musik)
            try setze(&h, id, .zurFrage, ok: false)
            try setze(&h, id, .musik(.zeichen))
            try setze(&h, id, .musik(.wählen(raster.gleich)))
            for (i, ton) in raster.spur(.vorlage).enumerated() {
                try setze(&h, id, .musik(.legen(i, ton)))
            }
            try setze(&h, id, .musik(.prüfen))
        }
        if s.sportplanung {
            let plan = try #require(b.plan)
            try setze(&h, id, .zurFrage, ok: false)
            let folge = try #require(s.folge)
            for teil in folge {
                let platz = try #require(plan.angebot.firstIndex(of: teil))
                try setze(&h, id, .planen(.legen(platz)))
            }
            try setze(&h, id, .planen(.prüfen))
        }
    }
}
