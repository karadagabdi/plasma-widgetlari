"""Keeping the habit table stuck to the desktop on each platform.

- Windows: owned by the desktop window and kept at the bottom (win32.py).
- Linux: runs on X11/XWayland so saved positions work everywhere, and asks
  the window manager for below / sticky / no taskbar (x11.py). On GNOME the
  helper extension also undoes "hide all windows" (Super+D).
"""
import os
import re
import subprocess
import sys

from PySide6.QtCore import Property, QObject, QRect, Qt, QTimer, Slot
from PySide6.QtGui import QGuiApplication, QWindow

from .. import APP_SLUG
from ..geometry import fit_to_screens

GNOME_UUID = f"{APP_SLUG}@karadagabdi.github.io"


def window_flags() -> Qt.WindowType:
    if sys.platform == "win32":
        return Qt.FramelessWindowHint | Qt.Tool
    # Not Qt.Tool on Linux: Mutter lifts "utility" windows to the layer of the
    # app's other windows and ignores keep-below. x11.pin() skips the taskbar.
    return Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnBottomHint


def choose_platform(env=os.environ) -> None:
    """Prefer XWayland on Linux: native Wayland lets no app place or pin its windows."""
    if sys.platform.startswith("linux") and env.get("DISPLAY") and "QT_QPA_PLATFORM" not in env:
        env["QT_QPA_PLATFORM"] = "xcb;wayland"   # falls back to Wayland if X11 fails


def glx_works(display=None) -> bool:
    """Does the X server offer a GLX config Qt can draw a window with?

    Asked through libGL directly: when the answer is no, Qt itself aborts the
    whole app ("Could not initialize GLX") as soon as it tries."""
    import ctypes
    import ctypes.util
    try:
        x11 = ctypes.CDLL(ctypes.util.find_library("X11") or "libX11.so.6")
        gl = ctypes.CDLL(ctypes.util.find_library("GL") or "libGL.so.1")
    except OSError:
        return False
    x11.XOpenDisplay.restype = ctypes.c_void_p
    x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
    x11.XDefaultScreen.argtypes = [ctypes.c_void_p]
    x11.XCloseDisplay.argtypes = [ctypes.c_void_p]
    x11.XFree.argtypes = [ctypes.c_void_p]
    gl.glXQueryExtension.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_int), ctypes.POINTER(ctypes.c_int)]
    gl.glXChooseFBConfig.restype = ctypes.POINTER(ctypes.c_void_p)
    gl.glXChooseFBConfig.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.POINTER(ctypes.c_int),
                                     ctypes.POINTER(ctypes.c_int)]
    gl.glXGetVisualFromFBConfig.restype = ctypes.c_void_p
    gl.glXGetVisualFromFBConfig.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    dpy = x11.XOpenDisplay(display.encode() if display else None)
    if not dpy:
        return False
    try:
        dummy = ctypes.c_int()
        if not gl.glXQueryExtension(dpy, ctypes.byref(dummy), ctypes.byref(dummy)):
            return False
        # GLX_DRAWABLE_TYPE=WINDOW, GLX_RENDER_TYPE=RGBA, red/green/blue >= 1
        attrs = (ctypes.c_int * 11)(0x8010, 1, 0x8011, 1, 8, 1, 9, 1, 10, 1, 0)
        count = ctypes.c_int(0)
        configs = gl.glXChooseFBConfig(dpy, x11.XDefaultScreen(dpy), attrs, ctypes.byref(count))
        if not configs:
            return False
        try:
            for i in range(count.value):
                visual = gl.glXGetVisualFromFBConfig(dpy, configs[i])
                if visual:
                    x11.XFree(visual)
                    return True
            return False
        finally:
            x11.XFree(configs)
    finally:
        x11.XCloseDisplay(dpy)


def opengl_works() -> bool:
    """Can Qt Quick draw with OpenGL here? (Not on some VMs and headless X servers.)"""
    if QGuiApplication.platformName() != "xcb":
        return True   # Windows and Wayland pick their own working backend
    return glx_works()


