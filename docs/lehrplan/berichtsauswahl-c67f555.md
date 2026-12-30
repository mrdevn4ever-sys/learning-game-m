# Vor dem Sichern sehen, was in der Datei steht

[Produkt c67f555](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f) · [Messwerte](berichtsauswahl-c67f555.json) · [13 Kriterien](abnahme.md)

In der [Elternansicht](https://github.com/mrdevn4ever-sys/learning-game-m/blob/c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f/produkt/App/Chnobel/Views/LernreiseView.swift) nennt die Vorschau direkt vor «Bericht sichern» die gewählten Bereiche und die Summe ihrer Einträge. Die Lernzielfilter schränken die Datei nicht ein. Ein ausgewählter Bereich umfasst die gespeicherten Einträge des aktiven Profils aus allen Klassen und beiden Kantonen. Auch wenn die Ansicht nur die letzten 20 Versuche zeigt, gilt diese Grenze für die Datei nicht.

Die Vorschau verwendet nur Bereichsnamen und vorhandene Anzahlen. Sie erzeugt noch keine Textdatei und liest keine Antworten. Eine leere oder widersprüchliche Auswahl ergibt keine Vorschau. Das Sichern verlangt weiterhin eine neue Gerätefreigabe. Beim Satzbau nennt die Datei das vorgegebene Beispiel, die Eingabeart, die Anzeige der Satzteile, die Anzahl der Hilfen und den Vergleich. Der eingegebene Satz wird nicht übernommen. Eine bereits gesicherte Kopie bleibt ausserhalb der App bestehen.

## Ein Hinweis ist keine Antwort

Bei «Post in zwei Farben» kann ein Kind den Hinweis öffnen und das Blatt verlassen. Nach dem Laden steht «Hinweis geöffnet.» im Jahresbericht. Wählt es vorläufig «4 Karten», bleibt das Urteil offen. Erst mit der Bestätigung erscheint «Die Wahl passt noch nicht.» Der Wortlaut bezieht sich auf die Kontrollfrage. Über die Ausführung der praktischen Aufgabe sagt die Wahl nichts aus.

Die [Prüfung der Jahresmappe](https://github.com/mrdevn4ever-sys/learning-game-m/blob/c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f/produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) lud für 124 Zuordnungen je vier Hilfestände aus einem temporären Speicher. Auf getrennten Kopien folgten beide Antwortvarianten, jeweils vor und nach der Bestätigung. Die 496 geladenen Stände, 992 vorläufigen Wahlen und 992 Bestätigungen ergeben 2’480 Zustände. Ein zusätzlicher Kapiteleintrag durfte den Jahresauszug nicht verändern. Umgekehrt blieb der Kapitelauszug gleich. Es wurde kein Betriebssystemprozess beendet.

## Was geprüft wurde

Ein [Linux-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52753779471/job/163277024984) prüfte die Änderungen. In 198 Sammlungen bestanden 2’406 Pakettests. Die 2’720 bisherigen Testdefinitionen blieben erhalten. Vier Pakettests kamen hinzu. Die 54 Speicher- und 264 Bedienfälle sind im [Inventar](erhaltung-c67f555.json) enthalten. Sie erfordern eine eigene Prüfung auf Apple-Plattformen.

Die [Bereichsprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f/produkt/Packages/Tests/TaskEngineTests/ElternberichtTests.swift) verglich Namen, Reihenfolge und Anzahl für 16’384 Kombinationen aus 14 Bereichen mit künstlichen Zählern. Bei acht Kombinationen aus drei Bereichen verglich sie zusätzlich den erzeugten Bericht mit der Vorschau. Für [Satzbau](https://github.com/mrdevn4ever-sys/learning-game-m/blob/c67f555bccd9a9bbb5ddbeab45dc0a92559a2d6f/produkt/Packages/Tests/TaskEngineTests/SatzbauTests.swift) wurden null, eine und zwei Hilfen geprüft. Die [statische Kontrolle](../../steuerung/werkzeuge/lernreise/ausgabe/test_berichtsauswahl.py) erkannte 24 gezielte Einzeländerungen. Sie zeigt keine iPad-Bildschirme.

Die [64 Jahresaufträge](auftragsabgleich-c67f555.json) ergeben je 62 gültige Zuordnungen in Luzern und im deutschsprachigen Bern. In den [5’952 Berichtsständen](jahresbelege-c67f555.json) zu den zwei Wahlurteilen fehlte keiner der 2’976 verlangten Texte und keine der 8’928 untersagten Ausgaben kam vor. Der thematische Bezug zur Papiereule hat weiterhin keinen eigenen Stufencode.

Für 278 Textstellen und Satzteile sind jetzt 2’328 Zuordnungen zu einem bestimmten Prüfkontext belegt. Dazu zählen 496 für die vier Hilfewortlaute. Die 834 offenen Zuordnungen entsprechen den drei Verwendungen Anzeige, Sprachausgabe und mögliche PDF-Darstellung pro Textstelle. Diese Zahlen sind keine zusätzlichen Testläufe. Die [frühere Prüfung](berichtsaussagen-49b8e9a.md) ist separat dokumentiert. Der neue Abgleich beschränkt sich auf die genannten Textstellen. Es wurde kein vollständiges neues Swift-Textinventar erzeugt.

## Nachprüfung

Den [Prüfer](../../steuerung/werkzeuge/lernreise/berichtstexte/verlauf.py) in der Projektkopie mit den [gebundenen Eingaben](../../steuerung/werkzeuge/lernreise/berichtstexte/stand-c67f555.json) ausführen. Die für spätere Arbeitskopien benötigten Dateien liegen im [Quellstand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/649e30d93bb9073e108db02ba02bdb40180768bf). Für die älteren Prüfdaten der Tests wird die vollständige Git-Historie benötigt. Die Befehle starten keinen GitHub-Lauf.

```bash
werk=steuerung/werkzeuge/lernreise
python3 -IB -m unittest discover -v -s "$werk/berichtstexte"
python3 -IB -m unittest discover -v -s "$werk/ausgabe"
python3 -IB "$werk/berichtstexte/verlauf.py" --stand c67f555 --zeilen | sha256sum
```

In der lokalen Prüfung bestanden 24 Tests der Berichtstexte und zwei der Auswahl. Für die Gegenprobe mit zwei Ständen lagen beide Sätze der Belege vor. Der ältere Prüfer wies die geänderte Swift-Datei zurück. Drei vertauschte Kombinationen von Auftrag und Protokoll lieferten keine Ausgabe.

Die 3’162 Statuseinträge ergeben `8282359d90f18249f6e92a70ecb26178fc8dc9be6e8961dee0f7239783ba8930`. Mit den Optionen `--job` und `--protokoll` wurden auch die echten GitHub-Metadaten und das vollständige Protokoll verglichen. Die Ausgabe der Statuseinträge blieb bytegleich. Die Rohprotokolle bleiben ausserhalb des Repositorys.

## Offen

Im Reisebuch auf dem iPad mindestens 21 Jahresversuche und einen weiteren Bereich vorbereiten. In der Lernzielansicht Klasse und Kanton wechseln. Nur «Jahresaufträge» für die Datei wählen. Alle 21 Einträge müssen angekündigt werden. Nach Gerätefreigabe muss die Datei auch den ältesten enthalten. Beim Abwählen und bei abgebrochener Bestätigung darf keine Datei entstehen. Mit zweitem Bereich, mit VoiceOver, sehr grosser Schrift, beiden Ausrichtungen, Hintergrundwechsel und abgelaufener Sitzung wiederholen. Beim Satzbau eine eigene Formulierung verwenden und prüfen, dass sie in der Datei fehlt.

Der [letzte Auftrag am Mac](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52741800395) erhielt keinen Runner. Für c67f555 fehlen der Build mit Xcode, die 54 Speicher- und 264 Bedienfälle auf Apple-Plattformen, die unabhängigen Prüfungen und der verarbeitete interne TestFlight-Build. Der verfügbare Zugang hat Schreibrechte in Entwicklung und Prüfbereich. Getrennte Berechtigungen, Signierung und Zugriff auf App Store Connect sind nicht bestätigt. Die vier Pflichtprüfungen des Hauptzweigs bleiben bestehen.
