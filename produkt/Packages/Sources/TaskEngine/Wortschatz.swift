import Foundation

/// Kurze Einheiten direkt aus dem Lernweg. Jeder Ausdruck hat einen Kontext.
/// Ein fehlender Treffer ist bei offenen Übersetzungen kein Fehlernachweis.
public struct Wortpaar: Sendable, Equatable, Identifiable {
    public let original: String
    public let deutsch: String
    public var id: String { original }

    public enum Abgleich: Equatable, Sendable { case leer, passend, schreibweise, vergleichen }

    // Eine andere Wortbedeutung soll nicht als kleiner Schreibfehler gelten.
    private static let andereWörter: [String: Set<String>] = [
        "sur": ["sûr"], "où": ["ou"], "ferme": ["fermé"]
    ]

    /// Gleichbedeutende Formen im Lernkontext. Keine automatische
    /// Anerkennung anderer Wortarten oder bloss ähnlicher Schreibweisen.
    public var weitereFormen: [String] {
        switch (original, deutsch) {
        case ("jump", "springe"): ["spring", "hüpf", "hüpfe"]
        case ("clap", "klatsche"): ["klatsch"]
        case ("touch", "berühre"): ["berühr"]
        case ("half past", "dreissig Minuten nach"): ["eine halbe Stunde nach", "30 Minuten nach"]
        case ("turn left", "biege links ab"): ["bieg links ab"]
        case ("turn right", "biege rechts ab"): ["bieg rechts ab"]
        case ("go straight", "geh geradeaus"): ["gehe geradeaus"]
        case ("again", "noch einmal"): ["nochmals", "noch mal"]
        case ("we boarded", "wir stiegen ein"): ["wir sind eingestiegen"]
        case ("we bought", "wir kauften"): ["wir haben gekauft"]
        case ("un vélo", "ein Velo"): ["ein Fahrrad"]
        case ("montre", "zeige"): ["zeig"]
        case ("ferme", "schliesse"): ["schliess"]
        case ("à midi", "um zwölf Uhr mittags"): ["um zwölf Uhr am Mittag", "um zwölf mittags"]
        case ("tourne", "biege ab"): ["bieg ab"]
        case ("tu peux répéter", "kannst du wiederholen"): ["kannst du das wiederholen", "kannst du das noch einmal sagen"]
        case ("avant de rentrer", "vor der Heimkehr"): ["vor der Rückkehr", "vor dem Heimgehen"]
        case ("près du lac", "in der Nähe des Sees"): ["nahe beim See", "in der Nähe vom See"]
        default: []
        }
    }

    public var merkhilfe: String? {
        switch original {
        case "half past":
            "«Half past two» heisst «halb drei». Starte bei zwei Uhr und gehe eine halbe Stunde weiter. Es ist 2.30 Uhr. Auf Deutsch nennen wir schon die nächste Stunde."
        case "turn left", "turn right":
            "«Bieg» und «biege» passen beide. Zeige mit der Hand die Richtung. Links heisst «left», rechts heisst «right»."
        case "jump":
            "«Spring!» und «Springe!» fordern dich zur gleichen Bewegung auf."
        case "hat":
            "In «a hat» ist «hat» ein Kleidungsstück. Im deutschen Satz «Sie hat einen Hut» ist «hat» ein Verb."
        case "montre":
            "«Montre ta main» fordert dich auf, deine Hand zu zeigen. «La montre» bezeichnet eine Uhr."
        case "ferme":
            "«Ferme la porte» heisst «Schliess die Tür». «La ferme» bezeichnet einen Bauernhof. «Fermé» bedeutet «geschlossen»."
        case "le livre":
            "«Le livre» ist das Buch. Der Artikel ändert die Bedeutung. «Une livre» kann ein Pfund sein."
        case "sur":
            "«Sur la table» heisst «auf dem Tisch». «Sûr» mit dem kleinen Dach bedeutet «sicher»."
        case "où":
            "«Où» fragt nach dem Ort. «Ou» ohne Akzent bedeutet «oder»."
        case "il reste":
            "«Il reste une place» heisst «Es bleibt ein Platz». Bei «Il reste deux places» sind es zwei. Auf Deutsch sagen wir dann «Es bleiben zwei Plätze»."
        case "tu peux répéter":
            "Wenn du etwas nicht verstanden hast, frag «Tu peux répéter?» Auf Deutsch kannst du sagen «Kannst du das noch einmal sagen?»"
        case "avant de rentrer":
            "Das Wort «avant» zeigt, was zuerst kommt. «Avant de rentrer, je joue» heisst «Bevor ich nach Hause gehe, spiele ich»."
        case "part":
            "«Le bateau part» heisst «Das Schiff fährt ab». Ein Schiff am Steg kann auch «ablegen»."
        default: nil
        }
    }

