#!/usr/bin/env python3
"""Search published figure references or build a local index from one or more PDF folders.

PyMuPDF is optional. Output is a discovery aid, never a claim of visual inspection.
No papers are uploaded, modified or copied. Filenames can still suggest private titles.
"""
from __future__ import annotations

import argparse
import csv
import datetime as dt
import hashlib
import html
import json
import os
from pathlib import Path
import re
import sys
import tempfile
import unicodedata

SKILL_DIR = Path(__file__).resolve().parents[1]
PAPERS = SKILL_DIR / "references/paper-corpus.md"
OVERRIDES = SKILL_DIR / "assets/corpus-overrides.json"
DOI_JOURNAL = [
    ("10.1038/s41564", "Nature Microbiology"), ("10.1038/s41586", "Nature"),
    ("10.1038/s41467", "Nature Communications"), ("10.1038/s41579", "Nature Reviews Microbiology"),
    ("10.1038/nrmicro", "Nature Reviews Microbiology"), ("10.1038/nbt", "Nature Biotechnology"),
    ("10.1038/s41592", "Nature Methods"), ("10.1038/s41559", "Nature Ecology & Evolution"),
    ("10.1038/s41396", "ISME Journal"), ("10.1038/s42003", "Communications Biology"),
    ("10.1038/s41522", "npj Biofilms and Microbiomes"), ("10.1038/s44320", "Molecular Systems Biology"),
    ("10.1016/j.chom", "Cell Host & Microbe"), ("10.1016/j.cell.", "Cell"),
    ("10.1016/j.xgen", "Cell Genomics"), ("10.1016/j.celrep", "Cell Reports"),
    ("10.1016/j.cub", "Current Biology"), ("10.1016/j.isci", "iScience"),
    ("10.1016/j.scib", "Science Bulletin"), ("10.1016/j.tim", "Trends in Microbiology"),
    ("10.1016/j.jare", "Journal of Advanced Research"), ("10.1186/s40168", "Microbiome"),
    ("10.1186/s13059", "Genome Biology"), ("10.1186/s12864", "BMC Genomics"),
    ("10.1186/s40793", "Environmental Microbiome"), ("10.1186/s13073", "Genome Medicine"),
    ("10.1080/19490976", "Gut Microbes"), ("10.1080/1040841X", "Critical Reviews in Microbiology"),
    ("10.1093/nar", "Nucleic Acids Research"), ("10.1093/bib", "Briefings in Bioinformatics"),
    ("10.1093/gigascience", "GigaScience"), ("10.1093/molbev", "Molecular Biology and Evolution"),
    ("10.1128/mbio", "mBio"), ("10.1128/msystems", "mSystems"), ("10.1128/spectrum", "Microbiology Spectrum"),
    ("10.3389/fmicb", "Frontiers in Microbiology"), ("10.1002/imt2", "iMeta"),
    ("10.1002/anie", "Angewandte Chemie"), ("10.7554/elife", "eLife"), ("10.1126/sciadv", "Science Advances"),
]

THEMES = [
    ("human-gut-host", r"human|infant|neonatal|gut|bifidobacter|ruminococcus|faecalibacterium|enterobacteriaceae|bacteroidales|segatella|cardiometabolic|disease|health|autism|obes|diabetes"),
    ("animal-gut", r"mouse|mice|sheep|goat|buffalo|ungulate|termite|pig|piglet|macaque|salmon|rumen|ruminant|c57bl"),
    ("environmental", r"marine|ocean|arctic|glacier|space|station|sediment|environment|crop|root|biofilm|plateau|groundwater|soil"),
    ("culture-probiotic-food", r"food|cheese|lactic acid|lactobacillus|probiotic|cultured|culturable|culturomics|biobank|isolate|culture collection|strain resource"),
    ("genome-resolved-metagenomics", r"metagenom|\bmags?\b|\bsags?\b|genome bin|assembl|catalog|compendium|genomic encyclopedia"),
    ("virome-phage", r"viral|virus|virome|phage|prophage|virosphere"),
    ("mobile-resistome-defense", r"resistom|mobilom|plasmid|integron|defensome|immune system|cassette|mobile|antibiotic resistance|antimicrobial resistance|genomic island|\barg"),
    ("evolution-hgt-pangenome", r"horizontal gene transfer|\bhgt\b|evolution|pangenome|pan-genome|shuffling|founder|k-mer|taxonomy"),
    ("function-metabolism-omics", r"metabolic|metabol|enzyme|cazy|cellulo|lignocellul|functional|annotation|carbohydrate|short-chain fatty acid|glycan|mucin|biosynthetic|transcription factor|peptide"),
    ("ai-ml", r"deep learning|machine learning|artificial intelligence|transformer|neural|deep forest|ensemble|predict"),
]

