# Sticky Notes & Habit Tracker

**English** · [Türkçe](README.tr.md)

Two small tools that live on your desktop, behind your windows, like part of the wallpaper. Press "Show Desktop" and they are still there.

| | What it does | Windows & Linux app | KDE Plasma 6 widget |
|---|---|---|---|
| [**Sticky Notes**](sticky-notes/) | Notes you can move, resize and duplicate right on the desktop | ✔ | ✔ |
| [**Habit Tracker**](habit-tracker/) | Tick off daily habits; optionally syncs with [Obsidian](https://obsidian.md) | ✔ | ✔ |

Both follow your system language: Turkish on a Turkish system, English otherwise.

## Apps for Windows and Linux (beta)

Download them from the [**Releases page**](https://github.com/karadagabdi/plasma-widgetlari/releases):

- **Windows 10/11:** the `…-Setup.exe` installer
- **Linux:** the `…-x86_64.AppImage` (on GNOME/Ubuntu also the small helper extension `….zip`)

Step-by-step install and usage: [Sticky Notes](sticky-notes/README.md) · [Habit Tracker](habit-tracker/README.md)

On KDE Plasma, use the widgets below instead: Plasma's "Show Desktop" hides apps, but not widgets.

<a id="plasma-widgets"></a>

## Plasma widgets

### Requirements

- KDE Plasma 6 (tested on 6.3, Wayland)
- `kpackagetool6` (ships with Plasma)
- `python3` for the Habit Tracker

### Install

```bash
git clone https://github.com/karadagabdi/plasma-widgetlari.git
cd plasma-widgetlari
./install.sh
```

Then right-click the desktop → **Add Widgets…** → "Sticky Note" or "Habit Tracker".

To install only one: `./install.sh sticky-notes` or `./install.sh habit-tracker` (each installs the widget in `<folder>/plasma-widget`)

After updating, restart Plasma to load the new version:

```bash
qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell
```

Uninstall:

```bash
kpackagetool6 -t Plasma/Applet -r org.karadag.yapiskan
kpackagetool6 -t Plasma/Applet -r org.karadag.aliskanlik
```

---

## Sticky Note widget

Everything is done on the note itself, no edit mode needed:

| Action | How |
|---|---|
| Move | Drag the colored bar at the top |
| Resize | Drag the handle in the bottom-right corner |
| Duplicate | ⧉ button on the bar (copies text and color) |
| New empty note | ＋ button on the bar |
| Color | Color button → pick one of 7 colors |
| Delete | 🗑 button, then confirm with ✔ within 3 seconds |
| Font size | `Ctrl` + mouse wheel, or `Ctrl` + `+` / `-` |

The buttons appear when the mouse is over the note.

### Optional: save notes as files (Obsidian)

By default a note is stored in Plasma's widget settings. To keep it as a Markdown file instead, right-click the note → **Configure…** and pick a folder, for example a `Notes` folder in your Obsidian vault.

- The note is saved there as a `.md` file named after its first line.
- Sync works both ways: what you type on the desktop is saved to the file, and edits made in Obsidian show up on the note within 2 seconds.
- Duplicated notes use the same folder and get their own file.
- Deleting the note moves its file to the vault's `.trash` folder (or the desktop trash outside a vault).

## Habit Tracker widget

### Works out of the box

Add the widget and start. No setup, no Obsidian needed:

1. Click ✏️ (top right) to enter edit mode.
2. Type a habit name in the box at the bottom and press Enter.
3. Click ✔ to leave edit mode, then click a cell to mark a day.

Habits are stored as small text files in `~/.local/share/plasma-habit-tracker/`.

In edit mode you can also:

- **Rename** a habit: click its name
- **Delete** a habit: 🗑 → "Delete?" → click again (the file goes to the trash)
- **Add / remove days (columns):** ＋ / － next to the day headers
- **Move through dates:** ◀ previous period · 📅 this week · ▶ next period

Today's column is highlighted.

### Optional: Obsidian integration

If you use Obsidian with the [Habit Tracker 21](https://github.com/zincplusplus/habit-tracker) plugin, the widget can show the same table:

1. Right-click the widget → **Configure…**
2. Pick the folder your Habit Tracker 21 code block points to (its `path`).

Marks then sync both ways: a click on the desktop shows up in Obsidian, and a click in Obsidian shows up on the desktop within 5 seconds. Habits deleted from the widget go to the vault's `.trash` folder, as in Obsidian.

Rows (habits) are files, so they appear in Obsidian by themselves. Columns (the date range) live inside each Obsidian table, so to have those follow the widget too:

3. In the same settings page, pick an **Obsidian table**: the note (`.md`) or canvas (`.canvas`) that holds your Habit Tracker 21 table.

Adding or removing days, or moving through dates in the widget, then updates that table's date range, and a heading right above the table gets the new title (e.g. `## November 1–30`).

To go back to the built-in folder, clear the folder field (the ✕ button next to it).

### File format

Each habit is one Markdown file. The widget and Obsidian both use this format:

```markdown
---
title: Reading
entries:
  - 2026-11-01
  - 2026-11-02
---
```

## License

[MIT](LICENSE)
