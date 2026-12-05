"""The habit table: habits × days, settings and state.json."""
from datetime import date, timedelta
from pathlib import Path
from typing import Callable

from PySide6.QtCore import Property, QObject, QRect, QTimer, Signal, Slot

from . import habits, paths, state
from .dates import days, range_title, weekday_short

MAX_DAYS = 31


class Board(QObject):
    habitsChanged = Signal()
    daysChanged = Signal()
    settingsChanged = Signal()
    errorChanged = Signal()
    editingChanged = Signal()
    geometryChanged = Signal()

    def __init__(self, state_path: Path, today: Callable[[], date] = date.today, lang: str = "en",
                 poll_ms: int = 5000, mirror_delay_ms: int = 400, parent=None):
        super().__init__(parent)
        self._path = Path(state_path)
        self._fresh = not self._path.exists()
        self._st = state.load(self._path)
        self._today = today
        self._lang = lang
        self._habits: list[dict] = []
        self._error = ""
        self._editing = False
        self._last_today = today()

        self._state_timer = self._timer(1000, self.saveNow, single=True)
        self._mirror_timer = self._timer(mirror_delay_ms, self._mirror, single=True)
        self._poll_timer = self._timer(poll_ms, self._poll)
        self._poll_timer.start()

        self.daysChanged.connect(self._mirror_timer.start)
        self.refresh()
        if self._st.obsidian_table:
            self._mirror_timer.start()

    def _timer(self, ms: int, slot, single: bool = False) -> QTimer:
        t = QTimer(self)
        t.setInterval(ms)
        t.setSingleShot(single)
        t.timeout.connect(slot)
        return t

    def _changed(self) -> None:
        self.settingsChanged.emit()
        self._state_timer.start()

    # ---- dates ------------------------------------------------------------
    def _dates(self) -> list[date]:
        start = date.fromisoformat(self._st.start_date) if self._st.start_date else None
        return days(start, self._st.day_count, self._today())

    @Property(list, notify=daysChanged)
    def days(self) -> list[str]:
        return [d.isoformat() for d in self._dates()]

    @Property(list, notify=daysChanged)
    def columns(self) -> list[dict]:
        today = self._today()
        return [{"iso": d.isoformat(), "weekday": weekday_short(d, self._lang), "day": d.day,
                 "today": d == today} for d in self._dates()]

    @Property(str, notify=daysChanged)
    def title(self) -> str:
        d = self._dates()
        return range_title(d[0], d[-1], self._lang)

    def _set_start(self, value: str) -> None:
        if value != self._st.start_date:
            self._st.start_date = value
            self._days_changed()

    def _days_changed(self) -> None:
        self.daysChanged.emit()
        self._rebuild()
        self._state_timer.start()

    @Slot(int)
    def shift(self, periods: int) -> None:
        first = self._dates()[0] + timedelta(days=periods * self._st.day_count)
        self._set_start(first.isoformat())

    @Slot()
    def thisWeek(self) -> None:
        self._set_start("")

    def _get_count(self) -> int:
        return self._st.day_count

    def _set_count(self, n: int) -> None:
        n = max(1, min(MAX_DAYS, int(n)))
        if n != self._st.day_count:
            self._st.day_count = n
            self._days_changed()
            self.settingsChanged.emit()

    dayCount = Property(int, _get_count, _set_count, notify=settingsChanged)

    @Slot()
    def addDay(self) -> None:
        self._set_count(self._st.day_count + 1)

    @Slot()
    def removeDay(self) -> None:
        self._set_count(self._st.day_count - 1)

    # ---- habits -----------------------------------------------------------
    def folder(self) -> Path:
        return Path(self._st.habit_dir) if self._st.habit_dir else paths.default_habits_dir()

    def _set_error(self, msg: str) -> None:
        if msg != self._error:
            self._error = msg
            self.errorChanged.emit()

    @Property(str, notify=errorChanged)
    def error(self) -> str:
        return self._error

    @Slot()
    def refresh(self) -> None:
        try:
            self._list = habits.list_habits(self.folder())
            self._set_error("")
        except OSError as e:
            self._list = []
            self._set_error(str(e))
        self._rebuild()

    def _rebuild(self) -> None:
        iso = self.days
        new = [{"file": str(h.file), "title": h.title, "done": [d in h.entries for d in iso]}
               for h in self._list]
        if new != self._habits:
            self._habits = new
            self.habitsChanged.emit()

    @Property(list, notify=habitsChanged)
    def habits(self) -> list[dict]:
        return self._habits

    def _poll(self) -> None:
        today = self._today()
        if today != self._last_today:       # midnight: "today" and "this week" move on
            self._last_today = today
            self.daysChanged.emit()
        self.refresh()

    def _do(self, fn, *args) -> None:
        try:
            fn(*args)
            self._set_error("")
        except OSError as e:
            self._set_error(str(e))
        self.refresh()

    @Slot(str, str)
    def toggle(self, file: str, iso: str) -> None:
        self._do(habits.toggle, Path(file), iso)

    @Slot(str)
    def addHabit(self, title: str) -> None:
        if title.strip():
            self._do(habits.add, self.folder(), title)

    @Slot(str, str)
    def renameHabit(self, file: str, title: str) -> None:
        if title.strip():
            self._do(habits.rename, Path(file), title)

    @Slot(str)
    def deleteHabit(self, file: str) -> None:
        self._do(habits.delete, Path(file))

    # ---- Obsidian table ---------------------------------------------------
    def _mirror(self) -> None:
        if not self._st.obsidian_table:
            return
        d = self._dates()
        try:
            habits.mirror(Path(self._st.obsidian_table), self.folder(), d[0].isoformat(),
                          d[-1].isoformat(), self._st.color, range_title(d[0], d[-1], self._lang))
        except (OSError, ValueError):
            pass   # the table is optional; a broken or missing file must not stop the app

    # ---- settings ---------------------------------------------------------
    def _get_dir(self) -> str:
        return self._st.habit_dir

    def _set_dir(self, value: str) -> None:
        if value != self._st.habit_dir:
            self._st.habit_dir = value
            self._changed()
            self.refresh()
            self._mirror_timer.start()

    habitDir = Property(str, _get_dir, _set_dir, notify=settingsChanged)

    @Property(str, notify=settingsChanged)
    def effectiveHabitDir(self) -> str:
        return str(self.folder())

    def _get_table(self) -> str:
        return self._st.obsidian_table

    def _set_table(self, value: str) -> None:
        if value != self._st.obsidian_table:
            self._st.obsidian_table = value
            self._changed()
            self._mirror_timer.start()

    obsidianTable = Property(str, _get_table, _set_table, notify=settingsChanged)

    def _get_color(self) -> str:
        return self._st.color

    def _set_color(self, value: str) -> None:
        if value != self._st.color:
            self._st.color = value
            self._changed()
            self._mirror_timer.start()

    color = Property(str, _get_color, _set_color, notify=settingsChanged)

    def _get_autostart(self) -> bool:
        return self._st.autostart

    def _set_autostart(self, value: bool) -> None:
        if value != self._st.autostart:
            self._st.autostart = value
            self._changed()

    autostartChanged = settingsChanged
    autostart = Property(bool, _get_autostart, _set_autostart, notify=settingsChanged)

    def _get_notice(self) -> bool:
        return self._st.gnome_notice_shown

    def _set_notice(self, value: bool) -> None:
        if value != self._st.gnome_notice_shown:
            self._st.gnome_notice_shown = value
            self._changed()

    gnomeNoticeShown = Property(bool, _get_notice, _set_notice, notify=settingsChanged)

    @Property(bool, constant=True)
    def isFresh(self) -> bool:
        return self._fresh

    def _get_editing(self) -> bool:
        return self._editing

    def _set_editing(self, value: bool) -> None:
        if value != self._editing:
            self._editing = value
            self.editingChanged.emit()

    editing = Property(bool, _get_editing, _set_editing, notify=editingChanged)

    @Property(QRect, notify=geometryChanged)
    def geometry(self) -> QRect:
        return QRect(self._st.x, self._st.y, self._st.w, self._st.h)

    @Slot(int, int, int, int)
    def setGeometry(self, x: int, y: int, w: int, h: int) -> None:
        if (x, y, w, h) != (self._st.x, self._st.y, self._st.w, self._st.h):
            self._st.x, self._st.y, self._st.w, self._st.h = x, y, w, h
            self.geometryChanged.emit()
            self._state_timer.start()

    @Slot()
    def saveNow(self) -> None:
        self._state_timer.stop()
        try:
            state.save(self._path, self._st)
        except OSError:
            self._state_timer.start()
