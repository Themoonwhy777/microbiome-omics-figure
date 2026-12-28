# Graphical Abstracts

Use this reference for graphical abstracts, visual abstracts, TOC graphics and paper-summary images. For a local mechanism or instrument principle, read `mechanism-schematics.md`; for experimental schedules, read `animal-workflows.md`. Use `vector-workflow.md` to implement the editable artwork.

## Contents

- Purpose
- Graphical Abstract Contract
- Story Patterns
- Microbiome Visual Grammar
- Layout Templates
- Labeling Rules
- Asset And AI-Image Policy
- Workflow
- Using The Local Paper Corpus
- QA Checklist
- Prompt Templates

## Purpose

Graphical abstracts are a separate mode. Most of this user's tasks are quantitative omics figures; do not substitute a graphical abstract or mechanism cartoon for data panels. Apply `visual-style.md` and `color-system.md` to schematic labels, area hierarchy and palette as well.

A graphical abstract is a visual summary of the central biological story. It is not a data figure and should not be a collage of plots. Use it to show system, perturbation, microbial mechanism, omics evidence, and biological consequence in one readable visual path.

## Graphical Abstract Contract

Create this contract before drawing:

```text
Central claim:
Biological system:
Microbial actors:
Host/environment context:
Perturbation or comparison:
Omics evidence:
Mechanistic link:
Outcome:
Visual direction: left-to-right / center-out / layered ecosystem / cycle / before-after
Journal style:
Must include:
Must avoid:
Export targets:
```

## Story Patterns

Choose one dominant pattern:

- **Before to after**: baseline microbiome -> perturbation -> altered taxa/functions -> host or environmental outcome.
- **Input to mechanism to phenotype**: cohort/environment -> multi-omics profiling -> microbial pathway -> phenotype.
- **Ecosystem layers**: host or habitat cross-section with microbes, metabolites, phages, genes, and omics readouts arranged by layer.
- **Genome to function**: MAG/SAG/isolate catalog -> gene cluster or mobile element -> metabolic or ecological function.
- **Phage or mobile-element flow**: viral reservoir/mobile element -> host link or transfer route -> defense/resistance/ecological consequence.
- **Multi-kingdom interaction**: bacteria, fungi, viruses, archaea, host, and metabolites connected by evidence-coded arrows.
- **Resource paper summary**: sample scale -> catalog construction -> searchable resource -> biological discoveries.

Avoid combining more than two story patterns in one abstract.

## Microbiome Visual Grammar

Use consistent symbolic roles:

- Host or habitat: gut lumen, lung, infant, mouse, sheep/goat, termite gut, ocean, glacier stream, soil/root, food/cheese, space station.
- Microbes: bacterial rods/cocci/spirals, archaea, fungi, phages, viruses; keep shapes simple and not cartoonish.
- Genomes: MAG/SAG/isolate cards, contigs, circular plasmids, gene cassettes, pangenome matrix, tree silhouette.
- Omics layers: metagenome, metatranscriptome, metaproteome, metabolome, host markers; encode as stacked thin layers or parallel assay tracks.
- Functional evidence: pathway modules, CAZymes, AMR genes, defense systems, BGCs, SCFAs, enzymes, metabolites.
- Links: use undirected lines for measured associations, solid arrows for supported processes, and dashed arrows for explicitly proposed directional mechanisms. Distinguish causal influence from time, material transport and assay flow; define ambiguous symbols in a key. A causal claim needs evidence for that specific claim, even if its arrow is dashed.
- Confidence: use line style, opacity, or small evidence badges instead of adding long caveats inside the image.

## Layout Templates

### Left-To-Right Mechanism

Use when the study supports a directional biological story; do not default to this for observational/resource papers.

```text
[System/condition] -> [Microbiome or genome change] -> [Functional mechanism] -> [Host/environment outcome]
```

### Center-Out Discovery

Use when the key contribution is a catalog or resource.

```text
              [Discovery 1]
[Samples] -> [Genome/omics catalog] -> [Discovery 2]
              [Discovery 3]
```

### Layered Ecosystem

Use for multi-omics or spatial/ecological stories.

```text
Host/environment boundary
Microbial community layer
Gene/pathway layer
Metabolite/protein layer
Outcome layer
```

### Before-After

Use for disease, age, diet, altitude, stress, antibiotic, pathogen, or intervention studies.

```text
[Control/baseline] | [Perturbation] | [Disease/adapted/recovered state]
```

