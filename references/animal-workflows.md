# Animal Experiment Workflows and Timelines

Read for animal-study design schematics, experimental schedules, treatment/sampling timelines and animal-to-omics workflow diagrams. Draw the supplied study faithfully; this mode does not design a new animal protocol or choose doses, sample sizes, treatment durations, routes or humane endpoints. For icons, arrows and SVG delivery, use `mechanism-schematics.md`.

## Extract the Study Before Drawing

Use manuscript methods, the user's protocol summary, event tables or confirmed study records. Keep facts and unresolved parameters separate. Start with the following compact record; omit irrelevant fields and retain unknowns as unknowns:

```text
Study purpose and status: completed / planned, as supplied
Animals: species; strain/substrain; sex; age/developmental stage; relevant genotype/status
Groups: exact names; control/comparator; supplied group sizes
Experimental unit: animal / cage / litter / other, as supported by design
Allocation: whether randomized; supplied method and time
Blinding: supplied status at allocation, conduct, assessment and analysis
Time origin: meaning of day 0; time unit; proportional or non-scale phases
Events: intervention; duration/repetition; longitudinal sampling; outcome assessment
Terminal events: supplied endpoint and terminal collection; separate cohorts if applicable
Readouts: sample → assay → biological readout
Unknowns/conflicts: exact missing or inconsistent parameters
```

