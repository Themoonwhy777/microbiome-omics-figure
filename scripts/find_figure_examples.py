#!/usr/bin/env python3
"""Search a small curated set of figure readings offline. No network or corpus required."""
from pathlib import Path
import argparse
import hashlib
import os
from collections import Counter
import csv
import json
import re
import unicodedata

ROUTES = {
    "abundance": "丰度 分布 占据率 低丰度 流行率 abundance prevalence occupancy",
    "culture": "培养 菌库 保藏 分离株 isolates culturomics cultivation",
    "resource": "资源 菌库 参考库 收录 代表性 catalog catalogue biobank reference",
    "sampling": "抽样 采样 队列 混杂 供体 供者 sampling donors bias",
    "effort": "稀释 稀释曲线 饱和 发现曲线 边际增益 采样量 rarefaction discovery",
    "strain": "菌株 种内 菌株异质性 泛基因组 pangenome strains heterogeneity",
    "lineage": "谱系 种内 分层 进化树 系统发育 lineage phylogeny clade",
    "replicon": "复制子 染色体外 大质粒 额外复制子 replicon chromid plasmid",
    "atlas": "图谱 可移动元件 质粒 负担 携带率 atlas mobilome mge plasmid",
    "overlap": "重叠 交集 共享 共有 来源 overlap sharing sources",
    "function": "功能 注释 酶 通路 家族 功能异质性 cazy cazyme pathways annotations",
    "multiomics": "多组学 组学整合 蛋白组 转录组 multiomics multi-omics metaproteome",
    "validation": "验证 误差 反例 实测 validation error phenotype",
    "model": "预测 模型 代谢模型 基线 prediction model calibration",
    "benchmark": "质量 比较 完整度 评估 方法 测序 组装 benchmark assessment assembly",
    "longitudinal": "纵向 时间 轨迹 随访 longitudinal temporal trajectories",
    "association": "相关 关联 混杂 效应 森林图 association effect forest",
}
PAIRS = (("供者","供体","donor"),("阳性比例","携带率","prevalence"),("矩阵","热图","heatmap","matrix"),
         ("配对","成对","paired"),("丰度","abundance"),("菌株","strain"),("质粒","plasmid"),
         ("抽样","采样","sampling"),("补图","扩展图","supplement"),("主图","概览","overview"),
         ("分支","谱系","clade"),("功能","function"),("组内","层内","within"),
         ("累计","累积","accumulation"),("分母","可评估","denominator"),("来源","source"),
         ("测量","实测","measured"),("增益","增量","gain"),("菌库","保藏","culture collection"))

def norm(x):
    return unicodedata.normalize("NFKC",x).casefold()

def load():
    path=Path(__file__).resolve().parents[1]/"references"/"figure-studies.tsv"
    with path.open(encoding="utf-8",newline="") as f:
        return list(csv.DictReader(f,delimiter="\t"))

def score(row,tokens):
    score=0
    for t in dict.fromkeys(tokens):
        before=score
        if t in (norm(row["case"]),norm(row["doi"]),norm(row["pmcid"])):score+=200
        aliases={t}
        for vals in PAIRS:
            if t in vals:aliases.update(vals)
        candidates=[]
        for name,weight in (("question",15),("logic",10),("geometry",9),("check",7),
                            ("transfer",11),("title",8),("limit",4),("author",8),("journal",6),("figures",4),("year",4)):
            s=norm(row[name])
            candidates.append(max([weight*(1 if a==t else .73) for a in aliases if a in s]+[0]))
        score+=max(candidates)+sum(candidates)*.19
        terms=ROUTES[row["route"]].split()+[row["route"]]
        if t in terms:score+=10
        elif len(t)>2 and any(len(a)>1 and a in t for a in terms):score+=4
        if score>before:score+=42
    return score

