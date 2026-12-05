import json
from datetime import date

from habit_tracker import habits
from habit_tracker.board import Board
from habit_tracker.state import AppState, load, save

TODAY = date(2026, 12, 3)


def mk(tmp_path, **st):
    sp = tmp_path / "state.json"
    if st:
        save(sp, AppState(**st))
    return Board(sp, lambda: TODAY, lang="tr", poll_ms=50, mirror_delay_ms=20)


def folder(tmp_path):
    f = tmp_path / "habits"
    f.mkdir(exist_ok=True)
    return f


def test_default_week_and_title(qtbot, tmp_path):
    b = mk(tmp_path, habit_dir=str(folder(tmp_path)))
    assert b.days[0] == "2026-11-30" and len(b.days) == 7
    assert b.title == "30 Kasım – 6 Aralık"
    cols = b.columns
    assert cols[3] == {"iso": "2026-12-03", "weekday": "Per", "day": 3, "today": True}


def test_default_folder_used(qtbot, tmp_path):
    from habit_tracker import paths
    b = mk(tmp_path)
    b.addHabit("Su")
    assert (paths.default_habits_dir() / "01 Su.md").exists()


def test_toggle_updates_habits(qtbot, tmp_path):
    f = folder(tmp_path)
    b = mk(tmp_path, habit_dir=str(f))
    b.addHabit("Kitap")
    file = b.habits[0]["file"]
    b.toggle(file, "2026-12-01")
    assert b.habits[0]["done"] == [False, True, False, False, False, False, False]
    assert habits.list_habits(f)[0].entries == {"2026-12-01"}


def test_rename_and_delete(qtbot, tmp_path, monkeypatch):
    import habit_tracker.habits as h
    monkeypatch.setattr(h, "trash_file", lambda p: p.unlink())
    f = folder(tmp_path)
    b = mk(tmp_path, habit_dir=str(f))
    b.addHabit("A")
    b.renameHabit(b.habits[0]["file"], "Ayak")
    assert [x["title"] for x in b.habits] == ["Ayak"]
    b.deleteHabit(b.habits[0]["file"])
    assert b.habits == []


def test_external_change_arrives(qtbot, tmp_path):
    f = folder(tmp_path)
    b = mk(tmp_path, habit_dir=str(f))
    habits.add(f, "Dışarıdan")
    qtbot.waitUntil(lambda: [x["title"] for x in b.habits] == ["Dışarıdan"])


def test_shift_and_this_week(qtbot, tmp_path):
    b = mk(tmp_path, habit_dir=str(folder(tmp_path)))
    b.shift(1)
    assert b.days[0] == "2026-12-07"
    b.shift(-2)
    assert b.days[0] == "2026-11-23"
    b.thisWeek()
    assert b.days[0] == "2026-11-30"


def test_remove_day_keeps_one(qtbot, tmp_path):
    b = mk(tmp_path, habit_dir=str(folder(tmp_path)), day_count=1)
    b.removeDay()
    assert len(b.days) == 1
    b.addDay()
    assert len(b.days) == 2


def test_add_day_capped_at_31(qtbot, tmp_path):
    b = mk(tmp_path, habit_dir=str(folder(tmp_path)), day_count=31)
    b.addDay()
    assert len(b.days) == 31


def test_add_day_mirrors_table(qtbot, tmp_path):
    (tmp_path / ".obsidian").mkdir()
    f = tmp_path / "Takvim"
    f.mkdir()
    canvas = tmp_path / "Pano.canvas"
    block = {"path": "Takvim", "firstDisplayedDate": "2026-11-01", "lastDisplayedDate": "2026-11-07"}
    canvas.write_text(json.dumps({"nodes": [{"type": "text", "text": "## x\n```habittracker\n"
                                              + json.dumps(block) + "\n```"}]}), "utf-8")
    b = mk(tmp_path, habit_dir=str(f), start_date="2026-11-01", day_count=7, obsidian_table=str(canvas))
    b.addDay()
    def last():
        t = json.loads(canvas.read_text("utf-8"))["nodes"][0]["text"]
        return json.loads(t.split("```habittracker\n")[1].split("\n```")[0])["lastDisplayedDate"]
    qtbot.waitUntil(lambda: last() == "2026-11-08")
    assert "## 1–8 Kasım" in canvas.read_text("utf-8")


def test_unreadable_folder_sets_error(qtbot, tmp_path):
    bad = tmp_path / "dosya"
    bad.write_text("")
    b = mk(tmp_path, habit_dir=str(bad))
    assert b.error != "" and b.habits == []


def test_settings_persist(qtbot, tmp_path):
    f = folder(tmp_path)
    b = mk(tmp_path, habit_dir=str(f))
    b.color = "#ff0000"
    b.dayCount = 10
    b.autostart = False
    b.setGeometry(1, 2, 600, 300)
    b.saveNow()
    st = load(tmp_path / "state.json")
    assert (st.color, st.day_count, st.autostart, st.x, st.w) == ("#ff0000", 10, False, 1, 600)
    assert not mk(tmp_path).isFresh
