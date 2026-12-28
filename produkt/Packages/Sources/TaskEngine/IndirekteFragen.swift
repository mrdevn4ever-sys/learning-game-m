/// Zu jeder Wissenskarte zwei vollständige Nebensätze. Die erste Form
/// gehört zur Erklärung, die zweite zur Prüfung einer Vermutung. Der
/// genaue Wortlaut hält Verneinungen, Einschränkungen und Zahlen fest.
/// Die Antworten und ihre Belege stehen ausschliesslich auf der Karte.
extension Wissenskarte {
    /// Häufige Fragen ohne Verweis auf einen vorangegangenen Satz.
    static let weitereFragen: [String: [(String, Fragefaden.Sicht)]] = [
        "wortart-nomen": [("ob nur Wörter für Dinge, die ich anfassen kann, Nomen sind", .irrtum)],
        "wetter-klima": [("warum man das Wetter viele Jahre beobachten muss, um das Klima zu beschreiben", .warum)],
        "geschichte-quelle": [("wie ein alter Gegenstand zu einer historischen Quelle wird", .warum)],
        "stoffe-glas": [("ob eine blaue Flasche zum Weissglas gehört, wenn man Altglas nach drei Farben trennt", .irrtum)],
        "flaeche-rand": [("ob es für den Umfang eines Rechtecks reicht, die Längen zweier benachbarter Seiten zu addieren", .irrtum)],
        "flaeche-rechteck": [("ob ein Rechteck mit grösserem Umfang immer auch eine grössere Fläche hat", .irrtum)],
        "bern-aareschlaufe": [("ob man in jeder Richtung die Aare überqueren müsste, um die Berner Altstadt zu verlassen", .irrtum)],
        "satz-zweit": [("ob das Verb in einem Aussagesatz immer das zweite Wort sein muss", .irrtum)],
        "satz-klammer": [("ob «räume» und «auf» in «Ich räume mein Zimmer auf» zwei verschiedene Tätigkeiten sind", .irrtum)],
        "alpen-wassen": [("ob in Wassen drei genau gleiche Kirchen nebeneinander stehen", .irrtum)]
    ]

