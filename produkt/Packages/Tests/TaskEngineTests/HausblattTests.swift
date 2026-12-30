import Foundation
import Testing
import TaskEngine

struct HausblattTests {
    @Test func zeitpauseBrauchtFreigabeUndBewahrtLetzteAenderungMitUrsprung() throws {
        var pause = Zeitpause()
        let id = UUID()
        var alt = Hausblatt(kanton: .bern, klasse: 4)
        alt.auftrag = "Zeichne zwei Kreise."
        var neu = alt
        neu.weg = "Links ist ein Kreis."
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: neu, ursprung: alt)
        pause.anhalten(profil: .fuchs)
        pause.freigeben(profil: .fuchs)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: neu, ursprung: alt)
        neu.fassung = "Rechts ist der zweite Kreis."
        neu.schlüssel = .zeichnen
        neu.skizze = Data([1, 2, 3])
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: neu, ursprung: alt)
        pause.freigeben(profil: .fuchs)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
        #expect(!pause.wartet(profil: .fuchs, fach: .hausaufgaben))
        pause.anhalten(profil: .fuchs)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
        #expect(pause.wartet(profil: .fuchs, fach: .hausaufgaben))
        #expect(!pause.wartet(profil: .hase, fach: .hausaufgaben))
        #expect(!pause.wartet(profil: .fuchs, fach: .deutsch))
        pause.entfernen(profil: .fuchs, fach: .hausaufgaben, id: id)
        pause.freigeben(profil: .fuchs)
        #expect(pause.wartet(profil: .fuchs, fach: .hausaufgaben))
        let seite = try #require(pause.angebot(profil: .fuchs, fach: .hausaufgaben))
        #expect(seite.id == id)
        #expect(seite.blatt == neu)
        #expect(seite.ursprung == alt)
    }

    @Test func zeitpauseTrenntBeideBlaetterUndEntferntNurDieGewaehlteSeite() {
        var pause = Zeitpause()
        let hausID = UUID(), textID = UUID()
        let leer = Hausblatt(kanton: .luzern, klasse: 3)
        var haus = leer
        haus.auftrag = "Vergleiche zwei Strecken."
        var anfang = Hausblatt(kanton: .luzern, klasse: 2)
        anfang.auftrag = "Schreibheft"
        var text = anfang
        text.weg = "Der Vogel fliegt."
        pause.freigeben(profil: .hase)
        pause.vormerken(profil: .hase, fach: .hausaufgaben, id: hausID, blatt: haus, ursprung: leer)
        pause.vormerken(profil: .hase, fach: .deutsch, id: textID, blatt: text, ursprung: anfang)
        pause.anhalten(profil: .hase)
        pause.freigeben(profil: .hase)
        pause.entfernen(profil: .vogel, fach: .deutsch, id: textID)
        pause.entfernen(profil: .hase, fach: .hausaufgaben, id: textID)
        pause.entfernen(profil: .hase, fach: .deutsch, id: UUID())
        #expect(pause.angebot(profil: .hase, fach: .hausaufgaben)?.blatt == haus)
        #expect(pause.angebot(profil: .hase, fach: .deutsch)?.blatt == text)
        pause.entfernen(profil: .hase, fach: .deutsch, id: textID)
        #expect(pause.angebot(profil: .hase, fach: .deutsch) == nil)
        #expect(!pause.wartet(profil: .hase, fach: .deutsch))
        #expect(pause.angebot(profil: .hase, fach: .hausaufgaben)?.id == hausID)
    }

    @Test func zweiteZeitpauseUeberschreibtKeinAngebotUndSperrtAlteSeiten() {
        var pause = Zeitpause()
        let a = UUID(), b = UUID(), c = UUID()
        let leer = Hausblatt(kanton: .bern, klasse: 5)
        var blatt = leer
        blatt.weg = "Erster Versuch"
        pause.freigeben(profil: .vogel)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: a, blatt: blatt, ursprung: leer)
        pause.anhalten(profil: .vogel)
        blatt.weg = "Zweiter Versuch"
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: c, blatt: blatt, ursprung: leer)
        pause.freigeben(profil: .vogel)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: b, blatt: blatt, ursprung: leer)
        pause.anhalten(profil: .vogel)
        pause.anhalten(profil: .vogel)
        pause.freigeben(profil: .vogel)
        #expect(pause.angebot(profil: .vogel, fach: .hausaufgaben)?.blatt.weg == "Erster Versuch")
        pause.entfernen(profil: .vogel, fach: .hausaufgaben, id: a)
        for id in [a, b, c] {
            pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: id, blatt: blatt, ursprung: leer)
        }
        pause.anhalten(profil: .vogel)
        pause.freigeben(profil: .vogel)
        #expect(pause.angebot(profil: .vogel, fach: .hausaufgaben) == nil)
    }

    @Test func profilwechselLoeschtUnterbrocheneUndOffeneBlaetter() {
        for unterbrochen in [false, true] {
            var pause = Zeitpause()
            let id = UUID()
            let leer = Hausblatt(kanton: .bern, klasse: 1)
            var neu = leer
            neu.weg = "Drei rote Punkte."
            pause.freigeben(profil: .fuchs)
            pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: neu, ursprung: leer)
            if unterbrochen { pause.anhalten(profil: .fuchs) }
            pause.freigeben(profil: .hase)
            #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
            pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: UUID(), blatt: neu, ursprung: leer)
            pause.anhalten(profil: .hase)
            pause.freigeben(profil: .hase)
            #expect(pause.angebot(profil: .hase, fach: .hausaufgaben) == nil)
            pause.freigeben(profil: .fuchs)
            pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: neu, ursprung: leer)
            pause.anhalten(profil: .fuchs)
            pause.freigeben(profil: .fuchs)
            #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
        }
    }

    @Test func zeitpauseUnterscheidetAbmeldungUndSpaeteMeldungEinerAltenSeite() {
        var pause = Zeitpause()
        let a = UUID(), b = UUID(), c = UUID()
        let leer = Hausblatt(kanton: .luzern, klasse: 1)
        var neu = leer
        neu.weg = "Vier Punkte."
        pause.freigeben(profil: .vogel)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: a, blatt: neu, ursprung: leer)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: a, blatt: nil, ursprung: nil)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: a, blatt: neu, ursprung: leer)
        pause.anhalten(profil: .vogel)
        pause.freigeben(profil: .vogel)
        #expect(pause.angebot(profil: .vogel, fach: .hausaufgaben) == nil)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: b, blatt: neu, ursprung: leer)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: c, blatt: neu, ursprung: leer)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: b, blatt: nil, ursprung: nil)
        pause.vormerken(profil: .vogel, fach: .hausaufgaben, id: b, blatt: neu, ursprung: leer)
        pause.anhalten(profil: .vogel)
        pause.freigeben(profil: .vogel)
        #expect(pause.angebot(profil: .vogel, fach: .hausaufgaben)?.id == c)
    }

    @Test func zeitpausePrueftBeideFassungenUndLaesstKeineVerworfenenTeiltexteZurueck() {
        let leer = Hausblatt(kanton: .luzern, klasse: 3)
        var gut = leer
        gut.weg = "Drei Bäume."
        var privat = gut, hilfe = gut, lang = gut, gross = gut, thema = gut
        privat.weg = "meine Adresse"
        hilfe.fassung = "Jemand tut mir weh."
        lang.weg = String(repeating: "Ü", count: 601)
        gross.skizze = Data(repeating: 0, count: 1_048_577)
        thema.thema = "unbekannt"
        for (blatt, basis) in [(gut, gut), (privat, leer), (hilfe, leer), (lang, leer),
                               (gross, leer), (thema, leer), (gut, privat), (gut, lang),
                               (gut, Hausblatt(kanton: .bern, klasse: 3)),
                               (gut, Hausblatt(kanton: .luzern, klasse: 4))] {
            var pause = Zeitpause()
            let id = UUID()
            pause.freigeben(profil: .hase)
            pause.vormerken(profil: .hase, fach: .hausaufgaben, id: id, blatt: gut, ursprung: leer)
            pause.vormerken(profil: .hase, fach: .hausaufgaben, id: id, blatt: blatt, ursprung: basis)
            pause.anhalten(profil: .hase)
            pause.freigeben(profil: .hase)
            #expect(pause.angebot(profil: .hase, fach: .hausaufgaben) == nil)
        }
    }

    @Test func lernzeitBisZurLetztenSekundeUndAmNaechstenTag() throws {
        let mittag = Date(timeIntervalSince1970: 1_735_732_800)
        var zeit = Reisezeit()
        zeit.grenze = .fünf
        var pause = Zeitpause()
        let id = UUID(), leer = Hausblatt(kanton: .bern, klasse: 5)
        var text = leer
        text.fassung = "Meine erste Lösung."
        for i in 0..<60 {
            let buchung = zeit.reservieren(am: mittag.addingTimeInterval(Double(i * 5)))
            let abschnitt = try #require(buchung)
            #expect(abschnitt.dauer == 5)
            pause.freigeben(profil: .fuchs)
            if i == 0 { pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: text, ursprung: leer) }
            #expect(!pause.wartet(profil: .fuchs, fach: .hausaufgaben))
        }
        #expect(zeit.rest == 0)
        text.fassung = "Jetzt prüfe ich das Ergebnis."
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: text, ursprung: leer)
        let rest = zeit.reservieren(am: mittag.addingTimeInterval(300))
        #expect(rest == nil)
        pause.anhalten(profil: .fuchs)
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: nil, ursprung: nil)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben) == nil)
        let morgen = zeit.reservieren(am: mittag.addingTimeInterval(86_400))
        _ = try #require(morgen)
        pause.freigeben(profil: .fuchs)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben)?.blatt == text)
    }

    @Test func aufgehobenesLimitLaesstNurAlteAngeboteZu() {
        var pause = Zeitpause()
        let id = UUID(), leer = Hausblatt(kanton: .bern, klasse: 2)
        var blatt = leer
        blatt.weg = "Zwei Blumen"
        pause.freigeben(profil: .fuchs)
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: id, blatt: blatt, ursprung: leer)
        pause.anhalten(profil: .fuchs)
        pause.freigeben(profil: .fuchs, mitLimit: false)
        #expect(pause.angebot(profil: .fuchs, fach: .hausaufgaben)?.blatt == blatt)
        pause.entfernen(profil: .fuchs, fach: .hausaufgaben, id: id)
        pause.vormerken(profil: .fuchs, fach: .hausaufgaben, id: UUID(), blatt: blatt, ursprung: leer)
        pause.anhalten(profil: .fuchs)
        pause.freigeben(profil: .fuchs)
        #expect(!pause.wartet(profil: .fuchs, fach: .hausaufgaben))
    }

    @Test func zeitpauseImSchreibheftErfordertTextUndPassendenAuftrag() {
        var basis = Hausblatt(kanton: .luzern, klasse: 2)
        basis.auftrag = "Schreibheft"
        var text = basis
        text.fassung = "Ein grüner Baum."
        var skizze = text, fremd = text, leer = text, wort = text
        skizze.skizze = Data([1])
        fremd.auftrag = "Mathematik"
        leer.fassung = "  "
        wort.schlüssel = .zeichnen
        var falscherStart = basis
        falscherStart.auftrag = fremd.auftrag
        for (blatt, start) in [(skizze, basis), (leer, basis), (wort, basis),
                               (fremd, basis), (fremd, falscherStart)] {
            var pause = Zeitpause()
            pause.freigeben(profil: .fuchs)
            pause.vormerken(profil: .fuchs, fach: .deutsch, id: UUID(), blatt: blatt, ursprung: start)
            pause.anhalten(profil: .fuchs)
            pause.freigeben(profil: .fuchs)
            #expect(pause.angebot(profil: .fuchs, fach: .deutsch) == nil)
        }
    }

    @Test func feldgrenzenTrennenKeineVollstaendigenHilferufe() {
        var b = Hausblatt(kanton: .luzern, klasse: 3)
        b.auftrag = "Hilf"
        b.weg = "mir!"
        #expect(b.hinweis == .hilfe)
        b.fassung = "Meine Adresse"
        #expect(b.hinweis == .hilfe)
        b.auftrag = "Ich"
        b.weg = "brauche"
        b.fassung = "Hilfe"
        #expect(b.hinweis == .hilfe)
        b.auftrag = "Mein"
        b.weg = "Name"
        b.fassung = ""
        #expect(b.hinweis == .privat)
        b.auftrag = "Hilf mir bei Brüchen"
        b.weg = "Ich zeichne zwei Teile."
        #expect(b.hinweis == nil)
        b.auftrag = "Was ist eine Blüte?"
        #expect(b.hinweis == nil)
    }

    @Test func verbzusatzGehoertZumSelbenSatzUndIstKeineOrtsangabe() {
        #expect(Auftragswort.ideen("Zähle die Bücher auf dem Tisch.").isEmpty)
        #expect(Auftragswort.ideen("Fasse den Ball. Arbeitet zusammen.").isEmpty)
        #expect(Auftragswort.ideen("Zählt bis zehn! Auf die Plätze.").isEmpty)
        #expect(Auftragswort.ideen("Zähle drei Tiere auf und beschreibe eines.") == [.nennen, .beschreiben])
        #expect(Auftragswort.ideen("Fasse die Geschichte zusammen. Zeichne das Ende.") == [.zusammenfassen, .zeichnen])
        #expect(Auftragswort.ideen("Zähle die Bücher auf dem Tisch auf.") == [.nennen])
    }

    @Test func trennbareVerbenVorNebensatzUndInAufzaehlungen() {
        #expect(Auftragswort.ideen("Fasse zusammen, was du gelesen hast.") == [.zusammenfassen])
        #expect(Auftragswort.ideen("Fass die Geschichte zusammen, beschreibe danach die Hauptfigur.") ==
                [.zusammenfassen, .beschreiben])
        #expect(Auftragswort.ideen("Zähle auf, welche Tiere du kennst.") == [.nennen])
        #expect(Auftragswort.ideen("Zaehlt die Farben Rot, Gelb und Blau auf.") == [.nennen])
        #expect(Auftragswort.ideen("Zähl drei Dinge auf,zeichne eines.") == [.nennen, .zeichnen])
        #expect(Auftragswort.ideen("Zähle die Bücher auf Tisch 2 auf.") == [.nennen])
    }

    @Test func zahlenUndAndereVerbenHabenEigeneZusaetze() {
        for text in ["Zähle von 1 auf 10.", "Zählt auf 20!", "Zähle die Bücher auf 3 Tischen.",
                     "Zähle die Punkte und schreibe die Anzahl auf.", "Zähle bis zehn, steh dann auf.",
                     "Fasse den Ball an und spiele mit den anderen zusammen.",
                     "Zähle auf, welche Tiere du nicht kennst.", "Fass zusammen oder beschreibe das Bild."] {
            #expect(Auftragswort.ideen(text).isEmpty, "\(text)")
        }
        #expect(Auftragswort.ideen("Übersetze «Fasse zusammen, was du liest.»") == [.übersetzen])
    }

    @Test func rechenauftraegeBietenEineHilfeOhneAutomatischeWahl() {
        let beispiele = ["Addiere 8 und 7.", "Subtrahiere 3 von 12.", "Multipliziere 4 mit 6.", "Dividiere 12 durch 3."]
        for kanton in Reisekanton.allCases {
            var blatt = Hausblatt(kanton: kanton, klasse: 4)
            for text in beispiele {
                blatt.auftrag = text
                #expect(blatt.auftragswörter == [.berechnen])
                #expect(blatt.schlüssel == nil)
                blatt.schlüssel = .berechnen
            }
            blatt.auftrag = "Addiere die beiden Zahlen und prüfe das Ergebnis."
            #expect(blatt.auftragswörter == [.berechnen, .prüfen])
            blatt.weg = "Mein Name"
            #expect(blatt.auftragswörter.isEmpty)
        }
        for text in ["Die Addition", "Teile die Karten aus.", "Dividiere nicht.", "Addiere meine Telefonnummer."] {
            #expect(Auftragswort.ideen(text).isEmpty, "\(text)")
        }
        #expect(Auftragswort.ideen("Dividiere nicht4 durch 2.").isEmpty)
        #expect(Auftragswort.ideen("Markiere «Multipliziere 6 mit 7».") == [.markieren])
        #expect(Auftragswort.ideen("Addiere 2 und 3, dann multipliziere mit 5.") == [.berechnen])
    }

    @Test func reineWortwahlOhneAutomatischeDeutung() {
        #expect(Auftragswort.ideen("Nenne zwei Seen, vergleiche ihre Lage und begründe deine Wahl.") ==
            [.nennen, .vergleichen, .begründen])
        #expect(Auftragswort.ideen("Fasse den ganzen Text zusammen.") == [.zusammenfassen])
        #expect(Auftragswort.ideen("Zähle zwei Arten auf und nenne Beispiele.") == [.nennen])
        #expect(Auftragswort.ideen("Übersetze «Vergleiche die Bilder» ins Englische.") == [.übersetzen])
        #expect(Auftragswort.ideen("Markiere „erkläre“ und \"prüfe\".") == [.markieren])
        #expect(Auftragswort.ideen("Ordne die Wörter. Begruende deine Wahl.") == [.ordnen, .begründen])
        for roh in ["Erklärungen beschriften", "Nenne oder erkläre", "Erkläre nicht die Lösung", "«zeichne",
                    "Schätze meine Telefonnummer", "Nenne " + String(repeating: "A", count: 155),
                    "Markiere «nenne» ohne zu rechnen", "Zeichne mein Passwort", "Fasse den Ball."] {
            #expect(Auftragswort.ideen(roh).isEmpty, "\(roh)")
        }
    }

    @Test func beideSituationenMitFestemInhaltsschluesselUndGetrenntenHilfen() throws {
        let schlüssel: [Auftragswort: [String]] = [
            .nennen: ["Heft und Zeitung", "Vier und acht"],
            .beschreiben: ["gelber Kreis", "Lautstärke bleibt gleich"],
            .erklären: ["Seine Höhe kommt dazu", "Würfel hält es"],
            .begründen: ["weil zwei Liter", "bleibt ein Kind übrig"],
            .vergleichen: ["gleich lang", "gleich lang"],
            .ordnen: ["2, 5, 7", "Morgen, Mittag, Abend"],
            .zeichnen: ["links und eines", "in jedem drei Punkte"],
            .berechnen: ["6 Franken", "9 Meter"],
            .schätzen: ["Zusammen etwa 40", "Knapp fünf Franken"],
            .prüfen: ["widerlegt", "4 × 6 = 24"],
            .markieren: ["rote", "singt"],
            .übersetzen: ["Tasche ist rot", "Velo ist blau"],
            .untersuchen: ["dieselbe Starthöhe", "vor und nach dem Falten"],
            .zusammenfassen: ["erreichte das Team den Zug nicht", "bei Regen in der Halle"]
        ]
        #expect(Set(schlüssel.keys) == Set(Auftragswort.allCases))
        var fragen = Set<String>()
        var positionen = [Set<Int>(), Set<Int>()]
        for wort in Auftragswort.allCases {
            #expect(wort.plan.schritte.count == 3)
            #expect(!wort.plan.ziel.isEmpty && !wort.plan.kontrolle.isEmpty)
            var probe = Auftragsprobe(wort)
            for (nummer, teil) in try #require(schlüssel[wort]).enumerated() {
                #expect(probe.neu == (nummer == 1))
                let frisch = fragen.insert(probe.frage.auftrag).inserted
                #expect(frisch)
                #expect(probe.auswahl == nil && !probe.mitHilfe)
                #expect(Set(probe.frage.auswahl).count == 2)
                let funde = probe.frage.auswahl.indices.filter { probe.frage.auswahl[$0].contains(teil) }
                #expect(funde.count == 1)
                let gut = try #require(funde.first)
                positionen[nummer].insert(gut)
                probe.wählen(-1)
                probe.wählen(2)
                probe.prüfen()
                #expect(probe.grund == nil && probe.auswahl == nil)
                probe.wählen(1 - gut)
                #expect(probe.grund == nil)
                probe.prüfen()
                #expect(probe.grund != nil && !probe.passt && probe.mitHilfe)
                probe.weiter()
                #expect(probe.neu == (nummer == 1))
                probe.wählen(gut)
                #expect(probe.grund == nil && !probe.passt)
                probe.prüfen()
                #expect(probe.passt && probe.mitHilfe)
                probe.wählen(1 - gut)
                #expect(probe.auswahl == gut)
                probe.weiter()
            }
            #expect(probe.neu && probe.passt)
        }
        #expect(fragen.count == 28)
        #expect(positionen == [[0, 1], [0, 1]])
    }

    @Test func freieAntwortVergleichtNurDieWoerterUndVertraegtUnicode() {
        var blatt = Hausblatt(kanton: .bern, klasse: 2)
        #expect(blatt.hinweis == .leer && blatt.vergleich == nil)
        blatt.weg = "Grün  und gelb"
        blatt.fassung = "Grün\nund gelb "
        #expect(blatt.vergleich?.contains("dieselben Wörter") == true)
        blatt.fassung = "Grün und gelb und rot."
        #expect(blatt.vergleich?.contains("Wort 4") == true)
        blatt.fassung = "Grün UND gelb"
        #expect(blatt.vergleich?.contains("Wort 2") == true)
        blatt.fassung = " "
        #expect(blatt.vergleich == nil)
        blatt.auftrag = String(repeating: "🚃", count: 160)
        blatt.weg = String(repeating: "Ü", count: 600)
        #expect(blatt.hinweis == nil)
        blatt.weg += "X"
        #expect(blatt.hinweis == .zuLang)
        blatt.weg = ""
        blatt.auftrag += "Y"
        #expect(blatt.hinweis == .zuLang)
        blatt.auftrag = "a" + String(repeating: "\u{301}", count: 700)
        #expect(blatt.hinweis == .zuLang)
    }

    @Test func vorsichtInAllenDreiFeldernUndVorrangBeiGefahr() {
        for feld in [\Hausblatt.auftrag, \Hausblatt.weg, \Hausblatt.fassung] {
            var blatt = Hausblatt(kanton: .luzern, klasse: 3)
            blatt.auftrag = "Nenne zwei Beispiele."
            for text in ["meine Adresse", "ICH HEISSE Test", "079 123 45 67", "a@b.ch", "www.beispiel.ch",
                         "je m’appelle Test", "my name is Test", "Ich wohne dort."] {
                blatt[keyPath: feld] = text
                #expect(blatt.hinweis == .privat, "\(text)")
                #expect(blatt.auftragswörter.isEmpty)
            }
            blatt.weg = "Passwort"
            blatt[keyPath: feld] = "Jemand tut mir weh."
            #expect(blatt.hinweis == .hilfe)
        }
    }

    @Test func alleAktivenSeitenAlsHausaufgabeOhneFremdeJahrgaenge() {
        var themen = Set<String>()
        var paarungen = 0
        for kanton in Reisekanton.allCases {
            var proKanton = Set<String>()
            for klasse in 1...6 {
                var blatt = Hausblatt(kanton: kanton, klasse: klasse)
                blatt.auftrag = "Markiere den Anfang."
                for fach in kanton.fächer(stufe: klasse) {
                    let seiten = Lernmaterial.fachthemen(fach: fach, stufe: klasse, kanton: kanton)
                    #expect(!seiten.isEmpty)
                    paarungen += 1
                    for l in seiten {
                        blatt.thema = l.id
                        #expect(blatt.lektion == l && blatt.hinweis == nil)
                        themen.insert(l.id)
                        proKanton.insert(l.id)
                    }
                }
                blatt.thema = "nmg-3-schatten-v1"
                #expect((blatt.hinweis == nil) == (klasse == 3))
            }
            #expect(proKanton.count == 378)
        }
        #expect(themen.count == 390)
        #expect(paarungen == 120)
    }

    @Test func vorschlagBleibtImEigenenLernmaterial() {
        let index = Lernsuche(kanton: .luzern, stufe: 3)
        var blatt = Hausblatt(kanton: .luzern, klasse: 3)
        blatt.auftrag = "Warum entsteht ein Schatten?"
        #expect(blatt.themenvorschläge(in: index).map(\.id) == ["nmg-3-schatten-v1"])
        var anderes = Hausblatt(kanton: .bern, klasse: 2)
        anderes.auftrag = blatt.auftrag
        #expect(anderes.themenvorschläge(in: index).isEmpty)
        blatt.weg = "mein Name"
        #expect(blatt.themenvorschläge(in: index).isEmpty)
        blatt.weg = ""
        blatt.auftrag = "Warum entsteht ein Schatten auf dem Mars?"
        #expect(blatt.themenvorschläge(in: index).isEmpty)
    }

    @Test func verneinteUndAlternativeAuftraegeFuehrenZuKeinerVorauswahl() {
        for text in ["Nenne weder Tiere noch Pflanzen.", "Anstatt zu zeichnen, beschreibe den Baum.",
                     "Erkläre keinesfalls den Schluss.", "Entweder zeichnen, sonst markieren."] {
            #expect(Auftragswort.ideen(text).isEmpty)
        }
        #expect(Auftragswort.ideen("Übersetze «weder rot noch grün».") == [.übersetzen])
        #expect(Auftragswort.ideen("Nenne zwei Tiere und zeichne eines.") == [.nennen, .zeichnen])
    }

    @Test func wiederherstellbareStricheBrauchenEineRueckfrageAberKeinenSpeichereintrag() throws {
        var geprüft = 0, geschützt = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for art in 0...2 {
                    var alt = Hausblatt(kanton: ort, klasse: klasse)
                    if art == 1 { alt.weg = "Ein kleiner Kreis" }
                    if art == 2 { alt.skizze = Data([1, 2]) }
                    for geändert in [false, true] {
                        var blatt = alt
                        if geändert { blatt.skizze = Data([1, 2, 3]) }
                        let gespeichert = try JSONEncoder().encode(blatt)
                        for zurück in [false, true] {
                            let stand = blatt.schutz(gegenüber: alt, wiederherstellbar: zurück)
                            #expect(stand.geändert == geändert && stand.wiederherstellbar == zurück)
                            #expect(stand.rückfrage == (geändert || zurück))
                            #expect(stand.erklärung.contains("Striche") == zurück)
                            #expect(stand.erklärung.contains("Abbrechen") == zurück)
                            if !geändert && zurück { geschützt += 1 }
                            let kopie = try JSONDecoder().decode(Hausblatt.self, from: gespeichert)
                            #expect(kopie == blatt && !kopie.schutz(gegenüber: blatt, wiederherstellbar: false).rückfrage)
                            geprüft += 1
                        }
                    }
                }
            }
        }
        #expect(geprüft == 144 && geschützt == 36)
        print("HAUSSTRICHE-V1", geprüft, geschützt)
    }

    @Test func erklaerenMitBildUndTextBleibtBeimAuftragswortUndOhneEigeneDaten() throws {
        var beispiele = Set<String>(), fragen = Set<String>(), wechsel = Set<String>()
        let wörter: [Auftragswort?] = [nil] + Auftragswort.allCases.map { Optional($0) }
        var formen = 0, abgewiesen = 0
        for ort in Reisekanton.allCases {
            for klasse in 1...6 {
                for wort in wörter {
                    var leer = Hausblatt(kanton: ort, klasse: klasse)
                    leer.auftrag = "Beispielaufgabe"
                    leer.schlüssel = wort
                    #expect(leer.erklärhilfe == nil)
                    for art in 0...3 {
                        var b = leer
                        if art == 0 || art == 3 { b.weg = "Silbermond" }
                        if art == 1 { b.fassung = "Waldvogel" }
                        if art >= 2 { b.skizze = Data([3, 2, 1]) }
                        let alt = b
                        let h = try #require(b.erklärhilfe)
                        let form: Hausblatt.Erklärhilfe.Form = art < 2 ? .text : (art == 2 ? .skizze : .zusammen)
                        #expect(h.form == form && h.wort == wort && !h.einstieg.isEmpty)
                        let text = [h.einstieg, h.frage, h.beispiel, h.wechsel].joined(separator: " ")
                        #expect(!text.contains("Silbermond") && !text.contains("Waldvogel") && !text.contains("Beispielaufgabe"))
                        #expect(!h.beispiel.isEmpty && h.frage.contains("?") && !h.wechsel.isEmpty)
                        beispiele.insert(h.beispiel)
                        fragen.insert(h.frage)
                        wechsel.insert(h.wechsel)
                        b.skizze = art >= 2 ? Data([8, 7]) : nil
                        #expect(b.erklärhilfe == h)
                        b.auftrag = "Eine andere Aufgabe"
                        #expect(b.schlüssel == nil && b.erklärhilfe?.wort == nil)
                        #expect(alt.weg == b.weg && alt.fassung == b.fassung)
                        formen += 1
                    }
                    for eingabe in ["meine Adresse", "Jemand tut mir weh.", String(repeating: "x", count: 601)] {
                        var b = leer
                        b.weg = eingabe
                        b.skizze = Data([1])
                        #expect(b.hinweis != nil && b.erklärhilfe == nil)
                        abgewiesen += 1
                    }
                }
            }
        }
        #expect(wörter.count == 15 && beispiele.count == 15 && fragen.count == 30 && wechsel.count == 3)
        #expect(formen == 720 && abgewiesen == 540)
        print("HAUSERKLAEREN-V1", formen, abgewiesen, beispiele.count, fragen.count, wechsel.count)
    }
}
