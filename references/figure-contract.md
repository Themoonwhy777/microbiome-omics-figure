# Figure Contract

Use this before plotting, drawing, or revising a microbiome, microbial genomics, or multi-omics figure. The contract is the decision record for the figure. For graphical abstracts, also read `graphical-abstract.md`.

## Minimum Contract

Capture the decisions that matter before implementation. Reuse project notes and keep a simple edit lightweight.

```text
Reader question and decisive comparison:
Point / column unit, independent unit, eligible denominator and exclusions:
Figure claim:
Audience and venue:
Figure role: discovery / mechanism / validation / comparison / robustness / resource catalog / method benchmark
Mode: quantitative figure / mechanism schematic / animal workflow / graphical abstract / hybrid
Backend: R / Python / editable vector schematic
Target dimensions:
Export targets: SVG / PDF / TIFF / PNG
Source package: quantitative tables / entity-edge ledger / study event and group records
Main review risks:
Analysis route: omics atlas / paired quality / functional ecology / multi-omics / experimental mechanism
Primary evidence and supporting evidence:
Layout: reading route, panel widths/heights, label/legend reservations
Color registry: domains, entities, hex values, continuous limits, missing state
Style profile and source: verified venue rules / inspected exemplar / design default
Visual QA: thumbnail, print size, color vision, export inspection
```

## Panel Map

Use this table shape:

| Panel | Question | Evidence | Input data | Chart type | Statistics | Risk |
|---|---|---|---|---|---|---|
| A | What is the study design? | Samples, assays, groups | metadata | schematic / count matrix | none | overcomplicated overview |
| B | What changes biologically? | Taxa/features/pathways | abundance/statistics | bar/dot/heatmap | model or test | compositional bias |

Drop a panel if it does not carry unique evidence for the claim.

For analytical work, add the closest alternative explanation, the comparison that could change the conclusion, the result and its consequence. For a series also record the identifier passed forward, the filter or aggregation at the handoff, the change of denominator and the linked challenge in the supplement. Reuse a short note or a panel table with the figure. See [linked panels](linked-panels.md).

## Graphical Abstract Storyboard

Use this table shape for graphical abstracts:

| Step | Visual object | Meaning | Evidence source | Arrow/link | Label |
|---|---|---|---|---|---|
| 1 | gut/lung/ocean/root/food habitat | biological context | metadata/paper summary | none | short context |
| 2 | microbes/genes/phage/metabolites | focal mechanism | omics result | solid/dashed | short entity label |
| 3 | host/environment outcome | biological consequence | phenotype/statistics | solid/dashed | short outcome |

Use as many steps as needed for the actual story and final-size readability; 3–5 is only a convenient starting sketch.

For mechanism diagrams, use `mechanism-schematics.md`: record each entity's location and each relation's meaning, evidence and source. For animal schedules, use `animal-workflows.md`: record groups, experimental units, source events and proportional versus non-scale time. An empty statistical table is not required for a purely explanatory schematic.

## Evidence Hierarchy

Order panels by logic, not by the order analyses were run:

1. Orientation: cohort, habitat, sampling, or genome catalog scope.
2. Primary pattern: community shift, lineage structure, genome distribution, or omics gradient.
3. Explanation or functional support: genes, pathways, mobile elements, phage-host links, or metabolic modules. Label annotation and prediction as such; these are not automatically mechanism validation.
4. Validation or robustness: independent cohort, model performance, controls, sensitivity analysis.

Read `layout-patterns.md` and `analysis-patterns.md`. Use a dominant panel when justified by the main comparison and its geometry; equal panels are appropriate for matched comparisons. A schematic is optional, and an omics-only story can end with a functional association or robustness result.

## Microbiome Review Risks

Check these before finalizing:

- Compositional data are interpreted as absolute changes without supporting evidence.
- Ordination separation is claimed without distance metric, sample size, and PERMANOVA/beta-dispersion context.
- Differential features are ranked by P value without effect size and prevalence.
- Tree annotations imply evolutionary events without evidence labels.
- HGT, phage-host, or mobile-element links do not distinguish predicted from validated evidence.
- MAG/SAG quality thresholds are not shown or not consistent.
- Heatmap scaling, transformation, and clustering are unclear.
- Multi-omics panels hide missingness across layers.

## Source Data Contract

For each panel, keep a table that can regenerate the plotted values. Store:

- Raw input path or data origin.
- Transformed plotting table.
- Filtering thresholds.
- Statistical output table.
- Code version or script name.
- Export file names.

Do not expose private local paths in captions or manuscripts; use generic source descriptions unless the user requests audit details.

## Acceptance Criteria

A completed figure must have:

- A one-sentence claim.
- A panel map with every panel tied to that claim.
- Defined data inputs and transformations.
- Defined statistical tests and sample sizes when statistical claims are made.
- Editable vector export plus any journal-required raster export.
- Source data tables for all quantitative panels.
- QA record from `qa-contract.md`.

A completed graphical abstract must also have an editable storyboard, short labels, explicit evidence-confidence encoding, and no hidden local-path provenance in visible text.
