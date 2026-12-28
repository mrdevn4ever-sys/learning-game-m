# Hilfe im Matheatelier

[Produkt dd13600](https://github.com/mrdevn4ever-sys/learning-game-m/commit/dd1360094c89384c1154df93cdba7d30f272fa5e) · [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52403669084/job/162098213023) · [Kontrollrechnung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52404931816/job/162102420101) · [iPad-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52405201467)

## Vergleich mit einer späteren Aufgabe

Ab [bd7e842](https://github.com/mrdevn4ever-sys/learning-game-m/commit/bd7e842113a07b6822ff6b806bd4b8078ffb89c4) kann ein Kind im aktuellen Profil [einen Vergleich und eine Wiedervorlage merken](uebungstermine.md). Ohne diesen Schritt bleibt das Übungsblatt beim Verlassen ungespeichert. Die [erneute Kontrollrechnung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52410325798/job/162120495080) prüft die drei Felder und die Zeitabstände getrennt. Für die iPad-Bedienung siehe [Geräteprüfung](geraetecheck.md).

## Vom ersten Versuch zur eigenen Lösung

Bei einer leeren Eingabe fragt das Atelier nach der Zahl. Eine unlesbare Schreibweise führt zu einer Erklärung der Einheit. Bei einem anderen Wert vergleicht die App die Zahl mit möglichen Zwischenergebnissen. Passt keine dieser Spuren, gibt die Aufgabe einen Hinweis zu ihrer Situation. Die Zahl allein verrät weder den Denkweg noch die Ursache einer Abweichung.

Beispiel aus der zweiten Klasse. Ein Band beginnt bei 3 cm und endet bei 13 cm.

| Eingabe | Was das Kind erfährt |
|---|---|
| 13 | Das ist die Endmarke. Der Abschnitt vor dem Band gehört nicht dazu. |
| 11 | Zwischen zwei Strichen liegt jeweils ein Abstand. |
| 3 | Hier beginnt das Band. Wie weit reicht es von dort aus? |
| 10 cm | Die Länge passt. Das gleiche Band beginnt nun bei 2 cm. Bei welcher Marke endet es? |

Das Zusatzfeld hat eine eigene Prüfung. Ein Kind kann einen Zwischenschritt lösen, ohne damit die Hauptaufgabe abzuschliessen. Der Rückweg lässt die erste Eingabe zum Ändern stehen. Das Öffnen der Erklärung ist getrennt von der Eingabe. Eine Änderung verdeckt die vorherige Rückmeldung. Der Rückblick gilt nur für die geöffnete Reihe. Für eine Aussage über selbstständiges Können oder Lernen nach einer Pause reicht diese Beobachtung nicht.

## Sechs Klassen

| Klasse | Drei Reihen | Eine neue Anwendung |
|---|---|---|
| 1 | Stühle, Zahlensprünge, verdeckte Steine | Wie viele Stühle fehlen, wenn ein Kind dazukommt? |
| 2 | Zehnerbündel, Messstrecke, Spiegelung | Was ändert sich an den einzelnen Perlen, wenn ein Säckchen geöffnet wird? |
| 3 | Rückgeld, Beete, Abstimmung | Wie viele Beete gibt es nach einer zusätzlichen Spalte? |
| 4 | Fahrplan, Kombinationen, Gewichte | Wie viele ganze Pakete reichen für die fehlende Menge? |
| 5 | Umfang, Längen, Ausgleich | Wie lang ist der Zaun, wenn zwei gegenüberliegende Seiten länger werden? |
| 6 | Massstab, Median, Wahrscheinlichkeit | Was passiert mit dem Median, wenn sich der grösste Wert verdoppelt? |

Jede Reihe enthält sechs Ausgangssituationen. Die drei Reihen der sechsten Klasse bleiben als freiwillige Zusatzangebote bezeichnet. Die ersten 36 Aufgaben haben eine Skizze. Eine deutsche Systemstimme kann die jeweils zugänglichen Texte lesen. Der Lesetext für die Tasten stammt aus den festen Aufgaben und der Auswertung. Das Zusatzfeld akzeptiert auch die bestätigte Übernahme vom Schreibblatt.

## Nachweise und Grenzen

- Die [Paketfälle](../../produkt/Packages/Tests/TaskEngineTests/AtelierhilfeTests.swift) vergleichen die 216 Zusatzwerte mit ausgeschriebenen Erwartungen, einschliesslich Zeiten, Geld und Umrechnungen. Sie prüfen auch Kollisionen wie zwei Brotsorten mit zwei Aufstrichen. Dort ergeben Summe und Produkt dieselbe Zahl. Die richtige Zahl erhält keinen Fehlerhinweis.
- Die [separate Rechnung](../../steuerung/werkzeuge/lernreise/atelier/Atelierprobe.swift) vergleicht für 108 Fälle je drei Felder mit Sollwert und beiden Nachbarwerten. Sie prüft 972 Eingaben, 1’188 Lesetexte auf leere Ausgaben und unbeabsichtigte Platzhalter sowie die Auswahl des Hinweises für 312 Kombinationen aus Aufgabe und abweichendem Wert. Das Programm verwendet denselben Aufgabentext wie die App. Eine fachliche Zweitprüfung und tatsächliches Anhören stehen aus.
- Die [Mathekarten](../../produkt/Packages/Sources/TaskEngine/Mathewahl.swift) nutzen die bestehende Kartenkennung und prüfen zusätzlich den gesamten Inhalt. Die Rückfrage nach einer Fehlwahl nennt Abstand, Richtung und eine passende Kontrolle. [192 Karten](../../produkt/Packages/Tests/TaskEngineTests/MathewahlTests.swift) mit 384 Fehlwahlen decken alle 16 Rechenarten des Generators einschliesslich früherer Aufgaben ab. Die bisherige Auswahl pro Stufe bleibt bestehen.
- Bei «Meine Rechnung» führt ein leeres Feld zurück zur Eingabe. Ein Zahlendreher mit einem gesuchten Betrag unter hundert führt zu einer Zehnerfrage. Die Grösse des gesuchten Wertes bestimmt hier die Schwierigkeit.
