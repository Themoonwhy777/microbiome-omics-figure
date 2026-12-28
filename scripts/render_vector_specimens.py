#!/usr/bin/env python3
"""Generate native editable vector templates, with no empirical study claims.

Run: python3 render_vector_specimens.py --out-dir /path/to/specimens
This script writes SVG, matching scene JSON and a skill revision record when available. Render/export the actual
SVG separately to PDF/PNG; do not redraw a preview with another backend.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

from vector_schematic import SVG, COLORS, bacterium, cell, mouse, tube


def scene(mode, title):
    return {
        "mode": mode,
        "title": title,
        "template": True,
        "study_data": False,
        "canvas": {"width_mm": 180, "height_mm": 90, "viewBox": [0, 0, 900, 450]},
        "objects": [], "edges": [],
        "source": "Original reusable schematic template; no study record supplied.",
        "provenance": [{
            "asset_id": "all-template-artwork",
            "creator": "Original paths created for this skill",
            "source": "scripts/vector_schematic.py and scripts/render_vector_specimens.py",
            "external_assets": False,
            "license": "No third-party artwork used; no third-party attribution required.",
            "modifications": "Native SVG paths, live labels and semantic groups.",
        }],
        "unresolved": [],
    }


def obj(svg, data, parent, id, label, kind, **attrs):
    data["objects"].append({"id": id, "label": label, "kind": kind})
    node = svg.group(id, parent, data_kind=kind, **attrs)
    svg.add("title", node).text = label
    return node, svg.group(f"{id}-shape", node)


def edge(svg, data, parent, id, source, target, relation, evidence, label,
         start, c1, c2, end, **kwargs):
    data["edges"].append({"id": id, "source": source, "target": target,
                          "relation": relation, "evidence": evidence, "label": label})
    node = svg.arrow(id, start, c1, c2, end, parent=parent,
                     source=source, target=target, relation=relation, evidence=evidence, **kwargs)
    svg.add("title", node).text = label
    return node


def write_pair(svg, data, directory, stem):
    svg.save(directory / f"{stem}.svg")
    (directory / f"{stem}.scene.json").write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def mechanism(directory):
    title = "Proposed microbiome-host model"
    svg, data = SVG(title), scene("mechanism", title)
    svg.label("title-label", 40, 30, title, size=17, weight="bold")
    svg.label("template-label", 860, 29, "TEMPLATE | NO STUDY DATA", size=11, anchor="end", fill=COLORS["warm"])

    compartments = svg.group("compartments")
    context = [
        ("lumen", "Lumen", 64, 142, COLORS["lumen"]),
        ("epithelium", "Epithelium", 206, 58, "#E8EEF0"),
        ("tissue", "Tissue", 264, 120, COLORS["tissue"]),
    ]
    for id, label, y, height, fill in context:
        g, shape = obj(svg, data, compartments, id, label, "compartment")
        svg.add("rect", shape, x=40, y=y, width=820, height=height, fill=fill)
        svg.label(f"{id}-label", 58, y + (height / 2 + 4 if id == "epithelium" else 25), label,
                  parent=g, size=13, fill=COLORS["muted"])
        if id == "epithelium":
            for index, x in enumerate(range(184, 836, 47)):
                svg.path(shape, f"M {x} 211 Q {x + 20} 203 {x + 40} 211 L {x + 40} 257 "
                         f"Q {x + 20} 265 {x} 257 Z", fill="#F8FAFA", stroke="#BECBCF", width=1)
    border = svg.group("compartment-outline")
    svg.add("rect", border, x=40, y=64, width=820, height=320, rx=10,
            fill="none", stroke="#A9B6BB", stroke_width=1.4)

    connectors = svg.group("connectors")
    entities = svg.group("entities")
    g, shape = obj(svg, data, entities, "microbe", "Microbe: TBD", "microbe", data_compartment="lumen")
    bacterium(svg, shape, 196, 139, scale=1.05)
    svg.label("microbe-label", 196, 182, "Microbe: TBD", parent=g, anchor="middle")

    g, shape = obj(svg, data, entities, "metabolite", "Candidate metabolite: TBD", "metabolite", data_compartment="lumen")
    svg.path(shape, "M 475 120 L 491 129 L 491 148 L 475 157 L 459 148 L 459 129 Z",
             fill="#D8A184", stroke="#95623F", width=1.5)
    svg.label("metabolite-label", 475, 182, "Candidate metabolite: TBD", parent=g, anchor="middle")

    g, shape = obj(svg, data, entities, "host-response", "Host response: TBD", "host_response", data_compartment="tissue")
    cell(svg, shape, 687, 314, scale=0.87)
    svg.label("host-response-label", 687, 369, "Host response: TBD", parent=g, anchor="middle")

    link = edge(svg, data, connectors, "microbe-metabolite", "microbe", "metabolite", "influence", "proposed",
                "Proposed influence; metabolite identity and production route unresolved",
                (242, 133), (305, 106), (382, 106), (447, 133), dashed=True)
    svg.label("microbe-metabolite-label", 345, 100, "Proposed", parent=link, anchor="middle", fill=COLORS["muted"])
    link = edge(svg, data, connectors, "metabolite-response", "metabolite", "host-response", "influence", "proposed",
                "Proposed influence; not an asserted transport route or measured host effect",
                (508, 136), (630, 135), (686, 217), (686, 273), dashed=True)
    svg.label("metabolite-response-label", 692, 157, "Proposed influence\nMechanism: TBD", parent=link,
              size=13, fill=COLORS["muted"])

    notes = svg.group("legend-and-notes")
    svg.path(notes, "M 42 407 L 88 407", stroke=COLORS["muted"], width=1.7, stroke_dasharray="6 4")
    svg.label("key-label", 102, 411, "Proposed link; not evidence of causation or transport.", parent=notes, size=12)
    svg.label("template-note", 40, 434, "Replace actors and relationships only from the study record. No outcomes are measured here.",
              parent=notes, size=11.5, fill=COLORS["muted"])
    data["unresolved"] = ["microbe identity", "metabolite identity", "microbe-metabolite relationship",
                           "mechanism linking metabolite to host", "host response", "evidence for both proposed links"]
    data["scientific_scope"] = {
        "compartments": "Generic lumen-epithelium-tissue context; replace for the actual system.",
        "arrows": "Proposed influence only; no demonstrated causation, production, transport or measured response.",
        "shapes": "Symbolic identities; no quantity, chemical structure or detailed cell anatomy is encoded.",
    }
    write_pair(svg, data, directory, "mechanism")


def animal_workflow(directory):
    title = "Animal study workflow template"
    svg, data = SVG(title), scene("animal-workflow", title)
    svg.label("title-label", 40, 30, title, size=17, weight="bold")
    svg.label("template-label", 860, 29, "TEMPLATE | NO STUDY DATA", size=11, anchor="end", fill=COLORS["warm"])
    svg.label("model-note", 40, 64, "Model, sex, age: TBD", size=13, fill=COLORS["muted"])

    reference = svg.group("time-reference")
    g, shape = obj(svg, data, reference, "study-progression", "Study progression (not to scale)", "non_scale_time_direction")
    svg.path(shape, "M 250 84 L 840 84", stroke="#77858C", width=1.5)
    svg.path(shape, "M 844 84 L 834 80 L 834 88 Z", fill="#77858C", stroke="none", width=0)
    svg.label("study-progression-label", 250, 64, "Study progression (not to scale)", parent=g, size=13)
    svg.label("setup-phase-label", 280, 115, "Setup", anchor="middle", size=13, weight="bold")
    svg.label("intervention-phase-label", 492, 115, "Intervention", anchor="middle", size=13, weight="bold")
    svg.label("readout-phase-label", 742, 115, "Collection and readout", anchor="middle", size=13, weight="bold")

    backbones = svg.group("lane-backbones")
    connectors = svg.group("connectors")
    entities = svg.group("entities")
    data["event_table"] = []
    data["groups"] = []
    for suffix, name, y, color in [("a", "Group A: TBD", 184, COLORS["blue"]), ("b", "Group B: TBD", 304, COLORS["warm"])]:
        lane = svg.group(f"lane-{suffix}", entities)
        svg.path(backbones, f"M 224 {y} L 846 {y}", stroke="#D4DCDF", width=1.2)
        g, shape = obj(svg, data, lane, f"group-{suffix}", name, "group_placeholder")
        mouse(svg, shape, 129, y + 3, scale=0.62, color="#8E9BA1")
        svg.label(f"group-{suffix}-label", 40, y - 36, name, parent=g, fill=color, weight="bold")
        svg.label(f"group-{suffix}-n-label", 40, y + 45, "n: TBD; unit: TBD", parent=g, size=12, fill=COLORS["muted"])

        g, shape = obj(svg, data, lane, f"setup-{suffix}", "Setup: TBD", "setup_placeholder")
        svg.ellipse(shape, 280, y, 5.5, 5.5, fill="#FFFFFF", stroke=color, width=1.6)
        svg.label(f"setup-{suffix}-label", 280, y - 28, "Setup: TBD", parent=g, anchor="middle")
        svg.label(f"setup-{suffix}-time-label", 280, y + 37, "Time: TBD", parent=g, anchor="middle", size=12, fill=COLORS["muted"])

        g, shape = obj(svg, data, lane, f"intervention-{suffix}", "Intervention: TBD", "intervention_placeholder")
        svg.add("rect", shape, x=426, y=y - 7, width=132, height=14, rx=2,
                fill=color, stroke="none", fill_opacity=0.18)
        svg.path(shape, f"M 426 {y - 9} L 426 {y + 9} M 558 {y - 9} L 558 {y + 9}", stroke=color, width=1.7)
        svg.label(f"intervention-{suffix}-label", 492, y - 28, "Intervention: TBD", parent=g, anchor="middle", fill=color)
        svg.label(f"intervention-{suffix}-dose-label", 492, y + 37, "Dose / route: TBD\nSchedule: TBD", parent=g,
                  anchor="middle", size=12, fill=COLORS["muted"])

        g, shape = obj(svg, data, lane, f"sample-{suffix}", "Sample: TBD", "sample_placeholder")
        tube(svg, shape, 674, y, scale=0.8, color=color)
        svg.label(f"sample-{suffix}-label", 674, y + 37, "Sample: TBD\nTime: TBD", parent=g,
                  anchor="middle", size=12, fill=COLORS["muted"])

        g, shape = obj(svg, data, lane, f"assay-{suffix}", "Assay / readout: TBD", "assay_placeholder")
        svg.add("rect", shape, x=789, y=y - 17, width=28, height=34, rx=1,
                fill="#FFFFFF", stroke="#94A3AB", stroke_width=1.2)
        svg.path(shape, f"M 795 {y - 8} L 811 {y - 8} M 795 {y} L 811 {y} M 795 {y + 8} L 807 {y + 8}",
                 stroke="#94A3AB", width=1.2)
        svg.label(f"assay-{suffix}-label", 803, y + 37, "Assay: TBD\nReadout: TBD", parent=g,
                  anchor="middle", size=12, fill=COLORS["muted"])

        for part, source, target, x_start, x_end, relation in [
            ("setup-intervention", f"setup-{suffix}", f"intervention-{suffix}", 296, 416, "sequence"),
            ("intervention-sampling", f"intervention-{suffix}", f"sample-{suffix}", 568, 654, "sequence"),
            ("sample-assay", f"sample-{suffix}", f"assay-{suffix}", 694, 779, "measurement"),
        ]:
            edge(svg, data, connectors, f"{part}-{suffix}", source, target, relation, "template",
                 "Schematic workflow; actual event and time not supplied", (x_start, y),
                 (x_start + 20, y), (x_end - 20, y), (x_end, y), color="#8B989F", width=1.4)
        data["groups"].append({"id": f"group-{suffix}", "name": name, "n": None, "experimental_unit": None,
                               "role": None, "species": None, "randomization": "not supplied", "blinding": "not supplied"})
        for part, event_type in [("setup", "phase"), ("intervention", "intervention"), ("sample", "sampling_type_unresolved"), ("assay", "assay")]:
            data["event_table"].append({
                "event_id": f"{part}-{suffix}", "group_id": f"group-{suffix}",
                "start_time": None, "end_time": None, "time_unit": None,
                "event_type": event_type, "label": f"{part.capitalize()}: TBD",
                "source": "template only", "status": "unresolved",
            })

    notes = svg.group("legend-and-notes")
    svg.label("endpoint-note", 40, 402, "Randomization / blinding: not supplied. Terminal collection / humane endpoints: TBD.",
              parent=notes, size=12, fill=COLORS["muted"])
    svg.label("template-note", 40, 429, "Not a protocol. Mouse icons are placeholders; no study parameters or results are supplied.",
              parent=notes, size=11.5, fill=COLORS["muted"])
    data["time_geometry"] = {"kind": "phase", "to_scale": False, "time_origin": None,
                             "interval_bar_meaning": "Placeholder for an intervention period; no continuous administration implied."}
    data["unresolved"] = ["species/model", "strain/substrain", "sex", "age", "actual groups and comparator",
                           "experimental unit", "group sample sizes", "intervention", "dose", "route", "schedule",
                           "sampling types and times", "assays and readouts", "terminal collection/cohorts",
                           "humane endpoints", "randomization", "blinding"]
    write_pair(svg, data, directory, "animal-workflow")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out-dir", type=Path, required=True)
    parser.add_argument("--mode", choices=["all", "mechanism", "animal-workflow"], default="all")
    args = parser.parse_args()
    args.out_dir.mkdir(parents=True, exist_ok=True)
    if args.mode in {"all", "mechanism"}:
        mechanism(args.out_dir)
    if args.mode in {"all", "animal-workflow"}:
        animal_workflow(args.out_dir)
    helper = Path(__file__).resolve().with_name("skill_version.py")
    if helper.is_file() and (helper.parent.parent / "SKILL.md").is_file():
        qa = args.out_dir / "qa" / "skill-version.json"
        result = subprocess.run([sys.executable, str(helper), "--record", str(qa)], stdout=subprocess.DEVNULL)
        if result.returncode:
            print("Check the skill revision before delivery.", file=sys.stderr)
    print(f"Wrote native SVG + scene JSON template(s) to {args.out_dir}")


if __name__ == "__main__":
    main()
