import Foundation

public enum Auftragswort: String, Codable, CaseIterable, Sendable {
    case nennen, beschreiben, erklären, begründen, vergleichen, ordnen, zeichnen
    case berechnen, schätzen, prüfen, markieren, übersetzen, untersuchen, zusammenfassen

    public var plan: Leseplan { Self.karten[self]! }

    public var überarbeiten: String {
        switch self {
        case .nennen: "Zähle deine Beispiele. Passen alle zur gesuchten Gruppe?"
        case .beschreiben: "Welches neue Detail hilft jemandem, sich das Bild vorzustellen?"
        case .erklären: "Zeige zuerst die Ursache und dann die Folge. Was verbindet die beiden?"
        case .begründen: "Welche Stelle nennt deine Meinung? Welche erklärt, warum du sie hast?"
        case .vergleichen: "Markiere bei beiden Dingen dieselbe Eigenschaft. Worin unterscheiden sie sich?"
        case .ordnen: "Nenne deine Regel. Passt sie auch beim letzten Paar?"
        case .zeichnen: "Zeige in der Skizze auf jedes wichtige Wort deiner neuen Fassung. Was fehlt?"
        case .berechnen: "Was bedeutet jede Zahl? Prüfe, ob du mit dem Ergebnis die Frage beantwortest."
        case .schätzen: "Nenne eine Zahl, mit der du vergleichst. Ist dein Wert eher grösser oder kleiner?"
        case .prüfen: "Zeige, woher du es weisst. Was würde gegen deine Antwort sprechen?"
        case .markieren: "Lies die Stelle vor und nach deiner Markierung. Wo beginnt die gesuchte Aussage?"
        case .übersetzen: "Wer tut was? Prüfe die Zeit, die Anzahl und Wörter wie «nicht» in beiden Sprachen."
        case .untersuchen: "Trenne deine Beobachtung von deiner Vermutung. Was hast du verändert?"
        case .zusammenfassen: "Welcher Satz sagt das Wichtigste? Welche Einzelheit kannst du streichen?"
        }
    }

    /// Kandidaten für die freiwillige Auswahl. Bei Alternativen oder
    /// Verneinung entscheidet das Kind selbst, ohne vorgewähltes Ziel.
    public static func ideen(_ text: String) -> [Auftragswort] {
        guard text.utf8.count <= 640, text.count <= 160, Lernsuche.schreibschutz([text]) == nil else { return [] }
        var ende: Character?
        let paare: [Character: Character] = ["«":"»", "„":"“", "\"":"\"", "“":"”", "‹":"›"]
        var frei = ""
        for c in text.lowercased() {
            if let endeAktuell = ende {
                if c == endeAktuell { ende = nil }
            } else if let zu = paare[c] {
                ende = zu
                frei.append(" ")
            } else if c == "," || c.isNumber {
                // «Zähle auf, welche …» und «Zähle auf 10» unterscheiden.
                // Ein fehlendes Leerzeichen darf «nicht» nicht verdecken.
                frei += " \(c) "
            } else { frei.append(c) }
        }
        let sätze = frei.split { ".!?;:\n".contains($0) }.map { satz in
            satz.split { !$0.isLetter && !$0.isNumber && $0 != "," }.map(String.init)
        }
        let teile = sätze.flatMap { $0 }
        let nein = ["nicht", "oder", "statt", "anstatt", "ohne", "nie", "niemals", "weder", "entweder",
                    "keinesfalls", "keineswegs", "kein", "keine", "keinen", "keiner", "keinem", "keines"]
        guard ende == nil, Set(teile).isDisjoint(with: nein) else { return [] }
        var liste = [Auftragswort]()
        // «Zähle die Punkte und schreibe die Zahl auf» hat zwei Verben.
        // Das «auf» gehört hier zum zweiten. Ein Komma allein kann
        // dagegen auch innerhalb einer Aufzählung stehen.
        let folge: Set<String> = [",", "und", "dann", "danach", "anschliessend", "bitte"]
        let anderesVerb: Set<String> = [
            "schreib", "schreibe", "schreibt", "schlag", "schlage", "schlagt", "steh", "stehe", "steht",
            "räume", "räumt", "häng", "hänge", "hängt", "stell", "stelle", "stellt", "arbeite", "arbeitet",
            "spiel", "spiele", "spielt", "leg", "lege", "legt", "setz", "setze", "setzt",
            "teil", "teile", "teilt", "pass", "passe", "passt", "zeichne", "zeichnet"
        ]
        for satz in sätze {
            for (index, teil) in satz.enumerated() {
                guard teil.first?.isLetter == true else { continue }
                func passt(_ form: String) -> Bool {
                    if teil == form { return true }
                    let paar = form.split(separator: "-")
                    guard paar.count == 2 && paar[0] == teil else { return false }
                    for i in satz.indices.dropFirst(index + 1) {
                        if folge.contains(satz[i - 1]), anderesVerb.contains(satz[i]) { return false }
                        if satz[i] == paar[1], i == satz.count - 1 || folge.contains(satz[i + 1]) { return true }
                    }
                    return false
                }
                for wort in allCases where !liste.contains(wort) {
                    if teil == wort.rawValue || wort.plan.formen.contains(where: passt) { liste.append(wort) }
                }
            }
        }
        return liste
    }

