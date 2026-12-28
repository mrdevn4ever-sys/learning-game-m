import UIKit
import XCTest

final class ReiseheftUITests: XCTestCase {
    @MainActor private func start() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        app.launch()
        XCTAssertTrue(app.buttons["profil-wechseln"].waitForExistence(timeout: 20))
        return app
    }

    @MainActor private func tap(_ id: String, in app: XCUIApplication) {
        let button = app.buttons[id]
        XCTAssertTrue(button.exists || button.waitForExistence(timeout: 10), id)
        var erreichbar = button.isHittable
        for _ in 0..<4 {
            if erreichbar { break }
            app.swipeUp()
            erreichbar = button.isHittable
        }
        for _ in 0..<4 {
            if erreichbar { break }
            app.swipeDown()
            erreichbar = button.isHittable
        }
        XCTAssertTrue(erreichbar, id)
        button.tap()
        if id == "leseprobe-tipp" { stimmeEntschieden(app) }
    }

    @MainActor func testErwachsenenberichtBeiVerbrauchterZeitNurAlsGesperrterEinstieg() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft", "--uitest-zeitpause"]
        app.launch()
        for runde in 0..<2 {
            if runde == 1 { app.terminate(); app.launch() }
            let bericht = app.buttons["reise-bericht"]
            XCTAssertTrue(bericht.waitForExistence(timeout: 15))
            XCTAssertTrue(bericht.isEnabled)
            XCTAssertTrue(app.buttons["reise-erwachsene"].isEnabled)
            XCTAssertFalse(app.buttons["station-lernreise"].exists)
            XCTAssertFalse(app.buttons["weiterlernen"].exists)
            XCTAssertFalse(app.buttons["lernreise-export"].exists)
            XCTAssertFalse(app.descendants(matching: .any)["familie-idee"].exists)
            if !bericht.isHittable { app.swipeUp() }
            XCTAssertTrue(bericht.isHittable)
        }
    }

    @MainActor func testLuzernRouteBelongsToProfileAfterRestart() {
        let app = start()
        let train = app.buttons["reiseweg-zug"]
        let boat = app.buttons["reiseweg-schiff"]
        let prompt = app.staticTexts["reiseweg-impuls"]
        XCTAssertTrue(train.waitForExistence(timeout: 8))
        XCTAssertFalse(train.isSelected)
        XCTAssertFalse(boat.isSelected)
        tap("reiseweg-zug", in: app)
        XCTAssertTrue(train.isSelected)
        XCTAssertTrue(prompt.label.contains("Brücke"))

        tap("profil-wechseln", in: app)
        tap("profil-hase", in: app)
        XCTAssertFalse(train.isSelected)
        XCTAssertFalse(boat.isSelected)
        tap("reiseweg-schiff", in: app)
        app.terminate()
        app.launch()
        XCTAssertTrue(boat.waitForExistence(timeout: 10))
        XCTAssertTrue(boat.isSelected)
        XCTAssertFalse(train.isSelected)
        XCTAssertTrue(prompt.label.contains("Wellen"))

        tap("profil-wechseln", in: app)
        tap("profil-original", in: app)
        XCTAssertTrue(train.isSelected)
        XCTAssertFalse(boat.isSelected)
        XCTAssertTrue(prompt.label.contains("Brücke"))
    }

    @MainActor func testSwitchingLuzernRouteKeepsReadingHelpAndPage() {
        let app = start()
        tap("reiseweg-schiff", in: app)
        tap("station-lesen", in: app)
        let card = app.staticTexts["leseprobe-text"]
        XCTAssertTrue(card.waitForExistence(timeout: 8))
        let word = card.label
        tap("leseprobe-tipp", in: app)
        let tip = app.staticTexts["leseprobe-tipptext"]
        XCTAssertTrue(tip.waitForExistence(timeout: 8))
        app.navigationBars.buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["reiseweg-schiff"].isSelected)
        tap("reiseweg-zug", in: app)
        XCTAssertTrue(app.buttons["reiseweg-zug"].isSelected)
        XCTAssertFalse(app.buttons["reiseweg-schiff"].isSelected)
        tap("weiterlernen", in: app)
        XCTAssertTrue(card.waitForExistence(timeout: 8))
        XCTAssertEqual(card.label, word)
        XCTAssertTrue(tip.waitForExistence(timeout: 8))
    }

    // Der Tippknopf nimmt schon während der Stimmenprüfung einen Wunsch
    // entgegen. Erst danach steht fest, welcher Tonzweig geprüft wird.
    @MainActor private func stimmeEntschieden(_ app: XCUIApplication) {
        let entschieden = NSPredicate(format: "(identifier == %@ AND enabled == 1) OR identifier == %@",
                                       "leseprobe-ton-auftrag", "leseprobe-ohne-stimme")
        let zeichen = app.descendants(matching: .any).matching(entschieden).firstMatch
        XCTAssertTrue(zeichen.waitForExistence(timeout: 15), "Stimme oder Textalternative fehlt")
    }

    @MainActor func testReadingHintCanBeRepeatedOrReadWithoutAVoice() {
        let app = start()
        tap("station-lesen", in: app)
        tap("leseprobe-tipp", in: app)
        let tip = app.staticTexts["leseprobe-tipptext"]
        XCTAssertTrue(tip.waitForExistence(timeout: 8))
        let text = tip.label
        XCTAssertFalse(text.isEmpty)
        let listen = app.buttons["leseprobe-tipp-hoeren"]
        let unavailable = app.staticTexts["leseprobe-ohne-stimme"]
        if listen.waitForExistence(timeout: 8) {
            XCTAssertFalse(unavailable.exists)
            tap("leseprobe-tipp-hoeren", in: app)
            tap("leseprobe-tipp-hoeren", in: app)
        } else {
            XCTAssertTrue(unavailable.exists)
        }
        XCTAssertEqual(tip.label, text)
        XCTAssertFalse(app.buttons["leseprobe-pruefen"].isEnabled)
        XCTAssertFalse(app.staticTexts["leseprobe-antwort"].exists)
    }

    /// Die Doppelberührung oben kann noch in die Vorbereitung fallen.
    /// Hier muss der Player jeden Start einzeln bestätigen.
    @MainActor func testReadingHintReportsTwoPlaybackStarts() {
        let app = start()
        tap("station-lesen", in: app)
        tap("leseprobe-tipp", in: app)
        let tip = app.staticTexts["leseprobe-tipptext"]
        XCTAssertTrue(tip.waitForExistence(timeout: 8))
        let original = tip.label
        let listen = app.buttons["leseprobe-tipp-hoeren"]
        if !listen.waitForExistence(timeout: 8) {
            XCTAssertTrue(app.staticTexts["leseprobe-ohne-stimme"].exists)
            XCTAssertFalse(original.isEmpty)
            print("Lesetipp ohne installierte Stimme. Nur Textalternative geprüft.")
        } else {
            for status in ["Tipp gestartet", "Tipp erneut gestartet"] {
                tap("leseprobe-tipp-hoeren", in: app)
                let started = app.buttons.matching(identifier: "leseprobe-tipp-hoeren")
                    .matching(NSPredicate(format: "value == %@", status)).firstMatch
                XCTAssertTrue(started.waitForExistence(timeout: 25), status)
                XCTAssertFalse(app.staticTexts["vorlesen-erneut"].exists)
            }
            print("Lesetipp mit zwei bestätigten Wiedergabestarts")
        }
        XCTAssertEqual(tip.label, original)
        XCTAssertFalse(app.buttons["leseprobe-pruefen"].isEnabled)
        XCTAssertFalse(app.staticTexts["leseprobe-antwort"].exists)
    }

    @MainActor func testReadingChoicesDoNotRequestTheProtectedText() {
        let app = start()
        tap("station-lesen", in: app)
        tap("leseprobe-weiter", in: app)
        tap("leseprobe-weiter", in: app)
        let karte = app.staticTexts["leseprobe-text"]
        XCTAssertTrue(karte.waitForExistence(timeout: 8))
        XCTAssertTrue(karte.label.contains("im Boot"))
        let wahl = app.buttons["leseprobe-ton-auswahl"]
        let verfügbar = wahl.waitForExistence(timeout: 10)
            && wahl.wait(for: \.isEnabled, toEqual: true, timeout: 15)
        if verfügbar {
            XCTAssertTrue(app.buttons["leseprobe-ton-auftrag"].exists)
            XCTAssertTrue(app.buttons["leseprobe-ton-lesetext"].exists)
            tap("leseprobe-ton-auswahl", in: app)
            XCTAssertFalse(app.buttons["leseprobe-pruefen"].isEnabled)
        } else {
            XCTAssertTrue(app.staticTexts["leseprobe-ohne-stimme"].waitForExistence(timeout: 8))
        }
        tap("leseprobe-wahl-2", in: app)
        tap("leseprobe-pruefen", in: app)
        let bericht = app.staticTexts["leseprobe-zugang"]
        XCTAssertTrue(bericht.waitForExistence(timeout: 8))
        XCTAssertTrue(bericht.label.contains(verfügbar ? "Antwortmöglichkeiten" : "Kein getrennter Vorlesewunsch"))
        XCTAssertFalse(bericht.label.contains("Lesetext –"))
        XCTAssertTrue(bericht.label.contains("selbst gelesen oder gehört"))
    }

    @MainActor func testReadingBookmarkRestoresOwnPage() {
        let app = start()
        tap("station-lesen", in: app)
        XCTAssertTrue(app.staticTexts["leseprobe-text"].waitForExistence(timeout: 8))
        tap("leseprobe-wahl-1", in: app)
        tap("leseprobe-pruefen", in: app)
        tap("leseprobe-weiter", in: app)
        tap("leseprobe-tipp", in: app)
        XCTAssertTrue(app.staticTexts["leseprobe-tipptext"].waitForExistence(timeout: 6))
        app.terminate()
        app.launch()
        tap("weiterlernen", in: app)
        XCTAssertTrue(app.staticTexts["leseprobe-text"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["leseprobe-text"].label, "Schiff")
        XCTAssertTrue(app.staticTexts["leseprobe-tipptext"].exists)
    }

    @MainActor func testSchreibblattChoiceAndCorrection() {
        let app = start()
        tap("station-schreiben", in: app)
        XCTAssertFalse(app.buttons["blatt-bestaetigen"].isEnabled)
        tap("blatt-ziffer-6", in: app)
        tap("blatt-ziffer-5", in: app)
        tap("blatt-bestaetigen", in: app)
        XCTAssertTrue(app.staticTexts["blatt-bestaetigt"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["blatt-bestaetigt"].label.contains("5"))
        tap("blatt-neu", in: app)
        XCTAssertFalse(app.buttons["blatt-bestaetigen"].isEnabled)
    }

    @MainActor func testFingerStrokeStaysUnconfirmedAndCanBeCorrected() {
        let app = start()
        tap("station-schreiben", in: app)
        let canvas = app.descendants(matching: .any).matching(identifier: "blatt-feld").firstMatch
        let read = app.buttons["blatt-lesen"]
        let result = app.staticTexts["blatt-bestaetigt"]
        XCTAssertTrue(canvas.waitForExistence(timeout: 10))
        XCTAssertFalse(read.isEnabled)
        let top = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        let bottom = canvas.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        top.press(forDuration: 0.15, thenDragTo: bottom)
        XCTAssertTrue(read.wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertFalse(app.buttons["blatt-bestaetigen"].isEnabled)
        tap("blatt-lesen", in: app)
        XCTAssertEqual(app.staticTexts["blatt-wahl"].label, "Deine Wahl: 1")
        XCTAssertFalse(result.exists)
        tap("blatt-ziffer-7", in: app)
        XCTAssertFalse(result.exists)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(result.label, "Du hast die Ziffer 7 gewählt.")
        XCTAssertTrue(read.isEnabled)
        tap("blatt-leeren", in: app)
        XCTAssertFalse(read.isEnabled)
        XCTAssertFalse(result.exists)
    }

    @MainActor func testBestaetigteLesartBleibtKeineOffeneFrage() {
        let app = start()
        tap("station-schreiben", in: app)
        let feld = app.descendants(matching: .any).matching(identifier: "blatt-feld").firstMatch
        let frage = app.staticTexts["blatt-vorschlag"]
        let ergebnis = app.staticTexts["blatt-bestaetigt"]
        XCTAssertTrue(feld.waitForExistence(timeout: 10))
        let oben = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.18))
        let unten = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.82))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        XCTAssertTrue(app.buttons["blatt-lesen"].wait(for: \.isEnabled, toEqual: true, timeout: 8))
        for runde in 0..<2 {
            tap("blatt-lesen", in: app)
            if runde == 1 {
                let erneut = app.alerts.buttons["Neu lesen"]
                XCTAssertTrue(erneut.waitForExistence(timeout: 8))
                erneut.tap()
            }
            XCTAssertTrue(frage.waitForExistence(timeout: 8))
            XCTAssertEqual(frage.label, "Ich lese vielleicht 1. Stimmt das?")
            XCTAssertFalse(ergebnis.exists)
            tap("blatt-bestaetigen", in: app)
            XCTAssertTrue(ergebnis.waitForExistence(timeout: 8))
            XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 1 gewählt.")
            XCTAssertTrue(frage.waitForNonExistence(timeout: 8))
            XCTAssertFalse(app.buttons["blatt-bestaetigen"].isEnabled)
        }
        tap("blatt-ziffer-5", in: app)
        XCTAssertTrue(ergebnis.waitForNonExistence(timeout: 8))
        XCTAssertFalse(frage.exists)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 5 gewählt.")
        tap("blatt-lesen", in: app)
        let behalten = app.alerts.buttons["Meine Wahl behalten"]
        XCTAssertTrue(behalten.waitForExistence(timeout: 8))
        behalten.tap()
        XCTAssertTrue(behalten.waitForNonExistence(timeout: 8))
        XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 5 gewählt.")
        XCTAssertFalse(frage.exists)
    }

    /// Sichtbare Tinte prüfen, unabhängig vom gespeicherten PKDrawing
    /// und dem Vorschlag. Nur den inneren Bereich ohne Rahmen auswerten.
    /// Keine Datei und keinen Anhang mit dem Bild anlegen.
    @MainActor private func randstrichSichtbar(_ feld: XCUIElement) -> Bool {
        let bild = feld.screenshot().image
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let rect = CGRect(x: 0, y: 0, width: 160, height: 100)
        let normal = UIGraphicsImageRenderer(size: rect.size, format: format).image { _ in
            bild.draw(in: rect)
        }
        var grau = [UInt8](repeating: 255, count: 160 * 100)
        let gelesen: Bool = grau.withUnsafeMutableBytes { (p: UnsafeMutableRawBufferPointer) in
            guard let cg = normal.cgImage,
                  let bildfläche = CGContext(data: p.baseAddress, width: 160, height: 100,
                                             bitsPerComponent: 8, bytesPerRow: 160,
                                             space: CGColorSpaceCreateDeviceGray(),
                                             bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            bildfläche.draw(cg, in: rect)
            return true
        }
        guard gelesen else { XCTFail("Sichtprüfung des Schreibfelds nicht möglich"); return false }
        var rechts = 0, mitte = 0
        for y in 30..<70 {
            if (125...150).contains(where: { grau[160 * y + $0] < 145 }) { rechts += 1 }
            if (64...96).contains(where: { grau[160 * y + $0] < 145 }) { mitte += 1 }
        }
        return rechts >= 32 && mitte <= 4
    }

    @MainActor func testRechenblattRandstrichNachDrehungUndFeldwechsel() {
        let app = start()
        let gerät = XCUIDevice.shared
        defer { gerät.orientation = .portrait }
        gerät.orientation = .landscapeLeft
        tap("station-schreiben", in: app)
        tap("blatt-rechnen", in: app)
        let feld = app.descendants(matching: .any).matching(identifier: "zeichen-stift").firstMatch
        let lesen = app.buttons["zeichen-lesen"]
        let folge = app.staticTexts["zeichen-folge"]
        XCTAssertTrue(feld.waitForExistence(timeout: 10))
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        XCTAssertFalse(randstrichSichtbar(feld))
        let oben = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.86, dy: 0.20))
        let unten = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.86, dy: 0.8))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        XCTAssertTrue(lesen.wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertTrue(randstrichSichtbar(feld))
        tap("zeichen-lesen", in: app)
        XCTAssertFalse(folge.exists)
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1")
        tap("zeichen-weiter", in: app)
        tap("zeichen-taste-5", in: app)
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1, 5")
        gerät.orientation = .portrait
        tap("zeichen-feld-0", in: app)
        XCTAssertGreaterThan(app.frame.height, app.frame.width)
        XCTAssertTrue(lesen.isEnabled)
        XCTAssertTrue(randstrichSichtbar(feld))
        XCTAssertEqual(folge.label, "1, 5")
        tap("zeichen-lesen", in: app)
        let erneut = app.alerts.buttons["Neu lesen"]
        XCTAssertTrue(erneut.waitForExistence(timeout: 8))
        erneut.tap()
        XCTAssertTrue(folge.waitForNonExistence(timeout: 8))
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1, 5")
        tap("zeichen-leeren", in: app)
        XCTAssertTrue(folge.waitForNonExistence(timeout: 8))
        XCTAssertFalse(randstrichSichtbar(feld))
    }

    @MainActor func testSchreibblattTwoDigitsNeedSeparateConfirmationAndStayInOrder() {
        let app = start()
        tap("station-schreiben", in: app)
        let result = app.staticTexts["blatt-bestaetigt"]
        let add = app.buttons["blatt-zweite"]
        let confirm = app.buttons["blatt-bestaetigen"]
        XCTAssertTrue(add.waitForExistence(timeout: 8))
        tap("blatt-ziffer-1", in: app)
        XCTAssertFalse(add.isEnabled)
        tap("blatt-bestaetigen", in: app)
        tap("blatt-zweite", in: app)
        XCTAssertFalse(result.exists)
        XCTAssertFalse(confirm.isEnabled)
        tap("blatt-ziffer-5", in: app)
        XCTAssertFalse(result.exists)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(result.label, "Deine Ziffern: 15")

        tap("blatt-feldwahl-1", in: app)
        tap("blatt-ziffer-5", in: app)
        XCTAssertFalse(result.exists)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(result.label, "Deine Ziffern: 55")
        tap("blatt-feldwahl-2", in: app)
        tap("blatt-leeren", in: app)
        XCTAssertFalse(result.exists)
        XCTAssertFalse(confirm.isEnabled)
        tap("blatt-ziffer-1", in: app)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(result.label, "Deine Ziffern: 51")

        tap("blatt-neu", in: app)
        XCTAssertFalse(result.exists)
        XCTAssertFalse(app.buttons["blatt-feldwahl-2"].exists)
        XCTAssertFalse(add.isEnabled)
        XCTAssertFalse(confirm.isEnabled)
    }

    @MainActor func testIndependentProfileDrafts() {
        let app = start()
        tap("station-rechnen", in: app)
        tap("phase0-digit-1", in: app)
        XCTAssertEqual(app.staticTexts["phase0-draft"].label, "Antwort: 1")
        app.navigationBars.buttons.firstMatch.tap()
        tap("profil-wechseln", in: app)
        tap("profil-hase", in: app)
        tap("station-rechnen", in: app)
        XCTAssertTrue(app.staticTexts["phase0-draft"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.staticTexts["phase0-draft"].label, "Antwort: —")
        app.navigationBars.buttons.firstMatch.tap()
        tap("profil-wechseln", in: app)
        tap("profil-original", in: app)
        tap("weiterlernen", in: app)
        XCTAssertTrue(app.staticTexts["phase0-draft"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.staticTexts["phase0-draft"].label, "Antwort: 1")
    }

    @MainActor func testFinishBerggrussWithoutNote() {
        let app = start()
        tap("station-zeigen", in: app)
        for id in ["hand", "faust", "hand", "check", "skip"] {
            tap("praxis-" + id, in: app)
        }
        XCTAssertTrue(app.buttons["praxis-nochmals"].waitForExistence(timeout: 8))
    }
}

/// Prozessstart und Speicher des Zielprozesses, getrennt von den übrigen
/// UI-Fällen. Jeder Start verwendet ausschliesslich eine neue Testablage.
final class BetriebUITests: XCTestCase {
    @MainActor private func neu() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        return app
    }

    @MainActor private func bereit(_ app: XCUIApplication) -> Bool {
        let ziel = app.buttons["station-lernreise"]
        return ziel.waitForExistence(timeout: 20)
            && ziel.wait(for: \.isEnabled, toEqual: true, timeout: 3)
            && ziel.wait(for: \.isHittable, toEqual: true, timeout: 3)
            && app.state == .runningForeground
    }

    @MainActor func testBetriebsprobeStartBisLernreise() {
        continueAfterFailure = false
        let uhr = ContinuousClock()
        #if targetEnvironment(simulator)
        let plattform = "simulator"
        #else
        let plattform = "geraet"
        #endif
        for nr in 1...5 {
            let app = neu()
            app.terminate()
            let beginn = uhr.now
            app.launch()
            guard bereit(app) else { return XCTFail("Lernreise beim Start nicht bedienbar") }
            let (s, a) = beginn.duration(to: uhr.now).components
            let us = s * 1_000_000 + (a + 999_999_999_999) / 1_000_000_000_000
            app.buttons["station-lernreise"].tap()
            let klasse = app.buttons["lernreise-klasse"]
            guard klasse.waitForExistence(timeout: 15),
                  klasse.wait(for: \.isEnabled, toEqual: true, timeout: 3) else {
                return XCTFail("Die Lernreise hat sich nicht geöffnet")
            }
            print("ChnobelBetrieb1|\(plattform)|start|\(nr)|\(us)")
            app.terminate()
        }
    }

    @MainActor func testBetriebsprobeSpeicherBeimWegwechsel() {
        continueAfterFailure = false
        let app = neu()
        app.launch()
        guard bereit(app) else { return XCTFail("Reiseheft noch nicht bereit") }
        let zug = app.buttons["reiseweg-zug"]
        let schiff = app.buttons["reiseweg-schiff"]
        XCTAssertTrue(zug.waitForExistence(timeout: 8))
        XCTAssertTrue(schiff.waitForExistence(timeout: 8))
        XCTAssertFalse(zug.isSelected)
        XCTAssertFalse(schiff.isSelected)
        let optionen = XCTMeasureOptions()
        optionen.iterationCount = 5
        measure(metrics: [XCTMemoryMetric(application: app)], options: optionen) {
            zug.tap()
            XCTAssertTrue(zug.wait(for: \.isSelected, toEqual: true, timeout: 5))
            schiff.tap()
            XCTAssertTrue(schiff.wait(for: \.isSelected, toEqual: true, timeout: 5))
            XCTAssertFalse(zug.isSelected)
        }
        XCTAssertTrue(schiff.isSelected)
        app.terminate()
    }
}
