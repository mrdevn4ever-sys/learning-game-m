import Testing
import TaskEngine

struct LehrplanbezugTests {
    @Test func alleAktivenEintraegeHabenTaetigkeitGrenzeUndKanton() throws {
        var gesamt = Set<String>()
        for ort in Reisekanton.allCases {
            var aktiv = Set<String>()
            for stufe in 1...6 {
                for fach in ort.fächer(stufe: stufe) {
                    let lektionen = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: ort)
                    aktiv.formUnion(lektionen.map(\.id))
                }
                aktiv.formUnion(Transferaufgabe.angebote(.bne, stufe: stufe).map(\.id))
                for index in Matheatelier.serien(stufe).indices { aktiv.insert("atelier-\(stufe)-\(index)") }
            }
            #expect(aktiv.count == 402)
            gesamt.formUnion(aktiv)
            for id in aktiv {
                let bezug = try #require(Lehrplanbezug.für(id, kanton: ort))
                #expect(!bezug.ziel.isEmpty && !bezug.grenze.isEmpty)
                #expect(!bezug.quellen.isEmpty)
                if !id.hasPrefix("bne-") { #expect(bezug.code?.isEmpty == false) }
                for quelle in bezug.quellen {
                    let host = ort == .luzern ? "lu.lehrplan.ch" : "be.lehrplan.ch"
                    #expect(quelle.url.hasPrefix("https://" + host + "/"))
                    let fremdsprache = id.hasPrefix("englisch-") || id.hasPrefix("franzoesisch-")
                    let bern = fremdsprache ? "2022-08-01" : "2016-06-23"
                    #expect(quelle.ausgabe == (ort == .luzern ? "2016-02-29" : bern))
                    #expect(quelle.abruf.hasPrefix("2026-12-"))
                }
            }
        }
        #expect(gesamt.count == 414)
    }

    @Test func keineAutomatischeUebertragungOderErfundeneStufe() throws {
        let bne = try #require(Lehrplanbezug.für("bne-6-stimmen-v1", kanton: .luzern))
        #expect(bne.code == nil)
        #expect(Lehrplanbezug.für("franzoesisch-3-gruss-v1", kanton: .luzern) == nil)
        #expect(Lehrplanbezug.für("franzoesisch-3-gruss-v1", kanton: .bern)?.code != nil)
        #expect(Lehrplanbezug.für("nmg-4-vergleich-v1", kanton: .bern) == nil)
        #expect(Lehrplanbezug.für("nmg-4-vergleich-v2", kanton: .bern)?.code == "NMG.2.2.e")
        #expect(Lehrplanbezug.für("unbekannt", kanton: .bern) == nil)
    }
}
