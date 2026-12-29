import Foundation

/// Zwei Geschwindigkeiten derselben Vorlage. Keine abweichende Vergleichsspur.
extension Klangraster {
    public var klangSchnell: Data { klang(gleich) }
}

/// Eine eigene Aufgabe aus dem Katalog. Kein Umdeuten der Stationsantwort
/// als Ergebnis der Zusatzaufgabe. Jeder Weg nutzt sein eigenes Journal.
public struct Stationsplus: Identifiable, Sendable, Equatable {
    public enum Weg: Equatable, Sendable {
        case fallprobe, paar, wort(Sprachjournal.Richtung), satz, spur(String), kurz(String)
    }
    public let von: Stationsjournal.Kennung
    public let weg: Weg
    public let titel, hinweis: String
    public let begonnen: Bool

    public var kennung: String {
        switch weg {
        case .fallprobe: "fallprobe"
        case .paar: "paar"
        case .wort(let r): "wort-" + r.rawValue
        case .satz: "satz"
        case .spur(let id): "spur-" + id
        case .kurz(let id): "kurz-" + id
        }
    }

    public var id: String { "\(von.kanton.rawValue)-\(von.code)-\(von.nummer)-" + kennung }
    public var taste: String { (begonnen ? "Fortsetzen · " : "") + titel }
}

extension Tagesweg {
    private static let nachStation: [Reisekanton: [String: [Tagesweg]]] =
        Dictionary(uniqueKeysWithValues: Reisekanton.allCases.map { ort in
            let wege = (1...6).flatMap { angebot(ort, klasse: $0) }
            return (ort, Dictionary(grouping: wege, by: { $0.station.code }))
        })

    static func zurStation(_ code: String, ort: Reisekanton) -> [Tagesweg] {
        nachStation[ort]?[code] ?? []
    }
}

extension Lernreise {
    /// Offene Arbeiten stehen vorn. Bei einer unsicheren Antwort folgt
    /// die geführte Aufgabe zuerst, sonst die Frage ohne Auswahl.
    public func zusatzwege(_ nr: Stationsjournal.Kennung) -> [Stationsplus] {
        guard runde == nil, legeweg == nil, kanton == nr.kanton, stationen.istAktuell(nr),
              let b = stationen.letzter(kanton, nr.code), b.arbeitsblatt == nil,
              b.blatt.station.klasse == stufe else { return [] }
        let s = b.blatt.station
        let angabe = (b.erneuterWeg?.vergleich ?? b.zweite).angabe
        let führen = !b.passt || b.hilfeGenutzt || b.praxisErneut || b.eigenerWeg?.form == .offen ||
            (b.eigenerWeg?.hilfen ?? 0) > 0 || (angabe != nil && angabe != .passt)
        return übungen(s, von: nr, führen: führen)
    }

    func übungen(_ s: Lernstation, von nr: Stationsjournal.Kennung, führen: Bool) -> [Stationsplus] {
        guard nr.code == s.code, nr.kanton == kanton, s.klasse == stufe, s.passt(in: kanton),
              fächer.contains(s.fach), Lernstation.finden(nr.code) == s else { return [] }
        var geführt = [Stationsplus](), frei = [Stationsplus]()
        func ziel(_ weg: Stationsplus.Weg, _ titel: String, _ hinweis: String, _ offen: Bool = false) -> Stationsplus {
            Stationsplus(von: nr, weg: weg, titel: titel, hinweis: hinweis, begonnen: offen)
        }
        if (s.fach == .mathematik || s.fach == .deutsch), let paar = s.aufgabenpaar {
            let journal = s.fach == .mathematik ? mathejournal : deutschjournal
            let offen = journal.blatt(kanton, s.code)
            geführt.append(ziel(.paar, "Zwei Aufgaben vergleichen", paar.ziel, offen != nil))
        }
        if s.fremdsprache && Sprachjournal.vorrat(kanton, stufe, s.fach).contains(s) {
            let verstehen = ziel(.wort(.verstehen), "Wortkarte · Verstehen", "Höre den Ausdruck und erkläre ihn auf Deutsch.")
            let schreiben = ziel(.wort(.schreiben), "Wortkarte · Selbst schreiben", "Schreibe den Ausdruck in der anderen Sprache.")
            geführt.append(verstehen)
            frei.append(schreiben)
            if let satz = sprache.satzbeginn(s) {
                frei.append(ziel(.satz, "Sätze bauen", "Verwende den Ausdruck in einem Satz.",
                                  satz.nummer.isMultiple(of: 2)))
            }
        }
        if s.forschen || s.fach == .deutsch {
            for fallbeispiel in Forscherfall.forschungsfälle(klasse: stufe, kanton: kanton)
                where fallbeispiel.code == s.code && fallbeispiel.fach == s.fach {
                let offen = forschen.letzter(kanton, fallbeispiel.id)?.fertig == false
                geführt.append(ziel(.spur(fallbeispiel.id), "Forscherfall · " + fallbeispiel.titel, fallbeispiel.ziel, offen))
            }
        }
        for w in Tagesweg.zurStation(s.code, ort: kanton) where w.station == s && w.frage.klasse == stufe {
            let offen = freiheft.letztes(w.id, ort: kanton)?.fertig == false
            frei.append(ziel(.kurz(w.id), "Kurzaufgabe · " + w.frage.titel, w.verbindung, offen))
        }
        if Fallprobe.finden(s.code) != nil {
            let offen = fallheft.blatt(kanton, s.code) != nil
            geführt.append(ziel(.fallprobe, "Neuer Fall · " + (s.begriff ?? s.titel),
                                 "Entscheide in einer anderen Situation und vergleiche deine Wahl.", offen))
        }
        let alle = führen ? geführt + frei : frei + geführt
        return alle.filter(\.begonnen) + alle.filter { !$0.begonnen }
    }

    /// Die Ansicht kann während des Speicherns noch einen früheren
    /// Hilfestand zeigen. Nur die feste Zielkennung darf gleich bleiben.
    public func erreichbar(_ angebot: Stationsplus) -> Bool {
        zusatzwege(angebot.von).contains { $0.weg == angebot.weg }
    }
}

/// Mündlich, zeichnend oder an einem Modell arbeiten. Kein Versuch im
/// Stationsjournal und keine Wertung einer nicht beobachteten Handlung.
public struct Erklärkarte: Equatable, Sendable, Identifiable {
    public let code: String
    public let klasse: Int
    public let titel, einstieg, hilfe, frage, beispiel, weiter, vergleich: String
    public let praktisch: Bool
    public var id: String { code }

