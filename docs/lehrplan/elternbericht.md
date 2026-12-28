# Elternbericht nach Bereichen

[Quellstand b23fde2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b23fde24c7c371da6f4469df4a14d8676ac5cde6) · [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273322716/job/161655408949) · [Vergleich aller Auswahlen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52273484425/job/161655943264) · [Prüfdaten](berichtsteile-b23fde2.json) · [Abnahme](abnahme.md)

## Im Reisebuch

Ein Kind hat ein paar Kurzaufgaben bearbeitet und einen offenen Termin für Sport vorgemerkt. Die Familie möchte nur die kurze Übung nochmals besprechen.

1. «Reisebuch für Erwachsene» öffnen und den Gerätecode bestätigen.
2. «Bericht zusammenstellen» aufklappen. Anfangs ist kein Bereich ausgewählt. Neben jedem vorhandenen Bereich steht die Zahl der Einträge.
3. «Kurzaufgaben» einschalten. «Wiedervorlage» bleibt ausgeschaltet. Die Auswahl gilt für die Einträge dieses Bildprofils in allen Klassen und beiden Kantonen. Es gibt keine automatische Auswahl der übrigen Bereiche.
4. «Bericht sichern» wählen und die neue Systemabfrage bestätigen. Die Textdatei enthält die Aufgabe und die zugehörigen Vergleiche und Hilfen. Der vorgemerkte Sporttermin bleibt im Heft. Eingegebene Wörter oder Zahlen aus dem Freitextfeld werden nicht in den Bericht kopiert.

Die Zahl der Einträge sagt nichts über die Zahl richtiger Antworten aus. Ein bereits geöffneter Jahresauftrag kann beispielsweise als begonnen erscheinen. Eine persönliche Einschätzung bleibt eine Selbstauskunft.

## Welche Einträge angeboten werden

| Berichtsteil | Voraussetzung oder Grenze |
|---|---|
| Auswahlaufgaben und Modultests | Bestätigte Wahl. Geöffneter Tipp und Vorlesewunsch bleiben unterscheidbar. |
| Lektionschecks | Freiwillige Angabe nach dem Vergleich. |
| Fahrten nach Luzern | Bestätigter Halt. Die Zeiten der Fahrt gehören zum Spiel. |
| Bilder entdecken | Bestätigte Wahl. |
| Tagesziele | Auch ein begonnenes Blatt ist ausweisbar. |
| Kurzaufgaben | Eine Abgabe oder ein eigener Vergleich. Die blosse Öffnung genügt nicht. |
| Wortkarten und Nachrichten | Erfasster Vergleich. Ein Tonstart belegt kein Zuhören. |
| Lernstationen | Kontrollfragen mit den im jeweiligen Bereich erfassten Hilfen und eigenen Angaben. |
| Medienlabor | Bestätigte Verständnisfrage. Die praktische Ausführung bleibt offen. |
| Übungswege | Erfasste Eingabe oder Wahl mit Hilfen. |
| Rechnen mit Plättchen | Bestätigte Zahl und Anordnung. Unbekannte Gerätezeit bleibt offen. |
| Jahresaufträge | Auch begonnene Arbeit, eigener Weg, Hilfe, Vergleich und gegebenenfalls Tonangaben. |
| Kapitelaufgaben | Eigene Angabe zur Arbeit. Unbekannte Gerätezeit bleibt offen. |
| Wiedervorlage | Gewählte Termine. Eine Ausführung wird daraus nicht abgeleitet. |

Bei Lektionschecks, Fahrten, Bildern, Tageszielen, Kurzaufgaben und Jahresaufträgen konnte zuvor ein gültiger Bericht ohne Schaltfläche zum Sichern entstehen. [Angebot und Text](../../produkt/Packages/Sources/TaskEngine/Reisebericht.swift) werden jetzt anhand derselben Bereiche erstellt. Die Anzeige kann auf die letzten 20 Einträge beschränkt sein. Der ausgewählte Bereich enthält in der Datei auch ältere vorhandene Einträge.

