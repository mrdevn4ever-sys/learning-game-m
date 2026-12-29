# Was die fünf früheren Protokolle gemeinsam zeigen

[Früherer Lauf](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52190474987/job/161388757985) · [Auszug mit Fehlermeldungen](ipad-durchlauf-c70145f.json) · [Nächster Lauf](ipad-vergleich-6afaa79.md) · [Heutiger Vergleich](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52563030048/job/162634975120) · [Gerätecheck](geraetecheck.md)

Beim Stand c70145f bestanden die 44 nativen Fälle. Von den damals 113 Oberflächenfällen hatten 60 einen Start. 47 bestanden, 12 meldeten Fehler, einer blieb beim Erreichen der Zeitgrenze von 305 Minuten ohne Ende. Für 53 liegt kein Start vor.

Die gleichen 60 Kennungen kommen auch im Protokoll von 6afaa79 vor. 46 bestanden beide Male. Acht scheiterten beide Male. Vier wechselten von Fehler zu bestanden und eine von bestanden zu Fehler. Der zuerst unterbrochene Fall scheiterte beim nächsten Lauf. Die Tabelle enthält alle 13 zuerst fehlgeschlagenen oder unterbrochenen Fälle. Die letzte Spalte nennt den Teil der [heutigen Verteilung](ipadfolgen-638f449.json).

| Testmethode | c70145f | 6afaa79 | Fehler in allen fünf Auszügen | Teil |
|---|---|---|---|---:|
| testAssignmentVerbRetriesThenTransfersWithoutFirstAnswer | Fehler · Zeile 1224 | bestanden | offen | 5 |
| testBruchstreifenErstNachBewussterHilfeUnterteilen | Fehler · Zeile 1852 | Fehler | offen | 7 |
| testDeutschHoertextBleibtBisZumMitlesenVerdeckt | Fehler · Zeile 707 | Fehler | offen | 8 |
| testFragefadenZeigtBelegUndWechseltDieDarstellung | Fehler · Zeile 166 | Fehler | ja | 6 |
| testFreieEntwuerfeUndSkizzenOhneHandschrifterkennung | Fehler · Zeile 212 | Fehler | offen | 8 |
| testHausKurzaufgabeBleibtFluechtigUndUnbekannteWoerterOffen | Fehler · Zeile 963 | Fehler | ja | 1 |
| testHomeworkSheetRequiresExplicitSavingOpeningAndDeletion | Fehler · Zeile 1200 | bestanden | offen | 2 |
| testKontrastUrteilErstZumGeaendertenBild | Fehler · Zeile 963 | Fehler | offen | 9 |
| testMusikWiedergabeOderZugaenglicheZeichen | Fehler · Zeile 437 | bestanden | offen | 9 |
| testPapierbrueckePlanUndBeobachtungBleibenGetrennt | Fehler · Zeile 963 | Fehler | offen | 7 |
| testSameEnvelopeWithAChangedPlan | Fehler · Zeile 1403 | bestanden | offen | 5 |
| testStationsstelleNachCodeMitQuellennachweisUndLeeren | Fehler · Zeile 245 | Fehler | offen | 8 |
| testTextaufgabeNachUebernahmeMitRollenUndHilfeFortsetzen | unterbrochen | Fehler | offen | 1 |

Zwei dieser Methoden meldeten auch im [Langlauf](ipad-durchlauf-4161ac0.json) und in den [Einzelproben](ipad-einzelproben-4161ac0.json) von 4161ac0 sowie im [weiteren Lauf](ipad-durchlauf-f2d4718.json) einen Fehler. «Offen» kann auch eine fehlende Ausführung bedeuten. Eine wiederkehrende Kennung allein belegt keine gemeinsame Fehlerursache.

Bei der Mondkarte misslang im ersten Auszug der Zugriff auf den Vergleichstext. In der Deutschaufgabe war die Aufgabenwahl nicht erreichbar. Der [aktuelle Stand](https://github.com/mrdevn4ever-sys/learning-game-m/commit/638f4494d791df34169d780bf0fb44c47c634697) führt zurück zum Eintrag und prüft am Vergleich und an der Rückmeldung zuerst die sichtbare Textposition. Die [neue Apple-Diagnose](https://github.com/mrdevn4ever-sys/learning-game-m/actions/runs/52564358311) hat beim Erfassen noch kein Ergebnis geliefert.