    public static func werkplatz(_ fach: Reisefach, klasse: Int, ort: Reisekanton) -> Self? {
        guard (1...6).contains(klasse), ort.fächer(stufe: klasse).contains(fach) else { return nil }
        return versuche.first { karte in
            guard karte.klasse == klasse, let s = Lernstation.finden(karte.code) else { return false }
            return s.fach == fach && s.klasse == klasse && s.passt(in: ort)
        }
    }

    /// Nur als Ergänzung nach der Abgabe. Kein Blick auf die
    /// Selbstkontrolle der zweiten Stationsaufgabe oder deren Lösung.
    public static func zurAntwort(_ s: Lernstation, id: Stationsjournal.Kennung,
                                  wege: [Stationsplus]) -> Self? {
        guard wege.count == 1, wege.first?.von == id, id.code == s.code, s.passt(in: id.kanton),
              !s.fremdsprache, Lernstation.finden(s.code) == s else { return nil }
        if let genau = versuche.first(where: { $0.code == s.code && $0.klasse == s.klasse }) {
            return genau
        }
        let idee: String
        switch s.fach {
        case .mathematik: idee = "Zeige den Weg mit Punkten, Zahlen oder einem Bild. Erkläre den ersten Schritt."
        case .deutsch: idee = "Zeige ein Wort oder eine Stelle aus dem Beispiel. Was kannst du daran erkennen?"
        case .nmg: idee = "Was kannst du im Beispiel beobachten? Was schliesst du daraus?"
        case .informatik: idee = "Zeige mit Pfeilen, was zusammengehört. Erkläre einen Pfeil."
        case .sport: idee = "Stelle die Idee im Sitzen mit den Fingern dar. Zeige eine wichtige Stelle."
        case .musik: idee = "Zeichne ein Zeichen für den Klang oder die Handlung. Erkläre, was dein Zeichen bedeutet."
        case .gestalten: idee = "Skizziere eine Stelle aus dem Beispiel. Was sollen andere dort entdecken?"
        case .technik: idee = "Zeichne einen Teil des Beispiels. Welche Aufgabe hat er?"
        default: return nil
        }
        return Self(code: s.code, klasse: s.klasse, titel: s.titel,
                    einstieg: "Erzähle in eigenen Worten, was du dazu weisst. " + s.ziel,
                    hilfe: s.tipp, frage: idee, beispiel: s.beispiel,
                    weiter: "Das Beispiel ist jetzt verdeckt. " + idee,
                    vergleich: s.wissen, praktisch: false)
    }

    static let versuche: [Self] = zeilen.compactMap { zeile in
        let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        guard f.count == 9, let klasse = Int(f[1]), (1...6).contains(klasse),
              f.allSatisfy({ !$0.isEmpty }) else { return nil }
        return Self(code: f[0], klasse: klasse, titel: f[2], einstieg: f[3], hilfe: f[4],
                    frage: f[5], beispiel: f[6], weiter: f[7], vergleich: f[8], praktisch: true)
    }

    public struct Zusatz: Equatable, Sendable {
        public let tipp, frage, anstoss, beispiel: String

        fileprivate init(_ tipp: String, _ frage: String, _ anstoss: String, _ beispiel: String) {
            self.tipp = tipp
            self.frage = frage
            self.anstoss = anstoss
            self.beispiel = beispiel
        }
    }

    public var zusatz: Zusatz? { praktisch ? Self.zusätze[code] : nil }

