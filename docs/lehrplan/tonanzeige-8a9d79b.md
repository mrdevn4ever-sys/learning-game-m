# Tonrückmeldung und Antwortwahl

[Produkt 8a9d79b](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8a9d79b1e0f9c135f4d4d2415eed03051d9317f4) · [Messwerte](tonanzeige-8a9d79b.json) · [Prüfplan](ipadfolgen-8a9d79b.json) · [Auftragsabgleich](auftragsabgleich-8a9d79b.json)

## Was sich im Heft ändert

Wenn eine Ansage ausfällt, erscheint «Kein Ton» mit einem durchgestrichenen Lautsprecher direkt am betroffenen Bild. Ein erneuter Tipp startet einen neuen Versuch. Eine verspätete Meldung darf das nächste Bild weder markieren noch dessen Wiedergabe stoppen. Die Bedienhilfe erfährt keine Antwort und setzt keine fachlichen Hinweise.

Im simulierten stummen Betrieb zählt das Testblatt nur bestätigte Ausfälle. Die beiden Bedienfolgen warten zuerst auf das automatische erste Bild. Danach verlangen sie für jeden Tipp die erwartete Beschriftung mit einer neuen Folgenummer. Das gilt auch für die sofortige Wiederholung desselben Bildes. Im normalen Betrieb bleibt diese Nummer unsichtbar.

Beim [älteren Mondbeispiel](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162434114889) meldete Xcode eine Zeile mit Suche und Zustandsprüfung in einem Ausdruck. Die neue Prüfung verlangt eine eindeutige Schaltfläche mit passendem Namen, kontrolliert den Auswahlzustand beider Antworten und betätigt genau diese Schaltfläche. Vor der Wahl, nach der falschen Antwort und nach dem Neustart muss sie gesperrt sein. Eine Ursache des alten Fehlers ist noch nicht nachgewiesen.

## Prüfstand

- [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52629592159/job/162864262310) beim Abruf noch aktiv. Eingetragen sind 2’102 Tests. Eine neue Prüfung umfasst 289 geordnete Kombinationen der 17 Bilder im Zustandsmodell, einschliesslich 17 Wiederholungen. Für diesen Stand ist hier kein bestandener Paketlauf vermerkt.
- [Inhalte und Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52629959585/job/162865484316) mit den 64 Jahresaufgaben, 25 ersetzten Karten, 68 Prüfungen der Gruppierung und nachgebildeten Xcode-Antworten. Jede der 300 Apple-Identitäten ist genau einmal vorgesehen.
- [Änderungsbereiche](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52629959585/job/162865484751) mit 63 Gegenproben. [Erhalt der Testdefinitionen](erhaltung-8a9d79b.json), [Abstammung](vergleich-8a9d79b.json), [Textinventar](swifttexte-8a9d79b.json) und [Dateibereiche](spannen-8a9d79b.json) sind auf denselben Produktstand bezogen.

## Noch nicht bestätigt

Beide iPad-Vorlagen für diesen Stand sind ungestartet. Die [vorherige Bildprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52628292225) gehört zu einem anderen Produkt. Der Tonausfall im Modell ist kein Nachweis für einen hörbaren Ton, die VoiceOver-Ausgabe oder die Bedienbarkeit des realen Blatts. Die Prüfung auf der Apple-Plattform, die unabhängigen Abnahmen und der signierte, intern verarbeitete TestFlight-Build stehen aus.
