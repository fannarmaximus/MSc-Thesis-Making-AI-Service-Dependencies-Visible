#!/usr/bin/env python3
r"""run_gates.py — run every quality gate on one LaTeX log. The one list of the gates.

`make check` and CI call this script, so a new gate is
added here and nowhere else.

    python3 scripts/run_gates.py                 # .build/main.log, else main.log
    python3 scripts/run_gates.py path/to/x.log   # an explicit log

Exit 0 when every gate passes; otherwise the highest exit code of the gates that
failed (1: a defect in the thesis, 2: the log could not be read).
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
GATES = ["check_overfull.py", "check_missing_glyphs.py", "check_references.py"]


def main(argv: list[str]) -> int:
    worst = 0
    for gate in GATES:
        res = subprocess.run([sys.executable, str(HERE / gate), *argv[1:2]], capture_output=True, text=True)
        sys.stdout.write(res.stdout)
        sys.stderr.write(res.stderr)
        worst = max(worst, res.returncode)
    return worst


if __name__ == "__main__":
    sys.exit(main(sys.argv))
