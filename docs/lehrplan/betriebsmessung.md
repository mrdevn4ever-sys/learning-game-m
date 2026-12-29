# Messplan 1 für das Reiseheft

Die [Entwicklungsgrenzen](../../steuerung/werkzeuge/lernreise/betrieb/grenzen-v1.json) gelten vor der ersten Messung. Sie sind Arbeitsannahmen für die hier beschriebenen Wege. Sie ersetzen keine unabhängige Geräteabnahme. Eine Änderung verlangt eine neue Fassung mit Begründung und neuen Messungen. Ältere Ergebnisse bleiben an ihre ursprüngliche Fassung gebunden.

## Prüfaufbau

Jede Messreihe gehört zu genau einem Quellstand, einem Instrument, einer Plattform und einem Gerätetyp. Die Eingaben sind synthetisch. Im Debug-Test sind nur isolierte Ablagen zulässig. Keine Namen, Profilkennungen, Audiodaten, Dateipfade oder Entwürfe im Messbericht. Jeweils ohne parallele Tests messen. Ausgaben verschiedener Geräte, Prozesse oder Anläufe nicht zusammenlegen.

| Messung | Beobachtung | Vorab gesetztes Ziel |
|---|---|---|
| Öffnen | Fünf neue App-Prozesse mit leerer Ablage. Zeit ab Aufruf des Teststarts bis zur sichtbaren und bedienbaren Lernreise im Vordergrund. Anschliessend antippen und Klassenwahl nachweisen. Einschliesslich der Wartezeit des Testsystems. | Je höchstens 8 s |
| Sichern | 20 abgeschlossene Runden mit je drei Antworten sowie eine Pause mit Tipp und Wahl. 224 einzelne Schreibvorgänge über die aktuelle Reiseablage. | 95. Perzentil höchstens 250 ms, keiner über 800 ms |
| Laden | Fünf Wiederöffnungen des Hefts nach Schritt 224 mit neuen Speicherobjekten und Vergleich des rekonstruierten Zustands. | Je höchstens 1 s |
| Lokale Datei | Logische Länge der gespeicherten Hülle nach Schritt 224. | Höchstens 512 KiB |
| Lesetipp | Fünf neue Sprachdienste, je von der Stimmensuche bis zum bestätigten ersten Start eines deutschen Lesetipps. | Je höchstens 5 s |
| Wiederholen | Derselbe Tipp mit demselben Dienst, ohne erneute Stimmenwahl. | Je höchstens 1 s |
| Musik | Fünf bestätigte Starts desselben Musikbeispiels nach Stopp der Sprache. | Je höchstens 1 s |
| Arbeitsspeicher | Fünf von XCTest gewertete Wiederholungen mit je zwei Wegwechseln im geladenen Reiseheft. Spitzenwerte der Ziel-App, nicht des UI-Testprozesses. | Je höchstens 256 MiB |

Verzögerungen bei einer Eingabe sollen deutlich unter einer Sekunde bleiben. Für das Rekonstruieren des Hefts und die erste Tonvorbereitung ist mehr Zeit vorgesehen. Der App-Start enthält zusätzliche Automatisierungszeit. Die Grössenbudgets sollen ungewöhnliches Wachstum einer kleinen Beispieldatei und des geladenen Hefts sichtbar machen. Es sind keine Leistungsversprechen für andere Datenmengen.

## Auswertungsregeln

Zeiten in ganzen Mikrosekunden nach oben runden. Das 95. Perzentil verwendet bei 224 sortierten Werten den 213. Wert. Kleine Reihen werden einzeln am Maximalwert geprüft. Eine fehlende, doppelte, abgebrochene oder nicht zuordenbare Messung bleibt offen. Bei Überschreitung ist die Reihe auffällig. Wiederholungen dürfen frühere Abweichungen nicht löschen. Auch bei passenden Werten bleibt die Einzelprüfung im Ergebnisbündel erforderlich.

Die Messung im Simulator prüft das Verfahren. Physische Geräte sind getrennt zu führen, mindestens die langsamste unterstützte Gerätekonfiguration und die weiteren tatsächlich unterstützten Gerätegruppen. Für jede Gruppe Modellklasse, iPadOS-Version, Buildart, verfügbare Systemstimme, Netzsperre und Messbedingungen festhalten. Keine Seriennummer oder Gerätekennung. Die Sprache erfordert für die Zeitprobe eine deutsche Systemstimme. Der gesonderte Weg ohne Stimme muss weiter funktionieren.

Der Start eines Players belegt weder den Zeitpunkt des hörbaren Schalls noch die vollständige Wiedergabe. Neue Prozesse garantieren keine kalten Systempuffer. Die Dateilänge erfasst weder das gesamte App-Verzeichnis noch die Belegung auf dem Datenträger. Der Speicher beim Wegwechsel erlaubt keine Aussage über Spitzen beim Zeichnen oder bei der Sprachsynthese. Ein Debug-Lauf gilt nur für diesen Testaufbau. TestFlight, unabhängige Prüfung und Freigabe bleiben gesonderte Nachweise.

## Drei Abschnitte beim Start und zwei Meldungen beim Wegwechsel

Beim [Heftstart](heftstart-3a5cb7c.md) läuft die bisherige Uhr weiter. Für die fünf Starts wird zusätzlich aufgeschlüsselt, wie lange der Aufruf von launch dauert, wie lange danach die Prüfung der aktiven, erreichbaren Lernreise benötigt und wie lange es vom Ende dieser Prüfung über das Antippen bis zur aktivierten Klassenwahl dauert. Für das Achtsekundenziel zählt die ungeteilte Dauer der ersten beiden Abschnitte. Der dritte Abschnitt ist für die Diagnose. Die Klassenwahl muss in jedem Fall erreicht werden.

Beim Wegwechsel müssen Zug und Schiff jeweils genau einmal vorhanden, aktiviert, erreichbar und anfangs ungewählt sein. Der Test meldet seine Bereitschaft vor der Messung und nach der letzten Auswahl seinen Abschluss. Beide Meldungen allein sagen nichts über die Höhe des Speicherverbrauchs aus. Dafür weiterhin die fünf Spitzen der Ziel-App auswerten. Für die [getrennte Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589571726) wurden die Ziele nicht verändert.