    public func prüfe(_ eingabe: String, aufDeutsch: Bool) -> Abgleich {
        func normal(_ text: String) -> String {
            text.lowercased().replacingOccurrences(of: "’", with: "'")
                .split(whereSeparator: \.isWhitespace).joined(separator: " ")
                .trimmingCharacters(in: CharacterSet(charactersIn: " .,!?"))
        }
        let ist = normal(eingabe)
        guard !ist.isEmpty else { return .leer }
        let soll = normal(aufDeutsch ? deutsch : original)
        if ist == soll { return .passend }
        if aufDeutsch && weitereFormen.contains(where: { normal($0) == ist }) { return .passend }
        if !aufDeutsch && Self.andereWörter[soll]?.contains(ist) == true { return .vergleichen }
        if ist.compare(soll, options: [.diacriticInsensitive], locale: Locale(identifier: "de_CH")) == .orderedSame {
            return .schreibweise
        }
        return .vergleichen
    }
}

public enum Wortschatz {
    public static func für(_ lektion: String) -> [Wortpaar] { bestände[lektion] ?? [] }
    private static let bestände: [String: [Wortpaar]] = {
        var result: [String: [Wortpaar]] = [:]
        for line in stoff.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: "|")
            guard let key = parts.first else { continue }
            result[String(key)] = parts.dropFirst().compactMap { pair in
                let words = pair.split(separator: "=")
                guard words.count == 2 else { return nil }
                return Wortpaar(original: String(words[0]), deutsch: String(words[1]))
            }
        }
        return result
    }()

    private static let stoff = """
    englisch-3-farbe-v1|red=rot|blue=blau|green=grün|yellow=gelb|bag=Tasche|ball=Ball|find=finde
    englisch-3-tiere-v1|cat=Katze|dog=Hund|fish=Fisch|duck=Ente|boat=Boot|sits=sitzt
    englisch-3-gruss-v1|good morning=guten Morgen|hello=hallo|goodbye=auf Wiedersehen|good night=gute Nacht
    englisch-3-name-zusatz|my name is=ich heisse|your name=dein Name|what=was|who=wer
    englisch-3-move-zusatz|clap=klatsche|jump=springe|touch=berühre|twice=zweimal
    englisch-3-food-zusatz|I like=ich mag|bread=Brot|rice=Reis|cheese=Käse|apples=Äpfel
    englisch-4-lage-v1|under=unter|on=auf|next to=neben|seat=Sitz|in=in
    englisch-4-zahl-v1|twelve=zwölf|twenty=zwanzig|thirteen=dreizehn|thirty=dreissig|tickets=Billette|we need=wir brauchen
    englisch-4-wunsch-v1|water=Wasser|milk=Milch|please=bitte|a glass=ein Glas
    englisch-4-weather-zusatz|sunny=sonnig|cloudy=bewölkt|windy=windig|rainy=regnerisch
    englisch-4-can-zusatz|can you=kannst du|I can=ich kann|I can’t=ich kann nicht|swim=schwimmen
    englisch-4-bag-zusatz|I have=ich habe|I need=ich brauche|pencil=Bleistift|ruler=Lineal
    englisch-5-uhr-v1|half past=dreissig Minuten nach|two=zwei|four=vier|five=fünf|meet me=triff mich
    englisch-5-weg-v1|go straight=geh geradeaus|turn left=biege links ab|turn right=biege rechts ab|then=dann
    englisch-5-vergleich-v1|faster than=schneller als|bigger than=grösser als|slower than=langsamer als|train=Zug|bus=Bus
    englisch-5-help-zusatz|again=noch einmal|more slowly=langsamer|could you=könntest du|say=sagen
    englisch-5-days-zusatz|on Monday=am Montag|Thursday=Donnerstag|on Friday=am Freitag|week=Woche
    englisch-5-sports-zusatz|we play=wir spielen|she plays=sie spielt|team=Mannschaft|football=Fussball
    englisch-6-ausnahme-v1|except=ausser|every day=jeden Tag|Tuesday=Dienstag|Thursday=Donnerstag|opens=öffnet
    englisch-6-einladung-v1|bring=bring mit|hat=Hut|boots=Stiefel|leave at home=zu Hause lassen|but=aber
    englisch-6-zeitfolge-v1|before=bevor|after=nachdem|we boarded=wir stiegen ein|we bought=wir kauften|bread=Brot
    englisch-6-request-zusatz|borrow=ausleihen|your pencil=dein Bleistift|may I=darf ich|return=zurückgeben
    englisch-6-because-zusatz|why=warum|because=weil|reason=Grund|so=also
    englisch-6-plan-zusatz|tomorrow=morgen|next week=nächste Woche|we are going to play=wir werden spielen|visit=besuchen
    franzoesisch-3-gruss-v1|bonjour=guten Tag|salut=hallo|bonsoir=guten Abend|au revoir=auf Wiedersehen|merci=danke
    franzoesisch-3-farbe-v1|bleu=blau|vert=grün|rouge=rot|jaune=gelb|un vélo=ein Velo|un sac=eine Tasche
    franzoesisch-3-familie-v1|voici=hier ist|ma sœur=meine Schwester|mon frère=mein Bruder|ma mère=meine Mutter|mon père=mein Vater
    franzoesisch-3-prenom-zusatz|je m’appelle=ich heisse|ton prénom=dein Vorname|tu=du|moi=ich
    franzoesisch-3-animaux-zusatz|je vois=ich sehe|un chat=eine Katze|un chien=ein Hund|un lapin=ein Kaninchen
    franzoesisch-3-corps-zusatz|le nez=die Nase|la main=die Hand|les oreilles=die Ohren|montre=zeige
    franzoesisch-4-ort-v1|sur=auf|sous=unter|le livre=das Buch|la table=der Tisch|derrière=hinter
    franzoesisch-4-snack-v1|je voudrais=ich möchte|une pomme=ein Apfel|une poire=eine Birne|du pain=etwas Brot
    franzoesisch-4-monat-v1|avril=April|août=August|en mai=im Mai|mon anniversaire=mein Geburtstag
    franzoesisch-4-gout-zusatz|j’aime=ich mag|le fromage=der Käse|la soupe=die Suppe|les poires=die Birnen
    franzoesisch-4-ecole-zusatz|ouvre=öffne|ferme=schliesse|ton cahier=dein Heft|le livre=das Buch
    franzoesisch-4-semaine-zusatz|lundi=Montag|mercredi=Mittwoch|samedi=Samstag|dimanche=Sonntag
    franzoesisch-5-einladung-v1|samedi=Samstag|trois=drei|l’après-midi=der Nachmittag|viens=komm|à midi=um zwölf Uhr mittags
    franzoesisch-5-weg-v1|à droite=nach rechts|à gauche=nach links|après=nach|avant=vor|le pont=die Brücke|tourne=biege ab
    franzoesisch-5-menge-v1|six=sechs|douze=zwölf|quinze=fünfzehn|seize=sechzehn|dix-sept=siebzehn|vingt=zwanzig|il reste=es bleiben|places=Plätze
    franzoesisch-5-mon-zusatz|mon frère=mein Bruder|ma sœur=meine Schwester|mes parents=meine Eltern|ma famille=meine Familie
    franzoesisch-5-aide-zusatz|je ne comprends pas=ich verstehe nicht|tu peux répéter=kannst du wiederholen|aide-moi=hilf mir|lentement=langsam
    franzoesisch-5-ville-zusatz|où=wo|j’habite=ich wohne|près du lac=in der Nähe des Sees|la ville=die Stadt
    franzoesisch-6-verneinung-v1|ne … pas=nicht|le bateau=das Schiff|part=fährt ab|aujourd’hui=heute
    franzoesisch-6-folge-v1|avant de rentrer=vor der Heimkehr|achète=kauft|du pain=etwas Brot|sortir=hinausgehen
    franzoesisch-6-verschoben-v1|la fête=das Fest|vendredi=Freitag|lundi=Montag|déplacée=verschoben|à dix heures=um zehn Uhr
    franzoesisch-6-meteo-zusatz|il fait chaud=es ist heiss|il fait froid=es ist kalt|il pleut=es regnet|le parapluie=der Regenschirm
    franzoesisch-6-raison-zusatz|pourquoi=warum|parce que=weil|je marche=ich gehe|le bébé dort=das Baby schläft
    franzoesisch-6-projet-zusatz|demain=morgen|je vais lire=ich werde lesen|nous allons préparer=wir werden vorbereiten|un gâteau=ein Kuchen
    """
}
