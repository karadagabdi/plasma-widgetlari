import os
import time

from sticky_notes.note import Note
from sticky_notes.state import NoteState

SAVE, POLL = 30, 40


def mk(folder, **kw):
    return Note(NoteState(**kw), folder, "Not", save_delay_ms=SAVE, poll_ms=POLL)


def bump(path, text):
    """Write as an outside program would, with a clearly newer mtime."""
    path.write_text(text, "utf-8")
    t = time.time() + 5
    os.utime(path, (t, t))


def test_first_text_creates_named_file(qtbot, tmp_path):
    n = mk(tmp_path)
    n.text = "Hijyen\nsabun"
    qtbot.waitUntil(lambda: (tmp_path / "Hijyen.md").exists())
    assert n.fileName == "Hijyen.md"
    assert (tmp_path / "Hijyen.md").read_text("utf-8") == "Hijyen\nsabun"


def test_blank_note_creates_no_file(qtbot, tmp_path):
    n = mk(tmp_path)
    n.text = "   "
    qtbot.wait(150)
    assert list(tmp_path.iterdir()) == []
    assert n.fileName == ""


def test_edit_rewrites_same_file(qtbot, tmp_path):
    n = mk(tmp_path)
    n.text = "Bir"
    qtbot.waitUntil(lambda: n.fileName == "Bir.md")
    n.text = "İki\nyeni"
    qtbot.waitUntil(lambda: (tmp_path / "Bir.md").read_text("utf-8") == "İki\nyeni")
    assert sorted(p.name for p in tmp_path.iterdir()) == ["Bir.md"]


def test_external_change_arrives(qtbot, tmp_path):
    (tmp_path / "A.md").write_text("eski", "utf-8")
    n = mk(tmp_path, text="eski", file="A.md")
    with qtbot.waitSignal(n.externalText, timeout=2000) as sig:
        bump(tmp_path / "A.md", "Obsidian'dan")
    assert sig.args == ["Obsidian'dan"]
    assert n.text == "Obsidian'dan"


def test_own_save_is_not_external(qtbot, tmp_path):
    n = mk(tmp_path)
    got = []
    n.externalText.connect(got.append)
    n.text = "Kendi"
    qtbot.waitUntil(lambda: n.fileName != "")
    qtbot.wait(POLL * 4)
    assert got == []


def test_dirty_local_wins(qtbot, tmp_path):
    (tmp_path / "A.md").write_text("eski", "utf-8")
    n = mk(tmp_path, text="eski", file="A.md")
    n._save_timer.setInterval(400)
    n.text = "yerel"
    bump(tmp_path / "A.md", "dış")
    qtbot.wait(POLL * 3)
    assert n.text == "yerel"
    qtbot.waitUntil(lambda: (tmp_path / "A.md").read_text("utf-8") == "yerel", timeout=2000)


def test_missing_file_recreated_on_edit(qtbot, tmp_path):
    n = mk(tmp_path)
    n.text = "Kalıcı"
    qtbot.waitUntil(lambda: n.fileName == "Kalıcı.md")
    (tmp_path / "Kalıcı.md").unlink()
    qtbot.wait(POLL * 3)
    assert n.text == "Kalıcı"
    n.text = "Kalıcı\n2"
    qtbot.waitUntil(lambda: (tmp_path / "Kalıcı.md").exists())
    assert (tmp_path / "Kalıcı.md").read_text("utf-8") == "Kalıcı\n2"


def test_unwritable_folder_sets_error_keeps_text(qtbot, tmp_path):
    f = tmp_path / "dosya"
    f.write_text("")
    n = mk(f)
    n.text = "x"
    qtbot.waitUntil(lambda: n.error != "")
    assert n.text == "x"
    assert n.fileName == ""


def test_error_clears_after_success(qtbot, tmp_path):
    folder = tmp_path / "yok"
    folder.write_text("")
    n = mk(folder)
    n.text = "x"
    qtbot.waitUntil(lambda: n.error != "")
    folder.unlink()
    folder.mkdir()
    n.text = "xy"
    qtbot.waitUntil(lambda: n.error == "" and n.fileName == "xy.md")


def test_set_folder_copies_to_new_folder(qtbot, tmp_path):
    a, b = tmp_path / "a", tmp_path / "b"
    a.mkdir(); b.mkdir()
    n = mk(a)
    n.text = "Taşı"
    qtbot.waitUntil(lambda: n.fileName == "Taşı.md")
    n.set_folder(b)
    assert (a / "Taşı.md").read_text("utf-8") == "Taşı"
    assert (b / "Taşı.md").read_text("utf-8") == "Taşı"
    assert n.fileName == "Taşı.md"


def test_set_folder_blank_note_creates_nothing(qtbot, tmp_path):
    b = tmp_path / "b"
    b.mkdir()
    n = mk(tmp_path)
    n.set_folder(b)
    assert list(b.iterdir()) == []


def test_font_size_clamped(qtbot, tmp_path):
    n = mk(tmp_path)
    n.fontSize = 100
    assert n.fontSize == 48
    n.fontSize = 2
    assert n.fontSize == 8


def test_state_reflects_changes(qtbot, tmp_path):
    n = mk(tmp_path, id="abc")
    n.color = "pink"
    n.text = "S"
    n.flush()
    st = n.state()
    assert (st.id, st.color, st.text, st.file) == ("abc", "pink", "S", "S.md")


def test_trash_removes_file(qtbot, tmp_path, monkeypatch):
    import sticky_notes.note as mod
    gone = []
    monkeypatch.setattr(mod, "trash_file", lambda p: gone.append(p))
    n = mk(tmp_path)
    n.text = "Sil"
    n.flush()
    n.trash()
    assert gone == [tmp_path / "Sil.md"]


def test_unsaved_text_from_state_is_written(qtbot, tmp_path):
    n = mk(tmp_path, text="Bekleyen")  # keep a reference
    qtbot.waitUntil(lambda: (tmp_path / "Bekleyen.md").exists())
    assert n.fileName == "Bekleyen.md"


def test_missing_folder_is_created(qtbot, tmp_path):
    n = mk(tmp_path / "yeni" / "klasör")
    n.text = "x"
    n.flush()
    assert (tmp_path / "yeni" / "klasör" / "x.md").exists()
