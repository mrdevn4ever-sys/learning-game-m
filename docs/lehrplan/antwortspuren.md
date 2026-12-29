# Eine Gegenprobe zur eigenen Eingabe

[App und Pakete f0a13e1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f0a13e11d528fad11d28a81840f2bf79734f8515) · [Lauf der Pakettests](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52254306791/job/161592654326) · [Auswertung der 249 Antworten](wortprobe-f0a13e1.json)

## Eigene Antworten und passende Hinweise · 29. Dezember 2026

[Produkt c9740dd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/c9740dd423fecfce6c6b934bea26d0565969d21f) · [Ergebnisse](eingabehilfen-c9740dd.md) · [Messwerte](eingabehilfen-c9740dd.json) · [Apple-Prüfplan](ipadfolgen-c9740dd.json)

Zwölf kurze Wortaufgaben haben zusammen 38 zusätzliche Formen. Bei Wochentagen kann ein vorangestelltes «am» stehen. Bei «am Mittwoch» ist keine Aufforderung zum Ausschreiben nötig. Eine Abkürzung wie «Mi.» kann inhaltlich passen und nach der Bestätigung den Vergleich mit der ausgeschriebenen Form erhalten. Der offene Eintrag «Kiwi» in der Passaufgabe führt auf Wunsch zur Linie auf dem Feld.

## 73 Wortaufgaben neu gelöst

[Produkt 3a5cb7c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/3a5cb7c2f0098e51622f3a7fc97429d29873291a) · [Paketprüfungen](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717392) · [iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52589627008)

Drei getrennte KI-Durchgänge erhielten je 25, 24 und 24 Fragen samt Eingabeformat ohne Lösungsschlüssel. Sie lieferten je eine Lösung und eine Gegenprobe. Die [73 Paare](../../produkt/Packages/Tests/TaskEngineTests/FreifrageTests.swift) sind im Pakettest nachvollziehbar. Alle Erstlösungen passen. Drei der Gegenproben treffen den Inhalt ebenfalls. Bei «vermutlich», «Mittwochs» und «Di.» erscheint nach der bestätigten Abgabe ein kurzer Schreibvergleich. Die übrigen Gegenproben verteilen sich auf 49 bekannte Abweichungen, eine Wortendung mit Rückfrage und 20 offene Eingaben. Diese Auswahl liefert keine Fehlerquote für den Unterricht.

Für die 20 offenen Eingaben gibt es je eine freiwillige [Frage zum Nachlesen](../../produkt/Packages/Sources/TaskEngine/Antwortspur.swift). Bei «Flügelbreite» wird etwa der Unterschied zwischen gleich bleibenden und veränderten Eigenschaften angesprochen. Ein Hinweis gilt als Hilfe. Das Kind hat danach immer noch den ersten Versuch, falls es noch keine Antwort abgegeben hat.

Die elf betroffenen Wortaufgaben erkennen 32 weitere Formulierungen, darunter «Sitzbänke», «Türe» und «das Herz». Jede ist an ihre kurze Aufgabe und deren erste Lösung gebunden. Sie werden wie die 94 bisherigen Zusatzformen an der ersten Position verbucht. Die [Tests](../../produkt/Packages/Tests/TaskEngineTests/AntwortspurTests.swift) vergleichen die gespeicherten Schritte für die neuen Formulierungen mit den bisherigen. Die [sechs Hefte](selbst-antworten.md) zeigen Beispiele.

## Was das Kind beim Üben sieht

**Sechs Kinder, fünf Billette.** Auf die Frage nach den fehlenden Billetten gibt ein Kind 5 ein. Nach dem Bestätigen zeigt Chnobel die Probe mit dieser Zahl. Mit fünf zusätzlichen Billetten wären es 5 + 5 = 10. Das Kind ordnet die Billette den sechs Kindern zu und überprüft, ob es genau aufgeht. Trägt es danach 2 ein, bezieht sich die neue Probe auf 5 + 2 = 7. Der Text zum ersten Versuch bleibt als solcher gekennzeichnet. Die Vergleichslösung erscheint wie bisher erst nach der Korrektur oder beim ausdrücklichen Selbstvergleich.

**Fisch und Feder.** Gesucht ist der Buchstabe zum ersten Laut. Nach der erkannten Gegenantwort «i» hebt die App die Stelle «ersten Laut» hervor und fragt, was vor dem i zu hören ist. «Fisch» als ganzes Wort bleibt ohne Wertung. Nach einer passenden Korrektur verschwindet die Probe. Tipp, anderes Beispiel und die [beiden Rückfragen](rueckfragen.md) haben eigene Bedienelemente.

**Das Komma im Satz über den Bus.** Bei einem fehlenden Komma verweist die Probe auf den Beginn der Begründung. Steht das Komma erst hinter «weil», erhält das Kind einen Hinweis zur Position des Bindeworts. Aus einer einzelnen Eingabe leitet die App keine Ursache und kein Urteil über die Fähigkeit des Kindes ab.

Die gleiche Funktion steht im [Prüfheft](freifragen.md) und in der flüchtigen Übung unter [Hausaufgaben](hausaufgaben.md) bereit. Alle 147 Aufgaben haben einen Bezug zu einem Lernabschnitt. Je nach Kanton erscheinen 142 oder 143. Für die 74 Zahlenaufgaben gibt es [140 Antworttexte](../../produkt/Packages/Sources/TaskEngine/Zahlenspur.swift) mit Rechnungen, Fallunterscheidungen oder einem Zählauftrag. Für die übrigen 73 Aufgaben sind 73 Textstellen und 74 Hinweise hinterlegt.

## Welche Antwortformen zählen

