"""Verbindet die geprüfte Einstiegsprobe lokal mit allen iPad-Teilen desselben Stands."""
import argparse
from copy import deepcopy
from hashlib import sha256
from pathlib import Path
import re
import sys

import yaml

import macstand

from buendeln import fordere, lesen, pruefschritte

ORDNER = Path(__file__).resolve().parent.parent / "ipadfolgen" / "vorlagen"
PRODUKT = "3045a903104035fa0c537d4d9ea5c8ef73ada206"
SCHREIBBLATT = frozenset({PRODUKT, "654fabcfe1433d42fabee1427918d070c854a54f", "254c649a70d28f296963037d9c9ab3a5fdc1f282"})
ZWÖLF = frozenset({*SCHREIBBLATT, "062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0", "a24b1c2d179085819a1e17ee888f0ed2bd4f1aea", "14f3fe01fd894e8797cc76efba1abe430dce0cf3", "a4a05c4dcfbadb4082e1a976669ef53439526d83", "6a7a9b2bfcaee02443d93c64890c402b5a0ff42e", "ff83c02e9643466557d54f520b2db58af57e8142", "ec94a0d78f21df294e9b8fac582a847878fe854d", "e0ba6d643f552af67b3c7aea54792d052161cf4d", "7610d7e2839b3d7a0bc7f4016914075b2f26d7e6", "da9fc87832df9e042101024f0afab0e95f0d5dd5", "113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b", "775827cc498714f7cfccf4585a687d1f4a9487e7", "ba9ea062078e2a2f747af4a418a09e449751ac84"})
STÄNDE = {
    PRODUKT: ("784546246af132a04c1155abb8fa30e6316c82ca",
              {"start": "080add18da142160a88e7cff5227ba29996d0803f1aad9c5404bad00c09a8e3e",
               "ipad": "b8a9ff52587d71bae90e341e83f92a225ffc3fbfe5a053d39f0d56c072fcec31"}),
    "654fabcfe1433d42fabee1427918d070c854a54f": ("c7f9e8c31af357a8a452f3821bb06a5571a98f27",
              {"start": "0127294c29dd1b291c61e714db029be0e0cd5db4dce063989333878d3dc258f0",
               "ipad": "89a22165d2416b48d48350ffc97e53d9fcf30a750c7486760dd3ffb1cb5aad32"}),
    "254c649a70d28f296963037d9c9ab3a5fdc1f282": ("24fe25b052a87212a64b7adf430a866f54046669",
              {"start": "7596c2bf3e348824c4e2666868899ce5874767976ce7cc23cddb1ab96189f651",
               "ipad": "0812c744dbd7d9f365482c17796f5bd6a383a041d907a99bf9e226757ffc4d3c"}),
    "062e3bd72f0e1ba3d820bf5f9bd7dc2149c6c0a0": ("11daf8ac6bb42b924cfb751e39e12778e14ac165",
              {"start": "d3dde75242c3565abe53d86a320489186909a53472c7252deda4db3431e23a42",
               "ipad": "27915f0e9f53f973cbd272bc09de4201710e6d0b6849eb21a310f7fe7ecb55cb"}),
    "a24b1c2d179085819a1e17ee888f0ed2bd4f1aea": ("fe0b9d2676036ce3bde6e2f09f36b9af8e27b109",
              {"start": "20301296143d9d4c3025dde923bdb3a640cc469d70e9e36744816a1e69feb5cb",
               "ipad": "e891ab8cc88d5ea56a738fc8a29b98b00e4285a82bb0a98365079fbf279f56f2"}),
    "14f3fe01fd894e8797cc76efba1abe430dce0cf3": ("5d7fb584966fe6354d579020164de0a0a6add028",
              {"start": "9edc021caf87fc705a629ce2173354b8eaffa22dc9a4d7e0269326b1d73957be",
               "ipad": "2ca66fa15ca21285923a41fc72d5aa55ec025d591f575d6c1063ef87cecfccb3"}),
    "a4a05c4dcfbadb4082e1a976669ef53439526d83": ("def8e6cac92837c39a734400013b76738a0b5f7b",
              {"start": "ffad7addf5ee6790fadf2febcdff9a52cb37ef045c88787f28b96fb456a76e34",
               "ipad": "9ffec0c7a9dda2877c0ba4e38ea5f682c2ce773df9ce19c68ac1cd28ea5cb93c"}),
    "6a7a9b2bfcaee02443d93c64890c402b5a0ff42e": ("aa23e8fbc8f73b7c4e0c5b0120259c7d597661d3",
              {"start": "783e9da4d419e019bcc7673c88ad669b884c16e43bb7534dde2d86ea98491dce",
               "ipad": "23c9f0136e148cc192d96f9e9387ab403dc83a9d11621bc8c95d9d789f5772a1"}),
    "ff83c02e9643466557d54f520b2db58af57e8142": ("cee23f27f087bd64539a54a29f93146711cd8173",
              {"start": "dfe652d0a36e337309b5e6f601549b0f35562be7696bf095ce82d08df46449af",
               "ipad": "e0301b34fba9e849bfec4ab415ddfbc922b5b3b99b60cc0ef795e0692b72ab66"}),
    "ec94a0d78f21df294e9b8fac582a847878fe854d": ("9ccfa05d29b99584cdbeec04859bf6193bd2d478",
              {"start": "d20cced4bf3de4a6d539060dafa19b597754d9f26ef6cc189a3dd67c2ea55c15",
               "ipad": "cd348a7d92a61723c37eff41aea10678f6489287425c1d48944a95867fefd966"}),
    "e0ba6d643f552af67b3c7aea54792d052161cf4d": ("45320a493203257f2614ca4c2769f15d22cc713b",
              {"start": "49ff5faa973bda0f4a56651463e16a79601852845a2588198ec9c9835e824df0",
               "ipad": "3c8699244aa8deac48ab46d31e1492c085529b9727c16b9294c1a1b68c13705c"}),
    "7610d7e2839b3d7a0bc7f4016914075b2f26d7e6": ("834fd47191bc3d7dd46ad531d7cc37f91bbf2570",
              {"start": "e28c8acf2409448bce3f84299fc0585b97dfaf5074b6269912157856e33f6158",
               "ipad": "a252e3b255c59e56572bca246b387058da775e3f8ee778a56a7dc3087c5bacc4"}),
    "da9fc87832df9e042101024f0afab0e95f0d5dd5": ("8de6a1b1fff6a5f659f92e068c60f75b5ec869b9",
              {"start": "129bae2bd10e264fd49edb2a2a7b00fda4167ea60cf7bf2e863546bddfb96bf0",
               "ipad": "06898f74aecf04adbd7d6d9a32dc2ea23c3696b1126f473c6f7c92e494c25467"}),
    "113d2ad1cb663b0d0b86ab7420d8605f1fd86e2b": ("729152813ee5a7414a6551e355c9b387d5bdec7d",
              {"start": "141ac12faa3f98b8b6669aa2669107f2aa8bf0d9f8a9a68aa3384e22217b6f59",
               "ipad": "c134dac5472a77328421b64cea67200fcb4eede4d27e24b7f606a88ad77a4f24"}),
    "775827cc498714f7cfccf4585a687d1f4a9487e7": ("ddf976c0ba0f055d59d5e28de917fb1efb54280d",
              {"start": "50c01ca5f5251d17cfaf87533738ceca1511f5e87f681a80453124b236608933",
               "ipad": "f2c14aef2e816143df89679360edad9051a7c808251628aba171e727b855d89f"}),
    "ba9ea062078e2a2f747af4a418a09e449751ac84": ("a1f6c581d4b1619c41cbd10af622b0c527d630b7",
              {"start": "9bc40c8b3cce523f06ea675d556751714a606c71864c878ac8b022a03a4e184a",
               "ipad": "002bf612638eeff0703e315e50f89e63bda8c7d546b4c840ee4cfc96d5dcf747"}),
    "3a9e3426ba2f4af3a03652ac4696834cf18fb9dc": ("6f55b171c9f84064076873bd0ccea0be0baaef5d",
              {"start": "458ef3876b67cfa8690f3f2bfbc3fecde806b8f24bb99ebeba55491b739d0c30",
               "ipad": "d7e82b9f62d857a32238c9d5830eab5b0cf666fd51db58ff4b88694d07097332"}),
    "49b8e9ad7fdf8870b08dda94dd4e370c667cd296": ("380fa18733f4b2579b01b43bcaab2a46b5e02506",
              {"start": "ac7754826fed1bbc21991623a4f0b53b0da14d7d3e8de73374908a89d21c3551",
               "ipad": "4f1c1fcb86656c83ab2a38b13835a1a92c688db6738e595fd55889c31c3581e8"}),
    "115e2a784cbeb16f86d7b022676115c851432b4b": ("cdc05af55baff5c34c3033f62347d6038f775a23",
              {"start": "00f744e515fde33280ca338b5eff22a1346a7199eab1de47537332582055c222",
               "ipad": "760d0e3cac737b18a19d47bfaaed02adb9f74b0b11d35784c07e0836bb1ed64a"}),
    "a874b24a480240c66e7642f5851dc43c31ca9e4a": ("b53101075968da10a63438b9973ec42ae77387e6",
              {"start": "1f265cd04b33c021e402c874685fbfc731c9cd79e27514894914ffe74c89d25c",
               "ipad": "0266826bc913d98dd9d5ff107d22ba1d9f6c9640d718d9ae26cabef15c499ffd"}),
    "8d0533073fbc12de7238c032be29916b2d481e34": ("567fc51a528e418cd848d861868f9f998b37268f",
              {"start": "c35647a005151f89e43754d55a4f5d3efd0a5cd19fffa566834524d6599fb1c1",
               "ipad": "f68266d3e7b6edb801194ae635adb9af67654d07b69f0c86e8ef74713c4142e3"}),
    "97e38fa89249e39d34cd0ffba7f8b42d7f6a4aad": ("98f5d460b72e7363e6588d19ab32ee11062721a2",
              {"start": "a57c33fdb3c880ea79954d9fff48b89c0713b667bba63bdfbf2c411b1054a530",
               "ipad": "63a5aa4c5192c80b206fde6a570c83dc82a7e1d31d2857949ce4bf7bebd34799"}),
    "e0dc341dde5a4b6aecb4639babb84c641d55d6c3": ("0b0a52ada1fb35b6f7fa5764907b80c1ff40f29b",
              {"start": "a1d98ebdb9519b419e3d9a0c8cefd94b08fe47be2f2f72c4b6c77c4f1e4771c9",
               "ipad": "9bb11ff7c23d367baafcba877bfefb0e33633ffddfd107bf61e29c6bed28ebce"}),
    "51538bc9b1337143e885f8f3379b1afb3d393b9d": ("d53a0a5cf566ae1571667c4ddfc0cb055e5cdaab",
              {"start": "36b9bdf40a8840196b2ac094d2f510aa0e614168d7b7943185977e1a0f99a2bb",
               "ipad": "b86a8f24c936808225740a3cb1195f4826d1ac1e06031e0f1e540f220a535e9e"}),
    "291381d32ec0b656323e50484a0f35b21f28cbb9": ("02aeddac2579de6478db3aa14e3d94d8868fa453",
              {"start": "d8a6cf46c7a3b0262e3c7b0165bbdcf4441cb4c9130e27875db251da8bdf927e",
               "ipad": "d31bebadd96b2bade5588c353be11e5ae2bd5a34065207e66be45fde01302b99"}),
    "63270eae79bf05c5ea47e69e6b8e82dd882e063b": ("555078b752869d81b21528245e490e48bca76209",
              {"start": "c7561eeef34dc75e96e9e485f28d266164951a6189485bb66e386eb8293ddbad",
               "ipad": "86046718b7e7727fdfd8641049e8280117a61f390c7bb671002ed3e7bfb64ad1"}),
    "958524c65a301ca3d6368dc76a0aa25eae0d0587": ("b67edde550b422ccff710a01fb00d9951e13f4ac",
              {"start": "7b85d6010e71ef1e807c801a694d392785357830c0533618c749a72f0edc6a66",
               "ipad": "28651a77742acac892a7c38bee76ebec4526159800713536df9132da9938488d"}),
    "b61f8d91ab356ec1375c4070b7b742a3a676863f": ("856fcebb1bcad6821dd45808f4757b9a9b5cf9b3",
              {"start": "7dc205de359e6b8d07d28caa4fbf0c5454d36d6f96b35d3bb6b3b3a6d3210e5c",
               "ipad": "6f121807b32bbd1bea8d309acca514e1f5c77531f633da00570c6fd99e10b882"}),
    "bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5": ("59dd3e4212725deac9bc3414ab28dcb839317172",
              {"start": "256d297794f11b7036f1e090077f3968d28152cf03bfea3164e6e79a7bf72a85",
               "ipad": "5f4aa4f030d0a538b9c93d6f51d619d1e5bec6741497d2730d3fecbb03d42f66"}),
    "35f1d9d04eacead7839d51073be0e43023eddd5a": ("1a0fea56fe11a7fe40490693d846efdf8bc09dd6",
              {"start": "adf7b85ec9eefd2542734407c6d931dfb2031b5b56ca855fbf188aec62046a76",
               "ipad": "ffd43e986b657964a30bd28fdd9c72812e7290e9b1759f4551e8388da6f4969f"}),
    "f829728fb694be15a6850332557081714458d700": ("95f8a2dfaf8993a96d2032ddc3ed6cd7e90d54d2",
              {"start": "307b1c56e45e18487a2c4ef6550131c1458f55ec75be706eaeaed0f32d365ab8",
               "ipad": "df7ca2ad35d6b60183d08c4a35313c2d8b56d3493d425612ef3c48204e84bbba"}),
    "a3af9aa77acbf4d4545c7fb4367a96de6b8091ea": ("c85ca40a048283fba5f45be8a777ab6eeace3202",
              {"start": "327b6b72bf15ff61bb11fce17e5a0871c7b9fe0ab880ecf6a4458ce59c3b1ebc",
               "ipad": "3490984d9e8b6018cedba139541354031950482ea8ff10d757a2efb68600450a"}),
    "b80cd9f348cbc4855338133341d3cdae556a2119": ("609cfb0729d9323e5eed11cf8b80c499cdacb356",
              {"start": "126f7083a83d7803c491d944e41784f562221e9ed1383a7ec041bf8874e00ac4",
               "ipad": "0ddd31232290a0fcb9ce72f0950790fa5e6dd1f6c4766c0bed943425db6a917d"}),
    "7ad8d38ae41125924b357dac50f223d1d7aa9a64": ("5a1f81037dbe3fa45a48d167d090e59b5bd9ec33",
              {"start": "58dfdbfa631fad18a0a08d8c1e6b2f550814a8b15764457e5153b6aed4399ca5",
               "ipad": "b9dbab8b9d6d7c74d31d3cb3e2872930dcd7496013dd6733a3c38e4880afba99"}),
    "d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881": ("f5a5f73d8f9411f1157f7f6552ab3e22b04d7e66",
              {"start": "73b921f958fd07ada89770565e4ed95ea453c452eaed0534257263211e240a20",
               "ipad": "e0f2735c53c3b0b6bcdd3ee76ebca529088fb8e59d0833f3626e3a3603081143"}),
}
GRUPPE = "chnobel-lernreise-ipad-zusatzdiagnose-v1"
ZWEIG = "ci/ipad-gemeinsam-"


