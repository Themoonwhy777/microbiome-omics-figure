# Read the figure, then check the evidence

## A critique is a reading task

Open the exact version specified. For an image-only reading, start from the visible axes, keys and marks. Write down the answer a reader could actually recover, including the comparison, direction, approximate magnitude, uncertainty and any exception. Leave obscured details unknown. When the claim was already supplied this is an informed reading. Never describe a model response as an independent human test. For a difficult redesign, a fresh reviewer can read the final image without the intended conclusion. Use a neutral question and compare their answer to the source. Respect the user’s data boundaries.

Unless excluded by the user, compare that reading with the caption and sources. Flag a version mismatch before using a caption to explain different artwork. With only a screenshot, identify visible risks and leave the underlying values and tests unverified. For an audit-only request do not edit the figure or generate a package.

Lead with the highest-consequence finding. Point to the panel, show the plausible mistaken reading, give the smallest effective repair and describe how to check it. Separate data errors, difficult lookups and preferences. Identify useful structure to preserve. Report no material defect if that is what the evidence supports.

## Trace the comparison in both directions

For the claim that matters, when sources are available, trace a mark to its source IDs and a source record back to its rendered position. Include an ordinary case and a counterexample, missing observation or boundary that could change the reading. Recount or recompute a simple summary from the source independently of the plotting code. For model estimates check the supplied coefficient row, reference level, interval and display transform. Re-fitting during a style edit needs a separate request.

| Question | What to verify |
|---|---|
| What is counted? | Record what a point, column and n represent. Example chain: donor → sample → culture record → isolate → assembly → cluster. Allow one-to-many and many-to-one mappings. Count distinct IDs at the stated level after filters. |
| What was eligible? | Distinguish full collection, linked subset, evaluable observations and complete pairs. For each group × feature keep detected, assessed and unassessed. Mark no assessment as NA. A zero numerator still needs a positive denominator to plot 0%. |
| Which comparison is supported? | A strain cluster, ANI group and clone need their own definitions. An isolate-level result cannot estimate donor prevalence by relabeling. Preserve pairing and repeated units. Show a selected example as a case. |
| What does the evidence mean? | Culture recovery, metagenomic abundance and sampling effort have different denominators. Annotated gene presence supports potential. Activity requires an appropriate readout. Do not infer a validated new species from a missing name. |
| Could a label be on the wrong object? | Check duplicates, unmatched IDs and unexpected join expansion. Reindex metadata to the rendered tree tips or clustered matrix order. Verify the first, last and an exceptional row by ID. Keep branch lengths and orientation meaningful. |
| Is the signal visible? | Check ties, clipping, overdraw, small intervals crossing a reference line, an unassessed group and long names. Resolve a tie with offset in the categorical direction, separate tracks or a multiplicity label. Never displace its measured value. |

For a consequential audit a compact record is enough. Example fields are panel, source key, filtered unit, expected value, observed label/position, explanation and export identifier. Record checked examples and coverage honestly. A successful spot check is local evidence.

## Compare layouts and keep a series coherent

- For competing compositions, decide a reading question first. Render small alternatives using the same inputs, limits, inclusion rules and encodings. Compare distinct reading paths, such as a prevalence estimate before a matrix versus a matrix before the estimate. Check how far the eye must travel to recover the denominator or follow an exception. Choose one without asking for routine approval. A discussion-only plan can use sketches.
- Work from the final width. When reducing a page from 180 mm to 89 mm makes labels too small, stack panels, repeat row names, move the local key and rerender. Compare the actual data rectangles after allowing for tick labels. A zoom or separate supplement must retain a route back to the original IDs.
- For a figure set, reuse the project's entity → color/shape mapping, order, units, reference level and shared limits for comparable panels. State meaningful scope or scale changes beside the relevant comparison. Cross-check one feature from overview to detail and from main figure to supplement. Do not redefine a group after filtering or silently merge categories.
- For reusable code, test shuffled rows, duplicate and missing keys, long labels, a valid zero, an unassessed feature, and an exposed tie as relevant. Use a separate synthetic fixture and fresh output paths. Revisit the final render after any source or layout change.

## Runnable two-group example

From the skill directory, create **synthetic** proofs in new folders. The widths are design examples. The plots use base R grid with Quartz or Cairo.

```bash
Rscript scripts/render_prevalence.R --demo example/wide estimate-first --independent
Rscript scripts/render_prevalence.R --demo example/alternate matrix-first --independent
Rscript scripts/render_prevalence.R --demo example/column narrow --independent
python3 scripts/proof_pdf.py example/wide/prevalence.pdf --width-mm 180 --require-text --expect 4/5 --expect 5/12
Rscript scripts/proof_colors.R example/wide/qa/prevalence-p1/page.png example/wide/qa/prevalence-p1/colors
```

In the demo ask which group has the larger **fraction** for Module A. Set A has fewer detections but a higher fraction among assessed genomes. On Module F, contrast 0/8 with no assessment. On Module E a tie at 75% has unequal denominators. Repeat these lookups after reflow. For checks and limitations see [QA](qa-contract.md).

For an appropriate real table, replace `--demo` with a TSV containing `genome_id`, `group`, `feature_id`, `state` (1 detected, 0 assessed and undetected, NA unassessed). Include one explicit row per genome × feature. Check the full roster separately since omitted entire genomes or features cannot be detected from this file. Verify the detection rule and unit before plotting. Omit `--independent` by default. It adds Wilson 95% intervals only for a justified independent binomial design. For paired or nested comparisons adapt the template to estimates from the appropriate analysis.

Use a fresh output directory per version. The example exports PDF, ordered tables, color key, R source and QA notes. It orders IDs by radix sort, uses short labels and supports two groups with at most 32 genomes and 24 features (11 for narrow). These are template limits only. For longer names, a different order, larger matrices or existing colors, adapt the geometry and registry in a project copy. Preserve full source IDs. Use `--vector-only` in the package check for a PDF-only request. For a preview render the delivered PDF.

Design references include [Iris layout prototypes](https://github.com/JLSteenwyk/iris/blob/main/skills/prototype-figure/SKILL.md), [reading review](https://github.com/JLSteenwyk/iris/blob/main/skills/review-figure/SKILL.md) and [evidence checks](https://github.com/JLSteenwyk/iris/blob/main/skills/verify-evidence/SKILL.md). These are workflow ideas, not publisher specifications.
