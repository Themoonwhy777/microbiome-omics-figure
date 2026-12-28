# Figure Archetypes

Use this reference to choose panel types for microbiome, microbial genomics, and multi-omics figures. Start with the claim, then choose the smallest panel set that supports it.

Read `analysis-patterns.md` first when routing this user's genome-resource, MGE, functional-cargo, or metabolic-model work. Use `layout-patterns.md` to assemble these primitives into an evidence story. Alpha/beta diversity panels are conditional, not a default microbiome checklist.

## Contents

- Cohort Or Study Overview
- Taxonomic Composition
- Compositional Association
- Alpha And Beta Diversity
- Differential Abundance Or Feature Association
- Functional Heatmap
- Genome-Resolved Microbiome Or MAG/SAG Catalog
- Phylogeny With Metadata
- Pangenome, HGT, And Mobile Elements
- Gene Neighborhood Or Locus Figure
- Virome And Phage-Host Interaction
- Multi-Omics Integration
- Machine Learning Or Deep Learning Results

## Cohort Or Study Overview

Use when the paper needs to orient readers to sampling design, body sites, time points, geography, host traits, or assay layers.

- Inputs: sample metadata, group labels, collection time, assay availability, optional map coordinates.
- Panels: study schematic, sample counts by group, timeline or Sankey-like flow, assay availability matrix.
- R tools: `ggplot2`, `patchwork`, `cowplot`; use `sf` only if map geometry is already available.
- Pitfalls: do not over-render protocol details; reserve panel space for biological results.

## Taxonomic Composition

Use when the claim concerns community structure, dominant taxa, core microbiome signatures, dietary or host associations, or compositional shifts.

- Inputs: abundance table, taxonomy table, metadata.
- Panels: stacked bars for selected samples or groups, prevalence-abundance scatter, alluvial changes over time, ternary or dot plot for selected taxa.
- R tools: `ggplot2`, `dplyr`, `tidyr`; avoid requiring `phyloseq`.
- Pitfalls: aggregate low-abundance taxa as "Other"; state relative vs absolute abundance; do not compare raw proportions without acknowledging compositionality.

## Compositional Association

Use when the claim concerns taxa or functions that differ by condition and the input is relative abundance or compositional counts.

- Inputs: count or relative-abundance table, metadata, feature statistics, prevalence.
- Panels: CLR heatmap, effect-size forest plot, prevalence-abundance dot plot, compositional ordination.
- R tools: `ggplot2`, `vegan`, optional differential abundance outputs from the user's pipeline.
- Pitfalls: do not present relative abundance as absolute biomass; report transform and filtering thresholds.

## Alpha And Beta Diversity

Use when the claim concerns richness, evenness, between-sample separation, ecological gradients, or intervention/time effects.

- Inputs: feature table, metadata, distance matrix or ordination coordinates.
- Panels: alpha diversity box/violin with points, PCoA/NMDS/UMAP scatter, distance-to-centroid plot, PERMANOVA summary.
- R tools: `vegan`, `ggplot2`, `ggrepel`.
- Pitfalls: show sample sizes; report distance metric; avoid unsupported cluster claims.

## Differential Abundance Or Feature Association

Use when the claim is about taxa, genes, pathways, proteins, metabolites, or genomes associated with condition, geography, age, lifestyle, diet, or disease.

- Inputs: feature statistics table with effect size, standard error or confidence interval, adjusted P value, feature annotation.
- Panels: volcano plot, forest plot, lollipop plot, ranked dot plot, compact heatmap for top features.
- R tools: `ggplot2`, `ComplexHeatmap`.
- Pitfalls: emphasize effect size and direction; avoid ranking by P value alone.

## Functional Heatmap

Use when the claim involves pathways, CAZymes, BGCs, resistance genes, defense systems, protein families, or enzyme classes across samples, genomes, clades, or conditions.

- Inputs: feature-by-sample or feature-by-genome matrix, row annotations, column metadata, optional clustering.
- Panels: annotated heatmap, side bars for taxonomy or metadata, row group labels, selected feature labels.
- R tools: `ComplexHeatmap`, `circlize`, `pheatmap` for simpler cases.
- Pitfalls: transform and scale explicitly; keep row labels readable; cluster only where meaningful.