# Diese gebundenen Vorlagen wurden erstellt, als der Profilstart schon
# vier Zeilen hinzugefügt hatte. Der damalige Tonvergleich würde abbrechen.
NUR_ARCHIV = frozenset({
    "51538bc9b1337143e885f8f3379b1afb3d393b9d",
    "e0dc341dde5a4b6aecb4639babb84c641d55d6c3",
})
# Nur diese alten Quellen enthalten die Fassung mit einem Versatz von 84.
TONFASSUNGEN = frozenset({
    "291381d32ec0b656323e50484a0f35b21f28cbb9",
    "63270eae79bf05c5ea47e69e6b8e82dd882e063b",
    "958524c65a301ca3d6368dc76a0aa25eae0d0587",
    "b61f8d91ab356ec1375c4070b7b742a3a676863f",
    "bbddd3d93d5b96e2140c48601b9d9ac2d34a8fc5",
    "35f1d9d04eacead7839d51073be0e43023eddd5a",
    "f829728fb694be15a6850332557081714458d700",
    "a3af9aa77acbf4d4545c7fb4367a96de6b8091ea",
    "b80cd9f348cbc4855338133341d3cdae556a2119",
    "7ad8d38ae41125924b357dac50f223d1d7aa9a64",
    "d8ce7580691f3d5f31d9c05a2ab85ca6ffeb0881",
})


