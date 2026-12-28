# QA Contract

Apply the checks that fit the requested deliverable. For discussion and review-only tasks follow [reading checks](reading-checks.md) and report what the available material supports. Run production checks on actual outputs.

## Preflight

- Confirm the final claim matches the panel map.
- Confirm every panel has an input table, source-backed entity/event record, or explicit missing-data note appropriate to its mode.
- Confirm sample, genome, taxon, gene, and feature IDs match across tables.
- Confirm backend and export targets are fixed.
- Run `scripts/check_figure_env.R` for R workflows.
- For graphical abstracts, confirm a graphical-abstract contract and storyboard exist before drawing.

## Statistical QA

- Show `n` for every group-level comparison.
- Name the test or model and the comparison direction.
- Include adjusted P values when testing many taxa, genes, pathways, proteins, metabolites, or genomes.
- Use effect sizes or confidence intervals where possible.
- For beta diversity, report distance metric, PERMANOVA context, and beta-dispersion caveat.
- For differential abundance, record transform, filtering threshold, and prevalence threshold.
- For ML panels, separate training, validation, and held-out results.

## Biological QA

- Taxonomy ranks are consistent and marked when mixed.
- MAG/SAG/isolate quality thresholds are visible or stated.
- HGT/mobile element/phage-host links encode confidence and evidence type.
- Functional heatmaps identify database and feature type, such as KEGG, eggNOG, CAZy, AMR, BGC, defense, or protein family.
- Multi-omics plots show missingness across layers.
- Tree annotations match tip IDs and do not imply unsupported causality.
- Graphical abstract objects map to real organisms, habitats, assays, genes, pathways, metabolites, or outcomes from the study.

## Visual QA

- Panel letters are aligned and outside data regions.
- No text overlaps axes, points, heatmap cells, legends, or neighboring panels.
- Axis titles include units and transforms.
- Legends are ordered biologically and do not overflow.
- Color meaning is stable across panels.
- Other, missing/unassessed, observed zero and low confidence have distinct documented meanings; colors do not silently conflate them.
- Continuous palettes are not rainbow palettes.
- Heatmap labels are readable at final journal dimensions.
- For graphical abstracts, a brief glance reveals the route; necessary biological identities remain legible. Label count is a heuristic, not a hard quota.

## Export QA

- Export SVG and/or PDF with editable text unless the journal requires outlined text.
- Supply target-required formats and resolution at the final dimensions; do not equate 600 dpi with universal journal compliance.
- Open or inspect final files for clipped labels, missing glyphs, blank panels, and legend overflow.
- Preserve source-data tables beside the figure output.
- For full bundles run `Rscript scripts/validate_figure_package.R --dir <bundle>`. Auto mode uses source_data, source_artwork or both (hybrid). Specify `--mode data-figure|graphical-abstract|hybrid` for unusual packages, e.g. a pure diagram with an event table. Use `--vector-only` when raster delivery is outside scope. Data and hybrid bundles require plotting source. Separate QA and source folders from delivered figures. This checks file roles and presence only.
- For requested editable schematics/workflows, deliver actual vector source artwork. A reconstruction plan alone does not fulfill an execution request.
- For native SVG, run `scripts/audit_native_svg.py` with its scene sidecar when available. Inspect actual rendered SVG/PDF too; XML validation does not establish visual quality or editor compatibility. See `vector-workflow.md`.
- For animal workflows, compare the drawing with the source event table, group counts, experimental unit, time scale and terminal versus longitudinal sampling.

## Privacy QA

- Do not include local PDF paths, private filenames, or internal template names in captions, manuscripts, slide text, reports, or code comments.
- Exact local paths may appear in internal logs or audit notes only when the user asks for them.

## Delivery QA

For a completed figure task, report:

- Output files created.
- Backend and key packages used.
- Any warnings, missing optional dependencies, or manual checks not performed.
- Remaining assumptions that affect interpretation.

## Perceptual Review (for actual figure outputs)

For substantial work, record observations of the actual latest export in `qa/visual_review.md`. Link the review to the page, placement width and current file hash when available. Regenerate proofs after edits, including color views. Cite the source for the key comparison and note any unresolved mismatches.

