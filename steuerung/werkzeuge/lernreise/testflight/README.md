# Interne TestFlight-Vorbereitung für Chnobel

Die Dateien hier lesen Metadaten. Sie erstellen keine Signatur, reservieren keine Buildnummer und setzen keine externe Aktion ab. Das Exportprofil ist eine Vorlage für den getrennten Release-Dienst gemäss [ADR 0002](../../../../docs/adr/0002-entwicklungsgrenze-und-identitaeten.md). In der öffentlichen CI bleiben alle Schlüssel und die fertigen Artefakte ausgeschlossen.

## Entwicklung auf dem Mac

Dieser Aufruf baut eine unsignierte App für die Geräteplattform und verwirft das temporäre Verzeichnis am Ende. Aus dem Projektstamm in einer eigenen Shell mit Xcode und Python 3.14 ausführen.

```sh
(
    set -eu
    tmp="$(mktemp -d)"
    trap 'rm -rf -- "$tmp"' EXIT
    python3 produkt/App/Tools/generate_project.py --check
    xcodebuild -quiet -project produkt/App/Chnobel.xcodeproj -scheme Chnobel \
        -configuration Release -sdk iphoneos -destination 'generic/platform=iOS' \
        -derivedDataPath "$tmp/Device" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
    python3 -B steuerung/werkzeuge/lernreise/geraet.py \
        "$tmp/Device/Build/Products/Release-iphoneos/Chnobel.app"
)
```

`geraet.py` erwartet aktuell den Namen Chnobel, die Kennung `ch.chnobel.app`, nur iPad, arm64, iPadOS ab 18.0, alle vier Ausrichtungen, den Assetkatalog und das Datenschutzmanifest. Der Prüfer vergleicht die Plattformangaben aus der Info.plist mit dem Mach-O-Programm. Die Projektvorgaben `0.0.1` und `1` sind ausschliesslich die Entwicklungswerte. Für einen anderweitig vorgegebenen Build müssen die Sollwerte aus derselben unabhängigen Vergabe wie `MARKETING_VERSION` und `CURRENT_PROJECT_VERSION` kommen.

## Vorbereitung der internen Verteilung

