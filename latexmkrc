# =============================================================================
# latexmkrc — latexmk configuration (LuaLaTeX + Biber)
# =============================================================================
# Named without a leading dot on purpose: Overleaf only reads a file called
# exactly `latexmkrc` at the project root, and latexmk accepts either name.
#
# Usage:    latexmk          (builds main.pdf; `make` adds the quality gates)
#           latexmk -c       (remove auxiliary files)
#           latexmk -C       (remove all generated files, including the PDF)

@default_files = ('main.tex');

# LuaLaTeX, never pdfLaTeX: the template loads OpenType fonts with fontspec.
# A LaTeX error stops the build, so a PDF is never produced from a broken source.
$pdf_mode = 4;                                   # 4 = PDF via lualatex
$lualatex = 'lualatex -interaction=nonstopmode -halt-on-error -synctex=1 %O %S';
# Overleaf passes its compiler setting on the command line; if that is still
# pdfLaTeX, latexmk runs $pdflatex, so that runs LuaLaTeX as well.
$pdflatex = $lualatex;

# Biber for the bibliography; `latexmk -c` also removes the .bbl.
$bibtex_use = 2;

# Files this template generates that latexmk does not clean by itself:
# the list of open \todo items (.tdo) and SyncTeX data.
$clean_ext = 'tdo synctex.gz';

$max_repeat = 5;