def startvergleich(schritte, produkt=PRODUKT):
    block = [s["run"] for s in schritte if "test_bildstellen.cjs" in s.get("run", "")]
    fordere(len(block) == 1, "Quellenvergleich fehlt oder doppelt")
    zeilen = block[0].splitlines()
    aktuell = produkt in SCHREIBBLATT
    befehle = ["set -euo pipefail"]
    quelle = '"$datei"'
    if aktuell:
        # Die früheren Vergleiche verwenden den UI-Testbaum von 51538bc.
        baum = "5e7aabef3f32dd854c15166136afbc5ffe64d3d2"
        quelle = '"$historisch/ReiseheftUITests.swift"'
        befehle.extend([
            'historisch="$RUNNER_TEMP/profilstart"',
            'mkdir "$historisch"',
            f'test "$(git cat-file -t {baum})" = tree',
            'for suite in Reiseheft Lernreise Lernmaterial; do',
            '  git show "' + baum + ':${suite}UITests.swift" > "$historisch/${suite}UITests.swift"',
            'done',
        ])
    befehle.extend([
        f"LC_ALL=C sed -e '/^[[:space:]]*print(\"ChnobelEinstieg1|start\")$/d' -e '/^[[:space:]]*app[.]prüfeReiseheftStart()$/d' {quelle} > \"$RUNNER_TEMP/tonstand.swift\"",
        'echo "dad46130fcf6cd35cd13f6b37435504938428f6c0955ef772e2119f2ca467613  $RUNNER_TEMP/tonstand.swift" | shasum -a 256 -c -',
        'node "$werk/test_bildstellen.cjs" "../vorher/$datei" "$RUNNER_TEMP/tonstand.swift" --tonanzeige | grep -Fx "BILDSTELLEN-V1 20 84"',
        f'node "$werk/test_bildstellen.cjs" "../vorher/$datei" {quelle} --profilstart | tee "$RUNNER_TEMP/profilstart.log"',
        'grep -Fx "BILDSTELLEN-V1 20 88" "$RUNNER_TEMP/profilstart.log"',
        'grep -Fx "HEFTEINSTIEG-V1 2 3 4 9" "$RUNNER_TEMP/profilstart.log"',
    ])
    if aktuell:
        befehle.extend([
            'node "$werk/test_bildstellen.cjs" "../vorher/$datei" "$datei" --schreibblatt | tee "$RUNNER_TEMP/schreibblatt.log"',
            'grep -Fx "BILDSTELLEN-V1 20 136" "$RUNNER_TEMP/schreibblatt.log"',
            'grep -Fx "HEFTEINSTIEG-V1 2 3 4 9" "$RUNNER_TEMP/schreibblatt.log"',
        ])
    befehle.extend([
        'node "$werk/test_bildproben.cjs" > "$RUNNER_TEMP/startproben.log"',
        'grep -Fx "BILDPROBEN-TEST-V10 25 79" "$RUNNER_TEMP/startproben.log"',
        'grep -Fx "EINSTIEG-TEST-V1 9 62" "$RUNNER_TEMP/startproben.log"',
        f'grep -Fx "HEFTHELFER-TEST-V1 {14 if aktuell else 13} 2 2 13" "$RUNNER_TEMP/startproben.log"',
    ])
    fordere(all(zeilen.count(b) == 1 for b in befehle)
            and [z for z in zeilen if z in befehle] == befehle
            and block[0].count("test_bildstellen.cjs") == (3 if aktuell else 2),
            "Der Tonvergleich und die Prüfung des Profilstarts müssen getrennt bleiben")


