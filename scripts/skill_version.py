#!/usr/bin/env python3
"""Verify this skill or export its clean tagged Git revision. Python 3.9+, standard library."""
from __future__ import annotations

import argparse
from datetime import datetime, timezone
import hashlib
import io
import json
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
NAME = "microbiome-omics-figure"
RELEASE = ROOT / "RELEASE.json"


def check(ok, message):
    if not ok:
        raise ValueError(message)


def digest(data):
    return hashlib.sha256(data).hexdigest()


def encode(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=2, sort_keys=True) + "\n").encode()


def identity():
    front = (ROOT / "SKILL.md").read_text(encoding="utf-8").split("---", 2)[1]
    check(re.search(r"^name: " + re.escape(NAME) + r"$", front, re.M), "Skill name mismatch.")
    version = re.findall(r'^  version: "((?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2})"$', front, re.M)
    check(len(version) == 1, "Expected one metadata.version in SKILL.md.")
    return dict(name=NAME, version=version[0], tag="v" + version[0])


def git(*args, optional=False):
    # Refuse inherited Git context, e.g. when a calling project has set GIT_DIR.
    env = {k:v for k,v in os.environ.items() if not k.startswith("GIT_")}
    r = subprocess.run(["git", "--no-optional-locks", "-C", str(ROOT), *args],
                       env=env, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    if r.returncode and optional:
        return ""
    check(not r.returncode, r.stderr.decode(errors="replace").strip() or "Git command failed.")
    return r.stdout.decode().strip()


def source_status(info):
    check(Path(git("rev-parse", "--show-toplevel")).resolve() == ROOT, "Wrong Git root.")
    info["commit"] = git("rev-parse", "--verify", "HEAD")
    info["tree"] = git("rev-parse", "HEAD^{tree}")
    info["committed_at"] = git("log", "-1", "--format=%cI")
    info["branch"] = git("symbolic-ref", "-q", "--short", "HEAD", optional=True) or "detached"
    tagged = git("rev-parse", "--verify", "refs/tags/" + info["tag"] + "^{commit}", optional=True)
    info["tag_matches_commit"] = tagged == info["commit"]
    dirty = git("status", "--porcelain=v1", "--untracked-files=all")
    info["status"] = "modified" if dirty else "clean" if info["tag_matches_commit"] else "untagged"
    return info


def installed_status(info):
    check(RELEASE.is_file() and not RELEASE.is_symlink(), "Missing release manifest. Cannot verify revision.")
    manifest = json.loads(RELEASE.read_bytes())
    check(all(manifest.get(k) == v for k,v in info.items()), "SKILL.md and release metadata disagree.")
    check(re.fullmatch(r"[0-9a-f]{40}|[0-9a-f]{64}", manifest["commit"]), "Invalid Git revision.")
    expected = manifest.pop("files")
    check(isinstance(expected, dict) and "SKILL.md" in expected and "scripts/skill_version.py" in expected,
          "Incomplete manifest.")
    actual = {}
    for p in ROOT.rglob("*"):
        rel = p.relative_to(ROOT).as_posix()
        if p == RELEASE or p.name == ".DS_Store" or "__pycache__" in p.parts or p.suffix in (".pyc",".pyo"):
            continue
        check(not p.is_symlink(), "Unexpected symbolic link: " + rel)
        if p.is_file():
            actual[rel] = digest(p.read_bytes())
    changes = sorted(k for k in set(actual) | set(expected) if actual.get(k) != expected.get(k))
    manifest["status"] = "modified" if changes else "verified"
    if changes:
        manifest["changed_files"] = changes
    manifest["file_count"] = len(expected)
    return manifest


def write(path, data, replace=False):
    path.parent.mkdir(exist_ok=True, parents=True)
    check(not path.is_symlink(), "Refusing a symbolic link as output.")
    if path.exists():
        if path.read_bytes() == data:
            return
        check(replace, "Output exists with different contents. Choose a new path or bump the version.")
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    try:
        if replace:
            os.replace(tmp.name, path)
        else:
            os.link(tmp.name, path)
    finally:
        Path(tmp.name).unlink(missing_ok=True)


def export(info, folder):
    check(info["status"] == "clean", "Export requires a clean Git tree with the exact version tag on HEAD.")
    changes = (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")
    check(re.search(r"^## " + re.escape(info["tag"]) + r"(?:\s|$)", changes, re.M),
          "Missing version entry in CHANGELOG.md.")
    entries = {}
    for row in git("ls-tree", "-r", "-z", "HEAD").rstrip("\0").split("\0"):
        fields, path = row.split("\t", 1)
        mode, kind, oid = fields.split()
        check(kind == "blob" and mode in ("100644","100755"), "No symlinks or submodules in releases.")
        if path in (".gitignore", ".gitattributes"):
            continue
        check(path in ("SKILL.md","CHANGELOG.md") or path.startswith(("agents/","assets/","scripts/","references/")),
              "Review unexpected release path: " + path)
        check(Path(path).suffix.lower() in (".md",".json",".tsv",".yaml",".r",".py"),
              "Review unexpected file format: " + path)
        p = ROOT / path
        check(not p.is_symlink() and p.resolve().is_relative_to(ROOT), "Unexpected symlink.")
        content = p.read_bytes()
        blob = b"blob " + str(len(content)).encode() + b"\0" + content
        check(hashlib.new("sha1" if len(oid)==40 else "sha256", blob).hexdigest() == oid,
              "File differs from Git blob: " + path)
        entries[path] = (int(mode,8),content)
    manifest = {k:v for k,v in info.items() if k not in ("status","tag_matches_commit")}
    manifest["files"] = {k:digest(content) for k,(_,content) in entries.items()}
    entries[RELEASE.name] = (0o100644,encode(manifest))
    stamp = datetime.fromisoformat(info["committed_at"]).astimezone(timezone.utc).timetuple()[:6]
    data = io.BytesIO()
    with zipfile.ZipFile(data, "w") as z:
        for path,(mode,content) in sorted(entries.items()):
            zi = zipfile.ZipInfo(NAME + "/" + path, stamp)
            zi.create_system = 3
            zi.external_attr = mode << 16
            z.writestr(zi,content,compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
    archive = folder / (NAME + "-" + info["tag"] + ".zip")
    value = data.getvalue()
    write(archive, value)
    write(archive.with_suffix(".zip.sha256"), (digest(value) + "  " + archive.name + "\n").encode())
    write(RELEASE, entries[RELEASE.name][1], replace=True)
    print(f"{archive.name}  {len(entries)} files  SHA-256 {digest(value)}", file=sys.stderr)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--record", type=Path, help="Write a compact revision record outside this skill.")
    action.add_argument("--export", type=Path, help="Publish a versioned ZIP and SHA-256 file to a local directory.")
    args = parser.parse_args()
    source = (ROOT / ".git").exists()
    info = source_status(identity()) if source else installed_status(identity())
    if args.export:
        directory = args.export.expanduser().resolve()
        check(source and not directory.is_relative_to(ROOT), "Export from this skill's Git root to an external directory.")
        export(info, directory)
    if args.record:
        path = args.record.expanduser()
        check(path.suffix == ".json" and not path.resolve().is_relative_to(ROOT), "Choose a project JSON file outside the skill.")
        write(path,encode(info))
    print(encode(info).decode(),end="")
    return 0 if info["status"] in ("clean","verified") else 1


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, ValueError, IndexError, KeyError, TypeError) as e:
        print("Revision check failed:", e, file=sys.stderr)
        sys.exit(2)