# Legend keyword -> reusable figure grammar. Order is display order.
CUES = [
    ("workflow/overview", r"workflow|pipeline|overview|schematic of|study design|scheme"),
    ("sampling map", r"geograph|\bmap\b|sampling site|location|trajectory"),
    ("genome quality", r"completeness|contamination|\bn50\b|high-quality|quality metrics"),
    ("novelty vs reference", r"\bani\b|novel|unknown|uncultured|not match|overlap"),
    ("phylogeny + aligned tracks", r"phylogen|\btree\b|cladogram"),
    ("rarefaction/accumulation", r"rarefaction|accumulation"),
    ("ordination/embedding", r"\bpcoa\b|\bpca\b|nmds|t-sne|umap|\bmds\b|embedding"),
    ("presence/abundance heatmap", r"heatmap|presence|absence"),
    ("network", r"network"),
    ("UpSet/Venn", r"upset|venn"),
    ("locus/domain architecture", r"neighbo|domain|operon|architecture|locus|loci|cassette"),
    ("benchmark ROC/PR", r"\broc\b|\bauc|precision|recall|benchmark|performance|f1-score|confusion"),
    ("predicted vs measured", r"predicted.{0,40}measured|measured.{0,40}predicted|experimentally"),
    ("circular genome map", r"gc skew|circular|genome map|circos"),
    ("association/forest", r"forest plot|association|associated"),
    ("time course", r"longitudinal|time-course|time course|generations|dynamics|succession"),
    ("wet-lab validation", r"growth curve|\beop\b|\bmic\b|mice|in vitro|assay|validation|knockout|deletion"),
    ("metabolic map/flux", r"\bflux|escher|pathway map|food web|cross-feeding|metabolite"),
    ("distribution box/violin", r"boxplot|box plot|violin|raincloud"),
]


def short_title(stem: str) -> str:
    t = re.sub(r"\(科研通[^)]*\)", "", stem)
    t = re.sub(r"^iMeta - (\d{4}) - \w+ - ", "", t)
    t = re.sub(r"^Angew Chem Int Ed - (\d{4}) - \w+ - ", "", t)
    t = re.sub(r"^((?:19|20)\d{2})-nature-microbiology-", r"\1-nature microbiology-", t)
    parts = t.split("-", 2)
    if len(parts) == 3 and re.fullmatch(r"\s*(19|20)\d{2}\s*", parts[0]):
        t = parts[2]
    t = t.replace("-", " ") if " " not in t else t
    return re.sub(r"\s+", " ", t).strip(" .")


def year_of(stem: str) -> str:
    m = re.search(r"(19|20)\d{2}", stem)
    return m.group(0) if m else ""


STEM_JOURNAL = [
    ("nature reviews microbiology", "Nature Reviews Microbiology"), ("nature microbiology", "Nature Microbiology"),
    ("n micro", "Nature Microbiology"), ("cell genomics", "Cell Genomics"), ("cell reports", "Cell Reports"),
    ("gut microbes", "Gut Microbes"), ("chm", "Cell Host & Microbe"), ("microbiome", "Microbiome"),
    ("imeta", "iMeta"), ("cell", "Cell"), ("nature", "Nature"), ("nc", "Nature Communications"),
]


