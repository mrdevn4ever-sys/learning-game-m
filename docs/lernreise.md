# Lernreise auf dem iPad

Nach dem Vergleich auf einer Lernseite kannst du festhalten, was dir noch helfen würde. Über [Meine Lektionschecks](lehrplan/lektionschecks.md) öffnest du die Seite später beim Beispiel, im Teil «Mitmachen» oder bei der eigenen Aufgabe. Auch ohne Eintrag kannst du üben.

Stand 28. Dezember 2026. Entwicklungszweig [feat/chnobel-lernwege-18](https://github.com/mrdevn4ever-sys/learning-game-m/tree/feat/chnobel-lernwege-18). Es gibt keine interne TestFlight-Freigabe. Alle beschriebenen Versuche verwenden künstliche Bildprofile.

## Wo finde ich was?

- **Lernreise → Mit Zug oder Schiff nach Luzern** öffnet die [beiden Spielwege und das eigene Reisebuch](lehrplan/luzernfahrt.md). Jede Fahrt umfasst drei Halte. Auch mit Tipp stehen am Ende alle drei Orte zur Wahl. Nach dem ersten Eintrag heisst der Einstieg bei geschlossenem Ausflug **Meine Reiseseiten · Luzern**.
- **Lernreise → 1. Klasse → Dein Rechenweg** führt zur [freien Zahl und zum Plättchenbild](lehrplan/rechenweg.md). Die Auswertung beginnt erst bei «Prüfen und eintragen».
- **Lernreise → Lernchecks und Jahresbilanz** führt zum [Prüfheft](lehrplan/pruefheft.md). Je Fach gibt es Lernseiten, einzelne und gemischte Modulfragen und offene Kapitelaufgaben. Überspringen zählt nicht als Antwort. Angefangene Runden lassen sich wieder aufnehmen.
- **Lernreise → Lernen mit Beispielen** bietet die Fragehilfe, Fachseiten, offene Aufgaben und die Jahreswege. «Meine Themen» bezieht sich auf bestätigte Spielkarten.
- **Reisebuch für Erwachsene → Lernziele und Quellen** zeigt nach Gerätefreigabe Ziele, Grenzen und Lehrplanverweise zur aktuellen Klasse. Das Reisebuch schliesst beim Verlassen der App oder nach einer Minute. Auf einem gemeinsam genutzten iPad kann jede Person mit dem Gerätecode öffnen.
- Der [Katalogabgleich](lehrplan/abgleich.md) zeigt den aktiven Bestand. Die [13 Kriterien](lehrplan/abnahme.md) unterscheiden Entwicklungsprüfungen und Abschlussbelege.

## Vor dem ersten Spiel

Öffne im Reiseheft **Lernreise → Lernen mit Beispielen**. Die [Lernmaterialübersicht](lernmaterial.md) beschreibt die 390 Lektionen nach Klasse und Fach, die Hilfen und die Grenzen der bisherigen Erprobung.

## Eine Runde ausprobieren

1. Starte das [Reiseheft](../produkt/App/README.md), wähle den Fuchs und öffne **Lernreise**. Die Wahl zwischen Zug und Schiff ändert die angebotenen Fächer nicht.
2. Mit einem neuen Profil in Luzern und der 1. Klasse beginnt Mathematik bei «6 + 4 = ?». Wähle eine Antwort und ändere sie noch einmal. Erst **Auswahl prüfen** übernimmt sie in den Bericht. Die Tasten 1, 2 und 3 wählen die Optionen, die Eingabetaste bestätigt.
3. Öffne den Tipp und verlasse die Lernreise vor der Abgabe. **Weiterlernen** soll dieselbe Frage, den Tipp und die unbestätigte Wahl wieder zeigen. Pausiere eine weitere Runde. Die drei jüngsten Pausen erscheinen oben, weitere sind über Kanton, Klasse und Fach erreichbar.
4. In der 3. Klasse erscheint für Luzern Englisch und für Bern Französisch. Ab Klasse 5 sind beide Sprachen verfügbar. Ein Wechsel erhält die früheren Einträge mit dem ursprünglichen Kanton.
5. **Wiederholen** bietet bis zu drei passende Karten der gewählten Klasse an. Entscheidend ist die jüngste Abgabe pro Karte. Eine passende Antwort ohne Tipp entfernt sie aus der Merkliste. Das ist keine Messung des langfristigen Behaltens.
6. Unter **Vertiefen · weitere Karten** bietet jedes der sechs zusätzlichen Fächer drei Aufgaben pro Klasse. Starte eine Zusatzrunde, pausiere und öffne eine Grundrunde im selben Fach. Beide lassen sich getrennt fortsetzen.
7. Bei einer Mathekarte öffnet **Auf dem Blatt rechnen** ein Blatt mit bis zu acht Feldern für Ziffern und die Zeichen +, −, ×, = und ÷. Bestätige die Zeichen einzeln und ändere eine Stelle über ihre Feldtaste. Die Tastaturkürzel für Minus, Mal und Geteilt sind `-`, `*` und `/`. Für eine ganze Zahl, die genau einer Option entspricht, lässt sich die Wahl zur Karte übernehmen. Preise mit Rappen, Uhrzeiten oder ganze Rechnungen werden auf dem Blatt nicht automatisch ausgewertet. Die direkte Wahl auf der Karte steht immer zur Verfügung.
8. Auf der Startseite sind unter **Für Erwachsene** die Handschriftvorschau und das Tageslimit je Bildprofil einstellbar. Die Vorgabe ist unbegrenzte Zeit. Nach Bestätigung des Gerätecodes sind 5, 10, 15, 30 oder 60 Minuten wählbar. Zeichnen und Tippen bleiben bei ausgeschalteter Erkennung möglich.

## Inhalt und Grenzen

Es gibt 276 feste Aufgaben neben den generierten Matheaufgaben. Die [Kartenliste](../produkt/inhalte/lernreise/karten-v1.json) enthält die 168 ursprünglichen Aufgaben. In neuen Runden gelten [25 fachliche Ersetzungen](lehrplan/ersatz-v2.md) und bei der Vertiefung [13 überarbeitete Karten](lehrplan/vertiefung-v2.json). Pro verfügbarer Fach- und Klassenkombination ausserhalb Mathematik gibt es drei Karten. Bei weiteren Runden ändern sich die Reihenfolge und die Anordnung der Antworten. Praktisches Tun, freies Sprechen, eigenes Gestalten, Lesen ohne Hilfe und selbst entwickelte Lösungen lassen sich aus einer Auswahl allein nicht ableiten.

Der [offene Lehrplanabgleich](lehrplan/lernreise-v1.json) führt jede dieser Karten mit einer fachlichen Begründung und einer Grenze auf. Die Quellen enthalten Ausgabe und Abrufdatum für [Luzern](https://lu.lehrplan.ch/downloads.php) und [Bern](https://be.lehrplan.ch/downloads.php). Die Angaben ohne Stufenbuchstaben sind Suchhilfen. Das Inventar lässt den Freigabestatus jeder Karte ausdrücklich offen.

| Ursprüngliche Karten vor dem Austausch | Luzern | Bern |
|---|---:|---:|
| Thematischer Teilbezug, teils bis zur Kompetenzstufe | 119 | 119 |
| Noch keine belastbare Zuordnung | 25 | 25 |
| Bildung für nachhaltige Entwicklung als Querschnitt | 18 | 18 |
| Im Profil für die betreffende Klasse nicht angeboten | 6 | 6 |
| Grundkarten | 168 | 168 |

Die [zusätzlichen 108 Karten](lehrplan/vertiefung-v1.json) decken Natur, Mensch, Gesellschaft, Medien und Informatik, Musik, beide Gestaltungsfächer und Sport ab. Pro Klasse sind es 18. Für die 25 Grundkarten ohne belastbare Zuordnung ist je eine Alternative im selben Fach und Schuljahr benannt. Die ursprünglichen 25 Karten bleiben in alten Runden erhalten. Alle 25 neuen Karten sind mit Teilhandlungen verknüpft. Die unabhängige Fachprüfung steht aus. Beispielsweise ist die Auswahl einer beschriebenen Tonfolge kein Nachweis, dass ein Kind sie hören, spielen oder aufschreiben kann.

[Mathematik](../produkt/inhalte/lernreise/mathe-v1.json) verwendet 16 Aufgabenfamilien im Generator. Neue reguläre Runden nutzen davon 15. Prozentualer Rabatt bleibt früheren Spielständen vorbehalten. Uhr, Umfang, Fläche, Bruchteil und Ausgleich kommen frühestens ab Klasse 5 vor. Die altersbezogene Auswahl ist eine Empfehlung der Entwicklung. Der Abgleich deckt auch den getrennten Leitfall 8 + 7 ab. Die Vorschau im Schreibblatt übernimmt keine Ziffer als automatisch benotete Antwort.

Der [Datenfluss](datenschutz/lernreise.md) beschreibt die getrennten Bildprofile, Gerätecodeabfrage, den Umfang der Berichte und die Grenzen der Löschung. Im Journal stehen auch Zwischenwahlen. Ein Bericht enthält nur bestätigte Antworten. Das Löschen einer Lernreise entfernt keine übrigen Heftseiten oder bereits gesicherten Dateien. Die profilweite Löschung ist eine eigene Funktion und kann ebenfalls keine extern gespeicherten Kopien zurückholen.

## Lernmaterial und Hörbeispiele

Der [Produktstand 17afdec](https://github.com/mrdevn4ever-sys/learning-game-m/commit/17afdec961f7b71924f6f12035446851e1bd01d8) enthält die Lektionen samt Sprach- und Musikbeispielen, dem Zehnertausch und der durchgehenden Schliessen-Taste. Das [Inventar für Stand 29](../steuerung/werkzeuge/lernreise/stand-29.json) erfasst 524 Paket-, 35 Speicher- und 38 Oberflächentests. 77 Pfade haben sich gegenüber der festen Phase-0-Basis geändert. Das [vorherige Inventar](../steuerung/werkzeuge/lernreise/stand-28.json) umfasst noch 523 Pakettests.

- Alle 524 Swift-Pakettests bestanden unter Swift 6.3.1 auf Linux. Der Identitätsabgleich mit den beiden Ergebnisdateien war vollständig. Die 104 lokalen App-Werkzeugtests bestanden auch aus isolierten Quellen. Die Referenzreihen bestanden mit 232 und 424 Tests, die Lernreise-Werkzeuge mit 16 und die Quellen-Gegenproben mit zehn Tests.
- Die sechs Millionen erzeugten Mathematikvarianten bestanden die Rechenprobe. Der Durchlauf mit synthetischen Bildprofilen prüfte 192 Fachrunden, 192 Wiederholungen, 960 Abgaben und 4’821 Speicherschritte. Die Zuordnung der Lernseiten wird getrennt geprüft, einschliesslich früherer Rechenverfahren und Kartenfassungen.
- Die Zeitprobe bestand alle neun Fälle. Auch der synthetische Sprachdienst und der Vergleich der Strichproben liefen durch. Die WAV-Prüfung umfasst alle 36 Musikbeispiele. Eine Hörprobe am Gerät bleibt erforderlich.
- In der getrennten Phase-0-Prüfung auf 17afdec liefen alle 554 Tests. 551 bestanden. Bei zwei Prüfungen weicht der App-Baum von der alten Bindung ab, bei einer die Liste zulässiger Änderungen. Keine Anpassung am Vertrag oder an den alten Sollwerten.
- Der [frühere Xcode-26.6-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51415256970) auf 3f7c3a8 brach beim Typisieren der Feldauswahl ab. Der Schalter ist nun eine eigene Funktion. Im [ersten Lauf mit Lernseiten](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51426625940) auf 535aefe gelangen der Simulatorbau, die gezielten Einstiege über Bibliothek und Karte, der Rechenblatttest sowie der unsignierte Simulator-Release-Build. Alle 520 damaligen Pakettests bestanden unter Xcode. Der nachgelagerte Identitätsabgleich scheiterte an vier neuen Testnamen mit Umlauten. Stand 28 ersetzt nur in diesen vier Namen die Umlaute durch ASCII-Folgen. Alle zugehörigen Prüfbedingungen bleiben erhalten.
- Die Diagnosen für [4abe02e](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51427784306) und [17afdec](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51428512198) verwenden getrennte Testlisten. Der frühe Lernseitentest prüft weder die später hinzugefügte Musik noch das geänderte Punktefeld. Nur ein vollständig erfolgreicher Lauf einschliesslich der Warnungsprüfung gilt für den jeweils angegebenen Stand. Für 17afdec liegt noch kein vollständiges iPad-Ergebnis vor.

## Zeitlimit und Vorlesen

Auf [514901c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/514901c5238304f69e2460c954431994aecbe498) wird ein laufender Zeitabschnitt auch nach einer Rückstellung der Geräteuhr dem bisherigen Buchungstag zugeordnet. Zuvor blieben bei fünf Minuten Zeitlimit nach fünf aktiven Sekunden, Rückstellung um einen Tag und einer weiteren aktiven Sekunde nur 290 statt 294 Sekunden. Mit der Korrektur bleiben 294 Sekunden. Der Fehler liess sich vor der Korrektur mit denselben Eingaben auslösen. Eine alte Pause darf keinen Abschnitt des nächsten Tags entlasten. Beide Fälle haben eigene Swift-Tests. Die [zusätzliche Zeitprobe](../steuerung/werkzeuge/lernreise/reisezeit/README.md) prüft unter anderem 23- und 25-Stunden-Tage in Zürich sowie einen erzwungenen Prozessabbruch.

Auf [3f7c3a8](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3f7c3a892f2c9d4072d3edacf01415617c6cec0c) benutzen Lernreise und Laute und Lesen dieselbe Vorlesesteuerung mit einer Instanz je Ansicht. Ein zweiter Tastendruck für denselben Text und dieselbe Stimme lässt die laufende Erzeugung der Tonspur bestehen. Nach dem Wiedergabestart kann die Aufnahme wieder von vorn beginnen. Ein Wechsel des Textes oder der Stimme und das Verlassen der Seite brechen den bisherigen Auftrag ab. Die [synthetische Tonprobe](../steuerung/werkzeuge/lernreise/stimmprobe.py) hält den ersten Puffer bis nach dem Doppeltipp zurück. Sie prüft den Erhalt des Auftrags, die Anzahl der Wiedergabestarts und den Abbruch. Diese Probe ersetzt keine Prüfung von AVFoundation.

Der Quellvergleich für [Stand 25](../steuerung/werkzeuge/lernreise/stand-25.json) und [Stand 26](../steuerung/werkzeuge/lernreise/stand-26.json) umfasst je 514 Swift-Pakettests, 35 Speicher- und 35 Bedienungsfälle. Der Produktbaum für 3f7c3a8 ist `38fea4e171027ebbe3e652a26cd2adafcf4772e6`. Unter Linux bestanden alle 514 Pakettests mit Identitätsabgleich, die 104 statischen Tests, beide Referenzreihen mit 232 und 424 Fällen sowie 16 Prüfungen zur Zuordnung von Aufgaben und Quellen. Der [Durchlauf durch alle Klassen](../steuerung/werkzeuge/lernreise/durchlauf/README.md) umfasste 192 Fachrunden, 192 Wiederholungen, 960 Antworten und 4’821 gespeicherte Schritte mit erneuter Prüfung nach dem Laden. Die [Übersicht der Heftseiten](datenschutz/heftseiten.md) grenzt die Löschung einzelner Journale von einer vollständigen Profillöschung ab.

Die [Mac-Diagnose für 3f7c3a8](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51409013734) bindet die Produktquellen und alle 584 Testdefinitionen vor der Ausführung. Nur vollständige ausgewertete Läufe zählen. Der ursprüngliche Vertrag ist unverändert. Auf beiden neuen Ständen bleiben 551 von 554 Phase-0-Tests erfolgreich. Das separate historische Integrationsveto stoppt beim abweichenden Baum für `produkt/werkzeuge/steuerung`.

## Rechenblatt im Vollbild

Der [erste Simulatorlauf mit der überarbeiteten Auswahl](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51375308974/job/158742429351) auf 7e384fd bestand alle 35 Speichertests und 34 von 35 Bedienungstests. Nach dem Öffnen des Rechenblatts fand der Test `testNotebookSelectsOnlyAfterConfirmationAndNeverGradesOnItsOwn` die Taste `zeichen-taste-1` innerhalb von zwölf Sekunden nicht. Das Ergebnis enthielt ausserdem eine Laufzeitwarnung. Die Zusammenfassung erlaubt keine Zuordnung dieser Meldung zu einem bestimmten Test. Der Lesetipp selbst bestand seine funktionalen Assertions.

Auf [88e6ac6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/88e6ac664779196351e655e05d2a449c7d58800f) öffnet das Blatt von der Hauptansicht aus im Vollbild. Die Eingabetasten werden sofort in festen Zeilen erzeugt und stehen vor der Zeichenfläche. Damit hängt ihre Erzeugung nicht mehr vom sichtbaren Scrollausschnitt ab. Gegenüber 7e384fd änderten sich unter `produkt/` ausschliesslich `LernreiseView.swift` und `SchreibblattView.swift`. Das [Inventar](../steuerung/werkzeuge/lernreise/stand-24.json) umfasst dieselben 582 Definitionen mit identischen Prüfsummen. Der Git-Baum unter `produkt/` ist `6d932ed570f5943c1b04b930da1ddce3492a8ab6`.

Alle 512 Swift-Tests bestanden mit Identitätsabgleich lokal und [unter Xcode 26.3](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51390034067/job/158781919735). Auch der unsignierte Release-Build für den Simulator, die 104 statischen Tests, 656 Referenzfälle und 16 Prüfungen zu Inventar und Lehrplan bestanden. Der unveränderte Phase-0-Lauf führte wieder 554 Fälle aus und meldete dieselben drei Fehler. Beim [erneuten Gerätelauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51390034067) sind die Einzelprobe des Rechenblatts und die vollständige Ausführung aller 70 Fälle getrennte Schritte. Ein Abbruch in der Warteschlange hat keine Aussagekraft für die Bedienung.

## Prüfung des überarbeiteten Stands

[Produktstand 7e384fd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/7e384fdaf22fe0c39695bd23450c5bbd6b675f80) mit dem Produktbaum `5abd34eae47dbcaca3ef3e1d659ba94bfbdaecf3` und [582 Testdefinitionen](../steuerung/werkzeuge/lernreise/stand-23.json). Unter Swift 6.3.1 auf Linux bestanden alle 512 Pakettests in 24 Gruppen. Der Vergleich der Ergebnisdateien mit sämtlichen erwarteten Testnamen ergab keine Abweichung. Die 70 iPad-Fälle haben eine eigene Prüfung. Das [Quellenwerkzeug](../steuerung/werkzeuge/lernreise/quellen/README.md) hat die 104 statischen Tests direkt aus diesem Git-Stand wiederholt. Die beiden Referenzreihen bestanden mit 232 und 424 Fällen. Die Syntaxprüfung erfasste 83 Swift-Dateien. Die zusätzliche Änderungsübersicht umfasst 59 geänderte Produktpfade gegenüber dem alten Vertrag.

Eine offene Zweitlösung hat die 108 zusätzlichen Aufgaben ohne Antwortschlüssel bearbeitet. Alle gewählten Antworten stimmten überein. Für 13 Aufgaben führten die Hinweise zu klareren Anweisungen oder präziseren Antwortoptionen. Zum Beispiel nennt die Roboterkarte jetzt die Vierteldrehung nach links. Die App verwendet für neue Zusatzrunden die [überarbeiteten Fassungen](lehrplan/vertiefung-v2.json). Eine weitere Lösung in einem getrennten Kontext mit neu gemischten Fragen und Optionen stimmte in 108 von 108 Fällen überein. Beide Vergleiche sind Entwicklungstests. Die fachliche Abnahme und das praktische Können bleiben offen.

Die [Strichprobe](../steuerung/werkzeuge/lernreise/striche/README.md) vergleicht zwei Stände mit denselben synthetischen Eingaben. Jede unklare Lesart bleibt im Nenner. Es gab 430 passende Vorschläge für 480 Ziffern, 657 für 720 Einzelzeichen und 175 für 288 vollständige Zeichenfolgen. Die übrigen Eingaben blieben offen. Bei 586 Gegenproben erschien kein Vorschlag. Die Gruppen nutzen mehrfach dieselben Grundformen. Die Probe wurde für die Entwicklung verwendet und belegt weder die verdeckten Zielwerte noch die Genauigkeit bei Kindern. Es gibt weiterhin kein freigegebenes Core-ML-Modell.

Die Phase-0-Reihe auf 7e384fd führte alle 554 Fälle aus. 551 bestanden. Die Fehler in `test_real_snapshot_and_all_qualified_definitions` und `test_actual_candidate_and_current_snapshot` betreffen den historischen Baum von `produkt/App`. Die Prüfung `test_positive_current_s_to_c_retains_every_boundary` meldet eine unvollständige oder unzulässige Änderungsliste. Der separate Lauf `swift-static` stoppt bei der nicht übereinstimmenden Dateiliste. Das historische Register kennt 102 der 104 statischen Tests. Die aktuelle Gegenüberstellung kann die unabhängig bereitgestellte Quellenbindung nicht ersetzen.

Eine weitere Prüfung der Integrationssperre mit dem unveränderten `review_gate.py` auf 7e384fd stoppte vor dem Lesen der drei historischen Urteile, weil schon der Baum `produkt/werkzeuge/steuerung` der älteren Bindung widerspricht. Dieser separate Abbruch mit Exitcode 2 ist kein zusätzlicher Fall in der Reihe von 554 Tests.

Der [Versionsvergleich](../steuerung/werkzeuge/lernreise/uebergang.py) hat den älteren Spielstand mit 360 Antworten auf Stand 22 eingelesen, zwei weitere Antworten bestätigt und das Testjournal wieder entfernt. Zusätzlich erzeugte die echte Fassung 452fbf0 ein Testjournal mit 72 Pausen für alle Zusatzrunden in beiden Kantonen. 7e384fd las den identischen Bericht und sämtliche 216 Karten einschliesslich Auswahlpositionen, Hilfen und Erklärungen. Alle 102’839 Vergleichsbytes stimmten überein. Erst nach Abschluss der alten Informatikrunde erhielt die neue Runde die überarbeitete Roboterfrage. Die anderen beiden Testprofile blieben leer.

Der [GitHub-Lauf für Stand 23](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51375308974) ist vom [vorherigen Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51373484588) getrennt zu bewerten. Keiner der beiden ist ein TestFlight-Upload.

## Entwicklung und Tests auf Stand 22

Im [Produktstand 452fbf0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/452fbf011a1b796d87c475906e33c84801e27fc9) schreibt die Systemstimme die angeforderte Sprache in kurze Audiopuffer. Erst nach Abschluss der Synthese wird die Tonspur abgespielt. Eine Wiederholung verwendet den vorhandenen Player. Abbruch, Wechsel der Stimme, fehlerhafte Daten und die korrekte Übergabe der Audiodaten wurden lokal mit einer Attrappe geprüft. Ein hörbares Ergebnis und die Aussprache lassen sich daraus nicht ableiten.

Das [Inventar](../steuerung/werkzeuge/lernreise/stand-22.json) umfasst 504 Paket-, 35 Speicher- und 35 Bedienungstests. Der Baum unter `produkt/` hat die Git-ID `5980c7c423c0d4a0ad96387646b36ada39588c16`. Die [separate Quellenprüfung](../steuerung/werkzeuge/lernreise/quellen/README.md) weist alle 102 ursprünglich registrierten statischen Prüfungen und die beiden ergänzenden Icon-Tests einzeln nach. Sie verändert keine Vorgabe der Pflichtprüfung.

| Lokaler Test | Beobachtung |
|---|---|
| Swift 6.3.1 unter Linux | 504 Tests in 22 Gruppen bestanden. Alle 108 Zusatzkarten in beiden Kantonen durchgespielt, Pausen sowie Wiederholung geprüft. |
| Projekt und Referenz | Xcode-Projekt und Schema reproduzierbar. 81 Swift-Dateien syntaktisch geprüft. Alle 104 statischen Tests sowie 232 und 424 Referenzfälle bestanden. |
| Zuordnung | Die IDs aller 108 Aufgaben, die 25 Alternativen, die 12 Quellenangaben und die Zuordnung zu beiden Kantonen wurden abgeglichen. |
| [Lesezeichen](../steuerung/werkzeuge/lernreise/lesezeichen/README.md) | 15 Fälle mit zwei früheren Speicherformaten, drei Profilen, schadhaften Dateien und beiden Schweizer Zeitumstellungen bestanden. |

## Frühere Sprachausgabe auf Stand 21

Der [Produktstand f8da2cd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f8da2cd39f6c0fc78df2c2d6906dd36013bf1463) passt die Sprachausgabe der Lesekarte und der Lernreise an. Der Sprachdienst benutzt eine separate, durch das System verwaltete Audiositzung. Er behält die installierte Stimme für Wiederholungen und beendet nur aktive Sprachausgaben. Die App führt die Aufträge ausserhalb der Oberfläche aus. Es gibt keine neuen Audioaufnahmen.

Das [Inventar für Stand 21](../steuerung/werkzeuge/lernreise/stand-21.json) hat gegenüber Stand 20 dieselben 547 Testdefinitionen. Alle 104 statischen Prüfungen, die zwölf offenen Inventar- und Quellenproben und die [479 Pakettests unter Xcode](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51356497446/job/158665340688) bestanden. Die gebundene Phase-0-Reihe meldete erneut 551 bestandene Fälle und dieselben drei Fehler aus 554 ausgeführten Fällen. Die Einzelprobe des Sprachdienstes prüft Wiederholung, Abbruch, Ende, Stimmenwechsel und fehlende Stimme mit einer Attrappe. Sie prüft keine Audioqualität. Im [neuen iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51356497446/job/158665341311) wurden alle 68 erwarteten Testfälle namentlich zugeordnet. Alle 35 Speicher- und 33 Bedienungstests bestanden. Es gab keine übersprungenen oder erwarteten Fehler. Der unsignierte Release-Build für den Simulator und der abschliessende Abgleich der Quellen bestanden ebenfalls. Der geprüfte Git-Baum unter `produkt/` ist `fe27db4fd4c841464e5679f0933014dd80255aa4`.

**Der iPad-Job bleibt rot.** Nach erfolgreichem Identitätsabgleich meldete die Prüfung eine Prioritätswarnung bei `ReiseheftUITests/testReadingHintCanBeRepeatedOrReadWithoutAVoice()`. Der Test hat «Tipp hören» tatsächlich zweimal betätigt. Beim Fingerstrich und bei den drei neuen Lernreiseprüfungen wurde keine Laufzeitwarnung gemeldet. Die geänderte Audioverwaltung beseitigte die Warnung beim Lesetipp nicht. Die öffentlichen Protokolle benennen den Fall und die Warnungskategorie, enthalten aber keinen Aufrufstapel für die wartenden Threads. Die konkrete Ursache ist offen.

Für die Diagnose denselben Lesetipp bei installierter deutscher Stimme wiederholt starten, das Warteverhalten einschliesslich Abbruch im Thread Performance Checker aufzeichnen und die beteiligten Aufrufstapel auf dem Simulator und einem iPad vergleichen. Den Warnungsprüfer aktiv lassen. Zwei weitere Compilerwarnungen betreffen nachträglich veränderte Testvariablen in `RepairSessionTests` und `Phase0StoreTests`. Sie gehören zu den bestehenden gebundenen Testdefinitionen. Die Warnung beim Lesetipp ist eine separate Laufzeitmeldung.

## Entwicklungstests vor der Anpassung der Sprachsitzung

Geprüfter Produktstand [2862756](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2862756d6580184964632a054957bf9464eb459f), Git-Baum unter `produkt/` gleich `c74a5d5e793df12ea3348cd0eddac25310375b39`. Die [Inventarliste](../steuerung/werkzeuge/lernreise/stand-20.json) enthält 547 Swift-Testidentitäten, darunter 35 Speicher- und 33 Oberflächentests. Die 521 Definitionen des unmittelbaren Vorgängers 1ce15ff blieben erhalten. Gegenüber dem historischen Stand b8580c2 sind drei Definitionen bereits im Vorgänger unterschiedlich. Die Inventarliste erteilt keine Freigabe.

| Prüfung | Ergebnis und Reichweite |
|---|---|
| Swift-Pakete unter Linux, Swift 6.3.1 | 479 von 479 bestanden. Testnamen und Menge mit den XML-Berichten abgeglichen. |
| [Swift-Pakete auf dem Mac](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51344098178/job/158622620659), Xcode 26.3, Swift 6.2.4 | 479 von 479 bestanden, einschliesslich Identitätsabgleich. |
| [iPad-Simulator und Release-Konfiguration](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51344098178/job/158622620296) | 68 von 68 bestanden und namentlich geprüft. 35 Speicherfälle, 33 Bedienfälle, keine Auslassungen. Unsignierter Simulator-Release-Build und abschliessender Quellabgleich bestanden. Der Bericht sperrt wegen einer Laufzeitwarnung bei der Wiederholung des gesprochenen Tipps im Test `testReadingHintCanBeRepeatedOrReadWithoutAVoice`. Die genaue Warnungskategorie wurde in dieser Probe nicht protokolliert. |
| Quellprüfung | Xcode-Projekt und Schema reproduzierbar. 70 Swift-Dateien syntaktisch geprüft. Alle 104 lokalen statischen Tests bestanden. |
| Referenzprüfungen mit Python 3.14.11 | 232 und 424 Fälle bestanden. Die 52 historischen Selbsttests liefen separat auf ihrem ursprünglichen Stand 48db40f. |
| Linux-Vergleich der Referenzausgaben mit Swift | 239 Vektoren, 110 Fälle und 16 vorgemerkte Enthaltungen ohne unerwartete Abweichung. Der dokumentierte D08-Sonderfall bleibt erhalten. Diese Entwicklungsprobe umfasst keinen Apple-Nachweis. |
| Kartentest | 168 Einträge mit dem aus Swift exportierten Bestand abgeglichen, zehn absichtlich fehlerhafte Varianten erkannt. Die fachliche Zweitsichtung war für sechs Karten nicht blind. |
| Mathematik | Je eine Million Startwerte für jede der sechs Klassen unabhängig aus den sichtbaren Zahlen nachgerechnet. Auch Lösung, Wertebereiche und Einheiten wurden geprüft. Ein Startwert ist keine eigenständige redaktionelle Aufgabe. Der Lauf erfolgte auf ecfb7df. Generator, Kartenformat und Gegenrechnung sind in 2862756 bytegleich. |
| Spielstände | Eine ältere Fassung b752cc5 schrieb 1’579 Schritte aus 120 ganzen Runden sowie einer pausierten und einer offenen Runde. Die neuere Fassung las alle 360 Antworten. Die 207’422 Vergleichsbytes mit Bericht, Karten, Reihenfolge und Lösungen stimmten überein. Danach zwei weitere Antworten bestätigt, erneut geladen und das Testjournal gelöscht. Der Linux-Test verwendet eine Ersatzprüfsumme und prüft keinen iOS-Dateischutz. |
| Gebundene Phase-0-Prüfung | 551 von 554 bestanden, drei Fehler, keine Auslassungen. Der zusätzliche formale Abgleich der statischen Tests lehnt die veränderte Dateiliste ab. |

Der frühere [Klassenlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51342154106) prüft nur [ecfb7df](../steuerung/werkzeuge/lernreise/stand-19.json) mit 476 bestandenen Pakettests. Dieser Lauf überschritt das Zeitlimit im Simulator nach 35 bestandenen Speicher- und 30 bestandenen Bedienfällen. Die Auswertung erhielt keinen vollständigen Bericht. Der anschliessende Release-Build wurde beim Erreichen der Jobgrenze abgebrochen. Ein älterer [Versuch unter Xcode 27](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51340981506) erhielt keinen Mac und endete ohne ausgeführten Schritt.

## Prüfungen wiederholen

Die Beispiele starten im Repository-Stamm mit vollständiger Git-Historie, Swift 6 und einer externen Python-3.14-Umgebung mit den [Prüfabhängigkeiten](../produkt/werkzeuge/ci/phase0-requirements.txt). Die [Bauanleitung](../produkt/App/README.md) enthält die Simulatorbefehle. Verwende einen neuen temporären Ordner für die Ausgaben.

```bash
export CHNOBEL_RUNTIME="$(mktemp -d)"
export PYTHONDONTWRITEBYTECODE=1
swift test --package-path produkt/Packages \
  --scratch-path "$CHNOBEL_RUNTIME/build" --cache-path "$CHNOBEL_RUNTIME/cache" \
  --parallel --num-workers 1 --xunit-output "$CHNOBEL_RUNTIME/swift.xml"
python produkt/App/Tools/generate_project.py --check
python produkt/App/Tools/verify_static.py --swift-parser
python -m unittest discover -s produkt/App/Tools
python -m unittest discover -s produkt/werkzeuge/referenz/tests
python -m unittest discover -s produkt/werkzeuge/referenz_phase0/tests
python produkt/werkzeuge/lernreise/inventar.py --check
python produkt/werkzeuge/lernreise/inventar.py --self-test
bash produkt/werkzeuge/reisemath/million.sh
python -m unittest discover -s steuerung/werkzeuge/lernreise
python steuerung/werkzeuge/lernreise/stimmprobe.py
python -I -B steuerung/werkzeuge/lernreise/durchlauf/pruefen.py
python -I -B steuerung/werkzeuge/lernreise/reisezeit/pruefen.py
python steuerung/werkzeuge/lernreise/uebergang.py
python -I -B steuerung/werkzeuge/lernreise/lesezeichen/pruefen.py
python -I -B steuerung/werkzeuge/lernreise/quellen/test_pruefen.py
python -I -B steuerung/werkzeuge/lernreise/quellen/pruefen.py 17afdec961f7b71924f6f12035446851e1bd01d8
python -I -B steuerung/werkzeuge/lernreise/striche/replay.py --vergleich 17afdec961f7b71924f6f12035446851e1bd01d8
python steuerung/werkzeuge/lernreise/vergleich.py \
  17afdec961f7b71924f6f12035446851e1bd01d8 \
  --prüfen steuerung/werkzeuge/lernreise/stand-29.json
```

Die getrennte Prüfreihe für Phase 0 verlangt einen sauberen Checkout des geprüften Commits und ein frisches externes Ausgabeverzeichnis. Die formalen Sperren sind erwartbar und bleiben Fehler. Die historische Testreihe benötigt ihren eigenen Quellstand. Die Wiederherstellung läuft ausschliesslich in der dafür vorgesehenen Windows-Umgebung.

```bash
export EXPECTED_SOURCE_SHA=17afdec961f7b71924f6f12035446851e1bd01d8
python -B produkt/werkzeuge/ci/phase0_preflight.py --suite phase0-ci \
  --output "$CHNOBEL_RUNTIME/phase0-ci.json"
```

## Vor der Freigabe

- Zwei Prüfungen beanstanden den gegenüber dem alten Vertrag geänderten Baum `produkt/App`. Eine dritte beanstandet den nicht vollständig durch den alten Vertrag gedeckten Änderungsumfang. Die statische Registry erwartet 102 Tests und kennt die beiden zusätzlichen Icon-Tests nicht. Es braucht eine neue, unabhängig bestätigte Zuordnung der Quellen und eine vollständige Prüfung desselben Kandidaten gemäss [ADR 0011](adr/0011-externe-revisionsbindung.md). Der alte Vertrag bleibt erhalten.
- Es fehlen unter anderem vollständige Lehrplanabdeckung, praktische und alternative Lernwege mit Gegenproben, Handschriftabnahme, Nachweise für die Barrierefreiheit, native Prüfung der Zeitlimiten, profilweite Löschung sowie der Datenschutz- und Rechteabschluss. Der [Gerätetestplan](lehrplan/geraetecheck.md) hält noch ausstehende Prüfungen fest.
- Ein Simulatorlauf ersetzt weder den geschützten unabhängigen Prüfbereich noch den Betrieb auf einem echten iPad. Die gesicherte Apple-Signierung und der interne TestFlight-Weg sind offen. Keine Einladungen, Verteilung oder Veröffentlichung.
