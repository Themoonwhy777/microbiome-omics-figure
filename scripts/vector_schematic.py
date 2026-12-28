"""Small standard-library SVG builder for editable scientific schematics.

All icons below are original schematic paths. They encode neither anatomy at
scale nor empirical quantities. See render_vector_specimens.py for usage.
"""
from __future__ import annotations

import math
from pathlib import Path
import xml.etree.ElementTree as ET

NS = "http://www.w3.org/2000/svg"
ET.register_namespace("", NS)

COLORS = {
    "ink": "#28323B", "muted": "#626D76", "line": "#9FAAB0",
    "context": "#EDF1F2", "teal": "#287E83", "blue": "#387E9D",
    "warm": "#BF724F", "lumen": "#F4F8F7", "tissue": "#F4F5F7",
}


def number(value):
    return f"{value:.3f}".rstrip("0").rstrip(".") if isinstance(value, float) else str(value)


class SVG:
    """Native SVG geometry with unique stable IDs, live text and physical size."""

    def __init__(self, title, width=900, height=450, width_mm=180, description=None):
        self.ids = set()
        self.width, self.height, self.width_mm = width, height, width_mm
        self.root = ET.Element(f"{{{NS}}}svg", {
            "width": f"{number(width_mm)}mm",
            "height": f"{number(width_mm * height / width)}mm",
            "viewBox": f"0 0 {number(width)} {number(height)}",
            "version": "1.1", "role": "img", "aria-labelledby": "figure-title",
        })
        self.add("title", id="figure-title").text = title
        self.add("desc").text = description or "Editable native vector scientific schematic."
        self.add("rect", x=0, y=0, width=width, height=height, fill="#FFFFFF")

    def add(self, tag, parent=None, **attrs):
        attrs = {key.rstrip("_").replace("_", "-"): number(value)
                 for key, value in attrs.items() if value is not None}
        if "id" in attrs:
            if attrs["id"] in self.ids:
                raise ValueError(f"Duplicate SVG ID: {attrs['id']}")
            self.ids.add(attrs["id"])
        return ET.SubElement(parent if parent is not None else self.root, f"{{{NS}}}{tag}", attrs)

    def group(self, id, parent=None, **attrs):
        return self.add("g", parent, id=id, **attrs)

    def path(self, parent, d, fill="none", stroke=COLORS["ink"], width=1.5, **attrs):
        return self.add("path", parent, d=d, fill=fill, stroke=stroke,
                        stroke_width=width, stroke_linecap="round", stroke_linejoin="round", **attrs)

    def ellipse(self, parent, cx, cy, rx, ry, fill, stroke="none", width=1.5, **attrs):
        return self.add("ellipse", parent, cx=cx, cy=cy, rx=rx, ry=ry, fill=fill,
                        stroke=stroke, stroke_width=width, **attrs)

    def label(self, id, x, y, text, parent=None, size=13, fill=COLORS["ink"],
              anchor="start", weight="normal", line_height=None):
        """Return a label group; newline-separated strings become live tspans."""
        group = self.group(id, parent, data_kind="label")
        node = self.add("text", group, x=x, y=y, font_family="Arial, Helvetica, sans-serif",
                        font_size=size, fill=fill, text_anchor=anchor, font_weight=weight)
        lines = str(text).split("\n")
        if len(lines) == 1:
            node.text = lines[0]
        else:
            for index, line in enumerate(lines):
                self.add("tspan", node, x=x, y=y + index * (line_height or size * 1.3)).text = line
        return group

    def arrow(self, id, start, control1, control2, end, parent=None,
              color=COLORS["muted"], width=1.7, dashed=False, head="arrow",
              source=None, target=None, relation=None, evidence=None):
        """Draw a cubic connector with explicit native-path head, no SVG marker.

        head may be arrow, bar, or none. Dashed denotes the caller's documented
        convention; it never automatically assigns scientific certainty.
        """
        if head not in {"arrow", "bar", "none"}:
            raise ValueError(f"Unsupported arrow head: {head}")
        group = self.group(id, parent, data_source=source, data_target=target,
                           data_relation=relation, data_evidence=evidence)
        x0, y0 = start
        x1, y1 = control1
        x2, y2 = control2
        x3, y3 = end
        dx, dy = x3 - x2, y3 - y2
        length = math.hypot(dx, dy)
        if length == 0:
            dx, dy = x3 - x0, y3 - y0
            length = math.hypot(dx, dy)
        if length == 0 and head != "none":
            raise ValueError("Arrow needs a nonzero final direction")
        ux, uy = (dx / length, dy / length) if length else (1, 0)
        path = f"M {x0} {y0} C {x1} {y1} {x2} {y2} {x3} {y3}"
        self.path(group, path, stroke=color, width=width, stroke_dasharray="6 4" if dashed else None)
        if head == "arrow":
            head_len, half_width = 8.5, 3.8
            bx, by = x3 - head_len * ux, y3 - head_len * uy
            head_path = (f"M {x3} {y3} L {bx - half_width * uy} {by + half_width * ux} "
                         f"L {bx + half_width * uy} {by - half_width * ux} Z")
            self.path(group, head_path, fill=color, stroke=color, width=0.7)
        elif head == "bar":
            self.path(group, f"M {x3 - 5 * uy} {y3 + 5 * ux} L {x3 + 5 * uy} {y3 - 5 * ux}",
                      stroke=color, width=width)
        return group

    def save(self, path):
        path = Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        ET.indent(self.root, space="  ")
        ET.ElementTree(self.root).write(path, encoding="utf-8", xml_declaration=True)


