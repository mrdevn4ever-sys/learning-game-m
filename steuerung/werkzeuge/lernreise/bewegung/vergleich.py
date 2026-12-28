"""Paarvergleich auf festgeschriebenen, öffentlichen synthetischen Eingaben."""
from hashlib import sha256
from pathlib import Path
import json
import sys
import tempfile

from pruefen import adapter, auswerten, quellstand, schreiben

BASIS = "c1df04b2d57b432308bf4cb4c522c4a9b1a0664e"
EINGABE = "2b5bbeca6dd06dafd1f3ff8f693ede4688a77a6aad29130ad0d1e4467ddee1b9"
VORHER = "3a3c1041baf2ab51a27244ea94daf0ab041605f9d8cabd36777ce24400526218"


def lauf(stand):
    with tempfile.TemporaryDirectory(prefix="chnobel-paar-") as name:
        ort = Path(name)
        quellstand(stand, ort)
        plan, eingabe = schreiben(ort / "eingaben")
        if eingabe != EINGABE:
            raise ValueError("Andere Bewegungsdaten")
        daten = adapter(ort)
        n = len(daten) // 2
        if not n or daten[:n] != daten[n:]:
            raise ValueError("Abweichende Wiederholung")
        antworten = daten[:n].decode().splitlines()
        if auswerten(plan, antworten)["fehler"]:
            raise ValueError("Unerwünschte oder verwechselte Vorschläge")
        return plan, antworten, sha256(daten[:n]).hexdigest()


def vergleichen(stand):
    plan, alt, vorher = lauf(BASIS)
    aufgaben, neu, nachher = lauf(stand)
    if plan != aufgaben or vorher != VORHER:
        raise ValueError("Referenz nicht reproduziert")
    gewinn = {}
    erhalten = 0
    for (profil, gruppe, name, soll), a, b in zip(plan, alt, neu, strict=True):
        if a == b:
            erhalten += int(a != "_")
            continue
        if a != "_" or b != soll:
            raise ValueError(("Verlust oder Verwechslung", profil, gruppe, name, a, b))
        schluessel = gruppe + "/" + name
        gewinn[schluessel] = gewinn.get(schluessel, 0) + 1
    return dict(basis=BASIS, stand=stand, eingabeSha256=EINGABE, vorherSha256=vorher,
                nachherSha256=nachher, umfang=len(plan), vorschlaegeErhalten=erhalten,
                neuRichtig=sum(gewinn.values()), zuwachs=gewinn)


if __name__ == "__main__":
    print("BEWEGUNG-VERGLEICH-V1", json.dumps(vergleichen(sys.argv[1]), sort_keys=True, ensure_ascii=False))
