# Making AI Service Dependencies Visible

**Design and Formative Evaluation of a Project–Programme–Portfolio Governance Framework for Financial Institutions**

MSc thesis in Project Management, Department of Engineering, Reykjavik University, December 2026.

Fannar Örn Maximus Hermannsson · ORCID [0009-0004-7061-2819](https://orcid.org/0009-0004-7061-2819)

Supervisors: Helgi Þór Ingason, Ph.D., and Þórður Víkingur Friðgeirsson, Ph.D. · Examiner: Svana Helen Björnsdóttir, Ph.D.

## The thesis

The final version is [`Hermannsson_MSc_Making-AI-Service-Dependencies-Visible.pdf`](Hermannsson_MSc_Making-AI-Service-Dependencies-Visible.pdf). It will also be available on [Skemman](https://skemman.is), the Icelandic repository for theses, once it has been approved there.

## Abstract

Financial institutions under the Digital Operational Resilience Act (DORA) use foundation models as services. The providers of those models keep control of them wherever they are hosted. In the infrastructure–service gap, an institution complies with DORA while its contracts reach its model provider only through another provider, so the dependency can go ungoverned. None of the closest methods scores this dependency for the sourcing decision or its governance across initiatives. Using design science, the thesis builds the AI Dependency Evaluation (AIDE) framework, a three-tier instrument to make a capability’s provider dependency visible at sourcing and in service. Five experts rated version 1.0’s 34 scoring anchors. Two reached the content-validity cut-off, which with five experts requires all five to agree, and version 2.0 revised the rest. Three AI-assisted practitioners assessed two constructed production scenarios, without and then with version 2.0. All three saw the dependency without the instrument. As administered, it sharpened nine points and found no exposure that any of them had missed. In three of five results it recommended a stricter response than the practitioner had, which its rules made likely. Each rated that direction appropriate. All three rated the infrastructure–service distinction governance-relevant. For critical capabilities on models that the provider can change without an enforceable bound, 95% of input combinations return either of the instrument’s two strictest responses. The main contribution of this research is the instrument, with consistent project-tier logic and formative expert review. For the practitioners it offered structure, not a new diagnosis. The thesis also introduces a construct of its own, the AI Service Dependency Paradox: building on a provider’s model to gain control deepens dependence on that provider. Three of the five experts agreed with an earlier, broader version of it. Whether the paradox works this way in practice has not been tested, and neither have the programme and portfolio tiers. It is also still open whether the instrument is of value to practitioners.

## How to cite

Hermannsson, F. Ö. M. (2026). *Making AI service dependencies visible: Design and formative evaluation of a project–programme–portfolio governance framework for financial institutions* [Master's thesis, Reykjavik University].

## Building it

Requires TeX Live with LuaLaTeX, Biber and latexmk, and Python 3.

```
make             # builds the thesis PDF, then checks for overfull boxes and missing glyphs
make presubmit   # lists placeholders left in the text
make test        # lint and structure tests
```

GitHub builds it the same way on every push (`.github/workflows/build.yml`): the PDF and its checks, the tests, the logic verification, and a comparison of the new PDF with the committed one.

## Contents

`main.tex`, `preamble/`, `frontmatter/`, `chapters/`, `appendices/`, `figures/` and `references/` hold the thesis source; `ruthesis.cls` is the class it is set in: the author's reworking of the official Reykjavik University template to APA 7, not official university material. `scripts/` and `tests/` hold the build checks; `verification/` holds the logic verification.

## Logic verification

`verification/verify_aide_logic.py` is the reference implementation of the instrument's project-tier rules used in the logic verification (Section 3.3.2). It enumerates every combination of inputs and checks the rules' properties; it needs only Python 3.

```
python3 verification/verify_aide_logic.py                # version 1.0, the version the experts rated: 192,000 profiles
python3 verification/verify_aide_logic.py --v2           # version 2.0, the version the practitioners used: 128,000 profiles
python3 verification/verify_aide_logic.py --saturation   # the counts behind the 95% figure (Section 4.2.6, Figure 4.6)
```

The `expected_output_*.txt` files hold what each command prints.

## Rights

The thesis is © 2026 Fannar Örn Maximus Hermannsson, all rights reserved: you may read and cite it. The LaTeX template and build tools it is set with are MIT-licensed, with credits to the official Reykjavik University template they build on. See [LICENSE](LICENSE).
