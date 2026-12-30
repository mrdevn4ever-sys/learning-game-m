import Foundation

public enum Forscherstart: String, Codable, Sendable {
    case notiz, ohneText, ausgelassen

    public var bericht: String {
        switch self {
        case .notiz: "Beim Aufdecken war das Vermutungsfeld ausgefüllt."
        case .ohneText: "Beim Aufdecken wurde eine erste Idee ohne Notiz angegeben."
        case .ausgelassen: "Der Schritt mit der ersten Idee wurde übersprungen."
        }
    }
}

public enum Forschervergleich: String, CaseIterable, Codable, Sendable {
    case passt, ändern, offen

    public var titel: String {
        switch self {
        case .passt: "Meine Idee passt zur Spur"
        case .ändern: "Ich ändere meine Idee"
        case .offen: "Ich bin noch unsicher"
        }
    }

    public var frage: String {
        switch self {
        case .passt: "Woran erkennst du, dass deine Idee passt? Was könnte noch dazu passen?"
        case .ändern: "Welche Stelle hat dich umdenken lassen? Wie erklärst du es jetzt?"
        case .offen: "Was weisst du bereits? Welche weitere Beobachtung würde dir helfen?"
        }
    }
}

/// Der Text ist unabhängig vom Lernreisejournal und bleibt im lokalen
/// Forscherheft. Die erste Idee ist nach dem Aufdecken schreibgeschützt.
public struct Forschernotiz: Codable, Equatable, Sendable, Identifiable {
    public let id: Stationsjournal.Kennung
    public let versuch: UUID?
    public let start: Int64
    public let klasse: Int
    public private(set) var vermutung = ""
    public private(set) var beobachtung = ""
    public private(set) var erklärung = ""

    public init(_ b: Stationsjournal.Blatt) {
        versuch = b.forschungsID
        id = b.id
        start = b.start
        klasse = b.station.klasse
    }

    public func gehört(zu b: Stationsjournal.Blatt) -> Bool {
        b.station.forschen && b.forschungsID == versuch && versuch != nil && b.id == id && b.start == start && b.station.klasse == klasse
    }

    public enum Feld: Int, Sendable {
        case vermutung, beobachtung, erklärung
        public var titel: String {
            switch self {
            case .vermutung: "Meine Vermutung"
            case .beobachtung: "Was ich beobachte"
            case .erklärung: "Meine Erklärung jetzt"
            }
        }
    }

    public subscript(_ feld: Feld) -> String {
        switch feld {
        case .vermutung: vermutung
        case .beobachtung: beobachtung
        case .erklärung: erklärung
        }
    }

    @discardableResult
    public mutating func notieren(_ feld: Feld, _ text: String, bei b: Stationsjournal.Blatt) -> Bool {
        guard gehört(zu: b), !b.prüft, text.utf8.count <= 1_600, text.count <= 400,
              (feld == .vermutung) == (b.ersteIdee == nil) else { return false }
        switch feld {
        case .vermutung: vermutung = text
        case .beobachtung: beobachtung = text
        case .erklärung: erklärung = text
        }
        return true
    }

    public var hatIdee: Bool { !vermutung.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

    /// Leere Felder dürfen übersprungen werden. Eine beanstandete Eingabe
    /// muss vor dem Wechsel noch korrigiert oder entfernt werden können.
    public var brauchtKorrektur: Bool {
        Lernsuche.schreibschutz([vermutung, beobachtung, erklärung]) != nil
    }

    public var hinweis: String? {
        let texte = [vermutung, beobachtung, erklärung]
        if texte.allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            return "Schreibe zuerst etwas in dein Forscherheft."
        }
        if texte.contains(where: { $0.utf8.count > 1_600 || $0.count > 400 }) {
            return "Jedes Feld hat Platz für 400 Zeichen."
        }
        return Lernsuche.schreibschutz(texte)?.text
    }

    public var denkfrage: String? {
        let spur = Lernstation.schreibform(beobachtung)
        let jetzt = Lernstation.schreibform(erklärung)
        if spur.isEmpty { return "Was genau steht in der aufgedeckten Spur? Halte zuerst diese Beobachtung fest." }
        if jetzt.isEmpty { return "Was schliesst du daraus? Du darfst auch bei deiner ersten Idee bleiben." }
        if spur == jetzt { return "Deine beiden letzten Texte sind gleich. Welche Erklärung passt zur Beobachtung?" }
        if jetzt == Lernstation.schreibform(vermutung) {
            return "Dein erster und letzter Text sind gleich. Welches Detail stützt deine Idee?"
        }
        return nil
    }

    fileprivate var gültig: Bool {
        guard versuch != nil, (1...6).contains(klasse), (0...253_402_300_799).contains(start), id.nummer > 0,
              id.code.utf8.count <= 64, let s = Lernstation.finden(id.code), s.forschen, s.klasse == klasse
        else { return false }
        return hinweis == nil
    }
}

public struct Forschermappe: Sendable {
    public struct Stand: Sendable {
        public let blätter: [Forschernotiz]
        public let beschädigt: Bool
        fileprivate let generation: UUID
        fileprivate let ziel: URL
        fileprivate let vorher: Data?

