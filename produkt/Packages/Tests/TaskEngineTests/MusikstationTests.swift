import Foundation
import Testing
@testable import TaskEngine

struct MusikstationTests {
    typealias ID = Stationsjournal.Kennung
    typealias Schritt = Stationsjournal.Schritt

    private func tun(_ h: inout Lernreise, _ id: ID, _ aktion: Schritt, erlaubt: Bool = true) throws {
        let alt = h
        let ok = h.anwenden(.stationV1(id, aktion), zeit: 100)
        try #require(ok == erlaubt, "\(id.code) · \(aktion)")
        if !erlaubt { #expect(h == alt) }
    }

    @Test func pausenDuerfenInDerEigenenVarianteWandern() throws {
        var r = try #require(Klangraster(motiv: "E-GDEF-C", versuch: 1))
        try schritt(&r, .zeichen)
        try schritt(&r, .wählen(r.gleich))
        for (i, t) in r.spur(.vorlage).enumerated() { try schritt(&r, .legen(i, t)) }
        try schritt(&r, .prüfen)
        let hinweis = try #require(r.hinweis)
        #expect(!hinweis.contains("behalte die Pausen") && hinweis.contains("Auftrag"))
        try schritt(&r, .abwandeln)
        try schritt(&r, .legen(1, .g))
        try schritt(&r, .legen(2, .pause))
        try schritt(&r, .legen(6, .c))
        try schritt(&r, .legen(7, .pause))
        try schritt(&r, .behalten)
        let reihe = try #require(r.variante)
        #expect(reihe.map(\.rawValue).joined() == "EG-DEFC-")
    }

    @Test func keinEinsatzIstAuchBeiDerPunktiertenAchtelMoeglich() throws {
        for klasse in 1...6 {
            let r = try #require(Pulswerkstatt(klasse: klasse))
            #expect(r.muster.legende.contains("kein neuer Ton"))
            #expect(!r.muster.legende.contains("Pause"))
            if klasse == 5 { #expect(r.muster.einsätze == [0, 3, 4, 5, 6, 7]) }
        }
    }

    @Test func zweiProfileMitAllenStrangkennungenUndPassenderKlasse() throws {
        let neu = Lernstation.musik
        try #require(neu.count == 110 && Set(neu.map(\.code)).count == 110)
        #expect(Set(neu.map(\.bereich)).count == 6)
        #expect(Set(neu.map(\.auftrag)).count == 110)
        for k in Reisekanton.allCases {
            let r = try #require(Werkstattregister(k))
            let codes = r.plan.zeilen.flatMap { z in z.stufen.map(z.verweis) }
            let bisSport = Set(codes.filter(r.ohneSportbezug))
            let jetzt = Set(codes.filter(r.ohneMusikbezug))
            #expect(jetzt.count == 95 && jetzt.isSubset(of: bisSport))
            #expect(bisSport.subtracting(jetzt) == Set(neu.map(\.code)))
            #expect(Set(codes.filter { $0.hasPrefix("MU.") }).count == 128)
            #expect(jetzt.allSatisfy { !$0.hasPrefix("MU.") })
            #expect(r.aufbauten(fach: .musik, zyklus: nil, nurLücken: true, aktuell: true).isEmpty)
            for klasse in 1...6 {
                let liste = Lernstation.angebot(k, klasse, fach: .musik)
                let zusatz = Lernstation.weitere.filter { $0.fach == .musik && $0.klasse == klasse }
                #expect(liste == neu.filter { $0.klasse == klasse } + zusatz)
                #expect(Set(liste.map(\.bereich)).count == 6)
            }
            for s in neu {
                try #require(r.zuordnung(s.code) == s && r.mitSport(s.code) == nil)
                let zyklus = s.klasse < 3 ? 1 : 2
                let treffer = r.aufbauten(fach: .musik, zyklus: zyklus, nurLücken: false, suche: s.titel, aktuell: true)
                let fund = treffer.filter { z in
                    r.plan.stufen(z, zyklus: zyklus).contains { z.verweis($0) == s.code }
                }
                try #require(fund.count == 1)
                let z = fund[0]
                #expect(z.code == s.aufbau && s.strang == z.code + "." + (z.strang ?? ""))
                let ort = k == .luzern ? "LU" : "BE"
                #expect(z.url == "https://\(ort.lowercased()).lehrplan.ch/container/\(ort)_DE_Fachbereich_MU.pdf")
                #expect(z.ausgabe == (k == .luzern ? "2016-02-29" : "2016-06-23"))
                #expect(s.motiv?.count == 8)
            }
        }
    }

    private func schritt(_ r: inout Klangraster, _ s: Klangraster.Schritt, tipps: Int = 0, ok: Bool = true) throws {
        let alt = r
        let angewandt = r.anwenden(s, hilfen: tipps)
        try #require(angewandt == ok, "\(s)")
        if !ok { #expect(alt == r) }
    }

    @Test func jedePauseBeiAchtzigUndHundertzwanzig() throws {
        try #require(Lernstation.musik.count == 110)
        var auswahl = Set<Klangraster.Spur>()
        for s in Lernstation.musik {
            let motiv = try #require(s.motiv)
            let r = try #require(Klangraster(motiv: motiv, versuch: 1))
            let neu = try #require(Klangraster(motiv: motiv, versuch: 2))
            #expect(r.gleich != neu.gleich)
            auswahl.insert(r.gleich)
            for raster in [r, neu] {
                let original = raster.spur(.vorlage)
                #expect(original.map(\.rawValue).joined() == motiv)
                #expect(raster.spur(raster.gleich) == original)
                let andere = raster.spur(raster.gleich == .a ? .b : .a)
                #expect(andere.filter { $0 != .pause } == original.filter { $0 != .pause })
                let verschieden = original.indices.filter { original[$0] != andere[$0] }
                try #require(verschieden.count == 2)
                #expect(verschieden[0] + 1 == verschieden[1])
                #expect(verschieden.contains { original[$0] == .pause })
                #expect(raster.bild(.vorlage) == nil && raster.vergleichstext == nil)
            }
        }
        #expect(auswahl == [.a, .b])
    }

    @Test func echteWellenformMitStilleUndFuenfTonhoehen() throws {
        let r = try #require(Klangraster(motiv: "CDEFG---", versuch: 1))
        #expect(r.klang(.a) != r.klang(.b))
        for spur in [Klangraster.Spur.vorlage, r.gleich] {
            let data = r.klang(spur)
            let n = spur == .vorlage ? 12_000 : 8_000
            try #require(data.count == 44 + 16 * n)
            #expect(String(decoding: data.prefix(4), as: UTF8.self) == "RIFF")
            #expect(String(decoding: data[8..<16], as: UTF8.self) == "WAVEfmt ")
            #expect(Array(data[22..<28]) == [1, 0, 128, 62, 0, 0])
            #expect(Array(data[34..<36]) == [16, 0])
            let pcm = data.dropFirst(44).withUnsafeBytes { raw in
                (0..<(8 * n)).map { Int16(littleEndian: raw.loadUnaligned(fromByteOffset: $0 * 2, as: Int16.self)) }
            }
            for (i, hz) in [261.63, 293.66, 329.63, 349.23, 392.0].enumerated() {
                let start = n * i
                let ende = start + n * 3 / 4
                let anzahl = (start..<ende).filter { pcm[$0] <= 0 && pcm[$0 + 1] > 0 }.count
                let gemessen = Double(anzahl) * 16_000 / Double(ende - start)
                #expect(abs(gemessen - hz) < 3)
                #expect(pcm[ende..<(start + n)].allSatisfy { $0 == 0 })
            }
            #expect(pcm[(5 * n)...].allSatisfy { $0 == 0 })
        }
    }

    @Test func fehlerstellenErstversuchUndFreieVariante() throws {
        var r = try #require(Klangraster(motiv: "CDEFG---", versuch: 3))
        try schritt(&r, .legen(0, .c), ok: false)
        try schritt(&r, .gestartet(.a))
        try schritt(&r, .gestartet(.b))
        try schritt(&r, .wählen(.b), ok: false)
        try schritt(&r, .zeichen)
        #expect(r.bild(.vorlage) == r.spur(.vorlage))
        try schritt(&r, .wählen(.vorlage), ok: false)
        try schritt(&r, .wählen(r.gleich), tipps: 1)
        let wahl = r.wahl
        try schritt(&r, .gestartet(.vorlage))
        try schritt(&r, .wählen(.a), ok: false)
        #expect(r.wahl == wahl && wahl?.starts.count == 2)
        #expect(wahl?.mitZeichen == true && wahl?.hilfen == 1)
        try schritt(&r, .prüfen, ok: false)
        try schritt(&r, .legen(Int.min, .c), ok: false)
        try schritt(&r, .legen(8, .c), ok: false)
        for i in 0..<8 { try schritt(&r, .legen(i, .pause)) }
        try schritt(&r, .prüfen, ok: false)
        #expect(r.eigenklang(schnell: false) == nil)
        try schritt(&r, .leeren)
        for (i, t) in r.spur(.vorlage).enumerated() { try schritt(&r, .legen(i, t)) }
        try schritt(&r, .legen(5, .f))
        try schritt(&r, .prüfen, tipps: 1)
        #expect(r.hinweis?.contains("Schlag 6") == true && r.erster?.abstände == false)
        let erster = r.erster
        try schritt(&r, .verbessern)
        try schritt(&r, .legen(5, .pause))
        try schritt(&r, .legen(1, .g))
        try schritt(&r, .prüfen, tipps: 2)
        #expect(r.hinweis?.contains("tiefer") == true && r.letzter?.abstände == true)
        try schritt(&r, .verbessern)
        try schritt(&r, .legen(1, .c))
        try schritt(&r, .prüfen, tipps: 2)
        #expect(r.hinweis?.contains("höher") == true)
        try schritt(&r, .verbessern)
        try schritt(&r, .legen(1, .d))
        try schritt(&r, .prüfen, tipps: 2)
        #expect(r.erster == erster && r.letzter?.gleich == true && r.wiederholen)
        #expect(r.eigenklang(schnell: true) == r.klang(r.gleich))
        #expect(r.eigenklang(schnell: false) == r.klang(.vorlage))
        let letzter = r.letzter
        try schritt(&r, .abwandeln)
        try schritt(&r, .behalten, ok: false)
        try schritt(&r, .legen(7, .g))
        #expect(!r.fertig)
        let wav = r.eigenklang(schnell: false)
        try schritt(&r, .prüfen, ok: false)
        try schritt(&r, .behalten)
        #expect(r.erster == erster && r.letzter == letzter && r.fertig)
        #expect(r.variantenklang(schnell: false) == wav && wav != r.klang(.vorlage))
        try schritt(&r, .abwandeln)
        try schritt(&r, .leeren)
        try schritt(&r, .verwerfen)
        #expect(r.folge == r.spur(.vorlage) && r.variante?.last == .g)
        #expect(r.bericht.contains("Letztes Raster") && r.bericht.contains("nicht gemessen"))
    }

    @Test func defekteMotiveUndAbbruch() throws {
        for m in ["", "CDE", "CDEFCDEF", "C-------", "-CDEFGCD", "CD-FGHF-", "CD---FGCD", "CE💡D-"] {
            #expect(Klangraster(motiv: m, versuch: 1) == nil)
        }
        #expect(Klangraster(motiv: "C-D-E-C-", versuch: 0) == nil)
        var r = try #require(Klangraster(motiv: "C-D-E-C-", versuch: Int.max))
        try schritt(&r, .zeichen)
        try schritt(&r, .wählen(r.gleich == .a ? .b : .a))
        #expect(r.wahl?.passt == false && r.wiederholen)
        try schritt(&r, .auslassen)
        #expect(r.fertig && r.erster == nil)
        try schritt(&r, .legen(0, .d), ok: false)
        try schritt(&r, .wählen(r.gleich), ok: false)
    }

    @Test func gespeicherteVariantenNurImPassendenProfilUndNachWeiterenVersuchen() throws {
        let s = try #require(Lernstation.finden("MU.1.A.1.a"))
        var h = Lernreise()
        _ = h.anwenden(.profil(.luzern, 1), zeit: 100)
        for versuch in 1...3 {
            let id = ID(s.code, .luzern, versuch)
            try tun(&h, id, .öffnen)
            if versuch == 2 {
                try tun(&h, id, .musik(.auslassen))
            } else {
                let r = try #require(h.stationen.blatt(.luzern, s.code)?.musik)
                try tun(&h, id, .musik(.zeichen))
                try tun(&h, id, .musik(.wählen(r.gleich)))
                for (i, t) in r.spur(.vorlage).enumerated() { try tun(&h, id, .musik(.legen(i, t))) }
                try tun(&h, id, .musik(.prüfen))
                try tun(&h, id, .musik(.abwandeln))
                try tun(&h, id, .musik(.legen(0, versuch == 1 ? .g : .d)))
                try tun(&h, id, .musik(.behalten))
            }
            try tun(&h, id, .zurFrage)
            try tun(&h, id, .abgeben(.wort(s.richtig)))
            try tun(&h, id, .musik(.abwandeln), erlaubt: false)
        }
        let archiv = h.stationen.klangarchiv(.luzern, klasse: 1)
        try #require(archiv.map { $0.id.nummer } == [3, 1])
        let alt = try #require(archiv.last?.blatt.musik)
        let neu = try #require(archiv.first?.blatt.musik)
        #expect(alt.variante?.first == .g && neu.variante?.first == .d)
        #expect(alt.variantenklang(schnell: true) != neu.variantenklang(schnell: true))
        #expect(h.stationen.klangarchiv(.bern, klasse: 1).isEmpty)
        #expect(h.stationen.klangarchiv(.luzern, klasse: 2).isEmpty)
    }

    @Test func neustartMitOffenemRasterUndEreignissen() throws {
        let s = try #require(Lernstation.musik.first)
        let id = ID(s.code, .luzern, 1)
        var h = Lernreise()
        _ = h.anwenden(.profil(.luzern, s.klasse), zeit: 100)
        let start = h
        let weg: [Schritt] = [.öffnen, .musik(.gestartet(.a)), .musik(.zeichen), .musik(.wählen(.a)),
                              .musik(.legen(0, .c)), .musik(.legen(1, .d)), .hilfe(1)]
        for x in weg { try tun(&h, id, x) }
        var neu = start
        let daten = try JSONEncoder().encode(weg)
        for x in try JSONDecoder().decode([Schritt].self, from: daten) { try tun(&neu, id, x) }
        #expect(h == neu)
        #expect(neu.stationen.blatt(.luzern, s.code)?.musik?.raster[1] == .d)
        try tun(&neu, id, .zurFrage, erlaubt: false)
        try tun(&neu, id, .musik(.auslassen))
        try tun(&neu, id, .zurFrage)
        try tun(&neu, id, .abgeben(.wort(s.richtig)))
        #expect(neu.stationen.stand(.luzern, s.code, jetzt: 86_499) == .nochmals)
        #expect(neu.stationen.stand(.luzern, s.code, jetzt: 86_500) == .fällig)
        #expect(neu.stationen.blatt(.luzern, s.code) == nil)
    }

    @Test func alleKontrollfragenMitUndOhneRaster() throws {
        try #require(Lernstation.musik.count == 110)
        for s in Lernstation.musik {
            for k in Reisekanton.allCases {
                var h = Lernreise()
                _ = h.anwenden(.profil(k, s.klasse), zeit: 100)
                for nr in 1...2 {
                    let id = ID(s.code, k, nr)
                    try tun(&h, id, .forschen(UUID()), erlaubt: false)
                    try tun(&h, id, .öffnen)
                    let b = try #require(h.stationen.blatt(k, s.code))
                    let r = try #require(b.musik)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.auftrag) == true)
                    #expect(b.vorlesetext(.auftrag)?.contains(s.motiv!) == false)
                    #expect(b.vorlesetext(.auftrag)?.contains(Klangraster.frage) == true)
                    #expect(b.vorlesetext(.auftrag)?.contains(Klangraster.anleitung) == true)
                    try tun(&h, id, .zurFrage, erlaubt: false)
                    try tun(&h, id, .planen(.auslassen), erlaubt: false)
                    try tun(&h, id, .musik(.wählen(.a)), erlaubt: false)
                    if nr == 1 {
                        for spur in Klangraster.Spur.allCases {
                            try tun(&h, id, .musik(.gestartet(spur)))
                            try tun(&h, id, .musik(.gestartet(spur)), erlaubt: false)
                        }
                        try tun(&h, id, .musik(.wählen(r.gleich)))
                        for (i, ton) in r.spur(.vorlage).enumerated() {
                            try tun(&h, id, .musik(.legen(i, ton)))
                            try tun(&h, id, .musik(.legen(i, ton)), erlaubt: false)
                        }
                        try tun(&h, id, .musik(.prüfen))
                        try tun(&h, id, .musik(.auslassen), erlaubt: false)
                    } else {
                        try tun(&h, id, .musik(.auslassen))
                        try tun(&h, id, .musik(.zeichen), erlaubt: false)
                    }
                    try tun(&h, id, .zurFrage)
                    try tun(&h, id, .musik(.abwandeln), erlaubt: false)
                    #expect(s.lesen("Vielleicht oder doch anders") == nil)
                    let varianten = try #require(s.varianten)
                    for text in varianten {
                        let e = try #require(s.lesen(text))
                        #expect(e == .umschreibung)
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == true)
                        #expect(s.lesen(text + " oder " + s.antworten[1 - s.richtig]) == nil)
                    }
                    for i in 0...1 {
                        let e = try #require(s.lesen(s.antworten[i]))
                        var test = h
                        try tun(&test, id, .abgeben(e))
                        #expect(test.stationen.belege.last?.passt == (i == s.richtig))
                    }
                    try tun(&h, id, .auswahl)
                    try tun(&h, id, .abgeben(.umschreibung), erlaubt: false)
                    for i in 0...1 {
                        var test = h
                        try tun(&test, id, .abgeben(.wahl(i)))
                        #expect(test.stationen.belege.last?.passt == ((nr == 1 ? i : 1 - i) == s.richtig))
                    }
                    try tun(&h, id, .abgeben(.wahl(nr == 1 ? s.richtig : 1 - s.richtig)))
                    let beleg = try #require(h.stationen.belege.last)
                    #expect(beleg.passt && beleg.bericht.contains(s.grenze))
                    #expect(beleg.bericht.contains("eigene Ausführung sind nicht beobachtet"))
                    #expect(beleg.bericht.contains(nr == 1 ? "3 von 3" : "Raster ausgelassen"))
                    #expect(h.stationen.stand(k, s.code, jetzt: 86_500) == (nr == 1 ? .warten(259_300) : .fällig))
                }
            }
        }
    }

    @Test func lesestellenBeiVergleichRueckkehrUndVarianteAnAllenMusikstationen() throws {
        try #require(Lernstation.musik.count == 110)
        for station in Lernstation.musik {
            let motiv = try #require(station.motiv)
            var r = try #require(Klangraster(motiv: motiv, versuch: 1))
            #expect(r.lesestelle(nach: nil) == nil)
            try schritt(&r, .zeichen)
            let vorWahl = r
            try schritt(&r, .wählen(r.gleich))
            #expect(r.lesestelle(nach: vorWahl) == .wahl)
            #expect(r.lesestelle(nach: r) == nil)
            #expect(r.lesestelle(nach: nil) == .eingabe)
            let vorlage = r.spur(.vorlage)
            for (i, ton) in vorlage.enumerated() {
                let alt = r
                try schritt(&r, .legen(i, ton))
                #expect(r.lesestelle(nach: alt) == nil)
            }
            let vorAbgabe = r
            try schritt(&r, .prüfen)
            #expect(r.lesestelle(nach: vorAbgabe) == .vergleich)
            #expect(r.lesestelle(nach: nil) == .vergleich)
            let vergleich = r
            let andererTon: Klangraster.Ton = vorlage[0] == .g ? .c : .g
            try schritt(&r, .verbessern)
            #expect(r.lesestelle(nach: vergleich) == .eingabe)
            try schritt(&r, .legen(0, andererTon))
            let vorRückkehr = r
            try schritt(&r, .verwerfen)
            #expect(r == vergleich)
            #expect(r.lesestelle(nach: vorRückkehr) == .vergleich)
            try schritt(&r, .abwandeln)
            #expect(r.lesestelle(nach: vergleich) == .eingabe)
            try schritt(&r, .legen(0, andererTon))
            let vorSpeichern = r
            try schritt(&r, .behalten)
            #expect(r.lesestelle(nach: vorSpeichern) == .variante)
            #expect(r.lesestelle(nach: nil) == .variante)
            #expect(r.lesestelle(nach: r) == nil)
            #expect(r.prüfungen == 1)
        }
    }
}
