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
}
