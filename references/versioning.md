# 版本、Git 与交付记录

## 作图时

在技能根目录运行，项目和技能的版本分别记录。示例渲染器会尝试写入同一份记录。独立复制出的绘图脚本仍能运行，复绘时保留原 QA，另记脚本修改情况。

~~~sh
python3 scripts/skill_version.py
python3 scripts/skill_version.py --record ../figure/qa/skill-version.json
~~~

- 交付说明写明技能名称、版本、标签、Git 提交短号和状态。完整提交、分支、提交时间及 tree 保存在 QA 中。原图画布和生物学结论不加这些标签。
- 安装包检查 RELEASE.json 的文件清单与 SHA-256。verified 表示文件与该清单一致。来源可信度另行核对发布包校验值。clean 表示源仓库无改动且标签指向当前提交。
- modified、untagged 或缺失清单时标注版本未核实，不能声称来自未修改的正式版。已有不同记录时另建输出目录。没有 Python 的 R 环境可先保留未核验的清单副本。
- 需要追溯项目代码时，在项目根目录另记 Git 提交和本地改动。禁止用外层项目的 Git 提交替代技能版本，亦不要把机器路径、样本身份或私有远程地址写到发布包中。

## 更新技能时

只在独立源仓库编辑，Codex 和 Claude Code 的安装目录接收同一个成品。先比较两端与上一份发布清单。发现本地修改时先备份并审阅差异，合并后再发布。清单由脚本生成，保持在 Git 追踪范围外，避免提交号自引用。

1. 在 SKILL.md 的 metadata.version 修改唯一正式版本号，并在 CHANGELOG.md 顶部新增对应版本条目、日期、影响及兼容性说明。修订号用于修错，次版本用于向后兼容的新能力，主版本用于不兼容变更。
2. 核对必要引用、离线检索、合成输入回归、渲染及输出检查。检查 Git 暂存差异与意外文件，确认没有私人资料、PDF、缓存和结果表。
3. 提交后创建同名带注释标签。下例用下一次修订版本示意。脚本要求当前提交、标签、版本字段和更新记录一致。已有标签不可移动，已发布压缩包不可覆写为其他内容。

~~~sh
git status --short
git add SKILL.md CHANGELOG.md scripts references assets agents
git diff --cached --check
git diff --cached --stat
git commit -m "Describe the reviewed change"
git tag -a v1.0.1 -m "microbiome-omics-figure v1.0.1"
python3 scripts/skill_version.py --export ../dist
git bundle create ../dist/microbiome-omics-figure-v1.0.1.bundle main refs/tags/v1.0.1
git bundle verify ../dist/microbiome-omics-figure-v1.0.1.bundle
~~~

4. 先解包到临时目录，运行版本核验与代表性测试。同步前备份两个安装目录，检查本地改动，分别安装同一 ZIP 中的技能文件夹。分别运行各端的版本校验脚本，核对两端的版本、标签、完整提交和文件状态。发现项目私有副本时单独处理。无需把同一用户级技能复制到每个项目。
5. 记录检查结果、未验证范围及 ZIP 的 SHA-256。Git bundle 用于恢复开发历史，可通过 git clone -b main 从本地 bundle 恢复。发布流程默认仅在本机完成。
