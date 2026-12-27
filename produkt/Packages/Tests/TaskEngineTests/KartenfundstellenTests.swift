import Foundation
import Testing
import TaskEngine

/// Offene Gegenprobe zu den 25 Fällen auf den Seiten 18 und 19.
/// Die Wortlösungen stammen aus den beschriebenen Aufgaben. Sie
/// bleiben bei vertauschter Reihenfolge der angebotenen Tasten gültig.
/// Ein Wortfund prüft die Verfügbarkeit, kein Verständnis eines Kindes.
struct KartenfundstellenTests {
    private struct Fundstelle {
        let id: String
        let vorwissen: [String]
        let antwort: String
        let mitmachen: [[String]]
        let selbst: [[String]]

        init(_ id: String, _ vorwissen: [String], _ antwort: String,
             _ mitmachen: [[String]], _ selbst: [[String]]) {
            self.id = id
            self.vorwissen = vorwissen
            self.antwort = antwort
            self.mitmachen = mitmachen
            self.selbst = selbst
        }
    }

    private var fälle: [Fundstelle] { [
        Fundstelle("nmg-4-vergleich-v2", ["Faktor", "Wassermenge"],
                   "Ich nehme wieder gleiche Bedingungen und ändere nur die Wassergabe.",
                   [["Anders", "Gleich"]],
                   [["Beides gleich halten", "Gleicher Zuwachs im Test"]]),
        Fundstelle("informatik-1-muster-v2", ["Muster", "Mond, Sonne, Mond, Sonne"],
                   "Die dritte Form wird ein Kreis.",
                   [["Herz", "Blatt", "Herz", "Blatt"]],
                   [["Kreis", "Stern", "Kreis", "Stern"], ["Stern", "Kreis", "Stern", "Kreis"]]),
        Fundstelle("informatik-3-quelle-v2", ["Absender", "Absicht", "Quelle", "Öffnungsplan"],
                   "Mit dem heutigen Fahrplan für Linie 3 und die passende Haltestelle",
                   [["Laden", "Zum Kauf anregen", "Heutige Preisliste"]],
                   [["Reederei", "Fahrplan von heute"]]),
        Fundstelle("informatik-4-pixel-v2", ["Ziffer", "von links", "011"],
                   "Das zweite Feld wird gefüllt.",
                   [["Gefüllt", "Leer", "Gefüllt"]],
                   [["Leer", "Leer", "Gefüllt", "Gefüllt"]]),
        Fundstelle("musik-1-paar-v2", ["Pause", "dritten Schritt"],
                   "Beim zweiten Schritt",
                   [["Ton", "Ton", "Still", "Ton"]],
                   [["Still", "Ton", "Ton", "Ton"], ["Ton", "Still", "Ton", "Ton"], ["Ton", "Ton", "Ton", "Still"]]),
        Fundstelle("musik-5-begriffe-v2", ["stärkere", "Abstand", "enger"],
                   "Gleich weit entfernte Punkte werden grösser.",
                   [["Leise", "Mittel", "Kräftig", "Sehr kräftig"]],
                   [["Kleiner", "Kürzer"]]),
        Fundstelle("musik-6-tempozahl-v2", ["Puls", "Rhythmus", "vier Schläge"],
                   "Der erste Ton zählt weiter zwei Schläge und die beiden anderen je einen.",
                   [["Ein Puls", "Ein Puls", "Zwei Pulse"]],
                   [["Ein Puls", "Ein Puls", "Zwei Pulse"], ["Ein Puls", "Zwei Pulse", "Ein Puls"], ["Zwei Pulse", "Ein Puls", "Ein Puls"]]),
        Fundstelle("musik-6-aufnahme-v2", ["Unterbrechungen", "früh endender"],
                   "In B entstand nach dem dritten Ton eine hörbare Trennung.",
                   [["3,8 Sekunden", "4,2 Sekunden"]],
                   [["Ton 2", "Ton 3"]]),
        Fundstelle("gestalten-2-bildteil-v2", ["Blick", "Verschiebst", "verdeckt", "Morgen", "Abend"],
                   "Es sieht aus, als würde die Sonne aufgehen oder untergehen.",
                   [["Links", "Rechts"]],
                   [["Hoch", "Tief"], ["Tief", "Hoch"]]),
        Fundstelle("gestalten-6-perspektive-v2", ["grösser", "überdecken", "Kante"],
                   "Ich zeichne das rote grösser und lasse es einen Teil des blauen verdecken.",
                   [["Kreis", "Kreis"]],
                   [["Quadrat", "Quadrat"]]),
        Fundstelle("gestalten-6-beleg-v2", ["Ausgangspunkt", "Veränderung", "Wirkung"],
                   "Ich vergleiche aus gleicher Entfernung, wo sich die Buchstaben deutlicher abheben.",
                   [["Heller Mond auf hellem Grund", "Kontur zeichnen", "Vergleichen"]],
                   [["Linien entfernen", "Pfeil verbreitern"], ["Pfeil verbreitern", "Linien entfernen"]]),
        Fundstelle("technik-3-messen-v2", ["Schlaufe", "übereinander", "steif", "dehnbar", "Loslassen", "alte Länge", "elastisch"],
                   "Band A",
                   [["A", "Gleich weit überlappen"]],
                   [["Elastisches Band", "Alte Länge erreicht"]]),
        Fundstelle("technik-3-modell-v2", ["Falte", "Querschnitt", "dieselbe kleine Last"],
                   "Ich nehme gleiches Papier, denselben Abstand und lege den gleichen Knopf jeweils in die Mitte.",
                   [["Verschieden", "Gleich"]],
                   [["Verschieden", "Jeweils in der Mitte", "Durchbiegung"]]),
        Fundstelle("technik-5-muster-v2", ["Musterrichtung", "freie", "Rest"],
                   "Die vier Quadrate als Block oben links, alle Pfeile nach oben",
                   [["Block oben links", "Vier Ecken", "Nach oben"], ["Vier Ecken", "Block oben links", "Nach oben"]],
                   [["Alle drei", "Links", "Aufwärts"]]),
        Fundstelle("technik-5-massstab-v2", ["Verbindung", "Belastbarkeit", "Lasche"],
                   "Ob sich B ohne Beschädigung lösen und wieder zusammenstecken lässt",
                   [["Stecklasche", "Fuss wechseln"]],
                   [["Zahl der Laschen", "Gleich"]]),
        Fundstelle("technik-6-verbrauch-v2", ["Überlappung", "30 cm"],
                   "Zweimal 22 cm, weil der doppelte Abschnitt nur einmal zur Länge zählt",
                   [["28 cm", "Einmal"]],
                   [["Zwei", "50 cm"]]),
        Fundstelle("sport-1-richtung-v2", ["freier Weg", "Kegel"],
                   "Erst rechts, dann links",
                   [["Rechts", "Links"]],
                   [["Links", "Links"], ["Rechts", "Rechts"]]),
        Fundstelle("sport-1-punkte-v2", ["Regel", "Linie"],
                   "Der Ball auf der Linie",
                   [["Zählt nicht", "Zählt"]],
                   [["Zählt", "Zählt nicht"]]),
        Fundstelle("sport-2-wechsel-v2", ["Rolle", "Zeichen", "tauschen"],
                   "Erst Mia, dann Jan",
                   [["Adi", "Sam"]],
                   [["Sam", "Adi"]]),
        Fundstelle("sport-3-staffel-v2", ["Übergabe", "Richtung", "Zeichen"],
                   "Wir laufen im Streifen in dieselbe Richtung und wechseln auf «Jetzt».",
                   [["Im Feld", "Beide nach rechts"]],
                   [["Hinter der Kurve", "Jetzt"]]),
        Fundstelle("sport-3-bogen-v2", ["zwei Merkmale", "Blickrichtung", "Weg"],
                   "Turm vorne, Brunnen links. Ich gehe über den Brunnen zum Turm.",
                   [["Rechts", "Geradeaus"]],
                   [["Zur Bank", "Zum Baum"]]),
        Fundstelle("sport-4-beobachtung-v2", ["Richtung", "Höhe", "Reihenfolge"],
                   "Die Figur bewegt sich am Schluss tiefer in derselben Richtung.",
                   [["Rechts", "Links"]],
                   [["Gleich", "Geändert"]]),
        Fundstelle("sport-5-rhythmus-v2", ["Akzent", "Bewegungsplan", "Feld zwei"],
                   "Klein, klein, gross, klein",
                   [["Klein", "Klein", "Gross", "Klein"]],
                   [["Klein", "Gross", "Klein", "Gross"]]),
        Fundstelle("sport-6-teilung-v2", ["Deckung", "Weg", "Ziel"],
                   "Die Deckung wechselt von Zone 2 nach Zone 4.",
                   [["Zone 1", "Zone 3"], ["Zone 3", "Zone 1"]],
                   [["Zone 1", "Zone 4"], ["Zone 3", "Zone 1"]]),
        Fundstelle("sport-6-plan-v2", ["Deckung", "Sperre", "Drehung"],
                   "Erst drehen und nach hinten passen, dann direkt nach vorne passen",
                   [["Drehen und zurückspielen", "Direkt nach vorne"]],
                   [["Abwarten", "Seitlich abspielen"]])
    ] }

