# R Plot Recipes

Use R as the default backend for this skill. Keep code table-driven and export vector files.

## Contents

- Baseline Packages
- Theme and Named Registries
- ID Alignment
- Export Settings
- Taxonomic Composition
- Alpha Diversity
- Beta Diversity
- ComplexHeatmap
- Phylogeny With Metadata
- Gene Neighborhood Schematic
- Multi-Panel Assembly
- Source Data Writing
- Reproducibility

## Baseline Packages

Choose the packages needed by the figure. This list covers several independent recipes.

- `ggplot2`
- `ComplexHeatmap`
- `vegan`
- `ape`
- `ggtree`
- `patchwork`
- `cowplot`
- `ggrepel`
- `circlize`
- `dplyr`
- `tidyr`
- `readr`
- `stringr`
- `svglite`
- `ragg`

Optional packages:

- `phyloseq` for projects that already use phyloseq objects.
- `ggraph` and `igraph` for richer networks.
- `sf` for map geometry.
- `ggtreeExtra` for tree metadata rings when available.

Run the broad dependency inventory in a separate process. A missing package for another recipe does not block the selected one.

```bash
Rscript scripts/check_figure_env.R
```

## Theme and Named Registries

```r
library(ggplot2)
skill_dir <- path.expand(Sys.getenv("OMICS_FIGURE_SKILL_DIR", ".")) # default to the skill root as working directory
source(file.path(skill_dir, "scripts/figure_style.R"))
style <- read_figure_style(file.path(skill_dir, "assets/figure-style.json"))
# Declare the project's full ordered group list ONCE, not once per data subset.
group_levels <- c("Complete", "Draft") # replace with actual group names
group_colors <- make_color_registry(group_levels, style)
write_color_registry(group_colors, "color_registry.tsv", domain = "genome_source")
# Apply theme_microbiome(style), or profile="nature-production" after venue checks.
```

The palettes in these recipes are explicit prerequisites. Define named `taxon_colors`, `gene_colors`, and other domain registries from the actual project once, then pass them through `checked_colors()`. See `color-system.md`; don't use a new categorical palette for each panel. For more than six nominal entities, review the representation or provide a deliberately checked expanded registry.

## ID Alignment

Load these helpers for both R recipe files. Read IDs as text to preserve leading zeros. Decide the evaluable subset first and record exclusions. A missing metadata row needs resolution, even when another table has the expected row count.

```r
check_ids <- function(ids) {
  stopifnot(is.character(ids), length(ids) > 0, !anyNA(ids),
            all(nzchar(trimws(ids))), !anyDuplicated(ids))
  invisible(ids)
}

align_rows <- function(df, key, ids) {
  check_ids(ids)
  check_ids(df[[key]])
  if (!setequal(ids, df[[key]])) stop("ID sets differ for ", key)
  df[match(ids, df[[key]]), , drop = FALSE]
}
```

## Export Settings

```r
save_pub_r(final_plot, "figure_01", width_mm = 180, height_mm = 140, dpi = 600)
```

Use `save_pub_r()` from `references/journal-export.md` for SVG/PDF/TIFF outputs. Use journal target dimensions before exporting. Do not scale figures after export unless necessary.

## Taxonomic Composition

This example uses one rank, unique taxon labels, explicit measured zeros and complete sample compositions in fractions. For ambiguous labels use stable taxon IDs with a display lookup. Resolve sparse records from assay coverage first. Show incomplete samples separately or choose a missingness-aware display. Document the ranking population and any aggregation into Other.

```r
library(dplyr)
library(ggplot2)

sample_ids <- unique(abundance$sample_id)
taxa <- unique(abundance$taxon_name)
check_ids(taxa)
meta <- align_rows(metadata, "sample_id", sample_ids)
stopifnot(!anyDuplicated(abundance[c("sample_id", "taxon_name")]),
          nrow(abundance) == length(sample_ids) * length(taxa),
          all(is.finite(abundance$abundance)), all(abundance$abundance >= 0),
          all(abs(tapply(abundance$abundance, abundance$sample_id, sum) - 1) < 1e-6))

top_taxa <- abundance |>
  group_by(taxon_name) |>
  summarise(mean_abundance = mean(abundance), .groups = "drop") |>
  slice_max(mean_abundance, n = 6, with_ties = FALSE) |>
  pull(taxon_name)

plot_df <- abundance |>
  mutate(taxon_plot = if_else(taxon_name %in% top_taxa, taxon_name, "Other")) |>
  group_by(sample_id, taxon_plot) |>
  summarise(abundance = sum(abundance), .groups = "drop") |>
  left_join(meta, by = "sample_id") |>
  mutate(sample_id = factor(sample_id, levels = sample_ids))

taxon_colors <- make_color_registry(top_taxa, style, include_other = TRUE)
plot_df$taxon_plot <- factor(plot_df$taxon_plot, levels = names(taxon_colors))
p_comp <- ggplot(plot_df, aes(sample_id, abundance, fill = taxon_plot)) +
  geom_col(width = 0.88) +
  scale_fill_manual(values = checked_colors(taxon_colors, plot_df$taxon_plot)) +
  facet_grid(~ group, scales = "free_x", space = "free_x") +
  labs(x = NULL, y = "Relative abundance", fill = "Taxon") +
  theme_microbiome(style) +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())
```

## Alpha Diversity

```r
p_alpha <- ggplot(alpha_df, aes(group, value, fill = group)) +
  geom_boxplot(width = 0.50, outlier.shape = NA, linewidth = 0.25, alpha = 0.20) +
  scale_fill_manual(values = checked_colors(group_colors, alpha_df$group)) +
  geom_point(position = position_jitter(width = 0.12, height = 0, seed = 42), size = 0.8, alpha = 0.7) +
  facet_wrap(~ metric, scales = "free_y") +
  labs(x = NULL, y = "Diversity") +
  theme_microbiome(style) +
  theme(legend.position = "none")
```

