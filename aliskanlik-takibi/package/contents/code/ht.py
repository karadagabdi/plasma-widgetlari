#!/usr/bin/env python3
"""Habit Tracker 21 notları için yardımcı.
  ht.py list   <klasör>
  ht.py toggle <dosya> <YYYY-MM-DD>
  ht.py add    <klasör> <başlık>
  ht.py rename <dosya> <başlık>
  ht.py delete <dosya>            (Obsidian'ın .trash klasörüne taşır)
"""
import json, os, re, sys, tempfile, time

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
    return s if re.fullmatch(r"[\wÇĞİÖŞÜçğıöşü][\wÇĞİÖŞÜçğıöşü .()-]*", s) else json.dumps(s, ensure_ascii=False)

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

def write(path, lines, body):
    new = "---\n" + "\n".join(lines) + "\n---\n" + body
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".ht-")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(new)
    os.replace(tmp, path)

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
    return re.sub(r'[\\/:*?"<>|#^\[\]]', "", t).strip() or "Alışkanlık"

def cmd_list(folder):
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
    title = title.strip()
    nums = [int(m.group(1)) for n in os.listdir(folder) if (m := re.match(r"^(\d+)\s", n))]
    n = max(nums, default=0) + 1
    path = os.path.join(folder, f"{n:02d} {safe_name(title)}.md")
    if os.path.exists(path):
        sys.exit("zaten var: " + path)
    with open(path, "w", encoding="utf-8") as f:
        f.write(f"---\ntitle: {yaml_str(title)}\nentries: []\n---\n")

def cmd_rename(path, title):
    title = title.strip()
    lines, body = read(path)
    lines = [f"title: {yaml_str(title)}"] + drop_key(lines, "title")
    write(path, lines, body)
    m = re.match(r"^(\d+)\s", os.path.basename(path))
    new = os.path.join(os.path.dirname(path), (m.group(1) + " " if m else "") + safe_name(title) + ".md")
    if new != path and not os.path.exists(new):
        os.rename(path, new)

def cmd_delete(path):
    d = os.path.dirname(os.path.abspath(path))
    while d != "/" and not os.path.isdir(os.path.join(d, ".obsidian")):
        d = os.path.dirname(d)
    if d == "/":
        sys.exit("Obsidian kasası bulunamadı")
    trash = os.path.join(d, ".trash")
    os.makedirs(trash, exist_ok=True)
    dest = os.path.join(trash, os.path.basename(path))
    if os.path.exists(dest):
        dest = dest[:-3] + time.strftime(" %Y%m%d-%H%M%S") + ".md"
    os.rename(path, dest)

if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    {"list": cmd_list, "toggle": cmd_toggle, "add": cmd_add,
     "rename": cmd_rename, "delete": cmd_delete}[cmd](*args)
