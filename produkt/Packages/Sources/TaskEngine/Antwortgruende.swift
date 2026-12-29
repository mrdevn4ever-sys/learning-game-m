/// Der Text muss auch nach einer freien Eingabe ohne angezeigte Antworten
/// verständlich bleiben. Bei geändertem Wortlaut gilt wieder der Originaltext.
extension Lernstation {
    var antwortgrund: String {
        guard let g = Self.antwortgründe[code], g.frage == kontrollfrage,
              g.antwort == antworten[richtig] else { return warum }
        return g.grund
    }

    private static let antwortgründe: [String: (frage: String, antwort: String, grund: String)] = [
        "BS.1.A.1.2c": (
            "Nach dem Lauf schlägt Tims Herz schon langsamer. Er atmet noch genauso schnell wie direkt nach dem Lauf. Was ist zuerst ruhiger geworden?",
            "Der Herzschlag ist ruhiger geworden.",
            "Tims Herz schlägt langsamer. Er atmet noch genauso schnell wie direkt nach dem Lauf."),
        "MA.1.B.1.f": (
            "Du legst aus 30 quadratischen Marken ein Rechteck mit 6 Marken pro Reihe. Wie viele volle Reihen erhältst du, wenn du alle Marken verwendest?",
            "5",
            "Vier Reihen mit je sechs Marken ergeben 24. Die sechs übrigen Marken füllen genau eine weitere Reihe. So erhältst du fünf volle Reihen."),
        "MU.1.B.1.2b": (
            "Du sprichst «Der Hund bellt», ein Wort pro Schlag. Du beginnst auf Schlag eins. Auf Schlag vier ist Pause. Wann sagst du «bellt»?",
            "Ich sage es auf Schlag drei.",
            "Auf Schlag eins sagst du «Der», auf Schlag zwei «Hund» und auf Schlag drei «bellt». Auf Schlag vier bleibst du still."),
        "NMG.6.1.c": (
            "Ali und Bea haben je acht Minuten Zeit. Ali braucht für seine Aufgaben neun Minuten. Bea braucht sieben Minuten für ihre Aufgaben. Was passiert, wenn die Aufgaben so verteilt bleiben?",
            "Ali hat eine Minute zu wenig Zeit.",
            "Ali braucht neun Minuten und hat nur acht. Ihm fehlt eine Minute. Bea braucht sieben ihrer acht Minuten und hat eine Minute übrig."),
        "NMG.9.3.g": (
            "Ein Verein wirbt für die Rückkehr des Markts und zeigt nur alte Bilder voller Stände. Was lässt sich erkennen?",
            "Die Auswahl passt zu seinem heutigen Ziel.",
            "Die Bilder mit vielen Ständen passen zum Wunsch, den Markt zurückzuholen. Wie der Markt an anderen Tagen aussah, bleibt offen."),
        "FS2E.6.C.1.c": (
            "Eine Klasse schreibt «We make soup.» Wie fragst du auf Englisch nach den Zutaten?",
            "What do you put in your soup?",
            "Mit «What» fragst du, was in die Suppe kommt. «Put in» heisst hier hineingeben. Mit «When» fragst du nach der Zeit."),
        "BG.1.A.1.b": (
            "Lea sieht einen Tisch zuerst von oben. Welche zweite Ansicht wechselt den Blickwinkel?",
            "Lea blickt vom Boden unter den Tisch.",
            "Von oben sieht Lea die Tischplatte. Vom Boden aus sieht sie die Unterseite."),
        "BG.1.A.2.2b": (
            "Kim sieht einen Ball nach links rollen. Welche Aussage vergleicht zwei Beobachtungen zur Bewegung?",
            "Wie Kim sah ich den Ball nach links rollen.",
            "Kim und die andere Person haben beide gesehen, dass der Ball nach links rollte."),
        "BG.1.A.3.b": (
            "Ein Plakat soll einen einzigen Stern sofort zeigen. Welcher Aufbau hebt ihn durch freien Raum hervor?",
            "Er steht allein in einer grossen Lücke.",
            "Rund um den Stern bleibt viel Platz frei. So fällt er sofort auf."),
        "BG.1.B.1.1b": (
            "Sina hat zwei Ideen für eine Fahne ausprobiert. Wie kann sie später beide Versuche zeigen?",
            "Sie behält beide Skizzen und markiert ihren Favoriten.",
            "Auf den Skizzen sieht man beide Ideen. Die Markierung zeigt, welche Sina besser gefällt."),
        "BG.1.B.1.2a": (
            "Was erzählt Liv über die persönliche Bedeutung ihres Bildes?",
            "Das rote Velo erinnert mich an die erste Fahrt mit Papa.",
            "Das rote Velo erinnert Liv an ein Erlebnis mit ihrem Papa. Das macht das Bild für sie besonders."),
        "BG.1.B.1.2b": (
            "Welche Bildlegende erklärt eine Änderung mit einem Fachbegriff?",
            "Der dunklere Himmel verstärkt den Hell-Dunkel-Kontrast zum weissen Mond.",
            "«Hell-Dunkel-Kontrast» nennt man den Unterschied zwischen Hell und Dunkel. Vor dem dunkleren Himmel fällt der weisse Mond stärker auf."),
        "BG.2.A.1.a": (
            "Welche Idee macht aus einem Löffel ein Tier?",
            "Der Löffel bekommt Flossen und wird ein Fisch.",
            "Der Löffel wird zum Körper des Fisches. Die Flossen sitzen direkt daran."),
        "BG.2.A.1.b": (
            "Welche Frage lässt mehrere erfundene Antworten für eine Baumzeichnung zu?",
            "Wie könnte ein Baum Uhren tragen?",
            "Die Uhren könnten wie Blüten am Baum wachsen oder wie Früchte von den Ästen hängen."),
        "BG.2.A.2.1d": (
            "Beim Kritzeln entsteht ein Haken. Wie wird er zum wiederkehrenden Zeichen?",
            "Ich zeichne den Haken in mehreren Grössen als Wellenkamm.",
            "Du zeichnest den Haken immer wieder. So erkennst du ihn in jeder Welle."),
        "BG.2.A.2.2a": (
            "Eda sieht in ihrem Bild eine lange leere Strasse. Welche Idee greift genau diese Stelle auf?",
            "Auf der leeren Strasse zeichne ich ein Rennen.",
            "Das Rennen findet genau dort statt, wo Eda die leere Stelle entdeckt hat."),
        "BG.2.A.2.2b": (
            "Du möchtest nur den Einfluss der Grösse des Sterns prüfen. Welche Änderung passt?",
            "Nur den Stern vergrössern.",
            "Wenn du nur den Stern grösser machst, kannst du sehen, wie seine Grösse das Bild verändert."),
        "BG.2.B.1.5a": (
            "Für «lang» ziehst du eine Linie. Für «kurz» setzt du einen Punkt. Was passt zu «lang, kurz, lang»?",
            "Ich zeichne eine Linie, einen Punkt und eine Linie.",
            "«Kurz» steht in der Mitte. Darum zeichnest du den Punkt zwischen die beiden Linien."),
        "BG.2.B.1.5b": (
            "Ein gezeichneter Ball fällt, berührt den Boden und steigt wieder. Wo in dieser Dreierfolge ist er am tiefsten?",
            "Im mittleren Bild.",
            "Im ersten Bild fällt der Ball noch. Im zweiten berührt er den Boden. Im dritten steigt er schon wieder."),
        "BG.3.B.1.1a": (
            "Noa schaut ein Bild an. Welcher Satz beschreibt eine Wirkung?",
            "Das rote Boot erinnert mich an die Ferien.",
            "Das rote Boot weckt bei Noa eine Erinnerung. So wirkt das Bild auf Noa."),
        "BS.1.A.1.1e": (
            "Was passt zum Lauftakt über die nächste niedrige Hürde?",
            "Der Schritt bleibt flach und die Bodenkontakte kurz.",
            "Mit einem flachen Schritt und kurzen Bodenkontakten kannst du im gleichen Takt weiterlaufen."),
        "BS.1.A.1.2e": (
            "Im Mondspiel zählt pro Lebensjahr der Figur eine Laufminute. Bo ist zehn. Welcher Plan verbindet dieses Ziel mit regelmässigem Laufen?",
            "Bo plant immer wieder Läufe mit einem Ziel von zehn Minuten.",
            "Im Mondspiel sind es für Bo zehn Minuten, eine für jedes Lebensjahr. Regelmässig heisst, dass Bo immer wieder einen Lauf plant."),
        "BS.1.A.1.3a": (
            "Auf Bos Hof liegt der Brunnen zwischen Tor und Baum. Bo geht vom Baum zum Tor. Was sieht er unterwegs?",
            "Er kommt am Brunnen vorbei.",
            "Der Brunnen liegt zwischen Baum und Tor. Auf dem Weg vom Baum zum Tor kommt Bo deshalb am Brunnen vorbei."),
        "BS.1.B.1.3e": (
            "Die Bodenpfeile zeigen die Strecke in jeweils einer Sekunde. Im Film sind alle Pfeile bis zum Absprung gleich lang. Was fehlt für einen Steigerungslauf?",
            "Die Zunahme des Tempos fehlt.",
            "Gleich lange Pfeile zeigen hier gleiches Tempo. Bei einem Steigerungslauf würden die Pfeile nach und nach länger."),
        "BS.2.A.1.6a": (
            "In Bens Spiel ist die offene Hand das Zeichen für Halt. Vor dem Tor sieht er sie. Was bedeutet sie?",
            "Ben soll anhalten.",
            "In Bens Spiel bedeutet die offene Hand «Halt». Darum bleibt Ben vor dem Tor stehen."),
        "BS.2.B.1.1d": (
            "In Finns Plan fehlt eine Aufgabe für die Kraft. Welches Bild passt dazu?",
            "Eine Figur hält eine Form gegen die Schwerkraft.",
            "Die Schwerkraft zieht die Figur nach unten. Um in dieser Form zu bleiben, braucht die Figur Muskelkraft."),
        "BS.3.C.1.2e": (
            "Ein Duo wechselt im Tanzspiel zwischen Walzerbögen und Rock-’n’-Roll-Kicks. Zu welchem Teil gehören die schnellen Kicks?",
            "Es zeigt den Rock ’n’ Roll.",
            "In diesem Tanzspiel gehören die schnellen Kicks zum Rock ’n’ Roll und die Bögen zum Walzer."),
        "BS.4.B.1.2a": (
            "Beim Ballführen soll der Ball für die Figur gut erreichbar bleiben. Wo passt der Ball auf dem Bild besser hin?",
            "Dicht neben die Figur.",
            "Ist der Ball nah bei der Figur, kann sie ihn beim nächsten Schritt leicht wieder erreichen."),
        "BS.4.B.1.4d": (
            "Es gibt zwei Tore. Lina schützt das rechte Tor. Das linke Tor ist frei. Wo stellt sich Timo im Plan auf, damit beide Tore gedeckt sind?",
            "Vor dem linken Tor.",
            "Lina schützt schon das rechte Tor. Nur vor dem linken Tor fehlt noch jemand."),
        "BS.5.1.1a": (
            "Im Hof von Lou liegt ein Ball auf der Spur. Das Zeichen fehlt. Was plant Lou?",
            "Lou wartet am Start.",
            "Der Ball liegt noch auf der Spur und das Startzeichen fehlt. Deshalb wartet Lou."),
        "BS.5.1.1b": (
            "Bei Eva beginnt das Bremsfeld erst an der Linie, vor der sie stehen soll. Passt das?",
            "Nein, das Feld muss vor der Linie liegen.",
            "Eva braucht beim Bremsen noch ein Stück Weg. Beginnt sie erst an der Linie zu bremsen, kommt sie zu spät zum Stehen."),
        "BS.6.A.1.e": (
            "Im Film von Fadi wechseln die Arme. Sein Gesicht zeigt durchgehend nach oben. Welche Crawlart ist zu sehen?",
            "Fadi schwimmt Rückencrawl.",
            "Beim Rückencrawl bewegen sich die Arme abwechselnd und das Gesicht zeigt nach oben."),
        "BS.6.C.1.1c": (
            "Eva kennt nur ein Becken. Belegt ein Erfolg dort, dass sie bei Strömung gleich gut zurechtkommt?",
            "Nein, Strömung verändert die Aufgabe.",
            "Im Becken hat Eva gezeigt, was sie dort kann. In einer Strömung kann das Wasser sie vom geplanten Weg abbringen."),
        "BS.6.C.1.2a": (
            "Im neuen Spiel braucht jemand beim roten Tor Hilfe. Welcher Ort gehört in den Ruf?",
            "Ava nennt das rote Tor.",
            "Das rote Tor ist die Stelle, an der jemand Hilfe braucht. Wenn Ava das Tor im Ruf nennt, weiss der Badmeister, wo er helfen soll."),
        "D.1.A.1.e": (
            "«Noch still bleiben», sagt eine Dirigentin und hebt die Hand. Die Gruppe schweigt. Was bedeutet das Zeichen in dieser Szene?",
            "Die Gruppe soll noch warten.",
            "Die Dirigentin sagt «Noch still bleiben» und hebt dabei die Hand. Die Gruppe soll also weiter schweigen."),
        "D.1.C.1.e": (
            "«Die Staffel beginnt nach dem Aufwärmen», sagt eine Trainerin. Du kennst «Staffel» noch nicht. Was hilft dir, den Ausdruck zu verstehen?",
            "«Was genau ist hier mit Staffel gemeint?»",
            "Mit «Was genau ist hier mit Staffel gemeint?» bittest du die Trainerin, dir das Wort zu erklären."),
        "D.1.D.1.a": (
            "«Was hat dir beim Zuhören geholfen?», fragt Lea nach einer Geschichte. Welche Antwort nennt eine Hilfe?",
            "«Ich habe mir das Boot auf den Wellen vorgestellt.»",
            "Wenn du dir das Boot auf den Wellen vorstellst, entsteht ein Bild im Kopf. Das kann dir beim Zuhören helfen."),
        "D.2.A.1.c": (
            "«Die Katze schläft. Die Katze träumt.» Welches Tierwort steht in beiden Sätzen?",
            "Katze",
            "Die Katze schläft und die Katze träumt. In beiden Sätzen findest du das Wort «Katze»."),
        "D.2.A.1.e": (
            "«Beim Frühstück trinkt Lio eine …» Wie geht der Satz passend zu «eine» weiter?",
            "Tasse Tee.",
            "Es heisst «die Tasse». Deshalb passt «eine Tasse Tee» in den Satz."),
        "D.2.B.1.g": (
            "«Turnplan. Rot am Dienstag, Blau am Freitag. Änderung. Blau trainiert diese Woche am Mittwoch.» Wann trainiert Blau diese Woche?",
            "Am Mittwoch.",
            "Die Änderung gilt für diese Woche. Darum trainiert Blau ausnahmsweise am Mittwoch."),
        "D.2.C.1.e": (
            "Du möchtest eine ruhige Szene lesen. Welcher Anfang passt wegen seiner Wortwahl besser?",
            "Die Wolke zog gemächlich über den stillen See.",
            "«Gemächlich» heisst langsam und ohne Eile. Das passt zum stillen See und lässt die Szene ruhig wirken."),
        "D.2.D.1.a": (
            "Lina möchte etwas über einen lustigen Streich lesen. Welcher Anfang erzählt von einem Streich?",
            "«Zum Spass tauschte ich Opas Hausschuhe gegen zwei riesige Plüschfüsse aus.»",
            "Statt seiner Hausschuhe findet Opa riesige Plüschfüsse vor. Mit diesem Tausch will ihn jemand zum Spass überraschen."),
        "D.2.D.1.c": (
            "«Wie hast du den Abfahrtsort gefunden?», fragt Ella nach dem Lesen. Welche Antwort beschreibt eine Lesestrategie?",
            "«Ich habe das Wort ‹Abfahrt› gesucht und den Satz daneben gelesen.»",
            "Das Kind erklärt zwei Schritte. Es sucht zuerst das Wort «Abfahrt» und liest dann den Satz daneben."),
        "D.3.B.1.b": (
            "Mila zeichnet erst eine geschlossene Knospe, später eine offene Blüte. Welche Beschreibung passt zu den Zeichnungen?",
            "Erst war die Blüte zu, dann ging sie auf.",
            "Auf der ersten Zeichnung ist die Knospe noch zu. Auf der zweiten ist die Blüte offen."),
        "D.3.B.1.g": (
            "Ein Bericht soll zeigen, wie eine Klassenzeitung entsteht. Nach dem Schreiben wird korrigiert und erst dann gedruckt. Welche Stichwörter stehen in der richtigen Reihenfolge?",
            "Schreiben, Korrigieren, Drucken.",
            "Zuerst schreibt die Klasse die Texte. Dann verbessert sie die Fehler. Erst danach wird die Zeitung gedruckt."),
        "D.3.C.1.a": (
            "Du spielst im Zoo die Person am Eingang. Du möchtest einen Gast begrüssen und ihm eine Frage stellen. Was sagst du?",
            "«Willkommen! Möchtest du einen Plan?»",
            "Mit «Willkommen!» begrüsst du den Gast. Danach fragst du, ob er einen Plan möchte."),
        "D.3.C.1.b": (
            "«Wo sitzt du und was zeichnest du?», fragt ein Kind. Welche Antwort passt zu beiden Fragen?",
            "«Ich sitze am Fenster und zeichne ein Pferd.»",
            "«Am Fenster» sagt, wo du sitzt. «Ein Pferd» sagt, was du zeichnest."),
        "D.3.C.1.c": (
            "«Mein Velo ist kaputt. Ich kann nur zu Fuss kommen.» Was greift das Problem auf und bietet eine gemeinsame Lösung an?",
            "«Dann gehen wir zusammen zu Fuss.»",
            "Weil das Velo kaputt ist, kommt das Kind zu Fuss. Du bietest an, mitzugehen."),
        "D.3.D.1.c": (
            "«Wo soll ich anfangen?», fragt ein Kind nach einer Erklärung. Welche Änderung beantwortet genau diese Rückfrage?",
            "«Beginne beim roten Punkt oben links.»",
            "Der rote Punkt zeigt dem Kind, wo es anfangen soll. «Oben links» hilft ihm, den Punkt zu finden."),
        "D.4.A.1.e": (
            "Im Titel «Die Insel» soll direkt vor «Insel» das Wort «grüne» stehen. Wo setzt du die Schreibmarke, wenn du «grüne» und danach einen Abstand tippst?",
            "Direkt vor das grosse I von «Insel».",
            "Wenn du direkt vor dem I «grüne» und einen Abstand tippst, entsteht «Die grüne Insel»."),
        "D.4.A.1.g": (
            "Reto notiert «Turnhalle, Pfiff, Start». Welche Fassung erzählt das Geschehen in ganzen Sätzen aus Retos Sicht in der Ichform?",
            "In der Turnhalle hörte ich den Pfiff. Ich rannte los.",
            "Reto erzählt mit «ich», was er selbst gehört und getan hat."),
        "D.4.B.1.b": (
            "Kim schenkt Jo ein Bild. Jo möchte sich bei Kim bedanken. Wie beginnt Jos Karte?",
            "Hoi Kim! Danke für dein Bild!",
            "Kim hat Jo das Bild geschenkt. Darum begrüsst Jo auf der Karte zuerst Kim und bedankt sich dann für das Bild."),
        "D.4.B.1.d": (
            "«Wohin bringst du das Paket?», fragt Lio. Welche Antwort von Ena nennt das Ziel des Pakets?",
            "«Ich bringe es ins Lehrerzimmer», sagt Ena.",
            "«Wohin?» fragt nach dem Ziel. Mit «ins Lehrerzimmer» sagt Ena, wohin sie das Paket bringt."),
        "D.4.C.1.a": (
            "In einer Geschichte dient ein Blatt als Schirm. Welche neue Idee macht wieder aus einem Pflanzenteil einen Schirm?",
            "Ein Käfer hält eine Blüte als Schirm über sich.",
            "Auch eine Blüte ist ein Teil einer Pflanze. Der Käfer hält sie wie einen Schirm über sich."),
        "D.4.C.1.d": (
            "Dein Plan beginnt mit «Ausflug im Wald». Als Lösung steht schon fest «Ein Ersatzrad macht den Leiterwagen wieder fahrbereit». Welches Problem passt dazwischen?",
            "Am Leiterwagen bricht ein Rad.",
            "Das Ersatzrad hilft, weil ein Rad am Leiterwagen kaputt ist. Mit dem neuen Rad kann der Wagen wieder rollen."),
        "D.4.C.1.f": (
            "Dein Bericht soll zeigen, wie das Team den Ausfall des Zuges bewältigt. Welche Ergänzung zeigt, wie das Team zum Wettkampf kommt?",
            "Das Team findet eine Busverbindung und kommt rechtzeitig an.",
            "Der Zug fällt aus. Mit dem Bus kommt das Team trotzdem rechtzeitig zum Wettkampf."),
        "D.4.D.1.c": (
            "Ein Kind hört zum ersten Mal von deiner Bastelidee. Welcher erste Satz macht das Material sofort klar?",
            "Nimm ein Blatt Papier.",
            "Mit «ein Blatt Papier» nennst du gleich das Material. So weiss das Kind, was es bereitlegen soll."),
        "D.4.E.1.c": (
            "Auf einem Wegweiser steht «Aula». Neue Kinder kennen nur das Wort «Saal». Beides meint denselben Raum. Welche Einladung hilft ihnen am Wegweiser?",
            "Wir treffen uns im grossen Saal. Auf dem Wegweiser heisst er Aula.",
            "Die Einladung nennt beide Wörter. So erkennen die Kinder am Wegweiser, dass «Aula» ihr gesuchter Saal ist."),
        "D.4.E.1.d": (
            "«Unsere Ausstellung beginnt am Samstag um zehn Uhr.» Als Treffpunkt fehlt der Schuleingang. Welche Ergänzung schliesst genau diese Lücke?",
            "Wir warten am Schuleingang.",
            "Der Tag und die Uhrzeit stehen schon fest. «Am Schuleingang» sagt den Gästen, wo sie sich treffen sollen."),
        "D.4.E.1.e": (
            "Chor und Theatergruppe proben an verschiedenen Orten. Welche Überschrift kennzeichnet den Abschnitt, der nur den Probenort des Chors nennt?",
            "Ort der Chorprobe.",
            "Die Überschrift nennt den Chor und sagt, dass es um den Ort seiner Probe geht."),
        "D.4.G.1.b": (
            "Malik hat für eine Geschichte erst drei Orte gezeichnet und dann den See gewählt. Welcher Satz erzählt, wie er geplant hat?",
            "Ich zeichnete drei Orte und suchte mir den See aus.",
            "Malik erzählt, wie er zuerst drei Orte zeichnete und dann einen davon für seine Geschichte auswählte."),
        "D.4.G.1.e": (
            "«Diese Burg hat einen hohen Wurm.» Gemeint ist ein Turm. Die Rechtschreibprüfung lässt «Wurm» unmarkiert. Was erklärt die Lücke in der Kontrolle?",
            "«Wurm» ist selbst ein Wort. Die Prüfung hat die Verwechslung hier übersehen.",
            "«Wurm» und «Turm» sind beide richtig geschriebene Wörter. Hier ist ein Teil der Burg gemeint. Darum passt «Turm»."),
        "D.5.C.1.b": (
            "Wie viele Wörter stehen im Satz «Die Schneeflocke tanzt.»?",
            "Drei Wörter.",
            "Die Wörter sind «Die», «Schneeflocke» und «tanzt». «Schneeflocke» zählt als ein Wort."),
        "D.6.A.1.f": (
            "In einem Zweizeiler beginnen beide Zeilen mit «Im Regen» und ein Gegenstand spricht. Welche Fassung übernimmt beide Merkmale?",
            "«Im Regen ruft der Stuhl.\nIm Regen lädt er mich mit ‹Komm, setz dich!› ein.»",
            "Beide Zeilen beginnen mit «Im Regen». Der Stuhl spricht, als er «Komm, setz dich!» ruft."),
        "D.6.A.2.c": (
            "«Eine Tür knarrt. Eine Katze tritt ein.» Wer erzählt, was beim Lesen im eigenen Kopf passiert ist?",
            "«Beim Knarren stellte ich mir eine riesige alte Tür vor.»",
            "In der Geschichte knarrt eine Tür. Dass sie riesig und alt ist, stellt sich das Kind selbst vor."),
        "D.6.A.2.e": (
            "«Im Gang höre ich nur meine Schritte. Ich setze die rote Mütze auf.» «Der Gang wirkt wegen der Geräusche einsam auf mich», sagt Liv. Auf welche Stelle kann sie sich dabei beziehen?",
            "«Im Gang höre ich nur meine Schritte.»",
            "Wer im Gang nur die eigenen Schritte hört, kann sich allein fühlen. Liv erklärt mit dieser Stelle ihren Eindruck."),
        "D.6.C.1.a": (
            "Im Theater gibt ein Kind einem anderen den halben Apfel. Welche Handlung im Alltag zeigt auch das Teilen?",
            "Ich gebe jemandem die Hälfte meines Brotes.",
            "Das Kind im Theater gibt die Hälfte des Apfels ab. Du machst mit deinem Brot dasselbe."),
        "FS1E.5.C.2.c": (
            "Welches englische Wort enthält wie «night» die Folge «ight» und reimt sich darauf?",
            "flight",
            "«Flight» und «night» reimen sich. Bei beiden bleibt «gh» stumm. In «gift» hörst du zwischen dem kurzen i und dem t noch ein f."),
        "FS2F.6.C.1.b": (
            "«On rend les livres le lundi.» Die andere Gruppe gibt die Bücher am Freitag zurück. Was unterscheidet sich?",
            "Der Rückgabetag",
            "«Le lundi» heisst hier montags. Die andere Gruppe gibt die Bücher am Freitag zurück. Über die Sprache der Bücher erfährst du nichts."),
        "FS1E.1.B.1.c": (
            "Du suchst die Abfahrtszeit in «Meet at nine. The bus leaves at ten.» Auf welche englische Stelle hörst du gezielt?",
            "leaves at ten",
            "«leaves» bedeutet hier, dass der Bus abfährt. «at ten» nennt die Abfahrtszeit, also zehn Uhr."),
        "FS1E.1.C.1.a": (
            "«Please bring two balls to the garden.» Welche Nachricht behält Zahl und Ort bei?",
            "Bring zwei Bälle in den Garten.",
            "«two balls» bedeutet zwei Bälle. «to the garden» gibt das Ziel an, also den Garten."),
        "FS1E.3.B.1.c": (
            "Du beschreibst einen Spielzeughasen. Welcher Satz nennt ausdrücklich eine Fähigkeit?",
            "It can jump.",
            "Mit «can» sagst du, was der Hase kann. «jump» bedeutet springen."),
        "FS1E.4.A.1.b": (
            "Welche englische Meldung beschreibt einen grossen gelben Ball mit Sternen?",
            "My ball is big and yellow. It has stars.",
            "«big and yellow» heisst gross und gelb. «It has stars» sagt, dass auf dem Ball Sterne sind."),
        "FS1E.4.B.1.b": (
            "Auf dem Regalbrett stehen drei Bücher. Ein Regalbrett heisst «shelf». Welcher englische Satz nennt die genaue Zahl der Bücher?",
            "There are three books on the shelf.",
            "«Three books» bedeutet drei Bücher. Vor mehreren Büchern steht hier «There are»."),
        "FS1E.5.D.2.a": (
            "Welches englische Wortpaar zeigt dieselbe Mehrzahlbildung wie «cup» und «cups»?",
            "book and books",
            "Bei «cup» und «book» hängst du für die Mehrzahl ein s an. So entstehen «cups» und «books»."),
        "FS1E.5.E.1.b": (
            "Welche englische Zeile ist als direkte Frage mit dem passenden Satzzeichen geschrieben?",
            "Can you see the stars?",
            "Mit «Can you» beginnt hier eine Frage. Am Ende von «Can you see the stars?» steht deshalb ein Fragezeichen."),
        "FS1E.5.F.1.a": (
            "Ein Kind sagt «red» und «blue» auswendig. Für «green» liest es nach. Welcher Eintrag passt?",
            "Zwei Farben ohne Hilfe, eine mit Vorlage",
            "Das Kind sagt «red» und «blue» auswendig. Nur bei «green» braucht es die Vorlage."),
        "FS1E.5.F.1.b": (
            "Ein Kind kann ohne Hilfe Essen bestellen. Nur die Bitte um die Rechnung liest es noch ab. Was kann es üben, damit es auch diesen Teil frei sagen kann?",
            "Die Rechnung ohne Vorlage verlangen",
            "Das Essen kann das Kind schon ohne Hilfe bestellen. Jetzt kann es üben, auch ohne Zettel um die Rechnung zu bitten."),
        "FS1E.6.A.1.b": (
            "Eine Klasse liest vor der Pause, eine andere sagt «We read after the break.» Was haben beide gemeinsam?",
            "Beide lesen.",
            "«read» heisst lesen. Eine Klasse liest vor der Pause, die andere danach."),
        "FS1E.6.A.1.c": (
            "Zwei Kinder einer Schule berichten «I walk to school.» und «I take the bus to school.» Welche Aussage ist damit belegt?",
            "Die Kinder kommen auf verschiedene Arten zur Schule.",
            "«I walk» bedeutet, dass ein Kind zu Fuss geht. Das andere fährt mit dem Bus."),
        "FS1E.6.B.1.a": (
            "Ein Kind liest «We share stories at lunch.» Welcher Satz beschreibt einen persönlichen Eindruck statt nur die Handlung?",
            "Das gemeinsame Erzählen macht mich neugierig.",
            "Die Neugier ist dein eigenes Gefühl. Sie zeigt, wie das gemeinsame Erzählen auf dich wirkt."),
        "FS1F.1.A.1.c": (
            "Wann öffnet das Bad laut «La piscine ouvre à huit heures. Le cours commence à neuf heures»?",
            "Um acht Uhr.",
            "«ouvre» heisst öffnet. «à huit heures» bedeutet um acht Uhr. Der Kurs beginnt erst um neun."),
        "FS1F.1.A.2.a": (
            "Welches Bild entsteht bei «Un poisson dort dans une tasse»? «Une tasse» ist eine Tasse.",
            "Ein Fisch schläft in einer Tasse.",
            "«Un poisson» ist ein Fisch. «dort» bedeutet schläft und «dans une tasse» heisst in einer Tasse."),
        "FS1F.1.C.1.a": (
            "«Mardi, apporte une règle.» Welche Nachricht gibt die Bitte auf Deutsch wieder?",
            "Bring am Dienstag ein Lineal mit.",
            "«Mardi» heisst Dienstag. Mit «apporte une règle» bittet dich jemand, ein Lineal mitzubringen."),
        "FS1F.3.A.1.b": (
            "Jemand fragt «À quelle heure commence le film ?» Du möchtest vier Uhr angeben. Wie antwortest du auf Französisch?",
            "À quatre heures.",
            "«quatre» heisst vier. «À quatre heures» bedeutet um vier Uhr."),
        "FS1F.3.D.1.a": (
            "Wie sagst du auf Französisch, dass der Eintritt vier Franken kostet?",
            "L’entrée coûte quatre francs.",
            "«L’entrée» ist der Eintritt. «coûte quatre francs» heisst kostet vier Franken."),
        "FS1F.5.E.2.b": (
            "Welcher Ausdruck zeigt denselben verkürzten Begleiter wie «l’auto»? Antworte auf Französisch.",
            "l’orange",
            "«auto» und «orange» beginnen mit einem Vokal. Darum wird der Begleiter «la» bei beiden zu «l’»."),
        "FS1F.6.B.1.a": (
            "Welcher Satz beschreibt einen persönlichen Eindruck nach einem französischen Lied?",
            "Der Refrain macht mir Mut zum Mitsingen.",
            "Du sagst, dass der Refrain dir Mut macht. So erfahren die anderen, wie das Lied auf dich wirkt."),
        "FS2E.2.A.1.a": (
            "«Follow the green line to the library.» Welche Linie führt hier zur Bibliothek?",
            "Die grüne Linie.",
            "«green» heisst grün. Du sollst also der grünen Linie zur Bibliothek folgen."),
        "FS2E.2.A.2.a": (
            "Welche englische Stelle in «Drip, drip, drip. The tap is wet.» bildet durch Wiederholung ein Tropfgeräusch nach?",
            "Drip, drip, drip.",
            "«Drip» steht dreimal hintereinander. Beim Vorlesen klingt das wie drei Tropfen, die nacheinander fallen."),
        "FS2E.3.B.1.c": (
            "Du willst den letzten Schritt einer Anleitung ausdrücklich ankündigen. Welcher englische Anfang passt?",
            "Finally, I add a nose.",
            "«Finally» bedeutet hier zum Schluss. Damit kündigst du an, dass die Nase als Letztes dazukommt."),
        "FS2E.3.D.1.a": (
            "Auf einem Aushang steht, dass das Rennen am Dienstag um neun Uhr morgens startet. Wie sagst du auf Englisch, wann das Rennen startet?",
            "Tuesday at nine in the morning.",
            "«Tuesday» heisst Dienstag. «at nine in the morning» bedeutet um neun Uhr morgens."),
        "FS2E.4.A.1.a": (
            "Welches englische Schild beschriftet einen Hügel?",
            "a hill",
            "«A hill» bedeutet ein Hügel. Daran erkennst du, welcher Ort gemeint ist."),
        "FS2E.4.B.1.b": (
            "Ein Aushang braucht Ort und Tag. Welche englische Liste enthält beides?",
            "in the hall, on Tuesday",
            "«in the hall» nennt den Ort, die Halle. «on Tuesday» nennt den Tag, den Dienstag."),
        "FS2E.5.C.2.b": (
            "Ein Kind ruft am Ziel «Stop!» mit kräftig sinkender Stimme und hält die Hand hoch. Was will es erreichen?",
            "Die Gruppe soll anhalten.",
            "Mit «Stop!» und der erhobenen Hand zeigt das Kind der Gruppe, dass sie stehen bleiben soll."),
        "FS2E.5.F.1.b": (
            "Ein Kind kennt das Wort für Brot und vergisst bei jeder Bestellung das Wort für bitte. Welches englische Übungsziel trifft diese Lücke?",
            "I want to say please when I order.",
            "«please» heisst bitte. Das Kind nimmt sich vor, dieses Wort beim Bestellen zu sagen."),
        "FS2F.1.A.2.a": (
            "Welches Bild passt zu «Il neige dans ma cuisine»? Das letzte Wort bedeutet Küche.",
            "Schneeflocken in der Küche.",
            "An «Il neige» erkennst du, dass es schneit. «dans ma cuisine» bedeutet in meiner Küche."),
        "FS2F.2.A.2.b": (
            "Ein Bild zeigt eine gezeichnete Tür. Dazu steht «La porte s’ouvre. Un lapin sort.» Wer kommt aus der Tür? «Un lapin» heisst ein Kaninchen.",
            "Ein Kaninchen.",
            "«Un lapin» heisst ein Kaninchen. «sort» sagt, dass es herauskommt."),
        "FS2F.3.A.1.c": (
            "Du möchtest auf Französisch fragen, ob noch zwei Plätze frei sind. Was sagst du?",
            "Il reste deux places ?",
            "«deux places» bedeutet zwei Plätze. Mit «Il reste deux places ?» fragst du, ob noch zwei Plätze übrig sind."),
        "FS2F.3.D.1.a": (
            "Wie gibst du auf Französisch weiter, dass die Bälle in der roten Kiste sind? «Les ballons» bedeutet die Bälle.",
            "Les ballons sont dans la boîte rouge.",
            "«dans la boîte» heisst in der Kiste. «rouge» sagt, dass die Kiste rot ist."),
        "FS2F.4.A.1.b": (
            "Welche Nachricht lädt zum Kino am Samstag um fünf Uhr ein? «Cinq» bedeutet fünf.",
            "Cinéma samedi à cinq heures. Tu viens ?",
            "«samedi» bedeutet Samstag und «à cinq heures» um fünf Uhr. Mit «Tu viens ?» fragt dich jemand, ob du mitkommst."),
        "FS2F.4.A.2.a": (
            "Welche französische Zeile lässt drei kurze Schläge hören?",
            "Tac, tac, tac !",
            "Jedes «tac» klingt wie ein kurzer Schlag. Du hörst es dreimal."),
        "FS2F.5.B.2.a": (
            "Wo ist der Ball im Satz «La balle est derrière la chaise.»?",
            "Der Ball ist hinter dem Stuhl.",
            "«derrière» bedeutet hinter. «derrière la chaise» heisst also hinter dem Stuhl."),
        "FS2F.5.E.1.b": (
            "Wie schreibst du die französische Frage nach der versteckten Person in einem Ratespiel?",
            "Qui est caché ?",
            "Mit «Qui» fragst du nach der Person. Das Fragezeichen steht am Ende der ganzen Frage."),
        "FS2F.6.A.1.b": (
            "«Pour son anniversaire, on chante.» Die andere Gruppe liest zum Geburtstag ein Gedicht vor. Was ist hier verschieden?",
            "Die Art des Beitrags",
            "«on chante» bedeutet, dass eine Gruppe singt. Die andere liest ein Gedicht vor."),
        "FS2F.6.A.1.c": (
            "In einem Dorf heisst es «Je joue du piano. Ma sœur, elle, ne joue pas du piano.» Was erfährst du über die Geschwister?",
            "Die Geschwister spielen nicht beide Klavier.",
            "«Je joue du piano» heisst ich spiele Klavier. Mit «ne joue pas» erfährst du, dass die Schwester kein Klavier spielt."),
        "MA.1.A.1.b": (
            "Drei Fische schwimmen unter einem Steg. Zwei schwimmen weg. Welche Rechnung zeigt das?",
            "3 − 2 = 1",
            "Zwei der drei Fische schwimmen weg. Du rechnest deshalb drei minus zwei. Ein Fisch bleibt unter dem Steg."),
        "MA.1.B.2.d": (
            "Du willst prüfen, ob 56 geteilt durch 7 genau 8 ergibt. Welche Malaufgabe prüft das direkt?",
            "7 · 8 = 56",
            "Mit der Malrechnung prüfst du das Teilen. Sieben Gruppen mit je acht ergeben zusammen wieder 56."),
        "MA.1.C.1.a": (
            "Du hast schon fünf Muscheln gezählt. Zwei sind noch nicht gezählt. Welche Zahlen sagst du beim Weiterzählen?",
            "Sechs und sieben",
            "Fünf Muscheln hast du schon gezählt. Bei der nächsten sagst du «sechs» und bei der letzten «sieben»."),
        "MA.2.C.3.b": (
            "Erst steht ein Stern links neben einem Herz. Dann steht das Herz links neben dem Stern. Was ist jetzt rechts?",
            "Der Stern",
            "Zuerst stand der Stern links. Jetzt steht dort das Herz und rechts daneben der Stern."),
        "MA.3.A.1.b": (
            "Ein Ball kostet 6 Franken, ein Seil 9 Franken und ein Ring 7 Franken. Was ist am teuersten?",
            "Das Seil",
            "Für das Seil zahlst du 9 Franken, für den Ring 7 und für den Ball 6. Der höchste Preis ist 9 Franken."),
        "MA.3.C.1.e": (
            "Morgens werden 6 Bilderbücher und 2 Comics ausgeliehen, abends 1 Bilderbuch und 5 Comics. Wie viele Comics werden insgesamt ausgeliehen?",
            "7",
            "Am Morgen werden zwei Comics ausgeliehen, am Abend fünf. Zusammen sind das sieben Comics."),
        "MI.1.1.b": (
            "Du möchtest einen schnellen Flügelschlag mehrmals langsam sehen. Welche Möglichkeit passt besser?",
            "Ein Film mit Zeitlupe.",
            "In Zeitlupe siehst du den schnellen Flügelschlag langsamer. Du kannst dieselbe Stelle im Film mehrmals abspielen."),
        "MI.1.2.d": (
            "Im Hörspiel «Zahlensuppe» fängt ein Drache Knödel mit dem Hut. Die Köchin jongliert und ruft «Viermal zwei! Zählt mit!» Welche beiden Zwecke passen dazu?",
            "Unterhalten und Rechnen üben.",
            "Die Köchin jongliert, der Drache fängt Knödel mit dem Hut. Das soll lustig sein. Bei «Viermal zwei!» kannst du mitrechnen."),
        "MI.1.3.c": (
            "In einer reinen Hörsendung soll der Start im roten Turm klar werden. Welcher Satz nennt ihn ausdrücklich?",
            "Die Murmel startet im roten Turm.",
            "In einer Hörsendung siehst du den Turm nicht. Mit «im roten Turm» hörst du genau, wo die Murmel startet."),
        "MI.1.3.e": (
            "Die Zahl stammt aus «Spuren im Tal» der Gruppe Otter, Seite 6. Welcher Hinweis führt genau zu dieser Stelle?",
            "Gruppe Otter, «Spuren im Tal», Seite 6.",
            "Gruppe und Titel helfen dir, den richtigen Text zu finden. Die Seitenzahl 6 führt dich zur gesuchten Stelle."),
        "MI.1.3.f": (
            "Die Kinder fragen nach Tätigkeit und Ort. Welcher Satz beantwortet beide Fragen?",
            "Im Innenhof löst ihr Rätsel zu Geschichten.",
            "«Im Innenhof» nennt den Ort. Dort lösen die Kinder Rätsel zu Geschichten."),
        "MI.2.2.f": (
            "Start bei 0. Ab Runde 1 addiert A immer 2. B addiert in ungeraden Runden 2 und in geraden 1. Wann unterscheiden sich die Werte zum ersten Mal?",
            "Nach Runde zwei.",
            "Beide starten bei 0 und erreichen in der ersten Runde 2. In der zweiten Runde kommt A auf 4 und B auf 3."),
        "MI.2.3.d": (
            "Nur das Fenster mit dickem Rand reagiert. Der Rand liegt jetzt um das Bildfenster. Was vergrössert «Grösser»?",
            "Das Bild.",
            "Der dicke Rand zeigt, welches Fenster reagiert. Er liegt um das Bildfenster, also wird das Bild grösser."),
        "MI.2.3.e": (
            "Welche Software verwaltet den Arbeitsspeicher für die verschiedenen laufenden Anwendungen?",
            "Das Betriebssystem.",
            "Das Betriebssystem teilt den laufenden Programmen Platz im Arbeitsspeicher zu."),
        "MI.2.3.g": (
            "In einem Zeichenprogramm steht in der Hilfe «Das Lineal erscheint nur im Modus Zeichnen.» Im Modell ist der Modus Lesen an. Welche Änderung prüft den Hinweis?",
            "Im Modell zu Zeichnen wechseln.",
            "Die Hilfe nennt den Modus als Bedingung. Wechsle von Lesen zu Zeichnen und schau nach, ob das Lineal erscheint."),
        "MI.2.3.h": (
            "Ein Gerät ist verloren. Nur die getrennte, lesbare Sicherung vom Montag bleibt. Welche Änderungen fehlen darin sicher?",
            "Änderungen vom Dienstag danach.",
            "Die Sicherung enthält den Stand vom Montag. Die Änderungen vom Dienstag kamen erst danach hinzu."),
        "MU.1.A.1.c": (
            "Mia denkt vor dem Singen an einen sanften Ton. Dann hört sie einen kräftigen Ton. Was hat sie sich vorgestellt?",
            "Sie hat sich einen sanften Ton vorgestellt.",
            "Mia stellt sich zuerst einen sanften Ton vor. Den kräftigen Ton hört sie erst danach."),
        "MU.1.A.1.e": (
            "Gruppe Rot beginnt auf Schlag eins. Blau wartet zwei ganze Schläge. Wann beginnt Blau?",
            "Blau setzt auf Schlag drei ein.",
            "Blau wartet auf Schlag eins und zwei. Auf Schlag drei beginnt die Gruppe zu singen."),
        "MU.2.A.1.a": (
            "Hebe die Hand nur, wenn du eine Uhr ticken hörst. Jetzt knarrt nur eine Tür. Was machst du?",
            "Ich lasse die Hand unten.",
            "Du hörst nur die Tür knarren. Erst beim Ticken der Uhr hebst du die Hand."),
        "MU.2.A.1.d": (
            "Von tief nach hoch gilt C, D, E, F, G. Welcher Ruf steigt zuerst und kehrt zum Ausgangston zurück?",
            "D, G, D.",
            "Von D geht es hinauf zu G. Danach geht es zurück zum ersten Ton D."),
        "MU.2.C.1.1b": (
            "Ela runzelt die Stirn. Ben tippt nur mit dem Fuss. Wer zeigt etwas mit der Mimik?",
            "Ela zeigt es.",
            "Mimik zeigt sich im Gesicht. Ela runzelt die Stirn, Ben bewegt nur seinen Fuss."),
        "MU.3.A.1.c": (
            "Ein Boot steht direkt vor dir. Rechts ist der Weg frei. Wohin kannst du ausweichen?",
            "Ich gehe nach rechts.",
            "Geradeaus steht dir das Boot im Weg. Rechts kannst du daran vorbeigehen."),
        "MU.3.B.1.c": (
            "Eine Tänzerin soll das Ende mit einer stillen Haltung zeigen. Was tut sie beim Schlusston?",
            "Sie hält ihre Geste fest.",
            "Die Tänzerin bewegt sich beim letzten Ton nicht mehr. So sieht das Publikum, dass der Tanz zu Ende ist."),
        "MU.4.A.1.c": (
            "Eine Flöte schweigt auf zwei und fünf. Wann spielst du, wenn du genau diese Lücken füllen sollst?",
            "Ich spiele auf zwei und fünf.",
            "Auf den Schlägen zwei und fünf hörst du die Flöte nicht. Genau dort füllst du die Lücken."),
        "MU.4.B.1.1e": (
            "In einem Plan hat die Flöte Zeichen auf eins, drei und fünf. Die Trommel spielt auf zwei, drei und vier. Wo spielen beide?",
            "Beide spielen auf drei.",
            "Nur Schlag drei kommt sowohl bei der Flöte als auch bei der Trommel vor."),
        "MU.5.B.1.c": (
            "In vier Feldern steht «Ton, Pause, Ton, Ton». Deine Begleitung darf nur in der Pause einsetzen. Welcher Platz passt?",
            "Der zweite Platz.",
            "Im zweiten Feld steht «Pause». Nur dort bleibt die Vorlage still."),
        "MU.5.C.1.a": (
            "Der letzte Ton klingt tief. Du möchtest, dass er hoch klingt. Was änderst du?",
            "Ich ersetze den letzten Ton durch einen hohen Ton.",
            "Der letzte Ton bestimmt, ob das Stück hoch oder tief endet."),
        "MU.6.A.1.1f": (
            "Die Regel lautet «ti-ti» bei zwei Tönen, «ta» bei Ton und Pause. Was sprichst du für die Paare «Ton, Pause» und «Ton, Ton»?",
            "Ta, ti-ti.",
            "Beim ersten Paar folgt auf den Ton eine Pause. Dafür sagst du «ta». Die zwei Töne im zweiten Paar sprichst du als «ti-ti»."),
        "NMG.1.5.d": (
            "Die Box erlaubt nur Fragen ohne Namen. Welche erfüllt die Regel?",
            "Was bedeutet Verliebtsein?",
            "Die Frage nach der Bedeutung von Verliebtsein nennt keinen Namen. Damit hält sie die Regel ein."),
        "NMG.1.6.c": (
            "Im Protokoll steht nur, dass Ben sauber genäht hat. Was beschreibt ausschliesslich diese Beobachtung?",
            "Ben hat sauber genäht.",
            "Im Protokoll steht nur, wie Ben genäht hat. Über andere Kinder steht dort nichts."),
        "NMG.10.4.b": (
            "Alle sollen einmal würfeln. Welcher Auftrag passt für zwei Figuren?",
            "Jede Figur würfelt einmal.",
            "Zuerst würfelt eine Figur, dann die andere. So kommt jede genau einmal dran."),
        "NMG.10.5.a": (
            "Der Rat fragt nach einem Wunsch. Welcher Satz nennt einen Wunsch?",
            "«Ich möchte gern tanzen.»",
            "An den Worten «Ich möchte gern» erkennst du, dass jemand einen Wunsch äussert."),
        "NMG.10.5.d": (
            "In Talau ist die neue Bank schon einen Monat da. Die Gemeinde prüft, wie gut sie genutzt wird. In welcher Phase ist sie?",
            "Sie bewertet das Ergebnis.",
            "Die Bank steht schon da. Jetzt prüft die Gemeinde, wie gut die Menschen sie nutzen. So beurteilt sie das Ergebnis."),
        "NMG.11.2.a": (
            "Im Märchen singt ein Stein. Welcher Satz fragt nach diesem Wunder?",
            "Wie kann der Stein singen?",
            "Ein Stein kann normalerweise nicht singen. Mit «Wie kann der Stein singen?» fragst du genau nach diesem Wunder."),
        "NMG.11.2.b": (
            "In einer Schachtel liegen drei Murmeln. Welche Frage kannst du durch Nachzählen beantworten?",
            "Wie viele Murmeln sind darin?",
            "Wenn du die Murmeln zählst, erfährst du, wie viele es sind. In der Schachtel sind es drei."),
        "NMG.11.2.c": (
            "Nia meint, jede Freundschaft brauche tägliche Treffen. Was widerspricht dem direkt?",
            "Freundschaft ist auch ohne tägliche Treffen möglich.",
            "Nia meint, Freunde müssten sich jeden Tag treffen. Wenn zwei Kinder auch ohne tägliche Treffen befreundet sind, widerspricht das ihrer Meinung."),
        "NMG.11.3.f": (
            "Ari möchte unbedingt gewinnen und nennt den Sieg als wichtigstes Ziel. Was setzt Ari an die erste Stelle?",
            "Ari gibt dem Erfolg Vorrang.",
            "Ari möchte vor allem gewinnen. Deshalb ist der Erfolg für Ari am wichtigsten."),
        "NMG.12.1.b": (
            "Das Bild zur Arche zeigt Noah und Tiere an Bord. Welches Motiv passt dazu?",
            "Tiere auf einem Schiff passen dazu.",
            "Die Arche ist ein Schiff. Auf dem Bild sind Noah und die Tiere an Bord."),
        "NMG.12.4.d": (
            "Ein Ort erinnert mit einer Ausstellung an die Eröffnung seiner Bahnlinie. Was ist der Anlass des Gedenkens?",
            "Es ist die frühere Eröffnung der Bahnlinie.",
            "Mit der Ausstellung erinnert der Ort an den Tag, an dem die Bahnlinie eröffnet wurde."),
        "NMG.12.5.c": (
            "Ira betet am Morgen. Sol hält morgens ohne religiösen Bezug still inne. Was teilen beide laut Geschichte?",
            "Die Zeit am Morgen.",
            "Ira betet am Morgen und Sol hält am Morgen inne. Beide tun das zur gleichen Tageszeit."),
        "NMG.2.2.b": (
            "Eine Maus versteckt sich in einem Loch unter einer Wurzel. Was dient als Versteck?",
            "Das Loch dient als Versteck.",
            "Die Maus versteckt sich im Loch. Die Wurzel liegt über diesem Versteck."),
        "NMG.2.2.e": (
            "Ein Protokoll zeigt im März 12 und im Mai 2 offene Blüten am selben Ort. Was ist durch die beiden Zählungen belegt?",
            "Im Mai wurden weniger Blüten gezählt.",
            "Im März waren zwölf Blüten offen, im Mai nur zwei. Warum es weniger waren, zeigen die Zählungen nicht."),
        "NMG.3.1.h": (
            "Zwei gleich grosse Kräfte wirken am selben Punkt in genau entgegengesetzte Richtungen. Wie wirken sie zusammen?",
            "Die beiden Kräfte gleichen sich aus.",
            "Stell dir zwei gleich lange Pfeile vor, die in entgegengesetzte Richtungen zeigen. Legst du sie hintereinander, kommst du zum Ausgangspunkt zurück. Die Gesamtkraft ist null."),
        "NMG.4.4.2d": (
            "Zuerst steigt der Wasserstand im Fluss. Dann tritt Wasser über das Ufer und bedeckt die Wiese. Wann ist die Wiese überschwemmt?",
            "Sie ist überschwemmt, sobald das Wasser die Wiese bedeckt.",
            "Der Fluss kann steigen, ohne die Wiese zu überschwemmen. Erst wenn das Wasser über das Ufer fliesst und die Wiese bedeckt, ist sie überschwemmt."),
        "NMG.5.1.b": (
            "Ein Brett ruht auf zwei Klötzen. Was trägt das Brett von unten?",
            "Die Klötze tragen es.",
            "Das Brett liegt auf beiden Klötzen. Sie stützen es von unten."),
        "NMG.5.2.1c": (
            "In einem Modell stehen Kugeln für elektrische Ladungsträger. Sie rollen alle in dieselbe Richtung. Was stellt den elektrischen Strom dar?",
            "Die gerichtete Bewegung der Kugeln stellt ihn dar.",
            "Die Kugeln stehen für Ladungsträger. Wenn sich Ladungsträger gemeinsam in eine Richtung bewegen, fliesst elektrischer Strom."),
        "NMG.6.3.e": (
            "Im Modell werden Äpfel zuerst sortiert, dann zu Saft gepresst und zuletzt in Flaschen abgefüllt. Bei welcher Arbeit entsteht der Saft?",
            "Beim Pressen.",
            "Beim Pressen fliesst der Saft aus den Äpfeln. Danach wird er in Flaschen gefüllt."),
        "NMG.6.4.g": (
            "Eine Fabrik näht Mützen. Ein Geschäft kauft sie ein und verkauft sie weiter. Wer übernimmt den Handel zwischen der Fabrik und der Kundschaft?",
            "Das Geschäft verkauft die Mützen an die Kundschaft.",
            "Die Fabrik stellt die Mützen her. Das Geschäft kauft die Mützen und verkauft sie weiter."),
        "NMG.7.1.c": (
            "Nuri fühlt sich im Sportverein und in der Theatergruppe zu Hause. Was trifft zu?",
            "Nuri fühlt sich mit beiden Gruppen verbunden.",
            "Nuri fühlt sich im Sportverein und in der Theatergruppe zu Hause. Man kann zu mehreren Gruppen gehören."),
        "NMG.8.2.d": (
            "Am Bahnhofplatz wartet man unter einem Dach. Im Garten stehen Bänke unter freiem Himmel. Welcher Ort bietet der Gruppe einen überdachten Platz?",
            "Der Bahnhofplatz.",
            "Am Bahnhofplatz können die Menschen unter einem Dach warten. Die Bänke im Garten stehen unter freiem Himmel."),
        "NMG.8.2.e": (
            "Am Stadtrand wachsen auf Äckern Kartoffeln. Im Bergdorf weiden Kühe. Was verbindet die Beispiele?",
            "Beide zeigen Landwirtschaft.",
            "Wer Kartoffeln anbaut oder Kühe auf der Weide hält, betreibt Landwirtschaft."),
        "NMG.8.4.c": (
            "Das Museum liegt genau südlich des Turms. In welcher Richtung liegt der Turm vom Museum aus?",
            "Im Norden.",
            "Norden und Süden sind entgegengesetzte Richtungen. Vom Turm zum Museum gehst du nach Süden, vom Museum zum Turm nach Norden."),
        "NMG.8.5.c": (
            "Im Plan steht ein Apfel für den Garten. Der Apfel ist über dem Haus. Wo ist der Garten?",
            "Er ist oberhalb des Hauses.",
            "Der Apfel steht für den Garten. Im Plan liegt er über dem Haus."),
        "NMG.9.2.d": (
            "Das alte Bild zeigt nur eine Linde und einen Zaun. Das neue Bild zeigt nur dieselbe Linde und eine Mauer. Was sieht man auf beiden Bildern?",
            "Die Linde ist zu sehen.",
            "Auf beiden Bildern siehst du dieselbe Linde. Auf dem alten Bild steht ein Zaun, auf dem neuen eine Mauer."),
        "NMG.9.3.c": (
            "In einer alten Tasche liegen Nähnadeln und Garn. Welche Tätigkeit passt zu diesen Spuren?",
            "Nähen passt dazu.",
            "Mit Nadel und Garn kannst du Stoffstücke zusammennähen. Deshalb passt Nähen zu diesem Fund."),
        "TTG.1.B.2.a": (
            "Noa hat ein Haus aus Papier gefaltet. Welcher Satz erklärt einen Schritt?",
            "Ich habe das Dach nach unten gefaltet.",
            "«Nach unten gefaltet» sagt, wie Noa das Dach geformt hat."),
        "TTG.2.A.2.b": (
            "Du willst nur den Einfluss des Abstands der Dachkanten prüfen. Welche Reihe passt?",
            "Gleiche Blätter, gleiche Karte, drei Abstände.",
            "Wenn die Blätter und die Karte gleich bleiben, kannst du sehen, was der Abstand der Dachkanten verändert."),
        "TTG.2.B.1.1b": (
            "Ein Wolkengärtner will Regen sammeln. Welcher Gegenstand hilft ihm dabei?",
            "Eine Schale mit dichtem Boden.",
            "Durch den dichten Boden fliesst kein Wasser ab. So sammelt sich der Regen in der Schale."),
        "TTG.2.B.1.4c": (
            "Zwei Zahnräder greifen mit den Zähnen am Aussenrand direkt ineinander. Von vorn gesehen dreht das erste im Uhrzeigersinn. Wie dreht das zweite von vorn gesehen?",
            "Gegen den Uhrzeigersinn.",
            "Die Zähne des ersten Rads schieben die Zähne des zweiten weiter. So drehen sich die beiden Räder in entgegengesetzte Richtungen."),
        "TTG.2.C.1.2a": (
            "Ein anderes Band wiederholt «kleiner Stern, grosses Herz». Der erste kleine Stern ist da. Was folgt direkt?",
            "Ein grosses Herz folgt.",
            "Ein kleiner Stern und ein grosses Herz bilden ein Paar. Nach dem Stern kommt also das Herz."),
        "TTG.2.D.1.3a": (
            "Zwei Streifen sollen an den Enden flach aufeinandergeklebt werden. Wo ist dafür Platz?",
            "Dort, wo sich die Enden überdecken.",
            "Dort, wo ein Streifen auf dem anderen liegt, berühren sich beide Flächen. Hier kannst du sie zusammenkleben."),
        "TTG.3.B.2.b": (
            "Wohin gehört eine leere grüne Saftflasche aus Glas ohne Deckel bei getrennter Farbsammlung?",
            "Zum grünen Altglas.",
            "Beim Sortieren zählt die Farbe des Glases. Das Glas dieser Flasche ist grün.")
    ]
}
