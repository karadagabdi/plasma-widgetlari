import sys

import pytest
from PySide6.QtCore import Qt

from habit_tracker import desktop
from habit_tracker.desktop import win32 as w32


def test_flags_linux(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    f = desktop.window_flags()
    assert f & Qt.WindowStaysOnBottomHint and f & Qt.FramelessWindowHint and f & Qt.Tool


def test_flags_windows(monkeypatch):
    monkeypatch.setattr(sys, "platform", "win32")
    f = desktop.window_flags()
    assert f & Qt.Tool and not (f & Qt.WindowStaysOnBottomHint)


def test_choose_platform_prefers_xwayland(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    env = {"DISPLAY": ":0", "WAYLAND_DISPLAY": "wayland-0"}
    desktop.choose_platform(env)
    assert env["QT_QPA_PLATFORM"] == "xcb;wayland"   # wayland if X11 can't start


def test_choose_platform_respects_user_choice(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    env = {"DISPLAY": ":0", "QT_QPA_PLATFORM": "wayland"}
    desktop.choose_platform(env)
    assert env["QT_QPA_PLATFORM"] == "wayland"


def test_choose_platform_without_x(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    env = {"WAYLAND_DISPLAY": "wayland-0"}
    desktop.choose_platform(env)
    assert "QT_QPA_PLATFORM" not in env


def test_choose_platform_windows_untouched(monkeypatch):
    monkeypatch.setattr(sys, "platform", "win32")
    env = {"DISPLAY": ":0"}
    desktop.choose_platform(env)
    assert "QT_QPA_PLATFORM" not in env


@pytest.mark.parametrize("current,state,expected", [
    ("ubuntu:GNOME", 1, False),     # extension enabled: no notice
    ("ubuntu:GNOME", 2, True),      # disabled
    ("GNOME", None, True),          # not installed / no answer
    ("KDE", None, False),           # not GNOME: never
    ("", None, False),
])
def test_needs_gnome_notice(monkeypatch, current, state, expected):
    monkeypatch.setattr(sys, "platform", "linux")
    monkeypatch.setenv("XDG_CURRENT_DESKTOP", current)
    monkeypatch.setattr(desktop, "gnome_extension_state", lambda uuid: state)
    assert desktop.needs_gnome_notice() is expected


def test_win32_exstyle_toolwindow():
    new = w32.desktop_exstyle(w32.WS_EX_APPWINDOW | 0x100)
    assert new & w32.WS_EX_TOOLWINDOW and not new & w32.WS_EX_APPWINDOW and new & 0x100


def test_win32_windowpos_forced_to_bottom():
    after, flags = w32.keep_bottom(insert_after=0, flags=w32.SWP_NOZORDER | w32.SWP_NOMOVE)
    assert after == w32.HWND_BOTTOM
    assert not flags & w32.SWP_NOZORDER and flags & w32.SWP_NOMOVE


class FakeNotes:
    def __init__(self, fresh, autostart=True):
        from PySide6.QtCore import QObject, Signal

        class S(QObject):
            autostartChanged = Signal()
        self._s = S()
        self.autostartChanged = self._s.autostartChanged
        self.isFresh = fresh
        self.autostart = autostart


def test_windows_first_run_takes_installer_choice(monkeypatch):
    from habit_tracker import autostart
    monkeypatch.setattr(sys, "platform", "win32")
    calls = []
    monkeypatch.setattr(autostart, "is_enabled", lambda: False)
    monkeypatch.setattr(autostart, "set_enabled", calls.append)
    n = FakeNotes(fresh=True)
    desktop.setup_autostart(n)
    assert n.autostart is False and calls == [False]


def test_linux_first_run_enables_autostart(monkeypatch):
    from habit_tracker import autostart
    monkeypatch.setattr(sys, "platform", "linux")
    calls = []
    monkeypatch.setattr(autostart, "set_enabled", calls.append)
    n = FakeNotes(fresh=True)
    desktop.setup_autostart(n)
    assert n.autostart is True and calls == [True]
