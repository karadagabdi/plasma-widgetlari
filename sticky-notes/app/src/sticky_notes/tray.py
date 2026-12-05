"""Tray icon where the desktop has a tray; everything is also on the notes."""
from pathlib import Path

from PySide6.QtGui import QAction, QIcon
from PySide6.QtWidgets import QApplication, QMenu, QSystemTrayIcon

from .i18n import t

ICON = Path(__file__).resolve().parent / "icons" / "app.svg"


def make_tray(app: QApplication, notes, ui) -> QSystemTrayIcon | None:
    if not QSystemTrayIcon.isSystemTrayAvailable():
        return None
    tray = QSystemTrayIcon(QIcon(str(ICON)), app)
    tray.setToolTip(t("appName"))
    menu = QMenu()
    menu.addAction(t("newNote"), lambda: new_note_near_last(notes))
    menu.addAction(t("settings"), ui.showSettings)
    auto = QAction(t("startAtLogin"), menu, checkable=True)
    auto.setChecked(notes.autostart)
    auto.toggled.connect(lambda on: setattr(notes, "autostart", on))
    notes.autostartChanged.connect(lambda: auto.setChecked(notes.autostart))
    menu.addAction(auto)
    menu.addSeparator()
    menu.addAction(t("quit"), app.quit)
    tray.setContextMenu(menu)
    tray._menu = menu          # keep it alive
    tray.show()
    return tray


def new_note_near_last(notes):
    if notes.notes:
        g = notes.notes[-1].geometry
        return notes.newNote(g.x() + 30, g.y() + 30)
    return notes.newNote(200, 200)
