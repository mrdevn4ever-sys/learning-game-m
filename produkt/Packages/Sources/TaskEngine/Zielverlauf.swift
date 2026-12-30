/// Ein rein lesender Blick auf die zuletzt bestätigte Arbeit je Aufgabenart.
/// In der Kinderansicht bleiben die richtigen Antworten und die Codes verborgen.
/// Die Reihenfolge folgt dem Aufbau der Übung, nicht der Gerätezeit.
public extension Zielblick {
    struct Eintrag: Identifiable, Sendable, Equatable {
        public let id, titel, frage, ergebnis, hilfen, grenze: String
        public let zeit: Int64
    }

    var einträge: [Eintrag] {
        var liste = [Eintrag]()
        for b in teile {
            var grenze = "Die Antwort zeigt noch nicht, wie du vorgegangen bist."
            if b.kanton != b.versuch.kanton {
                grenze += " Begonnen in " + b.versuch.kanton.rawValue + "."
            }
            if b.id.teil == .anwenden || b.id.teil == .wiederholen {
                if let abstand = abstände[b.id] {
                    if abstand >= 86_400 {
                        grenze += " Laut Geräteuhr begann diese Aufgabe mindestens einen Tag nach deiner vorigen Übung. Der Einstieg zählt dabei nicht."
                    } else {
                        grenze += " Laut Geräteuhr begann die Aufgabe weniger als einen Tag nach deiner vorigen Übung. Der Einstieg zählt dabei nicht."
                    }
                } else {
                    grenze += " Eine frühere Übung mit sicherem Zeitabstand ist hier nicht belegt."
                }
            }
            var hilfen = b.hilfetext
            if let zusatz = zusatzverlauf[b.id] {
                hilfen = "Hauptaufgabe · " + hilfen + "\n" + zusatz
                if b.zeit > 0 { grenze += " Die Gerätezeit gehört zur Abgabe der Hauptaufgabe." }
            }
            liste.append(Eintrag(id: b.id.teil.rawValue, titel: b.id.teil.titel,
                frage: ziel.fall(b.id.teil).frage, ergebnis: b.ergebnis,
                hilfen: hilfen, grenze: grenze, zeit: b.zeit))
        }
        if let k = kurz {
            let erster = k.abgaben.first.map { "Erster Versuch · " + $0.beschreibung }
            let zweiter = k.abgaben.dropFirst().first.map { "Korrektur · " + $0.beschreibung }
            let selbst = k.selbstVerglichen ? "Die Lösung wurde zum eigenen Vergleich geöffnet." : nil
            let auskunft = [erster, zweiter, selbst].compactMap { $0 }.joined(separator: "\n")
            var dazu = [String]()
            if let text = k.nachtrag { dazu.append(text) }
            if k.schonBearbeitet { dazu.append("Du hast diese Aufgabe schon einmal geöffnet.") }
            if let hilfen = k.hilfenBeimVergleich { dazu.append(hilfen) }
            if k.formhinweis && k.abgaben.last?.formhinweis != true {
                dazu.append("Hinweis zur Antwortform angefragt.")
            }
            if k.formhilfe && k.abgaben.last?.formhilfe != true {
                dazu.append("Übung zur Antwortform angefragt.")
            }
            if k.klärung.benutzt {
                if let angabe = k.klärung.angabe { dazu.append("Eigene Angabe · " + angabe.text) }
                for blatt in k.klärung.blätter {
                    let stand = blatt.passt.map { $0 ? "Wahl passt" : "Wahl weicht ab" }
                        ?? (blatt.ausgelassen ? "ausgelassen" : "offen")
                    dazu.append(blatt.art.titel + " · " + stand + (blatt.vorlesen ? " · Vorlesen angefragt" : ""))
                }
            }
            if k.wechsel { dazu.append("Vergleich zur zweiten Aufgabe geöffnet.") }
            if let angabe = k.angabeZurZweitenAufgabe { dazu.append(angabe) }
            liste.append(Eintrag(id: "kurz", titel: "Kurzaufgabe", frage: k.frage.frage,
                ergebnis: auskunft, hilfen: dazu.joined(separator: "\n"),
                grenze: "Ein eigener Vergleich ist keine geprüfte Antwort. Dein Lösungsweg bleibt offen.",
                zeit: k.abschluss ?? k.abgaben.last?.zeit ?? 0))
        }
        if let a = modul {
            let tipp = a.mitTipp ? "Kartentipp geöffnet." : "Kartentipp blieb zu."
            liste.append(Eintrag(id: "modul", titel: "Modultest", frage: a.karte.frage,
                ergebnis: a.passt ? "Die Wahl passte." : "Die Wahl passte noch nicht.",
                hilfen: tipp + (a.tonAngefordert ? " Vorlesen angefragt." : ""),
                grenze: "Hier wurde nur deine Wahl geprüft.", zeit: a.zeit))
        }
        if let b = station {
            let s = b.blatt
            var infos = ["Tipps zum Auftrag · \(s.tipps) von 3."]
            if s.ton || s.stimme.nummer > 0 { infos.append("Ton angefragt.") }
            if s.material { infos.append("Werkzeug geöffnet.") }
            if s.worthilfe { infos.append("Wortkarte geöffnet.") }
            if s.lesefassung { infos.append("Lesefassung geöffnet.") }
            // Die Kontrollfrage hat eine Abgabe. Die zwei Vergleiche
            // gehören zur zweiten Aufgabe und haben je eine eigene Angabe.
            if let zuerst = b.ersterWeg {
                infos.append(zuerst.verlaufstext)
            } else {
                let titel = b.zweite.sichtbar ? "Erster Vergleich · " : ""
                infos.append(titel + b.zweite.beschreibung)
            }
            if let erneut = b.erneuterWeg { infos.append(erneut.verlaufstext) }
            liste.append(Eintrag(id: "station", titel: "Verbundene Station · " + s.station.titel,
                frage: s.fragestellung, ergebnis: b.ergebnis, hilfen: infos.joined(separator: "\n"),
                grenze: "Hier zählt nur die Kontrollfrage der Station. Sie gehört zu einem verwandten Thema.",
                zeit: b.zeit))
        }
        if let b = tagesangabe {
            liste.append(Eintrag(id: "tag", titel: "Tagesziel · " + b.id.art.titel, frage: b.aufgabe,
                ergebnis: b.status, hilfen: b.vergleich ? "Beispielweg geöffnet." : "Beispielweg blieb zu.",
                grenze: "Das ist deine Einschätzung. Die App hat deine Arbeit nicht geprüft.", zeit: b.ende ?? 0))
        }
        return liste
    }

