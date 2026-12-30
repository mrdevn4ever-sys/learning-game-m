/// Eine flüchtige Übersicht. Die Regeln für Fälligkeit und für neue Versuche
/// bleiben bei den jeweiligen Heften. Keine zweite Speicherung von Antworten.
public struct Wiederblick: Equatable, Sendable {
    public enum Weg: Hashable, Sendable {
        case lektion(String), karte(String), kurz(String)
        case denk(Denkkennung), zuggeschichte
        case atelier(Atelierplan.Ziel), tag(String), anwendung(String, Zielweg.Teil)
        case fallprobe(String)
        case station(String), paar(String), forschen(String)
        case jahr(Jahresmappe.Kennung)
        case modul(String), modulpause(Int), übungsweg(String)
        case satz(String), wort(String, Sprachjournal.Richtung)
        case nachricht(String, Int)
    }

    public struct Punkt: Equatable, Identifiable, Sendable {
        public let kanton: Reisekanton
        public let klasse: Int
        public let fach: Reisefach
        public let titel: String
        public let art: String
        public let weg: Weg
        public let fortsetzen: Bool
        // Die Listen-ID bleibt stabil. Eine veraltete Zeile darf aber
        // keinen inzwischen neu begonnenen Versuch mehr öffnen.
        fileprivate var bezug = [Int]()
        fileprivate var freieModulfrage = false

        public var aktion: String {
            if fortsetzen { return "Weiter" }
            if freieModulfrage { return "Ausprobieren" }
            switch weg {
            case .anwendung, .zuggeschichte: return "Anwenden"
            default: return "Wiederholen"
            }
        }

        public var ansage: String {
            func satz(_ text: String) -> String {
                let beendet = text.hasSuffix(".") || text.hasSuffix("?") || text.hasSuffix("!")
                return text + (beendet ? " " : ". ")
            }
            return satz(aktion) + satz(fach.titel) + satz(titel) + satz(art) +
                "Tippe auf das Thema, wenn du beginnen möchtest."
        }

        public var id: String {
            let kennung: String
            switch weg {
            case .atelier(let z): kennung = "atelier-\(z.reihe)-\(z.stand)-\(z.stelle)"
            case .tag(let id): kennung = "tag-" + id
            case .anwendung(let id, let teil): kennung = "anwendung-" + id + "-" + teil.rawValue
            case .zuggeschichte: kennung = "legeweg-zug"
            case .denk(let id): kennung = "denk-\(id.gebiet.rawValue)-\(id.lauf)"
            case .lektion(let id): kennung = "lektion-" + id
            case .karte(let id): kennung = "karte-" + id
            case .kurz(let id): kennung = "kurz-" + id
            case .fallprobe(let code): kennung = "fallprobe-" + code
            case .station(let code): kennung = "station-" + code
            case .paar(let code): kennung = "paar-" + code
            case .forschen(let id): kennung = "forschen-" + id
            case .jahr(let id): kennung = "jahr-" + id.id
            case .modul(let id): kennung = "modul-" + id
            case .modulpause(let nr): kennung = "modulpause-" + String(nr)
            case .übungsweg(let id): kennung = "ziel-" + id
            case .nachricht(let id, let nr): kennung = "post-" + id + "-" + String(nr)
            case .satz(let code): kennung = "satz-" + code
            case .wort(let code, let richtung): kennung = "wort-" + richtung.rawValue + "-" + code
            }
            return "\(kanton.rawValue)-\(klasse)-" + kennung
        }
    }

    /// Die Vorschau besitzt absichtlich keinen Weg zum Öffnen. Erst die
    /// erneute Auswertung zum Termin entscheidet über die nächste Aufgabe.
    public struct Ausblick: Equatable, Sendable {
        public let ab: Int64
        public let fach: Reisefach?
        public let thema: String
        public let art: String

        public var bezeichnung: String {
            let teile = [fach?.titel, thema, art].compactMap { $0 }.filter { !$0.isEmpty }
            return teile.joined(separator: " · ")
        }
    }

    private let ausblicke: [Reisefach: Ausblick]
    private let zuerst: Ausblick?
    public let nächsterWechsel: Int64?

    public func ausblick(_ fach: Reisefach? = nil) -> Ausblick? {
        guard let fach else { return zuerst }
        return ausblicke[fach]
    }