    // Der Stationscode bleibt auch bei einer neuen Sortierung der Karten stabil.
    static let zusätze: [String: Zusatz] = [
        "MU.4.B.1.1a": Zusatz(
            "Halte das Blatt wieder an derselben Stelle. Schüttle es gleich stark. Was hörst du jetzt?",
            "Wie machst du mit diesem Blatt noch einen anderen Klang? Zeige, wo sich das Papier bewegt.",
            "Halte das Blatt an einer Seite fest. Was kann die andere Hand tun?",
            "Ich schnippe gegen eine Ecke. Es macht kurz «paff». Die Ecke zittert."),
        "MU.6.B.1.c": Zusatz(
            "Zeichne acht Kästchen. Ziehe für jeden Ton einen Bogen über so viele Kästchen, wie er dauert. Wo beginnt jeder Bogen?",
            "Ein Schlag zählt als Achtelnote. Ohne Pausen beginnen Töne auf 1, 2, 3 und 5. Der letzte dauert bis zum Ende der 8. Wie heissen die vier Notenwerte?",
            "Zähle die Kästchen unter jedem Bogen. Zwei Achtelnoten dauern zusammen eine Viertelnote. Wie viele ergeben eine halbe Note?",
            "Die ersten beiden Töne dauern je einen Schlag, dann folgen zwei und vier Schläge. Das sind zwei Achtelnoten, eine Viertelnote und eine halbe Note."),
        "MU.5.A.1.c": Zusatz(
            "Tippe bei jeder Silbe mit. Vergleiche die Abstände zwischen den Silben vor und nach dem Halt.",
            "Stell dir einen Weg vor, auf dem du warten musst. Erfinde zwei kurze Klangteile mit einem Halt dazwischen. Was bleibt gleich?",
            "Denk an Schritte vor und nach einer roten Ampel. Wähle zwei Silben für die Schritte.",
            "Ich gehe «tipp tapp, tipp tapp». An der Ampel warte ich. Bei Grün gehe ich schneller «tipp tapp, tipp tapp». Die Silben bleiben gleich."),
        "MU.4.B.1.2a": Zusatz(
            "Male vier Plätze. Trage zuerst das Klatschen ein. Setze dann bei jedem gesprochenen «ta» einen Punkt. Bleibt ein Platz leer?",
            "Klatsche weiter auf zwei und vier. Setze die Sprechpause diesmal auf eins. Wann hörst du nur die Stimme?",
            "Schau zuerst auf die Plätze ohne Klatschen. Auf welchem davon sprichst du noch?",
            "Nur auf drei höre ich die Stimme allein. Auf eins pausiere ich. Auf zwei und vier klatsche und spreche ich."),
        "MU.1.B.1.1h": Zusatz(
            "Wechsle langsam zwischen «i» und «a». Achte auf deinen Unterkiefer. Was macht er beim «u» anders?",
            "Zeige mit der Hand, wie die Tonhöhe beim Wechsel von «i» zu «a» verlaufen soll. Wie kannst du sie prüfen?",
            "Stell dir vor, deine Hand steigt mit einem höheren Ton. Was soll sie bei deinem Wechsel tun?",
            "Ich halte die Hand auf gleicher Höhe. Ich vergleiche beide Laute mit demselben Ton auf einem Klavier. Der Klang darf sich dabei ändern."),
        "MU.1.B.1.2g": Zusatz(
            "Tippe für jedes Wort einmal. Auf welchem Schlag hörst du das betonte Wort? Was erfährst du dadurch?",
            "Wie betonst du «Ich spiel heut den Bass», wenn jemand nach dem Instrument fragt? Welcher Schlag ist wichtig?",
            "Sprich die Frage «Was spielst du?» und antworte zuerst mit nur einem Wort. Suche es dann im Satz.",
            "Ich betone «Bass» auf Schlag fünf. Danach tippe ich drei Schläge ohne Worte."),
        "BG.2.B.1.5a": Zusatz(
            "Zeige mit dem Finger, wo der erste Strich beginnt und wo seine Mitte liegt. Sprich «hui» wieder gleich lang.",
            "Zeige auf eine Stelle und sprich den passenden Klang. Wie kann jemand die Spur weiterzeichnen?",
            "Fahre ein ganzes «Hopp, hopp, hui» mit dem Finger nach. Wo fängt es wieder an?",
            "Zum Strich sage ich «hui». Danach kommen wieder zwei Punkte für «Hopp, hopp» und ein Strich für «hui»."),
        "BG.2.C.1.1a": Zusatz(
            "Fahre die neue Spur rückwärts ab. Achte auf die Stelle, die dem Busch am nächsten ist. Wo musst du raten?",
            "Wie machst du die Spur im Busch sichtbar, wenn sie weiter mitten hindurch führen muss?",
            "Vergleiche die Breite der Spur mit den dünnen Strichen der Zweige.",
            "Ich zeichne die Spur als dicke Linie zwischen all den feinen Zweigen. So sehe ich auch an Kreuzungen, wo sie weitergeht."),
        "BG.2.C.1.1b": Zusatz(
            "Wähle aus jeder Scheibe einen Strich. Decke die anderen ab. Welcher der beiden wirkt dunkler?",
            "Schau das erste Fenster an. Wie zeichnest du einen Strich, dessen Helligkeit zwischen den beiden ersten liegt?",
            "Zeichne mehrere Probestriche mit verschiedenem Druck. Lege sie neben die beiden ersten Striche.",
            "Ich drücke etwas fester als zuerst links und weniger fest als zuerst rechts. Ich wähle den Strich, der heller als der rechte und dunkler als der linke wirkt."),
        "BG.1.A.3.b": Zusatz(
            "Vergleiche die Ränder der Kreise und die Zacken des Sterns. Wo erkennst du den Umriss besser?",
            "Vergleiche die beiden Bilder mit engen Nachbarn. Was blieb am Stern gleich? Welche Nachbarn machen es dir schwerer, seine Form zu erkennen?",
            "Fahre mit dem Finger um den Stern. Achte auf Striche, die fast in die gleiche Richtung laufen wie eine Zacke.",
            "Mein Stern blieb gleich gross und in der Mitte. Bei den Kreuzen lenken mich die kurzen geraden Striche neben den Zacken ab."),
        "BG.2.C.1.1d": Zusatz(
            "Halte beide Dosen eine Armlänge weg. Wo siehst du jeweils am meisten weisses Papier zwischen den Strichen?",
            "Wie müssen die Abstände verlaufen, wenn du die Dose in der Mitte am hellsten zeigen möchtest?",
            "Denke dir die Dose in drei Streifen geteilt. In welchem Streifen soll am meisten Papier frei bleiben?",
            "In der Mitte lasse ich die grössten Lücken. Zu beiden Rändern hin zeichne ich die Striche immer enger. Ich drücke überall gleich fest."),
        "BG.2.A.2.1d": Zusatz(
            "Drehe das Blatt für das zweite Zeichen eine halbe Runde. Zeichne es wie zuvor und drehe das Blatt zurück. Wie wirkt die Reihe?",
            "Markiere die Fundstelle am Handumriss. Was muss dein Zeichen beim Drehen behalten, damit du es wiedererkennst?",
            "Schau auf eine Biegung oder vergleiche zwei verschieden lange Stücke deines Zeichens.",
            "Ich kreise den Haken am Daumen ein. Auch wenn er andersherum zeigt, erkenne ich sein kurzes gebogenes Ende."),
        "TTG.2.C.1.1a": Zusatz(
            "Streich über das Papier. Hebe eine Ecke und fühle gleich darunter. Was spürst du nur mit dem Finger direkt auf dem Tuch?",
            "Beschreibe dein Tuch so, dass jemand es mit geschlossenen Augen finden kann. Was fühlt die Hand?",
            "Fahre einmal langsam und einmal schnell über das Tuch. Bleibt die Fingerkuppe irgendwo hängen?",
            "Mein Tuch hat viele winzige weiche Schlaufen. Wenn ich darüberstreiche, kitzeln sie ein wenig."),
        "TTG.2.A.2.a": Zusatz(
            "Drücke wieder mit nur einem Finger. Wie tief sinkt er jetzt in die Kugel ein?",
            "Wo brauchst du im Nest das weiche Kissen? Wofür nimmst du das festere?",
            "Denk an den Platz für die Eier und an den Rand. Was soll dort jeweils passieren?",
            "Das weiche Kissen polstert die Mitte. Das festere stützt den Rand, damit die Eier im Nest bleiben."),
        "TTG.3.A.2.b": Zusatz(
            "Schau auf das Ende des Stifts. Kommt es am Gummi vorbei? Wo musst du den Stift noch anheben?",
            "Der Gummi bleibt im Weg. Wie könnte der Wagen trotzdem weiterrollen? Zeichne die Strecke von der Seite.",
            "Zeige mit dem Finger einen Weg vom Boden zur Oberkante und wieder hinunter, ohne eine Stufe zu machen.",
            "Ich zeichne eine lange Rampe. Sie steigt flach an, führt über den Gummi und auf der anderen Seite wieder hinunter."),
        "TTG.1.B.1.2b": Zusatz(
            "Markiere deinen Platz zum Lesen. Schau nach der Änderung von dort auf das ü. Was kannst du unterscheiden?",
            "Was prüfst du mit dem Abstand der beiden Punkte? Wie kannst du die andere Eigenschaft des Schildes einzeln testen?",
            "Trenne das, was du beim Lesen siehst, von dem, was passiert, wenn du das Schild loslässt.",
            "Ich prüfe, ob ich die Punkte besser erkenne. Für den Stand lasse ich die Schrift gleich, stelle die Füsse des Zelts weiter auseinander und lasse los."),
        "TTG.2.B.1.2c": Zusatz(
            "Zeichne von deiner Schreibhand aus einen Pfeil in die neue Öffnung. Folge ihm langsam. Was macht dein Handgelenk?",
            "Wie könntest du mit einer gefalteten Papiertasche prüfen, ob du eine Spielkarte gut herausziehen kannst?",
            "Bringe die Öffnung an die geplante Stelle. Überlege, was während des Tests gleich bleiben muss.",
            "Ich lege dieselbe Karte nacheinander in zwei gleich grosse Papiertaschen. Bei einer ist die Öffnung oben, bei einer seitlich. Ich ziehe die Karte jeweils mit derselben Hand heraus."),
        "TTG.2.B.1.3d": Zusatz(
            "Greife nacheinander beide Dinge. Wo berühren deine Finger nun die Wand? Beobachte den Fuss, wenn du den Gummi anhebst.",
            "Was möchtest du am Leseplatz griffbereit haben? Passe die Ablage an und prüfe, ob du alles einzeln greifen kannst.",
            "Lege den neuen Gegenstand neben den Stift. Achte beim Herausnehmen auf die breiteste Stelle deiner Hand im Fach.",
            "Ich möchte ein breites Lesezeichen griffbereit haben. Ich rücke die Wand zum Stift, bis ich das Lesezeichen fassen kann. Dann prüfe ich, ob ich den Stift noch einzeln greifen kann."),
        "BS.3.B.1.1a": Zusatz(
            "Stell dir vor, nur ein paar Blätter spüren den Wind. Was kannst du an deiner Bewegung kleiner machen?",
            "Füge nach dem Wind das Wort «Ruhe» an. Woran erkennt jemand den letzten Teil?",
            "Spiele Wind und Ruhe direkt nacheinander. Was ändert sich an den Zweigen?",
            "Bei «Wind» wackeln meine Fingerspitzen. Bei «Ruhe» bleibt die Hand als Baum ganz still."),
        "BS.1.B.1.1b": Zusatz(
            "Fahre von Reihe zu Reihe. Zähle erst die Reihen, dann die Finger, die in jeder Reihe landen.",
            "Zeichne oben eine vierte Reihe. Probiere dort zuerst einen Kreis, dann zwei nebeneinander. Wie viele Finger landen jeweils? Wie viele Hüpfer brauchst du nun?",
            "Ein Kreis ist ein Platz für genau einen Finger. Zähle die Reihen bei jedem Versuch neu.",
            "Im einzelnen Kreis landet ein Finger. Bei zwei Kreisen landen zwei Finger gleichzeitig. Beide Male brauche ich für die ganze Spur vier Hüpfer."),
        "BS.3.A.1.c": Zusatz(
            "Lege eine Blattecke neben dein Handgelenk. Achte beim Strecken des Daumens auch auf den Zeigefinger.",
            "Zeige mit deiner Hand das Gegenteil. Wie kann der Finger seine Form behalten, während sich der Arm bewegt?",
            "Vergleiche den Abstand von der Fingerspitze zur eigenen Handfläche und zum Tischrand.",
            "Ich lasse den Zeigefinger gekrümmt und schiebe den Arm vor. Der Finger bleibt gleich gebogen. Sein Abstand zum Tischrand ändert sich."),
        "BS.2.A.1.2d": Zusatz(
            "Fahre den Weg der Spitze mit dem Finger nach. Geht die Spitze über dieselbe Seite des Tisches zurück?",
            "Die Spitze zeigt jetzt von dir weg. Sie soll zu dir zeigen. Wie drehst du den Zettel flach auf dem Tisch auf dem kürzesten Weg ans Ziel? Geht es auch andersherum?",
            "Markiere den Start und das Ziel der Spitze. Folge dem Kreis von beiden Seiten bis zum Ziel.",
            "Eine halbe Drehung reicht. Linksherum und rechtsherum sind die beiden Halbkreise gleich lang."),
        "BS.4.A.1.e": Zusatz(
            "Schau genau von oben. Passt zwischen den Ball und die Linie noch ein Strich? Welche Regel habt ihr vereinbart?",
            "Ihr könnt nicht sicher erkennen, ob der Ball die Linie berührt hat. Was sagst du dem anderen Team? Wie könnt ihr gemeinsam entscheiden?",
            "Trenne das, was du gesehen hast, von deiner Vermutung. Bitte das andere Team um seine Sicht.",
            "«Ich bin unsicher, ob der Ball die Linie berührt hat. Was habt ihr gesehen? Wollen wir den Versuch wiederholen, wenn wir uns nicht einigen können?»"),
        "BS.4.B.1.1e": Zusatz(
            "Fahre beide Wege von der Mitte aus nach. Wo liegt der Stift im Weg? Zähle jedes Aufsetzen neu.",
            "Beide Wege sind frei. Welche zwei Pässe sind jetzt möglich? Zeige beide mit je zwei Kontakten. Starte für jeden Pass neu.",
            "Tippe beim Annehmen einmal. Wähle dann für jeden Versuch ein anderes Ziel, bevor du den Finger wieder aufsetzt.",
            "Zuerst nehme ich an und passe nach links. Beim neuen Versuch nehme ich wieder an und passe nach rechts. Jeder Versuch hat zwei Kontakte."),
    ]