    @Test func grundlagenVorDemAufdeckenUndWortloesungenImSpiel() throws {
        let schlüssel = fälle.map(\.id)
        let aktiv = ReiseKarten.aktuell.filter { $0.id.hasSuffix("-v2") }
        try #require(schlüssel.count == 25 && Set(schlüssel).count == 25)
        #expect(Set(schlüssel) == Set(aktiv.map(\.id)))
        for ort in Reisekanton.allCases {
            for eintrag in fälle {
                let id = eintrag.id
                let original = try #require(aktiv.first { $0.id == id })
                let seiten = Lernmaterial.fachthemen(fach: original.fach, stufe: original.stufe, kanton: ort)
                let seite = try #require(seiten.first { $0.id == id })
                let anfang = Lernseite().lesestoff(seite).joined(separator: " ")
                for wort in eintrag.vorwissen {
                    #expect(anfang.contains(wort), "\(ort) · \(id) · Einführung vor dem ersten Versuch")
                }
                #expect(!anfang.contains(eintrag.antwort), "\(id) · verratene Auswahl")

                var heft = Lernreise()
                heft.anwenden(.profil(ort, original.stufe))
                try #require(heft.anwenden(.fachrunde(original.fach)) == true)
                for _ in 0..<3 {
                    guard let karte = heft.runde?.karte, karte.id != id else { break }
                    heft.anwenden(.wählen(0))
                    heft.anwenden(.prüfen)
                    heft.anwenden(.weiter)
                }
                let karte = try #require(heft.runde?.karte)
                try #require(karte.id == id)
                try #require(karte.antworten.contains(eintrag.antwort), "\(id) · \(eintrag.antwort)")
                for (index, antwort) in karte.antworten.enumerated() {
                    var probe = heft
                    try #require(probe.anwenden(.wählen(index)) == true)
                    #expect(probe.runde?.abgabe == nil)
                    try #require(probe.anwenden(.prüfen) == true)
                    #expect(probe.runde?.abgabe?.passt == (antwort == eintrag.antwort), "\(id) · \(antwort)")
                }
            }
        }
    }

