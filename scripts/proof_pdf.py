#!/usr/bin/env python3
"""Inspect one exported PDF page and render it for review. Requires PyMuPDF.
Geometry and text extraction are diagnostics, never a visual or biological verdict.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import math
from pathlib import Path
import sys
import unicodedata

try:
    import pymupdf as pdf
except ImportError:
    sys.exit("PyMuPDF is unavailable. Use an environment with pymupdf or inspect the PDF manually.")


def norm(text):
    return " ".join(unicodedata.normalize("NFC", text).split())


def inspect_page(args, doc):
    if doc.needs_pass or not 1 <= args.page <= len(doc):
        raise ValueError("PDF is locked or requested page is out of range.")
    page = doc[args.page - 1]
    box = page.rect
    size = [v * 25.4 / 72 for v in (box.width, box.height)]
    scale = (args.placed_width_mm or size[0]) / size[0]
    out = args.out_dir or args.pdf.parent / "qa" / f"{args.pdf.stem}-p{args.page}"
    out.mkdir(exist_ok=True, parents=True)
    issues, flags = [], []
    for key, target, actual in zip(("width", "height"), (args.width_mm, args.height_mm), size):
        if target is not None and abs(target - actual) > 0.1:
            issues.append(f"Expected {key} {target:g} mm, got {actual:.3f} mm (visible page).")
    # Do not load embedded image bytes in a text pass. Include text beyond the crop for edge diagnostics.
    text = page.get_text("dict", flags=pdf.TEXTFLAGS_DICT & ~pdf.TEXT_PRESERVE_IMAGES,
                         clip=pdf.INFINITE_RECT())
    spans, lines, inside, edges = [], set(), [], []
    for block in text["blocks"]:
        for line in block.get("lines", []):
            parts = []
            for s in line["spans"]:
                label = norm(s["text"])
                if not label:
                    continue
                r = pdf.Rect(s["bbox"]) * page.rotation_matrix
                if r not in box + (-0.5, -0.5, 0.5, 0.5):
                    edges.append(label[:80])
                if not box.intersects(r):
                    continue
                parts.append(s["text"])
                spans.append(s["size"] * scale)
                inside.append((r, label))
                lines.add(label)
            if parts:
                lines.add(norm("".join(parts)))
    missing = [v for v in args.expect if norm(v) not in lines]
    if missing:
        issues.append(f"Expected extracted lines or spans missing: {missing!r}")
    if not spans:
        (issues if args.require_text else flags).append("No extractable labels on this page.")
    if any("\x00" in x for x in lines):
        flags.append("Null characters in extracted text. Check missing glyphs, font choice and actual export.")
    if any("\ufffd" in x for x in lines):
        flags.append("Replacement characters in extracted text. Check glyphs and font maps.")
    if edges:
        flags.append(f"{len(edges)} text boxes extend beyond the page. Inspect crop and margins.")
    small = sum(p + 0.01 < args.min_pt for p in spans) if args.min_pt else None
    if small:
        flags.append(f"{small} text spans below the requested {args.min_pt:g} pt review threshold.")
    # Intersections of separate span boxes can be intentional (math, halos, composite labels).
    collisions, active = [], []
    for rect, label in sorted(inside, key=lambda item: item[0].y0):
        active = [(r, t) for r, t in active if r.y1 > rect.y0]
        for prev, other in active:
            shared = prev & rect
            overlap = shared.width * shared.height
            area = min(prev.width * prev.height, rect.width * rect.height)
            if area > 0 and overlap / area > 0.35:
                collisions.append([other[:48], label[:48]])
                if len(collisions) == 12:
                    break
        if len(collisions) == 12:
            break
        active.append((rect, label))
    if collisions:
        flags.append("Possible text overlap. Inspect the listed pairs in the render.")
    fonts = []
    for xref, ext, kind, name, *_ in page.get_fonts():
        fonts.append({"name": name, "type": kind, "file_type": ext, "xref": xref})
    if any(f["file_type"] in ("", "n/a") for f in fonts):
        flags.append("Some font resources lack an identified font file. Check embedding separately.")
    imgs = page.get_image_info()
    if imgs:
        flags.append("Inspect raster placements. Check for raster labels and declare dense data tiles.")
    if not spans and not imgs and not page.get_drawings():
        flags.append("No ordinary text, raster or vector marks found. Check for a blank page.")
    factor = args.dpi / 72 * scale
    if not 1 <= box.width * box.height * factor**2 <= 32_000_000:
        raise ValueError("Review render outside 1 to 32 million pixels. Adjust placement width or dpi.")
    for name, zoom in (("page", factor), ("thumbnail", min(1, 460 / max(box.width, box.height)))):
        page.get_pixmap(matrix=pdf.Matrix(zoom, zoom), colorspace=pdf.csRGB, alpha=False).save(str(out / (name + ".png")))
    result = dict(file=args.pdf.name, sha256=hashlib.sha256(args.pdf.read_bytes()).hexdigest(),
                  page=args.page, pages=len(doc), rotation=page.rotation,
                  visible_size_mm=[round(v, 3) for v in size],
                  placed_size_mm=[round(v * scale, 3) for v in size], render_dpi=args.dpi,
                  text_spans=len(spans), min_placed_pt=round(min(spans), 3) if spans else None,
                  below_review_pt=small, threshold_pt=args.min_pt, font_resources=fonts,
                  image_placements=len(imgs), expected=args.expect, missing=missing,
                  edge_examples=edges[:12], overlap_candidates=collisions,
                  errors=issues, inspect=flags, visual_review="pending",
                  limits="Approximate text geometry. Extraction cannot prove visibility, editability, alignment or correct values.")
    (out / "proof.json").write_text(json.dumps(result, indent=2, ensure_ascii=False) + "\n", encoding="utf8")
    print(f"{out} | page {args.page}/{len(doc)} | {size[0]:.2f} × {size[1]:.2f} mm | min placed pt {result['min_placed_pt']}")
    for issue in issues:
        print("ERROR", issue)
    for flag in flags:
        print("REVIEW", flag)
    print("Inspect page.png and thumbnail.png. Visual review pending.")
    return 1 if issues else 0


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pdf", type=Path)
    ap.add_argument("--page", type=int, default=1, help="1-based page to inspect")
    ap.add_argument("--out-dir", type=Path, help="Dedicated folder for this page and version")
    ap.add_argument("--width-mm", type=float, help="Expected visible page width")
    ap.add_argument("--height-mm", type=float, help="Expected visible page height")
    ap.add_argument("--placed-width-mm", type=float, help="Intended reproduction width for type and preview")
    ap.add_argument("--min-pt", type=float, help="Flag smaller effective type for review")
    ap.add_argument("--expect", action="append", default=[], help="Exact extracted line or span, repeatable")
    ap.add_argument("--require-text", action="store_true")
    ap.add_argument("--dpi", type=int, default=180)
    args = ap.parse_args()
    for value in (args.width_mm, args.height_mm, args.placed_width_mm, args.min_pt, args.dpi):
        if value is not None and not (math.isfinite(value) and value > 0):
            ap.error("Dimensions, review size and dpi must be positive and finite.")
    try:
        with pdf.open(str(args.pdf)) as doc:
            if not doc.is_pdf:
                raise ValueError("Expected PDF input")
            return inspect_page(args, doc)
    except (OSError, RuntimeError, ValueError) as exc:
        sys.exit(f"Cannot inspect PDF: {exc}")


if __name__ == "__main__":
    sys.exit(main())
