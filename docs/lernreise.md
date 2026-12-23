# Lernreise auf dem iPad

Stand 23. Dezember 2026. Entwicklungszweig [feat/chnobel-lernwege-18](https://github.com/mrdevn4ever-sys/learning-game-m/tree/feat/chnobel-lernwege-18). Es gibt keine interne TestFlight-Freigabe. Alle beschriebenen Versuche verwenden künstliche Bildprofile.

## Eine Runde ausprobieren

1. Starte das [Reiseheft](../produkt/App/README.md), wähle den Fuchs und öffne **Lernreise**. Die Wahl zwischen Zug und Schiff ändert die angebotenen Fächer nicht.
2. Mit einem neuen Profil in Luzern und der 1. Klasse beginnt Mathematik bei «6 + 4 = ?». Wähle eine Antwort und ändere sie noch einmal. Erst **Auswahl prüfen** übernimmt sie in den Bericht. Die Tasten 1, 2 und 3 wählen die Optionen, die Eingabetaste bestätigt.
3. Öffne den Tipp und verlasse die Lernreise vor der Abgabe. **Weiterlernen** soll dieselbe Frage, den Tipp und die unbestätigte Wahl wieder zeigen. Pausiere eine weitere Runde. Die drei jüngsten Pausen erscheinen oben, weitere sind über Kanton, Klasse und Fach erreichbar.
4. In der 3. Klasse erscheint für Luzern Englisch und für Bern Französisch. Ab Klasse 5 sind beide Sprachen verfügbar. Ein Wechsel erhält die früheren Einträge mit dem ursprünglichen Kanton.
5. **Wiederholen** bietet bis zu drei passende Karten der gewählten Klasse an. Entscheidend ist die jüngste Abgabe pro Karte. Eine passende Antwort ohne Tipp entfernt sie aus der Merkliste. Das ist keine Messung des langfristigen Behaltens.

## Inhalt und Grenzen

Die [Kartenliste](../produkt/inhalte/lernreise/karten-v1.json) enthält 168 eigene Aufgaben. Pro verfügbarer Fach- und Klassenkombination ausserhalb Mathematik gibt es drei Karten. Bei weiteren Runden ändern sich die Reihenfolge und die Anordnung der Antworten. Praktisches Tun, freies Sprechen, eigenes Gestalten, Lesen ohne Hilfe und selbst entwickelte Lösungen lassen sich aus einer Auswahl allein nicht ableiten.

Der [offene Lehrplanabgleich](lehrplan/lernreise-v1.json) führt jede dieser Karten mit einer fachlichen Begründung und einer Grenze auf. Die Quellen enthalten Ausgabe und Abrufdatum für [Luzern](https://lu.lehrplan.ch/downloads.php) und [Bern](https://be.lehrplan.ch/downloads.php). Die Angaben ohne Stufenbuchstaben sind Suchhilfen. Das Inventar lässt den Freigabestatus jeder Karte ausdrücklich offen.

| Zuordnung | Luzern | Bern |
|---|---:|---:|
| Thematischer Teilbezug, teils bis zur Kompetenzstufe | 119 | 119 |
| Noch keine belastbare Zuordnung | 25 | 25 |
| Bildung für nachhaltige Entwicklung als Querschnitt | 18 | 18 |
| Im Profil für die betreffende Klasse nicht angeboten | 6 | 6 |
| Alle festen Karten | 168 | 168 |

[Mathematik](../produkt/inhalte/lernreise/mathe-v1.json) verwendet 16 Aufgabenfamilien im Generator. Neue reguläre Runden nutzen davon 15. Prozentualer Rabatt bleibt früheren Spielständen vorbehalten. Uhr, Umfang, Fläche, Bruchteil und Ausgleich kommen frühestens ab Klasse 5 vor. Die altersbezogene Auswahl ist eine Empfehlung der Entwicklung. Der Abgleich deckt auch den getrennten Leitfall 8 + 7 ab. Die Vorschau im Schreibblatt übernimmt keine Ziffer als automatisch benotete Antwort.

Der [Datenfluss](datenschutz/lernreise.md) beschreibt die getrennten Bildprofile, Gerätecodeabfrage, den Umfang der Berichte und die Grenzen der Löschung. Im Journal stehen auch Zwischenwahlen. Ein Bericht enthält nur bestätigte Antworten. Das Löschen einer Lernreise entfernt keine übrigen Heftseiten oder bereits gesicherten Dateien.

## Aktueller Stand der Sprachausgabe

Der [Produktstand f8da2cd](https://github.com/mrdevn4ever-sys/learning-game-m/commit/f8da2cd39f6c0fc78df2c2d6906dd36013bf1463) passt die Sprachausgabe der Lesekarte und der Lernreise an. Der Sprachdienst benutzt eine separate, durch das System verwaltete Audiositzung. Er behält die installierte Stimme für Wiederholungen und beendet nur aktive Sprachausgaben. Die App führt die Aufträge ausserhalb der Oberfläche aus. Es gibt keine neuen Audioaufnahmen.

Das [Inventar für Stand 21](../steuerung/werkzeuge/lernreise/stand-21.json) hat gegenüber Stand 20 dieselben 547 Testdefinitionen. Alle 104 statischen Prüfungen, die zwölf offenen Inventar- und Quellenproben und die [479 Pakettests unter Xcode](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51356497446/job/158665340688) bestanden. Die gebundene Phase-0-Reihe meldete erneut 551 bestandene Fälle und dieselben drei Fehler aus 554 ausgeführten Fällen. Die Einzelprobe des Sprachdienstes prüft Wiederholung, Abbruch, Ende, Stimmenwechsel und fehlende Stimme mit einer Attrappe. Sie prüft keine Audioqualität. Im [neuen iPad-Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51356497446/job/158665341311) wurden alle 68 erwarteten Testfälle namentlich zugeordnet. Alle 35 Speicher- und 33 Bedienungstests bestanden. Es gab keine übersprungenen oder erwarteten Fehler. Der unsignierte Release-Build für den Simulator und der abschliessende Abgleich der Quellen bestanden ebenfalls. Der geprüfte Git-Baum unter `produkt/` ist `fe27db4fd4c841464e5679f0933014dd80255aa4`.

**Der iPad-Job bleibt rot.** Nach erfolgreichem Identitätsabgleich meldete die Prüfung eine Prioritätswarnung bei `ReiseheftUITests/testReadingHintCanBeRepeatedOrReadWithoutAVoice()`. Der Test hat «Tipp hören» tatsächlich zweimal betätigt. Beim Fingerstrich und bei den drei neuen Lernreiseprüfungen wurde keine Laufzeitwarnung gemeldet. Die geänderte Audioverwaltung beseitigte die Warnung beim Lesetipp nicht. Die öffentlichen Protokolle benennen den Fall und die Warnungskategorie, enthalten aber keinen Aufrufstapel für die wartenden Threads. Die konkrete Ursache ist offen.

Für die Diagnose denselben Lesetipp bei installierter deutscher Stimme wiederholt starten, das Warteverhalten einschliesslich Abbruch im Thread Performance Checker aufzeichnen und die beteiligten Aufrufstapel auf dem Simulator und einem iPad vergleichen. Den Warnungsprüfer aktiv lassen. Zwei weitere Compilerwarnungen betreffen nachträglich veränderte Testvariablen in `RepairSessionTests` und `Phase0StoreTests`. Sie gehören zu den bestehenden gebundenen Testdefinitionen. Die Warnung beim Lesetipp ist eine separate Laufzeitmeldung.

## Entwicklungstests vor der Anpassung der Sprachsitzung

Geprüfter Produktstand [2862756](https://github.com/mrdevn4ever-sys/learning-game-m/commit/2862756d6580184964632a054957bf9464eb459f), Git-Baum unter `produkt/` gleich `c74a5d5e793df12ea3348cd0eddac25310375b39`. Die [Inventarliste](../steuerung/werkzeuge/lernreise/stand-20.json) enthält 547 Swift-Testidentitäten, darunter 35 Speicher- und 33 Oberflächentests. Die 521 Definitionen des unmittelbaren Vorgängers 1ce15ff blieben erhalten. Gegenüber dem historischen Stand b8580c2 sind drei Definitionen bereits im Vorgänger unterschiedlich. Die Inventarliste erteilt keine Freigabe.

| Prüfung | Ergebnis und Reichweite |
|---|---|
| Swift-Pakete unter Linux, Swift 6.3.1 | 479 von 479 bestanden. Testnamen und Menge mit den XML-Berichten abgeglichen. |
| [Swift-Pakete auf dem Mac](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51344098178/job/158622620659), Xcode 26.3, Swift 6.2.4 | 479 von 479 bestanden, einschliesslich Identitätsabgleich. |
| [iPad-Simulator und Release-Konfiguration](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51344098178/job/158622620296) | 68 von 68 bestanden und namentlich geprüft. 35 Speicherfälle, 33 Bedienfälle, keine Auslassungen. Unsignierter Simulator-Release-Build und abschliessender Quellabgleich bestanden. Der Bericht sperrt wegen einer Laufzeitwarnung bei der Wiederholung des gesprochenen Tipps im Test `testReadingHintCanBeRepeatedOrReadWithoutAVoice`. Die genaue Warnungskategorie wurde in dieser Probe nicht protokolliert. |
| Quellprüfung | Xcode-Projekt und Schema reproduzierbar. 70 Swift-Dateien syntaktisch geprüft. Alle 104 lokalen statischen Tests bestanden. |
| Referenzprüfungen mit Python 3.14.11 | 232 und 424 Fälle bestanden. Die 52 historischen Selbsttests liefen separat auf ihrem ursprünglichen Stand 48db40f. |
| Linux-Vergleich der Referenzausgaben mit Swift | 239 Vektoren, 110 Fälle und 16 vorgemerkte Enthaltungen ohne unerwartete Abweichung. Der dokumentierte D08-Sonderfall bleibt erhalten. Diese Entwicklungsprobe umfasst keinen Apple-Nachweis. |
| Kartentest | 168 Einträge mit dem aus Swift exportierten Bestand abgeglichen, zehn absichtlich fehlerhafte Varianten erkannt. Die fachliche Zweitsichtung war für sechs Karten nicht blind. |
| Mathematik | Je eine Million Startwerte für jede der sechs Klassen unabhängig aus den sichtbaren Zahlen nachgerechnet. Auch Lösung, Wertebereiche und Einheiten wurden geprüft. Ein Startwert ist keine eigenständige redaktionelle Aufgabe. Der Lauf erfolgte auf ecfb7df. Generator, Kartenformat und Gegenrechnung sind in 2862756 bytegleich. |
| Spielstände | Eine ältere Fassung b752cc5 schrieb 1’579 Schritte aus 120 ganzen Runden sowie einer pausierten und einer offenen Runde. Die neuere Fassung las alle 360 Antworten. Die 207’422 Vergleichsbytes mit Bericht, Karten, Reihenfolge und Lösungen stimmten überein. Danach zwei weitere Antworten bestätigt, erneut geladen und das Testjournal gelöscht. Der Linux-Test verwendet eine Ersatzprüfsumme und prüft keinen iOS-Dateischutz. |
| Gebundene Phase-0-Prüfung | 551 von 554 bestanden, drei Fehler, keine Auslassungen. Der zusätzliche formale Abgleich der statischen Tests lehnt die veränderte Dateiliste ab. |

Der frühere [Klassenlauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51342154106) prüft nur [ecfb7df](../steuerung/werkzeuge/lernreise/stand-19.json) mit 476 bestandenen Pakettests. Dieser Lauf überschritt das Zeitlimit im Simulator nach 35 bestandenen Speicher- und 30 bestandenen Bedienfällen. Die Auswertung erhielt keinen vollständigen Bericht. Der anschliessende Release-Build wurde beim Erreichen der Jobgrenze abgebrochen. Ein älterer [Versuch unter Xcode 27](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/51340981506) erhielt keinen Mac und endete ohne ausgeführten Schritt.

## Prüfungen wiederholen

Die Beispiele starten im Repository-Stamm mit vollständiger Git-Historie, Swift 6 und einer externen Python-3.14-Umgebung mit den [Prüfabhängigkeiten](../produkt/werkzeuge/ci/phase0-requirements.txt). Die [Bauanleitung](../produkt/App/README.md) enthält die Simulatorbefehle. Verwende einen neuen temporären Ordner für die Ausgaben.

```bash
export CHNOBEL_RUNTIME="$(mktemp -d)"
export PYTHONDONTWRITEBYTECODE=1
swift test --package-path produkt/Packages \
  --scratch-path "$CHNOBEL_RUNTIME/build" --cache-path "$CHNOBEL_RUNTIME/cache" \
  --parallel --num-workers 1 --xunit-output "$CHNOBEL_RUNTIME/swift.xml"
python produkt/App/Tools/generate_project.py --check
python produkt/App/Tools/verify_static.py --swift-parser
python -m unittest discover -s produkt/App/Tools
python -m unittest discover -s produkt/werkzeuge/referenz/tests
python -m unittest discover -s produkt/werkzeuge/referenz_phase0/tests
python produkt/werkzeuge/lernreise/inventar.py --check
python produkt/werkzeuge/lernreise/inventar.py --self-test
bash produkt/werkzeuge/reisemath/million.sh
python -m unittest discover -s steuerung/werkzeuge/lernreise
python steuerung/werkzeuge/lernreise/stimmprobe.py
python steuerung/werkzeuge/lernreise/uebergang.py
python steuerung/werkzeuge/lernreise/vergleich.py \
  2862756d6580184964632a054957bf9464eb459f \
  --prüfen steuerung/werkzeuge/lernreise/stand-20.json
```

Die getrennte Prüfreihe für Phase 0 verlangt einen sauberen Checkout des geprüften Commits und ein frisches externes Ausgabeverzeichnis. Die formalen Sperren sind erwartbar und bleiben Fehler. Die historische Testreihe benötigt ihren eigenen Quellstand. Die Wiederherstellung läuft ausschliesslich in der dafür vorgesehenen Windows-Umgebung.

```bash
export EXPECTED_SOURCE_SHA=2862756d6580184964632a054957bf9464eb459f
python -B produkt/werkzeuge/ci/phase0_preflight.py --suite phase0-ci \
  --output "$CHNOBEL_RUNTIME/phase0-ci.json"
```

## Vor der Freigabe

- Zwei Prüfungen beanstanden den gegenüber dem alten Vertrag geänderten Baum `produkt/App`. Eine dritte beanstandet den nicht vollständig durch den alten Vertrag gedeckten Änderungsumfang. Die statische Registry erwartet 102 Tests und kennt die beiden zusätzlichen Icon-Tests nicht. Es braucht eine neue, unabhängig bestätigte Zuordnung der Quellen und eine vollständige Prüfung desselben Kandidaten gemäss [ADR 0011](adr/0011-externe-revisionsbindung.md). Der alte Vertrag bleibt erhalten.
- Es fehlen unter anderem vollständige Lehrplanabdeckung, praktische und alternative Lernwege mit Gegenproben, Handschriftabnahme, Nachweise für die Barrierefreiheit, geschützte Zeitlimiten, profilweite Löschung sowie der Datenschutz- und Rechteabschluss. Der [Gerätetestplan](lehrplan/geraetecheck.md) hält noch ausstehende Prüfungen fest.
- Ein Simulatorlauf ersetzt weder den geschützten unabhängigen Prüfbereich noch den Betrieb auf einem echten iPad. Die gesicherte Apple-Signierung und der interne TestFlight-Weg sind offen. Keine Einladungen, Verteilung oder Veröffentlichung.
