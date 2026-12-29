# Getrennte iPad-Diagnose für Chnobel

[Stand c9740dd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9740dd423fecfce6c6b934bea26d0565969d21f) · [Prüfplan](../../../../docs/lehrplan/ipadfolgen-c9740dd.json) · [Öffentliche Prüfdaten](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52618086462/job/162825255628)

Das gebundene Inventar enthält 2’081 Pakettests, 54 native Tests und 244 Bedienungstests. Die Pakettests laufen getrennt. Alle 298 Apple-Fälle müssen am selben Stand vollständig ausgeführt werden. Der Vergleich mit nachgebildeten Xcode-Antworten ist eine Probe der Auswertung.

Die bisherigen Gruppen eins bis neun enthalten weiterhin je 24 Bedienungstests. Die 249 historischen Zuordnungen werden unverändert verglichen. Vier Aufgaben betreffen «Hand», «Insel», «Spiel» und «Stern». Damit die Grenze von 24 gewahrt bleibt, erhalten die beiden letzten Gruppen je 14 Bedienungstests und vier native Tests. Gruppe zehn enthält die ersten 14 Einträge von NACHRICHTEN und die Tonproben. Gruppe elf enthält die übrigen zehn, die vier Schreibweisen und die Eröffnungstests. Der Vergleich weist eine Verschiebung auch dann ab, wenn die Gesamtzahl stimmt.

In Gruppe fünf prüft die Mathematikaufgabe zusätzlich die wiederholte Eingabe, die Bearbeitung und das Schliessen des Hinweises bei der Auswahl. Die Prüfsumme dieser Gruppe hat sich geändert. Die übrigen zehn Gruppen behalten ihre bisherigen Summen.

Bei der Abfrage um 21:32 Uhr UTC waren 15 frühere iPad-Aufträge offen. 3 Mac-Jobs liefen, 15 warteten und 7 Aufträge hatten noch keine Jobs. Für c9740dd ist die gezielte [Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52619122815) mit zusätzlicher Zuordnung der fehlgeschlagenen Schritte eingereiht. Die elf Gruppen sind als Vorlage geprüft. Damit sich die offenen Aufträge nicht weiter häufen, wurde kein weiterer vollständiger iPad-Lauf gestartet.

## Offene Aufträge

[Die Auskunft](../warteliste.py) liest mit der GitHub-CLI die noch offenen iPad-Diagnosen und ihre Jobs. Der Aufruf aus dem Projektordner lautet `python3 -IB steuerung/werkzeuge/lernreise/warteliste.py`. Leere Joblisten, bereits laufende Jobs innerhalb wartender Aufträge und wechselnde Stände werden getrennt behandelt. Der Aufruf startet und beendet keine Aufträge. Vor einem Zusatzlauf den jüngsten Produktstand und die offenen Aufträge vergleichen. Änderungen für eine gemeinsame Diagnose bündeln. Die Auskunft ist keine Freigabe und keine Sperre gegen gleichzeitige Starts.

[Vorlage der Fachgruppen](vorlagen/ipad-c9740dd.yml) · [Vorlage der Betriebsprobe](vorlagen/mess-c9740dd.yml). Diese Dateien sind inaktiv und an c9740dd und die Werkzeugstände 031a69b für die Gruppen und 3cb5d80 für den Betrieb gebunden. Die Ausführung gehört gemäss ADR 0012 nur auf den jeweiligen separaten Diagnosezweig. Das Prüfinventar muss zum tatsächlich gewählten Stand passen.

## Warum elf Gruppen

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
git -C "$werkzeug" worktree add --detach "$ordner/app" 1745ed62fa5bda15cb2a15aaa77a34c627f2604c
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
- Die Zusammenführung prüft die elf direkt abhängigen Jobs, den Versuch, alle Gruppen und jede Kennung. Nach einer Teilwiederholung mit anderer Versuchsnummer bleiben gemischte Ergebnisse gesperrt.
- Selbst eine erfolgreiche Zusatzdiagnose liefert weder das unabhängige Urteil noch eine Freigabe für TestFlight.

## Zwei ältere, nach der Planung eingetroffene Läufe

[Nachprüfung](nachpruefen.py) und [22 Kontrollen](test_nachpruefen.py) vergleichen die 249 Zuordnungen mit der [belegten Verteilung auf 9c62e00](../../../../docs/lehrplan/ipad-zeitwerte-120.json). Die zwei abgebrochenen Läufe bringen drei früher nicht erfasste Fehlermethoden und zwei weitere Fälle ohne Abschluss. Die ältere Auswertung bleibt unverändert. Insgesamt sind 37 Methoden mit Fehler und fünf mit Unterbrechung nachzuprüfen. Die Einträge dürfen sich überschneiden. Keine der Zeitangaben ist ein Ergebnis für die neue App.

Die [zusätzliche Kontrolle](unterbrueche.py) ordnet 66 gestartete Fälle aus [b707f60](../../../../docs/lehrplan/ipad-einzelproben-b707f60.json) zu. Aus allen bisherigen Quellen sind 39 Methoden mit Fehlern und 15 mit fehlendem Abschluss erfasst. Diese Mengen können sich überschneiden. Die ursprüngliche Aufteilung bleibt unverändert. Vier Gegenproben verändern jeweils eine Kennung, eine Dauer oder einen Status.

## Zwei frühere Durchläufe mit denselben Testnamen

[Auswertung](spaetlauf.py) liest die öffentlichen Protokollauszüge für [4161ac0](../../../../docs/lehrplan/ipad-einzelproben-4161ac0.json) und [f2d4718](../../../../docs/lehrplan/ipad-durchlauf-f2d4718.json). Sie ordnet begonnene Fälle ihren heutigen Gruppen über die vollständigen Testkennungen zu. Bei den 46 nativen Methoden wird die Menge der aufgezeichneten Namen abgeglichen. Für die vier weiteren Tonprüfungen gibt es in diesem früheren Lauf keinen Treffer. Die Zeitgrenzen und die Aufteilung des [gebundenen Plans](plan.py) bleiben unverändert.

Die [frühere Ausführung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588678943/job/162724157510) prüfte 56 und 42 begonnene Bedienfälle. Elf Kennungen kamen in beiden Protokollen vor. Bei drei Kennungen stehen in beiden Protokollen Fehler. Die [Liste der zu prüfenden Fälle](../../../../docs/lehrplan/ipad-rueckwege-3a5cb7c.json) trennt fehlgeschlagene von unterbrochenen Fällen und enthält keine Freigabe.
