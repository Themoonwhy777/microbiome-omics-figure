#!/usr/bin/env Rscript
# Rscript validate_figure_package.R --dir <bundle> [--mode auto|data-figure|graphical-abstract|hybrid] [--vector-only]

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

pkg_dir <- get_arg("--dir", getwd())
mode <- get_arg("--mode", "auto")
vector_only <- "--vector-only" %in% args
pkg_dir <- normalizePath(pkg_dir, mustWork = FALSE)

if (!dir.exists(pkg_dir)) {
  stop("Figure package directory does not exist: ", pkg_dir, call. = FALSE)
}

cat("Checking figure package: ", pkg_dir, "\n", sep = "")

# Filter package-relative paths so an ancestor named "qa" does not hide the figure.
exports <- list.files(pkg_dir, pattern = "\\.(svg|pdf|tiff?|png)$", recursive = TRUE, ignore.case = TRUE)
support <- "(^|/)(source_data|source_artwork|scripts|qa|assets|references|tests)/"
exports <- exports[!grepl(support, exports, ignore.case = TRUE)]
exports <- exports[!grepl("^(palette|color)[_-]diagnostics\\.", basename(exports), ignore.case = TRUE)]
vector_files <- file.path(pkg_dir, grep("\\.(svg|pdf)$", exports, ignore.case = TRUE, value = TRUE))
raster_files <- file.path(pkg_dir, grep("\\.(tiff?|png)$", exports, ignore.case = TRUE, value = TRUE))

support_files <- function(folder, extensions) {
  list.files(file.path(pkg_dir, folder), pattern = paste0("\\.(", extensions, ")$"),
             full.names = TRUE, recursive = TRUE, ignore.case = TRUE)
}
source_files <- support_files("source_data", "tsv|csv|txt")
artwork_files <- support_files("source_artwork", "svg|ai|pdf|pptx|key|fig|json|txt|md")
script_files <- support_files("scripts", "r|py")
qa_files <- support_files("qa", "md|txt")

# Keep ancillary records in the privacy scan, but do not count them as data or QA.
text_files <- c(source_files, artwork_files, script_files, qa_files)
records <- function(files) {
  metadata <- "^(session[_-]?info|color[_-]?registry|palette[_-]?registry)\\."
  files[!grepl(metadata, basename(files), ignore.case = TRUE)]
}
source_files <- records(source_files)
artwork_files <- records(artwork_files)
qa_files <- records(qa_files)

if (identical(mode, "auto")) {
  mode <- if (!length(artwork_files)) "data-figure" else if (length(source_files)) "hybrid" else "graphical-abstract"
}
if (!mode %in% c("data-figure", "graphical-abstract", "hybrid")) {
  stop("--mode must be auto, data-figure, graphical-abstract, or hybrid", call. = FALSE)
}
cat("Mode: ", mode, "\n", sep = "")

check_nonempty <- function(files, label) {
  if (length(files) == 0) {
    cat("MISSING  ", label, "\n", sep = "")
    return(FALSE)
  }
  sizes <- file.info(files)$size
  empty <- files[is.na(sizes) | sizes == 0]
  if (length(empty) > 0) {
    cat("EMPTY    ", label, ": ", paste(basename(empty), collapse = ", "), "\n", sep = "")
    return(FALSE)
  }
  cat("OK       ", label, ": ", length(files), " file(s)\n", sep = "")
  TRUE
}

ok <- TRUE
ok <- check_nonempty(vector_files, "vector-format files (editability requires inspection)") && ok
if (vector_only) {
  cat("SKIP     preview or journal raster export (--vector-only)\n")
} else {
  ok <- check_nonempty(raster_files, "preview or journal raster export (PNG/TIFF)") && ok
}
if (mode %in% c("data-figure", "hybrid")) {
  ok <- check_nonempty(source_files, "source_data tables") && ok
}
if (mode %in% c("graphical-abstract", "hybrid")) {
  ok <- check_nonempty(artwork_files, "source_artwork files") && ok
}
if (length(script_files) > 0) {
  ok <- check_nonempty(script_files, "figure scripts") && ok
} else if (mode %in% c("data-figure", "hybrid")) {
  cat("MISSING  figure scripts\n")
  ok <- FALSE
} else {
  cat("OK       figure scripts: optional for graphical abstracts\n")
}
ok <- check_nonempty(qa_files, "QA or figure contract notes") && ok

private_path_hits <- character()
text_files <- grep("\\.(svg|json|txt|md|r|py|csv|tsv)$", text_files, ignore.case = TRUE, value = TRUE)
for (path in text_files) {
  lines <- tryCatch(readLines(path, warn = FALSE), error = function(e) character())
  hit <- grep("/Users/|/private/|/Volumes/", lines, value = TRUE)
  if (length(hit) > 0) private_path_hits <- c(private_path_hits, path)
}

if (length(private_path_hits) > 0) {
  cat("WARN     private local paths found in text files: ", paste(unique(basename(private_path_hits)), collapse = ", "), "\n", sep = "")
}

if (ok) {
  cat("PASS: figure package has the expected deliverables. This checks presence, not visual quality, scientific validity, or editability.\n")
} else {
  cat("FAIL: figure package is missing required deliverables.\n")
  quit(status = 1)
}
