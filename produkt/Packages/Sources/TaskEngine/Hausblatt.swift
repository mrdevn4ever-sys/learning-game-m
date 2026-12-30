import Foundation

/// Ein freiwillig gesichertes Arbeitsblatt. Es ist von den Lernereignissen
/// getrennt und wird nie in das Reisebuch oder seinen Bericht übernommen.
public struct Hausblatt: Codable, Sendable, Equatable {
    public let kanton: Reisekanton
    public let klasse: Int
    public var auftrag = "" {
        didSet {
            guard auftrag != oldValue else { return }
            // Die Auswahl gehört zum bisherigen Auftrag. Die beiden eigenen
            // Fassungen, die Skizze und eine unabhängige Textaufgabe bleiben.
            schlüssel = nil
            thema = nil
            if sachweg?.eigene == true { sachweg = nil }
        }
    }
    public var sachweg: Sachweg?
    public var weg = ""
    public var fassung = ""
    public var skizze: Data?
    public var schlüssel: Auftragswort?
    public var thema: String?

    public init(kanton: Reisekanton, klasse: Int) {
        self.kanton = kanton
        self.klasse = klasse
    }

    public var leer: Bool {
        sachweg == nil && skizze == nil && [auftrag, weg, fassung].allSatisfy {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    /// Das freie Blatt besitzt keine Zuordnung zu einer bestimmten Übung.
    /// Nur eine ausdrücklich gewählte Fassung darf in ein Tagesziel gelangen.
    /// Das gespeicherte Blatt und die Prüfung des Bildprofils bleiben bei der Ablage.
    public func tageskopie(neueFassung: Bool, ort: Reisekanton, stufe: Int) -> String? {
        guard kanton == ort, klasse == stufe, auftrag == "Schreibheft",
              skizze == nil, schlüssel == nil, thema == nil, sachweg == nil,
              hinweis == nil else { return nil }
        let text = neueFassung ? fassung : weg
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        return text
    }

    /// Zurückgenommene Striche gehören nur zur offenen Zeichenfläche.
    /// Ein Blattwechsel kann sie auch bei unverändertem Speicherstand verlieren.
    public struct Entwurfsschutz: Equatable, Sendable {
        public let geändert: Bool
        public let wiederherstellbar: Bool
        public var rückfrage: Bool { geändert || wiederherstellbar }

        public var erklärung: String {
            let striche = "Zurückgenommene Striche gehen verloren. Mit «Abbrechen» kannst du sie noch wiederherstellen."
            if !geändert && wiederherstellbar { return striche }
            let text = "Ungespeicherte Änderungen gehen verloren. Ein gespeichertes Blatt bleibt auf dem Gerät."
            return wiederherstellbar ? text + " " + striche : text
        }
    }

    public func schutz(gegenüber ursprung: Hausblatt, wiederherstellbar: Bool) -> Entwurfsschutz {
        Entwurfsschutz(geändert: ursprung != self && (!ursprung.leer || !leer),
                       wiederherstellbar: wiederherstellbar)
    }

    /// Die gesprochenen Anstösse verwenden nur feste Texte. Weder der
    /// Wortlaut noch die Striche werden erkannt, beurteilt oder vorgelesen.
    public struct Erklärhilfe: Hashable, Sendable {
        public enum Form: Hashable, Sendable { case text, skizze, zusammen }
        public let form: Form
        public let wort: Auftragswort?
        let anfang: Bool

        public var einstieg: String {
            switch form {
            case .text:
                anfang ? "Lies deinen Weg vor. Was hast du zuerst gemacht?"
                       : "Lies deinen Weg. Welcher Schritt hilft jemandem, ihn nachzumachen?"
            case .skizze:
                anfang ? "Zeige auf eine Stelle in deiner Skizze. Was sieht man dort?"
                       : "Zeige auf die wichtigste Stelle deiner Skizze. Was bedeutet sie für die Aufgabe?"
            case .zusammen:
                anfang ? "Lies deinen Text und zeige auf die passende Stelle im Bild."
                       : "Verbinde einen Satz aus deinem Text mit der Skizze. Was zeigt das Bild zusätzlich?"
            }
        }

        public var frage: String {
            switch wort {
            case .nennen: anfang ? "Was gehört dazu?" : "Woran erkennst du, dass jedes Beispiel zur Gruppe gehört?"
            case .beschreiben: anfang ? "Wo ist das genau?" : "Welche Angabe braucht jemand, der die Sache nicht sieht?"
            case .erklären: anfang ? "Was passiert danach?" : "Wie führt der erste Schritt zum nächsten?"
            case .begründen: anfang ? "Warum denkst du das?" : "Welche Beobachtung stützt deine Meinung?"
            case .vergleichen: anfang ? "Was ist gleich? Was ist anders?" : "Welche Eigenschaft prüfst du bei beiden Dingen?"
            case .ordnen: anfang ? "Was kommt zuerst?" : "Welche Regel bestimmt die Reihenfolge?"
            case .zeichnen: anfang ? "Was soll man im Bild finden?" : "Wie kann jemand die wichtigen Teile im Bild unterscheiden?"
            case .berechnen: anfang ? "Was zählst du?" : "Was bedeutet die Zahl am Ende deiner Rechnung?"
            case .schätzen: anfang ? "Was ist etwa gleich gross?" : "Welchen bekannten Wert kannst du zum Schätzen nutzen?"
            case .prüfen: anfang ? "Wie findest du es noch einmal heraus?" : "Womit kannst du dein Ergebnis auf einem anderen Weg prüfen?"
            case .markieren: anfang ? "Was zeigst du mit deiner Markierung?" : "Warum beginnt und endet deine Markierung genau dort?"
            case .übersetzen: anfang ? "Welches Wort sagt dasselbe?" : "Welche Wörter dürfen in der anderen Sprache auf keinen Fall fehlen?"
            case .untersuchen: anfang ? "Was hast du gesehen?" : "Was hast du beobachtet und was vermutest du nur?"
            case .zusammenfassen: anfang ? "Was ist das Wichtigste?" : "Was muss man wissen, um den Inhalt in einem Satz zu verstehen?"
            case nil: anfang ? "Was möchtest du zeigen?" : "Welche Stelle möchtest du noch genauer erklären?"
            }
        }

        public var beispiel: String {
            switch wort {
            case .nennen: "Apfel und Birne gehören dazu. Beide sind Früchte."
            case .beschreiben: "Der kleine Punkt liegt links neben dem grossen Kreis."
            case .erklären: "Ich falte das Blatt in der Mitte. Die beiden Hälften liegen genau aufeinander."
            case .begründen: "Ich nehme den breiten Weg, weil dort zwei Velos nebeneinander Platz haben."
            case .vergleichen: "Beide Stifte sind blau. Der kurze Stift reicht nur bis zur Mitte des langen."
            case .ordnen: "Ich beginne mit dem kürzesten Band. Jedes weitere ist länger."
            case .zeichnen: "Die dicke Linie zeigt den Fluss. Der Pfeil zeigt, wohin das Wasser fliesst."
            case .berechnen: "In zwei Nestern liegen je drei Eier. Drei und drei sind sechs Eier zusammen."
            case .schätzen: "Ein Schritt von mir ist etwa einen halben Meter lang. Vier Schritte sind etwa zwei Meter."
            case .prüfen: "Von sieben Steinen nehme ich zwei weg. Zu den fünf übrigen lege ich zwei zurück und zähle wieder sieben."
            case .markieren: "In «Der Bus fährt am Morgen» markiere ich «am Morgen». Diese Wörter sagen mir, wann er fährt."
            case .übersetzen: "Aus «eine Katze» dürfen beim Übersetzen keine zwei Katzen werden. Ich prüfe die Anzahl in beiden Sätzen."
            case .untersuchen: "Ich sehe eine nasse Bank. Dass es geregnet hat, ist meine Vermutung."
            case .zusammenfassen: "Der Ball rollt ins Gebüsch. Zwei Kinder suchen und finden ihn. Kurz gesagt finden sie den verlorenen Ball wieder."
            case nil: "Ich zeige zuerst den Start und dann das Ziel. Der Pfeil dazwischen zeigt meinen Weg."
            }
        }

        public var wechsel: String {
            switch form {
            case .text: "Zeige deinen Weg jetzt mit einer kleinen Zeichnung oder mit Dingen auf dem Tisch."
            case .skizze: "Sag in einem Satz, was deine Skizze zeigt. Du kannst ihn auch auf dein Blatt schreiben."
            case .zusammen: "Decke die Skizze ab. Kann jemand nach deinen Worten ein ähnliches Bild zeichnen?"
            }
        }
    }

    public var erklärhilfe: Erklärhilfe? {
        guard hinweis == nil else { return nil }
        let text = [weg, fassung].contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        guard text || skizze != nil else { return nil }
        let form: Erklärhilfe.Form = skizze == nil ? .text : (text ? .zusammen : .skizze)
        return Erklärhilfe(form: form, wort: schlüssel, anfang: klasse <= 2)
    }

    public var lektion: Lernlektion? {
        guard let thema else { return nil }
        for fach in kanton.fächer(stufe: klasse) {
            if let fund = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: kanton)
                .first(where: { $0.id == thema }) { return fund }
        }
        return nil
    }

    public enum Hinweis: Sendable, Equatable {
        case leer, privat, hilfe, zuLang, zuGross, ungültig
        public var text: String {
            switch self {
            case .leer: "Schreibe zuerst etwas oder zeichne deine Idee."
            case .privat: "Lass Namen, Kontaktdaten und Geheimnisse weg. Es genügen die Wörter aus der Aufgabe."
            case .hilfe: "Wenn dir etwas Angst macht oder gefährlich sein könnte, sprich mit einer vertrauten erwachsenen Person. Du musst hier nichts dazu schreiben."
            case .zuLang: "Halte den Auftrag kurz. Er hat Platz für 160 Zeichen, die beiden anderen Felder für je 600."
            case .zuGross: "Die Skizze braucht zu viel Platz. Entferne Striche oder starte die Skizze neu."
            case .ungültig: "Wähle noch einmal ein Thema aus deiner Klasse."
            }
        }
    }

    public var hinweis: Hinweis? {
        // Auch auf alten Blättern mit zurückgezogener Lernseite hat ein
        // Hilferuf Vorrang. Begrenze den Scan auch beim Einfügen.
        let felder = [Lernsuche.massstabsfrage(auftrag), weg, fassung]
        let schutz = Lernsuche.schreibschutz(felder.map {
            $0.utf8.count <= 2_400 ? $0 : String(decoding: $0.utf8.prefix(2_400), as: UTF8.self)
        }, feldgrenzen: true)
        if schutz == .hilfe { return .hilfe }
        guard (1...6).contains(klasse), thema == nil || lektion != nil else { return .ungültig }
        if let sachweg, !sachweg.gültig || sachweg.klasse != klasse { return .ungültig }
        guard auftrag.utf8.count <= 640, auftrag.count <= 160,
              weg.utf8.count <= 2_400, weg.count <= 600,
              fassung.utf8.count <= 2_400, fassung.count <= 600 else { return .zuLang }
        if leer { return .leer }
        if let skizze, !(1...1_048_576).contains(skizze.count) { return .zuGross }
        return schutz
    }

    /// Nur in der offenen Ansicht. Der Vorschlag ist kein Feld des
    /// Hausblatts und enthält weder Skizze noch eigene Lösungsfassungen.
    public struct Wegwahl: Sendable {
        private struct Vorschlag: Sendable {
            let profil: Bildprofil
            let seite: UUID
            let kanton: Reisekanton
            let auftrag: String
            let weg: Sachweg
        }

        private var vorschlag: Vorschlag?
        public init() {}

        public var vorgemerkt: Bool { vorschlag != nil }

        public mutating func vorÄnderung(_ blatt: Hausblatt, profil: Bildprofil, seite: UUID) {
            guard let weg = blatt.sachweg else { return }
            verwerfen()
            guard weg.eigene, weg.beginn != nil, blatt.hinweis == nil else { return }
            vorschlag = Vorschlag(profil: profil, seite: seite, kanton: blatt.kanton,
                                  auftrag: blatt.auftrag, weg: weg)
        }

        private func gehörtZumBlatt(_ blatt: Hausblatt, profil: Bildprofil, seite: UUID) -> Bool {
            guard let v = vorschlag, v.profil == profil, v.seite == seite,
                  v.kanton == blatt.kanton, v.weg.klasse == blatt.klasse, blatt.sachweg == nil else { return false }
            // Beim Ersetzen des Auftrags darf das Textfeld kurz ganz leer sein.
            let hinweis = blatt.hinweis
            return hinweis == nil || hinweis == .leer
        }

        public mutating func prüfen(_ blatt: Hausblatt, profil: Bildprofil, seite: UUID) {
            if vorgemerkt && !gehörtZumBlatt(blatt, profil: profil, seite: seite) { verwerfen() }
        }

        public func passend(_ blatt: Hausblatt, profil: Bildprofil, seite: UUID) -> Sachweg? {
            guard let v = vorschlag, v.auftrag == blatt.auftrag,
                  übernahme(v.weg, auf: blatt, profil: profil, seite: seite) == .vormerkungErsetzen else { return nil }
            return v.weg
        }

        public enum Übernahme: Equatable, Sendable {
            case gesperrt, direkt, entwurfErsetzen, vormerkungErsetzen
        }

        /// Ein anderer Auftrag kann dieselben Zahlen haben. Auch dann
        /// braucht das Verwerfen eines vorgemerkten Wegs eine Bestätigung.
        public func übernahme(_ neu: Sachweg, auf blatt: Hausblatt, profil: Bildprofil, seite: UUID) -> Übernahme {
            guard neu.klasse == blatt.klasse, neu.beginn != nil, neu.gültig else { return .gesperrt }
            let hinweis = blatt.hinweis
            guard hinweis == nil || (hinweis == .leer && !neu.eigene) else { return .gesperrt }
            if vorgemerkt {
                guard gehörtZumBlatt(blatt, profil: profil, seite: seite) else { return .gesperrt }
                return .vormerkungErsetzen
            }
            if let bisher = blatt.sachweg, bisher != neu { return .entwurfErsetzen }
            return .direkt
        }

        /// Nach einer Rückfrage erneut prüfen. Eine inzwischen verworfene
        /// Vormerkung darf keine andere Übernahme mehr auslösen.
        public mutating func übernehmen(_ neu: Sachweg, nach art: Übernahme, auf blatt: inout Hausblatt,
                                        profil: Bildprofil, seite: UUID) -> Bool {
            guard art != .gesperrt, übernahme(neu, auf: blatt, profil: profil, seite: seite) == art else {
                return false
            }
            verwerfen()
            blatt.sachweg = neu
            return true
        }

        public mutating func verwerfen() { vorschlag = nil }
    }

    /// Die Lesart bleibt auf dem Blatt. Keine Rechenwerte im Hausfund.
    public var lesart: Lernsuche.Rechenweg? {
        guard hinweis == nil else { return nil }
        return Lernsuche.Rechenweg.mehrdeutig(auftrag)
    }

    public var auftragswörter: [Auftragswort] {
        guard hinweis == nil else { return [] }
        return Auftragswort.ideen(auftrag)
    }

    /// Die Fragehilfe kennt auch benachbarte Jahrgänge. Ein Hausblatt
    /// bietet nur Seiten an, die sich hier tatsächlich auswählen lassen.
    public var fragenID: String? { Heftfrage.kennung(auftrag) }

    public func verdecken(_ lektion: Lernlektion) -> Bool {
        fragenID == lektion.id
    }

    public func themenname(_ lektion: Lernlektion) -> String {
        guard verdecken(lektion) else { return lektion.titel }
        let art = Aussageprobe.für(lektion) == nil ? "Ideen prüfen · " : "Aussage prüfen · "
        return art + lektion.fach.titel
    }

    public func themenvorschläge(in suche: Lernsuche) -> [Lernlektion] {
        guard kanton == suche.ort, klasse == suche.klasse,
              hinweis == nil, !auftrag.isEmpty else { return [] }
        let funde: [Lernsuche.Treffer]
        switch suche.frage(auftrag) {
        case .gefunden(let fund): funde = [fund]
        case .nachfragen(let liste): funde = liste
        default: return []
        }
        var gesehen = Set<String>()
        return funde.compactMap {
            let thema = $0.lektion
            guard !verdecken(thema), thema.stufe == klasse, gesehen.insert(thema.id).inserted,
                  kanton.fächer(stufe: klasse).contains(thema.fach),
                  Lernmaterial.fachthemen(fach: thema.fach, stufe: klasse, kanton: kanton).contains(thema)
            else { return nil }
            return thema
        }
    }

    public var änderungen: Fassungsvergleich? {
        guard hinweis == nil else { return nil }
        return Fassungsvergleich(weg, fassung)
    }

    /// Keine Behauptung zum Inhalt. Verglichen wird ausschliesslich der Wortlaut.
    public var vergleich: String? {
        guard hinweis == nil else { return nil }
        let a = weg.split(whereSeparator: \.isWhitespace)
        let b = fassung.split(whereSeparator: \.isWhitespace)
        guard !a.isEmpty, !b.isEmpty else { return nil }
        if a == b { return "Die beiden Fassungen enthalten dieselben Wörter in derselben Reihenfolge." }
        let stelle = zip(a, b).prefix(while: { $0 == $1 }).count + 1
        return "Ab Wort \(stelle) unterscheiden sich die Fassungen. Erkläre, warum du diese Stelle geändert hast."
    }
}

/// Eine neue Sitzung liest zuerst den Stand auf dem Gerät. Nur derselbe
/// Stand darf ersetzt oder entfernt werden. Löschungen sperren alte Fenster
/// auch dann, wenn vor und nach der Löschung keine Datei vorhanden ist.
public struct Hausablage: Sendable {
    public enum Fach: String, Codable, Sendable, CaseIterable {
        case hausaufgaben = "Hausblatt"
        case deutsch = "Schreibheft"
    }
    fileprivate let fach: Fach
    public enum Fehler: Error, Equatable { case profil, konflikt, inhalt, datei, beschädigt }
    public struct Stand: Sendable {
        public let blatt: Hausblatt?
        public let beschädigt: Bool
        fileprivate let ziel: URL
        fileprivate let generation: UUID
        fileprivate let vergleich: Data?
    }

