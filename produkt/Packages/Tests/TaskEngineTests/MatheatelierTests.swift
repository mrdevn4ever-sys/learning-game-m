import TaskEngine
import Testing

struct MatheatelierTests {
    @Test func alleSerienMitUnabhaengigVorgegebenenWerten() throws {
        // Je Zeile die sechs Musterwerte der beschriebenen Situationen.
        let erwartung = [
            ["2 2 2 5 5 5", "8 9 10 11 12 13", "2 3 4 5 6 7"],
            ["28 37 46 55 64 73", "10 9 8 7 6 5", "5 7 9 11 13 15"],
            ["3,65 3,40 3,15 2,90 2,65 2,40", "6 12 20 12 21 32", "12 13 14 12 13 14"],
            ["08:05 09:09 10:13 11:17 12:21 13:25", "4 9 16 10 18 28", "1250 1100 950 800 650 500"],
            ["12 16 20 18 22 26", "1,70 1,87 2,04 2,21 2,38 2,55", "6 7 8 9 10 11"],
            ["100 300 600 250 600 1050", "8 9 10 11 12 13", "10 20 30 40 50 60"]
        ]
        var ids = Set<String>()
        var fragen = Set<String>()
        for klasse in 1...6 {
            let serien = Matheatelier.serien(klasse)
            try #require(serien.count == 3)
            for (nr, serie) in serien.enumerated() {
                let werte = erwartung[klasse - 1][nr].split(separator: " ").map(String.init)
                #expect(serie.map(\.lösung) == werte)
                for fall in serie {
                    #expect(ids.insert(fall.id).inserted)
                    #expect(fragen.insert(fall.frage).inserted)
                    #expect(fall.abgleich(fall.lösung) == .passt)
                    #expect(fall.abgleich(" ") == .leer)
                    #expect(fall.abgleich("-1") == .format)
                    #expect(fall.abgleich("0") != .passt)
                    #expect(!fall.tipp.isEmpty && !fall.weg.isEmpty && !fall.vertiefung.isEmpty)
                }
            }
        }
        #expect(ids.count == 108)
        #expect(Matheatelier.serien(7).isEmpty)
        #expect(Matheatelier.serien(0).isEmpty)
    }

    @Test func uhrzeitUndFrankenVerlangenDasPassendeFormat() {
        let uhr = Matheatelier.Format.uhrzeit
        for eingabe in ["08:75", "8:5", "8:5:0", "24:00", "08,05", "8.5", "8: 05"] {
            #expect(uhr.lesen(eingabe) == nil)
        }
        #expect(uhr.lesen("8.05") == 485)
        #expect(uhr.lesen("08:05") == 485)
        #expect(uhr.lesen("23:59") == 1439)
        let geld = Matheatelier.Format.hundertstel("Franken")
        for eingabe in ["3 00", "3,005", "3.4.0", "-2,50", "4,", ",50", "3e1", "2:50"] {
            #expect(geld.lesen(eingabe) == nil)
        }
        #expect(geld.lesen(" 3,4 ") == 340)
        #expect(geld.lesen("3.40") == 340)
        #expect(geld.lesen("3") == 300)
        #expect(Matheatelier.Format.zahl("m").lesen("3.5") == nil)
        #expect(Matheatelier.Format.zahl("m").lesen(String(repeating: "5", count: 80)) == nil)
    }

    @Test func alleUhrzeitenUndHundertstelOhneRundung() {
        let uhr = Matheatelier.Format.uhrzeit
        let wert = Matheatelier.Format.hundertstel("m")
        for minute in 0..<1440 {
            #expect(uhr.lesen(uhr.zeigen(minute)) == minute)
            #expect(wert.lesen(wert.zeigen(minute)) == minute)
        }
    }

    @Test func jedeDenkfrageIstAnDenAusgangsfallGebunden() throws {
        var fragen = Set<String>()
        for klasse in 1...6 {
            let serien = Matheatelier.serien(klasse)
            try #require(serien.count == 3)
            for reihe in serien {
                try #require(reihe.count == 6)
                for fall in reihe {
                    let frage = fall.vertiefung
                    #expect(fragen.insert(frage).inserted)
                    #expect(frage.contains("?"))
                    #expect(frage != fall.frage && frage != fall.hilfe.weiter.frage)
                    #expect(frage != fall.hilfe.zwischen.frage)
                    #expect(!frage.contains("Optional("))
                    #expect(fall.weg.contains(fall.lösung))
                }
            }
        }
        #expect(fragen.count == 108)
    }

