#!/usr/bin/env python3
r"""check_layout.py — report layout problems a reader notices in the built PDF.

The quality gates (scripts/run_gates.py) catch what LaTeX logs: overfull boxes, missing
glyphs, unresolved references. This script reads the PDF itself, page by page, for what
the log never reports:

  half-empty page      a body page whose text stops well short of the foot, when the next
                       page is not a new chapter (a float waiting at a heading, a barrier)
  heading at the foot  a second- or third-level heading in the last two lines of a page
  split across pages   a word hyphenated at the foot of a page
  one-word last line   a paragraph whose last line is a single word (or a lone citation)
  hyphenation          a capitalised word or acronym split at a line end, a split that
                       leaves one or two letters, or three or more hyphenated lines in a row
  float placement      a figure or table under a different heading from its first mention
  outline target       a PDF-outline entry that lands on a page without its heading

    python3 scripts/check_layout.py                  # the thesis PDF, else the last build
    python3 scripts/check_layout.py path/to/x.pdf    # an explicit PDF

Report only: exit 0 always. The reference list (hanging indents, long URLs) and pages
embedded from other PDFs are skipped. Requires PyMuPDF (pip install pymupdf).
"""
from __future__ import annotations

import re
import sys
import warnings
from collections import defaultdict
from pathlib import Path

warnings.filterwarnings("ignore")
try:
    import pymupdf
except ImportError:  # pragma: no cover
    print("check_layout: PyMuPDF is not installed (pip install pymupdf)")
    sys.exit(0)

ROOT = Path(__file__).resolve().parent.parent
THESIS_PDF = "Hermannsson_MSc_Making-AI-Service-Dependencies-Visible.pdf"


def norm(s: str) -> str:
    return re.sub(r"\s+", " ", s.replace("’", "'").replace("–", "-").replace("—", "-"))


def lines_of(page):
    out = []
    for b in page.get_text("dict")["blocks"]:
        for l in b.get("lines", []):
            spans = [s for s in l["spans"] if s["text"].strip()]
            if not spans:
                continue
            out.append({"x0": l["bbox"][0], "y0": l["bbox"][1], "x1": l["bbox"][2], "y1": l["bbox"][3],
                        "t": "".join(s["text"] for s in spans).strip(),
                        "size": max(s["size"] for s in spans),
                        "bold": any("Bold" in s["font"] for s in spans)})
    return sorted(out, key=lambda r: (round(r["y0"]), r["x0"]))


