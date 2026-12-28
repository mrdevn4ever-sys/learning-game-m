// Offene Zweitprobe für die 36 neuen Sachkarten. Die Eingaben und
// erwarteten Aussagen sind unabhängig vom Generator im Code festgelegt.
// Die Prüfung lädt weder Quelldateien noch einen Lösungsschlüssel.
import Foundation
import TaskEngine

let proben: [(frage: String, id: String, grund: String, probe: String, korrektur: String)] = [
    ("Was ist ein Hebel?", "technik-hebel", "doppelt so weit aussen", "Zwei Schritte rechts", "Sitzplatz"),
    ("Bitte, was ist eine Seilrolle?", "technik-seilrolle", "halbe Zugkraft bei doppeltem Seilweg", "6 cm Seil", "nur ein Seilstück"),
    ("Was ist eine schiefe Ebene?", "technik-rampe", "halb so viel Kraft", "80 cm langen Bahn", "Arbeit gleich"),

    ("Was ist die Sonne?", "weltall-sonne", "Wasserstoffkerne", "zeigt zur Erde", "Verschmelzung"),
    ("Was ist der Planet Mars?", "weltall-mars", "Oxidation", "rostige Kette", "Temperatur"),
    ("Erkläre mir Saturnringe.", "weltall-saturn", "unterschiedlich schnell", "Saturn umkreisen", "Lücken"),

    ("Was bedeutet Wind?", "wetter-wind", "höheren zum tieferen Druck", "von links nach rechts", "offenen Meer"),
    ("Was ist eine Wetterprognose?", "wetter-prognose", "veränderten Startwerten", "Für Ort B", "Rechenmodell"),
    ("Was bedeutet Klima?", "wetter-klima", "lange Messreihen", "Muster über viele Jahre", "viele Beobachtungen"),

    ("Was ist ein Faltengebirge?", "erde-gebirge", "Millionen Jahre", "von rechts zur Mitte", "Himalaya"),
    ("Was sind Erdbebenwellen?", "erde-erdbeben", "verhaken", "Erst B, dann C, dann A", "entfernte Orte"),
    ("Was ist Magma?", "erde-vulkan", "durch Risse aufsteigen", "Auf dem Hang fliesst Lava", "Ort entscheidet"),

    ("Was heisst Föderalismus?", "schweiz-foederalismus", "26 Kantone", "dann der Kanton", "eigene Aufgaben"),
    ("Was ist die Bundesversammlung?", "schweiz-parlament", "Bevölkerungszahl", "Ständerat mit 46 Sitzen", "kein Vorrang"),
    ("Erkläre mir direkte Demokratie.", "schweiz-abstimmung", "Volksinitiative", "ist eine Sachfrage", "Inhalt der Frage"),

    ("Was ist eine historische Quelle?", "geschichte-quelle", "Tagebuch", "Billett nennt den Preis", "Gegenstand"),
    ("Was ist die Bundesverfassung?", "geschichte-verfassung", "Macht aufgeteilt", "schon vor 1848", "gemeinsame Bundesstaat"),
    ("Erkläre mir Frauenstimmrecht.", "geschichte-frauenstimmrecht", "7. Februar 1971", "1959 das Nein", "nur Männer"),

    ("Was ist der Kartenmassstab?", "karte-massstab", "250 Meter", "750 Meter", "500 Meter"),
    ("Was sind Höhenkurven?", "karte-hoehe", "Hang flacher", "20 Meter", "Höhenangaben"),
    ("Was ist eine Kartenlegende?", "karte-legende", "ganzes Gebäude", "Wasserstelle und Versteck", "verschiedene Dinge"),

    ("Was ist ein Klebebild?", "kunst-collage", "Romare Bearden", "hinter die obere Kante", "überdecken"),
    ("Was sind Komplementärfarben?", "kunst-farbkreis", "Rot und Grün", "Gelb steht Violett", "Kreismitte"),
    ("Was ist ein Holzschnitt?", "kunst-hochdruck", "Holzplatte erhöht", "Ring mit weisser Mitte", "Rillen ohne Farbe"),

    ("Was bedeutet Keimung?", "pflanzen-keimung", "Sauerstoff", "C, B, A", "Luft aus den Lücken"),
    ("Was ist Blütenstaub?", "pflanzen-bestaeubung", "Staubbeutel", "Narbe der zweiten Blüte", "Wind den Transport"),
    ("Erkläre mir Samenverbreitung.", "pflanzen-verbreitung", "Schirm aus feinen Haaren", "Am Fell halten Haken", "im Fell"),

    ("Was ist Totholz?", "wald-totholz", "Spechthöhle", "fehlt auf Bild B", "Lebensraums"),
    ("Was heisst Mykorrhiza?", "wald-pilz", "Wasser und Nährstoffe", "Vom Baum zum Pilz wandert Zucker", "bestimmte Pilze"),
    ("Was bedeutet Laubzersetzung?", "wald-laub", "Regenwürmer", "gleichen Schatten", "unterschiedlich schnell"),

    ("Was ist Winterschlaf beim Igel?", "tierwelt-igel", "Körpertemperatur", "unten zwölf", "Fettvorrat"),
    ("Was ist ein Schneehase?", "tierwelt-schneehase", "Ohrenspitzen bleiben dunkel", "Vor Hellbraun", "Tageslänge"),
    ("Erkläre mir Vogelzug beim Storch.", "tierwelt-storch", "wärmere Gebiete", "wäre eine Vermutung", "Schneefeld"),

    ("Was ist Papierrecycling?", "stoffe-papier", "frisches Holz", "bei acht alten nur zwei", "Papierfasern"),
    ("Was bedeutet Glasrecycling?", "stoffe-glas", "nur für neues Grünglas", "grüne und die blaue Flasche", "zum Grünglas"),
    ("Was ist eine Mehrwegflasche?", "stoffe-mehrweg", "als Gefäss erhalten", "Reinigung, Abfüllung", "neues Gefäss")
]

