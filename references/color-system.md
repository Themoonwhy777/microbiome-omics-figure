# Color System

Read before assigning categorical or continuous color. Use `assets/figure-style.json` as one shared starting registry, not as a journal-branded palette. Its chromatic categorical colors are a selected/reordered subset of Okabe–Ito; selection alone does not certify every combination at every mark size.

## Choose the Encoding First

| Variable | Encoding | Example |
|---|---|---|
| Two sources/conditions | Two distinct hues plus direct labels/shape | Complete versus draft, control versus intervention |
| Three to six nominal groups | Named finite categorical registry | Habitat, major clade, gene class |
| Many taxa/features | Focus + neutral context, facets, or labeled matrix | Many genera or KOs |
| Ordered nonnegative magnitude | Monotonic sequential scale | Prevalence, abundance, completeness |
| Signed magnitude with meaningful center | Diverging scale with center explicitly set | log2 fold change at 0, ratio at 1 after log transform |
| Binary observation | Two discrete states with labels | Gene detected/not detected |
| Not assessed/missing | Separate neutral state or explicit blank key | Missing assay, unassessable assembly |

Do not use a categorical palette as a continuous gradient or a diverging palette for uncentered positive abundance. Do not equate unknown, not detected, absent, low confidence, and Other. Their scientific meanings differ.

## Stable Semantics

1. Define the full entity list and order once for the figure set. Save `color_registry.tsv` with `domain`, `entity`, `hex`, and any redundant shape/line encoding.
2. Use named mappings in every plot. Reordering/filtering data must not reassign colors. Unknown categories require a deliberate mapping or documented aggregation; never silently recycle colors or fall back to defaults.
3. A color registry is scoped by meaning: source, taxon, recovery status, and signed effect are different domains. Avoid reusing the same hue for unrelated domains in adjacent panels; where reuse is necessary, label the domain explicitly. Do not paint every favorable result in the same source color.
4. Preserve a user's existing project palette when it is readable. If revising it, update the entire affected figure set consistently and explain the reason. A prior figure's rejected palette is not an approved house standard.

## Candidate Palettes and Color Area

The bundled six-category pool is `#0072B2`, `#D55E00`, `#009E73`, `#CC79A7`, `#56B4E9`, `#E69F00`. For a two-group comparison, begin with the first pair. Choose from the pool for the actual group geometry; blue and sky blue are not a good sole distinction for tiny adjacent marks.

- For a focal-versus-context argument, use one accent and neutral context. If every group must be compared equally, give them comparable prominence; don't gray out inconvenient groups.
- Large colored areas dominate thin marks. Reduce area before blindly desaturating everything: slimmer bars, unfilled distributions with colored points, narrower heatmap strips, quieter confidence bands.
- Solid data points and lines need enough chroma/contrast on white. Reserve pale tints for areas with a dark boundary or supporting ribbons. Avoid tiny yellow/pastel marks on white and gray text on pale fills.
- In a multi-panel figure, normally reuse the same 2–4 semantic hues for its main comparisons. Additional taxa colors may be justified; they should stay in the relevant panel, not become decorations elsewhere.
- More than six equally important categories triggers a design review, not automatic aggregation. Try faceting, grouping at a scientifically justified rank, direct labels, or a matrix. If all categories must remain, use an explicitly reviewed expanded palette with redundant encoding and a readable legend; never interpolate a six-color qualitative palette to make twenty nominal colors.
- Other uses `#C8CCD0`; an unassessed state uses a separate light neutral with a boundary/label. Test it against the low end of any continuous map so missingness cannot masquerade as zero.

## Continuous Maps

Default sequential: cividis (R `viridisLite::cividis`, Python Matplotlib `cividis`), or another perceptually designed map appropriate to the quantity. Keep comparable panels on a common scale and disclose clipping. For diverging values, the bundled blue–off-white–red knots are a pragmatic starting point; they are not claimed to be perfectly perceptually uniform. Prefer a verified balanced diverging map when subtle magnitude differences are the central comparison.

Set limits from the scientific comparison and distribution, not a desired visual contrast. Use symmetric limits around zero for comparable signed effects unless asymmetry is intentional and explained. For `ComplexHeatmap::colorRamp2`, state endpoints and saturation; do not hide extreme values with unexplained clipping. Show zero, units, transformation, and missingness in the legend/caption.

## Accessibility and Aesthetic Review

Inspect the rendered figure in normal vision, grayscale, and deuteranopia/protanopia simulation when tools are available. Add tritanopia checks for palettes relying on blue/yellow distinctions. Simulations are diagnostic approximations, not accessibility certification. Grayscale alone is not a color-vision test, and categorical hues need not all have unique gray levels when labels/shapes preserve identity.

Check thin marks, overlapping points, adjacent tiles, and actual filled areas, not only swatches. Use dark text against white; use shape, line style, adjacency, and direct labels as redundant cues. Text/background contrast and distinguishability between data categories are different tests; WCAG text ratios are not a universal pass/fail criterion for tiny plot marks.

Sources: [Wong, Colour blindness](https://www.nature.com/articles/nmeth.1618); [Crameri et al., The misuse of colour in science communication](https://www.nature.com/articles/s41467-020-19160-7). These support matching color-map type to data and considering perceptual/accessibility limitations; exact layout defaults and selected palette ordering here are this skill's choices.
