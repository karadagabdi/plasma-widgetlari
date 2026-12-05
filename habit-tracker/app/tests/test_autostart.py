import sys

import pytest

from habit_tracker import autostart

DESKTOP = "io.github.karadagabdi.HabitTracker.desktop"


def test_launch_command_appimage(monkeypatch):
    monkeypatch.setenv("APPIMAGE", "/x/Habit Tracker.AppImage")
    assert autostart.launch_command() == ["/x/Habit Tracker.AppImage"]


def test_launch_command_frozen(monkeypatch):
    monkeypatch.delenv("APPIMAGE", raising=False)
    monkeypatch.setattr(sys, "frozen", True, raising=False)
    assert autostart.launch_command() == [sys.executable]


def test_launch_command_source(monkeypatch):
    monkeypatch.delenv("APPIMAGE", raising=False)
    monkeypatch.delattr(sys, "frozen", raising=False)
    assert autostart.launch_command() == [sys.executable, "-m", "habit_tracker"]


@pytest.mark.skipif(sys.platform == "win32", reason="Linux desktop entry")
def test_autostart_desktop_file(tmp_path, monkeypatch):
    monkeypatch.setenv("XDG_CONFIG_HOME", str(tmp_path))
    monkeypatch.setenv("APPIMAGE", "/x/Habit Tracker.AppImage")
    autostart.set_enabled(True)
    f = tmp_path / "autostart" / DESKTOP
    text = f.read_text()
    assert 'Exec="/x/Habit Tracker.AppImage"' in text
    assert "X-GNOME-Autostart-enabled=true" in text
    assert autostart.is_enabled()
    autostart.set_enabled(False)
    assert not f.exists() and not autostart.is_enabled()


class FakeWinreg:
    HKEY_CURRENT_USER = "HKCU"
    KEY_SET_VALUE = 2
    KEY_READ = 1
    REG_SZ = 1

    def __init__(self):
        self.values = {}

    def OpenKey(self, root, path, reserved=0, access=0):
        assert path == r"Software\Microsoft\Windows\CurrentVersion\Run"
        return self

    def __enter__(self):
        return self

    def __exit__(self, *a):
        return False

    def SetValueEx(self, key, name, reserved, kind, value):
        self.values[name] = value

    def DeleteValue(self, key, name):
        if name not in self.values:
            raise FileNotFoundError
        del self.values[name]

    def QueryValueEx(self, key, name):
        if name not in self.values:
            raise FileNotFoundError
        return self.values[name], 1


def test_autostart_windows_registry(monkeypatch):
    fake = FakeWinreg()
    monkeypatch.setattr(sys, "platform", "win32")
    monkeypatch.setattr(autostart, "_winreg", lambda: fake)
    monkeypatch.setattr(autostart, "launch_command", lambda: [r"C:\Program Files\HabitTracker\HabitTracker.exe"])
    autostart.set_enabled(True)
    assert fake.values == {"KaradagHabitTracker": r'"C:\Program Files\HabitTracker\HabitTracker.exe"'}
    assert autostart.is_enabled()
    autostart.set_enabled(False)
    assert fake.values == {} and not autostart.is_enabled()
    autostart.set_enabled(False)    # already off: no error
