#!/usr/bin/env python3
"""Check the declared native-SVG delivery contract, not scientific or visual quality.

Usage: python3 audit_native_svg.py figure.svg --scene figure.scene.json --report qa.json
Uses only Python's standard library. A failed contract returns exit status 1.
"""

from __future__ import annotations

import argparse
import json
import math
import re
import sys
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path


SVG_NS = "http://www.w3.org/2000/svg"
NUMBER = r"[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?"
PHYSICAL_SIZE = re.compile(rf"^\s*({NUMBER})(mm|pt)\s*$")
CSS_URL = re.compile(r"url\s*\(\s*(['\"]?)(.*?)\1\s*\)", re.I | re.S)
CSS_ESCAPE = re.compile(r"\\([0-9a-fA-F]{1,6})(?:\s)?|\\([^\r\n])")


def local_name(tag: str) -> str:
    return tag.rsplit("}", 1)[-1]


def normalized_css(value: str) -> str:
    """Expose CSS escapes/comments for the bounded external-reference checks."""
    def decode(match: re.Match[str]) -> str:
        if match.group(1):
            codepoint = int(match.group(1), 16)
            return chr(codepoint) if 0 < codepoint <= 0x10FFFF else "\ufffd"
        return match.group(2)

    return CSS_ESCAPE.sub(decode, re.sub(r"/\*.*?\*/", "", value, flags=re.S))


def audit(svg_path: Path, scene_path: Path | None = None) -> dict:
    errors: list[str] = []
    report = {
        "contract": "native-svg-v1",
        "svg": str(svg_path),
        "scene": str(scene_path) if scene_path else None,
        "status": "FAIL",
        "errors": errors,
        "counts": {},
        "limits": [
            "Structural checks do not establish scientific validity, aesthetic quality, or journal compliance.",
            "Endpoint checks validate declared IDs, not the geometric position of arrow tips.",
            "Passing does not establish font availability or compatibility with every SVG editor.",
        ],
    }
    try:
        raw = svg_path.read_text(encoding="utf-8")
    except (OSError, UnicodeError) as exc:
        errors.append(f"Cannot read SVG: {exc}")
        return report
    # Do not process entities, external DTDs, or linked stylesheets.
    if re.search(r"<!\s*(DOCTYPE|ENTITY)\b", raw, re.I):
        errors.append("DOCTYPE/entity declarations are outside the native SVG contract.")
        return report
    if re.search(r"<\?xml-stylesheet\b", raw, re.I):
        errors.append("Linked xml-stylesheet processing instructions are forbidden.")
    try:
        root = ET.fromstring(raw)
    except ET.ParseError as exc:
        errors.append(f"Invalid XML: {exc}")
        return report
    if root.tag not in {"svg", f"{{{SVG_NS}}}svg"}:
        errors.append("Root must be an SVG element in the SVG namespace (or unprefixed SVG).")

    for dimension in ("width", "height"):
        value = root.get(dimension, "")
        match = PHYSICAL_SIZE.fullmatch(value)
        if not match or not math.isfinite(float(match.group(1))) or float(match.group(1)) <= 0:
            errors.append(f"{dimension} must be a finite positive physical length in mm or pt; got {value!r}.")
    try:
        viewbox = [float(token) for token in re.split(r"[\s,]+", root.get("viewBox", "").strip())]
        if len(viewbox) != 4 or not all(math.isfinite(value) for value in viewbox) or min(viewbox[2:]) <= 0:
            raise ValueError
        report["viewBox"] = viewbox
    except ValueError:
        errors.append("viewBox must contain four finite numbers with positive width and height.")

    elements = list(root.iter())
    counts = Counter(local_name(element.tag) for element in elements)
    report["counts"] = dict(sorted(counts.items()))
    identifiers: dict[str, ET.Element] = {}
    references: list[tuple[str, str]] = []
    for element in elements:
        name = local_name(element.tag)
        identifier = element.get("id")
        location = f"<{name}>" + (f" id={identifier!r}" if identifier else "")
        if identifier is not None:
            if not identifier or re.search(r"\s", identifier):
                errors.append(f"Invalid empty/whitespace ID in {location}.")
            elif identifier in identifiers:
                errors.append(f"Duplicate ID: {identifier!r}.")
            else:
                identifiers[identifier] = element
        if name.lower() in {"image", "feimage", "foreignobject", "script"}:
            errors.append(f"Forbidden native-SVG element: {location}.")
        hrefs = []
        for attribute, value in element.attrib.items():
            attr_name = local_name(attribute).lower()
            if attr_name.startswith("on"):
                errors.append(f"Event-handler attribute {attribute!r} is forbidden in {location}.")
            if attr_name == "href":
                hrefs.append(value)
                if not value.startswith("#") or len(value) < 2:
                    errors.append(f"Only local fragment hrefs are allowed in {location}; got {value!r}.")
                else:
                    references.append((value[1:], location))
            # CSS presentation attributes can also contain resource references.
            css = normalized_css(value)
            if re.search(r"@import\b", css, re.I):
                errors.append(f"CSS imports are forbidden in {location}.")
            for match in CSS_URL.finditer(css):
                target = match.group(2).strip()
                if target.startswith("#") and len(target) > 1:
                    references.append((target[1:], location))
                else:
                    errors.append(f"External/data CSS URL is forbidden in {location}: {target!r}.")
        if name == "use" and not hrefs:
            errors.append(f"Unresolved <use> without href in {location}.")
        if name == "style":
            css = normalized_css("".join(element.itertext()))
            if re.search(r"@import\b", css, re.I):
                errors.append("CSS @import is forbidden in <style>.")
            for match in CSS_URL.finditer(css):
                target = match.group(2).strip()
                if target.startswith("#") and len(target) > 1:
                    references.append((target[1:], "<style>"))
                else:
                    errors.append(f"External/data CSS URL is forbidden in <style>: {target!r}.")
    for target, location in references:
        if target not in identifiers:
            errors.append(f"Unresolved local reference #{target} in {location}.")

    live_text = [element for element in elements if local_name(element.tag) == "text" and "".join(element.itertext()).strip()]
    groups = {key: element for key, element in identifiers.items() if local_name(element.tag) == "g"}
    report["live_text_elements"] = len(live_text)
    report["named_groups"] = len(groups)
    if not live_text:
        errors.append("No nonempty editable <text> elements; outlined text does not meet this contract.")
    if not groups:
        errors.append("No named <g> groups for editable entities.")

    if scene_path is not None:
        try:
            scene = json.loads(scene_path.read_text(encoding="utf-8"))
        except (OSError, UnicodeError, json.JSONDecodeError) as exc:
            errors.append(f"Cannot read scene JSON: {exc}")
            scene = None
        if scene is not None:
            _audit_scene(scene, groups, errors, report)
    else:
        report["scene_check"] = "not run: no --scene supplied"
    # Optional endpoint annotations are validated even without a scene file.
    for key, group in groups.items():
        for attribute in ("data-source", "data-target"):
            target = group.get(attribute)
            if target is not None and target not in groups:
                errors.append(f"Group {key!r} has unresolved {attribute}={target!r}.")
    report["status"] = "FAIL" if errors else "PASS"
    return report