1. Vor einem Release müssen der integrierte Stand, die externe Abnahme und die technischen Berechtigungen feststehen. Die [Apple-Anforderungen](https://developer.apple.com/support/upcoming-requirements/) erneut prüfen. Am 23. Dezember 2026 nennt Apple Xcode 26 oder neuer und das iPadOS-26-SDK oder neuer. Das projektinterne Xcode-27-Kriterium für den Pflichtlauf gilt weiterhin.
2. Der isolierte Build-Dienst muss genau ein freigegebenes Archiv erzeugen. Die vom Entwicklungssystem gesetzte Signatursperre bleibt im öffentlichen Projekt bestehen. Im geschützten Kontext das zulässige Apple-Team, ausschliesslich `ch.chnobel.app` und die zuvor auf Verfügbarkeit geprüften Versionsdaten binden. Archiv und dessen Digest getrennt sichern.
3. `ExportOptions.plist` ist für [TestFlight Internal Only](https://developer.apple.com/documentation/xcode/distributing-your-app-for-beta-testing-and-releases) und verwaltetes Signing vorgesehen. `destination=export` erzeugt bei Verwendung im geschützten Export eine lokale IPA. Ein erneutes Kompilieren, automatisches Verändern der Nummern und Symbolupload sind nicht Teil dieses Schritts. Die tatsächlich verfügbare Xcode-Version, Exportoptionen, Teamzuordnung und Autorisierung vor der Verwendung prüfen. Die öffentliche Vorlage allein ist keine vertrauenswürdige Vorgabe.
4. Der getrennte Dienst kann die folgende zusätzliche Lesekontrolle auf unveränderlichen Kopien im geschützten Arbeitsverzeichnis einsetzen. Keine Werte in öffentliche Protokolle oder dieses Repository schreiben. Die aus dem Auftrag stammenden Sollwerte werden vorausgesetzt.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/testflight/binaer.py \
    "$ARCHIV" "$IPA" --team-id "$APPLE_TEAM_ID" --version "$VERSION" --build "$BUILD"
```

`binaer.py` führt zuerst die Metadatenprüfung von `paket.py` aus. Sie vergleicht App-ID, Versionspaar und Plattform und prüft die Team-ID im Archiv. Anschliessend liest das Werkzeug in beiden Hauptprogrammen den Mach-O-Kopf und höchstens 2 MiB Ladebefehle. Es verlangt je ein einzelnes ausführbares arm64-Geräteprogramm für iOS ab 18.0 mit eindeutigem Einstieg, einer Plattformangabe und einer UUID. UUID und SDK müssen beim Export erhalten bleiben. Die IPA wird nicht auf die Platte entpackt.

Die UUID ist eine Kennung und kann auch nach Änderungen am Programm unverändert sein. Dieser Vergleich belegt weder eine gemeinsame Binärherkunft noch die Integrität aller Bytes. Die Signatur, das Team in der IPA, Profil, Entitlements, Artefaktdigests, die aktuell geforderte SDK-Version, Export-Compliance und der Zustand bei Apple brauchen eigene Prüfungen.

5. Vor der einmaligen Übermittlung die unabhängigen Freigaben, beide Artefaktdigests, das tatsächlich signierende Team, Export-Compliance und die unveränderte Uploadabsicht prüfen. Erneut bei Apple nach der vorgesehenen Buildnummer suchen. Unklare Antworten und bestehende Reservierungen sperren einen weiteren Upload. Die [automatische Zuweisung an interne Gruppen](https://developer.apple.com/help/app-store-connect/test-a-beta-version/add-internal-testers/) vorab ausschliessen. Keine Gruppen oder Einladungen anlegen.
6. Erst ein gültiger, verarbeiteter Apple-Build der erwarteten App mit identischer Buildnummer, `INTERNAL_ONLY`, zulässigem internem Bereitschaftsstatus, geklärter Compliance und künftigem Ablaufdatum erfüllt den Apple-Teil der Abnahme. Echte Quittungen bleiben beim isolierten Dienst.

## Signatur der exportierten App auf dem Mac

Der folgende zusätzliche Prüfschritt ist für eine geschützte, unveränderliche Eingabe beim getrennten Release-Dienst vorgesehen. Er signiert nichts und überträgt nichts an Apple. Der öffentliche Entwicklungsworkflow verwendet nur künstliche Testdaten und baut keine signierte IPA.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/testflight/signatur.py \
    "$ARCHIV" "$IPA" --team-id "$APPLE_TEAM_ID" --version "$VERSION" --build "$BUILD"
```

Nach den Prüfungen von `binaer.py` wird nur der Inhalt von `Payload/Chnobel.app/` in ein privates temporäres Verzeichnis kopiert. Dazu muss Platz für die App vorhanden sein. Das Werkzeug begrenzt die entpackten Dateien zusammen auf 1 GiB und entfernt den Ordner auch bei einer Fehlermeldung. Es startet die App nicht. Die IPA muss vor und nach der Kontrolle dieselbe SHA-256-Prüfsumme haben. Die ausgegebene Prüfsumme ist mit dem unabhängigen Freigabebeleg abzugleichen.

- `codesign` prüft die Signatur, die Verankerung bei Apple, die Chnobel-Kennung und das Team im Zertifikat. Ein fehlendes Werkzeug, ein Zeitablauf oder ein fehlerhafter Befund bricht die Prüfung ab.
- Die Prüfung vergleicht die signierten Berechtigungen mit dem ausgelesenen Profil. Sie verlangt einen eindeutigen App-ID-Präfix, die exakte App-Kennung, das erwartete Team und die Beta-Berechtigung. Ein abgelaufenes, gerätegebundenes oder unternehmensweit gültiges Profil sowie Debugzugriff sperren den Vorgang.
- `codesign -d --extract-certificates=<Präfix>` schreibt die Zertifikate in einen eigenen privaten Unterordner. Das [Blattzertifikat mit Index 0](https://developer.apple.com/documentation/technotes/tn3161-inside-code-signing-certificates) muss bytegenau einem der Binäreinträge unter `DeveloperCertificates` in der mit `security cms` gelesenen Profil-Plist entsprechen. Ein Treffer nur beim Aussteller genügt nicht. Der Ordner wird anschliessend entfernt.
- Dieser Vergleich untersucht die Profil-Plist. Die separate DER-Darstellung des Profils enthält laut Apple Prüfsummen der Zertifikate. Die vollständige Profilvalidierung durch Apple steht weiterhin aus. Auch ein erfolgreiches Ergebnis lässt `freigegeben` auf `false`. Die Einstellung für ausschliesslich interne Builds, die Gruppen, der tatsächliche Status bei Apple und die übrigen Freigaben sind separat nachzuweisen.

[Apple zu Signaturanforderungen](https://developer.apple.com/library/archive/technotes/tn2318/), [Profilen](https://developer.apple.com/documentation/technotes/tn3125-inside-code-signing-provisioning-profiles) und [Beta-Berechtigungen](https://developer.apple.com/library/archive/qa/qa1830/_index.html). Die Syntax mit [frei wählbarem Dateipräfix](https://developer.apple.com/documentation/devicemanagement/allowing-and-denying-apps-and-binaries) ist bei Apple dokumentiert. Die lokalen Tests verwenden simulierte Werkzeugantworten. Ein Test mit einer echten signierten Chnobel-IPA steht aus.

## Lokale Gegenproben

```sh
python3 -I -B -m unittest discover -s steuerung/werkzeuge/lernreise/testflight
```

Die Tests verwenden temporäre synthetische Dateien. Sie prüfen auch ein fremdes Team, unpassende Archiv- und IPA-Werte, zwei Apps, verlinkte Pfade und unzulässige Exportoptionen. Künstliche Mach-O-Köpfe prüfen zusätzlich fehlende und mehrfache Ladebefehle, beschädigte Längen, Simulatorprogramme sowie abweichende UUIDs und SDKs.

## Eine einzelne Build-Antwort prüfen

[apple_status.py](apple_status.py) vergleicht eine eng begrenzte JSON-Antwort mit den separat erwarteten Werten. Es macht keinen Netzaufruf. Der Aufrufer muss die Herkunft der Antwort, das aktuelle Datum und die Zuordnung von Build-ID und App-ID zu Uploadauftrag und IPA selbst absichern. Die App-ID ist die numerische Kennung aus App Store Connect. Die Build-ID bezeichnet die Ressource bei Apple. Die Buildnummer steht im Feld version des Builds, die Marketingversion in der zugehörigen Vorabversion.

Als Eingang dient eine einzelne Antwort auf [Build lesen](https://developer.apple.com/documentation/appstoreconnectapi/get-v1-builds-_id_). Die Eingabe gehört nur in den isolierten Dienst, nie ins öffentliche Repository oder in dessen Protokolle. Keine Namen, Kontaktdaten oder Zugangsdaten mitgeben.

- Als Beziehungen werden ausschliesslich app, preReleaseVersion, buildBetaDetail, betaGroups und individualTesters erwartet. Für beide Empfängerlisten sind eine leere Liste, die Gesamtzahl null und keine Verweise auf weitere Seiten erforderlich. Fehlen die Angaben zur Gesamtzahl, bleibt die Prüfung offen. Das begrenzte Format muss noch mit dem tatsächlichen Antwortumfang abgeglichen werden.
- Die drei eingebetteten Datensätze brauchen zum Verweis passende Kennungen und Typen. Nur die benötigten Attribute anfordern. Die App braucht bundleId, die Vorabversion version und platform, der Betastatus genau internalBuildState und autoNotifyEnabled. Zusätzliche Rückverweise werden zurückgewiesen.
- Die [Build-Felder](https://developer.apple.com/documentation/appstoreconnectapi/build/attributes-data.dictionary) müssen zur erwarteten Nummer und zur getrennt ermittelten Exportangabe passen. Das Werkzeug prüft weder das Programm auf Verschlüsselung noch eine Exportgenehmigung. Es setzt einen gültig verarbeiteten, [ausschliesslich internen Build](https://developer.apple.com/documentation/appstoreconnectapi/buildaudiencetype) vor Ablauf und ein Zeitfenster von höchstens [90 Tagen](https://developer.apple.com/help/app-store-connect/test-a-beta-version/testflight-overview/) voraus.
- Als [interner Zustand](https://developer.apple.com/documentation/appstoreconnectapi/internalbetastate) ist ausschliesslich READY_FOR_BETA_TESTING vorgesehen. Die [automatische Benachrichtigung](https://developer.apple.com/documentation/appstoreconnectapi/buildbetadetail/attributes-data.dictionary) muss ausgeschaltet sein. Die Kontrolle der Zuweisungen ersetzt keine Prüfung automatischer Gruppenzugänge vor dem Upload.

Der Aufruf liest die Antwort über die Standardeingabe. Bei unbekannter Exportangabe nicht ausführen. Die Vorgabe für `--nicht-befreit` ist genau `ja` oder `nein` entsprechend der unabhängig festgestellten Verwendung nicht ausgenommener Verschlüsselung.

```sh
python3 -I -B steuerung/werkzeuge/lernreise/testflight/apple_status.py \
    --app-id "$APP_DATENSATZ" --build-id "$BUILD_DATENSATZ" \
    --version "$VERSION" --build "$NUMMER" --nicht-befreit "$EXPORTANGABE"
```

Selbst bei Übereinstimmung bleiben Herkunft und Freigabe unbestätigt. Eine abweichende oder unvollständige Antwort darf nie eine erneute Übertragung auslösen. Die zwölf neuen lokalen Tests prüfen künstliche Antworten, einschliesslich fremder Rückverweise, Doppelwerten, fehlenden Empfängerlisten und Zeitgrenzen.
