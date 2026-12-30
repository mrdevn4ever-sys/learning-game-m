# Was ein Jahresbericht über die Arbeit eines Kindes aussagt

[Produkt 49b8e9a](https://github.com/mrdevn4ever-sys/learning-game-m/commit/49b8e9ad7fdf8870b08dda94dd4e370c667cd296) · [Öffentliche Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52750033577/job/163264426470) · [Auswertung](berichtsaussagen-49b8e9a.json) · [Prüfer](../../steuerung/werkzeuge/lernreise/berichtstexte/verlauf.py)

Ein Kind darf bei «Post in zwei Farben» zuerst «4 Karten» antippen und dann auf «3 Karten» wechseln. Solange es die Antwort ändern kann, bleibt die Kontrollfrage im Bericht offen. Bestätigt es «3 Karten», steht dort «Die Wahl passt.» Wählt es später «Das möchte ich nochmals üben.», bleiben die Antwort und die eigene Einschätzung nebeneinander stehen. Aus der Wahl lässt sich nicht ableiten, ob das Kind die praktische Aufgabe gelöst hat.

## Was wurde beobachtet?

Die vier Prüfungen verwenden dieselben 64 Jahresaufträge für 62 zulässige Zuordnungen je Kanton. Die Tonprüfung ist auf zwölf Sprachzuordnungen beschränkt. Jeder Beleg benennt die Textstelle, die zugehörige Aufgabe, die Prüfbedingung und die Grenzen der Aussage. Mehrere Texte können zum selben Versuch gehören.

| Geprüfter Zusammenhang | Umfang der öffentlichen Prüfung | Zuordnungen von Text und Aufgabe |
| --- | --- | ---: |
| Offene Wahl, Bestätigung, Kontrollfrage und eigene Einschätzung | 992 Verläufe mit je sechs Zuständen | 868 |
| Erste Einschätzung, ursprünglicher Auftrag und späteres Beispiel | 248 Verläufe mit je zwei Neuladungen | 372 |
| Noch geschlossener zweiter Auftrag, Öffnung, Vergleich und Rückblick | 248 Ausgangslagen mit je sechs Zeitpunkten | 496 |
| Mitlesen und Tonmeldungen zweier Versuche im Jahresauszug und Gesamtbericht | 216 Verläufe mit 1’728 Berichtskontrollen | 96 |

Die 1’832 Zuordnungen sind keine 1’832 zusätzlichen Swift-Tests. Bei den beiden Wahlurteilen waren 2’976 Ausgaben erforderlich und 8’928 verboten. In diesen Prüfungen fehlte kein verlangter Satz und kein verbotener Satz erschien. Wo eine Prüfung nur nach einem Satzteil sucht, gilt der Befund ausschliesslich für diesen Teil und diese Bedingung. Das Aufrufen eines Hörbeispiels belegt kein Zuhören.

## Offene Verwendungen

Für 278 Textstellen bleiben jeweils Anzeige, Sprachausgabe und eine mögliche PDF-Darstellung offen. Vier weitere Einträge betreffen den Hilfewortlaut. Ein Zähler für geöffnete Hilfen allein belegt noch nicht, welchen Satz das Heft nach einer Unterbrechung anzeigt. So ergeben sich 838 offene Zuordnungen. Der aktuelle Export verwendet Klartext. Die offene PDF-Kategorie besagt nicht, dass ein PDF-Export vorhanden ist. Das Ergebnis gilt nur für den genannten Stand.

## Wiederholen

Für den Abgleich sind Python ab 3.10 und jsonschema 4 erforderlich. Die [13 gebundenen Dateien](../../steuerung/werkzeuge/lernreise/berichtstexte/stand-49b8e9a.json) liegen im [Quellstand f904de9](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f904de94b2488b6ed1491b5a96943fcb30971677). Die Tests verwenden für historische Daten eine getrennte, temporäre Kopie der festgelegten Git-Objekte. Bei fehlenden Objekten bricht die Prüfung ab. Der direkte Prüfer verlangt unveränderte Eingaben und lehnt einen abweichenden Produktstand ab.

```bash
werk=steuerung/werkzeuge/lernreise/berichtstexte
python3 -IB -m unittest discover -v -s "$werk"
python3 -IB "$werk/verlauf.py" --wurzel "$QUELLSTAND" --zeilen | sha256sum
```

`QUELLSTAND` bezeichnet das ausgecheckte Verzeichnis von f904de9. Die 2’670 Zeilen nach [Belegschema v1](../../produkt/vertraege/v1/belegstatus.schema.json) ergeben `a8708fa6785fac6234361dc4c93febcea5db53a1a2774a6200ff3ca45e83787a`. Für die hinterlegte Auswertung wurden zusätzlich `--job job.json --protokoll roh.log` mit den tatsächlichen Metadaten und dem vollständigen Paketprotokoll geprüft. Ohne die beiden Dateien bleibt das Feld `protokollErneutGeprüft` falsch. Die Rohdaten und die einzelnen Protokollzeilen gehören nicht ins Repository.

Die Zuordnungen beziehen sich auf die im Bericht verwendeten Texte oder Textteile innerhalb der Quelldatei. Sie verändern die [offene Bestandsaufnahme](swifttexte-49b8e9a.json) nicht. Fachliche Beurteilung, Wirksamkeit und die unabhängige Abnahme bleiben offen.