def journal_of_stem(stem: str) -> str:
    """Journal from the 'YEAR-Journal-Title' filename segment (legacy rows without DOI)."""
    if re.match(r"^iMeta - ", stem):
        return "iMeta"
    parts = stem.split("-", 2)
    seg = parts[1].strip().lower() if len(parts) == 3 else ""
    for key, name in STEM_JOURNAL:
        if seg == key or seg.startswith(key + " "):
            return name
    return ""


def journal_of(doi: str) -> str:
    low = doi.lower()
    for prefix, name in DOI_JOURNAL:
        if low.startswith(prefix.lower()):
            return name
    return ""


DOI = re.compile(r"10\.\d{4,9}/[-._:()A-Za-z0-9/+]+", re.I)
FIGURE = re.compile(r"(?im)^\s*(?P<kind>extended data\s+|supplementary\s+)?fig(?:ure)?\.?\s*(?P<no>S?[0-9]{1,3})\s*(?P<sep>[|.:–—-]|(?=(?-i:[A-Z][a-z])))\s*")
STOP = re.compile(r"(?im)^\s*(?:references|methods|results|introduction|discussion)\s*$")
ALIASES = {"系统发育":"phylogen","进化树":"phylogen","菌库":"culture","图谱":"atlas","热图":"heatmap",
           "质粒":"plasmid","菌株":"strain","稀释":"rarefaction","丰度":"abundance","注释":"annotation",
           "多组学":"multiomic","代谢":"metabol","预测":"predict","网络":"network","队列":"cohort"}


def norm(s):
    return "".join(c for c in unicodedata.normalize("NFKC",s).casefold() if c.isalnum())


def one_line(s):
    return re.sub(r"\s+", " ", s).strip()


def fingerprint(stem):
    key = unicodedata.normalize("NFC",stem.strip()).casefold().encode()
    return "sha256:"+hashlib.sha256(key).hexdigest()


def overrides(path):
    result={}
    supplied=json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(supplied,dict):
        raise ValueError("Use an object of filename or hash keys.")
    for key,values in supplied.items():
        if not isinstance(values,dict) or set(values)-{"doi","journal","year","title"} or not all(isinstance(v,str) for v in values.values()):
            raise ValueError("Overrides accept string title, year, journal and doi fields.")
        if values.get("doi") and not DOI.fullmatch(values["doi"]):
            raise ValueError("Override contains an invalid DOI.")
        target=key if key.startswith("sha256:") else fingerprint(key)
        if target in result:
            raise ValueError("Duplicate override key.")
        result[target]=values
    return result


def extract(pdf, fitz):
    if fitz is None:
        return "", {}, "filename"
    caps={}
    with fitz.open(pdf) as doc:
        if doc.needs_pass or not doc.page_count:
            raise ValueError("empty or protected file")
        front=doc[0].get_text()
        # A lone citation inside a sentence is insufficient evidence for article identity.
        doi_candidates=[]
        for line in front.splitlines():
            m=re.match(r"^\s*(?:to link to this article:\s*)?\(?\s*(?:doi\s*:?\s*|(?:https?://)?(?:dx\.)?doi\.org/)",line,re.I)
            if not m:
                continue
            value=DOI.match(line,m.end())
            if value:
                v=value[0].rstrip(".,:;")
                while v.endswith(")") and v.count(")")>v.count("("):
                    v=v[:-1]
                doi_candidates.append(v)
        unique={v.casefold() for v in doi_candidates}
        doi=doi_candidates[0] if len(unique)==1 else ""
        ambiguous=len(unique)>1
        for page in doc:
            text=page.get_text() if page.number else front
            matches=list(FIGURE.finditer(text))
            for i,m in enumerate(matches):
                if not m["sep"] and re.match(r"(?:shows?|indicates?|displays?|compares?|depicts?|illustrates?|summari[sz]es?|presents?)\b",text[m.end():],re.I):
                    continue
                prefix=(m["kind"] or "").strip().lower()
                num=m["no"].upper()
                key=("ED" if prefix=="extended data" else "S" if prefix or num.startswith("S") else "F")+num.lstrip("S")
                stop=matches[i+1].start() if i+1<len(matches) else len(text)
                chunk=STOP.split(text[m.end():stop],1)[0]
                chunk=one_line(" ".join(chunk.splitlines()[:8]))[:600]
                if len(chunk)<10:
                    continue
                # Favor a delimited caption heading over a bare cross-reference.
                priority=(bool(m["sep"]),len(chunk))
                if key not in caps or priority>caps[key][0]:
                    caps[key]=(priority,chunk)
    return doi,{k:cap for k,(_,cap) in caps.items()},"ambiguous" if ambiguous else "parsed"