## Unterbrechung, Zeit und gespeicherter Stand

Die Einstellungen prüfen die Minute ab der bestätigten Freigabe mit der monotonen Uhr. Beim Sichern und vor der Vormerkung einer Profillöschung müssen die ursprüngliche Sitzung und das geöffnete Lesezeichen noch gelten. Sobald die Löschung vorgemerkt ist, greifen die bestehenden Regeln für eine unterbrochene Löschung.

Eine Ausgabe oder ein Zurücksetzen benötigt eine eigene, einmalige [Freigabe](../../produkt/Packages/Sources/TaskEngine/Buchauftrag.swift). Wenn sich die Figur, die gespeicherte Revision, die Sitzung des Hefts oder dessen Inhalt geändert haben, ist ein erneutes Lesen nötig. Auch ein mit denselben Antworten neu angelegtes Heft ist eine neue Sitzung. Bei einer beschädigten Datei führt der Kinderbereich zum Reisebuch. Nur die im Erwachsenenbereich geprüften, immer noch identischen Bytes dürfen nach erneuter Freigabe entfernt werden. Es gibt keine automatische Reparatur.

Kopien des Dokuments im Speicher der App teilen denselben widerrufbaren Puffer. Nach Ablauf oder Widerruf dürfen daraus keine neuen Dateidaten abgerufen werden. Dateien und Bytes, die das System bereits übernommen hat, kann die App damit nicht zurückholen. Wer den Gerätecode kennt, kann den Erwachsenenbereich öffnen.

## So wurde verglichen

Die [15 Pakettests](../../produkt/Packages/Tests/TaskEngineTests/ElternberichtTests.swift) prüfen unter anderem Einzelhefte, fehlende Auswahlen, die exakte Zeitgrenze, 64 konkurrierende Zugriffe auf eine Erlaubnis, widerrufene Kopien, einen Profilwechsel mit Rückkehr, zwei verschiedene beschädigte Dateien und einen identischen Neuaufbau. Eine weitere Probe prüft die Kombination jedes anderen Bereichs mit einem Sporttermin. Bei Zeitstempel null bleiben Datumsangaben für Kapitel und Plättchen offen. Positive Zeitstempel werden weiterhin ausgegeben.

Beim [ersten Gesamtversuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52270642677/job/161646503096) bestanden 1’290 Pakettests. Die statische Quellprüfung beanstandete den Import von Synchronization. Der aktuelle Stand verwendet die bereits für die Ablage eingesetzte Sperre aus Foundation. Die Prüfregel blieb erhalten.

Die [getrennte Probe](../../steuerung/werkzeuge/lernreise/berichtsteile/Probe.swift) erzeugt gemäss [Prüfanleitung](../../steuerung/werkzeuge/lernreise/berichtsteile/README.md) 14 isolierte Hefte und ein gemeinsames Heft mit jeweils einem Eintrag pro Bereich. Die bisherigen ungekürzten Ausgaben der Einzelhefte liefern die Textabschnitte für die erwartete Ausgabe. Für die Auswahl werden Überschrift und Grenzen separat ergänzt. Die Probe prüft jede der 16’384 Kombinationen, einschliesslich der leeren Auswahl ohne Ausgabe. Die 16’383 im Speicher erzeugten Texte stimmten im UTF-8-Vergleich überein. Pro Ausgabe wurde bei gleichbleibendem Kopf ein Abschnitt weggelassen oder hinzugefügt. Alle 16’383 Änderungen wurden erkannt.

Die Einzelhefte verwenden dieselben fachlichen Textbausteine wie das gemeinsame Heft. Damit ist die Trennung der Bereiche für diese Testdaten geprüft. Richtigkeit jedes Textes, Bedienung des Dateidialogs, Zeitpunkt der Systemübernahme, Sprache, VoiceOver und die Gerätesperre brauchen eigene [Geräteproben](geraetecheck.md).
