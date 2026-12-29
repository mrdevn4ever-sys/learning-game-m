/// In der Bildrunde zählt nur die bestätigte Bildwahl. Ein nachgebauter
/// Satz ist eine freiwillige Übung ohne Eintrag im Reisebuch.
public struct Bildsatz: Equatable, Sendable {
    public let teile: [String]
    public var text: String { teile.joined(separator: " ") }

    public static func finden(_ bild: Bildwort, _ sprache: Reisefach, erneut: Bool) -> Self? {
        let index: Int
        switch sprache {
        case .deutsch: index = 0
        case .englisch: index = 1
        case .franzoesisch: index = 2
        default: return nil
        }
        guard let zeile = vorrat[bild.id] else { return nil }
        return zeile[index + (erneut ? 3 : 0)]
    }

    private static let vorrat: [String: [Self]] = {
        var liste = [String: [Self]]()
        for zeile in beschreibungen.split(whereSeparator: \.isNewline) {
            let felder = zeile.split(separator: "|", omittingEmptySubsequences: false)
            guard felder.count == 7 else { return [:] }
            let id = String(felder[0])
            guard Bildwort.finden(id) != nil, liste[id] == nil else { return [:] }
            var sätze = [Self]()
            for feld in felder.dropFirst() {
                let teile = feld.split(separator: "~", omittingEmptySubsequences: false).map(String.init)
                guard teile.count == 3, !teile.contains(""), Set(teile).count == 3 else { return [:] }
                sätze.append(Self(teile: teile))
            }
            liste[id] = sätze
        }
        return liste.count == Bildwort.alle.count ? liste : [:]
    }()

