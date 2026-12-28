# Layout Patterns for Omics Evidence

Read for new figures and substantial composition repairs. These are adaptable wireframes, not fixed panel quotas or journal templates. Letters follow reading order after selecting geometry.

For an atlas, abundance series or a main figure with its supplements, use [linked panels](linked-panels.md) to share coordinates, decompose the evidence and decide which challenges belong in the main figure. Look up a nearby published example with `python3 scripts/find_figure_examples.py --route atlas`.

## Decide Where Space Is Needed

Write the claim, then classify each panel as context, primary evidence, explanation, or validation. Ask which comparisons need a shared scale/order. Estimate the plotting rectangle after reserving space for long taxa/gene labels, color keys, and annotation strips. Assign area by this need and evidential weight, not by equal grid cells. A long locus needs width; a phylogeny or matrix needs row height; a tiny count summary does not need a full-height column.

For substantial redesign, compare two plausible layouts using the same evidence. When working with data, render the alternatives and apply [a reading check](reading-checks.md) to the exported marks. Select by reading route, label room, scale comparability, and emphasis. Keep this internal unless the user asks to compare options. Do not repeatedly seek design approval.

## 1. Omics Atlas to Functional Detail (frequent default)

```text
A  compact scope      B  tree / functional matrix / structured atlas
                      B  continued; annotations aligned to entities
C  effect estimates   D  prevalence / sensitivity or replicate cohort
E  selected locus or focused module, only if it adds evidence
```

A matrix/tree may occupy roughly half the usable area as a starting point; this is not a target ratio. A wide aligned locus can become a lower strip. Scope may be one annotation rather than a separate panel. Preserve taxon/feature order across summaries. Read an overview without individual tip labels, then provide a focal zoom if exact identities matter.

## 2. Paired Genome Quality Benchmark (frequent default)

```text
A  compact pairing design       B  paired quality/effect comparison
C  recovery classes / boundary  D  stratified or sensitivity estimate
E  coordinate-aligned representative locus spanning the width
```

The pairing design should explain the comparison in little space. Let paired effects and quality evidence dominate. Keep source colors distinct from recovery-status colors. Counts establish denominators; they are not automatically evidence of quality. Locus selection needs a documented rule, axes, orientation, contig ends, and an explicit inference limit. A high-ANI different-strain comparison is not a same-isolate experiment.

## 3. Functional Cargo and Ecological Distribution (frequent default)

```text
A  ranked feature prevalence + uncertainty  B  feature-by-clade matrix
C  enrichment / adjusted association        D  breadth or rarefaction
E  gene neighborhood / interpretable module (optional)
```

Prefer aligned feature names to giant legends. Use an UpSet plot when functional categories overlap; do not force them into a pie. A network is useful when relationships are the result; otherwise the aligned matrix usually supports comparison better. Separate observed repertoire, model prediction, and measured activity.

## 4. Matched Multi-Omics Evidence (conditional)

```text
A  compact assay availability  B  linked feature/module pattern
C  effect sizes by layer       D  independent/held-out robustness
```

Keep sample order shared and show missing layers. A pathway diagram explains identities and hypothesized links; it does not turn correlations into a causal chain. Skip routine alpha diversity/PCoA if the main question is a functional locus or reconstruction benchmark.

## 5. Omics Plus Experimental Mechanism (only when data exist)

```text
A  genomic/omics discovery     B  specific strain/locus candidate
C  perturbation + rescue      D  measured metabolite / growth function
E  animal phenotype / tissue  F  concise supported model (if useful)
```

Rebalance around the strongest intervention rather than adding an obligatory animal row. Genotype, plasmid presence, gene activity, metabolite flux, and phenotype are distinct evidence levels. Keep biological replicates visible and technical replicates appropriately aggregated. A rescue/perturbation panel cannot be invented from annotations or model predictions.

## When the Equal Grid Is Appropriate

Use equal panels for repeated assays with comparable structure, scale and importance. Shared axes and matched physical dimensions aid comparisons. Unequal panel areas are not inherently more sophisticated. Avoid layouts that look balanced only because labels were shrunk or plot aspect ratios distorted.

## Geometry Repairs

| Visible failure | Repair |
|---|---|
| Oversized donut next to small evidence | Replace with compact count annotation or ranked bars, if the intended information is retained |
| Huge bubble matrix with few nonzero cells | Reduce cell pitch; separate row metadata; remove tiny overprinted numbers; consider binary matrix or facets |
| Long product names consume a narrow panel | Give it full-row width, use horizontal estimates, or reversible short names |
| Representative locus squeezed into one grid cell | Span columns, align source tracks, move methods to caption |
| Legends occupy central whitespace | Put one shared key near its panel block; use direct labels for few groups |
| Figure reads as a slide | Remove huge header/subtitle, reduce title weight, put narrative prose in caption |
| Tree is a color wheel | Thin branches, remove redundant rings, show focal clades and a rectangular zoom |