The experimental unit and group comparisons need to be identifiable. Repeated samples, multiple assays, cells or image fields do not automatically increase the independent `n`; cage- or litter-level treatment can change the unit. Do not infer the unit solely from the mouse icon or automatically treat every microbiome study as cage-randomized. [ARRIVE study design](https://arriveguidelines.org/arrive-guidelines/study-design/1b/explanation)

When supplied, preserve species/strain, sex and age/developmental details; a generic mouse symbol does not replace that information. [ARRIVE experimental animals](https://arriveguidelines.org/arrive-guidelines/experimental-animals/8a/explanation)

Do not add “randomized” or “blinded” to make a design look rigorous. Show the supplied allocation method and relevant masking stages; distinguish unreported from not performed. Keep long details in the caption or source record. [ARRIVE randomisation](https://arriveguidelines.org/arrive-guidelines/randomisation/4a/explanation), [ARRIVE blinding](https://arriveguidelines.org/arrive-guidelines/blindingmasking/5/explanation)

If supplied, preserve the distinction between a scheduled terminal collection and a humane endpoint triggered by monitored signs. Do not invent monitoring criteria or frequencies. These may belong in a caption rather than as prominent timeline events. [ARRIVE animal care and monitoring](https://arriveguidelines.org/arrive-guidelines/animal-care-and-monitoring/16a/explanation)

These are reporting considerations, not a claim that every item must be printed inside every figure or that this diagram alone satisfies ARRIVE.

## Use an Event Table as the Drawing Source

```text
event_id | group_id | start_time | end_time | time_unit | event_type | label | sample_id_or_type | source | status
```

- `event_type`: allocation, intervention, observation, longitudinal_sampling, terminal_collection, assay, or phase.
- Use one common time origin. Keep numeric times in machine-readable form when known; do not convert a phase name into an invented day.
- Use point events for discrete known times and interval bars for actual durations. A repeated intervention needs the supplied schedule or a clearly labeled period; a bar alone must not imply uninterrupted delivery.
- Preserve the exact source wording for doses, routes and frequencies when they must appear. Do not fill gaps from a “typical” protocol.
- Put group-level `n`, experimental unit and animal details in a small companion table or metadata record. When enrollment, allocation and analysed counts differ, label the counts at their actual stages; do not silently reuse the starting count.
- Record source conflicts. Continue an editable draft with unresolved positions or labels where possible, and seek clarification only for facts that materially determine the diagram.

For a draft with unknown times, use named phases and a visible “schematic; not to scale” label. Keep the missing information in the delivery note. Do not pass a diagram with unresolved critical study facts off as a final reporting figure.

## Choose the Layout by the Question

| Layout | Use when | Geometry |
|---|---|---|
| Shared timeline with group lanes | Groups receive distinct interventions on a common schedule | One horizontal time axis; aligned event times and one row per group |
| Cohort split and follow-up | Allocation, control groups and group counts are the main message | Shared animal context → allocation branch → parallel group lanes → endpoint/readout |
| Sampling spine | Repeated specimens and multimodal readouts dominate | Time axis above; thin sampling stems below; sample/assay branches kept separate from interventions |
| Donor–recipient workflow | Transfer or transplantation is part of the supplied study | Separate donor and recipient tracks, labeled sample transfer, recipient schedule and readouts |
| Omics discovery plus animal validation | The study links computational findings to an experiment | Discovery block feeding a clearly labeled candidate-selection step, followed by the animal schedule and measured outcomes |
| Phase workflow | Timing is unknown, intentionally compressed or unimportant | Named phases with an explicit non-scale declaration; no visually quantitative time axis |

Avoid embedding the entire mechanistic hypothesis inside the schedule. Use a separate schematic panel if the paper also needs a mechanism. A time arrow shows sequence, not biological causality.

## Time Geometry Is Data

For a proportional timeline, map every event to the same scale:

```text
x(t) = x_left + (t - t_min) / (t_max - t_min) × timeline_width
```

Do not space day 0, day 1 and day 28 equally on a linear axis. If a long interval must be compressed, show a clear axis break, describe it and keep comparable lanes aligned. If equal-width stages are easier to read, replace the numeric axis with a clearly non-scale phase workflow rather than implying proportional time.

- Specify whether negative time is acclimation/baseline relative to the supplied origin. Do not introduce an acclimation period absent from the record.
- Match intervention start/end and all collection events across lanes. Label groups directly at the left; reserve a color for each experimental condition and keep that mapping in data panels.
- Distinguish repeated sampling from terminal tissue collection with different symbols plus words. A terminal collection ends that animal/cohort's lane; subsequent samples require a different cohort, branch or clarified record.
- A branch into multiple assays represents splitting a sample or analysing related samples, not creating independent animals. Name sample type and readout when the distinction matters.
- Keep a group represented by one animal icon unless multiple icons have a declared meaning. Write the actual `n` as text; do not encode counts through decorative mouse silhouettes.

## Composition and Visual Vocabulary

Use the user's preferred clean biological-vector style: a restrained animal silhouette, simple sample/tissue icons, a readable time spine and native curved connectors for workflow branches. Avoid rows of large pictograms that leave little space for schedule labels.

- Place the animal/model description once near the start, group labels beside lanes, interventions above the lane and sampling/readouts below it.
- Use short phrases inside the diagram and put protocol detail in the caption. Preserve details that distinguish experimental groups or change the meaning of timing.
- Prefer a neutral backbone and condition accents. Use a separate, keyed symbol for event types; do not use group color to encode a different sample type elsewhere.
- Align readout labels and use the same icon style for blood, stool, tissue, sequencing and histology. Label schematic icons; do not rely on a tiny drawing alone to distinguish sample types.
- Show a dose, time, route, unit or assay only when supplied or confirmed. For a reusable template use unmistakable placeholders, not plausible-looking invented values.
- If quantitative animal results accompany the workflow, preserve the experimental unit, longitudinal structure and group mapping. The schedule itself does not validate the downstream statistics.

## Animal-Workflow QA

Before export, compare the finished drawing to the source record:

1. **Identity and groups:** species/model, condition names, comparator and counts match; a representative icon does not masquerade as a count.
2. **Units and sampling:** experimental unit is explicit where needed, repeated samples stay linked to their animal/cohort, and technical outputs do not inflate `n`.
3. **Schedule:** time origin, units, intervals and proportions are correct, or the non-scale convention is visible. Overlapping events are biologically and temporally possible in the supplied study.
4. **Allocation and masking:** only documented randomization/blinding claims appear. Unknown details remain in the unresolved record rather than being silently filled in.
5. **Endpoints:** terminal collection does not precede later samples from the same animals; separate sacrifice cohorts and humane endpoints are distinguished when relevant.
6. **Readouts:** specimen, assay and measured outcome are not conflated. An assay arrow does not imply a demonstrated mechanism.
7. **Vector and visual QA:** all labels, lane elements, connectors and icons are independently editable; review the real SVG/PDF at final size using `mechanism-schematics.md`.

Deliver the editable master, preview/vector exchange outputs, source event table and a short list of unresolved parameters. Do not describe the image as a verified protocol or a completed experiment unless the provided evidence supports that status.