def main(argv: list[str]) -> int:
    pdf = Path(argv[1]) if len(argv) > 1 else next(
        (p for p in (ROOT / THESIS_PDF, ROOT / ".build" / "main.pdf", ROOT / "main.pdf") if p.exists()), None)
    if pdf is None or not pdf.exists():
        print("check_layout: NOT CHECKED — no PDF found")
        return 0
    d = pymupdf.open(pdf)
    toc = d.get_toc(simple=False)
    level1 = [(i[2] - 1, i[1]) for i in toc if i[0] == 1]
    start = next((p for p, t in level1 if norm(t).endswith("Introduction")), 0)
    refs = next((p for p, t in level1 if t.startswith("References")), d.page_count)
    apps = [p for p, t in level1 if t.startswith("Appendix")]
    chapter_starts = {p for p, _ in level1}
    # pages that reproduce another PDF (\includepdf): no text layer of this document's fonts
    body_font = None
    embedded = set()
    for i in range(start, d.page_count):
        fonts = {f[3].split("+")[-1] for f in d[i].get_fonts()}
        if body_font is None and fonts:
            body_font = max(fonts, key=lambda f: "Termes" in f)
        # a page reproduced from another PDF carries that document's own fonts
        if i >= (apps[0] if apps else d.page_count) and any("STIX" in f or "LMRoman" in f for f in fonts):
            embedded.add(i)
    sample = [r for i in range(start, refs) for r in lines_of(d[i]) if 11 <= r["size"] <= 12.5 and len(r["t"]) > 50]
    lm = sorted(r["x0"] for r in sample)[len(sample) // 10]
    rm = sorted(r["x1"] for r in sample)[int(len(sample) * 0.9)]
    bot = sorted(r["y1"] for r in sample)[int(len(sample) * 0.99)]
    top = 60.0
    width = rm - lm
    find: dict[str, list[str]] = defaultdict(list)
    skip = lambda i: i < start or i in embedded or refs <= i < (apps[0] if apps else d.page_count)

    for i in range(start, d.page_count):
        if skip(i):
            continue
        p, lab = d[i], d[i].get_label()
        ls = [r for r in lines_of(p) if r["y0"] > top]
        if not ls:
            continue
        txt = [r for r in ls if 11 <= r["size"] <= 12.5]
        last = max(r["y1"] for r in ls)
        nxt = i + 1
        while nxt < d.page_count and not d[nxt].get_text().replace(d[nxt].get_label() or "", "").strip():
            nxt += 1
        if (last - top) / (bot - top) < 0.8 and nxt not in chapter_starts and nxt < d.page_count and nxt not in embedded:
            find["half-empty page"].append(f"p.{lab}: text stops at {(last - top) / (bot - top):.0%} of the page")
        for r in ls:
            if r["bold"] and r["size"] >= 13.5 and re.match(r"^\d+\.\d", r["t"]) and r["y1"] > bot - 2 * 14.5:
                find["heading at the foot"].append(f"p.{lab}: '{r['t'][:60]}'")
        if txt and txt[-1]["t"].endswith("-") and not txt[-1]["t"].endswith("--"):
            find["split across pages"].append(f"p.{lab}: '…{txt[-1]['t'][-30:]}'")
        run = 0
        for k, r in enumerate(txt):
            prev = txt[k - 1] if k else None
            ends_par = r["x1"] < rm - 0.1 * width
            starts_par = prev is None or prev["x1"] < rm - 0.1 * width or abs(r["x0"] - lm - 36) < 3
            words = r["t"].split()
            # a last line shorter than the paragraph indent reads as a stray fragment
            if ends_par and not starts_par and not r["bold"] and (len(words) == 1 or (len(words) <= 2 and r["t"].startswith("("))) \
                    and r["x1"] - r["x0"] < 36 and r["x0"] < lm + 3:
                find["one-word last line"].append(f"p.{lab}: '{r['t']}'")
            if r["t"].endswith("-") and not r["t"].endswith("--") and k + 1 < len(txt):
                run += 1
                head = r["t"].split()[-1].rstrip("-")
                tail = txt[k + 1]["t"].split()[0] if txt[k + 1]["t"].split() else ""
                word = head + tail
                explicit = bool(re.search(r"\w-$", r["t"])) and bool(re.match(r"^[A-Z]", tail))  # High-|Resilience
                if not explicit and (head[:1].isupper() and len(r["t"].split()) > 1 or re.match(r"^[A-Z]{2,}", head)):
                    find["hyphenation: capitalised word or acronym split"].append(f"p.{lab}: '{head}-{tail}'")
                if len(head) <= 2 or len(re.sub(r"[^\w]", "", tail)) <= 2:
                    find["hyphenation: one- or two-letter fragment"].append(f"p.{lab}: '{head}-{tail}'")
                if run == 3:
                    find["hyphenation: three hyphenated lines in a row"].append(f"p.{lab}: ending '{head}-'")
            else:
                run = 0

    # floats under another heading, and outline targets
    heads = []
    for item in toc:
        dest = item[3]
        y = d[item[2] - 1].rect.height - dest.get("to", pymupdf.Point(0, 0)).y if isinstance(dest, dict) else 0
        heads.append((item[2] - 1, y, item[1]))
    heads.sort()
    def section(pg, y):
        cur = "?"
        for hp, hy, n in heads:
            if hp < pg or (hp == pg and hy <= y + 2):
                cur = n
        return cur
    caps, mentions = {}, defaultdict(list)
    for i in range(start, refs):
        for b in d[i].get_text("blocks"):
            t = b[4].strip().replace("\n", " ")
            m = re.match(r"^(Figure|Table) (\d+\.\d+):", t)
            if m:
                caps.setdefault(f"{m.group(1)} {m.group(2)}", (i, b[1]))
            for m in re.finditer(r"\b(Figure|Table)\s+(\d+\.\d+)\b", t):
                k = f"{m.group(1)} {m.group(2)}"
                if not t.startswith(k + ":"):
                    mentions[k].append((i, b[1]))
    for k, (pg, y) in sorted(caps.items(), key=lambda x: x[1]):
        first = sorted(mentions.get(k, []))
        if first and section(pg, y) != section(*first[0]):
            find["float under another heading"].append(
                f"{k} on p.{d[pg].get_label()} under '{section(pg, y)[:40]}', first mentioned under '{section(*first[0])[:40]}'")
    for lvl, title, pg, dest in toc:
        if title.startswith(("Title Page", "Copyright", "Signature", "Library")):
            continue
        if norm(title.split(":")[0]) not in norm(d[pg - 1].get_text()):
            find["outline target"].append(f"'{title[:50]}' points to p.{d[pg - 1].get_label()}, which does not show it")

    total = sum(len(v) for v in find.values())
    for k, v in find.items():
        print(f"== {k}: {len(v)}")
        for x in v:
            print("   ", x)
    print(f"check_layout: {pdf.name}: {d.page_count} pages, {total} finding(s) — "
          f"{'nothing to look at' if not total else 'look at each page named; some are acceptable'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
