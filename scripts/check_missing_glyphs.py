#!/usr/bin/env python3
r"""check_missing_glyphs.py — fail the build when the font cannot show what was written.

WHY. LuaLaTeX does not fail on a character its font cannot render. It writes

    Missing character: There is no ☐ (U+2610) in font ...

to the log and puts a hollow box (or nothing) in the PDF. The build "succeeds" and the
defect ships unless a human reads the log. Coverage is declared centrally in
preamble/packages.tex (\newunicodechar), so the fix for a new character is one line.

The same goes for a font shape the font does not have:

    LaTeX Font Warning: Font shape `TU/TeXGyreTermesMath(1)/b/n' undefined

means LaTeX printed another shape instead (a bold symbol came out regular). That fails
too.

    python3 scripts/check_missing_glyphs.py                 # .build/main.log, else main.log
    python3 scripts/check_missing_glyphs.py path/to/x.log   # an explicit log

Exit 0: nothing missing or substituted. 1: at least one. 2: the log could not be read.
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CANDIDATES = [ROOT / ".build" / "main.log", ROOT / "main.log"]
PATTERN = re.compile(r"Missing character: There is no (.+?) \((U\+[0-9A-Fa-f]+)\)")
SUBSTITUTED = re.compile(r"^LaTeX Font Warning: Font shape `([^']+)' undefined", re.M)


def find_log(argv: list[str]) -> Path | None:
    if len(argv) > 1:
        return Path(argv[1])
    existing = [p for p in CANDIDATES if p.exists()]
    return max(existing, key=lambda p: p.stat().st_mtime) if existing else None


def main(argv: list[str]) -> int:
    log = find_log(argv)
    if log is None or not log.exists():
        print(f"check_missing_glyphs: NOT CHECKED — no log found (looked for {', '.join(str(p) for p in CANDIDATES)})")
        return 2
    text = log.read_text(encoding="utf-8", errors="replace")
    chars = Counter(PATTERN.findall(text))
    shapes = Counter(SUBSTITUTED.findall(text))
    for (ch, code), n in chars.most_common():
        print(f"  ✗ {ch} ({code}) has no glyph in the font and renders as a hollow box — "
              f"{n} occurrence(s). Add a \\newunicodechar mapping in preamble/packages.tex")
    for shape, n in shapes.most_common():
        print(f"  ✗ font shape {shape} does not exist; LaTeX printed another shape instead — "
              f"{n} occurrence(s). A bold math symbol is \\symbf{{...}} or \\symbfit{{...}}")
    bad = sum(chars.values()) + sum(shapes.values())
    verdict = "clean" if not bad else "MISSING GLYPHS"
    print(f"check_missing_glyphs: {sum(chars.values())} missing character(s), "
          f"{sum(shapes.values())} substituted font shape(s) — {verdict}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
