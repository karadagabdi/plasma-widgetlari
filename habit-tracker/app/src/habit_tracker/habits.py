"""Habit files in the Obsidian "Habit Tracker 21" format.

Each habit is a Markdown note whose front matter holds a title and a list of
done dates. Port of the Plasma widget's ht.py; Obsidian is not required.
"""
import json
import os
import re
from dataclasses import dataclass, field
from pathlib import Path

from .files import obsidian_vault, trash_file, write_text


@dataclass
class Habit:
    file: Path
    title: str
    entries: set[str] = field(default_factory=set)


@dataclass
class _Doc:
    lines: list[str]      # front matter lines (without line endings)
    body: str
    nl: str = "\n"
    bom: bool = False

    def text(self) -> str:
        return (("﻿" if self.bom else "") + "---" + self.nl + self.nl.join(self.lines)
                + self.nl + "---" + self.nl + self.body)


_FM = re.compile(r"^---\r?\n(.*?)\r?\n---[ \t]*(\r?\n|$)", re.S)


def _read(path: Path) -> _Doc:
    with open(path, encoding="utf-8", newline="") as f:
        text = f.read()
    bom = text.startswith("﻿")
    text = text.lstrip("﻿")
    nl = "\r\n" if "\r\n" in text else "\n"
    m = _FM.match(text)
    if not m:
        return _Doc([], text, nl, bom)
    return _Doc(m.group(1).replace("\r\n", "\n").split("\n"), text[m.end():], nl, bom)


def _write(path: Path, doc: _Doc) -> None:
    write_text(path, doc.text())


def _unq(s: str) -> str:
    s = s.strip()
    if len(s) >= 2 and s[0] == s[-1] and s[0] in "'\"":
        s = json.loads(s) if s[0] == '"' else s[1:-1]
    return s


def _yaml_str(s: str) -> str:
    return s if re.fullmatch(r"\w[\w .()-]*", s) else json.dumps(s, ensure_ascii=False)


def _is_item(ln: str) -> bool:
    return re.match(r"^\s*-\s", ln) is not None


def _parse(lines: list[str]) -> tuple[str | None, list[str]]:
    title, entries, i = None, [], 0
    while i < len(lines):
        ln = lines[i]
        if ln.startswith("title:"):
            title = _unq(ln[6:])
        elif ln.startswith("entries:"):
            rest = ln[8:].strip()
            if rest.startswith("["):
                entries = [_unq(x) for x in rest.strip("[]").split(",") if x.strip()]
            else:
                while i + 1 < len(lines) and _is_item(lines[i + 1]):
                    i += 1
                    entries.append(_unq(lines[i].split("-", 1)[1]))
        i += 1
    return title, entries


def _drop_key(lines: list[str], key: str) -> list[str]:
    keep, i = [], 0
    while i < len(lines):
        if lines[i].startswith(key + ":"):
            while i + 1 < len(lines) and _is_item(lines[i + 1]):
                i += 1
        else:
            keep.append(lines[i])
        i += 1
    return keep


def _safe_name(t: str) -> str:
    return re.sub(r'[\\/:*?"<>|#^\[\]]', "", t).strip(" .") or "Habit"


def list_habits(folder: Path) -> list[Habit]:
    folder = Path(folder)
    out = []
    for name in sorted(os.listdir(folder)):
        p = folder / name
        if name.endswith(".md") and not name.startswith(".") and p.is_file():
            title, entries = _parse(_read(p).lines)
            out.append(Habit(p, title or name[:-3], set(entries)))
    return out


def toggle(path: Path, day: str) -> None:
    doc = _read(path)
    entries = sorted(set(_parse(doc.lines)[1]) ^ {day})
    doc.lines = _drop_key(doc.lines, "entries")
    doc.lines += ["entries:"] + ["  - " + e for e in entries] if entries else ["entries: []"]
    _write(path, doc)


def add(folder: Path, title: str) -> Path:
    folder, title = Path(folder), title.strip()
    folder.mkdir(parents=True, exist_ok=True)
    nums = [int(m.group(1)) for n in os.listdir(folder) if (m := re.match(r"^(\d+)\s", n))]
    path = folder / f"{max(nums, default=0) + 1:02d} {_safe_name(title)}.md"
    if path.exists():
        raise FileExistsError(path)
    write_text(path, f"---\ntitle: {_yaml_str(title)}\nentries: []\n---\n")
    return path


def rename(path: Path, title: str) -> Path:
    path, title = Path(path), title.strip()
    doc = _read(path)
    doc.lines = [f"title: {_yaml_str(title)}"] + _drop_key(doc.lines, "title")
    _write(path, doc)
    m = re.match(r"^(\d+)\s", path.name)
    new = path.with_name((m.group(1) + " " if m else "") + _safe_name(title) + ".md")
    if new != path and not new.exists():
        os.replace(path, new)
        return new
    return path


def delete(path: Path) -> None:
    trash_file(path)


_BLOCK = re.compile(r"```habittracker[ \t]*\r?\n(.*?)\r?\n```", re.S)


def _mirror_markdown(text: str, rel: str, first: str, last: str, color: str, title: str) -> str:
    out, pos = [], 0
    for m in _BLOCK.finditer(text):
        try:
            cfg = json.loads(m.group(1))
        except ValueError:
            continue
        if str(cfg.get("path", "")).strip("/") != rel:
            continue
        cfg["firstDisplayedDate"], cfg["lastDisplayedDate"] = first, last
        cfg.pop("daysToShow", None)
        if color:
            cfg["color"] = color
        before = text[pos:m.start()]
        if title:  # heading directly above the block
            hm = re.search(r"(^|\n)(#{1,6})[ \t]+[^\n]*(\n\s*)$", before)
            if hm:
                before = before[:hm.start()] + hm.group(1) + hm.group(2) + " " + title + hm.group(3)
        out.append(before)
        out.append("```habittracker\n" + json.dumps(cfg, ensure_ascii=False, indent=2) + "\n```")
        pos = m.end()
    out.append(text[pos:])
    return "".join(out)


def _rel(folder: Path, vault: Path) -> str:
    return os.path.relpath(Path(folder).resolve(), vault)


def mirror(table: Path, folder: Path, first: str, last: str, color: str, title: str) -> bool:
    """Put the date range (and color, title) into every Habit Tracker 21 block of
    `table` (.md or .canvas) that shows `folder`. True when the file changed."""
    table = Path(table)
    vault = obsidian_vault(table)
    rel = _rel(folder, vault) if vault else ""
    rel = rel.replace("\\", "/").strip("/")
    with open(table, encoding="utf-8", newline="") as f:
        old = f.read()
    if table.suffix == ".canvas":
        data = json.loads(old)
        for node in data.get("nodes", []):
            if node.get("type") == "text":
                node["text"] = _mirror_markdown(node["text"], rel, first, last, color, title)
        new = json.dumps(data, ensure_ascii=False, indent="\t")
        if new == json.dumps(json.loads(old), ensure_ascii=False, indent="\t"):
            new = old
    else:
        new = _mirror_markdown(old, rel, first, last, color, title)
    if new != old:
        write_text(table, new)
        return True
    return False