Die [Inhalte](../../produkt/inhalte/lernreise/antwortspuren-v1.json) verknüpfen jeden Hinweis mit Wortlaut, Eingabeformat und Antwortformen der jeweiligen Aufgabe. Die 94 Formen aus der ersten Erweiterung zählen nur bei der betreffenden Wortaufgabe. So gehört «Bücherei» zur Frage nach der Lesung, «Autotür» zur Teileliste des Spielautos. Die genaue Schreibweise bei den vier Aufgaben zu Grossschreibung, Komma, Lampencode und Zeichenfolge bleibt unverändert.

Bei neun weiteren Formen gibt die App einen konkreten Hinweis zur Endung oder zum Satz, ohne den Versuch zu verbrauchen. Beispielsweise passt «grüner» zum Rahmen, aber weder als Grundform noch in «die … Kiste». Die Farbangabe allein lässt offen, ob das Kind auch die geforderte Form kennt. Beim Stempelauftrag präzisiert die Lernansicht vor der Eingabe, dass die ganze farbige Fläche gemeint ist. Lesefenster und Vorlesetext enthalten die gleiche Ergänzung.

Der [Generator](../../produkt/werkzeuge/lernreise/antwortspuren.py) vergleicht die Vorlage mit dem ursprünglichen Katalog, prüft die Fundstellen und sperrt direkte Lösungswörter als ganze Wörter in den Hinweisen. Die [acht Gegenproben](../../produkt/werkzeuge/lernreise/test_antwortspuren.py) verändern unter anderem jeden einzelnen Fragetext, hinterlegte Formen, Reihenfolge und Lösungshinweise. Die [Zuordnung im Swift-Paket](../../produkt/Packages/Sources/TaskEngine/Antwortspur.swift) prüft beim Laden erneut Auftrag und Antwortlisten. Wenn die Zuordnung scheitert, bleiben die ursprünglichen Vergleiche verfügbar.

## Frühere Gegenlesung zu f0a13e1

Drei getrennte Modellaufrufe sahen je 83 gemischte Zeilen. Jede Zeile enthielt Aufgabe, eingegebene Antwort und Eingabeart. Für jede Zeile gibt es genau ein Urteil. Die Vorgabe war, bei Wortaufgaben auf den Sinn und bei genauer Schreibweise auf die Form zu achten. Es wurden 73 ursprünglich passende Antworten, 73 hinterlegte Abweichungen und 103 zusätzlich vorgeschlagene Formen gemischt. Die Eingaben sind eine gezielte Stichprobe. Die endgültige Behandlung der Endungen wurde nach dieser Gegenlesung angepasst.

| Urteil der Gegenlesung | Fälle | Frühere App bestätigt | Zwischenstand bestätigt | In f0a13e1 bestätigt | In f0a13e1 abweichend | In f0a13e1 zur Klärung |
|---|---:|---:|---:|---:|---:|---:|
| Inhaltlich passend | 172 | 73 | 172 | 167 | 0 | 5 |
| Abweichend | 74 | 0 | 1 | 0 | 73 | 1 |
| Unklar | 3 | 0 | 3 | 0 | 0 | 3 |

Der [erste Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52253674906/job/161590618524) zeigte vier Bestätigungen von abweichend oder unklar beurteilten Formen. Beim [erneuten Durchlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52254395271/job/161592939502) trat dies in 0 von 77 Fällen auf. Umgekehrt blieben 5 von 172 semantisch passenden Antworten ohne Bestätigung. Diese fünf Fälle bleiben in der Auswertung enthalten, weil die App eine passendere Form verlangt. Bei einer abweichend beurteilten Form bittet die App ebenfalls um Klärung. In allen drei Paketständen blieben je 249 Zusätze mit der Testadresse und 249 Zusätze mit «vielleicht» ohne Bewertung.

Die Tabelle dient der offenen Fehleranalyse. Es handelt sich um je eine redaktionelle Einschätzung, ohne unabhängige Freigabe, repräsentative Fehlerquote oder Wirksamkeitsnachweis. Für eine erneute Prüfung stehen die Eingaben, Urteile, Gründe, Protokollzeilen und drei Quellstände in der verlinkten Auswertung. Der [Treiber](../../steuerung/werkzeuge/lernreise/textprobe/Probe.swift) enthält keine erwarteten Antworten. Der [Aufruf](../../steuerung/werkzeuge/lernreise/textprobe.sh) vergleicht den früheren Stand 323deec mit dem ausgecheckten Paket. Die Protokollzeilen dienen als Referenz für diese Fassung.

## Zahlen, Speichern und Geräte

Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/AntwortspurTests.swift) rufen bei den 74 Aufgaben alle Werte von 0 bis 9’999 auf. 739’926 abweichende Werte lieferten einen Text mit der eingesetzten Zahl und begrenzter Länge. Die 74 passenden Werte bekamen keine Gegenprobe. 14 ausgewählte Rechnungen und Fallunterscheidungen haben zusätzliche Erwartungen an den Wortlaut. Die Bereichsprüfung ersetzt keine Einzelprüfung aller Begründungen.

Die [zehn Tests zu Übergängen](../../produkt/Packages/Tests/TaskEngineTests/SpurwechselTests.swift) betreffen unter anderem Bestätigung, zwei gleiche Eingaben, Rückfragen, Korrektur, Vergleich, Wechsel von Kanton oder Versuch und die Ausgabe im Bericht. Die [Datenübersicht](../datenschutz/lernreise.md) erläutert die Grenzen des lokalen Journals. Das Verhalten unter VoiceOver, in schmaler Darstellung, beim Verlassen der App und nach einem Neustart ist am [iPad](geraetecheck.md) gesondert nachzuweisen.
