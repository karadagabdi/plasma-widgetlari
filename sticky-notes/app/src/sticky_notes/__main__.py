"""Entry point: sticky-notes [--gnome-managed]"""
import sys

from PySide6.QtGui import QIcon
from PySide6.QtQuickControls2 import QQuickStyle
from PySide6.QtWidgets import QApplication

from . import APP_ID, APP_SLUG, __version__, desktop, paths
from .controller import Notes
from .i18n import t
from .single_instance import SingleInstance, instance_key
from .tray import ICON, make_tray, new_note_near_last
from .ui import Ui


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if "--version" in args:
        print(__version__)
        return 0
    managed = "--gnome-managed" in args

    QQuickStyle.setStyle("Basic")
    app = QApplication([sys.argv[0]])
    app.setApplicationName(APP_SLUG)
    app.setOrganizationName("karadag")
    app.setApplicationDisplayName(t("appName"))
    app.setApplicationVersion(__version__)
    app.setDesktopFileName(APP_ID)
    app.setWindowIcon(QIcon(str(ICON)))
    app.setQuitOnLastWindowClosed(False)

    single = SingleInstance(instance_key(APP_ID))
    if not single.is_primary():
        single.send(["new"])
        return 0
    if not desktop.prepare(managed, args):
        return 0

    notes = Notes(paths.config_dir() / "state.json", t("untitled"))
    ui = Ui(notes, gnome_notice=desktop.needs_gnome_notice() and not notes.gnomeNoticeShown)
    tray = make_tray(app, notes, ui)  # noqa: F841  (kept alive)
    single.received.connect(lambda a: "new" in a and new_note_near_last(notes))
    desktop.setup_autostart(notes, managed)
    app.aboutToQuit.connect(notes.saveNow)
    app.aboutToQuit.connect(ui.shutdown)
    return app.exec()


if __name__ == "__main__":
    sys.exit(main())
