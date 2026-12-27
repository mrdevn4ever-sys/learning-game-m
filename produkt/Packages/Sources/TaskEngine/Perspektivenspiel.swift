import Foundation

/// Fiktive Geschichten. Eine passende Wahl ist eine mögliche Lösung für
/// die beschriebenen Bedingungen. Erklärungen bleiben beim Kind.
public struct Entscheidungsgeschichte: Decodable, Equatable, Identifiable, Sendable {
    public enum Thema: String, Codable, Sendable {
        case rollen, welt
        public var titel: String {
            self == .rollen ? "Wer übernimmt welche Rolle?" : "Wie arbeiten wir über Grenzen hinweg zusammen?"
        }
    }
    public struct Weg: Decodable, Equatable, Sendable {
        public let text, folge, weiter: String
        public let passt: Bool
    }
    public let klasse: Int
    public let thema: Thema
    public let titel, wissen, szene, frage, hilfe, wechsel, auftrag, beispiel, grenze: String
    public let wege: [Weg]
    public var id: String { "bne-\(klasse)-" + thema.rawValue + "-geschichte" }

    public static func für(_ klasse: Int) -> [Self] {
        alle.filter { $0.klasse == klasse }
    }

    static let alle = (try? JSONDecoder().decode([Self].self, from: Data(inhalt.utf8))) ?? []
}

public struct Perspektivenspiel: Sendable {
    public let geschichte: Entscheidungsgeschichte
    public private(set) var reihenfolge: [Int] = []
    public private(set) var hilfen = 0
    public private(set) var anwendung = false
    public private(set) var beispielSichtbar = false

    public init(_ geschichte: Entscheidungsgeschichte) { self.geschichte = geschichte }

    public var folge: Entscheidungsgeschichte.Weg? {
        guard !anwendung, let letzte = reihenfolge.last else { return nil }
        return geschichte.wege[letzte]
    }

    /// Erst zwei verschiedene Vorschläge betrachten. Ein blosses Doppeltippen
    /// genügt ebenso wenig wie zwei für die Situation ungeeignete Ideen.
    public var kannÜbertragen: Bool {
        reihenfolge.count > 1 && reihenfolge.contains { geschichte.wege[$0].passt }
    }

    public mutating func wähle(_ nummer: Int) {
        guard !anwendung, geschichte.wege.indices.contains(nummer) else { return }
        reihenfolge.removeAll { $0 == nummer }
        reihenfolge.append(nummer)
    }

    public mutating func hilfe() {
        guard !anwendung else { return }
        hilfen = min(2, hilfen + 1)
    }

    public mutating func übertragen() {
        guard !anwendung, kannÜbertragen else { return }
        anwendung = true
    }

    public mutating func vergleichen() {
        guard anwendung else { return }
        beispielSichtbar.toggle()
    }

    public mutating func zurück() {
        beispielSichtbar = false
        anwendung = false
    }
}

