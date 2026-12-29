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

    private static let zeilen = [
        "MU.4.B.1.1a|1|Was erzählt das Papier?|Nimm ein Blatt Papier. Schüttle es kurz. Drücke es dann zu einer Kugel. Höre beide Male gut hin.|Schau auf die Ecken. Erst flattern sie frei. Dann entstehen viele kleine Falten.|Wie klingt das Blatt beim Schütteln? Was hörst du beim Drücken?|Mein Blatt raschelt, wenn es flattert. In der Hand knistert es. Beim Drücken entstehen viele Knicke.|Öffne die Kugel. Schüttle das zerknitterte Blatt so wie das glatte Blatt am Anfang.|Schau und höre. Mein Blatt hat jetzt Falten. Beim gleichen Schütteln raschelt es bei mir leiser.",
        "MU.6.B.1.c|2|Acht Schritte mit dem Finger|Klopfe achtmal im gleichen Tempo. Jeder Schlag zählt als Achtelnote. Summe viermal «mm». Halte die Töne nacheinander 4, 2, 1 und 1 Schläge lang.|Stell dir vier Wege vor. Hier zählt die halbe Note vier Schläge. Die Viertelnote zählt zwei. Die beiden Achtelnoten zählen je einen.|Auf welchen Schlägen beginnt jeweils ein «mm»? Wie findest du den zweiten Anfang?|Ich beginne auf 1, 5, 7 und 8. Die halbe Note dauert hier vier Schläge. Darum beginnt der zweite Ton erst auf 5.|Drehe nur die Reihenfolge um. Summe zu 1 1 2 4. Tippe gleich schnell weiter.|Zähle die Anfänge mit. Ich starte auf 1, 2, 3 und 5. Der letzte Ton reicht von 5 bis 8.",
        "MU.5.A.1.c|3|Der Zug hält kurz|Denk an die Räder eines Zugs. Sprich zweimal «ta ta dum». Zähle still bis zwei für den Halt. Sprich dann zweimal «ta ta dum» etwas schneller.|Lass zwei Finger wie Räder rollen. Halte sie am Bahnhof an. Nach dem Halt rollen sie schneller.|Woran erkennst du deinen Zug nach dem Halt wieder? Woran merkst du, dass er schneller fährt?|Ich höre wieder zwei «ta» und ein «dum». Dieses kurze Muster ist mein Motiv. Es kommt jetzt in kürzeren Abständen.|Ändere nur das Tempo nach dem Halt. Der Zug fährt dort jetzt langsamer als am Anfang.|Vergleiche die beiden Fahrten. Bei mir dauern die letzten zwei «ta ta dum» nun länger als die ersten zwei. Das Motiv ist gleich geblieben.",
        "MU.4.B.1.2a|4|Wenn das Klatschen allein klingt|Zähle im Kopf zweimal bis vier. Sprich bei jedem Schlag «ta», ausser auf der Drei. Klatsche bei zwei und vier. Diese Betonung heisst Backbeat.|Zeige vier Plätze auf dem Tisch. Stell dir auf Platz zwei und vier je ein Paar Hände vor. Auf dem dritten Platz ist der Mund geschlossen.|Auf welchen Schlägen hörst du die Stimme und das Klatschen zusammen? Wo bleibt es ganz still?|Auf zwei und vier höre ich beides. Die Drei bleibt leer, weil dort die Stimme pausiert und ich die Hände still halte.|Verschiebe nur die Sprechpause in beiden Takten von drei auf zwei. Klatsche wie zuvor.|Auf zwei höre ich jetzt nur das Klatschen. Auf vier höre ich beides. Das erste Klatschen jedes Takts klingt also allein. Der Backbeat bleibt gleich.",
        "MU.1.B.1.1h|5|Ein Ton mit zwei Farben|Wähle einen bequemen Ton. Singe darauf leise «i» und wechsle fliessend zu «u». Halte dabei die Tonhöhe und die Lautstärke möglichst gleich.|Zeige mit der Hand eine waagrechte Linie für die Tonhöhe. Runde beim «u» die Lippen. Wo spürst du die Veränderung?|Welcher Laut klingt für dich heller? Wie verändert sich dein Mund beim Wechsel?|Für mich klingt das «u» dunkler. Meine Lippen werden rund und die Zunge bewegt sich. Dadurch ändert sich die Klangfarbe, auch wenn die Tonhöhe gleich bleibt.|Ersetze nur das «u» durch «a». Beginne wieder mit demselben leisen «i».|Vergleiche deine Mundbewegung und den Klang. Beim «a» öffne ich den Mund weiter als beim «u». Das «a» klingt für mich offener.",
        "MU.1.B.1.2g|6|Wer spielt wann den Bass?|Tippe acht gleichmässige Schläge. Rappe «Ich spiel heut den Bass» auf die ersten fünf, ein Wort pro Schlag. Betone «Ich». Tippe drei Schläge ohne Worte weiter. Wiederhole die Folge.|Schreib in Gedanken die fünf Wörter nebeneinander. Stell dir das betonte Wort besonders gross vor. Lass die drei Plätze danach frei.|Welche Frage beantwortet dein Rap besonders deutlich? Auf welchen Schlag fällt das Wort, das die Antwort gibt?|Ich höre eine Antwort auf «Wer spielt den Bass?» Das «Ich» fällt auf den ersten Schlag und sticht durch die Betonung hervor.|Verschiebe nur die Betonung von «Ich» auf «heut». Behalte die Wortfolge, das Tempo und die Pause von drei Schlägen bei.|Zähle beim Rappen mit. Auf dem dritten Schlag hebt sich «heut» ab. Jetzt passt der Satz besonders gut zur Frage «Wann spielst du den Bass?»",
        "BG.2.B.1.5a|1|Die hüpfende Spur|Sag «Hopp, hopp, hui». Tupfe bei jedem «Hopp» mit dem Stift aufs Papier. Lass ihn bei «hui» gleiten. Mach das dreimal.|Spiele es mit dem Finger vor. Zweimal landet er kurz. Dann saust er über den Tisch.|Wo siehst du auf dem Blatt, dass deine Hand lange in Bewegung war?|Bei mir folgt auf zwei Punkte ein Strich. Er ist lang, weil der Stift beim Gleiten auf dem Blatt blieb.|Sprich im gleichen Takt. Lass den Stift bei «hui» nur halb so weit gleiten.|Zeige auf beide Spuren. Bei mir blieben die zwei Punkte gleich. Jetzt ist der Strich kürzer.",
        "BG.2.C.1.1a|2|Das Versteck der Schnecke|Kritzle ein dichtes Gebüsch. Zeichne eine kleine Schnecke links davon. Zieh ihre Spur als eine Linie mitten durch den Busch.|Starte am Ende der Spur. Fahr mit dem Finger zurück zur Schnecke. Wo musst du raten?|An welcher Stelle verlierst du die Spur oder kannst ihr besonders gut folgen?|Am Rand sehe ich die Linie gut. Im Busch kreuzen so viele Striche die Spur, dass ich den Weg verliere.|Zeichne die Szene noch einmal. Ändere nur den Weg. Lass die Spur in einem Bogen am Busch vorbeilaufen.|Folge der Spur wieder rückwärts. Bei mir komme ich ohne Raten zur Schnecke. Jetzt kreuzt kein Zweig den Weg.",
        "BG.2.C.1.1b|3|Regen vor dem Fenster|Zeichne mit Bleistift ein Fenster mit zwei Scheiben. Zeichne gleich lange Regenstriche. Drücke links ganz leicht auf und rechts etwas fester.|Male am Rand zwei Probestriche nebeneinander. Halte den Stift gleich schräg und spüre den Druck in den Fingern.|Durch welche Scheibe wirkt der Regen auf dich kräftiger? Woran siehst du das?|Rechts wirkt der Regen für mich stärker. Mit mehr Druck hat die Mine dunklere Spuren hinterlassen.|Zeichne das Fenster noch einmal. Ändere nur den Druck auf der rechten Seite. Drücke dort so leicht auf wie links.|Vergleiche je einen Strich pro Scheibe. Bei mir sind jetzt beide hell. Der Unterschied im Regen ist fast verschwunden.",
        "BG.1.A.3.b|4|Ein Stern im Gedränge|Zeichne zwei gleiche Rahmen. Setze in jede Mitte einen Stern. Verteile acht kleine Kreuze im ersten Rahmen am Rand, im zweiten dicht um den Stern. Lass ihn ganz sichtbar.|Decke die Bilder mit der Hand ab. Gib sie kurz frei. Zeige darauf, wo dein Blick zuerst hängen bleibt.|Welches Bild gefällt dir als kniffliges Suchbild besser? Wie hilft die Anordnung beim Verstecken?|Ich wähle das zweite Bild. Die vielen kurzen Striche neben den Zacken machen es mir schwer, den Umriss des Sterns zu erkennen.|Kopiere das zweite Bild. Ändere nur die Form der acht Nachbarn. Setze kleine Kreise an die Plätze der Kreuze.|Schau die beiden Suchbilder kurz an. Bei mir fällt der Stern zwischen Kreisen eher auf, weil er als einzige Form Spitzen hat.",
        "BG.2.C.1.1d|5|Licht auf einer Dose|Zeichne eine Dose mit rundem Deckel. Schraffiere die Seite mit senkrechten Strichen. Lass links viel Platz zwischen ihnen und setze sie nach rechts immer enger. Drücke gleich stark.|Teste drei kleine Felder mit weitem, mittlerem und engem Abstand. Halte das Blatt eine Armlänge weg. Suche den hellsten Ton.|Wo scheint das Licht auf deine Dose zu fallen? Wie hast du den Schatten ohne festeren Druck erzeugt?|Links wirkt die Dose beleuchtet. Zwischen den Strichen bleibt viel Papier weiss. Am rechten Rand lassen die engen Striche eine dunkle Fläche entstehen.|Schraffiere eine zweite gleiche Dose. Kehre nur die Folge der Strichabstände um. Beginne links mit den engsten Strichen.|Halte die Bilder nebeneinander. Bei mir ist die helle Seite nach rechts gewandert. Die Striche selbst sind auf beiden Dosen gleich dunkel.",
        "BG.2.A.2.1d|6|Ein Knick am Bootsrand|Zeichne den Umriss deiner freien Hand und schau dabei nur auf die Hand. Wähle einen zufälligen Knick oder Bogen. Wiederhole ihn viermal als Zierstreifen an einem gezeichneten Boot.|Bilde mit zwei Fingern ein kleines Fenster. Schiebe es über die Zeichnung. Suche eine Stelle, die ohne den Rest der Hand eine neue Form ergibt.|An welchem Merkmal erkennst du den Fund aus der Handzeichnung im Zierstreifen wieder? Woran erinnert dich die Reihe?|Zwischen zwei Fingern ist mir ein schiefer Haken geraten. Weil sich seine Spitze viermal nach rechts neigt, sieht die Reihe für mich wie Wind über dem Wasser aus.|Zeichne dieselbe Reihe nochmals. Drehe nur das zweite Zeichen um eine halbe Umdrehung. Grösse und Abstände bleiben gleich.|Fahre die Reihe mit dem Blick ab. Bei mir unterbricht der umgedrehte Haken die Bewegung. An seinem kurzen gebogenen Ende erkenne ich die ursprüngliche Form.",
        "TTG.2.C.1.1a|1|Ein Weg für die Maus|Lege ein glattes Tuch und ein Frotteetuch nebeneinander. Dein Finger ist eine Maus. Lass sie über beide Tücher laufen.|Streich mit derselben Fingerkuppe über beide Stoffe. Spürst du kleine Schlingen?|Wo würdest du die Maus schlafen lassen? Wie fühlt sich der Stoff dort an?|Ich wähle das Frotteetuch. Die kleinen Schlingen fühlen sich weich an wie ein Fell.|Lass die Tücher liegen. Lege nur ein Blatt Papier über den Schlafplatz. Lass die Maus wieder dorthin laufen.|Spüre den Platz noch einmal. Bei mir ist er jetzt glatt. Die Schlingen liegen unter dem Papier.",
        "TTG.2.A.2.a|2|Ein Kissen für die Pfote|Nimm zwei gleich grosse Blätter Papier. Falte eines flach zusammen. Knülle das andere locker. Drücke sanft mit dem Finger auf beide Kissen.|Stell dir eine kleine Pfote vor. Setze sie auf jedes Kissen. Drücke beide Male etwa gleich stark.|Welches Kissen gibt unter der Pfote mehr nach? Was spürst du dabei?|Mein Finger sinkt im lockeren Knäuel tiefer ein. Zwischen den Falten ist Platz zum Zusammendrücken.|Knete nur den Papierknäuel zu einer festeren Kugel. Drücke dann wieder gleich sanft auf beide Kissen.|Vergleiche mit dem flachen Papier. Mein Knäuel gibt jetzt weniger nach als vorher. Die Falten liegen dichter beieinander.",
        "TTG.3.A.2.b|3|Eine Schwelle für die Bücher|Zeichne ein Regal und eine Leseecke auf Papier. Ein runder Stift ist die Rolle des Bücherwagens. Lege einen hohen Gummi als Stufe in den Weg. Rolle den Stift langsam vom Regal zur Leseecke.|Beobachte das Ende des Stifts von der Seite. Wo dreht es sich weiter? Wo hält es an?|Wo hilft die Rolle beim Transport der Bücher? An welcher Stelle müsstest du den Wagen anheben?|Auf dem ebenen Papier rollt der Stift leicht. Am hohen Rand des Gummis bleibt er hängen. Dort müsste ich die Bücher über die Stufe heben.|Versetze nur den Gummi neben die Strecke. Starte den Stift am selben Ort und rolle ihn gleich langsam.|Bleibt der Weg bis zur Leseecke frei? Mein Stift kommt nun ohne Anheben ans Ziel. So könnte ein Wagen die Bücher durch einen ebenen Gang bringen.",
        "TTG.1.B.1.2b|4|Ein Schild für den Bücherstand|Falte festes Papier in der Mitte zu einem Zeltdach. Schreibe mit Bleistift «Bücher» auf eine Seite. Vermute, ob das Schild allein steht und aus drei Schritten lesbar ist. Prüfe beides.|Zähle langsam bis fünf, ohne das Schild zu halten. Geh drei Schritte zurück. Welche Buchstaben erkennst du gut?|Welche deiner Vermutungen stimmt? Woran erkennst du, was du am Schild verbessern könntest?|Mein Schild steht von selbst. Beim Lesen verschmelzen die Punkte über dem ü. Ich möchte, dass man sie einzeln erkennt.|Radiere die beiden Punkte über dem ü aus und zeichne sie etwas weiter auseinander. Lass das Schild am selben Platz stehen.|Schau von derselben Stelle auf das Schild. Bei mir stehen die Punkte jetzt weiter auseinander. Ich erkenne beide und das Schild steht immer noch allein.",
        "TTG.2.B.1.2c|5|Eine Tasche für Spielkarten|Greife in eine Jackentasche. Zeichne eine Tasche für Spielkarten so gross wie deine Hand auf Papier. Markiere oben die Öffnung. Lege das Blatt hin und spiele den Griff mit deiner Hand nach.|Beobachte beim Griff in die Jackentasche die Richtung deiner Finger. Zeichne auf deinem Entwurf einen Pfeil für den Weg der Hand.|Wie unterscheidet sich die Richtung deines Griffs bei der Jacke und beim Entwurf? Wo musst du das Handgelenk drehen?|In die Jackentasche greife ich von der Seite. Bei der gezeichneten Tasche muss ich die Finger nach unten drehen, weil die Öffnung oben liegt.|Zeichne dieselbe Tasche erneut. Verlege nur die gleich lange Öffnung an die Seite deiner Schreibhand. Spiele den Griff nochmals nach.|Vergleiche die Richtung deiner Finger. Bei mir zeigt die Hand nun wie bei der Jacke von der Seite ins Fach. Ob die Karten darin halten, müsste ich an einer echten Tasche testen.",
        "TTG.2.B.1.3d|6|Zwei Fächer am Leseplatz|Baue eine Ablage für Stift und Gummi. Falte festen Karton längs zu einem L. Stelle ihn als Trennwand in eine offene Schachtel. Plane die Fächer so, dass du beides einzeln greifen kannst. Teste es.|Eine Seite des L liegt als Fuss flach auf dem Boden. Die andere steht aufrecht. Überlege, auf welcher Seite ein Gegenstand den Fuss festhalten kann.|Wie bleibt die Trennwand beim Herausnehmen stehen? Wo reicht der Platz für deine Finger noch nicht aus?|Der Gummi liegt auf dem Fuss der Wand und hält ihn fest. Im schmalen Stiftfach stosse ich beim Greifen an die Wand, weil meine Finger neben dem Stift kaum Platz haben.|Verschiebe nur die Trennwand eine Fingerbreite zum Gummi hin. Lass den Fuss auf derselben Seite und hole beide Dinge in derselben Reihenfolge heraus.|Beobachte die Wand bei beiden Griffen. Bei mir lässt sich der Stift jetzt greifen, ohne die Wand zu berühren. Auch den Gummi bekomme ich noch aus dem kleineren Fach.",
        "BS.3.B.1.1a|1|Ein Baum aus Fingern|Setz dich hin. Singe oder sage «Kern, Baum, Wind». Zeige mit einer Hand zu jedem Wort ein Bild.|Denk an eine Knospe. Sie ist erst klein und rund. Dann öffnet sie sich.|Woran siehst du an deinem Baum, wann der Wind kommt?|Meine Finger wachsen aus der Faust. Erst oben wippen sie. So sehe ich, wie der Wind die Äste bewegt.|Spiele die drei Wörter noch einmal. Nur der Wind ist jetzt ganz schwach.|Bleibt der Baum gleich gross? Bei mir zittern nur die Fingerspitzen.",
        "BS.1.B.1.1b|2|Vier Reifen, wie viele Hüpfer?|Setz dich an den Tisch. Male unten einen Kreis links, in der Mitte zwei nebeneinander und oben einen rechts. Hüpfe mit den Zeigefingern von unten nach oben. Pro Reihe gilt ein Hüpfer.|Dein linker Finger ist der linke Fuss. Stell dir vor, jeder Kreis ist eine Pfütze. Triff alle Pfützen einer Reihe gleichzeitig.|Wie viele Hüpfer brauchst du für die vier Kreise? Wo landen beide Finger zusammen?|Ich brauche drei Hüpfer. In der Mitte liegen zwei Kreise nebeneinander. Darum landen dort beide Finger auf einmal.|Male nur in der obersten Reihe einen Kreis links dazu. Hüpfe die Spur mit den Fingern noch einmal.|Zähle die Hüpfer und die Stellen mit zwei Fingern. Ich hüpfe wieder dreimal. Nun landen in der Mitte und oben beide Finger zusammen.",
        "BS.3.A.1.c|3|Das Zeichen des Roboters|Setz dich an den Tisch. Bilde mit der rechten Hand eine lockere Faust. Schiebe sie ein Stück vor. Halte den Arm dort ruhig und strecke erst jetzt den Zeigefinger aus.|Lege beim Halt die Ecke eines Blattes neben dein Handgelenk. So erkennst du, ob es beim Zeigen weiterwandert.|Was bewegt sich nach dem Halt noch? Woran merkst du, ob dein Arm mitrutscht?|Meine Fingerspitze wandert nach vorn. Mein Handgelenk bleibt am selben Ort, weil ich nur den Finger strecke.|Spiele den Roboter noch einmal. Strecke nach dem Halt diesmal nur den Daumen aus.|Vergleiche die Zeichen. Bei mir bleibt das Handgelenk wieder am Ziel. Diesmal zeigt der Daumen zur Seite und der Zeigefinger bleibt eingerollt.",
        "BS.2.A.1.2d|4|Die Blickrichtung der Turnfigur|Zeichne im Sitzen einen Pfeil auf einen Zettel. Die Spitze zeigt zu dir. Drehe den Zettel um seine Mitte zweimal je eine halbe Runde in dieselbe Richtung.|Die Spitze ist die Nase der Turnfigur. Stell dir vor, jemand sitzt dir am Tisch gegenüber. Wen schaut die Figur gerade an?|Wohin schaut die Figur nach jeder halben Drehung? Wie weit hat sie sich insgesamt gedreht?|Erst schaut sie von mir weg, dann wieder zu mir. Zwei halbe Drehungen in dieselbe Richtung ergeben eine ganze Drehung.|Starte wieder mit der Spitze zu dir. Ändere nur bei der zweiten halben Drehung die Drehrichtung.|Vergleiche den Weg und das Ziel der Spitze. Sie zeigt wieder zu mir. Diesmal kehrt sie auf demselben Halbkreis zurück, statt den Kreis zu vollenden.",
        "BS.4.A.1.e|5|Ein Punkt an der Linie|Male im Sitzen ein Feld. Die Linie zählt mit. Lege einen Papierball knapp ausserhalb hin. Dein Team hat dafür einen Punkt erhalten. Bei einem Aus verfällt der Punkt und das andere Team bekommt den Ball.|Schau von oben. Könntest du zwischen Ball und Linie einen Strich ziehen, ohne eines von beiden zu berühren?|Was siehst du am Rand? Spiele beide Teams. Wie meldest du den eigenen Fehler und wie reagiert die Gegenseite?|«Zwischen Ball und Linie ist noch Platz. Unser Ball war im Aus. Wir geben den Punkt zurück.» «Danke für den Hinweis. Wir übernehmen den Ball.»|Verschiebe nur den Papierball, bis er die Linie gerade berührt. Spiele beide Rollen nochmals.|Prüfe den Abstand. «Der Ball berührt die Linie. Er ist noch im Feld.» «Stimmt, die Linie zählt mit. Euer Punkt bleibt.»",
        "BS.4.B.1.1e|6|Zwei Kontakte auf dem Y|Zeichne im Sitzen ein Y. Der Ball kommt von unten zur Mitte. Oben warten zwei Mitspieler. Sperre den linken Ast mit einem Stift. Spiele mit dem Finger genau zwei Kontakte. Der zweite ist ein Pass.|Tippe in der Mitte für die Annahme. Hebe den Finger kurz ab. Beim nächsten Aufsetzen ziehst du den Pass in einem Zug zum Ziel.|Wohin hast du den Pass gespielt? Welche zusätzliche Bewegung würde einen dritten Kontakt nötig machen?|Ich nehme in der Mitte an und passe nach rechts, weil links der Stift liegt. Tippe ich den Ball nach der Annahme nochmals an, wäre der Pass schon Kontakt drei.|Lege nur den Stift auf den rechten Ast des Y. Spiele die Szene erneut.|Zähle jedes Aufsetzen. Bei mir ist die Annahme der erste Kontakt und der Pass nach links der zweite. Der linke Weg ist jetzt frei.",
    ]
}

