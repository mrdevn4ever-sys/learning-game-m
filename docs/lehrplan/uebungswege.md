# Übungswege mit neuer Situation und Wiederholung

Entwicklungsstand 27. Dezember 2026. Im Reiseheft unter **Lernreise → Meine Übungswege**. Ein Kind kann ein Tagesziel übernehmen oder über Fach und Suche einen anderen Abschnitt wählen. Es darf den Einstieg überspringen, einen anderen Teil wählen und pausieren. Geöffnete Aufgaben sind pro Ziel und Teil getrennt. Derselbe Versuch bleibt auch nach dem Schliessen der App erkennbar.

Zu jeder der 147 Zielkennungen gibt es zusätzlich [drei freiwillige Fragen](zusatzfragen.md). Sie betreffen den Auftrag, einen einzelnen Schritt und eine andere Situation. Das sind 441 weitere Aufgaben neben den 588 unten beschriebenen Fragen. Die ursprüngliche Antwort bleibt erhalten.

Für alle 147 Ziele gibt es [Vorübungen zum Vorwissen](voruebung.md). Das Kind kann sie vor dem Einstieg frei ausprobieren oder während einer offenen Aufgabe als Hilfe nutzen. Die kleinere Aufgabe und die eigentliche Zielantwort werden getrennt behandelt.

## Beispiel für die 1. Klasse

Beim Verdoppeln geht es zuerst um zwei rote Steine und gleich viele blaue Steine. Die erste Frage lautet, wie viele Steine blau sind. Die Übung fragt nach den Fenstern von zwei Häusern mit je drei Fenstern. Die nächste Situation wechselt das Bild. Eine Spielfigur springt zweimal vier Felder vorwärts. Die vierte Frage handelt von hellen und dunklen Speichen eines Rads.

| Beobachtung | Was Chnobel tut |
|---|---|
| Das Kind tippt «6 oder 7» bei der Fensterfrage. | Die Eingabe bleibt unentschieden. Das Kind kann erneut tippen oder zwei Antworten einblenden. Im Journal steht keine falsche Antwort. |
| Das Kind tippt «6». | Die App bestätigt den Zahlenwert und bietet die Sprünge der Figur an. |
| Das Kind gibt bei der Sprungaufgabe «7» ein. | Die Zahl hat einen anderen Wert. Die App zeigt den begründeten Vergleich und bietet eine kurze Frage zu den beiden Gruppen an. Eine einzelne Abweichung erklärt weder Ursache noch Fähigkeit. |
| Das Kind öffnet die andere Erklärung. | Die Knöpfe in zwei Reihen zeigen die Paarung auf eine andere Art. Unabhängig davon gibt es Aufmerksamkeitshinweis, Teilschritt und vollständige Erklärung. |
| Ein Versuch bleibt offen. | Der Einstieg «Dein Vorschlag» kann diesen Versuch wieder anbieten. Nach einer gerade bestätigten Abweichung hat die passende Rückfrage Vorrang, auch wenn eine andere Aufgabe begonnen ist. |
| Die Geräteuhr springt zurück. | Vor dem Sprung liegende Antworten bleiben im Bericht erhalten. Aus dem alten Zeitpunkt wird kein neuer Abstand abgeleitet. |

## Umfang und Grenzen

Jeder der 147 Abschnitte in den bestehenden Jahreswegen hat vier zusätzliche Fragen. Das sind 588 verschiedene Übungsfragen, 568 in Luzern und 572 im deutschsprachigen Bern. Die Reihenfolge der Fremdsprachen folgt dem gewählten Kanton. In allen sechs Klassen gibt es Zugang zu den dort angebotenen Fächern. Eine Umstellung des Kantons ändert keinen früheren Fachbezug. Ein weiterhin angebotenes Ziel lässt sich fortsetzen. Ein in der Klasse nicht angebotenes Sprachziel bleibt im Profil, bis es wieder erreichbar ist.

| Redaktioneller Bestand | Abschnitte | Aufgaben |
|---|---:|---:|
| [Mathematik und Sprachen](../../produkt/inhalte/lernreise/zielsprachezahl-v1.json) | 48 | 192 |
| [NMG, Medien und Informatik sowie Zusammenleben und Umwelt](../../produkt/inhalte/lernreise/zielwelt-v1.json) | 43 | 172 |
| [Musik, Gestalten, Technik und Sport](../../produkt/inhalte/lernreise/zielpraxis-v1.json) | 56 | 224 |

Es sind zusätzliche, fest verfasste Situationen. Sie zählen weder als neue Kompetenzstufen noch als bestandene Modulfragen. Die Übung hat keine Schulnote. Der [Rückvergleich mit den kantonalen Registern](abdeckung.md) bleibt unverändert. Die Verbindung zum Jahresweg belegt die Abschnittskennung. Eine eigene fachliche Prüfung aller einzelnen Handlungen, Anforderungen und Darstellungen steht aus. Die 294 Modulfragen sind vom Material zum Üben getrennt. Beide Seiten können einen ähnlichen Gegenstand haben.

Das [Übungsblatt](../../produkt/App/Chnobel/Views/ZielwegeView.swift) bietet eine kurze Tastatureingabe mit begrenztem Vergleich und alternativ zwei Wahlmöglichkeiten. Wo beide Antworten ganze Zahlen sind, vergleicht die App auch eindeutige abweichende ganze Zahlen. Ein anderer Text kann eine richtige freie Formulierung sein und bleibt deshalb offen. Die App bewertet keine freie Begründung und keine praktische Tätigkeit. Bei einer Sprachaufgabe kann das Vorlesen den Auftrag erleichtern. Die deutsche Systemstimme ist kein Aussprachemodell für Französisch oder Englisch. Finger- und Stiftskizzen sind freiwillige Merkhilfen. Ihre Striche fliessen nicht in die Lösung ein.

