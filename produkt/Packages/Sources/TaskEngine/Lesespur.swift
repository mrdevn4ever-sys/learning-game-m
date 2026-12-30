import Foundation

/// Zuordnung selbst formulierter Textstellen zu möglichen Lesarten. Die
/// Rückmeldung erklärt nur die hinterlegte Verbindung. Andere Deutungen und
/// die freie Begründung bleiben offen.
public struct Lesespur: Sendable, Equatable {
    public struct Lesart: Equatable, Sendable {
        public let gedanke: String
        public let belege: [Int: String]
        public let tipp: String
    }
    public struct Wahl: Sendable, Equatable {
        public let idee, absatz: Int
        public init(_ idee: Int, _ absatz: Int) { self.idee = idee; self.absatz = absatz }
    }
    public enum Vergleich: Equatable, Sendable {
        case andereIdee, offen(String), zwei(String, String)
        public var text: String {
            switch self {
            case .andereIdee: "Du hast zweimal dieselbe Idee. Suche für die zweite Spur eine andere Erklärung."
            case .offen(let hinweis): hinweis
            case .zwei(let a, let b): "Für beide Ideen gibt es eine Spur. " + a + " " + b + " Welche Stelle lässt mehr als eine Erklärung zu?"
            }
        }
    }
    public let titel, frage: String
    public let absätze: [String]
    public let ideen: [Lesart]
    public let weiter: String
    fileprivate let doppelstelle: Doppelstelle

    /// Die Stelle stammt aus der Geschichte. Die möglichen Fortsetzungen
    /// sind erfunden und dürfen nicht als zusätzliche Belege zählen.
    fileprivate struct Doppelstelle: Equatable, Sendable {
        let zitat: String
        let deutungen: [Int: String]
        let varianten: [Zusatz]
        let auftrag: String
    }

    fileprivate struct Zusatz: Equatable, Sendable {
        let satz: String
        let idee: Int?
        let gedanke: String
    }

    public struct Blickwechsel: Equatable, Sendable {
        public let abschnitt: Int
        public let zitat: String
        public let deutungen: [String]
        public let antworten: [String]
        public let auftrag: String
        fileprivate let reihenfolge: [Int]
        fileprivate let varianten: [Zusatz]

        public var sätze: [String] { varianten.map(\.satz) }

        /// Die Wahl bezieht sich auf die Reihenfolge des Kindes. Nur der
        /// neue Satz wird besprochen, nie eine frei formulierte Begründung.
        public func rückfrage(satz: Int, wahl: Int) -> String? {
            guard varianten.indices.contains(satz), antworten.indices.contains(wahl) else { return nil }
            let zusatz = varianten[satz]
            let gewählt = reihenfolge.indices.contains(wahl) ? reihenfolge[wahl] : nil
            let frage: String
            if gewählt == zusatz.idee {
                frage = gewählt == nil
                    ? "Welches Wort könntest du ergänzen, damit eine Idee stärker wird?"
                    : "Wie könnte die andere Idee trotzdem mitspielen?"
            } else if zusatz.idee == nil {
                frage = "Welches Wort aus dem neuen Satz hilft dir bei deiner Wahl? Oder bleibt der Grund offen?"
            } else if gewählt == nil {
                frage = "Was ist neu? Welches Detail könnte für eine der beiden Ideen sprechen? Was bleibt offen?"
            } else {
                frage = "Was ist neu? Erzähle, wie dieses Detail zu deiner Idee passt. Was spricht für die andere?"
            }
            return zusatz.gedanke + " " + frage
        }
    }

    private func gemeinsameStelle(_ a: Wahl, _ b: Wahl) -> Bool {
        a.idee != b.idee && a.absatz == b.absatz && absätze.indices.contains(a.absatz)
            && absätze[a.absatz].contains(doppelstelle.zitat)
            && doppelstelle.deutungen[a.idee] != nil && doppelstelle.deutungen[b.idee] != nil
    }

    public func blickwechsel(_ a: Wahl, _ b: Wahl) -> Blickwechsel? {
        guard let ergebnis = vergleichen(a, b), ergebnis != .andereIdee,
              let i = absätze.firstIndex(where: { $0.contains(doppelstelle.zitat) }),
              let erste = doppelstelle.deutungen[a.idee],
              let zweite = doppelstelle.deutungen[b.idee] else { return nil }
        if case .offen = ergebnis, !gemeinsameStelle(a, b) { return nil }
        return Blickwechsel(abschnitt: i + 1, zitat: doppelstelle.zitat,
                            deutungen: [erste, zweite],
                            antworten: [ideen[a.idee].gedanke, ideen[b.idee].gedanke, "Der neue Satz lässt beides offen."],
                            auftrag: doppelstelle.auftrag, reihenfolge: [a.idee, b.idee],
                            varianten: doppelstelle.varianten)
    }

