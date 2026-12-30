"""Liest eine einzelne Build-Antwort aus der Standardeingabe. Keine Freigabe."""
import argparse
from datetime import datetime, timedelta, timezone
import json
from pathlib import Path
import re
import sys

if __package__:
    from . import paket
else:
    sys.path.insert(0, str(Path(__file__).resolve().parent))
    import paket

verlange = paket.verlange


def eindeutig(paare):
    obj = {}
    for name, wert in paare:
        verlange(name not in obj, "Mehrdeutige Antwort")
        obj[name] = wert
    return obj


def ungueltig(_):
    raise paket.Abweichung("Unzulässige Zahl")


def objekt(wert):
    verlange(isinstance(wert, dict), "Unvollständige Antwort")
    return wert


def formatwert(wert, muster):
    verlange(isinstance(wert, str) and re.fullmatch(muster, wert), "Ungültiges Format")
    return wert


def zeit(wert):
    formatwert(wert, r"[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}"
               r"(?:\.[0-9]{1,6})?(?:Z|[+-](?:[01][0-9]|2[0-3]):[0-5][0-9])")
    try:
        return datetime.fromisoformat(wert).astimezone(timezone.utc)
    except (ValueError, OverflowError):
        raise paket.Abweichung("Ungültiger Zeitpunkt") from None


def vollstaendig_leer(bezug):
    # Eine fehlende Liste oder nur die erste Seite ist keine Negativauskunft.
    obj = objekt(bezug)
    gesamt = objekt(objekt(obj.get("meta")).get("paging")).get("total")
    links = objekt(obj.get("links", {}))
    verlange(obj.get("data") == [] and type(gesamt) is int and gesamt == 0
             and all(links.get(k) is None for k in ("next", "prev", "previous")),
             "Zuweisung nicht ausgeschlossen")


def pruefen(rohdaten, *, app_id, build_id, version, build, nicht_befreit, jetzt):
    """Die Sollwerte kommen getrennt aus dem Auftrag und der Uploadzuordnung."""
    formatwert(app_id, r"[1-9][0-9]{0,24}")
    formatwert(build_id, r"[A-Za-z0-9][A-Za-z0-9-]{0,127}")
    formatwert(version, r"[0-9]+(?:\.[0-9]+){0,2}")
    formatwert(build, r"[1-9][0-9]{0,3}")
    verlange(type(nicht_befreit) is bool and isinstance(jetzt, datetime)
             and jetzt.utcoffset() is not None, "Vorgabe fehlt")
    verlange(type(rohdaten) is bytes and 0 < len(rohdaten) <= paket.LIMIT, "Ungültige Länge")
    try:
        antwort = objekt(json.loads(rohdaten.decode("utf-8"), object_pairs_hook=eindeutig,
                                    parse_constant=ungueltig))
    except (ValueError, RecursionError):
        raise paket.Abweichung("Antwort nicht lesbar") from None
    verlange("errors" not in antwort, "Apple meldet Fehler")
    eintrag = objekt(antwort.get("data"))
    verlange(eintrag.get("type") == "builds" and eintrag.get("id") == build_id, "Anderer Build")
    werte = objekt(eintrag.get("attributes"))
    verlange(werte.get("version") == build, "Abweichende Buildnummer")
    verlange(werte.get("processingState") == "VALID", "Kein gültig verarbeiteter Build")
    verlange(werte.get("buildAudienceType") == "INTERNAL_ONLY", "Interne Beschränkung fehlt")
    verlange(werte.get("usesNonExemptEncryption") is nicht_befreit, "Exportangabe nicht bestätigt")
    start = zeit(werte.get("uploadedDate"))
    ende = zeit(werte.get("expirationDate"))
    verlange(werte.get("expired") is False and start <= jetzt < ende
             and ende - start <= timedelta(days=90), "Kein gültiges Zeitfenster")

    beziehungen = objekt(eintrag.get("relationships"))
    verlange(set(beziehungen) == {"app", "preReleaseVersion", "buildBetaDetail",
                                "individualTesters", "betaGroups"}, "Unerwartete Verknüpfungen")
    for name in ("individualTesters", "betaGroups"):
        vollstaendig_leer(beziehungen.get(name))
    ressourcen = antwort.get("included")
    verlange(isinstance(ressourcen, list) and len(ressourcen) == 3, "Verknüpfungen mehrdeutig")

    def teil(name, art):
        ref = objekt(objekt(beziehungen.get(name)).get("data"))
        kennung = formatwert(ref.get("id"), r"[A-Za-z0-9][A-Za-z0-9-]{0,127}")
        treffer = [x for x in ressourcen if objekt(x).get("type") == art and x.get("id") == kennung]
        verlange(ref.get("type") == art and len(treffer) == 1, "Fremde oder fehlende Verknüpfung")
        # Nur die abgefragten Attribute zulassen. Insbesondere dürfen weitere
        # Rückverweise nicht ungeprüft eine zweite App oder einen fremden Build nennen.
        verlange(objekt(treffer[0].get("relationships", {})) == {}, "Unerwarteter Rückverweis")
        return kennung, objekt(treffer[0].get("attributes"))

    app, stammdaten = teil("app", "apps")
    verlange(app == app_id and stammdaten.get("bundleId") == paket.BUNDLE, "Andere App")
    _, ziel = teil("preReleaseVersion", "preReleaseVersions")
    verlange(ziel.get("platform") == "IOS" and ziel.get("version") == version, "Anderer Versionszweig")
    _, status = teil("buildBetaDetail", "buildBetaDetails")
    verlange(status.get("internalBuildState") == "READY_FOR_BETA_TESTING"
             and status.get("autoNotifyEnabled") is False, "Interner Bereitschaftsstatus unbestätigt")
    # Diese eng begrenzte Diagnose erwartet nur die beiden abgefragten Felder.
    verlange(set(status) == {"internalBuildState", "autoNotifyEnabled"}, "Unerwartete Statusangaben")
    return {"antwortPasst": True, "freigegeben": False, "herkunftGeprueft": False}


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    for name in ("app-id", "build-id", "version", "build", "nicht-befreit"):
        parser.add_argument("--" + name, action="append", required=True)
    optionen = vars(parser.parse_args())
    if any(len(w) != 1 for w in optionen.values()):
        parser.error("Jede Vorgabe genau einmal angeben")
    soll = {k: w[0] for k, w in optionen.items()}
    soll["nicht_befreit"] = {"ja": True, "nein": False}.get(soll["nicht_befreit"])
    try:
        daten = sys.stdin.buffer.read(paket.LIMIT + 1)
        result = pruefen(daten, **soll, jetzt=datetime.now(timezone.utc))
    except (paket.Abweichung, OSError):
        print("Build-Antwort fehlt, ist unvollständig oder weicht vom Auftrag ab.", file=sys.stderr)
        return 1
    print(json.dumps(result, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
