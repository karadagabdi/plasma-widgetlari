import json

import pytest

from habit_tracker.habits import Habit, add, delete, list_habits, mirror, rename, toggle


def test_add_numbers_files(tmp_path):
    assert add(tmp_path, "Kitap").name == "01 Kitap.md"
    assert add(tmp_path, "Spor").name == "02 Spor.md"


def test_add_writes_front_matter(tmp_path):
    p = add(tmp_path, "Kitap Okuma")
    assert p.read_text("utf-8") == "---\ntitle: Kitap Okuma\nentries: []\n---\n"


def test_add_quotes_special_title(tmp_path):
    p = add(tmp_path, "Su: 2L")
    assert list_habits(tmp_path)[0].title == "Su: 2L"
    assert p.name == "01 Su 2L.md"


def test_add_after_highest_number(tmp_path):
    (tmp_path / "05 X.md").write_text("x")
    assert add(tmp_path, "A").name == "06 A.md"


def test_list_sorted_and_skips_hidden(tmp_path):
    add(tmp_path, "B")
    add(tmp_path, "A")
    (tmp_path / ".gizli.md").write_text("---\ntitle: x\n---\n")
    (tmp_path / "notlar.txt").write_text("x")
    assert [h.title for h in list_habits(tmp_path)] == ["B", "A"]


def test_list_title_falls_back_to_name(tmp_path):
    (tmp_path / "Yürüyüş.md").write_text("no front matter", "utf-8")
    assert list_habits(tmp_path) == [Habit(tmp_path / "Yürüyüş.md", "Yürüyüş", set())]


def test_toggle_roundtrip(tmp_path):
    p = add(tmp_path, "K")
    toggle(p, "2026-11-03")
    assert list_habits(tmp_path)[0].entries == {"2026-11-03"}
    toggle(p, "2026-11-03")
    assert list_habits(tmp_path)[0].entries == set()


def test_toggle_keeps_body_and_other_keys(tmp_path):
    p = tmp_path / "01 A.md"
    p.write_text("---\ntitle: A\ntags: [x]\nentries:\n  - 2026-11-01\n---\nGövde metni\n", "utf-8")
    toggle(p, "2026-11-02")
    text = p.read_text("utf-8")
    assert "tags: [x]" in text and text.endswith("---\nGövde metni\n")
    assert list_habits(tmp_path)[0].entries == {"2026-11-01", "2026-11-02"}


def test_inline_entries_list(tmp_path):
    (tmp_path / "01 A.md").write_text('---\ntitle: A\nentries: ["2026-11-01", 2026-11-05]\n---\n')
    assert list_habits(tmp_path)[0].entries == {"2026-11-01", "2026-11-05"}


def test_rename_keeps_number(tmp_path):
    p = add(tmp_path, "K")
    new = rename(p, "Kitap Okuma")
    assert new.name == "01 Kitap Okuma.md" and not p.exists()
    assert list_habits(tmp_path)[0].title == "Kitap Okuma"


def test_rename_name_taken_keeps_file(tmp_path):
    p = add(tmp_path, "A")
    (tmp_path / "01 B.md").write_text("x")
    assert rename(p, "B") == p
    assert "title: B" in p.read_text()


def test_crlf_and_bom(tmp_path):
    p = tmp_path / "01 A.md"
    p.write_bytes("﻿---\r\ntitle: A\r\nentries:\r\n  - 2026-11-01\r\n---\r\nGövde\r\n".encode())
    assert list_habits(tmp_path)[0].entries == {"2026-11-01"}
    toggle(p, "2026-11-02")
    raw = p.read_bytes().decode("utf-8")
    assert "\r\n" in raw and "\n" not in raw.replace("\r\n", "")
    assert raw.endswith("Gövde\r\n")
    assert list_habits(tmp_path)[0].entries == {"2026-11-01", "2026-11-02"}


def test_delete_into_vault_trash(tmp_path):
    (tmp_path / ".obsidian").mkdir()
    d = tmp_path / "Takvim"
    d.mkdir()
    p = add(d, "Sil")
    delete(p)
    assert (tmp_path / ".trash" / "01 Sil.md").exists() and not p.exists()


def _vault(tmp_path):
    (tmp_path / ".obsidian").mkdir()
    folder = tmp_path / "Takvim" / "Alışkanlıklar"
    folder.mkdir(parents=True)
    block = {"path": "Takvim/Alışkanlıklar", "firstDisplayedDate": "2026-11-01",
             "lastDisplayedDate": "2026-11-07", "daysToShow": 7, "color": "#111111"}
    text = "## 1–7 Kasım\n\n```habittracker\n" + json.dumps(block) + "\n```"
    canvas = tmp_path / "Kasım 2026.canvas"
    canvas.write_text(json.dumps({"nodes": [{"id": "a", "type": "text", "text": text}], "edges": []},
                                 ensure_ascii=False, indent="\t"), "utf-8")
    return folder, canvas


def test_mirror_canvas(tmp_path):
    folder, canvas = _vault(tmp_path)
    assert mirror(canvas, folder, "2026-11-01", "2026-11-30", "#4CAF50", "1–30 Kasım") is True
    node = json.loads(canvas.read_text("utf-8"))["nodes"][0]["text"]
    assert node.startswith("## 1–30 Kasım\n")
    cfg = json.loads(node.split("```habittracker\n")[1].split("\n```")[0])
    assert cfg["lastDisplayedDate"] == "2026-11-30" and cfg["color"] == "#4CAF50" and "daysToShow" not in cfg
    assert mirror(canvas, folder, "2026-11-01", "2026-11-30", "#4CAF50", "1–30 Kasım") is False


def test_mirror_markdown_other_folder_untouched(tmp_path):
    folder, _ = _vault(tmp_path)
    md = tmp_path / "Pano.md"
    md.write_text('```habittracker\n{"path": "Başka"}\n```\n', "utf-8")
    assert mirror(md, folder, "2026-11-01", "2026-11-02", "", "") is False


def test_mirror_rel_path_uses_slashes(tmp_path, monkeypatch):
    import habit_tracker.habits as h
    folder, canvas = _vault(tmp_path)
    monkeypatch.setattr(h, "_rel", lambda folder, vault: "Takvim\\Alışkanlıklar")
    assert mirror(canvas, folder, "2026-11-01", "2026-11-09", "", "") is True
