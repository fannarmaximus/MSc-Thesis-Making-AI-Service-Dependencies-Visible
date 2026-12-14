# =============================================================================
# Makefile — the thesis, on the RU APA7 Thesis Template (LuaLaTeX + Biber via latexmk)
# =============================================================================
#
#   make            build the thesis PDF, Hermannsson_MSc_Making-AI-Service-Dependencies-Visible.pdf,
#                   then run the quality gates (overfull boxes, missing glyphs,
#                   unresolved references and citations)
#   make pdf        build only
#   make check      run the quality gates against the last build's log
#   make lint       chktex on every LaTeX source (settings in chktexrc); fails on any report
#   make unit       unit tests for the scripts and the source structure
#   make test       lint and unit tests
#   make presubmit  list \todo items and placeholder text left in the thesis
#   make clean      remove auxiliary files (keep the PDFs)
#   make distclean  remove .build/ (the thesis PDF is tracked and stays)
#
# latexmk writes main.pdf and its intermediates (.aux, .log, .bbl, ...) to .build/
# (gitignored); the Makefile copies main.pdf to the thesis PDF at the repo root, so the
# root holds one PDF under the thesis's own name. Plain `latexmk` still works (it reads
# latexmkrc) and leaves main.pdf and the intermediates beside the sources; the check
# scripts read whichever log is newer.
#
# -interaction=nonstopmode -halt-on-error: a LaTeX error fails the build instead of
# leaving lualatex waiting at its `?` prompt — and -halt-on-error means a PDF is never
# produced from a broken source.

LATEXMK = latexmk -interaction=nonstopmode -halt-on-error -aux-directory=.build -outdir=.build
THESIS_PDF = Hermannsson_MSc_Making-AI-Service-Dependencies-Visible.pdf

.PHONY: all pdf check lint unit test presubmit clean distclean

# The gates read the log the build writes, so targets run one after another even
# under `make -j`.
.NOTPARALLEL:

all: pdf check

pdf:
	$(LATEXMK) main.tex
	cp .build/main.pdf $(THESIS_PDF)

check:
	python3 scripts/run_gates.py

lint:
	python3 scripts/check_lint.py

unit:
	python3 -m unittest discover -s tests

test: lint unit

presubmit:
	python3 scripts/check_placeholders.py

clean:
	$(LATEXMK) -c main.tex

distclean:
	$(LATEXMK) -C main.tex
	rm -rf .build
