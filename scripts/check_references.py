#!/usr/bin/env python3
r"""check_references.py — fail the build when a reference or citation did not resolve.

WHY. LaTeX does not fail on an unresolved \ref, \cref or citation: it prints "??" or
the bare citation key in the PDF and writes a warning to the log, and the build goes
green. A thesis that says "see Table ??" or "(NoSuchKey2020)" ships unless someone
reads the log. This script makes `make` fail instead.

WHAT COUNTS, in the log of the final LaTeX run:
  - LaTeX's "Reference `x' on page n undefined" and "There were undefined references"
  - "Citation `x' on page n undefined" (biblatex and LaTeX)
  - biblatex's "The following entry could not be found in the database: x"
  - cleveref's "cref reference format for label type `x' undefined" ("?? 1" in the PDF)
A log that cannot be read is NOT CHECKED and fails too: a guard must never go green
on nothing it read.

    python3 scripts/check_references.py                 # .build/main.log, else main.log
    python3 scripts/check_references.py path/to/x.log   # an explicit log

Exit 0: log read, all resolved. 1: something unresolved. 2: the log could not be read.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CANDIDATES = [ROOT / ".build" / "main.log", ROOT / "main.log"]
CHECKS = [
    ("undefined reference", re.compile(r"^LaTeX Warning: Reference [`']([^']*)' on page \S+ undefined", re.M)),
    ("undefined citation", re.compile(r"^(?:LaTeX|Package \w+) Warning: Citation [`']([^']*)' on page \S+ undefined", re.M)),
    ("bibliography entry not found", re.compile(
        r"^Package biblatex Warning: The following entry could not be found\n\(biblatex\)\s+in the database:\n\(biblatex\)\s+(\S+)", re.M)),
    ("no cleveref name for label type", re.compile(r"^LaTeX Warning: cref reference format for label type [`']([^']*)' undefined", re.M)),
]
SUMMARY = re.compile(r"^LaTeX Warning: There were undefined references", re.M)


def find_log(argv: list[str]) -> Path | None:
    if len(argv) > 1:
        return Path(argv[1])
    existing = [p for p in CANDIDATES if p.exists()]
    return max(existing, key=lambda p: p.stat().st_mtime) if existing else None


def main(argv: list[str]) -> int:
    log = find_log(argv)
    if log is None or not log.exists():
        print(f"check_references: NOT CHECKED — no log found (looked for {', '.join(str(p) for p in CANDIDATES)})")
        return 2
    text = log.read_text(encoding="latin-1")  # TeX writes the log byte-wise
    found = [(what, key) for what, rx in CHECKS for key in rx.findall(text)]
    for what, key in sorted(set(found)):
        print(f"  ✗ {what}: {key}")
    if SUMMARY.search(text) and not found:
        found.append(("undefined references", "(see the log)"))
        print("  ✗ LaTeX reports undefined references; search the log for 'undefined'")
    verdict = "clean" if not found else "UNRESOLVED — fix the label, key or .bib entry"
    print(f"check_references: {log.relative_to(ROOT) if log.is_relative_to(ROOT) else log}: "
          f"{len(set(found))} unresolved — {verdict}")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
