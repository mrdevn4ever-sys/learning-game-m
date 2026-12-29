import CoreGraphics
import XCTest

final class LernmaterialUITests: XCTestCase {
    @MainActor private func englischeWortkarte(_ app: XCUIApplication) {
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        tippe("wort-FS1E.1.A.1.a", app)
        warteAufText("wort-vorn", "touch", app)
        XCTAssertFalse(element("wort-luecke", app).exists)
    }

    @MainActor func testWortstelleErneutSchreibenErsterVergleichBleibt() {
        let app = start()
        englischeWortkarte(app)
        eingeben("wort-eingabe", "beruhren", app)
        tippe("wort-vergleichen", app)
        warteAufText("wort-stelle", "Zeichen 4", app)
        tippe("wort-unterschied", app)
        warteAufText("unterschied-schritt", "1 von 2", app)
        XCTAssertFalse(element("unterschied-tipp", app).exists)
        tippe("unterschied-wahl-0", app)
        warteAufText("unterschied-tipp", "Nase", app)
        tippe("unterschied-wechsel", app)
        warteAufText("unterschied-schritt", "2 von 2", app)
        XCTAssertFalse(element("unterschied-satz", app).exists)
        tippe("unterschied-wahl-1", app)
        XCTAssertTrue(finde("unterschied-satz", app).exists)
        tippe("unterschied-zurueck", app)
        warteAufText("wort-rueckmeldung", "Zeichen", app)
        tippe("wort-neu", app)
        warteAufText("nachversuch-auftrag", "touch", app)
        XCTAssertFalse(element("wort-hinten", app).exists)
        XCTAssertFalse(element("nachversuch-beispiel", app).exists)
        eingeben("nachversuch-text", "berühren", app)
        tippe("nachversuch-pruefen", app)
        warteAufText("nachversuch-ergebnis", "stimmt", app)
        tippe("nachversuch-zurueck", app)
        warteAufText("wort-rueckmeldung", "Zeichen", app)
        tippe("wort-liste", app)
        eingeben("wort-suche", "touch", app)
        warteAufText("wort-FS1E.1.A.1.a", "Noch einmal anschauen", app)
    }

    @MainActor func testLueckeMitZweiTippsUndUebergangZumSatzpaar() {
        let app = start()
        englischeWortkarte(app)
        tippe("wort-aufdecken", app)
        tippe("wort-luecke", app)
        warteAufText("nachversuch-auftrag", "Nase", app)
        let feld = finde("nachversuch-luecke", app)
        XCTAssertTrue(feld.label.contains("nose"))
        XCTAssertFalse(feld.label.contains("Touch"))
        XCTAssertFalse(element("nachversuch-beispiel", app).exists)
        tippe("nachversuch-hilfe", app)
        warteAufText("nachversuch-tipp", "Befehl", app)
        tippe("nachversuch-hilfe", app)
        warteAufText("nachversuch-start", "«T»", app)
        XCTAssertFalse(element("nachversuch-hilfe", app).exists)
        eingeben("nachversuch-text", "Touch", app)
        tippe("nachversuch-pruefen", app)
        warteAufText("nachversuch-beispiel", "Touch your nose!", app)
        tippe("nachversuch-satzbau", app)
        warteAufText("satz-nummer", "Satz 1 von 2", app)
        XCTAssertFalse(element("satz-vorlage", app).exists)
    }

    @MainActor func testSatzkorrekturBleibtGetrenntVomZweitenSatz() {
        let app = start()
        englischeWortkarte(app)
        tippe("wort-aufdecken", app)
        tippe("wort-satzbau", app)
        for i in [1, 0, 2] { tippe("satz-teil-\(i)", app) }
        tippe("satz-pruefen", app)
        warteAufText("satz-befund", "Reihenfolge", app)
        tippe("satz-neu", app)
        XCTAssertTrue(finde("nachversuch-text", app).exists)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        tippe("nachversuch-zeigen", app)
        warteAufText("nachversuch-ergebnis", "geöffnet", app)
        tippe("nachversuch-zurueck", app)
        warteAufText("satz-befund", "Reihenfolge", app)
        tippe("satz-weiter", app)
        warteAufText("satz-nummer", "Satz 2 von 2", app)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        XCTAssertFalse(element("nachversuch-beispiel", app).exists)
    }

