import CoreGraphics
import XCTest

final class LernreiseUITests: XCTestCase {
    @MainActor private func start() -> XCUIApplication {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--reiseheft"]
        print("ChnobelEinstieg1|start")
        app.launch()
        app.prüfeReiseheftStart()
        // Der Starthelfer hat genau diese Taste ohne Wischen gefunden
        // und auf Eindeutigkeit, Aktivierung und Treffbarkeit geprüft.
        print("ChnobelEinstieg1|tap")
        app.buttons["station-lernreise"].tap()
        print("ChnobelEinstieg1|klasse")
        let klasse = app.buttons["lernreise-klasse"]
        let offen = klasse.waitForExistence(timeout: 15)
        if !offen {
            XCTAssertTrue(app.state == .runningForeground, "Nach dem Tippen ist die App nicht mehr im Vordergrund")
            XCTAssertFalse(app.buttons["reise-erneut-laden"].exists, "Das Reiseheft meldet beim Öffnen einen Ladefehler")
            XCTAssertFalse(app.buttons["lernreise-schaden-reisebuch"].exists, "Die Lernreise meldet einen beschädigten Stand")
            XCTAssertFalse(app.descendants(matching: .any)["lernreise-laedt"].exists, "Die Lernreise lädt noch")
            XCTAssertFalse(app.buttons["lernreise-fehler-laden"].exists, "Lesen der Lernreise fehlgeschlagen")
            XCTAssertFalse(app.buttons["lernreise-schaden-laden"].exists, "Die Lernreise muss geprüft werden")
            let einstieg = app.buttons["station-lernreise"]
            XCTAssertFalse(einstieg.exists && einstieg.isHittable, "Nach dem Tippen bleibt die Startseite bedienbar")
        }
        XCTAssertTrue(offen, "Die Klassenauswahl fehlt nach dem Öffnen der Lernreise")
        XCTAssertTrue(klasse.wait(for: \.isEnabled, toEqual: true, timeout: 5), "Die Klassenauswahl bleibt gesperrt")
        XCTAssertTrue(klasse.wait(for: \.isHittable, toEqual: true, timeout: 5), "Die Klassenauswahl ist nicht direkt erreichbar")
        print("ChnobelEinstieg1|offen")
        return app
    }