        public func eintrag(_ id: Stationsjournal.Kennung) -> Forschernotiz? {
            blätter.first { $0.id.code == id.code && $0.id.kanton == id.kanton }
        }
    }

    fileprivate let datei: Profilblattdatei
    fileprivate let summe: @Sendable (Data) -> String

    static func ziel(in basis: URL, profil: Bildprofil) -> URL {
        basis.standardizedFileURL.appendingPathComponent("Forscherheft", isDirectory: true)
            .appendingPathComponent(profil.rawValue + ".json")
    }

    public init(basis: URL, profil: Bildprofil, summe: @escaping @Sendable (Data) -> String) {
        self.summe = summe
        datei = Profilblattdatei(basis: basis.standardizedFileURL, profil: profil,
                                 ziel: Self.ziel(in: basis, profil: profil), grenze: 6_500_000)
    }

    private struct Archiv: Codable {
        let version: Int
        let profil: Bildprofil
        let blätter: [Forschernotiz]
    }
    private struct Umschlag: Codable {
        let inhalt: Data
        let summe: String
    }

    fileprivate func einlesen(_ daten: Data?, generation: UUID) -> Stand {
        func stand(_ blätter: [Forschernotiz], defekt: Bool = false) -> Stand {
            Stand(blätter: blätter, beschädigt: defekt, generation: generation, ziel: datei.ziel, vorher: daten)
        }
        guard let daten else { return stand([]) }
        let decoder = JSONDecoder()
        guard let a = try? decoder.decode(Umschlag.self, from: daten), summe(a.inhalt) == a.summe,
              let buch = try? decoder.decode(Archiv.self, from: a.inhalt),
              buch.version == 1, buch.profil == datei.profil, (1...608).contains(buch.blätter.count),
              buch.blätter.allSatisfy(\.gültig),
              Set(buch.blätter.map { $0.id.kanton.rawValue + "/" + $0.id.code }).count == buch.blätter.count
        else { return stand([], defekt: true) }
        return stand(buch.blätter)
    }

    fileprivate func kodieren(_ liste: [Forschernotiz]) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let daten = try encoder.encode(Archiv(version: 1, profil: datei.profil, blätter: liste))
        let bytes = try encoder.encode(Umschlag(inhalt: daten, summe: summe(daten)))
        guard bytes.count <= datei.grenze else { throw Hausablage.Fehler.inhalt }
        return bytes
    }
}

public extension Reiseablage {
    func forscherheft(_ ort: Forschermappe) throws -> Forschermappe.Stand {
        let ziel = ort.datei.ziel
        let generation = hausgenerationen[ziel] ?? UUID()
        hausgenerationen[ziel] = generation
        return ort.einlesen(try ort.datei.lesen(), generation: generation)
    }

    /// Je Kanton und Station eine selbst gesicherte Notiz. Bei Konflikten
    /// bleibt der alte Stand lesbar. Ein Defekt lässt sich nur explizit löschen.
    func forscherheft(_ ort: Forschermappe, notiz: Forschernotiz?, entfernen: Stationsjournal.Kennung? = nil,
                      nach alt: Forschermappe.Stand) throws -> Forschermappe.Stand {
        let ziel = ort.datei.ziel
        guard ziel == alt.ziel, hausgenerationen[ziel] == alt.generation,
              try ort.datei.lesen() == alt.vorher else { throw Hausablage.Fehler.konflikt }
        var liste = alt.blätter
        if let notiz {
            guard entfernen == nil, !alt.beschädigt, notiz.gültig else { throw Hausablage.Fehler.inhalt }
            if let eintrag = alt.eintrag(notiz.id) {
                liste.removeAll { $0.id == eintrag.id }
            }
            liste.insert(notiz, at: 0)
        } else if let entfernen {
            guard !alt.beschädigt, liste.contains(where: { $0.id == entfernen }) else { throw Hausablage.Fehler.inhalt }
            liste.removeAll { $0.id == entfernen }
        } else if !alt.beschädigt {
            throw Hausablage.Fehler.inhalt
        }
        let daten = try liste.isEmpty ? nil : ort.kodieren(liste)
        try ort.datei.ersetzen(durch: daten, nach: alt.vorher)
        hausgenerationen[ziel] = UUID()
        let neu = try forscherheft(ort)
        guard !neu.beschädigt, neu.blätter == liste else { throw Hausablage.Fehler.konflikt }
        return neu
    }
}

/// Eine erfundene Geschichte zum Unterscheiden von Befund und Vermutung.
/// Erst nach dem Aufdecken zugänglich. Weder die Wahl noch der Tipp gelangen
/// ins Reisebuch oder in den gespeicherten Text des Forscherhefts.
public struct Spurvergleich: Equatable, Sendable {
    public enum Schritt: Sendable { case belegen, untersuchen, anwenden }

    struct Beispiel: Equatable, Decodable, Sendable {
        let id, spur, erkannt, idee, hilfe, plan, abweg, grund: String
    }

    private let blattID: Stationsjournal.Kennung
    private let versuch: UUID
    private let fall: Beispiel
    private let befundZweitens, planZweitens: Bool
    public private(set) var schritt: Schritt = .belegen
    public private(set) var tippOffen = false
    public private(set) var auswahl: Int?
    public private(set) var geprüft = false

