#!/usr/bin/env python3
r"""check_lint.py — run chktex on every LaTeX source of the template; fail on any report.

chktex reads the project settings in chktexrc on top of its defaults. A report that is
a false positive is suppressed on its own line with "% chktex <n> (reason)". A check is
switched off for the whole project in chktexrc only when one of the template's own
conventions makes it wrong, with the reason written there.

    python3 scripts/check_lint.py           # exit 0 when chktex reports nothing
"""
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCES = ["main.tex", "ruthesis.cls", "rulogo.sty", "thesislayout.sty", "preamble", "frontmatter", "chapters", "appendices"]


def files() -> list[str]:
    out = []
    for s in SOURCES:
        p = ROOT / s
        out += [str(f.relative_to(ROOT)) for f in sorted(p.glob("*.tex"))] if p.is_dir() else [s]
    return out


def main() -> int:
    if shutil.which("chktex") is None:
        print("check_lint: chktex is not installed (it ships with TeX Live and MacTeX)")
        return 1
    # One chktex run per file: run on several files at once, chktex can name the wrong
    # file for an end-of-file check. -I0: do not follow \input; -v0: one line per report.
    reports = []
    for f in files():
        res = subprocess.run(["chktex", "-q", "-I0", "-v0", "-l", "chktexrc", f],
                             cwd=ROOT, capture_output=True, text=True)
        reports += [l for l in res.stdout.splitlines() if l.strip()]
    if reports:
        print("\n".join(reports))
        print(f"check_lint: {len(reports)} chktex report(s); fix them, or suppress a false positive "
              f"on its line with '% chktex <n> (reason)'")
        return 1
    print(f"check_lint: {len(files())} files, 0 chktex reports — clean")
    return 0


if __name__ == "__main__":
    sys.exit(main())