def cues(caps):
    hits=[]
    for label,pattern in CUES:
        found=[n for n,text in caps.items() if re.search(pattern,text,re.I)]
        if found:
            hits.append(label+" ("+",".join(found[:5])+")")
    return " · ".join(hits[:9]) or ("no matching caption terms" if caps else "no legends parsed")


HEADER = "| # | Year | Journal | Title | DOI | Themes | Figure cues |"
OLD_HEADER = "| # | Year | Journal | Title | Themes | Figure cues | Path |"
RULE = "|---:|---|---|---|---|---|---|"
TITLE = "# Paper Corpus"
NOTICE = "Discovery hints only. Confirm article identifiers, figure numbers and the rendered figures."
PRIVATE = "Titles may come from private filenames. Review the index before sharing."


def read_index(path, updating=False):
    lines=path.read_text(encoding="utf-8").splitlines()
    headers=[i for i,line in enumerate(lines) if line in (HEADER,OLD_HEADER)]
    if len(headers)!=1:
        raise ValueError("Expected one paper index table.")
    pos=headers[0]
    if updating and (lines[:5]!=[TITLE,"",NOTICE,PRIVATE,""] or pos!=7
                     or not re.fullmatch(r"Generated \d{4}-\d{2}-\d{2}\. \d+ entries\.",lines[5])
                     or lines[6] or lines[pos]!=HEADER):
        raise ValueError("Only update generated indexes. Use --seed and a new output to preserve notes.")
    if lines[pos+1:pos+2]!=[RULE]:
        raise ValueError("Unrecognized index format.")
    result=[]
    for line in lines[pos+2:]:
        if not line.strip():
            continue
        if not re.match(r"^\|\s*[0-9]+\s*\|",line) or not line.endswith("|"):
            raise ValueError("Notes or invalid rows found. Original index preserved.")
        cells=[html.unescape(v.strip().replace(r"\|","|")) for v in re.split(r"(?<!\\)\|",line)[1:-1]]
        if len(cells)!=7 or cells[0]!=str(len(result)+1):
            raise ValueError("Expected seven columns and contiguous, unique paper IDs.")
        number,year,journal,title,link,theme,cue=cells
        if lines[pos]==OLD_HEADER:
            title,theme,cue,link=short_title(title),link,theme+" (filename-derived)",""
        doi=DOI.search(link)
        if link and (not doi or (updating and not DOI.fullmatch(link))):
            raise ValueError("Cannot identify the DOI in an existing row.")
        result.append(dict(id="P"+number.zfill(3),year=year,journal=journal,title=title,
                           doi=doi[0] if doi else "",themes=theme,cues=cue))
    if not result:
        raise ValueError("Existing index is not a recognized paper table.")
    return result


