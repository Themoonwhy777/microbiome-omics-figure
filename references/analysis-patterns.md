# Analysis-Aware Figure Routing

Read when the biological question or figure set is being planned. Updated from this user's explicit scope and relevant prior work: most work is microbial omics/genomics; a smaller portion adds strain or animal validation. These are task patterns, not assumptions that every project has these data. Do not reuse historical sample counts, thresholds, or scientific results without reading the current project's sources.

| Analysis family | Useful figure grammar | Preserve in the evidence |
|---|---|---|
| Complete versus draft genome resources | Paired points/intervals, ECDF, quality-class bars, aligned loci | Pair identity, ANI strata, evaluable denominator; different strains versus same isolate |
| MGE / prophage / plasmid integrity | Coverage versus best-contig coverage; junction status; CDS/locus tracks | Continuity, boundaries and homolog confidence; no-homology is not automatically failed assembly |
| Functional gene completeness and assembly discordance | Per-genome paired estimates, truncation classes, high-identity examples | ORF integrity versus annotation presence; candidate structural discordance versus confirmed misassembly |
| Breakpoint or functional enrichment | Ranked Top10/20 estimates with CI or explicit uncertainty, null line, q values | Exact product names where requested; background, genomic context, normalization, clustered units |
| Functional cargo: COG / KO / CAZy / AMR / defense | Prevalence intervals, gene/feature matrix, UpSet, adjusted effects | Overlapping categories, coverage denominators, cluster deduplication, functional specificity |
| Phylogeny and source distribution | Clade overview with aligned thin metadata; focal zoom | Stable tip order; mixed ranks marked; long labels and large tree limits |
| Host breadth / plasmid sharing | Breadth comparisons, rarefaction, filtered module network | Host versus donor breadth; sampling effort; shared cluster does not demonstrate transfer |
| Genome-scale metabolic models | Model QC and phenotype prediction comparisons, reaction/module matrices, exchange predictions | Size is not accuracy; model/medium constraints; predicted flux versus observed metabolites |
| Circular genome, GC-skew, oriC/dnaA | Matched circular/linear coordinate tracks and landmark overlays | Circular origin, coordinate convention, strand, raw/cumulative skew distinction; prediction confidence |
| Growth, strain perturbation and animal follow-up | Individual replicates, paired/time-course estimates, genotype/phenotype alignment | Growth conditions, repeated units, baseline and relevant controls; gene necessity versus sufficiency |

## Follow the biological comparison

For analysis plus plotting, follow [analysis depth](analysis-depth.md). For high-density plates and main/supplement assignments use [linked panels](linked-panels.md). Use [worked analyses](worked-analyses.md) when the design matches. For a narrow revision leave the existing analysis intact.

For a resource paper, a useful route is coverage/quality -> repertoire or ecological structure -> functional implication -> robustness/representative locus. For a functional plasmid paper, consider global repertoire -> host/lineage distribution -> specific cargo architecture -> candidate case; add perturbation or animal evidence only when available. A gene-to-phenotype mechanism is conditional, not the default ending.

If the user asks for individual-gene Top10/20, preserve that granularity. Do not replace it with broad functional categories. If paired comparisons are requested, preserve pairing in the visual and analysis. If many independently editable panels are requested, export them individually plus an optional assembly map; do not force a composite-only delivery.

New-analysis requests need a new biological question, a supported statistic and new source tables. They should not be answered with the old panels in a different palette. Conversely, aesthetic revision alone must not introduce unrequested tests or optimize thresholds to produce a stronger-looking result.

## Domain-Specific Visual Traps

- Unassessable genomes need their own count, not a zero error rate.
- Null and negative results remain visible when they affect the claim.
- Genes nested in genomes and loci nested in plasmids are not independent biological replicates; uncertainty should respect the analytical unit.
- A network edge may mean co-carriage, co-occurrence, prediction, or validated interaction. Label which; do not use an arrow unless direction is supported or explicitly proposed.
- A genome-derived pathway or metabolic model does not measure in vivo activity. Separate annotation, prediction, culture readout, and animal outcome in the panel map.

## 资源论文的五个复核问题

需要从统计表推进到主补图时，用[组图指南](genome-resource-precedents.md)定位相近案例。下面每行只在输入支持时执行。

| 首图观察 | 紧邻的辨别性比较 | 输出与收窄结论的条件 |
|---|---|---|
| 收录条目增加 | 以相同参考库和可评估集合区分已有、首次覆盖与无法判断，再分解到独立来源 | 列出新增条目数和新增簇数。只有采集记录时，限于收录描述。 |
| 树上某分组占优 | 对齐叶序，旁列抽样次数，对照按记录等权和按独立对象等权的组间差值 | 报告差值变化，列出缺乏共同支持的谱系。 |
| 功能注释合计增加 | 在相同对象中并列总数、去重类别和共有可评估范围，回查方向相反的行 | 保留差异消失的口径，区分注释与实测。 |
| 预测看似准确 | 同一配对表画实测、预测与残差，分层列出有资格但缺少实测的对象 | 报告方向性偏差与适用范围，不凭相关系数声称校准良好。 |
| 新模型排名最高 | 对共同测试集比较逐对象差异和失败率，另列全体符合资格对象的可评估比例 | 若排名随排除规则改变，将变化与总体结果并排，保留独立验证的边界。 |
