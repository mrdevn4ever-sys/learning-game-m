import Testing
@testable import TaskEngine

struct WasserprobeTests {
    @Test func vorlesenGibtDiePaketgruendeErstNachDemVergleichFrei() throws {
        for links in Wasserprobe.Lage.allCases {
            for rechts in Wasserprobe.Lage.allCases {
                var probe = Wasserprobe()
                for _ in 0...3 {
                    probe.vermuten(links, links: true)
                    probe.vermuten(rechts, links: false)
                    probe.eintauchen()
                    let v = try #require(probe.vergleich)
                    #expect(v.vorlesetext(probe.einschätzung) == v.rückmeldung)
                    for wahl in Forschervergleich.allCases {
                        let text = v.vorlesetext(wahl)
                        #expect(text.hasPrefix(v.rückmeldung))
                        #expect(text.contains(v.nachfragen(wahl)))
                        #expect(text.contains(v.schluss))
                        #expect(text.hasSuffix("A. \(v.a.erklärung) B. \(v.b.erklärung)"))
                    }
                    probe.vergleichen(.offen)
                    probe.weiter()
                }
            }
        }
    }

    @Test func gegenbeispielBewahrtBeideVermutungenUndZeigtSchweben() throws {
        var v = Wasserprobe()
        v.eintauchen()
        #expect(v.vergleich == nil)
        #expect(v.a.masse > v.b.masse)
        v.vermuten(.unten, links: true)
        v.eintauchen()
        #expect(v.vergleich == nil)
        v.vermuten(.unten, links: false)
        v.eintauchen()
        let erstes = try #require(v.vergleich)
        #expect(erstes.a.lage == .oben && erstes.b.lage == .unten)
        #expect(erstes.schluss.contains("schwerere Paket schwimmt"))
        #expect(erstes.rückmeldung.contains("Bei B passt"))
        v.vermuten(.oben, links: true)
        v.eintauchen()
        #expect(v.vergleich == erstes && v.ideeA == .unten)
        v.vergleichen(.ändern)
        v.vergleichen(.passt)
        #expect(v.einschätzung == .ändern)
        v.weiter()
        #expect(v.davor == erstes && v.vergleich == nil && v.einschätzung == nil)
        #expect(v.a.masse == v.b.masse && v.a.raum > v.b.raum)
        #expect(v.ideeA == nil && v.ideeB == nil)
        v.vermuten(.oben, links: true)
        v.vermuten(.unten, links: false)
        v.eintauchen()
        #expect(v.vergleich?.rückmeldung.contains("Beide Vermutungen passen") == true)
        v.vergleichen(.passt)
        v.weiter()
        #expect(v.a.raum == v.b.raum && v.a.lage == .oben && v.b.lage == .mitte)
        #expect(v.b.unterWasser == v.b.raum && v.b.sichtbar == 0)
    }

    @Test func rueckfragePasstZuBeidenVermutungenUndZumSelbstvergleich() throws {
        for a in Wasserprobe.Lage.allCases {
            for b in Wasserprobe.Lage.allCases {
                var v = Wasserprobe()
                v.vermuten(a, links: true)
                v.vermuten(b, links: false)
                v.eintauchen()
                let vergleich = try #require(v.vergleich)
                v.weiter()
                #expect(v.nummer == 0 && v.vergleich == vergleich)
                let frage = vergleich.nachfragen(.passt)
                if a != .oben {
                    #expect(frage.contains("Paket A") && frage.contains(a.titel) && frage.contains(v.a.lage.titel))
                } else if b != .unten {
                    #expect(frage.contains("Paket B") && frage.contains(b.titel) && frage.contains(v.b.lage.titel))
                } else {
                    #expect(frage == Forschervergleich.passt.frage)
                    #expect(vergleich.nachfragen(.ändern).contains("richtig vorhergesagt"))
                }
                let paket = a == .oben && b != .unten ? v.b : v.a
                #expect(vergleich.nachfragen(.offen).contains(String(paket.masse) + " g"))
                #expect(vergleich.nachfragen(.offen).contains(String(paket.raum) + " g"))
            }
        }
    }

    @Test func alleFreienPaareMitUnabhaengigerGleichgewichtsprobe() throws {
        var v = Wasserprobe()
        for _ in 0..<3 {
            v.vermuten(.mitte, links: true)
            v.vermuten(.mitte, links: false)
            v.eintauchen()
            v.vergleichen(.offen)
            v.weiter()
        }
        try #require(v.frei)
        let erlaubt = Array(stride(from: 40, through: 200, by: 20))
        let pakete = erlaubt.flatMap { g in erlaubt.compactMap { Wasserprobe.Paket(gramm: g, kubikzentimeter: $0) } }
        try #require(pakete.count == 81)
        for p in pakete {
            let dichte = Double(p.masse) / Double(p.raum)
            let ziel: Wasserprobe.Lage = dichte < 1 ? .oben : (dichte == 1 ? .mitte : .unten)
            #expect(p.lage == ziel)
            #expect(p.unterWasser + p.sichtbar == p.raum && p.sichtbar >= 0)
            #expect(p.sichtbar == (dichte < 1 ? p.raum - p.masse : 0))
            for q in pakete {
                v.einstellen(p, links: true)
                v.einstellen(q, links: false)
                v.vermuten(ziel, links: true)
                v.vermuten(q.lage, links: false)
                v.eintauchen()
                let c = try #require(v.vergleich)
                #expect(c.a == p && c.b == q && c.rückmeldung.hasPrefix("Beide Vermutungen passen"))
                v.einstellen(p, links: false)
                #expect(v.b == q && v.vergleich == c)
                v.vergleichen(.passt)
                v.weiter()
            }
        }
        v.vermuten(.mitte, links: true)
        v.vermuten(.oben, links: false)
        v.einstellen(pakete[0], links: true)
        #expect(v.ideeA == nil && v.ideeB == nil)
        for grenze in [Int.min, -1, 0, 41, 210, Int.max] {
            #expect(Wasserprobe.Paket(gramm: grenze, kubikzentimeter: 40) == nil)
            #expect(Wasserprobe.Paket(gramm: 40, kubikzentimeter: grenze) == nil)
        }
    }
}
