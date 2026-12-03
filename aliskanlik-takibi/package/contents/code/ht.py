#!/usr/bin/env python3
"""Habit file helper for the Habit Tracker plasmoid.

Each habit is a Markdown note whose front matter holds a title and a list of
done dates. This is the same format the Obsidian "Habit Tracker 21" plugin
uses, so a folder can be shared with Obsidian, but Obsidian is not required.

  ht.py list   <folder>
  ht.py toggle <file> <YYYY-MM-DD>
  ht.py add    <folder> <title>
  ht.py rename <file> <title>
  ht.py delete <file>
  ht.py mirror <table file> <folder> <first date> <last date> <color> <title>

"mirror" keeps an Obsidian note (.md) or canvas (.canvas) in step with the
widget: every habittracker code block in it that shows <folder> gets the
widget's date range and color, and a heading right above the block gets
<title>.

An empty <folder> means the built-in default folder
($XDG_DATA_HOME/plasma-habit-tracker), which is created when needed.
Deleted notes go to the Obsidian vault's .trash folder when the file is inside
a vault, otherwise to the desktop trash.
"""
import json, os, re, shutil, subprocess, sys, tempfile, time
from urllib.parse import quote

DATA_HOME = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
DEFAULT_DIR = os.path.join(DATA_HOME, "plasma-habit-tracker")

def folder_of(arg):
    if arg:
        return arg
    os.makedirs(DEFAULT_DIR, exist_ok=True)
    return DEFAULT_DIR

def split_fm(text):
    m = re.match(r"^---\r?\n(.*?)\r?\n---[ \t]*(\r?\n|$)", text, re.S)
    if not m:
        return None, text
    return m.group(1).split("\n"), text[m.end():]

def unq(s):
    s = s.strip()
    if len(s) >= 2 and s[0] == s[-1] and s[0] in "'\"":
        s = json.loads(s) if s[0] == '"' else s[1:-1]
    return s

def yaml_str(s):
    return s if re.fullmatch(r"\w[\w .()-]*", s) else json.dumps(s, ensure_ascii=False)

def is_item(ln):
    return re.match(r"^\s*-\s", ln) is not None

def parse(lines):
    title, entries, i = None, [], 0
    while i < len(lines):
        ln = lines[i]
        if ln.startswith("title:"):
            title = unq(ln[6:])
        elif ln.startswith("entries:"):
            rest = ln[8:].strip()
            if rest.startswith("["):
                entries = [unq(x) for x in rest.strip("[]").split(",") if x.strip()]
            else:
                while i + 1 < len(lines) and is_item(lines[i + 1]):
                    i += 1
                    entries.append(unq(lines[i].split("-", 1)[1]))
        i += 1
    return title, entries

def read(path):
    with open(path, encoding="utf-8") as f:
        lines, body = split_fm(f.read())
    return lines or [], body

def write_text(path, text):
    """Atomic write that keeps the file's permissions (mkstemp would make it 0600)."""
    try:
        mode = os.stat(path).st_mode & 0o777
    except FileNotFoundError:
        mode = 0o666 & ~current_umask()
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".ht-")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    os.chmod(tmp, mode)
    os.replace(tmp, path)

def current_umask():
    m = os.umask(0)
    os.umask(m)
    return m

def write(path, lines, body):
    write_text(path, "---\n" + "\n".join(lines) + "\n---\n" + body)

def drop_key(lines, key):
    keep, i = [], 0
    while i < len(lines):
        if lines[i].startswith(key + ":"):
            while i + 1 < len(lines) and is_item(lines[i + 1]):
                i += 1
        else:
            keep.append(lines[i])
        i += 1
    return keep

def safe_name(t):
    return re.sub(r'[\\/:*?"<>|#^\[\]]', "", t).strip() or "Habit"

def cmd_list(folder):
    folder = folder_of(folder)
    out = []
    for name in sorted(os.listdir(folder)):
        p = os.path.join(folder, name)
        if name.endswith(".md") and not name.startswith(".") and os.path.isfile(p):
            title, entries = parse(read(p)[0])
            out.append({"file": p, "title": title or name[:-3], "entries": entries})
    print(json.dumps(out, ensure_ascii=False))