## Genome-Resolved Microbiome Or MAG/SAG Catalog

Use when the claim involves new genome catalogs, assembly quality, novelty, dereplication, habitat distribution, or genome-resolved functions.

- Inputs: genome metadata, quality metrics, taxonomy, habitat/sample origin, completeness/contamination, functional summaries.
- Panels: quality scatter, taxonomy tree or bar, genome novelty plot, functional module heatmap, map or habitat distribution.
- R tools: `ggplot2`, `ComplexHeatmap`, `ggtree`.
- Pitfalls: separate quality evidence from biological interpretation; mark MAG/SAG/isolate sources clearly.

## Phylogeny With Metadata

Use when the claim depends on lineage structure, strain clades, taxonomic revision, host association, geographic spread, or evolutionary events.

- Inputs: Newick tree, tip metadata, clade labels, optional gene presence matrix.
- Panels: tree with metadata rings, clade zoom, gene/module heatmap aligned to tips, host or habitat strips.
- R tools: `ggtree`, `ape`, `ComplexHeatmap`.
- Pitfalls: use consistent tip IDs; do not overload trees with tiny labels; reserve labels for focal clades.

## Pangenome, HGT, And Mobile Elements

Use when the claim involves core/accessory genes, plasmids, integrons, transposons, HGT, prophages, defense islands, or resistance cassettes.

- Inputs: gene presence matrix, gene family annotations, genomic coordinates, mobile element calls, host taxonomy.
- Panels: pangenome accumulation curve, gene presence heatmap, gene neighborhood schematic, HGT route/network, clade-by-gene matrix.
- R tools: `ggplot2`, `ComplexHeatmap`, `ggtree`; use custom rectangles/arrows for gene neighborhoods.
- Pitfalls: distinguish co-occurrence from transfer; state evidence type for HGT or mobility.

## Gene Neighborhood Or Locus Figure

Use when the claim depends on local genomic context, such as defense islands, prophages, integrons, BGCs, CAZyme loci, AMR cassettes, or HGT breakpoints.

- Inputs: gene coordinate table, strand, gene category, genome or contig ID, optional clade order.
- Panels: aligned arrow schematic, clade or source labels, focal gene callouts, evidence table.
- R tools: `ggplot2`; use arrows and rectangles, not screenshots.
- Pitfalls: keep coordinate scale honest; do not imply synteny when neighborhoods are not aligned.

## Virome And Phage-Host Interaction

Use when the claim involves viral bins, RNA virosphere, phage cultivation, prophage-like elements, CRISPR spacer links, host range, or phage-bacteria dynamics.

- Inputs: viral genome/bin metadata, host predictions, abundance, taxonomy, lifestyle, CRISPR/prophage evidence.
- Panels: viral taxonomy or novelty plot, bipartite host-virus network, abundance heatmap, gene module schematic, temporal dynamics.
- R tools: `ggplot2`, `igraph` if available, `ggraph` if installed; otherwise use simple edge tables and `ggplot2`.
- Pitfalls: separate predicted from experimentally validated host links; encode confidence visually.

## Multi-Omics Integration

Use when metagenomes, metatranscriptomes, metaproteomes, metabolomes, host markers, or dietary exposures are combined.

- Inputs: matched sample metadata, feature matrices per omics layer, correlation or model outputs, pathway annotations.
- Panels: layer availability matrix, integrated heatmap, pathway-level scatter, correlation network, mediation or model summary.
- R tools: `ComplexHeatmap`, `ggplot2`, `patchwork`.
- Pitfalls: align sample IDs across layers; show missingness; do not imply causality from correlation.

## Machine Learning Or Deep Learning Results

Use when the paper reports model predictions, embeddings, annotations, universal protein language models, or classifier performance.

- Inputs: prediction table, truth labels, embeddings, feature importance, train/test split metadata.
- Panels: performance curves, confusion matrix, embedding scatter, feature importance, calibration plot.
- R tools: `ggplot2`, `ComplexHeatmap`.
- Pitfalls: separate training from held-out results; include baseline comparison and uncertainty.
