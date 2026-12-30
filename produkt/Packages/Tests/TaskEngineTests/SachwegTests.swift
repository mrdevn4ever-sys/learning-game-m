import Foundation
import Testing
@testable import TaskEngine

private func weiter(_ befund: Sachweg.Befund, an stelle: SourceLocation = #_sourceLocation) throws {
    try #require(befund == .weiter, sourceLocation: stelle)
}

private func offen(_ befund: Sachweg.Befund, an stelle: SourceLocation = #_sourceLocation) {
    guard case .offen(let text) = befund, !text.isEmpty else {
        Issue.record("Offene Eingabe erwartet, erhalten \(befund)", sourceLocation: stelle)
        return
    }
}

private func abweichung(_ befund: Sachweg.Befund, an stelle: SourceLocation = #_sourceLocation) {
    guard case .prüfen(let text) = befund, !text.isEmpty else {
        Issue.record("Rückfrage erwartet, erhalten \(befund)", sourceLocation: stelle)
        return
    }
}

struct SachwegTests {
    // Je Klasse vier Paare. Reihenfolge nach Zahlenrolle, auch wenn der
    // Text den zweiten Wert zuerst nennt. Die Lösung separat berechnen.
    private typealias Rollen = (Int, Int)
    private let paare: [(Sachmodell, Rollen, Rollen)] = [
        (.zusammen, (5, 4), (8, 6)),
        (.weg, (9, 3), (15, 7)),
        (.unterschied, (8, 5), (13, 9)),
        (.fehlen, (10, 6), (16, 7)),

        (.zusammen, (27, 16), (38, 34)),
        (.unterschied, (42, 28), (85, 59)),
        (.gruppen, (4, 5), (7, 3)),
        (.verteilen, (24, 4), (35, 5)),

        (.weg, (216, 69), (503, 128)),
        (.fehlen, (350, 176), (800, 435)),
        (.gruppen, (6, 24), (8, 35)),
        (.packen, (72, 9), (156, 12)),

        (.unterschied, (4128, 3765), (7250, 4986)),
        (.gruppen, (18, 32), (25, 48)),
        (.verteilen, (864, 12), (1470, 15)),
        (.packen, (936, 24), (1512, 36)),

        (.zusammen, (3827, 4596), (6789, 3108)),
        (.fehlen, (6250, 4875), (9000, 5638)),
        (.gruppen, (42, 275), (64, 128)),
        (.verteilen, (6552, 24), (8475, 75)),

        (.weg, (9600, 3874), (8124, 2879)),
        (.unterschied, (9173, 6487), (8036, 5978)),
        (.gruppen, (78, 925), (126, 456)),
        (.packen, (9072, 144), (9792, 204))
    ]

    @Test func nachWiederaufnahmeBleibenRechnungUndSprechtextVollstaendig() throws {
        var weg = try #require(Sachweg(klasse: 1, aufgabe: "k1-1a"))
        weg.anfangen(.suchen)
        abweichung(weg.zuordnen(.weg))
        try weiter(weg.zuordnen(.zusammen))
        try weiter(weg.einsetzen("5", "4"))
        weg.darstellen()
        let daten = try JSONEncoder().encode(weg)
        var neu = try JSONDecoder().decode(Sachweg.self, from: daten)
        #expect(neu.gültig && neu.rückfrage && neu.bild && neu.schritt == .zeichen)
        #expect(neu.vergleich == nil)
        try weiter(neu.wählen(.plus))
        #expect(neu.vergleich == nil)
        try weiter(neu.prüfen("9"))
        let sichtbar = try #require(neu.vergleich)
        #expect(sichtbar == "5 + 4 = 9")
        #expect(Reisekarte.sprechtext(sichtbar, fach: .mathematik) == "5 plus 4 gleich 9")
        #expect(neu.hilfetext == "Nach einem Versuch gab es eine Rückfrage.")
        #expect(neu.andere?.id == "k1-1b")
    }

    @Test func jedeGeschichteMitZahlenrollenRechnungUndTransfer() throws {
        for index in 0..<48 { try geschichte(index) }
    }