def cmd_toggle(path, date):
    lines, body = read(path)
    entries = sorted(set(parse(lines)[1]) ^ {date})
    lines = drop_key(lines, "entries")
    lines += ["entries:"] + ["  - " + e for e in entries] if entries else ["entries: []"]
    write(path, lines, body)

def cmd_add(folder, title):
    folder, title = folder_of(folder), title.strip()
    nums = [int(m.group(1)) for n in os.listdir(folder) if (m := re.match(r"^(\d+)\s", n))]
    path = os.path.join(folder, f"{max(nums, default=0) + 1:02d} {safe_name(title)}.md")
    if os.path.exists(path):
        sys.exit("already exists: " + path)
    with open(path, "w", encoding="utf-8") as f:
        f.write(f"---\ntitle: {yaml_str(title)}\nentries: []\n---\n")

def cmd_rename(path, title):
    title = title.strip()
    lines, body = read(path)
    write(path, [f"title: {yaml_str(title)}"] + drop_key(lines, "title"), body)
    m = re.match(r"^(\d+)\s", os.path.basename(path))
    new = os.path.join(os.path.dirname(path), (m.group(1) + " " if m else "") + safe_name(title) + ".md")
    if new != path and not os.path.exists(new):
        os.rename(path, new)

def obsidian_vault(path):
    d = os.path.dirname(os.path.abspath(path))
    while d != os.path.dirname(d):
        if os.path.isdir(os.path.join(d, ".obsidian")):
            return d
        d = os.path.dirname(d)
    return None

def unique(path):
    if not os.path.exists(path):
        return path
    base, ext = os.path.splitext(path)
    return f"{base} {time.strftime('%Y%m%d-%H%M%S')}{ext}"

def desktop_trash(path):
    if shutil.which("gio") and subprocess.run(["gio", "trash", path]).returncode == 0:
        return
    # freedesktop.org Trash spec fallback
    trash = os.path.join(DATA_HOME, "Trash")
    os.makedirs(os.path.join(trash, "files"), exist_ok=True)
    os.makedirs(os.path.join(trash, "info"), exist_ok=True)
    dest = unique(os.path.join(trash, "files", os.path.basename(path)))
    name = os.path.basename(dest)
    with open(os.path.join(trash, "info", name + ".trashinfo"), "w", encoding="utf-8") as f:
        f.write("[Trash Info]\nPath=%s\nDeletionDate=%s\n"
                % (quote(os.path.abspath(path)), time.strftime("%Y-%m-%dT%H:%M:%S")))
    shutil.move(path, dest)

def cmd_delete(path):
    vault = obsidian_vault(path)
    if vault:
        os.makedirs(os.path.join(vault, ".trash"), exist_ok=True)
        os.rename(path, unique(os.path.join(vault, ".trash", os.path.basename(path))))
    else:
        desktop_trash(path)

BLOCK = re.compile(r"```habittracker[ \t]*\n(.*?)\n```", re.S)

def mirror_markdown(text, rel, first, last, color, title):
    out, pos = [], 0
    for m in BLOCK.finditer(text):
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

def cmd_mirror(table, folder, first, last, color, title):
    vault = obsidian_vault(table)
    rel = os.path.relpath(os.path.abspath(folder_of(folder)), vault) if vault else ""
    rel = rel.replace(os.sep, "/").strip("/")
    with open(table, encoding="utf-8") as f:
        old = f.read()
    if table.endswith(".canvas"):
        data = json.loads(old)
        for node in data.get("nodes", []):
            if node.get("type") == "text":
                node["text"] = mirror_markdown(node["text"], rel, first, last, color, title)
        new = json.dumps(data, ensure_ascii=False, indent="\t")
        if new == json.dumps(json.loads(old), ensure_ascii=False, indent="\t"):
            new = old
    else:
        new = mirror_markdown(old, rel, first, last, color, title)
    if new != old:
        write_text(table, new)

if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    {"list": cmd_list, "toggle": cmd_toggle, "add": cmd_add,
     "rename": cmd_rename, "delete": cmd_delete, "mirror": cmd_mirror}[cmd](*args)
