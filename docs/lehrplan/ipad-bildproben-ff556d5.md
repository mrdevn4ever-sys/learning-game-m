# Fünf frühere Fehler bei Bildhinweisen, Hausaufgaben und Gestalten

[Lernproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52239891565/job/161546726242) · [Auszug und Betriebswerte](ipad-bildhinweis-ff556d5.json) · [Fachproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52239891565/job/161546726584) · [Auszug der Fachproben](ipad-fachproben-ff556d5.json) · [Stand 4090ceb](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4090ceb18c053f0adb9f98740aacad808c3cb2a1)

Die beiden Aufträge beziehen sich auf [ff556d5](https://github.com/mrdevn4ever-sys/learning-game-m/commit/ff556d5a5cd9c0adf62a0ac41ed2255e833a4d8a). Die Lernproben schlossen 38 von 40 Oberflächenfällen erfolgreich ab, die Fachproben 32 von 35. Beide Aufträge scheiterten. Die 75 Kennungen sind verschieden. Die beiden anderen Simulatoraufträge desselben [Gesamtlaufs](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52239891565) wurden abgebrochen. Ihre Fälle gehen nicht in den Nenner ein. Auch die zusätzliche Betriebsprüfung und die Warnungen der Laufzeitdiagnose bleiben gesondert.

| Fall im früheren Stand ff556d5 | Zeile | Teil im heutigen Lauf | Beobachtung |
|---|---:|---:|---|
| testWeiterBildwahlNurImPassendenKantonNachNeustart | 162 | 5 | Beim Neustarttest fehlte der Zugriff auf den Tipp schon vor dem Beenden der App. |
| testBildspracheWechseltZwischenLuzernUndBern | 111 | 2 | Die englische Wortkarte erreichte den Hinweis nicht. |
| testTextaufgabeNachUebernahmeMitRollenUndHilfeFortsetzen | 2035 | 1 | Beim Antippen war die Schaltfläche zum Fortsetzen der Textaufgabe nicht mehr in der Momentaufnahme. |
| testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung | 737 | 8 | Die Abfrage nach dem Text der Skizzenfläche fand keinen Treffer. |
| testKontrastUrteilErstZumGeaendertenBild | 943 | 9 | Nach der Änderung des Rasters war die Wirkung «lebhaft» nicht als gewählt bestätigt. |

Die [Rechenprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52569540719/job/162657718027) ordnet die zwei Fehler der Lernproben der aktuellen Testverteilung zu. Die weiteren drei Kennungen stehen in der [Liste für die Nachprüfung](ipadfolgen-4090ceb.json). Bei der Textaufgabe führt der heutige Stand zum Fortsetzen des Auftrags zurück, bei der Skizze zur Zeichenfläche mit eigener Kennung. Die Farbwahl im Gestalten hat eine eigene sichtbare Bestätigung. Die Auswahl der Bildwirkung muss am Gerät zusätzlich einzeln geprüft werden. Aus den älteren Meldungen lässt sich die Ursache eines fehlenden Treffers nicht sicher bestimmen.

Die Mondkarte bestand in den Fachproben einmal. In [fünf anderen Auszügen](ipad-vergleich-c70145f.md) scheiterte dieselbe Testkennung. Der erfolgreiche Einzelfall ändert keines dieser Ergebnisse.

## Startzeit und die übrigen Betriebswerte

Die [Entwicklungsgrenzen](../../steuerung/werkzeuge/lernreise/betrieb/grenzen-v1.json) bestanden vor dem Lauf. Alle sieben Zahlenreihen wurden erneut ausgewertet. Die [Messung](betriebsmessung.md) beginnt vor dem Aufruf zum Starten der App. Sie umfasst die Wartezeit des Simulators und der Teststeuerung bis zur bedienbaren Schaltfläche. Sie ist keine reine Laufzeit der App.

Die fünf Starts benötigten 15,768 / 9,371 / 7,054 / 8,063 / 8,018 Sekunden. Vier überschritten acht Sekunden. Das Maximum betrug 15’768’383 Mikrosekunden. 224 Speichervorgänge lagen mit einem Maximum von 47’630 und einem 95. Perzentil von 5’028 Mikrosekunden innerhalb der Entwicklungsgrenzen. Auch Laden, Dateigrösse, erster Ton, Tonwiederholung und Musik lagen innerhalb ihrer Grenzen. Die separate Arbeitsspeicherprobe zum Wegwechsel scheiterte. Der Auszug enthält dafür keinen Zahlenwert.

Der [aktuelle Startbildschirm](../../produkt/App/Chnobel/Views/ReiseheftView.swift) stellt die Lernreise im schmalen Fenster und bei grosser Schrift vor das Panorama. Beim ersten Laden erscheint eine Fortschrittsanzeige. Die Schaltfläche zum erneuten Laden erscheint erst nach einem Fehler. Der Debug-Start ermittelt für Testvorbereitung und Laden den Profilordner einmal. Für diese Änderungen fehlen neue Messwerte. Die [Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52570271877) und der [Gerätecheck](geraetecheck.md) bleiben offen.

## Getrennte frühere Sprachprobe

Auf [8d328b1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8d328b12fe7481d004d51976a5cd63e13827eefe) bestanden im [Paketauftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52202418245/job/161427064924) 1’060 Swift-Tests. Der Auftrag scheiterte trotzdem. Die Werkzeugbindung für verify_static.py war verletzt, die Sprachprobe in Stimme.swift brach ohne Optimierung an Zeile 751 ab. Dieser ältere Fehler, die Warnungen der Laufzeitdiagnose im Fachlauf und die drei heutigen geschützten Quellprüfungen sind verschiedene Befunde.
