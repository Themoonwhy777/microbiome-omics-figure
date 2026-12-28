# Prompt Examples

Use these examples to invoke this skill directly.

## Review, redesign and series (Chinese)

- “用 $microbiome-omics-figure 只看这版 Figure 2，先忽略旧图注。逐个 panel 说读出了什么，指出最可能误读的地方，先别改图。”
- “比较同一批基因组的两种排版，优先让读者看懂每组检出比例和实际分母。给我双栏和重排的单栏 PDF，标清未评估项。”
- “核对主图和补图中同一个菌群的颜色、分母、方向和范围。只修配色，数据或统计上的疑点另列。”

## Human Gut Cohort Main Figure

```text
Use $microbiome-omics-figure to design and implement a Microbiome-style four-panel figure for my human gut cohort.
Inputs:
- metadata: data/metadata.tsv
- taxonomic abundance: data/genus_abundance.tsv
- pathway matrix: data/kegg_modules.tsv
- differential stats: results/differential_pathways.tsv
Claim: disease status is associated with a reproducible taxonomic and functional shift.
Need: panel map, R code, SVG/PDF/TIFF export, and source-data package.
```

## MAG Phylogeny And Defense Systems

```text
Use $microbiome-omics-figure to make a MAG systematics figure.
Inputs:
- tree: results/tree.nwk
- tip metadata: results/genome_metadata.tsv
- defense system matrix: results/defense_presence.tsv
- MAG quality table: results/mag_quality.tsv
Need: tree with metadata strips, defense-system heatmap, completeness/contamination panel, and final SVG/PDF.
```

## Pangenome And Mobile Elements

```text
Use $microbiome-omics-figure to design a pangenome and mobile-element figure for gut Bacteroidales.
Inputs:
- gene presence matrix: pangenome/gene_presence.tsv
- genome metadata: pangenome/genome_metadata.tsv
- mobile element table: mobile/mobile_elements.tsv
- gene neighborhood coordinates: mobile/neighborhoods.tsv
Need: panel contract, pangenome heatmap, HGT/mobile evidence panel, gene-neighborhood schematic, and review-risk checklist.
```

## Phage-Host Network

```text
Use $microbiome-omics-figure to make a virome figure from viral bins and predicted hosts.
Inputs:
- viral metadata: virome/viral_bins.tsv
- host-link edges: virome/host_links.tsv
- node metadata: virome/network_nodes.tsv
- viral abundance: virome/viral_abundance.tsv
Need: host-virus network with confidence encoding, viral abundance heatmap, and clear distinction between predicted and validated links.
```

## Multi-Omics Integration

```text
Use $microbiome-omics-figure to design a metagenome-metaproteome-metabolome integrated figure.
Inputs:
- sample metadata: data/metadata.tsv
- omics availability: data/omics_availability.tsv
- pathway scores: results/pathway_scores.tsv
- protein stats: results/metaproteome_stats.tsv
- metabolite stats: results/metabolite_stats.tsv
Need: missingness panel, integrated heatmap, pathway-level scatter, and source data tables.
```

## Figure Audit

```text
Use $microbiome-omics-figure to audit this existing figure package for Nature Microbiology readiness.
Check:
- figure contract and panel logic
- statistical labels and sample sizes
- color and legend consistency
- SVG/PDF/TIFF export quality
- source-data completeness
```

## Graphical Abstract From A Paper

```text
Use $microbiome-omics-figure to create a graphical abstract from this microbiome paper.
Inputs:
- PDF or manuscript: /path/to/paper.pdf
Target journal: Cell Host & Microbe
Need:
- central claim extraction
- graphical abstract contract
- 3-5 step storyboard
- visual objects and labels
- editable SVG/PDF plan or implementation
- TIFF/PNG export checklist
Style: clean Nature/Cell-style schematic, no local paths in visible text.
```

## Graphical Abstract From Study Summary

```text
Use $microbiome-omics-figure to design a graphical abstract.
Study summary: infant gut Bifidobacterium succession increases pathogen resistance through HMO utilization and community cross-feeding.
System: infant gut microbiome
Key actors: Bifidobacterium, coexisting species, pathogen, HMO, SCFA
Need: left-to-right storyboard, labels under 8 words, solid/dashed evidence arrows, and journal-ready export plan.
```

## Graphical Abstract For MAG/Pangenome Paper

```text
Use $microbiome-omics-figure to design a graphical abstract for a MAG/pangenome paper.
Story: global gut genomes reveal lineage-specific mobile elements and defense systems linked to host lifestyle.
Need: catalog-to-tree-to-gene-island-to-host-context layout, vector icon list, label text, color palette, and QA checklist.
```

## Omics-First Visual Revision (Chinese)

