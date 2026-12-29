import Foundation
import Testing
import TaskEngine

struct PulswerkstattTests {
    // Eigene Sollpositionen ab Feld null, jeweils Einsätze, Betonungen
    // und Zahl der Rasterfelder pro Puls. Keine Ableitung aus dem Renderer.
    private let vorlagen: [(zeiten: [Int], stark: [Int], teilung: Int)] = [
        ([0, 1, 2, 3], [0, 2], 1), ([0, 1, 2, 3], [0, 3], 1),
        ([0, 1, 3, 4, 5, 7], [0, 4], 1), ([0, 2, 3, 4, 6, 7], [0, 4], 1),
        ([0, 1, 2, 3, 4, 5], [0, 3], 1), ([0, 1, 2, 3, 4, 5], [0, 2, 4], 1),
        ([0, 2, 3, 4, 6, 7], [0, 4], 2), ([0, 1, 2, 4, 6, 7], [0, 4], 2),
        ([0, 3, 4, 5, 6, 7], [0, 4], 4), ([0, 1, 2, 3, 4, 7], [0, 4], 4),
        ([0, 1, 2, 3, 6, 7, 8], [0, 3, 6], 3), ([0, 3, 4, 5, 6, 7, 8], [0, 3, 6], 3)
    ]

    private func reihe(_ klasse: Int = 1) throws -> Pulswerkstatt {
        try #require(Pulswerkstatt(klasse: klasse))
    }

