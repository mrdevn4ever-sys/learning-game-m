"""Offener Vergleich mit drei separat erstellten Reihen und der ersten Wortkritik."""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
CHECKS = {
    "haus-zahlen.json": "8732ecae1a83d152ee70641b621c21b603c1948396f0dee00f00f8225827dce0",
    "haus-masse.json": "4c2e12bb7aaf4ae234376df3f8f20b56d2ff2e9f28ada8ab9e175741e06e5025",
    "haus-woerter-zweite.json": "9ec50ded72920f89f45d6b55a80d52ce5ede4e9fa1d5c84b9c2972d88532465a",
    "haus-woerter-erste.json": "d5e7147353710421878fe175156400093216ccd34ea282ad4101c385360436ce",
}


def sources():
    rows = []
    for filename, expected in CHECKS.items():
        data = (HERE / filename).read_bytes()
        if hashlib.sha256(data).hexdigest() != expected:
            raise ValueError(f"Abweichende Referenz in {filename}")
        rows.append(json.loads(data))
    first, second = rows[3], rows[2]
    if len(first) != 28 or len(second) != 28 or sum(bool(c["einwand"]) for c in first) != 4:
        raise ValueError("Die erste Wortprüfung ist unvollständig.")
    if {c["soll"] for c in first} != {c["soll"] for c in second} or any(c["einwand"] for c in second):
        raise ValueError("Die beiden Prüfungen der Alternativen weichen voneinander ab.")
    return rows[:3]


def compile_probe(directory: Path, scratch: Path | None) -> Path:
    cmd = ["swift", "build", "--package-path", str(ROOT / "produkt" / "Packages")]
    if scratch is not None:
        cmd.extend(["--scratch-path", str(scratch.resolve())])
    subprocess.run(cmd + ["--target", "TaskEngine", "--jobs", "4"], check=True)
    path = Path(subprocess.check_output(cmd + ["--show-bin-path"], text=True).strip())
    objects = []
    for module in ("TaskEngine", "CoreDomain", "ObservationLog"):
        folder = path / (module + ".build")
        # Ausschliesslich Objektdateien aus der aktuellen SwiftPM-Quellliste.
        for source in (folder / "sources").read_text().splitlines():
            item = folder / (Path(source).name + ".o")
            if not item.is_file():
                raise FileNotFoundError(item)
            objects.append(str(item))
    program = directory / "Hausaufgabenprobe"
    subprocess.run(["swiftc", "-swift-version", "6", "-warnings-as-errors",
                    "-I", str(path / "Modules"), str(HERE / "Hausaufgabenprobe.swift"),
                    *objects, "-o", str(program)], check=True)
    return program


def mutations(rows):
    numbers, measures, words = rows
    for index, samples, key, value, reason in [
        (0, numbers, "soll", numbers[0]["soll"] + 2, "Zahl oder Gegenprobe"),
        (1, measures, "soll", "3", "Wert oder Gegenprobe"),
        (2, words, "soll", "Unsinn", "Zuordnung"),
        (2, words, "einwand", "offen", "Redaktionelle Einwände"),
    ]:
        altered = copy.deepcopy(rows)
        altered[index][0][key] = value
        yield altered, reason
    altered = copy.deepcopy(rows)
    day = next(x for x in altered[1] if x["art"] == "ankunft")
    day["morgen"] = not day["morgen"]
    yield altered, "Tag ankunft"
    altered = copy.deepcopy(rows)
    div = next(x for x in altered[0] if "÷" in x["aufgabe"])
    div["rest"] += 1
    yield altered, "Rest "
    altered = copy.deepcopy(rows)
    altered[1][-1] = altered[1][0]
    yield altered, "dauer 00:00"
    altered = copy.deepcopy(rows)
    altered[2].pop()
    yield altered, "Anzahl Wortfälle"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scratch-path", type=Path)
    args = parser.parse_args()
    rows = sources()
    with tempfile.TemporaryDirectory() as directory:
        folder = Path(directory)
        program = compile_probe(folder, args.scratch_path)
        files = [folder / f"probe-{n}.json" for n in range(3)]
        def probe(records):
            for item, original in zip(files, records, strict=True):
                item.write_text(json.dumps(original, ensure_ascii=False))
            return subprocess.run([str(program), *map(str, files)], text=True, capture_output=True)
        base = probe(rows)
        if base.returncode:
            raise RuntimeError(base.stdout + base.stderr)
        print(base.stdout, end="")
        count = 0
        for altered, reason in mutations(rows):
            result = probe(altered)
            if result.returncode != 1 or "Hausaufgabenprobe fehlgeschlagen" not in result.stdout or reason not in result.stdout:
                raise RuntimeError(f"Falsche Reaktion auf {reason}\n" + result.stdout + result.stderr)
            count += 1
        print(f"{count} veränderte Eingabereihen am erwarteten Prüfpunkt erkannt.")


if __name__ == "__main__":
    main()