    @Test func vertauschteRollenUndFehlendeAngabenOhneErgebnisKlaeren() throws {
        let gruppen: [String: (String, String)] = [
            "k2-3a": ("Schalen", "Birnen"), "k2-3b": ("Dreiräder", "Räder"),
            "k3-3a": ("Harassen", "Flaschen"), "k3-3b": ("Folgen", "Minuten"),
            "k4-2a": ("Häuser", "Fenster"), "k4-2b": ("Bleche", "Guetzli"),
            "k5-3a": ("Beutel", "Gramm"), "k5-3b": ("Reihen", "Felder"),
            "k6-3a": ("Paletten", "Kilogramm"), "k6-3b": ("Bücher", "Seiten")
        ]
        var getauscht = 0, gleichwertig = 0, freieReihenfolge = 0, korrigiert = 0
        for klasse in 1...6 {
            for q in Sachfrage.angebot(klasse) {
                var weg = try #require(Sachweg(klasse: klasse, aufgabe: q.id))
                weg.anfangen(.suchen)
                try weiter(weg.zuordnen(q.modell))
                let a = Zahlenhilfe.schreiben(q.a), b = Zahlenhilfe.schreiben(q.b)
                try #require(q.a != q.b && min(q.a, q.b) > 1)

                func hinweis(_ links: String, _ rechts: String) throws -> String {
                    var versuch = weg
                    let antwort = versuch.einsetzen(links, rechts)
                    abweichung(antwort)
                    let text = try #require(antwort.meldung)
                    let verrätZahl = text.contains { $0.isNumber || "=+−×÷".contains($0) }
                    #expect(!verrätZahl && text.hasSuffix("?"))
                    #expect(versuch.rückfrage && versuch.schritt == .zahlen && versuch.paar == nil)
                    #expect(versuch.rechnung == nil && versuch.vergleichZumHören == nil)
                    #expect(versuch.kontrollfrage == nil && versuch.andere == nil)
                    let daten = try JSONEncoder().encode(versuch)
                    var erneut = try JSONDecoder().decode(Sachweg.self, from: daten)
                    try #require(erneut == versuch && erneut.gültig)
                    try weiter(erneut.einsetzen(a, b))
                    try #require(erneut.schritt == .zeichen && erneut.rechnung == nil)
                    korrigiert += 1
                    return text
                }

                let fehltRechts = try hinweis(a, "0")
                let fehltLinks = try hinweis("0", b)
                #expect(fehltRechts.contains("erste") && fehltRechts.contains("zweite Feld"))
                #expect(fehltLinks.contains("zweiten Feld passt") && fehltLinks.contains("erste Feld"))
                for zahl in [a, b] {
                    let doppelt = try hinweis(zahl, zahl)
                    #expect(doppelt.contains("dieselbe Zahl") && !doppelt.contains("vertauscht"))
                }
                let unbekannt = try hinweis("0", "1")
                #expect(unbekannt.contains("Suche die beiden Zahlen im Text"))
                let links = try hinweis(b, "0"), rechts = try hinweis("0", a)
                if q.modell == .zusammen {
                    #expect(links == fehltRechts && rechts == fehltLinks)
                    try weiter(weg.einsetzen(b, a))
                    #expect(!weg.rückfrage && weg.schritt == .zeichen)
                    freieReihenfolge += 1
                    continue
                }
                #expect(links.contains("andere Feld") && rechts.contains("andere Feld"))
                let text = try hinweis(b, a)
                #expect(text.contains("vertauscht") && !text.contains("falsch"))
                #expect(text.contains("Ergebnis bleibt hier gleich") == (q.modell == .gruppen))
                getauscht += 1
                if q.modell == .gruppen {
                    let (anzahl, inhalt) = try #require(gruppen[q.id])
                    #expect(text.contains(anzahl) && text.contains(inhalt))
                    #expect(fehltLinks.contains(anzahl) && fehltRechts.contains(inhalt))
                    gleichwertig += 1
                }
                if q.id == "k4-2a" {
                    #expect(q.zahlen == [32, 18])
                    #expect(text.hasSuffix("Wie viele Häuser sind es? Wie viele Fenster hat jedes Haus?"))
                }
            }
        }
        // Für den eigenen Text kennt das Heft keine vorgegebenen Rollen.
        var eigener = try #require(Sachweg(klasse: 4))
        eigener.anfangen(.erklären)
        try weiter(eigener.zuordnen(.gruppen))
        try weiter(eigener.einsetzen("32", "18"))
        #expect(!eigener.rückfrage && eigener.schritt == .zeichen)
        #expect(getauscht == 42 && gleichwertig == 10 && freieReihenfolge == 6 && korrigiert == 378)
        print("SACHROLLEN-V1", getauscht, gleichwertig, freieReihenfolge, korrigiert)
    }

