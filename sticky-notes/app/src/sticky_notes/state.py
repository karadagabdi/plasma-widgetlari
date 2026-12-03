"""state.json: which notes are open, where, and the app settings."""
import dataclasses
import json
import os
import uuid
from dataclasses import dataclass, field
from pathlib import Path

from .files import write_text


def _new_id() -> str:
    return uuid.uuid4().hex


@dataclass
class NoteState:
    id: str = field(default_factory=_new_id)
    text: str = ""
    file: str = ""          # file name inside the notes folder
    color: str = "yellow"
    font_size: int = 14
    x: int = 120
    y: int = 120
    w: int = 260
    h: int = 220


@dataclass
class AppState:
    version: int = 1
    notes_dir: str = ""     # empty = default folder
    autostart: bool = True
    gnome_notice_shown: bool = False
    notes: list[NoteState] = field(default_factory=list)


def _pick(cls, data: dict) -> dict:
    names = {f.name for f in dataclasses.fields(cls)}
    return {k: v for k, v in data.items() if k in names}


def load(path: Path) -> AppState:
    path = Path(path)
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        if not isinstance(data, dict):
            raise ValueError("state is not an object")
        notes = [NoteState(**_pick(NoteState, n)) for n in data.get("notes", [])
                 if isinstance(n, dict)]
        return AppState(**{**_pick(AppState, data), "notes": notes})
    except FileNotFoundError:
        return AppState()
    except (ValueError, TypeError):
        os.replace(path, path.with_name(path.name + ".bad"))
        return AppState()


def save(path: Path, st: AppState) -> None:
    write_text(Path(path), json.dumps(dataclasses.asdict(st), ensure_ascii=False, indent=2))
