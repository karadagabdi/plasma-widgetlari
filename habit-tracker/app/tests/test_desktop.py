import sys

import pytest
from PySide6.QtCore import Qt

from habit_tracker import desktop
from habit_tracker.desktop import win32 as w32


def test_flags_linux(monkeypatch):
    monkeypatch.setattr(sys, "platform", "linux")
    f = desktop.window_flags()
    assert f & Qt.WindowStaysOnBottomHint and f & Qt.FramelessWindowHint
    # Mutter lifts "utility" (Qt.Tool) windows to the layer of the app's other
    # windows, ignoring keep-below; the taskbar is skipped through EWMH instead
    assert (f & Qt.WindowType_Mask) == Qt.Window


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


@pytest.fixture
def restore_graphics_api():
    from PySide6.QtQuick import QQuickWindow
    api, backend = QQuickWindow.graphicsApi(), QQuickWindow.sceneGraphBackend()
    yield
    QQuickWindow.setGraphicsApi(api)
    QQuickWindow.setSceneGraphBackend(backend)


def test_choose_graphics_falls_back_to_software_without_opengl(qapp, monkeypatch, restore_graphics_api):
    from PySide6.QtQuick import QQuickWindow, QSGRendererInterface
    monkeypatch.setattr(sys, "platform", "linux")
    desktop.choose_graphics(env={}, gl_ok=lambda: False)
    assert QQuickWindow.sceneGraphBackend() == "software"


def test_choose_graphics_keeps_opengl_when_it_works(qapp, monkeypatch, restore_graphics_api):
    from PySide6.QtQuick import QQuickWindow, QSGRendererInterface
    monkeypatch.setattr(sys, "platform", "linux")
    QQuickWindow.setGraphicsApi(QSGRendererInterface.GraphicsApi.OpenGL)
    desktop.choose_graphics(env={}, gl_ok=lambda: True)
    assert QQuickWindow.sceneGraphBackend() != "software"


def test_choose_graphics_respects_user_backend(qapp, monkeypatch, restore_graphics_api):
    from PySide6.QtQuick import QQuickWindow, QSGRendererInterface
    monkeypatch.setattr(sys, "platform", "linux")
    QQuickWindow.setGraphicsApi(QSGRendererInterface.GraphicsApi.OpenGL)
    desktop.choose_graphics(env={"QT_QUICK_BACKEND": "rhi"}, gl_ok=lambda: False)
    assert QQuickWindow.sceneGraphBackend() != "software"


def test_opengl_probe_returns_bool(qapp):
    assert isinstance(desktop.opengl_works(), bool)


def test_glx_check_without_display_is_false():
    assert desktop.glx_works(":4242") is False


def test_opengl_probe_skips_glx_off_xcb(qapp, monkeypatch):
    monkeypatch.setattr(desktop, "glx_works", lambda display=None: pytest.fail("GLX probed"))
    monkeypatch.setattr(desktop.QGuiApplication, "platformName", staticmethod(lambda: "wayland"))
    assert desktop.opengl_works() is True


def test_opengl_probe_uses_glx_on_xcb(qapp, monkeypatch):
    monkeypatch.setattr(desktop, "glx_works", lambda display=None: False)
    monkeypatch.setattr(desktop.QGuiApplication, "platformName", staticmethod(lambda: "xcb"))
    assert desktop.opengl_works() is False


GDBUS_INFO = ("({'uuid': <'habit-tracker@karadagabdi.github.io'>, 'name': <'Habit Tracker'>, "
              "'type': <2.0>, 'state': <1.0>, 'enabled': <true>, 'path': <'/home/u/x'>},)")


@pytest.mark.parametrize("out,expected", [
    (GDBUS_INFO, 1),
    (GDBUS_INFO.replace("'state': <1.0>", "'state': <2.0>"), 2),
    ("(@a{sv} {},)", None),          # extension not installed
    ("", None),
])
def test_parse_extension_state(out, expected):
    assert desktop.parse_extension_state(out) == expected


def test_gnome_extension_state_without_gdbus(monkeypatch):
    def boom(*a, **k):
        raise FileNotFoundError("gdbus")
    monkeypatch.setattr(desktop.subprocess, "run", boom)
    assert desktop.gnome_extension_state("x@y") is None


def test_system_tool_env_restores_library_path_when_frozen(monkeypatch):
    monkeypatch.setattr(sys, "frozen", True, raising=False)
    env = desktop.system_tool_env({"LD_LIBRARY_PATH": "/tmp/_MEI1", "LD_LIBRARY_PATH_ORIG": "/opt/lib", "A": "1"})
    assert env["LD_LIBRARY_PATH"] == "/opt/lib" and env["A"] == "1"


def test_system_tool_env_drops_bundle_path_when_frozen(monkeypatch):
    monkeypatch.setattr(sys, "frozen", True, raising=False)
    env = desktop.system_tool_env({"LD_LIBRARY_PATH": "/tmp/_MEI1"})
    assert "LD_LIBRARY_PATH" not in env


def test_system_tool_env_untouched_from_source(monkeypatch):
    monkeypatch.delattr(sys, "frozen", raising=False)
    assert desktop.system_tool_env({"LD_LIBRARY_PATH": "/x"}) == {"LD_LIBRARY_PATH": "/x"}