    private func geschichte(_ index: Int) throws {
        let klasse = 1 + index / 8
        let id = "k\(klasse)-\(1 + index % 8 / 2)"
        let erste = index.isMultiple(of: 2)
        let (modell, x, y) = paare[index / 2]
        let (a, b) = erste ? x : y
        let art: Zahlenhilfe.Art
        let wert: Int
        switch modell {
        case .zusammen: (art, wert) = (.plus, a + b)
        case .weg, .unterschied, .fehlen: (art, wert) = (.minus, a - b)
        case .gruppen: (art, wert) = (.mal, a * b)
        case .verteilen, .packen:
            #expect(a % b == 0)
            (art, wert) = (.teilen, a / b)
        }
        let angebot = Sachfrage.angebot(klasse)
        #expect(angebot.count == 8)
        let q = try #require(Sachfrage.finden(id + (erste ? "a" : "b")))
        #expect(angebot.contains(q))
        #expect(q.modell == modell)
        #expect(q.zahlen.sorted() == [a, b].sorted())
        #expect(!q.einheit.isEmpty && !q.probe.isEmpty && !q.hinweis.isEmpty)
        var weg = try #require(Sachweg(klasse: klasse, aufgabe: q.id))
        #expect(weg.geschichte == q && !weg.eigene)
        weg.anfangen(.suchen)
        // Auch verwandte Modelle mit demselben Zeichen trennen.
        for anderes in Sachmodell.allCases where anderes != modell {
            var versuch = weg
            abweichung(versuch.zuordnen(anderes))
            #expect(versuch.schritt == .modell && versuch.rückfrage)
            #expect(versuch.modell == nil && versuch.vergleich == nil)
        }
        try weiter(weg.zuordnen(modell))
        var vertauscht = weg
        let antwort = vertauscht.einsetzen(String(b), String(a))
        if modell == .zusammen {
            try weiter(antwort)
            try weiter(vertauscht.wählen(.plus))
            try weiter(vertauscht.prüfen(String(wert)))
        } else {
            abweichung(antwort)
            #expect(vertauscht.paar == nil && vertauscht.rückfrage)
        }
        try weiter(weg.einsetzen(String(a), String(b)))
        #expect(weg.rechnung == nil)
        for anderes in [Zahlenhilfe.Art.plus, .minus, .mal, .teilen] where anderes != art {
            var versuch = weg
            abweichung(versuch.wählen(anderes))
            #expect(versuch.rechnung == nil && versuch.rückfrage)
            #expect(versuch.schritt == .zeichen)
        }
        try weiter(weg.wählen(art))
        let rechnung = try #require(weg.rechnung)
        #expect(rechnung.a == a && rechnung.b == b && rechnung.art == art)
        var versuch = weg
        offen(versuch.prüfen("\(wert) \(q.einheit)"))
        #expect(!versuch.rückfrage)
        abweichung(versuch.prüfen(String(wert + 1)))
        #expect(versuch.rückfrage && versuch.schritt == .ergebnis)
        #expect(versuch.vergleich == nil && versuch.kontrollfrage == nil && versuch.andere == nil)
        try weiter(versuch.prüfen(String(wert)))
        #expect(versuch.fertig && versuch.rückfrage && !versuch.aufgedeckt)

        try weiter(weg.prüfen(String(wert)))
        #expect(weg.fertig && weg.gültig && !weg.rückfrage)
        #expect(weg.vergleich == rechnung.aufgabe + " = " + Zahlenhilfe.schreiben(wert))
        #expect(weg.kontrollfrage == q.probe)
        let transfer = try #require(weg.andere)
        #expect(transfer.id == id + (erste ? "b" : "a"))
        #expect(transfer.modell == modell && transfer.klasse == klasse)
        #expect(transfer.andere == q && transfer.zahlen.sorted() != q.zahlen.sorted())
        let neu = try #require(Sachweg(klasse: transfer.klasse, aufgabe: transfer.id))
        #expect(neu.schritt == .anfang && neu.vergleich == nil && neu.andere == nil)
    }