def _audit_scene(scene: object, groups: dict, errors: list, report: dict) -> None:
    if not isinstance(scene, dict):
        errors.append("Scene must be a JSON object.")
        return
    if scene.get("mode") not in {"mechanism", "animal-workflow"}:
        errors.append("Scene mode must be mechanism or animal-workflow.")
    objects, edges = scene.get("objects"), scene.get("edges")
    if not isinstance(objects, list) or not objects:
        errors.append("Scene objects must be a nonempty list.")
        return
    if not isinstance(edges, list):
        errors.append("Scene edges must be a list (possibly empty).")
        return
    object_ids = set()
    used_ids = set()
    for item in objects:
        if not isinstance(item, dict):
            errors.append("Every scene object must be a JSON object.")
            continue
        identifier = item.get("id")
        if not isinstance(identifier, str) or not identifier or re.search(r"\s", identifier):
            errors.append("Each scene object needs a nonempty ID without whitespace.")
            continue
        if identifier in used_ids:
            errors.append(f"Duplicate scene ID: {identifier!r}.")
        used_ids.add(identifier)
        object_ids.add(identifier)
        for field in ("label", "kind"):
            if not isinstance(item.get(field), str) or not item[field].strip():
                errors.append(f"Scene object {identifier!r} needs a nonempty {field}.")
        if identifier not in groups:
            errors.append(f"Scene object {identifier!r} has no corresponding SVG <g>.")
    for edge in edges:
        if not isinstance(edge, dict):
            errors.append("Every scene edge must be a JSON object.")
            continue
        identifier = edge.get("id")
        if not isinstance(identifier, str) or not identifier or re.search(r"\s", identifier):
            errors.append("Each scene edge needs a nonempty ID without whitespace.")
            continue
        if identifier in used_ids:
            errors.append(f"Duplicate scene ID: {identifier!r}.")
        used_ids.add(identifier)
        if identifier not in groups:
            errors.append(f"Scene edge {identifier!r} has no corresponding SVG <g>.")
        for field in ("relation", "evidence"):
            if not isinstance(edge.get(field), str) or not edge[field].strip():
                errors.append(f"Scene edge {identifier!r} needs a nonempty {field}.")
        if not isinstance(edge.get("label"), str):
            errors.append(f"Scene edge {identifier!r} needs a string label (empty is allowed).")
        for field in ("source", "target"):
            endpoint = edge.get(field)
            if not isinstance(endpoint, str) or endpoint not in object_ids:
                errors.append(f"Scene edge {identifier!r} has unresolved {field}={endpoint!r}.")
            group = groups.get(identifier)
            if group is not None and group.get(f"data-{field}") is not None and group.get(f"data-{field}") != endpoint:
                errors.append(f"SVG edge {identifier!r} data-{field} disagrees with scene.")
    report["scene_check"] = {"mode": scene.get("mode"), "objects": len(objects), "edges": len(edges)}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("svg", type=Path)
    parser.add_argument("--scene", type=Path, help="Optional semantic scene JSON for object/edge ID checks")
    parser.add_argument("--report", type=Path, help="Write the machine-readable audit result as JSON")
    args = parser.parse_args()
    report = audit(args.svg, args.scene)
    if args.report:
        try:
            args.report.parent.mkdir(parents=True, exist_ok=True)
            args.report.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        except OSError as exc:
            print(f"FAIL: cannot write report: {exc}", file=sys.stderr)
            return 1
    print(f"{report['status']}: native SVG contract — {args.svg}")
    for error in report["errors"]:
        print(f"- {error}")
    print("Structural audit only; inspect science, arrow geometry, and rendered appearance separately.")
    return 0 if report["status"] == "PASS" else 1


if __name__ == "__main__":
    sys.exit(main())
