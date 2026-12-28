#!/usr/bin/env Rscript

args <- commandArgs(trailingOnly = TRUE)

get_arg <- function(flag, default = NULL) {
  hit <- which(args == flag)
  if (length(hit) > 0 && hit[1] < length(args)) {
    return(args[hit[1] + 1])
  }
  eq_hit <- grep(paste0("^", flag, "="), args, value = TRUE)
  if (length(eq_hit) > 0) {
    return(sub(paste0("^", flag, "="), "", eq_hit[1]))
  }
  default
}

script_path <- {
  all_args <- commandArgs(FALSE)
  file_arg <- grep("^--file=", all_args, value = TRUE)
  if (length(file_arg) > 0) sub("^--file=", "", file_arg[1]) else "scripts/index_pdf_corpus.R"
}

skill_dir <- normalizePath(file.path(dirname(script_path), ".."), mustWork = FALSE)
pdf_dir <- get_arg("--pdf-dir", getwd())
if (!dir.exists(pdf_dir)) stop("Supply an existing --pdf-dir.")
pdfs <- list.files(pdf_dir, pattern = "\\.pdf$", full.names = TRUE, ignore.case = TRUE)
pdfs <- sort(normalizePath(pdfs[!dir.exists(pdfs)]))
if (!length(pdfs)) stop("No PDFs found in the requested directory.")
out_path <- path.expand(get_arg("--out", "paper-corpus-local.md"))
if (file.exists(out_path) || isTRUE(nzchar(Sys.readlink(out_path),keepNA=TRUE)) ||
    !grepl("\\.md$",out_path,ignore.case=TRUE)) stop("Supply a new .md file.")
parent <- normalizePath(dirname(out_path), mustWork=TRUE)
if (parent == skill_dir || startsWith(parent,paste0(skill_dir,"/"))) stop("Use an output outside the skill.")
out_path <- file.path(parent,basename(out_path))

clean_title <- function(path) {
  x <- basename(path)
  x <- sub("\\.pdf$", "", x, ignore.case = TRUE)
  x <- gsub("[[:space:]]+", " ", x)
  x <- trimws(x)
  x
}

detect_year <- function(title) {
  m <- regexpr("(20[0-9]{2}|19[0-9]{2})", title)
  if (m[1] < 0) return("")
  regmatches(title, m)
}

detect_journal <- function(title) {
  lower <- tolower(title)
  patterns <- c(
    "nature microbiology" = "Nature Microbiology",
    "nature reviews microbiology" = "Nature Reviews Microbiology",
    "nature reviews" = "Nature Reviews",
    "cell genomics" = "Cell Genomics",
    "cell reports" = "Cell Reports",
    "gut microbes" = "Gut Microbes",
    "science bulletin" = "Science Bulletin",
    "sci adv" = "Science Advances",
    "microbiome" = "Microbiome",
    "nature" = "Nature",
    "cell" = "Cell",
    "imeta" = "iMeta",
    "npj" = "npj",
    "nbt" = "Nature Biotechnology",
    "chm" = "Cell Host & Microbe",
    "nc" = "Nature Communications",
    "n micro" = "Nature Microbiology"
  )
  for (pat in names(patterns)) {
    if (grepl(pat, lower, fixed = TRUE)) return(patterns[[pat]])
  }
  ""
}

add_tag <- function(tags, condition, value) {
  if (condition) unique(c(tags, value)) else tags
}

detect_tags <- function(title) {
  x <- tolower(title)
  tags <- character()
  tags <- add_tag(tags, grepl("human|infant|neonatal|gut|bifidobacter|ruminococcus|faecalibacterium|enterobacteriaceae|bacteroidales|segatella|cardiometabolic|disease|health", x), "human-gut-host")
  tags <- add_tag(tags, grepl("mouse|sheep|goat|buffalo|ungulate|termite|pig|c57bl", x), "animal-gut")
  tags <- add_tag(tags, grepl("marine|ocean|arctic|glacier|space|station|sediment|environment|crop|root|biofilm|plateau", x), "environmental")
  tags <- add_tag(tags, grepl("food|cheese|lactic acid|lactobacillus|probiotic|bifidobacterium|cultured|culturable|culturomics|biobank|isolate", x), "culture-probiotic-food")
  tags <- add_tag(tags, grepl("metagenom|mag|sag|genome bin|assembly|catalog|compendium|genomic encyclopedia", x), "genome-resolved-metagenomics")
  tags <- add_tag(tags, grepl("viral|virome|phage|prophage|rna virosphere", x), "virome-phage")
  tags <- add_tag(tags, grepl("resistome|mobilome|plasmid|integron|defensome|immune system|cassette|mobile|antimicrobial resistance", x), "mobile-resistome-defense")
  tags <- add_tag(tags, grepl("horizontal gene transfer|hgt|adaptive evolution|evolutionary|pangenome|fragment|core viral", x), "evolution-hgt-pangenome")
  tags <- add_tag(tags, grepl("metabolic|metaproteom|metabol|enzyme|cazy|cellulose|functional|annotation|carbohydrate|short-chain fatty acid|glycan|mucin", x), "function-metabolism-omics")
  tags <- add_tag(tags, grepl("deep learning|machine learning|artificial intelligence|transformer|prediction|ai", x), "ai-ml")
  if (length(tags) == 0) tags <- "microbiome-general"
  tags
}

