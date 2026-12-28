#!/usr/bin/env python3
"""Audit explicit figure rosters. No automatic inference of biological units or missing IDs."""
import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path


def rows(path, required):
    with path.open(encoding="utf-8-sig", newline="") as f:
        rd = csv.DictReader(f, delimiter="\t", quoting=csv.QUOTE_NONE)
        if not rd.fieldnames or len(set(rd.fieldnames)) != len(rd.fieldnames) or not set(required) <= set(rd.fieldnames):
            raise ValueError(f"{path.name} needs unique columns {required}")
        for i, row in enumerate(rd, 2):
            if None in row or any(not row[k] or row[k] != row[k].strip() or row[k] == "NA" for k in required):
                raise ValueError(f"Check keys or fields at {path.name} line {i}")
            yield tuple(row[k] for k in required)


def audit(roster, links, bridge=None):
    ids = defaultdict(list)
    units = {}
    for panel, unit, item in rows(roster, ["panel", "unit", "member_id"]):
        if "," in panel or units.setdefault(panel, unit) != unit:
            raise ValueError(f"Panel {panel!r} must have one unit and a comma-free name.")
        ids[panel].append(item)
    if not ids:
        raise ValueError("Empty roster. An empty population needs an explicit, separate explanation.")
    for panel, members in ids.items():
        if len(set(members)) != len(members):
            raise ValueError(f"Repeated member ID in panel {panel}. Prepare one row per distinct counted unit.")
    mappings = defaultdict(list)
    if bridge:
        for left, right, a, b in rows(bridge, ["left", "right", "source_id", "target_id"]):
            mappings[left, right].append((a, b))
    results, details, seen, used = [], [], set(), set()
    for left, right, rel in rows(links, ["left", "right", "relation"]):
        if (left, right, rel) in seen:
            raise ValueError("Duplicate comparison.")
        seen.add((left, right, rel))
        parts = right.split(",")
        if any(p not in ids for p in [left]+parts) or len(set(parts)) != len(parts) or left in parts:
            raise ValueError(f"Unknown or repeated panel in {left} -> {right}")
        if rel not in {"same", "same_order", "subset", "partition", "aggregate"}:
            raise ValueError(f"Unknown relation {rel}")
        if (rel == "partition") != (len(parts) > 1):
            raise ValueError("Only a partition accepts multiple comma-delimited targets (at least two).")
        a = set(ids[left])
        target_rows = [v for p in parts for v in ids[p]]
        b = set(target_rows)
        count = Counter()
        errors = set()

        def report(kind, values, is_error=True):
            if values:
                if is_error:
                    errors.add(kind)
                count[kind] += len(values)
                details.extend((left, right, rel, kind, item) for item in sorted(values))

        if rel == "aggregate":
            used.add((left,right))
            pairs = mappings.get((left,right))
            if not pairs:
                raise ValueError(f"Missing explicit bridge for {left} -> {right}")
            src = Counter(x for x,y in pairs)
            dst = set(y for x,y in pairs)
            report("source_without_target", a - src.keys())
            report("unknown_source", src.keys() - a)
            report("repeated_source", {s for s,n in src.items() if n > 1})
            report("unrepresented_target", b - dst)
            report("unknown_target", dst - b)
        else:
            if any(units[p] != units[left] for p in parts):
                raise ValueError(f"Unit changed in {left} -> {right}. Use an explicit aggregate bridge or separate comparisons.")
            report("excluded" if rel == "subset" else "missing", a-b, rel!="subset")
            report("unexpected", b-a)
            if rel == "partition":
                report("overlap", {x for x,n in Counter(target_rows).items() if n>1})
            if rel == "same_order" and a==b:
                report("moved", {u for u,v in zip(ids[left],target_rows) if u!=v})
        results.append(dict(left=left,right=right,relation=rel,source_unit=units[left],target_unit=units[parts[0]],
                            left_n=len(a),right_n=len(b),right_rows=len(target_rows),
                            status="fail" if errors else "pass",counts=dict(count)))
    if not results or set(mappings)-used:
        raise ValueError("No comparisons or unused bridge rows.")
    return results,details


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("roster",type=Path)
    p.add_argument("links",type=Path)
    p.add_argument("output",type=Path,help="Fresh directory for project-internal checks, including underlying IDs.")
    p.add_argument("--bridge",type=Path)
    opts=p.parse_args()
    try:
        result,details=audit(opts.roster,opts.links,opts.bridge)
        opts.output.mkdir(parents=True,exist_ok=False)
        (opts.output/"checks.json").write_text(json.dumps(result,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
        with (opts.output/"differences.tsv").open("w",encoding="utf-8",newline="") as f:
            w=csv.writer(f,delimiter="\t",lineterminator="\n")
            w.writerow(["left","right","relation","finding","member_id"])
            w.writerows(details)
    except (ValueError,OSError,csv.Error) as e:
        p.error(str(e))
    failed=sum(r["status"]=="fail" for r in result)
    print(f"{len(result)} comparisons, {failed} failed. Review exclusions and definitions separately.")
    raise SystemExit(1 if failed else 0)


if __name__=="__main__":
    main()