    public init?(_ blatt: Stationsjournal.Blatt, befundZweitens: Bool, planZweitens: Bool) {
        guard blatt.station.forschen, !blatt.prüft, blatt.ersteIdee != nil,
              let token = blatt.forschungsID, let beispiel = Self.beispiel(blatt.station) else { return nil }
        blattID = blatt.id
        versuch = token
        fall = beispiel
        self.befundZweitens = befundZweitens
        self.planZweitens = planZweitens
    }

    public func passt(_ blatt: Stationsjournal.Blatt) -> Bool {
        blatt.id == blattID && blatt.forschungsID == versuch && blatt.ersteIdee != nil && !blatt.prüft
    }

    public var geschichte: String { fall.spur }
    public var frage: String {
        switch schritt {
        case .belegen: "Was steht wirklich in der Geschichte?"
        case .untersuchen: "Wie prüfst du diese Vermutung? «" + fall.idee + "»"
        case .anwenden: "Zurück zu deiner eigenen Spur"
        }
    }

    public var antworten: [String] {
        switch schritt {
        case .belegen: befundZweitens ? [fall.idee, fall.erkannt] : [fall.erkannt, fall.idee]
        case .untersuchen: planZweitens ? [fall.abweg, fall.plan] : [fall.plan, fall.abweg]
        case .anwenden: []
        }
    }

    public var tipp: String? {
        guard tippOffen, schritt != .anwenden else { return nil }
        return schritt == .belegen ? fall.hilfe : "Stell dir vor, du hast das getan. Was weisst du jetzt über die Vermutung?"
    }

    public var passtZurFrage: Bool {
        guard geprüft, let auswahl, schritt != .anwenden else { return false }
        let zweite = schritt == .belegen ? befundZweitens : planZweitens
        return auswahl == (zweite ? 1 : 0)
    }

    public var rückmeldung: String? {
        guard geprüft else { return nil }
        if schritt == .belegen {
            if passtZurFrage { return "Genau das ist belegt. «" + fall.idee + "» könnte stimmen, ist aber noch offen." }
            return "Das ist eine mögliche Idee. Welche Stelle in der Geschichte würde sie belegen? " + fall.hilfe
        }
        if passtZurFrage { return fall.grund }
        return "Damit bleibt die Vermutung offen. Überlege, welche neue Information dir die beiden Wege liefern."
    }

    public func zurückZumBlatt(_ blatt: Stationsjournal.Blatt) -> String? {
        guard schritt == .anwenden, passt(blatt), let spur = blatt.station.befund else { return nil }
        let auftrag: String
        switch blatt.vergleich {
        case .passt: auftrag = "Zeige die Wörter, die zu deiner Idee passen. Was bleibt trotzdem offen?"
        case .ändern: auftrag = "Was hat deine Idee verändert? Zeige die Stelle und erkläre sie neu."
        case .offen: auftrag = "Was steht da? Was möchtest du noch herausfinden? Wie würdest du es prüfen?"
        case nil: auftrag = "Zeige eine Stelle. Was weisst du jetzt sicher? Was vermutest du?"
        }
        return spur + "\n\n" + auftrag
    }

    public func lesetext(_ blatt: Stationsjournal.Blatt) -> String? {
        guard passt(blatt) else { return nil }
        if let text = zurückZumBlatt(blatt) { return frage + ". " + text }
        var teile = [geschichte, frage]
        for (i, text) in antworten.enumerated() {
            teile.append((i == 0 ? "Erstens. " : "Zweitens. ") + text)
        }
        if let tipp { teile.append(tipp) }
        if let rückmeldung { teile.append(rückmeldung) }
        return teile.joined(separator: " ")
    }

    public mutating func wählen(_ i: Int) {
        guard !geprüft, antworten.indices.contains(i) else { return }
        auswahl = i
    }

    public mutating func helfen() {
        guard !geprüft, schritt != .anwenden else { return }
        tippOffen = true
    }

    public mutating func prüfen() {
        guard !geprüft, auswahl != nil else { return }
        geprüft = true
    }

    public mutating func weiter() {
        guard geprüft, schritt != .anwenden else { return }
        if passtZurFrage {
            schritt = schritt == .belegen ? .untersuchen : .anwenden
            tippOffen = false
        } else {
            tippOffen = true
        }
        auswahl = nil
        geprüft = false
    }

    static func beispiel(_ s: Lernstation) -> Beispiel? {
        guard s.forschen, (1...6).contains(s.klasse) else { return nil }
        let bereich = s.code.split(separator: ".").prefix(2).joined(separator: ".")
        let kennung = bereich + "-" + String(s.klasse - (s.klasse.isMultiple(of: 2) ? 1 : 0))
        return beispiele.first { $0.id == kennung }
    }

