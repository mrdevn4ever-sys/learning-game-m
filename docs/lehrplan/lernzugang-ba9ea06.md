# Nach einer Pause vergleichen und weiterhören

[App ba9ea06](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ba9ea062078e2a2f747af4a418a09e449751ac84) · [Prüfplan a1f6c58](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a1f6c581d4b1619c41cbd10af622b0c527d630b7) · [Vorlagen d4c33f1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/d4c33f1bad555ee2ae431ca1017f20a9f58e40eb) · [Zahlen und Prüfsummen](lernzugang-ba9ea06.json) · [Abnahme](abnahme.md)

## Was sich beim Lernen ändert

**Jahresauftrag.** Das Kind sieht nach der Wahl wieder die ursprüngliche Aufgabe, den Prüfpunkt und das Beispiel. Beim ersten Naturauftrag sind Falter, Schnecke und Amsel wieder da. Beim zweiten sind es die beiden Schälchen mit Schnee und Schmelzwasser. Der Käfer und das dritte Bild gehören erst zum zweiten Auftrag. Die App lädt diese Bilder aus dem Katalog. Die flüchtige Skizze des Kindes bleibt nach dem Schliessen gelöscht.

Die erste neu geöffnete Hilfe bekommt wie die spätere Hilfe einen eigenen Fokus. Nach der Bestätigung kann das Kind die Frage, den Zusatz, die gewählte Antwort und das Urteil getrennt hören. Das Urteil ist auf Deutsch. Zwei Sprachaufgaben haben deutsche Zahlenantworten. Für die übrigen Sprachaufgaben wird die Antwort in der Zielsprache vorgelesen. [Ansicht](../../produkt/App/Chnobel/Views/PruefheftView.swift) und [Zuordnung](../../produkt/Packages/Sources/TaskEngine/Jahresmappe.swift)

**Vorlesen.** Die [Vorlesetasten](../../produkt/App/Chnobel/Views/ZielwegeView.swift) teilen sich pro Lernreise einen Player. Die beiden [Nachrichtenübungen](../../produkt/App/Chnobel/Views/SprachmittlungView.swift) haben je eine eigene Gruppe. Beim Wechsel der Taste endet der bisherige Auftrag. Ein verspäteter Stopp der früheren Taste lässt den neuen Auftrag in Ruhe. Beim Prüfen und Weiterblättern stoppt die Ansage. Eine Audiounterbrechung fordert keinen Neustart an.

Beim Üben der Eingabeform löst ein erneutes Tippen nach Tonende oder Fehler einen neuen Versuch aus. Ein fehlendes Sprachpaket lässt den Hinweis beim betroffenen Abschnitt stehen. Rückmeldungen früherer Versuche sind an eine andere Kennung gebunden.

**Nachschlagen.** Die [Fragehilfe](../../produkt/Packages/Sources/TaskEngine/Lernsuche.swift) berücksichtigt ganze Fragen wie «Was bedeutet das Wort touch?» in Luzern und «Ich verstehe das Wort un balai nicht» in Bern. Der Originalausdruck, das verfügbare Fach und die Klasse begrenzen die Treffer. Ein angehängter Satzteil darf keine beliebige Übersetzung auslösen. Der [Frageverlauf](../../produkt/Packages/Sources/TaskEngine/Fragefaden.swift) trennt eine neue Wortfrage von der vorherigen Seite.

Die vorhandene Hilfe hat bei bestimmten Meldungen über eine Notlage auch mit «jetzt» oder «gerade» Vorrang. Ergänzt sind enge Wortfolgen zu Übergriffen auf eine andere Person. Für sachliche oder verneinte Sätze gibt es Gegenproben. Der Abgleich ist auf bekannte Formulierungen begrenzt.

## Was tatsächlich lief

| Prüfung | Ergebnis |
| --- | --- |
| Verteilung und Auswertung | 137 lokale Tests mit vorgezähltem Inventar, darunter nachgebildete Xcode-Ergebnisse und ein Vergleich mit Git |
| Zusammenführen der Prüfläufe | 96 lokale Tests, darunter Abbruch bei offenem Auftrag oder bereits vorhandenem Start |
| Aufgaben und App-Anbindung | 4 neue [Quellprüfungen](../../steuerung/werkzeuge/lernreise/test_lernzugang.py), 7 zu den Jahresangaben, 2 zur Fortsetzung und 6 zum Aufgabenbestand |
| UI-Registrierung | 5 Gegenproben. 255 Methoden mit Testpräfix und 10 gesondert registrierte Methoden ergeben 265 |
| Swift-Vorzählung | Alle 2’736 Definitionen des [Vorgängers](jahresangaben-1144266.md) unverändert, dazu sechs Pakettests, drei Tontests und ein Bedienfall |

Die 257 lokalen Python-Tests bestanden. Die Prüfung der Quellen umfasste auch 20 gezielt unterbrochene Verbindungen bei der Sprachausgabe und beim Vergleichen. Die Git-Kennungen wurden mit den Originalbäumen und den verwendeten Dateien abgeglichen. Für die lokale Auswertung trat die Vorzählung an die Stelle des noch ausstehenden Inventars aus dem Swift-Syntaxbaum. Die zehn neuen Swift-Tests wurden hier noch nicht ausgeführt.

Die [Geräteplanung](../../steuerung/werkzeuge/lernreise/ipadfolgen/plan.py) verteilt 265 UI- und 57 native Fälle auf zwölf Gruppen. Alle Gruppen behalten die Grenzen von 14 bis 24 UI-Fällen und 4 bis 13 nativen Fällen. 13 frühere UI-Fälle und die Stimmenwahl wechseln in die zwölfte Gruppe. Die übrigen 304 Fälle behalten ihre Zuordnung. Die vier neuen Gerätefälle sind in Gruppe zwölf.

Die [gemeinsame Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) führt die Paketprüfung vor den neun Einstiegen und den zwölf Gruppen aus. Die lokale Prüfung umfasste 63 Shellprogramme. Ein offener Auftrag blockiert die Ausgabe. Keine Änderung an den aktiven Workflows.

## Ausstehende Nachweise

Der [Lauf 52764742965](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) gilt für 3a9e342. Der Simulator und das Testprojekt waren am 30. Dezember um 14:28:35 UTC bereit. Um 14:46:24 UTC liefen die neun Einstiege. Diese Ergebnisse werden ba9ea06 nicht zugerechnet.

Offen sind die tatsächlichen Swift- und [Geräteprüfungen](geraetecheck.md), die unabhängige Abnahme und die Verarbeitung eines signierten internen TestFlight-Builds. Es gab keinen Upload und keine Veröffentlichung.
