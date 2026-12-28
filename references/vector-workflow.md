# Native Vector Workflow

Use for editable mechanism diagrams, animal workflows and schematic parts of graphical abstracts. This is a drawing workflow, not an image-generation prompt. Read `mechanism-schematics.md` or `animal-workflows.md` for the corresponding scientific structure.

## Choose the Appropriate Route

| Request | Default route | Editable master |
|---|---|---|
| Data-driven omics plot | Existing R/Python plotting workflow | Plot source + vector export |
| Mechanism / biological process / instrument principle | Native SVG paths, shapes and live text | Grouped SVG + source + scene ledger |
| Animal schedule / methods workflow | Source event table → timeline/group geometry | Grouped SVG + event/group records |
| Complex organ illustration beyond the available shapes | Individually licensed SVG asset or custom drawing | Native objects with provenance |
| Concept image or requested raster artwork | Available image-generation workflow, followed by inspection | State raster limitations; never relabel it native SVG |

The included paths are intentionally simple. Do not force a realistic organ or detailed anatomy into the small icon set; use a suitable licensed vector or draw the required structure. AI concepts may help explore composition, but bitmap tracing does not recover semantic groups or trustworthy biological detail. Text, relationships and critical structures must be built as editable objects for a vector request.

## Practical Sequence

1. Make a compact scene ledger before drawing. Prefer existing manuscript/protocol facts; label hypotheses and unknowns. Specify final physical size, reading direction, compartments or group lanes, and label zones.
2. Sketch the major geometry with a few objects. Check that labels fit at final print size before detailing contours. Start from spatial anatomy or actual study time, not a generic row of cards.
3. Choose one icon vocabulary and named colors. Neutral context + one focal accent is a useful start, not a fixed color quota. A second accent can distinguish another role/group. Use text and line shape so color is not the only cue.
4. Draw native objects with stable IDs, separating silhouette and labels within each group. Draw connectors after object placement and check their actual endpoints. Keep arrows separate from entities and avoid crossing required labels.
5. Save the SVG master and source ledger; run the structural audit. Export PDF/PNG if supported, then visually inspect the actual SVG and PDF. Correct specific defects; record observations, not a fabricated aesthetic score.

For a supplied reference, identify its useful grammar: scale relationships, biological boundaries, curved connectors, icon simplification and label placement. Preserve user-confirmed structure during a style-only edit. Do not copy published artwork or automatically inherit an unrelated mechanism from a reference image.

## Runnable Starting Points

Run from the skill directory; these generate explicitly labeled templates, not study results:

```bash
python3 scripts/render_vector_specimens.py --out-dir /tmp/vector-specimens
python3 scripts/audit_native_svg.py /tmp/vector-specimens/mechanism.svg \
  --scene /tmp/vector-specimens/mechanism.scene.json \
  --report /tmp/vector-specimens/mechanism.audit.json
python3 scripts/audit_native_svg.py /tmp/vector-specimens/animal-workflow.svg \
  --scene /tmp/vector-specimens/animal-workflow.scene.json
```

`vector_schematic.py` supplies small native geometry/icon helpers. `render_vector_specimens.py` demonstrates two compositions and sidecars; copy/adapt its source for the actual study. They use Python's standard library and require no remote API. The coordinates are editable drawing decisions, not a general automatic layout engine. Replace all unresolved study labels from sources before treating a specimen as a manuscript figure.

The optional PDF exporter uses `svglib`, `reportlab`, and `pypdf`; add `pypdfium2` for PNG preview. Check availability first and use the project's dependency process if needed. It does not install packages itself. For complex SVG features, a verified Inkscape/Illustrator export may be more faithful; keep the master and inspect conversion differences. No raster fallback may silently satisfy a vector request.

```bash
python3 scripts/export_native_svg.py /tmp/vector-specimens/mechanism.svg \
  --scene /tmp/vector-specimens/mechanism.scene.json --png --dpi 180
```

