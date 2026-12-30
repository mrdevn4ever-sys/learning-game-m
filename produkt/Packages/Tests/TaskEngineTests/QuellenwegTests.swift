import Foundation
import Testing
@testable import TaskEngine

struct QuellenwegTests {
    @Test func hoerenWarntVorDerAussageUndStelltDieSchlussfrageErstNachDemLetztenUrteil() throws {
        let mond = try #require(Wissensbibliothek.nachID["natur-mond"])
        var r = try #require(Quellenweg(mond, reihenfolge: 2))
        let anfang = Quellenweg.anleitung + "\nLesetext von Chnobel.\n" + mond.beleg
        #expect(Quellenweg.anleitung.contains("Manche Aussagen sind absichtlich falsch."))
        #expect(r.aussage.contains("kein Sonnenlicht"))
        #expect(r.lesetext.hasPrefix(anfang + "\n" + r.titel + ".\n" + r.aussage))
        r.wählen(.belegt)
        r.prüfen()
        let rückfrage = try #require(r.rückfrage)
        #expect(r.lesetext.contains(rückfrage) && r.schlussfrage == nil)
        for urteil in [Quellenweg.Urteil.widerspricht, .belegt] {
            r.wählen(urteil)
            r.prüfen()
            #expect(r.weitere && r.schlussfrage == nil && !r.lesetext.contains("Erfinde selbst"))
            r.weiter()
            #expect(r.lesetext.hasPrefix(anfang) && !r.lesetext.contains(rückfrage))
        }
        #expect(r.nummer == 3 && r.schlussfrage == nil && !r.lesetext.contains("Erfinde selbst"))
        var aufgedeckt = r
        for _ in 0..<3 { aufgedeckt.helfen() }
        r.wählen(.offen)
        r.prüfen()
        for ende in [r, aufgedeckt] {
            let grund = try #require(ende.grund)
            let frage = try #require(ende.schlussfrage)
            #expect(frage.contains("Wo könntest du die fehlende Angabe finden?"))
            #expect(ende.lesetext.hasSuffix(grund + "\n" + frage))
        }
    }

