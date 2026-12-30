"""Entwicklungsprobe am Quelltext. Xcode, Gerät und unabhängiger Sichtvergleich bleiben nötig."""
import json
from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[3] / "produkt"
VIEW = ROOT / "App/Chnobel/Views"
KERN = ROOT / "Packages/Sources/TaskEngine"


def zwischen(text, start, ende):
    if text.count(start) != 1:
        raise ValueError(start)
    return text.split(start, 1)[1].split(ende, 1)[0]


def reihe(text, *stationen):
    pos = -1
    for wort in stationen:
        if text.count(wort) != 1 or text.index(wort) <= pos:
            raise ValueError(wort)
        pos = text.index(wort)


def bindungen(seiten):
    ziel, post, heft, reise = seiten
    reihe(reise, "@State private var vorlesegruppe = Vorlesegruppe()",
          r".environment(\.vorlesegruppe, vorlesegruppe)", ".onDisappear { vorlesegruppe.stoppen() }")
    gruppe = zwischen(ziel, "final class Vorlesegruppe {", "extension EnvironmentValues")
    reihe(gruppe, "guard zuständig != taste", "zuständig = taste", "guard zuständig == taste",
          "guard zuständig != nil", "zuständig = nil", "ton.stoppe()")
    taste = zwischen(ziel, "struct Zielton: View", "struct ZielberichtView")
    reihe(taste, r"@Environment(\.vorlesegruppe)", "gruppe.wählen(taste)",
          "if freigegeben { hören() }", ".beiTonunterbruch { stoppen() }",
          "guard phase == .active, gruppe.zuständig == taste", "gruppe.ton.sprich(",
          "gruppe.stoppen(von: taste)")
    # Eine doppelte Bindung in einer Ansicht darf eine fehlende in einer
    # anderen nicht ausgleichen. Auch die eigene Antwort hat einen Player.
    ansichten = ("HörspurView", "PostwechselView", "PostantwortView")
    bindung = r".environment(\.vorlesegruppe, gruppe)"
    if post.count(bindung) != len(ansichten):
        raise ValueError("Jede Hörübung braucht ihre eigene Vorlesegruppe")
    for name in ansichten:
        marke = "private struct " + name + ": View {"
        reihe(post, marke)
        teil = post.split(marke, 1)[1].split("\n}", 1)[0]
        reihe(teil, "@State private var gruppe = Vorlesegruppe()", bindung)
        if name == "PostantwortView":
            reihe(teil, ".onChange(of: phase) { if phase != .active { gruppe.stoppen(); schreibt = false } }",
                  '.onDisappear { gruppe.stoppen(); entwurf = "" }')
    reihe(post, ".beiTonunterbruch { stoppen() }", "runde.abbrechen()\n        ton.stoppe()",
          "gruppe.stoppen()\n                    spur.weiter(bei: nr)",
          "gruppe.stoppen()\n                spur.prüfen(bei: nr)",
          "gruppe.stoppen()\n                                runde.wechseln()",
          "gruppe.stoppen()\n                                runde.zeigen()")
    erst = zwischen(heft, "struct JahresblattView: View", "private func pause(")
    reihe(erst, ".onChange(of: blatt?.hilfe)", 'let ziel = "jahr-hilfe-" + String(neu)',
          ".beiTonunterbruch { anhalten() }", "private func kontrolle(",
          "private func vergleich(", 'Text(aufgabe.frage).font(.title3).accessibilityIdentifier("jahr-vergleich-frage")',
          "if let antwort = b.bestätigteAntwort", "antwort.sprache == .deutsch ? deutsch : sprache",
          "sprechtaste(antwort.text, stimme", "sprechtaste(antwort.urteil, deutsch")
    vergleich = zwischen(erst, "private func vergleich(", "einschätzung(b, zweite: false)")
    reihe(vergleich, 'rahmen(aufgabe.kontrollrahmen, "Prüffrage")', "Text(aufgabe.grund)",
          'hören(aufgabe.auftrag, "Erster Auftrag")', "jahresbilder(.arbeiten)",
          'hören(aufgabe.kriterium, "Prüfpunkt")', "Text(aufgabe.beispiel)")
    reihe(heft, "isExpanded: $rückblickTonOffen", ".onChange(of: rückblickTonOffen)",
          "if !offen { anhalten() }")
    ton = heft.split("private struct Formleser: View", 1)[1]
    reihe(ton, "ton.tippen(i)", "if ton.meldeteil == i", ".task(id: ton.anfrage)",
          "ton.anfrage == ziel", 'ton.abschliessen(ziel, fehler: "Für diesen Teil',
          "ton.gestartet(ziel)", 'ton.abschliessen(ziel, fehler: "Der Ton fehlt.',
          "await dienst.bisTonende()", "ton.abschliessen(ziel)", ".beiTonunterbruch { stoppen() }")


