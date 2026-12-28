# Journal Export

Use this when finalizing Nature, Cell, Science, Microbiome, or other journal-ready figure files.

## Dimensions

Planning defaults only; check the current target journal instructions before submission. See `style-precedents.md` for sources and verification limits. Production compliance and aesthetic quality are separate.

Common starting points:

- Single column: 85 to 90 mm wide.
- Double column: 170 to 183 mm wide.
- Full page figure: about 180 mm wide by 220 to 240 mm tall.
- Compact multi-panel main figure: 180 mm wide by 120 to 160 mm tall.
- Graphical abstract / TOC graphic: follow the target journal when known; otherwise start with 1200 by 675 px or 180 by 101 mm for a 16:9 visual, and keep a vector master.

Always set dimensions before plotting. Do not rely on post-export scaling.

## R Export Helper

Load `scripts/figure_style.R` first. Use `svglite` for editable SVG when available, `save_figure_pdf()` for PDF (Quartz on macOS, Cairo elsewhere), and `ragg` for raster. `capabilities("cairo")` alone may be true even when a required graphics DLL is missing; verify the file was actually created.

```r
save_pub_r <- function(plot, filename, width_mm = 183, height_mm = 140, dpi = 600) {
  w <- width_mm / 25.4
  h <- height_mm / 25.4

  if (requireNamespace("svglite", quietly = TRUE)) {
    svglite::svglite(paste0(filename, ".svg"), width = w, height = h, bg = "white")
    print(plot)
    grDevices::dev.off()
  } else {
    message("svglite unavailable: editable PDF will be exported; SVG skipped.")
  }

  save_figure_pdf(plot, paste0(filename, ".pdf"), width_mm, height_mm, "Arial")

  if (requireNamespace("ragg", quietly = TRUE)) {
    ragg::agg_tiff(paste0(filename, ".tiff"), width = w, height = h, units = "in", res = dpi, background = "white")
    print(plot)
    grDevices::dev.off()
  } else {
    ggplot2::ggsave(paste0(filename, ".png"), plot = plot, width = width_mm, height = height_mm, units = "mm", dpi = dpi)
  }
}
```

For `ComplexHeatmap` objects:

```r
save_heatmap_pdf <- function(ht, filename, width_mm = 183, height_mm = 140) {
  if (isTRUE(capabilities("aqua"))) {
    grDevices::quartz(type = "pdf", file = paste0(filename, ".pdf"),
                     width = width_mm / 25.4, height = height_mm / 25.4, family = "Arial")
  } else {
    grDevices::cairo_pdf(paste0(filename, ".pdf"), width = width_mm / 25.4, height = height_mm / 25.4, family = "Arial")
  }
  if (grDevices::dev.cur() == 1L) stop("PDF device did not open.")
  on.exit(grDevices::dev.off())
  ComplexHeatmap::draw(ht)
}
```

## Python Export Helper

```python
def save_pub_py(fig, filename, dpi=600):
    # Set figsize and fit margins first. Tight cropping changes the canvas size.
    fig.savefig(f"{filename}.svg", facecolor="white")
    fig.savefig(f"{filename}.pdf", facecolor="white")
    fig.savefig(f"{filename}.tiff", dpi=dpi, facecolor="white")
```

Set:

```python
import matplotlib as mpl
mpl.rcParams["svg.fonttype"] = "none"
mpl.rcParams["pdf.fonttype"] = 42
```

## Recommended Output Package

```text
figure_01/
  figure_01.svg
  figure_01.pdf
  figure_01.tiff
  figure_01_preview.png
  source_data/
    panel_a_metadata.tsv
    panel_b_abundance.tsv
    panel_c_stats.tsv
  scripts/
    make_figure_01.R
  qa/
    figure_contract.md
    session_info.txt
```

For graphical abstracts:

```text
graphical_abstract/
  graphical_abstract.svg
  graphical_abstract.pdf
  graphical_abstract.tiff
  graphical_abstract_preview.png
  source_artwork/
    icons_or_shapes.svg
  qa/
    graphical_abstract_contract.md
```

Validate with:

```bash
Rscript scripts/validate_figure_package.R --dir graphical_abstract --mode graphical-abstract
```

## Final Checks

- SVG/PDF text remains editable unless the journal requests outlined text.
- TIFF resolution and accepted formats follow the actual target; vector lines/text do not have a DPI requirement. 600 dpi is a working export setting, not a universal submission rule.
- Background is white unless the panel is an image plate that requires black.
- File names do not contain spaces or private project names.
- Captions and manuscript text do not expose local filesystem paths.
- Scientific labels and arrows in graphical abstracts remain editable in the source artwork.

## Exact-Size and Font Verification

Set physical width and height before export and confirm the PDF page box afterwards. Avoid `bbox_inches="tight"` for fixed-size Matplotlib deliverables: it changes the output canvas. Fit margins or use constrained layout within the specified page instead. For SVG, confirm dimensions/viewBox and that required text is text. Some SVG devices convert glyphs to outlines; retaining an SVG extension does not prove editability. Preserve a vector PDF when an editable SVG exporter is unavailable and report the omitted format.

Render the delivered PDF/SVG for visual inspection. Other-language renderers are allowed for QA; do not redraw data in a different backend for the preview. Check embedded fonts with `pdffonts` when available and extracted labels with PDF tooling. Review at the intended physical size; PNG dimensions alone do not calibrate a screen's zoom.

## Native Mechanism and Animal Workflow Files

Use `vector-workflow.md` for the native drawing/audit/export commands. Deliver `figure.svg`, `figure.scene.json`, generation source and the useful preview/exchange copies. Scene records hold entities/relations for mechanisms and source groups/events for animal workflows. Preserve asset provenance and unresolved facts there or in a compact companion note.

The SVG master must retain grouped objects and live labels. The optional `export_native_svg.py` converter checks PDF size, text retention and image XObjects, but may use unembedded base fonts; inspect its report and the real output. A PDF is an exchange copy, not proof that semantic SVG groups survive editing. Do not replace requested editable artwork with an export plan or a PNG wrapped inside SVG/PDF.

### Mixed Chinese and Latin labels

Test a real label with a threshold such as `粪便 ≤0.01%` in the actual PDF. On macOS Quartz, Arial may lose Han characters and a CJK font can still drop the mathematical symbol. The linked panel templates and the prevalence example choose Hiragino Sans GB for Chinese strings on Quartz. Override with the installed family in `OMICS_CJK_FAMILY` if needed. On other platforms select an installed CJK-capable font and use Cairo when available. Check words and mathematical signs visually, inspect the PDF font list and use `proof_pdf.py --expect` on a complete representative label. Check null and replacement characters separately. A font name in a script cannot guarantee an editable or correctly rendered PDF.