def bacterium(svg, parent, cx, cy, scale=1, color=COLORS["teal"]):
    """Original generic rod silhouette; identity and abundance are unspecified."""
    g = svg.add("g", parent, transform=f"translate({cx} {cy}) scale({scale}) rotate(-18)")
    svg.path(g, "M -19 -15 C -40 -15 -40 15 -19 15 L 19 15 C 40 15 40 -15 19 -15 Z",
             fill=color, stroke="#225E63", width=1.4)
    svg.path(g, "M -14 -5 C -7 -9 0 -9 7 -5", stroke="#B1D2D1", width=1.6)
    svg.path(g, "M -8 5 C -1 8 8 8 15 3", stroke="#B1D2D1", width=1.6)
    return g


def cell(svg, parent, cx, cy, scale=1, color="#DCE7EB"):
    """Original generic organic contour, without unprovided organelles/receptors."""
    g = svg.add("g", parent, transform=f"translate({cx} {cy}) scale({scale})")
    svg.path(g, "M -56 -6 C -61 -29 -30 -39 -11 -34 C 7 -43 40 -35 50 -17 "
             "C 70 -4 58 20 39 27 C 20 40 2 33 -13 37 C -36 35 -61 17 -56 -6 Z",
             fill=color, stroke="#79939D", width=1.6)
    return g


def mouse(svg, parent, cx, cy, scale=1, color="#859299"):
    """Original representative mouse icon, not a species/model or sample count."""
    g = svg.add("g", parent, transform=f"translate({cx} {cy}) scale({scale})")
    svg.path(g, "M -36 7 C -54 8 -57 30 -75 24", stroke="#7E8B93", width=2.3)
    svg.path(g, "M -36 4 C -39 -10 -26 -20 -10 -21 C 8 -25 20 -21 26 -14 "
             "C 38 -16 46 -7 42 0 C 39 6 28 8 24 10 C 10 18 -13 19 -27 14 "
             "C -34 11 -36 8 -36 4 Z", fill=color, stroke="#5D6A72", width=1.3)
    svg.ellipse(g, 27, -14, 8, 9, fill="#BAC3C7", stroke="#5D6A72", width=1.1)
    svg.ellipse(g, 35, -4, 1.7, 1.7, fill=COLORS["ink"])
    svg.path(g, "M -18 14 L -21 19 L -12 19 M 13 13 L 10 18 L 19 18", stroke="#5D6A72", width=1.8)
    return g


def tube(svg, parent, cx, cy, scale=1, color=COLORS["blue"]):
    """Original empty specimen tube; fill amount and sample identity unspecified."""
    g = svg.add("g", parent, transform=f"translate({cx} {cy}) scale({scale})")
    svg.path(g, "M -9 -14 L -9 15 Q 0 27 9 15 L 9 -14 Z", fill="#FFFFFF",
             stroke="#71818A", width=1.5)
    svg.add("rect", g, x=-11, y=-20, width=22, height=7, rx=1,
            fill=color, stroke="#71818A", stroke_width=1.2)
    svg.path(g, "M -4 -6 L -4 10", stroke="#C5CFD4", width=1.3)
    return g
