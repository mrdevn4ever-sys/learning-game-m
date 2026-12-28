import Foundation

/// Zulässig nur in genau diesem Satz. Andere Schreibweisen können
/// ebenfalls passen, werden aber nicht automatisch zugeordnet.
public struct Lückenvariante: Equatable, Sendable, Decodable {
    public let code, satz, alternative, vergleich: String

    private static let alle = lesen(daten)

    public static func für(_ l: Lückensatz) -> Self? {
        guard let v = alle[l.code],
              l.davor + "[" + l.ausdruck + "]" + l.danach == v.satz else { return nil }
        return v
    }

    static func lesen(_ text: String) -> [String: Self] {
        guard let zeilen = try? JSONDecoder().decode([Self].self, from: Data(text.utf8)),
              zeilen.count == 50 else { return [:] }
        var result = [String: Self]()
        for z in zeilen {
            guard let l = Lückensatz.finden(z.code), result[z.code] == nil,
                  z.satz == l.davor + "[" + l.ausdruck + "]" + l.danach,
                  z.alternative.contains(where: \.isLetter), !z.vergleich.isEmpty,
                  Lernstation.schreibform(z.alternative).lowercased() != Lernstation.schreibform(l.ausdruck).lowercased()
            else { return [:] }
            result[z.code] = z
        }
        return result
    }

