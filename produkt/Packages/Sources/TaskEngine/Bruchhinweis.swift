import Foundation

public extension Bruchwerkstatt.Schritt {
    /// Die Rückfrage bezieht sich auf einen Zahlenvergleich. Aus einer
    /// Übereinstimmung folgt keine Aussage über den gewählten Lösungsweg.
    func hinweis(zu eingabe: String) -> String {
        switch prüfe(eingabe) {
        case .leer: return "Probiere einen eigenen Schritt oder öffne den Tipp."
        case .ungültig:
            if istVergleich { return "Wähle kleiner, gleich oder grösser." }
            return "Prüfe die Schreibweise. Steht hier eine ganze Zahl oder ein Bruch?"
        case .passt: return "Dein Schritt stimmt. " + erklärung
        case .kürzen:
            guard let zahl = Bruchwerkstatt.lesbareZahl(eingabe) else { return tipp }
            let faktor = zahl.nenner / zahl.gekürzt.nenner
            return "Der Wert stimmt. \(zahl.zähler) und \(zahl.nenner) lassen sich beide durch \(faktor) teilen. Welche Zahlen bleiben?"
        case .anders: break
        }
        if case .vergleich(let a, let b, let n) = blick {
            if a == b {
                return "Bei \(n) gleich grossen Teilen stehen auf beiden Seiten \(a) Teile. Welches Zeichen verbindet dieselbe Zahl mit sich?"
            }
            let zahlengerade = "Vergleiche \(a) und \(b) auf der Zahlengeraden. Die offene Seite des Zeichens zeigt zur grösseren Zahl."
            if eingabe.trimmingCharacters(in: .whitespacesAndNewlines) == "=" {
                return "Die Nenner sind gleich. Sind auch die Zähler \(a) und \(b) gleich? " + zahlengerade
            }
            return zahlengerade
        }
        guard let zahl = Bruchwerkstatt.lesbareZahl(eingabe) else { return tipp }
        let x = zahl.zähler
        switch blick {
        case .vielfache(let a, let b):
            if x <= 0 { return "Ein Streifen braucht mindestens ein Stück. Suche eine positive Zahl." }
            if x % a == 0 && x % b == 0 {
                return "\(x) passt zu beiden Nennern. Findest du beim Zählen in \(max(a, b))er-Schritten eine kleinere gemeinsame Zahl?"
            }
            let teiler = x % a == 0 ? b : a
            let rest = x % teiler
            let start = x == a + b ? "\(a) und \(b) zusammengezählt ergeben \(x). " : ""
            return start + "Bei \(x) geteilt durch \(teiler) bleibt der Rest \(rest). Suche eine Zahl, bei der beide Teilungen aufgehen."
        case .erweitern(let bruch, let n):
            let faktor = n / bruch.nenner
            if x == bruch.zähler {
                return "Oben steht noch die alte Zahl. Jedes der \(bruch.nenner) Stücke wird in \(faktor) Teile geteilt. Wie viele markierte Teile gibt es jetzt?"
            }
            if x == n { return "\(n) steht unten. Oben zählt nur, wie viele Stücke du nimmst. " + tipp }
            if x == bruch.zähler + (n - bruch.nenner) {
                return "Oben und unten ist derselbe Betrag dazugekommen. Prüfe, ob sich beide Zahlen mit demselben Faktor verändern."
            }
            if x == -(bruch.zähler * faktor) { return "Die Anzahl passt. Beim Erweitern bleibt das Vorzeichen erhalten." }
            return "Von \(bruch.nenner) zu \(n) geht es mal \(faktor). Welcher Schritt passt dazu oben?"
        case .zähler(let a, let b, let art, let n):
            if x == (art == .plus ? a - b : a + b) {
                return "Dieser Wert passt zum anderen Rechenzeichen. Schau auf «\(art.gesprochen)» zwischen den beiden Zahlen."
            }
            if x == n { return "\(n) beschreibt die Einteilung. Gesucht ist die obere Zahl. Rechne nur mit den Zählern." }
            return "Starte bei \(a) auf der Zahlengeraden. " + richtung(art == .plus ? b : -b)
        case .produkt(let a, let b, let oben):
            if x == a + b { return "\(x) ist die Summe von \(a) und \(b). Hier geht es um das Malnehmen." }
            if x == -(a * b) { return "Die Anzahl passt. Bei genau einer negativen Zahl ist das Produkt negativ, sonst positiv oder null." }
            if a == 0 || b == 0 { return "Ein Faktor ist null. Wie viele Stücke bleiben bei null Gruppen?" }
            return (oben ? "Nutze nur die beiden oberen Zahlen. " : "Nutze nur die beiden unteren Zahlen. ")
                + "Rechne \(a) mal \(b). Kontrolliere durch Teilen."
        case .kehrwert(let b):
            if zahl.gekürzt == b.gekürzt {
                return "Dein Wert ist noch gleich der zweiten Zahl. Tausche oben und unten. Prüfe, ob beide Werte zusammen malgenommen 1 ergeben."
            }
            if (x < 0) != (b.zähler < 0) { return "Beim Kehrwert bleibt das Vorzeichen erhalten. " + tipp }
            return "Multipliziere deinen Vorschlag mit \(b.text). Kommt dabei genau 1 heraus?"
        case .kürzen(let roh):
            if x == roh.zähler { return "Der Zähler ist noch gleich. Teile oben und unten durch dieselbe Zahl." }
            if zahl.nenner == roh.nenner { return "Der Nenner ist noch gleich. Beim Kürzen teilst du auch unten." }
            return "Vergleiche über Kreuz. \(x) mal \(roh.nenner) und \(roh.zähler) mal \(zahl.nenner) müssten gleich viel sein."
        case .vergleich: return tipp
        }
    }

    private func richtung(_ schritte: Int) -> String {
        if schritte == 0 { return "Bei null Schritten bleibst du stehen." }
        let seite = schritte > 0 ? "rechts" : "links"
        let weg = abs(schritte) == 1 ? "einen Schritt" : "\(abs(schritte)) Schritte"
        return "Geh \(weg) nach \(seite). Wo landest du?"
    }
}
