"""Swift-Tipphelfer aus dem Produkt mit kontrollierten Elementzuständen ausführen.

Die Probe verwendet keine Apple-Dienste. Das Ziel ist eine Kontrolle der
Entscheidung vor dem Tippen, keine Aussage zur Sichtbarkeit auf einem iPad.
"""

from pathlib import Path
import sys


def abschnitt(text, anfang, ende):
    assert text.count(anfang) == 1 and text.count(ende) == 1
    return text[text.index(anfang):text.index(ende, text.index(anfang))]



def einstiege(s):
    """Geprüfte Kaltstarts, getrennt von Rückwegen aus bereits offenen Ansichten."""
    frisch = abschnitt(s, "@MainActor private func start() -> XCUIApplication {",
                       "@MainActor private func öffneLernreiseBeimStart(")
    start = abschnitt(s, "@MainActor private func öffneLernreiseBeimStart(",
                      "@MainActor private func prüfeKlassenauswahl(")
    if not (frisch.index("öffneLernreiseBeimStart(app)") < frisch.index("prüfeKlassenauswahl(app)")
            < frisch.index("return app")):
        raise ValueError("Klassenauswahl vor dem Start")
    schritte = ('print("ChnobelEinstieg1|start")', "app.launch()", "app.prüfeReiseheftStart()",
                'print("ChnobelEinstieg1|tap")', 'app.buttons["station-lernreise"].tap()')
    if (any(start.count(z) != 1 for z in schritte)
            or any(x in start for x in ("launchArguments", "UUID(", "XCUIApplication()", "swipe", "tippe("))
            or [start.index(z) for z in schritte] != sorted(start.index(z) for z in schritte)):
        raise ValueError("Startfolge, unverändertes Profil oder direkte Bedienung fehlt")
    zeilen = [t.strip() for t in s.splitlines() if t.strip() and not t.strip().startswith("//")]
    anzahl = zeilen.count("öffneLernreiseBeimStart(app)")
    if anzahl < 54:
        raise ValueError("Ein geprüfter Erst- oder Wiederaufruf fehlt")
    # Die beiden Rückwege nach Profilwahl und Schreibblatt starten keine App.
    tipps = [zeilen[i - 1] for i, t in enumerate(zeilen) if t == 'tippe("station-lernreise", app)']
    if tipps != ['tippe("profil-original", app)',
                 'XCTAssertTrue(element("blatt-bestaetigt", app).waitForNonExistence(timeout: 8))']:
        raise ValueError("Ungeprüfte Suche nach der Starttaste")
    return anzahl


def gegenproben(s):
    anzahl = einstiege(s)
    aufruf = "öffneLernreiseBeimStart(app)"
    fehler = 0
    pos = -len(aufruf)
    for _ in range(anzahl):
        # Jeweils nur eine Stelle ändern, auch beim Erststart.
        pos = s.index(aufruf, pos + len(aufruf))
        probe = s[:pos] + 'app.launch()\n        tippe("station-lernreise", app)' + s[pos + len(aufruf):]
        try:
            einstiege(probe)
        except ValueError:
            fehler += 1
        else:
            raise ValueError("Fehlender Startruf übersehen")
    start = s.index("@MainActor private func öffneLernreiseBeimStart(")
    vorher, ab = s[:start], s[start:]
    for ersatz in ("", "app.launchArguments = []\n        app.prüfeReiseheftStart()",
                   "app.prüfeReiseheftStart()\n        app.launch()",
                   'tippe("station-lernreise", app)'):
        try:
            einstiege(vorher + ab.replace("app.prüfeReiseheftStart()", ersatz, 1))
        except ValueError:
            fehler += 1
        else:
            raise ValueError("Fehlerhafter gemeinsamer Start wurde akzeptiert")
    return anzahl, fehler


def erzeugen(quelle):
    s = quelle("LernmaterialUITests")
    for tests in [s, quelle("LernreiseUITests")]:
        start = abschnitt(tests, "@MainActor private func start() -> XCUIApplication {",
                            '        print("ChnobelEinstieg1|offen")')
        assert start.index("app.prüfeReiseheftStart()") < start.index('app.buttons["station-lernreise"].tap()')
    anfang = quelle("ReiseheftView")
    assert "ForEach(Station.allCases.filter" in anfang and "Reiseraster(gross: untereinander, heft: true)" in anfang
    assert "onGeometryChange(for: Hefttafel" not in anfang
    methoden = abschnitt(s, "    @MainActor private func finde(_ id: String,",
                            "    @MainActor private func praxis(_ fach: String,")
    assert methoden.count("private func tippe(") == 2
    return VORHER + methoden + NACHHER