extension Entscheidungsgeschichte {
    // Eigene Geschichten, kein externer Abruf und keine Texteingabe.
    private static let inhalt = #"""
[
  {
    "klasse": 1,
    "thema": "rollen",
    "titel": "Wer gibt den Takt an?",
    "wissen": "Mädchen und Buben können viele Rollen ausprobieren.",
    "szene": "Gestern trommelte ein Mädchen. Ein Bub tanzte. Heute wollen beide den Takt angeben. Es gibt eine Trommel und zwei Lieder.",
    "frage": "Wie würdest du die Lieder planen?",
    "wege": [
      {
        "text": "Wir spielen beide Lieder so wie gestern.",
        "folge": "Beide kennen ihre Rolle gut. Der Bub wartet noch auf seine Runde an der Trommel.",
        "weiter": "Frag beide, was sie beim zweiten Lied machen möchten.",
        "passt": false
      },
      {
        "text": "Nach einem Lied tauschen wir die Rollen.",
        "folge": "Jedes Kind gibt ein ganzes Lied lang den Takt an. Eines wartet ein Lied.",
        "weiter": "Lasst beide mitreden, wer beginnt.",
        "passt": true
      },
      {
        "text": "Bei jedem Lied wechseln wir in der Mitte.",
        "folge": "Beide trommeln bei beiden Liedern. Der Wechsel braucht etwas Übung.",
        "weiter": "Vereinbart ein Zeichen für den Wechsel.",
        "passt": true
      }
    ],
    "hilfe": "Was möchte jedes Kind einmal tun?",
    "wechsel": "Stell dir vor, du tanzt. Wann bist du an der Trommel?",
    "auftrag": "Ein Bub und ein Mädchen spielen mit Puppen. Beide wollen den Drachen spielen. Wie plant ihr zwei Szenen?",
    "beispiel": "Im ersten Teil spielt ein Kind den Drachen, im zweiten das andere. Beide dürfen brüllen.",
    "grenze": "Eine Rollenwahl im Spiel zeigt noch keine dauerhafte Veränderung von Rollenbildern."
  },
  {
    "klasse": 1,
    "thema": "welt",
    "titel": "Grüsse über das Meer",
    "wissen": "Bei einem gemeinsamen Lied zählt jeder Gruss, auch der von weit weg.",
    "szene": "Zwei Klassen aus fernen Ländern schicken sich Töne. Die eine raschelt leise, die andere klatscht laut. Beide wollen ihren Gruss gut hören.",
    "frage": "Wie baust du daraus ein Grusslied?",
    "wege": [
      {
        "text": "Erst raschelt es, dann wird geklatscht.",
        "folge": "Jede Klasse hat einen eigenen Moment im Lied. Die Kinder müssen auf ihren Einsatz warten.",
        "weiter": "Frag beide Klassen, ob die Länge ihrer Teile passt.",
        "passt": true
      },
      {
        "text": "Wir klatschen laut zum ganzen Rascheln.",
        "folge": "Das klingt lebhaft. Der leise Gruss könnte dabei untergehen.",
        "weiter": "Hör aus der Ferne zu. Wo hörst du noch das Rascheln?",
        "passt": false
      },
      {
        "text": "Wir klatschen beide Grüsse nach.",
        "folge": "Ihr klatscht im gleichen Takt. Die erste Klasse hört ihr Rascheln aber nicht mehr.",
        "weiter": "Frag die erste Klasse, welcher Klang ihr wichtig ist.",
        "passt": false
      }
    ],
    "hilfe": "Schliess die Augen. Was könntest du hören?",
    "wechsel": "Du hast den leisen Gruss geschickt. Woran erkennst du ihn wieder?",
    "auftrag": "Kinder aus zwei fernen Ländern schicken ein leises Summen und lautes Stampfen. Wie könnten beide ihren Gruss wiedererkennen?",
    "beispiel": "Ich lasse das Summen allein beginnen. Nach einer Pause kommt das Stampfen. So höre ich beide Grüsse.",
    "grenze": "Das erfundene Klangbeispiel übt gegenseitige Rücksicht über Distanz. Es erklärt keine internationalen Konflikte."
  },
  {
    "klasse": 2,
    "thema": "rollen",
    "titel": "Die Fähre im Bilderbuch",
    "wissen": "Frauen und Männer können denselben Beruf ausüben. Ein Bild zeigt oft nur einen Augenblick.",
    "szene": "Auf dem Bild lenkt ein Mann die Fähre. Eine Frau prüft die Billette. Beide erzählen, dass sie diese Arbeiten abwechselnd machen.",
    "frage": "Was zeigst du in der Ausstellung über ihre Arbeit?",
    "wege": [
      {
        "text": "Ich vergrössere das Bild und male die Geräte genau nach.",
        "folge": "Man erkennt das Steuer und die Billette gut. Was die beiden sonst noch tun, bleibt verborgen.",
        "weiter": "Welche kurze Notiz könnte das Bild ergänzen?",
        "passt": false
      },
      {
        "text": "Ich zeichne die ganze Strecke der Fähre auf eine Karte.",
        "folge": "Jetzt weiss man, wohin die Fähre fährt. Wer welche Arbeit übernehmen kann, bleibt offen.",
        "weiter": "Wo könntest du auf der Karte die beiden Menschen zeigen?",
        "passt": false
      },
      {
        "text": "Auf einem zweiten Bild tauschen die beiden ihre Arbeit.",
        "folge": "Die Gäste sehen, dass beide steuern und Billette prüfen können. Zwei Bilder brauchen mehr Platz.",
        "weiter": "Gib den Bildern kurze Titel, damit die Gäste die beiden Fahrten unterscheiden.",
        "passt": true
      }
    ],
    "hilfe": "Welche Geschichte haben die beiden zum Bild erzählt?",
    "wechsel": "Du bist die Frau auf dem Bild. Welche deiner Arbeiten erkennt ein Gast noch nicht?",
    "auftrag": "Auf einem Foto knetet eine Bäckerin Teig. Ein Bäcker verkauft Brot. Beide wechseln sich ab. Wie könntest du das mit einem Satz zum Foto zeigen?",
    "beispiel": "Am Nachmittag knetet der Bäcker den Teig und die Bäckerin verkauft Brot. Beide kennen beide Arbeiten.",
    "grenze": "Die Geschichte zeigt zwei erfundene Personen. Sie sagt nichts über die Verteilung von Berufen in der Schweiz aus."
  },
  {
    "klasse": 2,
    "thema": "welt",
    "titel": "Zwei Wege zur Schule",
    "wissen": "Wege sehen auf einer Karte manchmal kurz aus und dauern doch lange.",
    "szene": "Im Spiel geht eine Klasse im Bergland 20 Minuten zur Schule. Im fernen Inselland warten die Kinder 15 Minuten am Steg. Dann fahren sie 5 Minuten zur Schule.",
    "frage": "Wie vergleichst du die Zeit für die Schulwege?",
    "wege": [
      {
        "text": "Ich lege für jeden Weg Steine. Ein Stein zählt 5 Minuten, auch beim Warten.",
        "folge": "Für beide Wege liegen vier Steine da. Mit einer Farbe für alles sieht man den Unterschied zwischen Warten und Gehen noch nicht.",
        "weiter": "Markiere die Wartesteine mit einem Punkt.",
        "passt": true
      },
      {
        "text": "Ich zeichne die Zeiten für das Gehen und Fahren ein.",
        "folge": "Die Fahrt sieht sehr kurz aus. Die Kinder am Steg waren aber schon vor der Fahrt von zu Hause weg.",
        "weiter": "Überlege, wann die Kinder das Haus verlassen haben.",
        "passt": false
      },
      {
        "text": "Ich erzähle beide Wege vom Losgehen bis zur Ankunft in der Schule.",
        "folge": "Beide Wege dauern heute gleich lang. Beim Erzählen merken wir, wie verschieden sie sind.",
        "weiter": "Frag nach, wie die Wege an einem anderen Tag aussehen könnten.",
        "passt": true
      }
    ],
    "hilfe": "Wo sind die Kinder, bevor das Boot abfährt?",
    "wechsel": "Klatsche einmal für je 5 Minuten Gehen oder Fahren. Zeige mit einer offenen Hand je 5 Minuten Warten.",
    "auftrag": "Eine Gruppe geht 10 Minuten zum Markt. Die andere wartet 5 Minuten und fährt dann 10 Minuten. Wer braucht für den ganzen Weg mehr Zeit? Warum?",
    "beispiel": "Die zweite Gruppe braucht 15 Minuten. Das Warten verlängert ihren Weg um 5 Minuten.",
    "grenze": "Die Wege beschreiben je einen erfundenen Tag. Sie sind keine Aussage über alle Kinder in einer Region."
  },
  {
    "klasse": 3,
    "thema": "rollen",
    "titel": "Wer plant das Picknick?",
    "wissen": "In einer Familie zählt auch die Arbeit, an die jemand schon vorher denken muss.",
    "szene": "Im Spiel hat Papa bisher die Körbe gefüllt und Mama die Brote gemacht. Beide wollen Neues lernen. Für das nächste Picknick braucht es auch eine Einkaufsliste und einen passenden Platz.",
    "frage": "Wie könnten beide etwas Neues übernehmen?",
    "wege": [
      {
        "text": "Mama sucht den Platz, Papa schreibt die Liste. Danach machen sie gemeinsam die Brote und packen.",
        "folge": "Beide lernen eine neue Aufgabe kennen. Beim Packen müssen sie sich gut absprechen.",
        "weiter": "Frage beide, wer an die Getränke denken möchte.",
        "passt": true
      },
      {
        "text": "Die beiden planen zusammen. Danach füllt Mama die Körbe und Papa macht die Brote.",
        "folge": "Beide lernen beim Tauschen etwas Neues. Für die Planung müssen sie einen gemeinsamen Zeitpunkt finden.",
        "weiter": "Finde einen Moment, in dem beide Zeit zum Planen haben.",
        "passt": true
      },
      {
        "text": "Wir schreiben den bisherigen Ablauf auf. Beide machen wieder ihre gewohnte Arbeit.",
        "folge": "Der Ablauf ist vertraut. Was die beiden neu ausprobieren wollten, fehlt noch im Plan.",
        "weiter": "Frag beide, welche Aufgabe sie gern einmal kennenlernen würden.",
        "passt": false
      }
    ],
    "hilfe": "Welche Arbeit gibt es vor dem Packen? Was möchte jedes Elternteil lernen?",
    "wechsel": "Stell dir vor, du kommst mit einem vollen Korb an. Woran merkst du, ob jemand den Ausflug gut vorbereitet hat?",
    "auftrag": "Bei einem Fest schreibt bisher eine Frau die Einladungen und ein Mann plant die Spiele. Beide möchten etwas Neues lernen. Was schlägst du vor und was können sie einander zeigen?",
    "beispiel": "Sie könnten die Aufgaben tauschen. Die Frau zeigt dem Mann, was auf der Einladung stehen muss. Er zeigt ihr, wie er ein Spiel für eine grosse Gruppe plant.",
    "grenze": "Geübt wird eine veränderbare Aufgabenteilung. Wie viel Zeit die Arbeiten kosten und wie gerecht die Verteilung erlebt wird, bleibt offen."
  },
  {
    "klasse": 3,
    "thema": "welt",
    "titel": "Das Buch reist weiter",
    "wissen": "An einem Gegenstand können Menschen in mehreren Ländern zusammenarbeiten. Jeder Schritt kann den nächsten beeinflussen.",
    "szene": "Drei Klassen in weit entfernten Ländern erfinden ein einziges Faltbuch. Eine stellt Papier her, die zweite druckt Bilder darauf, die dritte bindet die Seiten. Das Papier kommt später. Morgen wollen alle etwas zeigen.",
    "frage": "Wie zeigt ihr morgen die Arbeit aller drei Klassen, ohne Seiten zu verschwenden?",
    "wege": [
      {
        "text": "Die dritte Klasse bindet heute leere Blätter fest ins Buch.",
        "folge": "Die Klasse könnte morgen einen Einband zeigen. Für die bedruckten Seiten müsste sie das Buch nochmals öffnen.",
        "weiter": "Könntet ihr den Einband zuerst ohne feste Seiten zeigen?",
        "passt": false
      },
      {
        "text": "Jede Klasse zeigt ein Muster ihres Schritts. Zusammen erklären wir die Reihenfolge.",
        "folge": "Die Gäste sehen, wie Papier, Druck und Einband zusammengehören. Das fertige Buch müssen sie sich noch vorstellen.",
        "weiter": "Vereinbart, wie alle drei Klassen erfahren, wann es weitergeht.",
        "passt": true
      },
      {
        "text": "Die zweite Klasse zeigt morgen alle Bilder auf ihrem Bildschirm.",
        "folge": "So kennen die Gäste den Inhalt. Was das Papier und der Einband zum Buch beitragen, erfahren sie kaum.",
        "weiter": "Frag die anderen Klassen, was sie zur Vorschau beisteuern können.",
        "passt": false
      }
    ],
    "hilfe": "Worauf wartet jede Klasse? Was könnte sie inzwischen zeigen?",
    "wechsel": "Du hältst das fertige Buch in der Hand. Gehe im Kopf vom Einband zurück zum ersten Blatt.",
    "auftrag": "In einem neuen Spiel liefern drei Orte Holz, Räder und bemalte Wagenkästen für einen Spielzug. Die Räder kommen später. Wie zeigt ihr trotzdem, wozu ihr alle drei Orte braucht?",
    "beispiel": "Wir zeigen das Holz, einen bemalten Wagenkasten und eine Zeichnung vom Rad. Wir erklären, dass wir den Wagen erst mit Rädern rollen lassen können.",
    "grenze": "Die fiktive Zusammenarbeit zeigt eine Abhängigkeit. Handelsbedingungen und Arbeitsverhältnisse bleiben offen."
  },
  {
    "klasse": 4,
    "thema": "rollen",
    "titel": "Vier Stimmen am Mikrofon",
    "wissen": "Bei einer Sendung zählt neben der Zahl der Stimmen auch, wer eine Idee ausführlich erklären kann.",
    "szene": "Im erfundenen Schulradio sprechen zwei Mädchen und zwei Buben über ihre Erfindungen. Die Mädchen haben je 10 Sekunden, die Buben je 30. Alle vier wünschen gleich viel Zeit. Die Sendung dauert 80 Sekunden.",
    "frage": "Welcher Schnitt passt zu diesem Wunsch und zur Sendezeit?",
    "wege": [
      {
        "text": "Jedes Kind bekommt 20 Sekunden für eine eigene Erklärung.",
        "folge": "Die vier Beiträge füllen 80 Sekunden. Zwei Kinder kürzen ihre Texte, die anderen können etwas ergänzen.",
        "weiter": "Frag alle vier, welche Idee in ihrem Beitrag unbedingt erhalten bleiben soll.",
        "passt": true
      },
      {
        "text": "Wir behalten die Zeiten und wechseln beim Sprechen immer ab.",
        "folge": "Man hört die Stimmen in anderer Reihenfolge. Für die Erklärungen bleibt die Zeit ungleich verteilt.",
        "weiter": "Lege für jede Stimme eine Zeitspur und vergleiche die Längen.",
        "passt": false
      },
      {
        "text": "Wir geben allen vier Kindern je 30 Sekunden für ihre Idee.",
        "folge": "Alle hätten gleich viel Zeit und könnten viel erzählen. Zusammen wären es 120 Sekunden.",
        "weiter": "Prüfe, wie viele Sekunden eure Sendung aufnehmen kann.",
        "passt": false
      }
    ],
    "hilfe": "Welche zwei Wünsche musst du beim Schneiden gleichzeitig beachten?",
    "wechsel": "Male für jedes Kind einen Streifen. Ein Kästchen steht für 10 Sekunden. Wie sieht der ganze Sendeplatz aus?",
    "auftrag": "In einer Bilderzeitung zeigen drei Mädchen und drei Buben ihre Modelle. Es gibt zwölf gleich grosse Bildfelder. Alle möchten gleich viel Platz und eine Erklärung. Wie teilst du die Felder auf?",
    "beispiel": "Jedes der sechs Kinder erhält zwei Felder. Eines zeigt das Modell, das andere eine beschriftete Skizze. So passen alle Erklärungen auf die Seite.",
    "grenze": "Gleich lange Beiträge erfüllen hier den Wunsch der Kinder. Die bisherige Sendezeit erklärt weder den Grund des Unterschieds noch die Qualität der Beiträge."
  },
  {
    "klasse": 4,
    "thema": "welt",
    "titel": "Zwei Uhren, ein Treffen",
    "wissen": "Bei einem Treffen über weite Entfernungen kann eine ungenaue Nachricht wie ein gebrochenes Versprechen wirken.",
    "szene": "Zwei Klassen aus fernen Ländern wollen zusammen zeichnen. Die Einladung nennt 14 Uhr. Wenn es in Talstadt 14 Uhr ist, zeigt die Uhr in Windstadt schon 15 Uhr. Beide warteten um 14 Uhr ihrer Ortszeit vergeblich.",
    "frage": "Wie könnt ihr das Missverständnis klären und euch neu verabreden?",
    "wege": [
      {
        "text": "Wir schicken nochmals dieselbe Einladung und bitten alle, zehn Minuten früher da zu sein.",
        "folge": "Beide Klassen geben sich Mühe. Ihre Uhren zeigen aber weiterhin verschiedene Zeiten an.",
        "weiter": "Schreibe auf, was beide Uhren beim gleichen Treffen zeigen würden.",
        "passt": false
      },
      {
        "text": "Wir zeichnen die beiden Uhren für denselben Moment und fragen beide Klassen, ob es dann passt.",
        "folge": "Beide Seiten können den Vorschlag prüfen, ohne jemandem die Schuld zu geben. Für einen Termin braucht ihr noch zwei Zusagen.",
        "weiter": "Tragt nach der Zusage beide Ortszeiten in dieselbe Einladung ein.",
        "passt": true
      },
      {
        "text": "Beide Klassen schicken ihre möglichen Zeiten. Wir rechnen sie um und suchen gemeinsam einen passenden Moment.",
        "folge": "So können beide ihren Tagesablauf erklären. Das dauert etwas länger und vielleicht braucht ihr einen zweiten Vorschlag.",
        "weiter": "Lasst beide Klassen die Zeiten auf ihrer eigenen Uhr bestätigen.",
        "passt": true
      }
    ],
    "hilfe": "Was könnte jede Klasse mit «14 Uhr» gemeint haben?",
    "wechsel": "Du sitzt in Windstadt. Was zeigt deine Uhr, als die andere Klasse in Talstadt auf die 14 schaut?",
    "auftrag": "Bei einem neuen Treffen zeigt die Uhr in einem Ort 9 Uhr und im anderen 11 Uhr. Beide haben dann Zeit. Schreibe eine friedliche Einladung, die keine Klasse raten lässt.",
    "beispiel": "Wir würden gern mit euch zeichnen. Bei uns ist es dann 9 Uhr, bei euch 11 Uhr. Könnt ihr uns bitte bestätigen, dass dieser Moment für euch passt?",
    "grenze": "Die Zeitverschiebung gehört zum Planspiel. Die Geschichte übt Verständigung zwischen Gruppen und behandelt keine realen politischen Konflikte."
  },
  {
    "klasse": 5,
    "thema": "rollen",
    "titel": "Wer steckt im Raumanzug?",
    "wissen": "Beim Erzählen über Berufe können Bilder und Formulierungen die Vorstellung davon prägen, wer eine Aufgabe übernehmen kann.",
    "szene": "Im Weltraumspiel haben eine Ingenieurin und ein Ingenieur einen Greifarm gebaut. Beide haben gerechnet und getestet. Auf dem einzigen Foto tragen sie geschlossene Helme.",
    "frage": "Wie kann die Ausstellung die Arbeit beider Personen sichtbar machen?",
    "wege": [
      {
        "text": "Wir schreiben zwei kurze Berichte aus der Sicht der beiden. Beide erzählen vom Rechnen und vom Testen.",
        "folge": "Gäste erfahren, dass die Ingenieurin und der Ingenieur beide Tätigkeiten kennen. Die zwei Texte brauchen etwas Lesezeit.",
        "weiter": "Gebt jedem Bericht ein anderes Beispiel, damit er etwas Neues zeigt.",
        "passt": true
      },
      {
        "text": "Wir vergrössern den Greifarm auf dem Foto und beschriften seine einzelnen Bauteile.",
        "folge": "Die Technik ist anschaulich erklärt. Wer den Greifarm berechnet und getestet hat, ist für die Gäste weiter unklar.",
        "weiter": "Überlegt, was ihr über die Arbeit der beiden ergänzen könntet.",
        "passt": false
      },
      {
        "text": "Wir zeigen eine Skizze und ein Testbild. Bei jedem Bild nennen wir die Ingenieurin und den Ingenieur als Team.",
        "folge": "Die Gäste sehen bei beiden Schritten die gemeinsame Arbeit. Wie die beiden auf ihre Ideen kamen, bleibt offen.",
        "weiter": "Überlegt euch eine Frage, die Gäste beiden Fachleuten stellen könnten.",
        "passt": true
      }
    ],
    "hilfe": "Was lässt sich aus einem Bild mit zwei Helmen tatsächlich erfahren?",
    "wechsel": "Ein jüngeres Kind betrachtet den Stand. Was könnte es danach darüber erzählen, wer in diesem Beruf rechnet und wer testet?",
    "auftrag": "Eine Regisseurin und ein Regisseur haben ein Stück gemeinsam geschrieben und die Proben zusammen geleitet. Im Programm ist Platz für einen Satz und ein Symbol. Wie stellst du beide vor?",
    "beispiel": "Ich zeichne zwei Stifte über einer Bühne. Dazu schreibe ich, dass die Regisseurin und der Regisseur gemeinsam das Stück verfasst und die Proben geleitet haben.",
    "grenze": "Die Aufgabe behandelt die Darstellung von Berufen. Wie das Publikum die Ausstellung deutet, wurde nicht beobachtet."
  },
  {
    "klasse": 5,
    "thema": "welt",
    "titel": "Ein Drachen für zwölf Münzen",
    "wissen": "Bei einem Handel über Ländergrenzen verteilt sich ein Preis auf verschiedene Arbeiten. Entscheidend ist auch, wie viel an jedem Ort ankommt.",
    "szene": "Im Planspiel bauen Werkstätten in drei Ländern einen Flugdrachen. Für Stoff, Rahmen und Versand brauchen sie mindestens 5, 4 und 2 Spielmünzen. Für einen Drachen stehen 12 Münzen bereit. Ein Rest darf für eine Reparatur bleiben.",
    "frage": "Welcher Vorschlag passt zum Budget und zum Bedarf aller drei Werkstätten?",
    "wege": [
      {
        "text": "Wir teilen die 12 Münzen gleich auf. Jede Werkstatt bekommt 4.",
        "folge": "Jede bekommt gleich viel. Für den Stoff fehlt aber eine Münze, während der Versand mehr als seinen Mindestbetrag erhält.",
        "weiter": "Vergleiche die vier Münzen an jedem Ort mit dem dort genannten Bedarf.",
        "passt": false
      },
      {
        "text": "Wir geben 5 für Stoff, 4 für den Rahmen, 2 für den Versand und legen 2 für Reparaturen zurück.",
        "folge": "Die drei Werkstätten hätten genug. Mit der Reserve braucht der Plan aber 13 Münzen.",
        "weiter": "Prüfe, wie gross die Reserve innerhalb des Budgets sein kann.",
        "passt": false
      },
      {
        "text": "Wir geben 5 für Stoff, 4 für den Rahmen, 2 für den Versand und legen 1 für eine Reparatur zurück.",
        "folge": "Alle drei Mindestbeträge sind gedeckt. Die Werkstätten können noch verschiedene Ideen für die letzte Münze haben.",
        "weiter": "Fragt an jedem Ort, ob eine Reserve sinnvoll ist oder ob es einen anderen Vorschlag gibt.",
        "passt": true
      }
    ],
    "hilfe": "Prüfe den Bedarf jedes Ortes und dann die gesamte Zahl der Münzen.",
    "wechsel": "Du organisierst den Versand. Was bedeutet eine gleiche Verteilung für dich und für den Ort, der den Stoff herstellt?",
    "auftrag": "Im nächsten Handel gibt es 15 Spielmünzen. Eine Werkstatt braucht 7 für das Papier, eine andere 5 für den Druck. Der Transport kostet 2. Wie würdest du die Münzen verteilen und was würdest du vor dem Entscheid erfragen?",
    "beispiel": "Ich reserviere 7, 5 und 2 Münzen für die drei Arbeiten. Eine bleibt. Ich frage alle Beteiligten, wo unerwartete Kosten entstehen könnten, bevor wir die letzte Münze vergeben.",
    "grenze": "Die Beträge sind erfunden. Ein gedeckter Mindestbetrag belegt weder faire Löhne noch eine gerechte Verteilung in einer echten Lieferkette."
  },
  {
    "klasse": 6,
    "thema": "rollen",
    "titel": "Was bewirkt ein Wort?",
    "wissen": "Eine Einladung kann beeinflussen, wer sich angesprochen fühlt. Wenn sich mehrere Dinge zugleich ändern, ist die Ursache eines Unterschieds schwer zu erkennen.",
    "szene": "Im Planspiel hiess ein Kurs am Dienstag «Erfinder gesucht». Am Samstag hiess er «Erfinderinnen und Erfinder gesucht». Für Dienstag meldeten sich vier Mädchen an, für Samstag acht. Beide Kurse waren offen für alle.",
    "frage": "Wie lässt sich genauer prüfen, welche Rolle die Überschrift gespielt hat?",
    "wege": [
      {
        "text": "Wir vergleichen nur die Zahl der Anmeldungen. Die Verdoppelung genügt uns als Erklärung.",
        "folge": "Der Unterschied ist richtig berechnet. Ob die Mädchen am Samstag eher Zeit hatten, bleibt offen.",
        "weiter": "Liste auf, was ausser dem Titel noch anders war.",
        "passt": false
      },
      {
        "text": "Wir zeigen in einer freiwilligen Probe beide Titel für denselben Termin und fragen, wer sich angesprochen fühlt.",
        "folge": "Die Uhrzeit und der Tag sind nun gleich. Die Antworten geben Hinweise auf die Wirkung der Worte. Echte Anmeldungen können anders ausfallen.",
        "weiter": "Wechselt die Reihenfolge der beiden Titel und lasst auch die Antwort «kein Unterschied» zu.",
        "passt": true
      },
      {
        "text": "Wir testen den zweiten Titel nochmals am Samstag und ergänzen ein neues Foto vom Kurs.",
        "folge": "Das Team erfährt etwas über die Einladung mit Foto. Die Wirkung von Titel, Tag und Bild lässt sich weiterhin schwer trennen.",
        "weiter": "Überlege, was bei beiden Entwürfen gleich bleiben sollte.",
        "passt": false
      }
    ],
    "hilfe": "Welche Unterschiede könnten die Anmeldungen ausser der Wortwahl erklären?",
    "wechsel": "Stell dir eine Person vor, die dienstags im Chor singt. Wie würde sie die Zahlen deuten?",
    "auftrag": "Ein Theater wirbt einmal mit «Schauspieler gesucht» und einmal mit «Alle können mitspielen». Nur die zweite Anzeige nennt eine kostenlose Probe. Wie könntest du die Wirkung der Überschrift untersuchen?",
    "beispiel": "Ich entwerfe zwei Anzeigen für dieselbe kostenlose Probe mit gleichem Bild und Text. Nur die Überschrift wechselt. Ich lasse beide beschreiben und frage, wer sich eingeladen fühlt. Das zeigt Eindrücke, keine sichere Zahl künftiger Anmeldungen.",
    "grenze": "Die Zahlen gehören zu einer erfundenen Geschichte. Sie belegen weder eine allgemeine Wirkung von Sprache noch Interessen aufgrund des Geschlechts."
  },
  {
    "klasse": 6,
    "thema": "welt",
    "titel": "Zwei Ufer, ein Kanal",
    "wissen": "Wenn zwei Länder etwas gemeinsam nutzen, kann eine Entscheidung an einem Ort den Spielraum am anderen verändern. Eine überprüfbare Abmachung hilft bei neuen Bedingungen.",
    "szene": "Im Planspiel nutzen zwei Länder einen Kanal für ihre schwimmenden Gärten. Pro Woche gibt es 12 Fahrten. Jedes Land wünscht sich 8 und braucht mindestens 5. Nach zwei Wochen beraten die Länder neu.",
    "frage": "Welcher Vorschlag könnte die beiden Seiten durch diese zwei Wochen bringen?",
    "wege": [
      {
        "text": "Jedes Land erhält jede Woche 6 Fahrten. Danach vergleichen beide, welche Arbeiten liegen geblieben sind.",
        "folge": "Beide haben jede Woche gleich viele Fahrten und erreichen ihr Minimum. Eine besonders arbeitsreiche Woche lässt sich so schwer ausgleichen.",
        "weiter": "Legt fest, ob ihr einzelne Fahrten tauschen dürft und welche Grenze dabei gilt.",
        "passt": true
      },
      {
        "text": "In der ersten Woche teilen wir 7 und 5 Fahrten zu, in der zweiten umgekehrt. Danach werten beide Seiten den Versuch aus.",
        "folge": "Über zwei Wochen hat jede Seite 12 Fahrten. In der Woche mit nur 5 bleibt wenig Spielraum.",
        "weiter": "Klärt gemeinsam, welche Seite die zusätzliche Fahrt zuerst am besten nutzen kann.",
        "passt": true
      },
      {
        "text": "In der ersten Woche erhält ein Land alle gewünschten 8 Fahrten, das andere 4. In der zweiten Woche tauschen wir.",
        "folge": "Über beide Wochen stimmt die Summe für beide Seiten. Jede Seite hätte aber eine Woche mit weniger als den nötigen 5 Fahrten.",
        "weiter": "Prüfe jede Woche getrennt aus Sicht des Landes mit weniger Fahrten.",
        "passt": false
      }
    ],
    "hilfe": "Was muss in jeder einzelnen Woche gelten? Was lässt sich erst nach zwei Wochen beurteilen?",
    "wechsel": "Zeichne für jede Woche zwölf Kreise. Markiere die Fahrten der beiden Ufer verschieden und prüfe beide Seiten.",
    "auftrag": "Zwei erfundene Nachbarländer teilen eine Sternwarte. Es gibt pro Monat 10 Nächte. Jedes Team braucht mindestens 4. Eines hat im ersten Monat besonders viel vor. Schlage einen Plan für zwei Monate vor und erkläre, wann ihr ihn ändern würdet.",
    "beispiel": "Im ersten Monat erhält das erste Team 6 Nächte und das zweite 4. Im nächsten Monat tauschen sie. Nach dem ersten Monat prüfen beide, wie viele Nächte wegen Wolken ausfielen, und beraten über eine Anpassung.",
    "grenze": "Die Geschichte vereinfacht eine grenzüberschreitende Verhandlung. Ob eine Vereinbarung akzeptiert und eingehalten wird, bleibt offen."
  }
]
"""#
}