    @Test func stuehleBandUndStimmenUnterscheidenAenderungUndErhaltung() throws {
        for i in 0..<6 {
            let platz = Matheatelier.serien(1)[0][i]
            let sitze = try #require(Int(platz.hilfe.zwischen.lösung))
            let fehlen = try #require(Int(platz.lösung))
            let kinder = sitze + fehlen
            #expect(platz.vertiefung.contains("\(kinder) Kinder und \(sitze) Stühle"))
            #expect(platz.vertiefung.contains("ein Kind und ein Stuhl"))
            #expect(kinder + 1 - (sitze + 1) == fehlen)
            #expect(platz.hilfe.weiter.lösung == String(fehlen + 1))

            let band = Matheatelier.serien(2)[1][i]
            let länge = 10 - i
            #expect(band.vertiefung.contains("\(länge) cm lang und endet bei 15 cm"))
            #expect(band.hilfe.weiter.lösung == String(länge + 2))
            #expect(band.weg.contains("von \(3 + i) um \(länge) weiter und erreiche 13"))

            let wahl = Matheatelier.serien(3)[2][i]
            let rot = 2 + i, blau = 9 - i, gelb = i % 3 + 1
            #expect(wahl.vertiefung.contains("Rot hat \(rot) Stimmen, Blau \(blau), Gelb \(gelb)"))
            #expect(wahl.vertiefung.contains("wechselt von Blau zu Rot"))
            #expect(wahl.lösung == String((rot + 1) + (blau - 1) + gelb))
            #expect(wahl.hilfe.weiter.frage.contains("weitere Personen"))
            #expect(wahl.hilfe.weiter.lösung == String(rot + blau + gelb + 2))
        }
    }

    @Test func denkfragenZuFahrzeitRestmengeUndLaengendifferenz() throws {
        let reste = [0, 100, 100, 0, 250, 0]
        let unterschiede = [30, 13, -4, -21, -38, -55]
        for i in 0..<6 {
            let fahrt = Matheatelier.serien(4)[0][i]
            let ankunft = try #require(fahrt.format.lesen(fahrt.lösung))
            let dauer = 22 + 4 * i
            #expect(fahrt.vertiefung.contains("um \(fahrt.lösung) Uhr ankommen"))
            #expect(fahrt.vertiefung.contains("fünf Minuten länger"))
            #expect(fahrt.vertiefung.contains("\(dauer) Minuten"))
            #expect(ankunft - dauer - 5 == 458 + 60 * i)
            #expect(fahrt.hilfe.weiter.lösung == fahrt.format.zeigen(ankunft + 10))

            let ton = Matheatelier.serien(4)[2][i]
            let gewicht = 250 + 50 * i
            let weitere = try #require(Int(ton.hilfe.weiter.lösung))
            #expect(ton.vertiefung.contains("Pakete zu \(gewicht) g"))
            #expect(ton.vertiefung.contains("übrig"))
            #expect((weitere + 3) * gewicht - 2000 == reste[i])
            #expect((weitere + 2) * gewicht < 2000)

            let band = Matheatelier.serien(5)[1][i]
            let anfang = try #require(Int(band.hilfe.zwischen.lösung))
            let rest = 45 + i * 4
            #expect(band.vertiefung.contains("\(band.format.zeigen(anfang)) m langes Band"))
            #expect(band.vertiefung.contains("\(rest) cm langes Band"))
            #expect(band.vertiefung.contains("anfügen oder abschneiden"))
            #expect(200 - anfang - rest == unterschiede[i])
            #expect(band.hilfe.weiter.lösung == String((anfang + rest) * 10))
        }
    }

    @Test func flaecheMedianUndZufallBrauchenVerschiedeneBegruendungen() throws {
        for i in 0..<6 {
            let garten = Matheatelier.serien(5)[0][i]
            let länge = 4 + i, breite = 2 + i % 3
            #expect(garten.frage.contains("rechteckiger Garten"))
            #expect(garten.vertiefung.contains("von \(länge) m mal \(breite) m"))
            #expect(garten.vertiefung.contains("kürzer und einen Meter breiter"))
            #expect(garten.lösung == String(2 * ((länge - 1) + (breite + 1))))
            #expect(länge * breite < (länge - 1) * (breite + 1))

            let ordnung = Matheatelier.serien(6)[1][i]
            let alt = [9 + i, 40 + 4 * i, 5 + i, 8 + i, 7 + i]
            var neu = alt
            neu[1] = 6 + i
            #expect(ordnung.vertiefung.contains("\(alt[1]) durch \(neu[1])"))
            #expect(ordnung.lösung == String(alt.sorted()[2]))
            #expect(ordnung.hilfe.weiter.lösung == ordnung.lösung)
            #expect(neu.sorted()[2] == alt.sorted()[2] - 1)
            #expect(neu.reduce(0, +) < alt.reduce(0, +))

            let zufall = Matheatelier.serien(6)[2][i]
            let anzahl = i == 0 ? "Eine Kugel ist gestreift" : "\(i + 1) Kugeln sind gestreift"
            #expect(zufall.frage.contains(anzahl) && zufall.vertiefung.contains(anzahl))
            #expect(zufall.vertiefung.contains("jedes Mal zurück"))
            #expect(zufall.weg.contains("\(90 - i * 10) Prozent"))
            #expect(zufall.hilfe.weiter.lösung == String((i + 1) * 5))
        }
    }
}

