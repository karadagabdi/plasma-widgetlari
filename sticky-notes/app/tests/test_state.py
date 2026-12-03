from sticky_notes.state import AppState, NoteState, load, save


def test_roundtrip(tmp_path):
    st = AppState(notes=[NoteState(id="a", text="Çay", file="Çay.md", color="pink", x=5)])
    save(tmp_path / "s.json", st)
    assert load(tmp_path / "s.json") == st


def test_missing_gives_default(tmp_path):
    assert load(tmp_path / "yok.json") == AppState()


def test_corrupt_is_kept_aside(tmp_path):
    p = tmp_path / "state.json"
    p.write_text('{"notes": [', "utf-8")
    assert load(p) == AppState()
    assert (tmp_path / "state.json.bad").read_text() == '{"notes": ['


def test_wrong_shape_is_kept_aside(tmp_path):
    p = tmp_path / "state.json"
    p.write_text('[1, 2]', "utf-8")
    assert load(p) == AppState()
    assert (tmp_path / "state.json.bad").exists()


def test_unknown_keys_ignored(tmp_path):
    p = tmp_path / "s.json"
    p.write_text('{"version":1,"zzz":1,"notes":[{"id":"a","qq":2}]}')
    assert load(p).notes[0].id == "a"


def test_new_note_ids_are_unique():
    assert NoteState().id != NoteState().id