def search(query,limit,as_json,source=PAPERS):
    query=re.sub(r"^(?:https?://(?:dx\.)?doi\.org/|doi:\s*)","",query.strip(),flags=re.I)
    exact=bool(DOI.fullmatch(query) or re.fullmatch(r"(?:P\d{3,}|F\d{2,})",query,re.I))
    rows=read_index(source)
    bydoi={r["doi"].lower():r for r in rows if r["doi"]}
    with (SKILL_DIR/"references/figure-studies.tsv").open(encoding="utf-8") as f:
        for c in csv.DictReader(f,delimiter="\t"):
            k=c["doi"].lower()
            if k not in bydoi:
                r={t:c[t]for t in ("title","year","journal","doi")}
                r.update(id="",themes="",cues="")
                rows.append(r)
                bydoi[k]=r
            r=bydoi[k]
            r.setdefault("cases",[]).append(c["case"])
            r.setdefault("questions",[]).append(c["question"])
            r.setdefault("_keywords",[]).extend(c[k] for k in ("author","route","transfer","check","geometry","logic","limit"))
    terms=re.split(r"[，、\s]+",query.strip())
    if not all(terms):
        raise ValueError("Supply a query, figure code, DOI or * for the full bibliography.")
    def rank(row):
        full=norm(" ".join(str(v)for v in row.values()))
        keys=[row["id"],row["doi"]]+row.get("cases",[])
        if query.casefold() in [v.casefold()for v in keys]:
            return 1000
        if exact:
            return 0
        if query=="*":
            return 1
        choices=[{norm(t),norm(ALIASES.get(t,t))}-{""}for t in terms]
        if not all(any(k in full for k in ks) for ks in choices):
            return 0
        return 1+sum(any(k in norm(row["title"])for k in ks)for ks in choices)
    hits=[(rank(row),row)for row in rows]
    out=[v for score,v in sorted(hits,key=lambda item:-item[0])if score][:limit]
    for row in out:
        row.pop("_keywords",None)
    if as_json:
        print(json.dumps(out,ensure_ascii=False,indent=2))
    else:
        for x in out:
            print(" ".join([x["id"]]+x.get("cases",[])).strip(),x["year"],x["title"])
            if x["doi"]:
                print("  https://doi.org/"+x["doi"])
            if x["cues"]:
                print("  Index cues  "+x["cues"])
            for question in x.get("questions",[]):
                print("  "+question)
        if not out:
            print("No matching entries.")


def merge(rows,new,correction=None,original=""):
    doi=new["doi"].casefold()
    same=[r for r in rows if doi and r["doi"].casefold()==doi]
    if not same:
        titles={one_line(v).casefold() for v in (new["title"],original) if v}
        alike=[r for r in rows if one_line(r["title"]).casefold() in titles and
               (not r["year"] or not new["year"] or r["year"]==new["year"])]
        if len(alike)==1 and not (doi and alike[0]["doi"]):
            same=alike
    if not same:
        rows.append(new)
        return
    old=same[0]
    for key,value in (correction or {}).items():
        if value:
            old[key]=value
    for key in ("title","doi","year","journal","themes","cues"):
        if new[key] and (not old[key] or (key=="cues" and
            ("filename-derived" in old[key] or "no legends parsed" in old[key]) and "(" in new[key] and "filename-derived" not in new[key])):
            old[key]=new[key]


