from datetime import date

from habit_tracker.board import Board
from habit_tracker.ui import Ui


def mk(tmp_path):
    f = tmp_path / "habits"
    f.mkdir(exist_ok=True)
    b = Board(tmp_path / "state.json", lambda: date(2026, 12, 3), lang="tr")
    b.habitDir = str(f)
    return b


def test_board_window_loads(qtbot, tmp_path):
    b = mk(tmp_path)
    b.addHabit("Kitap")
    warnings = []
    ui = Ui(b, gnome_notice=False, warnings=warnings)
    assert ui.window is not None and ui.window.isVisible()
    assert ui.settings is not None
    qtbot.wait(100)
    assert warnings == []


def test_edit_mode_and_empty_and_error_states(qtbot, tmp_path):
    b = mk(tmp_path)
    warnings = []
    ui = Ui(b, gnome_notice=False, warnings=warnings)
    b.editing = True
    b.addHabit("A")
    b.addDay()
    qtbot.wait(50)
    b.editing = False
    bad = tmp_path / "dosya"
    bad.write_text("")
    b.habitDir = str(bad)
    qtbot.wait(50)
    assert b.error != ""
    assert warnings == []


def test_geometry_restored_and_saved(qtbot, tmp_path):
    b = mk(tmp_path)
    b.setGeometry(40, 50, 600, 320)
    ui = Ui(b, gnome_notice=False, warnings=[])
    assert (ui.window.width(), ui.window.height()) == (600, 320)
    ui.window.setWidth(640)
    qtbot.waitUntil(lambda: b.geometry.width() == 640)


def test_gnome_notice(qtbot, tmp_path):
    warnings = []
    ui = Ui(mk(tmp_path), gnome_notice=True, warnings=warnings)
    assert ui.notice is not None and ui.notice.isVisible()
    assert warnings == []