guard proben.count == 36, Set(proben.map { $0.id }).count == 36,
      Set(proben.map { $0.frage }).count == 36 else {
    print("Unvollständige oder doppelte Wissensprobe")
    exit(1)
}

var anzahl = 0
var abweichungen = 0
for ort in Reisekanton.allCases {
    for stufe in 1...6 {
        let suche = Lernsuche(kanton: ort, stufe: stufe)
        for p in proben {
            anzahl += 1
            let a = suche.auskunft(p.frage)
            let b = suche.auskunft("Ich verstehe das nicht.", nach: a.faden)
            let c = suche.auskunft("Wieso ist das so?", nach: b.faden)
            let d = suche.auskunft("Selbst probieren!", nach: c.faden)
            let e = suche.auskunft("Was stimmt nicht?", nach: d.faden)
            let folge = [a, b, c, d, e].compactMap(\.faden)
            guard folge.map(\.sicht) == [.kurz, .anders, .warum, .zeigen, .irrtum],
                  !a.fortsetzung, [b, c, d, e].allSatisfy(\.fortsetzung),
                  folge.allSatisfy({ $0.karte?.id == p.id && $0.quelle.contains("28.12.2026") }),
                  Set(folge.map(\.quelle)).count == 1, Set(folge.map(\.text)).count == 5,
                  folge.compactMap(\.vergleich).count == 1,
                  c.faden?.text.contains(p.grund) == true,
                  d.faden?.vergleich?.contains(p.probe) == true,
                  e.faden?.text.contains(p.korrektur) == true else {
                print("Antwortfolge weicht ab · \(ort.rawValue) · \(stufe) · \(p.id) · \(p.frage)")
                abweichungen += 1
                continue
            }

            // Nur synthetische Eingaben. Auch nach einem passenden Suchsatz
            // darf ein angehängter Hinweis auf Kontaktdaten keine Treffer liefern.
            let privat = suche.auskunft(p.frage + " Meine Telefonnummer ist 0000000000.", nach: e.faden)
            let danach = suche.auskunft("Warum denn?", nach: privat.faden)
            guard privat.antwort == .persönlich, privat.faden == nil, !privat.fortsetzung,
                  privat.stellen.isEmpty, privat.sprache.isEmpty, privat.sachwissen.isEmpty,
                  privat.vorschläge.isEmpty, danach.faden == nil, !danach.fortsetzung else {
                print("Abbruch bei Kontaktdaten fehlt · \(ort.rawValue) · \(stufe) · \(p.id)")
                abweichungen += 1
                continue
            }
        }
    }
}

guard anzahl == 432 && abweichungen == 0 else {
    print("\(abweichungen) Abweichungen in \(anzahl) Folgen")
    exit(1)
}
print("432 Folgen in zwölf Profilen mit 3024 Eingaben, Erklärung, Vergleich, Richtigstellung und Abbruch bei Kontaktdaten.")