    fileprivate let basis: URL
    fileprivate let profil: Bildprofil
    fileprivate let summe: @Sendable (Data) -> String

    public init(basis: URL, profil: Bildprofil, fach: Fach = .hausaufgaben,
                summe: @escaping @Sendable (Data) -> String) {
        self.fach = fach
        self.basis = basis.standardizedFileURL
        self.profil = profil
        self.summe = summe
    }

    private struct Inhalt: Codable {
        // Alte Hausblätter tragen keine Fachangabe.
        let fach: Fach?
        let profil: Bildprofil
        let version: Int
        let blatt: Hausblatt
    }
    private struct Hülle: Codable {
        let daten: Data
        let summe: String
    }

    static func datei(in basis: URL, profil: Bildprofil, fach: Fach = .hausaufgaben) -> URL {
        basis.standardizedFileURL.appendingPathComponent(fach.rawValue, isDirectory: true)
            .appendingPathComponent(profil.rawValue + ".json")
    }
    fileprivate var ziel: URL { Self.datei(in: basis, profil: profil, fach: fach) }

    fileprivate var datei: Profilblattdatei {
        Profilblattdatei(basis: basis, profil: profil, ziel: ziel, grenze: 3_000_000)
    }
    fileprivate func lesen() throws -> Data? { try datei.lesen() }

