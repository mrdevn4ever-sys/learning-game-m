import Testing
import TaskEngine

struct TransferTests {
    @Test func alleAktivenFaecherInBeidenKantonen() throws {
        var alle = Set<String>()
        var titel = Set<String>()
        for kanton in [Reisekanton.luzern, .bern] {
            var ids = Set<String>()
            for jahr in 1...6 {
                for fach in kanton.fächer(stufe: jahr) {
                    let themen = Transferaufgabe.angebote(fach, stufe: jahr)
                    #expect(themen.count == (fach == .mathematik && [1, 5].contains(jahr) ? 2 : 1))
                    for t in themen {
                        #expect(t.fach == fach && t.stufe == jahr)
                        #expect(ids.insert(t.id).inserted)
                        if alle.insert(t.id).inserted { #expect(titel.insert(t.titel).inserted) }
                        #expect([t.frage, t.tipp, t.prüfpunkt, t.beispiel, t.weiter].allSatisfy { $0.count >= 20 })
                        #expect(t.frage != t.beispiel)
                        #expect((t.hörtext != nil) == (fach == .englisch || fach == .franzoesisch))
                    }
                }
            }
            #expect(ids.count == 62)
        }
        #expect(alle.count == 64)
        #expect(Transferaufgabe.angebote(.nmg, stufe: 0).isEmpty)
        #expect(Transferaufgabe.angebote(.englisch, stufe: 2).isEmpty)
        #expect(Transferaufgabe.angebote(.deutsch, stufe: 7).isEmpty)
    }

    @Test func sechsVerschiedeneMusterUndLesefassungen() throws {
        var spuren = Set<String>()
        var klänge = Set<[UInt8]>()
        for stufe in 1...6 {
            let probe = try #require(Transferaufgabe.angebote(.musik, stufe: stufe).first)
            let klang = try #require(Musikbeispiel.beispiel(id: probe.id))
            let muster = Array(klang.wav)
            #expect(muster.count > 32_000)
            #expect(muster.starts(with: "RIFF".utf8))
            #expect(muster.dropFirst(44).contains { $0 != 0 })
            #expect(klänge.insert(muster).inserted)
            #expect(spuren.insert(klang.spur).inserted)
            #expect(klang.spur.count > 15)
        }
    }

    @Test func eigeneEinschaetzungErzeugtKeineFremdbewertung() throws {
        let probe = try #require(Transferaufgabe.angebote(.deutsch, stufe: 1).first)
        var v = Transfervergleich()
        #expect(v.vorschlag(zu: probe) == nil)
        for wahl in Transfervergleich.Einschätzung.allCases {
            v.wählen(wahl)
            #expect(v.vorschlag(zu: probe) != nil)
        }
        v.tipp()
        #expect(v.einschätzung == nil)
        v.wählen(.selbst)
        #expect(v.vorschlag(zu: probe)?.contains("Hilfe geöffnet") == true)
        v.vergleichen()
        #expect(v.einschätzung == nil)
        #expect(v.beispielGesehen && v.tippGenutzt)
        v.wählen(.unsicher)
        #expect(v.vorschlag(zu: probe)?.contains(probe.prüfpunkt) == true)
        v.wählen(.selbst)
        #expect(v.vorschlag(zu: probe)?.contains(probe.weiter) == true)
    }
}
