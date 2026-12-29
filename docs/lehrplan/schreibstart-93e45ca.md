# Eine gelesene Ziffer selbst berichtigen

[Produkt 93e45ca](https://github.com/mrdevn4ever-sys/learning-game-m/commit/93e45caf1898090563ce6a43c07a2fe17a315161) · [Prüfwerkzeuge 581ea00](https://github.com/mrdevn4ever-sys/learning-game-m/commit/581ea00a565da36521c04481ca2b8f8b7fd2ef5d) · [Ergebnisse](schreibstart-93e45ca.json) · [Geräteplan](ipadfolgen-93e45ca.json)

## Vom Strich zur Antwort

Bei «Wie viel ist 8 + 7?» kann das Kind weiter mit Plättchen arbeiten, Ziffern tippen oder das Rechenblatt öffnen. Beim Schreiben nimmt jedes Feld eine Ziffer auf. Die Lesetaste kennt die richtige Lösung nicht. Das Kind kann jede Lesart mit einer Taste ändern. Es muss jedes Feld einzeln bestätigen.

Beispiel mit absichtlich vorgegebenen Lesarten im Modelltest

| Schritt | Im Schreibblatt | Auf der Aufgabenseite |
| --- | --- | --- |
| Die erste Ziffer bestätigen | 1 | Noch keine neue Antwort |
| Im zweiten Feld 6 lesen lassen und 5 wählen | 5 ist noch offen | Noch keine neue Antwort |
| Das zweite Feld bestätigen | Die bestätigte Zahl ist 15 | Noch keine neue Antwort |
| Zahl zur Auswahl zeigen | Das Blatt schliesst | 15 steht zur Wahl. Eine frühere Antwort bleibt bestehen. |
| Meine Zahl 15 auswählen | Geschlossen | Die App speichert die direkte Auswahl. |
| Versuch abgeben | Geschlossen | Die Rückmeldung gilt für 15. |

Beim Tippen nach einer Auswahl wechselt die Eingabeart erst mit der nächsten Übernahme. Die neue Antwort und die Rücknahme einer früheren Antwort gehören zur selben Speicherung. Schlägt die Speicherung fehl, bleibt der bisherige Stand erhalten. Ist der Schreibvorgang ungewiss, wird die Seite für weitere Eingaben gesperrt.

Die bisherige Archivkennung bleibt gleich. Das Archiv erfasst die ausdrückliche Wahl der Zahl im Modus «auswahl». Die flüchtige Vorschau erbringt keinen Nachweis für eine bestimmte Stiftart, Zuverlässigkeit der Erkennung oder selbst erarbeitete Lösungsstrategie. Der synthetische Debugfall bleibt separat.

## Was ausgeführt wurde

- [2’132 Pakettests in 198 Gruppen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52639004511/job/162895827722) einschliesslich sieben zusätzlicher Prüfungen zur Lesart pro Feld. Darunter sind alle 100 Kombinationen aus gelesener Ziffer und erneut gedrückter Taste.
- [Gegenprobe mit der App-Sitzung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52639004511/job/162895827922) mit 110 zulässigen und zwölf unzulässigen Eingaben, Berichtigung, Wechsel der Eingabeart, Rücknahme, erneutem Öffnen, Abbruch und drei Fehlerarten. Die Gegenprobe lief auch mit den gebauten Paketmodulen. Sie nutzt die echte Ereignisprüfung und ein Speicherdoppel. SwiftData, Schlüsselbund, Apple Pencil und das Zeichnen auf Glas sind damit noch offen.
- [82 Prüfungen der Werkzeuge](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52639255413/job/162896660840) mit nachgebildeten Testbäumen und Fehlerfällen. In den elf Gruppen sind 54 native und 252 Bedienfälle eingeteilt. Die beiden neuen Fälle stehen jeweils am Ende von Gruppe 10 und 11. Die früheren 304 Zuordnungen bleiben erhalten. [63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52639255413/job/162896660460) prüfen die Aufteilung des Vergleichs mit dem früheren Stand.
- Im [ersten Versuch](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52638322574/job/162893498342) bestand die Paketprüfung. Die Quellprüfung forderte den bisherigen Hinweis zur ausgeschalteten Erkennung. Der korrigierte Stand zeigt ihn bei deaktiviertem Lesen und erklärt bei aktiviertem Lesen das Bestätigen. Die Prüfung blieb unverändert.

## Bezug zum Lernmaterial

Der [gebundene Abgleich](auftragsabgleich-93e45ca.json) enthält 64 unterschiedliche Jahresaufträge aus elf Lernbereichen. Je Profil sind 62 Aufträge und 60 Kombinationen aus Fach und Klasse vorhanden. Die Auswahl für die 3. und 4. Klasse berücksichtigt die Fremdsprache des jeweiligen Profils. Die 25 Nachfolgekarten sind pro Kanton zugeordnet. Eine Aufgabe zu nachhaltiger Entwicklung hat einen Themenverweis ohne eigenen Stufencode. Der Abgleich prüft die hinterlegten Kennungen und Verweise. Die fachliche Eignung jeder Zuordnung sowie die Wirkung im Unterricht brauchen eine unabhängige Prüfung.

## Ältere iPad-Befunde

Im [Fachlauf aus der Mail](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) fehlte beim erneuten Öffnen der erwartete Einstieg in die Deutschaufgabe. Ein weiterer Test erreichte die Zeichenfläche nicht. Die beiden Lesefälle liefen als Bedienfolge durch. Die Prüfung der Laufzeitwarnungen schlug fehl. Die Zeitpunkte allein weisen keine bestimmte Tonfunktion als Ursache nach.

Im [zweiten Teil zu 22a404f](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52575580835/job/162833343543) meldete die Konsole einen bestandenen und 23 fehlgeschlagene Bedienfälle. Bei 19 der Fehler führt die Zeilennummer zum gemeinsamen Aufruf der Lernreise. Zweimal blieb der Profilknopf in der Suche aus. Zweimal verweist die Zeile auf eine allgemeine Tastensuche. Die Quelle wurde inzwischen beim Laden des Reisehefts geändert. Die neue Diagnose unterscheidet Vordergrund, Profilknopf, Ladefehler und Lernreise durch getrennte Prüfstellen. Sie enthält keine Profiltexte. Ob der damalige Fehler noch auftritt, erfordert einen erneuten iPad-Lauf.

Im [fünften Teil zu 3fe424a](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52279134112/job/162804055498) endeten 17 Bedienfälle laut Konsole erfolgreich. Zwei scheiterten. Der erste suchte den Bildhinweis zur Katze. Heute prüft er auch das Verschwinden der Hilfetaste. Der zweite wartete auf die Rückmeldung nach «Wahl prüfen». Die gemeinsame Testzeile verrät weder Fahrt noch Halt. Beide Folgen müssen auf dem aktuellen Stand beobachtet werden.

Die [Geräteanleitung](geraetecheck.md) enthält die einzelnen Beobachtungen. Die Vorlagen wurden als YAML eingelesen und ihre 60 Shell-Schritte syntaktisch geprüft. Beide Geräteaufträge zu diesem Stand sind ungestartet. Die [13 Kriterien](abnahme.md) bleiben massgeblich.
