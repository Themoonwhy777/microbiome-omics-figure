# Data Contracts

Use these table contracts when asking for data, validating inputs, or writing plotting code. Prefer plain delimited files (`.csv`, `.tsv`) with stable IDs.

## Contents

- Common ID Rules
- Sample Metadata
- Abundance Table
- Taxonomy Table
- Alpha Diversity
- Ordination Or Distance
- Differential Feature Statistics
- Functional Matrix
- MAG, SAG, Or Isolate Metadata
- Phylogeny Inputs
- Pangenome And Mobile Element Inputs
- Network Inputs
- Multi-Omics Inputs
- Source Data Package
- Validation Checklist

## Common ID Rules

- Keep IDs stable, including leading zeros. Check uniqueness at the table’s actual grain, e.g. genome × feature in long data. An ID repeated across legitimate measurements is not a new biological replicate. Check join cardinality and unmatched keys before aggregation. See [reading checks](reading-checks.md).
- Do not rely on row names when exchanging data; include explicit ID columns.
- Keep one metadata row per sample or genome.
- Use the same ordering key across panels when comparing panels.
- Store missing values as empty cells or `NA`, not mixed placeholders.

## Sample Metadata

Required columns:

- `sample_id`
- `group` or the primary comparison variable

Useful columns:

- `subject_id`, `timepoint`, `body_site`, `host_species`, `age`, `sex`, `diet`, `disease_status`, `country`, `latitude`, `longitude`, `batch`, `assay`

## Abundance Table

Preferred long format:

- `sample_id`
- `feature_id` or `taxon_id`
- `abundance`
- optional `rank`, `taxon_name`

Wide format is acceptable when the first column is `sample_id` and remaining columns are taxa or features. State whether values are counts, relative abundance, CPM, CLR, TPM, or another transform.

## Taxonomy Table

Recommended columns:

- `taxon_id`
- `domain`, `phylum`, `class`, `order`, `family`, `genus`, `species`
- optional `strain`, `gtdb_taxonomy`, `ncbi_taxonomy`

## Alpha Diversity

Recommended columns:

- `sample_id`
- `metric`
- `value`

Common metrics: observed taxa, Shannon, Simpson, Faith PD, Chao1.

## Ordination Or Distance

Ordination coordinates:

- `sample_id`
- `axis1`
- `axis2`
- optional `axis3`, `method`, `distance`, `variance_axis1`, `variance_axis2`

Distance matrix:

- square matrix with matching sample IDs in first row and first column, or a long table with `sample_id_1`, `sample_id_2`, `distance`.

## Differential Feature Statistics

Recommended columns:

- `feature_id`
- `feature_name`
- `comparison`
- `effect_size`
- `log2_fold_change` or another named effect
- `p_value`
- `q_value` or `padj`
- optional `standard_error`, `ci_low`, `ci_high`, `prevalence`, `mean_abundance`, `annotation`

## Functional Matrix

Use for genes, pathways, CAZymes, BGCs, AMR genes, defense systems, proteins, metabolites, and enzyme families.

- Rows: features with `feature_id`, `feature_name`, `category`, optional `module`, `pathway`, `database`.
- Columns: samples, genomes, taxa, or groups.
- Values: counts, copy number, relative abundance, expression, spectral counts, intensities, or scores. State transform.

Recommended annotation columns:

- `database`: KEGG, eggNOG, CAZy, CARD, VFDB, antiSMASH, DefenseFinder, PADLOC, Pfam, UniRef, or other source.
- `feature_class`: pathway, KO, COG, CAZyme family, AMR gene, BGC class, defense system, protein family, metabolite.
- `direction`: enriched, depleted, present, absent, up, down, or unchanged when derived from statistics.

## MAG, SAG, Or Isolate Metadata

Recommended columns:

- `genome_id`
- `source_type` with values such as `MAG`, `SAG`, `isolate`
- `sample_id` or `study_id`
- `completeness`
- `contamination`
- `taxonomy`
- `species_cluster` or `ANI_cluster`
- optional `habitat`, `host`, `country`, `assembly_size`, `n50`, `gc`, `num_contigs`

## Phylogeny Inputs

- Tree file: Newick with tip labels matching `genome_id`, `taxon_id`, or `strain_id`.
- Tip metadata: one row per tip with clade, host, habitat, group, and highlighted features.
- Optional aligned matrix: gene or pathway presence/absence with IDs matching tree tips.

Recommended tip metadata columns:

- `genome_id`
- `label`
- `clade`
- `gtdb_taxonomy`
- `source_type`
- `host`
- `habitat`
- `group`
- optional `completeness`, `contamination`, `ani_cluster`, `country`, `highlight`

## Pangenome And Mobile Element Inputs

Gene presence matrix:

- rows: `gene_family_id`
- columns: genomes or strains
- values: `0/1`, copy number, or normalized abundance

Gene neighborhood:

- `genome_id`, `contig_id`, `start`, `end`, `strand`, `gene_id`, `gene_name`, `family`, `category`

Mobile element or HGT evidence:

- `element_id`, `element_type`, `genome_id`, `host_taxon`, `evidence_type`, `confidence`, optional `donor`, `recipient`, `start`, `end`

## Network Inputs

Recommended edge table:

- `source`
- `target`
- `edge_type`
- `weight`
- `confidence`

Recommended node table:

- `node_id`
- `node_type`
- `label`
- optional `taxonomy`, `group`, `abundance`, `degree`, `highlight`

## Multi-Omics Inputs

For each omics layer, include a feature matrix and a feature annotation table. Also include a sample availability table:

- `sample_id`
- one Boolean or 0/1 column per layer, such as `metagenome`, `metatranscriptome`, `metaproteome`, `metabolome`, `host_marker`

## Source Data Package

For final figures, create one plotted-data file per quantitative panel:

- `panel_a_metadata.tsv`
- `panel_b_abundance.tsv`
- `panel_c_ordination.tsv`
- `panel_d_feature_stats.tsv`
- `panel_e_heatmap_matrix.tsv`

Each table should contain values after filtering, aggregation, transformation, and ordering. Include a `README` or QA note only if it is needed to explain panel-to-file mapping.

## Validation Checklist

- IDs match across tables.
- Units and transforms are known.
- Group labels are stable and ordered.
- Missingness is explicit.
- Statistical outputs include direction and multiple-testing correction when used.
- Figure code records filtering thresholds.
- Source-data files can regenerate the plotted values.
- User-facing captions and manuscript text do not expose local paths.
