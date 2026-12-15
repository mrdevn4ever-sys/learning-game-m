"""Private Bereitstellung für Phase 0 vor dem Start des Entwicklungscodes.

Nur in einer isolierten, vertrauenswürdigen Umgebung ausführen. Inventar und
Quittung getrennt von aussen pinnen. Ein vom Kandidaten beschreibbares Ziel,
ein öffentlicher Job oder eine selbst ausgestellte Quittung sind unzulässig.
Dieses Werkzeug erzeugt keine Freigaben. Die Ausgabe enthält nur Prozesswerte.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import stat
import tempfile

CASES = ("bool_count", "extra_field", "historical_drift", "missing_test",
         "old_hash", "recovery_drift", "wrong_lane", "wrong_union")
PREFIX = "test_phase0_source_revision.SourceRevisionCoreTests.test_registry_"
PRESERVATION = "57b12cde53e43329ed1b30f45f488e18046a0c69e6ea0ca7c3a2efa136e837b8"


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def digest(raw):
    return hashlib.sha256(raw).hexdigest()


def read(path, pin):
    info = path.lstat()
    require(stat.S_ISREG(info.st_mode) and info.st_nlink == 1, "Einzeldatei erforderlich")
    raw = path.read_bytes()
    require(digest(raw) == pin, "Abweichende Rohbytes " + path.name)
    return raw


def encode(document):
    return (json.dumps(document, indent=2, sort_keys=True, allow_nan=False) + "\n").encode()


def stage(package, inventory_pin, receipt, receipt_pin, expected, parent):
    require(all(re.fullmatch("[a-f0-9]{64}", value) for value in (inventory_pin, receipt_pin))
            and re.fullmatch("[a-f0-9]{40}", expected), "Nichtkanonische externe Pins")
    for directory in (package, receipt.parent, parent):
        require(directory.is_absolute() and ".." not in directory.parts, "Absoluter Pfad erforderlich")
        for part in reversed((directory, *directory.parents)):
            require(part.is_dir() and not part.is_symlink() and not part.is_junction(),
                    "Umgeleiteter oder fehlender Ordner")
            require(not (part / ".git").exists(), "Privaten Arbeitsbereich ausserhalb von Git verwenden")
    inventory = json.loads(read(package / "inventory.json", inventory_pin))
    raw_receipt = read(receipt, receipt_pin)
    ticket = json.loads(raw_receipt)
    files = inventory["outputFiles"]
    require(ticket["candidateCommit"] == expected and ticket["authoritySha256"] == files["sources.json"]["sha256"]
            and files["preservation.json"]["sha256"] == PRESERVATION, "Fremde Kandidatenbindung")
    names = {"input.json", "negative-input.json", "sources.json", "preservation.json", "pins.json"}
    names.update("sources-" + case + ".json" for case in CASES)
    require(set(files) == names, "Unvollstaendiges oder fremdes Paket")
    data = {name: read(package / name, files[name]["sha256"]) for name in names}
    positive = json.loads(data.pop("input.json"))
    negative = json.loads(data.pop("negative-input.json"))
    data.pop("pins.json")  # Alte lokale Pfade und Prozesswerte niemals uebernehmen.
    require(negative["positiveInputSha256"] == files["input.json"]["sha256"]
            and [row["id"] for row in negative["cases"]] == [PREFIX + case for case in CASES],
            "Fremde Gegenproben")
    bindings = [("sources.json", positive["replacementAuthority"]),
                ("preservation.json", positive["preservation"])]
    bindings.extend(("sources-" + name + ".json", row["replacementAuthority"])
                    for name, row in zip(CASES, negative["cases"], strict=True))
    for name, row in bindings:
        require(row["sha256"] == digest(data[name]) and row["bytes"] == len(data[name]),
                "Abweichender Endpunkt " + name)
    # Nur lokale Pfade neu binden. Alle fachlichen Rohbytes bleiben identisch.
    folder = Path(tempfile.mkdtemp(prefix="phase0-", dir=parent))
    for name, row in bindings:
        row["path"] = str(folder / name)
    data["input.json"] = encode(positive)
    negative["positiveInputSha256"] = digest(data["input.json"])
    data["negative-input.json"] = encode(negative)
    data["receipt.json"] = raw_receipt
    for name, raw in data.items():
        with (folder / name).open("xb") as out:
            out.write(raw)
        read(folder / name, digest(raw))
    return {"CHNOBEL_REVISION_DIRECTORY": str(folder),
            "CHNOBEL_REVISION_SOURCES_SHA256": ticket["authoritySha256"],
            "CHNOBEL_REVISION_RECEIPT_SHA256": receipt_pin,
            "CHNOBEL_REVISION_FIXTURE_INPUT": str(folder / "input.json"),
            "CHNOBEL_REVISION_FIXTURE_INPUT_SHA256": digest(data["input.json"]),
            "CHNOBEL_REVISION_REGISTRY_INPUT": str(folder / "negative-input.json"),
            "CHNOBEL_REVISION_REGISTRY_INPUT_SHA256": digest(data["negative-input.json"])}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("package", "receipt", "parent"):
        parser.add_argument("--" + key, type=Path, required=True)
    for key in ("inventory-pin", "receipt-pin", "expected"):
        parser.add_argument("--" + key, required=True)
    print(json.dumps(stage(**vars(parser.parse_args())), sort_keys=True))
