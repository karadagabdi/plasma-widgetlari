"""Tray icon where the desktop has a tray; everything is also on the table."""
from pathlib import Path

from PySide6.QtGui import QAction, QIcon
from PySide6.QtWidgets import QApplication, QMenu, QSystemTrayIcon

from .i18n import t

ICON = Path(__file__).resolve().parent / "icons" / "app.svg"


def make_tray(app: QApplication, board, ui) -> QSystemTrayIcon | None:
    if not QSystemTrayIcon.isSystemTrayAvailable():
        return None
    tray = QSystemTrayIcon(QIcon(str(ICON)), app)
    tray.setToolTip(t("appName"))
    menu = QMenu()
    menu.addAction(t("settings"), ui.showSettings)
    auto = QAction(t("startAtLogin"), menu, checkable=True)
    auto.setChecked(board.autostart)
    auto.toggled.connect(lambda on: setattr(board, "autostart", on))
    board.settingsChanged.connect(lambda: auto.setChecked(board.autostart))
    menu.addAction(auto)
    menu.addSeparator()
    menu.addAction(t("quit"), app.quit)
    tray.setContextMenu(menu)
    tray._menu = menu
    tray.show()
    return tray
