import TaskEngine
import Foundation

@main
struct Wortfragen {
    static func main() {
        let fragen = [
            "Was bedeutet das Wort §?", "Was heisst das Wort §?",
            "Was bedeutet der Begriff §?", "Was heisst der Begriff §?",
            "Was ist mit dem Begriff § gemeint?", "Was ist mit dem Wort § gemeint?",
            "Was ist mit § gemeint?", "Was meint man mit dem Begriff §?",
            "Was meint man mit §?", "Was versteht man unter dem Begriff §?",
            "Was versteht man unter §?", "Ich verstehe das Wort § nicht.",
            "Ich verstehe den Begriff § nicht.",
            "Kannst du mir bitte das Wort § erklären?", "Kannst du mir das Wort § erklären?",
            "Kannst du mir bitte den Begriff § erklären?", "Kannst du mir den Begriff § erklären?",
            "Erklär mir das Wort §!", "Erkläre mir das Wort §!",
            "Erklär mir den Begriff §!", "Erkläre mir den Begriff §!"
        ]
        let profile = [Reisekanton.luzern, .bern].flatMap { ort in
            (1...6).map { Lernsuche(kanton: ort, stufe: $0) }
        }
        let zeichen = [("", ""), ("«", "»"), ("„", "“"), ("“", "”"), ("\"", "\"")]
        let eingänge = namen.split(separator: "\n").map { $0.split(separator: "|").map(String.init) }
        let karten = Dictionary(uniqueKeysWithValues: Wissensbibliothek.karten.map { ($0.id, $0) })
        precondition(karten.count == 120 && fragen.count == 21 && eingänge.count == 203 && profile.count == 12)
        precondition(Set(eingänge.map { $0[0] }).count == 203 && Set(eingänge.map { $0[1] }).count == 91)
        var falsch = 0, zahl = 0, gegenteil = 0, weiter = 0
        var proProfil = Array(repeating: 0, count: profile.count)
        for (n, eintrag) in eingänge.enumerated() {
            guard eintrag.count == 2, let karte = karten[eintrag[1]] else { fatalError() }
            let soll = Fragefaden(karte)
            for (i, schablone) in fragen.enumerated() {
                let index = (n + i) % profile.count
                let suche = profile[index]
                let (auf, zu) = zeichen[(n+i) % zeichen.count]
                let frage = schablone.replacingOccurrences(of: "§", with: auf + eintrag[0] + zu)
                let ergebnis = suche.auskunft(frage)
                if ergebnis.faden != soll || ergebnis.faden?.quelle != karte.herkunft ||
                    ergebnis.faden?.text != karte.kurz || !ergebnis.vorschläge.isEmpty ||
                    !ergebnis.stellen.isEmpty || ergebnis.fortsetzung {
                    if falsch < 12 { print("WORTABWEICHUNG", n, i, index, karte.id) }
                    falsch += 1
                }
                proProfil[index] += 1
                zahl += 1
                if i == n % fragen.count {
                    let warum = suche.auskunft("Warum?", nach: ergebnis.faden)
                    if warum.faden != soll.wechseln(.warum) || !warum.fortsetzung { falsch += 1 }
                    weiter += 1
                    for zusatz in ["nicht ", "kein ", "kaum "] {
                        let doppelt = schablone.replacingOccurrences(of: "§", with: zusatz + eintrag[0])
                        let offen = suche.auskunft(doppelt, nach: ergebnis.faden)
                        if offen.faden != nil || !offen.sachwissen.isEmpty || offen.fortsetzung ||
                            !offen.stellen.isEmpty || !offen.vorschläge.isEmpty { falsch += 1 }
                        gegenteil += 1
                    }
                }
            }
        }
        print("WORTFENSTER-V1", zahl, gegenteil, weiter, proProfil.count, falsch)
        if falsch != 0 || zahl != 4263 || gegenteil != 609 || weiter != 203 || !proProfil.allSatisfy({ $0 > 300 }) {
            exit(1)
        }
    }

