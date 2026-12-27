import Foundation
import TaskEngine
import Testing

struct KapiteltonTests {
    @Test func alleAchtAuftraegeSprechenDieZitateMitDerPassendenStimme() throws {
        let fremd: [String: [String]] = [
            "englisch-3": ["a yellow book"],
            "englisch-4": ["teen", "ty", "Thirteen rolls, one three, is that right?"],
            "englisch-5": ["A path leads from the station to the bridge and then to the park. A second path goes from the station to the library, then to the park. The bridge is closed.",
                          "Can we still get there?", "Via", "Yes. Go from the station to the library. Then follow the path to the park. The bridge is closed.",
                          "Now the path from the library to the park is closed too. What can you say about these two routes?"],
            "englisch-6": ["instead of", "platform", "The train leaves at eight forty from platform three, not at eight fourteen. We arrive at eight thirty-five, five minutes before it leaves.",
                          "Your friend arrives at 8.42. Explain the problem and suggest what to check."],
            "franzoesisch-3": ["Je", "Voici", "Bonjour ! Je m’appelle Lou. Voici Noé.", "Salut ! Moi, c’est Lou. Voici mon ami Noé."],
            "franzoesisch-4": ["Il reste", "Une poire", "Quatre pommes, s’il vous plaît.", "Alors, deux pommes et deux poires, merci."],
            "franzoesisch-5": ["Enfants", "heures", "Où est-ce qu’on se retrouve ?", "À quelle heure ?"],
            "franzoesisch-6": ["à partir de", "Mardi, je peux venir à partir de dix-sept heures. On se retrouve devant la bibliothèque à dix-sept heures ? Ça te va ?", "La bibliothèque est fermée."]
        ]
        var gefunden = Set<String>()
        for fach in Reisefach.allCases {
            for klasse in 1...6 {
                for a in Transferaufgabe.angebote(fach, stufe: klasse) {
                    var gelesen = [String]()
                    for text in [a.frage, a.tipp, a.beispiel, a.weiter, a.prüfpunkt] {
                        let teile = a.sprechstücke(text)
                        #expect(teile.map(\.text).joined() == text)
                        for teil in teile where teil.sprache != .deutsch {
                            #expect(teil.sprache == fach)
                            gelesen.append(teil.text)
                        }
                    }
                    if a.hörtext == nil {
                        #expect(gelesen.isEmpty)
                    } else {
                        let schlüssel = "\(fach.rawValue)-\(klasse)"
                        let soll = try #require(fremd[schlüssel])
                        let zitate = soll.map { "«" + $0 + "»" }
                        #expect(gelesen == zitate)
                        gefunden.insert(schlüssel)
                    }
                }
            }
        }
        #expect(gefunden == Set(fremd.keys))
    }

    @Test func wiederholungAbbruchUndVerspaeteteRueckmeldungen() throws {
        var ton = Kapitelton()
        #expect(ton.stand == nil)
        let wunsch_alt = ton.beginnen()
        let alt = try #require(wunsch_alt)
        #expect(ton.stand?.ungeklärt == true)
        let doppelt = ton.beginnen()
        #expect(doppelt == nil)
        ton.unterbrechen()
        let wunsch_neu = ton.beginnen()
        let neu = try #require(wunsch_neu)
        ton.antwort(alt, gestartet: true)
        #expect(ton.wartet && ton.stand?.start == false)
        ton.antwort(neu, gestartet: false)
        #expect(!ton.wartet && ton.stand?.ausfall == true)
        ton.antwort(neu, gestartet: true)
        #expect(ton.stand?.start == false)
        let wunsch_dritt = ton.beginnen()
        let dritt = try #require(wunsch_dritt)
        ton.antwort(dritt, gestartet: true)
        let wert = try #require(ton.stand)
        #expect(wert.start && wert.ausfall && wert.ungeklärt && !wert.ohneStimme)
        #expect(wert.text.contains("bleibt offen"))
    }