    private static let zeilen = [
        "MU.4.B.1.1a|1|Was erzählt das Papier?|Nimm ein Blatt Papier. Schüttle es kurz. Drücke es dann zu einer Kugel. Höre beide Male gut hin.|Schau auf die Ecken. Erst flattern sie frei. Dann entstehen viele kleine Falten.|Wie klingt das Blatt beim Schütteln? Was hörst du beim Drücken?|Mein Blatt raschelt, wenn es flattert. In der Hand knistert es. Beim Drücken entstehen viele Knicke.|Öffne die Kugel. Schüttle das zerknitterte Blatt so wie das glatte Blatt am Anfang.|Schau und höre. Mein Blatt hat jetzt Falten. Beim gleichen Schütteln raschelt es bei mir leiser.",
        "MU.6.B.1.c|2|Acht Schritte mit dem Finger|Klopfe achtmal im gleichen Tempo. Jeder Schlag zählt als Achtelnote. Summe viermal «mm». Halte die Töne nacheinander 4, 2, 1 und 1 Schläge lang.|Stell dir vier Wege vor. Hier zählt die halbe Note vier Schläge. Die Viertelnote zählt zwei. Die beiden Achtelnoten zählen je einen.|Auf welchen Schlägen beginnt jeweils ein «mm»? Wie findest du den zweiten Anfang?|Ich beginne auf 1, 5, 7 und 8. Die halbe Note dauert hier vier Schläge. Darum beginnt der zweite Ton erst auf 5.|Drehe nur die Reihenfolge um. Summe zu 1 1 2 4. Tippe gleich schnell weiter.|Zähle die Anfänge mit. Ich starte auf 1, 2, 3 und 5. Der letzte Ton reicht von 5 bis 8.",
        "MU.5.A.1.c|3|Der Zug hält kurz|Denk an die Räder eines Zugs. Sprich zweimal «ta ta dum». Zähle still bis zwei für den Halt. Sprich dann zweimal «ta ta dum» etwas schneller.|Lass zwei Finger wie Räder rollen. Halte sie am Bahnhof an. Nach dem Halt rollen sie schneller.|Woran erkennst du deinen Zug nach dem Halt wieder? Woran merkst du, dass er schneller fährt?|Ich höre wieder zwei «ta» und ein «dum». Dieses kurze Muster ist mein Motiv. Es kommt jetzt in kürzeren Abständen.|Ändere nur das Tempo nach dem Halt. Der Zug fährt dort jetzt langsamer als am Anfang.|Vergleiche die beiden Fahrten. Bei mir dauern die letzten zwei «ta ta dum» nun länger als die ersten zwei. Das Motiv ist gleich geblieben.",
        "MU.4.B.1.2a|4|Wenn das Klatschen allein klingt|Zähle im Kopf zweimal bis vier. Sprich bei jedem Schlag «ta», ausser auf der Drei. Klatsche bei zwei und vier. Diese Betonung heisst Backbeat.|Zeige vier Plätze auf dem Tisch. Stell dir auf Platz zwei und vier je ein Paar Hände vor. Auf dem dritten Platz ist der Mund geschlossen.|Auf welchen Schlägen hörst du die Stimme und das Klatschen zusammen? Wo bleibt es ganz still?|Auf zwei und vier höre ich beides. Die Drei bleibt leer, weil dort die Stimme pausiert und ich die Hände still halte.|Verschiebe nur die Sprechpause in beiden Takten von drei auf zwei. Klatsche wie zuvor.|Auf zwei höre ich nur das Klatschen. Auf vier höre ich beides. Auf eins und drei höre ich nur die Stimme. Es gibt keinen ganz stillen Schlag mehr. Der Backbeat bleibt gleich.",
        "MU.1.B.1.1h|5|Ein Ton mit zwei Farben|Wähle einen bequemen Ton. Singe darauf leise «i» und wechsle fliessend zu «u». Halte dabei die Tonhöhe und die Lautstärke möglichst gleich.|Zeige mit der Hand eine waagrechte Linie für die Tonhöhe. Runde beim «u» die Lippen. Wo spürst du die Veränderung?|Welcher Laut klingt für dich heller? Wie verändert sich dein Mund beim Wechsel?|Für mich klingt das «u» dunkler. Meine Lippen werden rund und die Zunge bewegt sich. Dadurch ändert sich die Klangfarbe, auch wenn die Tonhöhe gleich bleibt.|Ersetze nur das «u» durch «a». Beginne wieder mit demselben leisen «i».|Vergleiche deine Mundbewegung und den Klang. Beim «a» öffne ich den Mund weiter als beim «u». Das «a» klingt für mich offener.",
        "MU.1.B.1.2g|6|Wer spielt wann den Bass?|Tippe acht gleichmässige Schläge. Rappe «Ich spiel heut den Bass» auf die ersten fünf, ein Wort pro Schlag. Betone «Ich». Tippe drei Schläge ohne Worte weiter. Wiederhole die Folge.|Schreib in Gedanken die fünf Wörter nebeneinander. Stell dir das betonte Wort besonders gross vor. Lass die drei Plätze danach frei.|Welche Frage beantwortet dein Rap besonders deutlich? Auf welchen Schlag fällt das Wort, das die Antwort gibt?|Ich höre eine Antwort auf «Wer spielt den Bass?» Das «Ich» fällt auf den ersten Schlag und sticht durch die Betonung hervor.|Verschiebe nur die Betonung von «Ich» auf «heut». Behalte die Wortfolge, das Tempo und die Pause von drei Schlägen bei.|Zähle beim Rappen mit. Auf dem dritten Schlag hebt sich «heut» ab. Jetzt passt der Satz besonders gut zur Frage «Wann spielst du den Bass?»",
        "BG.2.B.1.5a|1|Die hüpfende Spur|Sag «Hopp, hopp, hui». Tupfe bei jedem «Hopp» mit dem Stift aufs Papier. Lass ihn bei «hui» gleiten. Mach das dreimal.|Spiele es mit dem Finger vor. Zweimal landet er kurz. Dann saust er über den Tisch.|Wo siehst du auf dem Blatt, dass deine Hand lange in Bewegung war?|Bei mir folgt auf zwei Punkte ein Strich. Er ist lang, weil der Stift beim Gleiten auf dem Blatt blieb.|Sprich im gleichen Takt. Lass den Stift bei «hui» nur halb so weit gleiten.|Zeige auf beide Spuren. Bei mir blieben die zwei Punkte gleich. Jetzt ist der Strich kürzer.",
        "BG.2.C.1.1a|2|Das Versteck der Schnecke|Kritzle ein dichtes Gebüsch. Zeichne eine kleine Schnecke links davon. Zieh ihre Spur als eine Linie mitten durch den Busch.|Starte am Ende der Spur. Fahr mit dem Finger zurück zur Schnecke. Wo musst du raten?|An welcher Stelle verlierst du die Spur oder kannst ihr besonders gut folgen?|Am Rand sehe ich die Linie gut. Im Busch kreuzen so viele Striche die Spur, dass ich den Weg verliere.|Zeichne die Szene noch einmal. Ändere nur den Weg. Lass die Spur in einem Bogen am Busch vorbeilaufen.|Folge der Spur wieder rückwärts. Bei mir komme ich ohne Raten zur Schnecke. Jetzt kreuzt kein Zweig den Weg.",
        "BG.2.C.1.1b|3|Regen vor dem Fenster|Zeichne mit Bleistift ein Fenster mit zwei Scheiben. Zeichne gleich lange Regenstriche. Drücke links ganz leicht auf und rechts etwas fester.|Male am Rand zwei Probestriche nebeneinander. Halte den Stift gleich schräg und spüre den Druck in den Fingern.|Durch welche Scheibe wirkt der Regen auf dich kräftiger? Woran siehst du das?|Rechts wirkt der Regen für mich stärker. Mit mehr Druck hat die Mine dunklere Spuren hinterlassen.|Zeichne das Fenster noch einmal. Ändere nur den Druck auf der rechten Seite. Drücke dort so leicht auf wie links.|Vergleiche je einen Strich pro Scheibe. Bei mir sind jetzt beide hell. Der Unterschied im Regen ist fast verschwunden.",
        "BG.1.A.3.b|4|Ein Stern im Gedränge|Zeichne zwei gleiche Rahmen. Setze in jede Mitte einen Stern. Verteile acht kleine Kreuze im ersten Rahmen am Rand, im zweiten dicht um den Stern. Lass ihn ganz sichtbar.|Decke die Bilder mit der Hand ab. Gib sie kurz frei. Zeige darauf, wo dein Blick zuerst hängen bleibt.|In welchem Bild hebt sich der Stern für dich weniger ab? Was siehst du direkt neben seinen Zacken?|Im zweiten Bild erkenne ich den Rand des Sterns schlechter. Die vielen kurzen Striche der Kreuze liegen dicht bei den Zacken.|Kopiere das zweite Bild. Ändere nur die Form der acht Nachbarn. Setze kleine Kreise an die Plätze der Kreuze.|Schau die beiden Suchbilder kurz an. Bei mir fällt der Stern zwischen Kreisen eher auf, weil er als einzige Form Spitzen hat.",
        "BG.2.C.1.1d|5|Licht auf einer Dose|Zeichne eine Dose mit rundem Deckel. Schraffiere die Seite mit senkrechten Strichen. Lass links viel Platz zwischen ihnen und setze sie nach rechts immer enger. Drücke gleich stark.|Teste drei kleine Felder mit weitem, mittlerem und engem Abstand. Halte das Blatt eine Armlänge weg. Suche den hellsten Ton.|Wo scheint das Licht auf deine Dose zu fallen? Wie hast du den Schatten ohne festeren Druck erzeugt?|Links wirkt die Dose beleuchtet. Zwischen den Strichen bleibt viel Papier weiss. Am rechten Rand lassen die engen Striche eine dunkle Fläche entstehen.|Schraffiere eine zweite gleiche Dose. Kehre nur die Folge der Strichabstände um. Beginne links mit den engsten Strichen.|Halte die Bilder nebeneinander. Bei mir ist die helle Seite nach rechts gewandert. Die Striche selbst sind auf beiden Dosen gleich dunkel.",
        "BG.2.A.2.1d|6|Ein Knick am Bootsrand|Zeichne den Umriss deiner freien Hand und schau dabei nur auf die Hand. Wähle einen zufälligen Knick oder Bogen. Wiederhole ihn viermal als Zierstreifen an einem gezeichneten Boot.|Bilde mit zwei Fingern ein kleines Fenster. Schiebe es über die Zeichnung. Suche eine Stelle, die ohne den Rest der Hand eine neue Form ergibt.|An welchem Merkmal erkennst du den Fund aus der Handzeichnung im Zierstreifen wieder? Woran erinnert dich die Reihe?|Zwischen zwei Fingern ist mir ein schiefer Haken geraten. Weil sich seine Spitze viermal nach rechts neigt, sieht die Reihe für mich wie Wind über dem Wasser aus.|Zeichne dieselbe Reihe nochmals. Drehe nur das zweite Zeichen um eine halbe Umdrehung. Grösse und Abstände bleiben gleich.|Fahre die Reihe mit dem Blick ab. Bei mir unterbricht der umgedrehte Haken die Bewegung. An seinem kurzen gebogenen Ende erkenne ich die ursprüngliche Form.",
        "TTG.2.C.1.1a|1|Ein Weg für die Maus|Lege ein glattes Tuch und ein Frotteetuch nebeneinander. Dein Finger ist eine Maus. Lass sie über beide Tücher laufen.|Streich mit derselben Fingerkuppe über beide Stoffe. Spürst du kleine Schlingen?|Wo würdest du die Maus schlafen lassen? Wie fühlt sich der Stoff dort an?|Ich wähle das Frotteetuch. Die kleinen Schlingen fühlen sich weich an wie ein Fell.|Lass die Tücher liegen. Lege nur ein Blatt Papier über den Schlafplatz. Lass die Maus wieder dorthin laufen.|Spüre den Platz noch einmal. Bei mir ist er jetzt glatt. Die Schlingen liegen unter dem Papier.",
        "TTG.2.A.2.a|2|Ein Kissen für die Pfote|Nimm zwei gleich grosse Blätter Papier. Falte eines flach zusammen. Knülle das andere locker. Drücke sanft mit dem Finger auf beide Kissen.|Stell dir eine kleine Pfote vor. Setze sie auf jedes Kissen. Drücke beide Male etwa gleich stark.|Welches Kissen gibt unter der Pfote mehr nach? Was spürst du dabei?|Mein Finger sinkt im lockeren Knäuel tiefer ein. Zwischen den Falten ist Platz zum Zusammendrücken.|Knete nur den Papierknäuel zu einer festeren Kugel. Drücke dann wieder gleich sanft auf beide Kissen.|Vergleiche mit dem flachen Papier. Mein Knäuel gibt jetzt weniger nach als vorher. Die Falten liegen dichter beieinander.",
        "TTG.3.A.2.b|3|Eine Schwelle für die Bücher|Zeichne ein Regal und eine Leseecke auf Papier. Ein runder Stift ist die Rolle des Bücherwagens. Lege einen hohen Gummi als Stufe in den Weg. Rolle den Stift langsam vom Regal zur Leseecke.|Beobachte das Ende des Stifts von der Seite. Wo dreht es sich weiter? Wo hält es an?|Wo hilft die Rolle beim Transport der Bücher? An welcher Stelle müsstest du den Wagen anheben?|Auf dem ebenen Papier rollt der Stift leicht. Am hohen Rand des Gummis bleibt er hängen. Dort müsste ich die Bücher über die Stufe heben.|Versetze nur den Gummi neben die Strecke. Starte den Stift am selben Ort und rolle ihn gleich langsam.|Bleibt der Weg bis zur Leseecke frei? Mein Stift kommt nun ohne Anheben ans Ziel. So könnte ein Wagen die Bücher durch einen ebenen Gang bringen.",
        "TTG.1.B.1.2b|4|Ein Schild für den Bücherstand|Falte festes Papier in der Mitte zu einem Zeltdach. Schreibe mit Bleistift «Bücher» auf eine Seite. Vermute, ob das Schild allein steht und aus drei Schritten lesbar ist. Prüfe beides.|Zähle langsam bis fünf, ohne das Schild zu halten. Geh drei Schritte zurück. Welche Buchstaben erkennst du gut?|Welche deiner Vermutungen stimmt? Woran erkennst du, was du am Schild verbessern könntest?|Mein Schild steht von selbst. Beim Lesen verschmelzen die Punkte über dem ü. Ich möchte, dass man sie einzeln erkennt.|Radiere die beiden Punkte über dem ü aus und zeichne sie etwas weiter auseinander. Lass das Schild am selben Platz stehen.|Schau von derselben Stelle auf das Schild. Bei mir stehen die Punkte jetzt weiter auseinander. Ich erkenne beide und das Schild steht immer noch allein.",
        "TTG.2.B.1.2c|5|Eine Tasche für Spielkarten|Greife in eine Jackentasche. Zeichne eine Tasche für Spielkarten so gross wie deine Hand auf Papier. Markiere oben die Öffnung. Lege das Blatt hin und spiele den Griff mit deiner Hand nach.|Beobachte beim Griff in die Jackentasche die Richtung deiner Finger. Zeichne auf deinem Entwurf einen Pfeil für den Weg der Hand.|Vergleiche beide Griffe. Aus welcher Richtung kommt deine Hand jeweils? Musst du das Handgelenk drehen?|In die Jackentasche greife ich von der Seite. Bei der gezeichneten Tasche muss ich die Finger nach unten drehen, weil die Öffnung oben liegt.|Zeichne dieselbe Tasche erneut. Verlege nur die gleich lange Öffnung an die Seite deiner Schreibhand. Spiele den Griff nochmals nach.|Vergleiche die Richtung deiner Finger. Bei mir zeigt die Hand nun wie bei der Jacke von der Seite ins Fach. Ob die Karten darin halten, müsste ich an einer echten Tasche testen.",
        "TTG.2.B.1.3d|6|Zwei Fächer am Leseplatz|Baue eine Ablage für Stift und Gummi. Falte festen Karton längs zu einem L. Stelle ihn als Trennwand in eine offene Schachtel. Plane die Fächer so, dass du beides einzeln greifen kannst. Teste es.|Eine Seite des L liegt als Fuss flach auf dem Boden. Die andere steht aufrecht. Überlege, auf welcher Seite ein Gegenstand den Fuss festhalten kann.|Wie bleibt die Trennwand beim Herausnehmen stehen? Wo ist es eng oder bleibt viel Platz für deine Finger?|Der Gummi liegt auf dem Fuss der Wand und hält ihn fest. Im schmalen Stiftfach stosse ich beim Greifen an die Wand, weil meine Finger neben dem Stift kaum Platz haben.|Verschiebe nur die Trennwand eine Fingerbreite zum Gummi hin. Lass den Fuss auf derselben Seite und hole beide Dinge in derselben Reihenfolge heraus.|Beobachte die Wand bei beiden Griffen. Bei mir lässt sich der Stift jetzt greifen, ohne die Wand zu berühren. Auch den Gummi bekomme ich noch aus dem kleineren Fach.",
        "BS.3.B.1.1a|1|Ein Baum aus Fingern|Setz dich hin. Singe oder sage «Kern, Baum, Wind». Zeige mit einer Hand zu jedem Wort ein Bild.|Denk an eine Knospe. Sie ist erst klein und rund. Dann öffnet sie sich.|Woran siehst du an deinem Baum, wann der Wind kommt?|Meine Finger wachsen aus der Faust. Erst oben wippen sie. So sehe ich, wie der Wind die Äste bewegt.|Spiele die drei Wörter noch einmal. Nur der Wind ist jetzt ganz schwach.|Bleibt der Baum gleich gross? Bei mir zittern nur die Fingerspitzen.",
        "BS.1.B.1.1b|2|Vier Reifen, wie viele Hüpfer?|Male im Sitzen unten einen Kreis links, in der Mitte zwei nebeneinander, oben einen rechts. Starte vor der unteren Blattkante. Hüpfe pro Reihe einmal. In jeden Kreis kommt genau ein Zeigefinger.|Links hüpft dein linker Finger, rechts dein rechter. Triff alle Kreise einer Reihe auf einmal.|Wie viele Hüpfer brauchst du für die vier Kreise? In welcher Reihe landen zwei Finger gleichzeitig?|Ich brauche drei Hüpfer. In der Mitte liegen zwei Kreise nebeneinander. Darum landen dort beide Finger auf einmal.|Male nur in der obersten Reihe einen Kreis links dazu. Hüpfe die Spur mit den Fingern noch einmal.|Ich hüpfe wieder dreimal. Jetzt landen in der Mitte und oben zwei Finger gleichzeitig, jeder in seinem Kreis.",
        "BS.3.A.1.c|3|Das Zeichen des Roboters|Setz dich an den Tisch. Bilde mit der rechten Hand eine lockere Faust. Schiebe sie ein Stück vor. Halte den Arm dort ruhig und strecke erst jetzt den Zeigefinger aus.|Lege beim Halt die Ecke eines Blattes neben dein Handgelenk. So erkennst du, ob es beim Zeigen weiterwandert.|Was bewegt sich nach dem Halt noch? Woran merkst du, ob dein Arm mitrutscht?|Meine Fingerspitze wandert nach vorn. Mein Handgelenk bleibt am selben Ort, weil ich nur den Finger strecke.|Spiele den Roboter noch einmal. Strecke nach dem Halt diesmal nur den Daumen aus.|Vergleiche die Zeichen. Bei mir bleibt das Handgelenk wieder am Ziel. Diesmal zeigt der Daumen zur Seite und der Zeigefinger bleibt eingerollt.",
        "BS.2.A.1.2d|4|Die Blickrichtung der Turnfigur|Zeichne im Sitzen einen Pfeil auf einen Zettel. Seine Spitze zeigt, wohin die Figur schaut. Sie zeigt zu dir. Drehe den Zettel flach um seine Mitte zweimal je eine halbe Runde in dieselbe Richtung.|Die Spitze ist die Nase der Turnfigur. Stell dir vor, jemand sitzt dir am Tisch gegenüber. Wen schaut die Figur gerade an?|Wohin schaut die Figur nach jeder halben Drehung? Wie weit hat sie sich insgesamt gedreht?|Erst schaut sie von mir weg, dann wieder zu mir. Zwei halbe Drehungen in dieselbe Richtung ergeben eine ganze Drehung.|Starte wieder mit der Spitze zu dir. Ändere nur bei der zweiten halben Drehung die Drehrichtung.|Vergleiche den Weg und das Ziel der Spitze. Sie zeigt wieder zu mir. Diesmal kehrt sie auf demselben Halbkreis zurück, statt den Kreis zu vollenden.",
        "BS.4.A.1.e|5|Ein Punkt an der Linie|Male im Sitzen ein Feld. Die Linie zählt mit. Lege einen Papierball knapp ausserhalb hin. Dein Team bekam dafür einen Punkt. Bei einem Aus verfällt der Punkt und das andere Team bekommt den Ball.|Schau von oben. Könntest du zwischen Ball und Linie einen Strich ziehen, ohne eines von beiden zu berühren?|Was siehst du am Rand? Melde den Fehler für dein Team. Antworte dann für das andere Team.|«Zwischen Ball und Linie ist noch Platz. Unser Ball war im Aus. Wir geben den Punkt zurück.» «Danke für den Hinweis. Wir übernehmen den Ball.»|Verschiebe nur den Papierball, bis er die Linie gerade berührt. Spiele beide Rollen nochmals.|Prüfe den Abstand. «Der Ball berührt die Linie. Er ist noch im Feld.» «Stimmt, die Linie zählt mit. Euer Punkt bleibt.»",
        "BS.4.B.1.1e|6|Zwei Kontakte auf dem Y|Zeichne im Sitzen ein Y. Der Ball kommt von unten zur Mitte. Oben warten zwei Mitspieler. Sperre den linken Ast mit einem Stift. Spiele mit dem Finger genau zwei Kontakte. Der zweite ist ein Pass.|Tippe in der Mitte für die Annahme. Hebe den Finger kurz ab. Beim nächsten Aufsetzen ziehst du den Pass in einem Zug zum Ziel.|Wohin hast du den Pass gespielt? Welche zusätzliche Bewegung würde einen dritten Kontakt nötig machen?|Ich nehme in der Mitte an und passe nach rechts, weil links der Stift liegt. Tippe ich den Ball nach der Annahme nochmals an, wäre der Pass schon Kontakt drei.|Lege nur den Stift auf den rechten Ast des Y. Spiele die Szene erneut.|Zähle jedes Aufsetzen. Bei mir ist die Annahme der erste Kontakt und der Pass nach links der zweite. Der linke Weg ist jetzt frei.",
    ]
}

