# Visual Style: Evidence, Composition, Then Finish

Use for every creation or revision. Defaults below are design heuristics, not publisher requirements. User references and verified target specifications take precedence. Read `color-system.md` for palette decisions and `layout-patterns.md` for geometry.

## User Fit

Default to omics and microbial genomics evidence figures. Preserve the user's preference for the clear hierarchy and biological narrative they associate with Cell / Cell Host & Microbe. Do not turn a genome-resource paper into an animal-mechanism paper. Read `analysis-patterns.md` for frequent work types. A selected journal is context, not an aesthetic quality certificate.

## Diagnose Before Restyling

Inspect an existing export, not just the code. Separate:

- Evidence: unclear claim, redundant metrics, a case presented as a population result, unsupported causal arrows.
- Composition: equal-size panels with unequal roles, tall unused space, overly narrow long-label plots, detached legends.
- Encoding: large saturated areas dominating small data marks, many unrelated palettes, raw counts confounded by group size, a continuous quantity treated as classes.
- Finish: oversized headings, heavy axes, misaligned baselines, rotated text, collision, weak contrast, font substitution.

Choose the few defects actually visible. A palette-only change cannot fix geometry. A geometry revision does not authorize changing the statistical analysis. If the user asks for new analyses, evaluate the available data and question separately; do not present recoloring as a new analysis.

## Hierarchy Without Poster Styling

- Identify the decisive comparison. Give it the area needed for its values, uncertainty, and labels; it need not be a schematic or the visually most complex panel.
- A tree, gene-neighborhood alignment, or functional matrix can be the anchor. Small statistical panels then quantify what it suggests. Conversely, a paired benchmark may deserve the largest area and a locus only a supporting strip.
- Use short panel topic labels only when they help navigation. Put long claims, methods, warnings, and explanatory paragraphs in the caption or QA record. Manuscript figures do not need a presentation-sized heading and subtitle.
- Group related panels by proximity, shared alignment, and stable encodings. Avoid rounded cards, colored section banners, drop shadows, and enclosing boxes unless a boundary has biological meaning.
- A mechanistic arrow needs directional evidence. For a measured association use an undirected link; for a proposed directional mechanism use a dashed arrow with an explicit legend. Solid versus dashed denotes evidence status only after relationship type is correct.

## Physical Geometry

Start with the final canvas size, then allocate plotting area AND label/legend area. Never solve long gene names by shrinking all type. Reflow, use horizontal plots, wrap at meaningful word boundaries, or use a reversible short label and caption key. Preserve IDs in source data.

Working defaults (adjust after rendering):

| Element | Starting value at final size | Adjustment rule |
|---|---|---|
| Ordinary text | 7–8 pt | Apply the target venue's verified limits; avoid 5 pt as a routine goal |
| Panel letters | 8–9 pt, bold | Case and size follow the target; align to a common outer corner |
| Panel topic labels | body size to +1 pt | No large title-to-tick size jump |
| Axes / ticks | 0.20–0.25 mm | Keep subordinate to evidence marks |
| Data lines / CI | 0.25–0.40 mm | Clear after reduction; don't make dense trees equally heavy |
| Points | about 1–1.7 mm | Smaller for density, larger for few observations; verify visibility |
| Gutter between panels | about 3–5 mm | Measure between actual labels, not only plot rectangles |
| Outer margin | about 2–3 mm | Increase when panel letters or long labels require it |

R ggplot line widths and point sizes are generally in mm, theme text in pt; Matplotlib line widths and text are in pt, scatter `s` in pt squared. Do not copy numeric values blindly across backends. A point's area, not radius, should encode quantity.

Use Arial or Helvetica with actual glyph support. Black/dark neutral labels remain readable beside color swatches. Italicize genus/species labels where feasible; never italicize all identifiers or replace a taxonomic name merely to fit. Use the same type hierarchy across the figure set.

## Density Is a Design Constraint

- A sparse bubble matrix may be clearer as a compact presence matrix, faceted dot plot, or ranked intervals. Do not print numbers inside dots that are smaller than the numbers. Keep count and denominator visible in a separate aligned column when both matter.
- A 100% stack is useful for mutually exclusive recovery states. A pie/donut cannot encode overlapping functional annotations without a defensible partition. Even a valid donut is a poor default for comparing many categories.
- Large phylogenies: label clades/focal tips; align annotations to tip order. A circular overview may orient readers, while a rectangular zoom allows comparison. Never label thousands of tips or add rings merely to look sophisticated.
- Networks: specify filtering and normalization, seed the layout, label modules or focal nodes, and use a matrix when precise pairwise comparison dominates. Do not draw an unfiltered hairball.
- Heatmaps: choose height from readable rows, keep annotation strips thin, separate categorical metadata from quantitative scales, and distinguish missing values from observed zero.
- Dense raw points: rasterize the data layer if necessary, keep labels and axes vector. Declare sampling if used; do not silently discard observations for beauty.

## Finish by Looking

Inspect (1) the whole figure as a thumbnail, (2) a calibrated print-size view, and (3) enlarged details. At thumbnail size, ask where the eye lands and whether the reading route is clear. At print size, check every necessary label, tick, point, and color key. Zoom is for export artifacts, not a substitute for print-size legibility. Fix identified defects and render again; record what was inspected and what remains. Use `qa-contract.md`.
