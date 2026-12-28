#!/usr/bin/env Rscript
# R diagnostics for the opaque sRGB review PNG rendered from an actual export.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Usage: Rscript proof_colors.R page.png <proof-directory>")
for (p in c("png","colorspace")) if (!requireNamespace(p, quietly=TRUE)) stop("Missing R package: ", p)
if (packageVersion("colorspace") < "2.1-0") stop("Use colorspace >= 2.1-0 with linear RGB simulation.")
src <- normalizePath(args[1], mustWork=TRUE)
out <- args[2]
dir.create(out, recursive=TRUE, showWarnings=FALSE)
im <- png::readPNG(src)
if (length(dim(im)) != 3 || !dim(im)[3] %in% 3:4 || (dim(im)[3] == 4 && any(im[,,4] != 1))) {
  stop("Use an opaque RGB review render such as proof_pdf.py's page.png.")
}
if (prod(dim(im)[1:2]) > 6000000) stop("Use a smaller review render (at most 6 megapixels).")
col <- grDevices::rgb(im[,,1], im[,,2], im[,,3])
pal <- unique(col)
idx <- match(col, pal)
modes <- list(grayscale=colorspace::desaturate, deutan=colorspace::deutan,
              protan=colorspace::protan, tritan=colorspace::tritan)
paths <- file.path(out, paste0(names(modes), ".png"))
if (src %in% normalizePath(paths, mustWork=FALSE)) stop("Choose a separate review directory.")
for (i in seq_along(modes)) {
  lut <- grDevices::col2rgb(modes[[i]](pal))/255
  # Neutralize one-level channel rounding differences from desaturation.
  if (names(modes)[i]=="grayscale") lut[1:3,] <- rep(colMeans(lut),each=3L)
  view <- array(0, dim=c(dim(im)[1:2], 3L))
  for (k in 1:3) view[,,k] <- lut[k,idx]
  png::writePNG(view, paths[i])
}
cat("Generated four diagnostic views using colorspace", as.character(packageVersion("colorspace")),
    "from", basename(src), "\nInspect actual marks. No accessibility verdict.\n")
