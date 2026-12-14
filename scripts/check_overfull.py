#!/usr/bin/env python3
r"""check_overfull.py — fail the build when the thesis log reports an overfull box.

WHY. LaTeX does not fail on an overfull box: it writes "Overfull \hbox (12.3pt too wide)"
to the log and ships the PDF with text running into the margin, or with the last rows of
an [H] table off the bottom of the page and not in the PDF at all. Nothing errors, so
the defect is read past as "pre-existing" until an examiner finds it. This script makes
`make` fail instead, so a green build means no page overruns a margin.

WHAT COUNTS. Every "Overfull \hbox" and "Overfull \vbox" line, whatever its size:
0.1pt is not waved through. Underfull boxes are not overflow and are not reported.
A log that cannot be read is NOT CHECKED and fails too: a guard must never go green
on nothing it read.

    python3 scripts/check_overfull.py                 # .build/main.log, else main.log
    python3 scripts/check_overfull.py path/to/x.log   # an explicit log

Exit 0: log read, none overfull. 1: an overfull box. 2: the log could not be read.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CANDIDATES = [ROOT / ".build" / "main.log", ROOT / "main.log"]
OVERFULL = re.compile(r"^Overfull \\([hv])box \(([0-9.]+)pt too (?:wide|high)\)(.*)$", re.M)
# A float taller than the text block runs into the bottom margin; LaTeX only warns (9 Nov 2026:
# Tables 2.1 and 4.3 had done so unnoticed), so it fails here like an overfull box.
FLOAT_TOO_LARGE = re.compile(r"^LaTeX Warning: Float too large for page by ([0-9.]+)pt on input line (\d+)", re.M)


def find_log(argv: list[str]) -> Path | None:
    if len(argv) > 1:
        return Path(argv[1])
    # Prefer the newest of the known locations, so a stale root-level log from an
    # earlier plain `latexmk` run cannot shadow the Makefile's .build/ log.
    existing = [p for p in CANDIDATES if p.exists()]
    return max(existing, key=lambda p: p.stat().st_mtime) if existing else None


def main(argv: list[str]) -> int:
    log = find_log(argv)
    if log is None or not log.exists():
        print(f"check_overfull: NOT CHECKED — no log found (looked for {', '.join(str(p) for p in CANDIDATES)})")
        return 2
    text = log.read_text(encoding="latin-1")  # TeX writes the log byte-wise
    found = OVERFULL.findall(text)
    for kind, amount, where in found:
        unit = "wide" if kind == "h" else "high"
        print(f"  ✗ Overfull \\{kind}box ({amount}pt too {unit}) {where.strip()}")
    floats = FLOAT_TOO_LARGE.findall(text)
    for amount, line in floats:
        print(f"  ✗ Float too large for page by {amount}pt (input line {line})")
    found = found + floats
    verdict = "clean" if not found else "OVERFULL — fix at the source"
    print(f"check_overfull: {log.relative_to(ROOT) if log.is_relative_to(ROOT) else log}: {len(found)} overfull box(es) — {verdict}")
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