    @MainActor private func tap(_ id: String, _ app: XCUIApplication) {
        let button = app.buttons[id]
        // Das Fächerraster legt weiter unten liegende Knöpfe erst beim
        // Scrollen an. Der Wechselknopf unmittelbar davor ist immer im Baum.
        if (id.hasPrefix("lernreise-fach-") || id.hasPrefix("lernreise-vertiefen-")) && !button.exists {
            let wechsel = app.buttons["lernreise-wechsel"]
            XCTAssertTrue(wechsel.exists || wechsel.waitForExistence(timeout: 12), id)
            for _ in 0..<8 {
                if button.exists { break }
                let zurück = wechsel.frame.maxY < app.frame.minY
                let oben = app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.32))
                let unten = app.coordinate(withNormalizedOffset: CGVector(dx: 0.52, dy: 0.72))
                let start = zurück ? oben : unten
                start.press(forDuration: 0.05, thenDragTo: zurück ? unten : oben,
                            withVelocity: .fast, thenHoldForDuration: 0.12)
            }
        }
        XCTAssertTrue(button.exists || button.waitForExistence(timeout: 12), id)
        var erreichbar = button.exists && button.isHittable
        for _ in 0..<5 {
            if erreichbar { break }
            app.swipeUp()
            erreichbar = button.exists && button.isHittable
        }
        for _ in 0..<5 {
            if erreichbar { break }
            app.swipeDown()
            erreichbar = button.exists && button.isHittable
        }
        XCTAssertTrue(erreichbar, id)
        XCTAssertTrue(button.isEnabled || button.wait(for: \.isEnabled, toEqual: true, timeout: 5), id)
        XCTAssertTrue(button.wait(for: \.isHittable, toEqual: true, timeout: 5), id)
        button.tap()
    }

    @MainActor private func prüfeTestprofilsperre(_ app: XCUIApplication,
                                                  file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 8), "App nicht im Vordergrund", file: file, line: line)
        let meldung = app.staticTexts["testprofil-gesperrt"]
        XCTAssertTrue(meldung.waitForExistence(timeout: 8), "Sperrmeldung fehlt", file: file, line: line)
        XCTAssertTrue(meldung.label == "Testprofil nicht verfügbar", "Unerwartete Sperrmeldung", file: file, line: line)
        XCTAssertTrue(meldung.wait(for: \.isHittable, toEqual: true, timeout: 5), "Sperrmeldung verdeckt", file: file, line: line)
        // Der gesperrte Start darf keinen der drei normalen Einstiege freigeben.
        let ansicht = app.descendants(matching: .any)
        for id in ["profil-wechseln", "weiterlernen", "station-lernreise", "lernreise-klasse", "reise-bericht",
                   "phase0-help", "phase0-demo", "phase0-draft", "phase0-load-error",
                   "new-notebook", "synthetic-profile", "task-title", "show-help"] {
            XCTAssertFalse(ansicht.matching(identifier: id).firstMatch.exists, id, file: file, line: line)
        }
    }

    @MainActor func testStartMitFehlenderStoreIDBleibtGesperrt() {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--reiseheft", "--uitest-store"]
        app.launch()
        prüfeTestprofilsperre(app)
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 8))
        app.launchArguments = ["--uitest-store", "ungueltig", "--phase0"]
        app.launch()
        prüfeTestprofilsperre(app)
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 8))
        app.launchArguments = ["--reiseheft", "--uitest-zeitpause"]
        app.launch()
        prüfeTestprofilsperre(app)
    }

    @MainActor func testDoppelteTestkennungOeffnetKeinProfil() {
        continueAfterFailure = false
        let app = XCUIApplication()
        let id = UUID().uuidString
        app.launchArguments = ["--uitest-store", id, "--uitest-store", id, "--reiseheft", "--uitest-ohne-erkennung"]
        app.launch()
        prüfeTestprofilsperre(app)
        app.terminate()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 8))
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--uitest-store", UUID().uuidString]
        app.launch()
        prüfeTestprofilsperre(app)
    }

    @MainActor func testBeideWegeNachLuzernUndErsteFahrtNachNeustartImBuch() {
        let app = start()
        tap("lernreise-ausflug", app)
        for weg in ["zug", "schiff"] {
            tap("ausflug-fahren-" + weg, app)
            for i in 0..<3 {
                if weg == "zug" { tap("ausflug-tipp", app) }
                if weg == "zug" && i == 0 {
                    XCTAssertFalse(app.buttons["ausflug-neu"].exists)
                    tap("ausflug-material", app)
                    tap("fahrt-bild-0", app)
                    XCTAssertTrue(app.buttons["fahrt-bild-0"].wait(for: \.isSelected, toEqual: true, timeout: 8))
                    XCTAssertFalse(app.buttons["fahrt-pruefen"].exists)
                    tap("fahrt-zurueck", app)
                    XCTAssertTrue(app.buttons["ausflug-pruefen"].waitForExistence(timeout: 8))
                    XCTAssertFalse(app.buttons["ausflug-pruefen"].isEnabled)
                }
                tap("ausflug-wahl-0", app)
                if weg == "zug" && i == 0 {
                    XCTAssertTrue(app.buttons["ausflug-pruefen"].wait(for: \.isEnabled, toEqual: true, timeout: 8))
                    app.terminate()
                    print("ChnobelEinstieg1|start")
                    app.launch()
                    app.prüfeReiseheftStart()
                    tap("weiterlernen", app)
                    tap("weiter-zuletzt", app)
                    XCTAssertTrue(app.staticTexts["ausflug-hilfe"].waitForExistence(timeout: 8))
                    XCTAssertEqual(app.staticTexts["ausflug-hilfe"].label, "Zeige 2 Finger. Nimm einen Finger dazu.")
                    XCTAssertTrue(app.buttons["ausflug-wahl-0"].wait(for: \.isSelected, toEqual: true, timeout: 8))
                    XCTAssertTrue(app.buttons["ausflug-wahl-0"].isSelected)
                    XCTAssertTrue(app.staticTexts["ausflug-offen"].waitForExistence(timeout: 8))
                    XCTAssertEqual(app.staticTexts["ausflug-offen"].label, "Deine Wahl. 2 Kinder")
                    XCTAssertFalse(app.staticTexts["ausflug-antwort"].exists)
                }
                XCTAssertTrue(app.buttons["ausflug-wahl-0"].wait(for: \.isSelected, toEqual: true, timeout: 8))
                XCTAssertTrue(app.staticTexts["ausflug-offen"].waitForExistence(timeout: 8))
                XCTAssertFalse(app.staticTexts["ausflug-antwort"].exists)
                tap("ausflug-pruefen", app)
                let antwort = app.staticTexts["ausflug-antwort"]
                let vorhanden = antwort.waitForExistence(timeout: 8)
                XCTAssertFalse(app.staticTexts["ausflug-speicherfehler"].exists)
                XCTAssertFalse(app.buttons["ausflug-pruefen"].exists)
                XCTAssertFalse(app.staticTexts["ausflug-offen"].exists)
                // Ein eigener Fehlerort pro Halt, auch im gekürzten Protokoll.
                switch (weg, i) {
                case ("zug", 0): XCTAssertTrue(vorhanden && antwort.label.contains("2 Kinder waren schon da"))
                case ("zug", 1): XCTAssertTrue(vorhanden && antwort.label.contains("Fuchswagen ist ganz vorne"))
                case ("zug", 2): XCTAssertTrue(vorhanden && antwort.label.contains("Deine Wahl passt") && antwort.label.contains("Nach dem zweiten Paar beginnt wieder rot."))
                case ("schiff", 0): XCTAssertTrue(vorhanden && antwort.label.contains("5 wären es"))
                case ("schiff", 1): XCTAssertTrue(vorhanden && antwort.label.contains("Deine Wahl passt") && antwort.label.contains("Auf den Stern folgt der Mond."))
                case ("schiff", 2): XCTAssertTrue(vorhanden && antwort.label.contains("Der letzte Ton war schon kurz"))
                default: XCTFail("Unbekannter Halt")
                }
                if weg == "zug" && i == 0 {
                    tap("ausflug-neu", app)
                    XCTAssertFalse(app.staticTexts["fahrt-weg"].exists)
                    tap("fahrt-wahl-0", app)
                    tap("fahrt-pruefen", app)
                    XCTAssertTrue(app.staticTexts["fahrt-tipp"].waitForExistence(timeout: 8))
                    XCTAssertFalse(app.staticTexts["fahrt-weg"].exists)
                    tap("fahrt-wahl-2", app)
                    tap("fahrt-pruefen", app)
                    XCTAssertTrue(app.staticTexts["fahrt-weg"].waitForExistence(timeout: 8))
                    XCTAssertTrue(app.staticTexts["fahrt-weg"].label.contains("fünf Kinder"))
                    tap("fahrt-zurueck", app)
                    XCTAssertTrue(app.staticTexts["ausflug-antwort"].waitForExistence(timeout: 8))
                    XCTAssertTrue(app.buttons["ausflug-wahl-0"].isSelected)
                }
                tap("ausflug-weiter", app)
            }
            tap("ausflug-merken-" + weg, app)
            for ort in ["brücke", "see", "turm"] {
                XCTAssertTrue(app.buttons["ausflug-ort-" + ort].waitForExistence(timeout: 8))
            }
        }
        tap("ausflug-merken-zug", app)
        tap("ausflug-ort-see", app)
        tap("ausflug-eintragen", app)
        XCTAssertTrue(app.staticTexts["ausflug-buch"].waitForExistence(timeout: 8))
        app.terminate()
        print("ChnobelEinstieg1|start")
        app.launch()
        app.prüfeReiseheftStart()
        tap("weiterlernen", app)
        tap("lernreise-ausflug", app)
        tap("ausflug-seite-1", app)
        XCTAssertTrue(app.staticTexts["ausflug-buch"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.staticTexts["ausflug-titel"].label, "Mit dem Zug nach Luzern · Seeufer")
        XCTAssertFalse(app.buttons["ausflug-eintragen"].exists)
        tap("ausflug-buch-nachlegen-0", app)
        XCTAssertTrue(app.staticTexts["fahrt-auftrag"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.staticTexts["fahrt-auftrag"].label.contains("Am Fenster sitzen"))
        XCTAssertFalse(app.buttons["fahrt-pruefen"].exists)
        tap("fahrt-zurueck", app)
        XCTAssertTrue(app.staticTexts["ausflug-buch"].waitForExistence(timeout: 8))
    }

    @MainActor func testLernreiseRetainsUnconfirmedAnswerAcrossRestart() {
        let app = start()
        XCUIDevice.shared.press(.home)
        XCTAssertTrue(app.wait(for: .runningBackground, timeout: 8) || app.state == .runningBackgroundSuspended)
        app.activate()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 8))
        XCTAssertTrue(app.buttons["lernreise-klasse"].wait(for: \.isHittable, toEqual: true, timeout: 8))
        XCTAssertFalse(app.buttons["lernreise-fehler-laden"].exists)
        XCTAssertFalse(app.buttons["lernreise-schaden-laden"].exists)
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
        print("ChnobelEinstieg1|start")
        app.launch()
        app.prüfeReiseheftStart()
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

    @MainActor func testMoreCardsKeepTheirOwnPause() {
        let app = start()
        tap("lernreise-wechsel", app)
        tap("lernreise-vertiefen-nmg", app)
        let frage = app.staticTexts["lernreise-frage"]
        XCTAssertTrue(frage.waitForExistence(timeout: 10))
        let wortlaut = frage.label
        tap("lernreise-wahl-2", app)
        tap("lernreise-pausieren", app)
        tap("lernreise-wechsel", app)
        tap("lernreise-fach-nmg", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 10))
        XCTAssertNotEqual(frage.label, wortlaut)
        XCTAssertFalse(app.buttons["lernreise-pruefen"].isEnabled)
        tap("lernreise-pausieren", app)
        tap("lernreise-pause-1", app)
        XCTAssertTrue(frage.waitForExistence(timeout: 10))
        XCTAssertEqual(frage.label, wortlaut)
        XCTAssertTrue(app.buttons["lernreise-wahl-2"].isSelected)
    }

    @MainActor func testNotebookSelectsOnlyAfterConfirmationAndNeverGradesOnItsOwn() {
        let app = start()
        tap("lernreise-fach-mathematik", app)
        tap("lernreise-schreiben", app)
        tap("zeichen-taste-1", app)
        XCTAssertFalse(app.buttons["zeichen-weiter"].isEnabled)
        tap("zeichen-bestaetigen", app)
        tap("zeichen-weiter", app)
        tap("zeichen-taste-+", app)
        tap("zeichen-bestaetigen", app)
        XCTAssertFalse(app.buttons["zeichen-uebernehmen"].exists)
        tap("zeichen-taste-0", app)
        XCTAssertFalse(app.buttons["zeichen-uebernehmen"].exists)
        tap("zeichen-bestaetigen", app)
        tap("zeichen-uebernehmen", app)
        XCTAssertTrue(app.buttons["lernreise-pruefen"].wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertFalse(app.staticTexts["lernreise-feedback"].exists)
        tap("lernreise-pruefen", app)
        let text = app.staticTexts["lernreise-feedback"]
        XCTAssertTrue(text.waitForExistence(timeout: 8))
        XCTAssertEqual(text.label, "Deine Auswahl passt.")
        app.terminate()
        uhrzeitAufDerKarte()
        plättchenUndHinweis()
    }

    @MainActor private func plättchenUndHinweis() {
        let app = XCUIApplication()
        app.launchArguments = ["--uitest-store", UUID().uuidString, "--phase0", "--phase0-test-controls"]
        app.launch()
        tap("phase0-help", app)
        XCTAssertTrue(app.staticTexts["phase0-help-text"].waitForExistence(timeout: 8))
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
    }

    @MainActor private func uhrzeitAufDerKarte() {
        let app = start()
        tap("lernreise-klasse", app)
        tap("5. Klasse", app)
        tap("lernreise-fach-mathematik", app)
        tap("lernreise-wahl-0", app)
        tap("lernreise-pruefen", app)
        tap("lernreise-weiter", app)
        XCTAssertTrue(app.staticTexts["lernreise-feedback"].waitForNonExistence(timeout: 8))
        tap("lernreise-rechnung", app)
        tap("zeichen-schliessen", app)
        tap("lernreise-schreiben", app)
        tap("wert-taste-9", app)
        tap("wert-bestaetigen", app)
        tap("wert-trennen", app)
        tap("wert-taste-2", app)
        tap("wert-bestaetigen", app)
        XCTAssertFalse(app.buttons["wert-uebernehmen"].exists)
        tap("wert-weiter", app)
        tap("wert-taste-8", app)
        tap("wert-bestaetigen", app)
        XCTAssertTrue(app.staticTexts["wert-keine-wahl"].waitForExistence(timeout: 6))
        XCTAssertFalse(app.buttons["wert-uebernehmen"].exists)
        tap("wert-taste-0", app)
        XCTAssertFalse(app.buttons["wert-uebernehmen"].exists)
        tap("wert-bestaetigen", app)
        let taste = app.buttons["wert-uebernehmen"]
        XCTAssertTrue(taste.waitForExistence(timeout: 6))
        XCTAssertTrue(taste.label.contains("09:20 Uhr"))
        tap("wert-uebernehmen", app)
        XCTAssertTrue(app.buttons["lernreise-pruefen"].wait(for: \.isEnabled, toEqual: true, timeout: 8))
        XCTAssertFalse(app.staticTexts["lernreise-feedback"].exists)
        XCTAssertEqual((0..<3).filter { app.buttons["lernreise-wahl-\($0)"].isSelected }.count, 1)
        app.terminate()
    }
}

