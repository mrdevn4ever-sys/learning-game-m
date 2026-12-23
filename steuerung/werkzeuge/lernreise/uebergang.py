"""Jeder Übergang erhält ein eigenes Testjournal und zwei getrennte Swift-Binärdateien."""
from pathlib import Path
from subprocess import check_output, run
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ALT = "b752cc52cf3dfc517fc592d638d268626c8dc662"
NEU = "2862756d6580184964632a054957bf9464eb459f"
VERTIEFUNG = "452fbf011a1b796d87c475906e33c84801e27fc9"
PRAEZISE = "7e384fdaf22fe0c39695bd23450c5bbd6b675f80"
FILES = ("Lernreise", "ReiseKarten", "ReiseMathe", "Reisebericht", "Reisekarte", "Reisespeicher")


def probe(ort, sha, vorher=ALT, programm="Uebergang.swift"):
    pfad = ort / sha
    pfad.mkdir()
    swift = []
    quellen = FILES
    if sha in (VERTIEFUNG, PRAEZISE):
        quellen += ("ReiseVertiefung",)
    if sha == PRAEZISE:
        quellen += ("NeueVertiefung",)
    for name in quellen:
        datei = pfad / (name + ".swift")
        blob = sha + ":produkt/Packages/Sources/TaskEngine/" + datei.name
        datei.write_bytes(check_output(["git", "--no-replace-objects", "show", blob], cwd=ROOT))
        swift.append(datei)
    tool = pfad / "probe"
    flags = ["-D", "VORHER"] if sha == vorher else []
    run(["swiftc", "-O", "-parse-as-library", "-swift-version", "6", *flags,
         *swift, HERE / programm, "-o", tool], check=True)
    print(sha, flush=True)
    run([tool, ort], check=True)


if __name__ == "__main__":
    with TemporaryDirectory(prefix="lernreise-") as d:
        probe(Path(d), ALT)
        probe(Path(d), NEU)
    with TemporaryDirectory(prefix="vertiefung-") as d:
        probe(Path(d), ALT)
        probe(Path(d), VERTIEFUNG)
    with TemporaryDirectory(prefix="kartenwechsel-") as d:
        probe(Path(d), VERTIEFUNG, VERTIEFUNG, "Kartenwechsel.swift")
        probe(Path(d), PRAEZISE, VERTIEFUNG, "Kartenwechsel.swift")