    @Test func jedesMusterInDreiVerschiedenenTempi() throws {
        #expect(Pulswerkstatt(klasse: 0) == nil)
        #expect(Pulswerkstatt(klasse: 7) == nil)
        #expect(Pulswerkstatt.angebote.map(\.klasse) == [1, 2, 3, 4, 5, 6])
        #expect(Pulswerkstatt.angebote.map(\.code) == [
            "MU.6.A.1.1c", "MU.6.A.1.1d", "MU.6.A.1.1e", "MU.6.A.1.1f", "MU.6.B.1.g", "MU.6.A.1.1g"
        ])
        for tempo in [60, 80, 100] {
            for k in 1...6 {
                var r = try reihe(k)
                for n in 0...1 {
                    let soll = vorlagen[2 * (k - 1) + n]
                    #expect(r.muster.teilung == soll.teilung)
                    #expect(r.muster.einsätze == soll.zeiten)
                    #expect(r.nummer == n)
                    for i in soll.zeiten {
                        let zeit = 5 + Double(i) * 60 / Double(tempo * soll.teilung)
                        r.tippen(soll.stark.contains(i) ? .stark : .leicht, sekunden: zeit)
                    }
                    r.prüfen()
                    let wert = try #require(r.letzter)
                    #expect(wert.herkunft == .tasten)
                    #expect(wert.abstände == .yes && wert.betonungen == .yes)
                    #expect(wert.eigeneAusführung == .unknown && wert.pulsProMinute == tempo)
                    let art: Pulswerkstatt.Tempovergleich = tempo == 80 ? .wieBeispiel : (tempo < 80 ? .langsamer : .schneller)
                    #expect(wert.tempo == art)
                    r.weiter()
                }
            }
        }
    }

    @Test func akzentUndZeitSindGetrennt() throws {
        var r = try reihe()
        for (i, z) in r.muster.felder.enumerated() {
            r.tippen(i == 1 ? .stark : z, sekunden: Double(i))
        }
        r.prüfen()
        let erster = try #require(r.erster)
        #expect(erster.abstände == .yes && erster.betonungen == .no)
        #expect(erster.hinweis.contains("Einsatz 2"))
        #expect(erster.tempo == .langsamer)
        r.vonVorn()
        for (z, t) in zip(r.muster.felder, [0, 0.75, 1.96, 2.25]) { r.tippen(z, sekunden: t) }
        r.prüfen()
        let zweiter = try #require(r.letzter)
        #expect(zweiter.abstände == .no && zweiter.betonungen == .yes)
        #expect(zweiter.hinweis.contains("Einsatz 3") && zweiter.nachVergleich)
        #expect(zweiter.tempo == .offen && zweiter.pulsProMinute == nil)
        #expect(r.erster == erster)
        r.vonVorn()
        r.wählen(.ruhig)
        for (z, t) in zip(r.muster.felder, [3.2, 4.17, 5.24, 6.22]) { r.tippen(z, sekunden: t) }
        r.prüfen()
        #expect(r.letzter?.abstände == .yes && r.letzter?.tempo == .wieBeispiel)
        #expect(r.letzter?.zieltempo == .ruhig)
    }

    @Test func kleineFehlerVerschiebenDenGrundpuls() throws {
        let r = try reihe(6)
        let tasten: [Pulswerkstatt.Zeichen] = [.stark, .leicht, .leicht, .stark, .stark, .leicht, .leicht]
        let spät = [0.0, 1.0/3, 2.0/3, 1, 5.0/3, 11.0/6, 2]
        let früh = [0.0, 1.0/6, 1.0/3, 0.5, 4.0/3, 5.0/3, 2]
        for zeit in [spät, früh] {
            let ergebnis = r.fremdvergleich(tasten, zeiten: zeit)
            #expect(ergebnis.abstände == .no && ergebnis.betonungen == .yes)
            #expect(ergebnis.text.contains("Die Reihenfolge von Stark und Leicht passt."))
            #expect(!ergebnis.text.contains("Die Betonungen passen."))
            #expect(ergebnis.hinweis.contains("vom Anfang"))
        }
        let klein = r.fremdvergleich(tasten, zeiten: [0, 0.27, 0.53, 0.81, 1.54, 1.76, 2])
        #expect(klein.abstände == .yes && klein.betonungen == .yes)
    }

    @Test func fremdePerfekteSpurErlaubtKeineEigenaussage() throws {
        var r = try reihe()
        r.helfen()
        let antwort = r.fremdvergleich([.stark, .leicht, .stark, .leicht], zeiten: [0, 0.75, 1.50, 2.25])
        #expect(antwort.herkunft == .fremdeSpur && antwort.hilfen == 0)
        #expect(antwort.abstände == .yes && antwort.betonungen == .yes && antwort.tempo == .wieBeispiel)
        #expect(antwort.eigeneAusführung == .unknown && antwort.text.contains("Fremde Vorlage"))
        #expect(r.erster == nil && r.letzter == nil && r.zeichen.isEmpty)
        let keineWerte = r.fremdvergleich([], zeiten: [])
        #expect(keineWerte.abstände == .unknown && keineWerte.betonungen == .unknown)
        #expect(keineWerte.tempo == .offen && keineWerte.eigeneAusführung == .unknown)
        for zeiten in [[0, 1, 2], [0, 1, 1, 2], [0, 0.5, 0.4, 0.8], [0, .nan, 2, 3], [0, 1, 2, .infinity]] {
            let wert = r.fremdvergleich(r.muster.felder, zeiten: zeiten)
            #expect(wert.tempo == .offen && wert.abstände == .unknown && wert.betonungen == .unknown)
        }
    }

    @Test func unklareZeitenUndUnterbrechungen() throws {
        var r = try reihe()
        r.tippen(.still, sekunden: 0)
        #expect(r.zeichen.isEmpty)
        for ungültig in [Double.nan, .infinity, 0.0, -1.0] {
            r.tippen(.stark, sekunden: 0)
            r.tippen(.leicht, sekunden: ungültig)
            #expect(r.unterbrochen && r.zeichen.isEmpty)
        }
        r.tippen(.stark, sekunden: 1)
        r.prüfen()
        r.weiter()
        r.helfen()
        #expect(r.läuft && !r.unterbrochen && r.erster == nil && r.nummer == 0 && r.hilfen == 0)
        r.unterbrechen()
        #expect(!r.läuft && r.unterbrochen && r.zeichen.isEmpty)
        r.tippen(.stark, sekunden: 20)
        r.wählen(.rasch)
        #expect(r.zeichen.isEmpty)
        for (z, t) in zip(r.muster.felder, [0.0, 0.03, 1, 1.5]) { r.tippen(z, sekunden: t) }
        r.prüfen()
        #expect(r.letzter?.abstände == .unknown && r.letzter?.tempo == .offen)
        #expect(r.letzter?.betonungen == .yes && r.letzter?.eigeneAusführung == .unknown)
        r.vonVorn()
        for (z, t) in zip(r.muster.felder, [0.0, 2.0, 4.0, 6.0]) { r.tippen(z, sekunden: t) }
        r.prüfen()
        #expect(r.letzter?.abstände == .unknown && r.letzter?.tempo == .offen)
    }

    @Test func legenOhneZeitUndHilfeVorUndNachDemVergleich() throws {
        var r = try reihe(2)
        r.wechseln(.legen)
        for _ in 0..<8 { r.legen(.still) }
        #expect(r.legespur == nil)
        r.prüfen()
        let alt = try #require(r.erster)
        #expect(alt.abstände == .no && alt.betonungen == .unknown && !alt.nachVergleich)
        r.zurück()
        #expect(r.letzter == nil && r.erster == alt)
        r.vonVorn()
        var hinweise = Set<String>()
        for _ in 0..<4 { r.helfen(); hinweise.insert(r.hinweis) }
        #expect(hinweise.count == 3 && r.hilfen == 3)
        for z in r.muster.felder { r.legen(z) }
        r.wählen(.ruhig)
        r.tippen(.leicht, sekunden: 20)
        r.legen(.leicht)
        #expect(r.vollständig && r.zeichen.count == 8)
        #expect(r.legespur == r.muster.klang(.ruhig))
        r.prüfen()
        let wert = try #require(r.letzter)
        #expect(wert.text.contains("Die Abstände passen. Die Betonungen passen."))
        #expect(wert.herkunft == .plan && wert.eigeneAusführung == .unknown)
        #expect(wert.hilfen == 3 && wert.nachVergleich && alt.hilfen == 0)
        #expect(wert.tempo == .offen && wert.pulsProMinute == nil)
        r.weiter()
        #expect(r.nummer == 1 && r.vorher == alt && r.hilfen == 0 && r.zeichen.isEmpty)
        #expect(r.tempo == .ruhig && r.weg == .legen)
        #expect(r.erster == nil && r.letzter == nil && r.hinweis.isEmpty)
        for z in [Pulswerkstatt.Zeichen.stark, .leicht, .still, .leicht, .stark, .leicht, .still, .leicht] {
            r.legen(z)
        }
        r.prüfen()
        #expect(r.erster?.abstände == .no && r.erster?.betonungen == .yes)
        #expect(r.erster?.hinweis.contains("Feld 2") == true)
        r.helfen()
        #expect(r.erster?.hilfen == 0)
        r.weiter()
        #expect(r.nummer == 1 && r.letzter == r.erster)
    }

    @Test func jedeTonspurZeigtDieAngekuendigtenEinsaetzeUndStaerken() throws {
        var anzahl = 0
        for k in 1...6 {
            var r = try reihe(k)
            r.wechseln(.legen)
            for n in 0...1 {
                let soll = vorlagen[2 * (k - 1) + n]
                for tempo in Pulswerkstatt.Tempo.allCases {
                    let wav = r.muster.klang(tempo)
                    let feld = 16_000.0 * 60 / Double(tempo.rawValue * soll.teilung)
                    let länge = Int((Double(r.muster.felder.count) * feld).rounded()) + 1
                    try #require(wav.count == 44 + länge * 2)
                    #expect(String(decoding: wav.prefix(4), as: UTF8.self) == "RIFF")
                    #expect(String(decoding: wav[8..<16], as: UTF8.self) == "WAVEfmt ")
                    #expect(String(decoding: wav[36..<40], as: UTF8.self) == "data")
                    #expect(Array(wav[22...27]) == [1, 0, 128, 62, 0, 0])
                    #expect(Array(wav[34...35]) == [16, 0])
                    for i in r.muster.felder.indices {
                        let anfang = Int((Double(i) * feld).rounded())
                        let ende = Int((Double(i + 1) * feld).rounded())
                        var spitze = 0
                        for sample in anfang..<ende {
                            let p = sample * 2 + 44
                            let bits = UInt16(wav[p]) | UInt16(wav[p + 1]) << 8
                            spitze = max(spitze, abs(Int(Int16(bitPattern: bits))))
                        }
                        if soll.stark.contains(i) { #expect((9_000...16_000).contains(spitze)) }
                        else if soll.zeiten.contains(i) { #expect((3_000...6_000).contains(spitze)) }
                        else { #expect(spitze == 0) }
                    }
                    anzahl += 1
                }
                for z in r.muster.felder { r.legen(z) }
                r.prüfen()
                #expect(r.letzter?.abstände == .yes && r.letzter?.betonungen == .yes)
                r.weiter()
            }
        }
        #expect(anzahl == 36)
    }

    @Test func hilfeNachDemLetztenEinsatzIstKeineEingabehilfe() throws {
        for weg in [Pulswerkstatt.Weg.tippen, .legen] {
            var r = try #require(Pulswerkstatt(klasse: 1))
            r.wechseln(weg)
            for (i, z) in r.muster.felder.enumerated() {
                if weg == .legen { r.legen(z) } else { r.tippen(z, sekunden: Double(i) * 0.75) }
            }
            r.helfen()
            r.prüfen()
            let erster = try #require(r.erster)
            #expect(erster.hilfen == 0 && erster.hilfenDanach == 1)
            #expect(erster.text.contains("Nach der letzten Eingabe"))
            if weg == .legen {
                r.zurück()
                r.legen(.leicht)
                r.prüfen()
                #expect(r.letzter?.hilfen == 1 && r.letzter?.hilfenDanach == 0)
                #expect(r.erster == erster)
            }
        }
    }

    @Test func tempogrenzenBleibenAuchMitZeitversatzGeschlossen() throws {
        let r = try #require(Pulswerkstatt(klasse: 1))
        for start in [0.0, 15.0] {
            func spur(_ bpm: Double) -> Pulswerkstatt.Vergleich {
                let zeiten = (0..<4).map { start + Double($0) * 60.0 / bpm }
                return r.fremdvergleich([.stark, .leicht, .stark, .leicht], zeiten: zeiten)
            }
            #expect(spur(73.6).tempo == .wieBeispiel)
            #expect(spur(86.4).tempo == .wieBeispiel)
            #expect(spur(73.5999).tempo == .langsamer)
            #expect(spur(86.4001).tempo == .schneller)
            #expect(spur(40).pulsProMinute == 40)
            #expect(spur(150).pulsProMinute == 150)
            #expect(spur(39.9999).pulsProMinute == nil)
            #expect(spur(150.0001).pulsProMinute == nil)
        }
    }
}