    /// Kein Anspruch auf Eigenständigkeit. Ein früherer Eintrag wird auch
    /// nach einer neueren Lösung mit Hilfe nicht als deren Ergebnis ausgegeben.
    var ersteKurzantwortOhneHilfe: String? {
        guard let k = kurzOhneTipp, let a = k.abgaben.first else { return nil }
        let stand = k.id == kurz?.id ? "In diesem Versuch" : "In einem früheren Versuch"
        let wert = a.befund.passt ? "passte die erste gewertete Abgabe." : "wich die erste gewertete Abgabe ab."
        return stand + " " + wert + " Bis dahin ist keine Anfrage für Tipp, Beispiel, Formhilfe oder Vorlesen vermerkt. In älteren Heften konnten Formhinweise ohne Vermerk erscheinen. Andere Hilfen bleiben unbekannt."
    }
}

extension Zielprobe {
    /// Die gewählte Antwort kann die Lösung verraten. Der Rückblick
    /// benennt nur die Art des Vergleichs und den Stand je Zusatzfrage.
    var verlaufstext: String {
        var zeilen = [String]()
        if let angabe { zeilen.append("Eigene Angabe · " + angabe.text) }
        for b in blätter {
            var teile = ["Zusatzfrage «" + b.art.titel + "»"]
            if let eingabe = b.eingabe, let vergleich = b.vergleich {
                let art = switch eingabe {
                case .auswahl: "Wahl"
                case .tastatur: "Eingabe"
                case .schreibblattV1: "Zahl vom Schreibblatt"
                }
                teile.append(art + (vergleich == .ziel ? " passte." : " passte noch nicht."))
            } else {
                teile.append(b.ausgelassen ? "Ohne Antwort ausgelassen." : "Noch offen.")
            }
            if b.tipp { teile.append("Tipp geöffnet.") }
            if b.vorlesen { teile.append("Vorlesen angefragt.") }
            if b.zurückZurEingabe || (b.auswahl && b.vergleich == nil) {
                teile.append("Antwortmöglichkeiten geöffnet.")
            }
            zeilen.append(teile.joined(separator: " "))
        }
        return zeilen.joined(separator: "\n")
    }
}

private extension Stationsjournal.Eigenweg {
    /// Keine Lösung im Verlauf. Auch ein Vergleich ohne Angabe kann
    /// noch offen oder bereits ausdrücklich abgeschlossen sein.
    var verlaufstext: String {
        var teile = [abruf.titel + " · Hilfen geöffnet · \(hilfen) von 2."]
        if mitVorlage { teile.append("Erste Aufgabe nochmals geöffnet.") }
        if let form { teile.append(form.meldung) }
        switch vergleich {
        case .verdeckt:
            teile.append("Vergleich noch geschlossen.")
        case .verglichen:
            teile.append(fertig ? "Vergleich ohne eigene Einschätzung abgeschlossen." :
                "Vergleich geöffnet. Abschluss noch offen.")
        case .eigeneAngabe(let wert):
            teile.append("Eigene Einschätzung · " + wert.titel)
        }
        teile.append("Die App hat deinen eigenen Weg nicht geprüft.")
        return teile.joined(separator: " ")
    }
}