This checks page size, extracted text and image objects, then renders the actual PDF. Its PNG is a review copy. Also open/render the actual SVG to catch converter differences. PDF text being extractable does not prove every glyph rendered correctly. Base fonts may remain unembedded; check the export report and the venue's requirements. Preserve the live-text SVG if a submission copy requires font embedding or outlines. Do not promise `.ai` or element-level PPTX by merely renaming or embedding an SVG.

## Scene Sidecar and Audit Scope

The helper's optional JSON schema is deliberately small:

```json
{
  "mode": "mechanism",
  "objects": [{"id": "microbe", "label": "Candidate strain", "kind": "bacterium"}],
  "edges": [],
  "unresolved": ["Strain identity and evidence to supply"],
  "provenance": [{"asset_id": "microbe", "source": "original native paths", "license": "no imported asset"}]
}
```

For each edge, use `id`, `source` and `target` (object IDs), `relation`, `evidence`, and `label`. All object and edge IDs must match SVG `<g id="...">` groups. Optional `data-source` and `data-target` attributes are cross-checked. Add source references, compartments, event tables, group metadata, colors and notes as the task requires. `mode` is `mechanism` or `animal-workflow`; use `mechanism` for an apparatus/principle schematic. For a mixed data figure, audit the native schematic subfile rather than applying this no-raster contract to legitimate microscopy panels.

The audit requires physical dimensions in mm/pt, a valid viewBox, live text and named groups. It rejects image elements, scripts, foreignObject, external resources, duplicate IDs and unresolved references. It checks declared edge IDs/relationships, **not geometric attachment, biological validity, overlapping text, concealed paths or universal editor support**. A pass is one part of QA. Where available, open an editor and change a label, move one icon, and select one arrow independently; report if that check was not performed.

## Assets and Provenance

Prefer original simple symbols for generic microbes, cells, mice and tubes. For specialty anatomy:

- [Bioicons](https://github.com/duerrsimon/bioicons): inspect the chosen SVG and its individual author/license record; website code licensing does not license every icon. Its [submission guidance](https://bioicons.com/submit/) requires real SVG, excluding raster textures and traced raster art.
- [Servier Medical Art](https://smart.servier.com/how-to-cite-servier-medical-art/): the current official illustrations use CC BY 4.0 and require attribution. Verify the downloaded asset's version/terms, especially through third-party mirrors.
- Commercial libraries: use only assets the user can lawfully export under the applicable license. Do not assume a screenshot or another skill grants publication rights.

Record asset ID, source URL, creator, exact license, attribution and changes. Match viewpoint, stroke weight, palette and detail across assets. Converting an emoji to a path does not make it a scientifically appropriate or license-cleared icon.

## What Public Skills Contribute

Checked 2026-10-15 against original repositories; representative examples, not a market ranking or live API benchmark:

- [K-Dense scientific-schematics](https://github.com/K-Dense-AI/scientific-agent-skills/blob/main/skills/scientific-schematics/SKILL.md): borrow saved revision/review logs. Its documented pipeline generates PNG, so do not inherit it as a vector exporter or treat its heuristic score as journal approval.
- [cell-image-skill](https://github.com/butterflylittle/cell-image-skill/blob/main/SKILL.md): borrow explicit entity/relationship lists, exact visible labels and differentiation of native, hybrid and reconstructed SVG. Keep native vectors the default for this skill's biological schematics instead of requiring raster generation first.
- [SciAgent schematics](https://github.com/jaechang-hits/SciAgent-Skills/blob/main/skills/scientific-writing/scientific-schematics/SKILL.md): borrow diagram-type selection and a coherent biological icon vocabulary; its guide is not itself a renderer.
- [K-Dense scientific-visualization](https://github.com/K-Dense-AI/scientific-agent-skills/blob/main/skills/scientific-visualization/SKILL.md): borrow export validation and explicit data/uncertainty records while retaining this user's R-first omics workflow.
- [science-illustrations-skill](https://github.com/shreyas-makes/science-illustrations-skill/blob/main/SKILL.md): borrow source-backed content checks and no-fabricated-evidence rules; its image-generation route remains raster.

Adopt useful workflow ideas without copying entire skills, volatile model names, unsupported universal journal rules or external code/assets without their licenses. Scientific, visual and structural review remain separate.