extension MatheatelierTests {
    @Test func nurGartenaufgabenHabenZweiUnabhaengigeBauproben() throws {
        let rand = [12, 16, 20, 18, 22, 26]
        let platten = [6, 8, 12, 16, 18, 24]
        for klasse in 1...6 {
            for (thema, reihe) in Matheatelier.serien(klasse).enumerated() {
                for (i, frage) in reihe.enumerated() {
                    for umgekehrt in [false, true] {
                        let aufgabe = frage.bauprobe(platten: umgekehrt)
                        guard klasse == 5 && thema == 0 else {
                            #expect(aufgabe == nil)
                            continue
                        }
                        let fall = try #require(aufgabe)
                        let ziel = umgekehrt ? platten[i] : rand[i]
                        #expect(fall.ziel == ziel)
                        #expect(fall.auftrag.contains(String(ziel)))
                        #expect(fall.tipps.count == 3)
                        #expect(Set(fall.tipps).count == 3)
                        #expect(fall.tipps.last?.contains(umgekehrt ? "20 Platten" : "14 Metern") == true)
                        #expect(fall.rückmeldung == nil)
                        #expect(fall.begründung == nil)
                    }
                }
            }
        }
    }

    @Test func beideRichtungenAkzeptierenAlleEinstellbarenGegenbeispiele() throws {
        for frage in Matheatelier.serien(5)[0] {
            for umgekehrt in [false, true] {
                var probe = try #require(frage.bauprobe(platten: umgekehrt))
                var gefunden = 0
                var fehler = 0
                for i in 0..<100 {
                    let x = i / 10 + 1, y = i % 10 + 1
                    probe.paar.a.setzen(x, y)
                    for j in 0..<100 {
                        let u = j / 10 + 1, v = j % 10 + 1
                        probe.paar.b.setzen(u, v)
                        probe.vergleichen()
                        let randA = x + y + x + y, randB = u + v + u + v
                        let soll = umgekehrt
                            ? (x * y == probe.ziel && u * v == probe.ziel && randA != randB)
                            : (randA == probe.ziel && randB == probe.ziel && x * y != u * v)
                        if probe.gegenbeispiel != soll || (probe.begründung != nil) != soll { fehler += 1 }
                        if soll { gefunden += 1 }
                    }
                }
                #expect(fehler == 0)
                #expect(gefunden > 0)
            }
        }
    }

    @Test func pruefungUnterscheidetDrehungFalschesMassUndNeuenEntwurf() throws {
        let fall = Matheatelier.serien(5)[0][0]
        var zaun = try #require(fall.bauprobe(platten: false))
        var platz = try #require(fall.bauprobe(platten: true))
        zaun.paar.a.setzen(4, 2)
        zaun.vergleichen()
        #expect(zaun.rückmeldung?.contains("Ändere B.") == true)
        zaun.paar.b.setzen(2, 4)
        #expect(zaun.rückmeldung == nil)
        zaun.vergleichen()
        #expect(zaun.rückmeldung?.contains("vertauscht") == true)
        #expect(zaun.begründung == nil)
        zaun.paar.b.setzen(3, 3)
        #expect(!zaun.gegenbeispiel)
        zaun.vergleichen()
        #expect(zaun.begründung?.contains("von 8 auf 9 Quadratmeter") == true)
        let geändert = zaun.paar.b.setzen(0, 11)
        #expect(!geändert)
        #expect(zaun.gegenbeispiel)
        platz.paar.a.setzen(2, 3)
        platz.paar.b.setzen(1, 6)
        #expect(platz.rückmeldung == nil)
        platz.vergleichen()
        #expect(platz.begründung?.contains("10 und 14 Meter") == true)
        #expect(zaun.gegenbeispiel)
        platz.paar.a.setzen(1, 6)
        #expect(platz.begründung == nil)
        platz.vergleichen()
        #expect(platz.rückmeldung?.contains("Formen sind gleich") == true)
    }
}