    @Test func keinUeberspringenUndKeineFreigabeDurchFalscheReihenfolge() throws {
        #expect(Sachweg(klasse: 0) == nil && Sachweg(klasse: 7) == nil)
        #expect(Sachweg(klasse: 2, aufgabe: "k1-1a") == nil)
        #expect(Sachweg(klasse: 1, aufgabe: "k1-9a") == nil)
        var weg = try #require(Sachweg(klasse: 2, aufgabe: "k2-4a"))
        for stufe in [Sachweg.Schritt.anfang, .modell, .zahlen, .zeichen] {
            #expect(weg.schritt == stufe)
            let vorher = weg
            if stufe != .modell { offen(weg.zuordnen(.verteilen)) }
            if stufe != .zahlen { offen(weg.einsetzen("24", "4")) }
            if stufe != .zeichen { offen(weg.wählen(.teilen)) }
            offen(weg.prüfen("6"))
            if stufe != .anfang { weg.anfangen(.erklären) }
            weg.zeigen()
            weg.weiterrechnen()
            #expect(weg == vorher && weg.gültig)
            #expect(weg.vergleich == nil && weg.kontrollfrage == nil && weg.andere == nil)
            switch stufe {
            case .anfang: weg.anfangen(.zeichnen)
            case .modell: try weiter(weg.zuordnen(.verteilen))
            case .zahlen: try weiter(weg.einsetzen("24", "4"))
            case .zeichen: try weiter(weg.wählen(.teilen))
            default: Issue.record("Unerwartete Stufe")
            }
        }
        offen(weg.prüfen("6 Rest 0"))
        #expect(weg.vergleich == nil && weg.schritt == .ergebnis)
        try weiter(weg.prüfen("6"))
        let fertig = weg
        weg.zeigen()
        weg.weiterrechnen()
        offen(weg.prüfen("5"))
        #expect(weg == fertig)
    }

    @Test func zahlendreherUndUnklareAntwortenBleibenKorrigierbar() throws {
        var weg = try #require(Sachweg(klasse: 3, aufgabe: "k3-1a"))
        weg.anfangen(.rechnen)
        try weiter(weg.zuordnen(.weg))
        for falsch in ["", "2 16", "216,0", "21.6", "−216", "216?", "216\n", "2\u{200b}16", "10000"] {
            offen(weg.einsetzen(falsch, "69"))
            offen(weg.einsetzen("216", falsch))
            #expect(weg.paar == nil && !weg.rückfrage)
        }
        abweichung(weg.einsetzen("261", "69"))
        abweichung(weg.einsetzen("216", "96"))
        #expect(weg.paar == nil && weg.rückfrage)
        try weiter(weg.einsetzen("216", "69"))
        try weiter(weg.wählen(.minus))
        for text in ["", "147 oder 174", "14 7", "147.0", "147\n", "147 = 147", "147/1"] {
            offen(weg.prüfen(text))
        }
        abweichung(weg.prüfen("174"))
        abweichung(weg.prüfen("-147"))
        #expect(!weg.fertig && weg.vergleich == nil && weg.andere == nil)
        try weiter(weg.prüfen("147"))
        #expect(weg.fertig && weg.rückfrage)
    }

    @Test func hilfeIstFreiwaehlbarUndAufdeckenIstKeinAbschluss() throws {
        for beginn in Sachweg.Beginn.allCases { try hilfe(beginn) }
    }

    private func hilfe(_ beginn: Sachweg.Beginn) throws {
        var weg = try #require(Sachweg(klasse: 4))
        weg.helfen()
        weg.darstellen()
        #expect(weg.tipps == 0 && !weg.bild)
        weg.anfangen(beginn)
        #expect(weg.hilfen == [beginn.frage])
        weg.helfen()
        weg.helfen()
        #expect(weg.tipps == 1)
        try weiter(weg.zuordnen(.packen))
        weg.helfen()
        weg.helfen()
        weg.darstellen()
        #expect(weg.tipps == 2 && weg.bild)
        #expect(weg.hilfen.last == Sachmodell.packen.idee)
        try weiter(weg.einsetzen("936", "24"))
        try weiter(weg.wählen(.teilen))
        weg.weiterrechnen()
        #expect(weg.rechenhilfe && !weg.aufgedeckt && weg.vergleich == nil)
        weg.zeigen()
        #expect(weg.aufgedeckt && !weg.fertig && weg.gültig)
        #expect(weg.vergleich?.hasSuffix(" = 39") == true && weg.kontrollfrage != nil)
        let andere = try #require(weg.andere)
        #expect(andere.klasse == 4 && andere.modell == .packen)
        #expect(andere.zahlen.sorted() != [24, 936])
        try weiter(weg.prüfen("39"))
        #expect(weg.fertig && weg.aufgedeckt && weg.rechenhilfe)
    }

