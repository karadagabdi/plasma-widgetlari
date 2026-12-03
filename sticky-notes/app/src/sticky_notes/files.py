"""Note files: naming, atomic writes, reading and trashing.

Behaviour matches the Plasma widget's not.py, plus Windows file name rules.
"""
import os
import re
import tempfile
import time
from datetime import datetime
from pathlib import Path

from send2trash import send2trash

_RESERVED = {"CON", "PRN", "AUX", "NUL",
             *(f"COM{i}" for i in range(1, 10)), *(f"LPT{i}" for i in range(1, 10))}


def name_for(text: str, untitled: str, now: datetime | None = None) -> str:
    """File name (without .md) taken from the note's first non-empty line."""
    first = next((ln for ln in text.splitlines() if ln.strip()), "")
    first = re.sub(r"^\s*(#+|[-*>]|\d+[.)])\s*", "", first)       # markdown markers
    first = re.sub(r'[\\/:*?"<>|#^\[\]\x00-\x1f]', "", first).strip()
    if len(first) > 50:
        first = first[:50].rsplit(" ", 1)[0] or first[:50]
    first = first.strip(" .")
    if not first:
        return f"{untitled} {(now or datetime.now()):%Y-%m-%d %H-%M-%S}"
    if first.split(".")[0].upper() in _RESERVED:
        first += "_"
    return first


def unique_path(folder: Path, base: str) -> Path:
    path, n = folder / f"{base}.md", 2
    while path.exists():
        path = folder / f"{base} ({n}).md"
        n += 1
    return path


def _umask() -> int:
    m = os.umask(0)
    os.umask(m)
    return m


def write_text(path: Path, text: str) -> float:
    """Write atomically, keep the file's permissions; return the new mtime."""
    path = Path(path)
    try:
        mode = path.stat().st_mode & 0o777
    except FileNotFoundError:
        mode = 0o666 & ~_umask()
    fd, tmp = tempfile.mkstemp(dir=path.parent, prefix=".sn-")
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as f:
            f.write(text)
        os.chmod(tmp, mode)
        os.replace(tmp, path)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise
    return path.stat().st_mtime


def read_text(path: Path) -> tuple[str, float] | None:
    try:
        with open(path, encoding="utf-8-sig", newline="") as f:
            text = f.read()
        return text, os.stat(path).st_mtime
    except FileNotFoundError:
        return None


def obsidian_vault(path: Path) -> Path | None:
    d = Path(path).resolve().parent
    while d != d.parent:
        if (d / ".obsidian").is_dir():
            return d
        d = d.parent
    return None


def trash_file(path: Path) -> None:
    """Into the Obsidian vault's .trash when inside a vault, else the system trash."""
    path = Path(path)
    if not path.exists():
        return
    vault = obsidian_vault(path)
    if vault:
        trash = vault / ".trash"
        trash.mkdir(exist_ok=True)
        dest = trash / path.name
        if dest.exists():
            dest = trash / f"{path.stem} {time.strftime('%Y%m%d-%H%M%S')}{path.suffix}"
        os.replace(path, dest)
        return
    send2trash(str(path))
