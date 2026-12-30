/// Der gesprochene Satz ist unabhängig von den Lösungen der Übungen.
/// Das Kind kann ihn zuerst hören, mitlesen und die Bedeutung vergleichen.
public struct Sprachbeispiel: Sendable {
    public let original: String
    public let deutsch: String
    public let auftrag: String
    public let hinweis: String

    public static func beispiel(id: String) -> Sprachbeispiel? { beispiele[id] }

    private static let beispiele: [String: Sprachbeispiel] = {
        var alle = [String: Sprachbeispiel]()
        for zeile in texte.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard f.count == 5, !f.contains(""), f[3].hasSuffix("?"),
                  f[4] != f[2], alle[f[0]] == nil else { continue }
            alle[f[0]] = Sprachbeispiel(original: f[1], deutsch: f[2], auftrag: f[3], hinweis: f[4])
        }
        return alle
    }()

    private static let texte = """
    englisch-3-farbe-v1|Look! A yellow bus and a red ball.|Schau! Ein gelber Bus und ein roter Ball.|Welche Farbe hat der Bus und welche hat der Ball?|Achte zweimal auf das Wort direkt vor dem Gegenstand.
    englisch-3-tiere-v1|A little bird sings.|Ein kleiner Vogel singt.|Welches Tier hörst du und was tut es?|Finde zuerst das Tier. Das letzte Wort sagt dir, was es tut.
    englisch-3-gruss-v1|Good morning, Sam. See you later!|Guten Morgen, Sam. Bis später!|Zu welcher Tageszeit wird Sam begrüsst?|Achte auf das zweite Wort der Begrüssung.
    englisch-3-name-zusatz|What’s your name? My name is Kim.|Wie heisst du? Ich heisse Kim.|Wer verrät hier seinen Namen?|Die zweite Stimme antwortet. Höre bis zum Schluss.
    englisch-3-move-zusatz|Touch your nose. Now clap twice!|Berühre deine Nase. Klatsche jetzt zweimal!|Was machst du zuerst und wie oft klatschst du danach?|Zeige die erste Bewegung. Zähle dann bei der zweiten mit.
    englisch-3-food-zusatz|I like apples and cheese.|Ich mag Äpfel und Käse.|Welche beiden Dinge mag das Kind essen?|Das kleine Wort in der Mitte verbindet die beiden Lebensmittel.
    englisch-4-lage-v1|The key is under the chair.|Der Schlüssel liegt unter dem Stuhl.|Wo liegt der Schlüssel im Vergleich zum Stuhl?|Achte auf das kurze Wort direkt nach dem Verb. Zeige die Stelle mit der Hand.
    englisch-4-zahl-v1|Fifteen, fifty. Sixteen, sixty.|Fünfzehn, fünfzig. Sechzehn, sechzig.|Welche Zahl ist in jedem Paar grösser?|Achte auf das Ende. Hörst du am Schluss ein N, liegt die Zahl hier zwischen zehn und zwanzig.
    englisch-4-wunsch-v1|Can I have a glass of water, please?|Kann ich bitte ein Glas Wasser haben?|Was soll im Glas sein?|Höre auf das Wort zwischen dem Glas und der höflichen Bitte.
    englisch-4-weather-zusatz|It’s cloudy in London today.|In London ist es heute bewölkt.|Wie sieht der Himmel heute in London aus?|Das Wetterwort steht noch vor dem Namen der Stadt.
    englisch-4-can-zusatz|Can you swim? Yes, I can.|Kannst du schwimmen? Ja, das kann ich.|Was möchte eine Person wissen und wie antwortet die andere?|Höre auf die Bewegung in der Frage und auf das erste Wort der Antwort.
    englisch-4-bag-zusatz|I have a pencil, but I need a ruler.|Ich habe einen Bleistift, aber ich brauche ein Lineal.|Was hat das Kind schon und was fehlt ihm?|Teile den Satz in zwei Hälften. In der zweiten hörst du, was noch gebraucht wird.
    englisch-5-uhr-v1|The train leaves at half past five.|Der Zug fährt um halb sechs ab.|Um welche Zeit fährt der Zug ab?|Im Englischen nennt man die Stunde, die schon angefangen hat. Zähle eine halbe Stunde dazu.
    englisch-5-weg-v1|Go straight on. Turn right at the park.|Geh geradeaus. Biege beim Park rechts ab.|Wo und in welche Richtung biegst du ab?|Der erste Satz schickt dich geradeaus. Im zweiten hörst du Richtung und Ort.
    englisch-5-vergleich-v1|My bike is smaller than your bike.|Mein Velo ist kleiner als deines.|Welches der beiden Velos ist grösser?|Höre zuerst, wem das kleinere Velo gehört. Entscheide dann, welches übrig bleibt.
    englisch-5-help-zusatz|Could you speak more slowly, please?|Könntest du bitte langsamer sprechen?|Was soll die andere Person beim Sprechen ändern?|Es geht um das Tempo. Achte auf die beiden Wörter vor der höflichen Schlussformel.
    englisch-5-days-zusatz|I visit my uncle on Thursday.|Am Donnerstag besuche ich meinen Onkel.|Wen besuche ich und an welchem Tag?|Du hörst zuerst, wer besucht wird. Am Ende folgt der Wochentag.
    englisch-5-sports-zusatz|I play football. My sister plays basketball.|Ich spiele Fussball. Meine Schwester spielt Basketball.|Wer spielt welche Sportart?|Achte darauf, wann die Schwester ins Spiel kommt. Davor erzählt die Person von sich.
    englisch-6-ausnahme-v1|The pool is open every day except Tuesday.|Das Schwimmbad ist jeden Tag ausser am Dienstag geöffnet.|An welchem Tag bleibt das Schwimmbad geschlossen?|Suche das Wort, das eine Ausnahme einleitet. Achte auf den Tag, der direkt danach kommt.
    englisch-6-einladung-v1|Meet me outside the cinema at seven. Bring your ticket.|Triff mich um sieben vor dem Kino. Bring dein Billett mit.|Wo trefft ihr euch, wann und was bringst du mit?|Notiere Ort und Zeit aus dem ersten Satz. Der zweite nennt den Gegenstand.
    englisch-6-zeitfolge-v1|Before I went to school, I fed the rabbit.|Bevor ich zur Schule ging, fütterte ich das Kaninchen.|Was passierte früher, der Schulweg oder das Füttern?|Der Satz beginnt mit einer Zeitangabe. Die zuerst genannte Handlung muss nicht zuerst passiert sein.
    englisch-6-request-zusatz|Could I borrow your book? Of course!|Könnte ich dein Buch ausleihen? Natürlich!|Was möchte jemand ausleihen und wie lautet die Antwort?|Höre auf das letzte Wort der Frage. Die kurze Antwort zeigt, ob es erlaubt ist.
    englisch-6-because-zusatz|I’m wearing a coat because it’s cold outside.|Ich trage einen Mantel, weil es draussen kalt ist.|Warum trägt die Person einen Mantel?|Die zweite Satzhälfte nennt den Grund für die Kleidung.
    englisch-6-plan-zusatz|We’re going to visit the museum on Saturday.|Wir haben vor, am Samstag das Museum zu besuchen.|Was ist für welchen Wochentag geplant?|Achte auf den Ort nach dem Verb für Besuchen und den Tag am Schluss.
    franzoesisch-3-gruss-v1|Bonjour, Léa ! À demain !|Guten Tag, Léa! Bis morgen!|Wen begrüsst die Person und wann sehen sich die beiden wieder?|Nach dem Gruss hörst du den Namen. Das letzte Wort sagt dir, wann sie sich wiedersehen.
    franzoesisch-3-farbe-v1|Voici un vélo vert.|Hier ist ein grünes Velo.|Was siehst du und welche Farbe hat es?|Im Französischen hörst du hier den Gegenstand vor seiner Farbe.
    franzoesisch-3-familie-v1|Voici ma sœur et mon frère.|Das sind meine Schwester und mein Bruder.|Welche beiden Personen stellt das Kind vor?|Hör zweimal hin. Auf jedes der beiden Wörter für mein oder meine folgt eine Person.
    franzoesisch-3-prenom-zusatz|Tu t’appelles comment ? Je m’appelle Noé.|Wie heisst du? Ich heisse Noé.|Wie heisst die Person, die antwortet?|Höre auf den Namen ganz am Ende der Antwort.
    franzoesisch-3-animaux-zusatz|Je vois un chat et un lapin.|Ich sehe eine Katze und ein Kaninchen.|Welche zwei Tiere sieht die Person?|Stell dir beim ersten Tier ein Bild vor. Nach dem Bindewort kommt ein zweites Tier.
    franzoesisch-3-corps-zusatz|Montre ton nez, puis tes oreilles !|Zeige deine Nase und danach deine Ohren!|Welche Körperteile sollst du in welcher Reihenfolge zeigen?|Beginne mit einer Stelle im Gesicht. Danach zeigst du auf zwei gleiche Körperteile.
    franzoesisch-4-ort-v1|Le ballon est derrière la porte.|Der Ball ist hinter der Tür.|Wo ist der Ball im Verhältnis zur Tür?|Höre auf das Wort zwischen dem Ball und der Tür. Zeichne die Tür als Strich.
    franzoesisch-4-snack-v1|Je voudrais une pomme, s’il vous plaît.|Ich hätte gern einen Apfel, bitte.|Welches Lebensmittel möchte die Person?|Der Wunsch steht vor der höflichen Wendung am Schluss.
    franzoesisch-4-monat-v1|Mon anniversaire est en juillet.|Ich habe im Juli Geburtstag.|In welchem Monat ist der Geburtstag?|Höre auf das letzte Wort. Verwechsle die beiden Sommermonate mit ähnlichem Anfang nicht.
    franzoesisch-4-gout-zusatz|J’aime le fromage et les poires.|Ich mag Käse und Birnen.|Welche zwei Lebensmittel mag die Person?|Eine Sache ist in der Einzahl, die andere in der Mehrzahl. Achte auf die Wörter davor.
    franzoesisch-4-ecole-zusatz|Ferme le livre et ouvre ton cahier.|Schliesse das Buch und öffne dein Heft.|Was schliesst du und was öffnest du danach?|Mach die zwei Handbewegungen mit. Ordne jeder Bewegung den passenden Gegenstand zu.
    franzoesisch-4-semaine-zusatz|Mercredi, je joue au football.|Am Mittwoch spiele ich Fussball.|An welchem Tag spielt das Kind und welche Sportart ist es?|Der Satz beginnt mit dem Wochentag und endet mit der Sportart.
    franzoesisch-5-einladung-v1|Rendez-vous samedi à dix heures devant la bibliothèque.|Wir treffen uns am Samstag um zehn Uhr vor der Bibliothek.|Wo trefft ihr euch und zu welcher Zeit?|Höre einmal nur auf Tag und Uhrzeit. Achte beim zweiten Mal auf den Ort und die genaue Stelle.
    franzoesisch-5-weg-v1|Tourne à droite après le pont.|Biege nach der Brücke rechts ab.|Biegst du vor oder nach der Brücke ab und in welche Richtung?|Die Richtung hörst du zuerst. Ein weiteres Wort ordnet den Weg zur Brücke.
    franzoesisch-5-menge-v1|Il y a seize livres, six sacs et dix-sept crayons sur la table.|Auf dem Tisch liegen sechzehn Bücher, sechs Taschen und siebzehn Stifte.|Wie viele Bücher, Taschen und Stifte sind es jeweils?|Zeichne drei Spalten. Höre auf die Zahl direkt vor jedem Ding. Eines der Zahlwörter hat zwei Teile.
    franzoesisch-5-mon-zusatz|Voici mon frère, ma sœur et mes parents.|Das sind mein Bruder, meine Schwester und meine Eltern.|Welche Familienmitglieder stellt die Person vor?|Zwei Personen werden einzeln genannt. Das letzte Wort fasst zwei weitere Personen zusammen.
    franzoesisch-5-aide-zusatz|Je n’ai pas compris. Tu peux répéter ?|Ich habe es nicht verstanden. Kannst du es wiederholen?|Worum bittet die Person und warum?|Der erste Satz verneint etwas. Der zweite schlägt vor, was helfen könnte.
    franzoesisch-5-ville-zusatz|J’habite à Lausanne, près du lac.|Ich wohne in Lausanne, in der Nähe des Sees.|In welcher Stadt wohnt die Person und was liegt in der Nähe?|Höre auf den Ortsnamen und dann auf das, was nach der kleinen Pause folgt.
    franzoesisch-6-verneinung-v1|Je joue du piano. Je ne joue pas de guitare.|Ich spiele Klavier. Ich spiele keine Gitarre.|Welches Instrument spielt die Person und welches nicht?|Achte darauf, in welchem Satz das Verb von zwei kleinen Wörtern eingerahmt wird.
    franzoesisch-6-folge-v1|Avant de sortir, je fais mes devoirs.|Bevor ich nach draussen gehe, mache ich meine Hausaufgaben.|Was passiert zuerst, die Hausaufgaben oder das Hinausgehen?|Höre besonders auf den Satzanfang. Das Ereignis, das zuerst genannt wird, kann später stattfinden.
    franzoesisch-6-verschoben-v1|La visite du mardi est reportée au jeudi.|Der Besuch vom Dienstag wird auf Donnerstag verschoben.|An welchem Tag war der Besuch geplant und wann findet er jetzt statt?|Höre auf die beiden Wochentage. Der zweite ist der neue Termin.
    franzoesisch-6-meteo-zusatz|Il pleut. Je prends mon parapluie.|Es regnet. Ich nehme meinen Regenschirm mit.|Was nimmt die Person mit und weshalb?|Stell dir zuerst das Wetter vor. Höre im zweiten Satz auf den Gegenstand, der dazu passt.
    franzoesisch-6-raison-zusatz|Je marche doucement parce que le bébé dort.|Ich gehe leise, weil das Baby schläft.|Weshalb spricht die Person leise?|Nach dem Wort für den Grund hörst du, was jemand anderes gerade tut.
    franzoesisch-6-projet-zusatz|Demain, nous allons préparer un gâteau.|Morgen wollen wir einen Kuchen backen.|Was wollen die Personen machen und wann?|Am Anfang hörst du die Zeit. Das letzte Wort nennt das Ergebnis ihrer Arbeit.
    """
}
