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

    @Test func andererAuftragMitGleichenZahlenVerliertDieVormerkungNichtUnbemerkt() throws {
        let seite = UUID()
        let text = "Wie viele Äpfel liegen in beiden Körben?"
        var blatt = Hausblatt(kanton: .luzern, klasse: 3)
        blatt.auftrag = text
        var weg = try #require(Sachweg(klasse: 3))
        weg.anfangen(.zeichnen)
        let modell = weg.zuordnen(.zusammen)
        let paar = weg.einsetzen("3", "4")
        #expect(modell == .weiter && paar == .weiter)
        blatt.sachweg = weg
        var wahl = Hausblatt.Wegwahl()
        wahl.vorÄnderung(blatt, profil: .fuchs, seite: seite)
        blatt.auftrag = "Wie viele Murmeln sind in beiden Säcken?"
        #expect(wahl.übernahme(weg, auf: blatt, profil: .fuchs, seite: seite) == .vormerkungErsetzen)
        let ohneFrage = wahl.übernehmen(weg, nach: .direkt, auf: &blatt, profil: .fuchs, seite: seite)
        #expect(!ohneFrage && blatt.sachweg == nil && wahl.vorgemerkt)
        #expect(wahl.passend(blatt, profil: .fuchs, seite: seite) == nil)
        blatt.auftrag = text
        #expect(wahl.passend(blatt, profil: .fuchs, seite: seite) == weg)
        let zurück = wahl.übernehmen(weg, nach: .vormerkungErsetzen, auf: &blatt, profil: .fuchs, seite: seite)
        #expect(zurück && blatt.sachweg == weg && !wahl.vorgemerkt)
    }

    @Test func beispielErsetztErstNachBestaetigungNurDenRechenweg() throws {
        let seite = UUID()
        var blatt = Hausblatt(kanton: .bern, klasse: 3)
        blatt.auftrag = "Wie viele bleiben?"
        var eigener = try #require(Sachweg(klasse: 3))
        eigener.anfangen(.suchen)
        blatt.sachweg = eigener
        var beispiel = try #require(Sachweg(klasse: 3, aufgabe: "k3-1a"))
        beispiel.anfangen(.zeichnen)
        var wahl = Hausblatt.Wegwahl()
        #expect(wahl.übernahme(eigener, auf: blatt, profil: .hase, seite: seite) == .direkt)
        #expect(wahl.übernahme(beispiel, auf: blatt, profil: .hase, seite: seite) == .entwurfErsetzen)
        wahl.vorÄnderung(blatt, profil: .hase, seite: seite)
        blatt.auftrag = ""
        #expect(blatt.hinweis == .leer)
        #expect(wahl.übernahme(eigener, auf: blatt, profil: .hase, seite: seite) == .gesperrt)
        #expect(wahl.übernahme(beispiel, auf: blatt, profil: .hase, seite: seite) == .vormerkungErsetzen)
        blatt.weg = "Ich lege zwei Reihen."
        blatt.fassung = "Ich zähle beide Reihen."
        blatt.skizze = Data([1, 2, 3])
        var erwartet = blatt
        erwartet.sachweg = beispiel
        let ersetzt = wahl.übernehmen(beispiel, nach: .vormerkungErsetzen, auf: &blatt, profil: .hase, seite: seite)
        #expect(ersetzt && !wahl.vorgemerkt && blatt == erwartet)
    }

    @Test func alteBestaetigungGiltNichtNachSchutzProfilOderBlattwechsel() throws {
        let seite = UUID()
        var blatt = Hausblatt(kanton: .bern, klasse: 3)
        blatt.auftrag = "Wie viele Äpfel sind es?"
        var weg = try #require(Sachweg(klasse: 3))
        weg.anfangen(.suchen)
        blatt.sachweg = weg
        var wahl = Hausblatt.Wegwahl()
        wahl.vorÄnderung(blatt, profil: .fuchs, seite: seite)
        blatt.auftrag = "Wie viele Birnen sind es?"
        let art = wahl.übernahme(weg, auf: blatt, profil: .fuchs, seite: seite)
        #expect(art == .vormerkungErsetzen)
        for (profil, id) in [(Bildprofil.hase, seite), (.fuchs, UUID())] {
            #expect(wahl.übernahme(weg, auf: blatt, profil: profil, seite: id) == .gesperrt)
            let ersetzt = wahl.übernehmen(weg, nach: art, auf: &blatt, profil: profil, seite: id)
            #expect(!ersetzt && blatt.sachweg == nil)
        }
        for text in ["Meine Adresse", "Ich habe Angst."] {
            var privat = blatt
            privat.fassung = text
            #expect(wahl.übernahme(weg, auf: privat, profil: .fuchs, seite: seite) == .gesperrt)
            let ersetzt = wahl.übernehmen(weg, nach: art, auf: &privat, profil: .fuchs, seite: seite)
            #expect(!ersetzt && privat.sachweg == nil && privat.fassung == text)
        }
        wahl.verwerfen()
        let veraltet = wahl.übernehmen(weg, nach: art, auf: &blatt, profil: .fuchs, seite: seite)
        #expect(!veraltet && blatt.sachweg == nil)
    }
}
