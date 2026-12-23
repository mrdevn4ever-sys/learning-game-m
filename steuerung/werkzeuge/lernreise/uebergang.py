"""Zwei getrennt kompilierte Swift-Stände schreiben und lesen dasselbe Testjournal."""
from pathlib import Path
from subprocess import check_output, run
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ALT = "b752cc52cf3dfc517fc592d638d268626c8dc662"
NEU = "2862756d6580184964632a054957bf9464eb459f"
FILES = ("Lernreise", "ReiseKarten", "ReiseMathe", "Reisebericht", "Reisekarte", "Reisespeicher")


def probe(ort, sha):
    pfad = ort / sha
    pfad.mkdir()
    swift = []
    for name in FILES:
        datei = pfad / (name + ".swift")
        blob = sha + ":produkt/Packages/Sources/TaskEngine/" + datei.name
        datei.write_bytes(check_output(["git", "--no-replace-objects", "show", blob], cwd=ROOT))
        swift.append(datei)
    tool = pfad / "probe"
    flags = ["-D", "VORHER"] if sha == ALT else []
    run(["swiftc", "-O", "-parse-as-library", "-swift-version", "6", *flags,
         *swift, HERE / "Uebergang.swift", "-o", tool], check=True)
    print(sha, flush=True)
    run([tool, ort], check=True)


if __name__ == "__main__":
    with TemporaryDirectory(prefix="lernreise-") as d:
        probe(Path(d), ALT)
        probe(Path(d), NEU)
