---
name: microbiome-omics-figure
description: Analyze microbiome, microbial genomics and multi-omics tables for manuscript figures. Use for deepening results, planning linked main and supplementary panels, learning from papers, drawing or critiquing data plots, and revising editable schematics, animal timelines, graphical abstracts and PDF/SVG exports. 适用于组学分析作图、深挖结果、论文组图、主图补图联动、读图和改图。
metadata:
  version: "1.0.0"
---

# Microbiome Omics Figure

Default to R for quantitative figures and native SVG for scientific schematics. Preserve the user's existing workflow or requested medium. This user's usual direction is **Cell / Cell Host & Microbe-like hierarchy for computational omics**. Let the biological comparison determine the geometry. Experimental or animal panels need supporting data. A specific reference or venue takes precedence over the default.

## Start with the requested outcome

| Request | Scope |
|---|---|
| Explain or critique an existing figure | Inspect the supplied version first. Report what is readable, what could be misread and what to keep. Leave files untouched. If asked to ignore the legend or use only an image, honor that boundary. |
| Plan a new figure | Give the claim, panel map, sources, missing inputs and design decisions. No export checklist for a discussion-only request. |
| Revise | Inspect the original at whole-page and intended placement sizes when available. Preserve the requested scope. For color-only work, keep geometry, analysis and labels fixed. Flag unrelated problems separately. |
| Create or implement | With sufficient inputs, produce the requested files and runnable source. If quantitative inputs are missing, provide the required schema and continue independent layout work. Never fill gaps with invented results. |
| Analyze and draw, deepen a result, or develop a manuscript story | Use [analysis depth](references/analysis-depth.md) first. When tables and scope allow, run a discriminating comparison and let the result change the figure and wording. Do not finish at a catalogue of candidate analyses. |
| Prepare a set or submission | Track shared identities, units, populations and scales across main, supplement and zooms. Verify the target journal's current requirements for the intended article type and stage. |

Use [reading and evidence checks](references/reading-checks.md) for critique, significant redesigns, quantitative comparisons and figure sets. Do not force a quota of complaints, a full production workflow for a small question, or approval of routine design choices.

## Give each panel a reason to follow the last

For a new analytical result, name the **closest competing explanation** before picking charts. Follow the same entities from the overall effect to the subgroup or matched comparison that distinguishes the explanations. Show scale, denominators, heterogeneity and a revealing exception where supported. Put a reversal, collapse after adjustment or material loss of support next to the original effect. If comparing two estimates, run the sensitivity check on the **difference itself** as well as the constituent estimates. Narrow or withdraw the claim when warranted. Preserve negative results. A gallery of distributions, ordinations and top hits alone rarely answers why a difference arose.

For dense figures or a series use [linked panels](references/linked-panels.md). Design the main question, the supplement's challenge to it and the handoff to the next figure together. Reuse row IDs, align the plotting areas and label changes of population or unit where they occur. With source rosters, check equality, subsets, partitions, ordering and many-to-one mappings with `scripts/audit_panel_links.py`. Remove repeated axes or legends before reducing type. Never add tests to a styling-only request.

When learning from papers, search [annotated studies](references/figure-studies.tsv) with `python3 scripts/find_figure_examples.py "丰度 供体"` or `--list`. Use `--compare` for paired panel readings and `--since YEAR` to narrow the snapshot. Select a close scientific precedent and, if useful, a contrasting layout. For internal inspection, add `--locate` to resolve verified original figures, PDFs, pages and published source tables when available. Keep local paths out of shared outputs. Inspect the original alongside its legend. Transfer the comparison, order and checks, never evidence, art or arbitrary thresholds. The study notes distinguish visible structure from checks proposed for the new project.

## Build the figure

1. Define what the reader should be able to compare or recover. Use [figure contract](references/figure-contract.md) for planning or implementation, [analysis patterns](references/analysis-patterns.md) for the scientific route and [data contracts](references/data-contracts.md) for available tables. Keep routine decisions internal.
2. Identify the source, mark, unit of inference and eligible denominator for each key comparison. Separate donors, visits, samples, isolates, assemblies, genome clusters and features. Keep pairing, transformations, exclusions, uncertainties, negative results and selection rules intact during visual edits. If a new analysis is requested, document it separately.
3. Choose evidence roles and align the relevant IDs across panels. Use [visual style](references/visual-style.md) for design, [layout patterns](references/layout-patterns.md) for composition and [color system](references/color-system.md) for mappings. Preserve an established project registry. Compare actual alternatives for consequential layout choices when feasible. Reflow narrow versions at their physical width.
4. Choose only the relevant route below. Ask only for unresolved facts that materially affect the result. Follow the source through the final export, including legends and caption. Retain missingness, distinguish predictions from measured functions and keep associations distinct from causes.