class Lernzugang(unittest.TestCase):
    def test_vorlesen_und_vergleichen(self):
        seiten = [(VIEW / (name + "View.swift")).read_text(encoding="utf-8")
                  for name in ["Zielwege", "Sprachmittlung", "Pruefheft", "Lernreise"]]
        bindungen(seiten)
        gruppe = r".environment(\.vorlesegruppe, gruppe)"
        for i in range(3):
            probe = seiten.copy()
            teile = probe[1].split(gruppe)
            # Anzahl bleibt drei, aber eine Ansicht hat keine Bindung.
            teile[i] += gruppe
            teile[(i+1) % 3] += gruppe * 2
            probe[1] = "".join(teile)
            with self.subTest(verschoben=i), self.assertRaises(ValueError):
                bindungen(probe)
        for i, änderungen in enumerate([
            ["guard zuständig == taste", "gruppe.wählen(taste)", "gruppe.zuständig == taste,",
             "gruppe.ton.sprich(", "gruppe.stoppen(von: taste)"],
            ["gruppe.stoppen()", "spur.weiter(bei: nr)", "spur.prüfen(bei: nr)", "runde.wechseln()",
             "runde.zeigen()", ".beiTonunterbruch { stoppen() }"],
            ["blatt?.hilfe)", "sprechtaste(antwort.urteil, deutsch", "jahresbilder(.arbeiten)",
             "isExpanded: $rückblickTonOffen", "ton.anfrage == ziel", "await dienst.bisTonende()",
             'hören(aufgabe.auftrag, "Erster Auftrag")'],
            [r".environment(\.vorlesegruppe, vorlesegruppe)", ".onDisappear { vorlesegruppe.stoppen() }"]
        ]):
            for wort in änderungen:
                probe = seiten.copy()
                probe[i] = probe[i].replace(wort, "ausgelassen")
                with self.subTest(stelle=wort), self.assertRaises(ValueError):
                    bindungen(probe)

    def test_ausgangsbilder(self):
        bilder = (KERN / "Jahresbild.swift").read_text()
        inhalt = json.loads((KERN / "Jahresinhalt.swift").read_text().split('"""')[1])
        for nummer, erwartet in [(1, ["falter", "schnecke", "amsel"]), (2, ["schnee", "beides"])]:
            key = f"nmg-{nummer}-praxis-v1"
            self.assertEqual(sum(a["bezug"] == key for a in inhalt), 1)
            zeilen = dict(re.findall(r'case \("' + key + r'", \.(\w+)\): \[([^]]+)\]', bilder))
            def folge(phase):
                return re.findall(r"\.(\w+)", zeilen[phase])
            self.assertEqual(folge("arbeiten"), erwartet)
            self.assertTrue(set(folge("wählen")).isdisjoint(erwartet))
            self.assertEqual(folge("übertragen"), erwartet + ["käfer" if nummer == 1 else "wasser"])

    def test_anzeige_der_wortfrage(self):
        quelle = (KERN / "Lernsuche.swift").read_text()
        block = zwischen(quelle, "public func nachschlagen(", "private func sprachkarten(")
        reihe(block, "let e = frage(roh)", "if let wort = Self.begriffsfrage(roh)",
              "if let schutz = Self.schreibschutz([roh])", "guard (1...6).contains(klasse)",
              "let sprache = sprachbelege(wort)", "sprache.antwort, sprache.karten",
              "s.kanton == ort, s.klasse <= klasse", "return passt(original)",
              "case .wort(let paar) = fund.art, passt(paar.original)")
        for sprache, wort, sinn in [("E", "touch", "berühren"), ("F", "un balai", "ein Besen")]:
            daten = json.loads((KERN / ("Sprachinhalt" + sprache + ".swift")).read_text().split('"""')[1])
            self.assertEqual([(z["code"], z["klasse"], z["sinn"]) for z in daten if z["wort"] == wort],
                             [("FS1" + sprache + ".1.A.1.a", 3, sinn)])

    def test_schutz_vor_suche(self):
        quelle = (KERN / "Lernsuche.swift").read_text()
        reihe(zwischen(quelle, "public func frage(_ roh:", "let ausdruckEnde"),
              "if Self.schutzsignal(", "return .hilfe", "if Self.enthältKontaktdaten(")
        reihe(zwischen(quelle, "static func schreibschutz(", "return privatGefunden"),
              "if schutzsignal(", "if enthältKontaktdaten(", "if feldgrenzen",
              "if notlage(", "|| übergriff(rand)")
        text = zwischen(quelle, "static let notlagen:", "private static func notlage(")
        felder = [re.findall(r'"([^"]*)"', x) for x in re.findall(r' in \[([^]]+)\]', text)]
        kombinationen = {a + b + " in " + c for a in felder[0] for b in felder[1] for c in felder[2]}
        self.assertEqual(kombinationen,
                         {p + z + " in " + l for p in ("ich bin", "wir sind")
                          for z in ("", " jetzt", " gerade")
                          for l in ("not", "lebensgefahr", "gefahr", "grosser gefahr")})


if __name__ == "__main__":
    unittest.main()
