import Foundation

/// Jahresblick für genau ein Fach der aktuellen Stufe und des aktuellen
/// Kantons. Keine Punkte, keine automatische Bewertung der praktischen Arbeit.
public struct Jahresbilanz: Sendable {
    public enum Empfehlung: Sendable, Equatable {
        case beginnen, eingabePrüfen, neuerVersuch, zeitOffen, nachPause, abwechseln
    }

    public struct Abschnitt: Sendable, Identifiable {
        public var id: String { ziel.id }
        public let ziel: Lernpfad.Abschnitt
        public let frage: Modulfrage
        public let letzte: Lernreise.Antwort?
        /// Nur dieselbe Tätigkeit im selben Fach und Jahr. Kein Wechsel der Sprache.
        public let ausAnderemKanton: Lernreise.Antwort?
        public let abgaben: Int
        public let mitTipp: Int
        public let passendMitTipp: Int
        public let passendOhneKartentipp: Int
        public let varianten: Int
        public let letzteWarNeu: Bool
        public let abstand: Int64?
        public let empfehlung: Empfehlung
        public let schonGezeigt: Bool

        public var grund: String {
            switch empfehlung {
            case .beginnen: "Hier gibt es für diesen Kanton noch keine bestätigte Wahl."
            case .eingabePrüfen: "Deine letzte Wahl passte noch nicht. Vergleiche die Frage mit deiner Eingabe."
            case .neuerVersuch: "Beim letzten Mal war ein Tipp offen. Probiere den nächsten Auftrag zuerst selbst."
            case .zeitOffen: "Du kannst wieder üben. Der Zeitabstand ist unklar."
            case .nachPause: "Seit deiner letzten Wahl ist laut Geräteuhr mindestens ein Tag vergangen."
            case .abwechseln: "Du kannst gleich weiterüben oder nach einer Pause wiederkommen."
            }
        }
        public var hinweis: String {
            guard let letzte else { return "Noch keine bestätigte Wahl im Modultest." }
            var satz = letzte.passt ? "Die letzte Wahl passte." : "Die letzte Wahl passte noch nicht."
            satz += letzte.mitTipp ? " Der Kartentipp war offen." : " Der Kartentipp blieb zu."
            if letzte.tonAngefordert { satz += " Vorlesen wurde angefragt." }
            if abgaben > 1 {
                satz += letzteWarNeu ? " Das war hier die erste bestätigte Wahl zu dieser Frage." : " Zu dieser Frage hast du hier schon früher eine Wahl bestätigt."
                if let abstand {
                    satz += abstand >= 86_400 ? " Mindestens ein Tag Abstand laut Geräteuhr." :
                        " Weniger als ein Tag Abstand laut Geräteuhr."
                } else { satz += " Der Zeitabstand ist unklar." }
            }
            return satz
        }

        fileprivate var priorität: Int {
            switch empfehlung {
            case .eingabePrüfen, .neuerVersuch: 0
            case .nachPause: 1
            case .beginnen: 2
            case .zeitOffen: 3
            case .abwechseln: 4
            }
        }

