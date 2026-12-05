import sys

import pytest

from habit_tracker import paths


@pytest.mark.skipif(sys.platform == "win32", reason="XDG is Linux only")
def test_default_dirs_follow_xdg(tmp_path, monkeypatch):
    monkeypatch.setenv("XDG_DATA_HOME", str(tmp_path / "d"))
    monkeypatch.setenv("XDG_CONFIG_HOME", str(tmp_path / "c"))
    assert paths.default_habits_dir() == tmp_path / "d" / "karadag-habit-tracker" / "habits"
    assert paths.config_dir() == tmp_path / "c" / "karadag-habit-tracker"
    assert paths.default_habits_dir().is_dir() and paths.config_dir().is_dir()


def test_windows_dirs_use_appdata(tmp_path, monkeypatch):
    monkeypatch.setattr(sys, "platform", "win32")
    monkeypatch.setenv("APPDATA", str(tmp_path))
    assert paths.data_dir() == tmp_path / "karadag" / "habit-tracker"
    assert paths.config_dir() == tmp_path / "karadag" / "habit-tracker"
    assert paths.default_habits_dir() == tmp_path / "karadag" / "habit-tracker" / "habits"
