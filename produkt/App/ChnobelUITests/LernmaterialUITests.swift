import XCTest

final class LernmaterialUITests: XCTestCase {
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

    @MainActor private func tippe(_ id: String, _ app: XCUIApplication) {
        let ziel = element(id, app)
        if !ziel.waitForExistence(timeout: 5) {
            for _ in 0..<4 where !ziel.exists { app.swipeUp() }
        }
        XCTAssertTrue(ziel.waitForExistence(timeout: 7), id)
        for _ in 0..<4 where !ziel.isHittable { app.swipeUp() }
        for _ in 0..<4 where !ziel.isHittable { app.swipeDown() }
        XCTAssertTrue(ziel.isHittable, id)
        XCTAssertTrue(ziel.wait(for: \.isEnabled, toEqual: true, timeout: 5), id)
        ziel.tap()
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
