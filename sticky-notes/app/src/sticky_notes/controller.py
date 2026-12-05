"""All open notes, the app settings and state.json."""
from pathlib import Path

from PySide6.QtCore import Property, QObject, QTimer, Signal, Slot

from . import paths, state
from .note import Note
from .state import AppState, NoteState


class Notes(QObject):
    notesChanged = Signal()
    notesDirChanged = Signal()
    autostartChanged = Signal()
    gnomeNoticeShownChanged = Signal()

    def __init__(self, state_path: Path, untitled: str, parent=None):
        super().__init__(parent)
        self._path = Path(state_path)
        self._untitled = untitled
        self._fresh = not self._path.exists()
        self._st: AppState = state.load(self._path)
        self._state_timer = QTimer(self)
        self._state_timer.setSingleShot(True)
        self._state_timer.setInterval(1000)
        self._state_timer.timeout.connect(self.saveNow)
        self._notes: list[Note] = [self._make(n) for n in self._st.notes]
        if not self._notes:
            self._notes.append(self._make(NoteState()))

    # ---- helpers ----------------------------------------------------------
    def folder(self) -> Path:
        return Path(self._st.notes_dir) if self._st.notes_dir else paths.default_notes_dir()

    def _make(self, st: NoteState) -> Note:
        n = Note(st, self.folder(), self._untitled, parent=self)
        n.changed.connect(self._state_timer.start)
        return n

    def _add(self, st: NoteState, text: str = "") -> Note:
        n = self._make(st)
        self._notes.append(n)
        if text:
            n.text = text           # saves into a new file of its own
        self.notesChanged.emit()
        self._state_timer.start()
        return n

    # ---- properties -------------------------------------------------------
    def _get_notes(self) -> list:
        return list(self._notes)

    notes = Property(list, _get_notes, notify=notesChanged)

    def _get_dir(self) -> str:
        return self._st.notes_dir

    def _set_dir(self, value: str) -> None:
        if value == self._st.notes_dir:
            return
        self._st.notes_dir = value
        for n in self._notes:
            n.set_folder(self.folder())
        self.notesDirChanged.emit()
        self.saveNow()

    notesDir = Property(str, _get_dir, _set_dir, notify=notesDirChanged)

    @Property(bool, constant=True)
    def isFresh(self) -> bool:
        """True on the very first run (no state.json yet)."""
        return self._fresh

    @Property(str, notify=notesDirChanged)
    def effectiveNotesDir(self) -> str:
        return str(self.folder())

    def _get_autostart(self) -> bool:
        return self._st.autostart

    def _set_autostart(self, value: bool) -> None:
        if value != self._st.autostart:
            self._st.autostart = value
            self.autostartChanged.emit()
            self._state_timer.start()

    autostart = Property(bool, _get_autostart, _set_autostart, notify=autostartChanged)

    def _get_notice(self) -> bool:
        return self._st.gnome_notice_shown

    def _set_notice(self, value: bool) -> None:
        if value != self._st.gnome_notice_shown:
            self._st.gnome_notice_shown = value
            self.gnomeNoticeShownChanged.emit()
            self._state_timer.start()

    gnomeNoticeShown = Property(bool, _get_notice, _set_notice, notify=gnomeNoticeShownChanged)

    # ---- slots ------------------------------------------------------------
    @Slot(int, int, result=QObject)
    def newNote(self, x: int, y: int) -> Note:
        return self._add(NoteState(x=x, y=y))

    @Slot(QObject, result=QObject)
    def duplicate(self, note: Note) -> Note:
        src = note.state()
        st = NoteState(color=src.color, font_size=src.font_size,
                       x=src.x + 30, y=src.y + 30, w=src.w, h=src.h)
        return self._add(st, src.text)

    @Slot(QObject)
    def remove(self, note: Note) -> None:
        if note not in self._notes:
            return
        g = note.state()
        note.trash()
        self._notes.remove(note)
        if not self._notes:
            self._notes.append(self._make(NoteState(x=g.x, y=g.y, w=g.w, h=g.h, color=g.color)))
        self.notesChanged.emit()
        note.deleteLater()
        self.saveNow()

    @Slot()
    def saveNow(self) -> None:
        self._state_timer.stop()
        for n in self._notes:
            n.flush()
        self._st.notes = [n.state() for n in self._notes]
        try:
            state.save(self._path, self._st)
        except OSError:
            self._state_timer.start()
