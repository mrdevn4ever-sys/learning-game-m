import XCTest

final class LernreiseUITests: XCTestCase {
    @MainActor private func start() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        app.launch()
        tap("station-lernreise", app)
        return app
    }

    @MainActor private func tap(_ id: String, _ app: XCUIApplication) {
        let button = app.buttons[id]
        XCTAssertTrue(button.waitForExistence(timeout: 12), id)
        for _ in 0..<5 where !button.isHittable { app.swipeUp() }
        for _ in 0..<5 where !button.isHittable { app.swipeDown() }
        XCTAssertTrue(button.isHittable, id)
        XCTAssertTrue(button.wait(for: \.isEnabled, toEqual: true, timeout: 5), id)
        button.tap()
    }

    @MainActor func testLernreiseRetainsUnconfirmedAnswerAcrossRestart() {
        let app = start()
        tap("lernreise-fach-mathematik", app)
        let frage = app.staticTexts["lernreise-frage"]
        XCTAssertTrue(frage.waitForExistence(timeout: 10))
        XCTAssertEqual(frage.label, "6 plus 4 gleich wie viel?")
        XCTAssertTrue(frage.isHittable)
        XCTAssertFalse(app.buttons["lernreise-pruefen"].isEnabled)
        tap("lernreise-tipp", app)
        tap("lernreise-wahl-1", app)
        XCTAssertTrue(app.buttons["lernreise-wahl-1"].wait(for: \.isSelected, toEqual: true, timeout: 6))
        XCTAssertFalse(app.staticTexts["lernreise-feedback"].exists)
        app.terminate()
        app.launch()
        tap("weiterlernen", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 10))
        XCTAssertEqual(frage.label, "6 plus 4 gleich wie viel?")
        XCTAssertTrue(frage.isHittable)
        XCTAssertTrue(app.staticTexts["lernreise-hilfe"].exists)
        XCTAssertTrue(app.buttons["lernreise-wahl-1"].isSelected)
        XCTAssertFalse(app.staticTexts["lernreise-feedback"].exists)
        tap("lernreise-pruefen", app)
        XCTAssertTrue(app.staticTexts["lernreise-feedback"].waitForExistence(timeout: 8))
    }

    @MainActor func testThreeCardsFinishWithHelpAndCanBeRevisited() {
        let app = start()
        tap("lernreise-fach-deutsch", app)
        var fragen = Set<String>()
        for _ in 0..<3 {
            let frage = app.staticTexts["lernreise-frage"]
            XCTAssertTrue(frage.waitForExistence(timeout: 8))
            XCTAssertTrue(fragen.insert(frage.label).inserted)
            tap("lernreise-tipp", app)
            tap("lernreise-wahl-0", app)
            tap("lernreise-pruefen", app)
            XCTAssertTrue(app.staticTexts["lernreise-feedback"].waitForExistence(timeout: 8))
            tap("lernreise-weiter", app)
            XCTAssertTrue(app.staticTexts["lernreise-feedback"].waitForNonExistence(timeout: 8))
        }
        XCTAssertTrue(app.staticTexts["lernreise-ziel"].waitForExistence(timeout: 8))
        tap("lernreise-ende", app)
        tap("lernreise-wiederholen", app)
        XCTAssertTrue(app.staticTexts["lernreise-frage"].waitForExistence(timeout: 8))
        XCTAssertTrue(fragen.contains(app.staticTexts["lernreise-frage"].label))
        XCTAssertFalse(app.staticTexts["lernreise-hilfe"].exists)
        XCTAssertFalse(app.buttons["lernreise-pruefen"].isEnabled)
    }

    @MainActor func testPauseKeepsLuzernAndBernSeparate() {
        let app = start()
        tap("lernreise-klasse", app)
        tap("3. Klasse", app)
        tap("lernreise-fach-englisch", app)
        let frage = app.staticTexts["lernreise-frage"]
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        let wortlaut = frage.label
        tap("lernreise-pausieren", app)
        tap("lernreise-kanton", app)
        tap("Bern", app)
        tap("lernreise-fach-franzoesisch", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        XCTAssertNotEqual(frage.label, wortlaut)
        tap("lernreise-pausieren", app)
        tap("lernreise-pause-1", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 8))
        XCTAssertEqual(frage.label, wortlaut)
        XCTAssertTrue(app.staticTexts["lernreise-stand"].label.contains("Luzern"))
    }
}
