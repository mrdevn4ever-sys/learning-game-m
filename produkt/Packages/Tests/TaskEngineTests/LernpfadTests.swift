import Testing
import TaskEngine

struct LernpfadTests {
    @Test func jedesAktiveThemaHatGenauEinenPlatz() throws {
        var wege = Set<String>()
        var seiten = Set<String>()
        var aufgaben = Set<String>()
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in Reisefach.allCases {
                    let angebot = Lernpfad(fach: fach, stufe: stufe, kanton: kanton)
                    if !kanton.fächer(stufe: stufe).contains(fach) {
                        #expect(angebot == nil)
                        continue
                    }
                    let weg = try #require(angebot, "Fehlender Weg für \(fach) in \(kanton), Klasse \(stufe)")
                    #expect(weg.kanton == kanton)
                    #expect(weg.stufe == stufe)
                    #expect(weg.fach == fach)
                    #expect(!wege.contains(weg.id))
                    wege.insert(weg.id)
                    let katalog = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton)
                    let imWeg = weg.abschnitte.flatMap(\.lektionen)
                    #expect(imWeg.map(\.id).sorted() == katalog.map(\.id).sorted())
                    #expect(Set(imWeg.map(\.id)).count == imWeg.count)
                    #expect(imWeg.allSatisfy { katalog.contains($0) })
                    #expect(weg.anwendungen == Transferaufgabe.angebote(fach, stufe: stufe))
                    #expect(!weg.anwendungen.isEmpty)
                    #expect(weg.anwendungen.allSatisfy { $0.stufe == stufe && $0.fach == fach })
                    seiten.formUnion(imWeg.map(\.id))
                    aufgaben.formUnion(weg.anwendungen.map(\.id))
                }
            }
        }
        #expect(wege.count == 120)
        #expect(seiten.count == 390)
        #expect(aufgaben.count >= 64)
    }

    @Test func rueckblickFuehrtNurZuSchonAngebotenemFach() throws {
        for kanton in Reisekanton.allCases {
            for stufe in 1...6 {
                for fach in kanton.fächer(stufe: stufe) {
                    let weg = try #require(Lernpfad(fach: fach, stufe: stufe, kanton: kanton))
                    let früher = Lernmaterial.fachthemen(fach: fach, stufe: stufe - 1, kanton: kanton)
                    if früher.isEmpty {
                        #expect(weg.einstieg.rückblick == nil)
                    } else {
                        let seite = try #require(weg.einstieg.rückblick)
                        #expect(früher.contains(seite))
                        #expect(seite.stufe == stufe - 1)
                        #expect(seite.fach == fach)
                    }
                }
            }
        }
    }

    @Test func ersterSprachunterrichtInKlasseFuenfBeginntMitEinerEinfuehrung() throws {
        let enBE = try #require(Lernpfad(fach: .englisch, stufe: 5, kanton: .bern))
        let enLU = try #require(Lernpfad(fach: .englisch, stufe: 5, kanton: .luzern))
        let frLU = try #require(Lernpfad(fach: .franzoesisch, stufe: 5, kanton: .luzern))
        let frBE = try #require(Lernpfad(fach: .franzoesisch, stufe: 5, kanton: .bern))
        #expect(enBE.einstieg.frage.contains("heisst links"))
        #expect(frLU.einstieg.frage.contains("heisst Dienstag"))
        #expect(enBE.einstieg.rückblick == nil && frLU.einstieg.rückblick == nil)
        #expect(enLU.einstieg.rückblick?.id == "englisch-4-lage-v1")
        #expect(frBE.einstieg.rückblick?.id == "franzoesisch-4-semaine-zusatz")
        #expect(enLU.einstieg.frage != enBE.einstieg.frage)
        #expect(frLU.einstieg.frage != frBE.einstieg.frage)
    }

    @Test func konkreteVerbindungenUndEigenstaendigeFragen() throws {
        var fragen = Set<String>()
        var proben = Set<String>()
        for fach in Reisefach.allCases {
            let kanton: Reisekanton = fach == .franzoesisch ? .bern : .luzern
            for stufe in 1...6 where kanton.fächer(stufe: stufe).contains(fach) {
                let weg = try #require(Lernpfad(fach: fach, stufe: stufe, kanton: kanton))
                let start = weg.einstieg
                #expect(!start.vorwissen.isEmpty && !start.vergleich.isEmpty)
                #expect(start.frage.contains("?") && start.frage != start.vergleich)
                #expect(!fragen.contains(start.frage))
                fragen.insert(start.frage)
                #expect((2...4).contains(weg.abschnitte.count))
                #expect(weg.abschnitte.contains { $0.lektionen.count > 1 })
                for teil in weg.abschnitte {
                    #expect((1...4).contains(teil.lektionen.count))
                    #expect(!teil.titel.isEmpty && teil.prüfpunkt.hasPrefix("Ich habe "))
                    #expect(!proben.contains(teil.prüfpunkt))
                    proben.insert(teil.prüfpunkt)
                }
            }
        }
        #expect(fragen.count == 62)
        let mathe = try #require(Lernpfad(fach: .mathematik, stufe: 5, kanton: .bern))
        #expect(mathe.abschnitte.first?.lektionen.map(\.id) == ["ma-5-teilen", "ma-5-anteil", "mathematik-5-streifen-zusatz"])
        #expect(mathe.abschnitte.contains { $0.lektionen.map(\.id) == ["ma-5-umfang", "ma-5-fläche"] })
        #expect(mathe.anwendungen.contains { $0.id == "mathematik-5-garten-v1" })
    }

    @Test func ungueltigeKlassenBietenKeinenPfad() {
        for stufe in [Int.min, -1, 0, 7, Int.max] {
            #expect(Lernpfad(fach: .mathematik, stufe: stufe, kanton: .luzern) == nil)
        }
    }
}