    private static let beschreibungen = #"""
    katze|Ich~schnurre~auf deinem Schoss.|I~purr~on your lap.|Je~ronronne~sur tes genoux.|Hinter der Tür~höre ich~ein leises Miau.|Behind the door~I hear~a quiet meow.|Derrière la porte,~j’entends~un petit miaulement.
    hund|Am Gartentor~belle ich~ganz laut.|At the gate~I bark~very loudly.|Au portail,~j’aboie~très fort.|Ich~gehe an der Leine~und wedle mit dem Schwanz.|I~walk on a lead~and wag my tail.|Je~marche en laisse~et je remue la queue.
    fisch|Meine Flossen~tragen mich~durch den Teich.|My fins~carry me~through the pond.|Mes nageoires~me portent~à travers l’étang.|Unter Wasser~atme ich~mit Kiemen.|Under water~I breathe~through gills.|Sous l’eau,~je respire~avec des branchies.
    vogel|Mit meinem Schnabel~baue ich~ein Nest.|With my beak~I build~a nest.|Avec mon bec,~je construis~un nid.|Ich~putze meine Federn~auf einem Ast.|I~clean my feathers~on a branch.|Je~lisse mes plumes~sur une branche.
    hase|Mit langen Ohren~hopple ich~durchs Feld.|With my long ears~I hop~across the field.|Avec mes longues oreilles,~je bondis~à travers le champ.|Meine langen Hinterbeine~helfen mir~beim Hakenschlagen.|My long back legs~help me~zigzag across the field.|Mes longues pattes arrière~m’aident~à courir en zigzag.
    schmetterling|Als Raupe~frass ich~grüne Blätter.|As a caterpillar~I ate~green leaves.|Quand j’étais une chenille,~je mangeais~des feuilles vertes.|Mit vier bunten Flügeln~fliege ich~von Blüte zu Blüte.|With four colourful wings~I fly~from flower to flower.|Avec quatre ailes colorées,~je vole~de fleur en fleur.
    apfel|Ich bin rund~und habe ein Kerngehäuse~in der Mitte.|I am round~and have a core~in the middle.|Je suis ronde~et j’ai un trognon~au milieu.|Unter meiner runden roten Schale~stecken~kleine braune Kerne.|Inside my round red skin~there are~little brown seeds.|Je suis ronde et rouge~et je cache~de petits pépins bruns.
    birne|Am Stiel bin ich schmal~und unten~habe ich einen dicken Bauch.|I am narrow at the stem~and round~at the bottom.|Je suis étroite près de la tige~et ronde~en bas.|Die grüne Frucht~ist unten viel breiter~als oben.|This green fruit~is much wider at the bottom~than at the top.|Ce fruit vert~est bien plus large en bas~qu’en haut.
    banane|Meine gelbe Schale~ziehst du~in Streifen ab.|You~peel off my yellow skin~in strips.|Tu~retires ma peau jaune~en bandes.|Ich wachse in Büscheln~und habe die Form~eines Bogens.|I grow in bunches~and curve~like a bow.|Je pousse en régimes~et je suis courbée~comme un arc.
    karotte|Meine orange Wurzel~wächst~unter der Erde.|My orange root~grows~under the ground.|Ma racine orange~pousse~sous terre.|Du ziehst mich am grünen Kraut~aus dem Beet~und siehst eine orange Spitze.|You pull my green leaves~and an orange point~comes out of the soil.|Tu tires sur mes feuilles vertes~et une pointe orange~sort de terre.
    brot|Aus Teig~backt mich~die Bäckerin.|The baker~makes me~from dough.|La boulangère~me prépare~avec de la pâte.|Unter der knusprigen Kruste~ist meine Krume~ganz weich.|Under the crunchy crust~my crumb~is very soft.|Sous ma croûte croustillante,~ma mie~est toute tendre.
    kaese|Aus Milch~entsteht ein Laib~mit Löchern.|Milk~becomes a wheel~with holes in it.|Avec du lait,~on fabrique une meule~pleine de trous.|Auf deiner Pizza~schmelze ich~und ziehe Fäden.|On your pizza~I melt~and stretch into strings.|Sur ta pizza,~je fonds~et je fais des fils.
    sonne|Am Morgen~wärme ich~die Erde mit meinen Strahlen.|In the morning~I warm the Earth~with my rays.|Le matin,~je réchauffe la Terre~avec mes rayons.|Wenn ich am Abend untergehe,~endet~der helle Tag.|When I set in the evening,~daylight~fades away.|Quand je me couche le soir,~la lumière du jour~disparaît.
    mond|Manchmal~sehe ich aus~wie eine helle Sichel am Nachthimmel.|Sometimes~I look like a bright crescent~in the night sky.|Parfois,~je ressemble à un croissant lumineux~dans le ciel nocturne.|Ich~kreise~um die Erde.|I~travel~around the Earth.|Je~tourne~autour de la Terre.
    stern|In klaren Nächten~funkle ich~als winziger Lichtpunkt.|On clear nights~I twinkle~like a tiny point of light.|Par nuit claire,~je scintille~comme un petit point lumineux.|Auf der Zeichnung~habe ich~fünf Zacken.|In the drawing~I have~five points.|Sur le dessin,~j’ai~cinq branches.
    wolke|Wie weisse Watte~schwebe ich~über der Stadt.|Like white cotton wool~I float~above the town.|Comme du coton blanc,~je flotte~au-dessus de la ville.|Ich~verdecke die Sonne~wie eine graue Decke.|I~hide the sun~like a grey blanket.|Je~cache le soleil~comme une couverture grise.
    regen|Viele Tropfen~platschen~auf den Schirm.|Many drops~splash~onto the umbrella.|De nombreuses gouttes~tombent~sur le parapluie.|Ich falle vom Himmel~und fülle die Pfützen~mit Wasser.|I fall from the sky~and fill the puddles~with water.|Je tombe du ciel~et je remplis les flaques~d’eau.
    schnee|Weisse Flocken~fallen~auf die Wiese.|White flakes~fall~on the grass.|Des flocons blancs~tombent~sur l’herbe.|Aus meinen weissen Kugeln~baust du~eine Figur mit einer Rüeblinase.|You roll me into balls~and make a figure~with a carrot nose.|Tu fais des boules blanches~pour construire un bonhomme~avec un nez en carotte.
    baum|An meinem Stamm~kannst du~die raue Rinde fühlen.|On my trunk~you can feel~the rough bark.|Sur mon tronc,~tu peux sentir~mon écorce rugueuse.|Hoch in meinen Ästen~baut ein Vogel~sein Nest.|High in my branches~a bird builds~its nest.|Dans mes hautes branches,~un oiseau construit~son nid.
    blume|Eine Biene~sammelt Nektar~in meiner bunten Blüte.|A bee~finds nectar~between my colourful petals.|Une abeille~vient chercher du nectar~entre mes pétales colorés.|Mit meinem grünen Stiel~stehe ich~in der Vase.|With my green stem~I stand~in the vase.|Avec ma tige verte,~je suis~dans le vase.
    blatt|Im Herbst~löse ich mich~vom Zweig.|In autumn~I fall~from the branch.|En automne,~je me détache~de la branche.|Auf meiner grünen Fläche~verzweigen sich~feine Adern.|On my green surface~tiny veins~branch out.|Sur ma surface verte,~de fines nervures~se ramifient.
    pilz|Mit einem Hut auf dem Stiel~wachse ich~im Wald.|With a cap on my stalk~I grow~in the forest.|Avec un chapeau sur mon pied,~je pousse~dans la forêt.|Unter meinem roten Hut mit weissen Punkten~siehst du~viele dünne Lamellen.|Under my red cap with white spots~you can see~lots of thin gills.|Sous mon chapeau rouge à pois blancs,~tu vois~de fines lamelles.
    berg|Mein Gipfel~ragt weit~über das Tal.|My peak~rises high~above the valley.|Mon sommet~se dresse~au-dessus de la vallée.|Auf meinen steilen Hängen~liegt im Winter~oft viel Schnee.|In winter~there is often a lot of snow~on my steep slopes.|En hiver,~il y a souvent beaucoup de neige~sur mes pentes raides.
    fluss|Zwischen zwei Ufern~fliesse ich~zum See.|Between two banks~I flow~into the lake.|Entre deux rives,~je coule~vers le lac.|Unter der Brücke~trägt meine Strömung~ein kleines Boot weiter.|Under the bridge~my current carries~a little boat along.|Sous le pont,~mon courant emporte~un petit bateau.
    buch|Du~blätterst in mir~und liest eine Geschichte.|You~turn my pages~and read a story.|Tu~tournes mes pages~et tu lis une histoire.|Zwischen meinen Seiten~liegt~ein Lesezeichen.|Between my pages~there is~a bookmark.|Entre mes pages~se trouve~un marque-page.
    stift|Meine graue Mine~hinterlässt~einen Strich auf dem Papier.|My grey lead~leaves a line~on the paper.|Ma mine grise~laisse un trait~sur le papier.|Wenn meine Spitze abbricht,~drehst du mich~im Spitzer.|When my point breaks,~you turn me~in the sharpener.|Si ma pointe se casse,~tu me fais tourner~dans le taille-crayon.
    schere|Mit zwei Klingen~teile ich~das Papier.|With two blades~I cut~the paper.|Deux lames~coupent~le papier.|Zum Ausschneiden~steckst du deine Finger~in meine beiden Griffe.|To cut something out,~you put your fingers~through my two handles.|Pour découper,~tu glisses tes doigts~dans les deux anneaux.
    lineal|An meiner geraden Kante~zeichnest du~eine Linie.|Along my straight edge~you draw~a line.|Le long de mon bord droit,~tu traces~un trait.|Meine Striche~zeigen dir~Zentimeter und Millimeter.|My marks~show you~centimetres and millimetres.|Mes petits traits~indiquent~les centimètres et les millimètres.
    rucksack|An zwei Trägern~trägst du mich~auf dem Rücken.|You~carry me on your back~with two straps.|Tu~me portes sur le dos~avec deux bretelles.|Die Tasche auf deinem Rücken~ist voll~mit Schulheften.|The bag on your back~is full~of school notebooks.|Le sac que tu portes sur le dos~est rempli~de cahiers.
    pinsel|Meine weichen Haare~tauchst du~in blaue Farbe.|You~dip my soft bristles~in blue paint.|Tu~trempes mes poils souples~dans la peinture bleue.|Nach dem Malen~spülst du die Farbe~aus meinen Borsten.|After painting~you rinse the paint~out of my bristles.|Après avoir peint,~tu rinces mes poils~pour enlever la peinture.
    haus|Unter meinem Dach~wohnt~eine Familie.|Under my roof~there lives~a family.|Sous mon toit~habite~une famille.|Jeden Abend~leuchtet Licht~aus meinen Fenstern.|Every evening~light shines~through my windows.|Chaque soir,~la lumière brille~à travers mes fenêtres.
    stuhl|Du setzt dich auf mich~und lehnst dich~an meine Lehne.|You sit on me~and lean~against my backrest.|Tu t’assieds sur moi~et tu t’appuies~contre mon dossier.|Nach dem Essen~schiebst du deinen Sitzplatz~unter den Tisch.|After dinner~you push your seat~under the table.|Après le repas,~tu pousses ton siège~sous la table.
    tisch|Zum Essen~stellst du die Teller~auf meine Platte.|At dinner~you put the plates~on my flat top.|Pour le repas,~tu poses les assiettes~sur mon plateau.|Die ganze Familie~sitzt um mich herum~und isst zu Abend.|The whole family~sits around me~for dinner.|Toute la famille~s’installe autour de moi~pour dîner.
    bett|Auf meiner Matratze~schläfst du~jede Nacht.|You~sleep on my mattress~every night.|Sur mon matelas,~tu dors~chaque nuit.|Ein Kopfkissen und eine Decke~liegen~auf der Matratze.|A pillow and a blanket~lie~on the mattress.|Un oreiller et une couverture~sont posés~sur le matelas.
    lampe|Auf Knopfdruck~mache ich~das Zimmer hell.|At the touch of a button~I light up~the room.|Tu appuies sur un bouton~et j’éclaire~la pièce.|Mein Licht~hilft dir~beim Lesen im Dunkeln.|My light~helps you read~in the dark.|Ma lumière~t’aide à lire~dans le noir.
    uhr|Mein langer Zeiger~zeigt dir~die Minuten.|My long hand~shows you~the minutes.|Ma grande aiguille~t’indique~les minutes.|Auf meinem Zifferblatt~siehst du~die Zeit.|On my dial~you can see~the time.|Sur mon cadran,~tu peux lire~l’heure.
    velo|Du trittst in die Pedale~und ich rolle~auf zwei Rädern.|You pedal~and I roll~on two wheels.|Tu pédales~et je roule~sur deux roues.|An meinem Lenker~klingelt~eine kleine Glocke.|On my handlebars~a little bell~rings.|Sur mon guidon,~une petite sonnette~retentit.
    bus|An der Haltestelle~öffne ich meine breiten Türen~am Strassenrand.|At the stop~I open my wide doors~by the side of the road.|À l’arrêt,~j’ouvre mes grandes portes~au bord de la route.|Viele Fahrgäste~fahren auf der Strasse mit mir~von Haltestelle zu Haltestelle.|Many passengers~travel with me along the road~from stop to stop.|Beaucoup de passagers~voyagent avec moi sur la route~d’un arrêt à l’autre.
    zug|Meine langen Wagen~rollen~auf Schienen.|My long carriages~run~on rails.|Mes longues voitures~roulent~sur des rails.|Auf Gleis drei~wartet die Lokomotive~mit allen Wagen.|On track three~the engine waits~with all its carriages.|Sur la voie trois,~la locomotive attend~avec toutes ses voitures.
    auto|Unser Familienwagen~hat vier Räder~und einen Kofferraum.|Our family vehicle~has four wheels~and a boot.|Notre véhicule familial~a quatre roues~et un coffre.|Auf die Rückbank~unseres kleinen Wagens~passen drei Kinder.|Three children~fit on the back seat~of our small family vehicle.|Trois enfants~tiennent sur la banquette arrière~de notre petit véhicule.
    schiff|Im Hafen~gehe ich~vor Anker.|In the harbour~I drop~my anchor.|Au port,~je jette~l’ancre.|Auf meinem Deck~spürst du den Wind~mitten auf dem See.|On my deck~you feel the wind~in the middle of the lake.|Sur mon pont,~tu sens le vent~au milieu du lac.
    flugzeug|Mit zwei grossen Tragflächen~fliege ich~über die Wolken.|With two big wings~I fly~above the clouds.|Avec deux grandes ailes,~je vole~au-dessus des nuages.|Auf der Landebahn~setzen meine Räder~nach dem Flug auf.|On the runway~my wheels touch down~after the flight.|Sur la piste,~mes roues touchent le sol~après le vol.
    ball|Du schiesst mich mit dem Fuss~zwischen die Pfosten~ins Tor.|You kick me~between the posts~into the goal.|Tu me frappes du pied~entre les poteaux~pour marquer un but.|Ich bin rund~und hüpfe~auf dem Spielfeld.|I am round~and bounce~on the pitch.|Je suis rond~et je rebondis~sur le terrain.
    trommel|Mit zwei Stöcken~schlägst du~auf mein gespanntes Fell.|With two sticks~you beat~my tight skin.|Avec deux baguettes,~tu frappes~ma peau tendue.|Ein lautes Bumm~erklingt beim Schlag~auf meine runde Fläche.|A loud boom~sounds when you hit~my round surface.|Un grand boum~résonne quand tu frappes~ma surface ronde.
    gitarre|Mit den Fingern~zupfst du~an meinen Saiten.|With your fingers~you pluck~my strings.|Avec tes doigts,~tu pinces~mes cordes.|Über meinem runden Schallloch~schwingen~sechs Saiten.|Above my round sound hole~six strings~vibrate.|Au-dessus de ma rosace,~six cordes~vibrent.
    drachen|An einer langen Schnur~fliege ich~im Wind.|On a long string~I fly~in the wind.|Au bout d’une longue ficelle,~je vole~dans le vent.|Mein Schwanz aus bunten Schleifen~flattert~hoch am Himmel.|My tail of colourful bows~flutters~high in the sky.|Ma queue ornée de nœuds colorés~flotte~haut dans le ciel.
    puzzle|Aus vielen passenden Teilen~entsteht~ein einziges Bild.|Lots of matching pieces~make~one picture.|De nombreuses pièces assemblées~forment~une seule image.|Du~setzt zuerst die vier Eckteile~an ihren Platz.|You~put the four corner pieces~in place first.|Tu~commences par placer~les quatre coins de l’image.
    wuerfel|Nach dem Wurf~zählst du die Punkte~auf meiner oberen Seite.|After you roll me,~you count the dots~on my top face.|Après m’avoir lancé,~tu comptes les points~sur ma face du dessus.|Auf meinen sechs Flächen~findest du~ein bis sechs Punkte.|On my six faces~you find~one to six dots.|Sur mes six faces,~tu trouves~un à six points.
    """#
}

public struct Satzstreifen: Sendable, Equatable {
    public enum Schritt: Sendable {
        case anfügen(Int), zurück, prüfen, erneut, vorlage
    }

    public let satz: Bildsatz
    public private(set) var auswahl: [String]
    public private(set) var gelegt = [Int]()
    public private(set) var offen = false
    public private(set) var versuche = 0
    public private(set) var meldung: String?
    public private(set) var fertig = false
    public var entwurf: String { gelegt.map { auswahl[$0] }.joined(separator: " ") }
    public var lesetext: String? { offen || fertig ? satz.text : nil }

    public init(_ satz: Bildsatz) {
        self.satz = satz
        // Derselbe Wortlaut startet immer mit einer anderen Reihenfolge als im Beispiel.
        let muster = [[1, 0, 2], [1, 2, 0], [2, 1, 0], [0, 2, 1], [2, 0, 1]]
        auswahl = muster[satz.text.utf8.count % muster.count].map { satz.teile[$0] }
    }

    @discardableResult public mutating func tun(_ schritt: Schritt) -> Bool {
        if fertig {
            guard case .erneut = schritt else { return false }
            let vorher = auswahl
            self = Self(satz)
            auswahl = [vorher[1], vorher[2], vorher[0]]
            if auswahl == satz.teile { auswahl = [vorher[2], vorher[0], vorher[1]] }
            return true
        }
        switch schritt {
        case .anfügen(let i):
            guard auswahl.indices.contains(i), !gelegt.contains(i) else { return false }
            gelegt.append(i)
            meldung = nil
        case .zurück:
            guard !gelegt.isEmpty else { return false }
            gelegt.removeLast()
            meldung = nil
        case .vorlage: offen.toggle()
        case .prüfen:
            guard gelegt.count == 3, meldung == nil else { return false }
            versuche += 1
            if let i = gelegt.indices.first(where: { auswahl[gelegt[$0]] != satz.teile[$0] }) {
                if versuche == 1 {
                    meldung = i == 0
                        ? "Vergleiche den Anfang mit der Vorlage. Nimm Teile zurück und beginne mit dem ersten Stück."
                        : "Der Anfang stimmt mit der Vorlage überein. Tausche die letzten beiden Teile."
                } else {
                    offen = true
                    meldung = "Schau auf Teil \(i + 1) der Liste. Nimm die letzten Teile zurück und probiere es noch einmal."
                }
            } else {
                fertig = true
                meldung = "Du hast den Beispielsatz nachgebaut. Wie würdest du das Bild selbst beschreiben?"
            }
        case .erneut: return false
        }
        return true
    }
}
