#!/usr/bin/env python3
r"""check_placeholders.py — list unfinished items before submission.

Finds \todo{...}, \fixme{...}, \draftnote{...}, \lipsum and the template's
placeholder text ("Your Name", "Month Year", "Supervisor Name", ...) in the .tex
files a thesis is built from. The template itself is full of these by design, so
this is not part of `make`; run it before submitting.

    python3 scripts/check_placeholders.py            # the repository
    python3 scripts/check_placeholders.py DIR        # another directory

Exit 0: nothing found. 1: unfinished items, listed as file:line.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCAN = ["main.tex", "preamble/metadata.tex", "frontmatter", "chapters", "appendices"]
MARKERS = re.compile(r"\\(todo|fixme|draftnote|RUoptionalpage)\{|\\lipsum\b")
PLACEHOLDERS = [
    "Your Name", "Month Year", "YYYY", "Mánuður Ár", "Supervisor Name", "Co-Supervisor Name",
    "Examiner Name", "Title of the Thesis", "Titill ritgerðarinnar", "Short Title of the Thesis",
    "keyword 1", "lykilorð 1", "0000-0000-0000-0000", "student@ru.is",
    "Department of XXX", "Name of Program",
]


def files(base: Path) -> list[Path]:
    out: list[Path] = []
    for item in SCAN:
        p = base / item
        if p.is_file():
            out.append(p)
        elif p.is_dir():
            out.extend(sorted(p.rglob("*.tex")))
    return out


def scan(base: Path) -> list[str]:
    found = []
    for path in files(base):
        for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
            code = line.split("%", 1)[0] if not line.lstrip().startswith("%") else ""
            if not code.strip():
                continue
            hits = [m.group(0) for m in MARKERS.finditer(code)] + [p for p in PLACEHOLDERS if p in code]
            if hits:
                rel = path.relative_to(base)
                found.append(f"{rel}:{n}: {', '.join(hits)}")
    return found


def main(argv: list[str]) -> int:
    base = Path(argv[1]).resolve() if len(argv) > 1 else ROOT
    found = scan(base)
    for f in found:
        print(f"  ✗ {f}")
    print(f"check_placeholders: {len(found)} unfinished item(s)" + (" — clean" if not found else ""))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
