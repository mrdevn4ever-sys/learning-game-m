# Kleine Leseabschnitte und die richtige Antwort im Rückblick

App [a24b1c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) · Paketprüfung für [4aef1fa](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4aef1fae7460a877a747059bc8f30f885690821e) · Prüfwerkzeuge [fe0b9d2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/fe0b9d2676036ce3bde6e2f09f36b9af8e27b109) · [Abnahme](abnahme.md)

## Vom Lesetext zur eigenen Antwort

Ein Kind liest «Mia malt. Ueli singt.» und möchte erst den Satz, dann die Frage hören. In der Deutschlektion kann es beide Teile einzeln aufrufen. Ein Zitat im Auftrag bleibt dort stehen, etwa bei der Aufforderung, «eben» zu ersetzen. Der [Abgleich aller 680 Wahlfragen](../../produkt/Packages/Tests/TaskEngineTests/LektionsheftTests.swift) prüft 19 Einstiege und 11 Anschlussfragen der Klassen 1 bis 6 mit getrenntem Text. Beim Zusammensetzen muss der genaue Wortlaut wieder entstehen. 650 Fragen bleiben in einem Stück.

Im [Lesefenster](../../produkt/App/Chnobel/Views/LernmaterialView.swift) lässt sich ein langer Abschnitt nochmals aufteilen. Das Ziel sind höchstens vier Wörter. Zusammengehörige Mengen wie «2 kg 400 g» oder «6 Franken 50 Rappen» und Rechenausdrücke dürfen länger sein. Die [Abschnittstests](../../produkt/Packages/Tests/TaskEngineTests/LesestreifenTests.swift) prüfen unter anderem den Wechsel zwischen beiden Längen. Das Fenster zeigt jeweils den Abschnitt, der die gewählte Stelle enthält.

Die Ansicht behält Position, Schriftgrösse sowie Wort- und Zeilenabstand beim Schliessen und erneuten Öffnen innerhalb derselben Aufgabe. Bei anderem Text, Fach oder Ort wird die Auswahl zurückgesetzt. Sie enthält weder eine Textkopie noch ein neues gespeichertes Profilfeld. Das Lesefenster ist auch in Leseprobe, Lesespur und beim Rückblick erreichbar. Pfeiltasten mit Befehlstaste wechseln die Stelle. Die Abbruchtaste schliesst das Fenster. VoiceOver kann den Abschnitt über eine anpassbare Aktion wechseln.

## Was ein Vorlesewunsch aussagt

Nach der Abgabe kann beim gleichen Antwortplatz in der ersten Runde «Beide» und in der nächsten «Mia» stehen. Der Rückblick bezieht sich auf die ursprüngliche Reihenfolge der jeweiligen Karte und die tatsächlich angefragten Abschnitte. [Kartentests](../../produkt/Packages/Tests/TaskEngineTests/KartenstimmeTests.swift) betreffen unter anderem einen Neustart, eine noch offene Zeitangabe, einen Wechsel der Auswahl und ältere Anfragen ohne Abschnitt. Ein bestätigter Wiedergabestart belegt weder vollständiges Zuhören noch Verständnis. Bei fehlender Antwort des Abspielers bleibt der Start unbestätigt. Ein fehlgeschlagener Start wird getrennt gezeigt.

Der Nachtrag [9d03c7c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9d03c7c55b71ce580c949117bab24b2784bf1857) stoppt zusätzlich die lokalen Tonaufträge von Lektionsseite, Kurzaufgabe, Station, eigener Aufgabe, Musik beim Nachlesen und den beiden Formübungen. Ein gemeinsamer Stopp allein erreicht diese Abspieler nicht immer. Beim mehrteiligen Vorlesen setzt das Stoppsignal auch den noch wartenden Auftrag zurück. Die [iPad-Probe](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) für das Zoo-Beispiel schliesst den Abschnitt nach dem Umschalten, öffnet ihn wieder und prüft Position, vier Schalter und die unveränderte Aufgabe. Der Ablauf auf iPadOS und die hörbare Unterbrechung bleiben offen.

## Schreiben und Rechnen

Die [Schreibprobe](../../produkt/Packages/Tests/TaskEngineTests/ArgumenthilfeTests.swift) vergleicht ganze Sätze aus Meinung, Grund, Beispiel und Einwand. Bei einer Wiederholung oder einem Unterschied durch Verneinung verweist der Hinweis auf die betreffenden Satznummern. Der Vergleich arbeitet nur mit der Formulierung. Er entscheidet weder über die Wahrheit noch über die Qualität eines Arguments und fügt dem Bericht keinen Entwurf hinzu.