    // Quelle: produkt/inhalte/lernreise/lueckenvarianten-v1.json
    static let daten = #"""
[
  {"code":"FS1E.2.A.1.c","satz":"I took your coat [by mistake].","alternative":"by accident","vergleich":"Beide Ausdrücke passen hier zu einem Versehen. Ich wollte meinen eigenen Mantel nehmen und griff nach deinem."},
  {"code":"FS1E.2.B.1.b","satz":"[The little robot] brings me a book.","alternative":"The small robot","vergleich":"Beide Wörter beschreiben die Grösse. Die Karte verwendet «little»."},
  {"code":"FS1E.2.C.1.a","satz":"Someone is knocking [at the door].","alternative":"on the door","vergleich":"«At» zeigt hier den Ort. «On» betont, worauf jemand klopft."},
  {"code":"FS1E.3.A.1.c","satz":"[I'm looking for] my lost key.","alternative":"I am looking for","vergleich":"Hier ist «I am» ausgeschrieben. In der Kurzform ersetzt ein Apostroph das a."},
  {"code":"FS1E.3.B.2.b","satz":"[Thunder rolls] in the distance.","alternative":"Thunder rumbles","vergleich":"Beide Verben beschreiben ein tiefes Geräusch. In der Karte rollt der Donner."},
  {"code":"FS1E.3.C.1.a","satz":"Read the word [again], please.","alternative":"once more","vergleich":"Die zwei Wörter bedeuten zusammen «noch einmal». Die Karte drückt das mit einem Wort aus."},
  {"code":"FS1E.3.C.1.b","satz":"The bakery is [next to] the school.","alternative":"beside","vergleich":"Beide Angaben setzen die Bäckerei neben die Schule. «Beside» braucht kein zusätzliches «to»."},
  {"code":"FS1E.4.A.1.b","satz":"My lunch bag has [two pockets].","alternative":"two compartments","vergleich":"Das sind zwei Abteilungen der Tasche. Die Karte meint zwei kleine Taschen oder Fächer."},
  {"code":"FS1E.4.B.1.a","satz":"[I see] a green frog.","alternative":"I can see","vergleich":"Mit «can» sagst du hier, dass du den Frosch sehen kannst. Im Deutschen sagt man oft einfach «ich sehe»."},
  {"code":"FS1E.4.B.1.b","satz":"We eat lunch in our [tree house].","alternative":"treehouse","vergleich":"Für das Baumhaus kommen beide Schreibweisen vor. Auf der Karte stehen zwei Wörter."},
  {"code":"FS1E.5.A.1.a","satz":"[Please come in], Mia!","alternative":"Come in, please","vergleich":"Das höfliche «please» kann auch nach der Aufforderung stehen. Beachte dann das Komma."},
  {"code":"FS1E.5.D.1.b","satz":"I keep my umbrella [by the door].","alternative":"next to the door","vergleich":"Die Tür ist in beiden Beispielen der Bezugspunkt. «Next to» betont die unmittelbare Nähe."},
  {"code":"FS1E.5.E.2.a","satz":"[Sometimes] I walk to school.","alternative":"Now and then","vergleich":"Das heisst «ab und zu». Auf der Karte steht ein einziges Wort für «manchmal»."},
  {"code":"FS2F.1.B.1.c","satz":"Il ne reste [pas de sucre] dans le pot.","alternative":"plus de sucre","vergleich":"«Ne … plus» bedeutet «nicht mehr». «Ne … pas» verneint, dass noch Zucker übrig ist."},
  {"code":"FS2F.2.A.1.b","satz":"J’écris mes chansons dans [un carnet].","alternative":"un petit cahier","vergleich":"Du nennst ein kleines Heft. «Carnet» meint hier ein Notizheft."},
  {"code":"FS2F.2.C.1.a","satz":"Nous devons [parler doucement] près des oiseaux.","alternative":"parler à voix basse","vergleich":"Das bedeutet «mit leiser Stimme sprechen». Das Beispiel drückt es kürzer aus."},
  {"code":"FS2F.3.A.1.c","satz":"Au cinéma, nous sommes assis [au fond].","alternative":"tout au fond","vergleich":"Mit «tout» betonst du, dass ihr wirklich ganz hinten sitzt."},
  {"code":"FS2F.3.B.2.a","satz":"Il y a [une horloge] dans la cuisine.","alternative":"une pendule","vergleich":"Du nennst eine Uhr für den Raum. «Horloge» ist hier der allgemeinere Ausdruck."},
  {"code":"FS2F.4.A.1.b","satz":"On fait une balade à vélo. [Tu viens ?]","alternative":"Est-ce que tu viens ?","vergleich":"Das zusätzliche «est-ce que» zeigt gleich zu Beginn, dass du eine Frage stellst."},
  {"code":"FS2F.4.B.1.b","satz":"[D’abord], je lave les fraises.","alternative":"Pour commencer","vergleich":"Damit kündigst du ebenfalls den ersten Schritt an. Auf der Karte beginnt der Satz mit einem Wort."},
  {"code":"FS2F.5.B.1.a","satz":"Tu peux me prêter [un crayon] ?","alternative":"un crayon à papier","vergleich":"So sagst du genauer, dass du einen Bleistift zum Schreiben möchtest."},
  {"code":"FS2F.5.C.2.b","satz":"Quelqu’un frappe à la fenêtre. [C’est toi ?]","alternative":"Est-ce que c’est toi ?","vergleich":"Das ist eine längere Frageform. In der kurzen Form trägt beim Sprechen die Stimme die Frage."},
  {"code":"FS2F.5.E.2.a","satz":"Il reste [un glaçon] dans le verre.","alternative":"un cube de glace","vergleich":"Du beschreibst die Würfelform. Im Alltag reicht für den Eiswürfel das Wort «glaçon»."},
  {"code":"FS2F.5.E.2.b","satz":"[Le jeudi], ma sœur a un cours de danse.","alternative":"Tous les jeudis","vergleich":"Hier nennst du alle Donnerstage in der Mehrzahl. Auf der Karte zeigt der Artikel die Wiederholung."},
  {"code":"FS2F.5.F.1.a","satz":"Mon voisin répare [un vélo].","alternative":"une bicyclette","vergleich":"Auch dieser Name bedeutet Velo. Mit dem anderen Namen wechselt der Artikel."},
  {"code":"FS1F.1.B.1.a","satz":"Après le pont, va [encore à gauche].","alternative":"à nouveau à gauche","vergleich":"Beide Formulierungen sagen, dass du noch einmal nach links gehst."},
  {"code":"FS1F.2.A.1.b","satz":"N’oublie pas [ton billet] pour le cirque !","alternative":"ton ticket","vergleich":"Auch das ist eine Eintrittskarte. Beide Wörter bezeichnen hier das Billett für den Zirkus."},
  {"code":"FS1F.3.B.1.a","satz":"[Voici] ma collection de pierres.","alternative":"Voilà","vergleich":"Mit beiden Wörtern kannst du jemandem etwas zeigen. «Voici» lenkt den Blick oft auf etwas Nahes."},
  {"code":"FS1F.3.C.1.a","satz":"Ce drôle d’objet, [comment ça s’appelle ?]","alternative":"comment cela s’appelle ?","vergleich":"«Cela» ist die ausführlichere Form von «ça». Das Fragezeichen gehört dazu."},
  {"code":"FS1F.4.B.1.b","satz":"[On commence] à neuf heures.","alternative":"Nous commençons","vergleich":"Mit «nous» ändert sich das Verb. Achte auf den Haken unter dem c vor dem o."},
  {"code":"FS1F.5.B.1.a","satz":"[Je voudrais] un verre d’eau, s’il vous plaît.","alternative":"J’aimerais","vergleich":"Auch damit kannst du höflich um ein Glas Wasser bitten. Achte auf den Apostroph."},
  {"code":"FS1F.5.C.1.a","satz":"[Merci beaucoup] pour cette belle surprise !","alternative":"Un grand merci","vergleich":"Du bedankst dich mit einem grossen Dank. Auf der Karte verstärkt ein Wort nach «merci» den Dank."},
  {"code":"FS1F.5.E.1.b","satz":"[Tu viens aussi] au marché demain ?","alternative":"Est-ce que tu viens aussi","vergleich":"Die längere Form macht die Frage am Anfang deutlich. Das Wort für «auch» bleibt hinter dem Verb."},
  {"code":"FS1F.6.B.1.a","satz":"Dans ce poème, [on joue avec les mots].","alternative":"nous jouons avec les mots","vergleich":"Nach «nous» brauchst du die Verbform auf «-ons». In der Karte steht «on» mit «joue»."},
  {"code":"FS1F.6.C.1.a","satz":"Le vendredi, [on échange les jouets] dans la cour.","alternative":"nous échangeons les jouets","vergleich":"«Nous» meint hier dieselbe Gruppe. Nach dem g steht vor «ons» noch ein e."},
  {"code":"FS1F.6.C.1.c","satz":"Au printemps, [on dessine dehors] près de la rivière.","alternative":"nous dessinons dehors","vergleich":"Du verwendest «nous». Vergleiche die Verbenden in «dessinons» und «dessine»."},
  {"code":"FS2E.1.A.2.a","satz":"A [little light] flashed on the radio.","alternative":"small light","vergleich":"Beide Wörter passen zur Grösse des Lichts. Die Karte verwendet «little»."},
  {"code":"FS2E.1.B.1.c","satz":"The door made [a noise] in the wind.","alternative":"a sound","vergleich":"Beide Wörter benennen etwas Hörbares. «Sound» sagt hier wenig darüber, wie es klingt."},
  {"code":"FS2E.2.A.2.a","satz":"[Who is there] behind the curtain?","alternative":"Who’s there","vergleich":"Du verwendest die Kurzform von «who is». Der Apostroph gehört vor das s."},
  {"code":"FS2E.2.B.1.a","satz":"We feed the goats [at the farm].","alternative":"on the farm","vergleich":"Mit «on» denkst du an das Hofgelände. Mit «at» nennst du den Hof als Ort."},
  {"code":"FS2E.2.C.1.a","satz":"I left my towel [at the pool].","alternative":"at the swimming pool","vergleich":"Du sagst ausdrücklich, dass es ein Schwimmbecken ist. In diesem Satz reicht auch «pool»."},
  {"code":"FS2E.3.B.1.b","satz":"My [trainers] are still wet.","alternative":"sneakers","vergleich":"«Sneakers» ist vor allem in den USA üblich. Auf der Karte steht die britische Bezeichnung."},
  {"code":"FS2E.3.C.1.b","satz":"[Which one] of these hats fits you?","alternative":"Which","vergleich":"Vor «of these hats» ist die Auswahl schon klar. Du kannst «one» hier weglassen."},
  {"code":"FS2E.5.A.1.a","satz":"[The film] ends with a song.","alternative":"The movie","vergleich":"Beide Wörter bedeuten hier Film. «Movie» hörst du oft im amerikanischen Englisch."},
  {"code":"FS2E.5.A.2.a","satz":"There is a banana in your [school bag].","alternative":"schoolbag","vergleich":"Dieselbe Tasche lässt sich auch mit einem zusammengesetzten Wort benennen."},
  {"code":"FS2E.5.B.1.a","satz":"[Thank you] for the lovely flowers!","alternative":"Thanks","vergleich":"Das ist die kürzere, lockere Form des Dankes. Die Wörter auf der Karte passen auch in einem Brief."},
  {"code":"FS2E.5.B.1.b","satz":"[How about cards] on the train?","alternative":"How about a game of cards","vergleich":"Mit «a game of» sagst du ausdrücklich, dass es um eine Runde Kartenspielen geht."},
  {"code":"FS2E.5.E.2.b","satz":"[We’re ready] for the trip.","alternative":"We are ready","vergleich":"Hier ist «we are» ausgeschrieben. Die Karte zieht beide Wörter mit einem Apostroph zusammen."},
  {"code":"FS2E.6.C.1.a","satz":"On rainy days [we swap books] in class.","alternative":"we exchange books","vergleich":"«Exchange» bedeutet hier ebenfalls tauschen. Die Karte verwendet das kürzere Verb «swap»."},
  {"code":"FS2E.6.C.1.c","satz":"We play chess [at break].","alternative":"at break time","vergleich":"«Time» nennt die Zeit ausdrücklich. In der kurzen Fassung genügt das Wort für die Pause."}
]
"""#
}