    public let punkte: [Punkt]
    /// Der Termin einer anderen Anwendung gehört nicht zum Aufgabentermin.
    public let anwendungen: [Punkt]
    public let zeitUnklar: Bool
    public let werkstätten: Int
    public let werkstattNeu: Int
    public let werkstattUhr: Bool

    public var werkstattWeg: String? {
        if werkstattUhr { return "Meine Werkstätten · Uhr prüfen" }
        if werkstattNeu > 0 {
            let menge = werkstattNeu == 1 ? "Einen Termin neu wählen" : "\(werkstattNeu) Termine neu wählen"
            if werkstätten > 0 { return "Meine Werkstätten · \(werkstätten) zum Wiederholen. " + menge }
            return "Meine Werkstätten · " + menge
        }
        return werkstätten > 0 ? "Meine Werkstätten · \(werkstätten) zum Wiederholen" : nil
    }
    public let kartenpause: Bool

    /// Ein Termin kann die einzige sichtbare Zeile eines Fachs sein. Auch bei
    /// einer inzwischen leeren Auswahl bleibt der Wechsel zu allen Fächern möglich.
    public func fachwahl(_ angebot: [Reisefach], gewählt: Reisefach?)
        -> (fächer: [Reisefach], aktiv: Reisefach?, filterZeigen: Bool) {
        let fächer = angebot.filter { fach in
            ausblicke[fach] != nil || punkte.contains { $0.fach == fach }
                || anwendungen.contains { $0.fach == fach }
        }
        let aktiv = gewählt.flatMap { fächer.contains($0) ? $0 : nil }
        return (fächer, aktiv, fächer.count > 1 || gewählt != nil)
    }

    public func leerhinweis(_ fach: Reisefach?) -> String {
        if fach != nil {
            return zeitUnklar ? "Für dieses Fach gibt es gerade keine weiteren Vorschläge."
                : "In diesem Fach ist gerade nichts fällig."
        }
        return kartenpause || werkstattWeg != nil || zeitUnklar
            ? "Für diese Klasse gibt es gerade keine weiteren Vorschläge."
            : "Hier ist gerade nichts fällig. Entdecke ein Thema oder stelle eine Frage."
    }

    /// Gleiche Auswahl wie die sichtbare Liste. Ein Filter gilt auch
    /// für die Anwendungen, nicht für die separate Werkstatt- und Kartenpause.
    public func ansage(_ fach: Reisefach? = nil) -> String {
        let wahl = bereich(fach)
        let andere = anwendungen.filter { fach == nil || $0.fach == fach }.count
        let weiter = wahl.filter(\.fortsetzen).count
        var text = ["Heute wiederholen.", fach.map { "Du hörst die Übersicht für " + $0.titel + "." } ?? "Alle Fächer."]
        if zeitUnklar { text.append("Bei einigen Aufgaben ist die Uhrzeit unklar. Dafür gibt es keinen Termin.") }
        if werkstattUhr { text.append("Öffne Meine Werkstätten und prüfe die Uhr mit einer erwachsenen Person.") }
        if werkstattNeu > 0 {
            text.append(werkstattNeu == 1 ? "Unter «Meine Werkstätten» kannst du einen Termin neu wählen."
                        : "Unter «Meine Werkstätten» kannst du \(werkstattNeu) Termine neu wählen.")
        }
        if kartenpause { text.append("Eine Kartenrunde ist pausiert. Du kannst sie fortsetzen.") }
        if werkstätten > 0 { text.append("Werkstätten zum Wiederholen: \(werkstätten).") }
        if wahl.isEmpty && andere == 0 {
            text.append(leerhinweis(fach))
        } else {
            if weiter > 0 { text.append("Aufgaben zum Weitermachen: \(weiter).") }
            if wahl.count > weiter { text.append("Zum Wiederholen: \(wahl.count - weiter).") }
            if andere > 0 { text.append("Mit einer anderen Aufgabe ausprobieren: \(andere).") }
            text.append("Höre die Vorschläge einzeln an. Du entscheidest, womit du beginnst.")
        }
        return text.joined(separator: " ")
    }

    public func bereich(_ fach: Reisefach?) -> [Punkt] {
        guard let fach else { return punkte }
        return punkte.filter { $0.fach == fach }
    }

