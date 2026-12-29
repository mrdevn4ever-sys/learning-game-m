import Foundation

/// Die Beobachtung ist ein vorgegebenes Stück der Geschichte.
/// Daraus folgt keine Aussage über einen selbst ausgeführten Versuch.
public struct Forscherfall: Decodable, Sendable, Identifiable, Equatable {
    public let id, code, titel, ziel, vorwissen, einstieg, frage: String
    public let klasse, passend, grund, folgeindex: Int
    public let vermutungen, gruende, folgeideen: [String]
    public let beobachtung, hilfe, darstellung, erklaerung, folgefrage, folgegrund, grenze: String

    public var fach: Reisefach {
        if code.hasPrefix("NMG.") { return .nmg }
        if code.hasPrefix("MI.") { return .informatik }
        return .deutsch
    }
    public var vorgriff: Bool { code.hasPrefix("MI.2.") && (3...4).contains(klasse) }
    public static let alle = (try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8))) ?? []

    public static func auswahl(_ fach: Reisefach, klasse: Int, kanton: Reisekanton) -> [Self] {
        guard kanton.fächer(stufe: klasse).contains(fach) else { return [] }
        return alle.filter { $0.klasse == klasse && $0.fach == fach }
    }
}

public struct Forscherrunde: Sendable, Equatable {
    public enum Schritt: Sendable { case vermuten, beobachten, vergleichen, übertragen, rückblick }
    public enum Spur: Sendable {
        case ohneVermutung, beibehalten, geändert, nachErklärung
        public var text: String {
            switch self {
            case .ohneVermutung: "Beim Aufdecken war keine Vermutung ausgewählt."
            case .beibehalten: "Nach dem Aufdecken hast du deine Vermutung beibehalten."
            case .geändert: "Nach dem Aufdecken hast du eine andere Idee gewählt. Die Erklärung war noch zu."
            case .nachErklärung: "Die Erklärung war vor deinem Vergleich schon offen."
            }
        }
    }
    public enum Abgleich: Sendable {
        case beides, nurIdee, nurGrund, offen
        public var text: String {
            switch self {
            case .beides: "Deine Idee und der gewählte Grund passen zusammen zur neuen Spur."
            case .nurIdee: "Die Idee passt. Welcher Grund spricht gerade für diese Idee?"
            case .nurGrund: "Der gewählte Grund ist wichtig. Welche der drei Ideen stützt er?"
            case .offen: "Schau noch einmal auf die neue Spur. Was erfährst du erst beim Aufdecken?"
            }
        }
    }
    public struct Vergleich: Equatable, Sendable {
        public let idee, grund, hilfen: Int
        public let spur: Spur
        public let abgleich: Abgleich
        public let nachRückmeldung: Bool

        public var hilfetext: String {
            switch hilfen {
            case 0: "Vor diesem Vergleich war kein Tipp offen."
            case 1: "Vor diesem Vergleich war der Tipp offen."
            default: "Vor diesem Vergleich waren zwei Hilfen offen. Du konntest den Tipp und den anderen Weg sehen."
            }
        }
    }

    public let fall: Forscherfall
    public private(set) var schritt: Schritt = .vermuten
    public private(set) var vermutung: Int?
    public private(set) var idee: Int?
    public private(set) var grund: Int?
    public private(set) var hilfen = 0
    public private(set) var erklärt = false
    public private(set) var erster: Vergleich?
    public private(set) var letzter: Vergleich?
    public private(set) var folge: Int?
    public private(set) var folgeErklärt = false

    public init(_ fall: Forscherfall) { self.fall = fall }

    public mutating func vermuten(_ wahl: Int?) {
        guard schritt == .vermuten else { return }
        if let wahl, !fall.vermutungen.indices.contains(wahl) { return }
        vermutung = wahl
    }

    public mutating func aufdecken() {
        guard schritt == .vermuten else { return }
        schritt = .beobachten
    }

    public mutating func deuten(_ wahl: Int) {
        guard schritt == .beobachten, fall.vermutungen.indices.contains(wahl) else { return }
        idee = wahl
    }

    public mutating func begründen(_ wahl: Int) {
        guard schritt == .beobachten, fall.gruende.indices.contains(wahl) else { return }
        grund = wahl
    }

    public mutating func helfen() {
        guard schritt == .beobachten else { return }
        hilfen = min(2, hilfen + 1)
    }

    public mutating func erklären() {
        if schritt == .beobachten || schritt == .vergleichen { erklärt = true }
        if schritt == .übertragen { folgeErklärt = true }
    }

    public mutating func vergleichen() {
        guard schritt == .beobachten, let idee, let grund else { return }
        let abgleich: Abgleich = switch (idee == fall.passend, grund == fall.grund) {
        case (true, true): .beides
        case (true, false): .nurIdee
        case (false, true): .nurGrund
        case (false, false): .offen
        }
        let spur: Spur
        if erklärt { spur = .nachErklärung }
        else if let vermutung { spur = vermutung == idee ? .beibehalten : .geändert }
        else { spur = .ohneVermutung }
        let vergleich = Vergleich(idee: idee, grund: grund, hilfen: hilfen,
                                  spur: spur, abgleich: abgleich, nachRückmeldung: erster != nil)
        if erster == nil { erster = vergleich }
        letzter = vergleich
        schritt = .vergleichen
    }

    /// Die zur Rückmeldung passende Stütze wird sichtbar. Das Kind
    /// entscheidet neu. Der frühere Vergleich bleibt unverändert.
    public mutating func überdenken() {
        guard schritt == .vergleichen, let letzter else { return }
        if letzter.abgleich == .offen { hilfen = 2 }
        else if letzter.abgleich != .beides { hilfen = max(1, hilfen) }
        idee = nil
        grund = nil
        schritt = .beobachten
    }

    public mutating func weiter() {
        guard schritt == .vergleichen else { return }
        schritt = .übertragen
    }

    public mutating func übertragen(_ wahl: Int) {
        guard schritt == .übertragen, fall.folgeideen.indices.contains(wahl) else { return }
        folge = wahl
        schritt = .rückblick
    }
}


/// Nach der zweiten Geschichte. Die Wahl gehört weder in den ersten
/// Vergleich noch in den Wiederholungsplan.
public struct Forscherprobe: Sendable, Equatable {
    public let frage, auftrag: String
    public let angebote: [String]
    private let passend: Int
    private let lenkung, begründung: String
    public private(set) var wahl: Int?
    public private(set) var tippOffen = false
    public private(set) var geprüft = false
    public private(set) var nochmals = false

    public var tipp: String? { tippOffen && !geprüft ? lenkung : nil }
    public var stimmt: Bool { geprüft && wahl == passend }
    public var hinweis: String? {
        guard geprüft else { return nil }
        guard stimmt else { return "Schau noch einmal hin. " + lenkung }
        let anfang = nochmals ? "Jetzt passt es. " : "Das passt. "
        return anfang + begründung
    }

    public mutating func wählen(_ i: Int) {
        guard !geprüft && angebote.indices.contains(i) else { return }
        wahl = i
    }

    public mutating func helfen() {
        guard !geprüft else { return }
        tippOffen = true
    }

    public mutating func prüfen() {
        guard wahl != nil && !geprüft else { return }
        geprüft = true
    }

    public mutating func erneut() {
        guard geprüft && !stimmt else { return }
        wahl = nil
        geprüft = false
        nochmals = true
        tippOffen = true
    }

    public init?(_ runde: Forscherrunde, vertauscht: Bool) {
        guard runde.schritt == .rückblick, let erster = runde.erster, let folge = runde.folge,
              let zeile = Self.inhalte[runde.fall.id], zeile.count == 5, zeile[1] != zeile[2] else { return nil }
        frage = zeile[0]
        angebote = vertauscht ? [zeile[2], zeile[1]] : [zeile[1], zeile[2]]
        passend = vertauscht ? 1 : 0
        lenkung = zeile[3]
        begründung = zeile[4]
        switch erster.abgleich {
        case .offen: auftrag = "Lies die Frage noch einmal. Was genau willst du herausfinden?"
        case .nurIdee: auftrag = "Ergänze beim Prüfen jeder Möglichkeit den Satz «Das passt, weil …»."
        case .nurGrund: auftrag = "Was erfährst du aus jedem Hinweis? Vergleiche das mit der Frage."
        case .beides:
            if folge != runde.fall.folgeindex || runde.folgeErklärt {
                auftrag = "Was ist diesmal anders? Benutze nur die Angaben in der neuen Aufgabe."
            } else if erster.hilfen > 0 || erster.spur == .nachErklärung {
                auftrag = "Vermute erst selbst, worauf es ankommt. Dann kannst du den Tipp öffnen."
            } else {
                auftrag = "Erkläre auch, was du aus dem anderen Hinweis erfährst und was offenbleibt."
            }
        }
    }

