# Style Precedents and Source Boundaries

Checked 2026-09-05. Read when a request refers to journal aesthetics or published exemplars. Journal titles do not define a single visual style; distinguish research figures, resource atlases, reviews, graphical abstracts, and cover art.

## What the User Means by the Default

The user selected Cell / Cell Host & Microbe-like narrative hierarchy, then clarified that omics/genomics dominates their work and animal mechanism studies are a minority. Use analytical storytelling: a global pattern, a biologically meaningful decomposition, and appropriate validation or a representative locus. Do not impose a mechanism cartoon, animal experiment, or decorative pipeline on a purely genomic analysis.

## Inspected Published Examples

These observations refer to rendered local copies of specific papers, not all figures in a journal. Source pages are 1-based PDF pages. Study the transferable relation, not the authors' exact artwork or an inferred universal hex palette.

| Paper and inspected figure | What is visibly useful | What not to generalize |
|---|---|---|
| [An expanded arsenal of immune systems that protect bacteria from phages, CHM 2022](https://doi.org/10.1016/j.chom.2022.09.017), Figs 1–2, PDF pp. 5, 7 | Compact gene-domain cartoons are adjacent to defense heatmaps, perturbation comparisons and growth/metabolite readouts; muted gene classes and quiet assay plots separate roles | Mechanism panels are earned by experiments; nine panels in Fig. 1 are not evidence for a universal panel quota; the particular muted colors need their own accessibility check |
| [Integration of 168,000 samples reveals global patterns of the human gut microbiome, Cell 2025](https://doi.org/10.1016/j.cell.2024.12.017), Fig. 1, PDF p. 3 | Scope/workflow, distributions, repeated taxonomic ranks and accumulation curves form a resource overview; colors propagate across related taxonomic panels | Cell also publishes dense computational resource figures. Do not copy every pastel box, gridline or label treatment as a quality rule |
| [A new genomic blueprint of the human gut microbiota, Nature 2019](https://doi.org/10.1038/s41586-019-0965-1), Figs 2–3, PDF p. 3 | A dominant phylogeny has compact quantitative summaries with corresponding clade identity; overall topology and summarized quantities have different jobs | Many-hued rings are justified by specific encoded categories, not because circular trees look prestigious |
| [Ecological dynamics of Enterobacteriaceae in the human gut microbiome across global populations, Nature Microbiology 2025](https://doi.org/10.1038/s41564-024-01912-6), Fig. 1, PDF p. 3 | Map/scope and repeated group summaries align with the analytical workflow; the paired source colors recur in related comparisons | A workflow arrow is analytical order, not mechanistic causality; this is an example, not the journal's mandatory arrangement |
| [Deep longitudinal lower respiratory tract microbiome profiling…, Nature Communications 2024](https://doi.org/10.1038/s41467-024-52713-8), Fig. 1, PDF p. 3 | Sampling design, taxa, phylogeny and covariate summary are organized as different evidence blocks | A published figure may still be crowded or mix palette domains; retain helpful structure and improve readability |
| [A single amplified genome catalog reveals the dynamics of mobilome and resistome…, Microbiome 2024](https://doi.org/10.1186/s40168-024-01903-z), Fig. 2, PDF p. 4 | Tall tree and presence tracks are paired with selected taxa and within-species ANI detail | The multihue ANI map and densely colored labels are not a recommended template; use an appropriate sequential map and readable labels |

## Formal Guidance Versus Design Choices

[Nature research figure specifications](https://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/) were read directly. They specify editable vector elements, standard embedded fonts, RGB, ordinary text at 5–7 pt and lowercase bold panel letters at 8 pt. They discourage decorative elements and colored text. For raster images the page states 300 dpi in its resolution section and 450 dpi in its export checklist; use 450 dpi to satisfy both when following that guide. These are production instructions, not a palette or panel-count prescription.

Cell and CHM figure-guideline URLs could not be retrieved in this update. No exact Cell dimensions/font/DPI numbers are represented here as verified official requirements. `figure-style.json` provides a draft design profile; recheck the actual target's current author instructions before submission. Do not use Nature's numeric profile for every journal.

[Wong 2011](https://www.nature.com/articles/nmeth.1618) and [Crameri et al. 2020](https://www.nature.com/articles/s41467-020-19160-7) inform palette accessibility and continuous-map choices. Refer to `color-system.md`; a familiar palette name does not replace inspection of the actual figure.

## Using New References

Select 2–3 examples matching the analytical task and figure role. Open the actual figures, record figure number and the observed transferable structure. Compare hierarchy, reading route, label space, color semantics and evidence density. Do not infer exact hex codes from a compressed screenshot, claim to have inspected inaccessible figures, or copy data or artwork. If only a paper title/abstract is available, mark its visual precedent unverified.

## 编入本版的历史页面笔记

以下四项来自 2026-10-24 的页面检查记录。页码指当时 PDF 的页序，本次整理未逐页重审。检索编号见[组图指南](genome-resource-precedents.md)。

| 既有记录 | 可借鉴的版式 | 重新设计时的检查 |
|---|---|---|
| [P090，图 2，第 4 页](https://doi.org/10.1038/s41467-024-46489-0) | 环形图、分布图和趋势图中保持环境颜色一致，分别标出计数与密度。 | 印刷宽度下标签转角过多时，改为共用顺序的点图。 |
| [P061，图 1，第 3 页](https://doi.org/10.1016/j.chom.2024.08.016) | 分类颜色贯穿树与两个性状点图，点形另表身份。 | 树与性状图排序不同时显式标明排序依据，避免依赖数十种色相辨认。 |
| [P045，图 5A–B，第 8 页](https://doi.org/10.1016/j.chom.2023.03.013) | 行列各有身份条，框线标出组块，另一矩阵使用有序强度。 | 图例明确未知格，分类色和强度色分开。 |
| [P082，图 2–3，第 4 页](https://doi.org/10.1038/s41564-024-01728-4) | 上方小流程连接下方按研究分面的预测与实测点图。 | 逐格列配对量，保留弱关联和零结果。标准化后的相关性不代表绝对误差小。 |
