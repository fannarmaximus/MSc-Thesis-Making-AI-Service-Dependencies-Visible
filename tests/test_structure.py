"""Structural rules for the template's LaTeX sources. Run: python3 -m unittest discover -s tests

The template's code lives in ruthesis.cls; the student's settings and own definitions in
preamble/; main.tex is the outline of the document; the page, chapter and appendix files
hold content. Every front-matter page is read through \\RUfrontpage or \\RUlistpage,
which read it inside a group: a page that sets \\singlespacing or \\parskip once
leaked those settings into the whole thesis.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTENT_DIRS = ("frontmatter", "chapters", "appendices")
# Switches this thesis adds to config.tex; the template class has no default for them.
THESIS_SWITCHES = {"estate"}

# Commands that create a definition, load a package or open LaTeX internals. A content
# file may still \renewcommand an existing hook such as \RUperson: it is read in a group.
DEFINITION = re.compile(
    r"\\(newcommand|providecommand|DeclareRobustCommand|NewDocumentCommand|"
    r"RenewDocumentCommand|ProvideDocumentCommand|newenvironment|NewDocumentEnvironment|"
    r"newlength|newcounter|newif|newsavebox|def|gdef|edef|xdef|let|"
    r"usepackage|RequirePackage|makeatletter|makeatother)(?![A-Za-z])")


def code(path: Path) -> str:
    """The file without comments (a % not preceded by a backslash starts a comment)."""
    lines = path.read_text(encoding="utf-8").splitlines()
    return "\n".join(re.split(r"(?<!\\)%", line, maxsplit=1)[0] for line in lines)


def body(path: Path) -> str:
    text = code(path)
    return text[text.index(r"\begin{document}"):]


class StructureTests(unittest.TestCase):
    def test_content_files_define_nothing(self):
        for d in CONTENT_DIRS:
            for f in sorted((ROOT / d).glob("*.tex")):
                with self.subTest(file=f"{d}/{f.name}"):
                    found = DEFINITION.findall(code(f))
                    self.assertEqual(found, [], f"{d}/{f.name}: move these to preamble/: {found}")

    def test_main_body_defines_nothing(self):
        found = DEFINITION.findall(body(ROOT / "main.tex"))
        self.assertEqual(found, [], f"main.tex after \\begin{{document}}: move these to preamble/: {found}")

    def test_main_preamble_only_loads_files(self):
        text = code(ROOT / "main.tex")
        preamble = text[:text.index(r"\begin{document}")]
        commands = set(re.findall(r"\\([A-Za-z]+)", preamble))
        self.assertEqual(commands - {"input", "documentclass"}, set(),
                         "main.tex's preamble should only \\input preamble files")

    def test_frontmatter_pages_are_read_in_a_group(self):
        text = body(ROOT / "main.tex")
        for line in text.splitlines():
            if r"\input{frontmatter/" in line:
                with self.subTest(line=line.strip()):
                    self.assertIn(r"\RUlistpage", line,
                                  "read a front-matter page with \\RUfrontpage or \\RUlistpage, not \\input")
        for page in sorted((ROOT / "frontmatter").glob("*.tex")):
            if page.stem in ("abstract", "abstract_is"):
                continue  # read as \RUabstractfirst/\RUabstractsecond (ruthesis.cls)
            with self.subTest(page=page.name):
                self.assertRegex(text, r"\\RU(frontpage|listpage)\*?(\[[^\]]*\])?\{(\\input\{)?frontmatter/"
                                 + re.escape(page.stem) + r"\}",
                                 f"frontmatter/{page.name} is not read through \\RUfrontpage or \\RUlistpage")

    def test_abstracts_hold_only_text(self):
        for name, lang in (("abstract", "english"), ("abstract_is", "icelandic")):
            with self.subTest(file=name):
                text = code(ROOT / "frontmatter" / f"{name}.tex").strip()
                self.assertTrue(text.startswith(r"\begin{RUabstract}{%s}" % lang), text[:60])
                self.assertTrue(text.endswith(r"\end{RUabstract}"), text[-60:])

    def test_captions_figures_below_tables_above(self):
        # THIS THESIS (author, 8 Nov 2026): the department's layout puts a figure's caption
        # below the figure and a table's caption above the table. Tables that break across
        # pages (xltabular outside a float) keep theirs at the start.
        content = r"\\(includegraphics|includepdf|begin\{(tikzpicture|altfigure|tabular|tabularx|xltabular|longtable|threeparttable)\}|fbox)"
        for d in CONTENT_DIRS:
            for f in sorted((ROOT / d).glob("*.tex")):
                text = code(f)
                for env in re.finditer(r"\\begin\{(figure|table)\}(.*?)\\end\{\1\}", text, re.S):
                    body = env.group(2)
                    cap, first = body.find(r"\caption"), re.search(content, body)
                    if cap < 0 or not first:
                        continue
                    with self.subTest(file=f"{d}/{f.name}", env=env.group(1), at=text[:env.start()].count("\n") + 1):
                        if env.group(1) == "figure":
                            self.assertGreater(cap, first.start(), "put a figure's \\caption below the figure")
                        else:
                            self.assertLess(cap, first.start(), "put a table's \\caption above the table")

    def test_every_switch_has_a_default_in_the_class(self):
        # An older or trimmed config.tex must still build: the class gives every switch
        # in config.tex a default (\\ru@switch for \\newif switches, \\providecommand for values).
        # THESIS_SWITCHES are this thesis's own (not the template's) and live in config.tex only.
        config = code(ROOT / "preamble" / "config.tex")
        cls = code(ROOT / "ruthesis.cls")
        for name in sorted(set(re.findall(r"\\newif\\ifRU([A-Za-z]+)", config)) - THESIS_SWITCHES):
            with self.subTest(switch=name):
                self.assertTrue("\\ru@switch{%s}" % name in cls, f"ruthesis.cls has no \\ru@switch{{{name}}}{{...}} default")
        for name in re.findall(r"\\newcommand\{\\(RU[A-Za-z]+)\}", config):
            with self.subTest(value=name):
                self.assertTrue("\\providecommand{\\%s}" % name in cls, f"ruthesis.cls has no \\providecommand{{\\{name}}} default")

    def test_referenced_files_exist_with_exact_case(self):
        # Overleaf compiles on Linux, where file names are case-sensitive; macOS is not,
        # so a reference that differs in case from the file builds locally and fails there.
        refs = re.compile(r"\\(input|include|includegraphics|includepdf|lstinputlisting|addbibresource)"
                          r"(?:\[[^\]]*\])?\{([^}#\\]+)\}")
        exts = {"input": [".tex", ""], "include": [".tex"], "includegraphics": ["", ".pdf", ".png", ".jpg", ".jpeg"],
                "includepdf": ["", ".pdf"], "lstinputlisting": [""], "addbibresource": [""]}

        def exists_exact(rel: str) -> bool:
            here = ROOT
            for part in Path(rel).parts:
                if part not in {e.name for e in here.iterdir()} if here.is_dir() else set():
                    return False
                here = here / part
            return here.is_file()

        sources = [ROOT / "main.tex", *sorted((ROOT / "preamble").glob("*.tex"))]
        sources += [f for d in CONTENT_DIRS for f in sorted((ROOT / d).glob("*.tex"))]
        for f in sources:
            for cmd, target in refs.findall(code(f)):
                bases = [target] + ([f"figures/{target}"] if cmd == "includegraphics" else [])
                with self.subTest(file=f.name, ref=target):
                    self.assertTrue(any(exists_exact(b + e) for b in bases for e in exts[cmd]),
                                    f"{f.name}: no file matching {target!r} with exactly that case")

    def test_main_uses_the_class(self):
        text = code(ROOT / "main.tex")
        self.assertRegex(text, r"\\input\{preamble/config\}\s*\\documentclass(\[[^\]]*\])?\{ruthesis\}",
                         "main.tex must read preamble/config.tex, then \\documentclass{ruthesis}")
        self.assertIn(r"\ProvidesClass{ruthesis}", code(ROOT / "ruthesis.cls"))

    def test_internals_only_in_the_class(self):
        # LaTeX internals (@-commands) belong in ruthesis.cls, where no \makeatletter is needed.
        for f in [ROOT / "main.tex", *sorted((ROOT / "preamble").glob("*.tex"))]:
            with self.subTest(file=f.name):
                self.assertNotRegex(code(f), r"\\makeat(letter|other)",
                                    f"{f.name}: move code that needs \\makeatletter into ruthesis.cls")
        self.assertNotRegex(code(ROOT / "ruthesis.cls"), r"\\makeat(letter|other)")


if __name__ == "__main__":
    unittest.main()
