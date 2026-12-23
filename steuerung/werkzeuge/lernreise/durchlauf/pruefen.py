"""Offene Serienprobe aus einem festen Produkt-Commit und temporären Heften."""
from pathlib import Path
from subprocess import check_output, run
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
REV = "3f7c3a892f2c9d4072d3edacf01415617c6cec0c"
SOURCES = ("Lernreise", "ReiseKarten", "ReiseMathe", "Reisebericht", "Reisekarte",
           "Reisespeicher", "ReiseVertiefung", "NeueVertiefung")


def main():
    with TemporaryDirectory(prefix="chnobel-durchlauf-") as work:
        work = Path(work)
        sources = []
        for name in SOURCES:
            path = work / (name + ".swift")
            path.write_bytes(check_output(
                ["git", "--no-replace-objects", "show",
                 f"{REV}:produkt/Packages/Sources/TaskEngine/{path.name}"], cwd=ROOT))
            sources.append(path)
        tool = work / "probe"
        run(["swiftc", "-O", "-parse-as-library", "-swift-version", "6",
             "-strict-concurrency=complete", "-warnings-as-errors", *sources,
             HERE / "Runden.swift", "-o", tool], check=True)
        print("Produktstand", REV, flush=True)
        run([tool], check=True)


if __name__ == "__main__":
    main()