    /// Alle Tasten einschliesslich des Auslassens beliebiger Felder.
    private func belegungen(_ versuch: Fachversuch) -> [[Int: Int]] {
        var pläne = [[Int: Int]()]
        for (i, feld) in versuch.felder.enumerated() {
            let bisher = pläne
            for plan in bisher {
                for option in feld.auswahl.indices {
                    var neu = plan
                    neu[i] = option
                    pläne.append(neu)
                }
            }
        }
        return pläne
    }

    @Test func allePlaeneUndJeweilsDasErsteZuAenderndeFeld() throws {
        var richtig = 0
        var ändern = 0
        var offen = 0
        for eintrag in fälle {
            for (teil, soll) in [(Lernseite.Teil.mitmachen, eintrag.mitmachen), (.selbst, eintrag.selbst)] {
                let v = try #require(Fachversuch.für(eintrag.id, teil: teil))
                var gefunden = Set<[String]>()
                for plan in belegungen(v) {
                    let ausgabe = v.prüfen(plan)
                    if plan.count < v.felder.count {
                        #expect(ausgabe == .offen, "\(eintrag.id) · \(teil) · \(plan)")
                        offen += 1
                        continue
                    }
                    var worte = [String]()
                    for i in v.felder.indices {
                        let platz = try #require(plan[i])
                        worte.append(v.felder[i].auswahl[platz])
                    }
                    let kontext = "\(eintrag.id) · \(teil) · \(worte)"
                    if soll.contains(worte) {
                        guard case .passend(let erklärung) = ausgabe else {
                            Issue.record("Zulässiger Plan verworfen · \(kontext)")
                            continue
                        }
                        #expect(!erklärung.isEmpty)
                        gefunden.insert(worte)
                        richtig += 1
                    } else {
                        // Längste Übereinstimmung mit irgendeiner gültigen Antwort.
                        let längen = soll.map { weg in
                            zip(weg, worte).prefix(while: { $0.0 == $0.1 }).count
                        }
                        let stelle = try #require(längen.max())
                        #expect(ausgabe == .überdenken(stelle), "\(kontext)")
                        ändern += 1
                    }
                }
                #expect(gefunden == Set(soll), "\(eintrag.id) · \(teil)")
            }
        }
        #expect(richtig == 61)
        #expect(ändern == 542)
        #expect(offen == 1_174)
    }

    /// Zeit in Millisekunden ab dem ersten hörbaren Ton, unabhängig
    /// vom stummen Vorlauf. Liest ausschliesslich das gerenderte Signal.
    private struct Klang {
        let werte: [Int]
        let anfang: Int
        let spur: String