    static let namen = """
Verdunstung|natur-verdunstung
Verdunsten|natur-verdunstung
Kondensation|natur-kondensation
Kondensieren|natur-kondensation
Regen|natur-regen
Kleiner Fuchs|natur-fuchs
Raupe|natur-raupe
Raupen|natur-raupe
Schmetterlingsraupe|natur-raupe
Schmetterlingsraupen|natur-raupe
Verpuppung|natur-falter
Lichtquelle|natur-licht
Lichtquellen|natur-licht
Schatten|natur-schatten
Schattenwurf|natur-schatten
Spiegel|natur-spiegel
Hypokaust|kultur-hypokaust
römische Bodenheizung|kultur-hypokaust
römische Fussbodenheizung|kultur-hypokaust
Römerbad|kultur-roemerbad
Schweizer Landessprachen|kultur-landessprachen
Schweizerdeutsch|kultur-mundart
Schwiizerdütsch|kultur-mundart
Naturjodel|kultur-jodel
Kuhglocke|kultur-kuhglocke
Kuhglocken|kultur-kuhglocke
Bildausschnitt|kultur-bildausschnitt
Bildausschnitte|kultur-bildausschnitt
Fotoausschnitt|kultur-bildausschnitt
Fotoausschnitte|kultur-bildausschnitt
Klickköder|kultur-klickkoeder
Clickbait|kultur-klickkoeder
Clickbaiting|kultur-klickkoeder
Klickbait|kultur-klickkoeder
Fakt|kultur-fakt
Fakten|kultur-fakt
Meinung|kultur-fakt
Meinungen|kultur-fakt
Fakt und Meinung|kultur-fakt
Feste Rolle|technik-seilrolle
Lose Rolle|technik-seilrolle
Rampe|technik-rampe
Rampen|technik-rampe
Schiefe Ebene|technik-rampe
Wind|wetter-wind
Wetter|wetter-klima
Klima|wetter-klima
Faltengebirge|erde-gebirge
Erdbeben|erde-erdbeben
Magma|erde-vulkan
Lava|erde-vulkan
Föderalismus|schweiz-foederalismus
Nationalrat|schweiz-parlament
Ständerat|schweiz-parlament
Volksabstimmung|schweiz-abstimmung
Abstimmung|schweiz-abstimmung
Wahlen und Abstimmungen|schweiz-abstimmung
Historische Quelle|geschichte-quelle
Geschichtsquelle|geschichte-quelle
Frauenstimmrecht|geschichte-frauenstimmrecht
Massstab|karte-massstab
Kartenmassstab|karte-massstab
Höhenlinie|karte-hoehe
Höhenlinien|karte-hoehe
Kartenlegende|karte-legende
Legende einer Karte|karte-legende
Collage|kunst-collage
Komplementärfarben|kunst-farbkreis
Komplementärfarbe|kunst-farbkreis
Gegenfarben|kunst-farbkreis
Hochdruck in der Kunst|kunst-hochdruck
Keimung|pflanzen-keimung
Samenkeimung|pflanzen-keimung
Bestäubung|pflanzen-bestaeubung
Totholz|wald-totholz
Mykorrhiza|wald-pilz
Laubzersetzung|wald-laub
Winterschlaf|tierwelt-igel
Altpapier|stoffe-papier
Papierrecycling|stoffe-papier
Mehrweg|stoffe-mehrweg
Mehrwegflasche|stoffe-mehrweg
Mehrwegflaschen|stoffe-mehrweg
Zahlenstrahl|zahlen-strahl
Nachbarzahl|zahlen-nachbarn
Nachbarzahlen|zahlen-nachbarn
Vorgänger einer Zahl|zahlen-nachbarn
Nachfolger einer Zahl|zahlen-nachbarn
Zahlennachbarn|zahlen-nachbarn
Stellenwerttafel|zahlen-buendel
Stellentafel|zahlen-buendel
Zehnerbündel|zahlen-buendel
Zehner und Einer|zahlen-buendel
Stellenwert|zahlen-buendel
Teiler|zahlreihe-teiler
Teiler einer Zahl|zahlreihe-teiler
Vielfache|zahlreihe-vielfache
kleinstes gemeinsames Vielfaches|zahlreihe-vielfache
kgV|zahlreihe-vielfache
Primzahl|zahlreihe-primzahl
Primzahlen|zahlreihe-primzahl
Umfang eines Rechtecks|flaeche-rand
Rechteckumfang|flaeche-rand
Umfang|flaeche-rand
Rechtecksfläche|flaeche-rechteck
Fläche eines Rechtecks|flaeche-rechteck
Flächeninhalt eines Rechtecks|flaeche-rechteck
Diagonale im Rechteck|flaeche-dreieck
Kreislinie|rund-kreis
Kreislinien|rund-kreis
Kreismittelpunkt|rund-kreis
Kreisrand|rund-kreis
Mittelpunkt eines Kreises|rund-kreis
Radius|rund-radius
Kreisradius|rund-radius
Radien|rund-radius
Halbmesser|rund-radius
Radius eines Kreises|rund-radius
Durchmesser|rund-durchmesser
Kreisdurchmesser|rund-durchmesser
Durchmesser eines Kreises|rund-durchmesser
absolute Häufigkeit|daten-anzahl
Strichliste|daten-anzahl
relative Häufigkeit|daten-anteil
Trefferanteil|daten-anteil
Trefferquote|daten-anteil
Durchschnitt|daten-mittel
Mittelwert|daten-mittel
arithmetisches Mittel|daten-mittel
Nomen|wortart-nomen
Substantiv|wortart-nomen
Substantive|wortart-nomen
Namenwort|wortart-nomen
Namenwörter|wortart-nomen
Verb|wortart-verb
Verben|wortart-verb
Tunwort|wortart-verb
Tunwörter|wortart-verb
Adjektiv|wortart-adjektiv
Adjektive|wortart-adjektiv
Eigenschaftswort|wortart-adjektiv
Eigenschaftswörter|wortart-adjektiv
Wiewort|wortart-adjektiv
Wiewörter|wortart-adjektiv
Satzschlusszeichen|zeichen-ende
Fragezeichen|zeichen-ende
Ausrufezeichen|zeichen-ende
Anführungszeichen|zeichen-rede
direkte Rede|zeichen-rede
wörtliche Rede|zeichen-rede
Begleitsatz|zeichen-rede
Wortfamilie|wortbau-stamm
Wortfamilien|wortbau-stamm
Wortstamm|wortbau-stamm
Wortstämme|wortbau-stamm
Grundwort|wortbau-grundwort
Grundwörter|wortbau-grundwort
Verkleinerungsform|wortbau-chen
Nachsilbe -chen|wortbau-chen
Endung -chen|wortbau-chen
Verbzweitsatz|satz-zweit
Ja-Nein-Frage|satz-frage
Entscheidungsfrage|satz-frage
Satzklammer|satz-klammer
trennbare Verben|satz-klammer
Synonym|sinn-synonym
Synonyme|sinn-synonym
sinnverwandte Wörter|sinn-synonym
Gegenteil|sinn-gegenteil
Gegenteile|sinn-gegenteil
Gegenwort|sinn-gegenteil
Gegenwörter|sinn-gegenteil
Antonym|sinn-gegenteil
Antonyme|sinn-gegenteil
Gegensätze|sinn-gegenteil
Homonym|sinn-doppelt
Homonyme|sinn-doppelt
Doppelbedeutung|sinn-doppelt
Nadelwehr|luzern-nadelwehr
Berner Lauben|bern-lauben
Säumer|alpen-grimsel
Zahnstange|alpen-rigi
Zahnradbahn|alpen-rigi
Eisschrank|alltag-eisschrank
Eiskasten|alltag-eisschrank
grosse Wäsche|alltag-waschtag
Schiefertafel|alltag-schiefertafel
Kolophonium|saiten-geige
Bogenharz|saiten-geige
Klarinettenblatt|blasen-klarinette
Posaunenzug|blasen-posaune
Schnarrteppich|schlag-trommel
Xylophonwirbel|schlag-xylophon
Spiegeltanz|tanz-spiegel
Tanzkanon|tanz-kanon
Bewegungskanon|tanz-kanon
Tanzhöhe|tanz-hoehe
Wolle spinnen|textil-spinnen
Leinwandbindung|textil-weben
Kettfäden|textil-weben
Schussfaden|textil-weben
Stricken|textil-stricken
Strickmaschen|textil-stricken
"""
}