public struct Erklärversuch: Equatable, Sendable {
    public enum Schritt: Int, Sendable, CaseIterable {
        case start, beispiel, selbst, vergleich, transfer, rückblick
    }
    public let karte: Erklärkarte
    public private(set) var schritt = Schritt.start
    public private(set) var mitHilfe = false
    public private(set) var mitAuftrag = false
    public var anzahl: Int { schritt.rawValue >= Schritt.transfer.rawValue ? 6 : 4 }
    public var kannHelfen: Bool {
        if mitHilfe { return false }
        switch schritt {
        case .start, .selbst: return true
        case .transfer: return karte.zusatz != nil
        default: return false
        }
    }
    public var kannErinnern: Bool {
        schritt == .start && !karte.praktisch && mitHilfe && !mitAuftrag
    }
    public var kannVertiefen: Bool { schritt == .vergleich && karte.zusatz != nil }
    public init(_ karte: Erklärkarte) { self.karte = karte }

    public var titel: String {
        switch schritt {
        case .start: karte.praktisch ? "Probiere es aus" : "Was weisst du noch?"
        case .beispiel: "Ein Beispiel"
        case .selbst: karte.praktisch ? "Ändere eine Sache" : "Jetzt ohne Beispiel"
        case .vergleich: "Vergleiche selbst"
        case .transfer: "Eine neue Idee"
        case .rückblick: "Eine mögliche Lösung"
        }
    }