    fileprivate func kodieren(_ blatt: Hausblatt) throws -> Data {
        guard blatt.hinweis == nil, Self.passt(blatt, fach: fach) else { throw Fehler.inhalt }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let roh = try encoder.encode(Inhalt(fach: fach == .hausaufgaben ? nil : fach, profil: profil, version: 1, blatt: blatt))
        let hülle = try encoder.encode(Hülle(daten: roh, summe: summe(roh)))
        guard hülle.count <= 3_000_000 else { throw Fehler.inhalt }
        return hülle
    }

    fileprivate static func passt(_ blatt: Hausblatt, fach: Fach, lesen: Bool = false,
                                  alsUrsprung: Bool = false) -> Bool {
        if fach == .hausaufgaben {
            guard let s = blatt.sachweg else { return true }
            return s.klasse == blatt.klasse && s.gültig
        }
        guard blatt.sachweg == nil else { return false }
        guard blatt.skizze == nil, blatt.schlüssel == nil, blatt.thema == nil,
              alsUrsprung || ![blatt.weg, blatt.fassung].allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        else { return false }
        if blatt.auftrag == "Schreibheft" { return true }
        if lesen {
            // Ein historischer Text bleibt bei einer neuen Klassenzuordnung
            // lesbar. Nur beim Schreiben muss die Aufgabe noch existieren.
            return blatt.auftrag.range(of: #"^D\.[1-6]\.[A-G]\.[1-9]\.[a-z]$"#, options: .regularExpression) != nil
        }
        guard let s = Lernstation.finden(blatt.auftrag) else { return false }
        return s.klasse == blatt.klasse && s.fach == .deutsch
    }

    fileprivate func stand(_ bytes: Data?, generation: UUID) -> Stand {
        func ergebnis(_ blatt: Hausblatt?) -> Stand {
            Stand(blatt: blatt, beschädigt: bytes != nil && blatt == nil, ziel: ziel,
                  generation: generation, vergleich: bytes)
        }
        let leser = JSONDecoder()
        guard let bytes, let hülle = try? leser.decode(Hülle.self, from: bytes),
              hülle.summe == summe(hülle.daten),
              let inhalt = try? leser.decode(Inhalt.self, from: hülle.daten),
              (inhalt.fach ?? .hausaufgaben) == fach, inhalt.version == 1, inhalt.profil == profil, (1...6).contains(inhalt.blatt.klasse),
              (inhalt.blatt.thema?.utf8.count ?? 0) <= 128,
              inhalt.blatt.auftrag.utf8.count <= 640, inhalt.blatt.weg.utf8.count <= 2_400,
              inhalt.blatt.fassung.utf8.count <= 2_400,
              (inhalt.blatt.skizze?.count ?? 0) <= 1_048_576,
              Self.passt(inhalt.blatt, fach: fach, lesen: true) else { return ergebnis(nil) }
        // Auch wenn die zugehörige Lernseite einmal zurückgezogen wird,
        // muss sich der eigene Entwurf noch öffnen lassen.
        return ergebnis(inhalt.blatt)
    }
}

/// Nur im Arbeitsspeicher der laufenden App. Die Zeitpause speichert kein
/// Blatt auf dem Gerät und erteilt selbst keine zusätzliche Lernzeit.
public struct Zeitpause: Sendable {
    public struct Entwurf: Sendable {
        public let id: UUID
        public let blatt: Hausblatt
        public let ursprung: Hausblatt
    }