    @Test func journalPrueftFehlendeStimmeUndUnmoeglicheKombinationen() throws {
        var h = Lernreise()
        try #require(h.anwenden(.profil(.luzern, 3), zeit: 2) == true)
        var ton = Kapitelton()
        ton.stimmeFehlt()
        let trotzFehlen = ton.beginnen()
        #expect(trotzFehlen == nil)
        let fehlt = try #require(ton.stand)
        func aktion(_ fach: String, _ status: Kapitelton.Beleg) -> Lernreise.Aktion {
            .kapitelfrageV1(.init(id: fach + "-3-praxis-v1", art: .offen, tipp: false,
                                    beispiel: false, mitgelesen: false, ton: status))
        }
        #expect(h.anwenden(aktion("deutsch", fehlt), zeit: 3) == false)
        #expect(h.anwenden(aktion("musik", fehlt), zeit: 3) == false)
        #expect(h.anwenden(aktion("englisch", fehlt), zeit: 3) == true)
        for ohneStimme in [false, true] {
            for start in [false, true] {
                for ausfall in [false, true] {
                    for ungeklärt in [false, true] {
                        let daten = try JSONSerialization.data(withJSONObject: [
                            "ohneStimme": ohneStimme, "start": start, "ausfall": ausfall, "ungeklärt": ungeklärt
                        ])
                        let status = try JSONDecoder().decode(Kapitelton.Beleg.self, from: daten)
                        let zulässig = (ohneStimme ? !(start || ausfall || ungeklärt) : start || ausfall || ungeklärt)
                        #expect(h.anwenden(aktion("englisch", status), zeit: 4) == zulässig)
                        #expect(h.anwenden(aktion("musik", status), zeit: 4) == (zulässig && !ohneStimme))
                        #expect(h.anwenden(aktion("deutsch", status), zeit: 4) == false)
                    }
                }
            }
        }
        #expect(h.verlauf.isEmpty && h.rundenZahl == 0)
    }

    @Test func alteKapitelangabenBleibenBytegleich() throws {
        let daten = Data(#"{"art":"offen","beispiel":true,"id":"englisch-4-praxis-v1","mitgelesen":true,"tipp":false}"#.utf8)
        let alt = try JSONDecoder().decode(Kapitelnotiz.Angabe.self, from: daten)
        #expect(alt.ton == nil && alt.mitgelesen)
        #expect(!alt.hilfen.contains("gestartet"))
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let wieder = try encoder.encode(alt)
        #expect(wieder == daten)
    }

    @Test func nurDieBestaetigteAngabeUeberstehtNeustartOhneTextOderAnfragekennung() throws {
        let ordner = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: ordner) }
        let ort = try Reisespeicher(basis: ordner, profileID: "vogel") { $0.base64EncodedString() }
        var ton = Kapitelton()
        let wunsch_anfrage = ton.beginnen()
        let anfrage = try #require(wunsch_anfrage)
        ton.antwort(anfrage, gestartet: true)
        var h = try ort.laden()
        #expect(h.kapitelnotizen.isEmpty)
        let alt = h
        let a = Kapitelnotiz.Angabe(id: "musik-1-praxis-v1", art: .gezeigt, tipp: false,
                                     beispiel: false, mitgelesen: true, ton: ton.stand)
        try #require(h.anwenden(.kapitelfrageV1(a), zeit: 12) == true)
        try ort.speichern(h, nach: alt)
        let neu = try ort.laden()
        #expect(neu == h)
        #expect(neu.kapitelnotizen.last?.angabe.ton == ton.stand)
        let bericht = neu.bericht()
        #expect(bericht.contains("Ton gestartet") && bericht.contains("Lesefassung"))
        #expect(bericht.contains("Selbstauskunft") && !bericht.contains(anfrage.uuidString))
        let json = String(decoding: try JSONEncoder().encode(a), as: UTF8.self)
        #expect(!json.contains(anfrage.uuidString))
        #expect(!json.contains("RIFF"))
    }
}
