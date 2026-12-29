/// Die Hörwahl bleibt innerhalb der aktiven Bibliothek. Die Nummern der
/// Themen folgen dem gedruckten Heft, auch wenn ein Fach im Profil fehlt.
public struct Hörwahl: Sendable {
    public enum Schritt: Sendable {
        case zurück, weiter, insFach, zuDenFächern
    }

    private let fächer: [Reisefach]
    private let kanton: Reisekanton
    private var index = 0
    private var themen: [Heftfrage] = []
    private var stelle = 0
    public let stufe: Int

    public init?(kanton: Reisekanton, stufe: Int) {
        let liste = kanton.fächer(stufe: stufe)
        guard !liste.isEmpty else { return nil }
        self.kanton = kanton
        self.stufe = stufe
        fächer = liste
    }

    public var fach: Reisefach { fächer[index] }
    public var eintrag: Heftfrage? { themen.isEmpty ? nil : themen[stelle] }
    public var nummer: Int { (themen.isEmpty ? index : stelle) + 1 }
    public var anzahl: Int { themen.isEmpty ? fächer.count : themen.count }
    public var position: String {
        let art = themen.isEmpty ? "Fach" : "Thema"
        return "\(art) \(nummer) von \(anzahl)"
    }

    public var name: String {
        guard let eintrag else { return fach.titel }
        return Self.namen[eintrag.id] ?? eintrag.code
    }

    public var ansage: String {
        let ziel = themen.isEmpty ? "Mit dem Ordner hörst du die Themen." : "Das Buch öffnet die Lernseite."
        return "\(name). \(position). Mit den Pfeilen blätterst du. \(ziel)"
    }

    /// Beide Richtungen sind endlos. Die Rückkehr zum Fach behält die
    /// vorige Fachposition, ohne die erste Seite heimlich zu öffnen.
    @discardableResult public mutating func gehe(_ schritt: Schritt) -> Bool {
        switch schritt {
        case .insFach:
            guard themen.isEmpty else { return false }
            let liste = Heftfrage.liste(kanton, stufe: stufe, fach: fach)
            guard !liste.isEmpty else { return false }
            themen = liste
            stelle = 0
        case .zuDenFächern:
            guard !themen.isEmpty else { return false }
            themen = []
            stelle = 0
        case .zurück, .weiter:
            let nächste = (nummer - 1 + (schritt == .weiter ? 1 : anzahl - 1)) % anzahl
            if themen.isEmpty { index = nächste } else { stelle = nächste }
        }
        return true
    }

    /// Nur diese Kurznamen dürfen als Themenansage dienen. Einige
    /// ursprüngliche Titel erklären bereits die gesuchte Regel.
    private static let namen: [String: String] = {
        var werte = [String: String]()
        for zeile in inhalt.split(whereSeparator: \.isNewline) {
            let paar = zeile.split(separator: "|")
            guard paar.count == 2, werte.updateValue(String(paar[1]), forKey: String(paar[0])) == nil
            else { return [:] }
        }
        return werte
    }()