    private var profil: Bildprofil?
    private var frei = false
    private var mitLimit = false
    private var sitzungen = [Hausablage.Fach: UUID]()
    private var laufend = [Hausablage.Fach: Entwurf]()
    private var angebote = [Hausablage.Fach: Entwurf]()
    // Nur Kennungen, keine Texte. Auch verspätete Meldungen nach der
    // Rückkehr zum selben Profil dürfen geschlossene Seiten nicht beleben.
    private var beendet = Set<UUID>()

    public init() {}

    public mutating func vormerken(profil: Bildprofil, fach: Hausablage.Fach, id: UUID,
                                   blatt: Hausblatt?, ursprung: Hausblatt?) {
        guard self.profil == profil, !beendet.contains(id) else { return }
        guard frei, mitLimit else { beendet.insert(id); return }
        guard let blatt, let ursprung else {
            beendet.insert(id)
            if sitzungen[fach] == id {
                laufend[fach] = nil
                sitzungen[fach] = nil
            }
            return
        }
        if let bisher = sitzungen[fach], bisher != id { beendet.insert(bisher) }
        sitzungen[fach] = id
        // Ein ungültiger neuer Stand darf auch keinen mittlerweile
        // verworfenen Teiltext als scheinbar aktuellen Entwurf zurücklassen.
        laufend[fach] = nil
        guard angebote[fach] == nil, blatt != ursprung,
              blatt.kanton == ursprung.kanton, blatt.klasse == ursprung.klasse,
              fach != .deutsch || blatt.auftrag == ursprung.auftrag,
              (blatt.thema?.utf8.count ?? 0) <= 128, (ursprung.thema?.utf8.count ?? 0) <= 128,
              blatt.hinweis == nil, Hausablage.passt(blatt, fach: fach),
              ursprung == Hausblatt(kanton: blatt.kanton, klasse: blatt.klasse) || ursprung.hinweis == nil,
              Hausablage.passt(ursprung, fach: fach, alsUrsprung: true) else { return }
        laufend[fach] = Entwurf(id: id, blatt: blatt, ursprung: ursprung)
    }

