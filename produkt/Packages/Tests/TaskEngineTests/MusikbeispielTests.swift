import Foundation
import Testing
import TaskEngine

struct MusikbeispielTests {
    private var kennungen: Set<String> {
        var ids = Set<String>()
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                let themen = Lernmaterial.themen(fach: .musik, stufe: stufe, kanton: kanton)
                ids.formUnion(themen.map(\.id))
            }
        }
        return ids
    }

    @Test func jedeMusiklektionHatEineEigeneKlangspur() throws {
        let ids = kennungen
        #expect(ids.count == 36)
        var spuren = Set<String>()
        for id in ids.sorted() {
            let beispiel = try #require(Musikbeispiel.beispiel(id: id), "\(id)")
            #expect(!beispiel.spur.isEmpty)
            #expect(!beispiel.anleitung.isEmpty)
            #expect(spuren.insert(beispiel.spur).inserted)
        }
        #expect(Musikbeispiel.beispiel(id: "musik-0-unbekannt") == nil)
        #expect(Musikbeispiel.beispiel(id: "sport-1") == nil)
    }

    @Test func alleKlaengeSindKurzeMonoWellenOhneClipping() throws {
        var aufnahmen = Set<Data>()
        for id in kennungen.sorted() {
            let wav = try #require(Musikbeispiel.beispiel(id: id)).wav
            #expect(aufnahmen.insert(wav).inserted, "\(id)")
            try #require(wav.count > 44)
            func zahl(_ stelle: Int, _ breite: Int) -> Int {
                wav[stelle..<(stelle + breite)].reversed().reduce(0) { $0 * 256 + Int($1) }
            }
            #expect(String(decoding: wav.prefix(4), as: UTF8.self) == "RIFF")
            #expect(zahl(4, 4) == wav.count - 8)
            #expect(String(decoding: wav[8..<16], as: UTF8.self) == "WAVEfmt ")
            #expect(zahl(16, 4) == 16)
            #expect(zahl(20, 2) == 1)
            #expect(zahl(22, 2) == 1)
            #expect(zahl(24, 4) == 16_000)
            #expect(zahl(28, 4) == 32_000)
            #expect(zahl(32, 2) == 2)
            #expect(zahl(34, 2) == 16)
            #expect(String(decoding: wav[36..<40], as: UTF8.self) == "data")
            #expect(zahl(40, 4) == wav.count - 44)
            try #require(wav.count.isMultiple(of: 2))
            #expect((32_000...256_000).contains(wav.count - 44))
            #expect(zahl(44, 2) == 0)
            #expect(zahl(wav.count - 2, 2) == 0)
            let spitze = wav.withUnsafeBytes { bytes -> Int in
                var maximum = 0
                for offset in stride(from: 44, to: bytes.count, by: 2) {
                    let wert = bytes.loadUnaligned(fromByteOffset: offset, as: Int16.self)
                    maximum = max(maximum, abs(Int(Int16(littleEndian: wert))))
                }
                return maximum
            }
            #expect((1_000...24_000).contains(spitze), "\(id)")
        }
        #expect(aufnahmen.count == 36)
    }
}
