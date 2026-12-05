"""Entry point: habit-tracker [--version]"""
import sys

from PySide6.QtGui import QIcon
from PySide6.QtQuickControls2 import QQuickStyle
from PySide6.QtWidgets import QApplication

from . import APP_ID, APP_SLUG, __version__, desktop, paths
from .board import Board
from .i18n import LANG, t
from .single_instance import SingleInstance, instance_key
from .tray import ICON, make_tray
from .ui import Ui


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if "--version" in args:
        print(__version__)
        return 0
    desktop.choose_platform()

    QQuickStyle.setStyle("Basic")
    app = QApplication([sys.argv[0]])
    desktop.choose_graphics()
    app.setApplicationName(APP_SLUG)
    app.setOrganizationName("karadag")
    app.setApplicationDisplayName(t("appName"))
    app.setApplicationVersion(__version__)
    app.setDesktopFileName(APP_ID)
    app.setWindowIcon(QIcon(str(ICON)))
    app.setQuitOnLastWindowClosed(False)

    single = SingleInstance(instance_key(APP_ID))
    if not single.is_primary():
        single.send(["show"])    # one table only: the running copy already shows it
        return 0

    board = Board(paths.config_dir() / "state.json", lang=LANG)
    ui = Ui(board, gnome_notice=desktop.needs_gnome_notice() and not board.gnomeNoticeShown)
    tray = make_tray(app, board, ui)  # noqa: F841  (kept alive)
    desktop.setup_autostart(board)
    app.aboutToQuit.connect(board.saveNow)
    app.aboutToQuit.connect(ui.shutdown)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