def eingabe(art, roh, produkt):
    werkzeug, quellen = STÄNDE[produkt]
    fordere(sha256(roh).hexdigest() == quellen[art], "Geprüfte Vorlage weicht ab")
    text = roh.decode()
    daten = lesen(text)
    fordere(daten["permissions"] == {"contents": "read"} and
            daten["env"]["WERKZEUG"] == werkzeug, "Rechte oder Werkzeug abweichend")
    for job in daten["jobs"].values():
        refs = {}
        for schritt in job["steps"]:
            if not schritt.get("uses", "").startswith("actions/checkout@"):
                continue
            ziel = schritt["with"]
            fordere(ziel["persist-credentials"] == "false", "Persistente Zugangsdaten")
            refs[ziel.get("path", "app")] = ziel["ref"]
        fordere(refs["app"] == produkt and refs.get("quelle", werkzeug) == werkzeug,
                "Fremder Quellstand")
    return daten, text.split("\njobs:\n", 1)[1]


def verbinden(start, ipad, produkt=PRODUKT):
    vor, probe = eingabe("start", start, produkt)
    voll, teile = eingabe("ipad", ipad, produkt)
    anzahl = 12 if produkt in ZWÖLF else 11
    gruppen = [f"folge{nr}" for nr in range(1, anzahl + 1)]
    fordere(vor["env"] == voll["env"] and list(vor["jobs"]) == ["einstieg"]
            and list(voll["jobs"]) == ["pakete", *gruppen, "vereinigung"],
            "Unpassende Diagnosen")
    fordere(voll["concurrency"] == {"group": GRUPPE, "cancel-in-progress": "false",
                                   "queue": "max"}, "Abweichende Warteschlange")

    # Nur Abhängigkeiten und Ablaufbedingungen ändern. Testprogramme, Filter,
    # Zeitbudgets, Belegausgaben und der abschliessende Vergleich bleiben identisch.
    if produkt not in TONFASSUNGEN | NUR_ARCHIV:
        startvergleich(vor["jobs"]["einstieg"]["steps"], produkt)
    soll = deepcopy(voll["jobs"] | vor["jobs"])
    soll["einstieg"]["needs"] = ["pakete"]
    probe = probe.replace("  einstieg:\n", "  einstieg:\n    needs: [pakete]\n", 1)
    alt = "${{ !cancelled() && needs.pakete.result == 'success' }}"
    neu = "${{ !cancelled() && needs.pakete.result == 'success' && needs.einstieg.result == 'success' }}"
    for name in gruppen:
        job = soll[name]
        fordere(job["if"] == alt and job["needs"][0] == "pakete", "Bedingung abweichend")
        job["needs"].insert(1, "einstieg")
        job["if"] = neu
    teile = teile.replace("    needs: [pakete", "    needs: [pakete, einstieg")
    teile = teile.replace("    if: " + alt, "    if: " + neu)
    # Für den Schlussvergleich muss toJSON(needs) genau die vorgesehenen Folgen enthalten.
    # Auch ein einzelner ausgeführter, fehlgeschlagener Teil wird ausgewertet.
    ende = soll["vereinigung"]
    fordere(ende["needs"] == gruppen, "Fremde Ergebnisse in der Vereinigung")
    mindestens_ein_teil = " || ".join(f"needs.{n}.result != 'skipped'" for n in gruppen)
    bedingung = "${{ !cancelled() && (" + mindestens_ein_teil + ") }}"
    teile = teile.replace("\n    if: " + ende["if"] + "\n", "\n    if: " + bedingung + "\n")
    ende["if"] = bedingung
    zahl = "zwölf" if produkt in ZWÖLF else "elf"
    kopf = {"name": f"Chnobel · iPad · Einstieg und alle {zahl} Teile ohne Freigabe",
            "on": {"push": {"branches": [ZWEIG]}},
            "concurrency": {"group": GRUPPE, "cancel-in-progress": False, "queue": "max"},
            "permissions": voll["permissions"], "env": voll["env"]}
    text = yaml.safe_dump(kopf, allow_unicode=True, sort_keys=False) + "jobs:\n" + probe + teile
    zweig = ZWEIG + sha256(text.encode()).hexdigest()[:20]
    fertig = text.replace(ZWEIG, zweig, 1)
    daten = lesen(fertig)
    fordere(daten["jobs"] == soll and daten["concurrency"] == voll["concurrency"]
            and daten["on"] == {"push": {"branches": [zweig]}}, "Veränderte Diagnose")
    return zweig, fertig