    private static let karten: [Auftragswort: Leseplan] = {
        var pläne = [Auftragswort: Leseplan]()
        for (i, zeile) in material.split(separator: "\n").enumerated() {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            precondition(f.count == 13 && !f.contains(""))
            let wort = Auftragswort(rawValue: f[0])!
            func probe(_ n: Int, _ mischen: Bool) -> Wortfrage {
                let auswahl = mischen ? [f[n+2], f[n+1]] : [f[n+1], f[n+2]]
                return Wortfrage(auftrag: f[n], auswahl: auswahl, grund: f[n+3], richtig: mischen ? 1 : 0)
            }
            pläne[wort] = Leseplan(formen: f[1].split(separator: " ").map(String.init),
                ziel: f[2], schritte: f[3].components(separatedBy: " → "),
                übung: probe(4, (i % 4 == 0 || i % 4 == 3)), transfer: probe(8, (i / 2) % 2 == 0),
                kontrolle: f[12])
        }
        precondition(pläne.count == allCases.count)
        return pläne
    }()

    private static let material = """
    nennen|nenne nenn nennt aufzählen aufzaehlen zähl-auf zähle-auf zählt-auf zaehl-auf zaehle-auf zaehlt-auf|Sag kurz, welche Dinge gesucht sind.|Wie viele? → Welche Art? → Liste|Nenne zwei Dinge aus Papier.|Heft und Zeitung.|Papier kann leicht reissen.|Bei «nennen» genügt die Liste. Hier waren zwei Dinge gefragt.|Nenne zwei gerade Zahlen.|Vier und acht.|Acht ist grösser als drei.|Vier und acht lassen sich ohne Rest halbieren. Im Vergleich mit acht kommt die ungerade Zahl drei vor.|Zähle die verlangten Beispiele. Passt jedes zur Frage?
    beschreiben|beschreibe beschreib beschreibt|Sag so genau, was du wahrnimmst, dass es sich jemand vorstellen kann.|Wo? → Wie sieht es aus? → Was fällt auf?|Beschreibe eine Fahne mit einem gelben Kreis in der Mitte auf blauem Grund.|In der Mitte des blauen Tuchs ist ein gelber Kreis.|Ich würde eine andere Farbe wählen.|Die Beschreibung des Tuchs nennt Ort, Form und Farben. Eine Vorliebe allein verrät das Aussehen nicht.|Beschreibe eine Tonfolge mit drei gleich lauten, immer höheren Tönen.|Drei Töne werden höher. Die Lautstärke bleibt gleich.|Das ist mein Lieblingsstück.|Anzahl, Höhe und Lautstärke helfen beim Nachspielen.|Welche Einzelheit könnte jemand allein nach deinen Worten wiedererkennen?
    erklären|erkläre erklär erklärt erklaere erklaer|Zeige, wie etwas passiert oder warum es so ist.|Anfang → Was ändert sich? → Deshalb …|Erkläre, warum der Turm mit einem zusätzlichen Stein höher wird.|Der neue Stein liegt oben. Seine Höhe kommt dazu.|Der Turm ist jetzt höher.|Die zusätzliche Höhe ist die Ursache. Das Ergebnis allein beschreibt nur den Schluss.|Erkläre, warum ein Würfel im Licht eine Schattenseite hat.|Das Licht kommt von einer Seite. Der Würfel hält es von der Rückseite ab.|Die Rückseite ist dunkel.|Der Weg des Lichts erklärt die Beobachtung. «Dunkel» sagt nur, was zu sehen ist.|Was verbindet den Anfang mit dem Ergebnis?
    begründen|begründe begründ begründet begruende begruend|Nenne deine Antwort und einen Grund, der dazu passt.|Meine Wahl → weil … → passendes Beispiel|Ein Gefäss fasst einen Liter, das andere drei Liter. Welches wählst du für zwei Liter Wasser? Begründe.|Das mit drei Litern, weil zwei Liter darin Platz haben.|Ich wähle das mit drei Litern.|Die Wahl steht in beiden Antworten. Nur eine nennt einen Grund zur Grösse.|Begründe, warum eine Gruppe von neun Kindern nicht nur Zweiergruppen bilden kann.|Nach vier Paaren bleibt ein Kind übrig.|Neun Kinder stehen in einer Reihe.|Vier Paare brauchen acht Kinder. Der Rest begründet, warum es nicht aufgeht.|Würde dein Grund auch zur gegenteiligen Antwort passen? Dann prüfe ihn noch einmal.
    vergleichen|vergleiche vergleich vergleicht|Schau bei beiden auf dasselbe Merkmal. Nenne, was gleich oder anders ist.|Erstes Ding → gemeinsames Merkmal → zweites Ding|Vergleiche die Länge eines roten und eines blauen Bandes. Beide sind 8 cm lang.|Beide Bänder sind gleich lang.|Rot und Blau sind verschieden.|Die Farbe ist verschieden. Zum Auftrag passt hier die Länge.|Vergleiche die Dauer von 60 Minuten und einer Stunde.|Beide dauern gleich lang.|Eine Stunde hat weniger Buchstaben.|60 Minuten sind eine Stunde. Die Schreibweise ändert die Dauer nicht.|Nenne zuerst das Merkmal. Findest du dazu auf beiden Seiten eine Angabe?
    ordnen|ordne ordnet sortiere sortier sortiert|Finde die Regel für die Reihenfolge oder die Gruppen.|Regel → anordnen → Nachbarn prüfen|Ordne 7, 2 und 5 von klein nach gross.|2, 5, 7|7, 5, 2|Bei der kleinsten Zahl beginnen. Dann muss jede weitere Zahl grösser sein.|Ordne Mittag, Morgen, Abend vom frühesten zum spätesten Zeitpunkt eines Tages.|Morgen, Mittag, Abend|Abend, Mittag, Morgen|Am Morgen beginnt diese Folge. Der Abend kommt erst nach dem Mittag.|Prüfe jede Nachbarschaft. Hast du einen Eintrag vergessen oder doppelt verwendet?
    zeichnen|zeichne zeichnet skizziere skizzier skizziert|Zeig die wichtigen Dinge mit Linien, Punkten oder Formen.|Was gehört dazu? → Wo liegt es? → Beschriften|Skizziere die Lage der Bank links neben dem Baum. Was braucht dein Bild?|Ein Zeichen für die Bank links und eines für den Baum rechts.|Die Wörter Bank und Baum untereinander.|Die Lage ist Teil des Auftrags. Die Namen allein zeigen sie nicht.|Zeichne zwei Gruppen mit je drei Punkten. Welcher Plan passt?|Zwei Kreise, in jedem drei Punkte.|Sechs Punkte ohne erkennbare Gruppen.|Die Anzahl stimmt bei beiden. In den Kreisen sieht man zusätzlich die zwei Gruppen.|Kann man im Bild die Beziehung erkennen? Zeige sie oder beschreibe sie laut.
    berechnen|berechne berechnet rechne rechnet rechnen addiere addiert addieren subtrahiere subtrahiert subtrahieren multipliziere multipliziert multiplizieren dividiere dividiert dividieren|Rechne genau. «Addiere» heisst plus. «Subtrahiere» heisst minus. «Multipliziere» heisst mal. «Dividiere» heisst geteilt durch.|Welche Zahlen brauchst du? → Rechne mit dem passenden Zeichen. → Was bedeutet das Ergebnis? Passt die Einheit?|Berechne den Preis von drei Heften zu je 2 Franken.|3 × 2 Franken = 6 Franken.|Etwa eine Handvoll Franken.|Gefragt ist der genaue Preis. Für jedes Heft kommen zwei Franken dazu.|Berechne die Hälfte von 18 Metern.|9 Meter.|Ungefähr 10 Meter.|Zwei Strecken von neun Metern ergeben genau 18 Meter.|Zeig, wie du die Rechnung rückwärts prüfen kannst.
    schätzen|schätze schätzt schaetze überschlage überschlagt|Suche einen passenden ungefähren Wert. Sag, woran du dich orientierst.|Vergleichswert → ungefähr … → passt die Grösse?|Schätze, ob 19 + 22 näher bei 40 oder bei 80 liegt.|Beide Zahlen sind nahe bei 20. Zusammen etwa 40.|Zwei Zahlen, also etwa 80.|Zweimal ungefähr 20 ergibt ungefähr 40. Nur die Anzahl der Zahlen reicht nicht.|Schätze den Preis von fünf Brötchen zu je 95 Rappen.|Knapp fünf Franken, weil jedes fast einen Franken kostet.|Knapp einen Franken, weil 95 Rappen fast ein Franken sind.|Fünfmal fast ein Franken ist fast fünf Franken. «Knapp einen Franken» schätzt nur ein Brötchen.|Welche einfache Zahl liegt nahe genug? Ist dein Ergebnis nur ungefähr oder genau gefragt?
    prüfen|prüfe prüft überprüfe überprüft ueberpruefe kontrolliere kontrolliert|Teste eine Aussage an einer Regel, einem Gegenbeispiel oder einer zweiten Rechnung.|Aussage → Probe → passt oder passt nicht?|Prüfe die Aussage «Alle geraden Zahlen enden auf 2».|Vier ist gerade und endet auf 4. Das widerlegt die Aussage.|Zwölf endet auf 2. Also stimmt es immer.|Eine Ausnahme reicht, um «alle» zu widerlegen. Ein passendes Beispiel beweist «alle» nicht.|Prüfe, ob 24 : 6 = 4 stimmt.|4 × 6 = 24, die Probe passt.|4 + 6 = 10, also stimmt es nicht.|Die Malrechnung macht die Division rückgängig. Plus prüft hier etwas anderes.|Was würde gegen deine Antwort sprechen? Prüfe genau diesen Fall.
    markieren|markiere markier markiert unterstreiche unterstreicht|Zeig genau die gesuchten Stellen.|Suchregel → Fundstellen → Ausnahmen prüfen|Markiere in «Der rote Ball rollt» das Wort für die Farbe.|rote|Ball|«Rote» beschreibt die Farbe. «Ball» nennt den Gegenstand.|Unterstreiche in «Mila singt leise» das Wort für die Tätigkeit.|singt|leise|«Singt» sagt, was geschieht. «Leise» sagt, wie es geschieht.|Zeige auf jede markierte Stelle und nenne die Regel dazu.
    übersetzen|übersetze übersetzt uebersetze uebersetzt|Gib dieselbe Bedeutung in der anderen Sprache wieder.|Wer? → Was passiert? → gleiche Bedeutung?|Übersetze «The bag is red» ins Deutsche.|Die Tasche ist rot.|Die Tasche ist blau.|«Red» bedeutet rot. Mit «blau» wechselt die Farbe.|Übersetze «Le vélo est bleu» ins Deutsche.|Das Velo ist blau.|Das Velo ist rot.|«Bleu» bedeutet blau. Der Gegenstand und die Farbe müssen erhalten bleiben.|Prüfe kleine Wörter wie «nicht» besonders. Würde sich ohne sie die Bedeutung ändern?
    untersuchen|untersuche untersucht beobachte beobachtet erforsche erforscht|Plane, was du vergleichen willst und woran du etwas erkennst.|Frage → fairer Vergleich → Beobachtung|Untersuche, wie weit ein Spielauto nach der Rampe rollt. Wechsle nur den Boden nach der Rampe von Karton zu Stoff. Was hältst du gleich?|Dasselbe Auto und dieselbe Starthöhe.|Einmal eine andere Rampe und ein anderes Auto.|Lass das Auto jeweils ohne Schubs von derselben Stelle los. Mit einem anderen Auto wüsstest du nicht, ob der Boden den Unterschied macht.|Untersuche einen flachen Papierstreifen auf dem Tisch. Falte ihn in der Mitte zu einem Dach. Was misst du, um den senkrechten Abstand vom Tisch zum höchsten Punkt zu vergleichen?|Die Höhe vor und nach dem Falten bei gleicher Papierart.|Nur die Farbe nach dem Falten.|Miss vom Tisch senkrecht nach oben. Zuerst liegt das Papier flach. Nach dem Falten ist der Dachfirst der höchste Punkt.|Welche eine Sache veränderst du? Was muss gleich bleiben und was hältst du fest?
    zusammenfassen|fass-zusammen fasse-zusammen fasst-zusammen zusammenfassen|Sag die wichtigste Aussage kurz in eigenen Worten.|Wer oder was? → wichtigstes Ereignis → Schluss|«Der Bus kam zu spät. Deshalb verpasste das Team den Zug.» Fasse kurz zusammen.|Wegen der Busverspätung erreichte das Team den Zug nicht.|Ein Team fuhr mit dem Bus.|Ursache und Folge bleiben mit «wegen der Busverspätung» erhalten.|«Es regnete. Das Fest fand in der Turnhalle statt. An der Tür hing ein grünes Schild.» Was ist der Kern?|Das Fest war bei Regen in der Halle.|Das Schild war grün.|Das Schild ist ein Detail. Der Ort des Festes ist für die Zusammenfassung wichtiger.|Könnte jemand ohne die Einzelheiten das Wichtigste verstehen?
    """
}

