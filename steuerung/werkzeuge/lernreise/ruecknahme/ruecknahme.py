"""Offener Entwicklungsprüfer für die Abhängigkeiten von Rücknahmen.

Die historische v1-Referenz bleibt separat aufrufbar. Dieser Einstieg gibt
deren Bericht nur aus, wenn auch sämtliche Rücknahmen zusammen möglich sind.
Die zusätzliche Prüfung untersucht die Reihenfolge, keine Ortsrekonstruktion.
"""
import argparse
import json
import sys

from produkt.werkzeuge.referenz import ContractError, evaluate_trace
from produkt.werkzeuge.referenz.contracts import load_json, require


def moegliche_folge(aktionen):
    """Überprüfe eine sortierte Folge (Zug-ID, Plättchen), (ID, ()) oder None.

    Jede später ausdrücklich zurückgenommene ID muss bis zu dieser Rücknahme
    aktiv sein. Bei einer Lücke dürfen wir in der Möglichkeitsprüfung alle
    anderen Züge entfernen, für die kein Nachfolger mehr besteht. Das erzeugt
    keine neuen Beobachtungen. Ein freiwillig beibehaltener Zug könnte eine
    weitere Rücknahme nur erschweren. Mehrere Plättchen eines Zugs bleiben
    untrennbar. Pro Kante wird genau einmal belegt und höchstens einmal gelöst.
    """
    gebunden = {a[0] for a in aktionen if a and not a[1]}
    oben = {}
    darunter = {}
    lasten = {}
    entfernbar = set()

    def entfernen(zug):
        if zug not in lasten or lasten[zug]:
            return False
        del lasten[zug]
        entfernbar.discard(zug)
        for stein, alt in darunter.pop(zug).items():
            if alt is None:
                del oben[stein]
                continue
            oben[stein] = alt
            lasten[alt] -= 1
            if not lasten[alt] and alt not in gebunden:
                entfernbar.add(alt)
        return True

    for a in aktionen:
        if a is None:
            while entfernbar:
                if not entfernen(entfernbar.pop()):
                    return False
            continue
        zug, steine = a
        if not steine:
            if not entfernen(zug):
                return False
            continue
        darunter[zug] = {s: oben.get(s) for s in steine}
        lasten[zug] = 0
        if zug not in gebunden:
            entfernbar.add(zug)
        for stein, alt in darunter[zug].items():
            if alt is not None:
                lasten[alt] += 1
                entfernbar.discard(alt)
            oben[stein] = zug
    return True


def material(ereignisse, luecken):
    # Die Referenz hat gleiche Zustellungen und eindeutige Sequenzen bereits
    # geprüft. Eine nachgemeldete Lücke beginnt beim dort ermittelten Index.
    nach_seq = {e["seq"]: e for e in ereignisse}
    marken = iter(luecken)
    ab = next(marken, None)
    for seq, e in sorted(nach_seq.items()):
        while ab is not None and ab <= seq:
            yield None
            ab = next(marken, None)
        p = e["payload"]
        if e["type"] == "material.moved":
            yield p["moveId"], tuple(p["items"])
        elif e["type"] == "action.undone":
            yield p["moveId"], ()


def auswerten(ereignisse, rules=None):
    # Fehler bei Eingaben, Referenzen, Akteuren und bereits bekannten
    # Widersprüchen behalten auch für eine lückenhafte Folge Vorrang.
    bericht = evaluate_trace(ereignisse, rules)
    aktionen = list(material(ereignisse, bericht["integrity"]["gapStarts"]))
    require(moegliche_folge(aktionen), "undo_dependency",
            "Diese Rücknahmen sind für die beteiligten Plättchen unvereinbar.")
    return bericht


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--trace", required=True, help="Offene synthetische v1-Spur")
    args = parser.parse_args(argv)
    try:
        daten = load_json(args.trace)
        bericht = auswerten(daten["events"] if isinstance(daten, dict) else daten)
    except (ContractError, KeyError, OSError) as e:
        code = e.code if isinstance(e, ContractError) else "input_error"
        print(json.dumps({"error": code}), file=sys.stderr)
        return 2
    print(json.dumps(bericht, sort_keys=True, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