    public var taste: String {
        switch schritt {
        case .start: "Beispiel ansehen"
        case .beispiel: karte.praktisch ? "Etwas ändern" : "Beispiel verdecken"
        case .selbst: "Selbst vergleichen"
        case .vergleich, .rückblick: "Noch einmal von vorn"
        case .transfer: "Meine Idee vergleichen"
        }
    }

    /// Vorlesen und Bildschirm nutzen stets denselben Ausschnitt.
    public var zeilen: [String] {
        switch schritt {
        case .start:
            var teile = [karte.einstieg]
            if karte.praktisch { teile.append(karte.frage) }
            if mitHilfe { teile.append(karte.hilfe) }
            if mitAuftrag, let s = Lernstation.finden(karte.code) {
                teile.append("Erinnere dich an deinen ersten Auftrag.")
                if let impuls = s.impuls { teile.append(impuls) }
                if let befund = s.befund { teile.append(befund) }
                if let r = musik {
                    teile.append(r.lesart?.text ?? Klangraster.zeichenhilfe)
                    let töne = r.spur(.vorlage).enumerated().map { i, ton in
                        String(i + 1) + " " + r.bezeichnung(ton)
                    }
                    teile.append(töne.joined(separator: " · "))
                }
                teile.append(s.auftrag)
                teile.append(s.schritt)
            }
            return teile
        case .beispiel: return [karte.beispiel, karte.frage]
        case .selbst:
            guard mitHilfe else { return [karte.weiter] }
            if let z = karte.zusatz { return [karte.weiter, z.tipp] }
            guard let s = Lernstation.finden(karte.code) else { return [karte.weiter] }
            let spur = s.begriff.map { "Denk an «" + $0 + "». " } ?? ""
            return [karte.weiter, spur + s.ziel, "Beginne mit «Ich zeige dir zuerst …»."]
        case .transfer, .rückblick:
            guard let z = karte.zusatz else { return [] }
            if schritt == .rückblick { return [z.frage, z.beispiel] }
            return mitHilfe ? [z.frage, z.anstoss] : [z.frage]
        case .vergleich:
            return [karte.weiter, karte.vergleich] + (karte.praktisch ? [] : [karte.beispiel])
        }
    }

