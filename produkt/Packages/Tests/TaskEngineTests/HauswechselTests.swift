import Foundation
import Testing
import TaskEngine

struct HauswechselTests {
    @Test func neuerAuftragLoestNurDieZugehoerigenHilfen() throws {
        var blatt = Hausblatt(kanton: .luzern, klasse: 3)
        blatt.auftrag = "Vergleiche die beiden Schatten."
        blatt.schlüssel = .vergleichen
        blatt.thema = "nmg-3-schatten-v1"
        blatt.weg = "Ich zeichne zwei Umrisse."
        blatt.fassung = "Ich lege die Umrisse übereinander."
        blatt.skizze = Data([1, 2, 3])
        blatt.sachweg = try #require(Sachweg(klasse: 3, aufgabe: "k3-1a"))
        let alt = blatt
        let gespeichert = try JSONEncoder().encode(alt)
        #expect(alt.lektion != nil && alt.hinweis == nil)

        blatt.auftrag = alt.auftrag
        #expect(blatt == alt)
        blatt.auftrag = "Zeichne einen Baum."
        #expect(blatt.schlüssel == nil && blatt.thema == nil && blatt.lektion == nil)
        #expect(blatt.weg == alt.weg && blatt.fassung == alt.fassung)
        #expect(blatt.skizze == alt.skizze && blatt.sachweg == alt.sachweg)
        #expect(blatt.hinweis == nil)

        let neu = try JSONEncoder().encode(blatt)
        let wieder = try JSONDecoder().decode(Hausblatt.self, from: neu)
        #expect(wieder == blatt && wieder.schlüssel == nil && wieder.thema == nil)
        let original = try JSONDecoder().decode(Hausblatt.self, from: gespeichert)
        #expect(original == alt && original.lektion != nil && original.schlüssel == .vergleichen)
    }

    @Test func auchNachLeerenKeineAutomatischeWahl() throws {
        var blatt = Hausblatt(kanton: .bern, klasse: 3)
        let auftrag = "Vergleiche die Schatten."
        blatt.auftrag = auftrag
        blatt.schlüssel = .vergleichen
        blatt.thema = "nmg-3-schatten-v1"
        let seite = try #require(blatt.lektion)
        blatt.sachweg = try #require(Sachweg(klasse: 3))
        blatt.auftrag = ""
        #expect(blatt.schlüssel == nil && blatt.thema == nil && blatt.sachweg == nil)
        blatt.auftrag = auftrag
        #expect(blatt.auftragswörter.contains(.vergleichen))
        #expect(blatt.schlüssel == nil && blatt.lektion == nil)

        blatt.thema = seite.id
        #expect(blatt.lektion == seite && blatt.schlüssel == nil)
        blatt.schlüssel = .beschreiben
        blatt.weg = "Ich zeichne die beiden Formen."
        #expect(blatt.lektion == seite && blatt.schlüssel == .beschreiben)
    }

    @Test func auchGemeinsameSeitenBrauchenDenPassendenSuchindex() {
        let luzern = Lernsuche(kanton: .luzern, stufe: 3)
        let bern = Lernsuche(kanton: .bern, stufe: 3)
        let andereKlasse = Lernsuche(kanton: .bern, stufe: 4)
        var blatt = Hausblatt(kanton: .bern, klasse: 3)
        blatt.auftrag = "Warum entsteht ein Schatten?"
        #expect(blatt.themenvorschläge(in: bern).map(\.id) == ["nmg-3-schatten-v1"])
        #expect(blatt.themenvorschläge(in: luzern).isEmpty)
        #expect(blatt.themenvorschläge(in: andereKlasse).isEmpty)
        var zweites = Hausblatt(kanton: .luzern, klasse: 3)
        zweites.auftrag = blatt.auftrag
        #expect(zweites.themenvorschläge(in: luzern).map(\.id) == ["nmg-3-schatten-v1"])
        #expect(zweites.themenvorschläge(in: bern).isEmpty)
    }
}