        init(_ id: String, mindestens ms: Int) throws {
            let beispiel = try #require(Musikbeispiel.beispiel(id: id))
            let wav = beispiel.wav
            try #require(wav.count >= 44 && wav.count.isMultiple(of: 2))
            // PCM, Mono, 16 kHz, 16 Bits je Abtastwert.
            let format = Array(wav[20..<28])
            try #require(format == [1, 0, 1, 0, 128, 62, 0, 0])
            try #require(wav[34] == 16 && wav[35] == 0)
            let signal: [Int] = wav.withUnsafeBytes { p in
                stride(from: 44, to: p.count, by: 2).map { i in
                    let sample = p.loadUnaligned(fromByteOffset: i, as: Int16.self)
                    return Int(Int16(littleEndian: sample))
                }
            }
            let start = try #require(signal.firstIndex { abs($0) > 8 })
            try #require(signal.count >= start + ms * 16)
            werte = signal
            anfang = start
            spur = beispiel.spur
        }

        func pegel(_ start: Int, _ länge: Int = 60) -> Int {
            let i = anfang + 16 * start
            return werte[i..<(i + 16 * länge)].reduce(0) { max($0, abs($1)) }
        }

        // Bei den monophonen Flötentönen entspricht jeder aufwärts
        // gerichtete Nulldurchgang einer Schwingung des Grundtons.
        func tonhöhe(_ start: Int) -> Int {
            let i = anfang + 16 * start
            var anzahl = 0
            for j in i..<(i + 1600) where werte[j] <= 0 && werte[j + 1] > 0 {
                anzahl += 1
            }
            return anzahl * 10
        }
    }

    @Test func pausenUndAkzenteLiegenInDenBeschriebenenFeldern() throws {
        let pause = try Klang("musik-1-paar-v2", mindestens: 4_080)
        let hörbar = (0..<8).map { pause.pegel(510 * $0) > 500 }
        #expect(hörbar == [true, true, false, true, true, false, true, true])
        #expect(pause.spur == "Ton · Ton · still · Ton, dann Ton · still · Ton · Ton")
        let sport = try Klang("sport-5-rhythmus-v2", mindestens: 4_000)
        let laut = (0..<8).map { sport.pegel(520 * $0) }
        let minimum = try #require(laut.min())
        #expect(minimum > 500)
        #expect(laut.indices.filter { laut[$0] > minimum * 2 } == [0, 6])
        #expect(sport.spur == "Stark · leicht · leicht · leicht, dann leicht · leicht · stark · leicht")
    }

    @Test func gleicheMelodieMitSteigendemPegelUndGleichemPuls() throws {
        let musik = try Klang("musik-5-begriffe-v2", mindestens: 4_320)
        let melodie = [262, 330, 392, 330]
        var leise = [Int]()
        var laut = [Int]()
        for (i, hz) in melodie.enumerated() {
            let zeit = i * 480 + 60
            #expect(abs(musik.tonhöhe(zeit) - hz) <= 10)
            #expect(abs(musik.tonhöhe(2_400 + zeit) - hz) <= 10)
            leise.append(musik.pegel(zeit))
            laut.append(musik.pegel(2_400 + zeit))
        }
        for i in 1..<4 {
            #expect(abs(leise[i] - leise[0]) < 100)
            #expect(laut[i] > laut[i - 1] + 500)
        }
        #expect(musik.spur.contains("im gleichen Tempo, leise bis kräftig"))
    }

    @Test func figurImDoppeltenTempoUndLueckeNurInDerZweitenFassung() throws {
        let tempo = try Klang("musik-6-tempozahl-v2", mindestens: 4_480)
        for (i, hz) in [440, 392, 330, 330].enumerated() {
            #expect(abs(tempo.tonhöhe(i * 640 + 80) - hz) <= 10)
            #expect(abs(tempo.tonhöhe(3_200 + i * 320 + 80) - hz) <= 10)
        }
        #expect(tempo.spur.contains("Ein Schlag, ein Schlag, zwei Schläge"))
        #expect(tempo.spur.contains("doppelten Tempo"))
        let id = "musik-6-aufnahme-v2"
        let plan = try #require(Fachversuch.für(id, teil: .mitmachen))
        #expect(plan.auftrag.contains("ab dem ersten Ton der ersten Gruppe"))
        let folge = try Klang(id, mindestens: 5_400)
        #expect(folge.spur.contains("Lücke nach Ton zwei"))
        #expect(folge.pegel(800, 400) > 1_000)
        #expect(folge.pegel(3_760, 30) > 1_000)
        #expect(folge.pegel(3_801, 398) == 0)
        #expect(folge.pegel(4_201, 30) > 1_000)
        for (i, hz) in [294, 349, 440, 392].enumerated() {
            #expect(abs(folge.tonhöhe(i * 600 + 40) - hz) <= 10)
            #expect(abs(folge.tonhöhe(3_000 + i * 600 + 40) - hz) <= 10)
        }
    }
}