def zweigname(name):
    return re.fullmatch(r"ci/ipad-[a-z0-9][a-z0-9-]*", name)


def abgleichen(bekannt, aktuell, vorher):
    gesucht = [pruefschritte(j) for j in aktuell["jobs"].values()]
    gefunden = set()
    for roh in vorher:
        daten = lesen(roh.decode("utf-8"))
        fordere(isinstance(daten, dict) and isinstance(daten.get("jobs"), dict)
                and daten["jobs"], "Frühere Vorlage unvollständig")
        zweige = daten["on"]["push"]["branches"]
        fordere(isinstance(zweige, list) and len(zweige) == 1 and zweigname(zweige[0])
                and zweige[0] in bekannt, "Frühere Vorlage ohne passenden Zweig")
        gefunden.add(zweige[0])
        for job in daten["jobs"].values():
            fordere(pruefschritte(job) not in gesucht,
                    "Diese Prüfschritte sind bereits in einer früheren Vorlage enthalten")
    fordere(gefunden == bekannt, "Zu mindestens einem Zweig fehlt die frühere Vorlage")


def vorlagen(ordner):
    fordere(ordner is not None and ordner.is_dir(), "Ordner der früheren Vorlagen fehlt")
    for datei in sorted(ordner.iterdir()):
        fordere(datei.is_file() and datei.suffix in {".yml", ".yaml"},
                "Der Ordner muss nur Workflowdateien enthalten")
        yield datei.read_bytes()