    public init(_ h: Lernreise, jetzt: Int64) {
        let k = h.kanton, klasse = h.stufe
        let pause = h.pause(fach: nil) != nil
        guard h.runde == nil, h.legeweg == nil else {
            punkte = []
            anwendungen = []
            zeitUnklar = false
            werkstätten = 0
            werkstattUhr = false
            werkstattNeu = 0
            kartenpause = false
            ausblicke = [:]
            zuerst = nil
            nächsterWechsel = nil
            return
        }
        kartenpause = pause
        let gültig = (1...253_402_300_799).contains(jetzt)
        let termine = h.werkstattplan(jetzt: jetzt)
        werkstätten = gültig ? termine.filter(\.fällig).count : 0
        werkstattUhr = !termine.isEmpty && !h.werkstattzeitGültig(jetzt)
        werkstattNeu = werkstattUhr ? 0 : termine.filter(\.uhrUnsicher).count
        var unsicher = !gültig || werkstattUhr
        let erlaubt = Set(h.fächer)
        // Derselbe Termin wie im jeweiligen Heft. Ein Rücksprung, eine
        // offene Aufgabe oder ein anderes Profil darf keinen Termin erfinden.
        var nächster: Int64?
        var proFach = [Reisefach: Ausblick]()
        var erster: Ausblick?
        func vormerken(_ ab: Int64?, _ fach: Reisefach?, _ thema: String, _ art: String,
                       anzeigen: Bool = true) {
            guard gültig, let ab, jetzt < ab, ab <= 253_402_300_799 else { return }
            if let fach, !erlaubt.contains(fach) { return }
            nächster = min(nächster ?? ab, ab)
            guard anzeigen else { return }
            let v = Ausblick(ab: ab, fach: fach, thema: thema, art: art)
            if ab < (erster?.ab ?? Int64.max) { erster = v }
            if let fach, ab < (proFach[fach]?.ab ?? Int64.max) { proFach[fach] = v }
        }
        for t in termine where !t.uhrUnsicher && !t.fällig {
            if let fall = Forscherfall.alle.first(where: { $0.id == t.id && $0.klasse == klasse }) {
                vormerken(t.fälligAb, fall.fach, fall.titel, "Meine Werkstätten")
            } else if let praxis = Praxisangebot.alle.first(where: { $0.id == t.id && $0.klasse == klasse }) {
                vormerken(t.fälligAb, praxis.fach, praxis.titel, "Meine Werkstätten")
            } else if let serie = Sprachmittlung.alle.first(where: { $0.id == t.id && $0.stufe == klasse }),
                      let fach = Reisefach(rawValue: serie.fach) {
                vormerken(t.fälligAb, fach, serie.titel, "Meine Werkstätten")
            } else {
                vormerken(t.fälligAb, nil, "Meine Werkstätten", "")
            }
        }
        var ziele = Set<Weg>()
        var liste = [Punkt]()
        var transfer = [Punkt]()
        var modulübungen = [Punkt]()
        func aufnehmen(_ fach: Reisefach, _ titel: String, _ art: String, _ weg: Weg,
                       weiter: Bool = false, bezug: [Int] = []) {
            guard erlaubt.contains(fach), (gültig || weiter), ziele.insert(weg).inserted else { return }
            liste.append(Punkt(kanton: k, klasse: klasse, fach: fach, titel: titel,
                               art: art, weg: weg, fortsetzen: weiter, bezug: bezug))
        }
        if !h.legeeinträge.isEmpty, let v = Legevorschlag(heft: h, jetzt: jetzt) {
            if v.zeitUnklar { unsicher = true }
            vormerken(v.geschichteAb, .mathematik, Legeweg.Aufgabe.zug.titel, "Eine Geschichte mit zwei Mengen")
            if v.nachPause && v.aufgabe == .zug {
                transfer.append(Punkt(kanton: k, klasse: klasse, fach: .mathematik,
                                      titel: v.aufgabe.titel, art: "Eine Geschichte mit zwei Mengen",
                                      weg: .zuggeschichte, fortsetzen: false, bezug: [v.bezug]))
            }
        }
        // Eine Pause sperrt genau dieses Fach für weitere Modulrunden.
        // Auch eine bereits bestätigte Wahl wird an Ort und Stelle fortgesetzt.
        if !h.modulspuren.isEmpty {
            let bearbeitet = Set(h.modulspuren.compactMap { spur -> Reisefach? in
                guard spur.kanton == k, let frage = Modulfrage.finden(spur.id),
                      frage.karte.stufe == klasse else { return nil }
                return frage.karte.fach
            })
            for fach in h.fächer where bearbeitet.contains(fach) {
                if let r = h.modulpause(fach) {
                    let stand = "Frage \(r.index + 1) von \(r.karten.count)"
                    aufnehmen(fach, "Modultest", stand, .modulpause(r.nummer), weiter: true, bezug: [r.anzeigeSchritt])
                    continue
                }
                guard let b = Jahresbilanz(heft: h, fach: fach, jetzt: jetzt, auswahl: .mitAnwendung) else { continue }
                for a in b.abschnitte {
                    guard let plan = a.plan else { continue }
                    // Die andere Frage aus der Schlussansicht bleibt auch nach
                    // dem Schliessen der Runde erreichbar. Es gibt dafür keine
                    // Frist und eine ausgelassene Karte ist keine Fehlwahl.
                    if plan.tage == nil {
                        guard gültig, !plan.zuletztÜbersprungen, let letzte = a.letzte,
                              letzte.karte.id != a.frage.id, !letzte.passt || letzte.mitTipp else { continue }
                        let fallart = a.schonGezeigt ? "Bekannte Modulfrage. " : "Neue Modulfrage. "
                        let grund: String
                        if letzte.passt {
                            grund = "Die letzte Wahl passte. Der Tipp war offen. Probiere es zuerst selbst."
                        } else if letzte.mitTipp {
                            grund = "Die letzte Wahl passte noch nicht. Der Tipp war offen. Was ist diesmal gefragt?"
                        } else {
                            grund = "Die letzte Wahl passte noch nicht. Was sollst du diesmal herausfinden?"
                        }
                        modulübungen.append(Punkt(kanton: k, klasse: klasse, fach: fach, titel: a.ziel.titel,
                                                 art: fallart + grund, weg: .modul(a.frage.id), fortsetzen: false,
                                                 bezug: [a.abgaben, letzte.anzeigeSchritt], freieModulfrage: true))
                        continue
                    }
                    if plan.fälligAb == nil { unsicher = true }
                    vormerken(plan.fälligAb, fach, a.ziel.titel, "Modulfrage")
                    if plan.fällig { aufnehmen(fach, a.ziel.titel, "Modulfrage", .modul(a.frage.id), bezug: [a.abgaben]) }
                }
            }
        }
        // Der Übungstermin gehört zum Lernziel. Bereits angefangene Blätter
        // bleiben unter «Hier weitermachen», auch bei einer offenen Rückfrage.
        let journal = h.zieljournal
        if !journal.belege.isEmpty {
            for z in Zielweg.angebot(k, klasse) {
                let e = journal.empfehlung(z.id, jetzt: jetzt, kanton: k)
                if e.zeitOffen { unsicher = true }
                let offene = journal.spur(z.id).offen
                if offene[e.teil] == nil && !offene.values.contains(where: { $0.kanton == k })
                    && journal.fortsetzen(z.id, kanton: k) == nil {
                    vormerken(e.ab, z.fach, z.titel, "Übungsweg")
                    guard e.fällig else { continue }
                    aufnehmen(z.fach, z.titel, "Übungsweg", .übungsweg(z.id), bezug: Zielweg.Teil.allCases.map { journal.nächste(z.id, $0).nummer })
                }
            }
        }
        // Bereits begonnene Satzpaare führen zur zweiten Aufgabe. Sie sind
        // keine Wiederholung und erhalten in der Ansicht ein eigenes Zeichen.
        if !h.sprache.einträge.isEmpty {
            for fach in [Reisefach.englisch, .franzoesisch] where erlaubt.contains(fach) {
                if let serie = Sprachmittlung.angebot(fach, klasse: klasse, kanton: k) {
                    for nr in serie.meldungen.indices {
                        guard let p = h.sprache.poststand(serie.id, nummer: nr, ort: k, jetzt: jetzt) else { continue }
                        if p.stand == .zeitUnklar { unsicher = true }
                        vormerken(h.sprache.nachrichtentermin(serie.id, nummer: nr, ort: k, jetzt: jetzt)?.ab,
                                 fach, serie.titel, "Nachricht \(nr + 1) auf Deutsch weitergeben")
                        if p.stand == .fällig {
                            aufnehmen(fach, serie.titel, "Nachricht \(nr + 1) auf Deutsch weitergeben",
                                      .nachricht(serie.id, nr), bezug: [p.index])
                        }
                    }
                }
                for s in Sprachjournal.vorrat(k, klasse, fach) {
                    let satz = h.sprache.satzstand(s, jetzt: jetzt)
                    let thema = s.bereich + " · " + s.kartenthema
                    if satz == .offen || satz == .fällig {
                        aufnehmen(fach, thema, satz == .offen ? "Zweiten Satz schreiben" : "Sätze bauen",
                                  .satz(s.code), weiter: satz == .offen, bezug: [h.sprache.letzterIndex(s)])
                    }
                    if satz == .zeitUnklar { unsicher = true }
                    if case .warten(let ab) = satz { vormerken(ab, fach, thema, "Sätze bauen") }
                    if satz == .nochmals {
                        vormerken(h.sprache.satztermin(s, jetzt: jetzt)?.ab, fach, thema, "Sätze bauen")
                    }
                    for r in Sprachjournal.Richtung.allCases {
                        switch h.sprache.stand(s, r, jetzt: jetzt) {
                        case .fällig: aufnehmen(fach, thema, "Wortkarte · " + r.titel, .wort(s.code, r), bezug: [h.sprache.letzterIndex(s, richtung: r)])
                        case .zeitUnklar: unsicher = true
                        case .warten(let ab): vormerken(ab, fach, thema, "Wortkarte · " + r.titel)
                        case .nochmals:
                            vormerken(h.sprache.worttermin(s, r, jetzt: jetzt)?.ab, fach, thema, "Wortkarte · " + r.titel)
                        default: break
                        }
                    }
                }
            }
        }
        for v in h.lektionen.plan(k, klasse, jetzt: jetzt) {
            if v.termin == nil { unsicher = true }
            vormerken(v.termin, v.eintrag.lektion.fach, v.eintrag.lektion.titel, "Lektionscheck")
            if v.fällig {
                let l = v.eintrag.lektion
                aufnehmen(l.fach, l.titel, "Lektionscheck", .lektion(l.id), bezug: [v.eintrag.id])
            }
        }
        for b in h.freiheft.blätter.reversed() where b.id.ort == k && b.frage.klasse == klasse && b.fertig {
            guard h.freiheft.letztes(b.id.ziel, ort: k)?.id == b.id else { continue }
            guard let ab = h.freiheft.nächsterTag(b, jetzt: jetzt) else { unsicher = true; continue }
            vormerken(ab, b.frage.fach, b.frage.titel, "Kurzaufgabe")
            if jetzt >= ab { aufnehmen(b.frage.fach, b.frage.titel, "Kurzaufgabe", .kurz(b.id.ziel), bezug: [b.id.nummer]) }
        }
        // Ein Tagesblatt, die Kurzaufgabe und die andere Anwendung haben
        // eigene Fristen. Ein offenes Tagesblatt hat im Tagesheft Vorrang.
        if !h.tagesheft.blätter.isEmpty || !h.freiheft.blätter.isEmpty {
            let aktiv = h.tagesheft.aktiv(k, klasse: klasse)
            if let b = aktiv {
                aufnehmen(b.weg.frage.fach, b.weg.frage.titel, "Tagesziel", .tag(b.id.ziel), weiter: true, bezug: [b.id.nummer])
            }
            let wege = Tagesweg.angebot(k, klasse: klasse)
            for idee in h.tagesideen(wege, jetzt: jetzt) {
                let frage = idee.weg.frage
                if idee.zeitOffen { unsicher = true }
                if aktiv == nil { vormerken(idee.tagesfrist, frage.fach, frage.titel, "Tagesziel") }
                if let a = idee.wiederaufnahme, a.belegtIn == nil,
                   h.freiheft.letztes(idee.id, ort: k)?.fertig == true {
                    vormerken(a.ab, frage.fach, frage.titel, "Andere Anwendung nach der Kurzaufgabe")
                }
                if aktiv == nil, idee.tageszielFällig {
                    aufnehmen(frage.fach, frage.titel, "Tagesziel", .tag(idee.id), bezug: [h.tagesheft.letzterEintrag(k, ziel: idee.id)?.id.nummer ?? 0])
                }
                if let a = idee.wiederaufnahme, a.fällig, a.belegtIn == nil, gültig,
                   erlaubt.contains(frage.fach), h.freiheft.letztes(idee.id, ort: k)?.fertig == true {
                    let offen = journal.spur(idee.id).offen[a.teil]
                    let rückfrage = journal.offeneFrage(idee.id, a.teil, kanton: k)
                    let bezug = [h.freiheft.letztes(idee.id, ort: k)?.id.nummer ?? 0,
                                 journal.nächste(idee.id, a.teil).nummer, rückfrage?.nummer ?? 0]
                    transfer.append(Punkt(kanton: k, klasse: klasse, fach: frage.fach, titel: frage.titel,
                                          art: "Andere Anwendung nach der Kurzaufgabe",
                                          weg: .anwendung(idee.id, a.teil),
                                          fortsetzen: offen?.kanton == k || rückfrage != nil, bezug: bezug))
                }
            }
        }
        for b in h.atelier.fällig(k, klasse, jetzt: jetzt) {
            if let fall = b.nächstes.fall {
                aufnehmen(.mathematik, fall.titel, "Matheatelier · andere Zahlen", .atelier(b.nächstes))
            }
        }
        for b in (0..<3).compactMap({ h.atelier.blatt(k, klasse, $0) }) {
            guard h.atelier.uhrStimmt(b.ziel, jetzt: jetzt) else { unsicher = true; continue }
            if let fall = b.nächstes.fall {
                vormerken(b.ab, .mathematik, fall.titel, "Matheatelier · andere Zahlen")
            }
        }
        var jahre = Set<String>()
        for b in h.jahresmappe.blätter.reversed() where b.id.ort == k && b.aufgabe.stufe == klasse {
            guard jahre.insert(b.id.aufgabe).inserted else { continue }
            switch h.jahresmappe.empfehlung(b.id, jetzt: jetzt) {
            case .fällig:
                aufnehmen(b.aufgabe.fach, b.aufgabe.titel,
                          b.phase == .pause ? "Zweiter Jahresauftrag" : "Jahresauftrag", .jahr(b.id))
            case .zeitOffen: unsicher = true
            case .inTagen:
                vormerken(h.jahresmappe.termin(b.id, jetzt: jetzt), b.aufgabe.fach, b.aufgabe.titel,
                         b.phase == .pause ? "Zweiter Jahresauftrag" : "Jahresauftrag")
            case nil: break
            }
        }
        for b in h.forschen.abschlüsse.reversed() where b.id.ort == k && b.runde.fall.klasse == klasse {
            let f = b.runde.fall
            guard h.forschen.letzter(k, f.id)?.id == b.id else { continue }
            switch h.forschen.stand(k, f.id, jetzt: jetzt) {
            case .warten(let ab): vormerken(ab, f.fach, f.titel, "Forscherfall")
            case .nochmals:
                vormerken(h.forschen.termin(k, f.id, jetzt: jetzt)?.ab, f.fach, f.titel, "Forscherfall")
            case .fällig: aufnehmen(f.fach, f.titel, "Forscherfall", .forschen(f.id), bezug: [b.id.nummer])
            case .zeitUnklar: unsicher = true
            default: break
            }
        }
        for b in h.fallheft.belege.reversed() where b.blatt.id.kanton == k {
            let id = b.blatt.id
            guard h.fallheft.letzter(k, id.code)?.blatt.id == id, let s = Lernstation.finden(id.code),
                  s.klasse == klasse, s.passt(in: k) else { continue }
            switch h.fallheft.stand(k, id.code, jetzt: jetzt) {
            case .warten(let ab): vormerken(ab, s.fach, s.begriff ?? s.titel, "Fall noch einmal lösen")
            case .fällig: aufnehmen(s.fach, s.begriff ?? s.titel, "Fall noch einmal lösen", .fallprobe(s.code), bezug: [id.nummer])
            case .zeitUnklar: unsicher = true
            default: break
            }
        }
        for b in h.stationen.belege.reversed() where b.id.kanton == k && b.blatt.station.klasse == klasse {
            let s = b.blatt.station
            guard h.stationen.letzter(k, s.code)?.id == b.id else { continue }
            switch h.stationen.stand(k, s.code, jetzt: jetzt) {
            case .warten(let ab): vormerken(ab, s.fach, s.titel, "Lernstation")
            case .nochmals:
                vormerken(h.stationen.termin(k, s.code, jetzt: jetzt), s.fach, s.titel, "Lernstation")
            case .fällig: aufnehmen(s.fach, s.titel, "Lernstation", .station(s.code), bezug: [b.id.nummer])
            case .zeitUnklar: unsicher = true
            default: break
            }
        }
        for journal in [h.mathejournal, h.deutschjournal] {
            for e in journal.einträge.reversed() where e.blatt.id.kanton == k {
                let c = e.blatt.id.code
                guard journal.letzter(k, c)?.blatt.id == e.blatt.id,
                      journal.blatt(k, c) == nil, let s = Lernstation.finden(c),
                      s.klasse == klasse, s.passt(in: k) else { continue }
                let ab = journal.termin(k, c, jetzt: jetzt)
                if ab == nil { unsicher = true }
                vormerken(ab, s.fach, s.titel, "Zwei Aufgaben")
                if journal.fällig(k, c, jetzt: jetzt) {
                    aufnehmen(s.fach, s.titel, "Zwei Aufgaben", .paar(c), bezug: [e.blatt.id.nummer])
                }
            }
        }
        // Ein offener Kartenversuch muss zuerst beendet werden. Die App
        // kann daneben keine zweite Wiederholungsrunde anlegen.
        if !pause && !h.verlauf.isEmpty {
            let kompass = Lernkompass(heft: h, jetzt: jetzt)
            let inArbeit = h.pausierteSpielkarten
            if kompass.zeitUnklar { unsicher = true }
            for t in kompass.themen {
                let a = t.letzte
                guard a.kanton == k, a.karte.stufe == klasse, !inArbeit.contains(a.karte.id),
                      Lernkompass.aktiv(a.karte) else { continue }
                vormerken(t.fälligAb, t.lektion.fach, t.lektion.titel, "Spielkarte")
                guard t.fällig else { continue }
                aufnehmen(t.lektion.fach, t.lektion.titel, "Spielkarte", .karte(a.karte.id), bezug: [a.anzeigeSchritt])
            }
        }
        // Im Heft ist für jedes Thema nur der letzte Durchlauf fällig.
        // Alte Fristen verschwinden bei der ersten bewussten Wiederaufnahme.
        for g in Denkgebiet.allCases {
            let id = h.denkbuch.kennung(g, ort: k.rawValue, klasse: klasse)
            guard h.denkbuch.fertig(id) else { continue }
            let sicher = h.denkbuch.frist(id, jetzt: jetzt) != nil
            if !sicher { unsicher = true }
            // Nach einem Uhrbruch ist ein freiwilliger Vorschlag möglich,
            // aber der Zeitpunkt dafür ist kein belegter Lernabstand.
            vormerken(h.denkbuch.vorschlagAb(id, jetzt: jetzt), g.fach, g.titel, "Noch einmal anders", anzeigen: sicher)
            if h.denkbuch.wiederholungFällig(id, jetzt: jetzt) {
                aufnehmen(g.fach, g.titel, "Noch einmal anders · dieselben drei Aufgaben", .denk(id))
            }
        }
        // Bei mehreren Fächern steht zunächst eines pro Fach bereit. Keine
        // Rangliste der Leistungen und kein Drängen zu einer Tagesmenge.
        var gesehen = Set<Reisefach>(), ordnung = [Punkt](), rest = [Punkt]()
        for p in liste {
            if gesehen.insert(p.fach).inserted { ordnung.append(p) } else { rest.append(p) }
        }
        punkte = ordnung + rest
        anwendungen = transfer + modulübungen
        zeitUnklar = unsicher
        nächsterWechsel = nächster
        zuerst = erster
        ausblicke = proFach
    }
}

extension Lernreise {
    public func modulaktion(_ p: Wiederblick.Punkt, jetzt: Int64) -> Aktion? {
        guard verfügbar(p, jetzt: jetzt) else { return nil }
        switch p.weg {
        case .modul(let id): return .modultestV1(p.fach, [id])
        case .modulpause(let nr): return .fortsetzen(nr)
        default: return nil
        }
    }

    /// Vor dem Öffnen erneut am tatsächlichen Profil und der aktuellen
    /// Gerätezeit prüfen. Alte oder inzwischen erledigte Zeilen verfallen.
    public func verfügbar(_ p: Wiederblick.Punkt, jetzt: Int64) -> Bool {
        guard p.kanton == kanton, p.klasse == stufe else { return false }
        let plan = Wiederblick(self, jetzt: jetzt)
        return plan.punkte.contains(p) || plan.anwendungen.contains(p)
    }
}
