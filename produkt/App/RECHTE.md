# Herkunft des Entwicklungsanteils

Kein Bild-, Audio-, Schrift-, Karten- oder sonstiges fremdes Asset wurde
importiert. Keine heruntergeladenen Darstellungen und keine Personenabbildungen.

| Kennung | Quelle/Pfad | Herkunft und Nutzungsgrenze | Zweck |
|---|---|---|---|
| dev-notebook-text | `Chnobel/Views/`, `../Packages/Sources/` | Für diesen Entwicklungsdurchstich selbst formulierte de-CH-Texte und Aufgabe 8+7, keine Lehrmittel-/Lehrplantexte | Synthetisches Heft und enge Rückmeldung |
| dev-material-shapes | `Chnobel/Views/MaterialBoardView.swift` | Eigene SwiftUI-Kreise, abgerundete Quadrate und Anordnung; keine importierten Grafiken | Antippbares Material, Form zusätzlich zur Farbe |
| dev-system-symbols | `Chnobel/Views/`, `Chnobel/ChnobelApp.swift` | SF Symbols über die installierte Apple-Systembibliothek, ausschliesslich innerhalb der iPad-App; keine weiterverteilten Symboldateien | Standardaktionen, Hilfe, Status |
| dev-fox | `Tools/Chnobel.svg`, `Chnobel/Assets.xcassets/AppIcon.appiconset/Chnobel.png` | Eigene Vektorzeichnung aus Pfaden und Grundformen. Als RGB-PNG mit Inkscape gerendert | App-Icon ab 0.0.1 |
| dev-panorama | `Chnobel/Views/LuzernPanorama.swift` | Eigenes SwiftUI Canvas mit geometrischen Formen | Zug und Schiff nach Luzern |
| dev-profiles | `Chnobel/Views/ReiseheftView.swift` | Unicode-Zeichen in der Systemschrift, keine Bildkopien | Bildprofile |
| dev-speech | `Chnobel/Views/LeseprobeView.swift` | Installierte Systemstimme über AVSpeechSynthesizer ohne eingebettete Aufnahme | Optionale Laut- und Wortwiedergabe |
| dev-system-font | SwiftUI-Systemschrift | Betriebssystemschrift über System-APIs, keine kopierte Schriftdatei | Text und Ziffern |

Keine externe Bild- oder Sprachgenerierung, keine zusätzlich mitgelieferten Stimmen und keine
Drittanbieter-SDKs. Die spätere zentrale Übernahme in
`docs/rechteverzeichnis.md` liegt ausserhalb dieses Schreibbereichs und bleibt
vor einer Freigabe offen. Dieser Vermerk ist keine unabhängige Rechtsprüfung.
