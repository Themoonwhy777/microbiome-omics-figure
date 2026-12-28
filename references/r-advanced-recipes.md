# R Advanced Recipes

Load the style setup and **ID Alignment** helpers in [r-plot-recipes.md](r-plot-recipes.md). Define named registries for each nominal domain. Read `layout-patterns.md` before composing panels.

## Contents

- Compositional Transform Helpers
- PERMANOVA And Beta Dispersion Summary
- Ggtree With Metadata Strips
- Tree Plus Gene Presence Heatmap
- Circular Tree With Metadata Rings
- Pangenome Presence/Absence Heatmap
- Defense, AMR, Or CAZyme Heatmap
- Gene Neighborhood Arrows
- Phage-Host Bipartite Network
- Multi-Omics Availability Matrix

## Compositional Transform Helpers

```r
clr_transform <- function(mat, pseudocount = 0) {
  mat <- as.matrix(mat)
  stopifnot(is.numeric(mat), all(is.finite(mat)), all(mat >= 0), all(rowSums(mat) > 0),
            length(pseudocount) == 1, is.finite(pseudocount), pseudocount >= 0)
  if (any(mat == 0) && pseudocount == 0) stop("Specify a justified zero-handling method.")
  log_mat <- log(mat + pseudocount)
  sweep(log_mat, 1, rowMeans(log_mat), "-")
}

top_features_by_prevalence <- function(abundance, feature_col = "feature_id", value_col = "abundance", min_prev = 0.1) {
  ids <- abundance[c("sample_id", feature_col)]
  stopifnot(!anyNA(ids), !anyDuplicated(ids),
            nrow(ids) == length(unique(ids[[1]])) * length(unique(ids[[2]])),
            is.numeric(abundance[[value_col]]),
            all(is.na(abundance[[value_col]]) | (is.finite(abundance[[value_col]]) & abundance[[value_col]] >= 0)))
  abundance |>
    dplyr::group_by(.data[[feature_col]]) |>
    dplyr::summarise(n_evaluable = sum(!is.na(.data[[value_col]])),
                     n_positive = sum(.data[[value_col]] > 0, na.rm = TRUE),
                     prevalence = if (n_evaluable > 0) n_positive / n_evaluable else NA_real_,
                     .groups = "drop") |>
    dplyr::filter(prevalence >= min_prev)
}
```

