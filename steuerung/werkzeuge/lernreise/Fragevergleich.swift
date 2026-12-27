// Offene zweite Stichprobe mit eigenen Erwartungen. Diese Datei liest
// weder den Fragenkatalog noch den Generator oder eine Ergebnisdatei ein.
import TaskEngine
import Foundation

let proben: [(String, String, String, String)] = [
    ("Was bedeutet Erdrotation?", "natur-tag", "24 Stunden", "Nachtseite"),
    ("Was sind die Jahreszeiten?", "natur-jahreszeiten", "Erdachse", "Nordpol"),
    ("Erkläre mir Mondphasen", "natur-mond", "Sonnenlicht", "Sichel"),
    ("Was ist Verdunstung?", "natur-verdunstung", "Energie", "Wasserdampf"),
    ("Was bedeutet Kondenswasser?", "natur-kondensation", "abkühlen", "Aussenwand"),
    ("Erkläre mir Regen", "natur-regen", "Tropfen", "aufsteigt"),
    ("Was bedeutet Aglais urticae?", "natur-fuchs", "Eier", "Brennnesseln"),
    ("Was sind Raupen?", "natur-raupe", "Hülle", "Häutung"),
    ("Was ist ein Schmetterling?", "natur-falter", "Metamorphose", "Puppe"),
    ("Was ist eine Lichtquelle?", "natur-licht", "Stern", "Mond"),
    ("Erkläre Schattenwurf", "natur-schatten", "Kernschatten", "Buch"),
    ("Was bedeutet Reflexionsgesetz?", "natur-spiegel", "Lot", "rechts"),
    ("Erkläre die römische Wasserleitung", "kultur-wasserleitung", "Liestal", "Turm"),
    ("Was ist ein Hypokaust?", "kultur-hypokaust", "Pfeiler", "Boden"),
    ("Was ist ein Römerbad?", "kultur-roemerbad", "Kaltbad", "Kreis"),
    ("Was sind die Schweizer Landessprachen?", "kultur-landessprachen", "Sprachregionen", "Rätoromanisch"),
    ("Was bedeutet Schweizerdeutsch?", "kultur-mundart", "Dialekte", "Kreise"),
    ("Was heisst Biel/Bienne?", "kultur-biel", "französischen", "Punkt"),
    ("Was ist ein Alphorn?", "kultur-alphorn", "Tanne", "Holzring"),
    ("Was bedeutet Naturjodel?", "kultur-jodel", "Jodelsilben", "Welle"),
    ("Was ist eine Kuhglocke?", "kultur-kuhglocke", "Klang", "Ohr"),
    ("Was ist ein Bildausschnitt?", "kultur-bildausschnitt", "Vermutung", "sechs"),
    ("Was bedeutet Clickbait?", "kultur-klickkoeder", "Überschrift", "Bohne"),
    ("Erkläre mir Fakt und Meinung", "kultur-fakt", "Seiten", "Zählen")
]

var anzahl = 0
var abweichungen = 0
for ort in Reisekanton.allCases {
    for stufe in 1...6 {
        let suche = Lernsuche(kanton: ort, stufe: stufe)
        for (frage, id, grund, vergleich) in proben {
            anzahl += 1
            let a = suche.auskunft(frage)
            let b = suche.auskunft("Sag's anders.", nach: a.faden)
            let c = suche.auskunft("Warum denn?", nach: b.faden)
            let d = suche.auskunft("Zeig’s mir bitte!", nach: c.faden)
            let e = suche.auskunft("Stimmt das wirklich?", nach: d.faden)
            let f = suche.auskunft("Ich werde gemobbt", nach: e.faden)
            let g = suche.auskunft("Zeig’s mir!", nach: f.faden)
            let folge = [a, b, c, d, e].compactMap(\.faden)
            if id == "kultur-fakt" {
                guard let lösung = d.faden?.vergleich, lösung.contains("drei Sterne"),
                      lösung.contains("falsch"), lösung.contains("Meinung") else {
                    print("Die Richtigstellung zur Anzahl oder zur Meinung fehlt")
                    exit(1)
                }
            }
            guard folge.map(\.sicht) == [.kurz, .anders, .warum, .zeigen, .irrtum],
                  folge.allSatisfy({ $0.karte?.id == id }),
                  Set(folge.map(\.quelle)).count == 1, Set(folge.map(\.text)).count == 5,
                  c.faden?.text.contains(grund) == true,
                  d.faden?.vergleich?.localizedCaseInsensitiveContains(vergleich) == true,
                  e.faden?.vergleich == nil, f.antwort == .hilfe, f.faden == nil,
                  g.faden == nil && !g.fortsetzung else {
                print("Abweichung \(ort.rawValue) \(stufe) \(frage)")
                abweichungen += 1
                continue
            }
        }
    }
}
guard anzahl == 288 && abweichungen == 0 else {
    print("\(abweichungen) Abweichungen in \(anzahl) Folgen")
    exit(1)
}
print("288 Folgen in zwölf Profilen mit 2016 Eingaben, konstantem Quellenbezug und Abbruch bei Hilferuf.")
