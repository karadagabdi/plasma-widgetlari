"""state.json: the table's settings and where it sits on the desktop."""
import dataclasses
import json
import os
from dataclasses import dataclass
from pathlib import Path

from .files import write_text


@dataclass
class AppState:
    version: int = 1
    habit_dir: str = ""          # empty = default folder
    start_date: str = ""         # empty = this week
    day_count: int = 7
    obsidian_table: str = ""     # optional .md / .canvas to keep in step
    color: str = "#4CAF50"
    autostart: bool = True
    gnome_notice_shown: bool = False
    x: int = 120
    y: int = 120
    w: int = 520
    h: int = 260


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
        return AppState(**_pick(AppState, data))
    except FileNotFoundError:
        return AppState()
    except (ValueError, TypeError):
        os.replace(path, path.with_name(path.name + ".bad"))
        return AppState()


def save(path: Path, st: AppState) -> None:
    write_text(Path(path), json.dumps(dataclasses.asdict(st), ensure_ascii=False, indent=2))