    static let beispiele: [Beispiel] = {
        // Quelle: produkt/inhalte/lernreise/spurvergleich-v1.json
        let spurvergleichV1 = #"""
        [
          {"id":"NMG.1-1","spur":"Kim hält beim Singen beide Hände vor die Ohren.","erkannt":"Kim bedeckt die Ohren.","idee":"Das Lied ist Kim zu laut.","hilfe":"Warum macht Kim das?","plan":"Kim fragen, wie das Lied klingt.","abweg":"Die Hände von Kim zählen.","grund":"Kim könnte auch ein Spiel machen. Kim kann selbst sagen, wie laut das Lied klingt."},
          {"id":"NMG.1-3","spur":"Am Montag trifft Juri zweimal in den Korb, am Freitag fünfmal.","erkannt":"Juri hat am Freitag mehr Treffer.","idee":"Juri hat am Freitag genauer geworfen.","hilfe":"Wie oft durfte Juri jeweils werfen?","plan":"Treffer und Versuche beider Tage vergleichen.","abweg":"Am Freitag nur die Treffer nachzählen.","grund":"Fünf Treffer bei vielen Versuchen können ein kleinerer Anteil sein als zwei bei wenigen."},
          {"id":"NMG.1-5","spur":"In der Pause spielt Elin diese Woche dreimal allein Schach.","erkannt":"Elin hat diese Woche dreimal allein Schach gespielt.","idee":"Elin möchte lieber allein spielen.","hilfe":"Was sagt das Verhalten über einen Wunsch?","plan":"Elin fragen, wie sie die Pause verbringen möchte.","abweg":"Die Länge einer Pause messen.","grund":"Elin könnte Gesellschaft wünschen. Was sie möchte, kann sie am besten selbst sagen."},
          {"id":"NMG.2-1","spur":"Auf dem Foto sitzt ein Vogel mit einem Halm im Schnabel auf dem Ast.","erkannt":"Der Vogel hält einen Halm.","idee":"Der Vogel baut ein Nest.","hilfe":"Wohin bringt er den Halm?","plan":"Im Film weiterschauen, wo der Vogel den Halm ablegt.","abweg":"Die Farbe des Astes anschauen.","grund":"Erst wenn der Vogel Halme zu einem Nest legt, sehen wir, wozu er sie braucht."},
          {"id":"NMG.2-3","spur":"Am Vormittag sitzen sechs Käfer unter einem Brett und einer im Gras daneben.","erkannt":"Unter dem Brett sitzen mehr Käfer.","idee":"Die Käfer mögen es dunkel.","hilfe":"Was ist unter einem Brett noch anders?","plan":"Bei gleicher Feuchte einen hellen und einen dunklen Platz vergleichen.","abweg":"Einen feuchten dunklen mit einem trockenen hellen Platz vergleichen.","grund":"Wenn Licht und Feuchte wechseln, bleibt der Grund offen. Vergleiche mehrmals nur den Unterschied beim Licht."},
          {"id":"NMG.2-5","spur":"Im Gartenprotokoll stehen im Juni zwölf Blütenbesuche in einer Stunde und im Juli acht in einer halben Stunde.","erkannt":"Im Juli war die Zählzeit kürzer.","idee":"Im Juli kamen seltener Insekten vorbei.","hilfe":"Wofür stehen Stunde und halbe Stunde?","plan":"An mehreren vergleichbaren Tagen je eine Stunde zählen.","abweg":"Für Juli nur das Datum nochmals prüfen.","grund":"Die Zahl der Besuche hängt auch von der Zählzeit ab. Gleiche Zeitfenster erleichtern den Vergleich."},
          {"id":"NMG.3-1","spur":"Ein Film zeigt zuerst Eis auf einem trockenen Tisch. Am Ende ist Wasser um das Eis.","erkannt":"Neben dem Eis liegt Wasser.","idee":"Jemand hat Wasser dazugegossen.","hilfe":"Was geschah dazwischen?","plan":"Den ganzen Film ansehen und auf das Giessen achten.","abweg":"Die Form des Tisches anschauen.","grund":"Auch schmelzendes Eis kann den Tisch nass machen. Im Film kannst du schauen, ob jemand giesst."},
          {"id":"NMG.3-3","spur":"Ein roter Papierflieger landet nach vier Metern. Ein blauer landet nach sechs Metern.","erkannt":"Der blaue Flieger fliegt bei diesem Wurf weiter.","idee":"Blaues Papier lässt Flieger weiter fliegen.","hilfe":"Was war ausser der Farbe gleich?","plan":"Beide Farben gleich falten und mehrfach auf dieselbe Art starten.","abweg":"Beide Farben unterschiedlich falten und unterschiedlich stark werfen.","grund":"Faltung und Start können die Weite verändern. Erst mit gleichen Bedingungen lässt sich die Farbe untersuchen."},
          {"id":"NMG.3-5","spur":"Im Modell rollt ein Wagen mit Zusatzgewicht auf Holz 60 cm, ohne Gewicht auf Filz 30 cm.","erkannt":"Auf Holz rollte der beladene Wagen doppelt so weit wie der unbeladene auf Filz.","idee":"Das zusätzliche Gewicht verlängert den Weg.","hilfe":"Welche zwei Dinge hat das Team geändert?","plan":"Denselben Wagen mit und ohne Gewicht von derselben Höhe über eine Rampe auf Holz rollen lassen.","abweg":"Den beladenen Wagen auf verschiedenen Böden rollen lassen.","grund":"Um das Gewicht zu untersuchen, müssen Boden, Starthöhe und Wagen gleich bleiben."},
          {"id":"NMG.4-1","spur":"Am Fenster flattern die Vorhänge. Der Film zeigt nur den Stoff.","erkannt":"Der Stoff bewegt sich.","idee":"Das Fenster ist offen.","hilfe":"Was fehlt im Film?","plan":"Zur gleichen Zeit das ganze Fenster ansehen.","abweg":"Die Streifen auf dem Stoff zählen.","grund":"Auch ein Luftzug von der Tür kann den Stoff bewegen. Das ganze Fenster zeigt, ob es offen ist."},
          {"id":"NMG.4-3","spur":"An der Wand erscheint ein runder Schatten. Zwischen Lampe und Wand steht ein Gegenstand.","erkannt":"Der Schatten an der Wand ist rund.","idee":"Der Gegenstand ist eine Kugel.","hilfe":"Was kann von einer Seite rund aussehen?","plan":"Den Gegenstand von mehreren Seiten ansehen.","abweg":"Den gleichen Schatten grösser zeichnen.","grund":"Auch eine Scheibe kann einen runden Schatten werfen. Von der Seite sieht sie anders aus als eine Kugel."},
          {"id":"NMG.4-5","spur":"Am Morgen misst die Klasse 8 Grad im Hof. Mittags misst sie 16 Grad am See.","erkannt":"Die zweite Messung ist um 8 Grad höher.","idee":"Am See ist es mittags wärmer als im Hof.","hilfe":"Wurde an beiden Orten zur gleichen Zeit gemessen?","plan":"Mittags gleichzeitig mit gleichen Geräten im Schatten an beiden Orten messen.","abweg":"Im Hof nur morgens und am See nur mittags messen.","grund":"Die bisherigen Werte stammen aus verschiedenen Tageszeiten. Für den Ortsvergleich fehlt der Mittagswert im Hof."},
          {"id":"NMG.5-1","spur":"Sam dreht am Rad des Spielautos. Das zweite Rad dreht sich mit.","erkannt":"Beide Räder drehen sich.","idee":"Zwischen den Rädern ist ein Stab.","hilfe":"Was verbindet die Räder?","plan":"Auf dem Bild die Unterseite des Autos ansehen.","abweg":"Die Fenster des Spielautos zählen.","grund":"Auch ein Band könnte die Bewegung weitergeben. Auf der Unterseite suchen wir die Verbindung."},
          {"id":"NMG.5-3","spur":"Am Modell hebt das rote Rad den Korb mit drei Drehungen. Das gelbe braucht fünf für dieselbe Höhe.","erkannt":"Das rote Rad braucht weniger Drehungen.","idee":"Mit dem roten Rad braucht man weniger Kraft.","hilfe":"Kannst du Kraft in Drehungen zählen?","plan":"Für beide Räder die Zugkraft bei gleicher Last messen.","abweg":"Für beide Räder die Drehungen nochmals zählen.","grund":"Weniger Drehungen sagen noch nichts über die benötigte Kraft. Dafür braucht das Team eine Kraftmessung."},
          {"id":"NMG.5-5","spur":"Der neue Bücherrückgabeautomat sortiert in einer Minute 24 Bücher, der alte 18.","erkannt":"Der neue Automat sortiert hier sechs Bücher mehr pro Minute.","idee":"Der neue Automat verbraucht pro Buch weniger Strom.","hilfe":"Welche Grösse fehlt im Protokoll?","plan":"Für beide Geräte die elektrische Energie für dieselben 100 Bücher vergleichen.","abweg":"Mit beiden Geräten fünf Minuten lang Bücher zählen.","grund":"Die Zahl der Bücher beschreibt das Tempo. Erst der Energiebedarf für gleich viele Bücher erlaubt den Vergleich."},
          {"id":"NMG.6-1","spur":"Im Laden ist der Korb für die Birnen leer. Daneben liegen Äpfel.","erkannt":"Im Birnenkorb liegen keine Birnen.","idee":"Alle Birnen wurden verkauft.","hilfe":"War der Korb vorher voll?","plan":"Nachfragen, was mit den Birnen passiert ist.","abweg":"Die Äpfel im Laden zählen.","grund":"Vielleicht hat der Laden heute keine Birnen bekommen. Eine leere Kiste verrät den Grund nicht."},
          {"id":"NMG.6-3","spur":"Ein kleiner Beutel kostet vier Franken. Der grosse kostet sechs.","erkannt":"Der grosse Beutel kostet zwei Franken mehr.","idee":"Beim grossen Beutel kostet jedes Stück weniger.","hilfe":"Was musst du über den Inhalt wissen?","plan":"Bei jedem Beutel den Preis durch die Stückzahl teilen.","abweg":"Die beiden Preise zusammenzählen.","grund":"Zum Stückpreis gehören der Preis und die Zahl der gleichen Stücke im Beutel."},
          {"id":"NMG.6-5","spur":"Der Stand nimmt am Samstag 90 Franken ein und am Sonntag 120 Franken.","erkannt":"Am Sonntag kommen 30 Franken mehr in die Kasse.","idee":"Der Stand erzielt am Sonntag mehr Gewinn.","hilfe":"Was muss der Stand noch bezahlen?","plan":"Von den Einnahmen jedes Tages die jeweiligen Kosten abziehen.","abweg":"Die Einnahmen beider Tage zusammenzählen.","grund":"Ein höherer Verkaufserlös kann mit höheren Kosten verbunden sein. Der Gewinn vergleicht, was danach übrig bleibt."},
          {"id":"NMG.7-1","spur":"Auf einem Bild vom Dorf kommt Jo mit dem Boot bei der Schule an.","erkannt":"Jo kommt auf dem Wasser an.","idee":"Alle Kinder kommen mit dem Boot.","hilfe":"Wen zeigt das Bild?","plan":"Die anderen Kinder nach ihrem Schulweg fragen.","abweg":"Die Farbe von Jos Boot anschauen.","grund":"Das Bild zeigt nur Jo. Ein anderes Kind könnte zu Fuss kommen."},
          {"id":"NMG.7-3","spur":"Im Reiseheft steht, dass der Brief am Montag in A und am Mittwoch in C gestempelt wurde.","erkannt":"Die Stempel zeigen zwei verschiedene Orte.","idee":"Der Brief war am Dienstag in B.","hilfe":"Was verraten die Stempel über den Tag dazwischen?","plan":"Den Weg im Transportprotokoll für Dienstag suchen.","abweg":"Die beiden Stempel nach ihrer Grösse ordnen.","grund":"Zwischen A und C sind mehrere Wege möglich. Der Eintrag vom Dienstag könnte den Zwischenhalt nennen."},
          {"id":"NMG.7-5","spur":"Von 24 Kindern einer Austauschklasse haben acht geantwortet. Sechs davon singen im Chor.","erkannt":"Sechs der acht Kinder, die geantwortet haben, singen im Chor.","idee":"Mehr als die Hälfte der ganzen Klasse singt im Chor.","hilfe":"Wie viele Antworten fehlen?","plan":"Auch die übrigen Kinder der Klasse befragen.","abweg":"Nur die sechs Chorkinder nach ihren Liedern fragen.","grund":"Die 16 fehlenden Antworten können die Verteilung ändern. Sechs von acht ist eine Mehrheit unter den Antwortenden."},
          {"id":"NMG.8-1","spur":"Auf der Karte steht neben dem Haus ein Baum. Die andere Seite des Hauses fehlt auf der Karte.","erkannt":"Ein Baum ist eingezeichnet.","idee":"Am Haus wächst nur ein Baum.","hilfe":"Was liegt ausserhalb der Karte?","plan":"Auch die andere Seite des Hauses anschauen.","abweg":"Das Dach auf der Karte nachmalen.","grund":"Hinter dem Haus könnte ein weiterer Baum stehen. Der Ausschnitt zeigt nur eine Seite."},
          {"id":"NMG.8-3","spur":"Auf einer Karte ist der Weg durch den Wald kürzer als der Weg am Bach.","erkannt":"Die Waldstrecke ist auf der Karte kürzer.","idee":"Durch den Wald kommt man schneller ans Ziel.","hilfe":"Was kann auch auf einem kurzen Weg Zeit kosten?","plan":"Die Gehzeiten für beide Wege bei gleichem Start und Ziel vergleichen.","abweg":"Die Länge des Waldwegs auf der Karte erneut messen.","grund":"Ein steiler oder holpriger Weg kann länger dauern. Für die schnellere Strecke vergleichen wir die Zeiten."},
          {"id":"NMG.8-5","spur":"Im Quartierplan sind auf der Westseite acht Haltestellen markiert und auf der Ostseite vier.","erkannt":"Der Plan zeigt im Westen doppelt so viele Haltestellen.","idee":"Im Westen wohnen mehr Menschen in der Nähe einer Haltestelle.","hilfe":"Wie dicht wohnen die Menschen bei den Haltestellen?","plan":"Die Zahl der Menschen in gleicher Gehdistanz je Gebiet vergleichen und jede Person einmal zählen.","abweg":"Die Haltestellensymbole in beiden Gebieten nochmals zählen.","grund":"Dafür brauchen wir die Verteilung der Wohnhäuser. Wer bei zwei Haltestellen wohnt, zählt nur einmal."},
          {"id":"NMG.9-1","spur":"Auf dem alten Foto steht eine kleine Tanne vor der Tür. Auf dem neuen Foto steht dort eine grosse Tanne.","erkannt":"Auf dem neuen Foto ist die Tanne grösser.","idee":"Auf beiden Fotos ist es derselbe Baum.","hilfe":"Wurde der Baum einmal ersetzt?","plan":"Die Menschen fragen, die den Garten gepflegt haben.","abweg":"Die Fenster auf den Fotos zählen.","grund":"Eine neue Tanne kann am gleichen Ort stehen. Die Gartenleute können von einem Wechsel erzählen."},
          {"id":"NMG.9-3","spur":"Im Tagebuch von 1960 steht «Heute war ich zum ersten Mal im Kino.»","erkannt":"Die Person berichtet von ihrem ersten Kinobesuch.","idee":"Das Kino wurde 1960 eröffnet.","hilfe":"Für wen ist es das erste Mal?","plan":"Den Zeitungsbericht über die Eröffnung dieses Kinos suchen.","abweg":"Die Anzahl Seiten im Tagebuch zählen.","grund":"Ein erster Besuch kann lange nach der Eröffnung stattfinden. Der Eröffnungsbericht nennt das Ereignis für das Kino."},
          {"id":"NMG.9-5","spur":"Ein Foto von 1910 zeigt fünf Frauen an Webstühlen in einem Saal der Fabrik.","erkannt":"Auf dem Foto sind fünf Frauen an Webstühlen zu sehen.","idee":"In dieser Fabrik arbeiteten 1910 nur Frauen.","hilfe":"Welche Teile der Fabrik zeigt die Aufnahme?","plan":"Die vollständige Personalliste der Fabrik für 1910 prüfen.","abweg":"Die fünf Webstühle auf dem Foto vergleichen.","grund":"Ein Ausschnitt zeigt weder die anderen Räume noch die übrigen Schichten. Dafür braucht es eine umfassendere Quelle."},
          {"id":"NMG.10-1","spur":"Im Sitzkreis hebt Nia die Hand. Die Klasse sammelt Ideen für ein Spiel.","erkannt":"Nia meldet sich.","idee":"Nia will Fangen spielen.","hilfe":"Hat Nia schon etwas gesagt?","plan":"Nia erzählen lassen, was sie sagen möchte.","abweg":"Schauen, welche Hand Nia hebt.","grund":"Eine Hand kann auch eine Frage ankündigen. Nia kann ihren Wunsch selbst nennen."},
          {"id":"NMG.10-3","spur":"Beim Klassenrat stimmen neun Kinder für einen Ausflug und sieben für ein Fest. Zwei enthalten sich.","erkannt":"Der Ausflug erhält zwei Stimmen mehr als das Fest.","idee":"Die beiden Kinder, die sich enthalten, wollen keinen Ausflug.","hilfe":"Was bedeutet es, sich zu enthalten?","plan":"Die beiden dürfen freiwillig erklären, warum sie sich enthalten haben.","abweg":"Die neun Stimmen für den Ausflug erneut zählen.","grund":"Wer sich enthält, kann auch mit beiden Ideen einverstanden sein. Nur die Kinder selbst kennen ihre Gründe."},
          {"id":"NMG.10-5","spur":"Im Protokoll steht «Der Rat prüft den Antrag für einen Veloständer im Mai.»","erkannt":"Der Rat plant die Prüfung im Mai.","idee":"Im Mai beginnt der Bau des Veloständers.","hilfe":"Was ist der Unterschied zwischen einer Prüfung und einem Bauauftrag?","plan":"Nach einem Baubeschluss und dem vorgesehenen Starttermin suchen.","abweg":"Das Datum des Antrags nochmals nachlesen.","grund":"Ein Antrag kann abgelehnt werden. Selbst bei einer Zusage steht der Baubeginn erst im Terminplan."},
          {"id":"NMG.11-1","spur":"Mila behält einen halben Apfel und gibt Ben die andere Hälfte. Ben sagt nichts.","erkannt":"Beide haben ein Stück Apfel.","idee":"Ben findet das Teilen gerecht.","hilfe":"Was denkt Ben darüber?","plan":"Ben fragen, wie er die Teilung findet.","abweg":"Die Farbe der Schale vergleichen.","grund":"Ben könnte etwa lieber einen ganzen Apfel für später wollen. Er kann sagen, was für ihn fair ist."},
          {"id":"NMG.11-3","spur":"Zwei Teams erhalten je fünf Minuten am Spieltisch. Das eine Team hat zwei Kinder, das andere fünf.","erkannt":"Beide Teams haben gleich viel Zeit.","idee":"Jedes Kind war gleich lange an der Reihe.","hilfe":"Geht es um Teams oder einzelne Kinder?","plan":"Die Spielzeit jedes Kindes in beiden Teams vergleichen.","abweg":"Nur die fünf Minuten pro Team nachmessen.","grund":"Gleiche Zeit pro Team kann sich verschieden auf die Kinder verteilen. Es kommt auch darauf an, wer gleichzeitig spielt."},
          {"id":"NMG.11-5","spur":"Bei der Diskussion sagt Sam «Weniger Licht ist nachts besser für die Tiere.» Ira empfiehlt den gleichen Plan wie Sam.","erkannt":"Beide empfehlen denselben Plan.","idee":"Ira empfiehlt den Plan aus demselben Grund.","hilfe":"Wessen Begründung kennen wir?","plan":"Ira bitten, die eigene Empfehlung zu begründen.","abweg":"Die Stimmen für den Plan zusammenzählen.","grund":"Ira könnte auch Strom sparen wollen. Die gleiche Wahl lässt verschiedene Begründungen zu."},
          {"id":"NMG.12-1","spur":"Drei Kinder stellen beim Fest je ein Licht ins Fenster. Nur Jo sagt «Ich denke an Oma.»","erkannt":"Jo denkt laut eigener Aussage an Oma.","idee":"Alle drei denken an ihre Oma.","hilfe":"Wer hat etwas über das Licht erzählt?","plan":"Die anderen fragen, ob sie etwas dazu erzählen möchten.","abweg":"Die drei Lichter nochmals zählen.","grund":"Ein Licht kann für jedes Kind etwas anderes bedeuten. Wer möchte, darf davon erzählen."},
          {"id":"NMG.12-3","spur":"Im Bilderbuch legt eine Familie jeden Freitag Blumen auf den Tisch. Der Text nennt keinen Grund.","erkannt":"Die Familie legt freitags Blumen auf den Tisch.","idee":"Die Blumen gehören für diese Familie zu einem religiösen Brauch.","hilfe":"Ist der Sinn der Blumen erklärt?","plan":"Im zweiten Kapitel die Erklärung der Familie suchen.","abweg":"Die Farben der Blumen im ersten Kapitel zählen.","grund":"Blumen können auch ein Willkommensgruss sein. Die Bedeutung kann die Familie selbst erklären."},
          {"id":"NMG.12-5","spur":"Auf einem Bild sind zwei Gruppen im selben Raum zu sehen. Eine Bildlegende nennt eine stille Gedenkfeier.","erkannt":"Laut Bildlegende ist es eine Gedenkfeier.","idee":"Alle Anwesenden sprechen in Gedanken dasselbe Gebet.","hilfe":"Was kann man auf einem Bild über Gedanken erkennen?","plan":"Nach freiwilligen Berichten der Anwesenden über diesen Moment suchen.","abweg":"Die Sitzordnung auf dem Bild genauer betrachten.","grund":"Stille kann Raum für ein Gebet oder eine Erinnerung lassen. Ein einzelner Bericht steht nur für die erzählende Person."},
          {"id":"MI.1-1","spur":"Auf dem Plakat steht «Heute kommt der Zirkus!»","erkannt":"Das Plakat kündigt den Zirkus an.","idee":"Der Zirkus ist schon da.","hilfe":"Ist eine Ankündigung ein Bild von jetzt?","plan":"Beim Zirkusplatz nachfragen, ob der Zirkus angekommen ist.","abweg":"Die Buchstaben auf dem Plakat zählen.","grund":"Auf dem Plakat steht ein Plan. Der Zirkus könnte noch unterwegs sein."},
          {"id":"MI.1-3","spur":"In der Schulzeitung zeigen zwei Bilder dieselbe Szene aus dem Schulgarten. Unter einem steht «Foto vom Dienstag».","erkannt":"Bei einem Bild steht der Wochentag Dienstag.","idee":"Beide Bilder wurden am Dienstag aufgenommen.","hilfe":"Welches Bild hat eine Zeitangabe?","plan":"Die ursprünglichen Aufnahmen und die Angaben zu beiden prüfen.","abweg":"Beide Bilder auf dieselbe Grösse bringen.","grund":"Eine Szene kann an mehreren Tagen ähnlich aussehen. Für das zweite Bild fehlt noch eine Zeitangabe."},
          {"id":"MI.1-5","spur":"Drei Webseiten berichten von einem Rekord. Alle drei nennen den gleichen Vereinsbeitrag als einzige Quelle.","erkannt":"Alle drei Meldungen verweisen auf denselben Beitrag.","idee":"Drei Teams haben den Rekord unabhängig gemessen.","hilfe":"Wie viele Messungen sind tatsächlich beschrieben?","plan":"Nach getrennten Messprotokollen mit Angaben zu den Teams suchen.","abweg":"Die Anzahl der Webseiten mit derselben Meldung zählen.","grund":"Eine Meldung lässt sich beliebig oft kopieren. Für unabhängige Messungen braucht es getrennte Belege."},
          {"id":"MI.2-1","spur":"Nach einem Druck auf die Sterntaste fährt der Spielroboter ein Feld vor.","erkannt":"Der Roboter fährt bei diesem Druck ein Feld vor.","idee":"Der Roboter fährt bei jedem Druck ein Feld vor.","hilfe":"Was passiert beim nächsten Druck?","plan":"Die Taste mehrmals drücken und jeden Weg ansehen.","abweg":"Die Sterne auf der Taste zählen.","grund":"Der zweite Druck könnte etwas anderes auslösen. Jeder weitere Versuch liefert eine neue Spur."},
          {"id":"MI.2-5","spur":"Bei der Eingabe 4 geben zwei Programme beide 8 aus. Ein Programm verdoppelt, die Regel des zweiten ist verdeckt.","erkannt":"Für 4 liefern die Programme das gleiche Ergebnis.","idee":"Auch für 5 liefern beide Programme das gleiche Ergebnis.","hilfe":"Welche Eingabe wurde noch nicht getestet?","plan":"Bei beiden Programmen 5 eingeben und die Ausgaben vergleichen.","abweg":"Bei beiden Programmen nochmals 4 eingeben.","grund":"Die zweite Regel könnte auch «plus vier» lauten. Dann liefert 5 einmal 10 und einmal 9."}
        ]
        """#
        return (try? JSONDecoder().decode([Beispiel].self, from: Data(spurvergleichV1.utf8))) ?? []
    }()
}
