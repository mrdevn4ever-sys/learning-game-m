# Was möchtest du noch einmal üben?

[Geprüfter Paketstand 323deec](https://github.com/mrdevn4ever-sys/learning-game-m/commit/323deecb0348aaf1f95732f82c43cc8fc09c13cd) · [Swift-Prüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52250940156/job/161581821423) · [Xcode-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251671266)

## Ein Beispiel aus der ersten Klasse

1. In **Lernen mit Beispielen** die Deutschlektion mit dem Reim auf Maus öffnen. In **Mitmachen** zuerst selbst versuchen, dann einen Tipp aufdecken.
2. Unter **Selbst probieren** die neue Aufgabe lösen und mit dem Beispiel vergleichen. Der Vergleich allein erzeugt keinen Eintrag.
3. Wer beim nächsten Mal wieder mit einem Schritt üben möchte, wählt **Ich brauche noch einen Schritt**. Erst **Angabe ins Heft eintragen** bestätigt die Wahl. Ohne Bestätigung bleibt die Wahl auf der geöffneten Seite.
4. Nach der Bestätigung führt **Meine Lektionschecks** in derselben Klasse und im selben Kanton zurück zu **Mitmachen**. Der Tipp ist zunächst verdeckt. Der freie Entwurf wird nicht wiederhergestellt.

| Eigene Angabe | Neuer Einstieg | Vorschlag für eine Pause |
|---|---|---|
| Ich kann meinen Weg erklären. | Selbst probieren | 3 Tage |
| Ich brauche noch einen Schritt. | Mitmachen | 1 Tag |
| Ich bin unsicher. | Verstehen | 1 Tag |
| Ich habe nur verglichen. | Selbst probieren | 1 Tag |

Der [Lektionscheck](../../produkt/Packages/Sources/TaskEngine/Lektionsheft.swift) ist freiwillig. Das Kind kann einen Vergleich öffnen, ohne die eigene Arbeit in der App einzugeben. Chnobel kennt weder den Inhalt der Arbeit noch alle verwendeten Hilfen. Die Angabe zählt weder als richtige Antwort noch als Kompetenznachweis. Sie verändert keine Modulwahl und keine Spielwertung.

## Wiederfinden und Vertraulichkeit

Die Übersicht zeigt die letzte bestätigte Angabe je aktiver Lektion des aktuellen Bildprofils, Kantons und Schuljahrs. Zuerst stehen fällige Aufgaben nach Termin, dann zeitlich unklare und anschliessend spätere. Nach fünf Seiten lassen sich weitere einblenden. Unter [Lernchecks und Jahresbilanz](pruefheft.md) steht die Angabe auch beim ursprünglichen Abschnitt. Wer in einer anderen Klasse blättert oder bei einer offenen Spielrunde nachschlägt, kann dort keine Angabe für die eigene Klasse erzeugen.

Die Gerätezeit bei der Bestätigung bestimmt den Vorschlag. Ein Tag entspricht 86’400 Sekunden. Eine vor dem Termin bestätigte Angabe kann die bestehende Frist verkürzen oder beibehalten. Zeiten ausserhalb des darstellbaren Bereichs sowie eine fehlende oder zurückgestellte Uhr führen zu einem offenen Zeitpunkt. Es gibt keine Benachrichtigung und keine Pflicht zur Wiederholung.

Bei der Bestätigung prüft die App den aktuellen Stand des Hefts, den Kanton, die Klasse und die Lektion. Die [Datenübersicht](../datenschutz/lernreise.md) beschreibt den Eintrag. Das geschützte Reisebuch zeigt bis zu 20 Einträge, der Export alle. Angegeben wird die höchste bei diesem Besuch in **Mitmachen** aufgedeckte Hilfe. Andere Hilfen bleiben unbekannt.

## Nachweise und Grenzen

- Die [13 Tests zum Lektionsheft](../../produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) prüfen unter anderem 390 unterschiedliche Lektionen mit je 378 aktiven Lektionen in beiden Kantonen. Die 756 Zuordnungen umfassen alle sechs Klassen, den unterschiedlichen Sprachbeginn, ältere Heftstände, die getrennte Ablage in zwei Profilen, Export und Löschung.
- Der [Test der App-Oberfläche](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) heisst **testLektionscheckMitEigenerAngabeUndVerdecktemTippNachNeustart**. Die Registrierung allein bestätigt keine Bedienung am iPad. Weitere [Geräteprüfungen](geraetecheck.md) betreffen die Sprache, die Sichtbarkeit des Hinweises, Fehler beim Speichern und das Verhalten beim Wechsel der App.
- Der [Katalogabgleich](heftvergleich-323deec.json) prüft die hinterlegten Zuordnungen. Ob diese Übungen für jede einzelne Kompetenz genügen, bleibt Gegenstand der unabhängigen pädagogischen Prüfung.

## Tagesziel und Modultest

Für Aufgaben mit gespeichertem Beginn ist die erste Anzeige massgeblich. Beim Lektionscheck zählt die freiwillige Bestätigung. Angenommen, der Termin ist um 09.00 Uhr und das Kind bestätigt die Wahl 20 Sekunden danach. Wer die zweite Frage eine Sekunde vor 09.00 Uhr öffnet, behält den bisherigen Termin. Wer sie um 09.00 Uhr oder eine Sekunde danach öffnet, kann bei einer neuen Frage und passender Wahl nach der ganzen Pause den längeren Abstand erhalten. Nach freiwilligem Üben zählt auch der tatsächliche Abstand zur letzten bestätigten Wahl.

Für [147 verschiedene Ziele](fristen-323deec.json) in elf Fachbereichen gibt es 142 Zuordnungen in Luzern und 143 im deutschsprachigen Bern. Der [Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251295052/job/161582940883) prüft für jede Zuordnung drei Öffnungszeiten im Tagesheft und drei im Modultest sowie eine dritte Modulfrage eine Sekunde nach einem freiwilligen Versuch. Die Sollwerte stammen aus einem [festen Zeitstrahl](../../steuerung/werkzeuge/lernreise/fristen/Probe.swift). Das Paket liefert die richtigen Antworten, um die Zeitregeln isoliert zu prüfen.

Im [Ausgangsstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ca10299af3fb08d078a3a271890c3bb161841e20) wichen 1’425 von 1’995 Fällen ab. Im geprüften Stand entsprachen alle Ergebnisse den Vorgaben. Die letzte Zahl der Klassenzeilen zählt Abweichungen fortlaufend. Die [erste Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52251223924) scheiterte vor dem Start des Vergleichs an der Einrückung des erzeugten Prüfauftrags. Der neue Auftrag wurde auf gültige YAML- und Shell-Syntax geprüft. Der [lokale Aufruf](../../steuerung/werkzeuge/lernreise/fristen.sh) benötigt die Git-Historie und Swift 6. Er verwendet ausschliesslich synthetische Daten.

## Eintrag ändern und wieder einsteigen

Über «Neue Angabe vorbereiten» lässt sich die Auswahl erneut öffnen. Die vorherige Angabe bleibt erhalten. Erst eine weitere Bestätigung schreibt eine neue Zeile. Die Hilfen in «Mitmachen» zählen bis zum jeweiligen Eintrag. Öffnet das Kind danach einen zusätzlichen Schritt, verändert sich der frühere Eintrag nicht. Die Entwürfe bleiben bis zum Schliessen der Seite erhalten.

Die Taste im [Prüfheft](pruefheft.md) nennt den Teil der Lektion, in dem es gemäss der letzten Angabe weitergeht. Nach Ablauf der Frist fordert die Seite das Kind zum Erklären auf, ohne eine weitere Pause zu verlangen. [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52353852019/job/161928119529) und [Geräteprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52355104929) haben getrennte Ergebnisse.