    public func vergleichen(_ a: Wahl, _ b: Wahl) -> Vergleich? {
        guard [a, b].allSatisfy({ ideen.indices.contains($0.idee) && absätze.indices.contains($0.absatz) }) else { return nil }
        if a.idee == b.idee { return .andereIdee }
        if gemeinsameStelle(a, b) {
            return .offen("Du hast für beide Ideen dieselbe Stelle gefunden. Sie lässt mehrere Deutungen zu. Was steht dort genau? Was vermutest du? Suche für jede Idee noch einen Hinweis im Text.")
        }
        guard let erste = ideen[a.idee].belege[a.absatz] else {
            return .offen("Erste Spur · " + ideen[a.idee].tipp)
        }
        guard let zweite = ideen[b.idee].belege[b.absatz] else {
            return .offen("Zweite Spur · " + ideen[b.idee].tipp)
        }
        return .zwei(erste, zweite)
    }

    public static func für(_ klasse: Int) -> Self? {
        guard (1...6).contains(klasse) else { return nil }
        return geschichten[(klasse - 1) / 2]
    }

    private static let geschichten = [
        Self(titel: "Die grüne Schale", frage: "Warum geht Pip zum Fenster?",
             absätze: [
                "Pip ist eine kleine Katze. Sie schleckt die leere grüne Schale aus. Dann schnuppert sie.",
                "Am Fenster steht ein Teller mit Fisch. Der Duft zieht bis zur Schale.",
                "Vor dem Fenster raschelt es. Ein Blatt tanzt auf und ab. Pip spitzt die Ohren und geht zum Fenster."
             ], ideen: [
                Lesart(gedanke: "Pip möchte fressen.",
                       belege: [0: "Pip schleckt die leere Schale aus. Vielleicht hat sie noch Hunger.", 1: "Der Fisch am Fenster duftet bis zu Pip."],
                       tipp: "Suche die Schale oder den Fisch. Wie könnte der Duft helfen?"),
                Lesart(gedanke: "Pip will auf das Dach.",
                       belege: [:], tipp: "Wie käme Pip aufs Dach? Der Text verrät darüber nichts. Erfinde eine Zeile, die deine Idee stützt, oder suche eine andere Idee."),
                Lesart(gedanke: "Pip will wissen, was raschelt.",
                       belege: [2: "Pip spitzt die Ohren, als es draussen raschelt."],
                       tipp: "Finde die Stelle mit Pips Ohren. Was hört sie?")
             ], weiter: "Spiele Pip zweimal. Zeige erst mit der Nase und dann mit den Ohren, was Pip anlockt.",
             doppelstelle: Doppelstelle(
                zitat: "Pip spitzt die Ohren und geht zum Fenster.",
                deutungen: [
                    0: "Pip geht zum Fenster. Dort steht der Fisch. Vielleicht lockt sie sein Duft.",
                    2: "Pip spitzt die Ohren. Vielleicht sucht sie das raschelnde Blatt."
                ],
                varianten: [
                    Zusatz(satz: "Mit der Pfote tippt sie gegen die Scheibe, genau dort, wo das Blatt tanzt.", idee: 2,
                           gedanke: "Die Pfote folgt dem Blatt. Pip scheint ihm nachzujagen."),
                    Zusatz(satz: "Ein Sonnenstrahl fällt auf Pips Rücken.", idee: nil,
                           gedanke: "Die Sonne scheint auf Pip. Wir sehen noch nicht, wohin sie schaut."),
                    Zusatz(satz: "Pip leckt sich das Maul und streckt die Nase zum Teller.", idee: 0,
                           gedanke: "Die Nase zeigt zum Teller. Vielleicht möchte Pip den Fisch kosten.")
                ],
                auftrag: "Zeige mit dem Kopf, was Pip tut. Lass jemanden raten, was Pip will. Was könnte Pip noch tun?")),
        Self(titel: "Der schiefe Turm", frage: "Warum lässt Noa den Turm stehen?",
             absätze: [
                "Noch fünf Minuten bis zum Aufräumen. Noa drückt den letzten Holzklotz auf das Dach. Jedes Mal, wenn jemand an den Tisch stösst, wackelt der Turm.",
                "«Mein Bruder kommt mich abholen. Er hat gesagt, so hoch schaffe ich es nie.» Noa stellt ein Schild vor den Turm. Darauf steht «Bitte stehen lassen».",
                "Vom Nachbartisch ruft Kim, dass noch ein Platz für den Bahnhof fehlt. Genau zwischen Turm und Lampe würde der Zug hindurchpassen. Noa schiebt die Lampe zur Seite und legt zwei Schienen an den Turm.",
                "Die Tür geht auf. Noa greift nach dem Schild, schaut zur Tür und lässt es doch stehen. Als die anderen gehen, steht der Turm noch immer da."
             ], ideen: [
                Lesart(gedanke: "Noa hat das Aufräumen völlig vergessen.", belege: [:],
                       tipp: "Das Schild ist eine bewusste Bitte. Wo steht etwas über Vergessen? Überlege, welche Idee du genauer belegen kannst."),
                Lesart(gedanke: "Noa will dem Bruder den hohen Turm zeigen.",
                       belege: [1: "Der Bruder zweifelte an der Höhe. Das Schild soll den Turm bis zu seiner Ankunft schützen.",
                                3: "Noa schaut zur Tür und lässt den Turm weiter stehen. Zur Abholung wurde der Bruder erwartet."],
                       tipp: "Suche den Satz über die Abholung. Wer hat Noa den Bau nicht zugetraut?"),
                Lesart(gedanke: "Der Turm soll Teil des Bahnhofs werden.",
                       belege: [2: "Noa macht Platz und legt die Schienen bis an den Turm. Das passt zu Kims Idee."],
                       tipp: "Schau nach, was Noa nach Kims Ruf mit der Lampe macht.")
             ], weiter: "Schreibe zwei verschiedene nächste Sätze. In einem kommt der Bruder herein. Im anderen bekommt Kim eine Antwort.",
             doppelstelle: Doppelstelle(
                zitat: "Noa greift nach dem Schild, schaut zur Tür und lässt es doch stehen.",
                deutungen: [
                    1: "Vielleicht wartet Noa auf den Bruder und lässt das Schild stehen, bis er den Turm sieht.",
                    2: "Das Schild schützt auch den künftigen Bahnhof. Vielleicht denkt Noa jetzt an Kims Plan."
                ],
                varianten: [
                    Zusatz(satz: "Auf dem Gang klappern Schritte.", idee: nil,
                           gedanke: "Man hört Schritte. Wer kommt und warum Noa das Schild stehen lässt, wissen wir noch nicht."),
                    Zusatz(satz: "Noa malt eine kleine Lok unter die Bitte auf dem Schild.", idee: 2,
                           gedanke: "Die Lok neben der Bitte verbindet den Turm mit den Schienen und Kims Bahnhof."),
                    Zusatz(satz: "Noa stellt sich vor, wie der Bruder die Klötze bis zur Spitze zählen wird.", idee: 1,
                           gedanke: "Noa denkt an den Bruder und an die Höhe. Vielleicht soll er selbst nachzählen.")
                ],
                auftrag: "Erfinde einen Satz, in dem Noa beides wichtig ist. Woran könnte Kim das merken?")),
        Self(titel: "Der letzte Platz im Boot", frage: "Warum gibt Sam den eigenen Platz ab?",
             absätze: [
                "Am Steg lagen die Boote dicht nebeneinander. Vor einer Woche hatte Sam als Erste den Namen auf die Liste für die Nachtfahrt gesetzt. Jetzt hielt sie die Karte so fest, dass ihre Finger einen hellen Rand in den Karton drückten. Unter dem Steg schlug das Wasser gegen die Pfosten.",
                "Neben der Liste stand Nel. «Morgen ziehen wir weg. Ich hätte die Insel so gern einmal von der anderen Seite gesehen.» Sie schob ihre Hände in die Taschen. Sam wusste, wie lange Nel schon die Lichter auf der Insel zeichnete. Sogar die winzigen Fenster am Bootshaus fehlten auf keinem Bild.",
                "Das erste Boot löste sich vom Steg und kippte kurz zur Seite. Sam ging einen Schritt zurück. Sie erinnerte sich an den kalten See im Frühling, an den verlorenen Schuh und an die Hand, die sie damals aus dem Wasser gezogen hatte. Sie atmete langsam aus.",
                "«Du brauchst die Rückseite noch für deine Zeichnung», sagte Sam und drückte Nel die Karte in die Hand. Als Nel an Bord stieg, hob Sam den Arm zum Gruss. Sie liess ihn erst sinken, als das letzte Licht hinter der Insel verschwand.",
                "Am nächsten Morgen, lange vor dem Frühstück, sass Sam auf dem Steg. Das Wasser war glatt. In ihrem Heft stand nur ein Satz. «Bei Tageslicht möchte ich es einmal versuchen.»"
             ], ideen: [
                Lesart(gedanke: "Sam möchte Nel vor dem Umzug einen Wunsch erfüllen.",
                       belege: [1: "Nel zieht weg und wünscht sich den Blick auf die Insel. Sam kennt die Zeichnungen.",
                                3: "Bei der Übergabe spricht Sam ausdrücklich über die fehlende Ansicht für Nels Zeichnung."],
                       tipp: "Wo werden Nels Wunsch oder ihre Bilder erwähnt? Prüfe, wie Sams Bemerkung dazu passt."),
                Lesart(gedanke: "Sam ist beim Gedanken an die Fahrt unsicher.",
                       belege: [0: "Die fest umklammerte Karte kann auf Anspannung hindeuten. Sie allein beweist keine Angst.",
                                2: "Beim Kippen des Boots weicht Sam zurück und erinnert sich daran, wie sie aus dem See gezogen wurde.",
                                4: "Sam würde es lieber bei Tageslicht versuchen. Das lässt Zweifel an der Nachtfahrt vermuten."],
                       tipp: "Suche eine körperliche Reaktion auf das Boot oder Sams eigenen Satz am Morgen."),
                Lesart(gedanke: "Sam weiss, dass die Fahrt abgesagt wurde.", belege: [:],
                       tipp: "Beachte, was nach der Übergabe passiert. Nel steigt ein und das Boot fährt los. Das spricht gegen eine Absage.")
             ], weiter: "Verfasse einen Eintrag für Sams Heft. Verbinde beide Deutungen mit je einem Textdetail und nenne eine Stelle, die mehrere Erklärungen zulässt. Was verändert sich, wenn du den letzten Absatz weglässt?",
             doppelstelle: Doppelstelle(
                zitat: "Sie atmete langsam aus.",
                deutungen: [
                    0: "Vielleicht hat Sam gerade einen Weg gefunden, Nel ihren Wunsch zu erfüllen. Das könnte sie erleichtern.",
                    1: "Vielleicht beruhigt Sam sich nach der Erinnerung an den kalten See. Daran könnte das Ausatmen liegen."
                ],
                varianten: [
                    Zusatz(satz: "Schon sah Sam vor sich, wie Nel endlich die fehlende Seite der Insel zeichnete.", idee: 0,
                           gedanke: "Sam stellt sich Nels Bild vor. Die Karte könnte Nel zu genau diesem Blick verhelfen."),
                    Zusatz(satz: "Erst als Sam sich vom schwankenden Boot abwandte, hörten ihre Hände auf zu zittern.", idee: 1,
                           gedanke: "Das Zittern lässt nach, als Sam wegschaut. Das spricht für Anspannung beim Anblick des Boots."),
                    Zusatz(satz: "Vom anderen Ufer blinkte dreimal ein Licht.", idee: nil,
                           gedanke: "Das Licht ist ein neues Detail der Umgebung. Wie Sam darauf reagiert, erfahren wir nicht.")
                ],
                auftrag: "Schreibe Sams Gedanken so auf, dass beide Gründe zusammenpassen. Welche Wörter hast du ergänzt? Was ist im Text belegt?"))
    ]
}

