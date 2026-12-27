/// Redaktionelle Lernwege durch die verfügbaren Seiten. Die Einstiegsfrage ist
/// freiwillig. Weder eine offene Arbeit noch ein Häkchen wird als Leistung verbucht.
public struct Lernpfad: Sendable, Equatable, Identifiable {
    public struct Einstieg: Sendable, Equatable {
        public let vorwissen: String
        public let frage: String
        public let vergleich: String
        public let rückblick: Lernlektion?
    }

    public struct Abschnitt: Sendable, Equatable, Identifiable {
        public let id: String
        public let titel: String
        public let prüfpunkt: String
        public let lektionen: [Lernlektion]
    }

    public var id: String { "\(kanton.rawValue)-\(fach.rawValue)-\(stufe)" }
    public let fach: Reisefach
    public let stufe: Int
    public let kanton: Reisekanton
    public let einstieg: Einstieg
    public let abschnitte: [Abschnitt]
    public let anwendungen: [Transferaufgabe]

    /// Der Rückblick verweist nur auf eine in diesem Kanton angebotene Seite.
    /// Im ersten Sprachjahr gibt es stattdessen eine Einführung direkt im Pfad.
    public init?(fach: Reisefach, stufe: Int, kanton: Reisekanton) {
        guard kanton.fächer(stufe: stufe).contains(fach),
              let plan = Self.vorlage(fach, stufe) else { return nil }
        let aktuell = Lernmaterial.fachthemen(fach: fach, stufe: stufe, kanton: kanton)
        let praxis = Transferaufgabe.angebote(fach, stufe: stufe)
        guard !aktuell.isEmpty, !praxis.isEmpty else { return nil }
        var teile = [Abschnitt]()
        for gruppe in plan.gruppen {
            let seiten = gruppe.ids.compactMap { id in aktuell.first { $0.id == id } }
            guard let anfang = seiten.first, seiten.count == gruppe.ids.count else { return nil }
            teile.append(Abschnitt(id: anfang.id, titel: gruppe.titel, prüfpunkt: gruppe.probe, lektionen: seiten))
        }
        self.fach = fach
        self.stufe = stufe
        self.kanton = kanton
        abschnitte = teile
        anwendungen = praxis
        if stufe == 5 && fach == .englisch && kanton == .bern {
            einstieg = Einstieg(vorwissen: "Zwei Richtungen auf einem Weg unterscheiden.",
                frage: "«Left» heisst links, «right» heisst rechts. Wie führst du deinen Finger bei «turn left»?",
                vergleich: "Ich drehe nach links. Bei «turn right» würde ich nach rechts abbiegen. Zeige beide Wege von demselben Startpunkt.",
                rückblick: nil)
        } else if stufe == 5 && fach == .franzoesisch && kanton == .luzern {
            einstieg = Einstieg(vorwissen: "Den Tag eines Treffens auf dem Kalender zeigen.",
                frage: "«Lundi» heisst Montag, «mardi» heisst Dienstag. Welchen Tag markierst du für «rendez-vous mardi»?",
                vergleich: "Ich markiere den Dienstag. «Rendez-vous» bedeutet hier Treffen. Die Uhrzeit muss ich noch erfragen.",
                rückblick: nil)
        } else {
            let rückblick: Lernlektion?
            if let id = plan.davor {
                let früher = Lernmaterial.fachthemen(fach: fach, stufe: stufe - 1, kanton: kanton)
                guard let seite = früher.first(where: { $0.id == id }) else { return nil }
                rückblick = seite
            } else {
                rückblick = nil
            }
            einstieg = Einstieg(vorwissen: plan.vorwissen, frage: plan.frage, vergleich: plan.vergleich,
                                rückblick: rückblick)
        }
    }

    private struct Gruppe {
        let titel: String
        let probe: String
        let ids: [String]

        init(_ titel: String, _ probe: String, _ ids: [String]) {
            self.titel = titel
            self.probe = probe
            self.ids = ids
        }
    }

    private struct Vorlage {
        let davor: String?
        let vorwissen: String
        let frage: String
        let vergleich: String
        let gruppen: [Gruppe]

        init(_ davor: String?, _ vorwissen: String, _ frage: String, _ vergleich: String, _ gruppen: [Gruppe]) {
            self.davor = davor
            self.vorwissen = vorwissen
            self.frage = frage
            self.vergleich = vergleich
            self.gruppen = gruppen
        }
    }