public struct Erklärversuch: Equatable, Sendable {
    public enum Schritt: Int, Sendable, CaseIterable {
        case start, beispiel, selbst, vergleich
    }
    public let karte: Erklärkarte
    public private(set) var schritt = Schritt.start
    public private(set) var mitHilfe = false
    public init(_ karte: Erklärkarte) { self.karte = karte }

    public var titel: String {
        switch schritt {
        case .start: karte.praktisch ? "Probiere es aus" : "Was weisst du noch?"
        case .beispiel: "Ein Beispiel"
        case .selbst: karte.praktisch ? "Ändere eine Sache" : "Jetzt ohne Beispiel"
        case .vergleich: "Vergleiche selbst"
        }
    }

    public var taste: String {
        switch schritt {
        case .start: "Beispiel ansehen"
        case .beispiel: karte.praktisch ? "Etwas ändern" : "Beispiel verdecken"
        case .selbst: "Selbst vergleichen"
        case .vergleich: "Noch einmal von vorn"
        }
    }

    /// Vorlesen und Bildschirm nutzen stets denselben Ausschnitt.
    public var zeilen: [String] {
        switch schritt {
        case .start:
            var teile = [karte.einstieg]
            if karte.praktisch { teile.append(karte.frage) }
            if mitHilfe { teile.append(karte.hilfe) }
            return teile
        case .beispiel: return [karte.beispiel, karte.frage]
        case .selbst: return [karte.weiter]
        case .vergleich:
            return [karte.weiter, karte.vergleich] + (karte.praktisch ? [] : [karte.beispiel])
        }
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
    public mutating func helfen() {
        if schritt == .start { mitHilfe = true }
    }
    public mutating func weiter(von vorher: Schritt) {
        guard schritt == vorher else { return }
        switch schritt {
        case .start: schritt = .beispiel
        case .beispiel: schritt = .selbst
        case .selbst: schritt = .vergleich
        case .vergleich: self = Self(karte)
        }
    }
    public mutating func zurück() {
        guard let vor = Schritt(rawValue: schritt.rawValue - 1) else { return }
        schritt = vor
    }
}
