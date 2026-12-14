% =============================================================================
% ruthesis.cls — RU APA7 Thesis Template: the document class
% =============================================================================
% Reykjavik University thesis, dissertation or project report on top of the apa7
% class (Daniel A. Weiss, CTAN), for LuaLaTeX + Biber. Everything the template
% does is here; what a student writes or chooses is in preamble/ and the content
% folders:
%   preamble/config.tex    switches (language, document type, paper, optional
%                          pages), read by main.tex BEFORE \documentclass
%   preamble/metadata.tex  names, titles, dates; overrides of the labels below
%   preamble/packages.tex  the student's own packages, fonts and .bib files
%   preamble/macros.tex    the student's own commands
% Not official Reykjavik University material. MIT License: see LICENSE.
% =============================================================================
\NeedsTeXFormat{LaTeX2e}[2023-06-01] % chktex 8 (a date, written with hyphens)
\ProvidesClass{ruthesis}[2026/11/07 RU APA7 Thesis Template]

% Any option given to \documentclass{ruthesis} goes on to apa7.
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{apa7}}
\ProcessOptions\relax

\RequirePackage{etoolbox}

% =============================================================================
% Switches from preamble/config.tex: defaults, validation, derived switches
% =============================================================================
% main.tex reads preamble/config.tex before \documentclass. A switch that config.tex
% does not define (an older copy, a deleted line) takes the default below, the same
% as in the template's config.tex, so the build never stops on an undefined switch.
\providecommand{\RUlanguage}{english}
\providecommand{\RUdocumentType}{thesis}
\providecommand{\RUpaper}{a4paper}
\providecommand{\RUapamode}{man}
\providecommand{\RUlogo}{tikz}
\providecommand{\RUcoverPDF}{}
\providecommand{\RUspacing}{single}
% \ru@switch{<name>}{<true|false>}: \newif\ifRU<name>, set to the default, unless
% config.tex already made it.
\newcommand*{\ru@switch}[2]{%
  \ifcsdef{ifRU#1}{}{%
    \expandafter\newif\csname ifRU#1\endcsname
    \csname RU#1#2\endcsname}}
\ru@switch{secondabstract}{true}
\ru@switch{signaturepages}{true}
\ru@switch{blankverso}{true}
\ru@switch{dedication}{true}
\ru@switch{acknowledgments}{true}
\ru@switch{preface}{true}
\ru@switch{coi}{true}
\ru@switch{aidisclosure}{true}
\ru@switch{glossary}{true}
\ru@switch{symbols}{true}
\ru@switch{cclicense}{false}
\ru@switch{runninghead}{true}
\ru@switch{apatitlepage}{false}
\ru@switch{todolist}{false}
\ru@switch{numberedheadings}{true}
\ru@switch{chapterbreaks}{true}

% A mistyped value would otherwise fall back silently to a default: stop instead.
% \ru@check{<switch>}{<allowed values>}
\newcommand*{\ru@check}[2]{%
  \def\ru@ok{0}%
  \def\ru@checkone##1{\expandafter\ifdefstring\csname #1\endcsname{##1}{\def\ru@ok{1}}{}}%
  \forcsvlist{\ru@checkone}{#2}%
  \if0\ru@ok
    \ClassError{ruthesis}{In preamble/config.tex, \expandafter\string\csname #1\endcsname\space
      is "\csname #1\endcsname"; allowed values: #2}%
      {Set it to one of the allowed values in preamble/config.tex.}%
  \fi}
\ru@check{RUlanguage}{english,icelandic}
\ru@check{RUdocumentType}{thesis,dissertation,report}
\ru@check{RUpaper}{a4paper,b5paper}
\ru@check{RUapamode}{man,doc}
\ru@check{RUlogo}{tikz,file,none}
\ru@check{RUspacing}{single,double}

\newif\ifRUicelandic     \ifdefstring{\RUlanguage}{icelandic}{\RUicelandictrue}{}
\newif\ifRUdissertation  \ifdefstring{\RUdocumentType}{dissertation}{\RUdissertationtrue}{}
\newif\ifRUreport        \ifdefstring{\RUdocumentType}{report}{\RUreporttrue}{}
\newif\ifRUlogofile      \ifdefstring{\RUlogo}{file}{\RUlogofiletrue}{}
\newif\ifRUlogonone      \ifdefstring{\RUlogo}{none}{\RUlogononetrue}{}

% The plain APA title page must not repeat the title on the next page (which, in
% this template, is the copyright page).
\ifRUapatitlepage\PassOptionsToClass{donotrepeattitle}{apa7}\fi
% Paper size and apa7 mode are apa7 class options, chosen in config.tex.
\PassOptionsToClass{\RUpaper}{apa7}
\PassOptionsToClass{\RUapamode}{apa7}
% apa7 loads hyperref, so hyperref's load-time options are passed before the class.
% apa7 rewrites \footnote, so hyperref's footnote anchors are never written and every
% footnote mark linked to the last page. A footnote sits on its mark's page, so the
% marks are left unlinked.
\PassOptionsToPackage{hyperfootnotes=false}{hyperref}

\LoadClass[12pt,floatsintext]{apa7}

% apa7 sets the whole text \raggedright at class level, which zeroes the paragraph
% indent and makes \\ end the paragraph. The template justifies the text, with APA
% 7's 0.5 in first-line indent (2.24; apa7 sets it only in its own \maketitle, which
% the RU title page replaces). Restore both here, before ragged2e records the
% paragraph settings that its \justifying returns to.
% Line spacing: apa7's manuscript mode double-spaces the text (\@@spacing 1.655);
% \RUspacing single (config.tex), the default, sets it single as RU's official
% LaTeX template does, keeping the running head that manuscript mode provides.
\ifdefstring{\RUspacing}{single}{\def\@@spacing{1}\linespread{1}}{}
\let\\\@normalcr
\leftskip\z@skip
\@rightskip\z@skip
\rightskip\@rightskip
\parfillskip\@flushglue
\setlength{\parindent}{0.5in}

% =============================================================================
% Packages
% =============================================================================
% apa7 already loads, among others: babel, biblatex, geometry, graphicx, tikz,
% hyperref, booktabs, threeparttable, caption, fancyhdr, array, longtable and
% etoolbox. A package that this class's own code uses is still required here by
% name, so each dependency is visible; requiring it again without options does
% nothing. Options for a package apa7 loads are passed before \LoadClass above
% (hyperref) or set with the package's own command (\hypersetup below). The
% student's own packages go in preamble/packages.tex.

% --- Language & Encoding ----------------------------------------------------
% The main language comes from \RUlanguage in preamble/config.tex. Both
% languages are always loaded, so the abstract in the other language, an
% optional second title line and quotations hyphenate correctly
% (\begin{otherlanguage}{icelandic} / \foreignlanguage{american}{...}).
% Requires hyphen-icelandic, which every full TeX Live / MacTeX and Overleaf ship.
\ifRUicelandic
  \RequirePackage[shorthands=off,american,main=icelandic]{babel}
\else
  \RequirePackage[shorthands=off,icelandic,main=american]{babel}
\fi
% shorthands=off: babel's Icelandic " shorthand would otherwise take over the straight
% quote that csquotes turns into curly quotes below, inside any Icelandic text.
\RequirePackage{csquotes}               % Context-sensitive quotation marks
\MakeOuterQuote{"}                  % straight "..." in the text prints as curly quotes

% --- Fonts (LuaLaTeX) -------------------------------------------------------
% apa7 loads fontspec under LuaLaTeX. A student who wants Times New Roman itself
% sets it in preamble/packages.tex.
\RequirePackage{fontspec}
\setmainfont{TeX Gyre Termes}       % Times New Roman equivalent (freely available)
\setsansfont{TeX Gyre Heros}        % Helvetica equivalent for sans-serif text
\setmonofont{TeX Gyre Cursor}       % Courier equivalent for code: Termes, Heros and Cursor are
                                    % one designed set (the free Times, Helvetica, Courier)

% LuaLaTeX drops a character the font lacks SILENTLY into the PDF as a hollow box:
% it warns in the log and nothing fails, so the defect ships unless someone reads
% the log (scripts/check_missing_glyphs.py fails the build on any that slip through).
% Declare text-mode fallbacks for the symbols students commonly paste in.
\RequirePackage{newunicodechar}
\newunicodechar{☐}{{\setlength{\fboxsep}{0pt}\framebox[1.15ex]{\rule{0pt}{1.15ex}}}}
\newunicodechar{☑}{{\setlength{\fboxsep}{0pt}\framebox[1.15ex]{\rule{0pt}{1.15ex}}}}
\newunicodechar{∧}{\ensuremath{\wedge}}
\newunicodechar{∨}{\ensuremath{\vee}}
\newunicodechar{≈}{\ensuremath{\approx}}
\newunicodechar{≠}{\ensuremath{\neq}}
\newunicodechar{⇒}{\ensuremath{\Rightarrow}}
\newunicodechar{⇐}{\ensuremath{\Leftarrow}}
\newunicodechar{↔}{\ensuremath{\leftrightarrow}}
\newunicodechar{→}{\ensuremath{\rightarrow}}
\newunicodechar{←}{\ensuremath{\leftarrow}}
\newunicodechar{≤}{\ensuremath{\leq}}
\newunicodechar{≥}{\ensuremath{\geq}}
\newunicodechar{±}{\ensuremath{\pm}}
\newunicodechar{∈}{\ensuremath{\in}}
\newunicodechar{∅}{\ensuremath{\emptyset}}

% --- Bibliography (APA 7th Edition) -----------------------------------------
\RequirePackage[%
    style=apa,                       % APA 7th edition citation style
    sortcites=true,                  % Sort multiple citations
    sorting=apa,                     % biblatex-apa's own order (APA 7 §9.46–9.47): name, then undated first, year, month, day, title
    backend=biber,                   % Use biber as bibliography processor
    uniquename=false,                % Avoid disambiguation of author names
    uniquelist=minyear               % APA 7 (8.18): name enough authors to tell apart same-year works with different author lists
]{biblatex}
% biblatex-apa appends "-apa" to every loaded babel language's localisation file
% and ships none for Icelandic; icelandic-apa.lbx at the repository root fills the
% gap (APA strings in Icelandic, inheriting biblatex's icelandic.lbx).

% Zotero / Better BibTeX exports carry internal 'annotation' notes. biblatex-apa
% prints that field in the reference list, so clear it at every entry: the notes
% stay in the .bib, never in the submitted PDF.
\AtEveryBibitem{\clearfield{annotation}}
% The reference list is set ragged right, as APA 7 sets it (section 2.23); this also
% stops a long URL stretching the spaces of a justified line.
\renewcommand*{\bibfont}{\normalfont\raggedright}
% Better BibTeX exports Zotero's newspaperArticle/magazineArticle as @article with
% entrysubtype = {newspaper} / {magazine}. biblatex-apa prints an unknown entrysubtype
% as a bracketed descriptor ("[newspaper]"), which APA 7 does not use, and prints the
% full date (year, month day) only for its own subtype "nonacademic". Map them on load.
\DeclareSourcemap{\maps[datatype=bibtex]{%
  \map{\step[fieldsource=entrysubtype, match={newspaper}, replace={nonacademic}]}%
  \map{\step[fieldsource=entrysubtype, match={magazine}, replace={nonacademic}]}}}
% Let long URLs / DOIs in the reference list break across lines (at digits and
% letters) instead of overflowing the margin — the standard biblatex remedy for
% unbreakable hash-style URLs.
\setcounter{biburlnumpenalty}{7000}
\setcounter{biburlucpenalty}{7000}
\setcounter{biburllcpenalty}{7000}
% The skips biblatex puts after a URL's digits and letters default to zero, so a line
% made of a long URL has no stretch and TeX overruns the margin by a fraction of a
% point rather than break earlier. A little stretch/shrink per character fixes it.
\biburlnumskip=0mu plus 1mu minus 0.2mu\relax
\biburlucskip=0mu plus 1mu minus 0.2mu\relax
\biburllcskip=0mu plus 1mu minus 0.2mu\relax

% --- Mathematics -------------------------------------------------------------
\RequirePackage{amsmath}                 % Enhanced math environments
\RequirePackage{mathtools}               % Extensions to amsmath
% The math font matches the text: TeX Gyre Termes Math. Without it every formula,
% and every number siunitx sets (it sets them in math mode), printed in Latin Modern
% beside Termes text. unicode-math also provides the symbols amssymb used to. The
% order (mathtools, then unicode-math) is the one both manuals give; warnings-off
% drops unicode-math's two notices about which of mathtools' brackets and colons
% it keeps.
\RequirePackage[warnings-off={mathtools-colon,mathtools-overbracket}]{unicode-math}
\setmathfont{TeX Gyre Termes Math}
% apa7 loads bm, which does not work with unicode-math: \bm{\beta} stopped the build
% and \boldsymbol printed a non-bold symbol. Both now give unicode-math's bold
% italic; write \symbf{\Sigma} for a bold upright symbol (a matrix).
\AtBeginDocument{%
  \DeclareDocumentCommand{\bm}{m}{\symbfit{#1}}%
  \DeclareDocumentCommand{\boldsymbol}{m}{\symbfit{#1}}}

% --- Tables (booktabs, threeparttable already loaded by apa7) -----------------
\RequirePackage{tabularx}                % Tables with auto-width columns
\RequirePackage{multirow}                % Multi-row table cells
\RequirePackage{longtable}               % Multi-page tables
\RequirePackage{xltabular}               % tabularx columns that break across pages ([H] tabularx
                                     % tables longer than a page run off the bottom silently)
% An uncaptioned longtable (an empty \LTcaptype, as in the glossary) does not step LT@tables,
% the counter that keys each table's stored column widths, so it shares the previous
% table's widths and neither settles. Step it for those tables here.
\AddToHook{env/longtable/begin}{\ifx\LTcaptype\empty\stepcounter{LT@tables}\fi}
\RequirePackage{array}                   % Extended column specifications
% Custom tabularx column types:
%   Y          — ragged-right auto-width column
%   L{<width>} — ragged-right fixed-width column
\newcolumntype{Y}{>{\RaggedRight\arraybackslash}X}
\newcolumntype{L}[1]{>{\RaggedRight\arraybackslash}p{#1}}

% --- Figures & Graphics -----------------------------------------------------
\RequirePackage{graphicx}
\graphicspath{{figures/}}            % Default graphics search path
\RequirePackage{tikz}                    % Diagrams; house style at the end of this class
\RequirePackage{subcaption}              % Sub-figures and sub-captions
\RequirePackage{placeins}                % \FloatBarrier: keep a section's floats inside that section
\RequirePackage{pdfpages}                % \includepdf: embed standalone PDFs (e.g. appendices)
% Accessibility: attach screen-reader alternative text to graphics via an /Alt
% marked-content span. Used by the altfigure environment (below) around TikZ
% figures. Build-safe with apa7 (unlike \DocumentMetadata, whose kernel footnote
% module clashes with apa7's footnote patch).
\RequirePackage{accsupp}

% --- Typography & Micro-typesetting ------------------------------------------
% nopatch=footnote: apa7 redefines footnotes, so microtype's footnote patch cannot
% apply and only produces the warning "Unable to apply patch `footnote'".
\RequirePackage[nopatch=footnote]{microtype}  % Protrusion and expansion for better typography
\RequirePackage{enumitem}                % Customizable list environments
\RequirePackage{setspace}                % Spacing control (beyond apa7 defaults)
\RequirePackage{ragged2e}                % Justification commands (e.g., \justifying)

\RequirePackage{xspace}                  % Space after text macros such as \eg (below)

% --- Acronyms ----------------------------------------------------------------
% \ac{AI} expands to "Artificial Intelligence (AI)" at first use and "AI" after;
% \acp{} plural, \acf{} forced full form, \acs{} short form, \acused{} mark as used.
% The acronym environment in frontmatter/abbreviations.tex both defines the entries
% and typesets the List of Abbreviations. Options worth knowing:
%   printonlyused — the list shows only acronyms the text actually uses (and, with
%                   hyperref, an unused entry would otherwise be a dangling link to a
%                   first use that never happens)
%   withpage      — print the page of first use after each entry
\RequirePackage[printonlyused]{acronym}

% --- RU Thesis Front Matter Packages -----------------------------------------
\RequirePackage{rulogo}         % TikZ drawing of the official RU logo
\RequirePackage{ccicons}                 % Creative Commons icons
\RequirePackage{orcidlink}               % ORCID link icon

% --- Units and numbers --------------------------------------------------------
\RequirePackage{siunitx}                 % \qty{9.81}{\metre\per\second\squared}, \unit{\ohm}, \num{12345.6}
% mode=match: a number in running text or a table cell is set in the text font
% (bold included), one in a formula in the math font.
\sisetup{per-mode=symbol, uncertainty-mode=separate, mode=match}

% --- Code Listings ------------------------------------------------------------
% \begin{lstlisting}[language=Python, caption={...}] ... \end{lstlisting}
\RequirePackage{listings}
\lstset{%
    basicstyle=\ttfamily\small,
    breaklines=true,                 % wrap long lines
    breakatwhitespace=true,
    postbreak=\mbox{\textcolor{HRred}{$\hookrightarrow$}\space},
    numbers=left,
    numberstyle=\tiny\color{gray},
    frame=single,
    framerule=0.4pt,
    rulecolor=\color{gray!60},
    captionpos=b,
    showstringspaces=false,
    tabsize=4
}

% --- Cross-references -----------------------------------------------------------
% cleveref must be loaded after every package that defines counters or labels
% (listings, the student's own packages), so it is loaded at the end of the
% preamble. capitalise: APA writes "Table 1", "Figure 2", "Appendix A". Settings
% for it (\crefname ...) go in \AddToHook{package/cleveref/after}{...}. The options
% are passed rather than given to \RequirePackage, so a student's own
% \usepackage{cleveref} loads it early instead of clashing.
\PassOptionsToPackage{capitalise,nameinlink,noabbrev}{cleveref}
\AtEndPreamble{\RequirePackage{cleveref}}
% Used before cleveref has loaded, its setup commands say where they belong instead
% of failing with "Undefined control sequence".
\newcommand*{\ru@crefnotyet}[1]{%
  \ClassError{ruthesis}{\string#1 is used before cleveref is loaded, which happens at
    the end of the preamble. Write it inside
    \string\AddToHook{package/cleveref/after}{<settings>}, as preamble/packages.tex shows}%
    {cleveref is loaded after every other package, as its manual requires.}}
% \ru@item is the list iterator here, so \do is left as LaTeX defines it.
\newcommand*{\ru@crefsetupnames}{\ru@item\crefname\ru@item\Crefname\ru@item\crefformat%
  \ru@item\Crefformat\ru@item\crefrangeformat\ru@item\Crefrangeformat%
  \ru@item\crefmultiformat\ru@item\Crefmultiformat\ru@item\crefrangemultiformat%
  \ru@item\Crefrangemultiformat\ru@item\crefalias}
\def\ru@item#1{\def#1{\ru@crefnotyet#1}}
\ru@crefsetupnames
\AddToHook{package/cleveref/before}{\def\ru@item#1{\let#1\@undefined}\ru@crefsetupnames}
% Icelandic names: singular as babel's \figurename, \tablename, \appendixname, and
% jafna for an equation; plurals from BÍN (bin.arnastofnun.is): myndir, töflur,
% viðaukar, jöfnur. Code listings keep the English name, as listings' own caption
% (\lstlistingname) does. cleveref prints the nominative only: where Icelandic needs
% another case ("í töflu 1"), write the word and \ref.
% "og" (and) and "til" (to) join several references, as Icelandic writes them.
\AddToHook{package/cleveref/after}{%
  \ifRUicelandic
    \crefname{figure}{Mynd}{Myndir}\Crefname{figure}{Mynd}{Myndir}%
    \crefname{table}{Tafla}{Töflur}\Crefname{table}{Tafla}{Töflur}%
    \crefname{appendix}{Viðauki}{Viðaukar}\Crefname{appendix}{Viðauki}{Viðaukar}%
    \crefname{equation}{Jafna}{Jöfnur}\Crefname{equation}{Jafna}{Jöfnur}%
  \fi
  % With a single appendix apa7 prints "Appendix" with no letter; so does \cref.
  \crefformat{appendix}{#2\appendixname\ifoneappendix\else~#1\fi#3}%
  \Crefformat{appendix}{#2\appendixname\ifoneappendix\else~#1\fi#3}}
% cleveref sets its conjunctions at \begin{document}, so they are replaced after it.
\AddToHook{begindocument/end}{%
  \ifRUicelandic
    \def\crefpairconjunction{ og }%
    \def\creflastconjunction{ og }%
    \def\crefrangeconjunction{ til }%
    \def\crefpairgroupconjunction{ og }%
    \def\crefmiddlegroupconjunction{, }%
    \def\creflastgroupconjunction{ og }%
  \fi}

% --- Miscellaneous -----------------------------------------------------------
% \RequirePackage{lipsum}                % Dummy text while drafting: uncomment, then \lipsum[1]
\RequirePackage{pdflscape}               % Landscape pages in portrait documents
\RequirePackage{afterpage}               % Execute commands after current page

% =============================================================================
% Headings and labels, in English and Icelandic
% =============================================================================
% Chosen by \RUlanguage in preamble/config.tex. babel already localises the
% standard names (Contents / Efnisyfirlit, List of Figures / Myndaskrá, List of
% Tables / Töfluskrá, References / Heimildir, Appendix / Viðauki, Figure / Mynd,
% Table / Tafla); these are the template's own headings and labels. To change a
% wording, \renewcommand it in preamble/metadata.tex, which is read after this class.
% Sources for the Icelandic strings (each label is attested or built only from
% official RU terms):
%  - RU library's official front pages (2025, https://bokasafn.ru.is/verkfraedi/lokaverkefni):
%    degree line, "Leiðbeinandi:", "Prófdómari:", the submission sentence,
%    "Allur réttur áskilinn".
%  - An RU MSc thesis in Icelandic (Verkfræðideild, 2024, Skemman 1946/47665):
%    Útdráttur, Efnisyfirlit, Viðauki, Höfundaréttur.
%  - RU's Icelandic rules on doctoral studies: doktorsnefnd, doktorsritgerð,
%    doktorsgráða -> "Doktorsnefnd:" and the dissertation sentence, which uses
%    those terms in the official BSc/MSc sentence pattern.
%  - An RU BSc final report (Tölvunarfræðideild, 2012, Skemman 1946/14153):
%    Orðalisti (glossary), Leiðbeinandi, Prófdómari.
%  - University of Iceland theses and templates: Þakkir, Skammstafanir (MSc 2014,
%    Skemman 1946/17516; HÍ engineering Overleaf template), Formáli (MS 2025,
%    1946/50018), Breytuheiti (HÍ engineering Overleaf template, for the list of
%    variables; RU's Icelandic theses checked have no list of symbols).
%  - "Yfirlýsing um notkun gervigreindar": RU's AI guidelines ask students to
%    "gera grein fyrir" whether and how AI was used and speak of a "yfirlýsing".
%  - "Yfirlýsing um hagsmunatengsl": "hagsmunatengsl" is the term of RU's code of
%    conduct (Siðareglur HR, rule 7); the phrase is Læknablaðið's author requirement.
%  - babel: Myndaskrá, Töfluskrá, Heimildir.
%  - Tileinkun (dedication; PDF bookmark only) is standard Icelandic, template's choice.
% Reviewed and confirmed by the template's author, a native speaker, 2026-11-01.
% \renewcommand any string in metadata.tex if your department differs.
% =============================================================================

\ifRUicelandic
  % ---------------------------------------------------------------- Icelandic
  \newcommand{\RUpdflang}{is-IS}
  \newcommand{\RUstrAbstract}{Útdráttur}
  \newcommand{\RUstrKeywords}{Lykilorð}
  \newcommand{\RUstrSecondAbstract}{Abstract}      % heading of the other-language abstract
  \newcommand{\RUstrCopyright}{Höfundaréttur}
  \newcommand{\RUstrAcknowledgments}{Þakkir}
  \newcommand{\RUstrPreface}{Formáli}
  \newcommand{\RUstrCOI}{Yfirlýsing um hagsmunatengsl}
  \newcommand{\RUstrAIDisclosure}{Yfirlýsing um notkun gervigreindar}
  \newcommand{\RUstrAbbreviations}{Skammstafanir}
  \newcommand{\RUstrGlossary}{Orðalisti}
  \newcommand{\RUstrSymbols}{Breytuheiti}   % alternative: Táknaskrá (no thesis precedent found)
  \newcommand{\RUstrTodos}{Opin verkefni (TODO)}
  \newcommand{\RUstrStudent}{Nemandi:}
  \newcommand{\RUstrSupervisor}{Leiðbeinandi:}
  \newcommand{\RUstrSupervisors}{Leiðbeinendur:}
  \newcommand{\RUstrExaminer}{Prófdómari:}
  \newcommand{\RUstrCommittee}{Doktorsnefnd:}
  \newcommand{\RUstrDate}{dagsetning}
  \newcommand{\RUstrSignaturePage}{Undirskriftir}
  \newcommand{\RUstrLibraryPermission}{Heimild til bókasafns}
  \newcommand{\RUstrTitlePage}{Titilsíða}
  \newcommand{\RUstrContents}{Efnisyfirlit}
  \newcommand{\RUstrDedication}{Tileinkun}
  % document type word and the participle that agrees with it
  \ifRUdissertation
    \newcommand{\RUstrDocType}{Doktorsritgerð}\newcommand{\RUstrSubmittedPart}{lögð}
  \else\ifRUreport
    \newcommand{\RUstrDocType}{Lokaverkefni}\newcommand{\RUstrSubmittedPart}{lagt}
  \else
    \newcommand{\RUstrDocType}{Ritgerð}\newcommand{\RUstrSubmittedPart}{lögð}
  \fi\fi
  % Official wording of RU's front pages (RU library, "Forsíða lokaritgerða",
  % 2025): "Þessi XX ECTS eininga lokaritgerð við xxdeild í Háskólanum í
  % Reykjavík uppfyllir hluta af kröfum til XX-gráðu í XXXX." Give the department
  % as it follows "við" and the program as it follows "í" in metadata.tex.
  \newcommand{\RUstrSubmission}{%
    \ifRUdissertation
      Þessi doktorsritgerð við \thesisSchool{} í \thesisUniversityDative{} uppfyllir hluta af kröfum til doktorsgráðu í \thesisProgram{}.%
    \else
      Þessi\ifdefempty{\thesisECTS}{}{ \thesisECTS{} ECTS eininga} lokaritgerð við \thesisSchool{} í \thesisUniversityDative{} uppfyllir hluta af kröfum til \thesisDegreeAbbrv-gráðu í \thesisProgram{}.%
    \fi}
  % Page-1 degree line, as the official page: "MSc ritgerð í gervigreind og máltækni"
  \newcommand{\RUstrDegreeLine}{\ifRUdissertation Doktorsritgerð í \thesisProgram{}\else\thesisDegreeAbbrv{} \ifRUreport lokaverkefni\else ritgerð\fi{} í \thesisProgram{}\fi}
  \newcommand{\RUstrAllRights}{Allur réttur áskilinn}
  % Label of a figure or table note: "Skýring" in RU library's APA template for theses
  % (APA sniðmát fyrir lokaritgerðir) and APA guide (myndir og töflur). apa7 has no
  % Icelandic language file and would print "Note".
  \AtBeginDocument{\renewcommand{\notelabel}{Skýring}}
\else
  % ------------------------------------------------------------------ English
  \newcommand{\RUpdflang}{en-US}
  \newcommand{\RUstrAbstract}{Abstract}
  \newcommand{\RUstrKeywords}{Keywords}
  \newcommand{\RUstrSecondAbstract}{Útdráttur}
  \newcommand{\RUstrCopyright}{Copyright}
  \newcommand{\RUstrAcknowledgments}{Acknowledgments}
  \newcommand{\RUstrPreface}{Preface}
  \newcommand{\RUstrCOI}{Declaration of Competing Interests}
  \newcommand{\RUstrAIDisclosure}{Disclosure of Artificial Intelligence Integration}
  \newcommand{\RUstrAbbreviations}{List of Abbreviations}
  \newcommand{\RUstrGlossary}{Glossary}
  \newcommand{\RUstrSymbols}{List of Symbols}
  \newcommand{\RUstrTodos}{Open TODO Items}
  \newcommand{\RUstrStudent}{Student:}
  \newcommand{\RUstrSupervisor}{Supervisor:}
  \newcommand{\RUstrSupervisors}{Supervisors:}
  \newcommand{\RUstrExaminer}{Examiner:}
  \newcommand{\RUstrCommittee}{Thesis Committee:}
  \newcommand{\RUstrDate}{date}
  \newcommand{\RUstrSignaturePage}{Signature Page}
  \newcommand{\RUstrLibraryPermission}{Library Permission}
  \newcommand{\RUstrTitlePage}{Title Page}
  \newcommand{\RUstrContents}{Contents}
  \newcommand{\RUstrDedication}{Dedication}
  \ifRUdissertation
    \newcommand{\RUstrDocType}{Dissertation}
  \else\ifRUreport
    \newcommand{\RUstrDocType}{Project Report}
  \else
    \newcommand{\RUstrDocType}{Thesis}
  \fi\fi
  % Official wording of RU's front pages (RU library, "Front pages for theses",
  % 2025): "Thesis of XX ECTS credits submitted to the Department of XXX at
  % Reykjavik University in partial fulfilment of the requirements for the degree
  % of XX in XXXX." (RU's own spelling "fulfilment" is kept on these pages.)
  \newcommand{\RUstrSubmission}{%
    \RUstrDocType{}%
    \ifRUdissertation\else\ifdefempty{\thesisECTS}{}{ of \thesisECTS{} ECTS credits}\fi{}
    submitted to the \thesisSchool{} at \thesisUniversity{} in partial fulfilment of
    the requirements for the degree of \thesisDegreeAbbrv{} in \thesisProgram{}.%
  }
  % Page-1 degree line, as the official page: "MSc thesis in Computer Science"
  \newcommand{\RUstrDegreeLine}{\thesisDegreeAbbrv{} \MakeLowercase{\RUstrDocType} in \thesisProgram{}}
  \newcommand{\RUstrAllRights}{All rights reserved}
\fi

% English document-type word, for the English-only texts (the library's permission
% wording on the signature pages, the APA author note) in both language settings.
\ifRUdissertation
  \newcommand{\RUstrDocTypeEN}{Dissertation}
\else\ifRUreport
  \newcommand{\RUstrDocTypeEN}{Project Report}
\else
  \newcommand{\RUstrDocTypeEN}{Thesis}
\fi\fi

% Keywords line of the other-language abstract
\ifRUicelandic
  \newcommand{\RUstrSecondKeywords}{Keywords}
\else
  \newcommand{\RUstrSecondKeywords}{Lykilorð}
\fi

% =============================================================================
% Page, paragraph and heading formatting; apa7 fixes
% =============================================================================
% --- PDF metadata and links (hyperref, loaded by apa7) -----------------------
% Title, author, subject and keywords come from preamble/metadata.tex, which is
% read after this class, so they are set at \begin{document}.
\AtBeginDocument{\hypersetup{%
    pdftitle={\thesisTitle},
    pdfauthor={\thesisAuthor},
    pdfsubject={\RUstrDocType, \thesisProgram},
    pdfkeywords={\thesisKeywords}}}
\hypersetup{%
    pdfcreator={LuaLaTeX with apa7},
    pdflang={\RUpdflang},     % Accessibility: document language (/Lang) from \RUlanguage in config.tex
    pdfdisplaydoctitle=true,  % Accessibility: PDF viewers and assistive tech show the title, not the filename
    % Links are black, for print: sections, figures, citations and URLs alike.
    % "hidelinks" instead of the four lines below hides link decoration entirely.
    colorlinks=true,
    linkcolor=black,
    citecolor=black,
    urlcolor=black,
    hypertexnames=false,   % unique link targets although page numbers restart (roman, then arabic)
}

% --- Paragraphs ---------------------------------------------------------------
% Justified, with a 0.5 in first-line indent: set right after \LoadClass above.
% Let the line-breaker absorb the few tight justified lines (long acronym chains,
% em-dash compounds) by stretching interword glue as a last resort rather than
% overflowing the margin; complements microtype.
\setlength{\emergencystretch}{3em}

% --- Widows and orphans ---------------------------------------------------------
% Never a single line of a paragraph alone at the top or the foot of a page.
% (LaTeX copies \clubpenalty into the value it restores after headings at
% \begin{document}, so setting it here covers the first paragraph after a heading.)
\widowpenalty=10000
\clubpenalty=10000
\displaywidowpenalty=10000

% --- Float pages ----------------------------------------------------------------
% A page holding only floats puts them at the top instead of centering them
% vertically, so a full-page figure or table starts where the text would.
\setlength{\@fptop}{0pt}
\setlength{\@fpbot}{0pt plus 1fil}

% --- Heading depth ----------------------------------------------------------------
% \RUnumberedheadingstrue (config.tex, the default): headings numbered 1, 1.1, 1.1.1,
% as RU's official LaTeX template numbers its chapters, listed on the contents page
% to that depth; \secref{sct:...} then prints "§3.2". False: unnumbered headings,
% as APA 7 sets them, with levels 1 and 2 on the contents page. RU library's APA
% template allows either.
\ifRUnumberedheadings
  \setcounter{secnumdepth}{3}
  \setcounter{tocdepth}{3}
\else
  \setcounter{secnumdepth}{0}
  \setcounter{tocdepth}{2}
\fi

% --- Chapters --------------------------------------------------------------------
% \RUmainmatter starts the body: arabic page numbers from 1. With \RUchapterbreakstrue
% (config.tex, the default) every chapter, the references and every appendix then
% start on a new page, as in RU's official LaTeX template, and in double-sided print
% (\RUblankversotrue) on a right-hand page, with an empty page before it if needed.
% A chapter is a level-1 heading (\section) in the body.
\newif\ifru@inbody
\newcommand{\RUmainmatter}{%
  \RUcleardoublepage%
  \pagenumbering{arabic}%
  \ru@inbodytrue}
\AddToHook{cmd/section/before}{\ifru@inbody\ifRUchapterbreaks\RUcleardoublepage\fi\fi}

% --- URL breaking -------------------------------------------------------------------
% Let URLs in the text break after any character rather than overflow the margin.
% (URLs in the reference list are handled by biblatex's penalties above.)
\def\UrlBreaks{\do\/\do-\do.\do=\do_\do?\do\&\do\%\do\a\do\b\do\c\do\d% chktex 4 (\do\/ is the slash)
    \do\e\do\f\do\g\do\h\do\i\do\j\do\k\do\l\do\m\do\n\do\o\do\p\do\q%
    \do\r\do\s\do\t\do\u\do\v\do\w\do\x\do\y\do\z\do\A\do\B\do\C\do\D%
    \do\E\do\F\do\G\do\H\do\I\do\J\do\K\do\L\do\M\do\N\do\O\do\P\do\Q%
    \do\R\do\S\do\T\do\U\do\V\do\W\do\X\do\Y\do\Z}

% --- Running head -------------------------------------------------------------------
% apa7's manuscript mode prints the short title in capitals on every page. Set
% \RUrunningheadfalse in config.tex to keep only the page number.
\ifRUrunninghead\else
  \AtBeginDocument{%
    \fancypagestyle{otherpage}{\fancyhf{}\rhead{\thepage}}%
    \fancypagestyle{titlepage}{\fancyhf{}\rhead{\thepage}}%
    \fancypagestyle{plain}{\fancyhf{}\rhead{\thepage}}%
    \pagestyle{otherpage}}
\fi

% --- apa7 title-page check ------------------------------------------------------------
% apa7's \maketitle (used only with \RUapatitlepagetrue) warns "Abstract not
% defined" because this template sets the abstracts as their own pages instead of
% through apa7's \abstract (which would add a second, APA-style abstract page).
% Remove just that warning from apa7's checks.
\patchcmd{\check@author}{\ClassWarningNoLine{apa7}{Abstract not defined}}{}{}%
  {\ClassWarningNoLine{ruthesis}{Could not remove apa7's abstract check}}

% --- Table notes ----------------------------------------------------------------------
% apa7 starts a table note with \vspace{-.4\baselineskip} (-.5 in document mode),
% taken of the outer line height, while the note itself is set small and single
% spaced. In a double-spaced thesis the pull-up exceeded the gap and the note's
% first line ran into the table's bottom rule. The note now starts the gap that
% booktabs leaves below a rule (\belowrulesep).
\patchcmd{\TPT@doparanotes}{\vspace{-.4\baselineskip}}{\vspace{\belowrulesep}}{}%
  {\patchcmd{\TPT@doparanotes}{\vspace{-.5\baselineskip}}{\vspace{\belowrulesep}}{}%
    {\ClassWarningNoLine{ruthesis}{Could not adjust apa7's table-note spacing}}}

% --- Figure notes ---------------------------------------------------------------------
% apa7's \figurenote starts the note right under the image, with no space between.
% A \smallskip separates them, as the table notes are separated from their rule.
\patchcmd{\figurenote}{\par}{\par\smallskip}{}%
  {\ClassWarningNoLine{ruthesis}{Could not adjust apa7's figure-note spacing}}

% --- Appendices -------------------------------------------------------------------------
% apa7's \appendix gives the appendices their own counter (A, B, C ...) and its own
% one-argument \section. Three things it leaves are fixed here, by a hook that runs
% right after \appendix, so main.tex needs nothing but \appendix:
%  - \thesection stays at the last chapter's value, so appendix subsections printed
%    6.1, 6.2 ... and a \label on an Appendix A heading resolved to "6.1". They now
%    read A.1, B.1, and restart in each appendix.
%  - apa7 restarts the table and figure counters in each appendix (B1, D1, ...) but
%    hyperref names its link targets by the bare number, so Table B1 and Table D1 were
%    both "table.1" and the List of Tables sent both to one page. The targets now
%    carry the appendix letter.
%  - apa7's appendix \section writes no contents-page entry and no PDF bookmark, so
%    the appendices were missing from both and their subsections nested under
%    References in the outline. "Appendix A: Title" is added after the heading (whose
%    own \refstepcounter already provides the hyperref anchor).
\counterwithin*{subsection}{appendix}
\newcommand{\ru@appendixsetup}{%
  \renewcommand{\thesubsection}{\theappendix.\arabic{subsection}}%
  \renewcommand{\thesubsubsection}{\thesubsection.\arabic{subsubsection}}%
  \renewcommand{\theHtable}{\theappendix.\arabic{table}}%
  \renewcommand{\theHfigure}{\theappendix.\arabic{figure}}%
  \let\ru@apaappendixsection\section%
  \renewcommand{\section}[1]{%
    \ifRUchapterbreaks\RUcleardoublepage\fi
    \ru@apaappendixsection{##1}%
    \addcontentsline{toc}{section}{\appendixname\ifoneappendix\else~\theappendix\fi: ##1}}}
\AddToHook{cmd/appendix/after}{\ru@appendixsetup}

% =============================================================================
% Front-matter pages
% =============================================================================
% main.tex lists the front-matter pages in order; this section says how each one is
% set. Every page file is read inside a group, so whatever a page sets for itself
% (\singlespacing, \parindent, \parskip, its own \RUperson layout) ends with the
% page instead of running on into the rest of the thesis.
% =============================================================================

% --- Page breaks ---------------------------------------------------------------
% \RUcleardoublepage ends the page. With \RUblankversotrue (config.tex) the next
% part starts on a right-hand page, with an empty unnumbered page between when
% needed; with \RUblankversofalse it is a plain page break. A right-hand page is an
% odd PHYSICAL page: the printed number restarts (roman, then arabic) and does not
% count a cover, so the test counts the pages already shipped out.
\newcommand{\RUcleardoublepage}{%
  \clearpage
  \ifRUblankverso
    \ifodd\ReadonlyShipoutCounter\relax
      \thispagestyle{empty}\hbox{}\clearpage
    \fi
  \fi}

% --- Optional pages ------------------------------------------------------------
% \RUoptionalpage{<name>}: a blue note on one of the student's optional pages saying
% the page is optional and that \RU<name>false in preamble/config.tex leaves it out.
% Every optional page is on by default, so a new thesis shows them all. Set with
% LaTeX's \raggedright, which lets a line end anywhere: ragged2e's \RaggedRight
% allows only a short gap, and the long setting names left no acceptable break.
% make presubmit lists any note left in.
\newcommand{\RUoptionalpage}[1]{%
  \par
  {\raggedright\color{blue}\bfseries
   [NOTE\@: This page is optional. To leave it out, set
   \texttt{\textbackslash{}RU#1false} in \texttt{preamble/config.tex};
   otherwise delete this note.]\par}}

% --- Front-matter pages and the contents page ------------------------------------
% As in APA and RU library's APA template, the contents page lists the front-matter
% pages that have a heading (abstracts, lists, preface, acknowledgments,
% declarations); each entry is also a PDF bookmark.
% \RUaddtotoc{<text>}: a contents-page entry for a page whose heading is not a
% \section, such as an abstract or a list.
\newcommand{\RUaddtotoc}[1]{\phantomsection\addcontentsline{toc}{section}{#1}}

% \frontmattersection{<heading>}: the heading of a front-matter page, unnumbered,
% listed on the contents page.
\newcommand{\frontmattersection}[1]{%
  \newpage
  \vspace*{1.8cm}
  \section*{#1}%
  \addcontentsline{toc}{section}{#1}}

% --- One front-matter page -------------------------------------------------------
% \RUfrontpage[<bookmark>]{<file>}  reads <file> in a group, then \RUcleardoublepage.
%     <bookmark>: a PDF-outline entry for a page with no heading of its own (a page
%     with a heading is reached through its contents-page entry).
% \RUfrontpage*[<bookmark>]{<file>} the same, but the next part follows on the same
%     page after a two-line gap: two short parts on one page.
% \RUlistpage{<code>} and \RUlistpage*{<code>}: the same for the contents page, the
%     lists and the abbreviations, set single-spaced.
% The \par before the group ends matters: a paragraph takes its line spacing from
% the settings in force at its end, so the page's own spacing must still apply.
\NewDocumentCommand{\RUfrontpage}{s o m}{%
  \begingroup
    \IfValueT{#2}{\pdfbookmark[1]{#2}{bm:#3}}%
    \input{#3}\par
  \endgroup
  \IfBooleanTF{#1}{\vspace{2\baselineskip}}{\RUcleardoublepage}}
\NewDocumentCommand{\RUlistpage}{s m}{%
  \begin{singlespace}
    #2\par
  \end{singlespace}
  \IfBooleanTF{#1}{\vspace{2\baselineskip}}{\RUcleardoublepage}}

% --- Title page and RU's front pages -------------------------------------------
% \RUtitlepage: RU's printed cover (\RUcoverPDF, config.tex) when given, then the RU
% title page (or apa7's plain manuscript title page with \RUapatitlepagetrue). Its
% back is the copyright page, the inside cover of RU's front pages, as in RU's
% official template. Page numbers are roman from the title page on (title page i,
% copyright page ii), and A, B on the cover, so no two PDF pages share a label.
\newcommand{\RUtitlepage}{%
  \ifdefempty{\RUcoverPDF}{}{%
    \pagenumbering{Alph}%
    \includepdf[pages=1]{\RUcoverPDF}%
    \RUcleardoublepage}%
  \pagenumbering{roman}%
  \ifRUapatitlepage
    \maketitle
    % apa7's \maketitle sets the text ragged right; keep the template's justified text.
    \justifying
  \else
    \pdfbookmark[1]{\RUstrTitlePage}{bm:titlepage}%
    \begingroup
      \ru@titlepage\par
    \endgroup
  \fi
  \clearpage
  % The title page is i whatever its environment did to the page counter; the
  % copyright page follows on its back.
  \setcounter{page}{2}}
% Page 1 of RU library's official front pages (2025).
\newcommand{\ru@titlepage}{%
  \begin{titlepage}
    \thispagestyle{empty}%
    \singlespacing%

    \begin{center}
      % Logo: drawn, from a file, or none (\RUlogo in config.tex)
      \ifRUlogonone\else
        \ifRUlogofile
          \includegraphics[height=4.4cm]{ru-logo.pdf}\par
        \else
          \drawrulogo{0.38}\par
        \fi
        \vspace{0.8cm}
      \fi

      % Page 1 of RU library's official front pages (2025): title, subtitle,
      % author, degree line, graduation month and year, department. Supervisors,
      % examiner (or committee), the submission sentence and the copyright line
      % are on page 2 (\RUcopyrightpage), as on the official pages.
      {\bfseries\Large \thesisTitle\par}
      \ifdefempty{\thesisSubtitle}{}{\vspace{0.3cm}{\large \thesisSubtitle\par}}
      \vspace{1.2cm}

      {\large \thesisAuthor\par}
      \vspace{1.2cm}

      {\large \RUstrDegreeLine\par}
      \vspace{0.6cm}
      {\large \thesisDate\par}
      \vspace{0.6cm}
      {\large \thesisSchool\par}
    \end{center}
    \vfill
  \end{titlepage}}

% \ru@page{<bookmark>}{<anchor>}{<page>}: one of the template's own pages, set in a
% group, with a PDF-outline entry, then \RUcleardoublepage.
\newcommand{\ru@page}[3]{%
  \begingroup
    \pdfbookmark[1]{#1}{bm:#2}%
    #3\par
  \endgroup
  \RUcleardoublepage}
\newcommand{\RUcopyrightpage}{\ru@page{\RUstrCopyright}{copyright}{\ru@copyrightpage}}
\newcommand{\RUsignaturepage}{\ru@page{\RUstrSignaturePage}{signature}{\ru@signaturepage}}
\newcommand{\RUlibrarypermissionpage}{\ru@page{\RUstrLibraryPermission}{librarypermission}{\ru@librarypermissionpage}}

% The copyright line and the place line carry the year only, as RU library's front
% pages do ("© 2025 Jón Jónsson", "Reykjavík, 2025"). A metadata.tex from before
% \thesisYear existed keeps building, with its full \thesisDate there instead.
\AtBeginDocument{\providecommand{\thesisYear}{\thesisDate}}

% Page 2 of RU library's 2025 front pages (inside cover): title, subtitle,
% Supervisor: / Examiner: (a thesis committee for dissertations), the submission
% sentence, the copyright line, "All rights reserved" and "Place, Year". Adds, when
% set: ORCID, ISBN, ISSN and printer (dissertations) and the Creative Commons
% statement of the official RU LaTeX template (\RUcclicensetrue). The RU logo is a
% registered trademark of Reykjavik University and never covered by the license.
\newcommand{\ru@copyrightpage}{%
  \thispagestyle{empty}%
  \singlespacing%
  \setlength{\parindent}{0pt}%

  \vspace*{1.5cm}
  {\bfseries\large \thesisTitle\par}
  \ifdefempty{\thesisSubtitle}{}{\vspace{0.2cm}\thesisSubtitle\par}
  \vspace{1.5cm}

  % People: "Label: Name" lines, as on the official page
  \renewcommand{\RUperson}[3]{\RUifblank{##1}{}{##1\RUifblank{##3}{}{, ##3}\\}}
  \ifRUdissertation
    \textbf{\RUstrCommittee}\\
    \thesisCommitteeList%
  \else
    \textbf{\ifdefempty{\thesisCoSupervisor}{\RUstrSupervisor}{\RUstrSupervisors}}\\
    \thesisSupervisorList%
    \textbf{\RUstrExaminer}\\
    \thesisExaminerList%
  \fi
  \vspace{1.5cm}

  \RUstrSubmission\par
  \vspace{1.5cm}

  \textcopyright{} \thesisYear{} \thesisAuthor\\
  \RUstrAllRights\par
  \ifdefempty{\thesisORCIDiD}{}{\vspace{0.3cm}ORCID \orcidlink{\thesisORCIDiD}~\thesisORCIDiD\par}
  \ifdefempty{\thesisISBN}{}{\vspace{0.3cm}ISBN \thesisISBN\par}
  \ifdefempty{\thesisISSN}{}{ISSN \thesisISSN\par}
  \ifdefempty{\thesisPrinter}{}{\thesisPrinter\par}

  \ifRUcclicense
    \vspace{0.8cm}
    \begin{otherlanguage}{american}
    {\small\ccbyncnd\ This work is licensed under a Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International license (\url{https://creativecommons.org/licenses/by-nc-nd/4.0/}). You may copy and redistribute it in any medium or format for non-commercial purposes, provided you give appropriate credit and do not distribute modified versions. The license does not cover the Reykjavik University logo (word and figurative mark), which is a registered trademark and remains the property of Reykjavik University; any reuse of the logo requires the university's written permission. Third-party material reproduced in this work is covered by the license unless a credit line states otherwise.\par}
    \end{otherlanguage}
  \fi

  \vfill
  \thesisPlace, \thesisYear\par}

% Signature page (\RUsignaturepagestrue, config.tex): the bound library copy carries
% signatures; the electronic Skemman copy usually does not.
\newcommand{\ru@signaturepage}{%
  \thispagestyle{empty}%
  \singlespacing%

  \begin{center}
    {\bfseries\Large \thesisTitle\par}
    \vspace{1\baselineskip}
    {\large \thesisAuthor\par}
    \vspace{1.5\baselineskip}
    \begin{minipage}{0.86\textwidth}\centering\large\RUstrSubmission\par\end{minipage}\par
    \vspace{1.5\baselineskip}
    {\large \thesisDate\par}
  \end{center}

  \vspace{2.5\baselineskip}

  % One signature line and name per person
  \renewcommand{\RUperson}[3]{\RUifblank{##1}{}{%
    \noindent\hspace{3.0cm}\RUsigline{3.5cm}{7.5cm}\par
    \nopagebreak\vspace{0.1\baselineskip}
    \noindent\hspace{4.0cm}##1\par
    \vspace{1.5\baselineskip}}}

  \RUsigblock{\RUstrStudent}{\RUperson{\thesisAuthor}{}{}}
  \ifRUdissertation
    \RUsigblock{\RUstrCommittee}{\thesisCommitteeList}
  \else
    \RUsigblock{\ifdefempty{\thesisCoSupervisor}{\RUstrSupervisor}{\RUstrSupervisors}}{\thesisSupervisorList}
    \RUsigblock{\RUstrExaminer}{\thesisExaminerList}
  \fi}

% Library-permission page (\RUsignaturepagestrue). The permission text is the
% library's own English wording, kept in English in both language settings; the
% labels follow the document language.
\newcommand{\ru@librarypermissionpage}{%
  \thispagestyle{empty}%
  \singlespacing%
  \setlength{\parindent}{0pt}%
  \setlength{\parskip}{\baselineskip}%

  \begin{otherlanguage}{american}
  The undersigned hereby grants permission to the \thesisUniversity{} Library to reproduce single copies of this \MakeLowercase{\RUstrDocTypeEN} entitled \textbf{\thesisTitle{}} and to lend or sell such copies for private, scholarly or scientific research purposes only.\par

  The author reserves all other publication and other rights in association with the copyright in the \MakeLowercase{\RUstrDocTypeEN}, and except as herein before provided, neither the \MakeLowercase{\RUstrDocTypeEN} nor any substantial portion thereof may be printed or otherwise reproduced in any material form whatsoever without the author's prior written permission.\par
  \end{otherlanguage}

  \vspace{3\baselineskip}

  % Date Block
  \noindent\RUsigline[1.5cm]{3.5cm}{0pt}\\
  \RUstrDate\par

  \vspace{2.5\baselineskip}

  % Author Signature Block
  \noindent\RUsigline[1.5cm]{3.5cm}{7.5cm}\\
  \thesisAuthor\\
  \thesisDegreeLong{}\par}

% --- Abstracts -------------------------------------------------------------------
% The abstract in the document language comes first, the other language second.
\ifRUicelandic
  \newcommand{\RUabstractfirst}{frontmatter/abstract_is}
  \newcommand{\RUabstractsecond}{frontmatter/abstract}
\else
  \newcommand{\RUabstractfirst}{frontmatter/abstract}
  \newcommand{\RUabstractsecond}{frontmatter/abstract_is}
\fi

% frontmatter/abstract.tex and abstract_is.tex hold only the text of the abstract:
%   \begin{RUabstract}{english}   ... \end{RUabstract}
%   \begin{RUabstract}{icelandic} ... \end{RUabstract}
% The environment sets the rest of the page in that abstract's language: hyphenation,
% contents-page entry, title, author, date, heading and keywords line. The headings
% and labels come from the strings above, the title, date and keywords from metadata.tex.
% The page is single-spaced in both apa7 modes: double-spaced, a 250-word abstract
% (APA's limit) under the title block runs onto a second page, and RU's front matter
% sets the two abstracts on facing pages.
\newcommand{\ru@abstractlanguage}[1]{%
  \ifdefstring{\RUlanguage}{#1}%
    {\let\ru@absheading\RUstrAbstract%
     \let\ru@abskeywordslabel\RUstrKeywords}%
    {\let\ru@absheading\RUstrSecondAbstract%
     \let\ru@abskeywordslabel\RUstrSecondKeywords}%
  \ifstrequal{#1}{icelandic}%
    {\def\ru@absbabel{icelandic}%
     \let\ru@abstitle\thesisTitleIS%
     \let\ru@absdate\thesisDateIS%
     \let\ru@abskeywords\thesisKeywordsIS}%
    {\ifstrequal{#1}{english}{}%
       {\ClassError{ruthesis}{The RUabstract environment takes english or icelandic, not "#1"}{Give the environment the argument english or icelandic.}}%
     \def\ru@absbabel{american}%
     \let\ru@abstitle\thesisTitle%
     \let\ru@absdate\thesisDate%
     \let\ru@abskeywords\thesisKeywords}}
\NewDocumentEnvironment{RUabstract}{m}%
  {\ru@abstractlanguage{#1}%
   \thispagestyle{plain}%
   \RUaddtotoc{\ru@absheading}%
   \begin{otherlanguage}{\ru@absbabel}%
   \singlespacing
   \vspace*{1.8cm}%
   \begin{center}
     {\bfseries\Large \ru@abstitle\par}
     \vspace{0.8\baselineskip}
     {\large \thesisAuthor\par}
     \vspace{0.8\baselineskip}
     {\large \ru@absdate\par}
   \end{center}
   \vspace{1.5\baselineskip}
   {\centering\bfseries \ru@absheading\par}
   \nopagebreak\vspace{0.5\baselineskip}
   % APA 7 (2.9): the abstract is a single paragraph without a first-line indent.
   \setlength{\parindent}{0pt}%
   \ignorespaces}%
  {\par
   \vspace{1.5\baselineskip}
   \textbf{\ru@abskeywordslabel:} \ru@abskeywords\par
   \end{otherlanguage}}

% --- People lists -------------------------------------------------------------------
% \RUperson{<name>}{<role>}{<affiliation>} is one entry of the supervisor, examiner and
% committee lists in metadata.tex. Each page that prints a list redefines it for its
% own layout; the page's group keeps that redefinition to the page.
\newcommand{\RUperson}[3]{}

% Signature line: \RUsigline[<dotted lead-in>]{<solid length>}{<dotted length>}.
\NewDocumentCommand{\RUsigline}{O{0pt} m m}{%
  \begin{tikzpicture}[baseline={(0,-0.05)}]
    \ifdim#1>\z@
      \draw[line width=1.2pt, dash pattern=on 0.8pt off 1.2pt] (0,0) -- (#1,0);
    \fi
    \draw[line width=1.2pt] (#1,0) -- (#1+#2,0);
    \ifdim#3>\z@
      \draw[line width=1.2pt, dash pattern=on 0.8pt off 1.2pt] (#1+#2,0) -- (#1+#2+#3,0);
    \fi
  \end{tikzpicture}%
}
% A signature block: <label>, then <people>, each printed by the page's \RUperson.
\newcommand{\RUsigblock}[2]{%
  \noindent\hspace{1.5cm}#1\par
  \nopagebreak\vspace{0.2\baselineskip}
  #2
  \vspace{1.5\baselineskip}}

% =============================================================================
% Commands for writing the thesis
% =============================================================================
% Statistics notation, cross-reference commands, figure helpers and draft markers.
% The student's own commands go in preamble/macros.tex.

% Commands with common names (\eg, \CI, \todo, \listoftodos ...) are names other
% packages define too: todonotes defines \todo. The template defines each as \ru@<name>
% and registers it with \ru@common{\<name>}, which makes \<name> that definition now,
% so preamble/macros.tex can \renewcommand it. While a package loads after this
% class, the registered names are set aside, so a package that defines one
% (\usepackage{todonotes}) replaces it instead of stopping the build; a name the
% package did not define gets the template's version back (end of this class).
\newcommand*{\ru@commonnames}{}
\newcommand*{\ru@common}[1]{%
  \expandafter\let\expandafter#1\csname ru@\expandafter\@gobble\string#1\endcsname
  \appto\ru@commonnames{\ru@item#1}}

% --- Common Latin Abbreviations (APA style: no italics) ----------------------
\newcommand{\ru@eg}{e.g.,\xspace}
\newcommand{\ru@ie}{i.e.,\xspace}
\newcommand{\ru@cf}{cf.\xspace}
\newcommand{\ru@etal}{et al.\xspace}
\newcommand{\ru@vs}{vs.\xspace}
\newcommand{\ru@viz}{viz.\xspace}

% --- Statistical & Mathematical Notation (APA style: italicized) -------------
% Common statistical symbols — APA 7 requires italic for statistical symbols
\newcommand{\ru@pvalue}{\textit{p}}
\newcommand{\ru@Fstat}{\textit{F}}
\newcommand{\ru@tstat}{\textit{t}}
\newcommand{\ru@df}{\textit{df}}
\newcommand{\ru@Nobs}{\textit{N}}
\newcommand{\ru@nobs}{\textit{n}}
\newcommand{\ru@Mstat}{\textit{M}}
\newcommand{\ru@SDstat}{\textit{SD}}
\newcommand{\ru@SEstat}{\textit{SE}}
\newcommand{\ru@CI}{\text{CI}}
\newcommand{\ru@rstat}{\textit{r}}
\newcommand{\ru@Rsq}{\textit{R}\textsuperscript{2}}
\newcommand{\ru@betastat}{\ensuremath{\beta}}
\newcommand{\ru@alphastat}{\ensuremath{\alpha}}
\newcommand{\ru@etasq}{\ensuremath{\eta^{2}}}
\newcommand{\ru@cohend}{\textit{d}}

% --- Numbers that cannot exceed 1 (APA style) ---------------------------------
% APA prints p values, correlations and standardized coefficients without a leading
% zero: \numnolead{0.01} prints .01 through siunitx (write "\pvalue{} $<$ \numnolead{0.01}"
% for "p < .01"). In a table, give the column S[print-zero-integer=false] and type
% 0.52, which prints .52.
\newcommand{\numnolead}[1]{\num[print-zero-integer=false]{#1}}

% --- Effect Size Reporting (APA style) ----------------------------------------
% Usage: \effectsize{d}{0.45}  →  d = 0.45
\newcommand{\ru@effectsize}[2]{$#1 = #2$}

% --- Confidence Interval Reporting (APA style) --------------------------------
% Usage: \confint{95}{0.35}{0.78}  →  95% CI [0.35, 0.78]
\newcommand{\ru@confint}[3]{#1\%~\CI~[#2,~#3]}

% --- Inline Statistics Reporting Template (APA style) -------------------------
% Usage: \Ftest{2}{47}{4.56}{.02}  →  F(2, 47) = 4.56, p = .02
\newcommand{\ru@Ftest}[4]{\Fstat(#1,~#2)~=~#3,~\pvalue~=~#4}

% Usage: \ttest{47}{2.34}{.03}  →  t(47) = 2.34, p = .03
\newcommand{\ru@ttest}[3]{\tstat(#1)~=~#2,~\pvalue~=~#3}

% --- Section & appendix cross-references (clickable, auto-numbered) -----------
% \secref{sct:3.3} renders "§3.3" as a black, clickable, auto-numbered link.
% Targets carry \label{sct:<number>}; numbers track the heading counters, so a
% renumbered heading can never leave a stale reference behind. Requires
% \setcounter{secnumdepth}{>=2} (preamble/packages.tex) to be meaningful.
\newcommand{\secref}[1]{\hyperref[#1]{§\ref*{#1}}}
% \appref{app:survey} renders "Appendix A" with the letter resolved at build time.
% APA 7 letters appendices by order of first mention, so the letters move whenever
% the body's mention order moves — a hardcoded "Appendix~C" goes silently wrong.
% The word is babel's \appendixname (Viðauki in Icelandic); with a single appendix
% apa7 prints no letter, and neither does \appref.
\newcommand{\appref}[1]{\hyperref[#1]{\appendixname\ifoneappendix\else~\ref*{#1}\fi}}

% --- Empty test for people entries ---------------------------------------------
% \RUifblank{<arg>}{<if empty>}{<if not>}: true when the argument is empty after one
% expansion, so it works for a macro such as \thesisCoSupervisor that may be {}
% and for literal text alike (\ifdefempty would eat the first letter of text).
\newcommand{\RUifblank}[1]{\expandafter\ifblank\expandafter{#1}}

% --- Fit to the text width ----------------------------------------------------
% \fitwidth{...} shrinks its content only when it is wider than the line (a TikZ
% diagram or a wide table on B5 paper); content that fits is left at its size.
\newsavebox{\ru@fitbox}
\newcommand{\fitwidth}[1]{%
  \sbox{\ru@fitbox}{#1}%
  \ifdim\wd\ru@fitbox>\linewidth
    \resizebox{\linewidth}{!}{\usebox{\ru@fitbox}}%
  \else
    \usebox{\ru@fitbox}%
  \fi}

% --- Figure alternative (alt) text for accessibility --------------------------
% Wrap a graphic (e.g. a TikZ picture inside a figure) to attach a screen-reader
% alternative-text description as an /Alt marked-content span (via accsupp).
% method=pdfstringdef writes the description through hyperref as a proper PDF text
% string, so it may hold any letters (Icelandic too) and parentheses. Usage:
%   \begin{altfigure}{Plain-text description of what the figure shows.}
%     \begin{tikzpicture} ... \end{tikzpicture}
%   \end{altfigure}
\NewDocumentEnvironment{altfigure}{m}%
  {\BeginAccSupp{method=pdfstringdef,Alt={#1}}}%
  {\EndAccSupp{}}

% --- Hyphenation hints --------------------------------------------------------
% Words TeX breaks badly, in either language; the hyphen marks the allowed breaks.
\hyphenation{Reykja-vik Reykja-vík}

% --- Placeholder / Draft Markers (remove in final version) --------------------
% \todo also records its text in a list; \RUtodolisttrue (config.tex) prints the
% list after the front matter so nothing is left behind at submission.
% Its entries point at front-matter pages too, whose roman numbers (xxvii) are wider
% than the default page-number box of a list.
\newcommand{\ru@listoftodos}{\frontmattersection{\RUstrTodos}%
  {\renewcommand*{\@pnumwidth}{2.5em}\renewcommand*{\@tocrmarg}{3.5em}\@starttoc{tdo}}}
\newcommand*{\l@rutodo}{\@dottedtocline{1}{0em}{1.5em}}
\newcommand{\ru@todo}[1]{\textcolor{red}{\textbf{[TODO\@: #1]}}\addcontentsline{tdo}{rutodo}{#1}}
\newcommand{\ru@fixme}[1]{\textcolor{orange}{\textbf{[FIXME\@: #1]}}}
\newcommand{\ru@draftnote}[1]{\textcolor{blue}{\textbf{[NOTE\@: #1]}}}
\ru@common{\eg}
\ru@common{\ie}
\ru@common{\cf}
\ru@common{\etal}
\ru@common{\vs}
\ru@common{\viz}
\ru@common{\pvalue}
\ru@common{\Fstat}
\ru@common{\tstat}
\ru@common{\df}
\ru@common{\Nobs}
\ru@common{\nobs}
\ru@common{\Mstat}
\ru@common{\SDstat}
\ru@common{\SEstat}
\ru@common{\CI}
\ru@common{\rstat}
\ru@common{\Rsq}
\ru@common{\betastat}
\ru@common{\alphastat}
\ru@common{\etasq}
\ru@common{\cohend}
\ru@common{\effectsize}
\ru@common{\confint}
\ru@common{\Ftest}
\ru@common{\ttest}
\ru@common{\todo}
\ru@common{\fixme}
\ru@common{\draftnote}
\ru@common{\listoftodos}


% =============================================================================
% TikZ house style for diagrams
% =============================================================================
% Sans-serif labels, the RU red for step numbers and for arrows that run against
% the main direction, white cards with a grey rule, dark label boxes, solid
% triangle arrowheads. HRred and HRgray are the official RU colors defined in
% rulogo.sty (required above), so they are not repeated here.
% A new figure takes its look from here and defines no colors or arrow styles
% of its own, so the figures cannot drift apart. See chapters/01_introduction.tex
% for a worked example wrapped in the altfigure environment (alt text).
% =============================================================================

\usetikzlibrary{fit, backgrounds, calc, positioning, arrows.meta}
% a pgf layer beneath "background", for a panel drawn behind a whole figure
\pgfdeclarelayer{figpanel}
\pgfsetlayers{figpanel,background,main}

\definecolor{figInk}{HTML}{2B2B2B}
\definecolor{figMuted}{HTML}{5F5F5F}
\definecolor{figRule}{HTML}{B5B5B5}
\definecolor{figCard}{HTML}{F2F2F2}
% the cool pole of a diverging chart, opposite HRred; the pair was validated for
% color-vision deficiency on white (protan dE 27.5, normal dE 35.9, both >= 3:1 contrast)
\definecolor{figBlue}{HTML}{2A78D6}

\tikzset{%
  % base: every diagram's text
  rufig/.style={font=\sffamily\footnotesize, text=figInk,
    every node/.append style={execute at begin node={\hyphenpenalty=10000}}},% no automatic hyphenation inside a figure's boxes
  % a figure panel's inner margin (draw it on the figpanel layer)
  figpanel/.style={inner sep=10pt},
  % a white card with the grey rule (an activity, a phase, a component)
  figcard/.style={draw=figRule, line width=0.6pt, fill=white, rounded corners=3pt,
    align=center, inner sep=4pt},
  % a grey box inside a card (a step within an activity)
  figinner/.style={fill=figCard, rounded corners=2pt, font=\sffamily\scriptsize\bfseries,
    text=figInk, inner sep=3pt, minimum height=0.6cm},
  % a dark label box with white capitals (a tier label; an outcome)
  figdark/.style={fill=HRgray, rounded corners=3pt, text=white,
    font=\sffamily\scriptsize\bfseries, align=center, inner sep=4pt},
  % the one highlighted element of a figure (bold border as well as color, so color is never the only cue)
  fighighlight/.style={fill=HRred, draw=figInk, line width=1.4pt, rounded corners=3pt,
    text=white, align=center, inner sep=4pt},
  % arrows: the main direction, a minor step, and anything running against the main direction
  figflow/.style={-{Triangle[length=2.4mm, width=2.6mm]}, line width=0.9pt, draw=HRgray},
  figflowsmall/.style={-{Triangle[length=1.8mm, width=2.0mm]}, line width=0.7pt, draw=HRgray},
  figback/.style={-{Triangle[length=2.2mm, width=2.4mm]}, line width=0.8pt, draw=HRred,
    dash pattern=on 3pt off 2pt},
  % small muted text beside an arrow or under a card's title
  fignote/.style={font=\sffamily\scriptsize, text=figMuted, align=center},
  figbacknote/.style={font=\sffamily\scriptsize\bfseries, text=HRred, align=center},
}

% a card title: red number, bold title
\newcommand{\figstep}[2]{{\color{HRred}\bfseries #1}\ \textbf{#2}}
% a muted second line inside a card (links take the muted color too: the thesis
% colors links black, which showed \ref and \ac as dark words in a grey line)
\newcommand{\figsub}[1]{{\scriptsize\color{figMuted}\hypersetup{linkcolor=figMuted}#1}}

% =============================================================================
% Common names set aside while a later package loads (see \ru@common above)
% =============================================================================
% Registered last, so the packages this class loads itself are not affected. The
% depth count keeps the names aside until the outermost package has finished, as a
% package may load others first.
\newcount\ru@pkgdepth
\newcommand*{\ru@hidecommon}{%
  \ifnum\ru@pkgdepth=\z@
    \def\ru@item##1{%
      \expandafter\ifdefequal\expandafter##1\csname ru@\expandafter\@gobble\string##1\endcsname
        {\let##1\@undefined}{}}%
    \ru@commonnames
  \fi
  \advance\ru@pkgdepth\@ne}
\newcommand*{\ru@restorecommon}{%
  \advance\ru@pkgdepth\m@ne
  \ifnum\ru@pkgdepth=\z@
    \def\ru@item##1{%
      \ifdefined##1\else
        \expandafter\let\expandafter##1\csname ru@\expandafter\@gobble\string##1\endcsname
      \fi}%
    \ru@commonnames
  \fi}
\AddToHook{package/before}{\ru@hidecommon}
\AddToHook{package/after}{\ru@restorecommon}


% \nobreakbeforelist: no page break between a lead-in paragraph and the list that
% follows it; used inside a group (Chapter 2's hypotheses).
\newcommand{\nobreakbeforelist}{\@beginparpenalty\@M}
\endinput
