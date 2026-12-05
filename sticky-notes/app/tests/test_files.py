import os
import sys
from datetime import datetime

import pytest

from sticky_notes import files
from sticky_notes.files import name_for, read_text, trash_file, unique_path, write_text


def test_name_strips_markdown_and_forbidden():
    assert name_for("# Çalışma: plan/ödev?\nx", "Not") == "Çalışma planödev"


def test_name_list_marker():
    assert name_for("- [ ] alış veriş", "Not") == "alış veriş"


def test_name_truncates_on_word():
    assert name_for("a " * 40, "Not") == ("a " * 25).strip()


def test_name_empty_uses_prefix():
    assert name_for("  \n ", "Not", datetime(2026, 12, 3, 9, 5, 7)) == "Not 2026-12-03 09-05-07"


def test_name_windows_reserved():
    assert name_for("CON", "Not") == "CON_"
    assert name_for("nul.", "Not") == "nul_"
    assert name_for("com1", "Not") == "com1_"


def test_name_strips_trailing_dots_and_spaces():
    assert name_for("bitti...  ", "Not") == "bitti"


def test_unique_path(tmp_path):
    (tmp_path / "a.md").write_text("")
    assert unique_path(tmp_path, "a").name == "a (2).md"
    assert unique_path(tmp_path, "b").name == "b.md"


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
