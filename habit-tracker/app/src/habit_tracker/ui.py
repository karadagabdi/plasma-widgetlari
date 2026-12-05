"""Creates the table window and the settings window."""
from pathlib import Path

from PySide6.QtCore import QObject, QUrl, Slot
from PySide6.QtQml import QQmlApplicationEngine, QQmlComponent, QQmlEngine

from . import __version__
from .board import Board
from .desktop import DesktopBridge
from .i18n import LANG, STRINGS

HERE = Path(__file__).resolve().parent


class Ui(QObject):
    def __init__(self, board: Board, gnome_notice: bool, warnings: list | None = None, parent=None):
        super().__init__(parent)
        self._board = board
        self._warnings = warnings
        self.engine = QQmlApplicationEngine(self)
        if warnings is not None:
            self.engine.warnings.connect(lambda ws: warnings.extend(w.toString() for w in ws))
        self.desktop = DesktopBridge(self)
        ctx = self.engine.rootContext()
        ctx.setContextProperty("board", board)
        ctx.setContextProperty("tr", STRINGS[LANG])
        ctx.setContextProperty("desktop", self.desktop)
        ctx.setContextProperty("ui", self)
        ctx.setContextProperty("appVersion", __version__)
        ctx.setContextProperty("iconDir", QUrl.fromLocalFile(str(HERE / "icons") + "/").toString())

        self.engine.load(QUrl.fromLocalFile(str(HERE / "qml" / "Settings.qml")))
        roots = self.engine.rootObjects()
        self.settings = roots[0] if roots else None

        self._board_component = self._component("Board.qml")
        self.window = self._keep(self._board_component.create())
        self._check(self._board_component)

        self.notice = None
        if gnome_notice:
            self._notice_component = self._component("Notice.qml")
            self.notice = self._keep(self._notice_component.create())
            self._check(self._notice_component)

    @staticmethod
    def _keep(obj):
        if obj is not None:
            QQmlEngine.setObjectOwnership(obj, QQmlEngine.CppOwnership)
        return obj

    def _component(self, name: str) -> QQmlComponent:
        c = QQmlComponent(self.engine, QUrl.fromLocalFile(str(HERE / "qml" / name)))
        self._check(c)
        return c

    def _check(self, component: QQmlComponent) -> None:
        if component.isError() and self._warnings is not None:
            self._warnings.extend(e.toString() for e in component.errors())

    @Slot()
    def shutdown(self) -> None:
        if self.window is not None:
            self.window.close()

    @Slot()
    def showSettings(self) -> None:
        if self.settings is not None:
            self.settings.show()
            self.settings.raise_()
            self.settings.requestActivate()

    @Slot(QUrl, result=str)
    def localPath(self, url: QUrl) -> str:
        return url.toLocalFile()

    @Slot(str, result=QUrl)
    def folderUrl(self, path: str) -> QUrl:
        return QUrl.fromLocalFile(path)
