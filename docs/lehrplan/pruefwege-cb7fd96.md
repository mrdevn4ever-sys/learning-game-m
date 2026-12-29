# Welche Antworten und Rechenwege lassen sich belegen?

[App cb7fd96](https://github.com/mrdevn4ever-sys/learning-game-m/commit/cb7fd963ae46824a182ebfef080c58561e84c9b0) · [Werkzeuge 6a8c298](https://github.com/mrdevn4ever-sys/learning-game-m/commit/6a8c29864875e03ee3f7bf9bae35e852273640e0) · [Prüfablauf](https://github.com/mrdevn4ever-sys/learning-game-m/blob/5fcab0e77e0869c049a9e688811b2eba91a2ed99/.github/workflows/geraeteprobe.yml) · [Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52624366771/attempts/1)

Beide Entwicklungsprüfungen liefen am 29. Dezember 2026 mit synthetischen Daten. Die beiden ausgecheckten Stände hatten denselben Produktbaum. Die ausführbare App, die historischen Prüfer und die geschützten Entscheidungen bleiben unverändert.

## Steht in der Begründung noch die richtige Quelle?

Die [Paketprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52624366771/job/162846614812) las die 120 Karten mit je drei Fragen im Profil Luzern, 3. Klasse, und im Profil Bern, 5. Klasse. Für alle 720 Aufrufe stimmten die Frage, die Antwort, die Ansicht «Warum» und die Herkunft mit der lokalen Vorlage überein. Beim Wechsel zur Begründung blieben Karte und Nachfrage erhalten. Auf den [Abgleich der Zuordnung](nachfragen-cb7fd96.md) in allen zwölf Profilen entfällt eine eigene Messung. Der Wortlaut wurde hier nur in den zwei genannten Profilen verglichen.

[Lesebeleg.swift](../../steuerung/werkzeuge/lernreise/lesen/Lesebeleg.swift) fragt das separat kompilierte Paket ohne Netz ab. Die Kennung der Quellfassung stammt aus der Prüftabelle. Sie belegt keinen erneuten Abruf. [lesestatus.py](../../steuerung/werkzeuge/lernreise/lesen/lesestatus.py) prüft die Ausgabe gegen die erwarteten Texte. Das Programm bindet jeden einzelnen Regeltest an den Produktstand, das ausgeführte Programm, die Eingaben, die Vergleichsregeln und die Ergebniszeile. Sechs Tests des Werkzeugs bestanden. [Messwerte und Prüfsummen](lesestatus-cb7fd96.json) erlauben die Rekonstruktion der 720 Belege.

Aus dem Projektverzeichnis mit Python 3.14 und den Paketen aus [requirements.txt](../../produkt/werkzeuge/referenz/requirements.txt) lassen sich die archivierten Gleichheiten nachprüfen. Für einen neuen Vergleich mit der kompilierten App-Logik ist der oben verlinkte Prüfablauf nötig.

```sh
export PYTHONPATH="$PWD"
lesen=steuerung/werkzeuge/lernreise/lesen
python3 -B "$lesen/lesestatus.py" nachlesen docs/lehrplan/lesestatus-cb7fd96.json
python3 -B "$lesen/lesestatus.py" nachlesen docs/lehrplan/lesestatus-cb7fd96.json --zeilen > /tmp/chnobel-lesestatus-cb7fd96.jsonl
```

Die Messung beantwortet weder die fachliche Frage nach der Richtigkeit der Vorlage noch die nach ihrer Verständlichkeit für ein Kind. Anzeige, Audio und Export sind nicht erfasst. Die 720 Belege sind keine Anzahl zusätzlich abgenommener Stellen im [Textinventar](textinventar.md).

## Kann diese Reihenfolge der Rücknahmen stimmen?

Zwei Züge A und B verwenden dasselbe Plättchen, zuerst A, dann B. Wer A zurücknimmt, muss zuvor B beendet haben. Enthält die Beobachtung Lücken, könnte B dort zurückgenommen worden sein. Dann kann dieselbe Bewegung B aber nicht noch einmal zurückgenommen werden. Der Zahlenwert 15 allein löst den Widerspruch nicht auf.

Die [Messung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52624366771/job/162846614567) reproduzierte alle vier Fälle aus [RT-16](../red-team-register.md) mit der historischen v1-Referenz. Kind und App wurden jeweils mit ausdrücklicher Lücke und mit fehlender Sequenznummer geprüft. In allen vier Fällen meldete v1 einen gültigen Versuch mit korrektem Ergebnis. Der [separate Entwicklungsprüfer](../../steuerung/werkzeuge/lernreise/ruecknahme/ruecknahme.py) verwirft alle vier Folgen mit `undo_dependency`, Rückgabewert 2 und leerer Standardausgabe. Die vier Gegenproben mit B vor A blieben gültig.

Der Zusatzprüfer wendet zuerst die vorhandene Referenz an. Dann prüft er die Reihenfolge über alle Lücken hinweg. Er hält einen später ausdrücklich zurückgenommenen Zug bis zu seiner Rücknahme fest. Bei einer Lücke dürfen nur entbehrliche Züge ohne weitere Abhängigkeit entfallen. Mehrere gemeinsam bewegte Plättchen bleiben ein Zug. Das Verfahren setzt keine unbekannten Zielorte oder handelnden Personen ein.

| Probe | Ergebnis |
|---|---|
| Bestehende v1-Tests | 232 bestanden |
| Zusätzliche Tests der Rücknahmen | 15 bestanden |
| Archivspuren | 46 gleiche Berichte und 12 gleiche Fehlercodes |
| [Zustandsvergleich](../../steuerung/werkzeuge/lernreise/ruecknahme/modell.py) mit zwei Plättchen und bis zu sieben Schritten | 90’281 mögliche und 171’396 unmögliche Folgen, keine Abweichung in 261’677 Folgen |

```sh
export PYTHONPATH="$PWD"
ordner=steuerung/werkzeuge/lernreise/ruecknahme
python3 -B -m unittest discover -s produkt/werkzeuge/referenz/tests
python3 -B "$ordner/rt16_faelle.py" -v
python3 -B "$ordner/vergleich.py"
python3 -B "$ordner/modell.py"
```

[Messwerte der Rücknahmen](ruecknahmen-cb7fd96.json). Der Zustandsvergleich untersucht nur Reihenfolgen. Er rekonstruiert weder Positionen noch Akteure. Die Prüfung betrifft das zusätzliche Kommando. Für RT-16 steht die unabhängige Nachprüfung eines gebundenen Kandidaten aus. Die [frühere Prüfung des Swift-Hefts](rueckweg.md) behandelt einen anderen Fall. Die Grenzen aus der [Abnahme](abnahme.md) bleiben bestehen.
