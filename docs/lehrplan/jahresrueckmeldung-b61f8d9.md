# Offene Aufgaben finden und Rechenwege fortsetzen

[Produkt b61f8d9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/b61f8d91ab356ec1375c4070b7b742a3a676863f) · [Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/commit/856fcebb1bcad6821dd45808f4757b9a9b5cf9b3) · [Testinventar](erhaltung-b61f8d9.json) · [Messwerte](jahresrueckmeldung-b61f8d9.json) · [13 Kriterien](abnahme.md)

Die [fünf Prüfungen des Lernkerns](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52719505658) und die [drei Prüfungen von Material und Werkzeugen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52719817713) bestanden im ersten Versuch. Darin enthalten sind [2’361 Pakettests in 198 Testsammlungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52719505658/job/163161430903) und [132 Werkzeugtests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52719817713/job/163162489906).

## Fortsetzen nach Fach

Unter «Hier weitermachen» lässt sich ab zwei offenen Aufgaben nach Titel oder Fach suchen. Die Fachauswahl zeigt die tatsächlich vorkommenden Fächer. Ein fachübergreifendes Bilderpaar bleibt unter «Alle Fächer» erreichbar. «Alle zeigen» löscht Suche und Auswahl. Bleibt ein einziger Eintrag, ist er auch nach einer früheren Suche erreichbar.

Die [Prüfung der offenen Aufgaben](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b61f8d91ab356ec1375c4070b7b742a3a676863f/produkt/Packages/Tests/TaskEngineTests/WeiterlernenTests.swift) öffnet Jahresaufträge mit einem Tipp, lädt das Heft neu und vergleicht die Reihenfolge je Fach. Geprüft sind 124 Zuordnungen aus 64 Jahresaufträgen, verteilt auf jeweils 60 zulässige Kombinationen von Fach und Klasse in Luzern und Bern. Die Ansagetexte für diese Einträge enthalten das Fach. Der Schalter «Titel hören» liest die Bezeichnung der Aufgabe vor. Die Sprachausgabe selbst ist noch auf dem Gerät zu prüfen.

## Üben bei verstellter Uhr

In Mathematik und Deutsch bleiben die Angaben zu beiden Aufgaben erhalten, wenn die Uhr zwischendurch zurückgestellt wird oder die Zeit fehlt. In diesem Fall erklärt der Rückblick die unsichere Zeitspanne. Für das betroffene Paar wird kein Wiederholungstermin berechnet. Bei einem neu begonnenen Paar mit plausiblen Zeitangaben kann wieder ein Termin entstehen.

Die [Prüfung der Aufgabenpaare](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b61f8d91ab356ec1375c4070b7b742a3a676863f/produkt/Packages/Tests/TaskEngineTests/MathejournalTests.swift) umfasst beide Kantone, beide Fächer, vier Stellen im Ablauf und zwei Zeitfehler. In allen 32 Fällen blieben die Angaben nach Wiedergabe erhalten. Der alte Versuch hatte keinen neuen Termin. Alle 32 frischen Versuche erhielten wieder eine Frist. Eine weitere Prüfung trennt gleichzeitig offene Blätter nach Kanton und Bildprofil.

## Hausaufgaben und iPad

Ein Kind, das bei einer Textaufgabe die gesuchten Zahlen schon zugeordnet hat, soll nach dem freiwilligen Öffnen seines Pausenblatts direkt beim Rechenweg weitermachen können. Der Entwurf bleibt nur in der laufenden Sitzung verfügbar. Ein auf dem Gerät gespeichertes Blatt folgt derselben Regel für den Einstieg.

Die [Bedienprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/blob/b61f8d91ab356ec1375c4070b7b742a3a676863f/produkt/App/ChnobelUITests/LernmaterialUITests.swift) ergänzen die Suche nach einem älteren Modultest sowie das Öffnen eines Pausenentwurfs in grosser Schrift. Alle 2’554 bisherigen Zeilen mit Prüfbedingungen dieses Typs blieben erhalten, neun kamen hinzu. Die sechs Prüfungen zur Barrierefreiheit blieben im Quelltext erhalten. Die [Geräteanleitung](geraetecheck.md) beschreibt den ausstehenden Nachweis. Die Planprüfung und ein Quellvergleich belegen keine erfolgreiche Bedienung auf dem iPad.

## GitHub-Meldungen

Am [29. Dezember](startbefund-d8ce758.md) endeten 145 verschiedene Diagnosen mit einem Fehler. Davon hatten 84 denselben Befund zum historischen Ausgangsstand. Viele Zwischenstände lösten getrennte Prüfungen aus. Für den 30. Dezember verwendet die [Zwischenbilanz](jahresrueckmeldung-b61f8d9.json) die Startzeit. Sie erfasst 34 beim Abruf bereits fehlgeschlagene Läufe mit Start zwischen 00.00 und 10.19.08 Uhr Schweizer Zeit. Davon entfielen 16 auf das iPad, zehn auf das Lernheft und acht auf den Lernplan. Bei fünf der 16 iPad-Läufe fehlte schon die Rechnerzuteilung.

Vier der acht Lernplanläufe erwarteten jeweils eine Ansicht weniger als im Quellstand enthalten war. Die [lokale Vorprüfung](../../steuerung/werkzeuge/lernreise/sammelprobe/README.md) kann jetzt vorab die Prüfzeile mit den tatsächlichen Swift-Dateien vergleichen. Im aktuellen Quellstand sind es 70 Dateien und 940 Ansichten. Die absichtlich fehlerhafte Gegenprobe meldete Zeile 99. Bei vier absichtlichen Abweichungen blieb die Ausgabe leer. Die richtige Vorlage war mit und ohne Gegenprobe bytegleich. Alle 43 lokalen Werkzeugtests bestanden. Die Option muss beim Zusammenstellen der Vorlagen verwendet werden. Sie kann GitHub-Starts durch andere Wege nicht sperren.

## Grenzen der Prüfung

Die [Prüfung der Jahresberichte](jahresbelege-b61f8d9.json) deckt 5’952 Zustände und 1’488 zusätzliche Zeitfälle ab. Sie prüft zwei konkrete Aussagen zur bestätigten Wahl. Die Ergebnisse belegen keine Lernwirkung. Die [38 lokalen TestFlight-Prüfungen](jahresrueckmeldung-b61f8d9.json) verwenden künstliche Antworten und Testdaten.

Um 09:24:07 UTC am 30. Dezember war [ein älterer iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) aktiv. Für b61f8d9 wurde kein weiterer Mac-Auftrag eingereiht. Die 54 nativen Speicherfälle und 264 Bedienfälle sind auf diesem Stand offen. Für Entwicklung und unabhängige Prüfung bestehen weiterhin gemeinsame Schreibrechte. Der Zugang zur Signierung und zu App Store Connect ist unbestätigt. Unabhängige Beurteilungen und der Nachweis eines verarbeiteten signierten internen TestFlight-Builds fehlen. Die vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
