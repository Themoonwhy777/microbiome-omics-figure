#!/usr/bin/env python3
"""Export simple native SVG to vector PDF, optionally rendering that PDF to PNG.

Required: svglib, reportlab, pypdf. Optional for --png: pypdfium2.
No installation, network access, image generation or raster fallback is performed.
Keep SVG as the editable master; inspect both exports for conversion differences.
"""
from __future__ import annotations

import argparse
import json
import math
from pathlib import Path
import sys
import tempfile
import xml.etree.ElementTree as ET

from audit_native_svg import audit, PHYSICAL_SIZE, local_name


def export(svg: Path, out: Path, scene: Path | None, png: bool, dpi: float) -> dict:
    result = audit(svg, scene)
    if result['status'] != 'PASS':
        raise ValueError('Native SVG audit failed: ' + '; '.join(result['errors']))
    if not math.isfinite(dpi) or not 36 <= dpi <= 1200:
        raise ValueError('Preview dpi must be between 36 and 1200.')
    try:
        from svglib.svglib import svg2rlg
        from reportlab.graphics import renderPDF
        from pypdf import PdfReader
        if png:
            import pypdfium2 as pdfium
    except ImportError as exc:
        raise RuntimeError('Missing export dependency. Use an environment with svglib, '
                           'reportlab, pypdf and (for PNG) pypdfium2; SVG is retained.') from exc

    root = ET.parse(svg).getroot()
    dimensions = []
    for key in ('width', 'height'):
        match = PHYSICAL_SIZE.fullmatch(root.get(key))
        dimensions.append(float(match[1]) * (72 / 25.4 if match[2] == 'mm' else 1))
    source_text = [''.join(e.itertext()).strip() for e in root.iter()
                   if local_name(e.tag) == 'text' and ''.join(e.itertext()).strip()]
    out.mkdir(parents=True, exist_ok=True)
    pdf_path = out / (svg.stem + '.pdf')
    png_path = out / (svg.stem + '.png')
    # Work in a temporary directory so a failed conversion cannot replace a good PDF.
    with tempfile.TemporaryDirectory(prefix='native-svg-') as temp:
        temp_pdf = Path(temp) / 'figure.pdf'
        drawing = svg2rlg(str(svg))
        if drawing is None:
            raise RuntimeError('SVG converter returned no drawing.')
        renderPDF.drawToFile(drawing, str(temp_pdf))
        reader = PdfReader(temp_pdf)
        if len(reader.pages) != 1:
            raise ValueError('Expected one PDF page.')
        page = reader.pages[0]
        size = [float(page.mediabox.width), float(page.mediabox.height)]
        if any(abs(actual - expected) > 0.2 for actual, expected in zip(size, dimensions)):
            raise ValueError(f'PDF size {size} differs from SVG physical size {dimensions}.')
        if len(page.images):
            raise ValueError('PDF contains image XObjects; no longer a native-vector-only export.')
        pdf_text = page.extract_text() or ''
        compact = lambda s: ''.join(s.split())
        missing = [label for label in source_text if compact(label) not in compact(pdf_text)]
        if missing:
            raise ValueError(f'PDF text check failed for {missing!r}; retain SVG and fix font/converter.')
        fonts = []
        resources = page.get('/Resources', {})
        resources = resources.get_object() if hasattr(resources, 'get_object') else resources
        font_map = resources.get('/Font', {})
        font_map = font_map.get_object() if hasattr(font_map, 'get_object') else font_map
        for ref in font_map.values():
            font = ref.get_object()
            descriptor = font.get('/FontDescriptor')
            descriptor = descriptor.get_object() if descriptor else {}
            fonts.append({'name': str(font.get('/BaseFont', 'unknown')),
                          'embedded': any(k in descriptor for k in ('/FontFile', '/FontFile2', '/FontFile3'))})
        if png:
            doc = pdfium.PdfDocument(str(temp_pdf))
            pdf_page = doc[0]
            bitmap = pdf_page.render(scale=dpi / 72)
            bitmap.to_pil().save(Path(temp) / 'preview.png')
            bitmap.close()
            pdf_page.close()
            doc.close()
            png_path.write_bytes((Path(temp) / 'preview.png').read_bytes())
        pdf_path.write_bytes(temp_pdf.read_bytes())
    report = {'status': 'PASS', 'svg': str(svg), 'pdf': str(pdf_path),
              'png': str(png_path) if png else None, 'pdf_size_pt': size,
              'image_xobjects': 0, 'checked_text_labels': len(source_text), 'fonts': fonts,
              'limits': ['Structural/text checks only; inspect actual SVG and PDF visually.',
                         'SVG remains the grouped editable master. PDF grouping is not guaranteed.',
                         'Unembedded base fonts may need a separate embedded-font submission export.']}
    (out / (svg.stem + '.export.json')).write_text(json.dumps(report, indent=2) + '\n')
    return report


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('svg', type=Path)
    parser.add_argument('--out-dir', type=Path, help='Defaults to the SVG directory')
    parser.add_argument('--scene', type=Path)
    parser.add_argument('--png', action='store_true', help='Render actual PDF as preview')
    parser.add_argument('--dpi', type=float, default=180, help='Preview only; vectors have no DPI')
    args = parser.parse_args()
    try:
        report = export(args.svg, args.out_dir or args.svg.parent, args.scene, args.png, args.dpi)
    except (ValueError, RuntimeError, OSError) as exc:
        print(f'FAIL: {exc}', file=sys.stderr)
        return 1
    print(f"PASS: {report['pdf']} ({report['checked_text_labels']} text labels, no image XObjects)")
    return 0


if __name__ == '__main__':
    sys.exit(main())