    @Test func eigeneAufgabeRespektiertGrenzenUndWechseltMitDemAuftrag() throws {
        let grenzen: [(Sachmodell, String, String)] = [
            (.weg, "3", "7"), (.gruppen, "1000", "1000"),
            (.packen, "6", "0"), (.verteilen, "35", "6"), (.zusammen, "10'000", "0")
        ]
        for (modell, a, b) in grenzen {
            var weg = try #require(Sachweg(klasse: 5))
            weg.anfangen(.erklären)
            try weiter(weg.zuordnen(modell))
            offen(weg.einsetzen(a, b))
            #expect(weg.paar == nil && weg.schritt == .zahlen && weg.gültig)
        }
        var weg = try #require(Sachweg(klasse: 5))
        weg.anfangen(.rechnen)
        try weiter(weg.zuordnen(.zusammen))
        try weiter(weg.einsetzen("9’999", "1'001"))
        try weiter(weg.wählen(.plus))
        try weiter(weg.prüfen("11’000"))
        #expect(weg.eigene && weg.geschichte == nil && weg.fertig && weg.kontrollfrage != nil)
        #expect(weg.andere?.modell == .zusammen && weg.andere?.klasse == 5)
        var blatt = Hausblatt(kanton: .luzern, klasse: 5)
        blatt.auftrag = "Wie viele Samen sind es zusammen?"
        blatt.sachweg = weg
        blatt.weg = "Beide Mengen zusammenzählen."
        #expect(blatt.sachweg == weg)
        blatt.auftrag = "Wie viele Samen fehlen?"
        #expect(blatt.sachweg == nil)
        blatt.sachweg = Sachweg(klasse: 5, aufgabe: "k5-1a")
        blatt.auftrag = "Welche Zahl ist grösser?"
        #expect(blatt.sachweg?.aufgabe == "k5-1a")
    }
}

@MainActor
struct SachwegAblageTests {
    private let queue = Reiseablage.gemeinsam

