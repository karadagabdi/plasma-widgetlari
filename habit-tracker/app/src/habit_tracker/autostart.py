"""Start the app when the user logs in."""
import os
import sys
from pathlib import Path

from . import APP_ID, APP_NAME

RUN_KEY = r"Software\Microsoft\Windows\CurrentVersion\Run"
RUN_VALUE = "KaradagHabitTracker"


def launch_command() -> list[str]:
    if os.environ.get("APPIMAGE"):
        return [os.environ["APPIMAGE"]]
    if getattr(sys, "frozen", False):
        return [sys.executable]
    return [sys.executable, "-m", "habit_tracker"]


def _quoted(cmd: list[str]) -> str:
    return " ".join('"' + a.replace('"', '\\"') + '"' for a in cmd)


def _winreg():
    import winreg
    return winreg


def _desktop_file() -> Path:
    base = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
    return Path(base) / "autostart" / f"{APP_ID}.desktop"


def set_enabled(on: bool) -> None:
    if sys.platform == "win32":
        reg = _winreg()
        with reg.OpenKey(reg.HKEY_CURRENT_USER, RUN_KEY, 0, reg.KEY_SET_VALUE) as key:
            if on:
                reg.SetValueEx(key, RUN_VALUE, 0, reg.REG_SZ, _quoted(launch_command()))
            else:
                try:
                    reg.DeleteValue(key, RUN_VALUE)
                except FileNotFoundError:
                    pass
        return
    f = _desktop_file()
    if on:
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(
            "[Desktop Entry]\n"
            "Type=Application\n"
            f"Name={APP_NAME}\n"
            f"Exec={_quoted(launch_command())}\n"
            f"Icon={APP_ID}\n"
            "X-GNOME-Autostart-enabled=true\n"
            "NoDisplay=false\n", encoding="utf-8")
    else:
        f.unlink(missing_ok=True)


def is_enabled() -> bool:
    if sys.platform == "win32":
        reg = _winreg()
        try:
            with reg.OpenKey(reg.HKEY_CURRENT_USER, RUN_KEY, 0, reg.KEY_READ) as key:
                reg.QueryValueEx(key, RUN_VALUE)
            return True
        except FileNotFoundError:
            return False
    return _desktop_file().exists()
