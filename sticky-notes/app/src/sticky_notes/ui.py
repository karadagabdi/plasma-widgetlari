"""Creates one desktop window per note, plus the settings window."""
from pathlib import Path

from PySide6.QtCore import QObject, QUrl, Slot
from PySide6.QtQml import QQmlApplicationEngine, QQmlComponent, QQmlEngine

from . import __version__
from .controller import Notes
from .desktop import DesktopBridge
from .i18n import LANG, STRINGS

HERE = Path(__file__).resolve().parent


class Ui(QObject):
    def __init__(self, notes: Notes, gnome_notice: bool, warnings: list | None = None, parent=None):
        super().__init__(parent)
        self._notes = notes
        self._warnings = warnings
        self.engine = QQmlApplicationEngine(self)
        if warnings is not None:
            self.engine.warnings.connect(lambda ws: warnings.extend(w.toString() for w in ws))
        self.desktop = DesktopBridge(self)
        ctx = self.engine.rootContext()
        ctx.setContextProperty("notes", notes)
        ctx.setContextProperty("tr", STRINGS[LANG])
        ctx.setContextProperty("desktop", self.desktop)
        ctx.setContextProperty("ui", self)
        ctx.setContextProperty("appVersion", __version__)
        ctx.setContextProperty("iconDir", QUrl.fromLocalFile(str(HERE / "icons") + "/").toString())

        self.engine.load(QUrl.fromLocalFile(str(HERE / "qml" / "Settings.qml")))
        roots = self.engine.rootObjects()
        self.settings = roots[0] if roots else None

        self._note_component = self._component("Note.qml")
        self.windows: dict = {}
        notes.notesChanged.connect(self.sync)
        self.sync()

        self.notice = None
        if gnome_notice:
            self._notice_component = self._component("Notice.qml")
            self.notice = self._keep(self._notice_component.create())
            self._check(self._notice_component)

    def _component(self, name: str) -> QQmlComponent:
        c = QQmlComponent(self.engine, QUrl.fromLocalFile(str(HERE / "qml" / name)))
        self._check(c)
        return c

    @staticmethod
    def _keep(obj):
        if obj is not None:
            QQmlEngine.setObjectOwnership(obj, QQmlEngine.CppOwnership)
        return obj

    def _check(self, component: QQmlComponent) -> None:
        if component.isError() and self._warnings is not None:
            self._warnings.extend(e.toString() for e in component.errors())

    @Slot()
    def sync(self) -> None:
        current = list(self._notes.notes)
        for note in list(self.windows):
            if note not in current:
                w = self.windows.pop(note)
                w.close()
                w.deleteLater()
        for note in current:
            if note not in self.windows:
                w = self._note_component.createWithInitialProperties({"note": note})
                self._check(self._note_component)
                if w is not None:
                    self.windows[note] = self._keep(w)

    @Slot()
    def shutdown(self) -> None:
        for w in self.windows.values():
            w.close()
        self.windows.clear()

    @Slot()
    def showSettings(self) -> None:
        if self.settings is not None:
            self.settings.show()
            self.settings.raise_()
            self.settings.requestActivate()

    @Slot(QUrl, result=str)
    def localPath(self, url: QUrl) -> str:
        return url.toLocalFile()

    @Slot(result=QUrl)
    def notesFolderUrl(self) -> QUrl:
        return QUrl.fromLocalFile(self._notes.effectiveNotesDir)
