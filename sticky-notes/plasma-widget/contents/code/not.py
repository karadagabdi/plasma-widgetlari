#!/usr/bin/env python3
"""Sticky Note file helper: keeps a note in sync with a Markdown file.

  not.py read  <file>                          -> {"exists", "mtime", "text"}
  not.py save  <folder> <file name|""> <text> <untitled prefix>
                                               -> {"file", "mtime"}
  not.py trash <file>

"save" creates the file on first use and names it after the note's first
line. Trashed notes go to the Obsidian vault's .trash folder when the file is
inside a vault, otherwise to the desktop trash.
"""
import json, os, re, shutil, subprocess, sys, tempfile, time
from urllib.parse import quote

DATA_HOME = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")

def umask():
    m = os.umask(0)
    os.umask(m)
    return m

def write_text(path, text):
    try:
        mode = os.stat(path).st_mode & 0o777
    except FileNotFoundError:
        mode = 0o666 & ~umask()
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(path), prefix=".not-")
    with os.fdopen(fd, "w", encoding="utf-8") as f:
        f.write(text)
    os.chmod(tmp, mode)
    os.replace(tmp, path)

def name_for(text, prefix):
    first = next((ln for ln in text.splitlines() if ln.strip()), "")
    first = re.sub(r"^\s*(#+|[-*>]|\d+[.)])\s*", "", first)       # markdown işaretleri
    first = re.sub(r'[\\/:*?"<>|#^\[\]]', "", first).strip()
    if len(first) > 50:
        first = first[:50].rsplit(" ", 1)[0] or first[:50]
    return first.strip(" .") or prefix + " " + time.strftime("%Y-%m-%d %H-%M-%S")

def unique(folder, base):
    path, n = os.path.join(folder, base + ".md"), 2
    while os.path.exists(path):
        path = os.path.join(folder, f"{base} ({n}).md")
        n += 1
    return path

def cmd_read(path):
    try:
        with open(path, encoding="utf-8") as f:
            text = f.read()
        print(json.dumps({"exists": True, "mtime": os.stat(path).st_mtime, "text": text}, ensure_ascii=False))
    except FileNotFoundError:
        print(json.dumps({"exists": False, "mtime": 0, "text": ""}))

def cmd_save(folder, name, text, prefix):
    os.makedirs(folder, exist_ok=True)
    path = os.path.join(folder, name) if name else unique(folder, name_for(text, prefix))
    write_text(path, text)
    print(json.dumps({"file": os.path.basename(path), "mtime": os.stat(path).st_mtime}, ensure_ascii=False))

def obsidian_vault(path):
    d = os.path.dirname(os.path.abspath(path))
    while d != os.path.dirname(d):
        if os.path.isdir(os.path.join(d, ".obsidian")):
            return d
        d = os.path.dirname(d)
    return None

def free(path):
    if not os.path.exists(path):
        return path
    base, ext = os.path.splitext(path)
    return f"{base} {time.strftime('%Y%m%d-%H%M%S')}{ext}"

def cmd_trash(path):
    if not os.path.exists(path):
        return
    vault = obsidian_vault(path)
    if vault:
        os.makedirs(os.path.join(vault, ".trash"), exist_ok=True)
        os.rename(path, free(os.path.join(vault, ".trash", os.path.basename(path))))
        return
    if shutil.which("gio") and subprocess.run(["gio", "trash", path]).returncode == 0:
        return
    trash = os.path.join(DATA_HOME, "Trash")
    os.makedirs(os.path.join(trash, "files"), exist_ok=True)
    os.makedirs(os.path.join(trash, "info"), exist_ok=True)
    dest = free(os.path.join(trash, "files", os.path.basename(path)))
    with open(os.path.join(trash, "info", os.path.basename(dest) + ".trashinfo"), "w", encoding="utf-8") as f:
        f.write("[Trash Info]\nPath=%s\nDeletionDate=%s\n"
                % (quote(os.path.abspath(path)), time.strftime("%Y-%m-%dT%H:%M:%S")))
    shutil.move(path, dest)

if __name__ == "__main__":
    cmd, args = sys.argv[1], sys.argv[2:]
    {"read": cmd_read, "save": cmd_save, "trash": cmd_trash}[cmd](*args)