// Die öffentliche Diagnose nennt Datei und Zeile. Die einzelnen Stufen
// haben deshalb eigene Prüfstellen und lesen keine Profiltexte aus.
extension XCUIApplication {
    @MainActor func prüfeReiseheftStart() {
        print("ChnobelEinstieg1|vordergrund")
        guard wait(for: .runningForeground, timeout: 8) else {
            return XCTFail("Reiseheft ist nicht im Vordergrund")
        }
        print("ChnobelEinstieg1|profil")
        let profil = buttons["profil-wechseln"]
        guard profil.waitForExistence(timeout: 20) else {
            // Nach einem Abbruch zuerst den Prozess prüfen. Eine weitere
            // Elementabfrage könnte bereits selbst den Test beenden.
            if state == .notRunning {
                return XCTFail("Die App beendete sich während des Heftstarts")
            }
            if state != .runningForeground {
                return XCTFail("Die App verliess während des Heftstarts den Vordergrund")
            }
            if staticTexts["testprofil-gesperrt"].exists {
                return XCTFail("Testprofil ist beim regulären Start gesperrt")
            }
            if !windows.firstMatch.exists {
                return XCTFail("App im Vordergrund ohne zugängliches Fenster")
            }
            if alerts.firstMatch.exists {
                return XCTFail("Dialog vor dem Profilwechsel")
            }
            if descendants(matching: .any).matching(identifier: "profil-wechseln").firstMatch.exists {
                return XCTFail("Profil vorhanden, aber nicht als Taste verfügbar")
            }
            if descendants(matching: .any)["reise-laedt"].exists {
                return XCTFail("Beim Laden fehlt der Profilknopf")
            }
            if buttons["reise-erneut-laden"].exists {
                return XCTFail("Ladefehler vor dem Erscheinen des Profilknopfs")
            }
            if buttons["station-lernreise"].exists {
                return XCTFail("Startseite mit Lernreise, aber ohne Profilknopf")
            }
            if descendants(matching: .any).matching(identifier: "heft-titel").firstMatch.exists {
                return XCTFail("Titel des Hefts vorhanden, aber Profil fehlt")
            }
            if buttons["reise-bericht"].exists || buttons["reise-erwachsene"].exists {
                return XCTFail("Startansicht ohne Kopfzeile")
            }
            if !buttons.firstMatch.exists {
                return XCTFail("Fenster im Vordergrund ohne zugängliche Taste")
            }
            return XCTFail("Startansicht ohne Profilknopf")
        }
        let geladen = profil.wait(for: \.isEnabled, toEqual: true, timeout: 8)
        if buttons["reise-erneut-laden"].exists {
            return XCTFail("Lokales Reiseheft meldet einen Ladefehler")
        }
        guard geladen else {
            if buttons["profil-loeschung-fortsetzen"].exists {
                return XCTFail("Der Start wartet auf den Abschluss einer Löschung")
            }
            if descendants(matching: .any)["reise-laedt"].exists {
                return XCTFail("Der erste Lesezugriff dauert an")
            }
            return XCTFail("Profilknopf bleibt gesperrt")
        }
        print("ChnobelEinstieg1|station")
        let einstieg = buttons["station-lernreise"]
        guard einstieg.waitForExistence(timeout: 8) else {
            if descendants(matching: .any)["reisezeit-pause"].exists {
                return XCTFail("Die Zeitpause sperrt die Lernreise beim Start")
            }
            return XCTFail("Lernreise fehlt im geöffneten Reiseheft")
        }
        guard buttons.matching(identifier: "station-lernreise").count == 1 else {
            return XCTFail("Die Starttaste der Lernreise ist nicht eindeutig")
        }
        XCTAssertTrue(einstieg.isEnabled, "Einstieg in die Lernreise ist gesperrt")
        // Vor einem Suchlauf oder einer Wischgeste muss die Taste direkt erreichbar sein.
        print("ChnobelEinstieg1|treffer")
        guard einstieg.wait(for: \.isHittable, toEqual: true, timeout: 5) else {
            guard state == .runningForeground else {
                return XCTFail("Vor dem Tippen ist die App nicht mehr im Vordergrund")
            }
            guard einstieg.exists else {
                return XCTFail("Die Starttaste der Lernreise ist verschwunden")
            }
            guard einstieg.isEnabled else {
                return XCTFail("Die Starttaste der Lernreise wurde wieder gesperrt")
            }
            let bereich = einstieg.frame
            guard !bereich.isEmpty else {
                return XCTFail("Die Starttaste der Lernreise hat keine Fläche")
            }
            guard frame.intersects(bereich) else {
                return XCTFail("Die Starttaste der Lernreise liegt ausserhalb des Fensters")
            }
            return XCTFail("Die Starttaste der Lernreise ist nicht direkt antippbar")
        }
        print("ChnobelEinstieg1|bereit")
    }
}
