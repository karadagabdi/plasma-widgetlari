"""Keeping windows stuck to the desktop (filled in per platform)."""
import sys

from PySide6.QtCore import Property, QObject, QRect, Qt, Slot
from PySide6.QtGui import QGuiApplication, QWindow

from ..geometry import fit_to_screens


def window_flags() -> Qt.WindowType:
    flags = Qt.FramelessWindowHint | Qt.Tool
    if sys.platform != "win32":
        flags |= Qt.WindowStaysOnBottomHint
    return flags


def pin(window: QWindow) -> None:
    """Called once a note window is shown."""


def prepare(managed: bool, argv: list[str]) -> bool:
    """False means: another process took over, quit now."""
    return True


def needs_gnome_notice() -> bool:
    return False


def setup_autostart(notes, managed: bool) -> None:
    """Keep the login item in line with the setting (filled in later)."""


class DesktopBridge(QObject):
    """What QML needs from this module."""

    @Property(int, constant=True)
    def windowFlags(self) -> int:
        return int(window_flags().value if hasattr(window_flags(), "value") else window_flags())

    @Slot(QObject)
    def pin(self, window) -> None:
        pin(window)

    @Slot(int, int, int, int, result=QRect)
    def fit(self, x: int, y: int, w: int, h: int) -> QRect:
        screens = [s.availableGeometry() for s in QGuiApplication.screens()]
        r = fit_to_screens((x, y, w, h), [(g.x(), g.y(), g.width(), g.height()) for g in screens])
        return QRect(*r)