| Review | Required observation | Repair trigger |
|---|---|---|
| Thumbnail / whole composition | First focal point and reading route | Decorative schematic, giant header or saturated context dominates evidence |
| Intended final size | Necessary text, marks, uncertainty and labels | Any overlap, cropping, unreadable required label or tiny bubble overprint |
| Panel geometry | Aligned comparisons and useful area allocation | Large dead regions, compressed locus, arbitrary equal grid |
| Color semantics | Exact registry and scale limits | Remapped entities, unkeyed colors, inconsistent limits or missing=zero |
| Color-vision review | Normal, deuteranopia/protanopia; other modes if relevant | Groups cannot be followed without hue, tiny marks disappear |
| Enlargement / file inspection | Font rendering, raster tiles, clipping, editability | Missing glyphs, replaced fonts, rasterized labels, dropped elements |

For substantial redesign, record the chosen layout and why it beat the alternative. Fix confirmed visual defects and re-render, normally in a focused first revision followed by verification; additional iterations need a specific unresolved defect. If inspection tools are unavailable, deliver the useful files and state which visual checks remain unperformed. Never claim “visually passed” from file existence, valid XML, or an automated numeric score alone.

A prettier result must preserve data, denominators, thresholds, pairing, axis meaning, uncertainty and negative results. If an analytic change was requested, audit it separately from visual revision.

## Checks on the exported PDF

From the skill directory, adapt the page and expected size to the job. Use a separate output folder for each version or placement. Neither helper installs dependencies or sends data elsewhere.

```bash
python3 scripts/proof_pdf.py figure.pdf --page 1 --width-mm 180 --placed-width-mm 180 \
  --min-pt 7 --require-text --expect 'Prevalence (%)' --out-dir qa/figure-p1
Rscript scripts/proof_colors.R qa/figure-p1/page.png qa/figure-p1/colors
```

- The PDF helper requires PyMuPDF. It inspects the selected page only. `--width-mm` and `--height-mm` check the exported visible page (tolerance 0.1 mm). `--placed-width-mm` applies proportional scaling to the preview and reported type sizes. It does not change the PDF. Choose your own review threshold. A screen preview cannot establish physical print legibility.
- `proof.json` records the source SHA-256, effective type, font resources, raster placements, edge and overlap candidates. Explicit dimension or text failures return nonzero. `--expect` checks a normalized, case-sensitive extracted span or line. Split, outlined, repeated or invisible text needs visual review. Box intersections can be intentional, and marks occluding text can escape detection. Check actual strokes, labels, glyphs and the association between a value and its row. Even a clean report leaves visual review pending.
- Open `thumbnail.png`, `page.png` and relevant color views. The R helper uses png and [colorspace](https://colorspace.r-forge.r-project.org/reference/simulate_cvd.html) ≥ 2.1-0 on an opaque RGB render for grayscale, deutan, protan and tritan diagnostics. Inspect one actual ambiguity per relevant encoding, e.g. trace two adjacent groups through a tie. Preserve project colors where practical and add shape, line type or direct labels. Simulated vision cannot certify accessibility.
- If unavailable, use another PDF reader or rasterizer on the saved file and disclose skipped checks. Do not reconstruct the chart from source for a rendering check. Check SVG masters separately.

## Analytical claims and linked panels

For analysis-and-plotting work, check these before calling the result finished.

- Independently reproduce a decisive estimate and the nearest counterexample. Verify a change of unit by comparing roster IDs, not just equal totals. For a subset, reconcile included, excluded and unresolved IDs. Explain any discrepancy that remains.
- Check whether the competing explanation was actually tested with an appropriate comparison. Record its effect on the conclusion, including reversal, weakening and insufficient support. Preserve the original contrast next to any decisive sensitivity result.
- Trace a shared entity from overview to detail and from the main panel to the companion. Confirm that axis units, thresholds and group labels carry through. If the ordering changes, provide the mapping. Keep the selection rule and full eligible table.
- Check that every companion answers a distinct question and that the headline still holds after reading it. A gallery of extra charts is not evidence of robustness. Keep style-only edits outside new analysis.

## Skill revision

For a figure or analysis bundle, retain the skill's version, Git tag, commit and verification status in [the version record](versioning.md). If output was created with a modified script or an unverified copy, disclose that condition in the handoff. Keep project and skill commits distinct.