VORHER = r'''
import Foundation

final class XCUIElement {
    var vorhanden = true
    var aktiv = true
    var sichtbar = true
    var verzögert = false
    var getippt = 0
    var anfragen = 0
    var wischen = 0
    var gefundenAb = 0
    var existiertAb = 0
    var exists: Bool { anfragen += 1; return vorhanden }
    var isEnabled: Bool { anfragen += 1; return aktiv }
    var isHittable: Bool { anfragen += 1; return sichtbar }
    func waitForExistence(timeout: Double) -> Bool {
        if verzögert { vorhanden = true }
        return exists
    }
    func wait(for key: KeyPath<XCUIElement, Bool>, toEqual wert: Bool, timeout: Double) -> Bool {
        self[keyPath: key] == wert
    }
    func tap() {
        precondition(vorhanden && aktiv && sichtbar)
        getippt += 1
    }
}

typealias XCUIApplication = XCUIElement

struct Listensuche {
    private var schritte = 0
    mutating func weiter(_ app: XCUIApplication, _ id: String, nachLabel: Bool = false,
                bisVorhanden: XCUIElement? = nil) -> Bool {
        schritte += 1
        app.wischen += 1
        if schritte == app.existiertAb { app.vorhanden = true }
        if schritte == app.gefundenAb { app.sichtbar = true }
        return true
    }
}

@main @MainActor
struct Messung {
    private static var fehler = 0
    private func XCTFail(_ meldung: String, file: StaticString, line: UInt) {
        Self.fehler += 1
    }
    private func XCTAssertTrue(_ ok: Bool, _ id: String, file: StaticString, line: UInt) {
        if !ok { Self.fehler += 1 }
    }
    private func element(_ id: String, _ app: XCUIApplication) -> XCUIElement { app }

'''

NACHHER = r'''
    static func main() {
        var offen = 0
        var zu = 0
        for bits in 0..<8 {
            let t = XCUIElement()
            t.vorhanden = bits & 1 != 0
            t.aktiv = bits & 2 != 0
            t.sichtbar = bits & 4 != 0
            let davor = fehler
            Messung().tippe("station-schreiben", t)
            if bits == 7 {
                precondition(t.getippt == 1 && fehler == davor && t.wischen == 0 && t.anfragen == 3)
                offen += 1
            } else {
                precondition(t.getippt == 0 && fehler > davor)
                zu += 1
            }
        }
        let vorher = fehler
        for n in 1...8 {
            let t = XCUIElement()
            t.sichtbar = false
            t.gefundenAb = n
            Messung().tippe("haus-skizze", t)
            precondition(t.getippt == 1 && t.wischen == n)
            offen += 1
        }
        for n in 1...12 {
            let t = XCUIElement()
            t.vorhanden = false
            t.existiertAb = n
            Messung().tippe("frei-start", t)
            precondition(t.getippt == 1 && t.wischen == n)
            offen += 1
        }
        let spät = XCUIElement()
        spät.vorhanden = false
        spät.verzögert = true
        Messung().tippe("schreib-frage", spät)
        precondition(spät.getippt == 1 && spät.wischen == 0 && fehler == vorher)
        offen += 1
        let zuTief = XCUIElement()
        zuTief.sichtbar = false
        zuTief.gefundenAb = 9
        Messung().tippe("haus-skizze", zuTief)
        precondition(zuTief.getippt == 0 && zuTief.wischen == 8 && fehler > vorher)
        zu += 1
        print("TIPPWEG-V1", offen, zu, 3)
    }
}
'''


if __name__ == "__main__":
    app = Path(sys.argv[1]) / "produkt/App"

    def quelle(name):
        ordner = "ChnobelUITests" if name.endswith("Tests") else "Chnobel/Views"
        return (app / ordner / (name + ".swift")).read_text(encoding="utf-8")

    print("HEFTAUFRUFE-V1", *gegenproben(quelle("LernmaterialUITests")), file=sys.stderr)
    print(erzeugen(quelle))
