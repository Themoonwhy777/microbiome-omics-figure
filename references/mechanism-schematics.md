# Mechanism Schematics: Biology First, Editable Vectors

Read for mechanism diagrams, biological process diagrams, organ/cell cutaways, or a schematic panel beside omics data. A mechanism schematic may explain one local process; it need not summarize the whole paper like a graphical abstract. Keep quantitative omics figures as the default when no schematic is requested. For experimental schedules, also read `animal-workflows.md`.

## Translate the Reference Image into Decisions

The user's example is an explanatory physical-process schematic: simple recognizable objects, a meaningful large boundary, short labels, and curved arrows connecting spatially separated events. Borrow that visual grammar, not its laser/ultrasound content or exact artwork.

- Use restrained organic vector silhouettes for microbes, cells, organs, animals and devices; avoid treating every biological actor as a labeled rectangle.
- Let a boundary mean something: lumen versus tissue, extracellular versus intracellular, instrument versus sample. A rounded rectangle used only to decorate a background is optional and often unnecessary.
- Establish one dominant reading route, with a magnified local process or branch only when needed. Preserve room around arrowheads and labels.
- Use color to identify actors or biological roles. Reserve the strongest accent for the focal process; context structures can remain neutral. Use the same named color registry as the accompanying data figures.
- A gradient may explain a beam, localized energy or a soft conceptual region. Keep it subtle, editable and explicitly schematic; do not imply a measured spatial concentration, temperature field or effect magnitude without data.
- Improve on the reference where useful: tighter label alignment, more consistent line weight, fewer repeated labels and no unrelated colored particles.

## Build an Evidence Map Before Geometry

Extract entities and relationships from supplied results, methods or cited literature. For a new diagram, retain a compact ledger beside the artwork:

```text
entities: id | label | biological_type | compartment | color_key | source
links: id | from | to | relation | evidence_status | source | visible_wording
```

Useful `relation` values: `process`, `transport`, `activation`, `inhibition`, `association`, `measurement`, `intervention`, `sequence`. `evidence_status` can be `study_supported`, `literature_background`, `proposed`, or `unresolved`. A source can be a supplied result, figure/panel, method paragraph, reference or explicitly declared design assumption; private paths belong in internal records only.

Read each edge as a sentence. Verify that its subject, verb, direction, compartment and evidential strength are all defensible. Distinguish an intervention that was administered from a downstream effect that was demonstrated. If only associations are available, make an association map or a visibly proposed model; avoid a confirmed-mechanism headline.

## Arrow Grammar: Relationship and Evidence Are Separate

| Meaning | Starting convention | What must be explicit |
|---|---|---|
| Process, material transport, temporal sequence | Solid arrow with a short verb when needed | What moves/changes, and whether the arrow is time, material or information flow |
| Study-supported activation or causal influence | Solid arrow | Evidence supports this directional claim in this system; not merely correlation |
| Inhibition | A line ending in a perpendicular bar | The source inhibits the named target/process; do not use a bar simply for a lower abundance |
| Measured association | Undirected line | Association type or a legend; sign if needed |
| Proposed directional mechanism | Dashed arrow | “Proposed” or “hypothesized” label/key and appropriately qualified claim |
| Measurement or assay output | Thin arrow to a clearly labeled readout | “Measured by”, “profiled by”, or equivalent when ambiguity exists |
| Zoom/inset connector | Unheaded leader or explicit magnification connector | It identifies a location, not a biological effect |

These are defaults, not universal pathway notation. Follow an established notation when the task requires it and provide a key for non-obvious symbols. Use arrowhead form and labels for meaning; use line style for evidence only when that mapping is stated. Do not let a dashed line mean both “transport” and “uncertain” in the same figure. Solid arrows for time or instrument processes do not claim experimental biological causation.

Do not convert lower relative abundance into inhibition, a taxon–metabolite correlation into synthesis, a predicted gene into measured activity, or a rescue result into proof of every intermediate step. Mark literature context separately from the study's own evidence where that distinction affects interpretation.

## Choose a Biological Layout

- **Compartment cross-section:** lumen → barrier → tissue/cell. Best when location and transport matter; draw boundaries first, then place actors on the correct side.
- **Local process with an inset:** host or organ context plus a larger cellular/molecular process. Connect the inset to its true location without making the connector look like a pathway edge.
- **Short causal chain:** intervention → supported mediator → phenotype. Use only when each claimed link is supported; uncertain intermediates stay visibly proposed.
- **Association-to-validation hybrid:** keep discovery associations in one region and intervention/readout evidence in another. A labeled study progression arrow can link regions without claiming that every discovery edge was validated.
- **Before/after state:** compare the same anatomy and entities with consistent positions. Identify which changes are measured and which are conceptual; repeated decorative icons must not imply measured counts.

