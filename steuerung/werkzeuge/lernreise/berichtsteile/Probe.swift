import Foundation
import TaskEngine

// Nur synthetische Daten. Keine Berichte, Zeitpunkte oder Eingaben ausgeben.
typealias Aktion = Lernreise.Aktion

func beispiele() -> [(Berichtsteil, String, [Aktion])] {
    let ziel = "mathematik-1-paare-zusatz"
    let weg = Tagesweg.finden(ziel, ort: .luzern)!
    let tag = Lernreise().tagesheft.nächstes(weg, art: .knacknuss)
    let frei = Lernreise().freiheft.nächste(ziel, ort: .luzern)
    let jahr = Jahresmappe.Kennung(.luzern, "jahr-v1-mathematik-1-praxis-v1", 1)
    let id = Stationsjournal.Kennung("MA.1.A.4.a", .luzern, 1)
    let nr = Lernreise().zieljournal.nächste("ma-1-doppelt", .üben)
    return [
        (.auswahl, "Gewählt wurde «", [.starten(.deutsch), .wählen(0), .prüfen, .beenden]),
        (.lektionen, "Lektionschecks · Freiwillige", [.lektionscheckV1(.luzern, 1, 0, "ma-1-doppelt", .erklären, 0)]),
        (.ausflüge, "Nach Luzern · Spielpläne", [.ausflugV1(.luzern, 1, 0, .fahren(.zug)),
            .ausflugV1(.luzern, 1, 1, .wählen(0)), .ausflugV1(.luzern, 1, 2, .prüfen)]),
        (.bilder, "Bilder entdecken · bestätigte", [.bildwegV1(.luzern, 1, 0, .starten(0, .menge)),
            .bildwegV1(.luzern, 1, 1, .wählen(0)), .bildwegV1(.luzern, 1, 2, .prüfen)]),
        (.tage, "Tagesziele · Offene", [.tageszielV1(tag, .beginnen)]),
        (.kurz, "Kurzaufgaben ohne Antwortvorschläge", [.freiversuchV1(frei, .beginnen), .freiversuchV1(frei, .vergleichen)]),
        (.sprachen, "Ein Wortvergleich erfasst", [.profil(.luzern, 3),
            .spracheV1(.luzern, 3, 1, .karte("FS1E.1.A.1.a", .verstehen, .gleich))]),
        (.stationen, "Lernstationen · Kontrollfragen", [.stationV1(id, .öffnen), .stationV1(id, .zurFrage),
            .stationV1(id, .abgeben(.zahl(.passend)))]),
        (.medien, "Medienlabor · Verständnisfragen", [.medienlaborV1("labor-MI.2.3.a-v1", 1, .öffnen),
            .medienlaborV1("labor-MI.2.3.a-v1", 1, .bestätigen(0))]),
        (.wege, "Meine Übungswege · Version", [.zielwegV1(nr, .beginnen), .zielwegV1(nr, .abgeben(.tastatur(.ziel)))]),
        (.plättchen, "Rechnen mit Plättchen · Bestätigte", [.legewegV1(.öffnen(.start)),
            .legewegV1(.bestätigen(15, .tastatur)), .legewegV1(.schliessen)]),
        (.jahr, "Jahresaufträge · Praktische", [.jahresauftragV1(jahr, .öffnen)]),
        (.kapitel, "Kapitelaufgaben · Eigene", [.kapitelfrageV1(.init(id: "deutsch-1-praxis-v1",
            art: .erklärt, tipp: false, beispiel: false, mitgelesen: false))]),
        (.termine, "Wiedervorlage · selbst gewählte", [.werkstattV1("sport-1-praxisweg-v1", .tag)])
    ]
}

let fälle = beispiele()
precondition(fälle.count == 14 && fälle.map { $0.0 } == Berichtsteil.allCases)
var gemeinsam = Lernreise()
var texte: [Berichtsteil: String] = [:]
var zeit: Int64 = 1_700_345_678
for sprache in [false, true] {
    for (teil, zeile, aktionen) in fälle where (teil == .sprachen) == sprache {
        var einzeln = Lernreise()
        for a in aktionen {
            precondition(einzeln.anwenden(a, zeit: zeit), "Einzelheft " + teil.rawValue)
            precondition(gemeinsam.anwenden(a, zeit: zeit), "Gemeinsames Heft " + teil.rawValue)
            zeit += 17
        }
        precondition(einzeln.berichtsposten.map(\.id) == [teil])
        // Die bisherige ungekürzte Ausgabe eines separaten Einzelhefts
        // dient als Vorlage. Keine Zeile stammt aus dem gemischten Bericht.
        let alt = einzeln.bericht().components(separatedBy: "\n")
        let schnitt = alt[4].hasPrefix("Noch keine") ? 5 : 4
        let inhalt = alt.dropFirst(schnitt).joined(separator: "\n")
        precondition(inhalt.hasPrefix("\n") && inhalt.contains(zeile))
        texte[teil] = inhalt
    }
}
let bereiche = fälle.map { $0.0 }
precondition(gemeinsam.berichtsposten.map(\.id) == bereiche)
precondition(gemeinsam.berichtsposten.allSatisfy { $0.anzahl == 1 })
var leer = 0, korrekt = 0, enthalten = 0, ausgelassen = 0, gegenproben = 0
let anzahl = 1 << bereiche.count
let kopf = "Chnobel · Lernreise\nAusgewählte Bereiche · "
let datum = "\nZeiten laut Geräteuhr. Die Einträge belegen keine dauerhafte Beherrschung."
let hinweis = "\nTipp und Vorlesewunsch beziehen sich auf die einzelne Abgabe. Eine Wahl belegt weder eine freie Antwort noch die praktische Ausführung."
for maske in 0..<anzahl {
    let gewählt = bereiche.enumerated().compactMap { maske & (1 << $0.offset) == 0 ? nil : $0.element }
    let ausgabe = gemeinsam.bericht(teile: Set(gewählt))
    ausgelassen += bereiche.count - gewählt.count
    enthalten += gewählt.count
    if gewählt.isEmpty {
        precondition(ausgabe == nil)
        leer += 1
        continue
    }
    let erste = kopf + gewählt.map(\.rawValue).joined(separator: ", ") + datum
    let start = erste + (gewählt.contains(.auswahl) ? hinweis : "")
    let körper = gewählt.map { texte[$0]! }.joined(separator: "\n")
    let soll = start + "\n" + körper
    precondition(ausgabe?.utf8.elementsEqual(soll.utf8) == true, "Abweichung bei Auswahl \(maske)")
    korrekt += 1
    // Eine zusätzliche oder fehlende komplette Rubrik darf bei unverändertem
    // Kopf im Vergleich nicht durchgehen. Die Einzelauswahl wurde oben geprüft.
    let abweichend = maske ^ (1 << (maske % bereiche.count))
    let falsch = bereiche.enumerated().compactMap { abweichend & (1 << $0.offset) == 0 ? nil : texte[$0.element] }
    let verändert = start + "\n" + falsch.joined(separator: "\n")
    precondition(ausgabe?.utf8.elementsEqual(verändert.utf8) == false)
    gegenproben += 1
}
print("AUSWAHL-V1", texte.count, anzahl, leer, korrekt, enthalten, ausgelassen, gegenproben)
