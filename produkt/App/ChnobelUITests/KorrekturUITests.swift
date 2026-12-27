import UIKit
import XCTest

/// Zusätzliche offene Probe. Die ursprüngliche Ziffernprobe bleibt unverändert.
/// Kein Druck auf eine Ziffer und keine zweite Übernahme zwischen der
/// synthetischen Korrektur 16 → 15 und dem Schliessen des Versuchs.
final class KorrekturUITests: XCTestCase {
    @MainActor private func sichtbar(_ ziel: XCUIElement, in app: XCUIApplication) {
        XCTAssertTrue(ziel.waitForExistence(timeout: 10))
        for _ in 0..<8 {
            if ziel.isHittable { break }
            app.scrollViews.firstMatch.swipeUp()
        }
        for _ in 0..<8 {
            if ziel.isHittable { break }
            app.scrollViews.firstMatch.swipeDown()
        }
        XCTAssertTrue(ziel.isHittable)
    }

    @MainActor private func drehen(_ app: XCUIApplication, quer: Bool) {
        XCUIDevice.shared.orientation = quer ? .landscapeLeft : .portrait
        let fenster = app.windows.firstMatch
        XCTAssertTrue(fenster.waitForExistence(timeout: 8))
        let ende = Date().addingTimeInterval(12)
        while Date() < ende {
            let rahmen = fenster.frame
            if rahmen.width > 0 && rahmen.height > 0 &&
                (quer ? rahmen.width > rahmen.height : rahmen.width < rahmen.height) { return }
            RunLoop.current.run(until: Date().addingTimeInterval(0.15))
        }
        XCTFail(quer ? "Fenster nicht im Querformat" : "Fenster nicht im Hochformat")
    }

    @MainActor func testCorrectedAnswerSurvivesRotationWithoutRetyping() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--phase0", "--phase0-test-controls"]
        app.launch()
        defer { XCUIDevice.shared.orientation = .portrait }
        XCTAssertTrue(app.buttons["phase0-digit-1"].waitForExistence(timeout: 20))
        let korrektur = app.buttons["phase0-synthetic-correction"]
        sichtbar(korrektur, in: app)
        korrektur.tap()
        let spur = app.staticTexts["phase0-event-trace"]
        let zahl = app.descendants(matching: .any).matching(identifier: "phase0-saved-number").firstMatch
        XCTAssertTrue(zahl.waitForExistence(timeout: 10))
        for quer in [false, true] {
            drehen(app, quer: quer)
            sichtbar(zahl, in: app)
            XCTAssertTrue(zahl.label.contains("15"))
            XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.deviation"].exists)
            XCTAssertTrue(spur.label.contains("recognition.proposed:app"))
            XCTAssertEqual(spur.label.components(separatedBy: "answer.committed:child").count, 2)
            XCTAssertFalse(spur.label.contains("response.retracted"))
        }
        let abgeben = app.buttons["phase0-finish"]
        sichtbar(abgeben, in: app)
        abgeben.tap()
        let positiv = app.staticTexts["phase0-claim-attempt.result.correct"]
        XCTAssertTrue(positiv.waitForExistence(timeout: 8))
        XCTAssertEqual(positiv.label, "Dein abgegebenes Ergebnis stimmt.")
        XCTAssertTrue(spur.label.contains("attempt.closed:system"))
        XCTAssertEqual(spur.label.components(separatedBy: "answer.committed:child").count, 2)
        XCTAssertFalse(spur.label.contains("response.retracted"))
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.deviation"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.path.displayed"].exists)
    }
}
