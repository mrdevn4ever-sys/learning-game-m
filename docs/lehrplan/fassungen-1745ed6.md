# Lernfragen und der frühere Bericht

[Aufgabenstand 1745ed6](https://github.com/mrdevn4ever-sys/learning-game-m/commit/1745ed62fa5bda15cb2a15aaa77a34c627f2604c) · [Register und Prüfplan](https://github.com/mrdevn4ever-sys/learning-game-m/commit/aedfdfb406ccfb920100092ab23eacccb487fea0) · [Frühere Prüfung](antwortbelege-c9b5925.json) · [Aktuelle Prüfung](antwortbelege-1745ed6.json) · [Vergleich der Fassungen](archivvergleich-1745ed6.json)

## Was Kinder jetzt lesen

| Heft und Nummer | Geprüfter Unterschied |
|---|---|
| [Mathematik 4 · 05](mathefragen-4.md) | Vier Reihen mit je sechs Marken ergeben 24. Die sechs übrigen Marken bilden die fünfte Reihe. Die Anzahl Marken je Reihe bleibt gleich. |
| [Deutsch 1 · 12](deutschfragen-1.md) | Ein Kind erzählt. Der zweite Hinweis vergleicht seine beiden Sätze und fragt nach einem Gefühl. |
| [Sport 3 · 02](fachfragen-bs-3.md) | Tim atmet noch schnell. Sein Herz schlägt schon langsamer. Frage, Skizze und Erklärung vergleichen die Abstände zwischen den Schlägen. |
| [Musik 2 · 05](fachfragen-mu-2.md) | Ab Schlag eins kommt ein Wort pro Schlag. Auf Schlag drei sagt man «bellt», auf Schlag vier bleibt es still. |
| [NMG 3 · 35](fachfragen-nmg-3.md) | Die Arbeit bleibt gleich verteilt. Ali fehlt eine Minute, Bea hat eine Minute übrig. |
| [NMG 6 · 57](fachfragen-nmg-6.md) | Ein Bild mit vielen Ständen sagt noch nichts über die Besucherzahl oder andere Markttage aus. |
| [Französisch 3 · 20 · Bern](sprachfragen-fs1f-3.md) | Die Hilfe zur Liedfrage vergleicht einen persönlichen Eindruck mit einer Beobachtung. Gefragt ist, was man sich nach dem Refrain traut. |
| [Englisch 6 · 28 · Bern](sprachfragen-fs2e-6.md) | Bei der Suppenfrage steht «What» für die gesuchte Zutat. «Put in» bedeutet hineingeben. «When» fragt nach der Zeit. |

Die Bezeichnungen der beiden Antworten, der Lösungsschlüssel und die Einteilung nach Klasse bleiben jeweils gleich. Die sechste Klasse in Bern verwendet Englisch als zweite Fremdsprache. Die zwei Sprachaufgaben dieser Liste gehören zum Berner Profil. Die sechs übrigen Fragen kommen in beiden Profilen vor.

## Früher angefangene Fragen

Die erste Öffnung der Kontrollfrage legt die Fassung fest. Auch nach einem Wechsel zum Auftrag und zurück bleibt die Fassung erhalten. In der Ablage stehen weiterhin die früheren Ereignisse. Für einen neuen Versuch sendet die App beim ersten Wechsel zur Frage das Ereignis `zurFrageV3`. Die Empfehlung nach wiederholter Fehlwahl vergleicht den tatsächlich gestellten Wortlaut. Ändert er sich, beginnt die Hilfe wieder mit der ersten Denkfrage.

Der [Vergleich am Swift-Paket](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52608155765/job/162791158051) hat die früheren Eingaben erneut mit dem früheren Prüfadapter und dem aktuellen Paket durchgespielt. Der kanonisch geschriebene Ergebnisstrom für alle 2’562 Zuordnungen hat denselben SHA-256-Wert wie bei c9b5925. Die beiden Läufe für neue Versuche waren untereinander bytegleich. Abweichungen zur bisherigen Fassung gab es genau bei den 14 betroffenen kantonalen Einträgen. Es handelte sich um künstliche Eingaben. Die Migration eines echten Geräts ist damit nicht nachgewiesen.

[60 Hefte und 7’025 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52608460078/job/162792187373) · [Dateiabgleich und 63 Gegenproben](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52608460078/job/162792187766) · [Dateibereiche](spannen-1745ed6.json) · [Swift-Textstellen](swifttexte-1745ed6.json)

Für die 17 Fälle je Zuordnung gelten die [Prüfregeln](antwortbelege.md). Die Rekonstruktion der 8’430 offenen Textziele gelang mit dem neuen Stand und derselben Prüfsumme wie im GitHub-Lauf.

```sh
python3 -B steuerung/werkzeuge/lernreise/antwortbelege/textziele.py . docs/lehrplan/antwortbelege-1745ed6.json /tmp/chnobel-1745ed6-texte.jsonl
```

Die [erste Kompilierung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52606066366/job/162783983627) scheiterte an der Anordnung der Argumente bei fünf archivierten Hinweisen. Der [erste Dateiabgleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52606475129/job/162785375653) erwartete noch die Zahl der Pfade des früheren Stands. Beide Ergebnisse bleiben fehlgeschlagen. Für 1745ed6 wurden die erwarteten Zahlen vor der erneuten Prüfung aus beiden Git-Bäumen bestimmt. Es sind 21 veränderte und 2’290 zusätzliche Pfade, darunter insgesamt 721 Produktpfade. Der Inhaltsabgleich verwendet die vollständige Liste mit 2’311 Pfaden.

Die 27’675 Swift-Textstellen und die Felder der Lernhefte sind überlappende Verzeichnisse. Keine dieser Zählungen ersetzt die fachliche und sprachliche Beurteilung, den Bildschirmabgleich oder die Kontrolle des gesprochenen Textes. [Alle 13 Kriterien](abnahme.md) werden getrennt beurteilt.

Im [vorherigen Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52606590123/job/162785767761) hatte der Test zur zweiten Aufgabe eine frühere Frage geöffnet und die aktuelle Erklärung erwartet. Das führte bei elf kantonalen Einträgen zu einem Widerspruch. Der [erweiterte Test](../../produkt/Packages/Tests/TaskEngineTests/EigenwegTests.swift) öffnet für jede Zuordnung beide Fassungen. Er prüft jeweils die Frage, die zugehörige Erklärung, beide Hilfen und den unveränderten Vergleich nach der Einschätzung zur zweiten Aufgabe. Genau elf Einträge müssen verschiedene Erklärungen haben.

## Paket und Geräte

Die [Paketprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52608155765/job/162791158579) bestand mit 2’056 Swift-Tests in 195 Gruppen. Die neue Musikfrage und die bisherige Fassung werden gemeinsam gespeichert und aus der Ablage geladen. Für acht bearbeitete Aufgaben prüfen 24 Fälle die drei Fassungen beim Wechsel vom Auftrag zur Frage und zurück. Die [Heftprüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52608460078/job/162792187373) umfasst 60 Hefte und 7’025 Gegenproben. Die 43’554 synthetischen Fälle ergaben für frühere Versuche dieselbe Prüfsumme wie vor den Änderungen. Neue Antworten und Hilfen unterscheiden sich bei genau 14 kantonalen Einträgen. Aufgabencodes und Lösungen sind unverändert.

Der [iPad-Auftrag](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52609398623) und die [Betriebsprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52609434681) für 1745ed6 sind bei GitHub eingereiht. Die elf Gruppen enthalten dieselben 244 Bedienungsfälle und 54 nativen Fälle wie bei c9b5925. Die Kontrolle mit nachgebildeten Xcode-Antworten prüft die Auswertung. Ein vollständiges Apple-Ergebnis steht aus.