def ausgabe(zweige, offen, produkt=PRODUKT, *, vorher=()):
    # Keine laufenden Aufträge verdrängen. Auch eine der getrennten Diagnosen
    # desselben Stands hat Vorrang vor der neuen Kombination.
    fordere(not offen, "Ältere iPad-Aufträge sind noch offen")
    fordere(produkt in STÄNDE, "Ungeprüfter Produktstand")
    fordere(produkt not in NUR_ARCHIV, "Nur Archiv. Der Profilstart braucht 88 statt 84 Zeilen Versatz.")
    roh = [(ORDNER / f"{art}-{produkt[:7]}.yml").read_bytes() for art in ("start", "ipad")]
    name, text = verbinden(*roh, produkt=produkt)
    bekannt = {z.strip().removeprefix("refs/heads/") for z in zweige if z.strip()}
    fordere(bekannt and all(zweigname(z) for z in bekannt),
            "Liste der Diagnosezweige fehlt oder ist ungültig")
    einzeln = {lesen(r.decode())["on"]["push"]["branches"][0] for r in roh}
    fordere(not (bekannt & (einzeln | {name})), "Diagnose bereits vorhanden oder geplant")
    abgleichen(bekannt, lesen(text), vorher)
    return text


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--macjobs", type=Path, required=True,
                        help="Abgeschlossene macos-26-Aufträge seit dem Zuteilungsfehler als JSON-Liste")
    parser.add_argument("--zweige", type=Path, required=True)
    parser.add_argument("--offen", type=Path, required=True)
    parser.add_argument("--vorlagen", type=Path, help="Ordner mit allen früheren und geplanten iPad-Workflows")
    parser.add_argument("--produkt", choices=STÄNDE, default=PRODUKT)
    args = parser.parse_args()
    try:
        macstand.datei(args.macjobs)
        daten = ausgabe(args.zweige.read_text(encoding="utf-8").splitlines(),
                        args.offen.read_text(encoding="utf-8").strip(), args.produkt,
                        vorher=vorlagen(args.vorlagen))
        sys.stdout.buffer.write(daten.encode())
    except (KeyError, OSError, ValueError, TypeError, AttributeError, yaml.YAMLError) as fehler:
        sys.exit(str(fehler))
