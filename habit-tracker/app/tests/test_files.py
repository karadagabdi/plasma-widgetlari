import os
import sys

import pytest

from habit_tracker import files
from habit_tracker.files import read_text, trash_file, write_text









def test_write_keeps_mode_and_crlf(tmp_path):
    p = tmp_path / "n.md"
    p.write_bytes(b"x")
    os.chmod(p, 0o640)
    mtime = write_text(p, "a\r\nb")
    assert p.read_bytes() == b"a\r\nb"
    if sys.platform != "win32":   # no POSIX permissions on Windows
        assert (p.stat().st_mode & 0o777) == 0o640
    assert mtime == p.stat().st_mtime


def test_write_new_file_utf8(tmp_path):
    p = tmp_path / "ç.md"
    write_text(p, "şğü")
    assert p.read_bytes() == "şğü".encode()
    assert not [f for f in os.listdir(tmp_path) if f.startswith(".")]


def test_read_missing(tmp_path):
    assert read_text(tmp_path / "yok.md") is None


def test_read_existing(tmp_path):
    p = tmp_path / "a.md"
    p.write_bytes("x\r\ny".encode())
    text, mtime = read_text(p)
    assert text == "x\r\ny" and mtime == p.stat().st_mtime


def test_trash_into_vault(tmp_path):
    (tmp_path / ".obsidian").mkdir()
    (tmp_path / "N").mkdir()
    f = tmp_path / "N" / "a.md"
    f.write_text("x")
    trash_file(f)
    assert (tmp_path / ".trash" / "a.md").read_text() == "x"
    assert not f.exists()


def test_trash_into_vault_name_clash(tmp_path):
    (tmp_path / ".obsidian").mkdir()
    (tmp_path / ".trash").mkdir()
    (tmp_path / ".trash" / "a.md").write_text("old")
    f = tmp_path / "a.md"
    f.write_text("new")
    trash_file(f)
    assert len(list((tmp_path / ".trash").iterdir())) == 2


def test_trash_outside_vault_uses_send2trash(tmp_path, monkeypatch):
    calls = []
    monkeypatch.setattr(files, "send2trash", lambda p: calls.append(str(p)))
    f = tmp_path / "a.md"
    f.write_text("x")
    trash_file(f)
    assert calls == [str(f)]


def test_trash_missing_is_noop(tmp_path):
    trash_file(tmp_path / "yok.md")
