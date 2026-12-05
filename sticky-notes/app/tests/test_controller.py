from sticky_notes import paths
from sticky_notes.controller import Notes
from sticky_notes.state import AppState, NoteState, load, save


def mk(tmp_path, st: AppState | None = None):
    sp = tmp_path / "state.json"
    if st is not None:
        save(sp, st)
    ns = Notes(sp, "Not")
    for n in ns.notes:
        n._save_timer.setInterval(10)
    return ns


def test_starts_with_one_empty_note(qtbot, tmp_path):
    ns = mk(tmp_path)
    assert len(ns.notes) == 1 and ns.notes[0].text == ""


def test_default_folder_used(qtbot, tmp_path):
    ns = mk(tmp_path)
    ns.notes[0].text = "Varsayılan"
    ns.notes[0].flush()
    assert (paths.default_notes_dir() / "Varsayılan.md").exists()


def test_new_note_at_position(qtbot, tmp_path):
    ns = mk(tmp_path)
    n = ns.newNote(300, 400)
    assert len(ns.notes) == 2
    assert (n.geometry.x(), n.geometry.y()) == (300, 400)


def test_duplicate_copies_and_offsets(qtbot, tmp_path):
    folder = tmp_path / "n"
    ns = mk(tmp_path, AppState(notes_dir=str(folder),
                              notes=[NoteState(id="a", text="Kopya", color="blue", font_size=20, x=10, y=20)]))
    src = ns.notes[0]
    src.flush()
    d = ns.duplicate(src)
    d.flush()
    assert (d.text, d.color, d.fontSize) == ("Kopya", "blue", 20)
    assert (d.geometry.x(), d.geometry.y()) == (40, 50)
    assert d.noteId != src.noteId
    assert d.fileName == "Kopya (2).md"
    assert (folder / "Kopya (2).md").read_text("utf-8") == "Kopya"


def test_remove_last_leaves_empty_note(qtbot, tmp_path, monkeypatch):
    import sticky_notes.note as note_mod
    gone = []
    monkeypatch.setattr(note_mod, "trash_file", lambda p: gone.append(p.name))
    ns = mk(tmp_path)
    ns.notes[0].text = "Son"
    ns.notes[0].flush()
    old = ns.notes[0]
    ns.remove(old)
    assert len(ns.notes) == 1
    assert ns.notes[0] is not old and ns.notes[0].text == ""
    assert gone == ["Son.md"]


def test_remove_one_of_two(qtbot, tmp_path):
    ns = mk(tmp_path)
    second = ns.newNote(0, 0)
    ns.remove(ns.notes[0])
    assert ns.notes == [second]


def test_state_persists_across_restart(qtbot, tmp_path):
    ns = mk(tmp_path)
    ns.notes[0].text = "Bir"
    ns.notes[0].color = "pink"
    ns.notes[0].setGeometry(11, 22, 333, 244)
    n2 = ns.newNote(5, 6)
    n2.text = "İki"
    ns.saveNow()
    again = mk(tmp_path)
    got = [(n.text, n.color, n.geometry.x(), n.geometry.y(), n.fileName) for n in again.notes]
    assert got == [("Bir", "pink", 11, 22, "Bir.md"), ("İki", "yellow", 5, 6, "İki.md")]


def test_state_saved_after_change(qtbot, tmp_path):
    ns = mk(tmp_path)
    ns._state_timer.setInterval(20)
    ns.notes[0].color = "green"
    qtbot.waitUntil(lambda: [n.color for n in load(tmp_path / "state.json").notes] == ["green"])


def test_change_notes_dir_moves_open_notes(qtbot, tmp_path):
    ns = mk(tmp_path)
    ns.notes[0].text = "Taşınan"
    ns.newNote(0, 0)  # empty note: no file
    ns.saveNow()
    new = tmp_path / "Obsidian" / "Notlar"
    new.mkdir(parents=True)
    ns.notesDir = str(new)
    assert sorted(p.name for p in new.iterdir()) == ["Taşınan.md"]
    assert load(tmp_path / "state.json").notes_dir == str(new)


def test_autostart_and_notice_persist(qtbot, tmp_path):
    ns = mk(tmp_path)
    ns.autostart = False
    ns.gnomeNoticeShown = True
    ns.saveNow()
    st = load(tmp_path / "state.json")
    assert st.autostart is False and st.gnome_notice_shown is True


def test_is_fresh_only_without_state(qtbot, tmp_path):
    ns = mk(tmp_path)
    assert ns.isFresh
    ns.saveNow()
    assert not mk(tmp_path).isFresh
