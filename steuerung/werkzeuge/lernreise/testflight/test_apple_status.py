"""Nur künstliche Antworten. Keine Netzverbindung und kein Apple-Zugang."""
from copy import deepcopy
from datetime import datetime, timezone
import io
import json
import sys
import unittest
from unittest.mock import patch

if __package__:
    from . import apple_status as a
else:
    import apple_status as a

JETZT = datetime(2026, 12, 30, 1, 0, tzinfo=timezone.utc)
SOLL = dict(app_id="12345", build_id="bau-9", version="2.3", build="9",
            nicht_befreit=False, jetzt=JETZT)


def muster():
    b = dict(type="builds", id="bau-9", attributes=dict(
        version="9", expired=False, processingState="VALID", buildAudienceType="INTERNAL_ONLY",
        uploadedDate="2026-12-29T03:01:00Z", expirationDate="2027-01-12T01:00:00+01:00",
        usesNonExemptEncryption=False))
    b["relationships"] = r = {}
    included = []
    for name, typ, kennung, werte in [
        ("app", "apps", "12345", dict(bundleId="ch.chnobel.app")),
        ("preReleaseVersion", "preReleaseVersions", "version-2", dict(version="2.3", platform="IOS")),
        ("buildBetaDetail", "buildBetaDetails", "detail-9",
         dict(internalBuildState="READY_FOR_BETA_TESTING", autoNotifyEnabled=False))
    ]:
        ref = dict(type=typ, id=kennung)
        r[name] = dict(data=ref)
        included.append({**ref, "attributes": werte})
    for name in ("individualTesters", "betaGroups"):
        r[name] = dict(data=[], meta=dict(paging=dict(total=0, limit=1)))
    return dict(data=b, included=included)


def pruefe(daten, **optionen):
    return a.pruefen(json.dumps(daten).encode(), **(SOLL | optionen))