    private func ordner() throws -> URL {
        let basis = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: basis, withIntermediateDirectories: true)
        return basis
    }

    private func ort(_ basis: URL, _ profil: Bildprofil = .fuchs, fach: Hausablage.Fach = .hausaufgaben) -> Hausablage {
        Hausablage(basis: basis, profil: profil, fach: fach) { $0.base64EncodedString() }
    }

    // Auch fehlerhafte Testblätter erhalten eine passende äussere Prüfsumme.
    private func schreiben(_ blatt: [String: Any], in basis: URL, fach: Hausablage.Fach = .hausaufgaben) throws {
        var inhalt: [String: Any] = ["profil": Bildprofil.fuchs.rawValue, "version": 1, "blatt": blatt]
        if fach == .deutsch { inhalt["fach"] = fach.rawValue }
        let daten = try JSONSerialization.data(withJSONObject: inhalt).base64EncodedString()
        let hülle = try JSONSerialization.data(withJSONObject: ["daten": daten, "summe": daten])
        let url = Hausablage.datei(in: basis, profil: .fuchs, fach: fach)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try hülle.write(to: url)
    }

    @Test func explizitUebernehmenFortsetzenUndProProfilLoeschen() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let fuchs = ort(basis)
        let hase = ort(basis, .hase)
        var blatt = Hausblatt(kanton: .bern, klasse: 3)
        var weg = try #require(Sachweg(klasse: 3, aufgabe: "k3-4b"))
        weg.anfangen(.zeichnen)
        abweichung(weg.zuordnen(.verteilen))
        try weiter(weg.zuordnen(.packen))
        weg.helfen()
        weg.darstellen()
        try weiter(weg.einsetzen("156", "12"))
        #expect(blatt.leer && blatt.sachweg == nil)
        let leer = try await queue.hausblatt(fuchs)
        #expect(leer.blatt == nil && !leer.beschädigt)
        blatt.sachweg = weg
        #expect(!blatt.leer && blatt.hinweis == nil)
        try await queue.hausblatt(fuchs, ersetzen: blatt, nach: leer)
        try weiter(weg.wählen(.teilen))
        weg.zeigen()
        let erneut = try await queue.hausblatt(ort(basis))
        var ausDatei = try #require(erneut.blatt)
        var weiterweg = try #require(ausDatei.sachweg)
        #expect(weiterweg == blatt.sachweg && weiterweg.schritt == .zeichen)
        #expect(weiterweg.tipps == 1 && weiterweg.bild && weiterweg.rückfrage && !weiterweg.aufgedeckt)
        try weiter(weiterweg.wählen(.teilen))
        weiterweg.weiterrechnen()
        try weiter(weiterweg.prüfen("13"))
        ausDatei.sachweg = weiterweg
        let fertig = try await queue.hausblatt(fuchs, ersetzen: ausDatei, nach: erneut)
        #expect(fertig.blatt?.sachweg == weiterweg && weiterweg.fertig)

        var zeichen = Reisezeichen()
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        await #expect(throws: Hausablage.Fehler.profil) { try await queue.hausblatt(fuchs) }
        let andererStart = try await queue.hausblatt(hase)
        #expect(andererStart.blatt == nil)
        var eigenes = Hausblatt(kanton: .luzern, klasse: 1)
        eigenes.auftrag = "Wie viele Äpfel?"
        eigenes.sachweg = Sachweg(klasse: 1)
        eigenes.sachweg?.anfangen(.suchen)
        try await queue.hausblatt(hase, ersetzen: eigenes, nach: andererStart)
        zeichen.profil = .fuchs
        try zeichen.speichern(in: basis)
        let zurück = try await queue.hausblatt(fuchs)
        #expect(zurück.blatt == ausDatei)
        let gelöscht = try await queue.hausblatt(fuchs, ersetzen: nil, nach: zurück)
        #expect(gelöscht.blatt == nil && !gelöscht.beschädigt)
        #expect(!FileManager.default.fileExists(atPath: Hausablage.datei(in: basis, profil: .fuchs).path))
        await #expect(throws: Hausablage.Fehler.konflikt) {
            try await queue.hausblatt(fuchs, ersetzen: blatt, nach: fertig)
        }
        zeichen.profil = .hase
        try zeichen.speichern(in: basis)
        let bleibt = try await queue.hausblatt(hase)
        #expect(bleibt.blatt == eigenes)
        let entfernt = try await queue.hausblatt(hase, ersetzen: nil, nach: bleibt)
        #expect(entfernt.blatt == nil && !entfernt.beschädigt)
    }

    @Test func altesBlattOhneSachwegUndFachLaesstSichErweitern() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        try schreiben(["kanton": "Bern", "klasse": 1, "auftrag": "Zähle.",
                       "weg": "Ich lege Punkte.", "fassung": ""], in: basis)
        let alt = try await queue.hausblatt(ort(basis))
        var blatt = try #require(alt.blatt)
        #expect(!alt.beschädigt && blatt.sachweg == nil && blatt.weg == "Ich lege Punkte.")
        blatt.sachweg = Sachweg(klasse: 1, aufgabe: "k1-1a")
        let neu = try await queue.hausblatt(ort(basis), ersetzen: blatt, nach: alt)
        #expect(neu.blatt == blatt && neu.blatt?.sachweg?.schritt == .anfang)
    }

    @Test func sachwegGelangtNichtInsSchreibheft() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let heft = ort(basis, fach: .deutsch)
        var text = Hausblatt(kanton: .bern, klasse: 2)
        text.auftrag = "Schreibheft"
        text.weg = "Ich sehe einen Fuchs."
        let start = try await queue.hausblatt(heft)
        let gültig = try await queue.hausblatt(heft, ersetzen: text, nach: start)
        var vermischt = text
        vermischt.sachweg = Sachweg(klasse: 2, aufgabe: "k2-4b")
        #expect(vermischt.hinweis == nil)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await queue.hausblatt(heft, ersetzen: vermischt, nach: gültig)
        }
        let unverändert = try await queue.hausblatt(heft)
        #expect(unverändert.blatt == text)
        let daten = try JSONEncoder().encode(vermischt)
        let felder = try #require(JSONSerialization.jsonObject(with: daten) as? [String: Any])
        try schreiben(felder, in: basis, fach: .deutsch)
        let fremd = try await queue.hausblatt(heft)
        #expect(fremd.beschädigt && fremd.blatt == nil)
    }

    @Test func manipulierteDatenAuchMitPassenderPruefsummeAblehnen() async throws {
        let basis = try ordner()
        defer { try? FileManager.default.removeItem(at: basis) }
        let ziel = ort(basis)
        var weg = try #require(Sachweg(klasse: 2, aufgabe: "k2-4a"))
        weg.anfangen(.suchen)
        try weiter(weg.zuordnen(.verteilen))
        try weiter(weg.einsetzen("24", "4"))
        try weiter(weg.wählen(.teilen))
        try weiter(weg.prüfen("6"))
        let daten = try JSONEncoder().encode(weg)
        let original = try #require(JSONSerialization.jsonObject(with: daten) as? [String: Any])
        var felder: [String: Any] = ["kanton": "Bern", "klasse": 2, "auftrag": "", "weg": "",
                                     "fassung": "", "sachweg": original]
        try schreiben(felder, in: basis)
        let intakt = try await queue.hausblatt(ziel)
        #expect(intakt.blatt?.sachweg == weg && !intakt.beschädigt)
        let änderungen: [[String: Any]] = [
            ["klasse": 7], ["aufgabe": "k3-4a"], ["aufgabe": "unbekannt"],
            ["beginn": NSNull()], ["modell": NSNull()], ["modell": "packen"],
            ["paar": NSNull()], ["paar": ["a": 4, "b": 24]], ["paar": ["a": 28, "b": 4]],
            ["aufgabe": NSNull(), "paar": ["a": 24, "b": 0]],
            ["zeichenGewählt": false], ["tipps": -1], ["tipps": 3],
            ["zeichenGewählt": false, "fertig": false, "aufgedeckt": true],
            ["zeichenGewählt": false, "fertig": false, "rechenhilfe": true]
        ]
        for änderung in änderungen {
            let falsch = original.merging(änderung) { _, neu in neu }
            let roh = try JSONSerialization.data(withJSONObject: falsch)
            let manipuliert = try JSONDecoder().decode(Sachweg.self, from: roh)
            #expect(!manipuliert.gültig)
            var blatt = Hausblatt(kanton: .bern, klasse: 2)
            blatt.sachweg = manipuliert
            #expect(blatt.hinweis == .ungültig)
            felder["sachweg"] = falsch
            try schreiben(felder, in: basis)
            let zurück = try await queue.hausblatt(ziel)
            #expect(zurück.beschädigt && zurück.blatt == nil)
        }
        var fremdeKlasse = Hausblatt(kanton: .luzern, klasse: 1)
        fremdeKlasse.sachweg = weg
        #expect(fremdeKlasse.hinweis == .ungültig)
        felder["sachweg"] = original
        felder["klasse"] = 1
        try schreiben(felder, in: basis)
        let falsch = try await queue.hausblatt(ziel)
        #expect(falsch.beschädigt && falsch.blatt == nil)
        let leer = try await queue.hausblatt(ziel, ersetzen: nil, nach: falsch)
        await #expect(throws: Hausablage.Fehler.inhalt) {
            try await queue.hausblatt(ziel, ersetzen: fremdeKlasse, nach: leer)
        }
    }

    @Test func alleHilfenBleibenNachNeustartSichtbarUndHoerbar() throws {
        for beginn in Sachweg.Beginn.allCases {
            var w = try #require(Sachweg(klasse: 1, aufgabe: "k1-1a"))
            w.anfangen(beginn)
            #expect(beginn.einstieg != beginn.frage)
            w.helfen()
            abweichung(w.zuordnen(.weg))
            try weiter(w.zuordnen(.zusammen))
            w.helfen()
            w.darstellen()
            try weiter(w.einsetzen("5", "4"))
            try weiter(w.wählen(.plus))
            w.weiterrechnen()
            #expect(w.vergleichZumHören == nil)
            w.zeigen()
            let neu = try JSONDecoder().decode(Sachweg.self, from: JSONEncoder().encode(w))
            let lesetext = try #require(neu.vergleichZumHören)
            for teil in ["beide Tipps", "Bild", "Rückfrage", "Zahlenhilfe", "Lösung zum Vergleichen"] {
                #expect(neu.hilfenAmSchluss.contains(teil) && lesetext.contains(teil))
            }
            #expect(lesetext.contains("5 + 4 = 9") && lesetext.contains("Antworte in einem Satz"))
            #expect(!neu.fertig && neu.gültig)
        }
    }
}