Die [Eingabeprüfung](../../produkt/Packages/Tests/TaskEngineTests/AtelierEingabeTests.swift) akzeptiert bei ganzen Franken auch «Fr. 68.–», «CHF 68.-» und «68.—». Die Schreibweise gilt weder für einen Rappenbetrag noch für ein Gewicht oder eine Länge.

## Welche Prüfung zu welchem Stand gehört

Vor dem Start wurden 638 Prüfzweige und die offenen Aufträge verglichen. Ein einzelner [Linux-Sammellauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52814393362/job/163483983088) bündelte die Änderungen aus den [Familienhinweisen](familienhinweise-6c87583.md) und dem Lesefenster. Die [Vorlage](../../steuerung/werkzeuge/lernreise/sammelprobe/vorlagen/lernheft-4aef1fa.yml) hat SHA-256 `cd9facf9175f1adc28a29829ca393983be3f356d1b5eae47bbfe9f50753fa9d3`. Das geprüfte Inventar zu [4aef1fa](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4aef1fae7460a877a747059bc8f30f885690821e) hat SHA-256 `61362b6e17d37dad9cd764e8e4b410d5b620bb24d74675fbc5c954a685fd1597`.

Der Lauf für 4aef1fa meldete genau einen Fehler in 2’523 Tests aus 198 Testsuiten. Der Test `umschaltenHaeltDieKleineStelleImLangenAbschnitt` erwartete in Zeile 118, dass der leere Text einen leeren Suchtext enthält. Die Suche auf dem Runner lieferte `false`. Beide Werte waren leer. Damit scheiterte der Paketschritt. Die Startaufgabe wurde übersprungen. Der abschliessende Abgleich von Katalog, Antworten und Textstellen bestand.

Die Korrektur in [LesestreifenTests.swift](../../produkt/Packages/Tests/TaskEngineTests/LesestreifenTests.swift) prüft bei leerer Eingabe beide Texte direkt, die gleiche Position, genau eine Stelle und beide Navigationsgrenzen. Bei jeder anderen Eingabe muss das kurze Stück mindestens ein Zeichen enthalten und im langen Abschnitt vorkommen. Alle Eingaben sowie die Prüfungen beider Laufrichtungen und der UTF-8-Folge bleiben erhalten.

Ein lokales Modell der Leerprüfung liess von 1’024 künstlichen Paaren aus leeren oder befüllten Texten und verschiedenen Index-, Anzahl- und Navigationswerten nur das erwartete Paar zu. Das Modell führt kein Swift aus. Für a24b1c2 liegt noch kein erneuter Swift-Lauf vor. Die neue Hilfsfunktion ausserhalb der Testmethoden ändert den Git-Baum des Testpakets, aber nicht die Prüfsummen der einzelnen Methoden. Deshalb ist zusätzlich der vollständige Quellstand wichtig.

