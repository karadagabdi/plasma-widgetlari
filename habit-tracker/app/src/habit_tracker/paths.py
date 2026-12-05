"""Where the app keeps its data and settings."""
import os
import sys
from pathlib import Path

from . import APP_SLUG


def _ensure(p: Path) -> Path:
    p.mkdir(parents=True, exist_ok=True)
    return p


def _windows_base() -> Path:
    return Path(os.environ["APPDATA"]) / "karadag" / APP_SLUG


def data_dir() -> Path:
    if sys.platform == "win32":
        return _ensure(_windows_base())
    base = os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share")
    return _ensure(Path(base) / f"karadag-{APP_SLUG}")


def config_dir() -> Path:
    if sys.platform == "win32":
        return _ensure(_windows_base())
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    return _ensure(Path(base) / f"karadag-{APP_SLUG}")


def default_habits_dir() -> Path:
    return _ensure(data_dir() / "habits")
