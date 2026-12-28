"""Erfasst Swift-Zeichenketten an ihren Quellstellen, ohne Wirkungsurteil.

Im ausgecheckten Produktstand ausführen. PYTHONPATH zeigt auf dessen Wurzel.
Mit --zeilen entstehen offene Einträge nach dem Belegstatus v1. Zeichenketten
werden einschliesslich Anführungszeichen und Platzhaltern protokolliert.
"""
import argparse
from collections import Counter
from datetime import datetime
import hashlib
import json
import re
import sys

from tree_sitter import Language, Parser
import tree_sitter_swift

from produkt.werkzeuge.lernreise.textinventar import (
    REGEL, daten, eindeutig, git, offen, prüfe_offen,
)

SPRACHE = Language(tree_sitter_swift.language())
ORDNER = ("produkt/App/Chnobel/", "produkt/Packages/Sources/")
ARTEN = {SPRACHE.node_kind_for_id(i) for i in range(SPRACHE.node_kind_count)
         if SPRACHE.node_kind_is_named(i)
         and SPRACHE.node_kind_for_id(i).endswith("string_literal")}


def stellen(quelle, parser):
    wurzel = parser.parse(quelle).root_node
    if wurzel.has_error:
        raise ValueError("Swift konnte nicht vollständig gelesen werden")
    stapel = [wurzel]
    while stapel:
        knoten = stapel.pop()
        if knoten.type in ARTEN:
            start, ende = knoten.start_byte, knoten.end_byte
            zeile, spalte = knoten.start_point
            yield (knoten.type, start, ende, zeile+1, spalte+1,
                   quelle[start:ende].decode("utf-8"))
        # Auch eine Einfügung innerhalb eines Textes kann selbst ein
        # Literal im Ausdruck für die dynamische Auswahl enthalten.
        stapel.extend(reversed(knoten.named_children))


def ausgabe(pfad, quelle, parser, stand, zeit, regel):
    for art, start, ende, z, sp, wort in stellen(quelle, parser):
        ort = f"{pfad}#L{z}.C{sp}.UTF8-{start}-{ende}"
        beleg = offen(stand, zeit, ort, wort)
        prüfe_offen(beleg, regel)
        yield art, daten(beleg) + b"\n"


def baum(stand):
    if not re.fullmatch("[a-f0-9]{40}", stand):
        raise ValueError("Vollständige Commitkennung nötig")
    if git("rev-parse", "--verify", stand + "^{commit}").decode().strip() != stand:
        raise ValueError("Fremde Quelle")
    index = {}
    for zeile in git("ls-tree", "-rz", stand, "--", *ORDNER, REGEL).split(b"\0"):
        if not zeile:
            continue
        meta, pfad = zeile.decode().split("\t", 1)
        modus, art, oid = meta.split()
        if modus not in ("100644", "100755") or art != "blob":
            raise ValueError("Unerwarteter Dateityp")
        if pfad.endswith(".swift") or pfad == REGEL:
            index[pfad] = oid
    if not all(any(p.startswith(o) for p in index) for o in ORDNER):
        raise ValueError("Quellordner fehlt")
    return index


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("stand")
    p.add_argument("--zeilen", action="store_true")
    p.add_argument("--datei", help="Genauer Git-Pfad für eine Datei")
    a = p.parse_args()
    index = baum(a.stand)
    zeit = git("show", "-s", "--format=%cI", a.stand).decode().strip()
    if datetime.fromisoformat(zeit).tzinfo is None:
        raise ValueError("Zeitbezug fehlt")
    schema = index.pop(REGEL)
    regel = json.loads(git("cat-file", "blob", schema), object_pairs_hook=eindeutig)
    if a.datei:
        if a.datei not in index:
            raise ValueError("Datei nicht im geprüften Bestand")
        index = {a.datei: index[a.datei]}
    parser = Parser(SPRACHE)
    summe, arten, gruppen = hashlib.sha256(), Counter(), Counter()
    for pfad, oid in sorted(index.items()):
        gruppe = next(o for o in ORDNER if pfad.startswith(o))
        quelle = git("cat-file", "blob", oid)
        teil, anzahl = hashlib.sha256(), 0
        for art, roh in ausgabe(pfad, quelle, parser, a.stand, zeit, regel):
            if a.zeilen:
                sys.stdout.buffer.write(roh)
            summe.update(roh)
            teil.update(roh)
            arten[art] += 1
            gruppen[gruppe] += 1
            anzahl += 1
        if not a.zeilen:
            print("SWIFTDATEI-V1", daten(dict(datei=pfad, blob=oid, stellen=anzahl,
                                            zeilenSHA256=teil.hexdigest())).decode())
    if not a.datei and not all(gruppen[o] for o in ORDNER):
        raise ValueError("Leerer Textbestand")
    if not a.zeilen:
        info = dict(stand=a.stand, schema=schema, standzeit=zeit, dateien=len(index),
                    offen=sum(arten.values()), nachArt=arten, nachOrdner=gruppen,
                    zeilenSHA256=summe.hexdigest())
        print("SWIFTTEXTE-V1", daten(info).decode())


if __name__ == "__main__":
    main()
