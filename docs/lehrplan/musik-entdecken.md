# Musik hören und gestalten

In der **Lernreise** eine Klasse wählen und **Musik hören und gestalten** öffnen. Oben stehen die [Pulswerkstatt](praxis.md) zum Klopfen sowie die Musikwörter. Zu jeder Station gehören ein kurzer Lerntext, ein praktischer Auftrag, drei Hilfen, ein Klangraster, eine eigene Kontrollfrage und eine zweite Anwendung mit Beispiel. Der praktische Auftrag kann mit anderen Kindern, Instrumenten oder Hörbeispielen der Lehrperson arbeiten. Die acht erzeugten Schläge bilden dafür einen Ausgangspunkt.

## Vier Schläge genau vergleichen

Die [128 Musikblätter nach Klasse](musikblaetter.md) enthalten die Vorlagen, Aufgaben und Kurzvergleiche auch zum Lesen auf Papier.

Öffne nach dem Nachbauen den [Hördetektiv](klangvergleich.md). Höre beide kurzen Folgen oder lass dir die Plätze anzeigen. Zähle in jeder Folge von eins bis vier. Wo hörst oder siehst du den ersten Unterschied? Wenn du eine verschobene Pause am zweiten Platz erkennst, schau auch einen Platz zurück. In der zweiten Hälfte fängst du wieder bei eins an. Die freiwillige Frage verändert deinen Lernstand nicht.

Bei **Acht kleine Schritte** zeigen die Balken unter den Noten, wie lange du weiterzählst. Klatsche nur am Anfang einer Note. Bei **Die Sprache der zwei Felder** darf dein «ta» auch dann noch klingen, wenn die App schon still ist.

## Ein Beispiel für die erste Klasse

Bei **Ruf über den Bach** hört die Gruppe C, E, eine Pause, D, C, E und zwei Pausen. Ein Kind singt den Ruf vor. Ein anderes antwortet und lässt an denselben Stellen Platz. Danach wechseln die Rollen. Ob die Stimme die Töne getroffen hat, besprechen die Kinder miteinander. Im Raster kann jedes Kind die Vorlage aufschreiben und eine eigene Fassung erfinden.

1. Die Vorlage mit 80 Schlägen pro Minute abspielen. A und B haben beide 120 Schläge pro Minute. In einer der schnelleren Folgen tauschen genau eine Pause und ein Nachbarton ihre Plätze. Die Reihenfolge der klingenden Töne bleibt gleich.
2. Die Folge mit gleich liegenden Pausen wählen. Bei Bedarf alle drei als Zeichen öffnen. Jede Reihe hat vier Schläge. Der Strich steht für eine Pause, der Punkt im eigenen Raster für einen noch leeren Platz.
3. Die acht Felder selbst füllen. Das Raster kann in beiden Tempi abgespielt werden. Fehlt bei Schlag drei die Pause, gibt es einen Hinweis genau dort. Erst wenn alle Einsätze stimmen, zeigt die Rückmeldung die Richtung des ersten abweichenden Tons.
4. Verbessern oder eine Variante gestalten. Zum Beispiel den ersten Ton durch G ersetzen, alle Pausen behalten und die Veränderung hören. Eine freie Variante bekommt keine Richtig-oder-falsch-Wertung. Nach der Kontrollfrage ist die übernommene Variante unter **Meine Musik** im selben Profil, Kanton und in derselben Klasse abrufbar.
5. Wer die Rasteraufgabe auslässt, kann die Frage zum Thema trotzdem bearbeiten. Bei ausgelassenem Raster, abweichender Rhythmuswahl, abweichendem ersten oder letzten Raster, fachlicher Hilfe oder falscher Kontrollantwort wird die Station nach einem Tag erneut angeboten. Sonst nach drei Tagen. Die Zeichenansicht ist eine Zugangsmöglichkeit und wird separat ausgewiesen.

## Lehrplanbezug

