# Shared style helpers. Source this file, then load the JSON explicitly.
read_figure_style <- function(path) {
  if (!requireNamespace("jsonlite", quietly = TRUE)) stop("Install jsonlite to read style tokens.")
  x <- jsonlite::fromJSON(path)
  if (!identical(x$schema_version, 1L)) stop("Unsupported figure style schema.")
  cols <- c(x$categorical, unlist(x$neutral), unlist(x$diverging))
  if (any(!grepl("^#[0-9A-Fa-f]{6}$", cols))) stop("Style contains invalid hex colors.")
  x
}

# Call once with the FULL ordered entity list, then save/reuse the registry.
make_color_registry <- function(entities, style, include_other = FALSE) {
  if (!is.character(entities) || !length(entities) || anyNA(entities) ||
      any(!nzchar(entities)) || anyDuplicated(entities)) stop("Use unique, nonempty entity names.")
  if ("Other" %in% entities) stop("Reserve Other via include_other=TRUE.")
  if (length(entities) > length(style$categorical)) {
    stop("Too many entities for this finite palette. Review facets, grouping, or an explicit expanded registry.")
  }
  cols <- setNames(style$categorical[seq_along(entities)], entities)
  if (include_other) cols <- c(cols, Other = style$neutral$other)
  cols
}

# Reject silently unmapped categories while preserving the full stable mapping.
checked_colors <- function(registry, observed) {
  if (is.null(names(registry)) || any(!nzchar(names(registry))) || anyDuplicated(names(registry))) {
    stop("Color registry must have unique entity names.")
  }
  unknown <- setdiff(unique(as.character(observed[!is.na(observed)])), names(registry))
  if (length(unknown)) stop("Unmapped categories: ", paste(unknown, collapse = ", "))
  registry
}

write_color_registry <- function(registry, path, domain) {
  utils::write.table(data.frame(domain = domain, entity = names(registry), hex = unname(registry)),
                     path, sep = "\t", row.names = FALSE, quote = FALSE)
}

pub_sequential <- function(n = 256) {
  if (!requireNamespace("viridisLite", quietly = TRUE)) stop("Install viridisLite for cividis.")
  viridisLite::cividis(n)
}

pub_diverging <- function(style) unname(unlist(style$diverging[c("negative", "center", "positive")]))

# Quartz avoids an XQuartz-dependent Cairo DLL on macOS. Verify the actual device.
save_figure_pdf <- function(plot, path, width_mm, height_mm, family = "Arial") {
  previous <- grDevices::dev.cur()
  if (isTRUE(capabilities("aqua"))) {
    grDevices::quartz(type = "pdf", file = path, width = width_mm / 25.4,
                     height = height_mm / 25.4, family = family)
  } else {
    grDevices::cairo_pdf(path, width = width_mm / 25.4,
                        height = height_mm / 25.4, family = family)
  }
  current <- grDevices::dev.cur()
  if (current == previous) stop("PDF device did not open; inspect the graphics-library warning.")
  on.exit(if (current %in% grDevices::dev.list()) grDevices::dev.off(current), add = TRUE)
  print(plot)
  grDevices::dev.off(current)
  if (!file.exists(path) || file.info(path)$size == 0) stop("PDF export did not create a nonempty file.")
  invisible(path)
}

theme_microbiome <- function(style, profile = "omics") {
  if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Install ggplot2.")
  p <- style$profiles[[profile]]
  if (is.null(p)) stop("Unknown style profile: ", profile)
  g <- style$geometry
  ggplot2::theme_classic(base_size = p$body_pt, base_family = style$font_family) +
    ggplot2::theme(
      text = ggplot2::element_text(color = style$neutral$ink),
      axis.text = ggplot2::element_text(size = p$body_pt, color = style$neutral$ink),
      axis.title = ggplot2::element_text(size = p$body_pt, face = "plain"),
      axis.line = ggplot2::element_line(linewidth = g$axis_mm, color = style$neutral$axis),
      axis.ticks = ggplot2::element_line(linewidth = g$tick_mm, color = style$neutral$axis),
      axis.ticks.length = grid::unit(1, "mm"),
      legend.title = ggplot2::element_text(size = p$body_pt, face = "plain"),
      legend.text = ggplot2::element_text(size = p$body_pt),
      legend.key.size = grid::unit(3, "mm"),
      legend.background = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(size = p$title_pt, face = "plain", hjust = 0),
      plot.tag = ggplot2::element_text(size = p$tag_pt, face = "bold"),
      plot.tag.position = "topleft",
      plot.margin = ggplot2::margin(g$margin_mm, g$margin_mm, g$margin_mm, g$margin_mm, unit = "mm"),
      strip.background = ggplot2::element_blank(),
      strip.text = ggplot2::element_text(size = p$body_pt, color = style$neutral$ink),
      panel.background = ggplot2::element_rect(fill = "white", color = NA),
      plot.background = ggplot2::element_rect(fill = "white", color = NA)
    )
}
