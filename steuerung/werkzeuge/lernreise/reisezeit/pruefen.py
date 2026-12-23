"""Die komplette Reisezeit.swift aus der lokalen Historie unverändert mit Swift 6 prüfen."""
import argparse
from hashlib import sha256
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

STAND = "3f7c3a892f2c9d4072d3edacf01415617c6cec0c"
PFAD = "produkt/Packages/Sources/TaskEngine/Reisezeit.swift"
DIGEST = "9c17cf9d38ff79534148bb569854ca51c608e27e5c553d4ee344114d3f7f9ad3"
FÄLLE = ["neustart", "sommerzeit-23h", "winterzeit-25h", "datum-zurueck", "tagessprung",
         "pausen", "rest-und-sperre", "getrennte-profile", "limitwechsel"]


def git(*args):
    return subprocess.check_output(["git", "--no-replace-objects", "-c", "protocol.allow=never", *args])


def prüfen(swiftc):
    eintrag = git("ls-tree", STAND, "--", PFAD).decode().rstrip("\n")
    if not eintrag.startswith("100644 blob ") or not eintrag.endswith("\t" + PFAD):
        raise ValueError("Quellpfad oder Dateimodus abweichend. Im Git-Stamm starten.")
    quelle = git("cat-file", "blob", STAND + ":" + PFAD)
    if sha256(quelle).hexdigest() != DIGEST:
        raise ValueError("Abweichende Reisezeit.swift")
    probe = Path(__file__).with_name("Probe.swift").read_bytes()
    version = subprocess.check_output([swiftc, "--version"], text=True).splitlines()[0]
    with TemporaryDirectory(prefix="chnobel-zeit-") as tmp:
        ort = Path(tmp).resolve()
        produkt = ort / "Reisezeit.swift"
        test = ort / "Probe.swift"
        programm = ort / "reisezeit"
        produkt.write_bytes(quelle)
        test.write_bytes(probe)
        subprocess.run([swiftc, "-swift-version", "6", "-parse-as-library", "-warnings-as-errors",
                        "-strict-concurrency=complete", "-module-cache-path", ort / "cache",
                        produkt, test, "-o", programm], check=True)
        ende = subprocess.run([programm, "--abbruch"], cwd=ort, stdout=subprocess.PIPE)
        if ende.returncode != 73 or ende.stdout:
            raise ValueError("Die Probe hat den vorgesehenen Abbruchpunkt verfehlt")
        namen = subprocess.check_output([programm, "--pruefen"], cwd=ort, text=True).splitlines()
        if namen != FÄLLE:
            raise ValueError("Fehlende, doppelte oder unerwartete Prüffälle")
    return dict(stand=STAND, quelleSha256=DIGEST, probeSha256=sha256(probe).hexdigest(),
                compiler=version, bestanden=len(namen), fälle=namen, native="NOT_RUN", releaseAuthorized=False)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--swiftc", default="swiftc")
    print(json.dumps(prüfen(parser.parse_args().swiftc), ensure_ascii=False, indent=2))