        fileprivate init?(ziel: Lernpfad.Abschnitt, versuche: [(Int, Lernreise.Antwort)],
                          beginn: Int, jetzt: Int64, anderswo: Lernreise.Antwort?) {
            let paar = Modulfrage.paar(ziel.id)
            guard paar.count == 2 else { return nil }
            let (index, letzte) = versuche.last.map { ($0.0, Optional($0.1)) } ?? (-1, nil)
            let fragen = Set(versuche.map { $0.1.karte.id })
            // Bei einem Umzug zuerst die andere Variante wählen. Die Zählung
            // im neuen Kanton beginnt trotzdem mit dessen eigenen Abgaben.
            let frage = paar[(letzte ?? anderswo)?.karte.id == paar[0].id ? 1 : 0]
            self.ausAnderemKanton = anderswo
            self.ziel = ziel
            self.frage = frage
            self.letzte = letzte
            self.abgaben = versuche.count
            self.mitTipp = versuche.filter { $0.1.mitTipp }.count
            self.passendMitTipp = versuche.filter { $0.1.mitTipp && $0.1.passt }.count
            self.passendOhneKartentipp = versuche.filter { !$0.1.mitTipp && $0.1.passt }.count
            self.varianten = fragen.count
            self.schonGezeigt = fragen.contains(frage.id)
            self.letzteWarNeu = letzte.map { a in !versuche.dropLast().contains { $0.1.karte.id == a.karte.id } } ?? false
            if let davor = versuche.dropLast().last, davor.0 >= beginn, let letzte {
                abstand = letzte.zeit - davor.1.zeit
            } else { abstand = nil }
            if let letzte {
                if !letzte.passt { empfehlung = .eingabePrüfen }
                else if letzte.mitTipp { empfehlung = .neuerVersuch }
                else if index < beginn { empfehlung = .zeitOffen }
                else if jetzt - letzte.zeit >= 86_400 { empfehlung = .nachPause }
                else { empfehlung = .abwechseln }
            } else { empfehlung = .beginnen }
        }
    }

    public let pfad: Lernpfad
    public let abschnitte: [Abschnitt]
    public let notizen: [Kapitelnotiz]
    public let pause: Lernreise.Runde?
    public let start: Lernreise.Aktion
    public let vorschlag: Abschnitt

    public init?(heft: Lernreise, fach: Reisefach,
                 jetzt: Int64 = Int64(Date().timeIntervalSince1970), uhrUnsicher: Bool = false) {
        guard let pfad = Lernpfad(fach: fach, stufe: heft.stufe, kanton: heft.kanton) else { return nil }
        var nachID = [String: [(Int, Lernreise.Antwort)]]()
        var anderswo = [String: Lernreise.Antwort]()
        for (i, a) in heft.verlauf.enumerated() where a.karte.fach == fach && a.karte.stufe == heft.stufe {
            if let frage = Modulfrage.finden(a.karte.id) {
                if a.kanton == heft.kanton {
                    nachID[frage.abschnitt, default: []].append((i, a))
                } else {
                    anderswo[frage.abschnitt] = a
                }
            }
        }
        let beginn = Lernkompass.zeitbeginn(heft, jetzt: jetzt, unsicher: uhrUnsicher)
        let teile = pfad.abschnitte.compactMap { ziel in
            Abschnitt(ziel: ziel, versuche: nachID[ziel.id, default: []], beginn: beginn, jetzt: jetzt, anderswo: anderswo[ziel.id])
        }
        guard teile.count == pfad.abschnitte.count, (1...4).contains(teile.count) else { return nil }
        // Die Modulrunde enthält jeden Abschnitt einmal. Bei gleicher Priorität
        // zuerst den am längsten nicht bearbeiteten Abschnitt anbieten.
        let geordnet = teile.sorted {
            ($0.priorität, nachID[$0.id]?.last?.0 ?? -1) < ($1.priorität, nachID[$1.id]?.last?.0 ?? -1)
        }
        guard let erste = geordnet.first else { return nil }
        self.abschnitte = teile
        self.pfad = pfad
        self.notizen = heft.kapitelnotizen.filter {
            $0.kanton == heft.kanton && $0.aufgabe.fach == fach && $0.aufgabe.stufe == heft.stufe
        }
        self.pause = heft.modulpause(fach)
        self.vorschlag = erste
        if let pause { self.start = .fortsetzen(pause.nummer) }
        else { self.start = .modultestV1(fach, geordnet.map { $0.frage.id }) }
    }

    public func einzelfrage(_ id: String) -> Lernreise.Aktion? {
        guard pause == nil, let ziel = abschnitte.first(where: { $0.id == id }) else { return nil }
        return .modultestV1(pfad.fach, [ziel.frage.id])
    }
}