    @MainActor func testOffenerSatzUeberWortkarteNachNeustart() {
        let app = start()
        englischeWortkarte(app)
        tippe("wort-aufdecken", app)
        tippe("wort-satzbau", app)
        tippe("satz-zeigen", app)
        warteAufText("satz-vorlage", "Can you touch your toes?", app)
        XCTAssertTrue(finde("satz-weiter", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        aufklappen("rueckblick-oeffnen", app)
        let zeile = "rueckblick-Luzern-3-satz-FS1E.1.A.1.a"
        warteAufText(zeile, "Weiter", app)
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        tippe("wort-FS1E.1.A.1.a", app)
        tippe("wort-aufdecken", app)
        warteAufText("wort-satzbau", "Zweiten Satz fortsetzen", app)
        tippe("wort-satzbau", app)
        warteAufText("satz-nummer", "Satz 2 von 2", app)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        XCTAssertFalse(element("wort-hinten", app).exists)
        tippe("wort-zurueck", app)
        XCTAssertTrue(finde("wort-richtung", app).exists)
    }

    @MainActor func testFranzoesischeLueckeBleibtBisZumNachschauenVerdeckt() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        tippe("lernreise-franzoesisch", app)
        tippe("sprache-wortschatz", app)
        tippe("wort-FS1F.1.A.1.a", app)
        tippe("wort-aufdecken", app)
        tippe("wort-luecke", app)
        warteAufText("nachversuch-auftrag", "Besen", app)
        XCTAssertFalse(finde("nachversuch-luecke", app).label.contains("balai"))
        eingeben("nachversuch-text", "un livre", app)
        tippe("nachversuch-pruefen", app)
        XCTAssertTrue(finde("nachversuch-aendern", app).exists)
        XCTAssertFalse(element("nachversuch-beispiel", app).exists)
        tippe("nachversuch-zeigen", app)
        warteAufText("nachversuch-ergebnis", "geöffnet", app)
        warteAufText("nachversuch-beispiel", "Le sorcier cherche un balai.", app)
        tippe("nachversuch-zurueck", app)
        warteAufText("wort-rueckmeldung", "Nachschauen", app)
    }

    @MainActor func testAndereWendungZeigtZweiFassungenUndErklaerung() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["6. Klasse"].waitForExistence(timeout: 8))
        app.buttons["6. Klasse"].tap()
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        eingeben("wort-suche", "by mistake", app)
        tippe("wort-FS1E.2.A.1.c", app)
        tippe("wort-aufdecken", app)
        tippe("wort-luecke", app)
        XCTAssertTrue(finde("nachversuch-text", app).exists)
        XCTAssertFalse(element("nachversuch-variante", app).exists)
        tippe("nachversuch-hilfe", app)
        warteAufText("nachversuch-tipp", "Tipp zur Wortkarte", app)
        tippe("nachversuch-hilfe", app)
        warteAufText("nachversuch-start", "Für den Ausdruck auf der Karte", app)
        XCTAssertFalse(element("nachversuch-variante", app).exists)
        eingeben("nachversuch-text", "by accident", app)
        tippe("nachversuch-pruefen", app)
        warteAufText("nachversuch-ergebnis", "zweiten Beispiel", app)
        warteAufText("nachversuch-beispiel", "by mistake", app)
        warteAufText("nachversuch-variante", "by accident", app)
        warteAufText("nachversuch-unterschied", "Versehen", app)
        warteAufText("nachversuch-unterschied", "Mantel", app)
        XCTAssertTrue(finde("nachversuch-variante-ton", app).exists)
        tippe("nachversuch-zurueck", app)
        warteAufText("wort-rueckmeldung", "Nachschauen", app)
    }

    @MainActor func testDirekteFrageMitQuelleSchliessenUndNeuOeffnen() {
        let app = start()
        tippe("lernreise-suche", app)
        eingeben("lernsuche-frage", "Mond", app)
        tippe("lernsuche-suchen", app)
        warteAufText("wissen-text-kurz", "Mond", app)
        warteAufText("wissen-quelle", "NASA", app)
        tippe("lernen-schliessen", app)
        XCTAssertTrue(element("wissen-quelle", app).waitForNonExistence(timeout: 8))
        tippe("lernreise-suche", app)
        XCTAssertTrue(finde("lernsuche-frage", app).exists)
        XCTAssertFalse(element("wissen-quelle", app).exists)
        XCTAssertFalse((element("lernsuche-frage", app).value as? String ?? "").contains("Mond"))
    }

    @MainActor func testZusammenlebenDirektMitZweiGeschichtenOhneVorweggenommeneWahl() {
        let app = start()
        tippe("lernreise-bne", app)
        XCTAssertTrue(finde("lernen-bne-1-welt-geschichte", app).exists)
        tippe("lernen-bne-1-rollen-geschichte", app)
        XCTAssertTrue(finde("geschichte-weg-0", app).exists)
        XCTAssertFalse(element("geschichte-wirkung", app).exists)
        XCTAssertFalse(element("geschichte-transfer", app).exists)
        tippe("lernen-schliessen", app)
        aufklappen("rueckblick-oeffnen", app)
        XCTAssertTrue(finde("rueckblick-leer", app).exists)
        zuklappen("rueckblick-oeffnen", app)
    }

    @MainActor func testSatzFortsetzenDirektUeberHeuteOhnePreisgabeNachNeustart() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-englisch", app)
        tippe("sprache-satzbau", app)
        tippe("satz-FS1E.1.A.1.a", app)
        for i in 0...2 { tippe("satz-teil-\(i)", app) }
        tippe("satz-pruefen", app)
        XCTAssertTrue(finde("satz-weiter", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        aufklappen("rueckblick-oeffnen", app)
        let id = "rueckblick-Luzern-3-satz-FS1E.1.A.1.a"
        let p = finde(id, app)
        XCTAssertTrue(p.label.contains("Weiter"))
        XCTAssertFalse(p.label.lowercased().contains("touch"))
        tippe(id, app)
        XCTAssertEqual(finde("satz-nummer", app).label, "Satz 2 von 2")
        XCTAssertFalse(element("satz-vorlage", app).exists)
        eingeben("satz-text", "Please touch the blue star.", app)
        tippe("satz-pruefen", app)
        warteAufText("satz-befund", "stimmt", app)
        tippe("rueckblick-schliessen", app)
        XCTAssertTrue(element(id, app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("rueckblick-leer", app).exists)
    }

    @MainActor func testFachwahlUndGeoeffneteListeNachKantonswechsel() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        XCTAssertTrue(finde("lernreise-englisch", app).exists)
        XCTAssertFalse(element("lernreise-franzoesisch", app).exists)
        aufklappen("rueckblick-oeffnen", app)
        XCTAssertTrue(finde("rueckblick-leer", app).exists)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        XCTAssertTrue(finde("lernreise-franzoesisch", app).exists)
        XCTAssertTrue(element("lernreise-englisch", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("rueckblick-oeffnen", app).value as? String, "Geschlossen")
        XCTAssertFalse(element("rueckblick-leer", app).exists)
        XCTAssertTrue(finde("lernreise-bne", app).exists)
        tippe("lernreise-material", app)
        tippe("lernen-fach-franzoesisch", app)
        tippe("lernen-thema-franzoesisch-3-familie-v1", app)
        XCTAssertTrue(finde("lernen-ton-wissen", app).exists)
        tippe("wort-schatz", app)
        warteAufText("wort-frage", "voici", app)
        XCTAssertFalse(element("lektion-wort-deutsch", app).exists)
        tippe("lektion-wort-zeigen", app)
        warteAufText("lektion-wort-uebersetzung", "hier ist", app)
        tippe("lektion-wort-weiter", app)
        warteAufText("wort-frage", "ma sœur", app)
        XCTAssertFalse(element("lektion-wort-uebersetzung", app).exists)
        tippe("wort-schatz", app)
        tippe("lernen-weiter", app)
        XCTAssertTrue(finde("lernen-ton-versuch", app).exists)
        XCTAssertFalse(element("lernen-ton-hilfe-1", app).exists)
        tippe("lernen-hilfe", app)
        XCTAssertTrue(finde("lernen-ton-hilfe-1", app).exists)
        tippe("lernen-weiter", app)
        XCTAssertTrue(finde("lernen-ton-selbst", app).exists)
        XCTAssertFalse(element("lernen-ton-vergleich", app).exists)
        tippe("lernen-vergleichen", app)
        XCTAssertTrue(finde("lernen-ton-vergleich", app).exists)
        tippe("lernen-vergleichen", app)
        XCTAssertTrue(element("lernen-ton-vergleich", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testForscherfallFrueherNeustartBehaeltFristUndAuftrag() {
        let app = start()
        tippe("lernreise-forschen", app)
        tippe("fall-spur-1-1-v1", app)
        XCTAssertFalse(element("forschen-auftrag", app).exists)
        tippe("forschen-aufdecken", app)
        tippe("deuten-1", app)
        tippe("begruenden-1", app)
        tippe("forschen-vergleichen", app)
        tippe("forschen-weiter", app)
        tippe("folgen-0", app)
        warteAufText("forschen-abstand", "einem Tag", app)
        let termin = finde("forschen-termin", app).label
        XCTAssertFalse(termin.isEmpty)
        tippe("forschen-neu", app)
        warteAufText("forschen-auftrag", "Suche einen Grund", app)
        tippe("forschen-aufdecken", app)
        XCTAssertTrue(finde("deuten-1", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        warteAufText("forschen-auftrag", "Suche einen Grund", app)
        XCTAssertFalse(finde("deuten-1", app).isSelected)
        XCTAssertFalse(finde("begruenden-0", app).isSelected)
        tippe("deuten-1", app)
        tippe("begruenden-0", app)
        tippe("forschen-vergleichen", app)
        tippe("forschen-weiter", app)
        tippe("folgen-0", app)
        warteAufText("forschen-abstand", "Wiederholung bleibt", app)
        XCTAssertEqual(finde("forschen-termin", app).label, termin)
    }

    @MainActor func testForscherfallAuftragBeimZweitenFallOhneLoesung() {
        let app = start()
        tippe("lernreise-forschen", app)
        tippe("fall-spur-1-1-v1", app)
        for nr in 1...2 {
            if nr == 2 { warteAufText("forschen-auftrag", "zweiten Fall", app) }
            tippe("forschen-aufdecken", app)
            tippe("deuten-1", app)
            tippe("begruenden-0", app)
            tippe("forschen-vergleichen", app)
            tippe("forschen-weiter", app)
            if nr == 1 {
                tippe("folgen-1", app)
                warteAufText("forschen-abstand", "einem Tag", app)
                tippe("forschen-neu", app)
            } else {
                warteAufText("forschen-auftrag", "was gleich bleibt", app)
                XCTAssertFalse(element("forschen-folgegrund", app).exists)
                tippe("folgen-0", app)
                warteAufText("forschen-abstand", "Wiederholung bleibt", app)
            }
        }
    }

    @MainActor func testForscherfallEigeneAenderungBleibtBeimFortsetzenNachNeustart() {
        let app = start()
        tippe("lernreise-forschen", app)
        tippe("fall-spur-1-1-v1", app)
        XCTAssertFalse(element("deuten-1", app).exists)
        tippe("vermuten-0", app)
        tippe("forschen-aufdecken", app)
        XCTAssertTrue(finde("deuten-1", app).exists)
        XCTAssertFalse(element("vermuten-0", app).exists)
        tippe("deuten-1", app)
        tippe("begruenden-0", app)
        tippe("forschen-vergleichen", app)
        XCTAssertTrue(finde("forschen-spur", app).label.contains("andere Idee"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertTrue(finde("forschen-spur", app).label.contains("andere Idee"))
        XCTAssertFalse(element("folgen-0", app).exists)
        tippe("forschen-weiter", app)
        tippe("folgen-0", app)
        XCTAssertTrue(finde("forschen-abstand", app).label.contains("drei Tagen"))
        XCTAssertTrue(finde("forschen-quelle", app).label.contains("NMG.1.6.a"))
        XCTAssertFalse(element("forschen-verbinden", app).exists)
        tippe("forschen-wissen", app)
        XCTAssertTrue(finde("forschen-verbinden", app).exists)
        XCTAssertTrue(app.staticTexts["Der Pfiff zum Anstoss"].exists)
        tippe("forschen-wissen", app)
        XCTAssertTrue(element("forschen-verbinden", app).waitForNonExistence(timeout: 5))
        tippe("fall-liste", app)
        tippe("fall-liste", app)
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testForscherfallGleicheAntwortNachLoesungMitEigenerSpur() {
        let app = start()
        tippe("lernreise-nmg", app)
        tippe("nmg-forscherliste", app)
        tippe("fall-spur-1-1-v1", app)
        tippe("vermuten-0", app)
        tippe("forschen-aufdecken", app)
        tippe("forschen-loesung", app)
        XCTAssertTrue(element("forschen-loesung", app).waitForNonExistence(timeout: 8))
        tippe("deuten-1", app)
        tippe("begruenden-0", app)
        tippe("forschen-vergleichen", app)
        let spur = finde("forschen-spur", app)
        XCTAssertTrue(spur.label.contains("Erklärung"))
        XCTAssertFalse(spur.label.contains("andere Idee"))
        tippe("forschen-weiter", app)
        tippe("folgen-0", app)
        XCTAssertTrue(finde("forschen-abstand", app).label.contains("einem Tag"))
        tippe("forschen-neu", app)
        XCTAssertTrue(finde("forschen-aufdecken", app).exists)
        XCTAssertFalse(element("forschen-spur", app).exists)
        XCTAssertFalse(element("forschen-folgegrund", app).exists)
        XCTAssertFalse(finde("vermuten-0", app).isSelected)
    }

    @MainActor func testForscherfallGrundErneutWaehlenUndFolgehilfeGetrennt() {
        let app = start()
        tippe("lernreise-forschen", app)
        tippe("fall-spur-1-1-v1", app)
        tippe("forschen-aufdecken", app)
        XCTAssertFalse(finde("forschen-vergleichen", app).isEnabled)
        tippe("deuten-1", app)
        tippe("begruenden-1", app)
        tippe("forschen-vergleichen", app)
        XCTAssertTrue(finde("forschen-rueckmeldung", app).label.contains("Welcher Grund"))
        XCTAssertTrue(finde("forschen-spur", app).label.contains("keine Vermutung"))
        tippe("forschen-nochmal", app)
        XCTAssertFalse(finde("forschen-vergleichen", app).isEnabled)
        tippe("deuten-1", app)
        tippe("begruenden-0", app)
        tippe("forschen-vergleichen", app)
        XCTAssertFalse(element("forschen-spur", app).exists)
        tippe("forschen-weiter", app)
        tippe("forschen-folgehilfe", app)
        XCTAssertTrue(element("forschen-folgehilfe", app).waitForNonExistence(timeout: 8))
        tippe("folgen-0", app)
        XCTAssertTrue(finde("forschen-abstand", app).label.contains("einem Tag"))
    }

    @MainActor func testBildwortPaarMitHilfeUndWahlNachNeustart() {
        let app = start()
        tippe("lernreise-bilder", app)
        tippe("bildweg-gruppe-0", app)
        tippe("bildweg-wort-katze", app)
        XCTAssertEqual(finde("bildweg-name-deutsch", app).label, "die Katze")
        XCTAssertEqual(finde("bildweg-satz-deutsch", app).label, "Die Katze schläft im Korb.")
        for fach in ["englisch", "franzoesisch"] {
            XCTAssertFalse(element("bildweg-name-" + fach, app).exists)
            XCTAssertFalse(element("bildweg-satz-" + fach, app).exists)
            XCTAssertFalse(element("bildweg-ton-wort-" + fach, app).exists)
        }
        tippe("bildweg-start-paar", app)
        XCTAssertEqual(finde("bildweg-vorlage", app).label, "die Katze")
        XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
        tippe("bildweg-hilfe", app)
        let tipp = neuerBildhinweis(app).label
        XCTAssertEqual(tipp, "Suche die spitzen Ohren und die langen Haare neben der Nase.")
        let tasten = (0..<3).map { "bildweg-wahl-\($0)" }
        let namen = tasten.map { finde($0, app).label }
        guard let index = namen.firstIndex(of: "die Katze") else { return XCTFail("Das gleiche Bild fehlt.") }
        XCTAssertEqual(Set(namen).count, 3)
        tippe(tasten[index], app)
        XCTAssertTrue(finde("bildweg-pruefen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertTrue(finde(tasten[index], app).isSelected)
        XCTAssertFalse(element("bildweg-ergebnis", app).exists)

        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-bilder", app)
        XCTAssertEqual(finde("bildweg-nummer", app).label, "Bild 1 von 6")
        XCTAssertEqual(finde("bildweg-hinweis", app).label, tipp)
        XCTAssertEqual(tasten.map { finde($0, app).label }, namen)
        XCTAssertEqual(tasten.filter { finde($0, app).isSelected }, [tasten[index]])
        XCTAssertFalse(element("bildweg-ergebnis", app).exists)
        tippe("bildweg-pruefen", app)
        XCTAssertTrue(finde("bildweg-ergebnis", app).label.contains("Das passt!"))
        XCTAssertEqual(finde("bildweg-name-deutsch", app).label, "die Katze")
        XCTAssertFalse(element("bildweg-pruefen", app).exists)
        tippe("bildweg-weiter", app)
        XCTAssertTrue(finde("bildweg-nummer", app).wait(for: \.label, toEqual: "Bild 2 von 6", timeout: 8))
        XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
        XCTAssertFalse(element("bildweg-hinweis", app).exists)
    }

    @MainActor func testBildmengeZaehlenUndSechsmalOhneAntwort() {
        let app = start()
        tippe("lernreise-bilder", app)
        tippe("bildweg-gruppe-0", app)
        tippe("bildweg-start-menge", app)
        tippe("bildweg-hilfe", app)
        XCTAssertTrue(neuerBildhinweis(app).label.contains("Zähle die Punkte"))
        let stand = finde("bildweg-gezaehlt", app)
        XCTAssertEqual(stand.label, "Gezählt · 0")
        tippe("bildweg-punkt-0", app)
        XCTAssertTrue(stand.wait(for: \.label, toEqual: "Gezählt · 1", timeout: 8))
        XCTAssertEqual(finde("bildweg-punkt-0", app).value as? String, "Gezählt")
        tippe("bildweg-punkt-0", app)
        XCTAssertTrue(stand.wait(for: \.label, toEqual: "Gezählt · 0", timeout: 8))
        tippe("bildweg-punkt-1", app)
        XCTAssertTrue(stand.wait(for: \.label, toEqual: "Gezählt · 1", timeout: 8))
        XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
        // Auch eine angetippte, unbestätigte Wahl muss ohne Wertung verschwinden.
        tippe("bildweg-wahl-0", app)
        XCTAssertTrue(finde("bildweg-pruefen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        tippe("bildweg-auslassen", app)
        for nr in 2...6 {
            let nummer = finde("bildweg-nummer", app)
            XCTAssertTrue(nummer.wait(for: \.label, toEqual: "Bild \(nr) von 6", timeout: 8))
            XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
            XCTAssertFalse(element("bildweg-ergebnis", app).exists)
            XCTAssertFalse(element("bildweg-gezaehlt", app).exists)
            XCTAssertFalse(element("bildweg-hinweis", app).exists)
            tippe("bildweg-auslassen", app)
        }
        XCTAssertTrue(finde("bildweg-ende", app).exists)
        let bilanz = finde("bildweg-bilanz", app).label.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        XCTAssertEqual(bilanz, "Bestätigt · 0 Ohne Antwort · 6")
        XCTAssertFalse(element("bildweg-auslassen", app).exists)
        tippe("bildweg-fertig", app)
        XCTAssertTrue(finde("bildweg-wort-katze", app).exists)
        tippe("bildweg-schliessen", app)
        tippe("lernreise-bilder", app)
        XCTAssertTrue(finde("bildweg-gruppe-0", app).exists)
        XCTAssertFalse(element("bildweg-ende", app).exists)
        XCTAssertFalse(element("bildweg-nummer", app).exists)
    }

    @MainActor func testBildspracheWechseltZwischenLuzernUndBern() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        let sprachen = finde("lernreise-sprachen", app)
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: "Englisch · Französisch ab der 5. Klasse", timeout: 8))
        tippe("lernreise-bilder", app)
        tippe("bildweg-gruppe-0", app)
        tippe("bildweg-wort-katze", app)
        XCTAssertEqual(finde("bildweg-name-englisch", app).label, "the cat")
        XCTAssertEqual(finde("bildweg-satz-englisch", app).label, "The cat sleeps in the basket.")
        XCTAssertFalse(element("bildweg-name-franzoesisch", app).exists)
        tippe("bildweg-zurueck", app)
        tippe("bildweg-start-wort-englisch", app)
        XCTAssertEqual(finde("bildweg-lesewort", app).label, "the cat")
        tippe("bildweg-hilfe", app)
        XCTAssertTrue(element("bildweg-hilfe", app).waitForNonExistence(timeout: 8))
        let tipp = neuerBildhinweis(app).label
        XCTAssertEqual(tipp, "Suche die spitzen Ohren und die langen Haare neben der Nase.")
        tippe("bildweg-schliessen", app)
        XCTAssertTrue(element("bildweg-schliessen", app).waitForNonExistence(timeout: 8))

        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: "Französisch · Englisch ab der 5. Klasse", timeout: 8))
        tippe("lernreise-bilder", app)
        tippe("bildweg-gruppe-0", app)
        XCTAssertFalse(element("bildweg-start-wort-englisch", app).exists)
        tippe("bildweg-start-wort-franzoesisch", app)
        XCTAssertEqual(finde("bildweg-lesewort", app).label, "le chat")
        XCTAssertFalse(element("bildweg-hinweis", app).exists)
        let tasten = (0..<3).map { "bildweg-wahl-\($0)" }
        let beschreibungen = tasten.map { finde($0, app).label }
        XCTAssertTrue(Set(beschreibungen).isDisjoint(with: ["die Katze", "le chat", "the cat"]))
        XCTAssertFalse(beschreibungen.contains(tipp))
        guard let index = beschreibungen.firstIndex(of: "Dieses Tier schnurrt und macht Miau.") else { return XCTFail("Die Beschreibung zur Katze fehlt.") }
        tippe(tasten[index], app)
        tippe("bildweg-pruefen", app)
        XCTAssertTrue(finde("bildweg-ergebnis", app).label.contains("Das passt!"))
        XCTAssertEqual(finde("bildweg-name-franzoesisch", app).label, "le chat")
        XCTAssertEqual(finde("bildweg-satz-franzoesisch", app).label, "Le chat dort dans le panier.")
        tippe("bildweg-schliessen", app)
        XCTAssertTrue(element("bildweg-schliessen", app).waitForNonExistence(timeout: 8))

        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Luzern"].waitForExistence(timeout: 8))
        app.buttons["Luzern"].tap()
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: "Englisch · Französisch ab der 5. Klasse", timeout: 8))
        tippe("lernreise-bilder", app)
        XCTAssertEqual(finde("bildweg-lesewort", app).label, "the cat")
        XCTAssertEqual(finde("bildweg-hinweis", app).label, tipp)
        XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
        XCTAssertFalse(element("bildweg-ergebnis", app).exists)
    }

    @MainActor func testWeiterBildwahlNurImPassendenKantonNachNeustart() {
        let app = start()
        tippe("lernreise-klasse", app)
        let dritte = app.buttons["3. Klasse"]
        XCTAssertTrue(dritte.waitForExistence(timeout: 8))
        dritte.tap()
        let sprachen = finde("lernreise-sprachen", app)
        let luzern = "Englisch · Französisch ab der 5. Klasse"
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: luzern, timeout: 8))
        tippe("lernreise-bilder", app)
        tippe("bildweg-gruppe-0", app)
        tippe("bildweg-start-wort-englisch", app)
        XCTAssertEqual(finde("bildweg-lesewort", app).label, "the cat")
        XCTAssertFalse(element("bildweg-hinweis", app).exists)
        tippe("bildweg-hilfe", app)
        XCTAssertTrue(element("bildweg-hilfe", app).waitForNonExistence(timeout: 8))
        let tipp = neuerBildhinweis(app).label
        XCTAssertEqual(tipp, "Suche die spitzen Ohren und die langen Haare neben der Nase.")
        XCTAssertFalse(element("bildweg-fehler", app).exists)
        XCTAssertFalse(finde("bildweg-pruefen", app).isEnabled)
        let wahl = finde("bildweg-wahl-1", app).label
        tippe("bildweg-wahl-1", app)
        XCTAssertTrue(finde("bildweg-pruefen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        tippe("bildweg-schliessen", app)
        XCTAssertTrue(finde("weiter-zuletzt", app).exists)

        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: "Französisch · Englisch ab der 5. Klasse", timeout: 8))
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Luzern"].waitForExistence(timeout: 8))
        app.buttons["Luzern"].tap()
        XCTAssertTrue(sprachen.wait(for: \.label, toEqual: luzern, timeout: 8))
        XCTAssertTrue(finde("weiter-zuletzt", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("bildweg-lesewort", app).label, "the cat")
        XCTAssertEqual(finde("bildweg-hinweis", app).label, tipp)
        XCTAssertFalse(element("bildweg-hilfe", app).exists)
        XCTAssertEqual(finde("bildweg-wahl-1", app).label, wahl)
        XCTAssertTrue(finde("bildweg-wahl-1", app).isSelected)
        XCTAssertFalse(element("bildweg-ergebnis", app).exists)
    }

    @MainActor func testWeiterAeltereModulrundeNebenDemTagesziel() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("pruefheft-start-mathematik", app)
        let frage = finde("lernreise-frage", app).label
        tippe("lernreise-wahl-1", app)
        tippe("lernreise-tipp", app)
        let tipp = finde("lernreise-hilfe", app).label
        tippe("lernreise-pausieren", app)
        XCTAssertTrue(finde("weiter-zuletzt", app).exists)
        XCTAssertFalse(element("weiter-mehr", app).exists)
        tippe("lernreise-tagesziel", app)
        tippe("tag-start-knacknuss", app)
        let aufgabe = finde("tag-aufgabe", app).label
        tippe("tag-pause", app)
        XCTAssertTrue(element("tag-aufgabe", app).waitForNonExistence(timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("tag-aufgabe", app).label, aufgabe)
        XCTAssertFalse(element("tag-vergleich", app).exists)
        tippe("tag-pause", app)
        XCTAssertTrue(element("tag-aufgabe", app).waitForNonExistence(timeout: 8))
        tippe("weiter-mehr", app)
        tippe("weiter-runde-1", app)
        XCTAssertEqual(finde("lernreise-frage", app).label, frage)
        XCTAssertEqual(finde("lernreise-hilfe", app).label, tipp)
        XCTAssertTrue(finde("lernreise-wahl-1", app).isSelected)
        XCTAssertFalse(element("modul-anschluss", app).exists)
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(finde("modul-anschluss", app).exists)
    }

    @MainActor func testTagesvorschlagSetztEigenesBlattDesselbenZielsNachNeustartFort() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-einstieg", app)
        let einstieg = finde("ziel-frage", app).label
        tippe("ziel-schliessen", app)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
        übungsweg(app)
        XCTAssertTrue(finde("ziel-anderer-kanton-einstieg", app).label.contains("Luzern"))
        tippe("ziel-teil-üben", app)
        let übung = finde("ziel-frage", app).label
        XCTAssertNotEqual(übung, einstieg)
        tippe("ziel-tipp", app)
        let tipp = finde("ziel-hilfe-1", app).label
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-ziele", app)
        tippe("ziel-heute", app)
        tippe("ziel-start", app)
        XCTAssertEqual(finde("ziel-frage", app).label, übung)
        XCTAssertEqual(finde("ziel-hilfe-1", app).label, tipp)
        tippe("ziel-schliessen", app)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Luzern"].waitForExistence(timeout: 8))
        app.buttons["Luzern"].tap()
        tippe("lernreise-ziele", app)
        tippe("ziel-heute", app)
        XCTAssertTrue(finde("ziel-anderer-kanton-üben", app).label.contains("Bern"))
        tippe("ziel-start", app)
        XCTAssertEqual(finde("ziel-frage", app).label, einstieg)
        XCTAssertFalse(element("ziel-hilfe-1", app).exists)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
    }

    @MainActor func testWeiterOffenerUebungsteilBleibtInSeinemKanton() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        let frage = finde("ziel-frage", app).label
        tippe("ziel-tipp", app)
        let tipp = finde("ziel-hilfe-1", app).label
        tippe("ziel-schliessen", app)
        XCTAssertTrue(finde("weiter-zuletzt", app).exists)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
        übungsweg(app)
        XCTAssertTrue(finde("ziel-anderer-kanton-üben", app).label.contains("Luzern"))
        XCTAssertFalse(element("ziel-teil-üben", app).exists)
        XCTAssertFalse(element("ziel-hilfe-1", app).exists)
        tippe("ziel-schliessen", app)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Luzern"].waitForExistence(timeout: 8))
        app.buttons["Luzern"].tap()
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("ziel-frage", app).label, frage)
        XCTAssertEqual(finde("ziel-hilfe-1", app).label, tipp)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
    }

    @MainActor func testWeiterZusatzfrageMitTippOhnePrivatenEntwurf() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        eingeben("ziel-eingabe", "9", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("probe-start-schritt", app)
        let frage = finde("probe-frage", app).label
        XCTAssertTrue(frage.contains("Nüsse"))
        tippe("probe-tipp", app)
        let tipp = finde("probe-hinweis", app).label
        eingeben("probe-text", "12", app)
        XCTAssertTrue(finde("probe-pruefen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("probe-frage", app).label, frage)
        XCTAssertEqual(finde("probe-hinweis", app).label, tipp)
        XCTAssertFalse(finde("probe-pruefen", app).isEnabled)
        XCTAssertFalse(element("probe-loesung-schritt", app).exists)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        eingeben("probe-text", "6", app)
        tippe("probe-pruefen", app)
        XCTAssertTrue(finde("probe-ergebnis-schritt", app).label.contains("Eingabe passt hier."))
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
    }

    @MainActor func testWeiterLaborMerktHilfenBisZurBestaetigung() {
        let app = start()
        tippe("lernreise-labor", app)
        tippe("labor-MI.2.3.a", app)
        tippe("labor-tipp", app)
        let tipp = finde("labor-hinweis", app).label
        tippe("labor-beispiel", app)
        let beispiel = finde("labor-loesung", app).label
        let frage = finde("labor-frage", app).label
        tippe("labor-wahl-1", app)
        XCTAssertTrue(finde("labor-pruefen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("labor-hinweis", app).label, tipp)
        XCTAssertEqual(finde("labor-loesung", app).label, beispiel)
        XCTAssertEqual(finde("labor-frage", app).label, frage)
        // Im Labor wird erst die bestätigte Wahl gespeichert.
        XCTAssertFalse(finde("labor-wahl-1", app).isSelected)
        XCTAssertFalse(finde("labor-pruefen", app).isEnabled)
        XCTAssertFalse(element("labor-ergebnis", app).exists)
        tippe("labor-wahl-1", app)
        tippe("labor-pruefen", app)
        XCTAssertTrue(finde("labor-ergebnis", app).label.contains("Wahl passt"))
        tippe("labor-schliessen", app)
        XCTAssertTrue(element("labor-ergebnis", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("lernreise-tagesziel", app).exists)
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testLesetextAuftragUndAntwortenBleibenGetrennt() {
        let app = start()
        tippe("lernreise-fach-deutsch", app)
        for _ in 0..<2 {
            tippe("lernreise-wahl-0", app)
            tippe("lernreise-pruefen", app)
            tippe("lernreise-weiter", app)
            XCTAssertTrue(element("lernreise-feedback", app).waitForNonExistence(timeout: 8))
        }
        tippe("karte-einzeln", app)
        XCTAssertEqual(finde("karte-auftrag-text", app).label, "Wer malt?")
        XCTAssertEqual(finde("karte-lesen-text", app).label, "Mia malt. Ueli singt.")
        for teil in ["auftrag", "lesetext", "erste", "zweite", "dritte", "ganzeKarte"] {
            XCTAssertTrue(finde("karte-ton-" + teil, app).exists)
        }
        XCTAssertFalse(element("karte-ton-tipp", app).exists)
        XCTAssertFalse(element("karte-tonstand", app).exists)
        XCTAssertFalse(element("lernreise-pruefen", app).isEnabled)
        tippe("lernreise-tipp", app)
        // Beim Sichern sowie nach dem Scrollen zum Tipp bleibt die
        // Stopptaste ausserhalb der gesperrten Karteninhalte erreichbar.
        let stopp = app.navigationBars.buttons["karte-ton-stopp"]
        XCTAssertTrue(stopp.waitForExistence(timeout: 8))
        XCTAssertEqual(stopp.label, "Ton stoppen")
        XCTAssertTrue(stopp.isEnabled && stopp.isHittable)
        XCTAssertEqual(app.buttons.matching(identifier: "karte-ton-stopp").count, 1)
        stopp.tap()
        XCTAssertTrue(finde("karte-ton-tipp", app).exists)
        XCTAssertFalse(element("lernreise-pruefen", app).isEnabled)
        XCTAssertFalse(element("karte-tonstand", app).exists)
        tippe("karte-einzeln", app)
        tippe("lernreise-wahl-0", app)
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(finde("lernreise-feedback", app).exists)
    }

    @MainActor func testModulhinweisPasstZurWahlImGrundpaar() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("pruefheft-start-mathematik", app)
        XCTAssertTrue(finde("lernreise-frage", app).label.contains("Dosen"))
        XCTAssertFalse(element("modul-pruefschritt", app).exists)
        tippe("lernreise-wahl-1", app)
        XCTAssertEqual(finde("lernreise-wahl-1", app).label, "3")
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(finde("modul-pruefschritt", app).label.contains("offenen Dosen"))
        tippe("lernreise-weiter", app)
        XCTAssertTrue(element("modul-pruefschritt", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testModultestWechseltNachUeberspringenUndErklaertDieDritteWahl() {
        let app = start()
        func öffnen() {
            tippe("pruefheft-oeffnen", app)
            tippe("pruefheft-mathematik", app)
        }
        func neuLaden() {
            XCTAssertTrue(element("lernreise-ende", app).waitForNonExistence(timeout: 8))
            app.terminate()
            app.launch()
            tippe("station-lernreise", app)
            öffnen()
        }
        öffnen()
        for wort in ["Dosen", "Eier"] {
            XCTAssertTrue(finde("modul-wechsel", app).label.contains("noch nicht"))
            tippe("pruefheft-start-mathematik", app)
            XCTAssertTrue(finde("lernreise-frage", app).label.contains(wort))
            tippe("modul-auslassen", app)
            let karte = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "label CONTAINS %@", "Karte 2 von 2"),
                object: element("lernreise-stand", app))
            XCTAssertEqual(XCTWaiter.wait(for: [karte], timeout: 12), .completed)
            tippe("modul-auslassen", app)
            XCTAssertTrue(finde("modul-anzahl", app).label.contains("Bestätigte Antworten · 0"))
            tippe("lernreise-ende", app)
            neuLaden()
        }
        tippe("pruefheft-start-mathematik", app)
        XCTAssertTrue(finde("lernreise-frage", app).label.contains("Becher"))
        XCTAssertFalse(element("modul-pruefschritt", app).exists)
        // Dritte Ziehung im neuen Profil. Der erste Knopf zeigt zwei Halme.
        XCTAssertEqual(finde("lernreise-wahl-0", app).label, "2")
        tippe("lernreise-wahl-0", app)
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(finde("modul-pruefschritt", app).label.contains("siebte"))
        tippe("lernreise-weiter", app)
        XCTAssertTrue(element("modul-pruefschritt", app).waitForNonExistence(timeout: 8))
        tippe("modul-auslassen", app)
        tippe("lernreise-ende", app)
        neuLaden()
        XCTAssertTrue(finde("modul-wechsel", app).label.contains("Wiederholung"))
        let ziel = "mathematik-1-paare-zusatz"
        aufklappen("pruefheft-abschnitt-" + ziel, app)
        XCTAssertFalse(element("modul-alte-wahl", app).exists)
        aufklappen("modul-rueckblick-" + ziel, app)
        XCTAssertEqual(finde("modul-alte-wahl", app).label, "Deine Wahl · 2")
        XCTAssertTrue(finde("modul-pruefschritt", app).label.contains("siebte"))
        XCTAssertFalse(element("modul-vergleich", app).exists)
        tippe("modul-vergleichen", app)
        XCTAssertTrue(finde("modul-vergleich", app).exists)
        tippe("modul-ueben-" + ziel, app)
        XCTAssertTrue(finde("ziel-teil-üben", app).exists)
        XCTAssertFalse(element("ziel-liste-ma-1-doppelt", app).exists)
    }

    @MainActor func testJahresfrageMitTippBeispielUndGeschlossenemVergleich() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("jahr-öffnen-mathematik-1-praxis-v1", app)
        tippe("jahr-start", app)
        tippe("jahr-weg-zeichnen", app)
        tippe("jahr-wahl-1", app)
        XCTAssertFalse(element("jahr-vertiefen", app).exists)
        tippe("jahr-bestätigen", app)
        tippe("jahr-erster-passt", app)
        let termin = finde("jahr-termin", app).label
        XCTAssertFalse(element("jahr-rueckschau-grund", app).exists)
        tippe("jahr-rueckschau", app)
        warteAufText("jahr-rueckschau-ziel", "Rest", app)
        warteAufText("jahr-rueckschau-wahl-1", "noch nicht", app)
        warteAufText("jahr-rueckschau-antwort-1", "4 Karten", app)
        warteAufText("jahr-rueckschau-wahl-0", "Antwort passt", app)
        warteAufText("jahr-rueckschau-antwort-0", "3 Karten", app)
        warteAufText("jahr-rueckschau-grund", "13 Karten", app)
        XCTAssertFalse(element("jahr-klein", app).exists)
        tippe("jahr-rueckschau", app)
        XCTAssertFalse(element("jahr-rueckschau-grund", app).exists)
        tippe("jahr-vertiefen", app)
        warteAufText("jahr-denkweg", "entscheidet", app)
        warteAufText("jahr-klein", "Murmeln", app)
        XCTAssertFalse(element("jahr-klein-beispiel", app).exists)
        tippe("jahr-klein-tipp", app)
        warteAufText("jahr-klein-hinweis", "leeren Plätze", app)
        tippe("jahr-klein-vergleich", app)
        warteAufText("jahr-klein-beispiel", "bleiben 3", app)
        tippe("jahr-vertiefen", app)
        XCTAssertEqual(finde("jahr-termin", app).label, termin)
        tippe("jahr-wechsel", app)
        XCTAssertFalse(element("jahr-probe", app).exists)
        tippe("jahr-ausgang", app)
        warteAufText("jahr-ausgang-text", "Briefe", app)
        XCTAssertFalse(element("jahr-klein-beispiel", app).exists)
        XCTAssertFalse(element("jahr-probe", app).exists)
    }

    @MainActor func testWiesenbilderUndErneutesOeffnenNachPause() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-nmg", app)
        tippe("jahr-öffnen-nmg-1-praxis-v1", app)
        tippe("jahr-start", app)
        warteAufText("jahr-bild-falter", "Gelber Falter", app)
        warteAufText("jahr-bild-schnecke", "keine Flügel", app)
        XCTAssertFalse(element("jahr-bild-käfer", app).exists)
        tippe("jahr-weg-zeichnen", app)
        warteAufText("jahr-bild-roterKäfer", "Roter Käfer", app)
        XCTAssertFalse(element("jahr-bild-amsel", app).exists)
        tippe("jahr-wahl-1", app)
        tippe("jahr-bestätigen", app)
        tippe("jahr-erster-passt", app)
        tippe("jahr-wechsel", app)
        warteAufText("jahr-bild-käfer", "Brauner Käfer", app)
        tippe("jahr-vergleichen", app)
        tippe("jahr-zweiter-passt", app)
        warteAufText("jahr-pause", "Wiederholung bleibt", app)
        XCTAssertTrue(finde("jahr-termin", app).exists)
    }

    @MainActor func testJahresauftragMitTeilschrittUndNeustartVorBestaetigung() {
        let app = start()
        let id = "mathematik-1-praxis-v1"
        func öffnen() {
            tippe("pruefheft-oeffnen", app)
            tippe("pruefheft-mathematik", app)
            tippe("jahr-öffnen-" + id, app)
        }
        öffnen()
        tippe("jahr-start", app)
        XCTAssertTrue(finde("jahr-auftrag", app).label.contains("Briefe"))
        XCTAssertFalse(element("jahr-hilfe-1", app).exists)
        tippe("jahr-weiterhelfen", app)
        XCTAssertTrue(finde("jahr-hilfe-1", app).label.contains("gelben"))
        tippe("jahr-weiterhelfen", app)
        XCTAssertTrue(finde("jahr-hilfe-2", app).label.contains("Reihen"))
        XCTAssertFalse(element("jahr-hilfe-3", app).exists)
        tippe("jahr-weg-zeichnen", app)
        XCTAssertFalse(finde("jahr-bestätigen", app).isEnabled)
        tippe("jahr-wahl-1", app)
        XCTAssertTrue(finde("jahr-bestätigen", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertFalse(element("jahr-ergebnis", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        öffnen()
        XCTAssertTrue(finde("jahr-wahl-1", app).isSelected)
        tippe("jahr-bestätigen", app)
        XCTAssertTrue(finde("jahr-ergebnis", app).label.contains("passt noch nicht"))
        tippe("jahr-erster-passt", app)
        XCTAssertTrue(finde("jahr-pause", app).label.contains("einem Tag"))
        tippe("jahr-pausieren", app)
        XCTAssertTrue(finde("jahr-stand-" + id, app).label.contains("passt noch nicht"))
    }

    @MainActor func testJahresauftragMitZweiterAufgabeUndGetrenntemUrteil() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("jahr-öffnen-mathematik-1-zug-v1", app)
        tippe("jahr-start", app)
        tippe("jahr-weg-legen", app)
        tippe("jahr-wahl-1", app)
        tippe("jahr-bestätigen", app)
        XCTAssertTrue(finde("jahr-ergebnis", app).label.contains("Wahl passt."))
        tippe("jahr-erster-passt", app)
        XCTAssertTrue(finde("jahr-pause", app).label.contains("3 Tagen"))
        tippe("jahr-wechsel", app)
        XCTAssertTrue(finde("jahr-anderer-auftrag", app).label.contains("Reihen"))
        XCTAssertFalse(element("jahr-probe", app).exists)
        tippe("jahr-vergleichen", app)
        XCTAssertTrue(finde("jahr-probe", app).label.contains("16"))
        tippe("jahr-zweiter-unsicher", app)
        let fertig = finde("jahr-fertig", app).label
        XCTAssertTrue(fertig.contains("Wahl passt."))
        XCTAssertTrue(fertig.contains("noch unsicher"))
        tippe("jahr-neu", app)
        XCTAssertTrue(finde("jahr-auftrag", app).label.contains("Einkleben"))
        XCTAssertFalse(element("jahr-probe", app).exists)
    }

    @MainActor private func bildsuche(_ app: XCUIApplication, klasse: Int = 1, bern: Bool = false) {
        if klasse != 1 {
            tippe("lernreise-klasse", app)
            let stufe = app.buttons["\(klasse). Klasse"]
            XCTAssertTrue(stufe.waitForExistence(timeout: 8))
            stufe.tap()
            let text = klasse == 3 ? "Englisch · Französisch ab der 5. Klasse" : "Du kannst Englisch und Französisch entdecken."
            XCTAssertTrue(finde("lernreise-sprachen", app).wait(for: \.label, toEqual: text, timeout: 8))
        }
        if bern {
            tippe("lernreise-kanton", app)
            XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
            app.buttons["Bern"].tap()
            XCTAssertTrue(finde("lernreise-sprachen", app).wait(for: \.label,
                          toEqual: "Französisch · Englisch ab der 5. Klasse", timeout: 8))
        }
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
    }

    @MainActor private func bildfrage(_ text: String, _ app: XCUIApplication) {
        eingeben("lernsuche-frage", text, app)
        tippe("lernsuche-suchen", app)
    }

    @MainActor func testBildfundEinzahlUndMehrzahlInDerErstenKlasse() {
        let app = start()
        bildsuche(app)
        for wort in ["Katze", "Katzen"] {
            bildfrage(wort, app)
            XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "die Katze")
            XCTAssertEqual(finde("bildfund-satz-deutsch", app).label, "Die Katze schläft im Korb.")
            XCTAssertTrue(finde("bildfund-mehrzahl", app).label.contains("die Katzen"))
            XCTAssertTrue(finde("bildfund-merkmal", app).label.contains("schnurrt"))
            XCTAssertEqual(finde("bildfund-quelle", app).label, "Chnobel · Bildwörter 1 · Tiere · die Katze")
            for fach in ["englisch", "franzoesisch"] {
                XCTAssertFalse(element("bildfund-name-" + fach, app).exists)
                XCTAssertFalse(element("bildfund-satz-" + fach, app).exists)
                XCTAssertFalse(element("bildfund-ton-wort-" + fach, app).exists)
                XCTAssertFalse(element("bildfund-ueben-" + fach, app).exists)
            }
            XCTAssertFalse(element("lernsuche-offen", app).exists)
            tippe("lernsuche-neu", app)
            XCTAssertTrue(element("bildfund-name-deutsch", app).waitForNonExistence(timeout: 8))
            XCTAssertFalse(element("bildfund-quelle", app).exists)
        }
    }

    @MainActor func testBildfundEnglischInLuzernErstErinnernDannAufdecken() {
        let app = start()
        bildsuche(app, klasse: 3)
        bildfrage("Wie heisst die Katze auf Englisch?", app)
        XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "die Katze")
        XCTAssertEqual(finde("bildfund-name-englisch", app).label, "the cat")
        XCTAssertEqual(finde("bildfund-satz-englisch", app).label, "The cat sleeps in the basket.")
        XCTAssertFalse(element("bildfund-name-franzoesisch", app).exists)
        let quelle = finde("bildfund-quelle", app).label
        tippe("bildfund-ueben-englisch", app)
        XCTAssertTrue(finde("bildfund-aufdecken", app).exists)
        XCTAssertTrue(finde("bildfund-merkmal", app).label.contains("schnurrt"))
        for id in ["name-deutsch", "name-englisch", "satz-deutsch", "satz-englisch",
                   "ton-wort-englisch", "ton-satz-englisch", "mehrzahl", "quelle"] {
            XCTAssertFalse(element("bildfund-" + id, app).exists, id)
        }
        XCTAssertFalse(app.staticTexts["the cat"].exists)
        tippe("bildfund-aufdecken", app)
        XCTAssertEqual(finde("bildfund-name-englisch", app).label, "the cat")
        XCTAssertEqual(finde("bildfund-satz-englisch", app).label, "The cat sleeps in the basket.")
        XCTAssertFalse(element("bildfund-name-deutsch", app).exists)
        tippe("bildfund-zurueck", app)
        XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "die Katze")
        XCTAssertEqual(finde("bildfund-quelle", app).label, quelle)
        tippe("lernsuche-neu", app)
        bildfrage("Wie heisst auf Englisch die Katze?", app)
        XCTAssertEqual(finde("bildfund-name-englisch", app).label, "the cat")
        XCTAssertEqual(finde("bildfund-quelle", app).label, quelle)
    }

    @MainActor func testBildfundFranzoesischInBernVomFremdwortZumBild() {
        let app = start()
        bildsuche(app, klasse: 3, bern: true)
        bildfrage("Was bedeutet le chat?", app)
        XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "die Katze")
        XCTAssertEqual(finde("bildfund-name-franzoesisch", app).label, "le chat")
        XCTAssertEqual(finde("bildfund-satz-franzoesisch", app).label, "Le chat dort dans le panier.")
        XCTAssertTrue(finde("bildfund-ueben-franzoesisch", app).exists)
        XCTAssertFalse(element("bildfund-name-englisch", app).exists)
        XCTAssertFalse(element("bildfund-satz-englisch", app).exists)
        XCTAssertFalse(element("bildfund-ueben-englisch", app).exists)
        XCTAssertFalse(element("bildfund-vorschlag", app).exists)
    }

    @MainActor func testBildfundFahrradUndTippfehlerMitBestaetigung() {
        let app = start()
        bildsuche(app, klasse: 5)
        bildfrage("Wie heisst das Fahrrad auf Französisch?", app)
        XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "das Velo")
        XCTAssertEqual(finde("bildfund-name-franzoesisch", app).label, "le vélo")
        XCTAssertEqual(finde("bildfund-satz-franzoesisch", app).label, "Je vais au lac à vélo.")
        XCTAssertEqual(finde("bildfund-name-englisch", app).label, "the bicycle")
        XCTAssertEqual(finde("bildfund-quelle", app).label, "Chnobel · Bildwörter 1 · Unterwegs · das Velo")
        bildfrage("Schmeterling", app)
        XCTAssertTrue(finde("bildfund-vorschlag", app).label.contains("Schmetterling"))
        for id in ["quelle", "merkmal", "mehrzahl", "name-deutsch", "name-englisch", "name-franzoesisch"] {
            XCTAssertFalse(element("bildfund-" + id, app).exists, id)
        }
        tippe("bildfund-vorschlag", app)
        XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "der Schmetterling")
        XCTAssertEqual(finde("bildfund-name-englisch", app).label, "the butterfly")
        XCTAssertEqual(finde("bildfund-name-franzoesisch", app).label, "le papillon")
        XCTAssertFalse(element("bildfund-vorschlag", app).exists)
        warteAufText("wissen-thema", "Schmetterling", app)
        bildfrage("Warum?", app)
        warteAufText("wissen-thema", "Schmetterling", app)
        XCTAssertTrue(finde("wissen-text-warum", app).exists)
        // Eine erneute Schreibkorrektur braucht wieder eine eigene Bestätigung.
        bildfrage("Schmeterling", app)
        XCTAssertTrue(finde("bildfund-vorschlag", app).exists)
        XCTAssertFalse(element("bildfund-name-deutsch", app).exists)
    }

    @MainActor func testBildfundPrivateAngabenUndHilferufEntfernenTreffer() {
        let app = start()
        bildsuche(app)
        for (frage, antwort) in [("mein Name ist Katze", "lernsuche-privat"),
                                  ("Meine Adresse ist Katzenweg 3", "lernsuche-privat"),
                                  ("Ich habe Angst vor der Katze", "lernsuche-hilfe")] {
            bildfrage("Katze", app)
            XCTAssertEqual(finde("bildfund-name-deutsch", app).label, "die Katze")
            bildfrage(frage, app)
            XCTAssertTrue(finde(antwort, app).exists)
            XCTAssertFalse(element("bildfund-name-deutsch", app).exists)
            XCTAssertFalse(element("bildfund-quelle", app).exists)
            XCTAssertFalse(element("bildfund-vorschlag", app).exists)
            XCTAssertFalse(finde("lernsuche-suchen", app).isEnabled)
        }
        bildfrage("Schmeterling", app)
        XCTAssertTrue(finde("bildfund-vorschlag", app).exists)
        bildfrage("Hilfe bitte", app)
        XCTAssertTrue(finde("lernsuche-hilfe", app).label.contains("vertraust"))
        XCTAssertFalse(element("bildfund-vorschlag", app).exists)
        XCTAssertFalse(element("bildfund-name-deutsch", app).exists)
    }

    @MainActor func testWissensbeispielMitTippUndKorrekturFuehrtZurEigenenProbe() {
        let app = start()
        bildsuche(app)
        bildfrage("Mond", app)
        let quelle = finde("wissen-quelle", app).label
        XCTAssertTrue(quelle.contains("NASA"))
        tippe("wissen-fall-start", app)
        XCTAssertTrue(finde("wissen-fall", app).label.contains("Mondsichel"))
        let herkunft = finde("wissen-fall-quelle", app)
        XCTAssertTrue(herkunft.wait(for: \.label, toEqual: quelle, timeout: 8))
        XCTAssertEqual(herkunft.label, quelle)
        XCTAssertFalse(finde("wissen-fall-pruefen", app).isEnabled)
        XCTAssertFalse(element("wissen-fall-antwort", app).exists)
        tippe("wissen-fall-herkunft", app)
        warteAufText("wissen-fall-beleg", "NASA", app)
        tippe("wissen-fall-herkunft", app)
        XCTAssertTrue(finde("wissen-fall-gelesen", app).exists)
        XCTAssertFalse(element("wissen-fall-antwort", app).exists)
        tippe("wissen-fall-hilfe", app)
        XCTAssertTrue(element("wissen-fall-hilfe", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("wissen-fall-tipp", app).label.contains("helle Hälfte"))
        XCTAssertEqual(finde("wissen-fall-quelle", app).label, quelle)
        XCTAssertFalse(element("wissen-fall-grund", app).exists)
        let tasten = ["wissen-fall-wahl-0", "wissen-fall-wahl-1"]
        let namen = tasten.map { finde($0, app).label }
        guard let i = namen.firstIndex(of: "Die Sonne beleuchtet nur einen Streifen.") else {
            return XCTFail("Die zweite Erklärung fehlt.")
        }
        tippe(tasten[i], app)
        tippe("wissen-fall-pruefen", app)
        XCTAssertTrue(finde("wissen-fall-grund", app).label.contains("von uns weg"))
        XCTAssertFalse(finde("wissen-fall-pruefen", app).isEnabled)
        XCTAssertFalse(element("wissen-fall-antwort", app).exists)
        tippe(tasten[1 - i], app)
        tippe("wissen-fall-pruefen", app)
        XCTAssertEqual(finde("wissen-fall-antwort", app).label, "Wir sehen wenig von der hellen Mondhälfte.")
        XCTAssertTrue(finde("wissen-fall-stand", app).label.contains("verbessert"))
        XCTAssertTrue(finde("wissen-fall-gegenfrage", app).label.contains("«Die Sonne beleuchtet nur einen Streifen.»"))
        XCTAssertEqual(finde("wissen-fall-quelle", app).label, quelle)
        tippe("wissen-fall-anwenden", app)
        XCTAssertTrue(finde("wissen-text-zeigen", app).label.contains("Kreise"))
        XCTAssertEqual(finde("wissen-quelle", app).label, quelle)
        XCTAssertFalse(element("wissen-probe", app).exists)
        tippe("wissen-fall-start", app)
        XCTAssertFalse(finde("wissen-fall-pruefen", app).isEnabled)
        XCTAssertFalse(element("wissen-fall-tipp", app).exists)
        XCTAssertEqual(finde("wissen-fall-quelle", app).label, quelle)
        tippe("wissen-fall-loesung", app)
        XCTAssertEqual(finde("wissen-fall-stand", app).label, "Zum Vergleichen aufgedeckt")
        XCTAssertTrue(finde("wissen-fall-gegenfrage", app).label.contains("Erkläre es mit eigenen Worten."))
        XCTAssertFalse(element("wissen-fall-pruefen", app).exists)
        tippe("wissen-fall-zu", app)
        XCTAssertTrue(element("wissen-fall", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testWortErstNachDemVergleichenAufdecken() {
        let app = start()
        bildsuche(app, klasse: 6)
        bildfrage("Wie heisst eine Bitte auf Französisch?", app)
        XCTAssertEqual(finde("lernsuche-original", app).label, "une demande")
        let ton = element("lernsuche-original-ton", app)
        if ton.waitForExistence(timeout: 3) {
            XCTAssertTrue(ton.label.contains("Original auf Französisch"))
            XCTAssertTrue(finde("lernsuche-original-ton-stopp", app).label.contains("Französisch"))
        } else {
            XCTAssertTrue(finde("lernsuche-original-ton-fehlt", app).label.contains("Französisch"))
        }
        bildfrage("Wie heisst warum auf Englisch?", app)
        XCTAssertEqual(finde("lernsuche-original", app).label, "why")
        tippe("wissen-sicht-anders", app)
        XCTAssertEqual(finde("wissen-thema", app).label, "Englisch · warum")
        XCTAssertFalse(finde("wissen-text-anders", app).label.lowercased().contains("why"))
        XCTAssertFalse(element("wissen-probe", app).exists)
        aufklappen("wissen-vergleichen", app)
        XCTAssertEqual(finde("wissen-probe", app).label, "why")
        tippe("wissen-sicht-zeigen", app)
        XCTAssertEqual(finde("wissen-thema", app).label, "Englisch · warum")
        XCTAssertFalse(element("wissen-probe", app).exists)
        tippe("wissen-sicht-anders", app)
        XCTAssertEqual(finde("wissen-vergleichen", app).value as? String, "Geschlossen")
    }

    @MainActor func testVergleichMitZweiBelegenUndVerdeckterLoesung() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Vergleiche Radius mit Durchmesser", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("paar-titel", app).label.hasPrefix("Der Radius"))
        XCTAssertTrue(finde("paar-frage", app).label.contains("50 cm"))
        XCTAssertFalse(element("paar-antwort", app).exists)
        tippe("paar-tipps", app)
        XCTAssertFalse(finde("paar-tipp-eins", app).label.isEmpty)
        XCTAssertFalse(finde("paar-tipp-zwei", app).label.isEmpty)
        tippe("paar-tipps", app)
        tippe("paar-auflösen", app)
        XCTAssertTrue(finde("paar-antwort", app).label.contains("100 cm"))
        XCTAssertTrue(finde("paar-quelle-eins", app).label.contains("Radius"))
        tippe("paar-herkunft-eins", app)
        let a = finde("paar-beleg-eins", app).label
        XCTAssertTrue(finde("paar-quelle-zwei", app).label.contains("Durchmesser"))
        tippe("paar-herkunft-zwei", app)
        XCTAssertNotEqual(a, finde("paar-beleg-zwei", app).label)
        for _ in 0..<12 {
            if element("paar-tauschen", app).isHittable { break }
            if !wischen(app, "paar-tauschen", weiter: false) { break }
        }
        tippe("paar-tauschen", app)
        XCTAssertTrue(finde("paar-titel", app).label.hasPrefix("Der Durchmesser"))
        XCTAssertFalse(element("paar-antwort", app).exists)
        XCTAssertTrue(finde("paar-quelle-eins", app).label.contains("Durchmesser"))
        XCTAssertFalse(element("paar-beleg-eins", app).exists)
    }

    @MainActor func testZuerstKreisAuswaehlenDannVonKarteWeiterVergleichen() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Vergleiche Kreis mit Radius", app)
        tippe("lernsuche-suchen", app)
        _ = finde("paar-auswahl", app)
        XCTAssertFalse(element("paar-frage", app).exists)
        tippe("paar-erst-rund-durchmesser", app)
        XCTAssertTrue(finde("paar-titel", app).label.hasPrefix("Der Durchmesser"))
        tippe("paar-weiter-eins", app)
        XCTAssertEqual(finde("wissen-thema", app).label, "Der Durchmesser")
        tippe("wissen-paar-rund-kreis", app)
        XCTAssertTrue(finde("paar-titel", app).label.contains("Kreislinie"))
        XCTAssertFalse(element("paar-antwort", app).exists)
        eingeben("lernsuche-frage", "Mein Vorname ist Test", app)
        tippe("lernsuche-suchen", app)
        _ = finde("lernsuche-privat", app)
        XCTAssertFalse(element("paar-titel", app).exists)
    }

    @MainActor func testFragefadenZeigtBelegUndWechseltDieDarstellung() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Mond", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("wissen-text-kurz", app).label.contains("Mond"))
        let quelle = finde("wissen-quelle", app).label
        XCTAssertTrue(quelle.contains("NASA"))
        eingeben("lernsuche-frage", "Warum?", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("wissen-text-warum", app).label.contains("Sonnenlicht"))
        XCTAssertEqual(finde("wissen-quelle", app).label, quelle)
        tippe("wissen-sicht-zeigen", app)
        XCTAssertTrue(finde("wissen-text-zeigen", app).label.contains("Kreise"))
        XCTAssertFalse(element("wissen-probe", app).exists)
        aufklappen("wissen-vergleichen", app)
        XCTAssertTrue(finde("wissen-probe", app).label.contains("Halbmond"))
        XCTAssertEqual(finde("wissen-vergleichen", app).value as? String, "Geöffnet")
        zuklappen("wissen-vergleichen", app)
        XCTAssertTrue(element("wissen-probe", app).waitForNonExistence(timeout: 5))
        aufklappen("wissen-vergleichen", app)
        XCTAssertTrue(finde("wissen-probe", app).label.contains("Halbmond"))
        tippe("wissen-sicht-anders", app)
        tippe("wissen-sicht-zeigen", app)
        XCTAssertEqual(finde("wissen-vergleichen", app).value as? String, "Geschlossen")
        XCTAssertFalse(element("wissen-probe", app).exists)
        XCTAssertEqual(finde("wissen-quelle", app).label, quelle)
        tippe("wissen-verlassen", app)
        XCTAssertTrue(element("wissen-thema", app).waitForNonExistence(timeout: 5))
    }

    @MainActor func testFragehilfeKorrigiertAnnahmeUndVerwirftPrivatenAnschluss() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Sind Biel und Bienne zwei verschiedene Städte?", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("wissen-text-irrtum", app).label.contains("Nein."))
        tippe("wissen-sicht-anders", app)
        XCTAssertTrue(finde("wissen-text-anders", app).label.contains("denselben Ort"))
        eingeben("lernsuche-frage", "Mein Vorname ist Test", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("lernsuche-privat", app).exists)
        XCTAssertFalse(element("wissen-quelle", app).exists)
        eingeben("lernsuche-frage", "Warum?", app)
        tippe("lernsuche-suchen", app)
        XCTAssertFalse(element("wissen-thema", app).exists)
        XCTAssertFalse(element("wissen-verlassen", app).exists)
    }

    @MainActor func testSkizzeStrichRueckgaengigUndTextBisZumLeeren() {
        let app = start()
        tippe("lernreise-labor", app)
        tippe("labor-MI.2.3.a", app)
        aufklappen("lernen-entwurf-oeffnen", app)
        eingeben("lernen-entwurf", "Mein Plan", app)
        tippe("lernen-entwurf-fertig", app)
        warteAufText("lernen-striche", "Leeres Blatt", app)
        XCTAssertFalse(finde("lernen-strich-zurueck", app).isEnabled)
        let blatt = finde("lernen-skizze", app)
        XCTAssertTrue(freilegen(blatt, "lernen-skizze", app))
        let a = blatt.coordinate(withNormalizedOffset: CGVector(dx: 0.32, dy: 0.35))
        let b = blatt.coordinate(withNormalizedOffset: CGVector(dx: 0.68, dy: 0.65))
        a.press(forDuration: 0.15, thenDragTo: b)
        warteAufText("lernen-striche", "1 Strich", app)
        tippe("lernen-strich-zurueck", app)
        warteAufText("lernen-striche", "Leeres Blatt", app)
        XCTAssertEqual(finde("lernen-entwurf", app).value as? String, "Mein Plan")
        zuklappen("lernen-entwurf-oeffnen", app)
        XCTAssertTrue(element("lernen-skizze", app).waitForNonExistence(timeout: 8))
        aufklappen("lernen-entwurf-oeffnen", app)
        tippe("lernen-strich-vor", app)
        warteAufText("lernen-striche", "1 Strich", app)
        XCTAssertFalse(finde("lernen-strich-vor", app).isEnabled)
        tippe("lernen-leeren", app)
        let behalten = app.alerts.buttons["Behalten"]
        XCTAssertTrue(behalten.waitForExistence(timeout: 8))
        behalten.tap()
        XCTAssertEqual(finde("lernen-entwurf", app).value as? String, "Mein Plan")
        warteAufText("lernen-striche", "1 Strich", app)
        tippe("lernen-leeren", app)
        let löschen = app.alerts.buttons["Entwurf löschen"]
        XCTAssertTrue(löschen.waitForExistence(timeout: 8))
        löschen.tap()
        warteAufText("lernen-striche", "Leeres Blatt", app)
        XCTAssertNotEqual(finde("lernen-entwurf", app).value as? String, "Mein Plan")
        XCTAssertFalse(finde("lernen-strich-vor", app).isEnabled)
        XCTAssertFalse(finde("lernen-strich-zurueck", app).isEnabled)
        XCTAssertFalse(finde("lernen-leeren", app).isEnabled)
    }

    @MainActor func testSkizzeNurMitTastaturOhneUebertragBeimAufgabenwechsel() {
        let app = start()
        tippe("lernreise-labor", app)
        tippe("labor-MI.2.3.a", app)
        aufklappen("lernen-entwurf-oeffnen", app)
        eingeben("lernen-entwurf", "Drei Schritte", app)
        tippe("lernen-entwurf-fertig", app)
        XCTAssertEqual(finde("lernen-entwurf", app).value as? String, "Drei Schritte")
        warteAufText("lernen-striche", "Leeres Blatt", app)
        tippe("schreibheft-oeffnen", app)
        XCTAssertEqual(finde("schreibheft-text-1", app).value as? String, "Drei Schritte")
        XCTAssertFalse(element("schreibheft-laden", app).exists)
        tippe("schreibheft-schliessen", app)
        let verwerfen = app.alerts.buttons["Verwerfen"]
        XCTAssertTrue(verwerfen.waitForExistence(timeout: 8))
        verwerfen.tap()
        XCTAssertTrue(element("schreibheft-text-1", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("lernen-entwurf", app).value as? String, "Drei Schritte")
        tippe("labor-schliessen", app)
        tippe("lernreise-ziele", app)
        tippe("ziel-liste-ma-1-doppelt", app)
        tippe("ziel-teil-üben", app)
        aufklappen("lernen-entwurf-oeffnen", app)
        XCTAssertNotEqual(finde("lernen-entwurf", app).value as? String, "Drei Schritte")
        XCTAssertFalse(element("schreibheft-oeffnen", app).exists)
        XCTAssertFalse(finde("lernen-leeren", app).isEnabled)
        XCTAssertFalse(finde("lernen-strich-vor", app).isEnabled)
        XCTAssertFalse(finde("lernen-strich-zurueck", app).isEnabled)
    }

    @MainActor func testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft", "--uitest-ohne-erkennung"]
        app.launch()
        let elemente = app.descendants(matching: .any)
        tippe("station-schreiben", app)
        let feld = finde("blatt-feld", app)
        let oben = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        let unten = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        XCTAssertTrue(finde("blatt-leeren", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertFalse(finde("blatt-lesen", app).isEnabled)
        tippe("blatt-ziffer-7", app)
        tippe("blatt-bestaetigen", app)
        XCTAssertTrue(finde("blatt-bestaetigt", app).label.contains("7"))
        app.navigationBars.buttons.firstMatch.tap()

        tippe("station-lernreise", app)
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-zeichnen", app)
        let skizze = elemente.matching(NSPredicate(format: "label == %@", "Platz für deine eigene Skizze")).firstMatch
        XCTAssertTrue(skizze.waitForExistence(timeout: 8))
        XCTAssertEqual(skizze.identifier, "haus-skizze")
        XCTAssertTrue(freilegen(skizze, "haus-skizze", app))
        let links = skizze.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.4))
        let rechts = skizze.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.6))
        links.press(forDuration: 0.15, thenDragTo: rechts)
        XCTAssertTrue(finde("haus-skizze-entfernen", app).isEnabled)
        tippe("haus-zeichnen", app)
        XCTAssertTrue(skizze.waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("haus-zeichnen", app).value as? String, "Skizze vorhanden")
        tippe("haus-zeichnen", app)
        XCTAssertTrue(skizze.waitForExistence(timeout: 8))
        tippe("haus-skizze-entfernen", app)
        let leeren = app.alerts.buttons["Skizze leeren"]
        XCTAssertTrue(leeren.waitForExistence(timeout: 8))
        leeren.tap()
        XCTAssertTrue(element("haus-skizze-entfernen", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("haus-zeichnen", app).value as? String, "Noch leer")
        tippe("haus-schliessen", app)

        for (bereich, aufgabe, schliessen) in [
            ("lernreise-stationen", "station-vorschlag", "station-schliessen"),
            ("lernreise-labor", "labor-MI.2.3.a", "labor-schliessen"),
            ("lernreise-ziele", "ziel-liste-ma-1-doppelt", "ziel-schliessen")
        ] {
            tippe(bereich, app)
            tippe(aufgabe, app)
            if bereich == "lernreise-ziele" { tippe("ziel-teil-üben", app) }
            let öffnen = elemente.matching(NSPredicate(format: "label == %@", "Schreiben oder zeichnen")).firstMatch
            XCTAssertTrue(öffnen.waitForExistence(timeout: 8), bereich)
            XCTAssertTrue(freilegen(öffnen, "Schreiben oder zeichnen", app, nachLabel: true, schritte: 4), bereich)
            XCTAssertTrue(öffnen.wait(for: \.isEnabled, toEqual: true, timeout: 5), bereich)
            öffnen.tap()
            XCTAssertTrue(finde("lernen-entwurf", app).isEnabled, bereich)
            let blatt = elemente.matching(NSPredicate(format: "label == %@", "Platz zum Zeichnen")).firstMatch
            XCTAssertTrue(blatt.waitForExistence(timeout: 8), bereich)
            tippe(schliessen, app)
        }
    }

    @MainActor func testStationsstelleNachCodeMitQuellennachweisUndLeeren() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "MA.1.A.1.b", app)
        tippe("lernsuche-suchen", app)
        let kopf = "lernsuche-text-MA.1.A.1.b"
        let stelle = "lernsuche-stelle-MA.1.A.1.b"
        let quelle = "lernsuche-quelle-MA.1.A.1.b"
        XCTAssertEqual(finde(kopf, app).value as? String, "Geschlossen")
        XCTAssertFalse(element(stelle, app).exists)
        aufklappen(kopf, app)
        XCTAssertTrue(finde(stelle, app).label.contains("Enten"))
        XCTAssertTrue(finde(quelle, app).label.contains("Mathematik"))
        XCTAssertEqual(finde(kopf, app).value as? String, "Geöffnet")
        zuklappen(kopf, app)
        XCTAssertTrue(element(stelle, app).waitForNonExistence(timeout: 5))
        XCTAssertTrue(element(quelle, app).waitForNonExistence(timeout: 5))
        XCTAssertEqual(finde(kopf, app).value as? String, "Geschlossen")
        aufklappen(kopf, app)
        XCTAssertTrue(finde(stelle, app).label.contains("Enten"))
        XCTAssertTrue(finde(quelle, app).label.contains("Mathematik"))
        XCTAssertFalse(element("station-ergebnis", app).exists)
        tippe("lernsuche-neu", app)
        XCTAssertTrue(element("lernsuche-stelle-MA.1.A.1.b", app).waitForNonExistence(timeout: 5))
        XCTAssertTrue(element(quelle, app).waitForNonExistence(timeout: 5))
        XCTAssertTrue(element(kopf, app).waitForNonExistence(timeout: 5))
        eingeben("lernsuche-frage", "MA.1.A.1.b", app)
        tippe("lernsuche-suchen", app)
        XCTAssertEqual(finde(kopf, app).value as? String, "Geschlossen")
        XCTAssertFalse(element(stelle, app).exists)
        XCTAssertFalse(element(quelle, app).exists)
    }

    @MainActor private func zweiteAufgabeAmTeich(_ app: XCUIApplication) {
        tippe("lernreise-stationen", app)
        tippe("station-vorschlag", app)
        tippe("station-weiter", app)
        tippe("station-optionen", app)
        tippe("station-wahl-1", app)
        tippe("station-bestaetigen", app)
        tippe("station-eigen-start", app)
        XCTAssertTrue(finde("eigen-auftrag", app).label.contains("Vögel"))
        XCTAssertFalse(element("station-ergebnis", app).exists)
        XCTAssertFalse(element("station-kontrolle", app).exists)
        XCTAssertFalse(element("eigen-kontrolle", app).exists)
        XCTAssertFalse(element("eigen-vergleichen", app).exists)
        XCTAssertFalse(finde("eigen-wahl-entwurf", app).isEnabled)
    }

    @MainActor func testEigenwegVorDemVergleichUeberNeustartFortsetzen() {
        let app = start()
        zweiteAufgabeAmTeich(app)
        tippe("eigen-vorlage", app)
        XCTAssertTrue(finde("eigen-ausgang", app).exists)
        tippe("eigen-tipp", app)
        XCTAssertTrue(finde("eigen-hilfe-1", app).label.contains("Vögel"))
        tippe("eigen-wahl-papier", app)
        XCTAssertTrue(finde("eigen-form", app).label.contains("Papier"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertTrue(finde("eigen-form", app).label.contains("Papier"))
        XCTAssertTrue(finde("eigen-hilfe-1", app).exists)
        XCTAssertFalse(element("eigen-kontrolle", app).exists)
        XCTAssertFalse(element("station-grund", app).exists)
        tippe("eigen-vergleichen", app)
        XCTAssertTrue(finde("eigen-kontrolle", app).label.contains("vier Finger"))
        tippe("eigen-angabe-unsicher", app)
        XCTAssertTrue(finde("station-zweitwahl", app).label.contains("unsicher"))
        XCTAssertTrue(finde("station-zweittermin", app).exists)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Wahl passt"))
    }

    @MainActor func testEigenwegOhneVersuchBleibtOhneUrteil() {
        let app = start()
        zweiteAufgabeAmTeich(app)
        tippe("eigen-wahl-offen", app)
        tippe("eigen-vergleichen", app)
        XCTAssertTrue(finde("eigen-kontrolle", app).label.contains("vier Finger"))
        XCTAssertFalse(element("eigen-angabe-passt", app).exists)
        tippe("eigen-fertig", app)
        XCTAssertTrue(finde("station-eigen-fertig", app).label.contains("ohne eigene Einschätzung"))
        XCTAssertFalse(element("station-zweit-passt", app).exists)
        XCTAssertTrue(finde("station-weg-grund", app).label.contains("ohne eigenen Versuch"))
    }

    @MainActor func testZweiteAufgabeMitUebungswunschUndNeustart() {
        let app = start()
        tippe("lernreise-stationen", app)
        tippe("station-vorschlag", app)
        tippe("station-weiter", app)
        tippe("station-optionen", app)
        tippe("station-wahl-1", app)
        tippe("station-bestaetigen", app)
        XCTAssertFalse(element("station-zweit-unsicher", app).exists)
        tippe("station-vergleich", app)
        tippe("station-zweit-unsicher", app)
        XCTAssertTrue(finde("station-zweitwahl", app).label.contains("unsicher"))
        XCTAssertTrue(finde("station-weg-grund", app).label.contains("Beispiel"))
        let vorher = finde("station-termin", app).label
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-stationen", app)
        eingeben("station-suche", "MA.1.A.1.b", app)
        XCTAssertEqual(finde("station-suche", app).value as? String, "MA.1.A.1.b")
        XCTAssertTrue(finde("station-rueckblick-MA.1.A.1.b", app).label.contains("Am Teich"))
        tippe("station-rueckblick-MA.1.A.1.b", app)
        XCTAssertEqual(finde("station-termin", app).label, vorher)
        XCTAssertTrue(finde("station-zweitwahl", app).label.contains("unsicher"))
        XCTAssertFalse(element("station-zweit-passt", app).exists)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Wahl passt"))

        // Der Abstecher führt zur passenden ersten Frage. Ohne Aktion
        // bleibt das Blatt unverändert, auch für den folgenden Neustart.
        let einstieg = finde("station-denkangebot", app)
        XCTAssertTrue(einstieg.label.contains("Beide Seiten gleich"))
        tippe("station-denkangebot", app)
        let frage = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", "8 plus 4")).firstMatch
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["Themen"].exists)
        let zurück = app.buttons["Zur Station"].firstMatch
        guard zurück.waitForExistence(timeout: 8) else {
            XCTFail("Rückkehr zum Stationsblatt fehlt.")
            return
        }
        zurück.tap()
        XCTAssertEqual(finde("station-termin", app).label, vorher)
        XCTAssertTrue(finde("station-zweitwahl", app).label.contains("unsicher"))

        tippe("station-erneut", app)
        XCTAssertTrue(finde("station-wechsel-frage", app).exists)
        XCTAssertTrue(finde("station-wechsel-spaeter", app).exists)
        XCTAssertFalse(element("station-wechsel-zweite", app).exists)
        tippe("station-wechsel-zurueck", app)
        XCTAssertEqual(finde("station-termin", app).label, vorher)
        XCTAssertTrue(finde("station-zweitwahl", app).label.contains("unsicher"))
        tippe("station-erneut", app)
        tippe("station-wechsel-erste", app)
        XCTAssertTrue(finde("station-weiter", app).exists)
        XCTAssertFalse(element("station-kontrolle", app).exists)

        // Neue Gegenprobe im selben Heft. Die Bedienung kennt keine Lösung.
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        let antworten = Denkbedienung.spielen(app, gebiet: "Beide Seiten gleich", schritte: [
            .init(wahl: "12", hilfe: false, sicher: true),
            .init(wahl: "7", hilfe: true, sicher: false),
            .init(wahl: nil, hilfe: false, sicher: false)
        ])
        XCTAssertEqual(antworten.count, 3)
        guard antworten.count == 3 else { return }
        XCTAssertTrue(antworten[0].hasPrefix("Das passt hier noch nicht."))
        XCTAssertTrue(antworten[1].hasPrefix("Das passt. Du hast den Tipp geöffnet. Du hast «unsicher» gewählt."))
        XCTAssertTrue(antworten[2].hasPrefix("Du lässt die Wahl offen. Du hast «unsicher» gewählt."))
    }

    @MainActor func testMedienstationDerZweitenKlasseMitEigenemBeleg() {
        let app = start()
        tippe("lernreise-klasse", app)
        let klasse = app.buttons["2. Klasse"]
        XCTAssertTrue(klasse.waitForExistence(timeout: 8))
        klasse.tap()
        XCTAssertTrue(finde("lernreise-klasse", app).wait(for: \.label, toEqual: "2. Klasse", timeout: 8))
        tippe("lernreise-informatik", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("nmg-start", app).label.contains("Flitzball"))
        XCTAssertFalse(element("nmg-befund", app).exists)
        tippe("nmg-kopf", app)
        XCTAssertTrue(finde("nmg-befund", app).label.contains("Kiosk"))
        tippe("nmg-vergleich-offen", app)
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Grau", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-grund", app).label.contains("graue Zettel"))
    }

    @MainActor func testWerkmappeZweiIdeenUndGetrennteEinschaetzung() {
        let app = start()
        tippe("lernreise-gestalten", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-auftrag", app).label.contains("Pause"))
        XCTAssertFalse(element("station-weiter", app).exists)
        tippe("werk-idee-0", app)
        tippe("werk-blick-Noch nicht", app)
        tippe("werk-aendern", app)
        tippe("werk-neu-1", app)
        tippe("werk-grund-Ich will die Wirkung vergleichen.", app)
        tippe("werk-uebernehmen", app)
        XCTAssertTrue(finde("werk-plan-1", app).label.contains("Wirkung"))
        tippe("werk-blick-Ja", app)
        tippe("werk-abschliessen", app)
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Das Schloss steht am Ufer des Sees.", app)
        tippe("station-pruefen", app)
        let text = finde("werk-bericht", app).label
        XCTAssertTrue(text.contains("Überarbeitungen · 1") && text.contains("Noch nicht"))
        XCTAssertTrue(text.contains("Erste Einschätzung · Ja"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-gestalten", app)
        tippe("werk-archiv-BG.1.A.1.a-1", app)
        XCTAssertEqual(finde("werk-bericht", app).label, text)
        XCTAssertFalse(element("werk-aendern", app).exists)
    }

    @MainActor func testKontrastUrteilErstZumGeaendertenBild() {
        let app = start()
        tippe("lernreise-gestalten", app)
        tippe("station-vorschlag", app)
        aufklappen("werk-kontrast", app)
        tippe("hell-feld-A1", app)
        XCTAssertTrue(finde("hell-feld-A1", app).wait(for: \.label, toEqual: "Mein Bild · A1 · Hellgelb", timeout: 8))
        let ruhig = "hell-wirkung-Für mich wirkt es ruhig."
        tippe(ruhig, app)
        XCTAssertTrue(finde(ruhig, app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        tippe("hell-farbe-N", app)
        warteAufText("hell-auswahl", "Dunkelblau", app)
        XCTAssertTrue(finde("hell-farbe-N", app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        tippe("hell-feld-B1", app)
        XCTAssertTrue(finde("hell-feld-B1", app).wait(for: \.label, toEqual: "Mein Bild · B1 · Dunkelblau", timeout: 8))
        XCTAssertTrue(finde(ruhig, app).wait(for: \.isSelected, toEqual: false, timeout: 8))
        XCTAssertFalse(finde("hell-pruefen", app).isEnabled)
        tippe("hell-wirkung-Für mich wirkt es lebhaft.", app)
        XCTAssertTrue(finde("hell-wirkung-Für mich wirkt es lebhaft.", app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        tippe("hell-pruefen", app)
        let anfang = finde("hell-anfang", app).label
        XCTAssertTrue(anfang.contains("A1 und B1") && anfang.contains("lebhaft"))
        tippe("hell-grund-Ich möchte eine neue Form ausprobieren.", app)
        tippe("hell-aendern", app)
        tippe("hell-vorlage", app)
        XCTAssertTrue(finde("hell-vorlage", app).wait(for: \.isEnabled, toEqual: false, timeout: 8))
        XCTAssertTrue(finde("hell-feld-A1", app).wait(for: \.label, toEqual: "Mein Bild · A1 · Dunkelblau", timeout: 8))
        tippe("hell-wirkung-Ich lasse die Wirkung offen.", app)
        XCTAssertTrue(finde("hell-wirkung-Ich lasse die Wirkung offen.", app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        tippe("hell-pruefen", app)
        XCTAssertTrue(finde("hell-ende", app).label.contains("Vorlage geöffnet"))
        XCTAssertEqual(finde("hell-anfang", app).label, anfang)
    }

    @MainActor func testPapierbrueckePlanUndBeobachtungBleibenGetrennt() {
        let app = start()
        tippe("lernreise-technik", app)
        tippe("station-vorschlag", app)
        aufklappen("werk-bruecke", app)
        XCTAssertTrue(finde("falt-form-Ein Dach", app).isSelected)
        tippe("falt-sichern-A", app)
        tippe("falt-blick-Nur geplant", app)
        tippe("falt-form-Ein Dach", app)
        XCTAssertTrue(finde("falt-einwand", app).label.contains("neue Faltung"))
        tippe("falt-form-Eine Rinne", app)
        XCTAssertTrue(finde("falt-form-Eine Rinne", app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        tippe("falt-sichern-B", app)
        XCTAssertTrue(finde("falt-vergleich", app).label.contains("zu B"))
        tippe("falt-blick-Bleibt oben", app)
        XCTAssertTrue(finde("falt-sichern-C", app).exists)
        XCTAssertTrue(finde("falt-vergleich", app).label.contains("bleibt der Vergleich offen"))
        tippe("falt-form-Zickzack", app)
        tippe("falt-grund-Ich will die Wirkung der Faltkanten sehen.", app)
        tippe("falt-sichern-C", app)
        tippe("falt-blick-Nicht sicher", app)
        XCTAssertTrue(element("falt-blick-Nicht sicher", app).waitForNonExistence(timeout: 8))
        warteAufText("falt-vergleich", "A und C", app)
        XCTAssertTrue(finde("falt-zurueck", app).wait(for: \.isEnabled, toEqual: true, timeout: 8))
        let text = finde("falt-vergleich", app).label
        XCTAssertTrue(text.contains("A und C") && !text.contains("stärker durchgebogen"))
    }

    @MainActor func testKlangrasterOhneTonMitNeustartUndEigenerVariante() {
        let app = start()
        tippe("lernreise-musik", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-auftrag", app).label.contains("lu"))
        XCTAssertFalse(element("klang-wahl-B", app).exists)
        XCTAssertFalse(element("station-weiter", app).exists)
        tippe("klang-zeichen", app)
        XCTAssertTrue(finde("klang-bild-Vorlage", app).label.contains("3 Pause"))
        tippe("klang-wahl-B", app)
        XCTAssertTrue(finde("klang-wahl", app).label.contains("Das passt"))
        sichtbarerAnfang("klang-wahl", app)
        for t in ["C", "E", "-"] { tippe("klang-ton-" + t, app) }
        XCTAssertTrue(finde("klang-feld-2", app).wait(for: \.label, toEqual: "Schlag 3, Pause", timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-musik", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("klang-platz", app).label.contains("4"))
        for t in ["D", "C", "E", "-", "-"] { tippe("klang-ton-" + t, app) }
        XCTAssertTrue(finde("klang-feld-7", app).wait(for: \.label, toEqual: "Schlag 8, Pause", timeout: 8))
        tippe("klang-pruefen", app)
        XCTAssertTrue(element("klang-pruefen", app).waitForNonExistence(timeout: 8))
        let hinweis = element("klang-hinweis", app)
        XCTAssertTrue(hinweis.waitForExistence(timeout: 8))
        XCTAssertTrue(hinweis.label.contains("Töne passen"))
        sichtbarerAnfang("klang-hinweis", app)
        tippe("klang-verbessern", app)
        XCTAssertTrue(element("klang-eingabe", app).waitForExistence(timeout: 8))
        sichtbarerAnfang("klang-eingabe", app)
        tippe("klang-ton-G", app)
        XCTAssertTrue(finde("klang-feld-0", app).wait(for: \.label, toEqual: "Schlag 1, G", timeout: 8))
        tippe("klang-zurueck", app)
        XCTAssertTrue(hinweis.waitForExistence(timeout: 8))
        XCTAssertTrue(hinweis.label.contains("Töne passen"))
        sichtbarerAnfang("klang-hinweis", app)
        XCTAssertTrue(finde("klang-bild-Mein Raster", app).label.contains("1 C"))
        tippe("klang-erfinden", app)
        tippe("klang-ton-G", app)
        XCTAssertTrue(finde("klang-feld-0", app).wait(for: \.label, toEqual: "Schlag 1, G", timeout: 8))
        tippe("klang-behalten", app)
        XCTAssertTrue(element("klang-behalten", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("klang-variante", app).isEnabled)
        XCTAssertTrue(finde("klang-bild-Variante", app).label.contains("1 G"))
        XCTAssertTrue(finde("klang-veraenderung", app).label.contains("G klingt höher als C"))
        tippe("klang-detektiv", app)
        tippe("hoerprobe-1-schlag-4", app)
        XCTAssertTrue(finde("hoerprobe-1-antwort", app).label.contains("weiter vorne"))
        tippe("hoerprobe-1-schlag-1", app)
        XCTAssertTrue(finde("hoerprobe-1-antwort", app).label.contains("Genau"))
        tippe("hoerprobe-2-schlag-2", app)
        XCTAssertTrue(finde("hoerprobe-2-antwort", app).label.contains("Genau"))
        tippe("klang-detektiv", app)
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Ich beginne hoch und ende tief.", app)
        tippe("station-pruefen", app)
        let bericht = finde("klang-bericht", app).label
        XCTAssertTrue(bericht.contains("Mit Zeichen") && bericht.contains("0 von 3"))
        XCTAssertTrue(bericht.contains("Eigene Variante") && bericht.contains("nicht beobachtet"))
        XCTAssertTrue(finde("klang-bild-Variante", app).label.contains("1 G"))
        XCTAssertFalse(element("klang-erfinden", app).exists)
        XCTAssertTrue(finde("klang-veraenderung", app).label.contains("G klingt höher als C"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-musik", app)
        tippe("musik-archiv-MU.1.A.1.a-1", app)
        XCTAssertTrue(finde("klang-bild-Variante", app).label.contains("1 G"))
        XCTAssertTrue(finde("klang-variante", app).isEnabled)
        XCTAssertFalse(element("klang-behalten", app).exists)
    }

    @MainActor func testMusikOhneRasterBleibtAusfuehrungOffen() {
        let app = start()
        tippe("lernreise-musik", app)
        tippe("station-vorschlag", app)
        tippe("klang-auslassen", app)
        tippe("station-weiter", app)
        tippe("station-optionen", app)
        tippe("station-wahl-0", app)
        tippe("station-bestaetigen", app)
        let bericht = finde("klang-bericht", app).label
        XCTAssertTrue(bericht.contains("Keine Rhythmuswahl") && bericht.contains("Raster ausgelassen"))
        XCTAssertFalse(bericht.contains("Erstes Raster"))
    }

    @MainActor func testMusikWiedergabeOderZugaenglicheZeichen() {
        let app = start()
        tippe("lernreise-musik", app)
        tippe("station-vorschlag", app)
        tippe("station-zum-klang", app)
        sichtbarerAnfang("station-klang-anfang", app)
        tippe("klang-spielen-Vorlage", app)
        let meldung = finde("klang-status", app)
        let fertig = NSPredicate(format: "label CONTAINS 'gestartet' OR label CONTAINS 'konnte nicht starten'")
        let antwort = XCTNSPredicateExpectation(predicate: fertig, object: meldung)
        XCTAssertEqual(XCTWaiter.wait(for: [antwort], timeout: 10), .completed)
        XCTAssertTrue(element("klang-spielen-Vorlage", app).isHittable)
        XCTAssertTrue(element("klang-stopp", app).isHittable)
        let gestartet = meldung.label.contains("gestartet")
        tippe("klang-stopp", app)
        XCTAssertTrue(meldung.waitForNonExistence(timeout: 4))
        if gestartet {
            tippe("klang-spielen-Vorlage", app)
            let erneut = finde("klang-status", app)
            let läuft = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS 'gestartet'"), object: erneut)
            XCTAssertEqual(XCTWaiter.wait(for: [läuft], timeout: 10), .completed)
            XCTAssertTrue(erneut.waitForNonExistence(timeout: 12))
        }
        XCTAssertFalse(element("klang-wahl-A", app).exists)
        tippe("klang-zeichen", app)
        XCTAssertTrue(finde("klang-wahl-A", app).isEnabled)
    }

    @MainActor func testSportplanMitNeustartKorrekturUndGetrennterKontrollfrage() {
        let app = start()
        tippe("lernreise-sport", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-auftrag", app).label.contains("Fina"))
        XCTAssertFalse(element("station-weiter", app).exists)
        tippe("plan-karte-2", app)
        tippe("plan-karte-1", app)
        tippe("plan-karte-0", app)
        tippe("plan-pruefen", app)
        XCTAssertTrue(finde("plan-ergebnis", app).label.contains("Anfang passt"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-sport", app)
        tippe("station-vorschlag", app)
        tippe("plan-verbessern", app)
        XCTAssertFalse(finde("plan-karte-2", app).isEnabled)
        tippe("plan-karte-0", app)
        tippe("plan-karte-1", app)
        tippe("plan-pruefen", app)
        XCTAssertTrue(finde("plan-ergebnis", app).label.contains("drei Karten passen"))
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Er wartet noch", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Formulierung passt"))
        let bericht = finde("plan-bericht", app).label
        XCTAssertTrue(bericht.contains("Erster Plan") && bericht.contains("Letzter Plan"))
        XCTAssertTrue(bericht.contains("Keine Angabe zur Ausführung"))
    }

    @MainActor func testFreilaufenWechselSperrtDasErsteZielAuchInDerListe() {
        let app = start()
        tippe("lernreise-sport", app)
        tippe("sport-taktik", app)
        tippe("taktik-B1", app)
        warteAufText("taktik-spur", "B2 → B1", app)
        tippe("taktik-pruefen", app)
        XCTAssertTrue(finde("taktik-antwort", app).label.contains("Freier Pass"))
        tippe("taktik-wechsel", app)
        XCTAssertTrue(finde("taktik-alt", app).label.contains("B1"))
        if element("taktik-liste", app).exists { tippe("taktik-liste", app) }
        XCTAssertTrue(finde("taktik-listenanfang", app).exists)
        XCTAssertTrue(finde("taktik-B1", app).label.contains("Abwehr"))
        tippe("taktik-C2", app)
        warteAufText("taktik-spur", "B2 → C2", app)
        tippe("taktik-C1", app)
        warteAufText("taktik-spur", "B2 → C2 → C1", app)
        tippe("taktik-pruefen", app)
        XCTAssertTrue(finde("taktik-antwort", app).label.contains("Abwehr auf B1"))
        tippe("taktik-leeren", app)
        tippe("taktik-A2", app)
        warteAufText("taktik-spur", "B2 → A2", app)
        tippe("taktik-pruefen", app)
        XCTAssertTrue(finde("taktik-vergleich", app).exists)
    }

    @MainActor func testSportPlanungOhneAngabeOderBewegungsnachweis() {
        let app = start()
        tippe("lernreise-sport", app)
        tippe("station-vorschlag", app)
        tippe("plan-auslassen", app)
        tippe("station-weiter", app)
        tippe("station-optionen", app)
        tippe("station-wahl-0", app)
        tippe("station-bestaetigen", app)
        let bericht = finde("plan-bericht", app).label
        XCTAssertTrue(bericht.contains("Planvergleiche · 0"))
        XCTAssertTrue(bericht.contains("nicht beobachtet"))
        XCTAssertFalse(bericht.contains("Eigene Angabe"))
    }

    @MainActor func testZweiteAufgabeSchuetztUngesicherteForschernotiz() {
        let app = start()
        tippe("lernreise-nmg", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("nmg-start", app).label.contains("Mützen"))
        let probe = "Mein Name"
        eingeben("nmg-text-0", probe, app)
        XCTAssertTrue(element("nmg-korrigieren", app).waitForExistence(timeout: 8))
        let öffnen = element("nmg-aufdecken", app)
        XCTAssertTrue(öffnen.waitForExistence(timeout: 8))
        XCTAssertFalse(öffnen.isEnabled)
        XCTAssertFalse(element("nmg-befund", app).exists)
        let löschen = String(repeating: XCUIKeyboardKey.delete.rawValue, count: probe.count)
        element("nmg-text-0", app).typeText(löschen + "Ich sehe zwei Ohren")
        XCTAssertTrue(element("nmg-korrigieren", app).waitForNonExistence(timeout: 8))
        tippe("nmg-aufdecken", app)
        XCTAssertTrue(finde("nmg-befund", app).label.contains("Pim"))
        tippe("station-weiter", app)
        tippe("station-optionen", app)
        tippe("station-wahl-0", app)
        tippe("station-bestaetigen", app)
        tippe("station-eigen-start", app)
        let bleiben = app.alerts.buttons["Hier bleiben"]
        XCTAssertTrue(bleiben.waitForExistence(timeout: 8))
        bleiben.tap()
        XCTAssertFalse(element("eigen-auftrag", app).exists)
        tippe("nmg-speichern", app)
        XCTAssertTrue(element("nmg-speichern", app).waitForNonExistence(timeout: 12))
        tippe("station-eigen-start", app)
        XCTAssertTrue(finde("eigen-auftrag", app).exists)
        XCTAssertFalse(element("eigen-kontrolle", app).exists)
        tippe("station-liste", app)
        tippe("nmg-heft", app)
        aufklappen("nmg-archiv-NMG.1.1.a", app)
        XCTAssertEqual(finde("nmg-idee-NMG.1.1.a", app).label, "Ich sehe zwei Ohren")
        XCTAssertTrue(app.staticTexts["Ich sehe zwei Ohren"].waitForExistence(timeout: 8))
    }

    @MainActor func testVermutungVorBefundUndErklaerungImForscherheft() {
        let app = start()
        tippe("lernreise-nmg", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("nmg-start", app).label.contains("Mützen"))
        XCTAssertFalse(element("nmg-befund", app).exists)
        XCTAssertFalse(element("station-tipp", app).exists)
        eingeben("nmg-text-0", "An den Ohren", app)
        tippe("nmg-aufdecken", app)
        XCTAssertTrue(finde("nmg-befund", app).label.contains("Pim"))
        XCTAssertEqual(finde("nmg-erste-idee", app).label, "An den Ohren")
        XCTAssertFalse(element("nmg-text-0", app).exists)
        eingeben("nmg-text-1", "Braun und weiss", app)
        tippe("nmg-vergleich-passt", app)
        XCTAssertTrue(finde("nmg-entscheidung", app).label.contains("passt"))
        eingeben("nmg-text-2", "Die Farben sind verschieden", app)
        tippe("nmg-speichern", app)
        XCTAssertTrue(finde("nmg-status", app).label.contains("ist gesichert"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-nmg", app)
        tippe("station-vorschlag", app)
        XCTAssertEqual(finde("nmg-erste-idee", app).label, "An den Ohren")
        XCTAssertEqual(finde("nmg-text-1", app).value as? String, "Braun und weiss")
        XCTAssertEqual(finde("nmg-text-2", app).value as? String, "Die Farben sind verschieden")
        tippe("station-liste", app)
        tippe("nmg-heft", app)
        aufklappen("nmg-archiv-NMG.1.1.a", app)
        XCTAssertEqual(finde("nmg-idee-NMG.1.1.a", app).label, "An den Ohren")
        XCTAssertEqual(finde("nmg-beobachtung-NMG.1.1.a", app).label, "Braun und weiss")
        let erklärt = finde("nmg-erklaert-NMG.1.1.a", app)
        XCTAssertEqual(erklärt.elementType, .staticText)
        XCTAssertEqual(erklärt.label, "Die Farben sind verschieden")
        XCTAssertTrue(app.staticTexts["Die Farben sind verschieden"].exists)
        tippe("nmg-entfernen-NMG.1.1.a", app)
        let löschen = app.alerts.buttons["Löschen"]
        XCTAssertTrue(löschen.waitForExistence(timeout: 5))
        löschen.tap()
        XCTAssertTrue(finde("nmg-leer", app).exists)
    }

    @MainActor func testZweiPaketeZuerstVermutenDannVergleichen() {
        let app = start()
        tippe("lernreise-nmg", app)
        tippe("nmg-wasser", app)
        XCTAssertTrue(finde("wasser-frage", app).label.contains("schwerere"))
        tippe("wasser-A-unten", app)
        XCTAssertFalse(finde("wasser-los", app).isEnabled)
        tippe("wasser-B-unten", app)
        tippe("wasser-los", app)
        XCTAssertTrue(finde("wasser-lage-A", app).label.contains("Schwimmt"))
        XCTAssertTrue(finde("wasser-lage-B", app).label.contains("Sinkt"))
        XCTAssertFalse(element("wasser-schluss", app).exists)
        tippe("wasser-vergleich-ändern", app)
        XCTAssertTrue(finde("wasser-schluss", app).label.contains("schwerere Paket schwimmt"))
        tippe("wasser-weiter", app)
        XCTAssertTrue(finde("wasser-frage", app).label.contains("gleich schwer"))
        XCTAssertFalse(finde("wasser-los", app).isEnabled)
    }

    @MainActor func testSachwortMitHerkunftOhneAufgedeckteSpur() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-leaf.fill", app)
        let wort = "nmg-wort-NMG.1.1.a"
        XCTAssertEqual(finde(wort, app).label, "Merkmal")
        XCTAssertTrue(finde("nmg-erklaerung-NMG.1.1.a", app).label.contains("rotes Fell"))
        XCTAssertFalse(element("nmg-befund", app).exists)
        tippe("lernsuche-neu", app)
        XCTAssertTrue(element(wort, app).waitForNonExistence(timeout: 5))
    }

    @MainActor func testWortschatzImLokalenNachschlagenMitQuelleUndZuruecksetzen() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-character.book.closed", app)
        let id = "lernsuche-ausdruck-FS1E.1.A.1.a"
        XCTAssertEqual(finde(id, app).label, "touch")
        XCTAssertTrue(app.staticTexts["berühren"].exists)
        let code = "FS1E.1.A.1.a"
        tippe("lernsuche-satz-" + code, app)
        for art in ["wort", "sinn", "satz"] {
            let ton = art + "-ton-" + code
            if element(ton, app).waitForExistence(timeout: 3) {
                XCTAssertTrue(finde(ton + "-stopp", app).label.contains("stoppen"))
            } else {
                XCTAssertTrue(finde(ton + "-fehlt", app).label.contains("Kein Ton"))
            }
        }
        XCTAssertFalse(element("lernsuche-offen", app).exists)
        tippe("lernsuche-neu", app)
        XCTAssertTrue(element("wort-ton-" + code, app).waitForNonExistence(timeout: 5))
        XCTAssertTrue(element(id, app).waitForNonExistence(timeout: 5))
    }

    @MainActor func testZweiBilderZurEnglischenGeschichteMitBeschreibungen() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["6. Klasse"].waitForExistence(timeout: 8))
        app.buttons["6. Klasse"].tap()
        tippe("lernreise-englisch", app)
        eingeben("station-suche", "Papier", app)
        tippe("station-FS1E.2.A.2.b", app)
        XCTAssertTrue(finde("sprachbild-0", app).label.contains("Pfütze"))
        XCTAssertTrue(finde("sprachbild-1", app).label.contains("Tropfen"))
        XCTAssertTrue(finde("station-vorlage", app).label.contains("paper boat"))
    }

    @MainActor func testSprachwechselDerDrittenKlasseUndLesefassungNachNeustart() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-englisch", app)
        tippe("station-vorschlag", app)
        XCTAssertFalse(element("station-vorlage", app).exists)
        XCTAssertTrue(finde("station-ton-Hörtext", app).label.contains("Englisch"))
        tippe("station-mitlesen", app)
        XCTAssertTrue(finde("station-vorlage", app).label.contains("hands"))
        tippe("station-worthilfe", app)
        XCTAssertTrue(finde("station-wort", app).label.contains("berühren"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-englisch", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-vorlage", app).label.contains("hands"))
        XCTAssertTrue(finde("station-wort", app).label.contains("berühren"))
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Mit dem Finger auf die Ohren zeigen", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Formulierung passt"))
        let termin = finde("station-termin", app).label
        tippe("station-plus-wort-verstehen", app)
        warteAufText("wort-vorn", "touch", app)
        tippe("wort-aufdecken", app)
        tippe("wort-satzbau", app)
        warteAufText("satz-nummer", "Satz 1 von 2", app)
        tippe("satz-zeigen", app)
        warteAufText("satz-vorlage", "Can you touch your toes?", app)
        tippe("satz-liste", app)
        XCTAssertEqual(finde("station-termin", app).label, termin)
        tippe("station-plus-satz", app)
        warteAufText("satz-nummer", "Satz 2 von 2", app)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        tippe("satz-liste", app)
        XCTAssertEqual(finde("station-termin", app).label, termin)
        tippe("station-schliessen", app)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        tippe("lernreise-franzoesisch", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-ton-Hörtext", app).label.contains("Französisch"))
        XCTAssertFalse(element("station-vorlage", app).exists)
        XCTAssertFalse(element("station-wort", app).exists)
    }

    @MainActor func testSatzbauTeileZuruecklegenUndZweitenSatzNachNeustartSchreiben() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-englisch", app)
        tippe("sprache-satzbau", app)
        tippe("satz-FS1E.1.A.1.a", app)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        XCTAssertFalse(finde("satz-pruefen", app).isEnabled)
        tippe("satz-teil-1", app)
        XCTAssertFalse(finde("satz-teil-1", app).isEnabled)
        tippe("satz-zurueck", app)
        XCTAssertTrue(finde("satz-teil-1", app).isEnabled)
        for i in 0...2 { tippe("satz-teil-\(i)", app) }
        XCTAssertEqual(finde("satz-gelegt", app).label, "Can you touch your toes?")
        tippe("satz-pruefen", app)
        XCTAssertEqual(finde("satz-vorlage", app).label, "Can you touch your toes?")
        XCTAssertTrue(finde("satz-weiter", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-englisch", app)
        tippe("sprache-satzbau", app)
        tippe("satz-faellig", app)
        tippe("satz-FS1E.1.A.1.a", app)
        XCTAssertEqual(finde("satz-nummer", app).label, "Satz 2 von 2")
        XCTAssertFalse(element("satz-teil-0", app).exists)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        eingeben("satz-text", "Please touch the blue star.", app)
        tippe("satz-pruefen", app)
        XCTAssertTrue(finde("satz-befund", app).label.contains("stimmt"))
        XCTAssertTrue(finde("satz-frage", app).exists)
        XCTAssertTrue(finde("satz-wiederholen", app).label.contains("drei Tagen"))
    }

    @MainActor func testSatzbauBernMitHilfenNachschauenUndAbweichenderFormulierung() {
        let app = start()
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        tippe("lernreise-franzoesisch", app)
        tippe("sprache-satzbau", app)
        tippe("satz-FS1F.1.A.1.a", app)
        tippe("satz-hilfe", app)
        XCTAssertTrue(finde("satz-hilfe-1", app).exists)
        XCTAssertFalse(element("satz-hilfe-2", app).exists)
        tippe("satz-hilfe", app)
        XCTAssertTrue(finde("satz-hilfe-2", app).label.contains("Un balai"))
        XCTAssertFalse(element("satz-vorlage", app).exists)
        tippe("satz-zeigen", app)
        XCTAssertEqual(finde("satz-vorlage", app).label, "Un balai vole dans le ciel.")
        tippe("satz-weiter", app)
        XCTAssertFalse(element("satz-hilfe-1", app).exists)
        XCTAssertFalse(element("satz-vorlage", app).exists)
        eingeben("satz-text", "Lina fait un dessin avec un balai.", app)
        tippe("satz-pruefen", app)
        XCTAssertTrue(finde("satz-befund", app).label.contains("andere"))
        XCTAssertTrue(finde("satz-wiederholen", app).label.contains("morgen"))
        tippe("satz-fertig", app)
        eingeben("satz-suche", "FS1F.1.A.1.a", app)
        XCTAssertTrue(finde("satz-FS1F.1.A.1.a", app).label.contains("Noch einmal anschauen"))
    }

    @MainActor func testFruehereWortkarteInSechsterKlasseUndVerdeckteRueckseite() {
        let app = start()
        XCTAssertEqual(finde("lernreise-klasse", app).label, "1. Klasse")
        XCTAssertFalse(element("lernreise-englisch", app).exists)
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["6. Klasse"].waitForExistence(timeout: 8))
        app.buttons["6. Klasse"].tap()
        XCTAssertTrue(finde("lernreise-klasse", app).wait(for: \.label, toEqual: "6. Klasse", timeout: 8))
        let klasse = "Luzern · 6. Klasse"
        let sprachen = finde("lernreise-sprachen", app)
        XCTAssertEqual(sprachen.label, "Du kannst Englisch und Französisch entdecken.")
        XCTAssertEqual(sprachen.value as? String, klasse)
        XCTAssertFalse(element("lernreise-profilwechsel", app).exists)
        XCTAssertEqual(finde("lernreise-zu-faechern", app).value as? String, klasse)
        tippe("lernreise-zu-faechern", app)
        let bereich = finde("lernreise-fachbereich", app)
        XCTAssertEqual(bereich.value as? String, klasse)
        XCTAssertTrue(finde("lernreise-englisch", app).wait(for: \.isHittable, toEqual: true, timeout: 8))
        XCTAssertTrue(finde("lernreise-franzoesisch", app).exists)
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        tippe("wort-FS1E.1.A.1.a", app)
        XCTAssertEqual(finde("wort-vorn", app).label, "touch")
        XCTAssertFalse(element("wort-hinten", app).exists)
        XCTAssertFalse(element("wort-titel", app).exists)
        eingeben("wort-eingabe", "beruhren", app)
        tippe("wort-vergleichen", app)
        XCTAssertTrue(finde("wort-rueckmeldung", app).label.contains("Zeichen"))
        XCTAssertTrue(finde("wort-hinten", app).label.contains("berühren"))
        XCTAssertTrue(finde("wort-titel", app).label.contains("Hände tanzen"))
        tippe("wort-liste", app)
        XCTAssertTrue(finde("wort-richtung", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        XCTAssertEqual(finde("lernreise-klasse", app).label, "6. Klasse")
        XCTAssertEqual(finde("lernreise-fachbereich", app).value as? String, klasse)
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        eingeben("wort-suche", "touch", app)
        XCTAssertTrue(finde("wort-FS1E.1.A.1.a", app).label.contains("Noch einmal anschauen"))
    }

    @MainActor func testNeueFranzoesischeEinladungMitTagUhrzeitUndOrtswechsel() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["6. Klasse"].waitForExistence(timeout: 8))
        app.buttons["6. Klasse"].tap()
        tippe("lernreise-franzoesisch", app)
        tippe("sprache-nachrichten", app)
        tippe("post-mitlesen", app)
        XCTAssertTrue(finde("post-lesefassung", app).label.contains("Mardi"))
        tippe("post-beispiel", app)
        tippe("post-weiter", app)
        XCTAssertFalse(element("post-lesefassung", app).exists)
        tippe("post-mitlesen", app)
        XCTAssertTrue(finde("post-lesefassung", app).label.contains("jeudi"))
        eingeben("post-eingabe", "Vor dem Bahnhof am Donnerstag um 17 Uhr.", app)
        tippe("post-vergleichen", app)
        XCTAssertTrue(finde("post-antwort", app).label.contains("gesuchten Angaben"))
        tippe("post-weiter", app)
        XCTAssertTrue(finde("post-ende", app).exists)
    }

    @MainActor func testDeutschpaarBearbeitenVergleichtErstNachFreigabe() {
        let app = start()
        tippe("lernreise-klasse", app)
        let stufe = app.buttons["3. Klasse"]
        XCTAssertTrue(stufe.waitForExistence(timeout: 8))
        stufe.tap()
        tippe("lernreise-deutsch", app)
        eingeben("station-suche", "D.4.A.1.e", app)
        tippe("deutschpaar-katalog", app)
        tippe("deutschpaar-D.4.A.1.e", app)
        tippe("deutschpaar-start", app)
        eingeben("deutschpaar-bearbeiten", "x", app)
        XCTAssertTrue(finde("deutschpaar-zuruecksetzen", app).exists)
        XCTAssertFalse(element("deutschpaar-bearbeitungshinweis", app).exists)
        tippe("deutschpaar-zuruecksetzen", app)
        XCTAssertTrue(element("deutschpaar-zuruecksetzen", app).waitForNonExistence(timeout: 8))
        tippe("deutschpaar-offen", app)
        XCTAssertFalse(element("deutschpaar-bearbeitungshinweis", app).exists)
        tippe("deutschpaar-vergleich", app)
        XCTAssertTrue(finde("deutschpaar-bearbeitungshinweis", app).label.contains("erste Fassung"))
        tippe("deutschpaar-gelesen", app)
        tippe("deutschpaar-wechsel", app)
        XCTAssertTrue(element("deutschpaar-bearbeitungshinweis", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("deutschpaar-vorlage", app).label.contains("rote Hüte"))
        XCTAssertTrue(finde("deutschpaar-bearbeiten", app).isEnabled)
    }

    @MainActor func testDeutschpaarTrenntZweiHoerstueckeAuchBeimNeustart() {
        let app = start()
        tippe("lernreise-deutsch", app)
        eingeben("station-suche", "D.1.A.1.a", app)
        tippe("deutschpaar-katalog", app)
        tippe("deutschpaar-D.1.A.1.a", app)
        tippe("deutschpaar-start", app)
        XCTAssertTrue(finde("deutschpaar-lesen", app).exists)
        XCTAssertFalse(element("deutschpaar-vorlage", app).exists)
        XCTAssertFalse(element("deutschpaar-wort", app).exists)
        XCTAssertFalse(element("deutschpaar-vergleich", app).exists)
        tippe("deutschpaar-lesen", app)
        let erste = finde("deutschpaar-vorlage", app).label
        XCTAssertFalse(erste.isEmpty)
        tippe("deutschpaar-hilfe-1", app)
        tippe("deutschpaar-laut", app)
        XCTAssertFalse(element("deutschpaar-weg", app).exists)
        tippe("deutschpaar-vergleich", app)
        XCTAssertTrue(finde("deutschpaar-weg", app).exists)
        tippe("deutschpaar-begründen", app)
        tippe("deutschpaar-wechsel", app)
        XCTAssertTrue(finde("deutschpaar-lesen", app).exists)
        XCTAssertTrue(element("deutschpaar-vorlage", app).waitForNonExistence(timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertTrue(finde("deutschpaar-lesen", app).exists)
        XCTAssertFalse(element("deutschpaar-vorlage", app).exists)
        XCTAssertFalse(element("deutschpaar-weg", app).exists)
        tippe("deutschpaar-lesen", app)
        XCTAssertNotEqual(finde("deutschpaar-vorlage", app).label, erste)
        tippe("deutschpaar-offen", app)
        tippe("deutschpaar-vergleich", app)
        XCTAssertFalse(element("deutschpaar-passend", app).exists)
        tippe("deutschpaar-gelesen", app)
        XCTAssertTrue(finde("deutschpaar-gespraech", app).exists)
        tippe("deutschpaar-abschluss", app)
        XCTAssertTrue(finde("deutschpaar-fertig", app).exists)
    }

    @MainActor func testDeutschpaarSuchtNurInDerOffenenVorlageUndLoeschtBeimWechsel() {
        let app = start()
        tippe("lernreise-deutsch", app)
        eingeben("station-suche", "D.2.B.1.a", app)
        tippe("deutschpaar-katalog", app)
        tippe("deutschpaar-D.2.B.1.a", app)
        tippe("deutschpaar-start", app)
        let vorlage = finde("deutschpaar-vorlage", app).label
        guard let wort = vorlage.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).first else {
            XCTFail("Vorlage ohne Wörter")
            return
        }
        tippe("deutschpaar-suche", app)
        eingeben("deutschpaar-wort", String(wort), app)
        XCTAssertTrue(finde("deutschpaar-fund", app).label.contains(String(wort)))
        tippe("deutschpaar-leeren", app)
        eingeben("deutschpaar-wort", "xyzxyzxyz", app)
        XCTAssertTrue(finde("deutschpaar-ohne-fund", app).exists)
        XCTAssertFalse(element("deutschpaar-weg", app).exists)
        tippe("deutschpaar-papier", app)
        tippe("deutschpaar-vergleich", app)
        tippe("deutschpaar-passend", app)
        tippe("deutschpaar-wechsel", app)
        XCTAssertTrue(element("deutschpaar-ohne-fund", app).waitForNonExistence(timeout: 8))
        XCTAssertNotEqual(finde("deutschpaar-vorlage", app).label, vorlage)
        tippe("deutschpaar-suche", app)
        XCTAssertTrue(finde("deutschpaar-wort", app).exists)
        XCTAssertFalse(element("deutschpaar-leeren", app).exists)
        XCTAssertFalse(element("deutschpaar-fund", app).exists)
    }

    @MainActor func testDeutschHoertextBleibtBisZumMitlesenVerdeckt() {
        let app = start()
        tippe("lernreise-deutsch", app)
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-auftrag", app).label.contains("Mina"))
        XCTAssertFalse(element("station-vorlage", app).exists)
        XCTAssertTrue(finde("station-ton-Hörtext", app).exists)
        tippe("station-mitlesen", app)
        XCTAssertTrue(finde("station-vorlage", app).label.contains("Löffel"))
        tippe("station-lupe", app)
        tippe("station-weiter", app)
        XCTAssertTrue(finde("station-frage", app).exists)
        XCTAssertTrue(element("station-vorlage", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("station-vorlage", app).exists)
        XCTAssertTrue(finde("station-ton-Kontrollfrage", app).exists)
        tippe("station-optionen", app)
        XCTAssertTrue(finde("station-ton-Erste Antwort", app).exists)
        XCTAssertTrue(finde("station-ton-Zweite Antwort", app).exists)
        tippe("station-wahl-1", app)
        tippe("station-bestaetigen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Wahl passt"))
        XCTAssertTrue(finde("station-grund", app).label.contains("Nuss"))
    }

    @MainActor func testDeutschSchreibheftZweiFassungenNachNeustart() {
        let app = start()
        tippe("lernreise-deutsch", app)
        tippe("schreibheft-oeffnen", app)
        eingeben("schreibheft-text-1", "Das Boot", app)
        eingeben("schreibheft-text-2", "Das rote Boot", app)
        XCTAssertTrue(finde("schreibheft-vergleich", app).label.contains("Wort 2"))
        tippe("schreibheft-aenderungen", app)
        XCTAssertTrue(finde("schreibheft-stelle", app).label.contains("ergänzt"))
        XCTAssertTrue(finde("schreibheft-jetzt", app).label.contains("rote"))
        tippe("schreibheft-beispiel", app)
        XCTAssertTrue(finde("schreibheft-muster", app).label.contains("Farbe"))
        tippe("schreibheft-aenderungen", app)
        tippe("schreibheft-sichern", app)
        XCTAssertTrue(finde("schreibheft-status", app).label.contains("gesichert"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-deutsch", app)
        tippe("schreibheft-oeffnen", app)
        tippe("schreibheft-laden", app)
        XCTAssertEqual(finde("schreibheft-text-1", app).value as? String, "Das Boot")
        XCTAssertEqual(finde("schreibheft-text-2", app).value as? String, "Das rote Boot")
        XCTAssertTrue(finde("schreibheft-vergleich", app).label.contains("Wort 2"))
        XCTAssertFalse(element("schreibheft-muster", app).exists)
    }

    @MainActor func testZweiLesartenUndErneuteWahlEntferntVorigenHinweis() {
        let app = start()
        tippe("lernreise-deutsch", app)
        tippe("deutsch-lesespuren", app)
        tippe("lesespur-idee-0-0", app)
        tippe("lesespur-text-0-1", app)
        tippe("lesespur-idee-1-2", app)
        tippe("lesespur-text-1-2", app)
        tippe("lesespur-pruefen", app)
        XCTAssertTrue(finde("lesespur-vergleich", app).label.contains("Für beide Ideen"))
        tippe("lesespur-zurueck-1", app)
        XCTAssertTrue(finde("lesespur-idee-1-2", app).isSelected)
        XCTAssertTrue(finde("lesespur-vergleich", app).label.contains("Für beide Ideen"))
        tippe("lesespur-idee-1-0", app)
        XCTAssertTrue(element("lesespur-vergleich", app).waitForNonExistence(timeout: 5))
        tippe("lesespur-pruefen", app)
        XCTAssertTrue(finde("lesespur-vergleich", app).label.contains("dieselbe Idee"))
    }

    @MainActor func testMatheOffeneHilfeBleibtNachNeustartUndVergleichFolgtErstNachAbgabe() {
        let app = start()
        tippe("lernreise-stationen", app)
        XCTAssertTrue(finde("station-vorschlag", app).label.contains("Am Teich"))
        tippe("station-vorschlag", app)
        tippe("station-tipp", app)
        XCTAssertTrue(finde("station-hilfe-1", app).label.contains("Hilfe 1 von 3"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-stationen", app)
        XCTAssertTrue(finde("station-vorschlag", app).label.contains("Fortsetzen"))
        tippe("station-vorschlag", app)
        XCTAssertTrue(finde("station-hilfe-1", app).label.contains("Hilfe 1 von 3"))
        tippe("station-weiter", app)
        eingeben("station-eingabe", "Andere Idee", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-offen", app).label.contains("bleibt offen"))
        XCTAssertFalse(element("station-ergebnis", app).exists)
        tippe("station-optionen", app)
        tippe("station-wahl-1", app)
        XCTAssertFalse(element("station-vergleich", app).exists)
        tippe("station-bestaetigen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Wahl passt"))
        tippe("station-vergleich", app)
        XCTAssertTrue(finde("station-kontrolle", app).label.contains("vier Finger"))
    }

    @MainActor func testLernideeBleibtBeimErgebnisUndStartetKeinAnderesBlatt() {
        let app = start()
        tippe("lernreise-stationen", app)
        eingeben("station-suche", "MA.2.A.1.b", app)
        tippe("station-vorschlag", app)
        tippe("station-weiter", app)
        eingeben("station-eingabe", "6", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("anderen Wert"))
        let frist = finde("station-termin", app).label
        XCTAssertFalse(element("station-idee-wissen", app).exists)
        tippe("station-idee-start", app)
        XCTAssertTrue(finde("station-idee-titel", app).label.contains("Drachen am Himmel"))
        XCTAssertTrue(finde("station-idee-wissen", app).label.contains("Lineal"))
        XCTAssertFalse(element("station-kontrolle", app).exists)
        tippe("station-idee-zurueck", app)
        XCTAssertFalse(element("station-idee-wissen", app).exists)
        XCTAssertEqual(finde("station-termin", app).label, frist)
        tippe("station-plus-paar", app)
        tippe("mathepaar-start", app)
        XCTAssertTrue(finde("mathepaar-text-0", app).label.contains("Dreieck"))
        tippe("mathepaar-hilfe-1", app)
        tippe("station-plus-zurueck", app)
        XCTAssertEqual(finde("station-termin", app).label, frist)
        XCTAssertTrue(finde("station-plus-paar", app).label.contains("Fortsetzen"))
        tippe("station-plus-paar", app)
        XCTAssertTrue(finde("mathepaar-text-1", app).exists)
        XCTAssertFalse(element("mathepaar-weg", app).exists)
        tippe("station-plus-zurueck", app)
        tippe("station-erneut", app)
        XCTAssertTrue(finde("station-titel-MA.2.A.1.b", app).exists)
        XCTAssertFalse(element("station-idee-start", app).exists)
    }

    @MainActor func testMathepaarVerdecktBeideWegeUndSetztImWechselNachNeustartFort() {
        let app = start()
        tippe("lernreise-stationen", app)
        eingeben("station-suche", "MA.2.A.1.b", app)
        tippe("mathepaar-katalog", app)
        tippe("mathepaar-MA.2.A.1.b", app)
        tippe("mathepaar-start", app)
        XCTAssertTrue(finde("mathepaar-text-0", app).label.contains("Dreieck"))
        XCTAssertFalse(element("mathepaar-weg", app).exists)
        tippe("mathepaar-hilfe-1", app)
        XCTAssertTrue(finde("mathepaar-text-1", app).exists)
        tippe("mathepaar-hilfe-2", app)
        tippe("mathepaar-offen", app)
        XCTAssertFalse(element("mathepaar-weg", app).exists)
        tippe("mathepaar-vergleich", app)
        XCTAssertTrue(finde("mathepaar-weg", app).label.contains("Kreis"))
        XCTAssertFalse(element("mathepaar-passend", app).exists)
        tippe("mathepaar-verstehen", app)
        tippe("mathepaar-wechsel", app)
        XCTAssertTrue(element("mathepaar-weg", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("mathepaar-text-0", app).label.contains("Quadrat"))
        tippe("mathepaar-hilfe-1", app)
        let impuls = finde("mathepaar-text-1", app).label
        XCTAssertTrue(impuls.contains("eigenen Worten"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("mathepaar-text-1", app).label, impuls)
        XCTAssertTrue(finde("mathepaar-text-0", app).label.contains("Quadrat"))
        XCTAssertFalse(element("mathepaar-weg", app).exists)
        tippe("mathepaar-papier", app)
        tippe("mathepaar-vergleich", app)
        XCTAssertTrue(finde("mathepaar-weg", app).label.contains("vier Ecken"))
        XCTAssertFalse(element("mathepaar-gespraech", app).exists)
        tippe("mathepaar-passend", app)
        XCTAssertTrue(finde("mathepaar-gespraech", app).exists)
        tippe("mathepaar-abschluss", app)
        XCTAssertTrue(finde("mathepaar-fertig", app).exists)
        tippe("station-schliessen", app)
        XCTAssertTrue(element("weiter-zuletzt", app).waitForNonExistence(timeout: 8))
    }

    @MainActor func testMatheSucheWerkzeugUndEigeneZahlOhneWahl() {
        let app = start()
        tippe("lernreise-stationen", app)
        eingeben("station-suche", "MA.2.A.1.b", app)
        XCTAssertTrue(finde("station-vorschlag", app).label.contains("Drei Brücken"))
        tippe("station-vorschlag", app)
        tippe("station-werkzeug", app)
        XCTAssertTrue(finde("material-auswahl", app).exists)
        tippe("station-weiter", app)
        XCTAssertTrue(finde("station-frage", app).label.contains("längste Weg"))
        eingeben("station-eingabe", "7", app)
        tippe("station-optionen", app)
        tippe("station-wahl-0", app)
        tippe("station-selbst-schreiben", app)
        XCTAssertTrue(finde("station-auswahl-gesehen", app).exists)
        XCTAssertEqual(finde("station-eingabe", app).value as? String, "7")
        tippe("station-optionen", app)
        XCTAssertFalse(finde("station-bestaetigen", app).isEnabled)
        tippe("station-selbst-schreiben", app)
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Zahl passt"))
        XCTAssertTrue(finde("station-grund", app).label.contains("schon sichtbar"))
        XCTAssertFalse(element("station-wahl-0", app).exists)
        tippe("station-erneut", app)
        XCTAssertTrue(finde("station-werkzeug", app).exists)
        XCTAssertFalse(element("material-auswahl", app).exists)
    }

    @MainActor func testLaborGeraetStempeltNurImOffenenBlattUndErhaeltDieAntwort() {
        let app = start()
        tippe("lernreise-labor", app)
        tippe("labor-MI.2.3.a", app)
        XCTAssertTrue(finde("labor-anzeige", app).label.contains("Gerät aus"))
        let anzeige = element("labor-anzeige", app)
        for (name, erwartet) in [("Einschalten", "Gerät an · Wähle ein Programm."),
                                  ("Stempel", "Stempel · leeres Blatt"),
                                  ("Kreis", "Stempel · Kreis"),
                                  ("Stern", "Stempel · Kreis, Stern"),
                                  ("Kreis", "Stempel · Kreis, Stern, Kreis")] {
            tippe("labor-taste-" + name, app)
            XCTAssertTrue(anzeige.wait(for: \.label, toEqual: erwartet, timeout: 8),
                          "Nach \(name) erwartet «\(erwartet)», angezeigt «\(anzeige.label)»")
        }
        XCTAssertTrue(finde("labor-anzeige", app).label.contains("Kreis, Stern, Kreis"))
        tippe("labor-taste-Beenden", app)
        tippe("labor-taste-Ausschalten", app)
        XCTAssertTrue(finde("labor-anzeige", app).label.contains("Gerät aus"))
        tippe("labor-wahl-1", app)
        tippe("labor-pruefen", app)
        XCTAssertTrue(finde("labor-ergebnis", app).label.contains("Wahl passt"))
        tippe("labor-vergleich", app)
        XCTAssertTrue(finde("labor-kontrolle", app).label.contains("Stern, Kreis, Stern"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-labor", app)
        tippe("labor-zuletzt-MI.2.3.a", app)
        XCTAssertTrue(finde("labor-grund", app).label.contains("Stempel"))
        XCTAssertFalse(element("labor-wahl-1", app).exists)
        tippe("labor-wiederholen", app)
        XCTAssertTrue(finde("labor-anzeige", app).label.contains("Gerät aus"))
        XCTAssertTrue(finde("labor-wahl-0", app).label.contains("Stempel"))
    }

    @MainActor func testLaborKartenfilterUndHilfeVorDerWahl() {
        let app = start()
        tippe("lernreise-klasse", app)
        let stufe = app.buttons["5. Klasse"]
        XCTAssertTrue(stufe.waitForExistence(timeout: 8))
        stufe.tap()
        tippe("lernreise-labor", app)
        tippe("labor-MI.2.3.g", app)
        XCTAssertEqual(finde("labor-anzeige", app).label, "Wasser · Steg")
        tippe("labor-taste-Hilfe", app)
        XCTAssertTrue(finde("labor-filterhilfe", app).label.contains("Gruppe"))
        let anzeige = finde("labor-anzeige", app)
        for (gruppe, text) in [("Land", "Land · Zelt, Höhle"), ("Alle", "Alle · Steg, Zelt, Höhle"),
                               ("Wasser", "Wasser · Steg"), ("Alle", "Alle · Steg, Zelt, Höhle")] {
            let id = "labor-taste-" + gruppe
            tippe(id, app)
            XCTAssertTrue(finde(id, app).wait(for: \.isSelected, toEqual: true, timeout: 8), id)
            XCTAssertTrue(anzeige.wait(for: \.label, toEqual: text, timeout: 8), id)
            XCTAssertEqual(anzeige.label, text)
            XCTAssertTrue(element("labor-filterhilfe", app).exists)
        }
        tippe("labor-tipp", app)
        XCTAssertTrue(finde("labor-hinweis", app).label.contains("Filter"))
        tippe("labor-liste", app)
        tippe("labor-MI.2.3.g", app)
        XCTAssertEqual(finde("labor-anzeige", app).label, "Wasser · Steg")
        XCTAssertTrue(finde("labor-hinweis", app).label.contains("Filter"))
        XCTAssertFalse(element("labor-ergebnis", app).exists)
    }

    @MainActor private func freieFrage(_ app: XCUIApplication) {
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("frei-fach-mathematik", app)
        tippe("frei-oeffnen-mathematik-1-paare-zusatz", app)
    }

    @MainActor func testKurzaufgabeLetztenStrichNachVergleichWiederherstellen() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        aufklappen("lernen-entwurf-oeffnen", app)
        let bild = finde("lernen-skizze", app)
        XCTAssertTrue(freilegen(bild, "lernen-skizze", app))
        let a = bild.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.4))
        let b = bild.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.6))
        a.press(forDuration: 0.15, thenDragTo: b)
        warteAufText("lernen-striche", "1 Strich", app)
        zuklappen("lernen-entwurf-oeffnen", app)
        tippe("frei-selbst", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        XCTAssertTrue(finde("lernen-entwurf-oeffnen", app).label.contains("erster Weg"))
        aufklappen("lernen-entwurf-oeffnen", app)
        warteAufText("lernen-striche", "1 Strich", app)
        tippe("lernen-strich-zurueck", app)
        warteAufText("lernen-striche", "Leeres Blatt", app)
        XCTAssertTrue(finde("lernen-strich-vor", app).isEnabled)
        zuklappen("lernen-entwurf-oeffnen", app)

        XCTAssertTrue(finde("weiter-entwurf-oeffnen", app).label.contains("Jetzt anders"))
        aufklappen("weiter-entwurf-oeffnen", app)
        warteAufText("weiter-striche", "Leeres Blatt", app)
        XCTAssertFalse(finde("weiter-strich-vor", app).isEnabled)
        eingeben("weiter-entwurf", "Mit zwei Karten", app)
        tippe("weiter-entwurf-fertig", app)
        zuklappen("weiter-entwurf-oeffnen", app)

        aufklappen("lernen-entwurf-oeffnen", app)
        XCTAssertNotEqual(finde("lernen-entwurf", app).value as? String, "Mit zwei Karten")
        tippe("lernen-strich-vor", app)
        warteAufText("lernen-striche", "1 Strich", app)
        zuklappen("lernen-entwurf-oeffnen", app)
        aufklappen("weiter-entwurf-oeffnen", app)
        XCTAssertEqual(finde("weiter-entwurf", app).value as? String, "Mit zwei Karten")
        warteAufText("weiter-striche", "Leeres Blatt", app)
        XCTAssertFalse(finde("weiter-strich-zurueck", app).isEnabled)
    }

    @MainActor func testKurzaufgabeNachNeustartOhneAlteLoesungWiederholen() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        tippe("frei-zeigen", app)
        XCTAssertTrue(finde("frei-vergleich", app).label.contains("2 Billette"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        freieFrage(app)
        XCTAssertTrue(finde("frei-rueckkehr", app).exists)
        for id in ["frei-loesung", "frei-vergleich", "frei-tipp", "frei-antwort", "frei-frage"] {
            XCTAssertFalse(element(id, app).exists, id)
        }
        tippe("frei-rueckblick", app)
        XCTAssertTrue(finde("frei-vergleich", app).label.contains("2 Billette"))
        tippe("frei-eindruck-versucht", app)
        XCTAssertTrue(finde("frei-eigen", app).label.contains("ausprobiert"))
        tippe("frei-schliessen", app)
        XCTAssertTrue(element("frei-schliessen", app).waitForNonExistence(timeout: 8))
        tippe("frei-oeffnen-mathematik-1-paare-zusatz", app)
        XCTAssertTrue(finde("frei-rueckkehr", app).exists)
        XCTAssertFalse(element("frei-loesung", app).exists)
        tippe("frei-nochmal", app)
        XCTAssertTrue(finde("frei-frage", app).label.contains("Billette"))
        XCTAssertFalse(finde("frei-pruefen", app).isEnabled)
        for id in ["frei-loesung", "frei-vergleich", "frei-tipp", "frei-rueckblick"] {
            XCTAssertFalse(element(id, app).exists, id)
        }
    }

    @MainActor func testVomKurzterminZurAnderenAufgabeOhneVorweggenommeneAntwort() {
        let app = start()
        tippe("lernreise-tagesziel", app)
        let titel = finde("tag-ziel", app).label
        tippe("tag-kurz", app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        tippe("frei-schliessen", app)
        XCTAssertTrue(finde("tag-kurz-termin", app).label.contains("Geräteuhr"))
        XCTAssertEqual(finde("tag-ziel", app).label, titel)
        XCTAssertFalse(element("tag-kurz-faellig", app).exists)
        let grund = finde("tag-kurz-grund", app).label
        XCTAssertFalse(grund.isEmpty)
        let übergang = finde("tag-kurz-anders", app)
        let teil = übergang.label.replacingOccurrences(of: "Zum Übungsweg · ", with: "")
        XCTAssertTrue(["In einer neuen Situation", "Noch einmal anders"].contains(teil))
        tippe(übergang, "tag-kurz-anders", app)
        warteAufText("ziel-kurz-titel", "Andere Aufgabe zur Kurzantwort", app)
        XCTAssertFalse(element("ziel-kurz-geaendert", app).exists)
        XCTAssertFalse(element("ziel-kurz-belegt", app).exists)
        XCTAssertEqual(finde("ziel-kurz-grund", app).label, grund)
        warteAufText("ziel-kurz-anders", "Beginnen · " + teil, app)
        XCTAssertFalse(element("ziel-frage", app).exists)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        tippe("ziel-kurz-anders", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("Fensterplätze"))
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        eingeben("ziel-eingabe", "4", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("Eingabe passt"))
        tippe("ziel-schliessen", app)
        XCTAssertTrue(finde("tag-kurz-termin", app).label.contains("Geräteuhr"))
        XCTAssertFalse(element("tag-aufgabe", app).exists)
    }

    @MainActor func testKurzaufgabeKorrekturNachNeustartUndEigenerTransfer() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        XCTAssertTrue(finde("frei-frage", app).label.contains("Billette"))
        XCTAssertFalse(element("frei-loesung", app).exists)
        XCTAssertFalse(element("frei-pruefen", app).isEnabled)
        eingeben("frei-antwort", "5", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-pruefschritt", app).label.contains("ohne Billett"))
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        freieFrage(app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        XCTAssertTrue(finde("frei-stand", app).label.contains("Weder Tipp noch Beispiel"))
        XCTAssertFalse(element("frei-loesung", app).exists)
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-beispiel", app).exists)
        eingeben("frei-antwort", "01", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        XCTAssertTrue(finde("frei-stand", app).label.contains("Tipp und Beispiel geöffnet"))
        XCTAssertFalse(element("frei-antwort", app).exists)
        XCTAssertFalse(element("frei-vergleich", app).exists)
        tippe("frei-zeigen", app)
        XCTAssertTrue(finde("frei-vergleich", app).label.contains("2 Billette"))
        tippe("frei-eindruck-versucht", app)
        XCTAssertTrue(finde("frei-eigen", app).label.contains("ausprobiert"))
        tippe("frei-nochmal", app)
        XCTAssertTrue(element("frei-loesung", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("frei-tipp", app).exists)
        XCTAssertTrue(finde("frei-antwort", app).exists)
    }

    @MainActor func testHausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-frei", app)
        let id = "haus-frei-deutsch-1-laute-zusatz"
        tippe(id, app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "Fisch", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-offen", app).label.contains("nicht als Fehler"))
        XCTAssertFalse(element("klaer-menue", app).exists)
        XCTAssertFalse(element("frei-stand", app).exists)
        tippe("frei-selbst", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("«F»"))
        XCTAssertTrue(finde("frei-stand", app).label.contains("eigenen Vergleich"))
        tippe("frei-themen", app)
        XCTAssertTrue(element("frei-stand", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde(id, app).exists)
        tippe(id, app)
        XCTAssertTrue(finde("frei-start", app).exists)
        XCTAssertFalse(element("frei-stand", app).exists)
    }

    @MainActor func testTageszielWahlPauseNeustartUndStation() {
        let app = start()
        tippe("lernreise-tagesziel", app)
        XCTAssertTrue(finde("tag-grund", app).label.contains("kurzen Aufgabe"))
        tippe("tag-start-knacknuss", app)
        XCTAssertTrue(finde("tag-aufgabe", app).label.contains("Häschen"))
        XCTAssertFalse(element("tag-vergleich", app).exists)
        tippe("tag-pause", app)
        XCTAssertTrue(element("tag-aufgabe", app).waitForNonExistence(timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-tagesziel", app)
        XCTAssertTrue(finde("tag-aufgabe", app).label.contains("Häschen"))
        XCTAssertFalse(element("tag-vergleich", app).exists)
        tippe("tag-vergleichen", app)
        XCTAssertTrue(finde("tag-vergleich", app).label.contains("fünfte Punkt"))
        tippe("tag-angabe-unsicher", app)
        XCTAssertTrue(finde("tag-stand", app).label.contains("unsicher"))
        tippe("tag-station", app)
        XCTAssertTrue(finde("station-titel-MA.1.B.2.a", app).exists)
        XCTAssertFalse(element("station-ergebnis", app).exists)
    }

    @MainActor func testTageszielEigeneAntwortUndFreiwilligeWiederholung() {
        let app = start()
        tippe("lernreise-tagesziel", app)
        let filter = finde("tag-wiederholen", app)
        XCTAssertFalse(filter.isSelected)
        tippe(filter, "tag-wiederholen", app)
        XCTAssertTrue(filter.wait(for: \.isSelected, toEqual: true, timeout: 8))
        warteAufText("tag-leer", "keine fälligen Wiederholungen", app)
        XCTAssertFalse(element("tag-ziel", app).exists)
        tippe("tag-wiederholen", app)
        XCTAssertTrue(filter.wait(for: \.isSelected, toEqual: false, timeout: 8))
        XCTAssertTrue(element("tag-leer", app).waitForNonExistence(timeout: 8))
        tippe("tag-kurz", app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).exists)
        tippe("frei-schliessen", app)
        XCTAssertTrue(finde("tag-grund", app).label.contains("erster Eintrag"))
        tippe("tag-start-einstieg", app)
        XCTAssertTrue(finde("tag-aufgabe", app).label.contains("Puppen"))
        tippe("tag-ablegen", app)
        tippe("tag-beenden", app)
        XCTAssertTrue(finde("tag-stand", app).label.contains("Ohne eigene Angabe"))
        tippe("tag-liste", app)
        XCTAssertFalse(finde("tag-wiederholen", app).isSelected)
        tippe("tag-wiederholen", app)
        XCTAssertTrue(finde("tag-wiederholen", app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        warteAufText("tag-leer", "keine fälligen Wiederholungen", app)
        XCTAssertFalse(element("tag-ziel", app).exists)
        tippe("tag-frei", app)
        XCTAssertTrue(finde("tag-wiederholen", app).wait(for: \.isSelected, toEqual: false, timeout: 8))
        XCTAssertTrue(element("tag-leer", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("tag-ziel", app).exists)
        XCTAssertFalse(element("tag-aufgabe", app).exists)
    }

    @MainActor func testRueckfrageUeberNeustartErstBestaetigenDannKorrigieren() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "5", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-pruefschritt", app).label.contains("ohne Billett"))
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        tippe("klaer-menue", app)
        tippe("klaer-start-auftrag", app)
        XCTAssertTrue(element("frei-pruefschritt", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("frei-tipp", app).exists)
        XCTAssertTrue(finde("klaer-frage", app).label.contains("zählst"))
        XCTAssertFalse(element("frei-antwort", app).exists)
        XCTAssertFalse(finde("klaer-pruefen", app).isEnabled)
        tippe("klaer-wahl-0", app)
        XCTAssertTrue(finde("klaer-pruefen", app).isEnabled)
        XCTAssertFalse(element("klaer-antwort-auftrag", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        freieFrage(app)
        XCTAssertTrue(finde("klaer-frage", app).label.contains("zählst"))
        XCTAssertFalse(finde("klaer-pruefen", app).isEnabled)
        XCTAssertFalse(element("klaer-antwort-auftrag", app).exists)
        XCTAssertFalse(element("frei-pruefschritt", app).exists)
        XCTAssertFalse(element("frei-tipp", app).exists)
        let falsch = finde("klaer-wahl-0", app).label.contains("mit Billett") ? 0 : 1
        XCTAssertTrue(finde("klaer-wahl-\(falsch)", app).label.contains("mit Billett"))
        tippe("klaer-wahl-\(falsch)", app)
        tippe("klaer-pruefen", app)
        XCTAssertTrue(finde("klaer-antwort-auftrag", app).label.contains("Vergleiche"))
        XCTAssertTrue(finde("klaer-rat", app).label.contains("zum Auftrag"))
        XCTAssertTrue(finde("frei-tipp", app).exists)
        XCTAssertTrue(finde("frei-pruefschritt", app).label.contains("ohne Billett"))
        tippe("klaer-start-grundlage", app)
        tippe("klaer-auslassen", app)
        XCTAssertTrue(finde("klaer-leer-grundlage", app).label.contains("ohne Wertung"))
        XCTAssertFalse(element("frei-loesung", app).exists)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        XCTAssertFalse(element("frei-antwort", app).exists)
    }

    @MainActor func testLesefensterBleibtVomVersuchGetrennt() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        let aufgabe = finde("frei-frage", app).label
        tippe("lesefenster-kurz", app)
        let anfang = finde("streifen-teil", app).label
        XCTAssertTrue(anfang.contains("Zoo"))
        XCTAssertFalse(finde("streifen-zurueck", app).isEnabled)
        for (id, vorher, nachher) in [("streifen-gross", "0", "1"),
                                     ("streifen-weit", "1", "0"),
                                     ("streifen-luft", "1", "0")] {
            let schalter = finde(id, app)
            XCTAssertEqual(schalter.value as? String, vorher)
            tippe(id, app)
            XCTAssertEqual(schalter.value as? String, nachher)
        }
        XCTAssertEqual(finde("streifen-teil", app).label, anfang)
        tippe("streifen-weiter", app)
        XCTAssertTrue(finde("streifen-position", app).label.contains("Teil 2"))
        XCTAssertTrue(finde("streifen-teil", app).label.contains("Jedes"))
        tippe("streifen-zurueck", app)
        XCTAssertEqual(finde("streifen-teil", app).label, anfang)
        tippe("streifen-schliessen", app)
        XCTAssertEqual(finde("frei-frage", app).label, aufgabe)
        XCTAssertFalse(element("frei-stand", app).exists)
        XCTAssertFalse(element("frei-tipp", app).exists)
        XCTAssertFalse(element("frei-loesung", app).exists)
        XCTAssertTrue(finde("frei-antwort", app).exists)
    }

    @MainActor func testZahlenprobeBleibtNurBeiDerSichtbarenAbgabe() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "0005", app)
        XCTAssertFalse(element("frei-gegenprobe", app).exists)
        tippe("frei-pruefen", app)
        let probe = finde("frei-gegenprobe", app)
        XCTAssertTrue(probe.label.contains("5 + 5 = 10"))
        XCTAssertFalse(element("frei-fundstelle", app).exists)
        XCTAssertFalse(element("frei-tipp", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        freieFrage(app)
        XCTAssertTrue(finde("frei-pruefschritt", app).label.contains("ohne Billett"))
        XCTAssertFalse(element("frei-gegenprobe", app).exists)
        eingeben("frei-antwort", "2", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-gegenprobe", app).label.contains("5 + 2 = 7"))
        tippe("frei-zeigen", app)
        XCTAssertTrue(element("frei-gegenprobe", app).waitForNonExistence(timeout: 8))
        tippe("frei-nochmal", app)
        XCTAssertTrue(finde("frei-antwort", app).exists)
        XCTAssertFalse(element("frei-gegenprobe", app).exists)
    }

    @MainActor func testAntwortformInHausaufgabeOhneAbgabeUeben() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-frei", app)
        tippe("haus-frei-deutsch-1-laute-zusatz", app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "Fisch", app)
        tippe("frei-pruefen", app)
        _ = finde("frei-form-tipp", app)
        XCTAssertFalse(element("frei-form-hinweis", app).exists)
        tippe("frei-form-tipp", app)
        XCTAssertTrue(finde("frei-form-hinweis", app).label.contains("Buchstaben"))
        tippe("frei-form-start", app)
        XCTAssertTrue(finde("form-frage", app).label.contains("Mond"))
        XCTAssertFalse(finde("form-pruefen", app).isEnabled)
        let erste = finde("form-wahl-0", app)
        let wort = erste.label.hasSuffix("Mo") ? "form-wahl-0" : "form-wahl-1"
        tippe(wort, app)
        XCTAssertTrue(finde(wort, app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        XCTAssertFalse(element("form-grund", app).exists)
        tippe("form-pruefen", app)
        XCTAssertTrue(finde("form-grund", app).label.contains("zwei Buchstaben"))
        tippe("form-zurueck", app)
        XCTAssertEqual(finde("frei-antwort", app).value as? String, "Fisch")
        XCTAssertFalse(element("frei-stand", app).exists)
        tippe("frei-leeren", app)
        eingeben("frei-antwort", "F", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-stand", app).label.contains("Übung zur Antwortform angefragt"))
        XCTAssertFalse(element("frei-form-start", app).exists)
        app.navigationBars.buttons.firstMatch.tap()
        tippe("haus-frei-deutsch-1-laute-zusatz", app)
        _ = finde("frei-start", app)
        XCTAssertFalse(element("frei-stand", app).exists)
    }

    @MainActor func testSelbstSchreibenBleibtVonDerKurzantwortGetrennt() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "3 cm", app)
        tippe("frei-pruefen", app)
        tippe("frei-form-start", app)
        _ = finde("form-frage", app)
        XCTAssertFalse(element("form-selbst", app).exists)
        tippe("form-wahl-0", app)
        tippe("form-pruefen", app)
        tippe("form-selbst", app)
        XCTAssertTrue(finde("schreib-frage", app).label.contains("Enten"))
        XCTAssertFalse(element("schreib-vergleich", app).exists)
        eingeben("schreib-eingabe", "2", app)
        tippe("schreib-pruefen", app)
        XCTAssertTrue(finde("schreib-antwort", app).label.contains("passt zu diesem Beispiel"))
        tippe("schreib-vergleich", app)
        XCTAssertTrue(finde("schreib-antwort", app).label.contains("Plätzen"))
        tippe("schreib-neu", app)
        XCTAssertFalse(element("schreib-antwort", app).exists)
        XCTAssertNotEqual(finde("schreib-eingabe", app).value as? String, "2")
        tippe("schreib-zurueck", app)
        XCTAssertEqual(finde("frei-antwort", app).value as? String, "3 cm")
        XCTAssertFalse(element("frei-stand", app).exists)
    }

    @MainActor func testFormhinweisOhneBeispielZaehltBeiErsterAbgabe() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "3 cm", app)
        tippe("frei-pruefen", app)
        _ = finde("frei-form-tipp", app)
        XCTAssertFalse(element("frei-form-hinweis", app).exists)
        tippe("frei-form-tipp", app)
        XCTAssertTrue(finde("frei-form-hinweis", app).label.contains("Einheit"))
        XCTAssertFalse(element("frei-stand", app).exists)
        tippe("frei-leeren", app)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        let stand = finde("frei-stand", app).label
        XCTAssertTrue(stand.contains("Hinweis zur Antwortform angefragt"))
        XCTAssertFalse(stand.contains("Übung zur Antwortform angefragt"))
        XCTAssertFalse(element("frei-tipp", app).exists)
    }

    @MainActor func testAntwortformNachNeustartOhneEingabeUndOhneBeispielwahl() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "3 cm", app)
        tippe("frei-pruefen", app)
        tippe("frei-form-start", app)
        _ = finde("form-frage", app)
        tippe("form-wahl-0", app)
        XCTAssertTrue(finde("form-pruefen", app).isEnabled)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        freieFrage(app)
        XCTAssertFalse(element("form-frage", app).exists)
        XCTAssertFalse(element("frei-form-hinweis", app).exists)
        XCTAssertNotEqual(finde("frei-antwort", app).value as? String, "3 cm")
        eingeben("frei-antwort", "meine Adresse", app)
        tippe("frei-pruefen", app)
        _ = finde("frei-offen", app)
        XCTAssertFalse(element("frei-form-start", app).exists)
        tippe("frei-leeren", app)
        eingeben("frei-antwort", "eins", app)
        tippe("frei-pruefen", app)
        tippe("frei-form-start", app)
        XCTAssertFalse(finde("form-pruefen", app).isEnabled)
        tippe("form-zurueck", app)
        tippe("frei-leeren", app)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-stand", app).label.contains("Übung zur Antwortform angefragt"))
        XCTAssertFalse(element("frei-tipp", app).exists)
    }

    @MainActor func testWortprobeZuHauseErstBeiBekannterAbweichung() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-frei", app)
        tippe("haus-frei-deutsch-1-laute-zusatz", app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "Fisch", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-offen", app).label.contains("nicht als Fehler"))
        XCTAssertFalse(element("frei-gegenprobe", app).exists)
        tippe("frei-leeren", app)
        eingeben("frei-antwort", "i", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-fundstelle", app).label.contains("ersten Laut"))
        XCTAssertTrue(finde("frei-gegenprobe", app).label.contains("vor dem i"))
        XCTAssertFalse(element("frei-tipp", app).exists)
        eingeben("frei-antwort", "F", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("«F»"))
        XCTAssertFalse(element("frei-gegenprobe", app).exists)
        XCTAssertFalse(element("frei-fundstelle", app).exists)
    }

    @MainActor func testZahlenhinweisVeraetKeinenUngeoeffnetenTipp() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        eingeben("frei-antwort", "9999", app)
        tippe("frei-pruefen", app)
        let text = finde("frei-pruefschritt", app).label
        XCTAssertTrue(text.hasSuffix("Prüfe noch einmal die gesuchte Grösse und deine Zahl."))
        XCTAssertFalse(element("frei-tipp", app).exists)
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).label.contains("sechste Kind"))
        XCTAssertFalse(element("frei-antwort", app).exists)
        let stand = finde("frei-stand", app).label
        XCTAssertTrue(stand.contains("Nach dem Prüfhinweis"))
        XCTAssertTrue(stand.contains("Tipp geöffnet"))
    }

    @MainActor func testGanzeFrageErstBestaetigenDannRichtigstellen() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Warum wird der Mond bei Halbomnd kleiner?", app)
        tippe("lernsuche-suchen", app)
        let id = "wissen-vorschlag-natur-mond-irrtum"
        XCTAssertTrue(finde(id, app).label.contains("Halbmond"))
        XCTAssertFalse(element("wissen-quelle", app).exists)
        XCTAssertFalse(element("wissen-text-irrtum", app).exists)
        tippe(id, app)
        XCTAssertTrue(finde("wissen-text-irrtum", app).label.contains("Halbmond"))
        XCTAssertTrue(finde("wissen-quelle", app).label.contains("NASA"))
        tippe("wissen-sicht-anders", app)
        XCTAssertTrue(finde("wissen-text-anders", app).exists)
        XCTAssertFalse(element(id, app).exists)
    }

    @MainActor func testSchweizerThemenfilternOhneSuchwortMitEigenerAufgabe() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        aufklappen("wissen-entdecken", app)
        tippe("wissen-filter", app)
        let region = app.buttons["Unterwegs in der Schweiz"]
        XCTAssertTrue(region.waitForExistence(timeout: 8))
        region.tap()
        tippe("wissen-gruppe-luzern", app)
        tippe("wissen-start-luzern-kapellbruecke", app)
        let antwort = finde("wissen-text-warum", app).label
        XCTAssertTrue(antwort.contains("Geschichte Luzerns"))
        XCTAssertTrue(antwort.contains("Dachbalken"))
        let quelle = finde("wissen-quelle", app).label
        XCTAssertTrue(quelle.contains("Stadt Luzern") && quelle.contains("Wissen 3"))
        XCTAssertFalse(quelle.contains("https"))
        tippe("wissen-fall-start", app)
        XCTAssertTrue(finde("wissen-fall", app).label.contains("Schulfest"))
        tippe("wissen-fall-hilfe", app)
        XCTAssertTrue(finde("wissen-fall-tipp", app).label.contains("Zeitpunkt"))
        XCTAssertFalse(element("wissen-fall-antwort", app).exists)
        tippe("wissen-fall-loesung", app)
        XCTAssertEqual(finde("wissen-fall-antwort", app).label, "Welche Kinder am Start standen.")
        tippe("wissen-fall-zu", app)
        tippe("wissen-weiter-luzern-nadelwehr", app)
        XCTAssertTrue(finde("wissen-text-warum", app).label.contains("Wasser"))
        XCTAssertFalse(element("wissen-fall-antwort", app).exists)
        XCTAssertNotEqual(finde("wissen-quelle", app).label, quelle)
    }

    @MainActor func testNeuesWissenMitBelegLesefensterUndThemenwechsel() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        eingeben("lernsuche-frage", "Kannst du mir sagen, warum ist der Mars rot?", app)
        tippe("lernsuche-suchen", app)
        XCTAssertTrue(finde("wissen-text-warum", app).label.contains("Oxidation"))
        XCTAssertTrue(finde("wissen-quelle", app).label.contains("NASA"))
        aufklappen("wissen-herkunft", app)
        let beleg = finde("wissen-beleg", app).label
        XCTAssertTrue(beleg.contains("Mars"))
        XCTAssertFalse(beleg.contains("https"))
        tippe("wissen-beleg-start", app)
        warteAufText("beleg-lesetext", "Mars", app)
        XCTAssertEqual(finde("beleg-lesetext", app).label, beleg)
        for nummer in 1...3 {
            warteAufText("beleg-nummer", "Aussage " + String(nummer), app)
            XCTAssertFalse(finde("beleg-pruefen", app).isEnabled)
            XCTAssertFalse(element("beleg-grund", app).exists)
            tippe("beleg-hilfe", app)
            warteAufText("beleg-hinweis", "Oxidation", app)
            tippe("beleg-hilfe", app)
            tippe("beleg-hilfe", app)
            warteAufText("beleg-ergebnis", "aufgedeckt", app)
            XCTAssertTrue(finde("beleg-grund", app).exists)
            tippe(nummer < 3 ? "beleg-weiter" : "beleg-fertig", app)
        }
        XCTAssertTrue(element("beleg-lesetext", app).waitForNonExistence(timeout: 8))
        tippe("lesefenster-fragehilfe", app)
        XCTAssertTrue(finde("streifen-teil", app).label.contains("Mars"))
        tippe("streifen-schliessen", app)
        tippe("wissen-weiter-weltall-saturn", app)
        warteAufText("wissen-text-warum", "Saturn", app)
        XCTAssertTrue(element("wissen-beleg", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("wissen-text-warum", app).label.contains("Saturn"))
        XCTAssertFalse(element("wissen-beleg", app).exists)
        tippe("wissen-verlassen", app)
        XCTAssertTrue(element("wissen-thema", app).waitForNonExistence(timeout: 5))
    }

    @MainActor func testVomTageszielZumUebungswegUndGetrenntZurueck() {
        let app = start()
        tippe("lernreise-tagesziel", app)
        tippe("tag-thema-ma-1-doppelt", app)
        let titel = finde("tag-ziel", app).label
        tippe("tag-verlauf", app)
        XCTAssertTrue(finde("verlauf-leer", app).exists)
        tippe("verlauf-schliessen", app)
        tippe("tag-uebungsweg", app)
        tippe("ziel-teil-üben", app)
        tippe("ziel-tipp", app)
        XCTAssertTrue(finde("ziel-hilfe-1", app).exists)
        eingeben("ziel-eingabe", "9", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("ziel-schliessen", app)
        XCTAssertEqual(finde("tag-ziel", app).label, titel)
        XCTAssertTrue(finde("tag-grund", app).label.contains("Schritt für Schritt"))
        tippe("tag-verlauf", app)
        XCTAssertTrue(finde("verlauf-teile", app).label.contains("eine von vier"))
        XCTAssertTrue(finde("verlauf-ergebnis-üben", app).label.contains("anderen Wert"))
        XCTAssertTrue(finde("verlauf-hilfen-üben", app).label.contains("Hilfe 1"))
        XCTAssertFalse(element("verlauf-ergebnis-kurz", app).exists)
        XCTAssertFalse(element("verlauf-ergebnis-tag", app).exists)
        tippe("verlauf-schliessen", app)
        XCTAssertFalse(element("tag-aufgabe", app).exists)
    }

    @MainActor func testKurzantwortBleibtNachNeustartImRueckblickGetrennt() {
        let app = start()
        tippe("lernreise-tagesziel", app)
        let titel = finde("tag-ziel", app).label
        XCTAssertTrue((finde("tag-kurz", app).value as? String)?.contains("entscheidest") == true)
        tippe("tag-kurz", app)
        XCTAssertEqual(finde("frei-titel", app).label, titel)
        warteAufText("frei-einstieg", "Schreibe selbst", app)
        XCTAssertFalse(element("frei-frage", app).exists)
        XCTAssertFalse(element("frei-loesung", app).exists)
        tippe("frei-start", app)
        warteAufText("frei-frage", "Billette", app)
        XCTAssertTrue(element("frei-start", app).waitForNonExistence(timeout: 8))
        eingeben("frei-antwort", "5", app)
        tippe("frei-schliessen", app)
        let bleiben = app.alerts.buttons["Weiterarbeiten"]
        XCTAssertTrue(bleiben.waitForExistence(timeout: 8))
        bleiben.tap()
        XCTAssertTrue(bleiben.waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("frei-antwort", app).value as? String, "5")
        XCTAssertFalse(element("frei-stand", app).exists)
        tippe("frei-pruefen", app)
        warteAufText("frei-stand", "Weder Tipp noch Beispiel", app)
        tippe("frei-schliessen", app)
        XCTAssertTrue(element("frei-schliessen", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("tag-ziel", app).label, titel)
        XCTAssertTrue((finde("tag-kurz", app).value as? String)?.contains("Korrektur") == true)
        tippe("tag-kurz", app)
        XCTAssertEqual(finde("frei-titel", app).label, titel)
        warteAufText("frei-stand", "zweite Eingabe", app)
        XCTAssertFalse(element("frei-start", app).exists)
        XCTAssertFalse(element("frei-loesung", app).exists)
        XCTAssertNotEqual(finde("frei-antwort", app).value as? String, "5")
        tippe("frei-hilfe", app)
        XCTAssertTrue(finde("frei-tipp", app).exists)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        XCTAssertTrue(finde("frei-loesung", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-tagesziel", app)
        tippe("tag-verlauf", app)
        let text = finde("verlauf-ergebnis-kurz", app).label
        XCTAssertTrue(text.contains("Erster Versuch") && text.contains("Korrektur"))
        XCTAssertTrue(text.contains("Weder Tipp noch Beispiel") && text.contains("Tipp geöffnet"))
        XCTAssertTrue(finde("verlauf-teile", app).label.contains("starten"))
        XCTAssertFalse(element("verlauf-ergebnis-üben", app).exists)
        XCTAssertFalse(element("verlauf-ergebnis-modul", app).exists)
        tippe("verlauf-schliessen", app)
        XCTAssertTrue(finde("tag-grund", app).label.contains("erster Eintrag"))
        XCTAssertEqual(finde("tag-ziel", app).label, titel)
        XCTAssertTrue((finde("tag-kurz", app).value as? String)?.contains("Abgeschlossen") == true)
        tippe("tag-kurz", app)
        warteAufText("frei-rueckkehr", "abgeschlossen", app)
        XCTAssertFalse(element("frei-start", app).exists)
        XCTAssertFalse(element("frei-loesung", app).exists)
        XCTAssertFalse(element("frei-tipp", app).exists)
        XCTAssertTrue(finde("frei-nochmal", app).isEnabled)
    }

    @MainActor private func start() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        app.launch()
        tippe("station-lernreise", app)
        return app
    }

    @MainActor private func element(_ id: String, _ app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: id).firstMatch
    }

    // Die Scrollfläche kann im Blatt kleiner als das Fenster sein. Erst bei
    // einem verdeckten oder noch nicht geladenen Ziel die Geometrie abfragen.
    @MainActor private struct Scrollbild {
        private static let aussparen: [XCUIElement.ElementType] = [
            .keyboard, .navigationBar, .toolbar, .tabBar, .textView, .textField, .secureTextField, .slider, .pickerWheel
        ]
        let fenster: CGRect
        private var seite: CGRect?
        private var ersatz: CGRect?
        private var bereich: CGRect?
        private var ziel: CGRect?
        private var sperren = [CGRect]()
        // Nur für die unmittelbar nächste Geste. Keine Texte oder Eingaben.
        private(set) var anker = [String]()

        init(_ bild: any XCUIElementSnapshot, id: String, nachLabel: Bool) {
            fenster = bild.frame
            // Ein verdecktes Blatt darf weder eine Taste liefern noch den
            // Rand vor dem aktiven Blatt sperren. Die Tastatur gehört zum Fenster.
            var oben: (any XCUIElementSnapshot)?
            func suchen(_ knoten: any XCUIElementSnapshot, fenster: CGRect,
                        tastaturen: inout [CGRect]) {
                let sichtbar = knoten.frame.intersection(fenster)
                if knoten.elementType == .keyboard && !sichtbar.isEmpty {
                    tastaturen.append(sichtbar.insetBy(dx: -3, dy: -3))
                    return
                }
                if knoten.elementType == .sheet && !sichtbar.isEmpty { oben = knoten }
                for kind in knoten.children { suchen(kind, fenster: fenster, tastaturen: &tastaturen) }
            }
            let rahmen = bild.frame
            var tastaturen = [CGRect]()
            suchen(bild, fenster: rahmen, tastaturen: &tastaturen)
            sperren = tastaturen
            lesen(oben ?? bild, id: id, nachLabel: nachLabel, umgebung: nil)
        }

        private mutating func lesen(_ knoten: any XCUIElementSnapshot, id: String, nachLabel: Bool,
                                     umgebung: CGRect?) {
            let art = knoten.elementType
            let rahmen = knoten.frame
            let sichtbar = rahmen.intersection(fenster).intersection(umgebung ?? fenster)
            var innen = umgebung
            if (nachLabel ? knoten.label : knoten.identifier) == id && ziel == nil && !rahmen.isEmpty {
                ziel = rahmen
                bereich = umgebung
            }
            // Eine Wischgeste darf weder einen Strich erzeugen noch den
            // Cursor in einem Textfeld verschieben oder die Tastatur bedienen.
            let zeichenfeld = ["blatt-feld", "zeichen-stift", "wert-stift", "sach-skizze", "wissen-skizze",
                               "lernen-skizze", "haus-skizze"].contains(knoten.identifier)
                || ["Platz zum Zeichnen", "Platz für deine eigene Skizze", "Platz für deine Idee"].contains(knoten.label)
            if zeichenfeld || Self.aussparen.contains(art) {
                if !sichtbar.isEmpty { sperren.append(sichtbar.insetBy(dx: -3, dy: -3)) }
                return
            }
            if !sichtbar.isEmpty {
                if umgebung != nil && !knoten.identifier.isEmpty &&
                    art != .sheet && art != .scrollView && art != .collectionView && art != .table {
                    anker.append(knoten.identifier + "@" + String(Double(rahmen.minY.rounded())))
                }
                switch art {
                case .sheet:
                    seite = sichtbar
                    innen = sichtbar
                    ersatz = nil
                case .scrollView, .collectionView, .table:
                    let feld = sichtbar.intersection(umgebung ?? fenster)
                    if feld.width >= 90 && feld.height >= 100 {
                        innen = feld
                        if feld.height >= (ersatz?.height ?? 0) { ersatz = feld }
                    }
                default: break
                }
            }
            for kind in knoten.children {
                lesen(kind, id: id, nachLabel: nachLabel, umgebung: innen)
            }
        }

        var enthältZiel: Bool { ziel != nil }

        var textanfangSichtbar: Bool {
            guard let ziel, let bereich, ziel.width > 0, ziel.height > 0 else { return false }
            let ausschnitt = bereich.intersection(seite ?? fenster).intersection(fenster)
            let anfang = CGRect(x: ziel.minX, y: ziel.minY, width: ziel.width, height: min(24, ziel.height))
            return ausschnitt.insetBy(dx: -1, dy: -1).contains(anfang)
                && !sperren.contains(where: { $0.insetBy(dx: 3, dy: 3).intersects(anfang) })
        }

        // Nutze einen zusammenhängenden freien Streifen am Rand. Beim
        // Drehen, Einblenden der Tastatur oder Öffnen eines weiteren Blatts
        // werden alle Koordinaten aus einem neuen Schnappschuss bestimmt.
        func wischen(in app: XCUIApplication, spätereZeile: Bool) -> Bool {
            guard !fenster.isEmpty, !fenster.isInfinite else { return false }
            var feld = bereich ?? ersatz ?? seite ?? fenster
            if let seite { feld = feld.intersection(seite) }
            guard feld.width >= 90, feld.height >= 100 else { return false }
            feld = feld.insetBy(dx: 12, dy: min(45, feld.height * 0.1))
            var streifen = CGRect.zero
            for x in [feld.maxX, feld.minX] {
                var frei = [CGRect(x: x, y: feld.minY, width: 1, height: feld.height)]
                for sperre in sperren where x >= sperre.minX && x <= sperre.maxX {
                    var rest = [CGRect]()
                    for teil in frei {
                        if !teil.intersects(sperre) { rest.append(teil); continue }
                        if teil.minY < sperre.minY {
                            rest.append(CGRect(x: x, y: teil.minY, width: 1, height: sperre.minY - teil.minY))
                        }
                        if teil.maxY > sperre.maxY {
                            rest.append(CGRect(x: x, y: sperre.maxY, width: 1, height: teil.maxY - sperre.maxY))
                        }
                    }
                    frei = rest
                }
                for teil in frei where teil.height > streifen.height { streifen = teil }
            }
            guard streifen.height >= 64 else { return false }
            let delta: CGFloat? = ziel.flatMap { $0.midY.isFinite ? $0.midY - streifen.midY : nil }
            let weiter = delta.map { $0 > 0 } ?? spätereZeile
            let strecke = min(streifen.height * 0.78, max(48, abs(delta ?? streifen.height)))
            let weg = (weiter ? strecke : -strecke) / 2
            let x = (streifen.minX - fenster.minX) / fenster.width
            let y = streifen.midY - fenster.minY
            let von = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: (y + weg) / fenster.height))
            let bis = app.coordinate(withNormalizedOffset: CGVector(dx: x, dy: (y - weg) / fenster.height))
            von.press(forDuration: 0.05, thenDragTo: bis, withVelocity: .fast, thenHoldForDuration: 0.12)
            return true
        }
    }

    @MainActor private func neuerBildhinweis(_ app: XCUIApplication,
                                             file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        XCTAssertTrue(element("bildweg-hilfe", app).waitForNonExistence(timeout: 8), file: file, line: line)
        let hinweis = element("bildweg-hinweis", app)
        XCTAssertTrue(hinweis.waitForExistence(timeout: 12), file: file, line: line)
        sichtbarerAnfang("bildweg-hinweis", app, file: file, line: line)
        return hinweis
    }

    @MainActor private func sichtbarerAnfang(_ id: String, _ app: XCUIApplication,
                                             file: StaticString = #filePath, line: UInt = #line) {
        guard let bild = try? app.snapshot() else {
            XCTFail("Kein Bildschirminhalt für " + id, file: file, line: line)
            return
        }
        XCTAssertTrue(Scrollbild(bild, id: id, nachLabel: false).textanfangSichtbar,
                      id + " muss ohne Wischen im Blatt lesbar sein", file: file, line: line)
    }

    // Bei fehlendem Ziel zunächst weitere Listenzeilen laden, dann in die
    // Gegenrichtung suchen. Ein bereits bekannter Rahmen gibt die Richtung vor.
    @MainActor private func wischen(_ app: XCUIApplication, _ id: String, weiter: Bool,
                                    nachLabel: Bool = false) -> Bool {
        guard let bild = try? app.snapshot() else { return false }
        return Scrollbild(bild, id: id, nachLabel: nachLabel).wischen(in: app, spätereZeile: weiter)
    }

    // In langen Listen werden entfernte Zeilen erst beim Scrollen geladen.
    // Halte die Richtung bei sichtbarem Fortschritt und prüfe am Listenende
    // die Gegenrichtung. Bei bekanntem Ziel entscheidet weiter seine Lage.
    @MainActor private struct Listensuche {
        private var zuletzt = [String]()
        private var vorwärts = true
        private var ohneAnker = 0

        mutating func weiter(_ app: XCUIApplication, _ id: String, nachLabel: Bool = false,
                             bisVorhanden ziel: XCUIElement? = nil) -> Bool {
            guard let bild = try? app.snapshot() else { return false }
            let seite = Scrollbild(bild, id: id, nachLabel: nachLabel)
            // Ein Blatt kann sich nach der ersten Abfrage noch aufbauen.
            // Beim Freilegen verdeckter Tasten bleibt die Geste erforderlich.
            if seite.enthältZiel, let ziel, ziel.exists { return false }
            ohneAnker = seite.anker.isEmpty ? ohneAnker + 1 : 0
            if (!zuletzt.isEmpty && seite.anker == zuletzt) || ohneAnker > 4 {
                vorwärts = false
            }
            zuletzt = seite.anker
            return seite.wischen(in: app, spätereZeile: vorwärts)
        }
    }

    @MainActor private func finde(_ id: String, _ app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        let ziel = element(id, app)
        var vorhanden = ziel.exists || ziel.waitForExistence(timeout: 5)
        var suche = Listensuche()
        for _ in 0..<12 {
            if vorhanden || !suche.weiter(app, id, bisVorhanden: ziel) { break }
            vorhanden = ziel.exists
        }
        if !vorhanden { vorhanden = ziel.waitForExistence(timeout: 7) }
        XCTAssertTrue(vorhanden, id, file: file, line: line)
        return ziel
    }

    @MainActor private func freilegen(_ ziel: XCUIElement, _ id: String, _ app: XCUIApplication,
                                      nachLabel: Bool = false, schritte: Int = 8) -> Bool {
        if ziel.isHittable { return true }
        var suche = Listensuche()
        for _ in 0..<schritte {
            if !suche.weiter(app, id, nachLabel: nachLabel) { break }
            if ziel.exists && ziel.isHittable { return true }
        }
        return false
    }

    @MainActor private func tippe(_ id: String, _ app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line) {
        let ziel = finde(id, app, file: file, line: line)
        tippe(ziel, id, app, file: file, line: line)
    }

    @MainActor private func tippe(_ ziel: XCUIElement, _ id: String, _ app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line) {
        guard ziel.waitForExistence(timeout: 5), freilegen(ziel, id, app) else {
            XCTFail("Ziel fehlt oder ist verdeckt · " + id, file: file, line: line)
            return
        }
        guard ziel.waitForExistence(timeout: 5),
              ziel.wait(for: \.isEnabled, toEqual: true, timeout: 5),
              ziel.wait(for: \.isHittable, toEqual: true, timeout: 5) else {
            XCTFail("Ziel nicht bedienbar · " + id, file: file, line: line)
            return
        }
        ziel.tap()
    }

    @MainActor private func praxis(_ fach: String, _ klasse: Int, _ app: XCUIApplication) {
        if klasse != 1 {
            tippe("lernreise-klasse", app)
            let stufe = app.buttons["\(klasse). Klasse"]
            XCTAssertTrue(stufe.waitForExistence(timeout: 8))
            stufe.tap()
        }
        tippe("lernreise-material", app)
        tippe("lernen-fach-" + fach, app)
        tippe("praxis-\(fach)-\(klasse)-praxisweg-v1", app)
    }

    @MainActor private func aufklappen(_ id: String, _ app: XCUIApplication,
                                       file: StaticString = #filePath, line: UInt = #line) {
        let kopf = finde(id, app, file: file, line: line)
        XCTAssertEqual(kopf.value as? String, "Geschlossen", id, file: file, line: line)
        tippe(kopf, id, app, file: file, line: line)
        let offen = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == 'Geöffnet'"), object: kopf)
        XCTAssertEqual(XCTWaiter.wait(for: [offen], timeout: 8), .completed, id, file: file, line: line)
        XCTAssertEqual(kopf.value as? String, "Geöffnet", id, file: file, line: line)
    }

    @MainActor private func zuklappen(_ id: String, _ app: XCUIApplication,
                                      file: StaticString = #filePath, line: UInt = #line) {
        let kopf = finde(id, app, file: file, line: line)
        XCTAssertEqual(kopf.value as? String, "Geöffnet", id, file: file, line: line)
        tippe(kopf, id, app, file: file, line: line)
        let zu = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == 'Geschlossen'"), object: kopf)
        XCTAssertEqual(XCTWaiter.wait(for: [zu], timeout: 8), .completed, id, file: file, line: line)
        XCTAssertEqual(kopf.value as? String, "Geschlossen", id, file: file, line: line)
    }

    @MainActor private func warteAufText(_ id: String, _ text: String, _ app: XCUIApplication,
                                         file: StaticString = #filePath, line: UInt = #line) {
        let ziel = finde(id, app, file: file, line: line)
        let neu = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label CONTAINS %@", text), object: ziel)
        XCTAssertEqual(XCTWaiter.wait(for: [neu], timeout: 8), .completed, id, file: file, line: line)
        XCTAssertTrue(ziel.label.contains(text), id, file: file, line: line)
    }

    @MainActor private func eingeben(_ id: String, _ text: String, _ app: XCUIApplication) {
        tippe(id, app)
        element(id, app).typeText(text)
    }

    @MainActor private func übungsweg(_ app: XCUIApplication) {
        tippe("lernreise-ziele", app)
        tippe("ziel-liste-ma-1-doppelt", app)
    }

    // Die Tasten können je nach Versuch die Plätze tauschen.
    @MainActor private func grundwahl(_ text: String, _ app: XCUIApplication) -> String {
        let erste = finde("grund-wahl-0", app)
        let id = erste.label == text ? "grund-wahl-0" : "grund-wahl-1"
        let wahl = id == "grund-wahl-0" ? erste : finde(id, app)
        XCTAssertEqual(wahl.label, text)
        tippe(wahl, id, app)
        XCTAssertTrue(finde(id, app).wait(for: \.isSelected, toEqual: true, timeout: 8))
        return id
    }

    @MainActor func testGrundWahlNachNeustartErstBestaetigenDannSelbstRechnen() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        let fenster = finde("ziel-frage", app).label
        XCTAssertTrue(fenster.contains("Fenster"))
        tippe("ziel-voruebung", app)
        XCTAssertTrue(finde("grund-beispiel", app).label.contains("Nuss"))
        let äpfel = finde("grund-frage", app).label
        XCTAssertTrue(äpfel.contains("Äpfel"))
        XCTAssertTrue(finde("grund-getrennt", app).label.contains("bleibt offen"))
        XCTAssertFalse(finde("grund-pruefen", app).isEnabled)
        let wahl = grundwahl("Vier und vier", app)
        XCTAssertFalse(element("grund-rueckmeldung", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("weiter-zuletzt", app)
        XCTAssertEqual(finde("grund-frage", app).label, äpfel)
        XCTAssertEqual(finde(wahl, app).label, "Vier und vier")
        XCTAssertTrue(finde(wahl, app).isSelected)
        XCTAssertFalse(element("grund-rueckmeldung", app).exists)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        tippe("grund-pruefen", app)
        XCTAssertTrue(finde("grund-rueckmeldung", app).label.contains("Das passt zur Vorübung"))
        XCTAssertFalse(element("grund-anders", app).exists)
        tippe("grund-zurueck", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("ziel-frage", app).label, fenster)
        XCTAssertFalse(finde("ziel-eingabe-pruefen", app).isEnabled)
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        eingeben("ziel-eingabe", "6", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("Eingabe passt"))
        XCTAssertFalse(element("ziel-voruebung-weg", app).exists)
        tippe("ziel-folge", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("springt"))
        XCTAssertFalse(element("grund-frage", app).exists)
    }

    @MainActor func testGrundFehlwahlZeigtZweitenWegTrotzRichtigerHauptantwort() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        tippe("ziel-voruebung", app)
        _ = grundwahl("Vier und drei", app)
        XCTAssertFalse(element("grund-anders", app).exists)
        tippe("grund-pruefen", app)
        XCTAssertTrue(finde("grund-rueckmeldung", app).label.contains("Vergleiche die beiden Antworten"))
        let weg = finde("grund-anders", app).label
        XCTAssertTrue(weg.contains("Fingerspitze"))
        tippe("grund-zurueck", app)
        XCTAssertFalse(finde("ziel-eingabe-pruefen", app).isEnabled)
        tippe("ziel-voruebung", app)
        XCTAssertEqual(finde("grund-anders", app).label, weg)
        XCTAssertFalse(element("grund-pruefen", app).exists)
        tippe("grund-zurueck", app)
        eingeben("ziel-eingabe", "6", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("Eingabe passt"))
        XCTAssertTrue(finde("ziel-grund", app).label.contains("Drei und drei"))
        XCTAssertEqual(finde("ziel-voruebung-weg", app).label, weg)
        tippe("ziel-folge", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("blau"))
        XCTAssertFalse(element("ziel-voruebung-weg", app).exists)
        XCTAssertFalse(element("grund-anders", app).exists)
    }

    @MainActor func testGrundFreiesProbierenVorUndNachFalscherZielantwort() {
        let app = start()
        übungsweg(app)
        tippe("ziel-grundlage", app)
        let frage = finde("grund-frage", app).label
        XCTAssertFalse(element("grund-getrennt", app).exists)
        _ = grundwahl("Vier und vier", app)
        tippe("grund-zeigen", app)
        XCTAssertTrue(finde("grund-anders", app).label.contains("Fingerspitze"))
        tippe("grund-schliessen", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        tippe("ziel-teil-üben", app)
        XCTAssertFalse(element("ziel-grundlage-nochmals", app).exists)
        eingeben("ziel-eingabe", "9", app)
        tippe("ziel-eingabe-pruefen", app)
        let ergebnis = finde("ziel-ergebnis", app).label
        XCTAssertTrue(ergebnis.contains("anderen Wert"))
        tippe("ziel-grundlage-nochmals", app)
        XCTAssertEqual(finde("grund-frage", app).label, frage)
        XCTAssertFalse(finde("grund-pruefen", app).isEnabled)
        XCTAssertFalse(element("grund-anders", app).exists)
        _ = grundwahl("Vier und vier", app)
        tippe("grund-pruefen", app)
        XCTAssertTrue(finde("grund-rueckmeldung", app).label.contains("Das passt zur Vorübung"))
        tippe("grund-zurueck", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("ziel-ergebnis", app).label, ergebnis)
        XCTAssertFalse(element("ziel-voruebung-weg", app).exists)
        tippe("probe-start-schritt", app)
        XCTAssertTrue(finde("probe-frage", app).label.contains("Nüsse"))
        XCTAssertFalse(finde("probe-pruefen", app).isEnabled)
    }

    @MainActor func testGrundKurzaufgabeUndNachlesenBeginnenMitLeererVoruebung() {
        let app = start()
        freieFrage(app)
        tippe("frei-start", app)
        XCTAssertFalse(element("frei-grundlage", app).exists)
        eingeben("frei-antwort", "1", app)
        tippe("frei-pruefen", app)
        let stand = finde("frei-stand", app).label
        tippe("frei-grundlage", app)
        let frage = finde("grund-frage", app).label
        XCTAssertTrue(frage.contains("Socken"))
        XCTAssertFalse(finde("grund-pruefen", app).isEnabled)
        _ = grundwahl("Eine Socke", app)
        tippe("grund-pruefen", app)
        XCTAssertTrue(finde("grund-anders", app).label.contains("Hände"))
        tippe("grund-zurueck", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("frei-stand", app).label, stand)
        XCTAssertFalse(element("frei-vergleich", app).exists)
        tippe("frei-lernen", app)
        let beispiel = finde("lernen-beispiel", app).label
        tippe("lernen-grundlage", app)
        XCTAssertEqual(finde("grund-frage", app).label, frage)
        XCTAssertFalse(finde("grund-pruefen", app).isEnabled)
        XCTAssertFalse(element("grund-anders", app).exists)
        XCTAssertFalse(element("grund-rueckmeldung", app).exists)
        _ = grundwahl("Zwei Socken", app)
        tippe("grund-schliessen", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("lernen-beispiel", app).label, beispiel)
        tippe("lernen-grundlage", app)
        XCTAssertFalse(finde("grund-pruefen", app).isEnabled)
    }

    @MainActor func testGrundModulhilfeAendertDieBestaetigteWahlNicht() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("pruefheft-start-mathematik", app)
        XCTAssertTrue(finde("lernreise-frage", app).label.contains("Dosen"))
        XCTAssertFalse(element("modul-grundlage", app).exists)
        XCTAssertEqual(finde("lernreise-wahl-1", app).label, "3")
        tippe("lernreise-wahl-1", app)
        tippe("lernreise-pruefen", app)
        let rückmeldung = finde("lernreise-feedback", app).label
        let schritt = finde("modul-pruefschritt", app).label
        XCTAssertTrue(schritt.contains("offenen Dosen"))
        tippe("modul-grundlage", app)
        XCTAssertTrue(finde("grund-frage", app).label.contains("Socken"))
        _ = grundwahl("Zwei Socken", app)
        tippe("grund-pruefen", app)
        XCTAssertTrue(finde("grund-rueckmeldung", app).label.contains("Das passt zur Vorübung"))
        tippe("grund-zurueck", app)
        XCTAssertTrue(element("grund-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("lernreise-feedback", app).label, rückmeldung)
        XCTAssertEqual(finde("modul-pruefschritt", app).label, schritt)
        XCTAssertFalse(element("modul-vergleich", app).exists)
        tippe("lernreise-weiter", app)
        XCTAssertTrue(element("modul-grundlage", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(finde("lernreise-pruefen", app).isEnabled)
    }

    @MainActor func testZusatzfrageMitAndererZahlTippUndNeustart() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        eingeben("ziel-eingabe", "9", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("probe-start-schritt", app)
        XCTAssertTrue(finde("probe-frage", app).label.contains("Nüsse"))
        XCTAssertFalse(element("probe-loesung-schritt", app).exists)
        eingeben("probe-text", "6 oder 12", app)
        tippe("probe-pruefen", app)
        XCTAssertTrue(finde("probe-offen", app).label.contains("keine eindeutige"))
        tippe("probe-tipp", app)
        XCTAssertTrue(finde("probe-hinweis", app).label.contains("rechte Seite"))
        tippe("probe-optionen", app)
        tippe("probe-wahl-0", app)
        tippe("probe-zur-tastatur", app)
        XCTAssertTrue(finde("probe-wechselhinweis", app).exists)
        XCTAssertFalse(element("probe-ergebnis-schritt", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-ziele", app)
        tippe("ziel-heute", app)
        tippe("probe-weiter", app)
        XCTAssertTrue(finde("probe-wechselhinweis", app).exists)
        XCTAssertTrue(finde("probe-hinweis", app).label.contains("rechte Seite"))
        XCTAssertFalse(element("probe-offen", app).exists)
        eingeben("probe-text", "6", app)
        tippe("probe-pruefen", app)
        XCTAssertTrue(finde("probe-ergebnis-schritt", app).label.contains("Eingabe passt hier."))
        XCTAssertTrue(finde("probe-loesung-schritt", app).label.contains("sechs"))
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("probe-start-wechsel", app)
        XCTAssertTrue(finde("probe-frage", app).label.contains("Echo"))
        XCTAssertFalse(element("probe-hinweis", app).exists)
        XCTAssertFalse(element("probe-loesung-wechsel", app).exists)
    }

    @MainActor func testZusatzfrageNachWahlMitGetrenntemRueckblick() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-einstieg", app)
        eingeben("ziel-eingabe", "9", app)
        tippe("ziel-eingabe-pruefen", app)
        tippe("ziel-folge", app)
        eingeben("ziel-eingabe", "6", app)
        tippe("ziel-eingabe-pruefen", app)
        tippe("ziel-uebersicht", app)
        tippe("probe-rueckblick-einstieg", app)
        XCTAssertTrue(finde("ziel-frueher", app).exists)
        XCTAssertFalse(element("ziel-folge", app).exists)
        tippe("probe-start-auftrag", app)
        tippe("probe-optionen", app)
        XCTAssertFalse(element("probe-text", app).exists)
        let links = finde("probe-wahl-0", app)
        tippe(links.label.contains("Noch einmal") ? "probe-wahl-0" : "probe-wahl-1", app)
        XCTAssertFalse(element("probe-loesung-auftrag", app).exists)
        tippe("probe-bestaetigen", app)
        XCTAssertTrue(finde("probe-ergebnis-auftrag", app).label.contains("passt hier."))
        XCTAssertTrue(finde("probe-loesung-auftrag", app).label.contains("Menge"))
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
    }

    @MainActor func testGoalSeparatesUnknownWordingFromNumberAndTransfersToNewProblem() {
        let app = start()
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("Fenster"))
        eingeben("ziel-eingabe", "6 oder 7", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-unsicher", app).label.contains("keine eindeutige"))
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        tippe("ziel-zurueck", app)
        tippe("ziel-teil-üben", app)
        eingeben("ziel-eingabe", "6", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("Eingabe passt"))
        XCTAssertTrue(finde("ziel-grund", app).label.contains("Drei und drei"))
        tippe("ziel-folge", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("springt"))
        XCTAssertFalse(element("ziel-grund", app).exists)
        XCTAssertFalse(element("ziel-hilfe-1", app).exists)
        eingeben("ziel-eingabe", "7", app)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("ziel-folge", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("blau"))
    }

    @MainActor func testGoalResumesAllOpenedHintsAndSeparatesNewAttempt() {
        let app = start()
        übungsweg(app)
        tippe("ziel-start", app)
        tippe("ziel-anders", app)
        XCTAssertTrue(finde("ziel-bild", app).exists)
        tippe("ziel-tipp", app)
        XCTAssertTrue(finde("ziel-hilfe-1", app).exists)
        tippe("ziel-tipp", app)
        XCTAssertTrue(finde("ziel-hilfe-2", app).label.contains("Lege zu jedem roten Stein"))
        tippe("ziel-optionen", app)
        XCTAssertTrue(finde("ziel-wahl-0", app).exists)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-ziele", app)
        tippe("ziel-heute", app)
        tippe("ziel-start", app)
        XCTAssertTrue(finde("ziel-bild", app).label.contains("Knöpfe"))
        XCTAssertTrue(finde("ziel-hilfe-2", app).exists)
        XCTAssertFalse(element("ziel-eingabe", app).exists)
        let erstes = finde("ziel-wahl-0", app)
        tippe(erstes.label == "2" ? "ziel-wahl-0" : "ziel-wahl-1", app)
        tippe("ziel-wahl-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("gewählte Antwort passt"))
        tippe("ziel-folge", app)
        XCTAssertTrue(finde("ziel-frage", app).label.contains("Fenster"))
        XCTAssertFalse(element("ziel-hilfe-2", app).exists)
        XCTAssertFalse(element("ziel-bild", app).exists)
        XCTAssertTrue(finde("ziel-eingabe", app).exists)
    }

    @MainActor func testTextaufgabeNachUebernahmeMitRollenUndHilfeFortsetzen() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-sach", app)
        tippe("sach-geschichte-k1-1a", app)
        tippe("sach-anfang-suchen", app)
        tippe("sach-modell-weg", app)
        XCTAssertTrue(finde("sach-meldung", app).label.contains("Prüfe"))
        XCTAssertFalse(element("sach-vergleich", app).exists)
        tippe("sach-modell-zusammen", app)
        eingeben("sach-links", "5", app)
        eingeben("sach-rechts", "4", app)
        tippe("sach-zuordnung", app)
        tippe("sach-bild", app)
        XCTAssertTrue(finde("sach-skizze", app).exists)
        tippe("sach-merken", app)
        XCTAssertTrue(finde("haus-sach-weiter", app).exists)
        tippe("haus-sichern", app)
        XCTAssertTrue(finde("haus-status", app).label.contains("gespeichert"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-oeffnen", app)
        tippe("haus-sach-weiter", app)
        XCTAssertTrue(finde("sach-skizze", app).exists)
        XCTAssertFalse(element("sach-vergleich", app).exists)
        tippe("sach-zeichen-Plus", app)
        eingeben("sach-zahl", "9", app)
        tippe("sach-pruefen", app)
        XCTAssertTrue(finde("sach-vergleich", app).wait(for: \.label, toEqual: "5 plus 4 gleich 9", timeout: 8))
        XCTAssertTrue(finde("sach-hilfen", app).label.contains("Rückfrage"))
        XCTAssertTrue(finde("sach-hilfen", app).label.contains("Bild"))
        tippe("sach-andere", app)
        let weiter = app.alerts.buttons["Weiter"]
        XCTAssertTrue(weiter.waitForExistence(timeout: 8))
        weiter.tap()
        XCTAssertTrue(finde("sach-anfang-suchen", app).exists)
        XCTAssertTrue(finde("sach-text", app).label.contains("Perlen"))
        XCTAssertFalse(element("sach-vergleich", app).exists)
    }

    @MainActor func testTermblattMitKommaUndNegativerKorrektur() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-terme", app)
        tippe("term-blatt-eingabe", app)
        for (i, zeichen) in "1,5−2".enumerated() {
            if i > 0 { tippe("wert-weiter", app) }
            tippe("wert-taste-" + String(zeichen), app)
            tippe("wert-bestaetigen", app)
        }
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("term-eingabe", app).value as? String, "1,5−2")
        XCTAssertFalse(element("term-direkt", app).exists)
        tippe("term-beginnen", app)
        tippe("term-direkt", app)
        tippe("term-blatt-antwort", app)
        tippe("wert-taste-−", app)
        tippe("wert-bestaetigen", app)
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        tippe("wert-weiter", app)
        wertZiffer(0, app)
        tippe("wert-trennen", app)
        wertZiffer(6, app)
        XCTAssertTrue(finde("wert-uebernehmen", app).exists)
        tippe("wert-taste-5", app)
        XCTAssertTrue(element("wert-uebernehmen", app).waitForNonExistence(timeout: 5))
        tippe("wert-bestaetigen", app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("term-antwort", app).value as? String, "−0,5")
        XCTAssertFalse(element("term-fertig", app).exists)
        tippe("term-pruefen", app)
        XCTAssertTrue(finde("term-fertig", app).label.hasSuffix("0 Komma fünf"))
    }

    @MainActor func testMehrteiligeRechnungMitFreiemMalSchritt() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-terme", app)
        tippe("term-bsp-folge", app)
        XCTAssertFalse(element("term-fertig", app).exists)
        eingeben("term-teilfeld", "3 * 4", app)
        tippe("term-waehlen", app)
        eingeben("term-antwort", "12", app)
        tippe("term-pruefen", app)
        tippe("term-weiter", app)
        tippe("term-direkt", app)
        eingeben("term-antwort", "14", app)
        tippe("term-pruefen", app)
        XCTAssertTrue(finde("term-fertig", app).label.contains("14"))
        tippe("term-ueben", app)
        XCTAssertTrue(finde("term-direkt", app).exists)
        XCTAssertFalse(element("term-fertig", app).exists)
    }

    @MainActor func testHomeworkSheetRequiresExplicitSavingOpeningAndDeletion() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        eingeben("haus-auftrag", "Nenne zwei Farben", app)
        tippe("haus-tastatur", app)
        tippe("haus-wort-nennen", app)
        tippe("haus-sichern", app)
        XCTAssertTrue(finde("haus-status", app).label.contains("gespeichert"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-hausaufgaben", app)
        XCTAssertTrue(finde("haus-oeffnen", app).exists)
        XCTAssertFalse(element("haus-probe", app).exists)
        tippe("haus-oeffnen", app)
        XCTAssertTrue(finde("haus-probe", app).exists)
        let feld = finde("haus-auftrag", app)
        XCTAssertEqual(feld.value as? String, "Nenne zwei Farben")
        tippe("haus-loeschen", app)
        let löschen = app.alerts.buttons["Blatt löschen"]
        XCTAssertTrue(löschen.waitForExistence(timeout: 7))
        löschen.tap()
        XCTAssertTrue(finde("haus-status-unten", app).label.contains("gelöscht"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-hausaufgaben", app)
        XCTAssertTrue(finde("haus-auftrag", app).exists)
        XCTAssertFalse(element("haus-oeffnen", app).exists)
        XCTAssertNotEqual(element("haus-auftrag", app).value as? String, "Nenne zwei Farben")
        eingeben("haus-auftrag", "Mond", app)
        tippe("haus-tastatur", app)
        tippe("haus-finden", app)
        tippe("haus-nachlesen", app)
        warteAufText("wissen-quelle", "NASA", app)
        XCTAssertFalse((finde("lernsuche-frage", app).value as? String ?? "").contains("Mond"))
        tippe("haus-zurueck", app)
        XCTAssertEqual(finde("haus-auftrag", app).value as? String, "Mond")
        XCTAssertFalse(element("haus-oeffnen", app).exists)

        tippe("haus-neu", app)
        let verwerfen = app.alerts.buttons["Änderungen verwerfen"]
        XCTAssertTrue(verwerfen.waitForExistence(timeout: 7))
        verwerfen.tap()
        let frage = "Wie teile ich?"
        eingeben("haus-auftrag", frage, app)
        tippe("haus-tastatur", app)
        tippe("haus-finden", app)
        warteAufText("haus-nachlesen", "Bedeutung wählen", app)
        tippe("haus-nachlesen", app)
        XCTAssertTrue(finde("lernsuche-wahl-bne-1-teilen-v1", app).exists)
        XCTAssertFalse(element("lernsuche-erklaerung", app).exists)
        tippe("lernsuche-wahl-informatik-3-vertiefung-datei-v1", app)
        warteAufText("lernsuche-erklaerung", "vertraute erwachsene Person", app)
        XCTAssertFalse((finde("lernsuche-frage", app).value as? String ?? "").contains(frage))
        tippe("haus-zurueck", app)
        XCTAssertEqual(finde("haus-auftrag", app).value as? String, frage)
        XCTAssertFalse(element("haus-oeffnen", app).exists)
    }

    @MainActor func testAssignmentVerbRetriesThenTransfersWithoutFirstAnswer() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        eingeben("haus-auftrag", "Nenne zwei Tiere", app)
        tippe("haus-tastatur", app)
        tippe("haus-wort-nennen", app)
        tippe("haus-probe", app)
        XCTAssertTrue(finde("auftrag-frage", app).label.contains("Papier"))
        tippe("auftrag-wahl-0", app)
        tippe("auftrag-pruefen", app)
        XCTAssertTrue(finde("auftrag-rueckmeldung", app).label.contains("noch einmal"))
        XCTAssertFalse(element("auftrag-weiter", app).exists)
        tippe("auftrag-wahl-1", app)
        tippe("auftrag-pruefen", app)
        tippe("auftrag-weiter", app)
        warteAufText("auftrag-frage", "gerade Zahlen", app)
        XCTAssertTrue(element("auftrag-rueckmeldung", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(finde("auftrag-frage", app).label.contains("gerade Zahlen"))
        XCTAssertFalse(element("auftrag-rueckmeldung", app).exists)
        XCTAssertFalse(finde("auftrag-pruefen", app).isEnabled)
        tippe("auftrag-wahl-1", app)
        tippe("auftrag-pruefen", app)
        tippe("auftrag-zurueck", app)
        XCTAssertTrue(finde("haus-probe", app).exists)
    }

    @MainActor func testCompensatedSubtractionAndReverseCheck() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-zahlen", app)
        tippe("zahlhilfe-bsp-minus", app)
        tippe("zahlhilfe-runden", app)
        for wert in ["6151", "34", "6185"] {
            eingeben("zahlhilfe-wert", wert, app)
            tippe("zahlhilfe-pruefen", app)
            tippe("zahlhilfe-weiter", app)
        }
        let probe = finde("zahlhilfe-probe", app)
        XCTAssertTrue(probe.label.contains("6'185 + 2'966 = 9'151"))
        tippe("zahlhilfe-folge", app)
        XCTAssertTrue(probe.waitForNonExistence(timeout: 6))
    }

    @MainActor private func wertZiffer(_ ziffer: Int, _ app: XCUIApplication) {
        tippe("wert-taste-\(ziffer)", app)
        tippe("wert-bestaetigen", app)
    }

    @MainActor func testZielblattOhneLesefunktionMitGetrennterRueckfrage() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft", "--uitest-ohne-erkennung"]
        app.launch()
        tippe("station-lernreise", app)
        übungsweg(app)
        tippe("ziel-teil-üben", app)
        tippe("ziel-blatt", app)
        XCTAssertTrue(finde("wert-stift", app).exists)
        XCTAssertFalse(element("wert-lesen", app).exists)
        wertZiffer(9, app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("ziel-eingabe", app).value as? String, "9")
        XCTAssertFalse(element("ziel-ergebnis", app).exists)
        tippe("ziel-eingabe-pruefen", app)
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
        tippe("probe-start-schritt", app)
        tippe("probe-blatt", app)
        XCTAssertFalse(finde("wert-bestaetigen", app).isEnabled)
        XCTAssertFalse(element("wert-lesen", app).exists)
        wertZiffer(6, app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("probe-text", app).value as? String, "6")
        XCTAssertFalse(element("probe-ergebnis-schritt", app).exists)
        tippe("probe-pruefen", app)
        XCTAssertTrue(finde("probe-ergebnis-schritt", app).label.contains("Schreibblatt passt hier."))
        XCTAssertTrue(finde("ziel-ergebnis", app).label.contains("anderen Wert"))
    }

    @MainActor func testMessblattUhrAbbrechenUndMinutenKorrigieren() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-messen", app)
        tippe("mess-beispiel", app)
        tippe("mess-blatt-eins", app)
        wertZiffer(1, app)
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        tippe("wert-schliessen", app)
        XCTAssertTrue(element("wert-schliessen", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(element("wert-bestaetigen", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("mess-eins", app).value as? String, "23:45")
        XCTAssertEqual(finde("mess-zwei", app).value as? String, "00:20")

        tippe("mess-blatt-zwei", app)
        XCTAssertFalse(finde("wert-bestaetigen", app).isEnabled)
        wertZiffer(0, app)
        tippe("wert-weiter", app)
        wertZiffer(0, app)
        tippe("wert-trennen", app)
        wertZiffer(6, app)
        tippe("wert-weiter", app)
        wertZiffer(0, app)
        // 00:60 darf weder als 01:00 noch als unvollständige Uhrzeit ins Feld.
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        tippe("wert-feld-2", app)
        wertZiffer(1, app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("mess-zwei", app).value as? String, "00:10")
        XCTAssertEqual(finde("mess-eins", app).value as? String, "23:45")
        tippe("mess-start", app)
        tippe("mess-direkt", app)
        tippe("mess-blatt-antwort", app)
        XCTAssertFalse(element("wert-trennen", app).exists)
        wertZiffer(2, app)
        tippe("wert-weiter", app)
        wertZiffer(5, app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("mess-antwort", app).value as? String, "25")
        XCTAssertFalse(element("mess-status", app).exists)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("25 min passt zu diesem Schritt."))
    }

    @MainActor func testMessblattGeldErstNachKorrekturUndPruefung() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-messen", app)
        tippe("mess-art", app)
        let wechsel = app.buttons["Rückgeld oder Fehlbetrag"]
        XCTAssertTrue(wechsel.waitForExistence(timeout: 8))
        wechsel.tap()
        tippe("mess-beispiel", app)
        tippe("mess-start", app)
        tippe("mess-direkt", app)
        tippe("mess-blatt-antwort", app)
        tippe("wert-taste-6", app)
        let bestätigen = finde("wert-bestaetigen", app)
        XCTAssertTrue(freilegen(bestätigen, "wert-bestaetigen", app))
        tippe(bestätigen, "wert-bestaetigen", app)
        let feld = finde("wert-feld-0", app)
        let gesetzt = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == 'Bestätigt'"), object: feld)
        XCTAssertEqual(XCTWaiter.wait(for: [gesetzt], timeout: 8), .completed)
        XCTAssertEqual(finde("wert-folge", app).label, "6")
        tippe("wert-trennen", app)
        wertZiffer(2, app)
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        tippe("wert-weiter", app)
        wertZiffer(6, app)
        let übernehmen = finde("wert-uebernehmen", app)
        XCTAssertTrue(finde("wert-folge", app).exists)
        tippe("wert-leeren", app)
        XCTAssertTrue(übernehmen.waitForNonExistence(timeout: 5))
        tippe("wert-taste-5", app)
        XCTAssertFalse(übernehmen.exists)
        tippe("wert-bestaetigen", app)
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("mess-antwort", app).value as? String, "6.25")
        XCTAssertFalse(element("mess-status", app).exists)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("Wähle einen Satz"))
        XCTAssertFalse(element("mess-weiter", app).exists)
        tippe("mess-satz-zurück", app)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("Ich bekomme Geld zurück."))
    }

    @MainActor func testMessblattMassVomFingerZurTaste() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-messen", app)
        tippe("mess-art", app)
        let länge = app.buttons["Längen umrechnen"]
        XCTAssertTrue(länge.waitForExistence(timeout: 8))
        länge.tap()
        tippe("mess-blatt-eins", app)
        let stift = finde("wert-stift", app)
        let lesen = finde("wert-lesen", app)
        XCTAssertFalse(lesen.isEnabled)
        XCTAssertTrue(freilegen(stift, "wert-stift", app))
        let oben = stift.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        let unten = stift.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        tippe("wert-lesen", app)
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        wertZiffer(2, app)
        tippe("wert-trennen", app)
        XCTAssertTrue(lesen.wait(for: \.isEnabled, toEqual: false, timeout: 5))
        wertZiffer(5, app)
        tippe("wert-feld-0", app)
        XCTAssertTrue(lesen.wait(for: \.isEnabled, toEqual: true, timeout: 5))
        tippe("wert-uebernehmen", app)
        XCTAssertEqual(finde("mess-eins", app).value as? String, "2,5")
        tippe("mess-start", app)
        tippe("mess-direkt", app)
        eingeben("mess-antwort", "250", app)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("250 cm passt zu diesem Schritt."))
    }

    @MainActor func testRightAmountAloneDoesNotSettleChangeDirection() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-messen", app)
        tippe("mess-art", app)
        let wechsel = app.buttons["Rückgeld oder Fehlbetrag"]
        XCTAssertTrue(wechsel.waitForExistence(timeout: 8))
        wechsel.tap()
        tippe("mess-beispiel", app)
        tippe("mess-start", app)
        tippe("mess-direkt", app)
        eingeben("mess-antwort", "6.25", app)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("Wähle einen Satz"))
        XCTAssertFalse(element("mess-weiter", app).exists)
        tippe("mess-satz-fehlt", app)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("Etwas fehlt nur dann"))
        XCTAssertFalse(element("mess-weiter", app).exists)
        tippe("mess-satz-zurück", app)
        tippe("mess-pruefen", app)
        XCTAssertTrue(finde("mess-status", app).label.contains("Ich bekomme Geld zurück."))
        tippe("mess-weiter", app)
        tippe("mess-direkt", app)
        XCTAssertFalse(element("mess-status", app).exists)
    }

    @MainActor func testTimeAcrossMidnightAndIndependentFollowup() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-messen", app)
        tippe("mess-beispiel", app)
        tippe("mess-start", app)
        tippe("mess-direkt", app)
        eingeben("mess-antwort", "35", app)
        tippe("mess-pruefen", app)
        let status = finde("mess-status", app)
        XCTAssertTrue(status.label.contains("35 min passt zu diesem Schritt."))
        tippe("mess-weiter", app)
        XCTAssertTrue(status.waitForNonExistence(timeout: 6))
        XCTAssertTrue(finde("mess-frage", app).exists)
    }

    @MainActor func testOpinionAloneAndRepeatedReasonDoNotCountAsProof() {
        let app = start()
        tippe("lernreise-hausaufgaben", app)
        tippe("haus-argument", app)
        eingeben("argument-meinung", "Wir wollen Ruhe.", app)
        tippe("argument-pruefen", app)
        XCTAssertTrue(finde("argument-hinweis-grund", app).label.contains("Was spricht dafür?"))
        tippe("argument-merken", app)
        eingeben("argument-grund", "Wir wollen Ruhe.", app)
        tippe("argument-pruefen", app)
        XCTAssertTrue(finde("argument-hinweis-grund", app).label.contains("Die Wörter stehen in derselben Reihenfolge"))
        XCTAssertEqual(finde("argument-vergleich-grund", app).label, "Neu")
        tippe("argument-weiter", app)
        XCTAssertFalse(element("argument-vergleich-grund", app).exists)
        tippe("argument-zurueck", app)
        XCTAssertEqual(finde("argument-vergleich-grund", app).label, "Neu")
    }

    @MainActor func testRhythmGridSeparatesPatternFromTiming() {
        let app = start()
        praxis("musik", 1, app)
        tippe("puls-legen", app)
        for art in ["stark", "leicht", "stark", "leicht"] { tippe("puls-" + art, app) }
        tippe("puls-pruefen", app)
        let vergleich = element("puls-vergleich", app)
        XCTAssertTrue(vergleich.waitForExistence(timeout: 8))
        XCTAssertTrue(vergleich.label.contains("Die Abstände passen."))
        XCTAssertTrue(vergleich.label.contains("Die Betonungen passen."))
        XCTAssertTrue(vergleich.label.contains("keine Zeitmessung"))
        tippe("puls-weiter", app)
        XCTAssertTrue(vergleich.waitForNonExistence(timeout: 8))
    }

    @MainActor func testWorkshopDateSurvivesRelaunchAndCanBeRemoved() {
        let app = start()
        let id = "deutsch-1-tor-forschen-v1"
        tippe("lernreise-termine", app)
        tippe("termine-wahl-" + id, app)
        let morgen = app.buttons["In 24 Stunden"]
        XCTAssertTrue(morgen.waitForExistence(timeout: 8))
        morgen.tap()
        let datum = element("termine-datum-" + id, app)
        XCTAssertTrue(datum.waitForExistence(timeout: 8))
        XCTAssertTrue(datum.label.contains("Wiederholen ab"))
        let wann = datum.label
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-termine", app)
        XCTAssertTrue(datum.waitForExistence(timeout: 8))
        XCTAssertEqual(datum.label, wann)
        tippe("termine-wahl-" + id, app)
        let weg = app.buttons["Von der Liste nehmen"]
        XCTAssertTrue(weg.waitForExistence(timeout: 8))
        weg.tap()
        XCTAssertTrue(datum.waitForNonExistence(timeout: 8))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-termine", app)
        XCTAssertTrue(element("termine-start-" + id, app).waitForExistence(timeout: 8))
        XCTAssertFalse(datum.exists)
    }

    @MainActor func testThreeShapesAndNextBlankCanvas() {
        let app = start()
        praxis("gestalten", 1, app)
        let auftrag = element("bild-auftrag", app)
        XCTAssertTrue(auftrag.waitForExistence(timeout: 8))
        let vorher = auftrag.label
        for i in 0..<3 { tippe("bild-feld-\(i)", app) }
        tippe("bild-pruefen", app)
        let vergleich = element("bild-ergebnis", app)
        XCTAssertTrue(vergleich.waitForExistence(timeout: 8))
        XCTAssertTrue(vergleich.label.contains("Drei gleiche Formen"))
        tippe("bild-weiter", app)
        XCTAssertTrue(vergleich.waitForNonExistence(timeout: 8))
        XCTAssertTrue(auftrag.waitForExistence(timeout: 8))
        XCTAssertNotEqual(auftrag.label, vorher)
        for i in 0..<16 {
            XCTAssertEqual(finde("bild-feld-\(i)", app).value as? String, "Leer", "Feld \(i)")
        }
        XCTAssertFalse(finde("bild-rueckgaengig", app).isEnabled)
        fachprobe(app, "gestalten", 6, "beleg")
        let mond = finde("werkstatt-mond", app)
        XCTAssertTrue((mond.value as? String ?? "").contains("Noch offen"))
        tippe("lernen-weiter", app)
        tippe("werkstatt-0-1", app)
        let pfeile = finde("werkstatt-pfeile", app).value as? String ?? ""
        XCTAssertTrue(pfeile.contains("breiter") && pfeile.contains("Noch offen"))
        XCTAssertFalse(finde("werkstatt-pruefen", app).isEnabled)
        tippe("praxisweg-versuchen", app)
        XCTAssertTrue(finde("praxisweg-text-versuchen-1", app).label.contains("Wegpfeil"))
        XCTAssertFalse(element("praxisweg-text-vergleichen-0", app).exists)
        tippe("praxisweg-vergleichen", app)
        XCTAssertTrue(finde("praxisweg-text-vergleichen-0", app).label.contains("Pfeilspitze"))
        tippe("praxisweg-anders", app)
        XCTAssertTrue(finde("praxisweg-text-anders-0", app).label.contains("Papierstreifen"))
        XCTAssertFalse(element("praxisweg-text-vergleichen-0", app).exists)
        XCTAssertFalse(finde("werkstatt-pruefen", app).isEnabled)
    }

    @MainActor func testSameEnvelopeWithAChangedPlan() {
        let app = start()
        praxis("technik", 2, app)
        tippe("bau-feld-0-1", app)
        tippe("bau-feld-1-0", app)
        tippe("bau-pruefen", app)
        let bericht = element("bau-ergebnis", app)
        XCTAssertTrue(bericht.waitForExistence(timeout: 8))
        XCTAssertTrue(bericht.label.contains("Karte bleibt"))
        tippe("bau-ueberarbeiten", app)
        tippe("bau-feld-0-2", app)
        tippe("bau-pruefen", app)
        let änderung = element("bau-aenderung", app)
        XCTAssertTrue(änderung.waitForExistence(timeout: 8))
        XCTAssertTrue(änderung.label.contains("Boden"))
        XCTAssertTrue(bericht.label.contains("Karte bleibt"))
        tippe("bau-weiter", app)
        XCTAssertTrue(bericht.waitForNonExistence(timeout: 8))
        XCTAssertFalse(änderung.exists)
    }

    @MainActor func testSportPlanAndOptionalReportStaySeparate() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-hand.tap", app)
        tippe("lernsuche-sport-1-praxisweg-v1", app)
        for i in [0, 1, 0, 0] { tippe("sportplan-wahl-\(i)", app) }
        tippe("sportplan-pruefen", app)
        let text = element("sportplan-antwort", app)
        XCTAssertTrue(text.waitForExistence(timeout: 8))
        XCTAssertTrue(text.label.contains("Schritt 4"))
        XCTAssertFalse(element("sportplan-gemacht", app).exists)
        tippe("sportplan-verbessern", app)
        tippe("sportplan-wahl-1", app)
        tippe("sportplan-pruefen", app)
        XCTAssertTrue(text.waitForExistence(timeout: 8))
        XCTAssertTrue(text.label.contains("Höhe nach jedem Bild"))
        tippe("sportplan-gemacht", app)
        tippe("sportplan-weiter", app)
        for i in [1, 1, 0, 0] { tippe("sportplan-wahl-\(i)", app) }
        tippe("sportplan-pruefen", app)
        tippe("sportplan-weiter", app)
        let grenze = element("sportplan-grenze", app)
        XCTAssertTrue(grenze.waitForExistence(timeout: 8))
        XCTAssertTrue(grenze.label.contains("keine Bewegung"))
        XCTAssertTrue(app.staticTexts["Deine Angabe · Ausprobiert"].exists)
        XCTAssertTrue(app.staticTexts["Deine Angabe · Keine Angabe"].exists)
        fachprobe(app, "sport", 3, "staffel")
        tippe("werkstatt-0-1", app)
        tippe("werkstatt-1-0", app)
        let bahn = finde("werkstatt-staffel", app).value as? String ?? ""
        XCTAssertTrue(bahn.contains("im gelben Feld") && bahn.contains("nach rechts"))
        tippe("lernen-weiter", app)
        let kurve = finde("werkstatt-staffel", app).value as? String ?? ""
        XCTAssertTrue(kurve.contains("hinter der Kurve") && kurve.contains("noch offen"))
        XCTAssertFalse(finde("werkstatt-pruefen", app).isEnabled)
        fachprobe(app, "sport", 4, "beobachtung")
        tippe("werkstatt-0-1", app)
        tippe("werkstatt-1-0", app)
        XCTAssertTrue((finde("werkstatt-schritte", app).value as? String ?? "").contains("wieder am Start"))
        tippe("lernen-weiter", app)
        let tanz = finde("werkstatt-tanzbilder", app).value as? String ?? ""
        XCTAssertTrue(tanz.contains("aufrecht nach rechts") && tanz.contains("tief in den Knien nach rechts"))
        tippe("praxisweg-versuchen", app)
        XCTAssertTrue(finde("praxisweg-text-versuchen-0", app).label.contains("erwachsenen Person"))
        tippe("praxisweg-verändern", app)
        XCTAssertTrue(finde("praxisweg-text-verändern-1", app).label.contains("zurück"))
        XCTAssertFalse(element("praxisweg-text-vergleichen-0", app).exists)
    }

    @MainActor func testEnglishMessageSeparatesReadingHelpAndTheNextAttempt() {
        let app = start()
        tippe("lernreise-klasse", app)
        let dritte = app.buttons["3. Klasse"]
        XCTAssertTrue(dritte.waitForExistence(timeout: 8))
        dritte.tap()
        warteAufText("lernreise-sprachen", "Englisch", app)
        XCTAssertEqual(finde("lernreise-sprachen", app).value as? String, "Luzern · 3. Klasse")
        XCTAssertTrue(element("lernreise-profilwechsel", app).waitForNonExistence(timeout: 8))
        tippe("lernreise-material", app)
        tippe("lernen-fach-englisch", app)
        tippe("lernen-post-englisch-3-post-v1", app)

        let lesen = element("post-lesefassung", app)
        let prüfen = element("post-vergleichen", app)
        XCTAssertTrue(prüfen.waitForExistence(timeout: 8))
        XCTAssertFalse(prüfen.isEnabled)
        XCTAssertFalse(lesen.exists)
        tippe("post-mitlesen", app)
        XCTAssertTrue(lesen.waitForExistence(timeout: 8))
        XCTAssertTrue(lesen.label.contains("red bag"))
        XCTAssertTrue(element("post-zugang", app).label.contains("Lesefassung geöffnet"))
        tippe("post-eingabe", app)
        element("post-eingabe", app).typeText("blaues Buch und rote Tasche")
        tippe("post-vergleichen", app)
        let antwort = element("post-antwort", app)
        XCTAssertTrue(antwort.waitForExistence(timeout: 8))
        XCTAssertTrue(antwort.label.contains("gibt die gesuchten Angaben wieder"))
        tippe("post-tipp", app)
        let tipp = app.staticTexts["Suche die zwei Namen für Dinge."]
        XCTAssertTrue(tipp.waitForExistence(timeout: 8))
        XCTAssertFalse(element("post-muster", app).exists)
        tippe("post-weiter", app)

        XCTAssertTrue(antwort.waitForNonExistence(timeout: 8))
        XCTAssertFalse(prüfen.isEnabled)
        XCTAssertFalse(tipp.exists)
        XCTAssertFalse(lesen.exists)
        tippe("post-mitlesen", app)
        XCTAssertTrue(lesen.waitForExistence(timeout: 8))
        XCTAssertTrue(lesen.label.contains("green pencil"))
        XCTAssertFalse(lesen.label.contains("red bag"))
        XCTAssertFalse(element("post-weiter", app).exists)
    }

    @MainActor func testStoryInvestigationSeparatesFirstGuessReasonAndNewScene() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("forschen-deutsch-1-tor-forschen-v1", app)
        tippe("vermuten-0", app)
        let antwort = element("forschen-rueckmeldung", app)
        XCTAssertFalse(antwort.exists)
        tippe("forschen-aufdecken", app)
        tippe("deuten-1", app)
        XCTAssertFalse(antwort.exists)
        tippe("begruenden-2", app)
        tippe("forschen-vergleichen", app)
        XCTAssertTrue(antwort.waitForExistence(timeout: 8))
        XCTAssertTrue(antwort.label.contains("Deine Idee und der gewählte Grund passen"))
        let spur = element("forschen-spur", app)
        XCTAssertTrue(spur.waitForExistence(timeout: 8))
        XCTAssertTrue(spur.label.contains("eine andere Idee gewählt"))
        XCTAssertTrue(spur.label.contains("Die Erklärung war noch zu"))
        let folge = element("forschen-folgegrund", app)
        XCTAssertFalse(folge.exists)
        tippe("forschen-weiter", app)
        XCTAssertTrue(element("folgen-0", app).waitForExistence(timeout: 8))
        XCTAssertFalse(folge.exists)
        tippe("folgen-0", app)
        XCTAssertTrue(folge.waitForExistence(timeout: 8))
        XCTAssertTrue(folge.label.contains("Zauberstab"))
    }

    @MainActor func testStoryNeedsTwoDifferentIdeasBeforeItsNewCase() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-person.2.fill", app)
        tippe("lernsuche-bne-1-rollen-geschichte", app)
        XCTAssertFalse(element("geschichte-beispiel", app).exists)
        tippe("geschichte-weg-1", app)
        tippe("geschichte-nochmal", app)
        tippe("geschichte-weg-1", app)
        XCTAssertFalse(element("geschichte-transfer", app).exists)
        tippe("geschichte-nochmal", app)
        tippe("geschichte-weg-0", app)
        XCTAssertEqual(app.state, .runningForeground, "Die App muss nach der zweiten Idee geöffnet bleiben")
        XCTAssertTrue(finde("geschichte-transfer", app).exists)
        warteAufText("geschichte-wirkung", "Der Bub wartet", app)
        warteAufText("geschichte-wirkung", "Wir spielen beide Lieder", app)
        let wirkung = app.staticTexts["geschichte-wirkung"]
        XCTAssertTrue(wirkung.waitForExistence(timeout: 8))
        XCTAssertTrue(wirkung.label.contains("Der Bub wartet"))
        XCTAssertTrue(wirkung.label.contains("Wir spielen beide Lieder"))
        tippe("geschichte-transfer", app)
        XCTAssertFalse(element("geschichte-beispiel", app).exists)
        tippe("geschichte-vergleichen", app)
        let muster = app.staticTexts["geschichte-beispiel"]
        XCTAssertTrue(muster.waitForExistence(timeout: 8))
        XCTAssertTrue(muster.label.contains("Beide dürfen brüllen."))
        tippe("geschichte-neu", app)
        XCTAssertTrue(element("geschichte-weg-0", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("geschichte-beispiel", app).exists)
        XCTAssertFalse(element("geschichte-transfer", app).exists)
    }

    @MainActor func testLektionscheckMitEigenerAngabeUndVerdecktemTippNachNeustart() {
        let app = start()
        XCTAssertFalse(element("lektionscheck-liste", app).exists)
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("lernen-thema-deutsch-1-reim-v1", app)
        tippe("lernen-weiter", app)
        tippe("lernen-hilfe", app)
        XCTAssertTrue(element("lernen-hilfe-1", app).waitForExistence(timeout: 8))
        tippe("lernen-weiter", app)
        XCTAssertTrue(element("lernen-selbst", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("lektionscheck-schritt", app).exists)
        tippe("lernen-vergleichen", app)
        tippe("lektionscheck-schritt", app)
        XCTAssertTrue(finde("lektionscheck-schritt", app).isSelected)
        XCTAssertFalse(element("lektionscheck-gespeichert", app).exists)
        tippe("lektionscheck-speichern", app)
        XCTAssertTrue(finde("lektionscheck-gespeichert", app).label.contains("Schritt"))
        tippe("lektionscheck-erneut", app)
        XCTAssertFalse(element("lektionscheck-speichern", app).exists)
        XCTAssertFalse(finde("lektionscheck-schritt", app).isSelected)
        tippe("lektionscheck-beispiel", app)
        tippe("lektionscheck-speichern", app)
        warteAufText("lektionscheck-gespeichert", "unsicher", app)
        tippe("lektionscheck-erneut", app)
        tippe("lektionscheck-schritt", app)
        tippe("lektionscheck-speichern", app)
        XCTAssertTrue(finde("lektionscheck-gespeichert", app).label.contains("Schritt"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lektionscheck-liste", app)
        tippe("lektionscheck-start-deutsch-1-reim-v1", app)
        XCTAssertTrue(element("lernen-versuch", app).waitForExistence(timeout: 10))
        XCTAssertFalse(element("lernen-hilfe-1", app).exists)
        XCTAssertFalse(element("lernen-vergleich", app).exists)
        XCTAssertFalse(element("lektionscheck-gespeichert", app).exists)
        tippe("lernen-schliessen", app)
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-deutsch", app)
        aufklappen("pruefheft-abschnitt-deutsch-1-laute-zusatz", app)
        tippe("pruefheft-lektion-deutsch-1-reim-v1", app)
        XCTAssertTrue(finde("lernen-versuch", app).exists)
        XCTAssertFalse(element("lernen-hilfe-1", app).exists)
        XCTAssertFalse(element("lernen-vergleich", app).exists)
    }

    @MainActor func testLearnFromLibraryBeforeStartingARound() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("lernen-thema-deutsch-1-reim-v1", app)
        XCTAssertTrue(element("lernen-beispiel", app).waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["lernen-titel"].label.contains("Maus"))
        XCTAssertFalse(element("lernen-hilfe-3", app).exists)
        XCTAssertFalse(element("lernen-vergleich", app).exists)
        tippe("lernen-weiter", app)
        for nummer in 1...3 {
            let hilfe = element("lernen-hilfe-\(nummer)", app)
            XCTAssertFalse(hilfe.exists)
            tippe("lernen-hilfe", app)
            XCTAssertTrue(hilfe.waitForExistence(timeout: 8))
        }
        tippe("lernen-weiter", app)
        XCTAssertTrue(element("lernen-selbst", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("lernen-vergleich", app).exists)
        tippe("lernen-vergleichen", app)
        XCTAssertTrue(element("lernen-vergleich", app).waitForExistence(timeout: 8))
        tippe("lernen-vergleichen", app)
        XCTAssertTrue(element("lernen-vergleich", app).waitForNonExistence(timeout: 8))
        tippe("lernen-schliessen", app)
        XCTAssertTrue(app.buttons["lernreise-material"].waitForExistence(timeout: 8))
    }

    @MainActor func testWritingProbeHidesItsModelAndChecksTheEnteredOrder() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("lernen-thema-deutsch-1-laute-zusatz", app)
        tippe("lernen-teil-2", app)
        tippe("schreibprobe-oeffnen", app)
        XCTAssertTrue(element("schreibprobe-frage", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("schreibprobe-muster", app).exists)
        tippe("schreibprobe-text", app)
        let feld = element("schreibprobe-text", app)
        feld.typeText("SF")
        XCTAssertEqual(feld.value as? String, "SF")
        tippe("schreibprobe-pruefen", app)
        let antwort = element("schreibprobe-antwort", app)
        XCTAssertTrue(antwort.waitForExistence(timeout: 8))
        XCTAssertTrue(antwort.label.contains("vertauscht"))
        XCTAssertTrue(antwort.isHittable)
        XCTAssertFalse(element("schreibprobe-muster", app).exists)
        tippe("schreibprobe-text", app)
        feld.typeText("F")
        XCTAssertTrue(antwort.waitForNonExistence(timeout: 8))
        tippe("schreibprobe-mustertaste", app)
        XCTAssertTrue(element("schreibprobe-muster", app).waitForExistence(timeout: 8))
        XCTAssertEqual(element("schreibprobe-muster", app).label, "FS")
    }

    @MainActor func testSkippingModuleQuestionDoesNotSubmitOrLeakTheTip() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("pruefheft-start-mathematik", app)
        tippe("lernreise-wahl-1", app)
        tippe("lernreise-tipp", app)
        tippe("modul-auslassen", app)
        XCTAssertTrue(element("lernreise-hilfe", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("lernreise-wahl-1", app).isSelected)
        XCTAssertFalse(element("lernreise-pruefen", app).isEnabled)
        tippe("lernreise-wahl-1", app)
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(element("modul-anschluss", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("modul-auslassen", app).exists)
        tippe("lernreise-weiter", app)
        let stand = element("modul-anzahl", app)
        XCTAssertTrue(stand.waitForExistence(timeout: 8))
        XCTAssertEqual(stand.label, "Übersprungen · 1. Bestätigte Antworten · 1.")
    }

    @MainActor func testOpenNumberSheetDoesNotChooseTheStrategy() {
        let app = start()
        tippe("legeweg-vorschlag", app)
        tippe("legeweg-blatt", app)
        tippe("zeichen-taste-1", app)
        tippe("zeichen-bestaetigen", app)
        tippe("zeichen-weiter", app)
        tippe("zeichen-taste-5", app)
        tippe("zeichen-bestaetigen", app)
        tippe("zeichen-zahl-uebernehmen", app)
        XCTAssertTrue(element("legeweg-zahl", app).waitForExistence(timeout: 8))
        XCTAssertEqual(element("legeweg-zahl", app).value as? String, "15")
        XCTAssertFalse(element("legeweg-ergebnis", app).exists)
        tippe("legeweg-bestaetigen", app)
        let zeile = element("legeweg-ergebnis", app)
        XCTAssertTrue(zeile.waitForExistence(timeout: 8))
        XCTAssertTrue(zeile.label.contains("Deine Zahl stimmt"))
        XCTAssertTrue(zeile.label.contains("zeigen"))
        XCTAssertFalse(zeile.label.contains("zehn"))
        tippe("legeweg-schliessen", app)
        tippe("legeweg-vorschlag", app)
        let frage = element("legeweg-frage", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        XCTAssertTrue(frage.label.contains("9 und 6"))
        XCTAssertFalse(element("legeweg-bestaetigen", app).isEnabled)
        XCTAssertFalse(element("legeweg-demo", app).exists)
    }

    @MainActor func testTwoSevensAndOneRemainDifferentFromTheModel() {
        let app = start()
        tippe("legeweg-vorschlag", app)
        tippe("legeweg-mengen", app)
        tippe("legeweg-daneben", app)
        tippe("legeweg-vormachen", app)
        XCTAssertTrue(element("legeweg-demo", app).waitForExistence(timeout: 8))
        tippe("legeweg-bestaetigen", app)
        let zeile = element("legeweg-ergebnis", app)
        XCTAssertTrue(zeile.waitForExistence(timeout: 8))
        XCTAssertTrue(zeile.label.contains("Zweimal 7 und noch 1"))
        XCTAssertFalse(zeile.label.contains("Deine Zahl stimmt"))
        XCTAssertFalse(element("lernreise-legebericht", app).exists)
    }

    @MainActor func testModuleKeepsItsChoiceAndSeparateFollowUpAcrossPause() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-mathematik", app)
        tippe("pruefheft-start-mathematik", app)
        let frage = element("lernreise-frage", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        let text = frage.label
        XCTAssertFalse(element("modul-anschluss", app).exists)
        tippe("lernreise-wahl-1", app)
        tippe("lernreise-tipp", app)
        tippe("lernreise-pausieren", app)
        tippe("lernreise-pause-1", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        XCTAssertEqual(frage.label, text)
        XCTAssertTrue(element("lernreise-hilfe", app).waitForExistence(timeout: 8))
        XCTAssertTrue(element("lernreise-wahl-1", app).isSelected)
        tippe("lernreise-pruefen", app)
        XCTAssertTrue(element("modul-anschluss", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("modul-vergleich", app).exists)
        tippe("modul-vergleichen", app)
        XCTAssertTrue(element("modul-vergleich", app).waitForExistence(timeout: 8))
        tippe("lernreise-weiter", app)
        XCTAssertTrue(element("modul-vergleich", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(element("lernreise-pruefen", app).waitForExistence(timeout: 8))
        XCTAssertNotEqual(frage.label, text)
        XCTAssertFalse(element("lernreise-hilfe", app).exists)
        XCTAssertFalse(element("lernreise-pruefen", app).isEnabled)
        let zweite = frage.label
        tippe("lernreise-pausieren", app)
        aufklappen("rueckblick-oeffnen", app)
        let pause = "rueckblick-Luzern-1-modulpause-1"
        XCTAssertTrue(finde(pause, app).label.contains("Frage 2 von 2"))
        tippe(pause, app)
        XCTAssertEqual(finde("lernreise-frage", app).label, zweite)
        XCTAssertFalse(element("modul-vergleich", app).exists)
    }

    @MainActor func testChapterKeepsPlaybackStartSeparateFromReadingAndSelfReport() {
        let app = start()
        let id = "musik-1-praxis-v1"
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-musik", app)
        tippe("pruefheft-kapitel-" + id, app)
        XCTAssertFalse(element("transfer-tonstatus", app).exists)
        tippe("transfer-klang", app)
        let status = element("transfer-tonstatus", app)
        XCTAssertTrue(status.waitForExistence(timeout: 12))
        XCTAssertEqual(status.label, "Ton gestartet")
        let stopp = element("transfer-stopp", app)
        if stopp.isHittable { stopp.tap() }
        XCTAssertTrue(stopp.waitForNonExistence(timeout: 8))
        XCTAssertEqual(status.label, "Ton gestartet")
        XCTAssertFalse(element("kapitel-eintragen", app).exists)
        tippe("transfer-mitlesen", app)
        tippe("kapitel-angabe-offen", app)
        tippe("kapitel-eintragen", app)
        let zeile = finde("pruefheft-hilfen-" + id, app)
        XCTAssertTrue(zeile.label.contains("Lesefassung"))
        XCTAssertTrue(zeile.label.contains("Ton gestartet"))
        XCTAssertTrue(zeile.label.contains("bleibt offen"))
        XCTAssertTrue(element("pruefheft-notiz-" + id, app).label.contains("weiterüben"))
    }

    @MainActor func testChapterOnlyRecordsAnExplicitSelfReport() {
        let app = start()
        tippe("pruefheft-oeffnen", app)
        tippe("pruefheft-deutsch", app)
        let id = "deutsch-1-praxis-v1"
        XCTAssertFalse(element("pruefheft-notiz-" + id, app).exists)
        tippe("pruefheft-kapitel-" + id, app)
        XCTAssertTrue(element("transfer-frage", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("kapitel-eintragen", app).exists)
        tippe("kapitel-angabe-offen", app)
        tippe("kapitel-schliessen", app)
        XCTAssertTrue(element("transfer-frage", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("pruefheft-notiz-" + id, app).exists)
        tippe("pruefheft-kapitel-" + id, app)
        XCTAssertTrue(element("transfer-frage", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("kapitel-eintragen", app).exists)
        tippe("transfer-selbst", app)
        tippe("transfer-folge-hilfe", app)
        tippe("transfer-folge-zu", app)
        tippe("kapitel-angabe-offen", app)
        tippe("kapitel-eintragen", app)
        let notiz = element("pruefheft-notiz-" + id, app)
        XCTAssertTrue(notiz.waitForExistence(timeout: 10))
        XCTAssertTrue(notiz.label.contains("weiterüben"))
        warteAufText("pruefheft-hilfen-" + id, "Neue Frage", app)
        XCTAssertFalse(element("lernreise-kapitelbericht", app).exists)
    }

    @MainActor func testCardLessonReturnsToSameUngradedQuestion() {
        let app = start()
        tippe("lernreise-fach-mathematik", app)
        let frage = app.staticTexts["lernreise-frage"]
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        let vorher = frage.label
        tippe("lernreise-beispiel", app)
        XCTAssertTrue(element("lernen-titel", app).waitForExistence(timeout: 10))
        XCTAssertEqual(app.staticTexts["lernen-titel"].label, "Zusammenzählen")
        tippe("lernen-schliessen", app)
        XCTAssertTrue(app.staticTexts["lernreise-hilfe"].waitForExistence(timeout: 8))
        XCTAssertEqual(frage.label, vorher)
        XCTAssertFalse(app.buttons["lernreise-pruefen"].isEnabled)
        XCTAssertFalse(app.staticTexts["lernreise-feedback"].exists)
    }

    @MainActor private func fachprobe(_ app: XCUIApplication, _ fach: String, _ stufe: Int, _ thema: String) {
        tippe("lernen-schliessen", app)
        tippe("lernreise-klasse", app)
        let klasse = app.buttons["\(stufe). Klasse"]
        XCTAssertTrue(klasse.waitForExistence(timeout: 8))
        klasse.tap()
        XCTAssertTrue(element("lernreise-profilwechsel", app).waitForNonExistence(timeout: 8))
        tippe("lernreise-material", app)
        tippe("lernen-fach-" + fach, app)
        tippe("lernen-thema-\(fach)-\(stufe)-\(thema)-v2", app)
        tippe("lernen-weiter", app)
    }

    @MainActor func testMusicAlsoOffersAReadablePattern() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-musik", app)
        tippe("lernen-thema-musik-1-klang-v1", app)
        tippe("lernen-klang", app)
        tippe("lernen-ton-stopp", app)
        if !element("lernen-spur", app).exists { tippe("lernen-spur-oeffnen", app) }
        XCTAssertTrue(element("lernen-spur", app).waitForExistence(timeout: 10))
        tippe("lernen-spur-oeffnen", app)
        XCTAssertTrue(element("lernen-spur", app).waitForNonExistence(timeout: 8))
        tippe("lernen-spur-oeffnen", app)
        XCTAssertTrue(element("lernen-spur", app).waitForExistence(timeout: 8))
        fachprobe(app, "musik", 5, "begriffe")
        XCTAssertTrue(finde("werkstatt-punktfolge", app).exists)
        tippe("lernen-weiter", app)
        tippe("werkstatt-1-0", app)
        let punkte = finde("werkstatt-punktfolge", app)
        XCTAssertTrue((punkte.value as? String ?? "").contains("kürzer"))
        XCTAssertFalse(finde("werkstatt-pruefen", app).isEnabled)
        tippe("werkstatt-0-1", app)
        XCTAssertTrue((finde("werkstatt-punktfolge", app).value as? String ?? "").contains("kleiner"))
        XCTAssertTrue(finde("werkstatt-pruefen", app).isEnabled)
    }

    @MainActor func testOpenApplicationKeepsHelpAndSolutionSeparate() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("lernen-transfer-deutsch-1-praxis-v1", app)
        XCTAssertTrue(element("transfer-frage", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("transfer-tipp", app).exists)
        XCTAssertFalse(element("transfer-lösung", app).exists)
        tippe("transfer-tipp-taste", app)
        XCTAssertTrue(element("transfer-tipp", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("transfer-lösung", app).exists)
        tippe("transfer-lösung-taste", app)
        XCTAssertTrue(element("transfer-lösung", app).waitForExistence(timeout: 8))
        tippe("transfer-lösung-taste", app)
        XCTAssertTrue(element("transfer-lösung", app).waitForNonExistence(timeout: 8))
        tippe("transfer-neu", app)
        warteAufText("transfer-folgefrage", "Tisch", app)
        tippe("transfer-unsicher", app)
        XCTAssertTrue(element("transfer-folgefrage", app).exists)
        XCTAssertFalse(element("transfer-folge-1", app).exists)
        for nr in 1...3 {
            XCTAssertFalse(element("transfer-folge-3", app).exists)
            XCTAssertFalse(element("transfer-folge-pruefen", app).exists)
            tippe("transfer-folge-hilfe", app)
            XCTAssertTrue(element("transfer-folge-" + String(nr), app).waitForExistence(timeout: 8))
        }
        warteAufText("transfer-folge-3", "Fisch", app)
        XCTAssertTrue(element("transfer-folge-pruefen", app).exists)
        tippe("transfer-folge-zu", app)
        XCTAssertTrue(element("transfer-folge-3", app).waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("transfer-folge-pruefen", app).exists)
        tippe("lernen-schliessen", app)
        XCTAssertTrue(app.buttons["lernreise-material"].waitForExistence(timeout: 8))
        XCTAssertFalse(element("lernreise-feedback", app).exists)
    }

    @MainActor func testOfflineCalculationCanBeOpenedAndDismissedWithoutGrading() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-divide", app)
        XCTAssertTrue(element("lernsuche-rechnung", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("lernsuche-lösung", app).exists)
        tippe("lernsuche-neu", app)
        XCTAssertTrue(element("lernsuche-rechnung", app).waitForNonExistence(timeout: 8))
        eingeben("lernsuche-frage", "Was ist 1/2?", app)
        tippe("lernsuche-suchen", app)
        tippe("lernsuche-andere-art", app)
        XCTAssertFalse(element("lernsuche-rechnung", app).exists)
        eingeben("lernsuche-andere-zahl", "0,5", app)
        tippe("lernsuche-andere-pruefen", app)
        warteAufText("lernsuche-andere-antwort", "passt", app)
        tippe("lernsuche-restwahl", app)
        warteAufText("lernsuche-rechnung", "1 ÷ 2", app)
        XCTAssertFalse(element("lernsuche-andere-antwort", app).exists)
        eingeben("lernsuche-zahlenwert", "0", app)
        tippe("lernsuche-zahlpruefen", app)
        warteAufText("lernsuche-zahlhinweis", "übrig", app)
        XCTAssertFalse(element("lernsuche-lösung", app).exists)
        tippe("lernsuche-mitrest", app)
        warteAufText("lernsuche-rechnung", "2 ÷ 4", app)
        XCTAssertFalse(element("lernsuche-zahlhinweis", app).exists)
        tippe("lernsuche-neu", app)
        tippe("lernen-schliessen", app)
        XCTAssertTrue(app.buttons["lernreise-material"].waitForExistence(timeout: 8))
        tippe("lernreise-hausaufgaben", app)
        eingeben("haus-auftrag", "12:00", app)
        tippe("haus-tastatur", app)
        XCTAssertFalse(element("haus-direkt", app).exists)
        tippe("haus-lesart", app)
        XCTAssertFalse(element("lernsuche-rechnung", app).exists)
        tippe("lernsuche-andere-art", app)
        warteAufText("lernsuche-andere-frage", "Minuten", app)
        eingeben("lernsuche-andere-zahl", "60", app)
        tippe("lernsuche-andere-pruefen", app)
        warteAufText("lernsuche-andere-antwort", "passt", app)
    }

    @MainActor func testQuestionCorrectsOddNumberAndClearsAnswer() {
        let app = start()
        XCTAssertFalse(element("reisebuch-lernziele", app).exists)
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-beispiel-number", app)
        let text = element("lernsuche-erklaerung", app)
        XCTAssertTrue(text.waitForExistence(timeout: 8))
        XCTAssertTrue(text.label.contains("7 ist ungerade."))
        XCTAssertTrue(text.label.contains("2 × 3 + 1"))
        tippe("wissen-sicht-warum", app)
        warteAufText("wissen-text-warum", "Paar", app)
        tippe("wissen-sicht-zeigen", app)
        warteAufText("wissen-text-zeigen", "neun Punkte", app)
        aufklappen("wissen-vergleichen", app)
        warteAufText("wissen-probe", "Zehn ist gerade", app)
        tippe("lernsuche-neu", app)
        XCTAssertTrue(text.waitForNonExistence(timeout: 8))
        XCTAssertFalse(element("reisebuch-lernziele", app).exists)
    }

    @MainActor func testAtelierSeparatesBlankEntryFromAnIncorrectAnswer() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-mathematik", app)
        tippe("lernen-atelier", app)
        tippe("atelier-reihe-0", app)
        let feld = element("atelier-frage", app)
        XCTAssertTrue(feld.waitForExistence(timeout: 8))
        let erste = feld.label
        XCTAssertFalse(element("atelier-weg", app).exists)
        tippe("atelier-prüfen", app)
        let hinweis = element("atelier-rückmeldung", app)
        XCTAssertTrue(hinweis.waitForExistence(timeout: 8))
        XCTAssertTrue(hinweis.label.contains("zuerst"))
        XCTAssertFalse(element("atelier-weg", app).exists)
        XCTAssertFalse(element("atelier-zwischen", app).exists)
        eingeben("atelier-antwort", "6", app)
        tippe("atelier-prüfen", app)
        warteAufText("atelier-spur", "Paare", app)
        tippe("atelier-zwischen", app)
        XCTAssertFalse(element("zwischen-weg", app).exists)
        eingeben("zwischen-wert", "2", app)
        tippe("zwischen-prüfen", app)
        warteAufText("zwischen-antwort", "Schritt passt", app)
        tippe("zwischen-zurueck", app)
        XCTAssertEqual(finde("atelier-antwort", app).value as? String, "6")
        XCTAssertFalse(element("atelier-transfer", app).exists)
        eingeben("atelier-antwort", XCUIKeyboardKey.delete.rawValue + "2", app)
        tippe("atelier-prüfen", app)
        tippe("atelier-transfer", app)
        XCTAssertFalse(element("weiterdenken-weg", app).exists)
        eingeben("weiterdenken-wert", "3", app)
        tippe("weiterdenken-prüfen", app)
        warteAufText("weiterdenken-antwort", "passt auch", app)
        tippe("atelier-merken", app)
        warteAufText("atelier-gemerkt", "gemerkt", app)
        XCTAssertFalse(element("atelier-merken", app).exists)
        tippe("atelier-weiter", app)
        XCTAssertFalse(element("weiterdenken-antwort", app).exists)
        XCTAssertTrue(hinweis.waitForNonExistence(timeout: 8))
        XCTAssertTrue(feld.waitForExistence(timeout: 8))
        XCTAssertNotEqual(feld.label, erste)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-material", app)
        tippe("lernen-fach-mathematik", app)
        tippe("lernen-atelier", app)
        warteAufText("atelier-termin-0", "Wieder ab", app)
        XCTAssertFalse(element("atelier-wiederholen-0", app).exists)
        tippe("atelier-entfernen-0", app)
        XCTAssertTrue(element("atelier-termin-0", app).waitForNonExistence(timeout: 8))
        tippe("atelier-reihe-0", app)
        warteAufText("atelier-frage", erste, app)
        XCTAssertFalse(element("atelier-gemerkt", app).exists)
        XCTAssertFalse(element("atelier-rückmeldung", app).exists)
    }

    @MainActor func testYearPathStartsWithAnUnansweredTask() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-deutsch", app)
        tippe("lernen-pfad-deutsch", app)
        XCTAssertTrue(element("lernpfad-frage", app).waitForExistence(timeout: 10))
        let vergleich = element("lernpfad-vergleich", app)
        XCTAssertFalse(vergleich.exists)
        tippe("lernpfad-aufdecken", app)
        XCTAssertTrue(vergleich.waitForExistence(timeout: 8))
        tippe("lernpfad-aufdecken", app)
        XCTAssertTrue(vergleich.waitForNonExistence(timeout: 8))
        tippe("lernen-schliessen", app)
        XCTAssertFalse(element("lernreise-feedback", app).exists)
    }

    @MainActor private func bruchwerkstatt(_ app: XCUIApplication) {
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-bruchwerkstatt", app)
    }

    @MainActor private func bruchschritt(_ zahl: String, _ app: XCUIApplication) {
        let feld = app.textFields["bruch-antwort"]
        XCTAssertTrue(finde("bruch-antwort", app).exists)
        XCTAssertTrue(feld.waitForExistence(timeout: 8))
        tippe(feld, "bruch-antwort", app)
        feld.typeText(zahl)
        let wert = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", zahl), object: feld)
        XCTAssertEqual(XCTWaiter.wait(for: [wert], timeout: 8), .completed)
        tippe("bruch-pruefen", app)
        XCTAssertTrue(finde("bruch-erklaerung", app).exists)
        XCTAssertFalse(element("bruch-hinweis", app).exists)
        tippe("bruch-weiter", app)
        XCTAssertTrue(element("bruch-weiter", app).waitForNonExistence(timeout: 8))
    }

    @MainActor private func bruchbilanz(_ app: XCUIApplication) -> String {
        finde("bruch-bilanz", app).label.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    @MainActor func testBruchwegAdditionOhneHilfeUndNeueAufgabe() {
        let app = start()
        bruchwerkstatt(app)
        tippe("bruch-beispiel-Zusammenzählen", app)
        let vorher = finde("bruch-aufgabe", app).label
        XCTAssertTrue(vorher.contains("plus"))
        XCTAssertTrue(finde("bruch-startfrage", app).exists)
        XCTAssertFalse(element("bruch-starthilfe", app).exists)
        XCTAssertFalse(element("bruch-folge", app).exists)
        // Die freiwillige Anfangsfrage darf den ersten Versuch nicht sperren.
        for zahl in ["12", "3", "4", "7"] { bruchschritt(zahl, app) }
        XCTAssertTrue(finde("bruch-ergebnis", app).label.contains("7/12"))
        XCTAssertTrue(finde("bruch-streifen-Ergebnis", app).label.contains("7 von 12 Teilen"))
        let bilanz = bruchbilanz(app)
        XCTAssertTrue(bilanz.contains("Passend eingegeben · 4"))
        XCTAssertTrue(bilanz.contains("Lösung aufgedeckt · 0"))
        XCTAssertTrue(bilanz.contains("Tipp geöffnet · 0"))
        XCTAssertTrue(bilanz.contains("Streifen feiner eingeteilt · nein"))
        tippe("bruch-folge", app)
        XCTAssertTrue(element("bruch-ergebnis", app).waitForNonExistence(timeout: 8))
        let nachher = finde("bruch-aufgabe", app).label
        XCTAssertTrue(nachher.contains("plus"))
        XCTAssertNotEqual(vorher, nachher)
        XCTAssertTrue(finde("bruch-startfrage", app).exists)
        XCTAssertFalse(element("bruch-bilanz", app).exists)
        XCTAssertFalse(element("bruch-erklaerung", app).exists)
        XCTAssertFalse(element("bruch-tipptext", app).exists)
    }

    @MainActor func testBruchwegNennerVerwechseltTippUndStreifenGetrennt() {
        let app = start()
        bruchwerkstatt(app)
        tippe("bruch-beispiel-Zusammenzählen", app)
        tippe("bruch-start-nenner", app)
        XCTAssertTrue(finde("bruch-starthilfe", app).label.contains("grösseren Nenners"))
        XCTAssertTrue(finde("bruch-frage", app).exists)
        eingeben("bruch-antwort", "7", app)
        tippe("bruch-pruefen", app)
        XCTAssertTrue(finde("bruch-hinweis", app).label.contains("zusammengezählt"))
        XCTAssertFalse(element("bruch-erklaerung", app).exists)
        XCTAssertFalse(element("bruch-weiter", app).exists)
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
        tippe("bruch-tipp", app)
        let tipp = finde("bruch-tipptext", app).label
        tippe("bruch-tipp", app)
        XCTAssertTrue(element("bruch-tipptext", app).waitForNonExistence(timeout: 8))
        tippe("bruch-tipp", app)
        XCTAssertEqual(finde("bruch-tipptext", app).label, tipp)
        tippe("bruch-zeigen", app)
        XCTAssertTrue(finde("bruch-erklaerung", app).label.contains("12"))
        tippe("bruch-weiter", app)
        tippe("bruch-erweitern", app)
        XCTAssertTrue(finde("bruch-streifen-Erste Zahl", app).label.contains("3 von 12 Teilen"))
        for zahl in ["3", "4", "7"] { bruchschritt(zahl, app) }
        let bilanz = bruchbilanz(app)
        XCTAssertTrue(bilanz.contains("Passend eingegeben · 3"))
        XCTAssertTrue(bilanz.contains("Lösung aufgedeckt · 1"))
        XCTAssertTrue(bilanz.contains("Tipp geöffnet · 1"))
        XCTAssertTrue(bilanz.contains("Anderer Wert oder anderes Zeichen · 1"))
        XCTAssertTrue(bilanz.contains("Streifen feiner eingeteilt · ja"))
        tippe("bruch-nochmals", app)
        XCTAssertTrue(finde("bruch-startfrage", app).exists)
        XCTAssertFalse(element("bruch-starthilfe", app).exists)
        XCTAssertFalse(element("bruch-hinweis", app).exists)
        XCTAssertFalse(element("bruch-erweitern", app).exists)
        XCTAssertFalse(element("bruch-bilanz", app).exists)
    }

    @MainActor func testBruchwegZeichenNachFalschemVergleichVerbessern() {
        let app = start()
        bruchwerkstatt(app)
        tippe("bruch-beispiel-Vergleichen", app)
        bruchschritt("6", app)
        bruchschritt("3", app)
        tippe("bruch-zeichen-groesser", app)
        XCTAssertTrue(finde("bruch-hinweis", app).label.contains("auf beiden Seiten 3 Teile"))
        XCTAssertFalse(element("bruch-weiter", app).exists)
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
        tippe("bruch-zeichen-gleich", app)
        XCTAssertTrue(finde("bruch-erklaerung", app).label.contains("3 = 3"))
        tippe("bruch-weiter", app)
        XCTAssertTrue(finde("bruch-ergebnis", app).label.contains("1/2 = 3/6"))
        let bilanz = bruchbilanz(app)
        XCTAssertTrue(bilanz.contains("Passend eingegeben · 3"))
        XCTAssertTrue(bilanz.contains("Anderer Wert oder anderes Zeichen · 1"))
        XCTAssertTrue(bilanz.contains("Lösung aufgedeckt · 0"))
        XCTAssertFalse(element("bruch-streifen-Ergebnis", app).exists)
    }

    @MainActor func testBruchwegSchreibblattTrenntBruchstrichUndDivision() {
        let app = start()
        bruchwerkstatt(app)
        func übernehmen(_ folge: String) {
            XCTAssertTrue(finde("wert-stift", app).exists)
            for (i, zeichen) in folge.enumerated() {
                if i > 0 { tippe("wert-weiter", app) }
                tippe("wert-taste-" + String(zeichen), app)
                XCTAssertFalse(element("wert-uebernehmen", app).exists)
                tippe("wert-bestaetigen", app)
            }
            tippe("wert-uebernehmen", app)
            XCTAssertTrue(element("wert-schliessen", app).waitForNonExistence(timeout: 8))
        }
        tippe("bruch-blatt-aufgabe", app)
        warteAufText("wert-ziel", "die Bruchaufgabe", app)
        übernehmen("1/4÷2")
        XCTAssertEqual(finde("bruch-eingabe", app).value as? String, "1/4÷2")
        XCTAssertFalse(element("bruch-aufgabe", app).exists)
        tippe("bruch-beginnen", app)
        XCTAssertTrue(finde("bruch-frage", app).label.contains("Kehrwert"))
        let vorher = finde("bruch-antwort", app).value as? String
        tippe("bruch-blatt-schritt", app)
        warteAufText("wert-ziel", "deinen Rechenschritt", app)
        tippe("wert-taste-9", app)
        tippe("wert-bestaetigen", app)
        XCTAssertTrue(finde("wert-uebernehmen", app).isEnabled)
        tippe("wert-schliessen", app)
        XCTAssertTrue(element("wert-schliessen", app).waitForNonExistence(timeout: 8))
        XCTAssertEqual(finde("bruch-antwort", app).value as? String, vorher)
        XCTAssertFalse(element("bruch-erklaerung", app).exists)
        tippe("bruch-blatt-schritt", app)
        warteAufText("wert-ziel", "deinen Rechenschritt", app)
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        tippe("wert-zu-stift", app)
        let stift = finde("wert-stift", app)
        XCTAssertTrue(freilegen(stift, "wert-stift", app))
        let oben = stift.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        let unten = stift.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        tippe("wert-lesen", app)
        // Auch ein lesbarer Strich darf die erste Ziffer nicht selbst bestätigen.
        XCTAssertFalse(element("wert-uebernehmen", app).exists)
        XCTAssertFalse(finde("wert-weiter", app).isEnabled)
        übernehmen("1/2")
        XCTAssertEqual(finde("bruch-antwort", app).value as? String, "1/2")
        XCTAssertFalse(element("bruch-erklaerung", app).exists)
        tippe("bruch-pruefen", app)
        XCTAssertTrue(finde("bruch-erklaerung", app).label.contains("1/2"))
        tippe("bruch-weiter", app)
        bruchschritt("8", app)
        bruchschritt("1", app)
        XCTAssertTrue(finde("bruch-ergebnis", app).label.contains("1/8"))
    }

    @MainActor func testBruchwegKuerzenUndNeustartOhneAlteAntwort() {
        let app = start()
        bruchwerkstatt(app)
        tippe("bruch-beispiel-Teilen", app)
        for _ in 0..<3 {
            tippe("bruch-zeigen", app)
            tippe("bruch-weiter", app)
        }
        XCTAssertTrue(finde("bruch-frage", app).label.contains("24/4"))
        eingeben("bruch-antwort", "12/2", app)
        tippe("bruch-pruefen", app)
        XCTAssertTrue(finde("bruch-kuerzen", app).label.contains("Der Wert stimmt"))
        XCTAssertFalse(element("bruch-hinweis", app).exists)
        XCTAssertFalse(element("bruch-weiter", app).exists)
        tippe("bruch-zeigen", app)
        tippe("bruch-weiter", app)
        let bilanz = bruchbilanz(app)
        XCTAssertTrue(bilanz.contains("Gleicher Wert, noch zu kürzen · 1"))
        XCTAssertTrue(bilanz.contains("Lösung aufgedeckt · 4"))
        XCTAssertTrue(bilanz.contains("Anderer Wert oder anderes Zeichen · 0"))
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        bruchwerkstatt(app)
        XCTAssertTrue(finde("bruch-beispiel-Teilen", app).exists)
        XCTAssertFalse(finde("bruch-beginnen", app).isEnabled)
        XCTAssertFalse(element("bruch-bilanz", app).exists)
        XCTAssertFalse(element("bruch-aufgabe", app).exists)
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
    }

    @MainActor func testBruchstreifenErstNachBewussterHilfeUnterteilen() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-bruchwerkstatt", app)
        tippe("bruch-beispiel-Zusammenzählen", app)
        tippe("bruch-zeigen", app)
        tippe("bruch-weiter", app)
        let hilfe = finde("bruch-erweitern", app)
        XCTAssertEqual(hilfe.value as? String, "0")
        let links = finde("bruch-streifen-Erste Zahl", app)
        let rechts = finde("bruch-streifen-Zweite Zahl", app)
        XCTAssertTrue(links.label.contains("1 von 4 Teilen"))
        XCTAssertTrue(rechts.label.contains("1 von 3 Teilen"))
        tippe("bruch-erweitern", app)
        let fein = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == '1'"), object: hilfe)
        XCTAssertEqual(XCTWaiter.wait(for: [fein], timeout: 8), .completed)
        XCTAssertEqual(hilfe.value as? String, "1")
        warteAufText("bruch-streifen-Erste Zahl", "3 von 12 Teilen", app)
        warteAufText("bruch-streifen-Zweite Zahl", "4 von 12 Teilen", app)
        XCTAssertTrue(links.label.contains("3 von 12 Teilen"))
        XCTAssertTrue(rechts.label.contains("4 von 12 Teilen"))
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
        tippe("bruch-erweitern", app)
        let anfang = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == '0'"), object: hilfe)
        XCTAssertEqual(XCTWaiter.wait(for: [anfang], timeout: 8), .completed)
        warteAufText("bruch-streifen-Erste Zahl", "1 von 4 Teilen", app)
        warteAufText("bruch-streifen-Zweite Zahl", "1 von 3 Teilen", app)
        XCTAssertTrue(links.label.contains("1 von 4 Teilen"))
        XCTAssertTrue(rechts.label.contains("1 von 3 Teilen"))
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
    }

    @MainActor func testFractionExampleOpensAtFirstStepAndCanBeCleared() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-suche", app)
        tippe("lernsuche-bruchwerkstatt", app)
        tippe("bruch-beispiel-Zusammenzählen", app)
        XCTAssertTrue(element("bruch-aufgabe", app).waitForExistence(timeout: 8))
        XCTAssertFalse(element("bruch-ergebnis", app).exists)
        tippe("bruch-neu", app)
        XCTAssertTrue(element("bruch-aufgabe", app).waitForNonExistence(timeout: 8))
        XCTAssertTrue(element("bruch-eingabe", app).waitForExistence(timeout: 8))
    }

    @MainActor func testWortrundeNurGefilterteKarteSchreibstelleUndRueckweg() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        warteAufText("lernreise-sprachen", "Englisch", app)
        tippe("lernreise-zu-faechern", app)
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        eingeben("wort-suche", "FS1E.1.A.1.a", app)
        warteAufText("wort-runde-start", "Eine Karte üben", app)
        tippe("wort-runde-start", app)
        warteAufText("wort-runde-platz", "1 von 1", app)
        warteAufText("wort-vorn", "touch", app)
        XCTAssertFalse(element("wort-hinten", app).exists)
        XCTAssertFalse(element("wort-runde-weiter", app).exists)
        eingeben("wort-eingabe", "beruhren", app)
        tippe("wort-vergleichen", app)
        warteAufText("wort-stelle", "Zeichen 4", app)
        warteAufText("wort-termin", "morgen", app)
        tippe("wort-runde-weiter", app)
        warteAufText("wort-runde-titel", "Verstehen", app)
        warteAufText("wort-runde-wert-FS1E.1.A.1.a", "Zeichen", app)
        tippe("wort-runde-ueben-FS1E.1.A.1.a", app)
        warteAufText("nachversuch-auftrag", "touch", app)
        XCTAssertFalse(element("nachversuch-beispiel", app).exists)
        eingeben("nachversuch-text", "berühren", app)
        tippe("nachversuch-pruefen", app)
        warteAufText("nachversuch-ergebnis", "stimmt", app)
        tippe("nachversuch-zurueck", app)
        warteAufText("wort-runde-wert-FS1E.1.A.1.a", "Zeichen", app)
        tippe("wort-runde-ende", app)
        warteAufText("wort-FS1E.1.A.1.a", "Noch einmal anschauen", app)
        XCTAssertFalse(element("wort-runde-start", app).exists)
    }

    @MainActor func testFrueheWortwiederholungErhaeltTerminNachNeustart() {
        let app = start()
        englischeWortkarte(app)
        tippe("wort-aufdecken", app)
        warteAufText("wort-termin", "morgen", app)
        tippe("wort-liste", app)
        eingeben("wort-suche", "touch", app)
        tippe("wort-FS1E.1.A.1.a", app)
        XCTAssertFalse(element("wort-hinten", app).exists)
        eingeben("wort-eingabe", "berühren", app)
        tippe("wort-vergleichen", app)
        warteAufText("wort-rueckmeldung", "stimmt", app)
        warteAufText("wort-termin", "Wiederholung bleibt", app)
        app.terminate()
        app.launch()
        tippe("station-lernreise", app)
        tippe("lernreise-zu-faechern", app)
        tippe("lernreise-englisch", app)
        tippe("sprache-wortschatz", app)
        eingeben("wort-suche", "touch", app)
        warteAufText("wort-FS1E.1.A.1.a", "Noch einmal anschauen", app)
        XCTAssertFalse(element("wort-runde-platz", app).exists)
    }

    @MainActor func testWortrundeBernFranzoesischOhneUebertragungZumZweitenWort() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["3. Klasse"].waitForExistence(timeout: 8))
        app.buttons["3. Klasse"].tap()
        warteAufText("lernreise-sprachen", "Englisch", app)
        tippe("lernreise-kanton", app)
        XCTAssertTrue(app.buttons["Bern"].waitForExistence(timeout: 8))
        app.buttons["Bern"].tap()
        warteAufText("lernreise-sprachen", "Französisch · Englisch", app)
        XCTAssertEqual(finde("lernreise-sprachen", app).value as? String, "Bern · 3. Klasse")
        tippe("lernreise-zu-faechern", app)
        tippe("lernreise-franzoesisch", app)
        tippe("sprache-wortschatz", app)
        warteAufText("wort-runde-start", "5 Karten üben", app)
        tippe("wort-runde-start", app)
        warteAufText("wort-runde-platz", "1 von 5", app)
        let erste = finde("wort-vorn", app).label
        tippe("wort-aufdecken", app)
        warteAufText("wort-rueckmeldung", "Nachschauen", app)
        tippe("wort-runde-weiter", app)
        warteAufText("wort-runde-platz", "2 von 5", app)
        XCTAssertNotEqual(finde("wort-vorn", app).label, erste)
        XCTAssertFalse(element("wort-hinten", app).exists)
        XCTAssertFalse(element("wort-termin", app).exists)
        XCTAssertFalse(element("wort-runde-weiter", app).exists)
        XCTAssertTrue(finde("wort-eingabe", app).isEnabled)
        tippe("wort-liste", app)
        XCTAssertTrue(finde("wort-richtung", app).exists)
        XCTAssertFalse(element("wort-runde-titel", app).exists)
    }
}

@MainActor
enum Denkbedienung {
    struct Eingabe {
        let wahl: String?
        let hilfe: Bool
        let sicher: Bool
    }

    static func spielen(_ app: XCUIApplication, gebiet: String, schritte: [Eingabe]) -> [String] {
        guard schritte.count == 3 else {
            XCTFail("Für ein Gebiet braucht es drei Eingaben.")
            return []
        }

        @MainActor func tippen(_ titel: String) -> Bool {
            let tasten = app.buttons.matching(NSPredicate(format: "label == %@", titel))
            guard let taste = sichtbar(app, tasten, titel) else { return false }
            taste.tap()
            return true
        }

        guard tippen("Noch einmal anders"), tippen(gebiet) else { return [] }

        let anfang = "Deine Rückmeldung "
        let texte = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", anfang))
        var gelesen: [String] = []
        for (index, eingabe) in schritte.enumerated() {
            if gebiet == "Oben oder unten", index == 0 {
                guard tippen("Beobachtung ansehen") else { return gelesen }
            }
            guard !eingabe.hilfe || tippen("Tipp öffnen"),
                  tippen(eingabe.wahl ?? "Ich lasse es offen"),
                  tippen(eingabe.sicher ? "Sicher abgeben" : "Unsicher abgeben"),
                  let text = sichtbar(app, texte, anfang) else { return gelesen }
            gelesen.append(String(text.label.dropFirst(anfang.count)))
            guard tippen(index < 2 ? "Anders probieren" : "Zur Übersicht") else { return gelesen }
        }
        _ = tippen("Schliessen")
        return gelesen
    }

    private static func sichtbar(
        _ app: XCUIApplication, _ treffer: XCUIElementQuery, _ titel: String
    ) -> XCUIElement? {
        // Nach einem Wechsel können gleich beschriftete Elemente noch verdeckt sein.
        for zug in 0...16 {
            let ende = Date(timeIntervalSinceNow: zug == 0 ? 1.5 : 0.25)
            repeat {
                if let ziel = treffer.allElementsBoundByIndex.last(where: {
                    $0.exists && $0.isHittable && $0.isEnabled
                }) {
                    return ziel
                }
                RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.1))
            } while Date() < ende

            guard zug < 16 else { break }
            let bereich = app.scrollViews.allElementsBoundByIndex.filter {
                $0.exists && $0.isHittable
            }.max { $0.frame.height < $1.frame.height } ?? app
            // Die nächste Aufgabe kann mit der Scrollposition der vorigen beginnen.
            let ziel = treffer.allElementsBoundByIndex.last { $0.exists && !$0.frame.isEmpty }
            let oben = ziel.map { $0.frame.midY < bereich.frame.midY } ?? (zug >= 8)
            if oben {
                bereich.swipeDown(velocity: .slow)
            } else {
                bereich.swipeUp(velocity: .slow)
            }
        }
        XCTFail("Nicht erreichbar: «\(titel)»")
        return nil
    }
}
