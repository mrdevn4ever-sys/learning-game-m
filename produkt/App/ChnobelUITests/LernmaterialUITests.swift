import XCTest

final class LernmaterialUITests: XCTestCase {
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
        XCTAssertFalse(element("lernsuche-offen", app).exists)
        tippe("lernsuche-neu", app)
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

    @MainActor func testFruehereWortkarteInSechsterKlasseUndVerdeckteRueckseite() {
        let app = start()
        tippe("lernreise-klasse", app)
        XCTAssertTrue(app.buttons["6. Klasse"].waitForExistence(timeout: 8))
        app.buttons["6. Klasse"].tap()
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
        tippe("station-pruefen", app)
        XCTAssertTrue(finde("station-ergebnis", app).label.contains("Zahl passt"))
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
        for name in ["Einschalten", "Stempel", "Kreis", "Stern", "Kreis"] {
            tippe("labor-taste-" + name, app)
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
        tippe("labor-taste-Land", app)
        XCTAssertEqual(finde("labor-anzeige", app).label, "Land · Zelt, Höhle")
        tippe("labor-taste-Alle", app)
        XCTAssertEqual(finde("labor-anzeige", app).label, "Alle · Steg, Zelt, Höhle")
        tippe("labor-tipp", app)
        XCTAssertTrue(finde("labor-hinweis", app).label.contains("Filter"))
        tippe("labor-liste", app)
        tippe("labor-MI.2.3.g", app)
        XCTAssertEqual(finde("labor-anzeige", app).label, "Wasser · Steg")
        XCTAssertTrue(finde("labor-hinweis", app).label.contains("Filter"))
        XCTAssertFalse(element("labor-ergebnis", app).exists)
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

    // Ein LazyVGrid kann nach dem Sprung zum Bericht oben oder unten
    // ausserhalb des geladenen Bereichs liegen. Erst die Existenz prüfen,
    // danach je nach Auftrag den Zustand lesen oder die Taste bedienen.
    @MainActor private func finde(_ id: String, _ app: XCUIApplication,
                                  file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        let ziel = element(id, app)
        if !ziel.waitForExistence(timeout: 5) {
            for _ in 0..<4 {
                if ziel.exists { break }
                app.swipeUp()
            }
            for _ in 0..<8 {
                if ziel.exists { break }
                app.swipeDown()
            }
        }
        XCTAssertTrue(ziel.waitForExistence(timeout: 7), id, file: file, line: line)
        return ziel
    }

    @MainActor private func tippe(_ id: String, _ app: XCUIApplication) {
        let ziel = finde(id, app)
        for _ in 0..<4 {
            if ziel.isHittable { break }
            app.swipeUp()
        }
        for _ in 0..<4 {
            if ziel.isHittable { break }
            app.swipeDown()
        }
        XCTAssertTrue(ziel.isHittable, id)
        XCTAssertTrue(ziel.wait(for: \.isEnabled, toEqual: true, timeout: 5), id)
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

    @MainActor private func eingeben(_ id: String, _ text: String, _ app: XCUIApplication) {
        tippe(id, app)
        element(id, app).typeText(text)
    }

    @MainActor private func übungsweg(_ app: XCUIApplication) {
        tippe("lernreise-ziele", app)
        tippe("ziel-liste-ma-1-doppelt", app)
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
    }

    @MainActor func testEnglishMessageSeparatesReadingHelpAndTheNextAttempt() {
        let app = start()
        tippe("lernreise-klasse", app)
        let dritte = app.buttons["3. Klasse"]
        XCTAssertTrue(dritte.waitForExistence(timeout: 8))
        dritte.tap()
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
        tippe("kapitel-angabe-offen", app)
        tippe("kapitel-eintragen", app)
        let notiz = element("pruefheft-notiz-" + id, app)
        XCTAssertTrue(notiz.waitForExistence(timeout: 10))
        XCTAssertTrue(notiz.label.contains("weiterüben"))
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

    @MainActor func testMusicAlsoOffersAReadablePattern() {
        let app = start()
        tippe("lernreise-material", app)
        tippe("lernen-fach-musik", app)
        tippe("lernen-thema-musik-1-klang-v1", app)
        tippe("lernen-klang", app)
        tippe("lernen-spur-oeffnen", app)
        XCTAssertTrue(element("lernen-spur", app).waitForExistence(timeout: 10))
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
        tippe("lernen-schliessen", app)
        XCTAssertTrue(app.buttons["lernreise-material"].waitForExistence(timeout: 8))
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
        tippe("atelier-weiter", app)
        XCTAssertTrue(hinweis.waitForNonExistence(timeout: 8))
        XCTAssertTrue(feld.waitForExistence(timeout: 8))
        XCTAssertNotEqual(feld.label, erste)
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
}