    @Test func alleDreiBaendeMitEigenemBelegUndDreiAussagen() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        var aussagen = Set<String>(), lücken = Set<String>()
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            #expect(k.beleg.contains(s.stelle))
            #expect(s.aussagen.count == 3 && Set(s.aussagen).count == 3)
            aussagen.formUnion(s.aussagen)
            lücken.insert(s.lücke)
            let r = try #require(Quellenweg(k))
            #expect(r.karte.herkunft == k.herkunft && r.lesetext.contains(k.beleg))
            #expect(!r.lesetext.contains(k.url) && !r.lesetext.contains(s.lücke))
            #expect(r.spur == nil && r.schritt == nil && r.grund == nil && r.ergebnis == nil)
        }
        #expect(register.count == 120 && aussagen.count == 360 && lücken.count == 120)
    }

    @Test func jedeReihenfolgeJedesUrteilUndJedeKorrektur() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            var reihen = Set<[String]>()
            for nr in 0..<6 {
                var r = try #require(Quellenweg(k, reihenfolge: nr))
                var spur = [String]()
                for i in 1...3 {
                    spur.append(r.aussage)
                    #expect(!r.fertig && r.nummer == i && !r.versucht && r.hilfen == 0 && r.wahl == nil)
                    let start = r
                    r.prüfen()
                    r.weiter()
                    #expect(r == start)
                    let pos = try #require(s.aussagen.firstIndex(of: r.aussage))
                    let richtig = try #require(Quellenweg.Urteil(rawValue: pos))
                    for wahl in Quellenweg.Urteil.allCases where wahl != richtig {
                        var fallprobe = r
                        fallprobe.wählen(wahl)
                        fallprobe.prüfen()
                        #expect(fallprobe.vorher == wahl && fallprobe.wahl == nil && fallprobe.rückfrage != nil)
                        #expect(!fallprobe.fertig && fallprobe.ergebnis == nil && fallprobe.grund == nil)
                        fallprobe.wählen(richtig)
                        fallprobe.prüfen()
                        #expect(fallprobe.ergebnis?.contains("neuen Versuch") == true && !fallprobe.aufgedeckt)
                    }
                    r.wählen(richtig)
                    r.prüfen()
                    #expect(r.fertig && r.weitere == (i < 3) && r.ergebnis?.contains(richtig.titel) == true)
                    #expect(r.grund?.contains(s.lücke) == (richtig == .offen))
                    let fest = r
                    r.helfen()
                    r.wählen(.offen)
                    r.prüfen()
                    #expect(r == fest && r.lesetext.contains(richtig.titel))
                    r.weiter()
                    if i == 3 { #expect(r == fest) }
                }
                #expect(Set(spur) == Set(s.aussagen))
                reihen.insert(spur)
            }
            #expect(reihen.count == 6)
        }
    }

    @Test func textstelleVergleichUndAufdeckenBleibenVerschieden() throws {
        let register = try #require(Quellenweg.lesen(Quellenweg.inhalt))
        for k in Wissensbibliothek.karten {
            let s = try #require(register[k.id])
            var r = try #require(Quellenweg(k, reihenfolge: 4))
            r.wählen(.belegt)
            r.helfen()
            #expect(r.spur?.contains(s.stelle) == true && r.schritt == nil)
            #expect(!r.fertig && !r.lesetext.contains(s.lücke))
            r.helfen()
            #expect(r.schritt?.contains(s.aussagen[0]) == true && r.ergebnis == nil)
            #expect(!r.lesetext.contains(s.lücke))
            r.helfen()
            #expect(r.wahl == nil && r.aufgedeckt && r.fertig && !r.versucht)
            #expect(r.ergebnis?.contains("aufgedeckt") == true && r.lesetext.contains(s.lücke))
            r.weiter()
            #expect(r.spur == nil && r.schritt == nil && !r.aufgedeckt && r.vorher == nil)
        }
    }

    @Test func mondUndKartenmassstabMitBelegUndFehlenderAngabe() throws {
        let mond = try #require(Wissensbibliothek.nachID["natur-mond"])
        var r = try #require(Quellenweg(mond, reihenfolge: 0))
        #expect(r.aussage.contains("Sonnenlicht"))
        r.wählen(.belegt)
        r.prüfen()
        r.weiter()
        #expect(r.aussage.contains("kein Sonnenlicht"))
        r.wählen(.widerspricht)
        r.prüfen()
        r.weiter()
        #expect(r.aussage.contains("Dienstag"))
        r.wählen(.offen)
        r.prüfen()
        #expect(r.grund?.contains("Mondkalender") == true)
        let massstab = try #require(Wissensbibliothek.nachID["karte-massstab"])
        var m = try #require(Quellenweg(massstab, reihenfolge: 2))
        #expect(m.aussage.contains("25 Meter"))
        m.wählen(.widerspricht)
        m.prüfen()
        #expect(m.grund?.contains("250 Meter") == true)
    }

    @Test func fremdeFundstelleLueckeUndDoppelterSchluesselStoppenDieZuordnung() throws {
        let text = Quellenweg.inhalt
        let zeilen = text.split(separator: "\n")
        #expect(Quellenweg.lesen(zeilen.dropFirst().joined(separator: "\n")) == nil)
        #expect(Quellenweg.lesen(text + "\n" + String(zeilen[0])) == nil)
        #expect(Quellenweg.lesen(text.replacingOccurrences(of: "|tägliche Drehung|", with: "|jährliche Drehung|")) == nil)
        #expect(Quellenweg.lesen(text.replacingOccurrences(of: "|tägliche Drehung|", with: "||")) == nil)
        let k = try #require(Wissensbibliothek.karten.first)
        #expect(Quellenweg(k, reihenfolge: -1) == nil && Quellenweg(k, reihenfolge: 6) == nil)
    }

    @Test func lesetextVorDemEndeBleibtAlsHilfeSichtbar() throws {
        for k in Wissensbibliothek.karten {
            var v = try #require(Wissensprobe(k, tauschen: false))
            v.nachlesen()
            #expect(v.mitBeleg && !v.mitTipp && !v.fertig && v.antwort == nil)
            v.wählen(0)
            v.prüfen()
            #expect(v.lesetext.contains("Lesetext zur Quelle") && v.fertig)
            var nachher = try #require(Wissensprobe(k))
            nachher.aufdecken()
            nachher.nachlesen()
            #expect(!nachher.mitBeleg)
        }
    }
}
