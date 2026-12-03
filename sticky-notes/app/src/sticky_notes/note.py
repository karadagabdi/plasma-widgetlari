"""One sticky note and its two-way sync with a Markdown file."""
from dataclasses import replace
from pathlib import Path

from PySide6.QtCore import Property, QObject, QRect, QTimer, Signal, Slot

from .files import name_for, read_text, trash_file, unique_path, write_text
from .state import NoteState

FONT_MIN, FONT_MAX = 8, 48


class Note(QObject):
    textChanged = Signal()
    colorChanged = Signal()
    fontSizeChanged = Signal()
    fileNameChanged = Signal()
    errorChanged = Signal()
    geometryChanged = Signal()
    externalText = Signal(str)   # text that came from the file
    changed = Signal()           # something worth saving in state.json

    def __init__(self, st: NoteState, folder: Path, untitled: str,
                 save_delay_ms: int = 600, poll_ms: int = 2000, parent=None):
        super().__init__(parent)
        self._st = replace(st)
        self._folder = Path(folder)
        self._untitled = untitled
        self._dirty = False
        self._mtime = 0.0
        self._error = ""
        self._save_timer = QTimer(self)
        self._save_timer.setSingleShot(True)
        self._save_timer.setInterval(save_delay_ms)
        self._save_timer.timeout.connect(self._save)
        self._poll_timer = QTimer(self)
        self._poll_timer.setInterval(poll_ms)
        self._poll_timer.timeout.connect(self._poll)
        self._poll_timer.start()
        if self._st.file:
            r = self._read()
            if r is not None:
                self._mtime = r[1]
                if r[0] != self._st.text:
                    self._st.text = r[0]
        elif self._st.text.strip():
            # text that never reached a file (e.g. folder was unreachable)
            self._dirty = True
            self._save_timer.start()

    # ---- properties -------------------------------------------------------
    def _get_text(self) -> str:
        return self._st.text

    def _set_text(self, value: str) -> None:
        if value == self._st.text:
            return
        self._st.text = value
        self._dirty = True
        self._save_timer.start()
        self.textChanged.emit()
        self.changed.emit()

    text = Property(str, _get_text, _set_text, notify=textChanged)

    def _get_color(self) -> str:
        return self._st.color

    def _set_color(self, value: str) -> None:
        if value != self._st.color:
            self._st.color = value
            self.colorChanged.emit()
            self.changed.emit()

    color = Property(str, _get_color, _set_color, notify=colorChanged)

    def _get_font(self) -> int:
        return self._st.font_size

    def _set_font(self, value: int) -> None:
        value = max(FONT_MIN, min(FONT_MAX, int(value)))
        if value != self._st.font_size:
            self._st.font_size = value
            self.fontSizeChanged.emit()
            self.changed.emit()

    fontSize = Property(int, _get_font, _set_font, notify=fontSizeChanged)

    def _get_file(self) -> str:
        return self._st.file

    fileName = Property(str, _get_file, notify=fileNameChanged)

    def _get_error(self) -> str:
        return self._error

    error = Property(str, _get_error, notify=errorChanged)

    def _get_geometry(self) -> QRect:
        return QRect(self._st.x, self._st.y, self._st.w, self._st.h)

    geometry = Property(QRect, _get_geometry, notify=geometryChanged)

    @Property(str, constant=True)
    def noteId(self) -> str:
        return self._st.id

    @Slot(int, int, int, int)
    def setGeometry(self, x: int, y: int, w: int, h: int) -> None:
        if (x, y, w, h) != (self._st.x, self._st.y, self._st.w, self._st.h):
            self._st.x, self._st.y, self._st.w, self._st.h = x, y, w, h
            self.geometryChanged.emit()
            self.changed.emit()

    # ---- file sync --------------------------------------------------------
    def _path(self) -> Path | None:
        return self._folder / self._st.file if self._st.file else None

    def _set_error(self, msg: str) -> None:
        if msg != self._error:
            self._error = msg
            self.errorChanged.emit()

    def _set_file(self, name: str) -> None:
        if name != self._st.file:
            self._st.file = name
            self.fileNameChanged.emit()
            self.changed.emit()

    def _read(self):
        try:
            r = read_text(self._path())
            self._set_error("")
            return r
        except OSError as e:
            self._set_error(str(e))
            return None

    def _write_new(self, folder: Path) -> None:
        folder.mkdir(parents=True, exist_ok=True)
        path = unique_path(folder, name_for(self._st.text, self._untitled))
        self._mtime = write_text(path, self._st.text)
        self._set_file(path.name)

    def _save(self) -> None:
        self._save_timer.stop()
        if not self._dirty:
            return
        path = self._path()
        try:
            if path is not None and path.exists():
                self._mtime = write_text(path, self._st.text)
            elif self._st.text.strip():
                self._write_new(self._folder)
            self._dirty = False
            self._set_error("")
        except OSError as e:
            self._set_error(str(e))

    def _poll(self) -> None:
        if self._dirty:
            if self._error and not self._save_timer.isActive():
                self._save()
            return
        if not self._st.file:
            return
        r = self._read()
        if r is None or r[1] == self._mtime:
            return
        self._mtime = r[1]
        if r[0] != self._st.text:
            self._st.text = r[0]
            self.textChanged.emit()
            self.externalText.emit(r[0])
            self.changed.emit()

    # ---- public -----------------------------------------------------------
    def set_folder(self, folder: Path) -> None:
        self.flush()
        self._folder = Path(folder)
        self._mtime = 0.0
        if not self._st.text.strip():
            self._set_file("")
            return
        try:
            self._write_new(self._folder)
            self._set_error("")
        except OSError as e:
            self._set_file("")
            self._dirty = True
            self._set_error(str(e))

    @Slot()
    def flush(self) -> None:
        self._save()

    def trash(self) -> None:
        self._save_timer.stop()
        self._poll_timer.stop()
        path = self._path()
        if path is not None:
            try:
                trash_file(path)
            except OSError as e:
                self._set_error(str(e))

    def state(self) -> NoteState:
        return replace(self._st)