For CLR, rows are samples. Document the zero rule, scale and sensitivity to any offset. A count-scale offset can swamp fractions. See [vegan transformations](https://vegandevs.github.io/vegan/reference/decostand.html). For prevalence, use one record per sample–feature pair including explicit observed zeros and NA for unevaluable observations. Keep the full denominator table before filtering if exclusions matter.

## PERMANOVA And Beta Dispersion Summary

Example for independent, freely exchangeable samples with a categorical batch covariate. For paired, blocked or repeated observations, design the permutation scheme around the tested contrast. Within-subject shuffling cannot test a group fixed within subjects. Reuse supplied statistical results for styling edits.

```r
library(vegan)

meta <- align_rows(metadata, "sample_id", rownames(feature_matrix))
stopifnot(all(is.finite(as.matrix(feature_matrix))), all(feature_matrix >= 0),
          all(rowSums(feature_matrix) > 0), !anyNA(meta[c("group", "batch")]))
meta$group <- factor(meta$group)
meta$batch <- factor(meta$batch)
design <- model.matrix(~ group + batch, meta)
stopifnot(qr(design)$rank == ncol(design), nrow(design) > ncol(design),
          all(table(meta$group) >= 2))
dist_obj <- vegdist(feature_matrix, method = "bray")
set.seed(42)
permanova <- adonis2(dist_obj ~ group + batch, data = meta, permutations = 999, by = "margin")
stopifnot("group" %in% rownames(permanova))
group_result <- permanova["group", c("R2", "F", "Pr(>F)"), drop = FALSE]
disp <- betadisper(dist_obj, meta$group)
disp_test <- permutest(disp, permutations = 999)

dir.create("source_data", showWarnings = FALSE)
capture.output(
  list(group_sizes = table(meta$group), permanova = permanova, beta_dispersion = disp_test),
  file = "source_data/beta_diversity_stats.txt"
)
```

Report the adjusted group term from this additive model. [adonis2](https://vegandevs.github.io/vegan/reference/adonis.html) tests the whole model with `by = NULL` and sequential terms with `by = "terms"`. The [dispersion check](https://vegandevs.github.io/vegan/reference/betadisper.html) above compares groups without batch adjustment. Interpret it separately.

## Ggtree With Metadata Strips

```r
library(ape)
library(ggtree)
library(ggplot2)

tree <- read.tree("tree.nwk")
tip_metadata <- readr::read_tsv("tip_metadata.tsv", col_types = readr::cols(genome_id = "c"))
tip_metadata <- align_rows(tip_metadata, "genome_id", tree$tip.label)
# ggtree joins on the first column. Keep display names separate from tip IDs.
tip_metadata <- dplyr::relocate(tip_metadata, genome_id) |>
  dplyr::rename(display_label = label)

p_tree <- ggtree(tree, linewidth = 0.25) %<+% tip_metadata +
  geom_tippoint(aes(color = habitat, shape = source_type), size = 1.2) +
  scale_color_manual(values = checked_colors(habitat_colors, tip_metadata$habitat)) +
  geom_tiplab(aes(label = display_label), size = 1.8, align = TRUE, linetype = "dotted") +
  theme_tree2() +
  theme(legend.position = "right")
```

Use labels only for focal clades or small trees. For large trees, replace `geom_tiplab()` with clade labels and metadata heatmaps.

## Tree Plus Gene Presence Heatmap

```r
library(ape)
library(ggtree)

tree <- read.tree("tree.nwk")
presence <- readr::read_tsv("gene_presence.tsv", col_types = readr::cols(genome_id = "c"))
presence_mat <- as.data.frame(align_rows(presence, "genome_id", tree$tip.label))
rownames(presence_mat) <- presence_mat$genome_id
presence_mat$genome_id <- NULL
stopifnot(all(is.na(as.matrix(presence_mat)) | as.matrix(presence_mat) %in% 0:1))

# Keep the raw calls and encode NA as its own legend entry.
display_mat <- as.matrix(presence_mat)
display_mat <- ifelse(is.na(display_mat), "Unassessed",
                      ifelse(display_mat == 1, "Detected", "Not detected"))
call_colors <- c("Not detected" = "#DCE5EB", "Detected" = "#334D60", "Unassessed" = "#E69F00")
p_tree <- ggtree(tree, linewidth = 0.25)
p_tree_heat <- gheatmap(
  p_tree,
  display_mat,
  offset = 0.02,
  width = 0.35,
  colnames_angle = 45,
  colnames_position = "top",
  font.size = 2.2
) +
  scale_fill_manual(values = call_colors, name = "Annotation")
# ggtree 3.12 + ggplot2 4 can replace aes(x,y) with the heatmap's coordinate table.
if (is.data.frame(p_tree_heat$mapping) && all(c("from", "to") %in% names(p_tree_heat$mapping))) {
  p_tree_heat$mapping <- p_tree$mapping
}
```

Use this for defense systems, AMR genes, CAZymes, BGC classes, or accessory gene families aligned to a phylogeny.

## Circular Tree With Metadata Rings

Use circular layout only when it improves space use and labels remain readable.

```r
p_circular <- ggtree(tree, layout = "circular", linewidth = 0.2) %<+% tip_metadata +
  geom_tippoint(aes(color = clade), size = 0.8) +
  scale_color_manual(values = checked_colors(clade_colors, tip_metadata$clade)) +
  theme(legend.position = "right")
```

If `ggtreeExtra` is available, use `geom_fruit()` for rings. If it is missing, use a rectangular tree plus `gheatmap()` instead of forcing a circular approximation.

## Pangenome Presence/Absence Heatmap

```r
library(ComplexHeatmap)
library(circlize)

check_ids(gene_presence$gene_family_id)
check_ids(names(gene_presence))
gene_mat <- as.matrix(gene_presence[setdiff(names(gene_presence), "gene_family_id")])
rownames(gene_mat) <- gene_presence$gene_family_id
stopifnot(all(is.na(gene_mat) | gene_mat %in% 0:1))
genome_meta <- align_rows(genome_metadata, "genome_id", colnames(gene_mat))

ha_col <- HeatmapAnnotation(
  clade = genome_meta$clade,
  host = genome_meta$host,
  col = list(clade = checked_colors(clade_colors, genome_meta$clade),
             host = checked_colors(host_colors, genome_meta$host))
)

ht <- Heatmap(
  gene_mat,
  name = "Presence",
  col = c("0" = "#DCE5EB", "1" = "#334D60"),
  na_col = "#E69F00",
  top_annotation = ha_col,
  cluster_rows = !anyNA(gene_mat),
  cluster_columns = !anyNA(gene_mat),
  show_column_names = FALSE,
  row_names_gp = grid::gpar(fontsize = 7)
)
```

Group rows by gene category when categories are known. Label the unassessed color in a separate key or caption when present. For missing calls this example retains input order. Preserve any supplied clustering and record any alternative distance or order explicitly.

## Defense, AMR, Or CAZyme Heatmap

```r
features <- align_rows(feature_annotation, "feature_id", rownames(feature_mat))
samples <- align_rows(sample_metadata, "sample_id", colnames(feature_mat))
stopifnot(all(is.na(feature_mat) | (is.finite(feature_mat) & feature_mat >= 0)))
log_mat <- log1p(feature_mat)
row_sd <- apply(log_mat, 1, stats::sd, na.rm = TRUE)
keep <- is.finite(row_sd) & row_sd > 0
# Record rows excluded because row z-score is undefined; never replace missingness with zero.
dir.create("source_data", showWarnings = FALSE)
writeLines(rownames(log_mat)[!keep], "source_data/rows_without_defined_zscore.txt")
stopifnot(any(keep))
feature_mat_z <- t(scale(t(log_mat[keep, , drop = FALSE])))

row_split <- features$category[keep]
col_split <- samples$group

ht <- ComplexHeatmap::Heatmap(
  feature_mat_z,
  name = "row z-score",
  col = circlize::colorRamp2(c(-2, 0, 2), pub_diverging(style)),
  na_col = "#858585",
  cluster_rows = !anyNA(feature_mat_z), cluster_columns = !anyNA(feature_mat_z),
  cluster_row_slices = !anyNA(feature_mat_z), cluster_column_slices = !anyNA(feature_mat_z),
  row_split = row_split,
  column_split = col_split,
  show_column_names = FALSE,
  row_names_gp = grid::gpar(fontsize = 7)
)
```

State the database, transform, saturation at ±2, missing color and excluded rows in the legend or caption. Mark missing cells redundantly if grayscale would confuse them with observed values.

## Gene Neighborhood Arrows

```r
library(ggplot2)

stopifnot(!anyNA(genes[c("genome_id", "contig_id", "start", "end", "strand")]),
          all(genes$strand %in% c("+", "-")), all(genes$start <= genes$end))
keys <- unique(genes[c("genome_id", "contig_id")])
tracks <- paste(keys$genome_id, keys$contig_id, sep = " / ")
check_ids(tracks)
genes <- genes |>
  dplyr::mutate(
    y = match(paste(genome_id, contig_id, sep = " / "), tracks),
    xmid = (start + end) / 2,
    arrow_end = ifelse(strand == "+", end, start),
    arrow_start = ifelse(strand == "+", start, end)
  )

p_neighborhood <- ggplot(genes) +
  geom_segment(
    aes(x = arrow_start, xend = arrow_end, y = y, yend = y, color = category),
    linewidth = 1.6,
    arrow = arrow(length = grid::unit(1.5, "mm"), type = "closed")
  ) +
  geom_text(aes(x = xmid, y = y + 0.18, label = gene_name), size = 2) +
  scale_y_continuous(breaks = seq_along(tracks), labels = tracks) +
  scale_color_manual(values = checked_colors(gene_colors, genes$category)) +
  labs(x = "Genomic position (bp)", y = NULL, color = "Gene class") +
  theme_microbiome(style)
```

Use this for HGT islands, integrons, prophages, BGCs, CAZyme loci, defense islands, or AMR neighborhoods.

## Phage-Host Bipartite Network

```r
library(igraph)
library(ggraph)

check_ids(nodes$node_id)
stopifnot(!anyNA(nodes$node_type), length(unique(nodes$node_type)) == 2)
nodes$type <- nodes$node_type == intersect(names(node_colors), nodes$node_type)[1]
side <- setNames(nodes$type, nodes$node_id)
stopifnot(all(side[as.character(edges$source)] != side[as.character(edges$target)]))
graph <- graph_from_data_frame(dplyr::relocate(edges, source, target),
                               vertices = dplyr::relocate(nodes, node_id), directed = FALSE)

p_network <- ggraph(graph, layout = "bipartite") +
  geom_edge_link(aes(width = weight, alpha = confidence), color = "grey55") +
  geom_node_point(aes(color = node_type, size = abundance), alpha = 0.9) +
  scale_color_manual(values = checked_colors(node_colors, nodes$node_type)) +
  geom_node_text(aes(label = label), repel = TRUE, size = 2) +
  scale_edge_width(range = c(0.2, 1.2)) +
  labs(edge_alpha = "Confidence", edge_width = "Weight") +
  theme_void(base_family = "Arial")
```

This example assumes numeric confidence, weight and abundance. Map evidence classes separately if provided and preserve the declared filtering criteria.

## Multi-Omics Availability Matrix

```r
meta <- align_rows(metadata, "sample_id", availability$sample_id)
as_flag <- function(x) {
  stopifnot(is.logical(x) || is.numeric(x), all(is.na(x) | x %in% 0:1))
  as.integer(x)
}
availability_long <- availability |>
  dplyr::mutate(dplyr::across(-sample_id, as_flag)) |>
  tidyr::pivot_longer(-sample_id, names_to = "layer", values_to = "available") |>
  dplyr::left_join(meta, by = "sample_id") |>
  dplyr::mutate(state = ifelse(is.na(available), "Unknown",
                               ifelse(available == 1, "Available", "Not available")))

p_avail <- ggplot(availability_long, aes(sample_id, layer, fill = state)) +
  geom_tile(color = "white", linewidth = 0.2) +
  facet_grid(~ group, scales = "free_x", space = "free_x") +
  scale_fill_manual(values = c("Not available" = "#C8CCD0", "Available" = "#40484F",
                               "Unknown" = style$neutral$missing)) +
  labs(x = NULL, y = NULL, fill = "Assay status") +
  theme_microbiome(style) +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())
```

Use this near the beginning of multi-omics figures so missingness is visible.