class AppleAntwort(unittest.TestCase):
    def abgelehnt(self, daten, **optionen):
        with self.assertRaises(a.paket.Abweichung):
            pruefe(daten, **optionen)

    def test_korrekte_antwort_erteilt_keine_freigabe(self):
        daten = muster()
        self.assertEqual(pruefe(daten), dict(antwortPasst=True, freigegeben=False, herkunftGeprueft=False))
        self.assertEqual(daten, muster())

    def test_rueckverweise_duerfen_dem_auftrag_nicht_widersprechen(self):
        for i, name, art in [(1, "app", "apps"), (2, "build", "builds")]:
            daten = muster()
            daten["included"][i]["relationships"] = {name: {"data": {"type": art, "id": "456"}}}
            self.abgelehnt(daten)
        d = muster()
        d["data"]["relationships"]["weitere"] = {"data": []}
        self.abgelehnt(d)

    def test_hoechstens_neunzig_tage_ab_upload(self):
        d = muster()
        w = d["data"]["attributes"]
        w["uploadedDate"] = "2026-12-01T00:00:00Z"
        for ende in ["2099-01-01T00:00:00Z", "2027-03-01T00:00:00.001Z"]:
            w["expirationDate"] = ende
            self.abgelehnt(d)
        w["expirationDate"] = "2027-03-01T00:00:00Z"
        self.assertTrue(pruefe(d)["antwortPasst"])

    def test_soll_aus_anderem_auftrag(self):
        for feld, werte in dict(app_id=["54321", "12345 ", "0"], build_id=["bau-8", ""],
                                  version=["3.2", "2.30"], build=["10", 9, "09"],
                                  jetzt=[None, JETZT.replace(tzinfo=None)],
                                  nicht_befreit=[None, True, 0]).items():
            for wert in werte:
                with self.subTest(feld=feld, wert=wert):
                    self.abgelehnt(muster(), **{feld: wert})

    def test_alle_pflichtfelder(self):
        original = muster()
        for ziel in [("data", "attributes"), ("data", "relationships"),
                     ("included", 0, "attributes"), ("included", 1, "attributes"),
                     ("included", 2, "attributes")]:
            for feld in self.objekt(original, ziel):
                d = deepcopy(original)
                del self.objekt(d, ziel)[feld]
                self.abgelehnt(d)
                self.objekt(d, ziel)[feld] = None
                self.abgelehnt(d)

    @staticmethod
    def objekt(d, pfad):
        for schritt in pfad:
            d = d[schritt]
        return d

    def test_falsche_ressource_oder_verknuepfung(self):
        for i, name in enumerate(("app", "preReleaseVersion", "buildBetaDetail")):
            for feld in ("id", "type"):
                for ort in [("included", i), ("data", "relationships", name, "data")]:
                    d = muster()
                    self.objekt(d, ort)[feld] = "fremd"
                    self.abgelehnt(d)
            d = muster()
            d["included"][i] = deepcopy(d["included"][(i+1) % 3])
            self.abgelehnt(d)
        d = muster()
        d["included"].reverse()
        self.assertTrue(pruefe(d)["antwortPasst"])
        d["included"].append(dict(type="betaGroups", id="unbekannt"))
        self.abgelehnt(d)

    def test_korrekte_ids_fremde_inhalte(self):
        for i, feld, wert in ((0, "bundleId", "ch.chnobel.app.dev"), (1, "platform", "MAC_OS"),
                              (1, "version", "2.4"), (2, "autoNotifyEnabled", True),
                              (2, "autoNotifyEnabled", 0), (2, "externalBuildState", "IN_BETA_TESTING")):
            d = muster()
            d["included"][i]["attributes"][feld] = wert
            self.abgelehnt(d)

    def test_weiterverarbeitung_oder_fehlende_freigabe(self):
        for status in ("PROCESSING", "PROCESSING_EXCEPTION", "MISSING_EXPORT_COMPLIANCE",
                       "IN_EXPORT_COMPLIANCE_REVIEW", "IN_BETA_TESTING", "EXPIRED", "NEU"):
            d = muster()
            d["included"][2]["attributes"]["internalBuildState"] = status
            self.abgelehnt(d)
        for feld, werte in dict(processingState=["PROCESSING", "INVALID", "FAILED"],
                               expired=[True, 0, "false"], buildAudienceType=["APP_STORE_ELIGIBLE", ""],
                               usesNonExemptEncryption=[0, True, "false"]).items():
            for wert in werte:
                d = muster()
                d["data"]["attributes"][feld] = wert
                self.abgelehnt(d)
        d = muster()
        d["data"]["attributes"]["usesNonExemptEncryption"] = True
        self.assertFalse(pruefe(d, nicht_befreit=True)["freigegeben"])

    def test_zeitgrenzen_und_zeitzonen(self):
        for feld, wert in [
            ("expirationDate", "2026-12-30T02:00:00+01:00"),
            ("expirationDate", "2026-12-30T00:59:59.999Z"),
            ("expirationDate", "2027-01-12T01:00:00"),
            ("expirationDate", "2027-13-29T01:00:00Z"),
            ("uploadedDate", "2026-12-30T02:00:00.001+01:00"),
            ("uploadedDate", "2026-12-30T02:00:00+23:61"),
        ]:
            d = muster()
            d["data"]["attributes"][feld] = wert
            self.abgelehnt(d)
        d = muster()
        d["data"]["attributes"]["expirationDate"] = "2026-12-30T02:00:00.001+01:00"
        self.assertTrue(pruefe(d)["antwortPasst"])

    def test_beide_zuweisungsarten_vollstaendig_leer(self):
        for name in ("betaGroups", "individualTesters"):
            for aenderung in [dict(data=[dict(id="123")]), dict(data=None), dict(links=dict(next="seite")),
                              dict(links=dict(prev="seite")), dict(meta={}), dict(meta=None)]:
                d = muster()
                d["data"]["relationships"][name].update(aenderung)
                self.abgelehnt(d)
            for total in [1, -1, False, None, "0", 0.0]:
                d = muster()
                d["data"]["relationships"][name]["meta"]["paging"]["total"] = total
                self.abgelehnt(d)

    def test_keine_mehrdeutigen_oder_defekten_antworten(self):
        roh = json.dumps(muster()).encode()
        for daten in [b"", b"[1]", b"\xff", b"null", roh[:-2], roh+roh, b"["*1100+b"]"*1100,
                      b" "*(a.paket.LIMIT+1), roh.replace(b'"expired": false', b'"expired": true,"expired":false'),
                      b'{"extra":NaN,'+roh[1:]]:
            with self.assertRaises(a.paket.Abweichung):
                a.pruefen(daten, **SOLL)
        self.abgelehnt(muster() | dict(errors=[dict(status="500")]))

    def test_cli_bei_fremden_daten_ohne_rohausgabe(self):
        args = ["apple_status.py", "--app-id", "12345", "--build-id", "bau-9", "--version",
                "2.3", "--build", "9", "--nicht-befreit", "nein"]
        quelle = io.TextIOWrapper(io.BytesIO(b'{"errors":["TestWertPrivat"]}'))
        aus, fehler = io.StringIO(), io.StringIO()
        with patch.object(sys, "argv", args), patch.object(sys, "stdin", quelle), \
             patch.object(sys, "stdout", aus), patch.object(sys, "stderr", fehler):
            self.assertEqual(a.main(), 1)
        self.assertEqual(aus.getvalue(), "")
        self.assertNotIn("TestWertPrivat", fehler.getvalue())
