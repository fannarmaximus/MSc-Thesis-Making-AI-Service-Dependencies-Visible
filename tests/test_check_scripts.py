"""Unit tests for the build gates. Run: python3 -m unittest discover -s tests"""
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OVERFULL = ROOT / "scripts" / "check_overfull.py"
GLYPHS = ROOT / "scripts" / "check_missing_glyphs.py"
REFERENCES = ROOT / "scripts" / "check_references.py"
GATES = ROOT / "scripts" / "run_gates.py"
PLACEHOLDERS = ROOT / "scripts" / "check_placeholders.py"


def run(script: Path, log: Path | None) -> subprocess.CompletedProcess:
    args = [sys.executable, str(script)] + ([str(log)] if log else [])
    return subprocess.run(args, capture_output=True, text=True)


class GateTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def log(self, text: str) -> Path:
        p = self.dir / "main.log"
        p.write_text(text, encoding="utf-8")
        return p

    def test_overfull_clean(self):
        self.assertEqual(run(OVERFULL, self.log("Underfull \\hbox (badness 10000) in paragraph\nfine\n")).returncode, 0)

    def test_overfull_hbox_fails_even_when_tiny(self):
        r = run(OVERFULL, self.log("Overfull \\hbox (0.1pt too wide) in paragraph at lines 9--13\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("0.1pt", r.stdout)

    def test_overfull_vbox_fails(self):
        self.assertEqual(run(OVERFULL, self.log("Overfull \\vbox (881.0pt too high) has occurred while \\output is active\n")).returncode, 1)

    def test_float_too_large_fails(self):
        r = run(OVERFULL, self.log("LaTeX Warning: Float too large for page by 26.6205pt on input line 189.\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("26.6205pt", r.stdout)

    def test_overfull_missing_log_is_not_checked(self):
        self.assertEqual(run(OVERFULL, self.dir / "nope.log").returncode, 2)

    def test_glyphs_clean(self):
        self.assertEqual(run(GLYPHS, self.log("Package microtype Warning: something\n")).returncode, 0)

    def test_glyphs_missing_character_fails(self):
        r = run(GLYPHS, self.log("Missing character: There is no ☐ (U+2610) in font TeXGyreTermes!\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("U+2610", r.stdout)

    def test_glyphs_missing_log_is_not_checked(self):
        self.assertEqual(run(GLYPHS, self.dir / "nope.log").returncode, 2)

    def test_glyphs_substituted_font_shape_fails(self):
        r = run(GLYPHS, self.log("LaTeX Font Warning: Font shape `TU/TeXGyreTermesMath(1)/b/n' undefined\n"
                                 "(Font)              using `TU/TeXGyreTermesMath(1)/m/n' instead on input line 12.\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("TeXGyreTermesMath(1)/b/n", r.stdout)

    def test_references_clean(self):
        self.assertEqual(run(REFERENCES, self.log("LaTeX Warning: Label(s) may have changed.\n")).returncode, 0)

    def test_references_undefined_ref_fails(self):
        r = run(REFERENCES, self.log("LaTeX Warning: Reference `fig:x' on page 3 undefined on input line 18.\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("fig:x", r.stdout)

    def test_references_missing_citation_and_entry_fail(self):
        r = run(REFERENCES, self.log(
            "Package biblatex Warning: The following entry could not be found\n"
            "(biblatex)                in the database:\n(biblatex)                Key2020\n"
            "LaTeX Warning: Citation 'Key2020' on page 6 undefined on input line 18.\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("Key2020", r.stdout)

    def test_references_cleveref_without_a_name_fails(self):
        r = run(REFERENCES, self.log("LaTeX Warning: cref reference format for label type `lstlisting' undefined on i\nnput line 52.\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("lstlisting", r.stdout)

    def test_references_summary_line_alone_fails(self):
        self.assertEqual(run(REFERENCES, self.log("LaTeX Warning: There were undefined references.\n")).returncode, 1)

    def test_references_missing_log_is_not_checked(self):
        self.assertEqual(run(REFERENCES, self.dir / "nope.log").returncode, 2)

    def test_run_gates_clean(self):
        r = run(GATES, self.log("nothing to report\n"))
        self.assertEqual(r.returncode, 0)
        self.assertEqual(r.stdout.count("clean"), 3)
        self.assertIn("0 substituted font shape(s)", r.stdout)

    def test_run_gates_fails_when_any_gate_fails(self):
        r = run(GATES, self.log("Missing character: There is no ☐ (U+2610) in font TeXGyreTermes!\n"))
        self.assertEqual(r.returncode, 1)
        self.assertIn("U+2610", r.stdout)

    def test_run_gates_lists_every_log_gate(self):
        sys.path.insert(0, str(ROOT / "scripts"))
        import run_gates
        log_gates = {"check_overfull.py", "check_missing_glyphs.py", "check_references.py"}
        self.assertEqual(set(run_gates.GATES), log_gates)
        for gate in run_gates.GATES:
            self.assertTrue((ROOT / "scripts" / gate).exists(), gate)


class PlaceholderTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)
        (self.dir / "chapters").mkdir()

    def tearDown(self):
        self.tmp.cleanup()

    def check(self, text: str) -> subprocess.CompletedProcess:
        (self.dir / "chapters" / "c.tex").write_text(text, encoding="utf-8")
        return subprocess.run([sys.executable, str(PLACEHOLDERS), str(self.dir)], capture_output=True, text=True)

    def test_clean_chapter_passes(self):
        self.assertEqual(self.check("A finished paragraph.\n").returncode, 0)

    def test_todo_is_reported_with_location(self):
        r = self.check("Text.\n\\todo{write this}\n")
        self.assertEqual(r.returncode, 1)
        self.assertIn("chapters/c.tex:2", r.stdout)

    def test_placeholder_text_is_reported(self):
        self.assertEqual(self.check("Written by Your Name.\n").returncode, 1)

    def test_optional_page_note_is_reported(self):
        r = self.check("\\RUoptionalpage{preface}\nThe preface.\n")
        self.assertEqual(r.returncode, 1)
        self.assertIn("chapters/c.tex:1", r.stdout)

    def test_commented_out_todo_is_ignored(self):
        self.assertEqual(self.check("% \\todo{old note}\nDone.\n").returncode, 0)

    def test_checker_runs_on_the_tree(self):
        # The template shipped with placeholders; a finished thesis has none, so the real tree
        # may report either. Detection itself is covered by the fixture tests above.
        r = subprocess.run([sys.executable, str(PLACEHOLDERS)], capture_output=True, text=True)
        self.assertIn(r.returncode, (0, 1))
        self.assertIn("check_placeholders:", r.stdout)


if __name__ == "__main__":
    unittest.main()
