import UIKit
import XCTest

/// Die Manifestnamen besitzen absichtlich kein test-Präfix. Die Suite registriert
/// jede eingefrorene Selectoridentität ausdrücklich; der Elternlauf muss die
/// tatsächliche Entdeckung und xcresult-Identitäten zusätzlich abgleichen.
final class Phase0UITests:XCTestCase {
    override class var defaultTestSuite:XCTestSuite {
        let suite=XCTestSuite(name:"Phase0UITests")
        for selector in [#selector(phase0Direct15),#selector(phase0Direct14),#selector(phase0SyntheticCorrectionAndKeypad),#selector(phase0OwnTenBothOrientations),#selector(phase0HintTextAndNoMovement),#selector(phase0AppDemoAndRememberedHelp),#selector(phase0ChildUndoNewAnchor),#selector(phase0GapKeepsFreshResult),#selector(phase0AbortAndRestart),#selector(phase0IndependentHiddenHintMutation)] {
            suite.addTest(Phase0UITests(selector:selector))
        }
        return suite
    }
    @MainActor private func launch(mutation:Bool = false) -> XCUIApplication {
        continueAfterFailure=false
        let app=XCUIApplication()
        app.launchArguments=["--uitest-store",UUID().uuidString,"--phase0","--phase0-test-controls"] + (mutation ? ["--phase0-hidden-hint-mutation"]:[])
        app.launch()
        let loaded = app.buttons["phase0-digit-1"].waitForExistence(timeout:20)
        let failure = app.staticTexts["phase0-load-error"]
        XCTAssertTrue(loaded, failure.exists ? failure.label : "Ziffernblock beim Start nicht erreichbar")
        return app
    }
    @MainActor private func reveal(_ e:XCUIElement,_ app:XCUIApplication) {
        for _ in 0..<8 { if e.isHittable { return }; app.scrollViews.firstMatch.swipeUp() }
        for _ in 0..<8 { if e.isHittable { return }; app.scrollViews.firstMatch.swipeDown() }
        XCTAssertTrue(e.isHittable)
    }
    @MainActor private func tap(_ id:String,_ app:XCUIApplication) { let e=app.buttons[id]; reveal(e,app); e.tap() }
    @MainActor private func answer(_ digit:String,_ app:XCUIApplication) {
        tap("phase0-digit-1",app); tap("phase0-digit-" + digit,app); tap("phase0-submit",app)
    }
    @MainActor private func ownTen(_ app:XCUIApplication,reverse:Bool = false) {
        for i in reverse ? [0,1,2]:[8,9] { tap("phase0-item-\(i)",app) }
        tap(reverse ? "phase0-place-right":"phase0-place-left",app)
    }
    @MainActor @objc func phase0Direct15() {
        let app=launch()
        XCTAssertEqual(app.staticTexts["phase0-draft"].label,"Antwort: —")
        answer("5",app); tap("phase0-finish",app)
        XCTAssertEqual(app.staticTexts["phase0-claim-attempt.result.correct"].label,"Dein abgegebenes Ergebnis stimmt.")
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.path.displayed"].exists)
    }
    @MainActor @objc func phase0Direct14() {
        let app=launch(); answer("4",app); tap("phase0-finish",app)
        XCTAssertEqual(app.staticTexts["phase0-claim-attempt.result.deviation"].label,"Die abgegebene Zahl passt noch nicht zu 8 + 7. Die Ursache bleibt offen.")
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.correct"].exists)
    }
    @MainActor @objc func phase0SyntheticCorrectionAndKeypad() {
        let app=launch(); tap("phase0-synthetic-correction",app)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.deviation"].exists)
        defer { XCUIDevice.shared.orientation = .portrait }
        for orientation in [UIDeviceOrientation.portrait,.landscapeLeft] {
            XCUIDevice.shared.orientation=orientation
            for i in 0..<10 { reveal(app.buttons["phase0-digit-\(i)"],app); XCTAssertTrue(app.buttons["phase0-digit-\(i)"].isEnabled) }
        }
        answer("5",app); tap("phase0-finish",app)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.result.correct"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.deviation"].exists)
    }
    @MainActor @objc func phase0OwnTenBothOrientations() {
        for reverse in [false,true] {
            let app=launch(); ownTen(app,reverse:reverse); tap("phase0-finish",app)
            XCTAssertEqual(app.staticTexts["phase0-claim-attempt.ten"].label,"Du hast einen Zehnerweg mit 10 und 5 gelegt, ohne vorherigen Hinweis der App auf diesen Schritt.")
            XCTAssertTrue(app.staticTexts["phase0-claim-attempt.path.displayed"].exists)
            XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.correct"].exists)
            app.terminate()
        }
    }
    @MainActor @objc func phase0HintTextAndNoMovement() {
        let app=launch(); tap("phase0-help",app)
        XCTAssertEqual(app.staticTexts["phase0-help-text"].label,"Du kannst zuerst die Acht zur Zehn ergänzen. Lege dafür zwei Plättchen von B nach A.")
        XCTAssertEqual(app.staticTexts["phase0-count-left"].label,"A: 8 Plättchen")
        let hint = app.staticTexts["phase0-help-text"].label
        let helpCount = app.staticTexts["phase0-logged-help-count"].label
        let left = app.buttons["phase0-place-left"]
        let right = app.buttons["phase0-place-right"]
        let spare = app.buttons["phase0-place-spare"]
        XCTAssertEqual(left.label, "In Feld A ablegen")
        XCTAssertEqual(right.label, "In Feld B ablegen")
        XCTAssertEqual(spare.label, "In die Ablage legen")
        tap("phase0-item-0", app)
        XCTAssertTrue(right.isEnabled)
        tap("phase0-item-8", app)
        XCTAssertGreaterThanOrEqual(app.buttons["phase0-item-8"].frame.width, 44)
        XCTAssertGreaterThanOrEqual(app.buttons["phase0-item-8"].frame.height, 44)
        XCTAssertTrue(left.isEnabled && spare.isEnabled)
        XCTAssertFalse(right.isEnabled)
        tap("phase0-digit-1", app)
        XCTAssertTrue(left.isEnabled)
        XCTAssertEqual(app.staticTexts["phase0-help-text"].label, hint)
        tap("phase0-clear", app)
        XCTAssertTrue(left.isEnabled)
        XCTAssertEqual(app.staticTexts["phase0-help-text"].label, hint)
        XCTAssertEqual(app.staticTexts["phase0-logged-help-count"].label, helpCount)
        tap("phase0-place-left",app)
        XCTAssertFalse(app.staticTexts["phase0-help-text"].exists)
        tap("phase0-help",app)
        XCTAssertEqual(app.staticTexts["phase0-help-text"].label,"In A liegen neun Plättchen. Lege noch ein Plättchen von B nach A. Dann liegen dort zehn.")
        XCTAssertEqual(app.staticTexts["phase0-count-left"].label,"A: 9 Plättchen")
        tap("phase0-item-9",app); tap("phase0-place-left",app); tap("phase0-help",app)
        XCTAssertTrue(app.staticTexts["phase0-help-text"].label.contains("kein weiteres Plättchen"))
        XCTAssertEqual(app.staticTexts["phase0-count-left"].label,"A: 10 Plättchen")
        tap("phase0-finish",app)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.ten.guided"].exists)
    }
    @MainActor @objc func phase0AppDemoAndRememberedHelp() {
        let app=launch(); tap("phase0-demo",app)
        XCTAssertEqual(app.staticTexts["phase0-count-left"].label,"A: 10 Plättchen")
        XCTAssertTrue(app.staticTexts["phase0-event-trace"].label.contains("material.moved:app"))
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.path.displayed"].exists)
        tap("phase0-undo",app)
        XCTAssertTrue(app.staticTexts["phase0-event-trace"].label.contains("action.undone:app"))
        ownTen(app); tap("phase0-finish",app)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.ten.guided"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.ten"].exists)
    }
    @MainActor @objc func phase0ChildUndoNewAnchor() {
        let app=launch(); ownTen(app); tap("phase0-help",app)
        tap("phase0-item-0",app); tap("phase0-place-spare",app); tap("phase0-undo",app)
        tap("phase0-finish",app)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.ten.guided"].exists)
        XCTAssertTrue(app.staticTexts["phase0-claim-history.ten.displayed"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.ten"].exists)
    }
    @MainActor @objc func phase0GapKeepsFreshResult() {
        let app=launch(); answer("5",app); tap("phase0-gap",app)
        XCTAssertEqual(app.staticTexts["phase0-answer-activity"].label,"Antwortaktivität: unbekannt")
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.result.correct"].exists)
        answer("5",app)
        // Vollstaendige frische Beobachtung aller 15 Items, nicht bloss zwei
        // alte Positionen aus einem vor der Luecke gespeicherten Bild.
        for i in 0..<8 { tap("phase0-item-\(i)",app) }; tap("phase0-place-right",app)
        for i in 8..<15 { tap("phase0-item-\(i)",app) }; tap("phase0-place-left",app)
        for i in 0..<3 { tap("phase0-item-\(i)",app) }; tap("phase0-place-left",app)
        tap("phase0-finish",app)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.result.correct"].exists)
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.path.displayed"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.ten"].exists)
        XCTAssertFalse(app.staticTexts["phase0-claim-attempt.ten.guided"].exists)
    }
    @MainActor @objc func phase0AbortAndRestart() {
        let app=launch(); answer("5",app); tap("phase0-digit-1",app); tap("phase0-digit-6",app)
        app.terminate(); app.launch()
        XCTAssertTrue(app.staticTexts["phase0-draft"].waitForExistence(timeout:20))
        XCTAssertEqual(app.staticTexts["phase0-draft"].label,"Antwort: 16")
        XCTAssertTrue(app.staticTexts["phase0-no-claim"].exists)
        XCTAssertEqual(app.staticTexts["phase0-answer-activity"].label,"Antwortaktivität: wahr")
        tap("phase0-new",app)
        XCTAssertTrue(app.buttons["phase0-keep-page"].waitForExistence(timeout: 8))
        tap("phase0-keep-page",app)
        XCTAssertTrue(app.staticTexts["phase0-draft"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["phase0-draft"].label,"Antwort: 16")
        tap("phase0-new",app)
        XCTAssertTrue(app.buttons["phase0-confirm-new"].waitForExistence(timeout: 8))
        tap("phase0-confirm-new",app)
        XCTAssertTrue(app.staticTexts["phase0-draft"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["phase0-draft"].label,"Antwort: —")
        ownTen(app); answer("5",app); tap("phase0-finish",app)
        app.terminate(); app.launch()
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.result.correct"].waitForExistence(timeout:20))
        XCTAssertTrue(app.staticTexts["phase0-claim-attempt.ten"].exists)
        XCTAssertFalse(app.buttons["phase0-finish"].isEnabled)
        tap("phase0-new",app); ownTen(app); answer("5",app); tap("phase0-abort",app)
        app.terminate(); app.launch()
        XCTAssertTrue(app.staticTexts["phase0-no-claim"].waitForExistence(timeout:20))
        XCTAssertFalse(app.buttons["phase0-finish"].isEnabled)
        tap("phase0-new",app); answer("5",app); tap("phase0-help",app); tap("phase0-gap",app); tap("phase0-finish",app)
        app.terminate(); app.launch()
        XCTAssertTrue(app.staticTexts["phase0-no-claim"].waitForExistence(timeout:20))
        XCTAssertEqual(app.staticTexts["phase0-help-state"].label,"Zielhilfe: wahr")
        XCTAssertEqual(app.staticTexts["phase0-answer-activity"].label,"Antwortaktivität: unbekannt")
        XCTAssertFalse(app.buttons["phase0-finish"].isEnabled)
    }
    @MainActor @objc func phase0IndependentHiddenHintMutation() {
        // Der Beobachter liest die tatsächliche fremde UI-Hierarchie, nicht die
        // Surface-Deklaration als Ersatz für den sichtbaren Bildschirm.
        let app=launch(mutation:true)
        XCTAssertTrue(app.staticTexts["phase0-unlogged-hint"].exists)
        XCTAssertTrue(app.staticTexts["phase0-unlogged-hint"].label.contains("zehn"))
        let reported=app.staticTexts["phase0-logged-help-count"].label
        let independentSurfaceMatchesLog = !app.staticTexts["phase0-unlogged-hint"].exists || reported != "Protokollierte Hilfen: 0"
        XCTAssertFalse(independentSurfaceMatchesLog,"Verschwiegener sichtbarer Zielhinweis muss sperren.")
    }
}