public struct Leseplan: Sendable {
    fileprivate let formen: [String]
    public let ziel: String
    public let schritte: [String]
    public let übung: Wortfrage
    public let transfer: Wortfrage
    public let kontrolle: String
}

public struct Wortfrage: Sendable {
    public let auftrag: String
    public let auswahl: [String]
    fileprivate let grund: String
    fileprivate let richtig: Int
}

/// Nur die Entscheidung an diesem Beispiel wird geprüft. Der freie
/// Lösungsweg erhält hieraus weder einen Punkt noch einen Lernstand.
public struct Auftragsprobe: Sendable {
    public let wort: Auftragswort
    public private(set) var neu = false
    public private(set) var auswahl: Int?
    public private(set) var bestätigt = false
    public private(set) var mitHilfe = false
    public init(_ wort: Auftragswort) { self.wort = wort }
    public var frage: Wortfrage { neu ? wort.plan.transfer : wort.plan.übung }
    public var passt: Bool { bestätigt && auswahl == frage.richtig }
    public var grund: String? { bestätigt ? frage.grund : nil }

    public mutating func wählen(_ i: Int) {
        guard !passt, frage.auswahl.indices.contains(i), auswahl != i else { return }
        auswahl = i
        bestätigt = false
    }
    public mutating func prüfen() {
        guard auswahl != nil else { return }
        bestätigt = true
        if !passt { mitHilfe = true }
    }
    public mutating func weiter() {
        guard passt, !neu else { return }
        neu = true
        auswahl = nil
        bestätigt = false
        mitHilfe = false
    }
}
