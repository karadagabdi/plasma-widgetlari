from habit_tracker.state import AppState, load, save


def test_roundtrip(tmp_path):
    st = AppState(habit_dir="/x/Alışkanlıklar", day_count=30, start_date="2026-11-01")
    save(tmp_path / "s.json", st)
    assert load(tmp_path / "s.json") == st


def test_corrupt_is_kept_aside(tmp_path):
    p = tmp_path / "state.json"
    p.write_text('{"day_count": ', "utf-8")
    assert load(p) == AppState()
    assert (tmp_path / "state.json.bad").exists()