    public mutating func anhalten(profil: Bildprofil) {
        guard self.profil == profil, frei else { return }
        frei = false
        beendet.formUnion(sitzungen.values)
        sitzungen.removeAll()
        for (fach, seite) in laufend where angebote[fach] == nil {
            angebote[fach] = seite
        }
        laufend.removeAll()
    }

    /// Bei aufgehobenem Zeitlimit nur noch alte Angebote abholen.
    public mutating func freigeben(profil: Bildprofil, mitLimit: Bool = true) {
        if self.profil != profil || self.mitLimit != mitLimit {
            beendet.formUnion(sitzungen.values)
            sitzungen.removeAll()
            laufend.removeAll()
            if self.profil != profil { angebote.removeAll() }
            self.profil = profil
            self.mitLimit = mitLimit
        }
        frei = true
    }

    /// Die Pausenseite darf auf einen Entwurf hinweisen, ohne ihn zu öffnen.
    public func wartet(profil: Bildprofil, fach: Hausablage.Fach) -> Bool {
        self.profil == profil && angebote[fach] != nil
    }

    public func angebot(profil: Bildprofil, fach: Hausablage.Fach) -> Entwurf? {
        guard frei, self.profil == profil else { return nil }
        return angebote[fach]
    }

    public mutating func entfernen(profil: Bildprofil, fach: Hausablage.Fach, id: UUID) {
        guard angebot(profil: profil, fach: fach)?.id == id else { return }
        angebote[fach] = nil
    }
}

public extension Reiseablage {
    func hausblatt(_ ort: Hausablage) throws -> Hausablage.Stand {
        let generation = hausgenerationen[ort.ziel] ?? UUID()
        hausgenerationen[ort.ziel] = generation
        return ort.stand(try ort.lesen(), generation: generation)
    }