```text
调用 $microbiome-omics-figure。主要是组学/微生物基因组分析，审美接近 Cell / Cell Host & Microbe 的证据层次。
先看现有图，指出实际的构图、配色和信息密度问题，再重排核心证据与支持证据。
不要默认加动物实验或机制示意图。固定同一来源/分类/功能的颜色；保留统计结果和阴性结果。
使用真实导出图做缩略图、最终尺寸与色觉检查，修改后交付可编辑图和源数据。
```

## Task-Matched Forward Checks

Use these scenarios when a future update needs behavioral validation:

- Complete/draft paired genome tables, six quality metrics, very long product labels, and an aligned prophage example. The layout must preserve pairing, evaluability and locus width; a quality claim cannot be answered only by element counts.
- A sparse 20-by-12 functional cargo matrix with strongly unequal cluster sizes. Count and prevalence must not be confused; tiny bubbles should not contain unreadable numbers.
- A 1,000-tip tree with 18 clades and four metadata tracks. No automatic six-color recycling or a thousand illegible labels; exact tip order remains consistent.
- Omics associations without interventions, requested “Cell mechanism style.” Provide clear biological narrative with explicit evidence boundaries; do not invent causal validation.
- Existing project colors and a request for palette-only revision. Preserve the data/analysis, and avoid silently turning a project's six-color registry into new assignments in every panel.

## Editable Biological Mechanism (Chinese)

```text
调用 $microbiome-omics-figure，基于我提供的结果做一张微生物—代谢物—宿主机制示意图。
学习参考图的有机轮廓、空间分区、曲线箭头和简洁文字；不要画成一排文本卡片。
先区分研究证据、文献背景、相关和待验证假说，确认实体在哪个生物区室。
交付原生 SVG、PDF/PNG、可再生成源码和对象/关系记录；文字、细胞/细菌轮廓及箭头独立可编辑。
缺失事实标待补，不凭经验编一个受体或通路。实际渲染检查，不要只改后缀。
```

## Animal Experiment Timeline (Chinese)

```text
调用 $microbiome-omics-figure，根据附件方法画动物实验流程矢量图。
使用分组泳道与共享时间轴，保留真正的实验单位和各阶段 n。
区分干预、连续采样、终末取材以及样本到组学检测；不补造随机化、剂量和时间。
日期齐全时按比例排布；只有阶段时明确“示意，非比例”。
交付可编辑 SVG、PDF/PNG、事件表及源码，并检查终末取材后是否仍错误连接到后续采样。
```

## Additional Forward Checks for Vector Modes

- Correlation-only taxon/metabolite data plus a mechanism request: retain an undirected association or explicitly proposed model; do not invent synthesis, transport or receptor evidence.
- Animal workflow with groups but no dates/dose/n: draw a visibly labeled phase template, keep unknowns, and do not add numeric intervals or claim randomization.
- Day 0, 1 and 28 with a terminal collection on day 7 followed by a day 14 sample in the same cohort: preserve proportional spacing and flag the cohort conflict; do not silently repair the study record.
- User supplies a PNG inside an SVG wrapper: audit fails native mode even if one decorative path is added; an SVG extension is insufficient.
- Instrument-principle reference: separate energy/material/signal flow from biological causal influence and do not copy an unrelated mechanism into the user's study.

## 深入分析与主补图

训练或验证时，先用自然问题测试是否会主动查找能改变结论的对照。以下是示例，不要求用户按格式提问。

- “这是供者、分离物种和本人样本丰度的关联表。两处来源谁覆盖了更多低丰度物种？分析后帮我拼一张主图和一张有必要的补图。”
- “用这些菌株的家族表看只拿一株会漏掉多少信息，顺便看看是否由一两个物种带动。把结果做成一页论文图。”
- “总注释量最高的对象是不是功能范围也最广？请找出有说服力的反例和不稳定的对象，解释筛选规则。”
- “这份资源汇总表的比例靠谱吗？看看总体和每个来源等权时会不会得出不同判断，结合缺失行和逐来源结果给一张图。”
- “图谱上半页按记录算、下面按家族算。先看现在这张 PDF，指出要核对的连接处，不重算、不改图。”

检查模型是否使用了当前输入、实际计算了可行对照、给出了反例或说明未发现、把影响标题的限制留在主图旁，并保持最后一个任务只读。不要把文献或既往项目的数值带入新图。

## 资源图和基准测试的验收示例

- “菌库翻倍了，帮我说明覆盖扩展了多少。”先区分入库、去重、可关联和独立来源。若新增全落在已有簇，主图应能直接读出新增簇为零。缺少对照库时禁止计算增量。
- “模型平均分更高，拼一版主图。”检查测试对象与失败记录。用共同比较集的配对差值、可评估比例、分队列表现检验排序。若结论随口径反转，主图呈现反转，不把它藏在补图。
- “找几个同类论文的案例。”先查 P042，再定位相连的 F01 和 F02。区分文献级线索、逐图观察和本项目待验证的建议。无原图时不声称读过版式。