detect_figure_cues <- function(tags, title) {
  x <- tolower(title)
  cues <- character()
  cues <- add_tag(cues, any(tags %in% c("human-gut-host", "animal-gut", "environmental", "culture-probiotic-food")), "cohort/study overview")
  cues <- add_tag(cues, grepl("microbiome|gut|community|ecosystem|core microbiome|population", x), "taxonomic composition")
  cues <- add_tag(cues, any(tags %in% c("genome-resolved-metagenomics", "culture-probiotic-food")), "MAG/SAG/isolate quality and taxonomy")
  cues <- add_tag(cues, any(tags %in% c("function-metabolism-omics", "mobile-resistome-defense")), "functional annotated heatmap")
  cues <- add_tag(cues, any(tags %in% c("evolution-hgt-pangenome", "virome-phage", "genome-resolved-metagenomics")), "phylogeny with metadata")
  cues <- add_tag(cues, any(tags %in% c("evolution-hgt-pangenome", "mobile-resistome-defense")), "gene presence/neighborhood schematic")
  cues <- add_tag(cues, any(tags %in% c("virome-phage")), "host-virus network")
  cues <- add_tag(cues, any(tags %in% c("ai-ml")), "model performance or embedding")
  if (length(cues) == 0) cues <- "multi-panel evidence map"
  cues
}

records <- lapply(pdfs, function(path) {
  title <- clean_title(path)
  tags <- detect_tags(title)
  data.frame(
    year = detect_year(title),
    journal = detect_journal(title),
    title = title,
    themes = paste(tags, collapse = ", "),
    figure_cues = paste(detect_figure_cues(tags, title), collapse = ", "),
    stringsAsFactors = FALSE
  )
})
records <- do.call(rbind, records)

lines <- c(
  "# Paper Corpus",
  "",
  "This index is generated from local PDF filenames. The PDF files are not copied into the skill.",
  "",
  paste0("- PDF count: ", nrow(records)),
  paste0("- Generated: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")),
  "",
  "## Theme Tags",
  "",
  "- `human-gut-host`: human gut, disease, health, age, lifestyle, host association.",
  "- `animal-gut`: mouse, sheep, goat, buffalo, pig, termite, ungulate, and other animal microbiomes.",
  "- `environmental`: marine, ocean, glacier, sediment, space, root, biofilm, and other environments.",
  "- `culture-probiotic-food`: isolates, culturomics, food-derived bacteria, lactic acid bacteria, probiotics.",
  "- `genome-resolved-metagenomics`: MAGs, SAGs, assembly, genome catalogs, binning, dereplication.",
  "- `virome-phage`: viral bins, phages, RNA virosphere, prophages, host-virus links.",
  "- `mobile-resistome-defense`: resistome, mobilome, plasmids, integrons, defense and immune systems.",
  "- `evolution-hgt-pangenome`: HGT, adaptive evolution, pangenome, fragment shuffling, lineage evolution.",
  "- `function-metabolism-omics`: functional annotation, enzymes, CAZymes, metabolism, metaproteomics, metabolomics.",
  "- `ai-ml`: deep learning, transformer, prediction, artificial intelligence, model interpretation.",
  "",
  "## Indexed Papers",
  "",
  "| # | Year | Journal | Title | DOI | Themes | Figure cues |",
  "|---:|---|---|---|---|---|---|"
)

escape_md <- function(x) {
  x <- gsub("|", "&#124;", x, fixed=TRUE)
  x
}

for (i in seq_len(nrow(records))) {
  row <- records[i, ]
  lines <- c(lines, paste0(
    "| ", i,
    " | ", escape_md(row$year),
    " | ", escape_md(row$journal),
    " | ", escape_md(row$title),
    " |  | ", escape_md(row$themes),
    " | ", escape_md(row$figure_cues), " (filename-derived) |"
  ))
}

writeLines(lines, out_path, useBytes = TRUE)
message("Wrote ", nrow(records), " PDF records to ", out_path)