## Abstände und Lernstand

Die [Regel](../../produkt/Packages/Sources/TaskEngine/Zielweg.swift) nutzt 1, 3, 7, 14 und 28 Tage. Die Zeitspanne reicht vom Absenden der vorherigen Antwort bis zum Öffnen des nächsten Versuchs. Der kurze Einstieg ist eine Voraussetzung und verlängert die Frist nicht. Erst bei einer anderen Anwendungs- oder Wiederholungsaufgabe nach Ablauf der Frist und zwei passenden Antworten ohne auf diesem Blatt geöffnete Hilfen kann der Abstand wachsen. Der Wunsch, sich die Frage vorlesen zu lassen, wird vorsichtig als Unterstützung behandelt. Bei der Übung, Anwendung oder Wiederholung setzt ein falscher Wert oder eine geöffnete Hilfe den Abstand auf einen Tag zurück. Der Einstieg hat keinen eigenen Termin und verändert den Abstand nicht. Die eigene Angabe, eine Hilfe oder eine Abweichung bei den Zusatzfragen zur letzten terminbestimmenden Aufgabe verkürzen die Frist ebenfalls. Die Rückkehr von der Wahl zur Tastatur gilt als Unterstützung. Eine wiederholt gestellte Aufgabe bleibt als bekannt erkennbar. Eine offene Hilfe bleibt im selben Versuch sichtbar.

Die Zeit stammt von der Geräteuhr. Die App kann eine manuell vorgestellte Uhr nicht von einer echten Pause unterscheiden. Weder eine Frist noch eine richtige Wahl ist ein Beleg für dauerhaftes Behalten. Das geschützte Reisebuch zeigt die letzten 20 Einträge und der bewusst angeforderte Bericht alle bestätigten Beobachtungen. Details zur [lokalen Speicherung und Löschung](../datenschutz/lernreise.md).

## Offene Lösungsprüfung

Zwei getrennte Durchgänge erhielten ausschliesslich Fragen und Alternativen. Die erste Runde bekam die Alternativen aufsteigend sortiert. In der zweiten Runde war die Reihenfolge umgekehrt. Die [Prüfdaten](../../steuerung/werkzeuge/lernreise/zielwege-vergleich.json) erhalten die ursprünglichen Fassungen bei Änderungen und beide abweichenden Entscheidungen.

- Die erste Runde stimmte bei 587 von 588 Entscheidungen überein. Bei der Staffel wechselt die Führung nach dem ersten Klingeln vom Stern zum Kreis und beim zweiten zurück. Der neue Text legt fest, wer vor dem ersten Klingeln führt. Insgesamt wurden 34 Fälle präzisiert.
- Auch die zweite Runde stimmte bei 587 von 588 Entscheidungen überein. Zwölf Klicks ergeben bei drei Klicks je Muster vier Durchläufe. Der Gong zählt nicht zu den Klicks. Vier weitere Aufgaben erhielten klarere Voraussetzungen oder Fragen.
- Die 38 geänderten Fragen und die unveränderte Klickaufgabe wurden neu gelöst und begründet. Alle 39 Entscheidungen passten. Bei drei dieser Fragen wurde die Formulierung erneut angepasst und separat abgeglichen.
- Der [Abgleich](../../steuerung/werkzeuge/lernreise/zielvergleich.py) bindet die App-Inhalte und die Vergleichswerte. [Neun absichtliche Veränderungen](../../steuerung/werkzeuge/lernreise/test_zielvergleich.py) an Antworten, Prüfhistorie und Vollständigkeit müssen auffallen. Weitere [Strukturtests](../../produkt/werkzeuge/lernreise/test_zielwege.py) prüfen unter anderem Überschneidungen mit dem Wortlaut der Modulfragen, fehlende Hilfen und vertauschte Bereiche.

Die Durchgänge sind offene, agentenbasierte Entwicklungsproben. Ihre Übereinstimmung ist keine Messung der Lernwirkung und keine unabhängige Freigabe. Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/ZielwegTests.swift) spielen die Wege in beiden Profilen durch. Die beiden neuen [Bedienprüfungen](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) betreffen unbekannten Wortlaut, Zahlen, Folgefragen und die Rückkehr nach einem Neustart mit geöffneten Hilfen. Der tatsächliche Apple-Lauf ist gesondert nachzuweisen.

Aus dem Projektordner ausführen.

```sh
python3 -B produkt/werkzeuge/lernreise/zielwege.py
python3 -B produkt/werkzeuge/lernreise/test_zielwege.py
python3 -I -B steuerung/werkzeuge/lernreise/zielvergleich.py
python3 -B steuerung/werkzeuge/lernreise/test_zielvergleich.py
swift test --package-path produkt/Packages --filter ZielwegTests
```

## Freiwilliger Versuch vor dem Termin

Nach frühem Üben bleibt der bisherige Termin erhalten oder rückt vor. Das gilt auch bei überlappenden Blättern. Die [Terminprüfungen](../../produkt/Packages/Tests/TaskEngineTests/ZielterminTests.swift) decken das Öffnen vor und das Absenden nach der Frist, Zusatzfragen und den Wechsel der Uhrzeit ab.