def choose_graphics(env=os.environ, gl_ok=opengl_works) -> None:
    """Call after the QApplication exists: draw in software when OpenGL is missing,
    instead of aborting with "Could not initialize GLX"."""
    if not sys.platform.startswith("linux") or env.get("QT_QUICK_BACKEND"):
        return
    if not gl_ok():
        from PySide6.QtQuick import QQuickWindow, QSGRendererInterface
        QQuickWindow.setGraphicsApi(QSGRendererInterface.GraphicsApi.Software)


def pin(window: QWindow) -> None:
    """Called once the table window is shown."""
    if sys.platform == "win32":
        from . import win32
        win32.pin(int(window.winId()))
    elif QGuiApplication.platformName() == "xcb":
        from . import x11
        wid = int(window.winId())
        x11.pin(wid)
        QTimer.singleShot(300, lambda: x11.pin(wid))   # after the window manager mapped it


def is_gnome() -> bool:
    return "GNOME" in os.environ.get("XDG_CURRENT_DESKTOP", "").upper().split(":")


def system_tool_env(env=None) -> dict:
    """Environment for running system programs (gdbus) from the packaged app:
    without the bundled libraries PyInstaller puts on LD_LIBRARY_PATH."""
    env = dict(os.environ if env is None else env)
    if getattr(sys, "frozen", False):
        orig = env.pop("LD_LIBRARY_PATH_ORIG", None)
        if orig is not None:
            env["LD_LIBRARY_PATH"] = orig
        else:
            env.pop("LD_LIBRARY_PATH", None)
    return env


def parse_extension_state(gdbus_output: str):
    """The 'state' value from `gdbus call ... GetExtensionInfo` output, or None."""
    m = re.search(r"'state': <(\d+)(?:\.\d+)?>", gdbus_output)
    return int(m.group(1)) if m else None


def gnome_extension_state(uuid: str):
    """1 = enabled. None when GNOME Shell does not answer or the extension is missing.

    Asked through gdbus (part of GLib, always there on GNOME): PySide hands back
    the a{sv} answer as an opaque QDBusArgument."""
    cmd = ["gdbus", "call", "--session", "--dest", "org.gnome.Shell",
           "--object-path", "/org/gnome/Shell",
           "--method", "org.gnome.Shell.Extensions.GetExtensionInfo", uuid]
    try:
        out = subprocess.run(cmd, capture_output=True, text=True, timeout=5,
                             env=system_tool_env()).stdout
    except (OSError, subprocess.SubprocessError):
        return None
    state = parse_extension_state(out)
    if state != 1 and sys.stderr:
        print(f"GNOME extension {uuid}: state {state}", file=sys.stderr)
    return state


def needs_gnome_notice() -> bool:
    if sys.platform == "win32" or not is_gnome():
        return False
    return gnome_extension_state(GNOME_UUID) != 1


def setup_autostart(board) -> None:
    from .. import autostart

    if sys.platform == "win32" and board.isFresh:
        # the installer's "start at login" checkbox decides on Windows
        try:
            board.autostart = autostart.is_enabled()
        except OSError:
            pass

    def apply():
        try:
            autostart.set_enabled(board.autostart)
        except OSError:
            pass
    apply()
    board.autostartChanged.connect(apply)


class DesktopBridge(QObject):
    """What QML needs from this module."""

    @Property(int, constant=True)
    def windowFlags(self) -> int:
        f = window_flags()
        return int(getattr(f, "value", f))

    @Slot(QObject)
    def pin(self, window) -> None:
        pin(window)

    @Slot(int, int, int, int, result=QRect)
    def fit(self, x: int, y: int, w: int, h: int) -> QRect:
        screens = [s.availableGeometry() for s in QGuiApplication.screens()]
        r = fit_to_screens((x, y, w, h), [(g.x(), g.y(), g.width(), g.height()) for g in screens])
        return QRect(*r)
