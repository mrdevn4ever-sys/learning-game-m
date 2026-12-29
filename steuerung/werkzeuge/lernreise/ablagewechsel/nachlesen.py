"""Rekonstruiere die erwarteten Ablagebytes ohne die temporären Profildateien."""
import argparse
import base64
import hashlib
import json
from pathlib import Path

from matrix import daten, eindeutig, erwartete_schritte, hashwert, muss, zeile


def inhalt(fall, heft, fertig):
    schritte = list(erwartete_schritte(fall, heft, fertig))
    daten = zeile(dict(profil=fall["profil"], version="lernreise-v1", schritte=schritte)).encode()
    hülle = dict(daten=base64.b64encode(daten).decode("ascii"), summe=hashwert(daten))
    # Foundation im geprüften Linux-Paket maskiert Schrägstriche in Base64.
    return zeile(hülle).replace("/", "\\/").encode(), len(schritte)


def berechnen(quelle, vorher):
    a, b, plan = (hashlib.sha256() for _ in range(3))
    anzahl = [0, 0]
    for fall, alt, neu in daten(quelle, vorher):
        plan.update((zeile(fall) + "\n").encode())
        for h, heft, fertig in [(a, alt, False), (b, neu, True)]:
            roh, n = inhalt(fall, heft, fertig)
            anzahl[int(fertig)] += n
            h.update(hashlib.sha256(roh).digest())
    return dict(plan=plan.hexdigest(), vorher=a.hexdigest(), fortgesetzt=b.hexdigest(),
                schritteVorher=anzahl[0], schritteFortgesetzt=anzahl[1])


def abgleichen(erwartet, messung):
    muss(messung["schema"] == "chnobel-ablagewechsel-1", "Format")
    muss(len(messung["diagnosen"]) == 2, "Beide Läufe werden benötigt")
    for feld in ("plan", "vorher", "fortgesetzt"):
        muss(messung["ergebnis"][feld] == erwartet[feld], feld)
    for lauf in messung["diagnosen"]:
        for feld in ("vorher", "fortgesetzt"):
            muss(lauf[feld] == erwartet[feld], f"Abweichung im Lauf für {feld}")
    muss(zeile(messung["rekonstruktion"]) == zeile(erwartet), "Rekonstruktion")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("quelle", "vorher", "messung"):
        parser.add_argument(name, type=Path)
    argumente = parser.parse_args()
    erwartet = berechnen(argumente.quelle, argumente.vorher)
    abgleichen(erwartet, json.loads(argumente.messung.read_bytes(), object_pairs_hook=eindeutig))
    print(zeile(erwartet))
