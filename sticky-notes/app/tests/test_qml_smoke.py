from sticky_notes.controller import Notes
from sticky_notes.ui import Ui


def test_qml_loads_without_errors(qtbot, tmp_path):
    notes = Notes(tmp_path / "state.json", "Not")
    notes.newNote(300, 300)
    warnings = []
    ui = Ui(notes, gnome_notice=False, warnings=warnings)
    assert ui.settings is not None
    qtbot.wait(200)
    assert warnings == []
    assert len(ui.windows) == 2
    assert all(w.isVisible() for w in ui.windows.values())


def test_windows_follow_notes(qtbot, tmp_path):
    notes = Notes(tmp_path / "state.json", "Not")
    warnings = []
    ui = Ui(notes, gnome_notice=False, warnings=warnings)
    first = ui.windows[notes.notes[0]]
    notes.newNote(10, 10)
    assert len(ui.windows) == 2
    assert ui.windows[notes.notes[0]] is first      # existing window kept
    notes.remove(notes.notes[0])
    assert len(ui.windows) == 1
    qtbot.wait(50)
    assert warnings == []


def test_window_geometry_restored_and_saved(qtbot, tmp_path):
    notes = Notes(tmp_path / "state.json", "Not")
    notes.notes[0].setGeometry(50, 60, 300, 250)
    ui = Ui(notes, gnome_notice=False, warnings=[])
    w = ui.windows[notes.notes[0]]
    assert (w.width(), w.height()) == (300, 250)
    w.setWidth(320)
    qtbot.waitUntil(lambda: notes.notes[0].geometry.width() == 320)


def test_external_text_reaches_editor(qtbot, tmp_path):
    notes = Notes(tmp_path / "state.json", "Not")
    ui = Ui(notes, gnome_notice=False, warnings=[])
    w = ui.windows[notes.notes[0]]
    notes.notes[0].externalText.emit("dışarıdan")
    notes.notes[0]._st.text = "dışarıdan"
    assert w.property("editorText") == "dışarıdan"


def test_gnome_notice_window(qtbot, tmp_path):
    notes = Notes(tmp_path / "state.json", "Not")
    warnings = []
    ui = Ui(notes, gnome_notice=True, warnings=warnings)
    assert ui.notice is not None and ui.notice.isVisible()
    assert warnings == []
