# Python Plot Recipes

Python is optional for this skill. Use it when the project already uses Python, when custom SVG automation is needed, or when network layout and file orchestration are easier in Python.

## Dependency Policy

Recommended packages:

- `pandas`
- `numpy`
- `matplotlib`
- `seaborn`
- `scipy`
- `scikit-learn`
- `networkx`
- `svgwrite` for custom vector schematics

Optional packages:

- `plotnine` for ggplot-like grammar.
- `ete3` or `toytree` for phylogenies.
- `pycirclize` for circular genome or pangenome plots.

If Python packages are missing, either use R or provide an environment setup command rather than silently changing the requested figure.

Keep Python as the primary plotting backend for a selected figure. Other-language PDF renderers and color-vision diagnostics are allowed; previews must inspect the exported figure, not recreate its data plot.

## Style Skeleton

```python
import json
import os
from pathlib import Path
import matplotlib as mpl
import matplotlib.pyplot as plt

skill_dir = Path(os.getenv("OMICS_FIGURE_SKILL_DIR", ".")).expanduser()  # run from the skill root by default
style = json.loads((skill_dir / "assets/figure-style.json").read_text())
profile = style["profiles"]["omics"]
group_colors = dict(zip(["Complete", "Draft"], style["categorical"][:2]))
# Define the full group list once; reject unknown labels before plotting.
def mapped_colors(labels, registry=group_colors):
    unknown = set(labels) - set(registry)
    if unknown:
        raise ValueError(f"Unmapped categories: {sorted(unknown)}")
    return [registry[label] for label in labels]

mpl.rcParams.update({
    "font.family": style["font_family"],
    "font.size": profile["body_pt"],
    "axes.titlesize": profile["title_pt"],
    "axes.labelsize": profile["body_pt"],
    "legend.fontsize": profile["body_pt"],
    "axes.linewidth": style["geometry"]["axis_mm"] * 72 / 25.4,
    "axes.spines.top": False,
    "axes.spines.right": False,
    "svg.fonttype": "none",
    "pdf.fonttype": 42,
})
```

## Export

```python
fig.set_size_inches(180 / 25.4, 140 / 25.4)  # design default, verify target dimensions
# Fit labels within the fixed page before exporting; tight cropping changes dimensions.
fig.savefig("figure.svg", facecolor="white")
fig.savefig("figure.pdf", facecolor="white")
fig.savefig("figure.tiff", dpi=600, facecolor="white")
fig.savefig("figure_preview.png", dpi=300, facecolor="white")
```

## Good Python Use Cases

- Build custom gene-neighborhood SVGs from coordinate tables.
- Make reproducible network layouts with `networkx`.
- Batch-convert model outputs into plotting tables.
- Generate schematic panels from structured metadata.
- Write source-data tables for every plotted panel.

## Avoid

- Hand-positioning all scientific data panels when R can express the plot more clearly.
- Raster-only outputs for final figures.
- Python phylogeny plots unless the required tree package is already available and tested.
- Recreating the preview in another plotting backend instead of rendering the actual export.

Use `cmap="cividis"` for sequential maps. For a signed effect, use an explicitly centered normalization and a checked diverging map; record limits and clipping. Use `s` as area (pt squared), not radius, for bubble counts. Use a single `gridspec` planned from the evidence and label geometry instead of defaulting to equal subplots. Simulate color vision on the rendered export when tools are available; do not label a gray conversion as a deuteranopia check.