    // Schlüssel sind die stabilen Fallkennungen. Die Tabelle enthält keine Kinderdaten.
    private static let inhalte: [String: [String]] = {
        let text = #"""
        {
         "deutsch-1-tor-forschen-v1": [
          "Am Brunnen sitzt eine Katze. Im Märchen könnte sie ein verzauberter Prinz sein. Was spricht dafür?",
          "Sie trägt einen Ring und ruft «Ich war der Königssohn!»",
          "Sie trinkt aus dem Brunnen im Schlosshof.",
          "Was erzählt die Katze selbst?",
          "Die Katze spricht und nennt sich Königssohn. Am Brunnen könnte auch eine ganz gewöhnliche Katze trinken."
         ],
         "deutsch-1-buchteam-forschen-v1": [
          "Auf einem Buch steht Lio. Hat Lio die Geschichte geschrieben? Welche Zeile zeigt es?",
          "Die Geschichte ist von Lio.",
          "Lio hat den Umschlag gemalt.",
          "Wer hat die Wörter erfunden?",
          "«Die Geschichte ist von Lio» nennt den Verfasser. Wer den Umschlag malt, macht das Bild. Das kann jemand anderes sein."
         ],
         "deutsch-2-sternenfaden-forschen-v1": [
          "Ein Riese will den Weg ins Tal auch im Dunkeln finden. Was verrät seinen Plan?",
          "An jeder Abzweigung hängt er eine leuchtende Laterne auf.",
          "Er trägt eine Laterne aus Gold mit sich.",
          "Achte darauf, wo der Riese etwas zurücklässt.",
          "Die Lichter markieren jede Abzweigung. Das Gold verrät nur, woraus die Laterne besteht."
         ],
         "deutsch-2-igelprobe-forschen-v1": [
          "Eine Maus ist rücksichtsvoll. Woran merkst du das am besten?",
          "Sie stellt die trommelnde Band weiter weg vom schlafenden Frosch.",
          "Sie läuft ganz leise durch den leeren Keller.",
          "Wer hat etwas vom Verhalten der Maus?",
          "Die Maus sorgt dafür, dass der Frosch weiterschlafen kann. Warum sie im Keller leise ist, wissen wir nicht."
         ],
         "deutsch-3-blickwinkel-forschen-v1": [
          "Beim Fest ist nur ein Kind im Ballon. Alle anderen bleiben unten. Welcher Satz zeigt, dass das Kind im Ballon erzählt?",
          "«Unser Schulhaus wird unter mir immer kleiner.»",
          "«Der Ballon steigt über den Kirchturm.»",
          "Wo ist das Ich im Verhältnis zum Schulhaus?",
          "«Unter mir» und das kleiner werdende Schulhaus zeigen den Blick von oben. Auch vom Boden aus sieht man den Ballon steigen."
         ],
         "deutsch-3-probe-forschen-v1": [
          "Ein Stück Papier stammt wohl aus einer Spielanleitung. Was ist der stärkere Hinweis?",
          "«Wer eine Sechs würfelt, darf nochmals ziehen.»",
          "«Die Tante bringt einen grünen Würfel mit.»",
          "Was sagt dir, wie du spielen sollst?",
          "Eine Spielregel verknüpft den Wurf mit der erlaubten Handlung. Der Satz über die Tante könnte auch eine Geschichte beginnen."
         ],
         "deutsch-4-stimmung-forschen-v1": [
          "In einer Erzählung wird die Stimmung unheimlich. Welche Zeile trägt dazu besonders bei?",
          "«Hinter der verriegelten Tür flüsterte jemand meinen Namen.»",
          "«Hinter der grünen Tür war eine Treppe.»",
          "Bei welcher Zeile fragst du dich, wer da sein kann?",
          "Das Flüstern hinter der verschlossenen Tür lässt die Gefahr offen. Die andere Zeile beschreibt nur den Ort der Treppe."
         ],
         "deutsch-4-zettel-forschen-v1": [
          "In der Kurzfassung heisst es «Dank dem Wind kam der Brief doch noch an.» Welche Stelle trägt diese Wendung?",
          "Eine Böe schob den Brief unter der Tür ins Haus.",
          "Beim Einpacken raschelten draussen die Blätter.",
          "Suche das Ereignis, das den Weg des Briefs ändert.",
          "Die Böe befördert den Brief direkt ins Haus. Das Rascheln zeigt zwar Wind, aber keinen Zusammenhang mit der Zustellung."
         ],
         "deutsch-5-spieluhr-forschen-v1": [
          "Im Konzertbericht steht, Jo habe vor Aufregung den Einsatz verpasst. Was stützt gerade diese Deutung?",
          "«Vor Lampenfieber konnte ich die ersten Takte nicht mitzählen», dachte Jo.",
          "Jo begann erst beim zweiten Refrain zu singen.",
          "Welche Stelle verrät den Grund und nicht nur das Ergebnis?",
          "Jos Gedanke nennt das Lampenfieber und seine Wirkung. Ein später Gesangsbeginn könnte auch vorgesehen gewesen sein."
         ],
         "deutsch-5-eis-forschen-v1": [
          "In «Endlich war das Eis gebrochen» ist das Eis bildlich gemeint. Welche Fortsetzung spricht dafür?",
          "Bald redeten auch die schüchternen Gäste miteinander.",
          "Am Rand der Eisbahn gingen die Lampen an.",
          "Geht es um gefrorenes Wasser oder um das Miteinander?",
          "Das Gespräch zeigt, dass die anfängliche Scheu verschwunden ist. Die Beleuchtung einer Eisbahn erklärt den Ausdruck nicht."
         ],
         "deutsch-6-fenster-forschen-v1": [
          "Ari schliesst das Fenster. Es könnte zu laut oder zu kalt sein. Bei welcher Textstelle bleiben beide Deutungen möglich?",
          "«So ist es besser», sagt Ari und setzt sich wieder.",
          "«Endlich höre ich den Vortrag trotz der Baustelle», sagt Ari.",
          "Lies beide Sätze mit beiden möglichen Gründen. Wo passen noch beide?",
          "«Besser» passt zu beiden Gründen. Der andere Satz verbindet das Schliessen mit dem Hören und stützt die Deutung mit dem Lärm."
         ],
         "deutsch-6-satzkette-forschen-v1": [
          "«Hinter dem Haus liegt ein See. Ein See spiegelt einen Turm.» Welche Fortsetzung zeigt dieselbe Satzkette?",
          "Ein Turm ragt aus dem Nebel.",
          "Hinter dem Haus steht ein Turm.",
          "Vergleiche das Ende eines Satzes mit dem Beginn des nächsten.",
          "Der nächste Satz beginnt wieder mit dem zuletzt genannten Gegenstand. «Hinter dem Haus» wiederholt nur einen früheren Satzanfang."
         ],
         "nmg-1-fruchtteller-forschen-v1": [
          "In einen Korb sollen nur Früchte mit gelber Schale. Welche zwei passen?",
          "Eine gelbe Birne und eine gelbe Banane.",
          "Ein grüner Apfel und eine gelbe Birne.",
          "Schau bei jeder Frucht auf die Farbe aussen.",
          "Birne und Banane sind hier beide gelb. Beim anderen Paar ist die Schale des Apfels grün."
         ],
         "nmg-1-badfahrt-forschen-v1": [
          "Eli und Kim fahren beide ein Stück mit dem Tram. Welche Notiz zeigt das?",
          "Eli nimmt Tram und Bus. Kim nimmt Zug und Tram.",
          "Eli und Kim warten am gleichen Platz.",
          "Suche das Wort Tram bei beiden Kindern.",
          "In beiden Fahrten kommt das Tram vor. Am gleichen Platz können Kinder auch auf verschiedene Fahrzeuge warten."
         ],
         "nmg-2-morgenkreis-forschen-v1": [
          "Jeden Morgen begrüsst die Klasse den Stoffbären gleich. Was zeigt die Wiederholung an allen drei Tagen?",
          "Am Montag, Dienstag und Mittwoch winken alle dem Bären.",
          "Am Montag singen alle für den Bären zwei Lieder.",
          "An wie vielen Tagen passiert das Gleiche?",
          "Das Winken kommt an allen drei Tagen vor. Die zwei Lieder hören wir nur an einem Tag."
         ],
         "nmg-2-hoerspiel-forschen-v1": [
          "In der Hörgeschichte klappert es. Rad und Wagen stehen im Hof. Was spricht stärker für den Wagen als Quelle?",
          "Nur der Wagen rollt weiter. Es klappert noch. Beim Anhalten wird es still.",
          "Das Rad und der Wagen fahren oft zusammen los.",
          "Wann beginnt und wann endet das Geräusch?",
          "Das Klappern folgt hier allein dem Wagen. Wenn beide losfahren, weisst du noch nicht, welcher von beiden klappert."
         ],
         "nmg-3-marktspiel-forschen-v1": [
          "Auf dem Tauschfest verbindet ein Bon zwei Geschäfte. Welche Beobachtung zeigt das?",
          "Lin erhält für ein Heft einen Bon und gibt diesen für ein Spiel aus.",
          "Lin tauscht ein Heft gegen ein Spiel. Ein Bon liegt daneben.",
          "Verfolge denselben Bon von Hand zu Hand.",
          "Lin erhält den Bon beim ersten Tausch und bezahlt damit beim zweiten. Ein Bon auf dem Tisch könnte unbenutzt bleiben."
         ],
         "nmg-3-hecke-forschen-v1": [
          "Auf der Wiese holt eine Hummel Nahrung direkt aus einer Blüte. Welche Beobachtung spricht am deutlichsten dafür?",
          "Die Hummel steckt den Rüssel hinein und saugt Nektar.",
          "Die Hummel sitzt auf einem Blatt neben der Blüte.",
          "Was muss man sehen, um eine Nahrungsquelle zu erkennen?",
          "Das Saugen zeigt die direkte Aufnahme von Nektar. Ein Sitzplatz neben der Blüte kann auch nur ein Ruheplatz sein."
         ],
         "nmg-4-magnetprobe-forschen-v1": [
          "Zwei Büroklammern starten gleich weit von einem festen Magneten entfernt. Was belegt, dass sich die rote Klammer weiter auf ihn zubewegt hat?",
          "Rot rückt von 6 auf 1 cm, Blau von 6 auf 4 cm.",
          "Die rote Klammer ist länger und liegt am Schluss bei 1 cm.",
          "Vergleiche bei beiden den Abstand vorher und nachher.",
          "Rot rückt 5 cm vor, Blau 2 cm. Die Länge der roten Klammer und ihr Endpunkt allein sagen nichts über den Weg der blauen aus."
         ],
         "nmg-4-zeitband-forschen-v1": [
          "In einer erfundenen Familie ist Ria 1982 geboren und Elin 2010. Der erste Umzug lag dazwischen. Welcher Eintrag belegt das?",
          "Der erste Umzug war im Sommer 1999.",
          "Die Familie wohnte 2013 in einem anderen Haus.",
          "Welche Jahreszahl liegt sicher nach 1982 und vor 2010?",
          "1999 liegt zwischen den Geburten und gehört direkt zum Umzug. Der Wohnort 2013 sagt nicht, wann die Familie umgezogen ist."
         ],
         "nmg-5-energiekette-forschen-v1": [
          "In einem Modellversuch soll ein Dynamo Bewegung in elektrische Energie umwandeln. Was stützt die Vermutung?",
          "Nur wenn sich das Rad dreht, zeigt das angeschlossene Messgerät eine Spannung an.",
          "Beim Drehen des Rads ist ein Surren zu hören.",
          "Welcher Hinweis betrifft die elektrische Seite des Modells?",
          "Das Messgerät zeigt eine elektrische Wirkung beim Drehen. Auch ein Rad ohne Stromerzeugung kann surren."
         ],
         "nmg-5-uferplan-forschen-v1": [
          "Eine Wiese wurde durch einen Platz ersetzt. Welcher Planvergleich spricht dafür?",
          "Auf den Plänen von 2001 und 2021 ist dieselbe Fläche zuerst Wiese, dann Platz.",
          "Auf dem Plan von 2021 liegen Platz und Wiese nebeneinander.",
          "Kannst du dieselbe Stelle zu zwei Zeitpunkten verfolgen?",
          "Die beiden Pläne zeigen an derselben Stelle eine Änderung. Benachbarte Flächen in einem einzigen Jahr zeigen keine zeitliche Abfolge."
         ],
         "nmg-6-gemeindeteams-forschen-v1": [
          "Im Modelldorf vergibt das Raumteam Säle. Das Technikteam installiert Mikrofone. Für eine Lesung müssen beide mitwirken. Was macht die Abstimmung nötig?",
          "Der Saal ist noch offen. Der Anschluss für die Mikrofone hängt vom gewählten Saal ab.",
          "Beide Teams haben am Montag ihre Sitzung im gleichen Gebäude.",
          "Welche Entscheidung muss vor der anderen fallen?",
          "Das Technikteam muss den Saal kennen, bevor es den Anschluss plant. Der gemeinsame Sitzungsort sagt nichts über die Abhängigkeit der Aufgaben."
         ],
         "nmg-6-lesezeit-forschen-v1": [
          "Zwei Kinder möchten zusammen bauen. Mia kann nur von 14 bis 15 Uhr, Tim erst ab 15 Uhr. Welche Angabe zeigt, warum ein freier Raum allein nicht reicht?",
          "Es gibt keine gemeinsame Zeitspanne zum Bauen.",
          "Im Raum stehen zwei Werkbänke mit genügend Material.",
          "Prüfe, wann beide gleichzeitig arbeiten könnten.",
          "Wenn Tim anfangen kann, muss Mia schon gehen. Zwei Arbeitsplätze lösen das Zeitproblem nicht."
         ],
         "informatik-1-fuchsfest-forschen-v1": [
          "Die Einladung zeigt einen Wald. Das Fest ist aber auf dem Schulplatz. Was zeigt dir den Ort?",
          "Auf der Karte steht «Wir feiern auf dem Schulplatz.»",
          "Auf dem Bild steht ein Baum neben einer Schule.",
          "Wo steht, wohin du gehen sollst?",
          "Der Satz nennt den Schulplatz. Ein Baum auf einem Bild kann auch nur Schmuck sein."
         ],
         "informatik-1-hasen-forschen-v1": [
          "Der Käfer startet auf Feld 1. Er geht ein Feld vor und wartet dann. Welcher Weg passt?",
          "Von 1 auf 2. Dann bleibt er auf 2.",
          "Von 1 auf 2. Dann geht er auf 3.",
          "Was macht der Käfer beim Warten?",
          "Nur der erste Befehl bewegt den Käfer. Ein zweiter Schritt auf Feld 3 wäre zu viel."
         ],
         "informatik-2-bildzeile-forschen-v1": [
          "Dein Foto zeigt zwei rote Boote im Wasser. Am Rand hast du ein blaues Boot dazu gemalt. Welche Zeile beschreibt nur das Foto?",
          "Zwei rote Boote schwimmen im Wasser.",
          "Drei bunte Boote schwimmen im Wasser.",
          "Was war vor dem Malen schon zu sehen?",
          "Auf dem Foto sind nur die zwei roten Boote. Das blaue Boot hast du später ergänzt."
         ],
         "informatik-2-bildermappe-forschen-v1": [
          "Du suchst die Datei «Mond». Was zeigt dir sicher, dass du im Ordner «Nacht» suchen sollst?",
          "Neben «Mond» steht «Gespeichert in Nacht».",
          "Der Mond ist oft nachts zu sehen.",
          "Vergleiche den Bildinhalt mit der Angabe zum Speichern.",
          "Der Speicherort nennt den Ordner. Ein Bild vom Mond könnte auch bei «Bilder» liegen."
         ],
         "informatik-3-radioblitz-forschen-v1": [
          "Die Klasse behauptet, ihr Podcast informiert und unterhält. Welcher Ausschnitt zeigt beides am besten?",
          "Eine Quatschfigur erzählt einen Witz und nennt danach die Öffnungszeit der Bücherei.",
          "Zwei Kinder tragen mit verschiedenen Stimmen das Wochenprogramm vor.",
          "Was erfährst du und was soll dich zum Lachen bringen?",
          "Der Witz soll unterhalten, die Öffnungszeit informiert. Verschiedene Stimmen beim Vorlesen belegen allein noch keinen unterhaltenden Teil."
         ],
         "informatik-3-saatband-forschen-v1": [
          "Ein Roboter prüft jedes Paket und dreht nur Pakete mit Pfeil um. Welche Beobachtung unterscheidet ihn von einem Roboter, der alle umdreht?",
          "Ein Paket ohne Pfeil fährt unverändert durch.",
          "Ein Paket mit Pfeil wird umgedreht.",
          "Bei welchem Paket müssten die Roboter etwas Verschiedenes tun?",
          "Nur beim Paket ohne Pfeil unterscheiden sich die Regeln. Das Paket mit Pfeil drehen beide um."
         ],
         "informatik-4-badifest-forschen-v1": [
          "Die Lesung am Freitag wurde verlegt. Welche Quelle belegt am besten, dass sie jetzt im Werkraum stattfindet?",
          "Die heutige Korrektur der Schule nennt den Freitag und den Werkraum.",
          "Im Wochenplan vom letzten Monat ist am Freitag eine Bastelstunde im Werkraum.",
          "Prüfe Anlass, Datum und letzte Änderung.",
          "Die Korrektur bezieht sich auf die verlegte Lesung. Der ältere Plan nennt zwar Raum und Wochentag, aber einen anderen Anlass."
         ],
         "informatik-4-lichtspur-forschen-v1": [
          "Ein Automat hat bisher zwei Punkte angezeigt. Er könnte stets zwei zeigen oder die gewürfelte Zahl übernehmen. Welcher Test unterscheidet die Regeln?",
          "Eine Fünf würfeln und die Anzeige prüfen.",
          "Noch einmal eine Zwei würfeln und die Anzeige prüfen.",
          "Bei welcher Eingabe erwarten die Regeln verschiedene Ausgaben?",
          "Bei einer Fünf erscheint je nach Regel zwei oder fünf. Bei einer Zwei liefern beide Regeln genau dasselbe."
         ],
         "informatik-5-teichseite-forschen-v1": [
          "Du darfst Noras Foto aus dem «Bergheft» vom Mai verwenden. Du schreibst den Bildtitel selbst. Welche Angabe trennt die Beiträge?",
          "Foto von Nora aus dem «Bergheft» vom Mai, Titel von mir.",
          "Foto und Titel aus dem «Bergheft» vom Mai.",
          "Wann kam der Bildtitel dazu und von wem stammt das Foto?",
          "Die Angabe mit Nora nennt die Fotografin, die Quelle und deinen eigenen Beitrag. Der Titel ist neu und stammt nicht aus dem Heft."
         ],
         "informatik-5-suchkarten-forschen-v1": [
          "Suche A liest nur Überschriften, B zusätzlich den Text. Welche Karte zeigt bei der Suche nach «Insel» einen Unterschied?",
          "Titel «Ferien», Text «Fahrt zur Insel».",
          "Titel «Insel», Text «Fahrt mit dem Boot».",
          "An welcher Stelle liest nur eine der beiden Suchen mit?",
          "Steht «Insel» nur im Text, findet nur B die Karte. Steht es in der Überschrift, finden sie beide."
         ],
         "informatik-6-plakatprobe-forschen-v1": [
          "Ein Diagramm beginnt bei null. Für 10 Stimmen sind 2 Kästchen eingezeichnet, für 30 Stimmen 4 Kästchen. Welche Prüfung zeigt den Fehler?",
          "30 ist dreimal so viel wie 10. Der zweite Balken müsste 6 Kästchen lang sein.",
          "Der Balken für 30 Stimmen ist länger als der Balken für 10 Stimmen.",
          "Prüfe, wie viele Stimmen ein Kästchen jeweils bedeutet.",
          "Bei 5 Stimmen pro Kästchen braucht es 6 Kästchen für 30 Stimmen. Länger allein genügt nicht für das richtige Verhältnis."
         ],
         "informatik-6-paketband-forschen-v1": [
          "Ein Spiel gibt ab 12 Punkten einen Stern. Ein Programm prüft «mehr als 12», das andere «mindestens 12». Welcher Test deckt den Fehler auf?",
          "Genau 12 Punkte eingeben und prüfen, ob der Stern erscheint.",
          "13 Punkte eingeben und prüfen, ob der Stern erscheint.",
          "Suche die Zahl, die nur eine der beiden Regeln einschliesst.",
          "Bei genau 12 Punkten muss der Stern erscheinen. Das schafft nur «mindestens 12». Bei 13 Punkten zeigen beide Programme einen Stern."
         ],
         "spur-1-1-v1": [
          "Die Ente bringt die Karte zum Frosch. Dann bringt der Frosch sie zur Ente. Woran siehst du, dass sie die Rollen getauscht haben?",
          "Die Ente bringt die Karte und bekommt sie später.",
          "Die Karte geht zweimal über den Teich.",
          "Wer gibt die Karte ab? Wer nimmt sie an?",
          "Die Ente gibt erst und nimmt dann. Beim Frosch ist es umgekehrt. Die Zahl der Wege sagt nur, wie oft die Karte reist."
         ],
         "spur-1-2-v1": [
          "Beim Abschied winkt das Bärenkind. Es sagt «Jetzt mag ich keine Umarmung.» Was spricht am stärksten dafür, ihm zu winken?",
          "Es winkt selbst und möchte jetzt nicht umarmt werden.",
          "Es hat die anderen beim Ankommen umarmt.",
          "Was zeigt das Bärenkind jetzt?",
          "Es zeigt und sagt, was es jetzt mag. Mit einem Winken bleibt genug Platz. Beim Abschied darf es etwas anderes wollen als bei der Begrüssung."
         ],
         "spur-1-3-v1": [
          "Im Bauklub will Kim zeigen, wie genau sie nach Plan bauen kann. Sami zeichnet die Pläne. Welche Spur spricht stärker für Kims Können?",
          "Auf Kims Modell stehen alle sechs Türme genau an den eingezeichneten Stellen.",
          "Auf Samis Plan sind die sechs Türme mit dem Lineal gezeichnet.",
          "Was kannst du am fertigen Bauwerk prüfen?",
          "Die Standorte im Modell stimmen mit dem Plan überein. Die geraden Striche zeigen, wie Sami gezeichnet hat. Über Kims Bauwerk sagen sie wenig."
         ],
         "spur-1-4-v1": [
          "Im ersten Logbuch steht «Ich fahre mit dem Boot zur Insel.» Im zweiten steht «Heute schwimme ich zur Insel.» Welche Notiz zeigt am besten, was wechselt und was bleibt?",
          "Ich komme nun schwimmend statt mit dem Boot zur selben Insel.",
          "Ich schwimme heute zu der Insel, die ich erreichen will.",
          "Vergleiche mein Ziel und meinen Weg an beiden Tagen.",
          "Die Insel bleibt mein Ziel. Früher fuhr ich, heute schwimme ich. Der Satz über meinen heutigen Wunsch lässt den ersten Weg offen."
         ],
         "spur-1-5-v1": [
          "Jan sammelt gern Vogellaute. Er möchte zum ersten Mal selbst ein Spiel leiten. Was spricht am stärksten dafür, beim Schulfest ein Geräuscheraten anzubieten?",
          "Jan kann seine Aufnahmen vorspielen und die Raterunde selbst leiten.",
          "Jan kann bis zum Fest noch mehr verschiedene Vogelrufe aufnehmen.",
          "Was tut Jan schon gern? Was möchte er neu versuchen?",
          "In der Raterunde nutzt Jan seine Sammlung und übernimmt die Spielleitung. Weitere Aufnahmen vergrössern bloss die Sammlung."
         ],
         "spur-1-6-v1": [
          "Ein Sportladen wirbt mit «Alle Kinder im Skiklub wollen rote Helme». Welcher Hinweis spricht stärker gegen diese Behauptung?",
          "Ein Kind aus dem Klub sagt «Ich will lieber einen blauen Helm als einen roten.»",
          "Beim Training tragen mehrere Kinder aus dem Klub geliehene blaue Helme.",
          "Worum geht es in der Werbung, um das Tragen oder um den eigenen Wunsch?",
          "Der Wunsch dieses einen Kindes genügt als Gegenbeispiel zu «alle». Wer einen blauen Helm ausleiht, hätte vielleicht lieber einen roten."
         ],
         "spur-2-1-v1": [
          "Auf dem Bild siehst du eine Eidechse und einen Stein. Welcher Hinweis zeigt besser, dass der Stein ihr als Ruheplatz dient?",
          "Die Eidechse ruht oben auf dem Stein.",
          "Der Stein liegt mitten in der Sonne.",
          "Wo liegt der Bauch der Eidechse?",
          "Die Eidechse liegt auf dem Stein. So nutzt sie ihn als Platz zum Ruhen. Auch auf einen leeren Stein kann die Sonne scheinen."
         ],
         "spur-2-2-v1": [
          "Zwei Vögel sind auf einer Karte gemalt. Beide haben einen gelben Schnabel. Einer hat lange Beine, der andere kurze. Welcher Vergleich zeigt am besten, was gleich und was anders ist?",
          "Die Schnäbel sind gleich gelb, die Beine verschieden lang.",
          "Beide Vögel haben gelbe Schnäbel und stehen auf zwei Beinen.",
          "Schau zuerst auf die Farbe und dann auf die Länge.",
          "Gelb ist bei beiden gleich. Lang und kurz zeigen den Unterschied. Wenn du nur die Beine zählst, erfährst du nichts über ihre Länge."
         ],
         "spur-2-3-v1": [
          "Im Planspiel bekommt der Schulgarten einen Sitzplatz. Die jungen Kräuter sollen frei bleiben. Was zeigt am besten, dass der Platz am Tor passt?",
          "Alle Bänke stehen auf Kies. Auch der Weg zum Sitzplatz verläuft ganz auf Kies.",
          "Die Bank am Tor ist kürzer als die Bank auf dem Pausenplatz.",
          "Wo stehen die Bänke und wo gehen die Kinder durch?",
          "Sitzen und Hinlaufen sind auf dem Kies möglich. Die Kräuter bleiben frei. Auch eine kurze Bank könnte mitten auf den Kräutern stehen."
         ],
         "spur-2-4-v1": [
          "Der älteste Ring einer Baumscheibe entstand vor 90 Jahren, eine Narbe vor 35 Jahren. Was belegt am besten, wie lange der Baum bis zur Narbe schon gewachsen war?",
          "Zwischen den beiden Zeitmarken liegen 90 minus 35, also 55 Jahre.",
          "Die Narbe ist 35 Jahre alt und liegt weiter aussen als der älteste Ring.",
          "Zeichne beide Marken auf einer Linie mit dem Ende «heute» ein.",
          "55 Jahre trennen die beiden Ereignisse. Die Lage der Narbe zeigt die Reihenfolge. Die 35 Jahre zählen von der Narbe bis heute."
         ],
         "spur-2-5-v1": [
          "Am Weiher möchten Gäste Frösche sehen. Das Schilf am Ufer darf niemand betreten. Was spricht stärker für einen Beobachtungsplatz am Hang?",
          "Der ganze Weg liegt oberhalb des Schilfs. Vom Hang sieht man Frösche am offenen Ufer.",
          "Am Hang ist genug Platz für die ganze Gruppe. Ein Dach hält den Regen ab.",
          "Welche Aussicht brauchen die Gäste, und wo liegt das Schilf?",
          "Der Hang bietet Aussicht auf die Frösche. Die Gäste können hingehen, ohne ins Schilf zu treten. Platz und Dach machen den Besuch bequem, sagen aber wenig über die Aussicht und den Weg."
         ],
         "spur-2-6-v1": [
          "Im Pflanzenbuch haben nur A und B runde Blätter. A trägt die Blüten einzeln, B paarweise. Das Bild zeigt runde Blätter und Blütenpaare. Was spricht am stärksten für B?",
          "Die Blattform grenzt die Wahl auf A und B ein. Die Blüten stehen zu zweit.",
          "Die Blätter auf dem Bild sind so rund wie die Blätter von B.",
          "Bei welchem Merkmal unterscheiden sich die beiden Einträge?",
          "Die Blattform schliesst die übrigen Einträge aus. Die Blütenpaare unterscheiden B von A. Runde Blätter allein würden genauso gut zu A passen."
         ],
         "spur-3-1-v1": [
          "Ein Ball rollt über gleich grosse Felder. Eine Puppe schubst ihn an. Welcher Hinweis zeigt besser, dass er nun schneller rollt?",
          "In einer Sekunde rollt er zuerst ein Feld weit. Nach dem Schubs schafft er drei in einer Sekunde.",
          "Nach dem Schubs rollt er über drei Felder bis zum Tor.",
          "Wie weit rollt der Ball in der gleichen Zeit?",
          "In einer Sekunde kommt er jetzt drei Felder weit statt eines. Der Weg zum Tor allein verrät nicht, wie schnell er vorher war."
         ],
         "spur-3-2-v1": [
          "Für ein Fernrohr hat ein Kind ein Blatt Papier verändert. Welche Spur zeigt am besten, dass es das Blatt gerollt hat?",
          "Die beiden langen Ränder liegen übereinander. Dazwischen ist eine runde Röhre.",
          "Das Blatt ist noch ganz. Die beiden kurzen Ränder sind glatt.",
          "Wie sieht das Fernrohr aus, wenn du von vorn hineinschaust?",
          "Eine runde Röhre entsteht, wenn du das Blatt um sich selbst wickelst. Bei einem gefalteten Blatt können die Ränder auch glatt bleiben."
         ],
         "spur-3-3-v1": [
          "In der Küche liegen zwei Löffel, einer aus Holz und einer aus Metall. Welcher Hinweis erklärt besser, warum sie nach Aufgabe zusammengehören, nach Material aber getrennt sind?",
          "Mit beiden rühre ich die Suppe. Einer ist aus Holz, der andere aus Metall.",
          "Beide haben einen langen Griff. Der eine Löffel glänzt mehr als der andere.",
          "Was tust du mit den Löffeln und woraus bestehen sie?",
          "Rühren ist die gemeinsame Aufgabe. Holz und Metall sind zwei verschiedene Stoffe. Griff und Glanz beschreiben nur das Aussehen."
         ],
         "spur-3-4-v1": [
          "Im Modell lässt sich dieselbe Tür an zwei Griffen öffnen. Wir drücken immer quer zur Tür. Was zeigt besser, dass ein grösserer Abstand zum Scharnier Kraft spart?",
          "Bei 10 cm Abstand braucht es 9 Kraftpunkte. Bei 30 cm reichen 3.",
          "Der Griff bei 30 cm bewegt sich beim Öffnen auf einem längeren Weg.",
          "Welche Messungen verraten, wie kräftig du drücken musst?",
          "Am weiter entfernten Griff reichen bei derselben Tür weniger Kraftpunkte. Sein längerer Weg zeigt, wie weit er sich bewegt. Die nötige Kraft kann man daran allein nicht ablesen."
         ],
         "spur-3-5-v1": [
          "Bei einer Tonprobe läuft die Uhr durch. Ein Lied beginnt bei Minute 2 und endet bei 7, ein anderes beginnt bei 9 und endet bei 12. Was belegt besser, welches Lied länger dauert?",
          "Das Lied ab Minute 2 dauert 5 Minuten. Das Lied ab Minute 9 dauert 3 Minuten.",
          "Das Lied ab Minute 9 endet bei 12 und damit 5 Minuten nach dem anderen Lied.",
          "Markiere für jedes Lied den Anfang und das Ende auf einem Zeitstrahl.",
          "Von 2 bis 7 sind es fünf Minuten, von 9 bis 12 drei. Das früher begonnene Lied ist länger. Der Abstand zwischen den Enden zählt auch die Pause mit."
         ],
         "spur-3-6-v1": [
          "Zwei Modellzüge schaffen denselben Fahrplan. Zug A braucht beim Anfahren 7 Energiepunkte und auf zwei Strecken je 2. Zug B braucht 3 und dann je 5. Was begründet die sparsamere Wahl besser?",
          "Mit Anfahren und beiden Strecken braucht A 11 Punkte und B 13.",
          "Beim Anfahren braucht B vier Punkte weniger als A.",
          "Wie oft musst du den Verbrauch für eine Strecke mitzählen?",
          "A braucht 7 + 2 + 2, B braucht 3 + 5 + 5 Punkte. A spart insgesamt zwei Punkte. Der Vorteil von B beim Start geht auf den beiden Strecken verloren."
         ],
         "spur-4-1-v1": [
          "Beim Piratenspiel heisst Trommel «rudern» und Pfeife «anhalten». Welcher Hinweis zeigt am besten, dass die Piraten jetzt rudern sollen?",
          "Die Trommel ist gerade zu hören.",
          "Die Piraten sitzen schon im Boot.",
          "Auf welches Zeichen warten die Piraten?",
          "Das Trommeln ist das Zeichen zum Rudern. Auch wenn das Boot anhalten soll, sitzen die Piraten darin."
         ],
         "spur-4-2-v1": [
          "Auf der Wiese steigt ein Drachen. Daneben versuchen Kinder, Federn auf der Hand zu tragen. Was zeigt am besten, dass derselbe Wind hilft und stört?",
          "Der Drachen steigt höher. Die Federn wehen von den Händen.",
          "Das Gras biegt sich beim Drachen und auch bei den Federn.",
          "Was soll bei jedem Spiel gelingen?",
          "Der Drachen soll steigen. Die Federn sollen auf den Händen bleiben. Der Wind hilft nur beim Drachen. Am Gras siehst du bloss, dass es an beiden Orten windet."
         ],
         "spur-4-3-v1": [
          "Eine Lampe beleuchtet die Modell-Erde. Eine Stadt war eben im Licht. Welcher Hinweis zeigt besser, dass es dort nach dem Drehen Nacht ist?",
          "Die Stadt liegt jetzt auf der dunklen Seite der Kugel.",
          "Die Stadt ist auf der Kugel ein Stück nach rechts gewandert.",
          "Wo trifft das Licht der Lampe auf die Kugel?",
          "Auf der dunklen Seite erreicht das Licht die Stadt nicht. Das steht im Modell für Nacht. Ein kleines Stück nach rechts kann auch noch im Licht liegen."
         ],
         "spur-4-4-v1": [
          "Zwei Notizen aus Luzern tragen kein Datum. Welcher Hinweis spricht stärker für den Sommer als für den Winter?",
          "Vier Tage lang werden am Nachmittag 27 bis 30 Grad gemessen. Auch nachts bleibt es warm.",
          "An einem Nachmittag scheint die Sonne. Auf dem See glitzert das Wasser.",
          "Was könnte man auch an einem schönen Wintertag beobachten?",
          "Mehrere heisse Tage und warme Nächte passen in Luzern eher zum Sommer. Sonnenschein und glitzerndes Wasser sind auch im Winter möglich. Das genaue Datum bleibt offen."
         ],
         "spur-4-5-v1": [
          "Beim Hörspiel zeigt eine rote Tafel die Pause an. Einige Kinder lesen gerade im Text. Was spricht stärker für einen kurzen Gong als für eine zweite rote Tafel?",
          "Die Kinder können den Gong hören, auch wenn sie gerade auf das Blatt schauen.",
          "Mit zwei Tafeln könnte man die Pause von mehr Plätzen aus sehen.",
          "Wie erfahren die Kinder von der Pause, wenn ihr Blick beim Text bleibt?",
          "Der Gong erreicht die Ohren, die Tafel die Augen. Zwei Tafeln verbessern die Sicht von manchen Plätzen aus. Beide verlangen aber, dass man hinschaut."
         ],
         "spur-4-6-v1": [
          "Im Modell wirft ein Schild im Licht einer Punktlampe einen Schatten auf die Wand. Wir schauen von der Seite. Was zeigt besser, dass der Stern bei Marke 5 ganz im Schatten liegt?",
          "Der Stern reicht von 4 bis 6. Die Strahlen an den Schildkanten treffen die Wand bei 3 und 7.",
          "Das Schild reicht von 4 bis 6. Seine Mitte liegt auf derselben Höhe wie die Mitte des Sterns.",
          "Verlängere die beiden Randstrahlen gerade bis zur Wand. Wo liegen die Sternspitzen?",
          "Der Schatten reicht an der Wand von 3 bis 7. Der ganze Stern liegt dazwischen. Gleiche Mittelpunkte verraten weder die Schattengrenzen noch die Lage aller Sternspitzen."
         ],
         "spur-5-1-v1": [
          "Die Tür am Spielstall ist links fest. Welcher Hinweis zeigt das besser?",
          "Beim Öffnen bleibt der linke Rand am Stall.",
          "Beim Öffnen sehe ich links einen Nagel.",
          "Schau beim Öffnen auf den Rand der Tür. Was bewegt sich?",
          "Am linken Rand dreht sich die Tür. Dort bleibt sie mit dem Stall verbunden. Der Nagel könnte auch nur ein Brett halten."
         ],
         "spur-5-2-v1": [
          "Auf einem Bild tropft Farbe vom Pinsel auf den Tisch. Auf dem nächsten hat die Klasse eine Schale gebaut. Welcher Hinweis zeigt besser, welches Problem die Schale löst?",
          "Die Tropfen landen in der Schale. Der Tisch bleibt sauber.",
          "Die Schale ist so lang wie der Pinsel.",
          "Was war beim Malen vorher lästig? Schau, was sich daran geändert hat.",
          "Die Schale fängt die Farbe auf. So gibt es keine Flecken auf dem Tisch. Die Länge verrät dir nur, dass der Pinsel hineinpassen könnte."
         ],
         "spur-5-3-v1": [
          "Eine Stange hängt genau in der Mitte und ist im Gleichgewicht. An jede Seite kommt eine gleich schwere Muschel. Welcher Hinweis spricht stärker dafür, dass die linke Seite sinkt?",
          "Links hängt die Muschel 9 cm von der Mitte entfernt, rechts nur 5 cm.",
          "Die linke Muschel ist breiter als die rechte.",
          "Stell dir vor, du schiebst eine Muschel an der Stange nach aussen. Was ändert sich dabei?",
          "Bei gleichem Gewicht zieht die Muschel weiter aussen ihre Seite stärker nach unten. Links sind es 9 cm statt 5 cm. Die Breite zeigt dir den Abstand zur Mitte nicht."
         ],
         "spur-5-4-v1": [
          "Zwei Papierbrücken tragen dasselbe Spielzeugauto. Schaust du auf die Enden, siehst du bei der einen ein M, bei der anderen ein V. Welcher Hinweis zeigt besser, dass das M weniger nachgibt?",
          "Beim M sinkt die Mitte um 2 mm, beim V um 5 mm.",
          "Die Skizze des M zeigt mehr Falten als die des V.",
          "Zeichne beide Formen. Welche Beobachtung verrät dir, was unter dem Auto passiert?",
          "Die Mitte des M sinkt unter derselben Last 3 mm weniger. Das zeigt der Vergleich mit der Höhe vor dem Test. Die Zahl der Falten allein sagt noch nicht, wie stark sich das Papier biegt."
         ],
         "spur-5-5-v1": [
          "Ein Wasserrad treibt eine kleine Säge an, ein Windrad eine zweite. Welcher Hinweis zeigt am besten, dass ein Teil die Bewegung bei beiden auf die gleiche Weise weitergibt?",
          "Bei beiden schiebt eine Stange das Sägeblatt vor und zieht es wieder zurück.",
          "An beiden Rädern ist eine gleich lange Stange zu sehen.",
          "Verfolge die Bewegung vom Rad bis zum Sägeblatt. Was tut das Teil dazwischen?",
          "In beiden Sägen bewegt die Stange das Blatt hin und her. Wasser und Wind setzen verschiedene Räder in Gang. Gleich lange Stangen könnten auch andere Aufgaben haben."
         ],
         "spur-5-6-v1": [
          "Eine Gärtnerei testet an gleich vielen Töpfen eine neue Bewässerung. Welcher Eintrag belegt am besten, dass sie pro Woche Wasser spart und mehr Zeit für die Pflege braucht?",
          "Das Giessen braucht 65 statt 90 Liter. Die Pflege der Anlage dauert 35 statt 20 Minuten.",
          "Das Giessen braucht neu 65 Liter Wasser. Die Pflege der Anlage dauert 35 Minuten.",
          "Prüfe für Wasser und Arbeitszeit getrennt, was du über die alte und die neue Anlage weisst.",
          "Im Test braucht die Anlage 25 Liter weniger und die Pflege dauert 15 Minuten länger. Mit den Werten der neuen Anlage allein weisst du bei beiden Grössen noch nicht, was sich geändert hat."
         ],
         "spur-6-1-v1": [
          "Ein Bild zeigt eine Frau bei der Arbeit. Sie könnte eine Coiffeuse sein. Welcher Hinweis passt besser zu diesem Beruf?",
          "Sie schneidet einem Kind die Haare.",
          "Sie nimmt eine Schere aus der Schublade.",
          "Achte darauf, was die Frau mit ihrem Werkzeug macht.",
          "Haare schneiden gehört zum Beruf der Coiffeuse. Eine Schere braucht auch die Frau, die ein Kleid näht."
         ],
         "spur-6-2-v1": [
          "Die Bilder zeigen, wie Saft entsteht. Welcher Hinweis zeigt besser, dass am Anfang ganze Äpfel stehen?",
          "Ein Mann kippt ganze Äpfel in die leere Mühle.",
          "Auf den vollen Flaschen kleben Bilder von Äpfeln.",
          "Folge dem Saft zurück bis zu dem, was in die Mühle kommt.",
          "Die Äpfel kommen in die Mühle. Aus den zerkleinerten Äpfeln wird der Saft gepresst. Das Bild auf der Flasche zeigt dir keinen Arbeitsschritt."
         ],
         "spur-6-3-v1": [
          "Für ein Schattenspiel schneidet ein Team Figuren aus. Ein zweites klebt Stäbe daran. Dann probt das Spielteam. Welcher Hinweis zeigt besser, dass jetzt das Klebeteam dran ist?",
          "Alle Figuren sind ausgeschnitten. Die Stäbe liegen noch lose daneben.",
          "Das Spielteam wartet hinter dem Vorhang auf die ausgeschnittenen Figuren.",
          "Welche Arbeit muss fertig sein, bevor das Klebeteam anfangen kann?",
          "Die Formen sind fertig, doch die Stäbe fehlen noch an den Figuren. Jetzt kann das Klebeteam loslegen. Das Spielteam könnte auch schon warten, während die anderen noch schneiden."
         ],
         "spur-6-4-v1": [
          "Eine Lokführerin erzählt im Klassenheft von den Spielabenden mit ihrer Familie. Welcher Satz zeigt am besten, wie ihr Dienstplan diese Abende verändert?",
          "«Wenn ich abends fahre, verschieben wir unsere Spielrunde auf den nächsten freien Abend.»",
          "«Am liebsten spielen wir alle zusammen, wenn ich am Abend zu Hause bin.»",
          "Suche im Satz eine Arbeitszeit und eine Folge für die gemeinsame Zeit.",
          "Die Familie verlegt das Spielen, wenn die Lokführerin am Abend arbeitet. Dass sie gern zusammen spielen, verrät noch nicht, was an einem Abend mit Dienst geschieht."
         ],
         "spur-6-5-v1": [
          "Auf dem Spielmarkt wollen in beiden Runden je zehn Kinder einen Kreisel. Welches Protokoll belegt besser, dass mehr Kreisel angeboten wurden und der Preis pro Stück sank?",
          "Zuerst lagen 7 Kreisel zu je 5 Münzen bereit, danach 10 zu je 4 Münzen.",
          "Zuerst wurden 7 Kreisel zu je 5 Münzen verkauft, danach 10 zu je 4 Münzen.",
          "Was zählt zum Angebot, wenn am Ende noch Kreisel auf dem Tisch liegen?",
          "Das Angebot steigt von 7 auf 10, der Stückpreis sinkt um eine Münze. Die Verkaufszahlen zeigen zwar, wie viele weggingen. Es könnten aber schon vorher mehr Kreisel bereitgelegen haben."
         ],
         "spur-6-6-v1": [
          "Bei 100 Versuchen klemmt das alte Etui fünfmal, das neue nie. Welcher Beleg zeigt besser, dass pro Verkauf trotz der Verbesserung nach Abzug der Herstellungskosten gleich viel übrig bleibt?",
          "Das alte Etui kostet in der Herstellung 5 Franken und im Laden 9, das neue 7 und 11.",
          "Das neue Etui kostet im Laden 2 Franken mehr. Sein Verschluss klemmt bei keinem Versuch.",
          "Vergleiche für jedes Etui den Verkaufspreis mit den Kosten für seine Herstellung.",
          "Bei beiden bleiben nach den Herstellungskosten 4 Franken. Im Versuch klemmte nur der alte Verschluss. Der höhere Ladenpreis und das Testergebnis allein verraten die Herstellungskosten nicht."
         ],
         "spur-7-1-v1": [
          "Lia und Noé haben vor der Schule beide gesungen. Welcher Hinweis zeigt das besser?",
          "Lia hat ein Lied gesungen. Noé hat ein anderes Lied gesungen.",
          "Lia hat ein Lied gesungen. Noé hat ihr zugehört.",
          "Frag bei jedem Kind, was es selbst getan hat.",
          "Beide haben gesungen. Es darf ein anderes Lied sein. Wer nur zuhört, singt selber noch nicht mit."
         ],
         "spur-7-2-v1": [
          "Im Dorf Moos wohnen die Leute auf verschiedene Arten. Welcher Hinweis zeigt das besser?",
          "Im Dorf lebt eine Familie auf einem Hausboot, eine andere in einem Haus am Ufer.",
          "Am Ufer steht ein Wohnhaus. Daneben liegen drei Boote.",
          "Woran erkennst du, ob jemand dort wohnt?",
          "Im Haus und auf dem Hausboot wohnen Menschen im selben Dorf. Die Boote am Ufer könnten auch nur für Ausflüge da sein."
         ],
         "spur-7-3-v1": [
          "Der Töpferkurs beginnt jeden Freitag um 14 Uhr direkt an der Tramhaltestelle. Welcher Hinweis hilft besser zu prüfen, ob die Linie 3 für jede Kurswoche passt?",
          "Im Fahrplan der Linie 3 steht für jeden Freitag die Ankunft um 13.52 Uhr.",
          "Letzten Freitag hielt die Linie 3 schon um 13.48 Uhr dort.",
          "Prüfe den Wochentag und die Uhrzeit. Für wie viele Freitage gilt die Angabe?",
          "Laut Plan bleiben jeden Freitag acht Minuten bis zum Kurs. Eine besonders frühe Ankunft an einem einzelnen Freitag verrät dir noch nichts über die übrigen Wochen."
         ],
         "spur-7-4-v1": [
          "Die Klasse Rot braucht heute bis 16 Uhr alle vier Mikrofone. Die Klasse Blau braucht sie morgen ab 8 Uhr. Welcher Hinweis zeigt besser, dass die Absprache für beide klappt?",
          "Rot gibt die vier Geräte heute um 16 Uhr ab. Blau erhält sie morgen um 7.45 Uhr.",
          "Rot gibt die vier Geräte heute um 16 Uhr ab. Morgen bringt der Kurier sie zu Blau.",
          "Überlege, bis wann jede Klasse die Geräte haben muss. Welche Uhrzeiten sind sicher?",
          "Rot darf die Geräte bis zum Schluss behalten. Um 7.45 Uhr hat Blau sie eine Viertelstunde vor dem Start. Eine Lieferung irgendwann morgen könnte auch erst nach 8 Uhr eintreffen."
         ],
         "spur-7-5-v1": [
          "Die Schülerzeitung schreibt «Alle im Chor lesen Noten.» Welcher Hinweis spricht stärker gegen diese Aussage?",
          "Ein Chormitglied sagt «Ich kann keine Noten lesen. Ich lerne die Lieder nach Gehör.»",
          "Drei Chormitglieder sagen «Bei Auftritten singen wir immer ohne Notenblatt.»",
          "Unterscheide, was jemand kann und was die Person bei einem Auftritt tut.",
          "Ein Mitglied, das keine Noten lesen kann, reicht als Gegenbeispiel zu «alle». Auch wer Noten lesen kann, singt manchmal auswendig."
         ],
         "spur-7-6-v1": [
          "Ein Foto vom Hafen einer fernen Stadt zeigt nur Fischstände. Eine Klasse vermutet, in der ganzen Stadt gebe es nur Fisch zu kaufen. Welche zweite Quelle spricht stärker dagegen?",
          "Im Marktbericht der Stadt steht, dass gestern auf dem Platz beim Bahnhof Reis verkauft wurde.",
          "Ein Reiseprospekt zeigt volle Reissäcke auf einem Lastwagen am Hafen der Stadt.",
          "Welche Quelle nennt einen Verkauf in dieser Stadt? Was könnte auch für einen anderen Ort bestimmt sein?",
          "Der Bericht belegt einen Verkauf von Reis in derselben Stadt. Das Hafenfoto zeigt nur einen Ausschnitt. Wohin der Lastwagen die Säcke bringt, bleibt offen."
         ],
         "spur-8-1-v1": [
          "Im Park ist eine rote Rutsche. Im Hof ist eine blaue. Im Garten ist eine rote Schaukel. Welcher Hinweis spricht stärker dafür, dass der Igel im Park ist?",
          "Der Igel sitzt an einer roten Rutsche.",
          "Der Igel sitzt an einem roten Spielgerät.",
          "Schau auf die Farbe und auf die Art des Spielgeräts.",
          "Nur im Park ist die Rutsche rot. Im Garten ist die Schaukel auch rot. Die Farbe allein reicht also nicht."
         ],
         "spur-8-2-v1": [
          "Auf dem Dorfplatz gibt es jetzt ein Schachfeld. Welcher Hinweis zeigt besser, dass es zwischen Mai und Juli neu dazugekommen ist?",
          "Im Mai siehst du dort nur graue Platten. Im Juli ist darauf ein Schachfeld aufgemalt.",
          "Auf dem Bild vom Juli siehst du zum ersten Mal Kinder auf dem Schachfeld spielen.",
          "Schau auf dieselbe Stelle am Boden. Was zeigen die Bilder zu verschiedenen Zeiten?",
          "Im Mai waren die Platten noch grau. Im Juli siehst du darauf die Felder. Die Kinder könnten auch auf einem Feld spielen, das schon lange da ist."
         ],
         "spur-8-3-v1": [
          "Im Gartenplan liegen oben drei Beete. Ein Stern steht für Mais, ein Kreis für Erbsen. Welcher Hinweis zeigt besser, dass der Stern ins obere linke Feld gehört?",
          "Von links nach rechts wachsen oben Mais, Erbsen und Rüben.",
          "Oben wachsen die Erbsen in der Mitte, gleich neben dem Mais.",
          "Stell dir drei Felder nebeneinander vor. Wie viele Nachbarn hat das mittlere Feld?",
          "Mais steht ganz links und sein Zeichen ist der Stern. Neben dem mittleren Erbsenbeet gibt es zwei Plätze. Die Angabe «neben» lässt beide zu."
         ],
         "spur-8-4-v1": [
          "Im Modell eines Campingplatzes ist ein 24 m langer Weg 6 cm lang. Ein 16 m langer Holzsteg soll 4 cm lang werden. Welcher Grund zeigt besser, dass die Verkleinerung passt?",
          "Beim Weg und beim Steg stehen je 4 m in Wirklichkeit für 1 cm im Modell.",
          "Der Steg ist kürzer als der Weg. Das stimmt draussen und im Modell.",
          "Prüfe für jede Länge, wie viele Meter draussen zu einem Zentimeter im Modell gehören.",
          "24 geteilt durch 6 und 16 geteilt durch 4 ergeben beide 4. Kürzer allein reicht nicht. Auch ein Steg von 3 cm wäre kürzer, aber in einem anderen Verhältnis verkleinert."
         ],
         "spur-8-5-v1": [
          "Eine Wiese dient der Heuernte für die Tiere, eine andere der Freizeit. Welche Beobachtung belegt diese beiden Nutzungen besser?",
          "Auf der einen laden Leute Heu für den Stall auf. Auf der anderen lassen Kinder Drachen steigen.",
          "Auf der einen Wiese steht ein Traktor. Neben der anderen steht ein Wegweiser zum Spielplatz.",
          "Überlege bei jeder Wiese, welche Tätigkeit du dort wirklich beobachten kannst.",
          "Das Heu für den Stall und das Drachensteigen zeigen, was die Menschen auf beiden Wiesen tun. Ein Traktor könnte dort nur parkiert sein. Der Weg zum Spielplatz kann an der Wiese vorbeiführen."
         ],
         "spur-8-6-v1": [
          "Auf dem Plan zeigt der Nordpfeil nach links. Ein Kreuz steht für einen Brunnen. Welcher Hinweis spricht stärker dafür, dass Punkt P am Brunnen östlich der Burg liegt?",
          "P ist ein Kreuz direkt oberhalb der Burg auf dem Papier.",
          "P ist das einzige Kreuz nahe bei der Burg. Der Weg dorthin ist kurz.",
          "Drehe den Plan in Gedanken, bis Norden oben ist. Verfolge dabei die Stelle mit dem Kreuz.",
          "Wenn der Nordpfeil nach links zeigt, liegt Osten auf dem Papier oben. Das Kreuz dort steht für den Brunnen. Ein kurzer Weg zur Burg verrät nichts über die Richtung."
         ],
         "spur-9-1-v1": [
          "Zwei Kreisel drehen sich. Der grüne dreht sich länger. Woran erkennst du das am besten?",
          "Beide starten zusammen. Der blaue Kreisel hält an. Der grüne dreht sich noch.",
          "Der grüne Kreisel dreht sich viel schneller als der blaue.",
          "Stell dir vor, du klatschst beim Start und beim Halt jedes Kreisels.",
          "Beide fangen zusammen an. Der grüne Kreisel hält später an und dreht sich länger. Auch ein schneller Kreisel kann früh anhalten."
         ],
         "spur-9-2-v1": [
          "Du zeichnest einen alten Bauernhof. Hinter dem Haus war wohl ein Brunnen. Welche Spur auf dem Plan spricht am besten dafür?",
          "Ein Pfeil mit dem Wort «Brunnenrand» zeigt auf einen Steinring hinter dem Haus.",
          "Hinter dem Haus liegt ein Stück von einem alten Eimer.",
          "Schau, welche Spur zu einem festen Ort gehört. Was könnte jemand getragen haben?",
          "Der Pfeil nennt den Ring als Rand des Brunnens. Damit kennst du den Platz. Den Eimer konnte jemand auch weit vom Brunnen abstellen."
         ],
         "spur-9-3-v1": [
          "Im Ferienlager gibt es drei Abende am Feuer. Die Gruppe sagt «Wir hören immer zur gleichen Zeit auf, auch wenn das Programm wechselt.» Welcher Eintrag belegt das besser?",
          "Singen bis 20 Uhr, Rätseln bis 20 Uhr, Erzählen bis 20 Uhr.",
          "Vor dem Singen, Rätseln und Erzählen treffen sich alle um 19 Uhr.",
          "Suche die Uhrzeit, die zur Behauptung passt. Gilt sie an allen drei Abenden?",
          "Singen, Rätseln und Erzählen enden jeweils um 20 Uhr. Das Treffen um 19 Uhr zeigt nur, wann die Gruppe zusammenkommt. Wann sie aufhört, bleibt dabei offen."
         ],
         "spur-9-4-v1": [
          "Ein Licht blinkt regelmässig. Beim Staffellauf läuft Rot von Blitz 2 bis 7 und Blau von Blitz 8 bis 12. Welcher Grund zeigt besser, dass Rot länger läuft?",
          "Für Rot zähle ich fünf Abstände zwischen den Blitzen, für Blau vier.",
          "Rot läuft vor Blau los und hat deshalb mehr Zeit auf der Bahn.",
          "Zeichne für jeden Blitz einen Punkt. Was kannst du bei beiden Läufen auf die gleiche Art zählen?",
          "Von 2 bis 7 sind es fünf gleich lange Abstände, von 8 bis 12 vier. Rot läuft einen Abstand länger. Wer früher startet, kann auch früher ankommen. Der Start allein sagt zu wenig über die Dauer."
         ],
         "spur-9-5-v1": [
          "Beim Umzug erinnert sich Aline an den kleinen Hund neben dem Wagen. Ben hat nur den Wagen gesehen. Welcher Hinweis erklärt den Unterschied durch ihren Standort am besten?",
          "Aline stand auf der Seite des Hundes. Für Ben auf der anderen Seite war der Wagen im Weg.",
          "Die beiden standen an verschiedenen Stellen der Strecke. Aline stand näher am Start als Ben.",
          "Zeichne für beide den Blick zum Hund ein. Was liegt jeweils dazwischen?",
          "Von Bens Seite aus stand der Wagen im Weg. Aline konnte den Hund sehen. Zwei verschiedene Plätze allein verraten noch nicht, ob der Hund von beiden aus zu sehen war."
         ],
         "spur-9-6-v1": [
          "Vor der Abstimmung über einen Waldpark zeigt ein Flugblatt die Waldhüterin aus einer Sage. Welcher Hinweis belegt am besten, dass die Figur Stimmen für den Park gewinnen soll?",
          "Unter ihrem Bild steht «Schützen wir den Wald wie sie. Stimmt für den Park!»",
          "Unter ihrem Bild steht «Seit hundert Jahren erzählt man bei uns von der Waldhüterin.»",
          "Achte darauf, wozu die Lesenden mit Blick auf die Figur aufgefordert werden.",
          "Der Aufruf macht die Waldhüterin zum Vorbild und verbindet sie mit einem Ja zum Park. Das Alter der Sage erklärt, wie lange sie erzählt wird. Daraus folgt keine Empfehlung für die Abstimmung."
         ],
         "spur-10-1-v1": [
          "Noa baut einen Turm. Er möchte wohl, dass Sam mitbaut. Woran merkst du das am besten?",
          "Noa reicht Sam einen Stein und fragt «Setzt du ihn obendrauf?»",
          "Noa zeigt Sam den Turm und sagt «Schau, wie hoch er ist!»",
          "Was soll Sam tun, wenn es nach Noa geht?",
          "Mit dem Stein und der Frage lädt Noa Sam zum Bauen ein. Beim Zeigen möchte Noa, dass Sam den Turm anschaut. Das geht auch ohne Mitbauen."
         ],
         "spur-10-2-v1": [
          "Im Dorfspiel suchst du das Museum. Dort kannst du sehen, wie die Leute früher lebten. Welches Schild hilft dir am besten?",
          "«Hier zeigen wir euch eine Küche und Spielsachen von vor hundert Jahren.»",
          "«Hier könnt ihr in einem hundert Jahre alten Haus zu Mittag essen.»",
          "Was kannst du in dem Haus über früher erfahren?",
          "In der Ausstellung siehst du alte Dinge aus dem Alltag. Das andere Haus ist zwar alt, doch das Schild lädt nur zum Essen ein."
         ],
         "spur-10-3-v1": [
          "Eli möchte am Schulfest tanzen. Er sagt «Ich soll für unsere Klasse einen Flohmarkt anmelden.» Welche Notiz zeigt am besten, dass die Klasse ihm diesen Auftrag gegeben hat?",
          "«Die Klasse hat den Flohmarkt gewählt. Eli meldet ihn für uns an.»",
          "«Eli hat die Idee für einen Flohmarkt neben seinen eigenen Tanzwunsch geschrieben.»",
          "Wer hat entschieden, und wer soll die Entscheidung weitergeben?",
          "Die Klasse hat gewählt und Eli mit der Anmeldung beauftragt. Zwei Ideen in Elis Notizen zeigen noch nicht, welche davon die ganze Klasse unterstützt."
         ],
         "spur-10-4-v1": [
          "Im Wortspiel zählt jedes richtige Wort einmal. Ein Team hat 8 Punkte. Die Spielleitung möchte einen Zählfehler mit einem Punkt Abzug beheben. Welcher Hinweis begründet das besser?",
          "Auf dem Blatt stehen sieben richtige Wörter. Eines davon wurde aus Versehen zweimal gezählt.",
          "Das Team hat ein falsches Wort gesagt. Dafür hat es keinen Punkt bekommen.",
          "Vergleiche die Wörter mit den Punkten. Wo ist beim Zählen etwas schiefgegangen?",
          "Ein Wort hat einen Punkt zu viel gebracht. Nach dem Abzug bleiben sieben Punkte für sieben richtige Wörter. Für das falsche Wort gab es schon keinen Punkt. Ein Abzug dafür würde den Spielstand verfälschen."
         ],
         "spur-10-5-v1": [
          "Im Dorf plant das Schulbüro einen neuen Buskurs. Erst nach seiner Freigabe darf der Fahrdienst die Zeiten veröffentlichen. Welche Nachricht zeigt am besten, dass der Fahrdienst jetzt am Zug ist?",
          "«Schulbüro an Fahrdienst. Wir geben den geprüften Fahrplan zur Veröffentlichung frei.»",
          "«Vom Elternrat an den Fahrdienst. Alle Familien sind mit den neuen Zeiten einverstanden.»",
          "Wer darf laut Plan den nächsten Schritt auslösen? Wer muss die Nachricht erhalten?",
          "Das Schulbüro gibt den Plan frei und informiert den Fahrdienst direkt. Der Elternrat meldet Zustimmung zu den Zeiten. Er kann die nötige Freigabe des Schulbüros aber nicht erteilen."
         ],
         "spur-10-6-v1": [
          "Vier Dörfer teilen sich einen Schneepflug. Welcher Satz im Vertrag zeigt am besten, dass sie auch in den kommenden Jahren gemeinsam über seinen Einsatz entscheiden?",
          "«Vor jedem Winter legen die vier Dörfer zusammen fest, welche Strassen zuerst geräumt werden.»",
          "«Die vier Dörfer kaufen den Pflug gemeinsam und teilen den Kaufpreis zu gleichen Teilen.»",
          "Unterscheide zwischen Anschaffen und Einsetzen. Wann treffen die Dörfer erneut eine Entscheidung?",
          "Die Dörfer beschliessen vor jedem Winter gemeinsam die Reihenfolge der Strassen. Das wirkt sich auf den Einsatz aus. Der geteilte Kaufpreis regelt nur die Anschaffung und lässt spätere Entscheidungen offen."
         ],
         "spur-11-1-v1": [
          "Im Märchen knackt es im Wald. Das Häschen hat wohl Angst. Welche Stelle zeigt das am besten?",
          "Es zittert und flüstert «Hoffentlich findet mich niemand!»",
          "Es hebt die Ohren und sagt «Da knackt ein Ast.»",
          "Hör auf die Worte des Häschens. Was wünscht es sich?",
          "Das Häschen zittert und will sich verstecken. Das passt zu Angst. Die Ohren hebt es auch, wenn es nur gut zuhört."
         ],
         "spur-11-2-v1": [
          "Yara sagt «Mut kann ganz leise sein.» Welches Beispiel erklärt ihre Idee besser?",
          "Ein Kind traut sich trotz Angst, ganz leise um Hilfe zu bitten.",
          "Ein Kind liest ganz leise, weil nebenan jemand schläft.",
          "Was ist wohl schwer für das Kind? Lies beide Beispiele noch einmal.",
          "Wer sich trotz Angst etwas traut, zeigt Mut. Dazu kann eine leise Bitte reichen. Beim Lesen nimmt das Kind Rücksicht. Ob es dazu Mut braucht, erfahren wir nicht."
         ],
         "spur-11-3-v1": [
          "Im Zeltlager übernimmt jemand die Aufgabe, den Essplatz sauber zu halten. Welche Beobachtung spricht am ehesten dafür, dass sich Ada darum kümmert?",
          "Nach jeder Mahlzeit wischt Ada alle Tische ab und prüft, ob noch Krümel auf den Bänken liegen.",
          "Vor jeder Mahlzeit holt Ada die sauberen Teller aus der Kiste und verteilt sie.",
          "Was tut Ada für den ganzen Essplatz? Schau auch auf den Zeitpunkt.",
          "Ada entfernt nach dem Essen die Krümel und kontrolliert die Bänke. Das passt zum Sauberhalten. Mit dem Verteilen der Teller deckt sie den Tisch. Wer nachher putzt, sieht man daran nicht."
         ],
         "spur-11-4-v1": [
          "Grossvater erzählt «Wir flickten Hosen, um Geld zu sparen.» Heute hat seine Enkelin eine ähnliche Regel aus einem anderen Grund. Welcher Satz von ihr zeigt das besser?",
          "«Wir nähen Löcher in Hosen zu, damit weniger Kleider im Abfall landen.»",
          "«Wir flicken Löcher in Hosen, damit wir keine neuen kaufen müssen und Geld sparen.»",
          "Vergleiche zuerst, was beide tun. Suche dann den Zweck hinter jeder Regel.",
          "Beide reparieren Hosen. Die Enkelin will Abfall vermeiden, der Grossvater wollte sparen. Wenn auch die Enkelin Geld sparen will, stimmen Handlung und genannter Grund überein."
         ],
         "spur-11-5-v1": [
          "Im Schulgarten gibt es sechs Kannen Wasser für drei gleich grosse Beete mit gleichen Pflanzen. Welcher Vorschlag zeigt am besten, wie die Kinder das Wasser nach Bedarf verteilen können?",
          "Das trockene Beet bekommt drei Kannen, das leicht feuchte zwei und das feuchte eine.",
          "Jedes Beet bekommt zwei Kannen, weil alle drei Beete gleich gross sind.",
          "Überlege, was mit der Verteilung passiert, wenn es nur auf ein Beet regnet.",
          "Die Kinder achten auf die Feuchtigkeit. Trockene Erde erhält mehr Wasser. Zwei Kannen pro Beet teilen das Wasser gleichmässig auf, auch wenn ein Beet schon feucht ist."
         ],
         "spur-11-6-v1": [
          "Die Marktstände sollen trocken bleiben. Das Veloteam braucht einen durchgehend freien Weg über den Platz. Welcher Teil des Plans zeigt am besten, wie beide Anliegen berücksichtigt werden?",
          "Alle Stände stehen unter dem langen Dach. Daneben bleibt die markierte Velospur durchgehend frei.",
          "Bei Regen stehen alle Stände unter dem Dach. Die Velos dürfen den Platz nach Marktschluss queren.",
          "Prüfe für beide Gruppen, was während des Marktes bei Regen möglich bleibt.",
          "Das Dach schützt die Stände. Auf der freien Spur können Velos auch während des Marktes fahren. Eine Durchfahrt erst nach Marktschluss erfüllt den Wunsch nach einem durchgehend freien Weg nicht."
         ],
         "spur-12-1-v1": [
          "Beim Fest macht der Igel wohl Musik. Woran siehst du das am besten?",
          "Er schlägt die Trommel zum Lied.",
          "Er trägt die Trommel in den Saal.",
          "Was tut der Igel mit der Trommel? Wann hörst du sie?",
          "Beim Lied macht der Igel mit der Trommel Musik. Beim Tragen hilft er, die Sachen in den Saal zu bringen. Ob er auch spielt, bleibt offen."
         ],
         "spur-12-2-v1": [
          "Im Puppentheater soll eine Glocke die Pause ankündigen. Was zeigt am besten, dass das ein festes Zeichen ist?",
          "Bei jedem Stück läutet die Glocke vor der Pause. Dann gehen die Gäste in den Hof.",
          "Bei jedem Stück hängt die Glocke an der Bühne. Heute läutet sie zum ersten Mal vor der Pause.",
          "Was passiert bei jedem Stück kurz vor der Pause?",
          "Die Glocke läutet jedes Mal vor der Pause. So kennen die Gäste das Zeichen. Hängt sie immer dort und läutet nur heute, ist noch kein festes Zeichen zu erkennen."
         ],
         "spur-12-3-v1": [
          "Eine Gruppe liest einen Psalm aus der Bibel abwechselnd vor. Welche Beobachtung aus dem Film zeigt das am besten?",
          "Einige Kinder lesen eine Zeile laut vor, die übrigen die nächste. So geht es weiter.",
          "Alle haben den Psalm vor sich. Die Zeilen im Heft sind abwechselnd blau und grün gedruckt.",
          "Achte darauf, was du im Film siehst und hörst. Wer spricht wann?",
          "An den wechselnden Stimmen hörst du, wie sich die Gruppe beim Lesen abwechselt. Die Farben könnten eine Hilfe dafür sein. Sie verraten allein noch nicht, wie die Gruppe den Psalm liest."
         ],
         "spur-12-4-v1": [
          "Zwei Familien berichten von Ostern. Die eine erzählt am Feuer von Jesu Auferstehung. Welche Notiz zur anderen Familie zeigt am besten, dass sie dieselbe Geschichte anders darstellt?",
          "Kinder spielen mit Figuren, wie Frauen am leeren Grab die Nachricht von Jesu Auferstehung hören.",
          "Die Kinder sitzen mit bunten Eiern beim Osterfrühstück und singen zusammen ein Lied.",
          "Suche in der Notiz nach dem Inhalt und danach, wie die Familie ihn zeigt.",
          "Die Figuren zeigen die Geschichte von Jesu Auferstehung als Spiel. Am Feuer wird sie erzählt. Das Frühstück gehört im Bericht auch zu Ostern, doch worum es im Lied geht, erfahren wir nicht."
         ],
         "spur-12-5-v1": [
          "Im Klassenheft steht bei einer Gemeinde «Religion Christentum». Jemand möchte bei «Konfession» noch «reformiert» eintragen. Welcher Hinweis aus dem Besuch stützt diesen Eintrag besser?",
          "Auf dem eigenen Faltblatt nennt sich die Gemeinde «evangelisch-reformierte Kirchgemeinde».",
          "Im Schaukasten der Gemeinde hängt ein Plakat mit dem Titel «Wir feiern Weihnachten».",
          "Prüfe, ob die Angabe auch zu einer katholischen Gemeinde passen könnte.",
          "Die Gemeinde nennt ihre Konfession auf dem Faltblatt selbst. Weihnachten feiern zum Beispiel auch katholische Gemeinden. Das Plakat allein erlaubt die genaue Zuordnung nicht."
         ],
         "spur-12-6-v1": [
          "Im Garten einer Kirche wächst eine Sonnenblume. Welcher Satz zeigt am besten, dass die Pflanze im Text als Bild für eine religiöse Hoffnung dient?",
          "«Wie der Keim durch die Erde dringt, so wächst in mir die Hoffnung, dass Gott mich begleitet.»",
          "«Wir hofften im Kirchengarten jeden Morgen, dass der erste Keim bald aus der Erde schaut.»",
          "Worauf bezieht sich die Hoffnung? Prüfe, ob der Text dem Wachsen eine zweite Bedeutung gibt.",
          "Der Keim steht für die wachsende Hoffnung auf Gottes Nähe. Im Kirchengarten warten die Menschen auf eine echte Pflanze. Der Ort allein macht die Beobachtung noch nicht zu einem religiösen Bild."
         ]
        }
        """#
        return (try? JSONDecoder().decode([String: [String]].self, from: Data(text.utf8))) ?? [:]
    }()
}

/// Freiwillige Arbeiten ohne Journalzug. Die Nummer gehört zum Fall
/// im Papierheft und darf nicht aus der Klasse einer Lernstation entstehen.
public struct Papierauftrag: Identifiable, Equatable, Sendable {
    public let id, nummer, titel, aufgabe, geschichte, code: String
    public let fach: Reisefach
    fileprivate let rückfrage, beobachtung: String

    public init?(_ fall: Forscherfall) {
        guard let r = Self.texte[fall.id], r.count == 6,
              r[0].hasPrefix(String(fall.klasse) + "."), r[1] == fall.code else { return nil }
        id = fall.id
        nummer = r[0]
        titel = r[2]
        aufgabe = r[3]
        rückfrage = r[4]
        beobachtung = r[5]
        geschichte = fall.titel
        code = fall.code
        fach = fall.fach
    }

    public static func auswahl(_ kanton: Reisekanton, klasse: Int, fach: Reisefach?, suche: String) -> [Self] {
        let wort = suche.trimmingCharacters(in: .whitespacesAndNewlines)
        return Forscherfall.forschungsfälle(klasse: klasse, kanton: kanton)
            .compactMap { Papierauftrag($0) }
            .filter { p in
                (fach == nil || fach == p.fach) &&
                (wort.isEmpty || [p.nummer, p.titel, p.geschichte, p.aufgabe, p.code].contains {
                    $0.localizedStandardContains(wort)
                })
            }.sorted { $0.nummer < $1.nummer }
    }

    private static let texte: [String: [String]] = {
        let papier = #"""
        {
         "deutsch-1-tor-forschen-v1": [
          "1.01",
          "D.6.C.1.c",
          "Das verzauberte Tier",
          "Erfinde ein Tier im Märchen. Zeichne es. Gib ihm zwei Zeichen, die verraten, wer es früher war. Erzähl davon.",
          "Zeig auf die zwei Zeichen an deinem Tier. Was verrät dir jedes davon?",
          "Das Kind deutet beide Zeichen, etwa eine Krone und eine Stimme, die einst im Schloss zu hören war."
         ],
         "deutsch-1-buchteam-forschen-v1": [
          "1.02",
          "D.6.B.1.a",
          "Ein Buch zu zweit",
          "Der Fuchs hat die Geschichte erfunden. Der Bär hat die Bilder gemalt. Male den Umschlag. Was würdest du für die beiden darauf schreiben?",
          "Schau auf deinen Umschlag. Wie zeigst du, was der Fuchs und was der Bär gemacht hat?",
          "Aus beiden Angaben wird deutlich, wer die Geschichte erfunden und wer die Bilder gemacht hat."
         ],
         "nmg-1-fruchtteller-forschen-v1": [
          "1.03",
          "NMG.1.3.a",
          "Bunte Schalen",
          "Zeichne drei Früchte. Zwei haben aussen dieselbe Farbe. Lege mit dem Finger einen Kreis um das Paar. Sag, was zusammenpasst.",
          "Zeig mit dem Finger auf dein Paar. Welche Farbe siehst du bei beiden Früchten aussen?",
          "Die Auswahl richtet sich nach der gezeichneten Schale. Form und Fruchtfleisch können sich unterscheiden."
         ],
         "nmg-1-badfahrt-forschen-v1": [
          "1.04",
          "NMG.7.3.c",
          "Zwei Wege zum Zoo",
          "Male zwei Wege zum Zoo. Auf jedem Weg fährst du mit zwei Fahrzeugen. Eins kommt auf beiden Wegen vor. Zeig es.",
          "Fahre beide Wege mit dem Finger nach. Welches Fahrzeug findest du auf beiden Wegen?",
          "Auf jedem Weg ist das gemeinsame Fahrzeug zu finden. Die beiden übrigen sind verschieden."
         ],
         "informatik-1-fuchsfest-forschen-v1": [
          "1.05",
          "MI.1.2.c",
          "Einladung zum Mondfest",
          "Male einen Mond auf die Einladung zum Mondfest. Das Fest ist im Garten. Sag, was der Mond zeigt und was du zum Ort dazusagst.",
          "Schau auf deine Einladung. Woran erkennst du das Fest und woran den Ort?",
          "Die Angabe «im Garten» und der Mond als Bild für das Fest haben unterschiedliche Aufgaben."
         ],
         "informatik-1-hasen-forschen-v1": [
          "1.06",
          "MI.2.2.a",
          "Der Käfer macht Pause",
          "Male vier Felder in einer Reihe. Schreibe 1, 2, 3, 4 hinein. Dein Finger ist der Käfer. Starte bei 1. Geh zweimal je ein Feld vor und warte einmal. Wo bist du jeweils?",
          "Mach die Pause an einer anderen Stelle. Auf welchem Feld landest du jetzt?",
          "Zwei Bewegungen um je ein Feld führen zu Feld 3. Beim Warten bleibt der Finger an der gleichen Stelle."
         ],
         "spur-1-1-v1": [
          "1.07",
          "NMG.1.6.a",
          "Post für den Frosch",
          "Nimm ein Blatt als Brief. Die eine Hand ist die Ente, die andere der Frosch. Schick den Brief hin und zurück. Sag jedes Mal, wer die Post bringt.",
          "Schick den Brief hin und zurück. Welche Hand bringt ihn zurück und welches Tier spielt sie?",
          "Das Kind lässt den Brief die Hand wechseln und nennt auf dem Rückweg das andere Tier als Boten."
         ],
         "spur-2-1-v1": [
          "1.08",
          "NMG.2.2.b",
          "Ein Platz im Schatten",
          "Male die Eidechse auf ihrem Stein. Jetzt sucht sie Schatten unter dem Stein. Zeichne sie noch einmal. Erzähle, wozu ihr der Stein jetzt dient.",
          "Zeig die Eidechse auf beiden Bildern. Wie hilft ihr der Stein auf deinem zweiten Bild?",
          "Das Kind zeigt im ersten Bild auf die Oberseite und im zweiten auf den Platz unter dem Stein. Es nennt den Zweck eines Platzes."
         ],
         "spur-3-1-v1": [
          "1.09",
          "NMG.3.1.a",
          "Ein Schubs zur Seite",
          "Male eine Bahn für einen Ball. Markiere, wo du ihm einen Schubs zur Seite gibst. Fahre mit dem Finger über die Bahn und erzähle, was sich beim Schubs ändert.",
          "Zeig auf die Stelle mit dem Schubs. In welche Richtung fährt dein Finger davor und in welche danach?",
          "Das Kind markiert den Ort des Schubs und zeigt mit dem Finger, wie die Bahn dort ihre Richtung ändert."
         ],
         "spur-4-1-v1": [
          "1.10",
          "NMG.4.1.a",
          "Anker los!",
          "Trommel und Pfeife sind schon vergeben. Die Piraten wollen den Anker werfen. Erfinde ein neues Geräusch dafür. Mach es vor und spiele mit den Händen, was die Piraten tun.",
          "Mach dein Geräusch noch einmal. Wie kannst du es von Trommel und Pfeife unterscheiden?",
          "Das Kind macht ein Geräusch, das sich von Trommel und Pfeife unterscheidet, und zeigt das Ankerwerfen."
         ],
         "spur-5-1-v1": [
          "1.11",
          "NMG.5.1.a",
          "Die Tür am Spielstall",
          "Falte ein Blatt wie eine Tür am Spielstall. Halte eine Hälfte fest. Öffne die Tür. Zeige den Rand, der am Stall bleibt.",
          "Mach die Tür langsam auf und zu. Was tut der Rand, den du gezeigt hast?",
          "Das Kind zeigt beim Öffnen auf die Falte, die beide Hälften verbindet. Der freie Rand bewegt sich dabei."
         ],
         "spur-6-1-v1": [
          "1.12",
          "NMG.6.2.a",
          "Ein Beruf zum Raten",
          "Spiele eine Coiffeuse. Zeige nur mit den Händen zwei Dinge, die du mit den Haaren machst. Sag dann, welchen Beruf du spielst.",
          "Spiel ganz still. An welchen zwei Bewegungen kann man deinen Beruf erraten?",
          "Das Kind macht etwa Kämmen und Schneiden vor und nennt zu diesen Bewegungen den Beruf."
         ],
         "spur-7-1-v1": [
          "1.13",
          "NMG.7.1.a",
          "Zwei Morgen mit Musik",
          "Denk dir für Lia und Noé je einen Morgen aus. Beide singen. Gib jedem Kind noch etwas Eigenes zu tun. Erzähle davon. Spiele vor, was beide tun.",
          "Spiel beide Morgen noch einmal. Was machst du als Lia und als Noé gleich?",
          "Das Kind erzählt zwei verschiedene Abläufe und stellt das Singen als gemeinsame Tätigkeit dar, auch wenn die Lieder verschieden sind."
         ],
         "spur-8-1-v1": [
          "1.14",
          "NMG.8.1.a",
          "Wo ist der Igel?",
          "Im Park ist eine rote Rutsche. Im Hof ist eine blaue Rutsche. Im Garten ist eine rote Schaukel. Verstecke den Igel in Gedanken. Gib Tipps zu Farbe und Spielgerät.",
          "Teste deine Tipps an allen drei Orten. Wie viele Orte passen zu beiden Tipps zusammen?",
          "Das Kind nennt die Farbe und das Spielgerät des gewählten Ortes. Die beiden Angaben passen zusammen zu genau einem Ort."
         ],
         "spur-9-1-v1": [
          "1.15",
          "NMG.9.1.c",
          "Tanzende Finger",
          "Lass zwei Finger wie Kreisel auf dem Tisch tanzen. Starte sie zusammen. Lass sie nacheinander anhalten. Sag, welcher Finger länger getanzt hat und woran du das merkst.",
          "Lass die Finger noch einmal tanzen. Woran merkst du, welcher länger tanzt?",
          "Beide Finger starten zusammen. Das Kind zeigt, welcher Finger länger in Bewegung war, und erklärt, dass dieser später angehalten hat."
         ],
         "spur-10-1-v1": [
          "1.16",
          "NMG.10.2.a",
          "Ein Dach für den Turm",
          "Stell dir vor, dein Turm ist fast fertig. Lade Sam ein, das Dach zu bauen. Zeig es mit den Händen und sag etwas dazu.",
          "Stell dir vor, du bist Sam. Was sagen dir die Worte und was zeigen dir die Hände?",
          "Das Kind zeigt etwa auf die Turmspitze und lädt Sam mit passenden Worten zum Aufsetzen des Dachs ein."
         ],
         "spur-11-1-v1": [
          "1.17",
          "NMG.11.1.a",
          "Ein Knacken im Wald",
          "Der Ast hat geknackt. Da kommt der Freund des Häschens aus dem Wald. Spiel das Häschen. Sag, was jetzt passiert. Lass uns raten, wie es sich fühlt.",
          "Sprich noch einmal wie das Häschen. Was hörst du an seiner Stimme, als der Freund kommt?",
          "Das Kind zeigt ein Gefühl mit der Stimme oder mit Worten und verbindet es beim Erzählen mit der Ankunft des Freundes."
         ],
         "spur-12-1-v1": [
          "1.18",
          "NMG.12.4.a",
          "Ein Fest mit Löffeln",
          "Die Trommel ist weg. Der Igel findet zwei Löffel. Zeig mit den Händen, wie er damit beim Fest Musik machen kann. Mach den Klang mit dem Mund nach.",
          "Mach die Musik ganz langsam. Bei welcher Bewegung deiner Hände hörst du den Klang?",
          "Das Kind zeigt, wie die Löffel einen Klang erzeugen könnten, und imitiert ein Geräusch oder einen Rhythmus dazu."
         ],
         "deutsch-2-sternenfaden-forschen-v1": [
          "2.01",
          "D.6.C.1.d",
          "Spuren im Schnee",
          "Der Riese will im Schnee den Rückweg finden. Spuren wehen zu. Male, was er vor dem Losgehen mitnimmt und unterwegs tut.",
          "Stell dir vor, der Schnee hat alle Fussspuren verdeckt. Wie hilft deine Idee dem Riesen jetzt nach Hause?",
          "Eine Handlung wie das Aufhängen farbiger Bänder hilft auch dort, wo keine Fussspuren mehr zu sehen sind."
         ],
         "deutsch-2-igelprobe-forschen-v1": [
          "2.02",
          "D.6.A.2.b",
          "Die leise Maus",
          "Ein kleines Tier hat Angst vor Lärm. Spiele vor, wie die Maus ihm hilft. Erzähle dann, was das über die Maus sagt.",
          "Spiel die Maus noch einmal. Was tut sie für das Tier und was verrät dir das über die Maus?",
          "Das Kind verbindet seine Beschreibung der Maus mit einem Verhalten, das dem anderen Tier hilft."
         ],
         "nmg-2-morgenkreis-forschen-v1": [
          "2.03",
          "NMG.12.3.a",
          "Ein Gruss für den Bären",
          "Erfinde einen Gruss für den Stoffbären. Spiele drei Morgen vor. Nur am zweiten Morgen kommt etwas dazu. Was bleibt jeden Tag gleich?",
          "Vergleiche deine drei Grüsse. Was kannst du beim zweiten Gruss weglassen, damit alle gleich sind?",
          "Ein wiederkehrender Teil des Grusses ist an allen drei Tagen zu erkennen und lässt sich von der einmaligen Ergänzung trennen."
         ],
         "nmg-2-hoerspiel-forschen-v1": [
          "2.04",
          "NMG.4.2.a",
          "Rascheln und Klopfen",
          "Raschle mit einer Hand mit Papier. Klopfe zugleich mit der anderen auf den Tisch. Hör mit einer Hand auf. Erkläre, welcher Ton bleibt und woher er kommt.",
          "Halte jetzt die andere Hand still. Welches Geräusch hörst du noch und woher kommt es?",
          "Ein Geräusch hört mit der passenden Handlung auf. Das andere kann weiterklingen."
         ],
         "informatik-2-bildzeile-forschen-v1": [
          "2.05",
          "MI.1.3.b",
          "Ein Boot im Rahmen",
          "Male ein Bild mit einem Boot. Zeichne einen Rahmen darum und male aussen etwas dazu. Erfinde eine Zeile nur für das Bild im Rahmen.",
          "Decke alles ausserhalb des Rahmens ab. Passt dein Satz noch zu dem Bild, das du siehst?",
          "Der Satz trifft auf das Bild innerhalb des Rahmens zu. Das hinzugefügte Motiv bleibt draussen."
         ],
         "informatik-2-bildermappe-forschen-v1": [
          "2.06",
          "MI.2.3.c",
          "Wo steckt der Stern?",
          "Zeichne zwei Ordner. Gib ihnen Namen. Verteile die Bilder Mond, Wolke und Stern. Beschreibe den Weg zum Stern, ohne darauf zu zeigen.",
          "Folge deinen Worten. Welchen Ordner öffnest du und wie heisst das Bild, das du suchst?",
          "Die Wegbeschreibung nennt zuerst den passenden Ordner und dann den Namen des gesuchten Bildes."
         ],
         "spur-1-2-v1": [
          "2.07",
          "NMG.1.2.b",
          "Tschüss, kleiner Bär",
          "Erfinde einen Abschiedsgruss ohne Berührung. Sprich für das Bärenkind. Sag dem Fuchs, was du möchtest und was er lassen soll.",
          "Hör als Fuchs zu. Wie darfst du dich verabschieden und was sollst du lassen?",
          "Das Kind nennt einen eigenen Gruss und sagt aus der Sicht des Bärenkindes, welche Berührung es nicht möchte."
         ],
         "spur-2-2-v1": [
          "2.08",
          "NMG.2.4.a",
          "Zwei neue Vögel",
          "Zeichne für die Vogelkarte zwei neue Vögel. Gib ihnen etwas Gleiches und etwas Verschiedenes. Zeige mit dem Finger auf beide Stellen und erzähle davon.",
          "Vergleiche deine Vögel vom Schnabel bis zum Schwanz. Wo siehst du etwas Gleiches und wo einen Unterschied?",
          "Das Kind benennt ein Merkmal an beiden Vögeln und beschreibt einen Unterschied, etwa zwei verschiedene Schwanzformen."
         ],
         "spur-3-2-v1": [
          "2.09",
          "NMG.3.4.b",
          "Das Fernrohr aus Papier",
          "Forme aus Papier ein Fernrohr. Öffne es wieder. Beschreibe einer Figur, die beim Basteln nicht dabei war, welche Spur du jetzt noch am Blatt findest.",
          "Leg das Blatt flach hin und lass es los. Was siehst du jetzt noch von der Form deines Fernrohrs?",
          "Das Kind zeigt eine sichtbare Spur des Rollens oder beschreibt, dass sich das Blatt wieder glättet und die frühere Form kaum zu erkennen ist."
         ],
         "spur-4-2-v1": [
          "2.10",
          "NMG.4.4.1b",
          "Ein Wind, zwei Wirkungen",
          "Denk dir ein Windbild aus. Ein Papierdrachen fliegt hoch. Auf der Wiese will jemand ein Blatt Papier flach hinlegen. Spiele den Wind mit den Händen und erzähle von beiden Dingen.",
          "Zeig den Wind noch einmal. Bei welchem Plan hilft er dir und bei welchem stört er dich?",
          "Das Kind beschreibt, wie der Wind den Drachen trägt und das Papier anhebt oder verschiebt. Es sagt, weshalb das für die beiden Vorhaben verschieden ist."
         ],
         "spur-5-2-v1": [
          "2.11",
          "NMG.5.3.b",
          "Ein Tropfen Farbe",
          "Male den tropfenden Pinsel zweimal. Erfinde für das zweite Bild einen Schutz für den Tisch. Zeichne in beiden Bildern den Weg eines Tropfens.",
          "Fahre beide Wege mit dem Finger nach. Wo landet der Tropfen auf jedem deiner Bilder?",
          "Das Kind zeigt, wo der Tropfen zuerst den Tisch trifft und wie die eigene Erfindung ihn vorher auffängt."
         ],
         "spur-6-2-v1": [
          "2.12",
          "NMG.6.3.b",
          "Vom Saft zurück zum Apfel",
          "Male drei Bilder vom Apfel bis zum Saft im Glas. Erzähl die Geschichte rückwärts. Zeige am Ende, woraus der Saft gemacht ist.",
          "Starte beim Glas. Wie kommst du über dein mittleres Bild zurück zum Anfang der Geschichte?",
          "Das Kind geht vom Saft über einen Arbeitsschritt wie das Pressen zurück zum ganzen Apfel und benennt ihn als Ausgangsmaterial."
         ],
         "spur-7-2-v1": [
          "2.13",
          "NMG.7.2.b",
          "Wohnen in Moos",
          "Male das Dorf Moos am See. Zeichne ein Hausboot und ein Haus am Ufer. Lass aus jedem Zuhause eine Figur erzählen, wie sie dort wohnt.",
          "Erzähle noch einmal als beide Figuren. Woran hörst du, wer auf dem Hausboot wohnt?",
          "Das Kind zeigt zwei Wohnorte im gleichen Dorf und beschreibt einen Unterschied, etwa das Wohnen auf dem Wasser und an Land."
         ],
         "spur-8-2-v1": [
          "2.14",
          "NMG.8.3.a",
          "Der Dorfplatz im Wandel",
          "Male den Dorfplatz mit dem Schachfeld. Male ihn ein Jahr später noch einmal. Ändere genau eine Sache. Zeige sie und erzähle, was gleich geblieben ist.",
          "Lege deine Bilder nebeneinander. Wo findest du den einzigen Unterschied?",
          "Das Kind zeigt auf beiden Bildern dieselbe Stelle, beschreibt die Veränderung und nennt ein Merkmal, das auf beiden Bildern zu sehen ist."
         ],
         "spur-9-2-v1": [
          "2.15",
          "NMG.9.3.b",
          "Die Spur im Hof",
          "Male einen Hof von oben. Hinter dem Haus sind Steine im Kreis und daneben steht «Brunnenrand». Zeichne ein, wo früher Wasser geholt wurde. Erkläre deine Zeichnung.",
          "Zeig auf den Ort, den du eingezeichnet hast. Welches Wort im Plan hat dir geholfen?",
          "Das Kind setzt den Brunnen beim Steinring hinter dem Haus ein und verweist auf die Beschriftung des Rings."
         ],
         "spur-10-2-v1": [
          "2.16",
          "NMG.10.3.c",
          "Im Dorfmuseum",
          "Denk dir einen alten Gegenstand für das Dorfmuseum aus. Male ihn. Führe die Gäste im Spiel zu deinem Bild und erzähle ihnen, was sie daran über früher lernen können.",
          "Spiele einen Gast im Museum. Wie würdest du nach deiner Führung das alte Ding benutzen?",
          "Das Kind stellt einen Gegenstand vor und beschreibt eine frühere Verwendung, die es den Gästen im Museum zeigen möchte."
         ],
         "spur-11-2-v1": [
          "2.17",
          "NMG.11.2.b",
          "Leiser Mut",
          "Erfinde eine kurze Geschichte über leisen Mut. Erzähle, was der Figur schwerfällt und was sie trotzdem tut. Sag, warum das für dich mutig ist.",
          "Denk an die mutige Stelle in deiner Geschichte. Wie zeigst du, was der Figur schwerfällt?",
          "Das Kind benennt im eigenen Beispiel eine Schwierigkeit und begründet, warum die leise Handlung der Figur Mut kostet."
         ],
         "spur-12-2-v1": [
          "2.18",
          "NMG.12.3.b",
          "Pause im Puppentheater",
          "Im Puppentheater fehlt die Glocke. Erfinde ein Zeichen für die Pause. Spiel mit den Fingern zwei kurze Stücke. Zeig bei jeder Pause dein Zeichen.",
          "Spiele beide Pausen noch einmal. Woran erkennst du bei beiden Stücken, dass die Pause beginnt?",
          "Das Kind wiederholt in beiden Spielen dasselbe erkennbare Zeichen am Übergang zur Pause."
         ],
         "deutsch-3-blickwinkel-forschen-v1": [
          "3.01",
          "D.6.A.1.d",
          "Landung im Ballon",
          "Erzähle dieselbe Landung einmal als Kind im Ballon und einmal als Kind unten. Lass die anderen raten, wer gerade spricht.",
          "Erzähle die Landung noch einmal, ohne deinen Platz zu nennen. Woran kann man hören, wo du jeweils bist?",
          "Jede Stimme nennt etwas, das zu ihrem Standort passt. Beispielsweise kommt der Boden näher oder der Korb schwebt von oben herab."
         ],
         "deutsch-3-probe-forschen-v1": [
          "3.02",
          "D.6.C.1.f",
          "Mein Würfelspiel",
          "Erfinde ein Würfelspiel. Schreibe einen Satz für die Anleitung und einen Satz für eine Geschichte über das Spiel. Zeige, woran du sie unterscheidest.",
          "Lies beide Sätze ohne Titel vor. An welchen Wörtern erkennst du den Unterschied zwischen Spielregel und Geschichte?",
          "Eine Regel sagt, was bei einem Wurf zu tun ist. Die Geschichte erzählt von einem bestimmten Ereignis."
         ],
         "nmg-3-marktspiel-forschen-v1": [
          "3.03",
          "NMG.6.4.c",
          "Der wandernde Bon",
          "Male drei Marktstände A, B und C. A kauft bei B einen Apfel mit einem Bon. B kauft damit bei C eine Birne. Zeichne Pfeile für den Bon und für die Früchte.",
          "Fahre die Pfeile mit dem Finger nach. Wie zeigst du, dass für beide Einkäufe derselbe Bon reicht?",
          "Der Bon wechselt zweimal die Hand. Wer ihn für den Apfel erhält, kann denselben Bon für die Birne weitergeben."
         ],
         "nmg-3-hecke-forschen-v1": [
          "3.04",
          "NMG.2.1.d",
          "Die Hummel an der Blüte",
          "Zeichne eine Hummel und eine Blüte. Zeige mit einem Pfeil, wohin der Nektar gelangt. Welche Beobachtung würde zu deinem Pfeil passen?",
          "Folge deinem Pfeil mit dem Finger. Was müsstest du an der Blüte sehen, um die Richtung zu prüfen?",
          "Der Pfeil führt von der Blüte zur Hummel. Die Beschreibung geht über die blosse Nähe beider hinaus."
         ],
         "informatik-3-radioblitz-forschen-v1": [
          "3.05",
          "MI.1.2.d",
          "Schulfest im Radio",
          "Mach eine kurze Radiosendung über ein erfundenes Schulfest. Baue eine nützliche Auskunft und einen Witz ein. Sprich danach nur den Teil mit der Auskunft.",
          "Sprich die Auskunft ohne den Witz. Was kannst du mit dieser Auskunft für den Besuch am Fest planen?",
          "Ein verwendbarer Hinweis wie Ort und Zeit bleibt erhalten, wenn das Kind den unterhaltenden Teil weglässt."
         ],
         "informatik-3-saatband-forschen-v1": [
          "3.06",
          "MI.2.2.c",
          "Der Paketroboter",
          "Male je ein Paket auf vier kleine Zettel. Nur zwei tragen einen Pfeil. Spiele den Roboter. Prüfe jeden Zettel und drehe nur die mit Pfeil um. Erzähle, was du tust.",
          "Lege die vier Zettel wie am Anfang hin. Prüfe sie in umgekehrter Reihenfolge. Wann drehst du ein Paket um?",
          "Jedes Paket wird geprüft. Die Drehung folgt nur beim Pfeil. Die Reihenfolge der Pakete darf wechseln."
         ],
         "spur-1-3-v1": [
          "3.07",
          "NMG.1.1.c",
          "Drei Türme aus dem Kopf",
          "Zeichne für Kim einen Plan mit drei Türmen. Decke ihn zu und zeichne ihn aus dem Kopf. Zeige an beiden Bildern, wo ein Turm am gleichen Platz steht oder verrutscht ist.",
          "Lege beide Bilder nebeneinander. Wie zeigst du mit den zwei anderen Türmen, ob ein Turm verrutscht ist?",
          "Das Kind zeigt auf zwei bestimmte Stellen und beschreibt die Lage eines Turms etwa im Vergleich zu den beiden anderen."
         ],
         "spur-2-3-v1": [
          "3.08",
          "NMG.2.6.f",
          "Platz für Kräuter",
          "Zeichne eine Kräuterinsel zwischen Tor und Bank. Zeichne einen Weg zur Bank und einen Platz für die Füsse beim Sitzen. Erkläre, wie die Kräuter Platz behalten.",
          "Laufe mit zwei Fingern zur Bank und stelle sie dort als Füsse hin. Kommst du dabei irgendwo an die Kräuter?",
          "Das Kind zeigt auf dem Plan, wo der Weg an den Pflanzen vorbeiführt und wo beim Sitzen die Füsse stehen, ohne die Kräuter zu treffen."
         ],
         "spur-3-3-v1": [
          "3.09",
          "NMG.3.3.c",
          "Drei Dinge in der Küche",
          "Zeichne einen Holzlöffel, einen Metalllöffel und ein Schneidebrett aus Holz. Bilde zuerst Gruppen nach dem Material, dann nach der Aufgabe. Erkläre den Wechsel.",
          "Zeig auf den Holzlöffel. Wie begründest du für jede deiner beiden Regeln, was zu ihm gehört?",
          "Das Kind legt den Holzlöffel einmal zum Holzbrett und einmal zum Metalllöffel. Es nennt jeweils die Regel für die Gruppe."
         ],
         "spur-4-3-v1": [
          "3.10",
          "NMG.4.5.c",
          "Tag und Nacht",
          "Zeichne die Modell-Erde mit der Lampe links daneben. Markiere einen Ort mit Tag und einen mit Nacht. Erkläre, wie du die beiden Plätze gefunden hast.",
          "Zeige mit dem Finger, wie das Licht der Lampe fällt. Wie prüfst du damit deine beiden Markierungen?",
          "Das Kind markiert den Tag auf der zur Lampe gewandten Hälfte und die Nacht auf der abgewandten Hälfte. Es zeigt die Richtung des Lichts."
         ],
         "spur-5-3-v1": [
          "3.11",
          "NMG.5.1.c",
          "Muscheln im Gleichgewicht",
          "Eine Stange liegt in der Mitte auf. Links hängt eine Muschel 9 cm von der Mitte, rechts eine gleich schwere 5 cm. Zeichne, wie du eine versetzt, bis die Stange eben ist.",
          "Markiere die Mitte der Stange. Welche Abstände vergleichst du, um deine neue Stelle für die Muschel zu prüfen?",
          "Das Kind markiert die alte und die neue Stelle und zeigt, dass beide Muscheln nun gleich weit von der Mitte entfernt sind."
         ],
         "spur-6-3-v1": [
          "3.12",
          "NMG.6.1.c",
          "Hilfe fürs Schattenspiel",
          "Beim Schattenspiel haben erst zwei von fünf fertigen Figuren einen Stab. Für die Probe brauchen alle fünf einen. Sag dem nächsten Team, was noch zu tun ist.",
          "Male für jede Figur einen Punkt. Wie zeigst du an den Punkten, ob die Zahl der Stäbe in deinem Auftrag passt?",
          "Das Kind sagt, dass noch drei Stäbe fehlen und jede Figur ohne Stab einen bekommen soll."
         ],
         "spur-7-3-v1": [
          "3.13",
          "NMG.7.3.d",
          "Das Tram zum Töpferkurs",
          "Der Töpferkurs beginnt jeden Freitag um 14 Uhr an der Haltestelle. Schreibe eine passende Zeile für den Tramfahrplan. Erzähle, wie viel Zeit bis zum Kurs bleibt.",
          "Zähle von deiner Ankunft bis 14 Uhr weiter. Wie prüfst du mit dem Fahrplan, ob die Wartezeit jeden Freitag passt?",
          "Das Kind nennt eine Ankunft vor 14 Uhr an jedem Freitag und berechnet die Wartezeit passend zur erfundenen Ankunft."
         ],
         "spur-8-3-v1": [
          "3.14",
          "NMG.8.5.d",
          "Zeichen im Gartenplan",
          "Zeichne den Garten von oben. Oben wachsen von links nach rechts Mais, Erbsen und Rüben. Erfinde für jedes Beet ein Zeichen. Erkläre die Zeichen neben dem Plan.",
          "Decke den Auftrag zu. Welche drei Pflanzen liest du mit deinen Zeichen von links nach rechts ab?",
          "Das Kind setzt drei verschiedene Zeichen in der beschriebenen Reihenfolge ein und ordnet in der Legende jedem Zeichen die passende Pflanze zu."
         ],
         "spur-9-3-v1": [
          "3.15",
          "NMG.9.1.d",
          "Drei Abende im Lager",
          "Plane drei neue Abende am Lagerfeuer. Jeden Abend soll etwas anderes passieren. Alle drei Abende sollen zur gleichen Zeit enden. Stelle den Plan mit den Uhrzeiten vor.",
          "Lies deinen Plan für die drei Abende vor. Was fällt dir auf, wenn du die Tätigkeiten und die Zeiten am Schluss vergleichst?",
          "Das Kind nennt drei verschiedene Tätigkeiten und bei jeder dieselbe Uhrzeit für das Ende."
         ],
         "spur-10-3-v1": [
          "3.16",
          "NMG.10.5.b",
          "Wer spricht für wen?",
          "Spiele Eli am Schulfest. Melde für die Klasse den Flohmarkt an. Sage danach deinen eigenen Wunsch für das Fest. Man soll hören, wer was möchte.",
          "Sprich deine beiden Sätze noch einmal als Eli. Mit welchen Wörtern zeigst du, für wen du gerade sprichst?",
          "Das Kind spricht bei der Anmeldung im Namen der Klasse und kennzeichnet einen weiteren Wunsch ausdrücklich als eigenen."
         ],
         "spur-11-3-v1": [
          "3.17",
          "NMG.11.3.d",
          "Der geheime Lagerdienst",
          "Im Lager übernimmt ein Kind einen Dienst am Essplatz. Stell zwei seiner Handlungen vor, ohne den Dienst zu nennen. Verrate dann die Aufgabe und erkläre die Hinweise.",
          "Spiele die beiden Handlungen einzeln vor. Wie erklärst du bei jeder, was sie mit dem Dienst zu tun hat?",
          "Das Kind schildert zwei Handlungen, die auf dieselbe Aufgabe hinweisen, und erklärt den Zusammenhang zwischen Handlung und Aufgabe."
         ],
         "spur-12-3-v1": [
          "3.18",
          "NMG.12.2.c",
          "Vier Zeilen, zwei Gruppen",
          "Erfinde für vier Zeilen eines Psalms einen Leseplan für zwei Gruppen. Zeige mit den Händen, wann welche Gruppe spricht. Erkläre, wie die Gruppen sich abwechseln.",
          "Zeige zu jeder der vier Zeilen dein Handzeichen. Woran können beide Gruppen erkennen, wann du sie aufrufst?",
          "Das Kind ordnet die vier Zeilen den Gruppen zu. An den Handzeichen ist zu sehen, wann die sprechende Gruppe wechselt."
         ],
         "deutsch-4-stimmung-forschen-v1": [
          "4.01",
          "D.2.C.1.e",
          "Die leere Schaukel",
          "Im Garten hängt eine leere Schaukel. Erzähle in zwei Sätzen zuerst etwas Lustiges, dann etwas Unheimliches darüber. Markiere die Wörter, die die Stimmung verändern.",
          "Lies beide Sätze ohne die markierten Wörter. Was merkst du jetzt an der Stimmung der beiden Sätze?",
          "Die beiden Fassungen behalten die Schaukel bei. Konkrete Wörter wie «kichert» oder «knarrt» verändern die Wirkung."
         ],
         "deutsch-4-zettel-forschen-v1": [
          "4.02",
          "D.6.A.2.d",
          "Ein Brief auf Umwegen",
          "Ein Brief landet zuerst im falschen Haus. Erfinde eine überraschende Wendung und fasse die Geschichte in einem Satz zusammen.",
          "Lies nur deine Kurzfassung. Wo hörst du heraus, was den Weg des Briefes so überraschend verändert?",
          "In der Kurzfassung kommt vor, wodurch sich der Weg des Briefes ändert. Einzelheiten dürfen wegfallen."
         ],
         "nmg-4-magnetprobe-forschen-v1": [
          "4.03",
          "NMG.5.2.2c",
          "Zwei Wege zum Magneten",
          "Zwei Klammern rücken gerade auf einen Magneten zu. Eine rückt von 8 auf 3 cm. Erfinde für die zweite einen anderen Start bei gleichem Weg. Zeichne im selben Massstab.",
          "Fahre beide Wege zum Magneten nach. Wie prüfst du mit den Start- und Endzahlen, ob beide Klammern gleich weit rücken?",
          "Beide Abstände nehmen um 5 cm ab, zum Beispiel von 7 auf 2 cm. Die gezeichneten Wege verwenden denselben Massstab."
         ],
         "nmg-4-zeitband-forschen-v1": [
          "4.04",
          "NMG.9.1.f",
          "Umzug zwischen zwei Geburten",
          "Zeichne ein Zeitband für eine erfundene Familie. Zwei Geburten liegen 20 Jahre auseinander. Trage einen Umzug dazwischen ein und gib die Abstände zu beiden Geburten an.",
          "Fahre von der ersten Geburt über den Umzug zur zweiten. Wie viele Jahre erhältst du für den ganzen Weg?",
          "Beide Zeitabstände sind grösser als null und ergeben zusammen 20 Jahre."
         ],
         "informatik-4-badifest-forschen-v1": [
          "4.05",
          "MI.1.2.e",
          "Der korrigierte Aushang",
          "Schreibe für eine erfundene Lesung einen alten Aushang und eine neuere Korrektur. Verlege nur den Ort. Zeige, wie man erkennt, welcher Aushang jetzt gilt.",
          "Vertausche die Aushänge. Woran erkennst du jetzt den neuen und welche Angabe zur Lesung hast du geändert?",
          "Datierung und Veranstaltung sind eindeutig. Beide nennen denselben Veranstaltungstag, aber verschiedene Orte."
         ],
         "informatik-4-lichtspur-forschen-v1": [
          "4.06",
          "MI.2.2.e",
          "Zwei Automaten im Test",
          "Ein Automat zeigt immer zwei Punkte, der andere die Würfelzahl. Erfinde drei Würfe mit einer Zwei und mindestens einer anderen Zahl. Zeichne beide Anzeigen. Wo weichen sie ab?",
          "Lies deine drei Würfe der Reihe nach. Bei welchem Wurf siehst du zum ersten Mal verschiedene Anzeigen?",
          "Bei einer Zwei stimmen die Anzeigen überein. Bei mindestens einem anderen Wurf unterscheiden sie sich."
         ],
         "spur-1-4-v1": [
          "4.07",
          "NMG.1.1.d",
          "Zurück von der Insel",
          "Die Inselreise geht weiter. Denke dir zwei Rückfahrten aus. Lass eine Sache gleich und ändere eine andere. Erzähle von beiden Reisen so, als wärst du selbst an Bord.",
          "Erzähle als Kind an Bord von beiden Fahrten. Wie zeigst du mit deinen Worten, was bleibt und was sich ändert?",
          "Das Kind spricht in der Ichform. Es nennt für beide Fahrten ein gemeinsames Merkmal und beschreibt, was sich verändert hat."
         ],
         "spur-2-4-v1": [
          "4.08",
          "NMG.2.5.c",
          "Spuren im Holz",
          "Auf einer Baumscheibe siehst du zwei Narben. Eine entstand vor 42 Jahren. Erfinde ein Alter für die jüngere. Zeichne beide Zeitpunkte und erkläre ihren Abstand.",
          "Gehe von der älteren Narbe bis heute. Wie prüfst du mit einem Halt bei der jüngeren Narbe, ob dein Zeitabstand passt?",
          "Das Kind setzt die jüngere Narbe näher bei heute ein und nennt als Abstand die Differenz der beiden Altersangaben in Jahren."
         ],
         "spur-3-4-v1": [
          "4.09",
          "NMG.3.1.e",
          "Zwei Griffe an der Tür",
          "Zeichne eine Tür von oben mit einem Griff nahe am Scharnier und einem weiter weg. Drücke jeweils quer zur Tür. Zeichne die Kraft als Pfeil. Länger heisst mehr Kraft.",
          "Zeige mit dem Finger, wie du an jedem Griff drückst. Wie passen Richtung und Länge deiner Pfeile dazu?",
          "Das Kind zeichnet beide Pfeile quer zur Tür. Es ordnet den kürzeren Kraftpfeil dem Griff mit dem grösseren Abstand zum Scharnier zu."
         ],
         "spur-4-4-v1": [
          "4.10",
          "NMG.4.4.1d",
          "Drei Tage in Luzern",
          "Erfinde für Luzern drei Tage mit Wetter, das eher zum Winter passt. Gib jedem Tag eine Mittagstemperatur. Erkläre, was für den Winter spricht und was auch im Sommer vorkommt.",
          "Lies die drei Berichte vor. Was spricht zusammen für Winter und was könntest du auch an einem Sommertag beobachten?",
          "Das Kind vergleicht mehrere Tage und nennt ein Wettermerkmal, das die Jahreszeit allein offenlässt, etwa Wind."
         ],
         "spur-5-4-v1": [
          "4.11",
          "NMG.5.1.d",
          "Zwei Papierbrücken",
          "Zeichne die Enden der Papierbrücken als M und V. Unter dem Auto sinkt die Mitte beim M um 2 mm, beim V um 5 mm. Zeige das mit Pfeilen. Beschreibe den Unterschied in mm.",
          "Zeichne beide Pfeile von derselben Linie aus nach unten. Wie liest du an den Spitzen den Unterschied in Millimetern ab?",
          "Das Kind ordnet dem M den kürzeren und dem V den längeren Pfeil nach unten zu und nennt den Unterschied von 3 mm."
         ],
         "spur-6-4-v1": [
          "4.12",
          "NMG.6.2.d",
          "Abenddienst im Zug",
          "Die Lokführerin erzählt «Heute habe ich Abenddienst. Meine Familie und ich spielen erst morgen.» Erfinde eine offene Frage dazu und spiele das Gespräch vor.",
          "Spiele selbst die Lokführerin. Wie kannst du auf deine Frage antworten, damit man vom Dienst und vom Spielen erfährt?",
          "Die Frage lädt zum Erzählen ein. In der Antwort verbindet das Kind den Abenddienst mit dem Verschieben der gemeinsamen Spielrunde."
         ],
         "spur-7-4-v1": [
          "4.13",
          "NMG.7.4.d",
          "Vier Mikrofone für zwei Klassen",
          "Rot braucht heute bis 16 Uhr vier Mikrofone, Blau morgen ab 8 Uhr dieselben vier. Verfasse für beide Klassen einen Zettel mit Zeit und Ort der Übergabe. Erkläre den Plan.",
          "Lies den Zettel für Rot und dann für Blau. Wie prüfst du, ob jede Klasse die vier Geräte rechtzeitig hat?",
          "Das Kind nennt einen Treffpunkt und legt die Übergabe aller vier Geräte so, dass Rot sie bis 16 Uhr und Blau sie ab 8 Uhr nutzen kann."
         ],
         "spur-8-4-v1": [
          "4.14",
          "NMG.8.5.f",
          "Der kleine Campingplatz",
          "Im Modell des Campingplatzes werden 4 m zu 1 cm. Denk dir Längen für einen Zaun und einen Weg aus. Skizziere beide mit ihren echten und ihren verkleinerten Längen.",
          "Rechne vom Modell zurück. Welche Längen erhältst du für Zaun und Weg, und passen sie zu deinen echten Längen?",
          "Das Kind teilt bei beiden Strecken die Meterzahl durch vier und beschriftet die Längen draussen in Metern und im Modell in Zentimetern."
         ],
         "spur-9-4-v1": [
          "4.15",
          "NMG.9.1.e",
          "Zwölf Blitze",
          "Zeichne zwölf Blitze in gleichen Abständen. Markiere zwei verschieden lange Läufe mit Start und Ziel. Erkläre, um wie viele Abstände der längere Lauf den kürzeren übertrifft.",
          "Gehe die Läufe von Blitz zu Blitz ab. Wie zeigst du mit den Fingern, was du bei jedem Lauf gezählt hast?",
          "Das Kind zählt bei beiden Läufen die Lücken zwischen den markierten Blitzen und nennt den Unterschied in diesen Einheiten."
         ],
         "spur-10-4-v1": [
          "4.16",
          "NMG.10.4.e",
          "Der versteckte Zählfehler",
          "Erfinde vier verschiedene Wörter für ein Spiel. Jedes Wort zählt einmal. Zeichne eine Strichliste mit einem Zählfehler. Verbessere sie und begründe die Änderung mit der Regel.",
          "Zeige bei jedem Wort auf den passenden Strich. Wie kannst du damit deine Verbesserung erklären?",
          "Das Kind ordnet die Striche den Wörtern zu, bezeichnet den eigenen Zählfehler und stellt genau einen Punkt pro Wort her."
         ],
         "spur-11-4-v1": [
          "4.17",
          "NMG.11.3.e",
          "Eine Jacke, zwei Gründe",
          "Erfinde ein Gespräch über eine kaputte Jacke. Die Grossmutter und ihr Enkel wollen sie beide flicken. Gib ihnen verschiedene Gründe. Erkläre, worin sie übereinstimmen.",
          "Spiele erst die Grossmutter, dann den Enkel. Welche Wörter änderst du, damit man die beiden Gründe unterscheiden kann?",
          "Das Kind lässt beide Figuren dieselbe Reparatur vorschlagen und ordnet jeder Figur einen anderen Grund dafür zu."
         ],
         "spur-12-4-v1": [
          "4.18",
          "NMG.12.4.c",
          "Die Ostergeschichte",
          "Eine Familie erzählt an Ostern am Feuer von Jesu Auferstehung. Erfinde eine andere Art, dieselbe Geschichte zu zeigen. Berichte, was gleich bleibt und was sich ändert.",
          "Zeige deine Szene ohne Titel. Woran lässt du erkennen, dass es um dieselbe Geschichte geht wie am Feuer?",
          "Das Kind nennt den gemeinsamen Inhalt der Darstellungen und beschreibt zwei verschiedene Handlungen, etwa Erzählen und Zeichnen."
         ],
         "deutsch-5-spieluhr-forschen-v1": [
          "5.01",
          "D.6.A.2.f",
          "Der verpasste Einsatz",
          "Jo verpasst den Einsatz. Schreibe zwei kleine Berichte. Im ersten verrät ein Detail Lampenfieber, im zweiten ein zu leises Startsignal. Unterstreiche jedes Detail.",
          "Wenn du die unterstrichenen Stellen vertauschst, passt dann jeder Bericht noch zu seinem Grund?",
          "Ein Hinweis bezieht sich auf Jos Aufregung, der andere auf die Hörbarkeit des Signals. Das Verpassen allein erklärt beides noch nicht."
         ],
         "deutsch-5-eis-forschen-v1": [
          "5.02",
          "D.6.C.1.g",
          "Als das Eis brach",
          "Schreibe zwei kurze Szenen mit «Das Eis ist gebrochen». In der einen schmilzt oder bricht echtes Eis. Die andere spielt in einer neuen Klasse. Erkläre den Unterschied.",
          "Welche Wörter kannst du in jeder Szene einkreisen, damit klar wird, was «Eis» dort bedeutet?",
          "Die Fortsetzungen geben dem gleichen Ausdruck zwei Bedeutungen. Ein Stück Eis und ein erstes Gespräch sind unterscheidbar."
         ],
         "nmg-5-energiekette-forschen-v1": [
          "5.03",
          "NMG.3.2.e",
          "Licht am Velo",
          "Ein Velodynamo macht aus Bewegung elektrische Energie. Zeichne den Weg vom Rad bis zum Licht. Was ändert sich, wenn das Rad stoppt und es keinen Speicher gibt?",
          "Wenn du das Rad in Gedanken anhältst, wie weit kommst du dann noch auf dem Weg vom Rad zum Licht?",
          "Die Skizze unterscheidet Bewegung, elektrische Energie und Licht. Bei stillstehendem Rad liefert der Dynamo der Lampe keine Energie mehr."
         ],
         "nmg-5-uferplan-forschen-v1": [
          "5.04",
          "NMG.8.3.d",
          "Vom Grün zum Dorfplatz",
          "Zeichne zwei Pläne eines Dorfes in verschiedenen Jahren. Lass einen Bach und eine Brücke an derselben Stelle. Zeige, wo aus einer Wiese ein Platz wurde.",
          "Wie findest du die gleiche Fläche in beiden Jahren wieder, wenn du auf beiden Plänen bei der Brücke startest?",
          "Zwei datierte Pläne ermöglichen über die festen Bezugspunkte den Vergleich derselben Fläche."
         ],
         "informatik-5-teichseite-forschen-v1": [
          "5.05",
          "MI.1.3.e",
          "Ein Foto aus dem Bergheft",
          "Nora hat für die Mai-Ausgabe des «Berghefts» ein Foto gemacht. Gestalte eine Seite mit eigenem Titel und einem leeren Feld für das Foto. Nenne die Quelle und deinen Beitrag.",
          "Kannst du auf deiner Seite zeigen, woher das Foto stammt, wer es gemacht hat und was von dir ist?",
          "Die Beschriftung ordnet Nora das Foto zu und nennt Heft und Monat. Der neue Titel ist als eigener Beitrag erkennbar."
         ],
         "informatik-5-suchkarten-forschen-v1": [
          "5.06",
          "MI.2.3.i",
          "Die Suche nach der Insel",
          "Erfinde drei Karten mit Titel und Kurztext. Für das Wort «Insel» soll die Titelsuche eine und die Suche in Titel und Text zwei Karten finden. Markiere alle Treffer.",
          "Wie viele Karten findest du für «Insel», wenn du erst die Kurztexte abdeckst und sie dann wieder aufdeckst?",
          "Eine Karte nennt das Wort im Titel, eine weitere ausschliesslich im Text. Die dritte enthält es nirgends."
         ],
         "spur-1-5-v1": [
          "5.07",
          "NMG.1.1.e",
          "Das Spiel der Vogelrufe",
          "Jan hat nur noch zwei Vogelrufe für sein Spiel. Entwirf den Anfang der Runde und sprich die ersten Sätze als Spielleiter. Wann kommen die Rufe zum Einsatz?",
          "Wenn du selbst mitspielst und deine Anleitung hörst, weisst du bei jedem der beiden Rufe, was du tun sollst?",
          "Das Kind baut die beiden Rufe in eine Spielidee ein und gibt den Mitspielenden eine konkrete Anweisung für die erste Runde."
         ],
         "spur-2-5-v1": [
          "5.08",
          "NMG.2.6.g",
          "Ein Blick auf den Weiher",
          "Zeichne den Weiher mit Schilf und zwei Stellen, wo Frösche sitzen. Plane einen Weg zu einem Platz mit Blick auf beide Stellen. Zeige, wie der Weg das Schilf schont.",
          "Wenn du den Weg mit dem Finger nachfährst, wo kommst du dem Schilf am nächsten und was siehst du am Ziel?",
          "Das Kind zeichnet den Weg ausserhalb des Schilfs und zeigt vom Beobachtungsplatz zwei freie Blickrichtungen zu den Fröschen."
         ],
         "spur-3-5-v1": [
          "5.09",
          "NMG.3.1.f",
          "Welches Lied ist kürzer?",
          "Erfinde für die Tonprobe zwei Lieder. Das spätere soll kürzer sein. Notiere auf der laufenden Uhr Anfang und Ende beider Lieder. Zeige mit den Zeiten, dass dein Plan passt.",
          "Welche Dauer erhältst du für jedes Lied, wenn du auf der Uhr vom Anfang bis zum Ende weiterzählst?",
          "Das Kind nennt vier Zeitpunkte, bildet für jedes Lied den Abstand vom Anfang zum Ende und vergleicht die beiden Dauern."
         ],
         "spur-4-5-v1": [
          "5.10",
          "NMG.4.1.e",
          "Der Start im Hörspiel",
          "Erfinde für den Start des Hörspiels ein Zeichen an der Tafel und eines für die Ohren. Erkläre, was ein Kind mit Blick ins Buch davon bemerkt.",
          "Wenn du das Zeichen an der Tafel verdeckst, woran erkennst du beim Hörsignal den genauen Start?",
          "Das Kind beschreibt für denselben Zeitpunkt zwei verschiedene Wege der Wahrnehmung. Es nennt einen, der auch ohne Blick zur Tafel funktioniert."
         ],
         "spur-5-5-v1": [
          "5.11",
          "NMG.5.1.e",
          "Zwei Wege zum Sägeblatt",
          "Wasser und Wind treiben je ein Rad an. Ein Stift nahe am Rand jedes Rads ist über eine Stange mit einem Sägeblatt verbunden. Zeichne beide Wege. Zeige die Bewegung der Stangen.",
          "Wenn du die Pfeile bei beiden Sägen nachfährst, kannst du die Bewegung beider Stangen mit den Händen zeigen?",
          "Das Kind führt beide Wege vom jeweiligen Rad über die Stange zum Sägeblatt und zeigt mit der Hand das Schieben und Zurückziehen."
         ],
         "spur-6-5-v1": [
          "5.12",
          "NMG.6.4.e",
          "Zehn Kinder, sieben Kreisel",
          "Zehn Kinder wollen je einen Kreisel. Erst liegen 7 zu je 5 Spielmünzen bereit. Erfinde für die zehn Wünsche eine Runde mit mehr Kreiseln. Lege den Stückpreis fest und vergleiche.",
          "Was fällt dir bei den Wünschen, der Zahl der Kreisel und dem Stückpreis auf, wenn du beide Runden vergleichst?",
          "Das Kind hält die zehn Wünsche fest, nennt ein grösseres Angebot und beschreibt, wie sich der Preis pro Kreisel ändert oder gleich bleibt."
         ],
         "spur-7-5-v1": [
          "5.13",
          "NMG.7.1.e",
          "Eine ehrliche Schlagzeile",
          "Ein Chorkind lernt nach Gehör und kann keine Noten lesen. Schreibe die Schlagzeile «Alle im Chor lesen Noten» neu. Erkläre der Redaktion, was über die anderen offenbleibt.",
          "Kannst du jedes Wort deiner Schlagzeile mit dem belegen, was du über das eine Chorkind weisst?",
          "Das Kind begrenzt die Aussage auf das bekannte Beispiel und erklärt, weshalb daraus weder eine Mehrheit noch eine genaue Anzahl folgt."
         ],
         "spur-8-5-v1": [
          "5.14",
          "NMG.8.2.e",
          "Wozu dient die Wiese?",
          "Erzähle von zwei Wiesen. Eine liefert Futter für Tiere, die andere dient der Freizeit. Erfinde für jede Wiese eine Szene und erkläre, welche Tätigkeit ihren Zweck zeigt.",
          "Wenn du nur die Tätigkeiten auf den beiden Wiesen beschreibst, woran erkennt man, wozu jede Wiese dient?",
          "Das Kind beschreibt für jede Wiese eine sichtbare Handlung, etwa das Verladen von Heu für den Stall und ein Ballspiel, und erklärt daran die Nutzung."
         ],
         "spur-9-5-v1": [
          "5.15",
          "NMG.9.3.f",
          "Hinter dem Festwagen",
          "Zeichne einen hohen Festwagen von oben. Setze einen Hund und zwei Kinder so ein, dass nur eines den Hund sieht. Erzähle die Szene aus beiden Blickwinkeln.",
          "Wenn du von jedem Kind eine Linie zum Hund ziehst, passen beide Erzählungen zu dem, was du auf dem Plan siehst?",
          "Das Kind zeichnet oder zeigt die beiden Blicklinien zum Hund. Eine davon trifft auf den Wagen. Dazu passen die zwei Berichte."
         ],
         "spur-10-5-v1": [
          "5.16",
          "NMG.10.3.g",
          "Der neue Buskurs",
          "Das Schulbüro bestimmt die Abfahrtszeit. Spiele das Büro und den Fahrdienst für einen neuen Buskurs. Sprich die Freigabe und die Ansage für die Fahrgäste mit der Zeit.",
          "Welche Zeit hörst du in jeder Rolle, wenn du die Freigabe und die Ansage direkt nacheinander sprichst?",
          "Das Kind lässt das Schulbüro eine Zeit freigeben. Anschliessend gibt der Fahrdienst dieselbe Zeit an die Fahrgäste weiter."
         ],
         "spur-11-5-v1": [
          "5.17",
          "NMG.11.3.f",
          "Neun Kannen für drei Beete",
          "Ein Beet ist trocken, zwei sind feucht. Verteile neun Kannen Wasser auf zwei verschiedene Arten. Skizziere beide Pläne. Erkläre, welche Idee von Fairness hinter jedem steckt.",
          "Wenn du in beiden Plänen die Kannen nachzählst, wie erklärst du danach, was du jeweils fair findest?",
          "Das Kind verteilt in jedem Plan alle neun Kannen und begründet die Unterschiede etwa mit gleichen Anteilen oder unterschiedlichem Bedarf."
         ],
         "spur-12-5-v1": [
          "5.18",
          "NMG.12.5.d",
          "Zwei Kirchgemeinden",
          "Gestalte für ein Heft die Einträge einer reformierten und einer katholischen Kirchgemeinde. Gib jeweils Religion und Konfession an. Erkläre, warum eine Angabe übereinstimmt.",
          "Wie erklärst du die Gemeinsamkeit und den Unterschied, wenn du beide Einträge Zeile für Zeile vergleichst?",
          "Das Kind trägt bei beiden Gemeinden Christentum als Religion ein und ordnet reformiert und katholisch den jeweiligen Konfessionen zu."
         ],
         "deutsch-6-fenster-forschen-v1": [
          "6.01",
          "D.6.A.2.g",
          "Das offene Fenster",
          "Ari schliesst das Fenster. Erfinde einen Anfang, der zwei Gründe offenlässt. Ergänze dann je einen Satz, mit dem einer der Gründe wahrscheinlicher wird.",
          "Wenn du deine beiden Schlusssätze abdeckst, welche Gründe passen dann noch zu Aris Handlung?",
          "Beide Lesarten sind mit dem Anfang vereinbar. Die beiden Fortsetzungen liefern unterschiedliche Belege."
         ],
         "deutsch-6-satzkette-forschen-v1": [
          "6.02",
          "D.6.B.1.d",
          "Vier Sätze am Stück",
          "Verfasse eine Kette aus vier Sätzen. Der letzte Gegenstand eines Satzes eröffnet den nächsten. Lies die Kette vor und zeige ihre drei Verbindungen.",
          "Kannst du beim Vorlesen an jedem Übergang die beiden Wörter zeigen, die deine Sätze verbinden?",
          "An jedem Übergang greift der neue Satz den letzten Gegenstand des vorherigen auf. Dabei dürfen die drei Gegenstände verschieden sein."
         ],
         "nmg-6-gemeindeteams-forschen-v1": [
          "6.03",
          "NMG.10.3.f",
          "Neue Bühne für die Lesung",
          "Eine Lesung wechselt den Saal. Schreibe dem Technikteam eine Nachricht mit neuem Saal und Uhrzeit. Formuliere eine Rückfrage, die das Team vor dem Aufbau klären muss.",
          "Was weisst du als Mitglied des Technikteams nach der Nachricht schon und was musst du vor dem Aufbau noch klären?",
          "Saal und Zeitpunkt sind erkennbar. Die Rückfrage klärt eine Abhängigkeit wie den Zugang oder die Anschlüsse vor Ort."
         ],
         "nmg-6-lesezeit-forschen-v1": [
          "6.04",
          "NMG.11.4.c",
          "Eine halbe Stunde zu zweit",
          "Mia kann von 14 bis 15 Uhr, Tim von 15 bis 16 Uhr. Ein Kind darf seine Zeit um eine halbe Stunde verschieben. Zeichne eine gemeinsame Bauzeit ein und prüfe beide Wünsche.",
          "Wenn du die gemeinsame Bauzeit auf deinem Plan markierst, wie lange dauert sie und wessen Zeit hast du verschoben?",
          "Ein Zeitfenster ändert sich um 30 Minuten. Eine gemeinsame halbe Stunde wird sichtbar, zum Beispiel von 14.30 bis 15 Uhr."
         ],
         "informatik-6-plakatprobe-forschen-v1": [
          "6.05",
          "MI.1.3.f",
          "Stimmen in Kästchen",
          "Zeichne ein Balkendiagramm für 10, 15 und 30 Stimmen mit 5 Stimmen pro Kästchen. Erkläre ohne Ablesen der Zahlen, woran du das Verhältnis 1 zu 3 erkennst.",
          "Wie oft passt der kürzeste Balken in den längsten, wenn du die Zahlen abdeckst und die Kästchen zählst?",
          "Am gleichen Nullpunkt beginnen Balken von 2, 3 und 6 Kästchen. Der dritte ist dreimal so lang wie der erste."
         ],
         "informatik-6-paketband-forschen-v1": [
          "6.06",
          "MI.2.2.f",
          "Ein Stern ab zwölf",
          "Ab 12 Punkten gibt es einen Stern. Schreibe für 11, 12 und 13 Punkte die erwartete Anzeige auf. Vergleiche sie mit «mehr als 12» und formuliere eine passende Bedingung.",
          "Wenn du deine neue Regel mit 11, 12 und 13 Punkten testest, stimmt jede Anzeige mit deiner Vorhersage überein?",
          "Nur bei 12 weichen die Anzeigen ab. «Mindestens 12» oder «mehr als 11» liefert bei ganzzahligen Punkten die gewünschte Folge."
         ],
         "spur-1-6-v1": [
          "6.07",
          "NMG.1.6.d",
          "Alle mögen Blau?",
          "Erfinde für den Sportladen einen Werbesatz über die Farbwünsche aller Kinder im Klub. Lass ein erfundenes Kind darauf antworten. Erkläre, wann der Satz nicht mehr stimmt.",
          "Welche Wörter im Werbesatz musst du prüfen, wenn du die Antwort des Kindes noch einmal liest?",
          "Das Kind stellt einer Aussage über alle einen ausdrücklich anderen Wunsch gegenüber. Es erklärt, warum dieser eine Fall genügt."
         ],
         "spur-2-6-v1": [
          "6.08",
          "NMG.2.4.f",
          "Mein Pflanzenschlüssel",
          "Male drei Pflanzen. Zwei haben die gleiche Blattform, aber verschiedene Blüten. Baue einen Schlüssel mit zwei Fragen. Frage zuerst nach der Blattform. Zeige den Weg zum Ziel.",
          "Wenn du jede Pflanze einzeln mit deinem Schlüssel prüfst, kommst du jedes Mal zu genau einer passenden Pflanze?",
          "Das Kind nennt beim Durchgehen des Schlüssels zwei sichtbare Merkmale. Das zweite trennt Pflanzen, die beim ersten noch zusammengehören."
         ],
         "spur-3-6-v1": [
          "6.09",
          "NMG.3.2.f",
          "Energie für die Reise",
          "Zwei Modellzüge brauchen Energiepunkte fürs Anfahren und für drei Strecken. Erfinde Zahlen so, dass der Zug mit dem teureren Start insgesamt weniger braucht. Rechne vor.",
          "Wenn du bei beiden Zügen die Punkte vom Start bis zum Ziel addierst, wie passt das Ergebnis zu den Startwerten?",
          "Das Kind weist für beide Züge alle vier Werte aus und vergleicht die Summen. Der höhere Startwert gehört zur kleineren Gesamtsumme."
         ],
         "spur-4-6-v1": [
          "6.10",
          "NMG.4.3.g",
          "Ein Stern im Schatten",
          "Zeichne Punktlampe, Schild und Wand von der Seite. Bestimme beide Schattengrenzen. Zeichne die obere Grenze von vorne mit einem Stern, der teils im Schatten liegt.",
          "Wenn du den oberen Schattenrand an der Wand markierst, welche Teile deines Sterns liegen im Licht und welche im Schatten?",
          "Die Strahlen treffen über die Schildkanten auf die Wand. In der Vorderansicht reicht der Stern über die obere Schattengrenze hinaus."
         ],
         "spur-5-6-v1": [
          "6.11",
          "NMG.5.3.f",
          "Wasser und Zeit",
          "Vergleiche zwei Giessanlagen für gleich viele Töpfe. Erfinde Liter und Minuten pro Woche. Die neue spart Wasser, braucht aber mehr Zeit. Berechne die Unterschiede.",
          "Kannst du beide Unterschiede nachrechnen und zeigen, ob sich deine Werte auf gleich viele Töpfe und dieselbe Zeit beziehen?",
          "Das Kind nennt für jede Anlage Liter und Minuten pro Woche und gibt an, wie viele Liter es spart und wie viele Minuten hinzukommen."
         ],
         "spur-6-6-v1": [
          "6.12",
          "NMG.6.4.h",
          "Zwei Etuis im Vergleich",
          "Erfinde für zwei Etuis Herstellungskosten, Ladenpreis und Zahl der Klemmer beim Öffnen in 100 Versuchen. Vergleiche Preis minus Herstellungskosten und Zahl der Klemmer.",
          "Kannst du bei beiden Etuis den Abstand zwischen Preis und Kosten nachrechnen und dann nur die Klemmer vergleichen?",
          "Das Kind zieht für jedes Etui die Kosten vom Preis ab und vergleicht die Zahl der Klemmer gesondert bei gleicher Versuchszahl."
         ],
         "spur-7-6-v1": [
          "6.13",
          "NMG.7.2.f",
          "Was das Foto nicht zeigt",
          "Das Hafenfoto zeigt nur Fischstände. Der Marktbericht nennt den Reisverkauf am Bahnhof derselben Stadt. Schreibe eine Bildlegende mit beiden Quellen und einer offenen Frage.",
          "Kannst du für jede Aussage deiner Bildlegende die Quelle nennen und zeigen, was beide Quellen offenlassen?",
          "Das Kind trennt den Bildausschnitt vom Bericht über den Reisverkauf und fragt nach etwas, das beide Quellen offenlassen, etwa weiteren Waren."
         ],
         "spur-8-6-v1": [
          "6.14",
          "NMG.8.5.i",
          "Norden zeigt nach links",
          "Zeichne eine Burg und den Nordpfeil nach links. Setze ein Kreuz für den Brunnen östlich der Burg. Ergänze ein Zeichen für einen Ort südlich des Brunnens. Erkläre den Plan.",
          "Wenn du den Nordpfeil nach oben drehst, wo liegt der Brunnen von der Burg aus und wo das neue Zeichen vom Brunnen aus?",
          "Das Kind setzt das Kreuz auf dem Blatt oberhalb der Burg und das neue Zeichen rechts vom Kreuz. Es erklärt beide Richtungen mithilfe des Nordpfeils."
         ],
         "spur-9-6-v1": [
          "6.15",
          "NMG.9.4.f",
          "Die Hüterin des Waldes",
          "Eine mutige Waldhüterin ist die Heldin einer Sage. Erfinde mit ihr einen Spruch zur Abstimmung über einen Waldpark. Erkläre seine Wirkung und nenne eine offene Frage zum Park.",
          "Wenn du die Waldhüterin aus dem Spruch weglässt, wie verändert sich seine Wirkung und was bleibt zum Park ungeklärt?",
          "Das Kind verbindet eine Eigenschaft der Figur mit der gewünschten Stimmabgabe und nennt eine offene Sachfrage, etwa zur Grösse des Parks."
         ],
         "spur-10-6-v1": [
          "6.16",
          "NMG.10.4.h",
          "Ein Schneepflug für vier Dörfer",
          "Verfasse für die vier Dörfer eine Regel zum Schneepflug. Lege fest, wer wie oft die Route beschliesst. Zeige an zwei Wintern, wie sich die Route dadurch ändern kann.",
          "Kannst du für beide Winter zeigen, wer laut deiner Regel die Route festlegt und was sich für die Dörfer ändert?",
          "Das Kind benennt eine wiederkehrende gemeinsame Entscheidung und zeigt an zwei Beispielen, wie sie die Reihenfolge der geräumten Strassen beeinflusst."
         ],
         "spur-11-6-v1": [
          "6.17",
          "NMG.11.4.d",
          "Markt im Regen",
          "Zeichne einen verregneten Markttag. Plane Platz für trockene Stände und einen freien Veloweg. Erkläre aus Sicht beider Gruppen, wie dein Entwurf ihnen hilft.",
          "Wenn du in deiner Zeichnung erst am Stand stehst und dann Velo fährst, wo könnte es für jede Gruppe noch schwierig werden?",
          "Das Kind zeigt für die Standbetreiber den Regenschutz und verfolgt für das Veloteam eine durchgehende Strecke ohne Hindernis."
         ],
         "spur-12-6-v1": [
          "6.18",
          "NMG.12.2.e",
          "Hoffnung im Garten",
          "Erfinde zwei Sätze zur Sonnenblume im Kirchengarten. Berichte zuerst, was man sehen kann. Lass dann eine Figur erklären, wie das Gesehene sie an ihre Hoffnung auf Gott erinnert.",
          "Welche Stelle im ersten Satz kannst du mit den Worten verbinden, mit denen die Figur ihre Hoffnung ausdrückt?",
          "Das Kind trennt ein sichtbares Merkmal der Pflanze von der religiösen Deutung und zeigt, wie die Figur beides miteinander verbindet."
         ]
        }
        """#
        return (try? JSONDecoder().decode([String: [String]].self, from: Data(papier.utf8))) ?? [:]
    }()
}

/// Die Selbstauskunft ist ein Wunsch des Kindes. Keine Auswertung von
/// Handschrift, Sprache oder Text, keine Übernahme in den Lernstand.
public struct Papierweg: Sendable, Equatable {
    public enum Wunsch: Sendable { case zeigen, hilfe }
    public let blatt: Papierauftrag
    public private(set) var wunsch: Wunsch?
    public private(set) var gemeinsam = false
    public private(set) var erneut = false

    public init(_ blatt: Papierauftrag) { self.blatt = blatt }

    public var frage: String? { wunsch == nil ? nil : blatt.rückfrage }
    public var vergleich: String? { gemeinsam ? blatt.beobachtung : nil }
    public var anleitung: String? {
        guard let wunsch else { return nil }
        switch wunsch {
        case .zeigen:
            return erneut ? "Vergleiche noch einmal. Was möchtest du beibehalten oder ändern?" : "Schau noch einmal auf deine Idee."
        case .hilfe:
            return "Nimm dir eine Sache vor. Wenn du möchtest, probiere sie mit jemandem zusammen."
        }
    }

    public mutating func öffnen(_ wahl: Wunsch) {
        guard wunsch == nil else { return }
        wunsch = wahl
    }

    public mutating func umschalten() {
        guard wunsch != nil else { return }
        gemeinsam.toggle()
    }

    public mutating func weiterarbeiten() {
        guard wunsch != nil else { return }
        erneut = true
        wunsch = nil
        gemeinsam = false
    }

    public static func hilferuf(_ text: String) -> String? {
        Lernsuche.schreibschutz([text]) == .hilfe ? Hausblatt.Hinweis.hilfe.text : nil
    }
}