    @discardableResult
    func hausblatt(_ ort: Hausablage, ersetzen durch: Hausblatt?, nach alt: Hausablage.Stand) throws -> Hausablage.Stand {
        guard ort.ziel == alt.ziel, hausgenerationen[ort.ziel] == alt.generation,
              try ort.lesen() == alt.vergleich else { throw Hausablage.Fehler.konflikt }
        let neu: Data?
        if let durch {
            guard !alt.beschädigt else { throw Hausablage.Fehler.beschädigt }
            neu = try ort.kodieren(durch)
        } else {
            guard alt.vergleich != nil else { throw Hausablage.Fehler.inhalt }
            neu = nil
        }
        try ort.datei.ersetzen(durch: neu, nach: alt.vergleich)
        hausgenerationen[ort.ziel] = UUID()
        guard try ort.lesen() == neu else { throw Hausablage.Fehler.konflikt }
        return try hausblatt(ort)
    }
}

/// Für Hausblatt, Schreibheft und Forscherheft gelten dieselben Datei- und Profilprüfungen.
struct Profilblattdatei: Sendable {
    typealias Fehler = Hausablage.Fehler
    let basis: URL
    let profil: Bildprofil
    let ziel: URL
    let grenze: Int64

    private func existiert(_ pfad: URL, _ typ: FileAttributeType) throws -> Bool {
        do {
            let werte = try FileManager.default.attributesOfItem(atPath: pfad.path)
            guard werte[.type] as? FileAttributeType == typ else { throw Fehler.datei }
            if typ == .typeRegular {
                guard let grösse = werte[.size] as? NSNumber, grösse.int64Value <= grenze else {
                    throw Fehler.datei
                }
            }
            return true
        } catch CocoaError.fileReadNoSuchFile { return false }
        catch CocoaError.fileNoSuchFile { return false }
    }

