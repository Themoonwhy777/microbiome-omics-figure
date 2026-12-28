# Microbiome Omics Figure

中文 | [English](#english)

**微生物组与多组学论文作图 Skill · v1.0.0**

从分析问题到论文图：帮助研究者深化结果、规划主图与补图、生成和审阅可编辑图件，并检查跨面板的一致性。

Microbiome Omics Figure is a skill for analyzing microbiome, microbial genomics and multi-omics tables and developing manuscript figures. It combines figure planning, analysis templates, scientific illustration and quality checks.

## 这是什么？

这是一套供支持 Skill 的 AI 编程助手使用的工作指南、参考资料与脚本，不是一个需要单独打开的绘图软件。它把“图要回答什么问题”放在选图型之前：从研究问题、数据和比较关系出发，将分析结果组织成有逻辑的论文主图与补图。

适合微生物组、微生物基因组和多组学研究中需要读图、分析、组图、改图或准备投稿图件的场景。既可以从已有图或论文出发，也可以从表格和研究问题开始。

## 能做什么？

**理解与审阅图件。** 解释现有图，检查可读性、比较关系和可能的误读；按要求只评论，不擅自改动原文件。

**深化分析。** 围绕竞争解释设计比较，检查分母、样本单位、配对、异质性、缺失值和敏感性，而不是只罗列统计结果。

**规划一组图。** 明确每个 panel 的问题、数据来源和顺序，让主图、补图与局部放大图互相呼应；检查共享坐标、行对齐、标识、数值和图例。

**定量作图与示意图。** 支持树、排序图、矩阵、网络和基因位点等定量面板，也支持机制示意图、动物实验时间线和 graphical abstract。定量图默认使用 R，科学示意图默认使用原生可编辑 SVG；也可遵循已有工作流。

**导出与质检。** 保留可编辑源文件、矢量母版和实际绘图数据；按需要检查 PDF / SVG、尺寸、字体、颜色、图例和整组图的一致性。

## v1.0.0 的分析与工具
仓库包含可根据实际数据适配的 R 分析模板，包括供者关联丰度、功能注释与家族广度、同一样本多物种功能增量，以及资源汇总与权重分解分析。另有跨面板质检与论文案例检索工具。模板需要先核对输入、统计单位和适用范围，不能把示例结果当作真实研究结果。

参考资料覆盖分析模式、图形类型、布局与配色、期刊导出、研究案例和质量检查。详细工作流程与按任务选择的入口见 [SKILL.md](SKILL.md)。

## 开始使用


**获取。** 在仓库页面选择 Code → Download ZIP，解压后保留整个 `microbiome-omics-figure` 目录及其结构，尤其是根目录的 `SKILL.md`。也可以按常用方式获取仓库。

**加载。** 将该目录放入所用工具的 Skill 目录，并按该工具的文档加载。可在支持 Skill 的 Codex 或 Claude Code 工作流中使用；目录位置和加载方式以工具版本的文档为准。

**提出任务。** 说明研究问题、目标期刊或图件风格、已有数据与期望交付物，并明确希望助手只审阅、先规划，还是执行分析和作图。

**准备环境。** 若需要运行分析，提供真实表格、字段含义、样本及分组信息，并核对 R / Python 环境与所需依赖。依赖随任务而异；请结合 [SKILL.md](SKILL.md) 和具体脚本检查。

### 可以这样提出任务

**审阅已有图：** 使用 microbiome-omics-figure，先审阅这张图：说明每个 panel 支持什么结论、哪里可能被误读，以及哪些地方需要核对。暂时不要修改文件。

**规划主图与补图：** 根据这些微生物组表格和研究问题，先设计一套主图与补图。说明各 panel 的比较、样本单位、分母和数据来源，再与我确认分析方向。

**改图与交付：** 在保留原有分析口径的前提下，调整这套图的布局和配色，检查主图补图中的 ID、坐标和图例，交付可编辑源文件与 PDF。

## 输入与交付

**输入**可以是数据表、分组与字段说明、已有图件或源文件、论文参考图、研究问题和期刊要求。提供的信息越完整，分析和图件越容易复核。

**交付**取决于任务：可包括图件方案、分析脚本、实际绘图数据、可编辑矢量文件、PDF / SVG、预览和检查记录。仅讨论或审阅时不必强行进入完整制图流程。

## 仓库结构

[SKILL.md](SKILL.md) 是 Skill 入口与核心工作流程；[agents/](agents/) 存放助手配置；[references/](references/) 包含分析、作图、案例和质检参考；[scripts/](scripts/) 包含分析、绘图、检查与辅助脚本；[assets/](assets/) 存放图形样式与素材。

[CHANGELOG.md](CHANGELOG.md) 记录版本更新；[RELEASE.json](RELEASE.json) 保存发布元数据。

## 使用边界

Skill 辅助研究与图件制作，不能替代对数据、统计方法和生物学解释的独立判断。缺少定量输入时不应编造结果；预测功能、关联和因果结论应明确区分。提交前请核对来源、统计单位、数字、图例与目标期刊的当前要求，并人工检查最终导出。

## 版本

当前内容为 **v1.0.0**。更新内容见 [CHANGELOG.md](CHANGELOG.md)，发布信息见 [RELEASE.json](RELEASE.json)。

# English

**A manuscript-figure skill for microbiome and multi-omics research · v1.0.0**

From the research question to the figure: deepen results, plan linked main and supplementary panels, create and critique editable figures, and check consistency across a figure set.

## What is it?

Microbiome Omics Figure is a collection of instructions, references and scripts for skill-enabled AI coding assistants, not a standalone plotting application. It starts with the biological question and comparison rather than a chart type, then connects analysis, figure design and delivery.

It is intended for microbiome, microbial genomics and multi-omics work, whether starting from tables and a research question or from an existing figure or paper.

## What can it do?

**Read and critique figures.** Explain existing panels, their comparisons, readability and possible misinterpretations. When asked for review only, leave the original files untouched.

**Deepen analysis.** Design comparisons that distinguish competing explanations and examine denominators, units, pairing, heterogeneity, missingness and sensitivity.

**Plan a figure set.** Define each panel's question, source and order, linking main figures, supplements and zooms. Check shared axes, row alignment, identifiers, values and legends across panels.

**Draw and revise.** Support quantitative panels such as trees, ordinations, matrices, networks and genomic loci, as well as mechanism diagrams, animal-study timelines and graphical abstracts. R is the default for quantitative plots and native editable SVG for schematics, while an existing workflow can be preserved.

**Inspect and deliver.** Retain editable source, vector masters and actual plotting data; check PDF / SVG output, dimensions, fonts, colours, legends and consistency as appropriate.

## Analysis and tools in v1.0.0

The repository includes adaptable R templates for donor-linked abundance, functional annotation and family breadth, within-sample multi-species functional gain, and resource summaries with weight decomposition. It also includes cross-panel checks and a literature-example search tool. Check each template's inputs, estimand and limits before use; examples are not research results.

References cover analysis patterns, figure types, layout and colour, journal export, study examples and quality checks. See [SKILL.md](SKILL.md) for the detailed workflow and task-specific entry points.

## Getting started

**Get the files.** Choose Code → Download ZIP on the repository page, extract it and retain the entire `microbiome-omics-figure` directory, including `SKILL.md` at its root. The repository may also be obtained through your usual workflow.

**Load the skill.** Place the directory in the skill location for your tool and load it according to that tool's documentation. It can be used with skill-enabled Codex or Claude Code workflows; locations and loading methods depend on the tool version.

**Describe the task.** Provide the research question, intended journal or style, available data and desired deliverables. Specify whether you want critique, a plan, or analysis and figure production.

**Prepare the environment.** For analysis, provide real tables, field definitions and sample / group information. Check the R or Python environment and dependencies for the selected task against [SKILL.md](SKILL.md) and the relevant scripts.

### Example requests

**Critique:** Use microbiome-omics-figure to review this figure. Explain what each panel supports, potential misreadings and what needs checking. Do not modify the files yet.

**Plan:** Use these microbiome tables and the research question to plan linked main and supplementary figures. State each comparison, unit, denominator and data source before proceeding.

**Revise:** Preserve the analysis while improving layout and colour. Check identifiers, axes and legends across the main and supplementary figures, and deliver editable sources and PDF.

## Inputs and outputs

**Inputs** may include data tables, group and field definitions, existing figures or source files, paper examples, a research question and journal requirements. Complete inputs make the analysis and figures easier to verify.

**Outputs** depend on the request and may include a figure plan, analysis scripts, plotting data, editable vector files, PDF / SVG, previews and check records. A discussion or critique does not require a full production workflow.

## Repository

[SKILL.md](SKILL.md) is the entry point; [agents/](agents/) contains assistant configuration; [references/](references/) holds analysis, design, example and QA references; [scripts/](scripts/) contains analysis, plotting and checking tools; [assets/](assets/) holds styles and assets.

[CHANGELOG.md](CHANGELOG.md) records changes and [RELEASE.json](RELEASE.json) contains release metadata.

## Scope and version

The skill assists research and figure production; it does not replace independent judgment about the data, statistics or biological interpretation. Do not invent missing quantitative results, and distinguish predicted functions, associations and causal claims. Before submission, verify sources, units, numbers, legends and current journal requirements, and inspect the final exports.

This content is **v1.0.0**. See [CHANGELOG.md](CHANGELOG.md) and [RELEASE.json](RELEASE.json) for release information.


## 安装、环境检查与许可 / Installation, environment check and license

### 中文

**获取。** 通过 Code → Download ZIP 获取仓库并解压，保留整个 `microbiome-omics-figure` 目录及其 `SKILL.md`、`scripts`、`references`、`assets` 等子目录。

**安装。** Codex：将完整目录放入个人的 `~/.agents/skills/microbiome-omics-figure/`，或当前项目的 `.agents/skills/microbiome-omics-figure/`。Claude Code：对应放入 `~/.claude/skills/microbiome-omics-figure/` 或项目的 `.claude/skills/microbiome-omics-figure/`。最终路径中应直接包含 `SKILL.md`，不要多套一层目录。Windows 用户以自己的主目录替代 `~`。

**加载。** 重新打开相关工具或会话，并在技能列表中确认 `microbiome-omics-figure` 可用；也可在请求中明确指定该技能。路径与加载行为可能随工具版本变化，参见 [Codex 文档](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills) 和 [Claude Code 文档](https://code.claude.com/docs/en/skills#where-skills-live)。

**环境与最小检查。** 仅阅读和规划不一定需要运行脚本；实际分析和出图需要 R，并按所选脚本准备依赖。仓库的环境检查将 `ggplot2`、`ComplexHeatmap`、`vegan`、`ape`、`ggtree`、`patchwork`、`cowplot`、`ggrepel`、`circlize` 列为必需；其中 `ComplexHeatmap` 和 `ggtree` 来自 Bioconductor，其余通常来自 CRAN。其他推荐和可选 R 包及 Python 后端包见检查脚本；不同图形任务的实际需求可能不同。

在仓库根目录运行 `Rscript scripts/check_figure_env.R`。

输出 `PASS` 表示该脚本列出的必需 R 包可用；`FAIL` 会列出缺失项，`WARN` 提示推荐或可选包缺失。检查不会自动安装依赖，也不等于验证具体数据与图形结果；运行具体模板前仍需核对输入、统计口径与输出。

**许可。** 本仓库采用 [MIT License](LICENSE)：允许使用、修改、再分发及商业使用，副本或实质部分须保留版权与许可声明；按原样提供，不作保证。外部论文、数据、字体和依赖软件仍遵循其各自许可。

### English

1. Download the repository via **Code → Download ZIP** and extract it. Keep the entire `microbiome-omics-figure` folder, including `SKILL.md`, `scripts`, `references` and `assets`.
2. For Codex, place that folder at `~/.agents/skills/microbiome-omics-figure/` for personal use or `.agents/skills/microbiome-omics-figure/` in a project. For Claude Code, use `~/.claude/skills/microbiome-omics-figure/` or the project's `.claude/skills/microbiome-omics-figure/`. `SKILL.md` must be directly inside the skill folder, without an extra nested folder. On Windows, substitute your home directory for `~`.
3. Reopen the tool or session and check that `microbiome-omics-figure` appears in its skill list; you can also name the skill in a request. Paths and discovery may change with tool versions: see the [Codex docs](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills) and [Claude Code docs](https://code.claude.com/docs/en/skills#where-skills-live).

**Environment and minimal check.** Reading and planning do not necessarily require running scripts. Analysis and figure production require R and the dependencies for the chosen scripts. The included environment checker lists `ggplot2`, `ComplexHeatmap`, `vegan`, `ape`, `ggtree`, `patchwork`, `cowplot`, `ggrepel` and `circlize` as required. `ComplexHeatmap` and `ggtree` are from Bioconductor; the others are generally from CRAN. See the checker for recommended and optional R and Python packages; actual needs vary by task.

From the repository root, run:

```sh
Rscript scripts/check_figure_env.R
```

`PASS` means the checker's required R packages are available; `FAIL` lists missing required packages and `WARN` reports missing recommended or optional packages. The check does not install anything or validate a particular dataset or figure. Check inputs, statistical definitions and outputs before using a template.

**License.** This repository is under the [MIT License](LICENSE): use, modification, redistribution and commercial use are permitted, with the copyright and license notice retained in copies or substantial portions. It is provided as is, without warranty. External papers, data, fonts and dependencies remain subject to their own licenses.