Use a topological sketch before detailed drawing: compartments, focal actors, entry/exit routes, arrows and label zones. A membrane-crossing arrow must represent a source-supported or explicitly proposed relationship; distinguish physical transport from a general influence whose route is unresolved. A receptor belongs on the relevant boundary; the extracellular ligand and intracellular downstream actor should remain on the correct sides. Show a nucleus only when relevant. Do not invent anatomic or molecular detail to fill space.

Keep object size symbolic unless a scale is deliberately encoded. A larger bacterium must not silently suggest higher abundance; a thicker arrow must not silently suggest stronger flux. Use a label or legend when relative size has meaning.

## Organic Vector Construction

Use a small shared icon vocabulary with a consistent view, outline weight, corner treatment and level of detail. A schematic is easier to read when every object has only the detail needed for identity.

| Object | Useful native-vector construction | Common failure |
|---|---|---|
| Rod/coccus/phage | Rounded contour or circle plus a few distinctive path details | Excessive cartoon faces, glossy shading or arbitrary species identity |
| Cell and membrane | Irregular closed Bézier path, optional nested contour | A generic blob suggesting a specific cell type without a label |
| Gut/organ context | Smooth outer silhouette and a few meaningful internal paths | A maze of folds or anatomically misleading cutaway |
| Mouse or other animal | Recognizable species silhouette with minimal features | Wrong species, oversized cute icon, or icon count implying sample size |
| Receptor/enzyme/metabolite | Simple labeled shape with a stable semantic role | Pretending a decorative shape is a verified molecular structure |
| Device, sample tube, assay | Minimal orthographic contour and a short label | Mixing perspective illustrations, emoji and flat icons |

Draw connectors after placing objects and label zones. Curved Bézier arrows help route around anatomy; use the fewest bends needed, consistent arrowheads and clear start/end attachment. Avoid tangencies with boundaries, arrowheads touching labels and crossings with no biological meaning. Place a reaction label next to the arrow shaft, not on its arrowhead.

When importing assets, inspect their real SVG contents and source license. Record `asset_id`, creator/library, exact source URL or original authorship, license/version, required attribution and modifications. Availability in an icon search or another skill is not permission to reuse it. Follow attribution and publication-license requirements; if permission is unclear, draw a new simple vector symbol or leave the asset out. Do not trace published figure artwork or use restricted commercial-library assets merely because a screenshot is available.

## Deliver Native Editability

The master must contain actual vector objects, not a raster image inside an SVG wrapper.

- Set a `viewBox` plus physical output width/height. Keep units and the final-size type hierarchy consistent with `visual-style.md`.
- Group semantically: `compartments`, `entities`, `connectors`, `labels`, `legend`. Give biological objects and links stable IDs; separate an object's label from its silhouette while keeping both in a logical group.
- Use `<path>`, `<circle>`, `<ellipse>`, `<rect>`, `<line>`, `<polygon>`, `<text>` and `<tspan>` as appropriate. Preserve live scientific text, including editable subscripts/superscripts and taxon italics.
- Prefer simple filled paths, strokes and native markers. Keep reusable symbols editable; expand linked instances on a separate compatibility copy if the target editor needs it.
- Avoid `foreignObject`, remote resources, external fonts, scripts and filter-heavy effects in a portable scientific SVG. A small number of native gradients can remain vectors; verify conversion behavior.
- Preserve the editable SVG and its generation source. Supply PDF for vector exchange plus PNG/TIFF preview when useful or requested. PDF alone does not guarantee editable groups, labels or icons.
- If a venue requires outlined text, export a separate submission copy and retain the live-text master. State any intentional raster layer and do not call that layer editable vector artwork.

## QA on the Actual Export

Review in this order and fix specific defects:

1. **Biology:** every object/link matches the ledger; boundaries, directions, inhibition targets and uncertain steps are correct. A reader cannot mistake association, analysis flow or a proposed link for demonstrated mechanism.
2. **Composition:** at thumbnail size, one focal process and a reading route are evident. Context icons do not dominate; arrows do not cross because of avoidable geometry.
3. **Final size:** labels, small structures, arrowheads and dashes remain distinct. No missing glyphs, collisions, ambiguous endpoints or gradient banding.
4. **Editability:** inspect XML for live text, semantic groups and native geometry. Check for embedded `<image>` elements. Where an editor is available, change one label and select/move one icon independently, then undo; otherwise report that editor-level behavior was not verified.
5. **Compatibility:** render the exported SVG and PDF themselves, not a separately recreated preview. Check that fonts, markers, masks and clipping agree. A successful XML parse is not a visual or biological pass.

Deliver the master, vector exchange/preview outputs, generation source, short edge/evidence ledger, asset provenance and a concrete visual review. A compact sidecar file may combine these records; do not create an elaborate report for a small schematic.