/// Formale Beobachtungen und Fragen zur eigenen Überarbeitung. Der Inhalt
/// wird weder bewertet noch für einen Leistungsnachweis gespeichert.
public enum Schreibplan {
    public static func prüfen(_ text: String) -> [String] {
        let zeilen = text.components(separatedBy: "\n").map {
            $0.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        }
        let fragen = [
            ("Meinung", "Was möchtest du behaupten? Schreibe es in die erste Zeile.", "Kann jemand anderer Meinung sein?"),
            ("Grund", "Warum denkst du so? Ergänze die zweite Zeile.", "Stützt dieser Grund deine Meinung? Prüfe die Verbindung mit «weil»."),
            ("Beispiel", "Nenne in der dritten Zeile eine konkrete Situation.", "Woran kann man den Grund in deinem Beispiel erkennen?")
        ]
        var result = [String]()
        for (i, (titel, leer, frage)) in fragen.enumerated() {
            let anfang = titel + " · "
            if !zeilen.indices.contains(i) || !zeilen[i].contains(where: { $0.isLetter }) {
                result.append(anfang + leer)
            } else if zeilen.prefix(i).contains(where: { $0.lowercased() == zeilen[i].lowercased() }) {
                result.append(anfang + "Dieser Wortlaut kam oben schon vor. " + frage)
            } else {
                result.append(anfang + frage)
            }
        }
        if zeilen.dropFirst(3).contains(where: { !$0.isEmpty }) {
            result.append("Die drei Fragen beziehen sich auf die ersten drei Zeilen. Lies auch die weiteren Zeilen noch einmal.")
        }
        return result
    }
}