| Bereich | Klasse 1 | Klasse 2 | Klasse 3 | Klasse 4 | Klasse 5 | Klasse 6 | Neu |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Singen und Sprechen](../../produkt/inhalte/lernreise/musik-01-v1.json) | 7 | 7 | 5 | 5 | 4 | 3 | 31 |
| [Hören und sich orientieren](../../produkt/inhalte/lernreise/musik-02-v1.json) | 4 | 3 | 2 | 3 | 1 | 2 | 15 |
| [Bewegen und Tanzen](../../produkt/inhalte/lernreise/musik-03-v1.json) | 5 | 6 | 3 | 3 | 2 | 1 | 20 |
| [Musizieren](../../produkt/inhalte/lernreise/musik-04-v1.json) | 4 | 4 | 3 | 3 | 4 | 4 | 22 |
| [Musik gestalten](../../produkt/inhalte/lernreise/musik-05-v1.json) | 2 | 3 | 1 | 1 | 2 | 2 | 11 |
| [Musik verstehen](../../produkt/inhalte/lernreise/musik-06-v1.json) | 2 | 2 | 2 | 2 | 1 | 2 | 11 |
| **Zusammen** | **24** | **25** | **16** | **17** | **14** | **14** | **110** |

Die Stufencodes stammen aus den [Luzerner](https://lu.lehrplan.ch/container/LU_DE_Fachbereich_MU.pdf) und [Berner](https://be.lehrplan.ch/container/BE_DE_Fachbereich_MU.pdf) Fachbereichsplänen. Die [Quellenzeilen](primarstufe/musik.json) führen zu den Seiten 10 bis 27. Die Klasse ist eine redaktionelle Wahl innerhalb der zulässigen Stufen. Die 110 neuen Zuordnungen und die 18 schon vorhandenen Bezüge ergeben 128 verschiedene Stufencodes pro Profil. Der [Abgleich](abdeckung.md) zählt jeden Code einmal.

## Was die App prüfen kann

- Die [Klanglogik](../../produkt/Packages/Sources/TaskEngine/Klangraster.swift) trennt Startbestätigungen, Öffnen der Zeichen, Rhythmuswahl, ersten und letzten Rastervergleich, Hilfen und freie Variante. Ein gestarteter Ton kann ungehört bleiben. Die zwei vorgegebenen Tempi beziehen sich auf die Wiedergabe. Hören, eigenes Tempo, Singen, Zusammenspiel, Bewegung und Aufführung bleiben ungeprüft. Bei der [Pulswerkstatt](../../produkt/Packages/Sources/TaskEngine/Pulswerkstatt.swift) werden Tippabstände, Herkunft und Tempo separat verglichen.
- Die [Inhaltsprüfung](../../produkt/werkzeuge/lernreise/musikstationen.py) kontrolliert beide Lehrplanfassungen, Stränge, Klassen, Tonfolgen, 222 weitere kurze Antwortformen, 102 verschiedene Stichwörter und die eingebetteten Texte. 38 verschiedene [ergänzende Fachquellen](../../produkt/inhalte/lernreise/musik-quellen-v1.json) sind 50 Stationen zugeordnet.
- 30 Fragen oder Antwortpaare unterscheiden sich von der ersten Prüffassung. Die geltenden Fragen wurden getrennt ohne sichtbaren Schlüssel beantwortet. Alle 110 Antworten stimmen überein. Der [Vergleich](../../steuerung/werkzeuge/lernreise/musikvergleich.py) erkennt alle 110 einzelnen Schlüsselvertauschungen. Das ist eine maschinelle Gegenprobe.
- Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/MusikstationTests.swift) untersuchen unter anderem die tatsächlichen PCM-Daten, fünf Frequenzen, Pausen, alle 110 Gegenmuster in beiden Reihenfolgen, Profilwechsel, verworfene Entwürfe und Archivzugriff. Die [iPad-Fälle](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) prüfen Wiedergabe oder Zeichen, Auslassen und Wiederaufnahme bis zur archivierten Variante.
- [Datenschutz](../datenschutz/lernreise.md), [Rechte](../rechteverzeichnis.md) und [Abnahme](abnahme.md) unterscheiden den Entwicklungsstand von der noch offenen unabhängigen Prüfung in Schule und Gerätebetrieb.