    public var musik: Klangraster? {
        guard schritt == .start, mitAuftrag, !karte.praktisch,
              let s = Lernstation.finden(karte.code), s.musikstation, let motiv = s.motiv else { return nil }
        return Klangraster(motiv: motiv, versuch: 1, code: s.code)
    }

    public var vorbereitung: String? {
        guard schritt == .start, let s = Lernstation.finden(karte.code) else { return nil }
        if s.werkstation { return s.werkhinweis }
        if s.fach == .sport { return "Zeige oder plane die Idee im Sitzen. Du kannst auch mit den Augen folgen." }
        if s.musikstation { return "Du kannst den Takt auch zeigen oder mit dem Finger mitlesen." }
        return nil
    }
    public var vorlesen: String {
        var teile = [karte.titel, titel]
        if let vorbereitung { teile.append(vorbereitung) }
        return (teile + zeilen).joined(separator: " … ")
    }
    public mutating func helfen() { helfen(von: schritt) }
    public mutating func helfen(von vorher: Schritt) {
        if schritt == vorher && kannHelfen { mitHilfe = true }
    }
    public mutating func erinnern() {
        if kannErinnern { mitAuftrag = true }
    }
    public mutating func vertiefen() {
        guard kannVertiefen else { return }
        wechseln(.transfer)
    }
    private mutating func wechseln(_ ziel: Schritt) {
        schritt = ziel
        mitHilfe = false
        mitAuftrag = false
    }
    public mutating func weiter(von vorher: Schritt) {
        guard schritt == vorher else { return }
        switch schritt {
        case .start: wechseln(.beispiel)
        case .beispiel: wechseln(.selbst)
        case .selbst: wechseln(.vergleich)
        case .vergleich, .rückblick: self = Self(karte)
        case .transfer: wechseln(.rückblick)
        }
    }
    public mutating func zurück() { zurück(von: schritt) }
    public mutating func zurück(von vorher: Schritt) {
        guard schritt == vorher, let vor = Schritt(rawValue: schritt.rawValue - 1) else { return }
        wechseln(vor)
    }
}
