import UIKit
import XCTest

final class ReiseheftUITests: XCTestCase {
    @MainActor private func start() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        print("ChnobelEinstieg1|start")
        app.launch()
        app.prüfeReiseheftStart()
        XCTAssertTrue(app.buttons["profil-wechseln"].waitForExistence(timeout: 20))
        XCTAssertTrue(app.buttons["profil-wechseln"].wait(for: \.isEnabled, toEqual: true, timeout: 8))
        return app
    }

    @MainActor private func tap(_ id: String, in app: XCUIApplication) {
        let button = app.buttons[id]
        XCTAssertTrue(button.exists || button.waitForExistence(timeout: 10), id)
        if id.hasPrefix("blatt-") || id.hasPrefix("zeichen-") {
            blattSuchen(id, knopf: button, in: app)
            guard button.isHittable, button.isEnabled else { return XCTFail("Knopf nicht bedienbar: " + id) }
            button.tap()
            return
        }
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
            XCTAssertTrue(app.descendants(matching: .any)["reisezeit-pause"].waitForExistence(timeout: 8))
            XCTAssertTrue(bericht.wait(for: \.isEnabled, toEqual: true, timeout: 8))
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
            tap("leseprobe-ton-stopp", in: app)
            let aktiv = app.buttons.matching(identifier: "leseprobe-tipp-hoeren")
                .matching(NSPredicate(format: "value IN %@", ["Tipp gestartet", "Tipp erneut gestartet",
                                                              "Ton wird vorbereitet"] as NSArray)).firstMatch
            XCTAssertTrue(aktiv.waitForNonExistence(timeout: 8))
            XCTAssertTrue(listen.exists && listen.isEnabled)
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

    /// Nie zum Scrollen über das Zeichenfeld streichen. Bei 14 Punkten
    /// Innenabstand liegt dieser Weg rechts ausserhalb beider Zeichenflächen.
    @MainActor private func blattSuchen(_ id: String, knopf: XCUIElement, in app: XCUIApplication) {
        if !knopf.isHittable {
            let seite = app.scrollViews.containing(.button, identifier: id).firstMatch
            guard seite.exists else { return XCTFail("Blatt nicht gefunden: " + id) }
            let x = 1 - 8 / max(32, seite.frame.width)
            let oben = seite.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.25))
            let unten = seite.coordinate(withNormalizedOffset: CGVector(dx: x, dy: 0.72))
            for versuch in 0..<8 {
                if knopf.isHittable { break }
                let nachOben = knopf.frame.isEmpty ? versuch >= 4 : knopf.frame.midY < seite.frame.midY
                if nachOben {
                    oben.press(forDuration: 0.12, thenDragTo: unten)
                } else {
                    unten.press(forDuration: 0.12, thenDragTo: oben)
                }
            }
        }
    }

    /// Nur zum Knopf scrollen. Sein Ziel muss nach dem Antippen von selbst
    /// erreichbar sein. Der rechte Rand bleibt auch im Hochformat frei von Tinte.
    @MainActor private func blattSprung(_ id: String, zu ziel: XCUIElement, in app: XCUIApplication) {
        let knopf = app.buttons[id]
        guard knopf.waitForExistence(timeout: 8) else { return XCTFail("Sprung fehlt: " + id) }
        blattSuchen(id, knopf: knopf, in: app)
        guard knopf.isEnabled, knopf.isHittable else { return XCTFail("Knopf nicht bedienbar: " + id) }
        knopf.tap()
        XCTAssertTrue(ziel.wait(for: \.isHittable, toEqual: true, timeout: 8), "Sprungziel nicht sichtbar: " + id)
    }

    @MainActor private func blattSeiteWechseln(_ id: String, feld: XCUIElement, taste: XCUIElement,
                                                in app: XCUIApplication) {
        let knopf = app.buttons[id]
        XCTAssertTrue(knopf.waitForExistence(timeout: 8))
        let vorher = knopf.label
        let danach: String
        switch vorher {
        case "Schreibfläche nach rechts": danach = "Schreibfläche nach links"
        case "Schreibfläche nach links": danach = "Schreibfläche nach rechts"
        case "Schreibfläche nach unten": danach = "Schreibfläche nach oben"
        case "Schreibfläche nach oben": danach = "Schreibfläche nach unten"
        default: return XCTFail("Unverständliche Lage der Schreibfläche: " + vorher)
        }
        blattSprung(id, zu: feld, in: app)
        XCTAssertTrue(knopf.wait(for: \.label, toEqual: danach, timeout: 8))
        XCTAssertTrue(taste.waitForExistence(timeout: 8))
        switch vorher {
        case "Schreibfläche nach rechts": XCTAssertGreaterThan(feld.frame.minX, taste.frame.maxX)
        case "Schreibfläche nach links": XCTAssertLessThan(feld.frame.maxX, taste.frame.minX)
        case "Schreibfläche nach unten": XCTAssertGreaterThan(feld.frame.minY, taste.frame.maxY)
        default: XCTAssertLessThan(feld.frame.maxY, taste.frame.minY)
        }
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
        if !feld.isHittable || !app.frame.contains(feld.frame) {
            blattSprung("blatt-zu-stift", zu: feld, in: app)
        }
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
            if runde == 0 {
                let taste = app.buttons["blatt-ziffer-1"]
                blattSeiteWechseln("blatt-seite", feld: feld, taste: taste, in: app)
                XCTAssertTrue(app.buttons["blatt-lesen"].isEnabled)
                blattSprung("blatt-zu-tasten", zu: taste, in: app)
                blattSprung("blatt-zu-rueckfrage", zu: frage, in: app)
                XCTAssertEqual(frage.label, "Ich lese vielleicht 1. Stimmt das?")
                XCTAssertEqual(app.staticTexts["blatt-wahl"].label, "Deine Wahl: 1")
                XCTAssertFalse(ergebnis.exists)
            }
            tap("blatt-bestaetigen", in: app)
            XCTAssertTrue(ergebnis.waitForExistence(timeout: 8))
            XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 1 gewählt.")
            XCTAssertTrue(frage.waitForNonExistence(timeout: 8))
            XCTAssertFalse(app.buttons["blatt-zu-rueckfrage"].exists)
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
    @MainActor private func blattPixel(_ feld: XCUIElement) -> [UInt8]? {
        guard feld.exists, feld.isHittable, feld.frame.width >= 44, feld.frame.height >= 44 else {
            XCTFail("Schreibfeld ist für die Sichtprüfung nicht erreichbar")
            return nil
        }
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
        guard gelesen else {
            XCTFail("Sichtprüfung des Schreibfelds nicht möglich")
            return nil
        }
        return grau
    }

    @MainActor private func blattOhneTinte(_ feld: XCUIElement) -> Bool {
        guard let grau = blattPixel(feld) else { return false }
        // Den Rahmen und seine gerundeten Ecken auslassen. Auch kurze
        // Striche, einzelne Punkte und die Mitte müssen leer sein.
        for y in 4..<96 {
            let rand = y < 12 || y >= 88 ? 12 : 4
            for x in rand..<(160 - rand) where grau[y * 160 + x] < 145 { return false }
        }
        return true
    }

    @MainActor private func randstrichSichtbar(_ feld: XCUIElement) -> Bool {
        guard let grau = blattPixel(feld) else { return false }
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
        if app.buttons["zeichen-direkt"].exists {
            blattSprung("zeichen-direkt", zu: feld, in: app)
        }
        if !feld.isHittable || !app.frame.contains(feld.frame) {
            blattSprung("zeichen-zu-stift", zu: feld, in: app)
        }
        XCTAssertFalse(randstrichSichtbar(feld))
        XCTAssertTrue(blattOhneTinte(feld))
        let oben = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.86, dy: 0.20))
        let unten = feld.coordinate(withNormalizedOffset: CGVector(dx: 0.86, dy: 0.8))
        oben.press(forDuration: 0.15, thenDragTo: unten)
        XCTAssertTrue(lesen.wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertTrue(randstrichSichtbar(feld))
        XCTAssertFalse(blattOhneTinte(feld))
        let taste = app.buttons["zeichen-taste-1"]
        blattSeiteWechseln("zeichen-seite", feld: feld, taste: taste, in: app)
        XCTAssertTrue(randstrichSichtbar(feld))
        XCTAssertTrue(lesen.isEnabled)
        tap("zeichen-lesen", in: app)
        let frage = app.staticTexts["zeichen-vorschlag"]
        XCTAssertTrue(frage.wait(for: \.isHittable, toEqual: true, timeout: 8))
        blattSprung("zeichen-zu-rueckfrage", zu: frage, in: app)
        XCTAssertEqual(frage.label, "Ich lese vielleicht 1. Stimmt das?")
        XCTAssertFalse(folge.exists)
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1")
        XCTAssertTrue(frage.waitForNonExistence(timeout: 8))
        XCTAssertFalse(app.buttons["zeichen-zu-rueckfrage"].exists)
        tap("zeichen-weiter", in: app)
        tap("zeichen-taste-5", in: app)
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1, 5")
        blattSprung("zeichen-zu-feldern", zu: app.buttons["zeichen-feld-0"], in: app)
        gerät.orientation = .portrait
        tap("zeichen-feld-0", in: app)
        XCTAssertGreaterThan(app.frame.height, app.frame.width)
        blattSprung("zeichen-zu-stift", zu: feld, in: app)
        blattSprung("zeichen-zu-tasten", zu: taste, in: app)
        blattSprung("zeichen-zu-stift", zu: feld, in: app)
        XCTAssertTrue(lesen.isEnabled)
        XCTAssertTrue(randstrichSichtbar(feld))
        XCTAssertEqual(folge.label, "1, 5")
        tap("zeichen-lesen", in: app)
        let erneut = app.alerts.buttons["Neu lesen"]
        XCTAssertTrue(erneut.waitForExistence(timeout: 8))
        erneut.tap()
        XCTAssertTrue(folge.waitForNonExistence(timeout: 8))
        XCTAssertTrue(frage.wait(for: \.isHittable, toEqual: true, timeout: 8))
        tap("zeichen-bestaetigen", in: app)
        XCTAssertEqual(folge.label, "1, 5")
        tap("zeichen-leeren", in: app)
        XCTAssertTrue(folge.waitForNonExistence(timeout: 8))
        if !feld.isHittable || !app.frame.contains(feld.frame) {
            blattSprung("zeichen-zu-stift", zu: feld, in: app)
        }
        XCTAssertFalse(randstrichSichtbar(feld))
        XCTAssertTrue(blattOhneTinte(feld))
        XCTAssertFalse(lesen.isEnabled)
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


    @MainActor func testZweitesFeldEntfernenUndErsteZifferBehalten() {
        let app = start()
        tap("station-schreiben", in: app)
        let ergebnis = app.staticTexts["blatt-bestaetigt"]
        let entfernen = app.buttons["blatt-zweite-entfernen"]
        let rückfrage = app.alerts["Zweite Ziffer entfernen?"]
        let zweite = app.buttons["blatt-feldwahl-2"]
        tap("blatt-ziffer-0", in: app)
        tap("blatt-bestaetigen", in: app)
        XCTAssertTrue(ergebnis.waitForExistence(timeout: 8))
        XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 0 gewählt.")

        tap("blatt-zweite", in: app)
        tap("blatt-zweite-entfernen", in: app)
        XCTAssertTrue(zweite.waitForNonExistence(timeout: 8))
        XCTAssertFalse(rückfrage.exists)
        XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 0 gewählt.")

        tap("blatt-zweite", in: app)
        tap("blatt-ziffer-7", in: app)
        tap("blatt-bestaetigen", in: app)
        XCTAssertEqual(ergebnis.label, "Deine Ziffern: 07")
        tap("blatt-zweite-entfernen", in: app)
        XCTAssertTrue(rückfrage.waitForExistence(timeout: 8))
        rückfrage.buttons["Beide Felder behalten"].tap()
        XCTAssertTrue(rückfrage.waitForNonExistence(timeout: 8))
        XCTAssertTrue(zweite.exists)
        XCTAssertEqual(ergebnis.label, "Deine Ziffern: 07")

        tap("blatt-zweite-entfernen", in: app)
        XCTAssertTrue(rückfrage.waitForExistence(timeout: 8))
        rückfrage.buttons["Entfernen"].tap()
        XCTAssertTrue(rückfrage.waitForNonExistence(timeout: 8))
        XCTAssertTrue(entfernen.waitForNonExistence(timeout: 8))
        XCTAssertFalse(zweite.exists)
        XCTAssertEqual(ergebnis.label, "Du hast die Ziffer 0 gewählt.")
        tap("blatt-zweite", in: app)
        XCTAssertTrue(zweite.waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["blatt-bestaetigen"].isEnabled)
        XCTAssertFalse(ergebnis.exists)
    }

    @MainActor private func bildstart() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft", "--bildhilfe-ohne-stimme"]
        print("ChnobelEinstieg1|start")
        app.launch()
        app.prüfeReiseheftStart()
        let bereit = app.buttons["start-bildhilfe"]
        XCTAssertTrue(bereit.waitForExistence(timeout: 20))
        XCTAssertTrue(bereit.wait(for: \.isEnabled, toEqual: true, timeout: 8))
        return app
    }

    // Zuerst das automatische Anspielen abwarten. Der alte Hinweis allein
    // darf keinen weiteren Tipp bestätigen, auch nicht beim selben Bild.
    @MainActor private func lautlos(_ ids: [String], in app: XCUIApplication) {
        let hinweis = app.staticTexts["bildhilfe-stumm"]
        XCTAssertTrue(hinweis.waitForExistence(timeout: 8))
        var vorher: XCUIElement?
        for (index, id) in ids.enumerated() {
            let kennung = "bildhilfe-" + id
            let taste = app.buttons[kennung]
            XCTAssertTrue(taste.waitForExistence(timeout: 8), kennung)
            let satz = taste.label.components(separatedBy: " Kein Ton.")[0]
            XCTAssertFalse(satz.isEmpty, kennung)
            if index > 0 { tap(kennung, in: app) }
            let soll = satz + " Kein Ton. Versuch " + String(index + 1)
            XCTAssertTrue(taste.wait(for: \.label, toEqual: soll, timeout: 8), kennung)
            XCTAssertEqual(taste.label, soll)
            XCTAssertTrue(hinweis.waitForExistence(timeout: 8))
            XCTAssertFalse(app.buttons["bildhilfe-stopp"].isEnabled)
            if let vorher, vorher.identifier != kennung {
                XCTAssertFalse(vorher.label.contains(" Kein Ton."))
            }
            vorher = taste
        }
    }

    @MainActor func testBildhilfeStartOhneTonUndWiederkehr() {
        let app = bildstart()
        tap("start-bildhilfe", in: app)
        lautlos(["anfang", "anfang", "reise", "faecher", "rechnen", "lesen", "gruss",
                 "schreiben", "tier", "anfang"], in: app)
        XCTAssertTrue(app.buttons["bildhilfe-anfang"].label.contains("zum Rechnen"))
        XCTAssertTrue(app.buttons["bildhilfe-faecher"].label.contains("Landkarte"))
        XCTAssertFalse(app.buttons["bildhilfe-stopp"].isEnabled)
        tap("bildhilfe-zu", in: app)
        XCTAssertTrue(app.buttons["bildhilfe-zu"].waitForNonExistence(timeout: 8))
        XCTAssertFalse(app.buttons["reiseweg-zug"].isSelected)
        XCTAssertFalse(app.buttons["reiseweg-schiff"].isSelected)
        tap("weiterlernen", in: app)
        XCTAssertTrue(app.buttons["rechnen-bildhilfe"].waitForExistence(timeout: 10))
        app.navigationBars.buttons.firstMatch.tap()
        tap("start-bildhilfe", in: app)
        XCTAssertTrue(app.buttons["bildhilfe-anfang"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["bildhilfe-anfang"].label.contains("letzten Seite"))
        tap("bildhilfe-zu", in: app)
        tap("weiterlernen", in: app)
        XCTAssertTrue(app.buttons["rechnen-bildhilfe"].waitForExistence(timeout: 10))
    }

    @MainActor func testBildhilfeRechnenOhneHinweisOderEingabe() {
        let app = bildstart()
        tap("weiterlernen", in: app)
        XCTAssertTrue(app.buttons["rechnen-bildhilfe"].waitForExistence(timeout: 10))
        tap("phase0-item-0", in: app)
        tap("phase0-digit-3", in: app)
        tap("rechnen-bildhilfe", in: app)
        lautlos(["frage", "frage", "waehlen", "legen", "zurueck", "eingabe",
                 "uebernehmen", "abgabe", "tipp", "vormachen", "abgabe"], in: app)
        tap("bildhilfe-zu", in: app)
        XCTAssertTrue(app.buttons["bildhilfe-zu"].waitForNonExistence(timeout: 8))
        XCTAssertTrue(app.buttons["phase0-item-0"].isSelected)
        XCTAssertEqual(app.staticTexts["phase0-count-left"].label, "A: 8 Plättchen")
        XCTAssertEqual(app.staticTexts["phase0-count-right"].label, "B: 7 Plättchen")
        XCTAssertEqual(app.staticTexts["phase0-draft"].label, "Antwort: 3")
        XCTAssertTrue(app.buttons["phase0-submit"].isEnabled)
        XCTAssertFalse(app.buttons["phase0-finish"].isEnabled)
        XCTAssertFalse(app.staticTexts["phase0-help-text"].exists)
        XCTAssertEqual(app.staticTexts["phase0-logged-help-count"].label, "Protokollierte Hilfen: 0")
        tap("phase0-help", in: app)
        XCTAssertTrue(app.staticTexts["phase0-help-text"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["phase0-logged-help-count"].label, "Protokollierte Hilfen: 1")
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

    private func mikrosekunden(_ dauer: Duration) -> Int64 {
        let (s, a) = dauer.components
        return s * 1_000_000 + (a + 999_999_999_999) / 1_000_000_000_000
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
            let gestartet = uhr.now
            guard bereit(app) else { return XCTFail("Lernreise beim Start nicht bedienbar") }
            let bedienbar = uhr.now
            let us = mikrosekunden(beginn.duration(to: bedienbar))
            app.buttons["station-lernreise"].tap()
            let klasse = app.buttons["lernreise-klasse"]
            guard klasse.waitForExistence(timeout: 15),
                  klasse.wait(for: \.isEnabled, toEqual: true, timeout: 3) else {
                return XCTFail("Die Lernreise hat sich nicht geöffnet")
            }
            let offen = uhr.now
            let prozess = mikrosekunden(beginn.duration(to: gestartet))
            let prüfen = mikrosekunden(gestartet.duration(to: bedienbar))
            let klasseÖffnen = mikrosekunden(bedienbar.duration(to: offen))
            print("ChnobelBetrieb1|\(plattform)|start|\(nr)|\(us)")
            print("ChnobelStart1|\(plattform)|\(nr)|\(prozess)|\(prüfen)|\(klasseÖffnen)")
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
        for id in ["reiseweg-zug", "reiseweg-schiff"] {
            XCTAssertEqual(app.buttons.matching(identifier: id).count, 1)
            XCTAssertTrue(app.buttons[id].wait(for: \.isEnabled, toEqual: true, timeout: 5))
            XCTAssertTrue(app.buttons[id].wait(for: \.isHittable, toEqual: true, timeout: 5))
        }
        XCTAssertFalse(zug.isSelected)
        XCTAssertFalse(schiff.isSelected)
        print("ChnobelWechsel1|bereit")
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
        print("ChnobelWechsel1|beendet")
        app.terminate()
    }
}
