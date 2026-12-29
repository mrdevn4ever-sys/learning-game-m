# Wenn der Lesetext keine Antwort gibt

[Produkt cb7fd96](https://github.com/mrdevn4ever-sys/learning-game-m/commit/cb7fd963ae46824a182ebfef080c58561e84c9b0) · [Auswertung](nachfragen-cb7fd96.json) · [Prüffragen](nachfragen.tsv) · [Quellen](quellenfragen.tsv) · [Offene Prüfschritte](geraetecheck.md)

Die NASA-Karte erklärt die rote Farbe des Mars. Auf die Frage **Dauert eine Reise zum Mars genau sieben Monate?** antwortet Chnobel, dass die Reisezeit im Lesetext fehlt. Das Kind kann im Bericht zu einer konkreten Mission das Datum des Starts mit dem der Ankunft vergleichen. Eine solche Reise gibt ein Beispiel. Die Dauer jeder anderen Reise bleibt eine eigene Frage.

## Was kann ich fragen?

In der Suche und im Hausblatt führt der genaue Wortlaut zur Frage. Auf jeder Wissenskarte lassen sich unter **Was sagt der Text?** drei Fragen auswählen. **Warum?** führt zur Textstelle. **Ich verstehe nicht.** öffnet die andere Darstellung des Themas. **Stimmt das?** führt im selben Gespräch zur Frage zurück.

| Beispiel | Antwortgrenze |
|---|---|
| Hat die Schweiz 26 Kantone? | Der Text nennt 26. |
| Hat die Schweiz 24 Kantone? | Das widerspricht dem Text. Die richtige Zahl steht in der Erklärung. |
| Ist die Schweizer Karte in der Übersicht über die Kantone grün? | Dazu fehlt eine Angabe. Die Karte und ihre Legende helfen weiter. |
| Hat die Schweiz 27 Kantone? | Der Wortlaut ist neu. Die App darf kein Urteil der vorigen beiden Zahlen übernehmen. |

Die 360 Fragen ergänzen 120 bereits vorhandene Karten. Für jede Karte gibt es genau einen Vorschlag zum Nachprüfen einer offenen Frage. Gross- und Kleinschreibung, einzelne Leerzeichen sowie ein einleitendes **Bitte** verändern die Zuordnung nicht. Zahlen, Vorzeichen, Akzente und die Wortfolge bleiben massgeblich. Ganze hinterlegte Aussagesätze können mit **Stimmt das?** verbunden werden. Bei einem Hinweis auf eine Notlage, persönlichen Angaben oder einer zeitabhängigen Frage greifen zuerst die jeweiligen Schutz- und Antwortregeln. Bei unklarem Wortlaut kann die allgemeine Suche ein Thema anbieten. Das Kind bekommt aus einer ähnlichen Formulierung kein automatisches Texturteil.

## Welche Prüfungen liefen?

In der [Swift-Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52621505464/job/162836924735) bestanden 2’096 Pakettests. Die [separate Paketprobe](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52621613762/job/162837295672) prüft 360 feste Fragen für beide Kantone und alle sechs Klassen. Alle 4’320 Zuordnungen stimmten, je 1’440 pro Urteil. In 720 Fällen mit Zusatz blieb das feste Urteil aus. Weitere [7’856 Eingaben](eingabehilfen-cb7fd96.json), [10’248 Wechsel und 5’124 Pausen](ablagewechsel-cb7fd96.json) lieferten die erwarteten Ergebnisse. Die Prüfungen verwenden synthetische Fälle.

| Prüfung ohne Netzwerkzugriff im Swift-Container | Erwartet und beobachtet |
|---|---|
| Lesetext stützt die Aussage | 1’440 |
| Lesetext widerspricht ihr | 1’440 |
| Angabe fehlt und Vorschlag zum Prüfen ist sichtbar im Antworttext | 1’440 |
| Frage um «auch im Märchen?» ergänzt, kein festes Urteil | 720 |

Die Zusatzfragen liefen in Luzern in Klasse 1 und in Bern in Klasse 6. Von jeder Antwort führt der geprüfte Weg zum Lesetext der zugewiesenen Karte. Die [Swift-Probe](../../steuerung/werkzeuge/lernreise/ablagewechsel/Quellenprobe.swift) prüft diese Zuordnung, die Herkunft und den Verweis auf die offene Angabe. Die Fragen sind in den zwölf Kombinationen gleich. Die Lernwirksamkeit und die Eignung für eine bestimmte Klasse lassen sich daraus nicht ableiten.

Die Tabelle der Fragen enthält ohne Kopfzeile die Kennung, die drei Fragen in der Reihenfolge der Urteile und den Schritt zum Nachprüfen. Die Kennung verbindet sie mit der datierten Karte und der hinterlegten Quellfassung. Der [lokale Vergleich](../../steuerung/werkzeuge/lernreise/lesen/nachfragen.py) liest beide Tabellen, alle drei Bände und ihre eingebetteten Swift-Daten. Er hat 600 vertauschte Reihenfolgen, 600 aus einer fremden Zeile eingesetzte Felder sowie die fehlende und die doppelte Zeile abgewiesen. Der Vergleich belegt die Übereinstimmung mit dieser Fassung. Eine fachlich falsche Formulierung in beiden Fassungen kann er nicht erkennen.

Der [erste Inhaltslauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52621810029/job/162837959830) stoppte bei der Zahl der Ansichten. Im Hausblatt kamen die Funktionen für die Suchzeile und das Nachschlagen hinzu. Die Zahl der untersuchten Stellen stieg dort von 26 auf 28, im gesamten Projekt von 898 auf 900. Der [erneute Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52622064545/job/162838826199) prüfte alle 70 Dateien und die unveränderte Gegenprobe für den fehlenden Rückgabebefehl in Zeile 99. Die [Gruppenprüfung](ipadfolgen-cb7fd96.json) verwendet künstliche Xcode-Ergebnisse.

## Was bleibt offen?

Um 21:53 Uhr UTC liefen 4 Mac-Jobs und 15 warteten. 8 der 16 offenen iPad-Läufe hatten noch keine Jobs. Für cb7fd96 sind die beiden [Diagnosevorlagen](ipadfolgen-cb7fd96.json) auf feste Quellen, Leserechte und Befehle geprüft. Es wurde kein zusätzlicher Apple-Lauf eingereiht. Die [genauere Betriebsprobe für c9740dd](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52619122815) ist einem älteren Stand zugeordnet.

Die [drei offenen Bindungsfehler](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52588262178/job/162722717417) und die Integrationssperre bestehen fort. Eine externe Bindung des Kandidaten, alle vier geschützten Prüfungen und die unabhängigen Abnahmen stehen aus. Für den internen Build fehlen bestätigte Signierung und verarbeiteter Eintrag in App Store Connect. Keine Verteilung.