| Work | Read or run when relevant |
|---|---|
| Genome resources, tree-aligned plates, catalog growth, paired prediction or tool benchmarks | [Eleven comparison designs](references/genome-resource-precedents.md) connect reference panels to the decision each comparison can change. |
| Quantitative panels | [Figure archetypes](references/figure-archetypes.md), [R recipes](references/r-plot-recipes.md), [advanced R recipes](references/r-advanced-recipes.md) for trees, ordination, matrices, networks and loci, or [Python recipes](references/python-plot-recipes.md) for requested/existing Python work. |
| Linked donor abundance, annotation totals versus family breadth, within-sample isolate gain, or reported row rates and weighting sensitivity | [Worked analyses](references/worked-analyses.md) for runnable R templates, estimands, required input and limits. Check compatibility before using a recipe. |
| Genome-by-feature detection and prevalence | [Reading checks and example](references/reading-checks.md) and `scripts/render_prevalence.R` for a two-group matrix, explicit denominators and print-width alternatives. |
| Biological mechanisms and instrument diagrams | [Mechanism schematics](references/mechanism-schematics.md). Map each object, compartment and connection to a source. Preserve the meanings of process, measured association, hypothesis and causal effect. |
| Animal study design | [Animal workflows](references/animal-workflows.md). Preserve source events, experimental units and time scale. Never invent n, dose, route, timing, randomization or blinding. |
| Graphical abstract or hybrid | [Graphical abstract](references/graphical-abstract.md) for paper summaries. For hybrid figures, apply the appropriate source checks to each component. Mark templates and unresolved placeholders visibly. |
| Editable illustration | [Native vector workflow](references/vector-workflow.md) for grouped SVG, live text, source ledger, `vector_schematic.py`, `render_vector_specimens.py`, `audit_native_svg.py` and optional `export_native_svg.py`. Disclose raster layers. A wrapped bitmap is never editable artwork or experimental evidence. |

In a new R environment run `Rscript scripts/check_figure_env.R` from this skill and adapt to the packages needed by this figure. When a requested R package is missing, check existing environments first. Respect the requested language and statistical method. Explain any unresolved dependency before proposing a different implementation. Plain tables are fine. `phyloseq` is optional. Use `assets/figure-style.json` and `scripts/figure_style.R` as starting points. Keep a primary plotting backend per figure. Other tools can inspect or rasterize the actual export without replotting the data.

## Inspect and deliver

Follow [journal export](references/journal-export.md) and [QA contract](references/qa-contract.md) for production. Keep editable source, vector master, requested previews and the actual plotting tables or source artwork. Use `scripts/proof_pdf.py` for PDF dimensions, type, image layers, selected labels and review renders, `scripts/proof_colors.R` for whole-figure simulations, and `scripts/validate_figure_package.R` for bundle contents. Use the SVG audit only for the native schematic route.

Look at the latest export as a thumbnail, at placement and in detail. Verify the decisive comparison against the input, repair confirmed defects within scope, render again and note any checks that remain open. Report model observations separately from measurements or human review. A skill cannot select or upgrade its executing model. Keep detailed records with the files. Summarize the result, paths, important decisions and limitations in chat.

For produced figures and analyses, include the skill version, Git tag and commit in the delivery record and QA. Run `python3 scripts/skill_version.py --record /path/to/bundle/qa/skill-version.json` from the skill root. Report modified or unverified files honestly. Keep the project's own revision separate. Do not put software provenance on the plotted canvas. See [version and release procedure](references/versioning.md) when updating, exporting or synchronizing this skill.

## References and calibration

- [Style precedents](references/style-precedents.md) separates inspected examples, design preferences and venue requirements. Use `python3 scripts/index_pdf_corpus.py --search P042` to cross-reference the [bibliography](references/paper-corpus.md) with case notes by DOI. Follow [local indexing](references/genome-resource-precedents.md#local-index) to add PDF folders to a separate project index. Never expose local paths, private filenames or template provenance in scientific text, reports or code comments.
- [Prompt examples](references/prompt-examples.md) covers invocation and forward tests. `scripts/render_style_specimen.R` provides a synthetic multi-panel calibration. All bundled simulations are for inspection and testing only.