    private static let inhalt = #"""
    ma-1-differenz|Kleine Minusaufgaben
    ma-1-doppelt|Mengen zum Verdoppeln
    ma-1-enten|Tiere zählen
    ma-1-ergänzen|Lücken beim Zählen
    ma-1-summe|Kleine Plusaufgaben
    mathematik-1-paare-zusatz|Plätze und Paare
    mathematik-1-zerlegen-zusatz|Das Spiel mit den Händen
    ma-2-differenz|Minus über den Zehner
    ma-2-doppelt|Grössere Zahlen verdoppeln
    ma-2-ergänzen|Der nächste Zehner
    ma-2-reihen|Gruppen zählen
    ma-2-summe|Plus über den Zehner
    ma-2-teilen|Dinge verteilen
    mathematik-2-spiegel-zusatz|Spiegelbilder
    mathematik-2-zehner-zusatz|Zehnerpakete
    ma-3-differenz|Minus bei grossen Zahlen
    ma-3-ergänzen|Lücken bis zum Hunderter
    ma-3-geld|Beim Bezahlen
    ma-3-reihen|Die Fünferreihe
    ma-3-summe|Zahlen bis tausend
    ma-3-teilen|Mal und geteilt
    mathematik-3-balken-zusatz|Eine Umfrage
    mathematik-3-raster-zusatz|Wege auf Karopapier
    ma-4-differenz|Abstände beim Rechnen
    ma-4-geld|Die Einkaufsliste
    ma-4-reihen|Mal mit grossen Zahlen
    ma-4-summe|Plus über den Tausender
    ma-4-teilen|Grosse Zahlen teilen
    mathematik-4-kombinieren-zusatz|Verschiedene Kombinationen
    mathematik-4-schaetzen-zusatz|Ergebnisse schätzen
    ma-5-anteil|Teile einer Menge
    ma-5-ausgleich|Zahlen auf der Waage
    ma-5-fläche|Die Fläche im Rechteck
    ma-5-geld|Franken und Rappen
    ma-5-mittelwert|Der Durchschnitt
    ma-5-preise|Der Preis pro Stück
    ma-5-reihen|Mal in Teilschritten
    ma-5-teilen|Geteilt in Teilschritten
    ma-5-uhr|Unterwegs mit dem Zug
    ma-5-umfang|Der Rand des Rechtecks
    mathematik-5-komma-zusatz|Zahlen mit Komma
    mathematik-5-streifen-zusatz|Brüche vergleichen
    ma-6-anteil|Ein Teil des Weges
    ma-6-ausgleich|Eine Zahl als Rätsel
    ma-6-fläche|Flächen berechnen
    ma-6-geld|Rückgeld prüfen
    ma-6-mittelwert|Mittelwerte berechnen
    ma-6-preise|Preise für andere Mengen
    ma-6-reihen|Grosse Malaufgaben
    ma-6-teilen|Eine Division prüfen
    ma-6-uhr|Stunden und Minuten
    ma-6-umfang|Rechtecke vergleichen
    mathematik-6-daten-zusatz|Die Mitte einer Reihe
    mathematik-6-plaene-zusatz|Strecken auf der Karte
    deutsch-1-laute-zusatz|Laute am Wortanfang
    deutsch-1-lesen-zusatz|Einen Satz lesen
    deutsch-1-reim-v1|Reime entdecken
    deutsch-1-silben-v1|Silben spüren
    deutsch-1-spur-v1|Personen und Tätigkeiten
    deutsch-1-wortgrenzen-zusatz|Wörter im Satz
    deutsch-2-ablauf-v1|Eine Geschichte ordnen
    deutsch-2-beschreiben-zusatz|Ein Fundstück beschreiben
    deutsch-2-frage-v1|Sätze zum Fragen
    deutsch-2-mehrzahl-v1|Einzahl und Mehrzahl
    deutsch-2-nomen-zusatz|Wörter für Dinge
    deutsch-2-spur-zusatz|Das Tierrätsel
    deutsch-3-anleitung-zusatz|Eine Anleitung prüfen
    deutsch-3-perspektive-v1|Die Stimme im Text
    deutsch-3-postkarte-zusatz|Grüsse von unterwegs
    deutsch-3-verb-v1|Verben im Satz
    deutsch-3-verlaengern-zusatz|Schreibweisen prüfen
    deutsch-3-wortbau-v1|Zusammengesetzte Wörter
    deutsch-4-hinweis-v1|Spuren im Text
    deutsch-4-notiz-zusatz|Eine kurze Nachricht
    deutsch-4-satzanfang-zusatz|Satzanfänge erfinden
    deutsch-4-synonym-v1|Wörter austauschen
    deutsch-4-ueberschrift-zusatz|Ein Titel für den Text
    deutsch-4-zeit-v1|Von gestern erzählen
    deutsch-5-bezug-v1|Personen im Text
    deutsch-5-fakten-zusatz|Tatsachen und Meinungen
    deutsch-5-komma-v1|Satzteile erkennen
    deutsch-5-perspektive-zusatz|Aus einer anderen Sicht
    deutsch-5-stichworte-zusatz|Stichwörter sammeln
    deutsch-5-vergleich-v1|Bilder in der Sprache
    deutsch-6-argument-v1|Ein guter Vorschlag
    deutsch-6-indirekt-v1|Regeln verstehen
    deutsch-6-quellen-zusatz|Eine Quelle auswählen
    deutsch-6-sicht-v1|Eine Szene deuten
    deutsch-6-ueberarbeiten-zusatz|Einen Hinweis verbessern
    deutsch-6-zusammenfassen-zusatz|Das Wichtigste in Kürze
    nmg-1-pflanze-v1|Eine Pflanze erforschen
    nmg-1-sinn-v1|Entdecken mit den Sinnen
    nmg-1-tier-v1|Tiere vergleichen
    nmg-1-vertiefung-ich-v1|Meine Interessen
    nmg-1-vertiefung-mittag-v1|Ein Tag in Bildern
    nmg-1-vertiefung-nest-v1|Tierwohnungen
    nmg-2-jahr-v1|Rund ums Jahr
    nmg-2-karte-v1|Einen Plan lesen
    nmg-2-vertiefung-helfen-v1|Andere Ideen verstehen
    nmg-2-vertiefung-weg-v1|Hinweg und Rückweg
    nmg-2-vertiefung-wind-v1|Das Windrad
    nmg-2-wasser-v1|Wasser erforschen
    nmg-3-beruf-v1|Menschen bei der Arbeit
    nmg-3-schatten-v1|Unser Schatten
    nmg-3-vertiefung-milch-v1|Der Weg zum Znüni
    nmg-3-vertiefung-sand-v1|Dinge und Öffnungen
    nmg-3-vertiefung-schulweg-v1|Wege vergleichen
    nmg-3-zeit-v1|Spuren von früher
    nmg-4-gemeinde-v1|Ein Platz für viele
    nmg-4-richtung-v1|Die Himmelsrichtungen
    nmg-4-vergleich-v2|Pflanzen im Versuch
    nmg-4-vertiefung-antrieb-v1|Bewegung übertragen
    nmg-4-vertiefung-bohnen-v2|Einen Versuch deuten
    nmg-4-vertiefung-fest-v1|Von einem Brauch erzählen
    nmg-5-arbeit-v1|Wie ein Produkt entsteht
    nmg-5-quellen-v1|Ein altes Bild untersuchen
    nmg-5-versuch-v1|Eine Vermutung prüfen
    nmg-5-vertiefung-brunnen-v1|Ein Ort im Wandel
    nmg-5-vertiefung-wert-v1|Gerechtigkeit
    nmg-5-vertiefung-wetter-v1|Messwerte beurteilen
    nmg-6-daten-v1|Wetter und Klima
    nmg-6-mitreden-v1|Ein Entscheid für die Schule
    nmg-6-versuchgrenze-v1|Eine Beobachtung planen
    nmg-6-vertiefung-quartier-v1|Gemeinsam einen Ort planen
    nmg-6-vertiefung-rat-v1|Eine Abstimmung vorbereiten
    nmg-6-vertiefung-wiese-v1|Versuche vergleichen
    informatik-1-ablauf-v1|Einen Weg planen
    informatik-1-muster-v2|Das Stempelmuster
    informatik-1-sortieren-v1|Dinge sortieren
    informatik-1-vertiefung-kisten-v1|Eine Regel erraten
    informatik-1-vertiefung-ton-v1|Anfangen und anhalten
    informatik-1-vertiefung-weg-v1|Eine Lücke im Ablauf
    informatik-2-folge-v1|Zahlensprünge
    informatik-2-medium-v1|Bild und Ton und Text
    informatik-2-vertiefung-bild-v1|Mein Zeichentagebuch
    informatik-2-vertiefung-folge-v1|Eine Maschine steuern
    informatik-2-vertiefung-plakat-v1|Werbung im Schaufenster
    informatik-2-zeichen-v1|Eine Zeichensprache
    informatik-3-filter-v1|Sortieren nach zwei Regeln
    informatik-3-quelle-v2|Werbung untersuchen
    informatik-3-schleife-v1|Muster aus Befehlen
    informatik-3-vertiefung-datei-v1|Eine Datei auswählen
    informatik-3-vertiefung-regel-v2|Eine Drehung planen
    informatik-3-vertiefung-werbung-v1|Gefühle in der Werbung
    informatik-4-daten-v1|Daten auswählen
    informatik-4-pixel-v2|Ein Bild aus Zeichen
    informatik-4-vertiefung-ablage-v1|Dateien wiederfinden
    informatik-4-vertiefung-raster-v1|Fehler im Bild
    informatik-4-vertiefung-weiche-v1|Zahlen an der Grenze
    informatik-4-verzweigung-v1|Wenn etwas passiert
    informatik-5-beleg-v1|Eine Zahl überprüfen
    informatik-5-fehler-v1|Befehle zählen
    informatik-5-testfall-v1|Programme vergleichen
    informatik-5-vertiefung-fehler-v1|Fehler im Ablauf
    informatik-5-vertiefung-quelle-v1|Zwei Meldungen
    informatik-5-vertiefung-tabelle-v1|Die richtige Zeile
    informatik-6-ausschnitt-v1|Ein Foto und sein Rand
    informatik-6-bedingung-v1|Ein Programm am Grenzwert
    informatik-6-schleifen-v1|Mehrere Schleifen
    informatik-6-vertiefung-auswahl-v2|Eine Auswahl beurteilen
    informatik-6-vertiefung-schleife-v1|Daten und Anzeige
    informatik-6-vertiefung-test-v1|Programme gezielt testen
    bne-1-gefuehle-zusatz|Gefühle entdecken
    bne-1-mitspielen-zusatz|Mitspielen
    bne-1-nochmal-v1|Dinge wieder nutzen
    bne-1-reden-v1|Im Gespräch
    bne-1-spuren-zusatz|Besuch im Garten
    bne-1-teilen-v1|Etwas aufteilen
    bne-2-ichsatz-zusatz|Über Streit reden
    bne-2-licht-zusatz|Licht im Alltag
    bne-2-namen-zusatz|Unsere Namen
    bne-2-papier-v1|Papier zum Zeichnen
    bne-2-tausch-v1|Das ausgeliehene Buch
    bne-2-wunsch-v1|Verschiedene Wünsche
    bne-3-buffet-zusatz|Reste beim Essen
    bne-3-platz-v1|Zwei Ideen für die Gruppe
    bne-3-verpackung-v1|Verpackungen
    bne-3-wasser-v1|Wasserverbrauch
    bne-3-werbung-zusatz|Eine Behauptung prüfen
    bne-3-zeichen-zusatz|Eine Nachricht für alle
    bne-4-blueten-zusatz|Blumen im Jahreslauf
    bne-4-nachfragen-zusatz|Einander verstehen
    bne-4-reparatur-v1|Ein kaputter Gegenstand
    bne-4-teilenfair-v1|Zeit für alle
    bne-4-wege-v1|Eine Zählung prüfen
    bne-4-zugang-zusatz|Wege zur Bühne
    bne-5-bildrechte-zusatz|Ein Foto der Gruppe
    bne-5-meinung-zusatz|Gute Gründe finden
    bne-5-vergleich-v1|Mengen vergleichen
    bne-5-verteilung-v1|Wünsche im Quartier
    bne-5-wege-zusatz|Die Reise eines Produkts
    bne-5-zweck-v1|Ein gemeinsames Ziel
    bne-6-gesamtwirkung-zusatz|Abfall vergleichen
    bne-6-konflikt-v1|Folgen einer Entscheidung
    bne-6-mitsprache-zusatz|Die Zeit nach der Wahl
    bne-6-quellen-zusatz|Ein Absender und sein Ziel
    bne-6-stimmen-v1|Stimmen in einer Umfrage
    bne-6-zukunft-v1|Eine Vorhersage prüfen
    musik-1-klang-v1|Ein Ton verklingt
    musik-1-paar-v2|Stille in der Musik
    musik-1-pause-v1|Lücken im Rhythmus
    musik-1-vertiefung-berg-v2|Die Tontreppe
    musik-1-vertiefung-klangspur-v1|Die Länge eines Tons
    musik-1-vertiefung-regen-v2|Klänge zählen
    musik-2-echo-v1|Das Echo am See
    musik-2-saite-v1|Saiten und Klänge
    musik-2-tempo-v1|Das Tempo hören
    musik-2-vertiefung-punkte-v2|Musikzeichen lesen
    musik-2-vertiefung-rassel-v1|Geräusche suchen
    musik-2-vertiefung-schritte-v2|Schritte zur Trommel
    musik-3-form-v1|Ein Muster wiedererkennen
    musik-3-lautstaerke-v1|Am Wasserfall
    musik-3-melodie-v1|Eine Melodie malen
    musik-3-vertiefung-antwort-v1|Ein Spiegel für Töne
    musik-3-vertiefung-begleitung-v1|Eine Melodie begleiten
    musik-3-vertiefung-ruf-v1|Teile eines Liedes
    musik-4-kanon-v1|Gemeinsam einsetzen
    musik-4-puls-v1|Ein Takt mit Lücken
    musik-4-rhythmus-v1|Ein Rhythmus unterwegs
    musik-4-vertiefung-takt-v1|Den Taktanfang hören
    musik-4-vertiefung-wald-v1|Nähe und Ferne im Klang
    musik-4-vertiefung-zeichen-v1|Eine Tonzeichnung lesen
    musik-5-begriffe-v2|Zwei Tonfolgen vergleichen
    musik-5-gruppe-v1|Betonte Schläge
    musik-5-vertiefung-dynamik-v1|Den Puls hören
    musik-5-vertiefung-noten-v1|Rhythmus auf Zeit
    musik-5-vertiefung-rondo-v1|Die Form eines Rondos
    musik-5-werte-v1|Notenwerte vergleichen
    musik-6-aufnahme-v2|Atemstellen im Lied
    musik-6-tempozahl-v2|Ein Rhythmus in zwei Rastern
    musik-6-variation-v1|Eine Melodie verwandeln
    musik-6-vertiefung-muster-v1|Zwei Muster zusammen
    musik-6-vertiefung-puls-v1|Ein anderes Tempo
    musik-6-vertiefung-vergleich-v1|Stimmen im Zusammenspiel
    gestalten-1-form-v1|Formen mit Ecken
    gestalten-1-hell-v1|Hell und dunkel
    gestalten-1-linie-v1|Eine Linie zeichnen
    gestalten-1-vertiefung-schaf-v1|Geschwungene Linien
    gestalten-1-vertiefung-schnee-v1|Punkte im Bild
    gestalten-1-vertiefung-stempel-v2|Ein Stempelbild
    gestalten-2-bildteil-v2|Die Stelle im Bild
    gestalten-2-mischung-v1|Blautöne mischen
    gestalten-2-spur-v1|Spuren entdecken
    gestalten-2-vertiefung-blatt-v1|Ein verstecktes Muster
    gestalten-2-vertiefung-fenster-v1|Blick durch ein Fenster
    gestalten-2-vertiefung-fluss-v1|Eine Spur in der Luft
    gestalten-3-davor-v1|Vorne und hinten im Bild
    gestalten-3-flaeche-v1|Ein Bild zusammensetzen
    gestalten-3-muster-v1|Ein Muster am Rand
    gestalten-3-vertiefung-igel-v1|Kurze Striche
    gestalten-3-vertiefung-schablone-v2|Arbeit mit der Schablone
    gestalten-3-vertiefung-spielzeug-v1|Die Blickrichtung
    gestalten-4-kontrast-v1|Eine Form hervorheben
    gestalten-4-kriterium-v1|Nach einer Regel zeichnen
    gestalten-4-sicht-v1|Der Blick von oben
    gestalten-4-vertiefung-felsen-v2|Spuren auf einer Fläche
    gestalten-4-vertiefung-himmel-v1|Helligkeit mischen
    gestalten-4-vertiefung-sprung-v1|Ein Sprung in Bildern
    gestalten-5-ausschnitt-v1|Der Bildrahmen
    gestalten-5-druck-v1|Buchstaben drucken
    gestalten-5-tiefe-v1|Tiefe im Bild
    gestalten-5-vertiefung-film-v1|Bilder in Bewegung
    gestalten-5-vertiefung-kulisse-v1|Eine kleine Bühne
    gestalten-5-vertiefung-negativ-v1|Eine Form und ihr Umfeld
    gestalten-6-beleg-v2|Von der Skizze zum Bild
    gestalten-6-entwurf-v1|Ein Plakat prüfen
    gestalten-6-perspektive-v2|Formen hintereinander
    gestalten-6-vertiefung-berge-v1|Räume im Bild
    gestalten-6-vertiefung-plakate-v1|Licht im Bild
    gestalten-6-vertiefung-spiegel-v2|Einen Ausschnitt wählen
    technik-1-falten-v1|Papier falten
    technik-1-rollen-v1|Rund um eine Form
    technik-1-stoff-v1|Material fühlen
    technik-1-vertiefung-band-v1|Eine Schlaufe
    technik-1-vertiefung-dose-v1|Etwas verpacken
    technik-1-vertiefung-turm-v1|Ein sicherer Stand
    technik-2-faden-v1|Muster im Band
    technik-2-plan-v1|Ein Bauplan
    technik-2-verbinden-v1|Zwei Stoffteile verbinden
    technik-2-vertiefung-bahn-v1|Eine Bahn bauen
    technik-2-vertiefung-dach-v1|Ein Wassertropfen
    technik-2-vertiefung-tasche-v1|Eine Tasche für die Karte
    technik-3-messen-v2|Die Länge eines Bandes
    technik-3-modell-v2|Eine Brücke aus Papier
    technik-3-vertiefung-bruecke-v1|Eine grosse Lücke
    technik-3-vertiefung-saum-v1|Kanten aus Stoff
    technik-3-vertiefung-webrahmen-v1|Fehler im Gewebe
    technik-3-weben-v1|Ein Webmuster
    technik-4-bewegung-v1|Zahnräder in Bewegung
    technik-4-schnitt-v1|Eine Naht planen
    technik-4-vergleich-v1|Material vergleichen
    technik-4-vertiefung-kissen-v1|Eine Öffnung planen
    technik-4-vertiefung-lasche-v1|Zwei Teile verbinden
    technik-4-vertiefung-rad-v1|Bewegung im Modell
    technik-5-massstab-v2|Verbindungen prüfen
    technik-5-muster-v2|Die Form eines Reststücks
    technik-5-protokoll-v1|Eine Probe auswerten
    technik-5-vertiefung-bank-v1|Ein stabiler Rahmen
    technik-5-vertiefung-gummi-v1|Ein Versuch mit Material
    technik-5-vertiefung-stoff-v1|Die Richtung im Muster
    technik-6-nachweis-v1|Ein Werk untersuchen
    technik-6-test-v1|Zwei Bauweisen vergleichen
    technik-6-verbrauch-v2|Die Länge einer Verbindung
    technik-6-vertiefung-flicken-v1|Einen Flicken entwerfen
    technik-6-vertiefung-verschnitt-v2|Reststücke aufteilen
    technik-6-vertiefung-wechsel-v1|Eine Reihe von Zahnrädern
    sport-1-folge-v1|Ein Tanz zum Anfang
    sport-1-punkte-v2|Am Spielfeldrand
    sport-1-richtung-v2|Der Weg des Balls
    sport-1-vertiefung-ball-v1|Um die Insel
    sport-1-vertiefung-spiegel-v1|Gegensätze im Tanz
    sport-1-vertiefung-treffer-v1|Das Ziel treffen
    sport-2-muster-v1|Pausen im Tanz
    sport-2-signal-v1|Ein Spiel mit Zeichen
    sport-2-vertiefung-fangen-v1|Rollen im Spiel
    sport-2-vertiefung-platz-v1|Einen Posten finden
    sport-2-vertiefung-trommel-v1|Bewegungen nachmachen
    sport-2-wechsel-v2|Ein Wechsel im Spiel
    sport-3-bogen-v2|Ein anderer Weg
    sport-3-spielregel-v1|Punkte für Treffer
    sport-3-staffel-v2|Eine Staffel planen
    sport-3-vertiefung-foto-v1|Einen Platz finden
    sport-3-vertiefung-pass-v1|Einen Ball zuspielen
    sport-3-vertiefung-stab-v1|Die Übergabe
    sport-4-beobachtung-v2|Eine Schrittfolge ändern
    sport-4-choreo-v1|Auf einer Linie tanzen
    sport-4-vertiefung-duett-v1|Zwei Gruppen tanzen
    sport-4-vertiefung-freilauf-v1|Frei werden im Spiel
    sport-4-vertiefung-gleichmass-v2|Zeit im Spiel
    sport-4-zeit-v1|Laufzeiten vergleichen
    sport-5-orientierung-v1|Wege auf der Karte
    sport-5-rhythmus-v2|Betonung im Tanz
    sport-5-taktik-v1|Ein Weg für den Ball
    sport-5-vertiefung-akzent-v1|Schritte zur Musik
    sport-5-vertiefung-deckung-v1|Ziele im Team schützen
    sport-5-vertiefung-route-v1|Die Karte ausrichten
    sport-6-plan-v2|Den nächsten Pass planen
    sport-6-teilung-v2|Ein Ziel auswählen
    sport-6-vergleich-v1|Ergebnisse vergleichen
    sport-6-vertiefung-felder-v1|Spielzeit am Ball
    sport-6-vertiefung-folge-v1|Ein Bild wird zum Tanz
    sport-6-vertiefung-linienball-v1|Die Grenze im Ziel
    englisch-3-farbe-v1|Farben und Dinge
    englisch-3-food-zusatz|Was ich mag
    englisch-3-gruss-v1|Begrüssung und Abschied
    englisch-3-move-zusatz|Bewegungen verstehen
    englisch-3-name-zusatz|Mich vorstellen
    englisch-3-tiere-v1|Tiere entdecken
    englisch-4-bag-zusatz|Im Schulsack
    englisch-4-can-zusatz|Was ich kann
    englisch-4-lage-v1|Den Stift suchen
    englisch-4-weather-zusatz|Das Wetter
    englisch-4-wunsch-v1|Etwas bestellen
    englisch-4-zahl-v1|Ähnliche Zahlwörter
    englisch-5-days-zusatz|Meine Woche
    englisch-5-help-zusatz|Fragen im Unterricht
    englisch-5-sports-zusatz|Gemeinsam spielen
    englisch-5-uhr-v1|Die Uhrzeit
    englisch-5-vergleich-v1|Dinge vergleichen
    englisch-5-weg-v1|Eine Wegbeschreibung
    englisch-6-ausnahme-v1|Eine Ausnahme erkennen
    englisch-6-because-zusatz|Nach Gründen fragen
    englisch-6-einladung-v1|Eine Nachricht erzählen
    englisch-6-plan-zusatz|Mein Wochenende
    englisch-6-request-zusatz|Etwas ausleihen
    englisch-6-zeitfolge-v1|Ein Erlebnis ordnen
    franzoesisch-3-animaux-zusatz|Ein Tier entdecken
    franzoesisch-3-corps-zusatz|Mein Körper
    franzoesisch-3-familie-v1|Meine Familie
    franzoesisch-3-farbe-v1|Farben und Dinge
    franzoesisch-3-gruss-v1|Begrüssung und Abschied
    franzoesisch-3-prenom-zusatz|Nach dem Namen fragen
    franzoesisch-4-ecole-zusatz|Im Klassenzimmer
    franzoesisch-4-gout-zusatz|Was ich gerne esse
    franzoesisch-4-monat-v1|Die Monate
    franzoesisch-4-ort-v1|Rund um die Tür
    franzoesisch-4-semaine-zusatz|Die Wochentage
    franzoesisch-4-snack-v1|Auf dem Markt
    franzoesisch-5-aide-zusatz|Um Hilfe bitten
    franzoesisch-5-einladung-v1|Eine Einladung
    franzoesisch-5-menge-v1|Zahlen auf Reisen
    franzoesisch-5-mon-zusatz|Meine und deine Sachen
    franzoesisch-5-ville-zusatz|Mein Wohnort
    franzoesisch-5-weg-v1|Der Schulweg
    franzoesisch-6-folge-v1|Eine Reihenfolge ändern
    franzoesisch-6-meteo-zusatz|Das Wetter erraten
    franzoesisch-6-projet-zusatz|Meine Pläne
    franzoesisch-6-raison-zusatz|Einen Grund nennen
    franzoesisch-6-verneinung-v1|Eine Zugmeldung verstehen
    franzoesisch-6-verschoben-v1|Einen Termin verschieben
    """#
}
