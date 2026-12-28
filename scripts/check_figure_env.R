#!/usr/bin/env Rscript

required_r <- c(
  "ggplot2",
  "ComplexHeatmap",
  "vegan",
  "ape",
  "ggtree",
  "patchwork",
  "cowplot",
  "ggrepel",
  "circlize"
)

recommended_r <- c(
  "dplyr",
  "tidyr",
  "readr",
  "stringr",
  "pheatmap",
  "svglite",
  "ragg",
  "jsonlite",
  "viridisLite"
)

optional_r <- c(
  "phyloseq",
  "igraph",
  "ggraph",
  "sf",
  "ggtreeExtra",
  "colorspace",
  "png"
)

check_r <- function(pkgs) {
  vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)
}

cat("Microbiome omics figure environment check\n")
cat("R: ", R.version.string, "\n\n", sep = "")

r_required <- check_r(required_r)
r_recommended <- check_r(recommended_r)
r_optional <- check_r(optional_r)

print_block <- function(title, status) {
  cat(title, "\n", sep = "")
  for (pkg in names(status)) {
    mark <- if (isTRUE(status[[pkg]])) "OK" else "MISSING"
    cat("  ", mark, "  ", pkg, "\n", sep = "")
  }
  cat("\n")
}

print_block("Required R packages", r_required)
print_block("Recommended R packages", r_recommended)
print_block("Optional R packages", r_optional)

python <- Sys.which("python3")
if (nzchar(python)) {
  py_code <- c(
    "import importlib.util",
    "mods = ['pandas', 'numpy', 'matplotlib', 'seaborn', 'scipy', 'sklearn', 'networkx', 'svgwrite']",
    "for m in mods:",
    "    print(f'{m}:{importlib.util.find_spec(m) is not None}')"
  )
  py_file <- tempfile(fileext = ".py")
  writeLines(py_code, py_file, useBytes = TRUE)
  py_out <- tryCatch(
    system2(python, py_file, stdout = TRUE, stderr = TRUE),
    error = function(e) paste("python-check-error:", conditionMessage(e))
  )
  unlink(py_file)
  cat("Optional Python backend packages\n")
  for (line in py_out) {
    parts <- strsplit(line, ":", fixed = TRUE)[[1]]
    if (length(parts) == 2) {
      mark <- if (identical(parts[2], "True")) "OK" else "MISSING"
      cat("  ", mark, "  ", parts[1], "\n", sep = "")
    } else {
      cat("  ", line, "\n", sep = "")
    }
  }
  cat("\n")
} else {
  cat("Optional Python backend packages\n  MISSING  python3\n\n")
}

missing_required <- names(r_required)[!r_required]
if (length(missing_required) > 0) {
  cat("FAIL: missing required R packages: ", paste(missing_required, collapse = ", "), "\n", sep = "")
  quit(status = 1)
}

missing_recommended <- names(r_recommended)[!r_recommended]
missing_optional <- names(r_optional)[!r_optional]

cat("PASS: required R plotting backend is available.\n")
if (length(missing_recommended) > 0) {
  cat("WARN: missing recommended R packages: ", paste(missing_recommended, collapse = ", "), "\n", sep = "")
}
if (length(missing_optional) > 0) {
  cat("WARN: missing optional R packages: ", paste(missing_optional, collapse = ", "), "\n", sep = "")
}