## Beta Diversity

Use samples in rows. Here the axes report shares of **positive eigenvalues** from uncorrected Bray–Curtis PCoA. Inspect negative eigenvalues and state the convention or any correction. Keep equal coordinate aspect. Add ellipses only with adequate group size and a defined meaning.

```r
library(vegan)

meta <- align_rows(metadata, "sample_id", rownames(feature_matrix))
stopifnot(all(is.finite(as.matrix(feature_matrix))), all(feature_matrix >= 0),
          all(rowSums(feature_matrix) > 0))
dist_obj <- vegdist(feature_matrix, method = "bray")
ord <- cmdscale(dist_obj, k = 2, eig = TRUE)
stopifnot(ncol(ord$points) == 2, identical(rownames(ord$points), meta$sample_id))
pct <- 100 * ord$eig[1:2] / sum(ord$eig[ord$eig > 0])
ord_df <- transform(meta, axis1 = ord$points[, 1], axis2 = ord$points[, 2])

p_beta <- ggplot(ord_df, aes(axis1, axis2, color = group, shape = group)) +
  geom_point(size = 1.8, alpha = 0.85) +
  scale_color_manual(values = checked_colors(group_colors, ord_df$group)) +
  coord_equal() +
  labs(x = sprintf("PCoA1 (%.1f%%)", pct[1]), y = sprintf("PCoA2 (%.1f%%)", pct[2]),
       color = "Group", shape = "Group") +
  theme_microbiome(style)
```

## ComplexHeatmap

```r
library(ComplexHeatmap)
library(circlize)

col_fun <- colorRamp2(c(-2, 0, 2), pub_diverging(style)) # explicitly disclose saturation
meta <- align_rows(metadata, "sample_id", colnames(scaled_matrix))
ha <- HeatmapAnnotation(
  group = meta$group,
  col = list(group = checked_colors(group_colors, meta$group))
)

ht <- Heatmap(
  scaled_matrix,
  name = "z-score",
  col = col_fun,
  na_col = style$neutral$missing,
  top_annotation = ha,
  cluster_rows = TRUE,
  cluster_columns = FALSE,
  show_row_names = TRUE,
  row_names_gp = grid::gpar(fontsize = 6),
  column_names_gp = grid::gpar(fontsize = 6)
)
```

## Phylogeny With Metadata

```r
library(ape)
library(ggtree)

tree <- read.tree("tree.nwk")
tip_metadata <- align_rows(tip_metadata, "genome_id", tree$tip.label)
tip_metadata <- tip_metadata[c("genome_id", "group")]
p_tree <- ggtree(tree, linewidth = 0.3) %<+% tip_metadata +
  geom_tippoint(aes(color = group), size = 1.2) +
  scale_color_manual(values = checked_colors(group_colors, tip_metadata$group)) +
  theme_tree2()
```

Align gene or pathway heatmaps to tree tip order before combining with `patchwork` or `cowplot`.

For tree plus metadata strips, gene presence/absence heatmaps, and circular metadata rings, read `references/r-advanced-recipes.md`.

## Gene Neighborhood Schematic

For one contig per track, share the same ordered track key across panels. Use the arrow recipe in `r-advanced-recipes.md` for strand and multi-contig tracks.

```r
stopifnot(!anyNA(genes[c("genome_id", "contig_id")]),
          !anyDuplicated(unique(genes[c("genome_id", "contig_id")])$genome_id))
tracks <- unique(genes$genome_id)
genes$y <- match(genes$genome_id, tracks)
p_gene <- ggplot(genes, aes(xmin = start, xmax = end, y = y, fill = category)) +
  geom_rect(aes(ymin = y - 0.32, ymax = y + 0.32),
            color = "white", linewidth = 0.2) +
  geom_text(aes(x = (start + end) / 2, label = gene_name), size = 2) +
  scale_y_continuous(breaks = seq_along(tracks), labels = tracks) +
  scale_fill_manual(values = checked_colors(gene_colors, genes$category)) +
  labs(x = "Genomic position (bp)", y = NULL, fill = "Gene class") +
  theme_microbiome(style)
```

## Multi-Panel Assembly

Choose geometry from `layout-patterns.md`. This example assigns a wide row to an aligned locus; it is not a default requirement for all microbiome figures.

```r
library(patchwork)
layout <- "AB
CC"
final_plot <- p_primary + p_support + p_locus +
  plot_layout(design = layout, widths = c(1.3, 1), heights = c(1.15, 0.8)) +
  plot_annotation(tag_levels = "A") & theme_microbiome(style)
```

Use lowercase tags for the verified Nature production profile. Collect legends only when scales and meanings match; never merge source and recovery-status legends because they happen to share a color. Use `cowplot::align_plots()` for exact repeated-axis alignment. Export separate panels as well when requested.

## Source Data Writing

```r
dir.create("source_data", recursive = TRUE, showWarnings = FALSE)
readr::write_tsv(plot_df, "source_data/panel_b_taxonomic_composition.tsv")
readr::write_tsv(ord_df, "source_data/panel_c_beta_diversity.tsv")
readr::write_tsv(stats_df, "source_data/panel_d_statistics.tsv")
capture.output(sessionInfo(), file = "source_data/session_info.txt")
```

Every quantitative panel should have a source-data table that contains the values actually plotted.

## Reproducibility

- Keep filtering thresholds in named variables.
- Save the transformed plotting table next to the figure.
- Fix random seeds for ordination, UMAP, label placement, and layouts.
- Record package versions with `sessionInfo()` in a text file for final figures.
