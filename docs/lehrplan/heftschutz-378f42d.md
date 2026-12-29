# Ein begonnenes Heft weiterbenutzen

[Quellstand 378f42d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/378f42d42b452b196ede0d025714183cbf7c5cb7) · [Messwerte](ablagewechsel-378f42d.json) · [Frühere Prüfung](ablagewechsel.md) · [Offene Geräteschritte](geraetecheck.md)

In der [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52613280620/job/162808752666) bestanden 2’069 Tests. Die 13 neuen Tests prüfen unter anderem den Schutz fremder Hefte, den Austausch einer Datei während der Bestätigung und die Rückkehr zur angezeigten Auswahl. Im [Versionsvergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52613490124/job/162809460815) konnte das Vorgängerpaket alle 5’124 fortgesetzten Pausen wieder lesen. Frage, Antwort und Bericht des ersten Versuchs blieben erhalten. Es handelt sich um synthetische Dateien unter Linux.

## Was sich im Heft ändert

Das erste Öffnen einer neuen Frage verwendet die dritte Fassung. Bei einer Pause merkt sich das Heft schon bisher, welche Frage zuerst angezeigt wurde. Beim Zurückkehren über «Neue Frage zum Thema» wählt die App jetzt auch den gespeicherten Schritt passend zu dieser Fassung. Wurde eine Auswahl schon angezeigt, bleibt sie mit ihrer bisherigen Reihenfolge erhalten. Das Heft wird weder umgeschrieben noch um ein neues Datenfeld ergänzt.

| Geprüfter Ablauf | Fälle | Ergebnis |
|---|---:|---|
| Erste Fragefassung pausiert, wieder geöffnet und beantwortet | 2’562 | Alter Leser versteht das Heft und zeigt die bisherige Rückmeldung |
| Zweite Fragefassung pausiert, wieder geöffnet und beantwortet | 2’562 | Dasselbe auch bei vertauschter Auswahl |
| Früherer Ablauf mit anschliessender neuer Frage | 10’248 | Aktueller Leser erhält beide Belege. Der alte Leser lehnt die Kopie ohne Überschreiben ab. |
| Zweite Antwort absichtlich falsch, im Arbeitsspeicher | 10’248 | Hilfen und Erklärung stimmen mit den Druckheften überein. |

Die ersten beiden Zeilen sind zusätzliche Wege für dieselben pausierten Ausgangsfälle. Die 5’124 Kopien stammen je zur Hälfte aus Bern und Luzern. Alle drei Bildprofile sind je 1’708-mal vertreten. Die getrennte ältere Folge enthält bei einer Pause weiterhin den Aufruf der dritten Fassung aus dem Stand 1745ed6. So bleibt auch die Übernahme bereits vorhandener Hefte geprüft.

**Grenze der Rückkehr** · Wer eine neue Frage der dritten Fassung beginnt, kann dieses Heft weiterhin nur in einer passenden Version öffnen. Ein altes Programm lässt sich durch die Änderung nicht rückwirkend schützen. Wenn die App ein Heft nach einem Versionswechsel nicht lesen kann, das Heft mit der passenden App-Version öffnen. Das Zurücksetzen würde den Lernstand verwerfen.

## Wenn ein Heft nicht geladen werden kann

| Beobachtung | Verhalten im Reisebuch |
|---|---|
| Andere Profilkennung | Keine Anzeige fremder Berichte und keine Funktion zum Zurücksetzen |
| Unbekannte Fassung oder unbekannter Schritt bei passender Prüfsumme | Hinweis für Erwachsene und erneutes Laden ohne Zurücksetzen |
| Unvollständige Datei oder abweichende Prüfsumme ohne fremde Kennung | Bestätigung für Erwachsene möglich. Die Datei muss beim Löschen noch dem gelesenen Stand entsprechen. |
| Lesefehler des Dateisystems | Erneut laden. Kein Ersatz durch ein leeres Heft. |

Die gesonderte vollständige Profillöschung prüft die erkennbare Profilkennung bereits vor der Vormerkung und erneut vor der Durchführung. Wird die Datei zwischen diesen Prüfungen gegen ein fremdes Heft ausgetauscht, bleibt die Vormerkung offen. Der Wiederanlauftest setzt die eigene Testdatei wieder ein. Eine unbekannte Fassung des eigenen Hefts kann beim bewusst bestätigten Entfernen des gesamten Profils weiterhin gelöscht werden. Die Prüfsumme belegt keine Identität.

## Wie der Vergleich läuft

Der [Ablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/233ba5a80c67833547cf59c8aaa89e90e95c0bc9/.github/workflows/geraeteprobe.yml) baut beide TaskEngine-Pakete getrennt. Die [Fortsetzung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/2bb385a36c39f759a4c4cc2db886f1ee4b674ac9/steuerung/werkzeuge/lernreise/ablagewechsel/Ablagewechsel.swift) verwendet dieselbe Eigenschaft wie die [App](https://github.com/mrdevn4ever-sys/learning-game-m/blob/378f42d42b452b196ede0d025714183cbf7c5cb7/produkt/App/Chnobel/Views/StationenView.swift). Die [Gegenprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/blob/2bb385a36c39f759a4c4cc2db886f1ee4b674ac9/steuerung/werkzeuge/lernreise/ablagewechsel/rueckweg.py) kontrolliert Profil, Fassung, jede Aktion, Eingabe, Bericht und unveränderte Dateibytes beim alten Lesen. Die [Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/blob/378f42d42b452b196ede0d025714183cbf7c5cb7/produkt/Packages/Tests/TaskEngineTests/HeftSchutzTests.swift) laufen getrennt. 48 weitere Prüfungen betreffen Profile, Fenster und Unterbrechungen. Gerätecode, Verschlüsselung auf dem iPad, VoiceOver und eine echte App-Aktualisierung sind damit nicht beurteilt.

Die Dateisummen lassen sich mit den Druckheften aus [2bb385a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2bb385a36c39f759a4c4cc2db886f1ee4b674ac9) und [8c43e0d](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8c43e0d6c4cea5ee87773bf19d2b0d06e5b6013c) nachbilden. Die Variablen bezeichnen die beiden lokalen Projektordner. Die Erklärung der Summen steht bei der [früheren Prüfung](ablagewechsel.md). Die 24’902 gespeicherten Schritte in den pausierten Heften werden beim Fortsetzen um jeweils drei Schritte ergänzt. Insgesamt sind es danach 40’274.

```sh
python3 -B steuerung/werkzeuge/lernreise/ablagewechsel/nachlesen.py \
  "$AKTUELL" "$VORHER" docs/lehrplan/ablagewechsel-378f42d.json
```

[Die 60 Druckhefte und die Antworten](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52613280620/job/162808752606) ergaben dieselben Berichte wie beim vorherigen Stand. Die [Registerprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52613767349/job/162810410853) und die [elf Gruppen](ipadfolgen-378f42d.json) sind Entwicklungsprüfungen. Bei der Abfrage um 21:07 Uhr UTC waren 19 frühere iPad-Aufträge offen. 3 Mac-Jobs liefen, 20 warteten und 6 Aufträge hatten noch keine Jobs. Der [iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614751983) und die [Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52614798113) für 378f42d sind bei GitHub eingereiht. Ein vollständiges Ergebnis liegt noch nicht vor.