    // Beziehungen sind über die fachlichen Kennungen festgelegt. Die Reihenfolge
    // der Bibliothek, Spielkarten oder letzten Runde verändert keinen Lernpfad.
    private static func vorlage(_ fach: Reisefach, _ stufe: Int) -> Vorlage? {
        switch (fach, stufe) {
        case (.mathematik, 1):
            return Vorlage(nil,
                "Zu jedem Ding genau ein Zahlwort sagen.",
                "Vier Knöpfe liegen da. Verstecke einen. Wie viele siehst du noch?",
                "Es bleiben drei sichtbar. Lege den vierten wieder dazu und zähle bis vier.", [
                Gruppe("Teile finden und verbinden",
                       "Ich habe sechs Punkte auf zwei Arten aufgeteilt und wieder zusammengezählt.",
                       ["mathematik-1-paare-zusatz", "mathematik-1-zerlegen-zusatz", "ma-1-summe", "ma-1-ergänzen"]),
                Gruppe("Doppelt und zurück",
                       "Ich habe drei und drei gelegt. Dann habe ich eine Dreiergruppe wieder weggenommen.",
                       ["ma-1-doppelt", "ma-1-differenz", "ma-1-enten"]),
            ])
        case (.mathematik, 2):
            return Vorlage("ma-1-ergänzen",
                "Eine Zahl mit einer passenden Ergänzung zur Zehn verbinden.",
                "Du hast acht Punkte. Wie viele fehlen zur Zehn?",
                "Es fehlen zwei. Lege eine Reihe mit fünf und eine mit drei Punkten und fülle die Lücken.", [
                Gruppe("Zehner bündeln und öffnen",
                       "Ich habe für 32 minus 5 einen Zehner gegen zehn Einer getauscht.",
                       ["mathematik-2-zehner-zusatz", "ma-2-ergänzen", "ma-2-summe", "ma-2-differenz"]),
                Gruppe("Gleiche Gruppen legen",
                       "Ich habe drei Vierergruppen gelegt und die zwölf Dinge wieder in Gruppen verteilt.",
                       ["ma-2-doppelt", "ma-2-reihen", "ma-2-teilen"]),
                Gruppe("Einen Spiegel prüfen",
                       "Ich habe ein Blatt gefaltet und die beiden Hälften aufeinandergelegt.",
                       ["mathematik-2-spiegel-zusatz"]),
            ])
        case (.mathematik, 3):
            return Vorlage("ma-2-reihen",
                "Gleich grosse Gruppen erkennen.",
                "Drei Kinder haben je fünf Murmeln. Wie viele Murmeln sind es zusammen?",
                "Drei Fünfergruppen ergeben fünfzehn. Zähle in Fünferschritten.", [
                Gruppe("Malnehmen und teilen",
                       "Ich habe zu vier Fünfergruppen eine Malrechnung und zwei passende Teilrechnungen gefunden.",
                       ["ma-3-reihen", "ma-3-teilen"]),
                Gruppe("Beträge zerlegen und ergänzen",
                       "Ich habe von 265 bis 300 ergänzt und die Differenz mit einer Rechnung geprüft.",
                       ["ma-3-summe", "ma-3-ergänzen", "ma-3-differenz", "ma-3-geld"]),
                Gruppe("Kästchen als Mass nutzen",
                       "Ich habe drei und fünf Stimmen in gleich breiten Balken gezeigt und den Unterschied abgezählt.",
                       ["mathematik-3-raster-zusatz", "mathematik-3-balken-zusatz"]),
            ])
        case (.mathematik, 4):
            return Vorlage("ma-3-differenz",
                "Zahlen bis zum nächsten Hunderter ergänzen.",
                "Ein Bus hat schon 396 Meter zurückgelegt. Wie weit ist es bis 400 Meter?",
                "Vier Meter fehlen. Von 396 aus kommst du in vier Einerschritten zu 400.", [
                Gruppe("Abstände schätzen und prüfen",
                       "Ich habe vor der Rechnung 1’003 minus 998 geschätzt und den Abstand dann geprüft.",
                       ["mathematik-4-schaetzen-zusatz", "ma-4-summe", "ma-4-differenz", "ma-4-geld"]),
                Gruppe("Gruppen und Möglichkeiten",
                       "Ich habe alle Paare aus drei Mützen und vier Schals gezeichnet und die Anzahl mit einer Malrechnung geprüft.",
                       ["ma-4-reihen", "ma-4-teilen", "mathematik-4-kombinieren-zusatz"]),
            ])
        case (.mathematik, 5):
            return Vorlage("ma-4-teilen",
                "Ein Ganzes in gleich grosse Gruppen teilen.",
                "Du verteilst 20 Beeren gleich auf vier Schalen. Wie viele Beeren sind ein Viertel?",
                "Fünf Beeren. Jede der vier Schalen erhält gleich viele. Viermal fünf ergibt wieder zwanzig.", [
                Gruppe("Anteile am Ganzen vergleichen",
                       "Ich habe an zwei gleich langen Streifen gezeigt, warum zwei Viertel so viel sind wie eine Hälfte.",
                       ["ma-5-teilen", "ma-5-anteil", "mathematik-5-streifen-zusatz"]),
                Gruppe("Rand und Inneres messen",
                       "Ich habe am selben Rechteck Randlängen und Kästchen im Inneren getrennt gezählt.",
                       ["ma-5-umfang", "ma-5-fläche"]),
                Gruppe("Unbekannte Mengen finden",
                       "Ich habe 4, 7 und 10 Plättchen gerecht verteilt und geprüft, ob die Summe gleich bleibt.",
                       ["ma-5-reihen", "ma-5-ausgleich", "ma-5-mittelwert"]),
                Gruppe("Geld und Zeit im Alltag",
                       "Ich habe für eine Fahrt den Preis pro Kind und die Dauer gefunden und die Einheiten dazugeschrieben.",
                       ["mathematik-5-komma-zusatz", "ma-5-geld", "ma-5-preise", "ma-5-uhr"]),
            ])
        case (.mathematik, 6):
            return Vorlage("ma-5-mittelwert",
                "Eine Summe gleichmässig verteilen.",
                "Drei Gläser enthalten 2, 6 und 10 Deziliter. Wie viel wäre in jedem Glas, wenn alle gleich viel hätten?",
                "Die 18 Deziliter ergeben drei gleiche Mengen zu 6 Dezilitern. Denke dir 4 vom vollsten ins leerste Glas verschoben.", [
                Gruppe("Durchschnitt und Mitte prüfen",
                       "Ich habe für 2, 3 und 10 den Durchschnitt und den mittleren Wert bestimmt und verglichen.",
                       ["ma-6-mittelwert", "mathematik-6-daten-zusatz"]),
                Gruppe("Vom Plan zur echten Fläche",
                       "Ich habe eine Länge im Plan umgerechnet und beim Rechteck Umfang und Fläche mit passenden Einheiten angegeben.",
                       ["mathematik-6-plaene-zusatz", "ma-6-anteil", "ma-6-umfang", "ma-6-fläche"]),
                Gruppe("Rechnungen rückwärts prüfen",
                       "Ich habe den fehlenden Faktor in einer Rechnung gefunden und ihn zur Kontrolle eingesetzt.",
                       ["ma-6-reihen", "ma-6-teilen", "ma-6-ausgleich"]),
                Gruppe("Unterwegs rechnen",
                       "Ich habe Reisezeit, Gesamtpreis und Rückgeld einzeln berechnet und meine Einheiten geprüft.",
                       ["ma-6-preise", "ma-6-geld", "ma-6-uhr"]),
            ])
        case (.deutsch, 1):
            return Vorlage(nil,
                "Ein Wort langsam sprechen und auf die Laute achten.",
                "Was klingt am Ende wie «Ball» – Fall oder Baum?",
                "Ball und Fall enden beide auf «all». Baum beginnt zwar wie Ball, klingt am Ende aber anders.", [
                Gruppe("Anfang und Reim hören",
                       "Ich habe ein Wort mit dem gleichen Anfang und eines mit dem gleichen Ende wie «Hase» gefunden.",
                       ["deutsch-1-laute-zusatz", "deutsch-1-reim-v1"]),
                Gruppe("Vom Wort zum Satz",
                       "Ich habe in «Lina sucht den Ball» die Wörter gezeigt und gesagt, wer etwas sucht.",
                       ["deutsch-1-silben-v1", "deutsch-1-wortgrenzen-zusatz", "deutsch-1-lesen-zusatz", "deutsch-1-spur-v1"]),
            ])
        case (.deutsch, 2):
            return Vorlage("deutsch-1-spur-v1",
                "In einem Satz erkennen, um wen oder was es geht.",
                "«Der kleine Hund trägt einen roten Hut.» Was trägt der Hund? Woran erkennst du den Hut?",
                "Er trägt einen Hut. Das Wort «roten» nennt seine Farbe.", [
                Gruppe("Dinge genau beschreiben",
                       "Ich habe zwei ähnliche Dinge so beschrieben, dass man sie auseinanderhalten kann.",
                       ["deutsch-2-nomen-zusatz", "deutsch-2-spur-zusatz", "deutsch-2-mehrzahl-v1", "deutsch-2-beschreiben-zusatz"]),
                Gruppe("Nach der Reihenfolge fragen",
                       "Ich habe zwei Schritte in die richtige Reihenfolge gebracht und eine Frage dazu gestellt.",
                       ["deutsch-2-ablauf-v1", "deutsch-2-frage-v1"]),
            ])
        case (.deutsch, 3):
            return Vorlage("deutsch-2-ablauf-v1",
                "Schritte in zeitlicher Reihenfolge erzählen.",
                "«Falte das Blatt. Öffne es wieder.» Was tust du zuerst? Welches Wort fordert dich dazu auf?",
                "Zuerst falte ich das Blatt. «Falte» gibt mir den Auftrag. Erst danach öffne ich es.", [
                Gruppe("Mit Verben anleiten",
                       "Ich habe meine Anleitung ausprobiert und bei einem fehlenden Schritt ein passendes Verb ergänzt.",
                       ["deutsch-3-verb-v1", "deutsch-3-anleitung-zusatz"]),
                Gruppe("Aus einer Rolle schreiben",
                       "Ich habe eine Postkarte aus der Sicht eines Gastes geschrieben.",
                       ["deutsch-3-perspektive-v1", "deutsch-3-postkarte-zusatz"]),
                Gruppe("Wörter untersuchen",
                       "Ich habe zwei Teile eines zusammengesetzten Wortes gefunden und einen durch Verlängern geprüft.",
                       ["deutsch-3-wortbau-v1", "deutsch-3-verlaengern-zusatz"]),
            ])
        case (.deutsch, 4):
            return Vorlage("deutsch-3-perspektive-v1",
                "Die Stimme einer Figur im Text erkennen.",
                "«Ich hole meinen Schirm. Draussen tropft es von allen Dächern.» Was vermutest du über das Wetter?",
                "Vermutlich regnet es oder hat eben geregnet. Der Schirm und die Tropfen sind Hinweise. Der genaue Zeitpunkt bleibt offen.", [
                Gruppe("Hinweise auf den Punkt bringen",
                       "Ich habe zu einer Überschrift zwei passende Stellen im Text gefunden und knapp notiert.",
                       ["deutsch-4-hinweis-v1", "deutsch-4-ueberschrift-zusatz", "deutsch-4-notiz-zusatz"]),
                Gruppe("Eine Geschichte erzählen",
                       "Ich habe in der Vergangenheit erzählt und dabei Satzanfänge und Wörter variiert.",
                       ["deutsch-4-zeit-v1", "deutsch-4-satzanfang-zusatz", "deutsch-4-synonym-v1"]),
            ])
        case (.deutsch, 5):
            return Vorlage("deutsch-4-hinweis-v1",
                "Textstellen finden, die eine Vermutung stützen.",
                "«Im Hof stehen zwei Bäume. Hier ist der schönste Platz.» Welche Aussage kannst du durch Zählen prüfen?",
                "Die Zahl der Bäume kann ich prüfen. Wie schön der Ort ist, beurteilen Menschen verschieden.", [
                Gruppe("Fakten und Stimmen vergleichen",
                       "Ich habe eine prüfbare Angabe und eine Meinung markiert und die Sicht einer zweiten Person ergänzt.",
                       ["deutsch-5-fakten-zusatz", "deutsch-5-stichworte-zusatz", "deutsch-5-perspektive-zusatz"]),
                Gruppe("Sätze genau verbinden",
                       "Ich habe in meinem Vergleich gezeigt, worauf sich ein kleines Wort wie «sie» bezieht.",
                       ["deutsch-5-bezug-v1", "deutsch-5-komma-v1", "deutsch-5-vergleich-v1"]),
            ])
        case (.deutsch, 6):
            return Vorlage("deutsch-5-fakten-zusatz",
                "Eine prüfbare Aussage von einer Meinung unterscheiden.",
                "«Die Bibliothek schliesst um vier. Das ist zu früh.» Was verrät ein Öffnungsplan? Was braucht noch eine Begründung?",
                "Der aktuelle Plan kann die Uhrzeit bestätigen. Ob vier Uhr zu früh ist, hängt von den Bedürfnissen der Lesenden ab.", [
                Gruppe("Vorschläge begründen",
                       "Ich habe einen Vorschlag mit einem Beleg gestützt und erklärt, welche Wahl noch offen bleibt.",
                       ["deutsch-6-quellen-zusatz", "deutsch-6-argument-v1", "deutsch-6-indirekt-v1"]),
                Gruppe("Zwei Lesarten prüfen",
                       "Ich habe zwei Deutungen einer Szene verglichen und eine unklare Stelle eindeutiger formuliert.",
                       ["deutsch-6-sicht-v1", "deutsch-6-zusammenfassen-zusatz", "deutsch-6-ueberarbeiten-zusatz"]),
            ])
        case (.englisch, 3):
            return Vorlage(nil,
                "Beim Zuhören einen Gegenstand und eine Eigenschaft unterscheiden.",
                "«Red» heisst rot und «bag» heisst Tasche. Was würdest du für «a red bag» zeigen?",
                "Eine rote Tasche. Im Englischen steht die Farbe vor dem Ding.", [
                Gruppe("Wörter mit Dingen und Bewegungen verbinden",
                       "Ich habe ein Tier mit Farbe genannt und eine passende Bewegung gezeigt oder beschrieben.",
                       ["englisch-3-farbe-v1", "englisch-3-tiere-v1", "englisch-3-move-zusatz"]),
                Gruppe("Ein Gespräch beginnen",
                       "Ich habe jemanden begrüsst, mich vorgestellt und etwas genannt, das ich mag.",
                       ["englisch-3-gruss-v1", "englisch-3-name-zusatz", "englisch-3-food-zusatz"]),
            ])
        case (.englisch, 4):
            return Vorlage("englisch-3-farbe-v1",
                "Farbe und Ding in einer kurzen Wortgruppe verbinden.",
                "«Two blue cups» – «two» bedeutet zwei. Wie viele Tassen brauchst du und welche Farbe haben sie?",
                "Ich brauche zwei blaue Tassen. Die Zahl kommt hier vor der Farbe.", [
                Gruppe("Genau sagen, was fehlt",
                       "Ich habe eine Anzahl genannt, höflich um etwas gebeten und die Menge geprüft.",
                       ["englisch-4-zahl-v1", "englisch-4-wunsch-v1", "englisch-4-bag-zusatz"]),
                Gruppe("Ort und Möglichkeiten beschreiben",
                       "Ich habe bei einem Wetterbericht einen passenden Ort und eine mögliche Tätigkeit genannt.",
                       ["englisch-4-lage-v1", "englisch-4-weather-zusatz", "englisch-4-can-zusatz"]),
            ])
        case (.englisch, 5):
            return Vorlage("englisch-4-lage-v1",
                "Eine Ortsangabe in einer kurzen englischen Nachricht finden.",
                "«Meet me next to the café.» Wo wartest du, wenn «next to» neben bedeutet?",
                "Ich warte neben dem Café. «Next to» beschreibt die Lage. Eine Uhrzeit fehlt noch.", [
                Gruppe("Nach einem anderen Weg fragen",
                       "Ich habe zwei Wege verglichen und auf Englisch um Hilfe gebeten.",
                       ["englisch-5-help-zusatz", "englisch-5-weg-v1", "englisch-5-vergleich-v1"]),
                Gruppe("Ein Treffen planen",
                       "Ich habe Tag und Uhrzeit für ein Spiel genannt und gefragt, wer mitmacht.",
                       ["englisch-5-days-zusatz", "englisch-5-uhr-v1", "englisch-5-sports-zusatz"]),
            ])
        case (.englisch, 6):
            return Vorlage("englisch-5-days-zusatz",
                "Tag und Uhrzeit aus einem Plan herauslesen.",
                "«Football on Monday at five, except this week.» Gilt das Treffen diesen Montag wie gewohnt?",
                "Nein. «Except this week» nimmt diese Woche aus. Ein Ersatztermin steht hier noch nicht.", [
                Gruppe("Eine Änderung weitergeben",
                       "Ich habe eine Ausnahme in einer Einladung gefunden und den neuen Plan in eigenen Worten erklärt.",
                       ["englisch-6-ausnahme-v1", "englisch-6-einladung-v1", "englisch-6-plan-zusatz"]),
                Gruppe("Erzählen und nachfragen",
                       "Ich habe zwei Ereignisse geordnet und eine Bitte mit einem Grund formuliert.",
                       ["englisch-6-zeitfolge-v1", "englisch-6-request-zusatz", "englisch-6-because-zusatz"]),
            ])
        case (.franzoesisch, 3):
            return Vorlage(nil,
                "Beim Begrüssen und Abschiednehmen auf die Situation achten.",
                "«Bonjour» bedeutet guten Tag, «au revoir» auf Wiedersehen. Was sagst du beim Ankommen?",
                "Beim Ankommen passt «bonjour». Beim Gehen passt «au revoir».", [
                Gruppe("Menschen begrüssen und vorstellen",
                       "Ich habe zwei Rollen gesprochen und nach einem Namen gefragt.",
                       ["franzoesisch-3-gruss-v1", "franzoesisch-3-prenom-zusatz", "franzoesisch-3-familie-v1"]),
                Gruppe("Tiere und Merkmale zeigen",
                       "Ich habe ein Tier mit Farbe genannt und einen Körperteil gezeigt oder beschrieben.",
                       ["franzoesisch-3-animaux-zusatz", "franzoesisch-3-farbe-v1", "franzoesisch-3-corps-zusatz"]),
            ])
        case (.franzoesisch, 4):
            return Vorlage("franzoesisch-3-farbe-v1",
                "Dinge mit einem passenden Merkmal benennen.",
                "«Une pomme rouge» – «pomme» bedeutet Apfel. Welche Farbe hat er?",
                "«Rouge» bedeutet rot. Der Apfel ist rot. Hier steht die Farbe nach dem Ding.", [
                Gruppe("Am Markt auswählen",
                       "Ich habe auf Französisch gesagt, was ich mag, und höflich darum gebeten.",
                       ["franzoesisch-4-gout-zusatz", "franzoesisch-4-snack-v1"]),
                Gruppe("Im Schulzimmer suchen",
                       "Ich habe einen Gegenstand genannt und seine Lage beschrieben.",
                       ["franzoesisch-4-ecole-zusatz", "franzoesisch-4-ort-v1"]),
                Gruppe("Tage und Monate einordnen",
                       "Ich habe in einem Kalender einen Wochentag und einen Monat auf Französisch gefunden.",
                       ["franzoesisch-4-semaine-zusatz", "franzoesisch-4-monat-v1"]),
            ])
        case (.franzoesisch, 5):
            return Vorlage("franzoesisch-4-semaine-zusatz",
                "In einer Nachricht einen Tag erkennen.",
                "«Rendez-vous lundi à trois heures.» «Lundi» ist Montag. Wann ist das Treffen?",
                "Am Montag um drei Uhr. «Trois» bedeutet drei und «heures» bezeichnet hier die Stunden.", [
                Gruppe("Eine Einladung klären",
                       "Ich habe Tag und Zeit herausgelesen und bei einer unklaren Zahl nachgefragt.",
                       ["franzoesisch-5-menge-v1", "franzoesisch-5-einladung-v1", "franzoesisch-5-aide-zusatz"]),
                Gruppe("Den Weg erklären",
                       "Ich habe einen Ort genannt und den Weg zu einem Ziel mit einer Richtungsangabe beschrieben.",
                       ["franzoesisch-5-ville-zusatz", "franzoesisch-5-weg-v1", "franzoesisch-5-mon-zusatz"]),
            ])
        case (.franzoesisch, 6):
            return Vorlage("franzoesisch-5-einladung-v1",
                "Eine Einladung nach Tag, Zeit und Ort untersuchen.",
                "«Pas samedi, mais dimanche à dix heures.» Wann findet das Treffen statt?",
                "Sonntag um zehn Uhr. «Pas samedi» schliesst Samstag aus und «mais dimanche» nennt den neuen Tag.", [
                Gruppe("Einen Termin verlegen",
                       "Ich habe auf Französisch den alten Termin abgesagt und einen neuen vorgeschlagen.",
                       ["franzoesisch-6-verneinung-v1", "franzoesisch-6-verschoben-v1", "franzoesisch-6-projet-zusatz"]),
                Gruppe("Die Reihenfolge begründen",
                       "Ich habe zwei Vorhaben geordnet und erklärt, wie das Wetter meinen Plan beeinflusst.",
                       ["franzoesisch-6-meteo-zusatz", "franzoesisch-6-folge-v1", "franzoesisch-6-raison-zusatz"]),
            ])
        case (.nmg, 1):
            return Vorlage(nil,
                "Bei zwei Tieren auf dasselbe Merkmal achten.",
                "Eine Ente und ein Huhn haben Federn. Ein Hase hat Fell. Welche zwei passen wegen ihrer Körperhülle zusammen?",
                "Ente und Huhn tragen Federn. Zum Vergleichen habe ich bei allen drei Tieren auf die Körperhülle geachtet.", [
                Gruppe("Tiere entdecken und ordnen",
                       "Ich habe zwei Tiere verglichen und gesagt, woran ich ihr Zuhause erkenne.",
                       ["nmg-1-sinn-v1", "nmg-1-tier-v1", "nmg-1-vertiefung-nest-v1"]),
                Gruppe("Meinen Tag beobachten",
                       "Ich habe in meinem Tagesbild gezeigt, wann ich draussen eine Pflanze beobachte.",
                       ["nmg-1-pflanze-v1", "nmg-1-vertiefung-ich-v1", "nmg-1-vertiefung-mittag-v1"]),
            ])
        case (.nmg, 2):
            return Vorlage("nmg-1-sinn-v1",
                "Etwas genau anschauen und eine Veränderung beschreiben.",
                "Eine Pfütze ist morgens gross und mittags klein. Was kannst du sehen? Was vermutest du nur?",
                "Ich sehe, dass die Pfütze kleiner ist. Vielleicht ist Wasser verdunstet. Die Bilder allein verraten mir die Ursache nicht.", [
                Gruppe("Veränderungen in der Natur",
                       "Ich habe eine Veränderung bei Wasser oder Wind mit einem Zeitpunkt festgehalten.",
                       ["nmg-2-wasser-v1", "nmg-2-vertiefung-wind-v1", "nmg-2-jahr-v1"]),
                Gruppe("Wege für andere erklären",
                       "Ich habe auf einem Plan den Hinweg und den Rückweg für jemanden gezeigt.",
                       ["nmg-2-karte-v1", "nmg-2-vertiefung-weg-v1", "nmg-2-vertiefung-helfen-v1"]),
            ])
        case (.nmg, 3):
            return Vorlage("nmg-2-vertiefung-wind-v1",
                "Eine Veränderung beobachten und festhalten.",
                "Ein Fähnchen hängt zuerst still. Dann flattert es. Was beobachtest du und was könnte der Grund sein?",
                "Ich sehe das Flattern. Vielleicht weht Wind. Für die Ursache müsste ich genauer nachsehen.", [
                Gruppe("Eine Vermutung prüfen",
                       "Ich habe bei einem Versuch nur eine Sache verändert und die Wirkung beschrieben.",
                       ["nmg-3-schatten-v1", "nmg-3-vertiefung-sand-v1"]),
                Gruppe("Arbeitsschritte verbinden",
                       "Ich habe an einem Lebensmittel erklärt, welche Berufe daran mitwirken.",
                       ["nmg-3-beruf-v1", "nmg-3-vertiefung-milch-v1"]),
                Gruppe("Spuren und Wege vergleichen",
                       "Ich habe an einem Plan gezeigt, was ich über einen früheren Weg weiss und was offen bleibt.",
                       ["nmg-3-zeit-v1", "nmg-3-vertiefung-schulweg-v1"]),
            ])
        case (.nmg, 4):
            return Vorlage("nmg-3-schatten-v1",
                "Zwischen Beobachtung und Vermutung unterscheiden.",
                "Eine Pflanze steht am hellen Fenster und erhält Wasser. Eine zweite steht trocken im Dunkeln. Kannst du den Einfluss von Licht allein erkennen?",
                "Nein. Licht und Wassermenge unterscheiden sich. Für einen Vergleich des Lichts muss die Wassermenge gleich bleiben.", [
                Gruppe("Einen fairen Versuch planen",
                       "Ich habe gesagt, was bei beiden Pflanzen gleich bleibt und was ich gezielt ändere.",
                       ["nmg-4-vergleich-v2", "nmg-4-vertiefung-bohnen-v2"]),
                Gruppe("Richtung und Bewegung verfolgen",
                       "Ich habe mit Pfeilen gezeigt, wie eine Bewegung weitergeht und wo sich die Richtung ändert.",
                       ["nmg-4-richtung-v1", "nmg-4-vertiefung-antrieb-v1"]),
                Gruppe("Orte und Bräuche erkunden",
                       "Ich habe beschrieben, wer einen Platz für ein Fest nutzt und wen ich dazu befragen könnte.",
                       ["nmg-4-gemeinde-v1", "nmg-4-vertiefung-fest-v1"]),
            ])
        case (.nmg, 5):
            return Vorlage("nmg-4-vertiefung-bohnen-v2",
                "Beschreiben, was ein Vergleich zeigen kann.",
                "Auf einem alten Foto siehst du vor der Schule einen Brunnen. Beweist das Bild, dass der Brunnen heute noch dort steht?",
                "Es zeigt den Brunnen zum Zeitpunkt der Aufnahme. Für heute brauche ich eine aktuelle Beobachtung oder eine neuere Quelle.", [
                Gruppe("Bilder und Pläne vergleichen",
                       "Ich habe an zwei Quellen eine Veränderung und eine offene Frage festgehalten.",
                       ["nmg-5-quellen-v1", "nmg-5-vertiefung-brunnen-v1"]),
                Gruppe("Messwerte einordnen",
                       "Ich habe eine Vermutung mit Wetterdaten verglichen und eine Grenze der Messung genannt.",
                       ["nmg-5-versuch-v1", "nmg-5-vertiefung-wetter-v1"]),
                Gruppe("Die Arbeit hinter einem Produkt",
                       "Ich habe einen Arbeitsschritt erklärt und nach der Verteilung des Ertrags gefragt.",
                       ["nmg-5-arbeit-v1", "nmg-5-vertiefung-wert-v1"]),
            ])
        case (.nmg, 6):
            return Vorlage("nmg-5-vertiefung-wetter-v1",
                "Messungen einem Ort und einer Zeitspanne zuordnen.",
                "Zwei Tage hintereinander zeigt das Thermometer am Mittag 28 Grad. Belegt das schon eine Änderung des Klimas?",
                "Das beschreibt zwei Messungen. Für eine Klimaaussage brauche ich vergleichbare Messreihen über viele Jahre.", [
                Gruppe("Vergleiche verlässlich planen",
                       "Ich habe Messort, Zeitraum und mögliche Störungen meines Vergleichs genannt.",
                       ["nmg-6-versuchgrenze-v1", "nmg-6-daten-v1", "nmg-6-vertiefung-wiese-v1"]),
                Gruppe("Verschiedene Stimmen berücksichtigen",
                       "Ich habe für ein Quartier zwei Interessen gesammelt und einen Weg zur Mitsprache vorgeschlagen.",
                       ["nmg-6-mitreden-v1", "nmg-6-vertiefung-quartier-v1", "nmg-6-vertiefung-rat-v1"]),
            ])
        case (.informatik, 1):
            return Vorlage(nil,
                "Eine kurze Folge in der richtigen Richtung lesen.",
                "Ein Käfer geht ein Feld nach rechts und ein Feld zurück nach links. Wo ist er jetzt?",
                "Er ist wieder am Start. Beide Schritte sind gleich lang und führen in entgegengesetzte Richtungen.", [
                Gruppe("Schritte ordnen und ausbessern",
                       "Ich habe einen Weg mit dem Finger geprüft und einen falschen Schritt ersetzt.",
                       ["informatik-1-muster-v2", "informatik-1-ablauf-v1", "informatik-1-vertiefung-weg-v1"]),
                Gruppe("Eine Ordnung finden",
                       "Ich habe meine Dinge nach einer Regel sortiert und die Regel verraten.",
                       ["informatik-1-sortieren-v1", "informatik-1-vertiefung-kisten-v1"]),
                Gruppe("Start und Pause unterscheiden",
                       "Ich habe gezeigt, welches Zeichen den Ton anhält.",
                       ["informatik-1-vertiefung-ton-v1"]),
            ])
        case (.informatik, 2):
            return Vorlage("informatik-1-sortieren-v1",
                "Bild, Wort und Ton als verschiedene Zeichen erkennen.",
                "Auf einer Packung sehe ich ein lachendes Gesicht. Beweist es, dass mir der Inhalt schmeckt?",
                "Nein. Das Bild soll mich vielleicht neugierig machen. Ob mir etwas schmeckt, weiss ich erst nach dem Probieren.", [
                Gruppe("Lesen, was ein Bild verspricht",
                       "Ich habe ein Zeichen gezeichnet und erklärt, was es zeigt und was es nur verspricht.",
                       ["informatik-2-medium-v1", "informatik-2-vertiefung-plakat-v1", "informatik-2-vertiefung-bild-v1"]),
                Gruppe("Zeichen in Aufträge übersetzen",
                       "Ich habe mit einer Zeichenfolge eine Bewegung beschrieben und Schritt für Schritt geprüft.",
                       ["informatik-2-zeichen-v1", "informatik-2-folge-v1", "informatik-2-vertiefung-folge-v1"]),
            ])
        case (.informatik, 3):
            return Vorlage("informatik-2-vertiefung-folge-v1",
                "Einen Auftrag in einzelne Schritte zerlegen.",
                "«Rechts, hoch, rechts, hoch.» Welche zwei Schritte wiederholen sich?",
                "Das Paar «rechts, hoch» kommt zweimal vor. Beim Wiederholen bleiben beide Schritte zusammen.", [
                Gruppe("Regeln genau ausführen",
                       "Ich habe eine ganze Folge wiederholt und anschliessend geprüft, welche Dinge zwei Regeln erfüllen.",
                       ["informatik-3-schleife-v1", "informatik-3-vertiefung-regel-v2", "informatik-3-filter-v1"]),
                Gruppe("Nachrichten untersuchen",
                       "Ich habe eine Nachricht einer Quelle zugeordnet und erklärt, was die gewählte Darstellung bewirken könnte.",
                       ["informatik-3-quelle-v2", "informatik-3-vertiefung-werbung-v1", "informatik-3-vertiefung-datei-v1"]),
            ])
        case (.informatik, 4):
            return Vorlage("informatik-3-vertiefung-regel-v2",
                "Eine Regel in Zeichen übersetzen.",
                "Ein Punkt steht für weiss, ein Kreuz für schwarz. Das Muster ist Punkt, Kreuz, Punkt. Welches Feld muss schwarz sein?",
                "Das mittlere Feld. Die beiden Punkte aussen stehen für weisse Felder.", [
                Gruppe("Ein Bild aus Zeichen bauen",
                       "Ich habe die Felder einzeln verglichen und nur das abweichende Zeichen korrigiert.",
                       ["informatik-4-pixel-v2", "informatik-4-vertiefung-raster-v1"]),
                Gruppe("Entscheidungen an einer Grenze",
                       "Ich habe getestet, was unter, auf und über einer Grenze passiert.",
                       ["informatik-4-verzweigung-v1", "informatik-4-vertiefung-weiche-v1"]),
                Gruppe("Dateien wiederfinden",
                       "Ich habe erklärt, welche Angaben zwei gleich benannte Dateien unterscheiden.",
                       ["informatik-4-daten-v1", "informatik-4-vertiefung-ablage-v1"]),
            ])
        case (.informatik, 5):
            return Vorlage("informatik-4-vertiefung-weiche-v1",
                "Eine Bedingung auch für die genaue Grenze prüfen.",
                "Eine Regel sagt «ab 8», eine andere «mehr als 8». Bei welcher Zahl unterscheiden sie sich?",
                "Bei 8. Die erste Regel schliesst 8 ein, die zweite beginnt bei ganzen Zahlen erst bei 9.", [
                Gruppe("Fehler mit einem Test finden",
                       "Ich habe zwei Abläufe mit derselben Eingabe geprüft und den ersten Unterschied markiert.",
                       ["informatik-5-testfall-v1", "informatik-5-fehler-v1", "informatik-5-vertiefung-fehler-v1"]),
                Gruppe("Eine Zahl bis zur Quelle verfolgen",
                       "Ich habe in einer Tabelle die passende Zeile gefunden und zwei Meldungen damit verglichen.",
                       ["informatik-5-beleg-v1", "informatik-5-vertiefung-quelle-v1", "informatik-5-vertiefung-tabelle-v1"]),
            ])
        case (.informatik, 6):
            return Vorlage("informatik-5-vertiefung-quelle-v1",
                "Bei einer Zahl nach Quelle und Auswahl fragen.",
                "Nur Kinder aus dem Chor wurden nach ihrem Lieblingsfach gefragt. Für wen beschreibt das Ergebnis eine Meinung?",
                "Es beschreibt die Antworten der befragten Chorkinder. Die übrige Schule könnte anders antworten.", [
                Gruppe("Den Ausschnitt untersuchen",
                       "Ich habe beschrieben, wer oder was ausserhalb eines Bildes oder einer Umfrage fehlt.",
                       ["informatik-6-ausschnitt-v1", "informatik-6-vertiefung-auswahl-v2"]),
                Gruppe("Unterschiede gezielt testen",
                       "Ich habe eine Eingabe gewählt, die zwei fast gleiche Regeln trennt.",
                       ["informatik-6-bedingung-v1", "informatik-6-vertiefung-test-v1"]),
                Gruppe("Wiederholungen verfolgen",
                       "Ich habe für jeden Durchgang festgehalten, welcher Wert gespeichert und welcher angezeigt wird.",
                       ["informatik-6-schleifen-v1", "informatik-6-vertiefung-schleife-v1"]),
            ])
        case (.musik, 1):
            return Vorlage(nil,
                "Einen Ton beginnen und wieder aufhören lassen.",
                "Du hörst oder siehst «kurz, lang, kurz». Welchen Ton hältst du am längsten?",
                "Den mittleren Ton. Zeige ihn mit einem langen Strich zwischen zwei Punkten.", [
                Gruppe("Klänge und Stille zeigen",
                       "Ich habe für jeden Ton ein Zeichen gemacht und für die Pause Platz gelassen.",
                       ["musik-1-klang-v1", "musik-1-vertiefung-klangspur-v1", "musik-1-pause-v1"]),
                Gruppe("Klangspuren vergleichen",
                       "Ich habe gezeigt, wo die Töne höher werden oder mehr Klänge dazukommen.",
                       ["musik-1-paar-v2", "musik-1-vertiefung-berg-v2", "musik-1-vertiefung-regen-v2"]),
            ])
        case (.musik, 2):
            return Vorlage("musik-1-klang-v1",
                "Laut und leise unterscheiden.",
                "Du tippst viermal in gleichen Abständen. Nur der letzte Schlag ist lauter. Wirst du dabei schneller?",
                "Nein. Die Abstände bleiben gleich. Nur die Stärke des letzten Schlages ändert sich.", [
                Gruppe("Die Trommelspur lesen",
                       "Ich habe bei gleichmässigem Puls einen Schlag stärker gemacht oder markiert.",
                       ["musik-2-tempo-v1", "musik-2-vertiefung-schritte-v2", "musik-2-vertiefung-punkte-v2"]),
                Gruppe("Klangquellen und Echo",
                       "Ich habe einen Klang beschrieben und seine Folge als Echo wiedergegeben oder gezeichnet.",
                       ["musik-2-saite-v1", "musik-2-vertiefung-rassel-v1", "musik-2-echo-v1"]),
            ])
        case (.musik, 3):
            return Vorlage("musik-2-echo-v1",
                "Eine kurze Klangfolge wiedererkennen.",
                "Du hast eine Folge aus «hoch, tief». Dann kommt «tief, tief». Dann wieder «hoch, tief». Welcher Teil kehrt zurück?",
                "Der erste Teil «hoch, tief» kommt am Ende noch einmal.", [
                Gruppe("Das Wiederkommen hören",
                       "Ich habe einen wiederkehrenden Ruf markiert und eine andere Antwort dazu gefunden.",
                       ["musik-3-melodie-v1", "musik-3-form-v1", "musik-3-vertiefung-ruf-v1", "musik-3-vertiefung-antwort-v1"]),
                Gruppe("Klangstärken abstimmen",
                       "Ich habe gezeigt, wie die Begleitung leiser wird, damit die Melodie zu hören bleibt.",
                       ["musik-3-lautstaerke-v1", "musik-3-vertiefung-begleitung-v1"]),
            ])
        case (.musik, 4):
            return Vorlage("musik-3-vertiefung-antwort-v1",
                "Gleichmässige Schläge weiterzählen.",
                "Zähle vier Schläge. Auf Schlag drei ist Pause. Wie viele Schläge hast du gezählt und wie viele Töne gab es?",
                "Vier Schläge, aber nur drei Töne. In der Pause zähle ich weiter.", [
                Gruppe("Puls und Einsatz verbinden",
                       "Ich habe eine Pause auf Schlag drei gelegt und den nächsten Einsatz markiert.",
                       ["musik-4-puls-v1", "musik-4-vertiefung-takt-v1", "musik-4-rhythmus-v1", "musik-4-kanon-v1"]),
                Gruppe("Klangbilder lesen",
                       "Ich habe eine Tonhöhe und eine Änderung der Lautstärke mit unterschiedlichen Zeichen dargestellt.",
                       ["musik-4-vertiefung-zeichen-v1", "musik-4-vertiefung-wald-v1"]),
            ])
        case (.musik, 5):
            return Vorlage("musik-4-puls-v1",
                "Gleiche Zeitabschnitte mit verschiedenen Rhythmen füllen.",
                "Ein langer Ton dauert zwei Schläge. Wie viele Töne zu je einem Schlag passen in dieselbe Zeit?",
                "Zwei. Der Puls läuft weiter, obwohl beim langen Ton nur ein Einsatz zu hören ist.", [
                Gruppe("Einen wiederkehrenden Teil bauen",
                       "Ich habe einen kurzen Rhythmus mit Akzent erfunden und zwischen anderen Teilen wiederholt.",
                       ["musik-5-werte-v1", "musik-5-vertiefung-noten-v1", "musik-5-gruppe-v1", "musik-5-vertiefung-rondo-v1"]),
                Gruppe("Tempo und Stärke trennen",
                       "Ich habe einen Rhythmus lauter werden lassen und die Abstände gleich gehalten.",
                       ["musik-5-begriffe-v2", "musik-5-vertiefung-dynamik-v1"]),
            ])
        case (.musik, 6):
            return Vorlage("musik-5-vertiefung-rondo-v1",
                "Einen wiederkehrenden musikalischen Teil erkennen.",
                "Ein Ruf bleibt in der Tonfolge gleich und klingt beim zweiten Mal leiser. Was bleibt und was ändert sich?",
                "Die Reihenfolge der Tonhöhen bleibt. Die Lautstärke ändert sich. Über das Tempo sagt das noch nichts.", [
                Gruppe("Ein Motiv verwandeln",
                       "Ich habe ein Motiv an seiner Form erkannt und bei der Wiederholung nur eine Eigenschaft geändert.",
                       ["musik-6-aufnahme-v2", "musik-6-variation-v1", "musik-6-vertiefung-vergleich-v1"]),
                Gruppe("Zwei Muster übereinanderlegen",
                       "Ich habe gleiche Einsätze auf einem gemeinsamen Puls markiert und das Tempo verändert.",
                       ["musik-6-tempozahl-v2", "musik-6-vertiefung-puls-v1", "musik-6-vertiefung-muster-v1"]),
            ])
        case (.gestalten, 1):
            return Vorlage(nil,
                "Den Weg einer Linie mit dem Finger verfolgen.",
                "Zeichne eine weiche Welle und einen Blitz. Welche Linie ändert die Richtung plötzlich?",
                "Der Blitz hat spitze Knicke. Die Welle biegt sich allmählich. Du kannst beides mit dem Finger zeigen.", [
                Gruppe("Mit Linien erzählen",
                       "Ich habe mit zwei verschiedenen Linien ruhigen und wilden Wind gezeigt.",
                       ["gestalten-1-linie-v1", "gestalten-1-vertiefung-schaf-v1"]),
                Gruppe("Formen auf dem Blatt verteilen",
                       "Ich habe eine Form wiederholt und einmal besonders hell oder dunkel gemacht.",
                       ["gestalten-1-form-v1", "gestalten-1-vertiefung-stempel-v2", "gestalten-1-hell-v1", "gestalten-1-vertiefung-schnee-v1"]),
            ])
        case (.gestalten, 2):
            return Vorlage("gestalten-1-hell-v1",
                "Eine Form von ihrem Hintergrund unterscheiden.",
                "Ein weisser Kreis liegt auf gelbem Papier. Auf welcher zweiten Farbe könnte er stärker auffallen?",
                "Zum Beispiel auf dunklem Blau. Der Helligkeitsunterschied ist dann grösser. Probiere auch eine andere Farbe.", [
                Gruppe("Ein Motiv im Rahmen verschieben",
                       "Ich habe denselben Kreis einmal am Rand und einmal in der Mitte gezeigt und die Wirkung verglichen.",
                       ["gestalten-2-bildteil-v2", "gestalten-2-vertiefung-fenster-v1", "gestalten-2-mischung-v1"]),
                Gruppe("Spuren entdecken",
                       "Ich habe mit einem Gegenstand zwei verschiedene Spuren erzeugt und den Unterschied gezeigt.",
                       ["gestalten-2-spur-v1", "gestalten-2-vertiefung-blatt-v1", "gestalten-2-vertiefung-fluss-v1"]),
            ])
        case (.gestalten, 3):
            return Vorlage("gestalten-2-vertiefung-fenster-v1",
                "Ein Bild durch einen selbst gewählten Rahmen betrachten.",
                "Du siehst einen ganzen Ball und nur die Hälfte eines zweiten, weil der erste ihn verdeckt. Welcher wirkt näher?",
                "Der ganz sichtbare Ball liegt vor dem verdeckten Teil des zweiten. Die Überdeckung ist ein Hinweis.", [
                Gruppe("Mit Teilen Tiefe zeigen",
                       "Ich habe zwei Formen übereinandergelegt und ihre Reihenfolge vertauscht.",
                       ["gestalten-3-vertiefung-spielzeug-v1", "gestalten-3-flaeche-v1", "gestalten-3-davor-v1"]),
                Gruppe("Ein Muster verändern",
                       "Ich habe eine Form wiederholt und nur die Richtung ihrer Striche verändert.",
                       ["gestalten-3-vertiefung-schablone-v2", "gestalten-3-muster-v1", "gestalten-3-vertiefung-igel-v1"]),
            ])
        case (.gestalten, 4):
            return Vorlage("gestalten-3-davor-v1",
                "An einer Überdeckung erkennen, was vorne liegt.",
                "Ein Ball rollt hinter eine Kiste. Wie zeigst du den Moment, in dem er halb verdeckt ist?",
                "Zeichne die Kante der Kiste durchgehend. Die Linie des Balls endet an der Kante und setzt erst dahinter wieder ein.", [
                Gruppe("Bewegung in Bildern erzählen",
                       "Ich habe drei Bilder aus einer Blickrichtung gezeichnet und im mittleren etwas verdeckt.",
                       ["gestalten-4-sicht-v1", "gestalten-4-vertiefung-sprung-v1", "gestalten-4-kriterium-v1"]),
                Gruppe("Helligkeit und Spuren vergleichen",
                       "Ich habe eine Figur vor zwei Hintergründen ausprobiert und gezeigt, warum sie verschieden auffällt.",
                       ["gestalten-4-vertiefung-himmel-v1", "gestalten-4-kontrast-v1", "gestalten-4-vertiefung-felsen-v2"]),
            ])
        case (.gestalten, 5):
            return Vorlage("gestalten-4-sicht-v1",
                "Eine Szene aus verschiedenen Blickrichtungen vorstellen.",
                "Zwei gleich grosse Bäume stehen unterschiedlich weit weg. Was könntest du auf einem Bild verändern, damit einer weiter hinten wirkt?",
                "Ich kann den fernen Baum kleiner zeichnen oder ihn teilweise vom vorderen verdecken. Beide Mittel lassen sich verbinden.", [
                Gruppe("Eine Bühne mit Tiefe bauen",
                       "Ich habe Vordergrund und Hintergrund angeordnet und den Bildausschnitt geprüft.",
                       ["gestalten-5-tiefe-v1", "gestalten-5-ausschnitt-v1", "gestalten-5-vertiefung-kulisse-v1"]),
                Gruppe("Von der Form zum Abdruck",
                       "Ich habe vor dem Abdruck markiert, welche Flächen Farbe hinterlassen und wie die Schrift erscheint.",
                       ["gestalten-5-druck-v1", "gestalten-5-vertiefung-negativ-v1"]),
                Gruppe("Veränderung Bild für Bild",
                       "Ich habe mit drei Bildern eine Bewegung gezeigt.",
                       ["gestalten-5-vertiefung-film-v1"]),
            ])
        case (.gestalten, 6):
            return Vorlage("gestalten-5-ausschnitt-v1",
                "Eine Entscheidung im Bild an einem sichtbaren Detail erklären.",
                "Ein Plakat zeigt viele gleich grosse Wörter in derselben Farbe. Wie kannst du nur einen Begriff hervorheben?",
                "Vergrössere zum Beispiel das eine Wort oder ändere nur seinen Helligkeitskontrast. Prüfe aus der Ferne, ob es zuerst auffällt.", [
                Gruppe("Entwerfen und prüfen",
                       "Ich habe zwei Fassungen mit nur einem Unterschied verglichen und meine Wahl am Plakat begründet.",
                       ["gestalten-6-vertiefung-plakate-v1", "gestalten-6-entwurf-v1", "gestalten-6-beleg-v2"]),
                Gruppe("Bildraum und Ausschnitt",
                       "Ich habe eine Szene mit zwei Tiefenebenen gezeigt und durch den Rahmen eine Aussage verändert.",
                       ["gestalten-6-perspektive-v2", "gestalten-6-vertiefung-berge-v1", "gestalten-6-vertiefung-spiegel-v2"]),
            ])
        case (.technik, 1):
            return Vorlage(nil,
                "Ein Blatt flach hinlegen und knicken.",
                "Wo berührt ein Blatt den Tisch, wenn es wie ein Zelt steht?",
                "An zwei unteren Kanten. Fahre beide mit dem Finger nach. Die Falte ist oben.", [
                Gruppe("Papier zum Stehen bringen",
                       "Ich habe die Fussbreite meines Zelts verändert und die beiden Formen verglichen.",
                       ["technik-1-stoff-v1", "technik-1-falten-v1", "technik-1-vertiefung-turm-v1"]),
                Gruppe("Form und Aufgabe verbinden",
                       "Ich habe für einen runden Behälter einen passenden Deckel oder ein Halteband geplant.",
                       ["technik-1-rollen-v1", "technik-1-vertiefung-dose-v1", "technik-1-vertiefung-band-v1"]),
            ])
        case (.technik, 2):
            return Vorlage("technik-1-vertiefung-dose-v1",
                "Eine Hülle und ihren Inhalt vergleichen.",
                "Eine Karte ist breiter als die Öffnung ihrer Tasche. Was könntest du ändern, ohne die Karte zu knicken?",
                "Ich könnte die Öffnung und die Tasche breiter machen. Dann prüfe ich, ob die Karte hineinpasst und wieder herauskommt.", [
                Gruppe("Eine Tasche planen",
                       "Ich habe eine Öffnung mit dem Inhalt verglichen und eine lösbare Verbindung gefunden.",
                       ["technik-2-plan-v1", "technik-2-vertiefung-tasche-v1", "technik-2-verbinden-v1"]),
                Gruppe("Eine Spur lenken",
                       "Ich habe gezeigt, wie ein Rand oder eine Neigung die Richtung verändern kann.",
                       ["technik-2-vertiefung-bahn-v1", "technik-2-vertiefung-dach-v1"]),
                Gruppe("Ein Band schmücken",
                       "Ich habe ein Muster erfunden und sein kleinstes wiederkehrendes Stück gezeigt.",
                       ["technik-2-faden-v1"]),
            ])
        case (.technik, 3):
            return Vorlage("technik-2-faden-v1",
                "Bei einem Band die wiederkehrende Folge erkennen.",
                "Ein Streifen verläuft über, unter, über, unter. Wie geht das Muster weiter?",
                "Als Nächstes geht er wieder über den anderen Streifen. «Über, unter» wiederholt sich.", [
                Gruppe("Eine Webreihe prüfen",
                       "Ich habe die erste falsche Stelle markiert und den Wechsel neu gelegt.",
                       ["technik-3-weben-v1", "technik-3-vertiefung-webrahmen-v1"]),
                Gruppe("Zugaben einplanen",
                       "Ich habe die Länge gemessen und gezeigt, welcher Teil beim Umlegen verschwindet.",
                       ["technik-3-messen-v2", "technik-3-vertiefung-saum-v1"]),
                Gruppe("Eine Lücke überbrücken",
                       "Ich habe zwei Papierformen über derselben Lücke verglichen und die Stützen eingezeichnet.",
                       ["technik-3-modell-v2", "technik-3-vertiefung-bruecke-v1"]),
            ])
        case (.technik, 4):
            return Vorlage("technik-3-modell-v2",
                "Am Modell bewegliche und feste Teile unterscheiden.",
                "Du willst, dass sich ein Papierrad dreht. Was passiert, wenn seine ganze Rückseite festklebt?",
                "Das Rad bleibt stehen. Es braucht eine bewegliche Verbindung am Drehpunkt und rundherum Platz.", [
                Gruppe("Räder in Bewegung bringen",
                       "Ich habe die Drehpunkte und die Drehrichtung jedes Rads mit Pfeilen markiert.",
                       ["technik-4-vertiefung-rad-v1", "technik-4-bewegung-v1"]),
                Gruppe("Eine Hülle schliessen",
                       "Ich habe an einem Entwurf die Zugabe, die Verbindung und die verbleibende Öffnung eingezeichnet.",
                       ["technik-4-schnitt-v1", "technik-4-vertiefung-kissen-v1", "technik-4-vertiefung-lasche-v1"]),
                Gruppe("Material vergleichen",
                       "Ich habe zwei Materialien unter denselben Bedingungen geprüft.",
                       ["technik-4-vergleich-v1"]),
            ])
        case (.technik, 5):
            return Vorlage("technik-4-schnitt-v1",
                "Beim Planen den Platz für eine Verbindung mitrechnen.",
                "Ein Stück Stoff soll nach dem Umlegen 12 Zentimeter breit sein. Links und rechts brauchst du je 1 Zentimeter mehr. Wie breit planst du?",
                "14 Zentimeter. Ich rechne beide Ränder dazu. Die Richtung eines Musters muss ich getrennt prüfen.", [
                Gruppe("Stoff sinnvoll einteilen",
                       "Ich habe zwei Anordnungen verglichen und Musterrichtung und Reststücke eingezeichnet.",
                       ["technik-5-vertiefung-stoff-v1", "technik-5-muster-v2"]),
                Gruppe("Einen Bauplan verbessern",
                       "Ich habe zuerst eine Eigenschaft geändert und das Ergebnis für Halt oder Beweglichkeit festgehalten.",
                       ["technik-5-vertiefung-gummi-v1", "technik-5-protokoll-v1", "technik-5-massstab-v2", "technik-5-vertiefung-bank-v1"]),
            ])
        case (.technik, 6):
            return Vorlage("technik-5-protokoll-v1",
                "Eine Probe und ihre Änderung beschreiben.",
                "Zwei Flicken haben verschiedene Grössen und verschiedene Befestigungen. Kannst du allein daraus die bessere Befestigung bestimmen?",
                "Nein. Für einen Vergleich sollten Grösse und Material gleich bleiben. Nur die Befestigung wird verändert.", [
                Gruppe("Eine Reparatur planen",
                       "Ich habe die beschädigte Stelle gemessen und zwei Lösungen nach Halt und Materialbedarf verglichen.",
                       ["technik-6-test-v1", "technik-6-vertiefung-flicken-v1", "technik-6-verbrauch-v2", "technik-6-vertiefung-verschnitt-v2"]),
                Gruppe("Ein Verfahren nachvollziehen",
                       "Ich habe an einem Zahnradmodell die Schritte vom ersten bis zum letzten Rad erklärt.",
                       ["technik-6-vertiefung-wechsel-v1", "technik-6-nachweis-v1"]),
            ])
        case (.sport, 1):
            return Vorlage(nil,
                "Auf einem Plan links und rechts zeigen.",
                "Vor deiner Figur liegt ein Stein. Links ist der Weg frei. Wohin kannst du die Figur zuerst schieben?",
                "Zum Beispiel nach links. Erst wenn der Weg frei ist, geht es weiter nach vorne.", [
                Gruppe("Einen freien Weg zeigen",
                       "Ich habe auf dem Plan zwei Wege um ein Hindernis gefunden.",
                       ["sport-1-richtung-v2", "sport-1-vertiefung-ball-v1"]),
                Gruppe("Treffer prüfen",
                       "Ich habe bei einem Treffer am Rand die vereinbarte Regel benutzt.",
                       ["sport-1-punkte-v2", "sport-1-vertiefung-treffer-v1"]),
                Gruppe("Eine Folge erfinden",
                       "Ich habe einen Gruss vorgemacht oder gezeichnet und eine Bewegung verändert.",
                       ["sport-1-folge-v1", "sport-1-vertiefung-spiegel-v1"]),
            ])
        case (.sport, 2):
            return Vorlage("sport-1-folge-v1",
                "Die Reihenfolge von Zeichen beachten.",
                "Deine Figur bewegt sich bei Grün und wartet bei Rot. Was tut sie bei Grün, Rot, Grün?",
                "Sie bewegt sich, wartet und bewegt sich wieder. Für den Wechsel zählt das jeweilige Signal.", [
                Gruppe("Rollen nach Signal wechseln",
                       "Ich habe vor und nach dem Signal gezeigt, wer welche Rolle hat.",
                       ["sport-2-signal-v1", "sport-2-wechsel-v2", "sport-2-vertiefung-fangen-v1"]),
                Gruppe("Einen Weg im Takt planen",
                       "Ich habe auf einem Weg zwei Pausen eingezeichnet und die Folge im eigenen Tempo gezeigt.",
                       ["sport-2-muster-v1", "sport-2-vertiefung-trommel-v1", "sport-2-vertiefung-platz-v1"]),
            ])
        case (.sport, 3):
            return Vorlage("sport-2-signal-v1",
                "Eine Bewegungsregel mit einem Signal verbinden.",
                "Ein Stab darf nur im markierten Feld übergeben werden. Eine Figur steht noch davor. Reicht das Signal allein?",
                "Nein. Für diese Regel muss die Übergabe auch am richtigen Ort stattfinden. Zeige die Grenze auf einem Plan.", [
                Gruppe("Eine Übergabe planen",
                       "Ich habe Ort und Zeichen für die Übergabe auf zwei möglichen Wegen markiert.",
                       ["sport-3-staffel-v2", "sport-3-vertiefung-stab-v1", "sport-3-vertiefung-foto-v1"]),
                Gruppe("Einen Spielzug verändern",
                       "Ich habe einen gesperrten Weg ersetzt und geprüft, ob der neue Spielzug nach den Regeln zählt.",
                       ["sport-3-bogen-v2", "sport-3-vertiefung-pass-v1", "sport-3-spielregel-v1"]),
            ])
        case (.sport, 4):
            return Vorlage("sport-3-bogen-v2",
                "Eine freie Linie auf einem Spielfeld erkennen.",
                "Auf dem Plan steht eine Figur genau zwischen Ball und Ziel. Ist ein gerader Pass dorthin frei?",
                "Nein. Die Figur liegt auf der Verbindung. Verschiebe das Ziel seitlich und prüfe die neue Linie.", [
                Gruppe("Eine Lücke erkennen",
                       "Ich habe vor und nach einem Schritt eingezeichnet, wie sich die freie Passlinie ändert.",
                       ["sport-4-vertiefung-freilauf-v1", "sport-4-beobachtung-v2"]),
                Gruppe("Gemeinsam einsetzen",
                       "Ich habe für zwei Figuren Start, Reihenfolge und gemeinsamen Einsatz gezeigt.",
                       ["sport-4-choreo-v1", "sport-4-vertiefung-duett-v1"]),
                Gruppe("Zeiten vergleichen",
                       "Ich habe Zwischenzeiten auf derselben Strecke von der Gesamtzeit unterschieden.",
                       ["sport-4-zeit-v1", "sport-4-vertiefung-gleichmass-v2"]),
            ])
        case (.sport, 5):
            return Vorlage("sport-4-vertiefung-freilauf-v1",
                "Zwischen einem freien Ziel und einem freien Weg unterscheiden.",
                "Die Mitspielerin steht allein. Dazwischen steht ein Gegner. Ist der direkte Passweg frei?",
                "Nein. Die Mitspielerin ist frei, aber auf der direkten Linie steht jemand. Prüfe eine seitliche Bewegung.", [
                Gruppe("Eine Passlücke öffnen",
                       "Ich habe zwei Positionen auf einem Plan verglichen und erklärt, wann ein Passweg frei wird.",
                       ["sport-5-taktik-v1", "sport-5-vertiefung-deckung-v1"]),
                Gruppe("Eine Karte ausrichten",
                       "Ich habe den Plan gedreht und ein festes Merkmal zur Orientierung genutzt.",
                       ["sport-5-orientierung-v1", "sport-5-vertiefung-route-v1"]),
                Gruppe("Akzente setzen",
                       "Ich habe den betonten Schlag in einer Bewegungsfolge markiert.",
                       ["sport-5-rhythmus-v2", "sport-5-vertiefung-akzent-v1"]),
            ])
        case (.sport, 6):
            return Vorlage("sport-5-taktik-v1",
                "Ein freies Ziel und einen freien Passweg zusammen prüfen.",
                "Zwei Ziele sind frei, aber nur der Weg nach rechts ist offen. Welche Möglichkeit hast du nach dieser Passregel?",
                "Ein direkter Pass nach rechts ist möglich. Für das andere Ziel müsste sich die Situation erst ändern.", [
                Gruppe("Ein Spiel für alle planen",
                       "Ich habe freie Passwege markiert und eine Änderung vorgeschlagen, die mehr Kindern Ballkontakte ermöglicht.",
                       ["sport-6-teilung-v2", "sport-6-plan-v2", "sport-6-vertiefung-felder-v1"]),
                Gruppe("Regeln fair anwenden",
                       "Ich habe vor dem Vergleich zweier Spielstände dieselbe Zonenregel geprüft.",
                       ["sport-6-vergleich-v1", "sport-6-vertiefung-linienball-v1"]),
                Gruppe("Eine Folge verbinden",
                       "Ich habe den Übergang zwischen zwei Standbildern gezeigt oder beschrieben.",
                       ["sport-6-vertiefung-folge-v1"]),
            ])
        case (.bne, 1):
            return Vorlage(nil,
                "Abwechselnd sprechen und zuhören.",
                "Drei Kinder möchten spielen. Es gibt zwei Plätze. Wer soll in der zweiten Runde sicher drankommen?",
                "Das Kind, das in der ersten Runde gewartet hat. Sprecht ab, wer als Nächstes wartet.", [
                Gruppe("Alle ins Spiel holen",
                       "Ich habe gezeigt, wer wartet, und nach den Wünschen der Kinder gefragt.",
                       ["bne-1-reden-v1", "bne-1-teilen-v1", "bne-1-mitspielen-zusatz", "bne-1-gefuehle-zusatz"]),
                Gruppe("Auf Dinge und Tiere achten",
                       "Ich habe etwas zum Wiederverwenden gefunden und geprüft, ob ich es einem Tier wegnehmen würde.",
                       ["bne-1-nochmal-v1", "bne-1-spuren-zusatz"]),
            ])
        case (.bne, 2):
            return Vorlage("bne-1-reden-v1",
                "Den Wunsch einer anderen Person wiedergeben.",
                "Ein Kind möchte lesen, ein anderes trommeln. Was wünscht sich jedes Kind?",
                "Das erste möchte in Ruhe lesen. Das zweite möchte Musik machen. Beide könnten verschiedene Plätze oder Zeiten nutzen.", [
                Gruppe("Wünsche freundlich klären",
                       "Ich habe zwei Wünsche mit eigenen Worten gesagt und nachgefragt, ob ich sie richtig verstanden habe.",
                       ["bne-2-wunsch-v1", "bne-2-ichsatz-zusatz", "bne-2-namen-zusatz"]),
                Gruppe("Gemeinsam Dinge nutzen",
                       "Ich habe für einen Platz zum Zeichnen überlegt, was wir ausleihen, weiterverwenden und ausschalten können.",
                       ["bne-2-tausch-v1", "bne-2-papier-v1", "bne-2-licht-zusatz"]),
            ])
        case (.bne, 3):
            return Vorlage("bne-2-papier-v1",
                "Erkennen, was nach einer Nutzung übrig bleibt.",
                "Ein Apfel kommt lose in einer Dose mit. Ein anderer steckt in Folie und in derselben Art Dose. Was bleibt nach dem Essen zusätzlich übrig?",
                "Beim zweiten Apfel bleibt die Folie übrig. Für einen grösseren Vergleich müsste ich auch die Nutzung der Dose betrachten.", [
                Gruppe("Mit weniger Resten planen",
                       "Ich habe beim Znüni Verpackungen und Reste verglichen und eine Menge dazugeschrieben.",
                       ["bne-3-verpackung-v1", "bne-3-buffet-zusatz", "bne-3-wasser-v1"]),
                Gruppe("Ideen verständlich machen",
                       "Ich habe ein Zeichen für einen gemeinsamen Platz entworfen und geprüft, was es verspricht.",
                       ["bne-3-platz-v1", "bne-3-zeichen-zusatz", "bne-3-werbung-zusatz"]),
            ])
        case (.bne, 4):
            return Vorlage("bne-3-platz-v1",
                "Zwei Bedürfnisse am selben Ort erkennen.",
                "Ein Fest findet auf einer Bühne mit Treppe statt. Alle dürfen auftreten. Ist damit der Zugang für alle geklärt?",
                "Nein. Wer die Treppe nicht nutzen kann, braucht einen geeigneten zweiten Zugang. Frag nach, was gebraucht wird.", [
                Gruppe("Zugang und Zeit teilen",
                       "Ich habe zwei Bedürfnisse erfragt und einen Plan für Zugang und Redezeit vorgeschlagen.",
                       ["bne-4-nachfragen-zusatz", "bne-4-zugang-zusatz", "bne-4-teilenfair-v1"]),
                Gruppe("Beobachtungen über Zeit vergleichen",
                       "Ich habe notiert, was in welchem Zeitraum gezählt wurde und welche Monate fehlen.",
                       ["bne-4-wege-v1", "bne-4-blueten-zusatz"]),
                Gruppe("Ein Ding weiterverwenden",
                       "Ich habe vor dem Ersetzen geprüft, welcher Teil sich reparieren lässt.",
                       ["bne-4-reparatur-v1"]),
            ])
        case (.bne, 5):
            return Vorlage("bne-4-wege-v1",
                "Bei einer Zahl nach der Grösse der Gruppe fragen.",
                "Vier Kinder teilen acht Früchte, zehn Kinder teilen zwanzig. In welcher Gruppe gibt es bei gleicher Verteilung mehr pro Kind?",
                "In beiden Gruppen bekommt jedes Kind zwei Früchte. Die Gesamtzahlen allein reichen für den Vergleich nicht.", [
                Gruppe("Eine Reise vergleichen",
                       "Ich habe für zwei Reiseideen eine Angabe pro Person verglichen und eine offene Frage zum Weg gestellt.",
                       ["bne-5-vergleich-v1", "bne-5-verteilung-v1", "bne-5-wege-zusatz"]),
                Gruppe("Eine Entscheidung begründen",
                       "Ich habe eine Meinung begründet und erklärt, wessen Zustimmung vor einem Foto fehlt.",
                       ["bne-5-zweck-v1", "bne-5-meinung-zusatz", "bne-5-bildrechte-zusatz"]),
            ])
        case (.bne, 6):
            return Vorlage("bne-5-meinung-zusatz",
                "Bei einer Entscheidung mehrere Interessen erkennen.",
                "Nur die Fussballgruppe wurde zur Nutzung des Pausenplatzes befragt. Welche Sicht könnte noch fehlen?",
                "Zum Beispiel die von Kindern, die lesen oder sich unterhalten möchten. Ihre Meinung müsste man erst erfragen.", [
                Gruppe("Eine Entscheidung mittragen",
                       "Ich habe zwei Bedürfnisse beschrieben und gezeigt, wie auch die kleinere Gruppe mitreden kann.",
                       ["bne-6-konflikt-v1", "bne-6-stimmen-v1", "bne-6-mitsprache-zusatz"]),
                Gruppe("Eine Prognose untersuchen",
                       "Ich habe die Quelle einer Vorhersage geprüft und überlegt, ob eine Wirkung nur an einen anderen Ort verschoben wird.",
                       ["bne-6-quellen-zusatz", "bne-6-zukunft-v1", "bne-6-gesamtwirkung-zusatz"]),
            ])
        default: return nil
        }
    }
}