    static let indirekt: [String: (frage: String, irrtum: String)] = [
        "natur-tag": (
            "warum es Tag und Nacht gibt",
            "warum die Sonne nachts ausgeht"
        ),
        "natur-jahreszeiten": (
            "warum es Jahreszeiten gibt",
            "warum die Erde im Sommer näher an der Sonne ist"
        ),
        "natur-mond": (
            "warum der Mond manchmal wie eine Sichel aussieht",
            "warum der Mond bei Halbmond kleiner wird"
        ),
        "natur-verdunstung": (
            "warum ein nasses Tuch trocknet",
            "warum Wasser nur beim Kochen verdunsten kann"
        ),
        "natur-kondensation": (
            "warum sich aussen an einem kalten Glas Tropfen bilden",
            "warum das Wasser durch das kalte Glas nach aussen sickert"
        ),
        "natur-regen": (
            "warum es regnet",
            "warum es aus jeder Wolke regnet"
        ),
        "natur-fuchs": (
            "warum der Kleine Fuchs Brennnesseln braucht",
            "warum die Raupen des Kleinen Fuchses nur Blütennektar trinken"
        ),
        "natur-raupe": (
            "warum sich eine Raupe häutet",
            "warum die Haut der Raupe immer weiter mitwächst"
        ),
        "natur-falter": (
            "warum sich die Raupe eines Schmetterlings verpuppt",
            "warum aus dem Ei gleich ein fertiger Schmetterling mit Flügeln schlüpft"
        ),
        "natur-licht": (
            "warum ein Stern eine direkte Lichtquelle ist",
            "warum eine weisse Wand ihr eigenes Licht macht"
        ),
        "natur-schatten": (
            "warum meine Hand einen Schatten wirft",
            "warum ein Schatten immer ganz schwarz ist"
        ),
        "natur-spiegel": (
            "warum sich der Weg von Licht am Spiegel vorhersagen lässt",
            "warum Licht vom Spiegel immer genau auf demselben Weg zurückläuft"
        ),
        "kultur-wasserleitung": (
            "warum Augusta Raurica eine Wasserleitung brauchte",
            "ob das Wasser in Augusta Raurica nur zu den Bädern floss"
        ),
        "kultur-hypokaust": (
            "warum ein römischer Fussboden auf kleinen Pfeilern stand",
            "ob im Hypokaust von Augusta Raurica heisses Wasser unter dem Boden floss"
        ),
        "kultur-roemerbad": (
            "warum das Römerbad verschiedene Räume hatte",
            "ob im Römerbad von Augusta Raurica alle Räume eine Bodenheizung hatten"
        ),
        "kultur-landessprachen": (
            "warum man in der Schweiz mehrere Sprachen spricht",
            "ob man in der Schweiz nur vier Sprachen spricht"
        ),
        "kultur-mundart": (
            "warum Schweizerdeutsch nicht überall gleich klingt",
            "ob es nur einen einzigen Schweizer Dialekt gibt"
        ),
        "kultur-biel": (
            "warum im Fahrplan Biel/Bienne steht",
            "ob Biel und Bienne zwei verschiedene Städte sind"
        ),
        "kultur-alphorn": (
            "warum das Alphorn am Ende gebogen ist",
            "ob man für jedes Alphorn eine ganze krumme Tanne braucht"
        ),
        "kultur-jodel": (
            "warum ich beim Naturjodel keine Wörter höre",
            "ob jedes Jodellied von Anfang bis Ende nur Silben ohne Text hat"
        ),
        "kultur-kuhglocke": (
            "warum manche Kühe Glocken tragen",
            "ob Kuhglocken nur zum Schmücken da sind"
        ),
        "kultur-bildausschnitt": (
            "warum ein echter Bildausschnitt täuschen kann",
            "ob ein Foto von einer leeren Bank beweist, dass niemand auf dem Spielplatz ist"
        ),
        "kultur-klickkoeder": (
            "warum manche Überschriften so neugierig machen",
            "ob ein aufregender Titel beweist, dass im Text etwas Unglaubliches steht"
        ),
        "kultur-fakt": (
            "warum eine Meinung kein Beweis ist",
            "ob alles, was man nachzählen kann, automatisch wahr ist"
        ),
        "technik-hebel": (
            "warum das leichtere Kind auf der Wippe weiter aussen sitzt",
            "ob eine Wippe immer zur schwereren Seite kippt"
        ),
        "technik-seilrolle": (
            "warum eine Rolle beim Hochziehen hilft",
            "ob jede Rolle die nötige Zugkraft halbiert"
        ),
        "technik-rampe": (
            "warum man auf einer flachen Rampe weniger Kraft braucht",
            "ob die längere Rampe bei gleicher Höhe auch die halbe Arbeit spart"
        ),
        "weltall-sonne": (
            "warum die Sonne leuchtet",
            "ob die Sonne Holz für ihr Feuer braucht"
        ),
        "weltall-mars": (
            "warum der Mars rot ist",
            "ob der Mars rot ist, weil er glüht"
        ),
        "weltall-saturn": (
            "woraus die Ringe des Saturn bestehen",
            "ob der Saturn eine einzige feste Scheibe um den Bauch hat"
        ),
        "wetter-wind": (
            "wie Wind entsteht",
            "ob die Bäume den Wind machen, wenn sie sich bewegen"
        ),
        "wetter-prognose": (
            "warum eine Wetterprognose danebenliegen kann",
            "ob die Wettervorhersage sicher ist, wenn alle Berechnungen gleich ausfallen"
        ),
        "wetter-klima": (
            "warum man für das Klima viele Jahre Wetterdaten braucht",
            "ob ein einziger heisser Tag ein heisses Klima beweist"
        ),
        "erde-gebirge": (
            "wie ein Faltengebirge entsteht",
            "ob jeder hohe Berg ein Vulkan ist"
        ),
        "erde-erdbeben": (
            "warum bei einem Erdbeben der Boden wackelt",
            "ob der Boden nur direkt am Bruch wackeln kann"
        ),
        "erde-vulkan": (
            "was der Unterschied zwischen Magma und Lava ist",
            "ob Magma erst dann Lava heisst, wenn es kalt ist"
        ),
        "schweiz-foederalismus": (
            "warum in der Schweiz auch Kantone und Gemeinden mitentscheiden",
            "ob der Bund allein über alles in der Schweiz entscheidet"
        ),
        "schweiz-parlament": (
            "warum es im Schweizer Parlament zwei Kammern gibt",
            "ob der Nationalrat wichtiger ist, weil er mehr Sitze hat"
        ),
        "schweiz-abstimmung": (
            "wie sich Wählen und Abstimmen in der Schweiz unterscheiden",
            "ob jeder Entscheid mit einem Zettel eine Wahl ist"
        ),
        "geschichte-quelle": (
            "wie ein alter Gegenstand zur Quelle für Geschichte wird",
            "ob nur alte Bücher historische Quellen sind"
        ),
        "geschichte-verfassung": (
            "was sich 1848 in der Schweiz änderte",
            "ob die Schweizer Kantone erst 1848 entstanden"
        ),
        "geschichte-frauenstimmrecht": (
            "warum das Jahr 1971 für die Schweizer Demokratie wichtig ist",
            "ob Schweizerinnen 1971 auf Bundesebene über die Einführung ihres eigenen Stimmrechts abgestimmt haben"
        ),
        "karte-massstab": (
            "was ein Massstab von eins zu fünfundzwanzigtausend bedeutet",
            "ob ein Zentimeter auf jeder Karte immer 250 Meter bedeutet"
        ),
        "karte-hoehe": (
            "was Höhenlinien auf einer Karte zeigen",
            "ob eng beieinanderliegende Höhenlinien immer den höchsten Berg zeigen"
        ),
        "karte-legende": (
            "warum eine Landkarte eine Legende braucht",
            "ob ein Dreieck auf jeder Karte dasselbe bedeutet"
        ),
        "kunst-collage": (
            "warum man aus Papierschnipseln ein Bild machen kann",
            "ob bei einer Collage jedes Stück neben den anderen liegen muss"
        ),
        "kunst-farbkreis": (
            "wie ich Komplementärfarben im Farbkreis für Malfarben erkenne",
            "ob im Malfarbkreis zwei benachbarte Farben immer Komplementärfarben sind"
        ),
        "kunst-hochdruck": (
            "warum beim Hochdruck die erhöhten Stellen drucken",
            "ob beim Hochdruck die tiefen Rillen besonders dunkel werden"
        ),
        "pflanzen-keimung": (
            "wie aus einem Samen ein Keimling wird",
            "ob ein Samen umso besser keimt, je mehr Wasser er bekommt"
        ),
        "pflanzen-bestaeubung": (
            "wie eine Biene einer Blüte bei der Bestäubung hilft",
            "ob Bienen jede Blüte bestäuben müssen"
        ),
        "pflanzen-verbreitung": (
            "warum die Schirmchen der Pusteblume so weit fliegen",
            "ob alle Samen einen Fallschirm brauchen"
        ),
        "wald-totholz": (
            "warum in einem abgestorbenen Baum noch so viel Leben steckt",
            "ob in einem Wald ohne tote Stämme immer mehr Platz für Tiere ist"
        ),
        "wald-pilz": (
            "wie sich ein Baum und ein Pilz im Boden helfen",
            "ob jeder Pilz dem Baum nur etwas wegnimmt"
        ),
        "wald-laub": (
            "warum der Blätterteppich im Wald nicht jedes Jahr dicker wird",
            "ob zwei gleich grosse Laubhaufen nach einem Monat immer noch gleich gross sind"
        ),
        "tierwelt-igel": (
            "warum der Igel einen Winterschlaf macht",
            "ob der Igel im Winterschlaf gar keine Energie braucht"
        ),
        "tierwelt-schneehase": (
            "warum der Schneehase in den Alpen im Winter fast weiss ist",
            "ob ein Schneehase erst beim ersten Schneefall weiss wird"
        ),
        "tierwelt-storch": (
            "wie ein Weissstorch in der Schweiz überwintern kann",
            "ob jeder Weissstorch, den man im Winter sieht, zu spät abgeflogen ist"
        ),
        "stoffe-papier": (
            "warum die Altpapiersammlung hilft, Holz zu sparen",
            "ob die Zeitung nach dem Lesen als Rohstoff wertlos ist"
        ),
        "stoffe-glas": (
            "warum es bei manchen Schweizer Glassammlungen drei Farben gibt",
            "ob eine blaue Glasflasche bei drei Sammelfarben zum Weissglas gehört"
        ),
        "stoffe-mehrweg": (
            "warum dieselbe Mehrwegflasche mehrmals im Laden stehen kann",
            "ob eine Mehrwegflasche vor jeder Füllung eingeschmolzen wird"
        ),
        "zahlen-strahl": (
            "warum die Schritte auf dem Zahlenstrahl gleich lang sind",
            "ob jeder Strich auf einem Zahlenstrahl immer einen Einer bedeutet"
        ),
        "zahlen-nachbarn": (
            "wie ich die Nachbarzahlen einer Zahl finde",
            "ob die Nachbarn der Vierzig beide kleiner als vierzig sind"
        ),
        "zahlen-buendel": (
            "wozu ich die Null in der Stellenwerttafel brauche",
            "ob ich bei einer ganzen Zahl eine Null in der Mitte einfach weglassen kann"
        ),
        "zahlreihe-teiler": (
            "wie ich einen Teiler einer Zahl erkenne",
            "ob jede kleinere positive ganze Zahl ein Teiler der grösseren ist"
        ),
        "zahlreihe-vielfache": (
            "wie ich das erste positive gemeinsame Vielfache finde",
            "ob ich für das kleinste gemeinsame Vielfache immer beide Zahlen malnehmen muss"
        ),
        "zahlreihe-primzahl": (
            "warum die Eins keine Primzahl ist",
            "ob alle ungeraden Zahlen Primzahlen sind"
        ),
        "flaeche-rand": (
            "wie ich den Umfang eines Rechtecks berechne",
            "ob zwei Nachbarseiten zusammen schon als ganzer Umfang genügen"
        ),
        "flaeche-rechteck": (
            "wie ich die Fläche eines Rechtecks mit Kästchen messen kann",
            "ob ein Rechteck mit längerem Rand immer auch grösser in der Fläche ist"
        ),
        "flaeche-dreieck": (
            "warum eine Diagonale die Fläche eines Rechtecks halbiert",
            "ob jedes Dreieck in einem Rechteck genau die Hälfte bedeckt"
        ),
        "rund-kreis": (
            "was das Besondere an einer Kreislinie ist",
            "ob der Mittelpunkt selbst zur Kreislinie eines Münzrands gehört"
        ),
        "rund-radius": (
            "wo der Radius eines Kreises beginnt und endet",
            "ob der Radius länger wird, wenn er schräg nach oben zeigt"
        ),
        "rund-durchmesser": (
            "warum der Durchmesser doppelt so lang wie der Radius ist",
            "ob jede Strecke zwischen zwei Punkten der Kreislinie ein Durchmesser ist"
        ),
        "daten-anzahl": (
            "was die absolute Häufigkeit aussagt",
            "ob ich für die absolute Häufigkeit durch die Gesamtzahl teilen muss"
        ),
        "daten-anteil": (
            "wie ich Treffer bei unterschiedlich vielen Versuchen vergleichen kann",
            "ob mehr Treffer immer einen grösseren Trefferanteil bedeuten"
        ),
        "daten-mittel": (
            "wie ich den Durchschnitt mehrerer Zahlen berechne",
            "ob der Durchschnitt schon in der Liste vorkommen muss"
        ),
        "wortart-nomen": (
            "warum ich «Freude» grossschreibe, obwohl ich sie nicht anfassen kann",
            "ob nur Dinge, die ich anfassen kann, Nomen sind"
        ),
        "wortart-verb": (
            "warum ich «ich winke», aber «du winkst» sage",
            "ob ich ein Verb im Satz immer in der Grundform lassen muss"
        ),
        "wortart-adjektiv": (
            "was mir ein Adjektiv über einen Drachen verrät",
            "ob ein Adjektiv immer direkt vor einem Nomen stehen muss"
        ),
        "zeichen-ende": (
            "wie «Du kommst mit» einmal eine Frage und einmal ein Befehl sein kann",
            "ob nach einem Fragezeichen am Satzende noch ein Punkt stehen muss"
        ),
        "zeichen-komma": (
            "wieso in «Hut, Schal und Jacke» nur ein Komma steht",
            "ob ich in einer einfachen Liste vor jedem «und» ein Komma brauche"
        ),
        "zeichen-rede": (
            "woran ich in einer Geschichte sehe, was eine Figur genau sagt",
            "ob auch der Begleitsatz «ruft Mia» zwischen den Anführungszeichen stehen muss"
        ),
        "wortbau-stamm": (
            "was ein Spielplatz mit einer Spielerin zu tun hat",
            "ob «Ball» zur Wortfamilie von «spielen» gehört, weil ich damit spielen kann"
        ),
        "wortbau-grundwort": (
            "warum es «die Haustür» heisst, obwohl es «das Haus» heisst",
            "ob bei «das Baumhaus» der Baum den Artikel bestimmt"
        ),
        "wortbau-chen": (
            "wie aus einem Haus ein Häuschen wird",
            "ob sich bei «-chen» immer auch ein Laut im Wort verändern muss"
        ),
        "satz-zweit": (
            "ob das Verb in «Auf dem Dach sitzt ein Spatz» wirklich an zweiter Stelle steht",
            "ob das Verb in einem solchen Aussagesatz immer das zweite Wort sein muss"
        ),
        "satz-frage": (
            "wie ich aus «Du magst Birnen» eine Frage mache, die mit dem Verb anfängt",
            "ob jede Frage mit einem Fragewort wie «wer» oder «wann» anfangen muss"
        ),
        "satz-klammer": (
            "warum «auf» in «Ich räume mein Zimmer auf» ganz hinten steht",
            "ob «räume» und «auf» in diesem Satz zwei verschiedene Tätigkeiten sind"
        ),
        "sinn-synonym": (
            "ob ich für «beginnen» auch «anfangen» sagen kann",
            "ob ich ähnliche Wörter in jedem Satz beliebig tauschen kann"
        ),
        "sinn-gegenteil": (
            "was «leise» zum Gegenteil von «laut» macht",
            "ob jedes Wort mit einer anderen Bedeutung schon ein Gegenwort ist"
        ),
        "sinn-doppelt": (
            "wie «Ball» ein Spielzeug und auch ein Tanzfest bedeuten kann",
            "ob zwei Wörter dasselbe bedeuten müssen, wenn sie genau gleich geschrieben und gesprochen werden"
        ),
        "luzern-kapellbruecke": (
            "was die Bilder unter dem Dach der Luzerner Kapellbrücke erzählen",
            "ob alle alten Bilder den Brand von 1993 überstanden haben"
        ),
        "luzern-spreuerbruecke": (
            "warum die Spreuerbrücke in Luzern so heisst",
            "ob der erste Steg schon bis ans andere Ufer der Reuss führte"
        ),
        "luzern-nadelwehr": (
            "wozu in der Reuss in Luzern so grosse Nadeln stecken",
            "ob man mit den Nadeln im Reusswehr ein Loch in einer Socke flicken kann"
        ),
        "bern-aareschlaufe": (
            "ob die Berner Altstadt auf einer Insel liegt",
            "ob man von der Altstadt aus in jeder Richtung über die Aare müsste, um aufs übrige Land zu kommen"
        ),
        "bern-zytglogge": (
            "wie der Zytglogge vom Rand der Stadt Bern mitten in die Altstadt kam",
            "ob der Zytglogge abgebaut und in der Stadtmitte wieder aufgebaut wurde"
        ),
        "bern-lauben": (
            "wie ich in Bern bei Regen durch die Gassen gehen und dabei oft im Trockenen bleiben kann",
            "ob die Berner Lauben unterirdische Gänge sind"
        ),
        "alpen-grimsel": (
            "wie Waren über den Grimselpass kamen, als es dort nur schmale Wege gab",
            "ob die Saumtiere immer einen Wagen hinter sich hatten"
        ),
        "alpen-wassen": (
            "wieso ich im Zug auf der Gotthard-Bergstrecke die Kirche von Wassen dreimal sehen kann",
            "ob dort drei genau gleiche Kirchen nebeneinander stehen"
        ),
        "alpen-rigi": (
            "warum auf der Bahnstrecke von Vitznau auf die Rigi eine Art Leiter zwischen den Schienen liegt",
            "ob die Leiter zwischen den Schienen für Menschen zum Klettern gedacht ist"
        ),
        "seen-brienzersee": (
            "warum der Brienzersee manchmal türkis und ein wenig milchig aussieht",
            "ob der Brienzersee das ganze Jahr genau dieselbe Farbe hat"
        ),
        "seen-genfersee": (
            "wo die Rhone bleibt, wenn sie in den Genfersee fliesst",
            "ob die Rhone erst in der Stadt Genf entspringt"
        ),
        "seen-bodensee": (
            "welche drei Länder ein Ufer am Bodensee haben",
            "ob das ganze Bodenseeufer in der Schweiz liegt"
        ),
        "alltag-eisschrank": (
            "wie Familien früher Essen kühl hielten, wenn sie keinen Strom hatten",
            "ob der alte Eisschrank einen geschmolzenen Eisblock selbst wieder gefrieren lassen konnte"
        ),
        "alltag-waschtag": (
            "warum Familien auf dem Land früher oft mehrere Tage für die grosse Wäsche brauchten",
            "ob früher auch die Windeln nur bei der grossen Wäsche gewaschen wurden"
        ),
        "alltag-schiefertafel": (
            "wie Schulkinder früher das Schreiben auf einer kleinen Steintafel übten",
            "ob ein Kind für jedes neue Wort eine neue Schiefertafel brauchte"
        ),
        "saiten-geige": (
            "warum die Geigerin Harz auf die Haare ihres Bogens reibt",
            "ob das Harz den Bogen möglichst rutschig machen soll"
        ),
        "saiten-gitarre": (
            "wie ich auf derselben Gitarrensaite einen höheren Ton spielen kann",
            "ob ich für jeden neuen Ton eine andere Saite zupfen muss"
        ),
        "saiten-klavier": (
            "was im Klavier passiert, wenn ich eine Taste drücke",
            "ob der ganze Klavierton aus der Taste selbst kommt"
        ),
        "blasen-klarinette": (
            "wozu die Klarinette ein dünnes Blättchen am Mundstück hat",
            "ob das Blättchen bloss ein Schmuckstück am Mundstück ist"
        ),
        "blasen-querfloete": (
            "wohin ich bei einer Querflöte blase",
            "ob ich das ganze Mundloch mit den Lippen dicht verschliessen muss"
        ),
        "blasen-posaune": (
            "warum der Posaunist beim Spielen ein Rohr vor- und zurückschiebt",
            "ob das Rohr der Zugposaune beim Herausschieben kürzer wird"
        ),
        "schlag-pauke": (
            "wozu die Paukenspielerin einen Fuss braucht, wenn sie mit den Händen spielt",
            "ob das Pedal einer Pedalpauke nur ein Schalter für laut und leise ist"
        ),
        "schlag-trommel": (
            "warum die kleine Trommel schnarrt, obwohl ich nur oben draufschlage",
            "ob die Stöcke direkt auf die Drähte schlagen müssen, damit es schnarrt"
        ),
        "schlag-xylophon": (
            "wie ich einen langen Ton auf dem Xylophon spiele, wenn jeder Ton so kurz klingt",
            "ob ein einziger Schlag für einen langen Xylophonwirbel reicht"
        ),
        "tanz-spiegel": (
            "wie ich beim Tanzen das Spiegelbild von jemandem spielen kann",
            "ob das Spiegelkind warten soll, bis der ganze Tanz fertig ist"
        ),
        "tanz-kanon": (
            "ob man einen Kanon auch tanzen kann",
            "ob jede Gruppe für einen Tanzkanon ganz andere Schritte erfinden muss"
        ),
        "tanz-hoehe": (
            "wie ich dieselbe Tanzbewegung auf drei Höhen zeigen kann",
            "ob ich für eine tiefe Bewegung immer langsamer tanzen muss"
        ),
        "textil-spinnen": (
            "wie ein langer Faden aus lauter kurzen Wollfasern entsteht",
            "ob man beim Spinnen jedes einzelne Wollhaar ans nächste knüpfen muss"
        ),
        "textil-weben": (
            "wie der Faden beim einfachen Weben durch die anderen Fäden geht",
            "ob der Querfaden bei der Leinwandbindung einfach über allen Fäden liegen bleiben kann"
        ),
        "textil-stricken": (
            "wieso sich ein gestrickter Schal dehnen kann",
            "ob ein gestrickter Schal aus lauter geraden Fäden besteht, die nur nebeneinanderliegen"
        ),
    ]
}
