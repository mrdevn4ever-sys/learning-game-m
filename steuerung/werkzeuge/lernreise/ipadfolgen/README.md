# Getrennte iPad-Diagnose für Chnobel

Die Ausführung prüft die [unveränderte Produktquelle 22a404f](https://github.com/mrdevn4ever-sys/learning-game-m/commit/22a404f789e86d4bfb61018ab1a8210b6ba51a6e) mit einem getrennten Stand der Steuerungswerkzeuge. Das Inventar stammt aus dem Swift-Syntaxbaum. Alle 2’030 Paketfälle und 294 iPad-Fälle bilden zusammen die vorab festgelegte Prüfsumme. Der vorliegende Ablauf betrachtet die 54 nativen Fälle und 240 UI-Fälle. Die Paketprüfung bleibt separat.

Die früheren 249 Identitäten und die Fallfrage in Gruppe drei bleiben in ihren bisherigen Gruppen. Die ersten drei Gruppen enthalten je eine neue Prüfung für das Nachlesen, die getrennten Restfelder und den Wechsel zwischen Uhrzeit und Bruchvergleich. In den Gruppen vier, fünf und sechs kommen die Rücknahme von Plättchen, zwei gleiche Gruppen ohne Rest und der Einstieg über den Kartentipp dazu. Die Gruppen sieben bis neun prüfen zusätzlich die Aussageprobe, die eigene Einschätzung im Kompass und den Themenwechsel nach der Vertiefungsrunde. Gruppe eins prüft zusätzlich zwei Entwürfe, Gruppe zwei die drei Vergleichskarten und Gruppe drei die Ansagen beim Wiederholen. Jede der bisherigen neun Gruppen enthält genau 24 Bedienprüfungen. In der zehnten Gruppe liegen 24 weitere Bedienprüfungen, vier Tonproben und vier zusätzliche Speichertests. Dazu gehört die Prüfung von Profilwahl, Lernreise und Jahresauftrag bei grosser Schrift. Alle 290 bisherigen Zuordnungen bleiben gleich. Die vier neuen Methoden in Phase0StoreTests prüfen den ersten Schreibversuch, einen Abbruch zwischen Datenbank und Schlüsselbund, eine unpassende Reservierung sowie den Zustand nach einem fehlgeschlagenen Eintrag. Die Bedienwege zur Farbfrage und zum Reim prüfen zusätzlich den Einstieg über das Hausblatt und die vollständige Heftfrage. Die Deutschprobe zu den Anlauten und die Musikprobe zum Ausklingen enthalten zusätzliche Schritte zum zweiten Versuch und zum Wechsel zwischen Frage und Lektion. Die Grenzen von 14 bis 24 Oberflächen- und 4 bis 13 nativen Fällen gelten für alle zehn Gruppen. Die Zuordnung verlangt alle 294 Methoden genau einmal. Die 64 Werkzeugtests prüfen auch, ob zwei der neuen Methoden unerlaubt die Plätze getauscht haben. Frühere Zeiten und Fehlermeldungen werden ausschliesslich den damals tatsächlich vorhandenen Methoden zugeordnet. Die [aktuelle Aufteilung](../../../../docs/lehrplan/ipadfolgen-22a404f.json) enthält die getrennten Summen und Prüfsummen.

## Warum zehn Gruppen

Zwei frühere Jobs brachen nach je 305 Minuten ab. Die [erste Beobachtung](../../../../docs/lehrplan/ipad-d476ff6-b23fde2.json) enthält 66 abgeschlossene Oberflächenfälle und die [zweite](../../../../docs/lehrplan/ipad-87b835d-b23fde2.json) enthält 57. Zusammen gibt es 69 unterschiedliche gemessene Fälle. Elf davon scheiterten mindestens einmal. Beim zweiten Lauf gab Xcode nach dem Start der nächsten App während 7’876 Sekunden nichts mehr aus. Das sagt nichts über die fachliche Richtigkeit der Textaufgabe.

Die [zusätzliche Auswertung](../../../../docs/lehrplan/ipad-zeitwerte-115.json) enthält elf beendete Jobs in damals noch wartenden Abläufen. Sieben dieser Jobs lieferten 354 abgeschlossene UI-Testmeldungen zu 142 unterschiedlichen Methoden. Darin sind 25 Methoden mit Fehler enthalten, 15 davon kommen zur bisherigen Fehlerliste hinzu. Der Lauf auf 87b835d ist in beiden Auswertungen sichtbar. Die Vereinigung führt jeden Namen nur einmal und enthält 26 unterschiedliche Fehlermeldungen auf Methodenebene. Die vier Paketjobs tragen keine UI-Zeiten bei.

Die [Einzelproben vom 28. Dezember](../../../../docs/lehrplan/ipad-zeitwerte-116.json) auf [58b57ad](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52228455546/job/161510467397) brachten weitere 93 abgeschlossene Testmeldungen zu 86 Methoden. Zwölf Fehlermeldungen betrafen elf verschiedene Methoden. Sechs davon kamen zur bisherigen Liste hinzu. Es gibt damit Zeitmessungen zu 156 Methoden und 32 nachzuprüfende Fälle. Die Kennzahlen «alleFehler» und «alleZeitwerte» bleiben für die beiden bisherigen Gruppen bestehen. «vereinigtFehler» und «vereinigtZeiten» berücksichtigen alle drei Auswertungen. Die sechs neu hinzugekommenen Fehler werden einzeln in sechs verschiedenen Teilen nachgeprüft.

Der Plan bildet pro UI-Fall das Maximum der beobachteten Zeiten. Unbeobachtete und zuvor fehlgeschlagene Fälle erhalten mindestens sechs Minuten als Gewicht, abgebrochene mindestens 15 Minuten. Er verteilt zuerst die beiden abgebrochenen Fälle, die bisher bekannten und dann die zusätzlich festgestellten Fehler. Innerhalb jeder Gruppe haben die zeitaufwendigsten Fälle Vorrang. Jeder Teil enthält höchstens zwei der elf ursprünglichen und höchstens zwei der 15 zusätzlichen Fälle, zusammen höchstens drei aus diesen beiden Gruppen. Mit der neuen Einzelprobe kommen je Teil höchstens vier verschiedene Fehlerfälle vor. Alle bisherigen Grenzen für die Anzahl von Tests pro Gruppe bleiben erhalten. Die zehn ausdrücklich registrierten Methoden der Klasse Phase0UITests bleiben gemeinsam. Die Gewichte sind keine Laufzeitgarantie. Der lokale Beobachter beendet einen Xcode-Prozess nach 30 Minuten ohne Ausgabe als Fehler. Das Zeitlimit für eine Gruppe bleibt bei 305 Minuten. Kein abgebrochener Teil ergibt einen positiven Nachweis.

Die 13 globalen Swift-Tests bleiben gemeinsam im ersten Teil. Er wählt ihr Modul und schliesst alle vier benannten Suites aus, deren Fälle in den übrigen neun Teilen laufen. Jeder Teil enthält mindestens einen Fall aus beiden Gruppen. Der vollständige ungeteilte Integrationslauf bleibt separat erforderlich.

## Bedienung bei einem Fehlschlag

Für die Wahl der Sprache, den Beginn der Kurzaufgabe und drei Abläufe der Wortrunde enthält die Diagnose zusätzliche technische Kennungen. Freie Suchbegriffe und Antworten werden nicht in diese Auswertung übernommen.

Für [14 konkret benannte Methoden](ablauf.py) liest die Diagnose die ausgegebenen Zeitangaben und Aktionen von XCTest mit. Bei einem Fehlschlag oder einem Abbruch wegen Stille gibt sie, falls erkennbar, einen Eintrag mit festgelegten Kennungen und Zählern aus. Ein neuer Tastendruck verwirft die vorherige Zuordnung. Die letzte gesuchte Stelle ist kein Nachweis, dass sie sichtbar oder erreichbar war. Der Zeitabstand reicht vom letzten bekannten Tastendruck bis zur letzten beobachteten Zeitangabe. Andere Geräte, Sprachen und Xcode-Versionen können eine andere Ausgabe liefern.

Die [Gegenproben](test_ablauf.py) prüfen die Fälle einzeln und vergleichen die erlaubten Kennungen mit den Ansichten und Tests. Eine weitere Probe in [test_folgen.py](test_folgen.py) führt einen Unterprozess aus, der einen fehlgeschlagenen Test nachbildet. Der Status 65 und das vollständige interne Protokoll müssen unverändert bleiben. Die Zusammenfassung darf keinen freien Beispieltext ausgeben. Die ursprünglichen Kriterien zur Auswertung der Xcode-Ergebnisse bleiben bestehen.

## Lokale Kontrolle ohne Xcode

Im unveränderten Werkzeugstand kann man das Produkt in ein neues, separates Verzeichnis auschecken. Benötigt werden Python 3.14 und die im Produkt gebundenen Prüfbibliotheken. Die Befehle starten weder einen Build noch einen Upload.

```bash
set -euo pipefail
werkzeug="$(git rev-parse --show-toplevel)"
ordner="$(mktemp -d)"
git -C "$werkzeug" worktree add --detach "$ordner/app" 22a404f789e86d4bfb61018ab1a8210b6ba51a6e
python3.14 -m venv "$ordner/venv"
cd "$ordner/app"
export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$PWD"
"$ordner/venv/bin/python" -m pip install -r produkt/werkzeuge/ci/phase0-requirements.txt
"$ordner/venv/bin/python" "$werkzeug/steuerung/werkzeuge/lernreise/ipadfolgen/plan.py"
"$ordner/venv/bin/python" -m unittest discover -s "$werkzeug/steuerung/werkzeuge/lernreise/ipadfolgen/" -v
cd "$werkzeug"
git worktree remove "$ordner/app"
```

Die Tests prüfen den echten Quellstand, bauen jedoch künstliche Ergebnisbäume. Eine Gegenprobe startet und beendet einen absichtlich stillen Unterprozess. Der vollständige Durchstich durch die Kommandozeile ruft Git tatsächlich auf, ersetzt aber Xcode und das Auslesen seines Ergebnisbündels durch kontrollierte Antworten. Diese Prüfung liefert keine Gerätemessung.

## Auswertung auf dem Mac

- Vor und nach der Ausführung müssen beide Checkouts sauber sein. Das Testprojekt wird für einen verfügbaren iPad-Simulator lokal mit Ad-hoc-Signatur gebaut. Der festgelegte Stand und die Werkzeuge werden jeweils durch die vollständige Commitkennung gebunden.
- Jeder Teil verlangt einen erfolgreichen Prozess, genau das erwartete Zielgerät, einen fehlerfreien Testbaum ohne Laufzeitwarnung und das genaue Teilinventar. Der unveränderte Prüfer im Produkt wertet die Identitäten aus. Auch das lokale XCTest-Protokoll muss zu jeder UI-Identität genau einen Start und ein erfolgreiches Ende enthalten. Die beiden Wiedergabestarts müssen im vorgesehenen Lesetipp liegen.
- Nur die geprüften Testkennungen und die Angaben zur Zuordnung werden intern an die Zusammenführung übergeben. Die Reihenfolge der Jobs spielt keine Rolle. Kein Ergebnisbündel, Bildschirmbild, Archiv oder Rohprotokoll wird als Artefakt hochgeladen.
- Die Zusammenführung prüft die zehn direkt abhängigen Jobs, den Versuch, alle Gruppen und jede Kennung. Nach einer Teilwiederholung mit anderer Versuchsnummer bleiben gemischte Ergebnisse gesperrt.
- Selbst eine erfolgreiche Zusatzdiagnose liefert weder das unabhängige Urteil noch eine Freigabe für TestFlight.

## Zwei ältere, nach der Planung eingetroffene Läufe

[Nachprüfung](nachpruefen.py) und [22 Kontrollen](test_nachpruefen.py) vergleichen die 249 Zuordnungen mit der [belegten Verteilung auf 9c62e00](../../../../docs/lehrplan/ipad-zeitwerte-120.json). Die zwei abgebrochenen Läufe bringen drei früher nicht erfasste Fehlermethoden und zwei weitere Fälle ohne Abschluss. Die ältere Auswertung bleibt unverändert. Insgesamt sind 37 Methoden mit Fehler und fünf mit Unterbrechung nachzuprüfen. Die Einträge dürfen sich überschneiden. Keine der Zeitangaben ist ein Ergebnis für die neue App.

Die [zusätzliche Kontrolle](unterbrueche.py) ordnet 66 gestartete Fälle aus [b707f60](../../../../docs/lehrplan/ipad-einzelproben-b707f60.json) zu. Aus allen bisherigen Quellen sind 39 Methoden mit Fehlern und 15 mit fehlendem Abschluss erfasst. Diese Mengen können sich überschneiden. Die ursprüngliche Aufteilung bleibt unverändert. Vier Gegenproben verändern jeweils eine Kennung, eine Dauer oder einen Status.

## Zwei frühere Durchläufe mit denselben Testnamen

[Auswertung](spaetlauf.py) liest die öffentlichen Protokollauszüge für [4161ac0](../../../../docs/lehrplan/ipad-einzelproben-4161ac0.json) und [f2d4718](../../../../docs/lehrplan/ipad-durchlauf-f2d4718.json). Sie ordnet begonnene Fälle ihren heutigen Gruppen über die vollständigen Testkennungen zu. Bei den 46 nativen Methoden wird die Menge der aufgezeichneten Namen abgeglichen. Für die vier weiteren Tonprüfungen gibt es in diesem früheren Lauf keinen Treffer. Die Zeitgrenzen und die Aufteilung des [gebundenen Plans](plan.py) bleiben unverändert.

Die [Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52574695057/job/162675646012) prüfte 56 und 42 begonnene Bedienfälle. Elf Kennungen kamen in beiden Protokollen vor. Bei drei Kennungen stehen in beiden Protokollen Fehler. Die [Liste der zu prüfenden Fälle](../../../../docs/lehrplan/ipad-rueckwege-22a404f.json) trennt fehlgeschlagene von unterbrochenen Fällen und enthält keine Freigabe.
