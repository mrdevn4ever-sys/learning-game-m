# Die praktische Aufgabe in der Jahresbilanz

Im Reiseheft unter Lernreise → Lernchecks und Jahresbilanz ein Fach wählen. Unterhalb der Kapitelaufgaben steht «Jahresauftrag öffnen». Die [Prüfseite](../../produkt/App/Chnobel/Views/PruefheftView.swift) bietet 64 eigene Aufträge an. In Luzern und im deutschsprachigen Bern sind es jeweils 62. Bei je 60 Fach- und Klassenkombinationen gibt es in Mathematik 1 und 5 jeweils einen zweiten Auftrag. In Klasse 3 und 4 unterscheidet sich die erste Fremdsprache.

Die Jahresbilanz zeigt die bestätigten Modulwahlen und die Angaben zu den Kapitelaufgaben weiterhin getrennt. Die neue praktische Arbeit, ihre Kontrollfrage und die zweite Anwendung haben [eigene Texte](../../produkt/inhalte/lernreise/jahresaufgaben-v1.json). Keine Schulnote und kein Gesamtwert.

[Produkt 156a4c0](https://github.com/mrdevn4ever-sys/learning-game-m/commit/156a4c0f3dd635f0bbe436054f02584486124c99) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52541102829/job/162558839051) · [Vergleich der 64 Aufträge mit dem Register](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52541476017/job/162560137300)

## Beim zweiten Versuch eine Hilfe holen

Im [Begleitheft für alle sechs Klassen](jahreswechsel.md) und in der App hat jeder zweite Auftrag einen eigenen Tipp, einen Teilschritt und nach dem Öffnen einen weiteren Vergleich. Zum Beispiel können beim Legen eines Zehners beide übrig gebliebenen Steine dieselbe Farbe haben. Auch ein heller und ein dunkler Stein passen. Das Kind kann das Beispiel jederzeit direkt öffnen.

Der Rückblick nennt geöffnete Hilfen zum zweiten Versuch getrennt. Die Kontrollwahl und der geplante Abstand aus dem ersten Versuch bleiben erhalten. Wer beim zweiten Auftrag eine Hilfe geöffnet hat und beide Male mit dem Ergebnis zufrieden war, bekommt beim nächsten Ideenpaar Gelegenheit für einen eigenen Versuch. Eine vorherige abweichende Wahl oder gemeldete Unsicherheit hat Vorrang.

## Weiter nach der eigenen Einschätzung

Nach jeder zweiten Einschätzung kann das Kind [zwei Ideen vergleichen](jahresideen.md). Der neue Einstieg berücksichtigt die Kontrollfrage und die eigenen Angaben. An der Wertung und der Frist des Jahresauftrags ändert sich nichts.

## Ein Durchgang in Mathematik 5

1. Ein Kind legt mit derselben 24 cm langen Schnur nacheinander zwei rechteckige Rahmen. Es zeichnet, beschriftet und begründet, ob gleicher Umfang gleiche Fläche bedeutet.
2. Auf Wunsch lenkt der erste Hinweis die Aufmerksamkeit auf die halbe Schnurlänge. Der Teilschritt gibt nacheinander 2 cm und 5 cm als Breite vor. Die zugehörigen Längen sind 10 cm und 7 cm. Die dritte Hilfe zeigt einen Weg mit zwei verschiedenen Flächen. Das Heft protokolliert die geöffnete Stufe.
3. Das Kind kann angeben, wie es gearbeitet hat. Auch eine offene Angabe führt weiter. Die Kontrollfrage vergleicht ein anderes Rechteck mit zwei vorgeschlagenen Seitenpaaren. Eine angefangene Wahl ist änderbar und beim Wiederöffnen noch keine bestätigte Antwort.
4. Nach dem Bestätigen zeigt Chnobel, wie man Umfang und Fläche in der Kontrollfrage vergleicht. Daneben sieht das Kind den Prüfpunkt, einen möglichen Weg zur ersten Aufgabe und Platz für die eigene Einschätzung.
5. In der Pause kann das Kind den Prüfpunkt, die Kontrollfrage, beide Antworten und die Begründung nochmals anschauen. Es kann auch eine kleine Frage mit einem eigenen Hinweis und Beispiel öffnen.
6. Bei der zweiten Anwendung vergleicht das Kind ein Quadrat mit 4 cm Seitenlänge mit einem Rechteck von 2 cm mal 8 cm. Die Flächen sind mit je 16 cm² gleich. Der Umfang beträgt einmal 16 cm, einmal 20 cm. Das Beispiel bleibt bis zum Öffnen verdeckt. Die zweite Einschätzung wird getrennt festgehalten.

## Was das Kind nochmals ansehen kann

Die [64 kleinen Fragen](../../produkt/Packages/Sources/TaskEngine/Jahresfrage.swift) haben je einen eigenen Hinweis und einen möglichen Lösungsweg. Die 192 Texte sind verschieden. In einem Zeitungsbericht über neun Filme von sieben Teams ist beispielsweise offen, ob ein Team genau zwei Filme gezeigt hat. Ein Team könnte drei Filme gezeigt haben und die anderen sechs je einen. Die Liste der Filme mit ihren Teams würde die Frage klären.

- Nach einer abweichenden Wahl verweist Chnobel auf die Erklärung. Der Grund für den Fehler lässt sich aus der Wahl allein nicht erkennen.
- Wer unsicher ist oder nochmals üben möchte, kann mit dem Hinweis anfangen.
- Nach geöffneten Hilfen, einer Lesefassung, einer offenen Angabe oder ohne belegten Tonstart bei einer Hörübung schlägt Chnobel zuerst einen eigenen Versuch vor.
- Andernfalls folgt ein Auftrag zum Begründen und Verändern der Frage.

Die kleine Frage kann übersprungen werden. Das Heft speichert weder eine Antwort darauf noch das Aufklappen. Bei der zweiten Anwendung lässt sich der Ausgangsauftrag nochmals lesen oder hören. Die frühere Lösung und die bestätigte Wahl erscheinen dort nicht. Die [Bildfolgen](../../produkt/Packages/Sources/TaskEngine/Jahresbild.swift) zu Tieren und Wasser verwenden elf Motive mit Beschreibungen. Die Kontrollfrage und die zweite Anwendung zeigen jeweils die zugehörigen Motive.

Im Bericht für Erwachsene stehen der Prüfpunkt der eigenen Arbeit, das Ziel des verwandten Kapitels und seine Grenzen getrennt. Der [Lehrplanbezug](../../produkt/Packages/Sources/TaskEngine/Jahresbezug.swift) nennt je nach Eintrag Stufencode, Seite, Grundanspruch und Hinweise zur Orientierung sowie Ausgabe, Abruf und Adresse der kantonalen Publikation.

## Auswertung und Grenzen

| Beobachtung | Was daraus folgt |
|---|---|
| Kontrollfrage | Die bestätigte Option passt zum Schlüssel oder weicht ab. Eine geänderte Wahl vor dem Bestätigen bleibt im lokalen Ablauf. Im Bericht steht nur die bestätigte Antwort. |
| Praktisches Vorgehen | Das Kind kann Erzählen, Schreiben, Zeichnen, Legen, Ausprobieren, Planen oder eine offene Angabe wählen. Diese Auswahl belegt keine Ausführung. |
| Sprachen | Bei allen acht Sprachaufträgen ist der Einstieg zum Anhören von der Lesefassung getrennt. Beim Übergang zur Kontrollfrage wird der bis dahin bekannte Tonstatus dieses Aufrufs übernommen. Ein fehlender Tonbeleg ist kein Beleg für Stille. Lesefassung und Hilfen bleiben auch nach Wiederöffnung vermerkt. |
| Zeitabstand | Die [Jahresmappe](../../produkt/Packages/Sources/TaskEngine/Jahresmappe.swift) schlägt bei passender Kontrollwahl, konkretem Vorgehen, passender eigener Einschätzung und ohne geöffnete Aufgabenhilfe drei Tage vor. Sonst einen Tag. Beide Intervalle sind redaktionelle Vorschläge. Ein früherer Versuch ist möglich. Wer vor dem Termin beginnt und danach abschliesst, behält die Erinnerung. |
| Verlässlichkeit | Gerechnet wird ab der ersten eigenen Einschätzung bis zum tatsächlichen Öffnen der zweiten Aufgabe. Bei fehlender Zeit oder Rücksprung über diesen Zeitraum bleibt der Abstand offen. Die Gerätezeit ist keine unabhängige Zeitquelle. Öffnen ist kein Beleg für Behalten. |
| Wiederholung | Ein neuer Durchgang desselben Auftrags trägt eine neue Nummer und beginnt ohne übernommene Wahl oder Hilfe. Das Kind sieht vor dem Neustart, dass es dieselbe Aufgabe ist. |
| Datenschutz | Das lokale Reisejournal sichert die Schritte je Bildprofil, Kanton, Kennung und Versuch. Der geschützte Bericht zeigt bis zu 20 zuletzt begonnene Versuche. Der bewusste Export umfasst alle. Entwürfe und Zeichnungen gehören weder in dieses Journal noch in den Bericht. |

## Offene Gegenproben

Die Kontrollfragen wurden mit jeweils zwei neu angeordneten Optionen ohne Lösungsschlüssel beantwortet. Nach dem ersten Durchgang wurden neun Formulierungen präzisiert, etwa die Kapazität eines Punktehefts, die Blickrichtung im Kästchenplan, der französische Vorrat vor dem Einkauf sowie die Zuordnung von Tonlänge, Punktabstand und Materialmenge. Die neun neuen Fassungen wurden nochmals ohne Lösungsschlüssel vorgelegt. Alle 64 [Zweitantworten](../../steuerung/werkzeuge/lernreise/jahresantworten-v1.json) stimmen mit den aktuellen Schlüsseln überein. Das ist ein offener Entwicklungsvergleich. Eine unabhängige Freigabe und der Nachweis der Lernwirkung bleiben offen.

Der [Generator](../../produkt/werkzeuge/lernreise/jahresaufgaben.py) prüft die 64 Bezüge und die beiden Optionen gegen die Zweitantworten. Der [Mutationstest](../../produkt/werkzeuge/lernreise/test_jahresaufgaben.py) vertauscht alle 64 Schlüssel einzeln. Die [Ablauftests](../../produkt/Packages/Tests/TaskEngineTests/JahresmappeTests.swift) prüfen 992 Kombinationen aus 124 kantonalen Angeboten, zwei Wahlen und vier Hilfeständen sowie unzulässige Sprünge, Uhren und Tonbelege. Die [Speichertests](../../produkt/Packages/Tests/TaskEngineTests/JahresablageTests.swift) prüfen unter anderem Wiederaufnahme, konkurrierende Änderungen, Löschung und getrennte Profile. Die [neuen Tests zum Kapitelbezug](../../produkt/Packages/Tests/TaskEngineTests/JahresbezugTests.swift) prüfen zusätzlich die 124 kantonalen Angebote, 192 Texte, Sprachwechsel, Bildfolgen und zehn präzisierte Aufgaben. Die [Fristtests](../../produkt/Packages/Tests/TaskEngineTests/JahresfristTests.swift) prüfen auch Profilwechsel, Wiederaufbau des Journals und den Rücksprung der Uhr. Beim iPad kommen zu Neustart und zweiter Einschätzung zwei Abläufe für Rückschau, Zusatzfrage, Hilfen, Bildwechsel und frühes Üben hinzu. Die Ausführung auf Apple bleibt offen.

## Vergleich der Termine

[Dieselbe Swift-Datei](../../steuerung/werkzeuge/lernreise/jahreszeiten/Jahreszeiten.swift) lief gegen zwei getrennt kompilierte Versionen. Für die 124 kantonalen Angebote wurden die Fälle ohne Hilfe, mit einer Hilfe, mit abweichender Wahl und mit eigener Unsicherheit gebildet. Die zweite Anwendung begann früh, eine Sekunde vor dem Termin, genau zum Termin oder eine Sekunde danach. Jeweils im frühen Fall folgten zwei weitere Durchgänge mit unterschiedlicher neuer Frist.

| Beobachtung | Folgen je Version | Abweichungen auf [13b8aa2](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52346488966/job/161902817612) | Abweichungen auf [9c62e00](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52346488966/job/161902817990) |
|---|---:|---:|---:|
| Erinnerung nach dem zweiten Auftrag | 1’984 | 992 | 0 |
| Frühere Frist beim erneuten Beginn | 992 | 868 | 0 |

Die frühere oder eine noch kürzere neue Frist gilt, bis eine Wiederholung rechtzeitig begonnen wurde. Start und Abschluss sind getrennt. Geprüft wurde die Empfehlung im Heft, keine Betriebssystemmeldung. Die gewählten Intervalle und die fachliche Wirksamkeit sind damit nicht validiert. Die Prüfsumme des Programms in beiden Durchgängen ist `3d8c2156145c3f8865290123227b685c00d82b38e6b006ff6b232ef0f78981d8`.

## Zuordnung der Aufgaben

Die Spalten LU und BE bezeichnen den bestehenden Teilbezug des verwandten [Kapitels mit Fundstelle](kapitel.md). Ein Strich steht für ein dort noch nicht angebotenes Fach. [Zusammenleben und Umwelt](bne-zusatz-lernziele.json) bleibt ein fächerübergreifendes Thema. Die Verknüpfung dient der Nachprüfung. Ob jede veränderte Handlung alle Anforderungen der jeweiligen Stufe erfüllt, muss separat beurteilt werden.

| Klasse | Fach | Jahresauftrag | Kapitel | LU | BE |
|---|---|---|---|---|---|
| 1 | Mathematik | Post in zwei Farben | mathematik-1-praxis-v1 | MA.1.C.1.c | MA.1.C.1.c |
| 1 | Deutsch | Die Lautlok | deutsch-1-praxis-v1 | D.5.C.1.b | D.5.C.1.b |
| 1 | NMG | Wiesenbilder für zwei Alben | nmg-1-praxis-v1 | NMG.2.4.b | NMG.2.4.b |
| 1 | Medien und Informatik | Die Maus sucht den Käse | informatik-1-praxis-v1 | MI.2.2.a | MI.2.2.a |
| 1 | Musik | Die Grille im Gras | musik-1-praxis-v1 | MU.6.A.1.1a | MU.6.A.1.1a |
| 1 | Gestalten | Die Spur der Schlittschuhe | gestalten-1-praxis-v1 | BG.2.B.1.1a | BG.2.B.1.1a |
| 1 | Technik | Ein Schild für den Laden | technik-1-praxis-v1 | TTG.2.B.1.3a | TTG.2.B.1.3a |
| 1 | Sport | Zum Tor im Schnee | sport-1-praxis-v1 | BS.1.A.1.3c | BS.1.A.1.3c |
| 1 | Zusammenleben und Umwelt | Vorhang auf für drei Tiere | bne-1-praxis-v1 | NMG.10.1.a | NMG.10.1.a |
| 2 | Mathematik | Die Markenkasse | mathematik-2-praxis-v1 | MA.1.C.2.c | MA.1.C.2.c |
| 2 | Deutsch | Die Schachtel vom Basteltisch | deutsch-2-praxis-v1 | D.4.B.1.c | D.4.B.1.c |
| 2 | NMG | Eine weisse Spur | nmg-2-praxis-v1 | NMG.3.3.a | NMG.3.3.a |
| 2 | Medien und Informatik | Ein Stift mit Superkräften | informatik-2-praxis-v1 | MI.1.2.a | MI.1.2.a |
| 2 | Musik | Die Schritte der Maus | musik-2-praxis-v1 | MU.6.B.1.a | MU.6.B.1.a |
| 2 | Gestalten | Was steckt im Schnee? | gestalten-2-praxis-v1 | BG.3.B.1.2a | BG.3.B.1.2a |
| 2 | Technik | Das Versteck für den Papiermond | technik-2-praxis-v1 | TTG.2.B.1.3b | TTG.2.B.1.3b |
| 2 | Sport | Die Karten des Schattenpaars | sport-2-praxis-v1 | BS.4.A.1.a | BS.4.A.1.a |
| 2 | Zusammenleben und Umwelt | Ein Tisch für zwei Ideen | bne-2-praxis-v1 | NMG.10.1.c | NMG.10.1.c |
| 3 | Mathematik | Die beiden Fotowände | mathematik-3-praxis-v1 | MA.1.C.2.d | MA.1.C.2.d |
| 3 | Deutsch | Die Spur zum Walskelett | deutsch-3-praxis-v1 | D.4.D.1.c | D.4.D.1.c |
| 3 | Englisch | A kite in the sky | englisch-3-praxis-v1 | FS1E.3.B.1.a | – |
| 3 | Französisch | Le petit cirque | franzoesisch-3-praxis-v1 | – | FS1F.3.A.1.a |
| 3 | NMG | Spuren auf dem Pausenplatz | nmg-3-praxis-v1 | NMG.4.3.b | NMG.4.3.b |
| 3 | Medien und Informatik | Die Post fährt im Zickzack | informatik-3-praxis-v1 | MI.2.2.f | MI.2.2.f |
| 3 | Musik | Post von der Eule | musik-3-praxis-v1 | MU.6.B.1.d | MU.6.B.1.d |
| 3 | Gestalten | Zwei Blätter auf dem Teich | gestalten-3-praxis-v1 | BG.2.B.1.3b | BG.2.B.1.3b |
| 3 | Technik | Das Muster der Picknickdecke | technik-3-praxis-v1 | TTG.2.D.1.4b | TTG.2.D.1.4b |
| 3 | Sport | Der Sternenpass | sport-3-praxis-v1 | BS.4.B.1.4b | BS.4.B.1.4b |
| 3 | Zusammenleben und Umwelt | Die Karte mit der Papiereule | bne-3-praxis-v1 | Thema | Thema |
| 4 | Mathematik | Zwei Etappen | mathematik-4-praxis-v1 | MA.1.C.1.e | MA.1.C.1.e |
| 4 | Deutsch | An der Tür klingelt es | deutsch-4-praxis-v1 | D.6.A.2.f | D.6.A.2.f |
| 4 | Englisch | Seats for the puppet show | englisch-4-praxis-v1 | FS1E.1.A.1.b | – |
| 4 | Französisch | Les crayons du club | franzoesisch-4-praxis-v1 | – | FS1F.3.A.1.c |
| 4 | NMG | Kresse am Fenster | nmg-4-praxis-v1 | NMG.2.2.e | NMG.2.2.e |
| 4 | Medien und Informatik | Eine Fahne aus Kästchen | informatik-4-praxis-v1 | MI.2.1.b | MI.2.1.b |
| 4 | Musik | Der Takt der Druckerei | musik-4-praxis-v1 | MU.5.B.1.c | MU.5.B.1.c |
| 4 | Gestalten | Der Zug am Hügel | gestalten-4-praxis-v1 | BG.2.B.1.5b | BG.2.B.1.5b |
| 4 | Technik | Die Räder der Turmuhr | technik-4-praxis-v1 | TTG.2.B.1.4c | TTG.2.B.1.4c |
| 4 | Sport | Die freie Bahn für den Puck | sport-4-praxis-v1 | BS.4.B.1.4c | BS.4.B.1.4c |
| 4 | Zusammenleben und Umwelt | Das Bilderkino im Schulhaus | bne-4-praxis-v1 | NMG.10.1.f | NMG.10.1.f |
| 5 | Mathematik | Bunte Mosaike | mathematik-5-praxis-v1 | MA.1.C.2.g | MA.1.C.2.g |
| 5 | Deutsch | Lesenacht unter der Lupe | deutsch-5-praxis-v1 | D.2.B.1.e | D.2.B.1.e |
| 5 | Englisch | Find the penguins | englisch-5-praxis-v1 | FS1E.3.B.1.c | FS2E.3.B.1.c |
| 5 | Französisch | La répétition du chœur | franzoesisch-5-praxis-v1 | FS2F.1.A.1.b | FS1F.1.A.1.b |
| 5 | NMG | Der Bahnhof auf zwei Plänen | nmg-5-praxis-v1 | NMG.8.3.d | NMG.8.3.d |
| 5 | Medien und Informatik | Letzte freie Plätze | informatik-5-praxis-v1 | MI.2.2.d | MI.2.2.d |
| 5 | Musik | Die Pausenplatzband | musik-5-praxis-v1 | MU.2.A.1.e | MU.2.A.1.e |
| 5 | Gestalten | Nachts im Aquarium | gestalten-5-praxis-v1 | BG.3.B.1.1b | BG.3.B.1.1b |
| 5 | Technik | Zwei Fahnen mit Sternschnuppen | technik-5-praxis-v1 | TTG.2.A.3.b | TTG.2.A.3.b |
| 5 | Sport | Ein Schritt aus der Deckung | sport-5-praxis-v1 | BS.4.B.1.4c | BS.4.B.1.4c |
| 5 | Zusammenleben und Umwelt | Die Klassenhefte | bne-5-praxis-v1 | NMG.6.5.g | NMG.6.5.g |
| 6 | Mathematik | Wie lange dauert die Runde? | mathematik-6-praxis-v1 | MA.3.C.1.f | MA.3.C.1.f |
| 6 | Deutsch | Eine Sendung für die Pause | deutsch-6-praxis-v1 | D.4.E.1.d | D.4.E.1.d |
| 6 | Englisch | The film starts earlier | englisch-6-praxis-v1 | FS1E.1.A.1.c | FS2E.1.A.1.c |
| 6 | Französisch | Un match au parc | franzoesisch-6-praxis-v1 | FS2F.3.A.1.b | FS1F.3.A.1.b |
| 6 | NMG | Die kalten Märzmorgen | nmg-6-praxis-v1 | NMG.4.4.1e | NMG.4.4.1e |
| 6 | Medien und Informatik | Was sagt das Ferienheft? | informatik-6-praxis-v1 | MI.1.2.e | MI.1.2.e |
| 6 | Musik | Ein Motiv auf zwei Wegen | musik-6-praxis-v1 | MU.2.A.1.d | MU.2.A.1.d |
| 6 | Gestalten | Das Schild am Schulgarten | gestalten-6-praxis-v1 | BG.2.A.2.2b | BG.2.A.2.2b |
| 6 | Technik | Der Deckel der Spielschachtel | technik-6-praxis-v1 | TTG.3.B.1.a | TTG.3.B.1.a |
| 6 | Sport | Vier Pässe vor dem Ziel | sport-6-praxis-v1 | BS.4.B.1.4c | BS.4.B.1.4c |
| 6 | Zusammenleben und Umwelt | Zwei Seiten für die Schulzeitung | bne-6-praxis-v1 | NMG.10.1.e | NMG.10.1.e |
| 1 | Mathematik | Das volle Punkteheft | mathematik-1-zug-v1 | MA.1.A.3.b | MA.1.A.3.b |
| 5 | Mathematik | Rahmen aus Schnur | mathematik-5-garten-v1 | MA.2.B.2.d | MA.2.B.2.d |

## Abgleich der Auftragskennungen am 28. Dezember 2026

Die [Einzelübersicht](auftragsabgleich-9c62e00.json) für [9c62e00](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9c62e00584de418a39fae0d0fd03484315e19a24) vergleicht die 64 Jahresaufträge mit den 58 Fachanwendungen und den sechs fachübergreifenden Kapitelaufgaben. Zu jeder Kennung gibt es genau eine Entsprechung. Die Übersicht nennt den Bezug der Kapitelaufgabe. Die fachliche Eignung für den Jahresauftrag bleibt gesondert zu prüfen.

| Klasse | 1 | 2 | 3 | 4 | 5 | 6 | Gesamt |
|---|---:|---:|---:|---:|---:|---:|---:|
| Luzern | 10 | 9 | 10 | 10 | 12 | 11 | 62 |
| Deutschsprachiges Bern | 10 | 9 | 10 | 10 | 12 | 11 | 62 |

Jeder Kanton hat 60 Fach- und Klassenkombinationen. In den Klassen 3 und 4 wird jeweils nur die erste Fremdsprache angeboten. Für die Papiereule in Klasse 3 ist das Kapitel ausschliesslich über das Thema Bildung für Nachhaltige Entwicklung verknüpft. Im Register wird dafür kein Stufencode ergänzt. Fünf andere fachübergreifende Kapitel nennen zusätzlich einen Teilbezug zu Natur, Mensch, Gesellschaft. Alle tatsächlich angegebenen Stufencodes sind im Register des jeweiligen Kantons enthalten.

Der Abgleich umfasst ausserdem die [25 Ersatzkarten](ersatz-v2.md). Jede alte Kennung hat genau einen Nachfolger. Bei jeder neuen Karte sind Mitmachen und der eigene Versuch als getrennte Varianten eingetragen. Die 50 Varianten erhöhen die Zahl der Karten nicht.

## Pläne zu Natur, Mensch, Gesellschaft

In der 3. Klasse zeigen die zwei Skizzen denselben Korb. Die Schatten reichen vom Fuss vier Felder nach Westen und zwei nach Osten. Beim Busch nennt der zweite Hinweis nur den Wechsel der Richtung. Es gibt keinen erfundenen zweiten Messwert.

In der 5. Klasse liegen die Gleise in beiden Plänen zwischen dem nördlichen und dem südlichen Bereich. Beim Vergleich der Dorfpläne hat jede Bibliothek zwei Reihen mit vier Kästchen. Die Deutung muss das Kind selbst finden.

Die [acht Darstellungen](../../produkt/Packages/Sources/TaskEngine/Jahresplan.swift) tragen Beschreibungen für VoiceOver und die Vorlesefunktion. [Vier Paketprüfungen](../../produkt/Packages/Tests/TaskEngineTests/JahresplanTests.swift) vergleichen Aufgabentext, Planwerte, Zuordnung und Vorlesetext. [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52353852019/job/161928119529). Auf dem Gerät bleiben Anordnung, Vergrösserung und Aussprache zu prüfen.