Der Stand [9d03c7c](https://github.com/mrdevn4ever-sys/learning-game-m/commit/9d03c7c55b71ce580c949117bab24b2784bf1857) änderte nur die iPad-Oberfläche und deren Test. Die Korrektur [a24b1c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) betrifft allein die Hilfsfunktion im Lesestreifentest. Die Swift-Produktquellen in `produkt/Packages/Sources` sind in allen drei Ständen identisch (Git-Baum `4bb4db688dd557b6517526ad774130ace5818bae`). Seit dem [vorigen Linux-Ergebnis](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52807841318) kamen 10 und dann 13 Pakettests hinzu. Alle 2’500 bisherigen Definitionen sind unverändert enthalten. Die vier nachträglich angepassten SwiftUI-Dateien und eine erweiterte UI-Testmethode liegen ausserhalb des Paketbaums. Der Linux-Lauf gilt für seinen ursprünglichen Stand.

Zwei lokale Bestandsabgleiche für [a24b1c2](https://github.com/mrdevn4ever-sys/learning-game-m/commit/a24b1c2d179085819a1e17ee888f0ed2bd4f1aea) ergaben `0dc81da6810fe5990347684f6170922a09f6771aa67f83a7a32a69dc65f2e816`. Im Vergleich zu [4aef1fa](https://github.com/mrdevn4ever-sys/learning-game-m/commit/4aef1fae7460a877a747059bc8f30f885690821e) hat nur die Definition von `testLesefensterBleibtVomVersuchGetrennt` eine andere Prüfsumme. Die Zahl und die Identitäten aller 266 UI- und 57 SwiftData-Fälle sind gleich geblieben.

- 292 lokale Tests der Lernreise sowie 5 zur Ausgabe, 8 zur Sprache, 38 zu den TestFlight-Werkzeugen und 11 zur Geräteprüfung bestanden am Quellstand. Sie enthalten keinen Apple-Build.
- Bei der Inhaltskontrolle wurden 199 einzeln veränderte Antwortschlüssel erkannt. Die Modellprüfung verglich 285 Zuordnungen, davon 142 für Luzern und 143 für Bern, 76’950 Kombinationen für die Familienansicht und 30’720 Schreibblattfälle. Das ist kein fachlicher Nachweis für den gesamten Lehrplan.
- 138 lokale Prüfungen der Gruppenbildung und der Auswertung sowie 143 Prüfungen der Sammelvorlagen bestanden. Von zwölf Gruppen umfasst die erste 13 SwiftData- und 24 UI-Fälle. Zusammen enthalten sie jede der 323 Kennungen genau einmal. Die simulierten Testberichte prüfen den Auswerter.

## Die Mail zum früheren iPad-Lauf

Der [Job vom 29. Dezember](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52267923239/job/161637406466) mit dem Workflow-Commit e82529b prüfte [App 02cf1e1](https://github.com/mrdevn4ever-sys/learning-game-m/commit/02cf1e13a70e16a7919afd994b459e879ea9e05a). Vier rote Schritte umfassen drei Befunde.

- Nach der Rückkehr von der Übung zur Antwortform konnte der Test die Deutschaufgabe zu den Lauten nicht wieder aufrufen. Der rote Einzelnachweis gehört zum selben Fall. Damals tippte der Test die erste Taste der Navigationsleiste an. Heute verwendet er «Zur Themenliste» und wartet auf das Verschwinden des alten Ergebnisses.
- Der Test der Hausaufgabenskizze fand «Platz für deine eigene Skizze» innerhalb von acht Sekunden nicht. Der aktuelle Test prüft die Erreichbarkeit des Zeichenfelds über die feste Kennung und zusätzlich den angezeigten Wortlaut.
- Die Auswertung der Lesetipps meldete eine Warnung zu unterschiedlichen Prioritäten wartender Ausführungsstränge. Das Protokoll weist dem aktuellen Stand keine Ursache zu.

In den [neun iPad-Proben für 8454ea7](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52677180660/job/163022243137) bestanden beide betroffenen Bedienfälle am 30. Dezember. Insgesamt waren acht von neun Fällen erfolgreich. Der Versuch, eine Schreibprobe nach einem Fehlversuch zu berichtigen, scheiterte in diesem Auftrag. Der Lauf liefert keine Entwarnung für die Prioritätswarnung der Lesetipps.

Die beiden Änderungen am [Testablauf](../../produkt/App/ChnobelUITests/LernmaterialUITests.swift) sind im heutigen Quelltext sichtbar. Eine erfolgreiche Ausführung auf a24b1c2 steht aus.

## Offene Geräte- und Freigabenachweise

Der [iPad-Plan](../../steuerung/werkzeuge/lernreise/sammelprobe/iPad.md) verbindet die neun Einstiegsproben mit den zwölf Gruppen. Er blieb lokal. Die [frühere iPad-Prüfung](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52764742965/job/163314184757) betraf 3a9e342. Der Schritt mit den neun Proben war rot, später ging die Verbindung zum Mac verloren. Die Ursache der einzelnen Proben lässt sich daraus nicht ableiten. Für den anderen Mac-Typ fehlt weiterhin eine bestätigte neue ARM64-Zuteilung.

Es fehlen die [Geräteprüfungen](geraetecheck.md), die unabhängigen fachlichen und technischen Abnahmen, die vollständigen Nachweise am selben Stand und ein in App Store Connect verarbeiteter signierter interner TestFlight-Build. Die [Ursachen der Meldungen vom 29. Dezember](startbefund-d8ce758.md) bleiben getrennt von der Beurteilung dieser App-Version.
