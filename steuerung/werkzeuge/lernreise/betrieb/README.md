# Betriebsprobe 1

Die [vorab festgelegten Werte](https://github.com/mrdevn4ever-sys/learning-game-m/blob/13c04d2d01628adc2d2de4c2656950c851814cb2/steuerung/werkzeuge/lernreise/betrieb/grenzen-v1.json) und die [Bedingungen](../../../../docs/lehrplan/betriebsmessung.md) gelten für die erste Messreihe. Die Erfassung liegt ausschliesslich in Testzielen. Sie fügt der ausgelieferten App keine Protokollierung hinzu.

## Zielgerät und Testbündel

Ab [6f55b17](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6f55b171c9f84064076873bd0ccea0be0baaef5d) verlangen die [Betriebsprüfung](simulator.cjs) und die [Bild- und Einstiegsprüfung](bildproben.cjs) für jeden Einzeltest den beim Start gewählten Simulator. Die Zusammenfassung muss genau eine Gerätekonfiguration für dieses Ziel und einen erfolgreichen Fall enthalten. Laufzeitwarnungen und widersprüchliche Kennungen sperren die Auswertung. Eine kurze Testkennung braucht eine eindeutige Zuordnung zum richtigen Modul. Das Programm vergleicht die Gerätekennung nur lokal.

Die [Simulatorproben](test_simulator.cjs) prüfen 600 Varianten mit gültigen und fehlerhaften Angaben. Die [Bildproben](test_bildproben.cjs) verändern jeweils genau eine Position in 125 Bild- und 45 Einstiegsläufen. Die zusätzliche Ausgabe lautet `ZIELBINDUNG-V1 5 600` und `ZIELBINDUNG-TEST-V1 125 45`. Diese Markierungen belegen ausschliesslich die synthetischen Proben. Die Ergebnisse alter Läufe lassen sich damit nicht nachträglich einem Gerät zuordnen.

## Probe wiederholen

Ab der Projektwurzel mit Node.js ab 18 lassen sich zuerst die drei Testprogramme ohne Xcode ausführen. Sie verwenden synthetische Ausgaben. Keine Abhängigkeit installieren.

```bash
node steuerung/werkzeuge/lernreise/betrieb/test_auswerten.cjs
node steuerung/werkzeuge/lernreise/betrieb/test_simulator.cjs
node steuerung/werkzeuge/lernreise/betrieb/test_bildproben.cjs
```

Die erste Gegenprobe prüft Vollständigkeit, Zuordnung, Einheiten, Perzentil, Randwerte und ungültige Eingaben. Die zweite spielt die Antworten der Xcode-Werkzeuge nach, auch für fremde Fälle, Ausfälle und Laufzeitwarnungen. Ein bestandener Gegenlauf belegt eine Eigenschaft des Messverfahrens. Er enthält keine Gerätewerte.

Der getrennte Apple-Diagnoselauf verwendet den vorab benannten Quellstand und ein frisch gebautes Testprojekt. `simulator.cjs` erhält den vollen Commit als einziges Argument, die Simulatoradresse über `IPAD_ID` und das temporäre Verzeichnis über `RUNNER_TEMP`. Dort muss unter `DerivedData` das Projekt dieses Laufs vorliegen. Die vier Ergebnisbündel dürfen vorher nicht existieren. Es werden keine Dateien hochgeladen und keine Signatur für Geräte oder TestFlight erstellt.

| Ausgewählter Test | Erfasste Grösse |
|---|---|
| AblagemessungTests.betriebsprobeReiseheft | Sichern, Lesen und logische Länge der Hülle nach 224 Schritten. Die anschliessende Fortsetzung ist eine zusätzliche Funktionsprüfung. |
| TonpfadTests.betriebsprobeLesetippUndMusik | Zeit bis zum vom Dienst bestätigten Start einschliesslich Stimmensuche, direkte Wiederholung und Musik. Fünf neue Dienste in einem Prozess. Es gibt keine Aufzeichnung. |
| BetriebUITests.testBetriebsprobeStartBisLernreise | Fünf Starts mit neuer isolierter Ablage. Erst nach erfolgreicher Navigation wird eine Zeit ausgegeben. |
| BetriebUITests.testBetriebsprobeSpeicherBeimWegwechsel | Fünf gewertete Durchgänge mit zwei Wechseln. Die [XCTest-Speichermessung](https://developer.apple.com/documentation/xctest/xctmemorymetric/init(application:)) bezieht sich auf die Ziel-App. |

Jeder Einzellauf muss genau den gewünschten Test enthalten und bestehen. Eine Laufzeitwarnung lässt die Zuordnung scheitern. In der Auswertung bleiben der Name fehlgeschlagener Tests und die numerischen Reihen getrennt, damit eine vorliegende Zeit keinen fehlgeschlagenen Test verdeckt. Fehlende Werte werden niemals mit null aufgefüllt. Die Ausgabe enthält keine ungefilterten Protokolle.

## Prüfen der Speicherspitzen

Der Simulatorlauf liest zusätzlich zur Zusammenfassung und zum Testbaum den [Metrikexport von Xcode](https://developer.apple.com/documentation/xcode-release-notes/xcode-16_3-release-notes) mit `xcrun xcresulttool get test-results metrics --path …`. Er verlangt genau eine Ausführung des Wegwechsels auf dem ausgewählten Simulator. Die Gerätekennung dient nur dem Vergleich und erscheint nicht in der Ausgabe.

Die Auswertung erwartet die Spitzenmetrik `com.apple.dt.XCTMetric_Memory-ch.chnobel.app.physical_peak`, den Anzeigenamen der App, die Richtung «prefers smaller» und fünf positive Zahlen in dezimalen kB. Die Messung des Testprozesses sowie die Belegung am Ende und das Wachstum sind kein Ersatz. Jede Spitze wird in Bytes umgerechnet und einzeln mit 268’435’456 Byte verglichen. Eine unbekannte Einheit, ein zweiter Durchgang, fehlende Werte oder ein anderes Gerät verhindern ein positives Ergebnis. Die [öffentliche Vergleichsprobe](https://github.com/lapfelix/xctestreport/blob/bcec99a8d972d49e62a307537561c9981f3b2853/Fixtures/XCResultFixture/verify.py) diente der Prüfung von Feldnamen und Metrikform. Die synthetischen Gegenproben enthalten keine Speicherdaten von Nutzern.

Vor dem Bau muss das temporäre Verzeichnis für DerivedData frei sein. Der Diagnoseworkflow baut die Testprogramme im selben Auftrag aus dem vorher geprüften Stand. Der Einzelaufruf des Skripts kann die Herkunft eines bereits gebauten Programms allein nicht nachweisen. Das Ergebnis bleibt eine offene Diagnose. Für die Abnahme bleibt die unabhängige Prüfung von Programm und Ergebnisbündel erforderlich.

## Hardware und Gegenprüfung

Auf einer freigegebenen Testinstallation ausschliesslich synthetische Ablagen nutzen. Die vier Tests einzeln aus demselben gebundenen Build ohne Parallelisierung ausführen. Im Geräteprotokoll jede Messreihe mit dem Ergebnisbündel und der tatsächlichen Testidentität abgleichen. Ein Marker ist kein Nachweis für die Herkunft einer Datei. Messungen aus einem anderen Prozesslauf, anderen Build oder Gerät verwerfen. Die für die Plattform passenden Zahlenzeilen in Ausführungsreihenfolge zwischen die folgenden zwei Zeilen setzen. Dabei steht COMMIT für die vorher überprüfte vollständige Git-Kennung.

```text
ChnobelBetrieb1|Anfang|COMMIT|geraet
ChnobelBetrieb1|Ende|COMMIT|geraet
```

Mit `node steuerung/werkzeuge/lernreise/betrieb/auswerten.cjs COMMIT geraet DATEI` werden ausschliesslich die sieben Zahlenreihen verglichen. Status 0 bedeutet vollständige Reihen innerhalb der gesetzten Werte, 1 bedeutet Überschreitung und 2 eine fehlende oder unzulässige Auswertung. Keiner dieser Zustände erteilt eine Freigabe.

Den Arbeitsspeicher im Ergebnisbündel des vierten Tests gesondert kontrollieren. Fünf verwertbare Spitzenwerte der Ziel-App und ihre Einheit sind nötig. Ein Durchschnitt oder ein Wachstum allein genügt nicht. Einheiten vor dem Vergleich in Bytes umrechnen. Fehlende oder unklare Angaben bleiben offen. Die Gerätegruppen und Bedingungen sind getrennt zu dokumentieren. Die Betriebsprobe ersetzt weder die gesamte Testsuite noch die Beobachtung auf einem physischen iPad.

## Zusatzangaben zur Fehlersuche

Der Starttest gibt zu jeder vollständigen Startzeit die Zeile `ChnobelStart1|simulator|nr|aufruf|bedienbarkeit|klassenwahl` aus. Die fünf Zeilen gehören in derselben Reihenfolge ausschliesslich zum Starttest. Die Summe der ersten beiden separat aufgerundeten Intervalle in Mikrosekunden muss der aufgerundeten Gesamtdauer entsprechen oder genau eine Mikrosekunde grösser sein. Die Zeit bis zur Klassenwahl bleibt separat. Bei der manuellen Zahlenprüfung mit auswerten.cjs nur die bisherigen Zahlenzeilen mit ChnobelBetrieb1 verwenden.

Der Speichertest gibt `ChnobelWechsel1|bereit` vor der Messung und `ChnobelWechsel1|beendet` nach der letzten Prüfung aus. Nur bei genau einer vollständigen Folge aus dem erwarteten Aufruf gilt der Wechsel als bestätigt. Für die Beurteilung ist zusätzlich der Metrikexport erforderlich.

Das Feld fehler ordnet Einträge nach Fallnummer ab null, Schritt und begrenztem Fehlergrund. Eine Lücke in der gemeinsamen Zahlenreihe kann auch nach vier erfolgreichen Testaufrufen auftreten. In diesem Fall lautet der Eintrag `fall = null`, `schritt = auswertung` und `grund = Zahlenreihen ungültig`. Eine gültige Messung ausserhalb eines Grenzwerts ist separat ausgewiesen. Die [automatischen Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52580053802/job/162694325484) verwenden künstliche Ergebnisse.