def locate(rows, explicit=None):
    """Resolve only a requested, indexed case. No downloads or automatic opening of files."""
    here=Path(__file__).resolve().parents[1]
    explicit=explicit or os.environ.get("OMICS_FIGURE_LIBRARY")
    locations=[]
    if explicit:
        p=Path(explicit).expanduser()
        locations=[p if p.name=="catalog.json" else p/"catalog.json" if (p/"catalog.json").is_file() else p/"library"/"catalog.json"]
    else:
        for parent in dict.fromkeys((here.parent,Path.home()/"Desktop"/"Skills")):
            locations.extend(sorted((parent/"output").glob("microbiome-figure-depth-*/library/catalog.json"),reverse=True))
    for r in rows:
        r["locations"]=[]
    path=next((p.resolve() for p in locations if p.is_file()),None)
    if path is None:
        if explicit:raise ValueError("No library/catalog.json at this location.")
        return
    d=path.parent.parent
    db=json.loads(path.read_text(encoding="utf-8"))
    cases={c["case"]:c for c in db["cards"]}
    papers={}
    if (path.parent/"local-index.json").is_file():
        papers={x["sha256"]:x for x in json.loads((path.parent/"local-index.json").read_text(encoding="utf-8")) if x.get("sha256")}
    verified=path.parent/"verified-files.tsv"
    checks={}
    if verified.is_file():
        with verified.open(encoding="utf-8",newline="") as f:
            checks={x["path"]:(x["md5"],x["doi"]) for x in csv.DictReader(f,delimiter="\t")}
    def match_file(path,root,digest,kind):
        p=path.resolve()
        try:p.relative_to(root.resolve())
        except ValueError:return False
        if p.is_file():
            h=hashlib.new(kind)
            with p.open("rb") as f:
                for block in iter(lambda:f.read(262144),b""):h.update(block)
            return h.hexdigest()==digest
        return False
    for r in rows:
        card=cases.get(r["case"])
        if not card:continue
        s=db["studies"][card["source"]]
        if norm(s["doi"])!=norm(r["doi"]) or card["figures"]!=r["figures"]:continue
        hits=r["locations"]
        refs=card["locations"].split(",")
        if s["local"]:
            item=next((x for x in papers.values() if norm(x.get("doi") or "")==norm(s["doi"])),None)
            if not item or Path(item["file"]).name!=item["file"]:continue
            root=d.parents[1] if d.parent.name=="output" else None
            if root and match_file(root/item["file"],root,item["sha256"],"sha256"):
                hits.append({"label":"PDF pp. "+", ".join(refs),"path":str(root/item["file"])})
        else:
            def add(label,key):
                if key not in checks:return
                digest,doi=checks[key]
                if norm(doi)==norm(r["doi"]) and match_file(d/key,path.parent/"open",digest,"md5"):
                    hits.append({"label":label,"path":str((d/key).resolve())})
            for v in refs:
                if v.startswith("S"):
                    if s.get("supp"):add("Supplement PDF p. "+v[1:],s["supp"])
                else:
                    img=next((x for x in s["assets"] if x["no"]==int(v)),None)
                    if img:add(img["label"],img["path"])
            add("Paper PDF",s.get("article"))
            for sheet in card.get("workbooks",[]):add("Source workbook / "+sheet["label"],sheet["path"])


def main():
    a=argparse.ArgumentParser(description=__doc__)
    a.add_argument("query",nargs="*",help="Chinese or English terms, case ID, PMCID or DOI. Separate terms with spaces.")
    a.add_argument("--route",choices=sorted(ROUTES))
    a.add_argument("--limit",type=int,default=4)
    a.add_argument("--list",action="store_true",help="List topic keys, counts and synonyms.")
    a.add_argument("--compare",action="store_true",help="Limit to annotated pairs of panels.")
    a.add_argument("--locate",action="store_true",help="Show verified local source locations for internal inspection only.")
    a.add_argument("--library",type=Path,help="Use a local reading library or its catalog.json. Implies --locate.")
    a.add_argument("--json",action="store_true")
    a.add_argument("--since",type=int,help="Filter by bibliographic year in this snapshot.")
    args=a.parse_args()
    items=load()
    if args.limit<1:a.error("--limit must be positive")
    if args.list or not (args.query or args.route or args.since or args.compare):
        counts=Counter(r["route"] for r in items)
        for route in sorted(ROUTES):print(f"{route:<14} {counts[route]:2}  {ROUTES[route]}")
        return
    ts=[t for t in re.split(r"[\s,，、]+",norm(" ".join(args.query))) if t]
    hits=[]
    for r in items:
        if (args.route and r["route"]!=args.route) or (args.since and int(r["year"])<args.since):continue
        if args.compare and not r.get("compare"):continue
        value=score(r,ts)
        if not ts or value>0:hits.append((value,r))
    rows=[r for _,r in sorted(hits,key=lambda x:(-x[0],-int(x[1]["year"]),x[1]["case"]))][:args.limit]
    if args.locate or args.library:
        try:locate(rows,args.library)
        except (OSError,ValueError,KeyError,TypeError,csv.Error) as e:a.error(f"Check the reading library: {e}")
    if args.json:
        print(json.dumps(rows,ensure_ascii=False,indent=2))
        return
    if not rows:print("无匹配案例。可用 --list 查看已有方向，或用空格拆分关键词。")
    for r in rows:
        print(f"{r['case']} · {r['route']} · {r['question']}")
        print(f"  {r['author']} et al. · {r['journal']} {r['year']} · {r['figures']} · https://doi.org/{r['doi']}")
        if "locations" in r:
            if not r["locations"]:print("  未定位到已核对的文件。请用 DOI 查找原文。")
            for loc in r["locations"]:print(f"  {loc['label']}  {loc['path']}")
        if r.get("transfer"):print("  可迁移问题  "+r["transfer"])
        if r.get("compare"):print("  局部对读  "+r["compare"])
        print(f"  图中路径  {r['logic']}\n  排版借鉴  {r['geometry']}\n  新项目建议  {r['check']}\n  解读边界  {r['limit']}\n")

if __name__=="__main__":main()