def index(args):
    try:
        import fitz
    except ImportError:
        fitz=None
    if fitz is None:
        print("PyMuPDF unavailable. Only filename hints and explicit corrections will be indexed.",file=sys.stderr)
    fix=overrides(OVERRIDES)
    if args.overrides:
        fix.update(overrides(args.overrides))
    pdfs=set()
    for folder in args.pdf_dir:
        folder=folder.expanduser()
        if not folder.is_dir():
            raise ValueError("A requested PDF directory does not exist.")
        pdfs.update(p.resolve()for p in folder.iterdir()if p.is_file() and p.suffix.lower()==".pdf")
    if not pdfs:
        raise ValueError("No PDFs found in the requested directories.")
    dest=(args.out or Path("paper-corpus-local.md")).expanduser()
    if dest.is_symlink():
        raise ValueError("Use a regular output path.")
    out=dest.resolve()
    if out.suffix.lower()!=".md" or SKILL_DIR in out.parents:
        raise ValueError("Write a project .md index outside the skill directory.")
    if out.exists() and not args.keep_existing:
        raise ValueError("Index exists. Use --keep-existing or a new output path.")
    if args.keep_existing and not out.is_file():
        raise ValueError("Use --seed to start from an existing bibliography.")
    rows=read_index(out,updating=True) if args.keep_existing else read_index(args.seed.expanduser()) if args.seed else []
    start=len(rows)
    skipped=ambiguous=parsed=used=0
    for no,pdf in enumerate(sorted(pdfs),1):
        try:
            doi,captions,status=extract(pdf,fitz)
        except Exception as e:
            skipped+=1
            print(f"PDF {no} skipped ({type(e).__name__}).",file=sys.stderr)
            continue
        ov=fix.get(fingerprint(pdf.stem),{})
        if ov.get("doi") and doi and doi.casefold()!=ov["doi"].casefold():
            print(f"PDF {no} has a conflicting DOI. Override ignored.",file=sys.stderr)
            ov={}
        if status=="ambiguous" and "doi" not in ov:
            ambiguous+=1
        used+=bool(ov)
        doi=ov.get("doi",doi)
        title=ov.get("title") or short_title(pdf.stem) or pdf.stem
        parsed+=bool(captions)
        terms=title+" "+" ".join(captions.values())[:3000]
        theme=", ".join(name for name,pattern in THEMES if re.search(pattern,terms,re.I)) or "microbiome-general"
        record=dict(year=ov.get("year")or year_of(pdf.stem),
                    journal=ov.get("journal")or journal_of(doi)or journal_of_stem(pdf.stem),
                    title=title,doi=doi,themes=theme,
                    cues="(filename-derived)" if status=="filename" else cues(captions))
        merge(rows,record,ov,short_title(pdf.stem))
    if skipped==len(pdfs):
        raise ValueError("No readable PDFs. Existing files preserved.")
    lines=[TITLE,"",NOTICE,PRIVATE,"",f"Generated {dt.date.today()}. {len(rows)} entries.","",HEADER,RULE]
    for i,row in enumerate(rows,1):
        vals=[row[k]for k in ("year","journal","title","doi","themes","cues")]
        vals=[html.escape(one_line(x),quote=False).replace("|","&#124;").replace(chr(92),"&#92;") for x in vals]
        lines.append("| "+" | ".join([str(i)]+vals)+" |")
    out.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.NamedTemporaryFile("w",encoding="utf-8",dir=out.parent,delete=False)as tmp:
        tmp.write("\n".join(lines)+"\n")
    os.replace(tmp.name,out)
    print(f"{len(pdfs)} PDFs, {parsed} with caption candidates, {used} corrections, {ambiguous} ambiguous DOI, {skipped} skipped. {len(rows)-start} new entries, {len(rows)} total.")


def main():
    p=argparse.ArgumentParser(description=__doc__)
    inputs=p.add_mutually_exclusive_group(required=True)
    inputs.add_argument("--pdf-dir",action="append",type=Path,help="Local PDF directory. Repeat for multiple directories.")
    inputs.add_argument("--search",help="Find papers in the bundled bibliography and case notes.")
    p.add_argument("--limit",type=int,default=10)
    p.add_argument("--json",action="store_true",help="Machine-readable search results.")
    p.add_argument("--out",type=Path,help="Write a project index here.")
    p.add_argument("--index",type=Path,help="Search a project index instead of the bundled paper table.")
    opts=p.add_mutually_exclusive_group()
    opts.add_argument("--keep-existing",action="store_true",help="Merge with a recognized existing project index.")
    opts.add_argument("--seed",type=Path,help="Read a starting index and write a separate file.")
    p.add_argument("--overrides",type=Path,help="Optional project JSON keyed by filename stem or normalized SHA-256 key.")
    args=p.parse_args()
    if args.limit<1:p.error("Use a positive limit.")
    try:
        if args.search is not None:
            if args.out or args.overrides or args.keep_existing or args.seed:
                p.error("Search a project with --index. Output and merge flags are for --pdf-dir.")
            search(args.search,args.limit,args.json,args.index.expanduser() if args.index else PAPERS)
        else:
            if args.index or args.json:
                p.error("Use --index or --json with --search.")
            index(args)
    except (OSError,ValueError,TypeError,KeyError,csv.Error) as e:
        p.error(str(e))


if __name__=="__main__":
    main()
