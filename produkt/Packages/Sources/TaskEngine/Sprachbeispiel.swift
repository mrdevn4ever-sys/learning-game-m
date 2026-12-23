/// Der gesprochene Satz ist unabhängig von den Lösungen der Übungen.
/// Das Kind kann ihn zuerst hören, mitlesen und die Bedeutung vergleichen.
public struct Sprachbeispiel: Sendable {
    public let original: String
    public let deutsch: String

    public static func beispiel(id: String) -> Sprachbeispiel? { beispiele[id] }

    private static let beispiele: [String: Sprachbeispiel] = {
        var alle = [String: Sprachbeispiel]()
        for zeile in texte.split(whereSeparator: \.isNewline) {
            let f = zeile.split(separator: "|").map(String.init)
            guard f.count == 3 else { continue }
            alle[f[0]] = Sprachbeispiel(original: f[1], deutsch: f[2])
        }
        return alle
    }()

    private static let texte = """
    englisch-3-farbe-v1|Look! A yellow bus.|Schau! Ein gelber Bus.
    englisch-3-tiere-v1|A little bird sings.|Ein kleiner Vogel singt.
    englisch-3-gruss-v1|Good morning, Sam. See you later!|Guten Morgen, Sam. Bis später!
    englisch-3-name-zusatz|What’s your name? My name is Kim.|Wie heisst du? Ich heisse Kim.
    englisch-3-move-zusatz|Touch your nose. Now clap twice!|Berühre deine Nase. Klatsche jetzt zweimal!
    englisch-3-food-zusatz|I like apples and cheese.|Ich mag Äpfel und Käse.
    englisch-4-lage-v1|The key is under the chair.|Der Schlüssel liegt unter dem Stuhl.
    englisch-4-zahl-v1|Fifteen, fifty. Sixteen, sixty.|Fünfzehn, fünfzig. Sechzehn, sechzig.
    englisch-4-wunsch-v1|Can I have a glass of water, please?|Kann ich bitte ein Glas Wasser haben?
    englisch-4-weather-zusatz|It’s cloudy in London today.|In London ist es heute bewölkt.
    englisch-4-can-zusatz|Can you swim? Yes, I can.|Kannst du schwimmen? Ja, das kann ich.
    englisch-4-bag-zusatz|I have a pencil, but I need a ruler.|Ich habe einen Bleistift, aber ich brauche ein Lineal.
    englisch-5-uhr-v1|The train leaves at half past five.|Der Zug fährt um halb sechs ab.
    englisch-5-weg-v1|Go straight on. Turn right at the park.|Geh geradeaus. Biege beim Park rechts ab.
    englisch-5-vergleich-v1|My bike is smaller than your bike.|Mein Velo ist kleiner als deines.
    englisch-5-help-zusatz|Could you speak more slowly, please?|Könntest du bitte langsamer sprechen?
    englisch-5-days-zusatz|I visit my uncle on Thursday.|Am Donnerstag besuche ich meinen Onkel.
    englisch-5-sports-zusatz|I play football. My sister plays basketball.|Ich spiele Fussball. Meine Schwester spielt Basketball.
    englisch-6-ausnahme-v1|The pool is open every day except Tuesday.|Das Schwimmbad ist jeden Tag ausser am Dienstag geöffnet.
    englisch-6-einladung-v1|Meet me outside the cinema at seven. Bring your ticket.|Triff mich um sieben vor dem Kino. Bring dein Billett mit.
    englisch-6-zeitfolge-v1|Before I went to school, I fed the rabbit.|Bevor ich zur Schule ging, fütterte ich das Kaninchen.
    englisch-6-request-zusatz|Could I borrow your book? Of course!|Könnte ich dein Buch ausleihen? Natürlich!
    englisch-6-because-zusatz|I’m wearing a coat because it’s cold outside.|Ich trage einen Mantel, weil es draussen kalt ist.
    englisch-6-plan-zusatz|We’re going to visit the museum on Saturday.|Wir haben vor, am Samstag das Museum zu besuchen.
    franzoesisch-3-gruss-v1|Bonjour, Léa ! À demain !|Guten Tag, Léa! Bis morgen!
    franzoesisch-3-farbe-v1|Voici un vélo vert.|Hier ist ein grünes Velo.
    franzoesisch-3-familie-v1|Voici ma sœur et mon frère.|Das sind meine Schwester und mein Bruder.
    franzoesisch-3-prenom-zusatz|Tu t’appelles comment ? Je m’appelle Noé.|Wie heisst du? Ich heisse Noé.
    franzoesisch-3-animaux-zusatz|Je vois un chat et un lapin.|Ich sehe eine Katze und ein Kaninchen.
    franzoesisch-3-corps-zusatz|Montre ton nez, puis tes oreilles !|Zeige deine Nase und danach deine Ohren!
    franzoesisch-4-ort-v1|Le ballon est derrière la porte.|Der Ball ist hinter der Tür.
    franzoesisch-4-snack-v1|Je voudrais une pomme, s’il vous plaît.|Ich hätte gern einen Apfel, bitte.
    franzoesisch-4-monat-v1|Mon anniversaire est en juillet.|Ich habe im Juli Geburtstag.
    franzoesisch-4-gout-zusatz|J’aime le fromage et les poires.|Ich mag Käse und Birnen.
    franzoesisch-4-ecole-zusatz|Ferme le livre et ouvre ton cahier.|Schliesse das Buch und öffne dein Heft.
    franzoesisch-4-semaine-zusatz|Mercredi, je joue au football.|Am Mittwoch spiele ich Fussball.
    franzoesisch-5-einladung-v1|Rendez-vous samedi à dix heures devant la bibliothèque.|Wir treffen uns am Samstag um zehn Uhr vor der Bibliothek.
    franzoesisch-5-weg-v1|Tourne à droite après le pont.|Biege nach der Brücke rechts ab.
    franzoesisch-5-menge-v1|Il y a quinze livres sur la table.|Auf dem Tisch liegen fünfzehn Bücher.
    franzoesisch-5-mon-zusatz|Voici mon frère, ma sœur et mes parents.|Das sind mein Bruder, meine Schwester und meine Eltern.
    franzoesisch-5-aide-zusatz|Je n’ai pas compris. Tu peux répéter ?|Ich habe es nicht verstanden. Kannst du es wiederholen?
    franzoesisch-5-ville-zusatz|J’habite à Lausanne, près du lac.|Ich wohne in Lausanne, in der Nähe des Sees.
    franzoesisch-6-verneinung-v1|Je joue du piano. Je ne joue pas de guitare.|Ich spiele Klavier. Ich spiele keine Gitarre.
    franzoesisch-6-folge-v1|Avant de sortir, je fais mes devoirs.|Bevor ich nach draussen gehe, mache ich meine Hausaufgaben.
    franzoesisch-6-verschoben-v1|La visite du mardi est reportée au jeudi.|Der Besuch vom Dienstag wird auf Donnerstag verschoben.
    franzoesisch-6-meteo-zusatz|Il pleut. Je prends mon parapluie.|Es regnet. Ich nehme meinen Regenschirm mit.
    franzoesisch-6-raison-zusatz|Je marche doucement parce que le bébé dort.|Ich gehe leise, weil das Baby schläft.
    franzoesisch-6-projet-zusatz|Demain, nous allons préparer un gâteau.|Morgen wollen wir einen Kuchen backen.
    """
}