### Tree-To-Function

Use for MAG/SAG, strain, pangenome, and HGT papers.

```text
[Phylogeny/catalog] -> [Gene/mobile element] -> [Function/ecological advantage]
```

## Labeling Rules

- Aim for a few short labels (often 5–9); use more if scientific identity requires it and the final-size view remains clear.
- Prefer noun phrases: "Genome-resolved catalog", "Defense systems", "SCFA production", "Pathogen resistance".
- Do not write full sentences inside the image.
- Use italic taxon names only when the rendering workflow supports it.
- Put assay names near the evidence layer, not in the title.
- Use a short title only if the journal or presentation format needs it.

## Asset And AI-Image Policy

- Prefer editable vector shapes, icons, arrows, and text for scientific objects.
- If using AI image generation, restrict it to non-evidentiary concept art, background texture, or icon inspiration. Rebuild scientific labels, arrows, pathways, and critical structures as editable vector elements.
- Do not use AI-generated diagrams for exact gene order, pathway topology, phylogeny, or statistical results.
- Do not imply unavailable evidence. If phage-host links are predicted, encode them as predicted.
- Do not expose local paper/PDF paths or internal filenames in labels, captions, or exported artwork.

## Workflow

1. Read the manuscript abstract, figure legends, or paper PDF when available.
2. Extract one central claim and 3 to 5 support facts from the paper.
3. Choose one story pattern and one layout template.
4. Draft a storyboard with objects, arrows, labels, and evidence confidence.
5. Define the palette and visual style before drawing.
6. Build an editable vector/SVG/PDF composition when possible.
7. Export journal-ready TIFF/PNG previews only after the vector source is complete.
8. Run the QA checklist below.

## Using The Local Paper Corpus

When the user asks to follow or learn from the local paper collection, read `paper-corpus.md` and use it only as an internal precedent index. Do not copy paper graphics or expose local paths.

Useful corpus-driven graphical-abstract patterns:

- **Human gut health or disease**: host silhouette or gut lumen -> taxa/community shift -> pathway/metabolite -> health/disease state.
- **Infant microbiome and Bifidobacterium**: HMO substrate -> Bifidobacterium and coexisting species -> cross-feeding/metabolites -> pathogen resistance or colonization.
- **MAG/SAG genome catalog**: diverse samples -> genome-resolved catalog -> phylogenetic/tree layer -> functional discovery.
- **Mobilome, resistome, and defense systems**: mobile element or phage pressure -> gene island/defense system -> bacterial fitness or resistance outcome.
- **Environmental microbiome**: habitat gradient -> microbial community/genome catalog -> enzyme or metabolic function -> ecosystem process.
- **Food/probiotic/culturomics**: food or culture collection -> isolate/genome comparison -> probiotic trait or host-associated function.

Use these as story scaffolds, not as copied artwork.

## QA Checklist

- The abstract can be understood in 5 seconds.
- One visual route leads the reader through the story.
- Every object maps to a real biological entity, assay, or result.
- Arrows do not overclaim causality.
- Predicted versus validated links are visually distinct.
- Labels are short and readable at final size.
- Microbes, host, genes, metabolites, and omics layers are visually distinguishable.
- The design is not a collage of unrelated data panels.
- The source remains editable.
- Export includes SVG/PDF plus TIFF/PNG if needed.

## Prompt Templates

### From Manuscript Or PDF

```text
Use $microbiome-omics-figure to create a graphical abstract from this manuscript/PDF.
Target journal:
Need:
- central claim extraction
- graphical abstract contract
- storyboard
- editable SVG/PDF design plan or implementation
- TIFF/PNG preview
Keep labels short and do not expose local file paths.
```

### From A Short Study Summary

```text
Use $microbiome-omics-figure to design a graphical abstract.
Study: [one paragraph summary]
System:
Key taxa/genes/pathways:
Omics evidence:
Main outcome:
Target style:
Need: storyboard, layout, labels, color palette, and export checklist.
```

### For Microbiome Mechanism

```text
Use $microbiome-omics-figure to make a left-to-right graphical abstract:
gut microbiome perturbation -> focal taxa shift -> microbial pathway/metabolite -> host phenotype.
Use undirected links for associations, solid arrows for documented processes or supported causal links, and dashed arrows for explicitly proposed directional links. A process/time arrow does not itself claim biological causation. Add a key.
```