    func lesen() throws -> Data? {
        guard try existiert(basis, .typeDirectory) else { throw Fehler.datei }
        let zeichen = try Reisezeichen.laden(in: basis)
        guard zeichen.profil == profil, zeichen.löschauftrag == nil else { throw Fehler.profil }
        guard try existiert(ziel.deletingLastPathComponent(), .typeDirectory),
              try existiert(ziel, .typeRegular) else { return nil }
        return try Data(contentsOf: ziel)
    }

    /// Die Vormerkung läuft auf dem Hauptakteur, die Kodierung dagegen in
    /// der Reiseablage. Profil und Datei direkt vor dem Schreiben neu prüfen.
    func ersetzen(durch daten: Data?, nach vorher: Data?) throws {
        try Heftsitzung.schreiben {
            guard try lesen() == vorher else { throw Fehler.konflikt }
            if let daten { try sichern(daten) }
            else { try FileManager.default.removeItem(at: ziel) }
        }
    }

    private func sichern(_ daten: Data) throws {
        var ordner = ziel.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
        guard try existiert(ordner, .typeDirectory) else { throw Fehler.datei }
        #if os(iOS)
        var flags = URLResourceValues()
        flags.isExcludedFromBackup = true
        try ordner.setResourceValues(flags)
        #endif
        try daten.write(to: ziel, options: [.atomic, .completeFileProtection])
    }
}
