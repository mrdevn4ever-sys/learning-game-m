# Vom Wort zum eigenen Satz

[Version af94d4f](https://github.com/mrdevn4ever-sys/learning-game-m/commit/af94d4f2c667b8fef802a569e3bb1d753fa5fdea) · [248 Übungen und Fundstellen](lueckensaetze.tsv) · [50 weitere Formulierungen](../../produkt/inhalte/lernreise/lueckenvarianten-v1.json) · [Paketlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52326606941/job/161834633870) · [Quellenkontrolle](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52327761687/job/161838594104) · [Prüfungen](abnahme.md)

In der Lernreise die Klasse und den Kanton einstellen. Unter «Englisch entdecken» oder «Französisch entdecken» die Seite «Mein Wortschatz» öffnen. Zur Wahl stehen Verstehen und Selbst schreiben. Beide Richtungen haben eigene Termine. Die erste Fremdsprache in der 3. Klasse ist in Luzern Englisch, im deutschsprachigen Bern Französisch. Ab der 5. Klasse stehen beide zur Verfügung.

## Beispiel für die 3. Klasse in Luzern

1. Auf der Karte steht **touch**. Ein Kind tippt «beruhren» ein. Der erste Vergleich lenkt den Blick auf Wort 1, Zeichen 4. Dort steht im Beispiel «ü».
2. Über «Ausdruck noch einmal schreiben» kann das Kind den Ausdruck aus dem Kopf eingeben. Die bisherige Lösung ist verdeckt. Eine gelungene Korrektur verändert den ersten Vergleich und den Wiederholungstermin im Heft nicht.
3. Über «In einem neuen Satz üben» erscheint die Aufforderung «Berühre deine Nase!» mit dem englischen Lückensatz «____ your nose!». Beim Einsetzen von «touch» verweist die App auf die Grossschreibung am Satzanfang. Eine erste Hilfe erklärt den Auftrag. Die zweite nennt die Wortzahl und den Anfangsbuchstaben. Wer den ganzen Beispielsatz eingibt, wird gebeten, nur den fehlenden Teil einzusetzen.
4. Nach «Touch» oder dem ausdrücklichen Nachschauen erscheint «Touch your nose!». Der Satz kann bei vorhandener Stimme vorgelesen werden. Über «Zum Satzpaar» geht es zu einer Frage über die Zehen und einer Bitte mit einem blauen Stern. Bei einem begonnenen Paar öffnet sich der zweite Satz.

## Wenn mehrere Formulierungen passen

Bei «I took your coat ____» führen sowohl «by mistake» als auch «by accident» zu einem fest hinterlegten Beispiel. Bei der zweiten Fassung sieht das Kind beide vollständigen Sätze und eine Erklärung. Es kann beide getrennt anhören. Für den französischen Satz über den Spielzeugtausch gibt es «on échange les jouets» und «nous échangeons les jouets». Der Vergleich zeigt das zusätzliche e nach dem g.

Bei 28 Zusatzformen ändert sich die Anzahl der Wörter und bei 21 das erste Zeichen. Bei 37 der 50 zweiten Möglichkeiten ändert sich mindestens eines von beiden. So passen «next to» und «beside» in die Lücke zwischen Bäckerei und Schule. Die beiden Tipps nennen deshalb die Wortkarte als Bezug. Auch nach dem Öffnen beider Hilfen kann das Kind die zweite Formulierung verwenden.

Die Zusatzform gilt nur beim jeweiligen Lückensatz. Beim Üben der genauen Kartenform bleibt die ursprüngliche Vorgabe erhalten. Für einen unbekannten Ausdruck gibt es einen Hinweis zum Wortlaut und die Möglichkeit zum Ändern. Die App entscheidet in diesem Fall nicht, ob die Übersetzung inhaltlich falsch ist.

## Welche Daten bleiben?

Die Ansicht prüft beim Wort und beim Satz, ob der richtige Eintrag im Journal angekommen ist. Sie vergleicht Position, Inhalt, Kanton und Klasse. Für einen Satz zählen auch der Code, die Nummer und der zugehörige Versuch. Ein früherer gleichlautender Eintrag genügt nicht. Die zusätzliche Übung speichert keine neue Antwort im Reisejournal, ändert keinen Termin und schreibt keine freien Texte in den Elternbericht. Das Vorlesen beschränkt sich auf hinterlegte Texte. Einzelheiten stehen im [Datenfluss](../datenschutz/lernreise.md).

## Wie die Beispiele geprüft wurden

Alle 248 Karten haben je zwei [Satzbauaufgaben](satzbau.md) und eine neue Anwendung mit Lücke. Das ergibt 744 verschiedene Ausgangssätze. Für 50 Lücken ist eine zweite Fassung hinterlegt, zusammen 794 verschiedene Beispielsätze. Die [Quellenzuordnung](lueckensaetze.tsv) gilt für die zugrunde liegende Station. Die zusätzlichen Sätze sind eigene Lerntexte.

Drei getrennte Bearbeitungen auf [8ed4869](https://github.com/mrdevn4ever-sys/learning-game-m/commit/8ed48692f04d0b6f6ac9e98d3d4e42e9e383d562) sahen je 83, 83 und 82 der Lücken, Übersetzungen und Tipps. Die Wendungen der Karten und der Lösungsschlüssel blieben ausgeblendet. Die [Auswertung](wortlaut-8ed4869.tsv) hält die tatsächlich vorgelegten Zeilen fest. Nach Vereinheitlichung von Apostrophen und Abständen stimmten 237 Antworten mit dem Wortlaut überein. Die übrigen elf führten zur Aufnahme von Alternativen. Vier Vorgaben wurden sprachlich präzisiert. Bei vier weiteren Tipps wurde der Bezug zur Wortkarte deutlicher gemacht. Die Tabelle kennzeichnet diese Änderungen.

Die [Pakettests](../../produkt/Packages/Tests/TaskEngineTests/LueckensatzTests.swift) spielen diese bekannten Eingaben wieder ein. Bei den 50 weiteren Wendungen prüfen sie ausserdem 12’350 Zuordnungen zu jeweils anderen Lücken und 200 veränderte Eingaben. Eine zweite Fassung darf nur in ihrem Satz erkannt werden. Die [Inhaltstests](../../produkt/werkzeuge/lernreise/test_lueckensaetze.py) vergleichen unter anderem Katalog, Einbettung, Sprachprofile, Wortlaut und unterschiedliche Kontexte. Der [Quellenabgleich](../../steuerung/werkzeuge/lernreise/lueckensaetze.py) prüft Zuordnung und Protokoll erneut.

Die Eingaben sind nach der Erweiterung bekannt. Daraus folgt keine Trefferquote für neue Formulierungen und keine Aussage zur Wirkung bei Kindern. Offen bleiben die [Bedienfälle auf dem iPad](geraetecheck.md), die unabhängige fachliche Prüfung und die Freigabe.
