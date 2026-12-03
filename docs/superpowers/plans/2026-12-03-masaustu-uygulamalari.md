# Windows ve Linux Uygulamaları: Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Amaç:** Yapışkan Not ve Alışkanlık Takibi'ni Windows ve Linux'ta GitHub Releases'tan kurulan, masaüstüne yapışık duran bağımsız uygulamalar olarak yapmak. GNOME için yardımcı eklenti de yazılacak.

**Mimari:**
- Her uygulama bir Python paketi. Dosya mantığı Qt'siz saf modüllerde, durum ve eşitleme `QObject` modellerinde, arayüz QML'de.
- Masaüstüne sabitleme `desktop/` alt paketinde ve işletim sistemine göre ayrılıyor:
  - Windows: Win32 (ctypes),
  - Linux: Qt ipuçları,
  - GNOME: yardımcı eklenti + D-Bus.
- İki uygulama ortak kod paylaşmıyor. Ortak modüller önce `sticky-notes`'ta yazılıyor, sonra `habit-tracker`'a kopyalanıyor.

**Teknoloji:**
- Python 3.12, PySide6 ≥ 6.8 (QtQuick, QtQuick.Controls Basic, QtQuick.Dialogs), send2trash ≥ 1.8
- pytest, pytest-qt
- PyInstaller, Inno Setup 6, appimagetool
- GNOME Shell eklentisi: GJS, ESM, GNOME 46+
- GitHub Actions

**Tasarım belgesi:** `docs/superpowers/specs/2026-12-03-masaustu-uygulamalari-design.md`

## Genel kurallar

- Klasörler: `sticky-notes/{plasma-widget,app,gnome-extension}` ve `habit-tracker/{plasma-widget,app,gnome-extension}`.
- Plasma widget kodu değişmez; yalnızca taşınır. Widget kimlikleri `org.karadag.yapiskan` ve `org.karadag.aliskanlik` aynen kalır.
- Uygulama kimlikleri:

  | | Sticky Notes | Habit Tracker |
  |---|---|---|
  | Uygulama kimliği | `io.github.karadagabdi.StickyNotes` | `io.github.karadagabdi.HabitTracker` |
  | Komut | `sticky-notes` | `habit-tracker` |
  | Görünen ad (EN / TR) | "Sticky Notes" / "Yapışkan Not" | "Habit Tracker" / "Alışkanlık Takibi" |

- Veri klasörü:
  - Windows: `%APPDATA%\karadag\<app>\`
  - Linux: `~/.local/share/karadag-<app>/`

  Burada `<app>` = `sticky-notes` | `habit-tracker`.
- Varsayılan not klasörü `<veri>/notes`; varsayılan alışkanlık klasörü `<veri>/habits`.
- Ayar klasörü:
  - Windows: `%APPDATA%\karadag\<app>\`
  - Linux: `~/.config/karadag-<app>/`

  Bu klasörde iki dosya durur:
  - `state.json`: uygulamanın durumu.
  - `launch.json`: GNOME eklentisi için başlatma komutu.
- GNOME eklenti UUID'leri: `sticky-notes@karadagabdi.github.io` ve `habit-tracker@karadagabdi.github.io`. D-Bus adları: `io.github.karadagabdi.StickyNotes.Shell` ve `io.github.karadagabdi.HabitTracker.Shell`.
- Sürüm etiketleri: `sticky-notes-v1.0.0`, `habit-tracker-v1.0.0`. GitHub'da pre-release (beta) olarak çıkar.
- Sürüm dosyaları: `StickyNotes-1.0.0-Setup.exe`, `StickyNotes-1.0.0-x86_64.AppImage`, `sticky-notes@karadagabdi.github.io.zip`. Habit Tracker için `HabitTracker-…` ve `habit-tracker@…`.
- Arayüz Türkçe ya da İngilizce olur: sistem dili `tr` ile başlıyorsa Türkçe, değilse İngilizce. Metinler widget'ların `ceviri.js` dosyalarından birebir alınır.
- Bütün dosya yazmaları atomik ve mevcut dosya izinlerini korur (widget'lardaki `write_text` gibi). Dosyalar UTF-8 yazılır, satır sonları korunur.
- Commit'lerde Claude ortak yazar satırı yok. Depo yereli `user.name karadagabdi` ve noreply e-postası kullanılır.
- Kişisel not/veri depoya girmez. Testler yalnızca `tmp_path` kullanır.
- Sürüm etiketi göndermek dışarıya açık bir işlem: her etiketten önce kullanıcı onayı alınır.

## Gözden geçirmede bakılacaklar

1. **Türkçe karakterli ya da Windows'ta yasak adlı ilk satır** (`Çalışma: plan/ödev?`, `CON`, `nul.`). Geçerli bir dosya adı çıkmalı, çökme olmamalı. Testi 2. görevde.
2. **Not klasörüne ulaşılamaması** (silinmiş, USB çıkarılmış, salt okunur). Uygulama çökmemeli; not metnini durumda tutmalı, `error` özelliğini doldurmalı, sonraki düzenlemede yeniden denemeli. Testi 4. görevde.
3. **Bozuk ya da yarım `state.json`** (elektrik kesintisi). Varsayılanlarla açılmalı; bozuk dosya `state.json.bad` olarak saklanmalı. Testi 3. görevde.
4. **Takılı olmayan bir ekranda kayıtlı konum.** Not görünür bir ekranın içine taşınmalı. Testi 3. görevde.
5. **Yazarken Obsidian'ın dosyayı değiştirmesi.** Not kaydedilmemiş değişiklik taşırken yerel metin kazanmalı; kendi kaydımız dış değişiklik sanılmamalı (kayıt döngüsü olmamalı). Testi 4. görevde.

---

### Task 1: (Görev 1) Depo düzeni

**Dosyalar:**
- Taşı (`git mv`):
  - `yapiskan-not/package` → `sticky-notes/plasma-widget`
  - `aliskanlik-takibi/package` → `habit-tracker/plasma-widget`
  - `yapiskan-not/README.md` → `sticky-notes/README.md`
  - `aliskanlik-takibi/README.md` → `habit-tracker/README.md`
- Değiştir:
  - `install.sh`: varsayılan liste `sticky-notes habit-tracker`; yol `"$p/plasma-widget"`.
  - `README.md` ve `README.tr.md`: yolları ve `./install.sh sticky-notes` örneğini güncelle.
  - `.gitignore`: `.venv/`, `build/`, `dist/`, `*.AppImage`, `AppDir/` ekle.

- [ ] **Adım 1:** Taşımaları ve düzenlemeleri yap.
- [ ] **Adım 2:** Doğrula.

  Çalıştır: `bash -n install.sh && ./install.sh`

  Beklenen: iki paket için `kpackagetool6` "güncellendi" çıktısı ve "Kuruldu / Installed". Kurulu kod aynı olduğu için Plasma'yı yeniden başlatmak gerekmez.
- [ ] **Adım 3:** Doğrula: `grep -rn "yapiskan-not/\|aliskanlik-takibi/" README* install.sh */README.md` hiçbir şey döndürmemeli.
- [ ] **Adım 4:** Commit: `Depo düzeni: sticky-notes ve habit-tracker klasörleri`.

### Task 2: (Görev 2) Sticky Notes, proje iskeleti ve dosya işlemleri

**Dosyalar:**
- Oluştur:
  - `sticky-notes/app/pyproject.toml`
    - ad `karadag-sticky-notes`, sürüm `1.0.0`
    - bağımlılıklar `PySide6>=6.8`, `send2trash>=1.8`
    - geliştirme bağımlılıkları `pytest`, `pytest-qt`
    - komut `sticky-notes = sticky_notes.__main__:main`
  - `sticky-notes/app/src/sticky_notes/__init__.py`: `APP_ID`, `APP_SLUG = "sticky-notes"`, `__version__`.
  - `sticky-notes/app/src/sticky_notes/paths.py`
  - `sticky-notes/app/src/sticky_notes/files.py`
- Test: `sticky-notes/app/tests/test_files.py`, `tests/test_paths.py`

**Arayüzler (üretir):**
- `paths.data_dir() -> Path`
- `paths.config_dir() -> Path`
- `paths.default_notes_dir() -> Path`

  Üçü de klasörü oluşturur; Linux'ta `XDG_DATA_HOME` ve `XDG_CONFIG_HOME`'a uyar.
- `files.name_for(text: str, untitled: str, now: datetime | None = None) -> str`: `.md` uzantısı olmadan.
- `files.unique_path(folder: Path, base: str) -> Path`
- `files.write_text(path: Path, text: str) -> float`: atomik yazar, izni korur, yeni mtime'ı döndürür.
- `files.read_text(path: Path) -> tuple[str, float] | None`: dosya yoksa `None`.
- `files.obsidian_vault(path: Path) -> Path | None`
- `files.trash_file(path: Path) -> None`: dosya kasadaysa `<kasa>/.trash` (çakışırsa ` YYYYmmdd-HHMMSS` eki), değilse `send2trash`. Dosya yoksa bir şey yapmaz.

- [ ] **Adım 1:** Geliştirme ortamı.

  Çalıştır: `cd sticky-notes/app && python3 -m venv .venv && .venv/bin/pip install -e .[dev]`

  Beklenen: kurulum başarılı.
- [ ] **Adım 2:** Başarısız testleri yaz. Davranışlar `not.py` ile aynı, ek olarak Windows kuralları var.

  ```python
  def test_name_strips_markdown_and_forbidden(): assert name_for("# Çalışma: plan/ödev?\nx", "Not") == "Çalışma planödev"
  def test_name_list_marker(): assert name_for("- [ ] alış veriş", "Not") == "alış veriş"
  def test_name_truncates_on_word(): assert name_for("a " * 40, "Not") == ("a " * 25).strip()
  def test_name_empty_uses_prefix(): assert name_for("  \n ", "Not", datetime(2026,12,3,9,5,7)) == "Not 2026-12-03 09-05-07"
  def test_name_windows_reserved(): assert name_for("CON", "Not") == "CON_" and name_for("nul.", "Not") == "nul_"
  def test_unique_path(tmp_path): (tmp_path/"a.md").write_text(""); assert unique_path(tmp_path, "a").name == "a (2).md"
  def test_write_keeps_mode_and_crlf(tmp_path): p = tmp_path/"n.md"; p.write_bytes(b"x"); os.chmod(p, 0o640); write_text(p, "a\r\nb"); assert p.read_bytes() == b"a\r\nb" and (p.stat().st_mode & 0o777) == 0o640
  def test_read_missing(tmp_path): assert read_text(tmp_path/"yok.md") is None
  def test_trash_into_vault(tmp_path): (tmp_path/".obsidian").mkdir(); (tmp_path/"N").mkdir(); f = tmp_path/"N/a.md"; f.write_text("x"); trash_file(f); assert (tmp_path/".trash/a.md").exists() and not f.exists()
  def test_trash_outside_vault_uses_send2trash(tmp_path, monkeypatch): ...  # send2trash'i yakala, yolla çağrıldığını doğrula
  def test_default_dirs_follow_xdg(tmp_path, monkeypatch): monkeypatch.setenv("XDG_DATA_HOME", str(tmp_path)); assert default_notes_dir() == tmp_path/"karadag-sticky-notes"/"notes"  # Linux'ta
  ```

  Testlerin anlamı:
  - Ad en fazla 50 karakter, kelime sınırında kesilir.
  - Windows'ta yasak adlar (`CON PRN AUX NUL COM1-9 LPT1-9`, büyük/küçük harf fark etmez) sonuna `_` alır. Sondaki nokta ve boşluk atılır.
- [ ] **Adım 3:** Çalıştır: `.venv/bin/pytest -q`. Beklenen: FAIL (ImportError).
- [ ] **Adım 4:** `paths.py` ve `files.py`'yi uygula. Platform seçimi `sys.platform == "win32"`; Windows'ta `os.environ["APPDATA"]`.
- [ ] **Adım 5:** Çalıştır: `.venv/bin/pytest -q`. Beklenen: hepsi PASS.
- [ ] **Adım 6:** Commit: `Sticky Notes: proje iskeleti ve dosya işlemleri`.

### Task 3: (Görev 3) Sticky Notes, durum dosyası ve ekran sınırları

**Dosyalar:**
- Oluştur: `sticky-notes/app/src/sticky_notes/state.py`, `src/sticky_notes/geometry.py`
- Test: `tests/test_state.py`, `tests/test_geometry.py`

**Arayüzler (üretir):**
- `@dataclass NoteState`:
  - `id: str` (uuid4 hex)
  - `text: str = ""`, `file: str = ""` (not klasörüne göre ad)
  - `color: str = "yellow"`, `font_size: int = 14`
  - `x: int = 120`, `y: int = 120`, `w: int = 260`, `h: int = 220`
- `@dataclass AppState`:
  - `version: int = 1`, `notes_dir: str = ""` (boş = varsayılan)
  - `autostart: bool = True`, `gnome_notice_shown: bool = False`
  - `notes: list[NoteState]`
- `state.load(path: Path) -> AppState`
  - Dosya yoksa varsayılanı döndürür.
  - JSON bozuksa dosyayı `state.json.bad` adıyla saklar ve varsayılanı döndürür.
  - Bilinmeyen alanları yok sayar.
- `state.save(path: Path, st: AppState) -> None`: `files.write_text` ile atomik.
- `geometry.fit_to_screens(rect: tuple[int,int,int,int], screens: list[tuple[int,int,int,int]]) -> tuple[int,int,int,int]`
  - Dikdörtgen hiçbir ekranla en az 40×40 px kesişmiyorsa birinci ekranın içine, sol üstten 40 px içeri alınır.
  - Boyut ekranı aşıyorsa ekrana sığdırılır; en küçük boyut 160×120.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_roundtrip(tmp_path): st = AppState(notes=[NoteState(id="a", text="Çay", file="Çay.md")]); save(tmp_path/"s.json", st); assert load(tmp_path/"s.json") == st
  def test_missing_gives_default(tmp_path): assert load(tmp_path/"yok.json") == AppState()
  def test_corrupt_is_kept_aside(tmp_path): p = tmp_path/"state.json"; p.write_text('{"notes": [', "utf-8"); assert load(p) == AppState() and (tmp_path/"state.json.bad").read_text() == '{"notes": ['
  def test_unknown_keys_ignored(tmp_path): p = tmp_path/"s.json"; p.write_text('{"version":1,"zzz":1,"notes":[{"id":"a","qq":2}]}'); assert load(p).notes[0].id == "a"
  def test_fit_offscreen(): assert fit_to_screens((5000, 5000, 260, 220), [(0,0,1920,1080)]) == (40, 40, 260, 220)
  def test_fit_visible_unchanged(): assert fit_to_screens((100,100,260,220), [(0,0,1920,1080)]) == (100,100,260,220)
  def test_fit_second_screen(): assert fit_to_screens((2000,100,260,220), [(0,0,1920,1080),(1920,0,1920,1080)]) == (2000,100,260,220)
  def test_fit_min_size(): assert fit_to_screens((10,10,20,20), [(0,0,1920,1080)])[2:] == (160,120)
  ```
- [ ] **Adım 2:** Çalıştır: `.venv/bin/pytest -q tests/test_state.py tests/test_geometry.py`. Beklenen: FAIL.
- [ ] **Adım 3:** `state.py` ve `geometry.py`'yi uygula.
- [ ] **Adım 4:** Çalıştır: aynı komut. Beklenen: PASS.
- [ ] **Adım 5:** Commit: `Sticky Notes: durum dosyası ve ekran sınırları`.

### Task 4: (Görev 4) Sticky Notes, not ↔ dosya eşitlemesi

**Dosyalar:**
- Oluştur: `sticky-notes/app/src/sticky_notes/note.py`
- Test: `tests/test_note.py` (pytest-qt; zamanlayıcılar testte kısaltılabilir: `Note(..., save_delay_ms=…, poll_ms=…)`)

**Arayüzler:**
- Kullanır: `files.*` (Görev 2), `NoteState` (Görev 3).
- Üretir: `class Note(QObject)`
  - Kurucu: `Note(st: NoteState, folder: Path, untitled: str, save_delay_ms=600, poll_ms=2000)`
  - Qt özellikleri (notify sinyalli):
    - `text: str` (yazılabilir),
    - `color: str` (yazılabilir),
    - `fontSize: int` (yazılabilir, 8–48 arası sınırlanır),
    - `fileName: str`, `error: str` (salt okunur).
  - Sinyaller:
    - `externalText(str)`: dosyadan gelen değişiklik; QML imleci koruyarak uygular.
    - `changed()`: durum kaydı gerekir.
  - Yöntemler:
    - `set_folder(folder: Path) -> None`: metin boş değilse yeni klasörde yeni dosya oluşturur; eski dosyaya dokunmaz.
    - `flush() -> None`: bekleyen kaydı hemen yapar.
    - `trash() -> None`: dosyayı çöpe atar.
    - `state() -> NoteState`

**Kurallar:**
- `text` değişince not "kirli" olur ve 600 ms sonra kaydedilir.
- İlk kayıtta, ya da bağlı dosya artık yoksa, `unique_path(folder, name_for(text))` ile yeni dosya açılır. Metin yalnız boşluksa dosya oluşturulmaz.
- Kayıttan sonra `write_text`'in döndürdüğü mtime saklanır. Yoklamada dosyanın mtime'ı bundan farklıysa ve not kirli değilse metin okunur; farklıysa `text` güncellenir ve `externalText` yayılır.
- Yazma ya da okuma hatası (`OSError`) yakalanır: `error` hata metnini alır, metin korunur, sonraki düzenlemede ya da yoklamada yeniden denenir. Başarılı işlemden sonra `error` temizlenir.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_first_text_creates_named_file(qtbot, tmp_path): n = mk(tmp_path); n.text = "Hijyen\nsabun"; qtbot.waitUntil(lambda: (tmp_path/"Hijyen.md").exists()); assert n.fileName == "Hijyen.md"
  def test_blank_note_creates_no_file(qtbot, tmp_path): n = mk(tmp_path); n.text = "   "; qtbot.wait(100); assert list(tmp_path.iterdir()) == []
  def test_edit_rewrites_same_file(qtbot, tmp_path): ...  # ilk satır değişse de dosya adı aynı kalır, içerik güncellenir
  def test_external_change_arrives(qtbot, tmp_path): ...  # dosyaya dışarıdan yaz; with qtbot.waitSignal(n.externalText): ...; n.text == yeni
  def test_own_save_is_not_external(qtbot, tmp_path): ...  # kayıttan sonra iki yoklama süresi boyunca externalText yayılmaz
  def test_dirty_local_wins(qtbot, tmp_path): ...  # kirliyken dış yazma geldi; kayıttan sonra dosya yerel metni taşır
  def test_missing_file_recreated_on_edit(qtbot, tmp_path): ...  # dosyayı sil, düzenle → yeni dosya, metin korunur
  def test_unwritable_folder_sets_error_keeps_text(qtbot, tmp_path): f = tmp_path/"dosya"; f.write_text(""); n = mk(f); n.text = "x"; qtbot.waitUntil(lambda: n.error != ""); assert n.text == "x"
  def test_set_folder_copies_to_new_folder(qtbot, tmp_path): ...  # eski dosya yerinde kalır, yeni klasörde aynı içerikli dosya oluşur
  def test_font_size_clamped(qtbot, tmp_path): n = mk(tmp_path); n.fontSize = 100; assert n.fontSize == 48
  ```
- [ ] **Adım 2:** Çalıştır: `.venv/bin/pytest -q tests/test_note.py`. Beklenen: FAIL.
- [ ] **Adım 3:** `note.py`'yi uygula. Kayıt ve yoklama için `QTimer` kullan; yoklama yalnız `fileName` doluyken çalışır.
- [ ] **Adım 4:** Çalıştır: aynı komut. Beklenen: PASS.
- [ ] **Adım 5:** Commit: `Sticky Notes: not ve dosya eşitlemesi`.

### Task 5: (Görev 5) Sticky Notes, not yöneticisi

**Dosyalar:**
- Oluştur: `sticky-notes/app/src/sticky_notes/controller.py`
- Test: `tests/test_controller.py`

**Arayüzler:**
- Kullanır: `Note`, `AppState`, `state.load/save`, `paths.*`.
- Üretir: `class Notes(QObject)`
  - Kurucu: `Notes(state_path: Path, untitled: str)`
  - Özellikler: `notes: list[Note]` (notify `notesChanged`), `notesDir: str` (yazılabilir; boş = varsayılan), `autostart: bool` (yazılabilir).
  - Yuvalar (`@Slot`):
    - `newNote(x: int, y: int) -> Note`
    - `duplicate(note: Note) -> Note`: metin, renk ve yazı boyutu kopyalanır; konum +30,+30; yeni dosya.
    - `remove(note: Note) -> None`: dosya çöpe gider. Son not silinirse yerine boş bir not açılır.
    - `saveNow() -> None`
  - Durum kaydı: herhangi bir `Note.changed` ya da konum değişikliğinden 1 sn sonra kaydedilir. Çıkışta `flush` + `saveNow`.
  - Açılışta durumda not yoksa bir boş not oluşturulur.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_starts_with_one_empty_note(qtbot, tmp_path): ns = mk(tmp_path); assert len(ns.notes) == 1 and ns.notes[0].text == ""
  def test_duplicate_copies_and_offsets(qtbot, tmp_path): ...  # metin/renk/yazı boyutu eşit, x,y +30, farklı id ve dosya
  def test_remove_last_leaves_empty_note(qtbot, tmp_path): ...  # tek not silinir → yine 1 not, metni boş; eski dosya çöpte
  def test_state_persists_across_restart(qtbot, tmp_path): ...  # 2 not + renk + konum; saveNow; yeni Notes aynı durumu yükler
  def test_change_notes_dir_moves_open_notes(qtbot, tmp_path): ...  # notesDir değişince her dolu not yeni klasörde dosya alır
  ```
- [ ] **Adım 2:** Çalıştır: `.venv/bin/pytest -q tests/test_controller.py`. Beklenen: FAIL.
- [ ] **Adım 3:** `controller.py`'yi uygula.
- [ ] **Adım 4:** Çalıştır: `.venv/bin/pytest -q`. Beklenen: hepsi PASS.
- [ ] **Adım 5:** Commit: `Sticky Notes: not yöneticisi`.

### Task 6: (Görev 6) Sticky Notes, arayüz, tek kopya ve giriş noktası

**Dosyalar:**
- Oluştur:
  - `src/sticky_notes/i18n.py`: `LANG`, `t(key) -> str`, `STRINGS`.
  - `src/sticky_notes/single_instance.py`
  - `src/sticky_notes/tray.py`
  - `src/sticky_notes/__main__.py`
  - `src/sticky_notes/qml/Note.qml`, `qml/Settings.qml`, `qml/Button.qml`
- Test: `tests/test_i18n.py`, `tests/test_single_instance.py`, `tests/test_qml_smoke.py` (`QT_QPA_PLATFORM=offscreen`)

**Arayüzler (üretir):**
- `SingleInstance(QObject)`:
  - Kurucu: `SingleInstance(key: str)`; `key = APP_ID + "-" + kullanıcı adı`.
  - `is_primary() -> bool`: `QLocalServer` dinler.
  - `send(args: list[str]) -> bool`
  - Sinyal `received(list)`.
- `main(argv: list[str] | None = None) -> int`
  - İkinci kopya `send(["new"])` gönderir ve 0 ile çıkar. Birincil kopya `"new"` alınca `newNote` çağırır.
  - `--gnome-managed` bayrağını ayrıştırır ve Görev 7'deki `desktop.prepare(managed)`'e verir.
  - `QApplication.setQuitOnLastWindowClosed(False)`.
- `t()` anahtarları:
  - Widget'tan: `color duplicate newNote del confirmDel placeholder untitled notesDir noFolder linkedFile`.
  - Yeni anahtarlar (TR / EN):

    | Anahtar | TR | EN |
    |---|---|---|
    | `settings` | Ayarlar | Settings |
    | `quit` | Çıkış | Quit |
    | `startAtLogin` | Oturum açılınca başlat | Start at login |
    | `choose` | Seç… | Choose… |
    | `useDefault` | Varsayılan klasör | Default folder |
    | `folderError` | Not klasörüne yazılamıyor: | Can't write to the notes folder: |
    | `gnomeTitle` | GNOME eklentisi gerekli | GNOME extension needed |

  - `gnomeBody` (TR): "Notların masaüstüne yapışık kalması için Sticky Notes GNOME eklentisini kur. Adımlar README'de." EN karşılığı aynı anlamda.
  - `notesHint`: uygulamaya göre yeniden yazılır: "Notlar bu klasöre ilk satırlarının adıyla .md dosyası olarak kaydedilir ve dosyayla iki yönlü eşitlenir (ör. Obsidian kasandaki bir klasör)." EN karşılığı aynı anlamda.

**Note.qml davranışı (widget'tan):**
- Çerçevesiz pencere. Bayraklar `desktop.window_flags()`'ten gelir (Görev 7).
- Renk paleti `sticky-notes/plasma-widget/contents/ui/main.qml` içindeki `renkler` ile aynı 7 renk.
- Üst şerit:
  - Fare üzerindeyken görünür.
  - Düğmeler: yeni, çoğalt, renk, ayarlar, sil (iki tıkla onay; ikinci tık 3 sn içinde).
  - Şeritte basılı sürükleme `window.startSystemMove()` çağırır.
- Sağ alt tutamaç `startSystemResize(Qt.RightEdge | Qt.BottomEdge)` çağırır; kenarlarda 6 px'lik alanlar ilgili kenarı boyutlandırır.
- Yazı boyutu: Ctrl+tekerlek, Ctrl+= / Ctrl+-.
- Geometri değişince `Note` durumuna yazılır. Açılışta `geometry.fit_to_screens` uygulanır.
- `error` doluysa notun altında küçük bir kırmızı şerit `folderError` + hata metnini gösterir.

**Settings.qml:** Not klasörü alanı, Seç…, Varsayılan klasör düğmesi, `notesHint`, oturum açılınca başlat onay kutusu, Çıkış düğmesi, sürüm. Pencere tek kopyadır.

**tray.py:** `QSystemTrayIcon.isSystemTrayAvailable()` ise menü: Yeni not, Ayarlar, Oturum açılınca başlat (işaretlenebilir), Çıkış.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_tr_and_en_have_same_keys(): assert STRINGS["tr"].keys() == STRINGS["en"].keys()
  def test_second_instance_forwards(qtbot): a = SingleInstance("test-x"); assert a.is_primary(); b = SingleInstance("test-x"); assert not b.is_primary(); with qtbot.waitSignal(a.received) as s: b.send(["new"]); assert s.args == [["new"]]
  def test_qml_loads_without_errors(qtbot, tmp_path): ...  # Note.qml ve Settings.qml'i QQmlApplicationEngine ile yükle; engine.warnings boş, rootObjects dolu
  ```
- [ ] **Adım 2:** Çalıştır: `QT_QPA_PLATFORM=offscreen .venv/bin/pytest -q`. Beklenen: yeni testler FAIL.
- [ ] **Adım 3:** Dosyaları uygula. QML'e `Notes` ve `i18n` bağlam özelliği olarak verilir; her `Note` için bir `Note.qml` örneği `Instantiator` ile yaratılır.
- [ ] **Adım 4:** Çalıştır: aynı komut. Beklenen: hepsi PASS.
- [ ] **Adım 5:** Bu makinede elle dene.

  Çalıştır: `XDG_CONFIG_HOME=$SCRATCH/c XDG_DATA_HOME=$SCRATCH/d .venv/bin/sticky-notes &`

  Sonra Wayland'da ve `QT_QPA_PLATFORM=xcb` ile ayrı ayrı `spectacle -b -n -f -o …` ile ekran görüntüsü al.

  Beklenen:
  - sarı not görünür,
  - metin yazınca `$SCRATCH/d/karadag-sticky-notes/notes/` altında dosya oluşur,
  - ikinci `sticky-notes` çağrısı yeni not açar.

  Kullanıcının gerçek notlarına dokunulmaz.
- [ ] **Adım 6:** Commit: `Sticky Notes: QML arayüz, tek kopya, tepsi`.

### Task 7: (Görev 7) Sticky Notes, masaüstüne sabitleme ve oturumda başlatma

**Dosyalar:**
- Oluştur:
  - `src/sticky_notes/desktop/__init__.py`
  - `desktop/win32.py`
  - `desktop/gnome.py`
  - `src/sticky_notes/autostart.py`
- Test: `tests/test_desktop.py`, `tests/test_autostart.py`

**Arayüzler (üretir):**
- `desktop.window_flags() -> Qt.WindowType`
  - Her yerde `FramelessWindowHint | Tool`.
  - Windows dışında `WindowStaysOnBottomHint` de eklenir.
- `desktop.pin(window: QWindow) -> None`
  - Her not penceresi gösterildikten sonra çağrılır.
  - Windows'ta `win32.pin(int(window.winId()))`.
  - X11'de `_NET_WM_STATE_SKIP_TASKBAR`, `_NET_WM_STATE_SKIP_PAGER` ve `_NET_WM_STATE_STICKY` ayarlanır; Bunun için `ctypes` ile `libX11` (`XOpenDisplay`, `XInternAtom`, `XSendEvent` ile `_NET_WM_STATE` istemci mesajı) kullanılır; ek bağımlılık yok.
  - Wayland'da bir şey yapmaz (GNOME'da eklenti yapar).
- `desktop.write_launch_json(config_dir: Path, autostart: bool) -> None`
- `desktop.prepare(managed: bool, argv: list[str]) -> bool`: `False` dönerse uygulama hemen çıkar. Mantık:
  - GNOME'da (`XDG_CURRENT_DESKTOP` içinde `GNOME`) ve `managed` değilse D-Bus'ta `io.github.karadagabdi.StickyNotes.Shell` adına `Launch(as)` çağrılır. Başarılıysa `False` döner.
  - Ad yoksa uygulama yönetilmeden açılır ve `gnome_notice_shown` false ise uyarı bir kez gösterilir.
  - Her yönetilmeyen açılışta `write_launch_json` ile `config_dir()/launch.json` yazılır: `{"argv": [...], "autostart": bool}`.
    - `argv` sırasıyla: `$APPIMAGE` varsa o; donmuşsa (`sys.frozen`) `sys.executable`; değilse `[sys.executable, "-m", "sticky_notes"]`.
- `win32.pin(hwnd: int) -> None`
  - `FindWindowW("Progman")` sahip yapılır (`SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT=-8, progman)`).
  - Genişletilmiş stil `WS_EX_TOOLWINDOW` eklenir, `WS_EX_APPWINDOW` kaldırılır.
  - `SetWindowPos(HWND_BOTTOM, SWP_NOMOVE|SWP_NOSIZE|SWP_NOACTIVATE)`.
- `win32.KeepBottomFilter(QAbstractNativeEventFilter)`: `WM_WINDOWPOSCHANGING`'de yönetilen pencerelerin `hwndInsertAfter` değerini `HWND_BOTTOM` yapar.
- `autostart.set_enabled(on: bool) -> None`, `autostart.is_enabled() -> bool`
  - Windows: `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`, değer adı `KaradagStickyNotes`, komut `launch.json`'daki `argv`.
  - Linux: `~/.config/autostart/io.github.karadagabdi.StickyNotes.desktop`.
  - GNOME yönetimindeyken Linux girdisi silinir ve yalnızca `launch.json`'daki `autostart` güncellenir.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_flags_linux(monkeypatch): monkeypatch.setattr(sys, "platform", "linux"); assert window_flags() & Qt.WindowStaysOnBottomHint
  def test_flags_windows(monkeypatch): monkeypatch.setattr(sys, "platform", "win32"); f = window_flags(); assert f & Qt.Tool and not (f & Qt.WindowStaysOnBottomHint)
  def test_launch_json_appimage(tmp_path, monkeypatch): monkeypatch.setenv("APPIMAGE", "/x/S.AppImage"); write_launch_json(tmp_path, autostart=True); assert json.loads((tmp_path/"launch.json").read_text()) == {"argv": ["/x/S.AppImage"], "autostart": True}
  def test_prepare_forwards_to_extension(monkeypatch): ...  # GNOME ortamı + sahte D-Bus Launch başarılı → prepare(False, []) is False
  def test_prepare_without_extension_runs(monkeypatch): ...  # D-Bus adı yok → True
  def test_autostart_desktop_file(tmp_path, monkeypatch): ...  # XDG_CONFIG_HOME=tmp; set_enabled(True) → Exec= launch argv, X-GNOME-Autostart-enabled=true; set_enabled(False) → dosya yok
  ```
- [ ] **Adım 2:** Çalıştır: `QT_QPA_PLATFORM=offscreen .venv/bin/pytest -q tests/test_desktop.py tests/test_autostart.py`. Beklenen: FAIL.
- [ ] **Adım 3:** Uygula. `win32.py` yalnız Windows'ta içe aktarılır. D-Bus için `QtDBus` (`QDBusInterface`) kullan.
- [ ] **Adım 4:** Çalıştır: `QT_QPA_PLATFORM=offscreen .venv/bin/pytest -q`. Beklenen: hepsi PASS.
- [ ] **Adım 5:** Bu makinede `QT_QPA_PLATFORM=xcb` ile aç ve doğrula.

  Çalıştır: `xprop -id $(xdotool search --pid $PID | head -1) _NET_WM_STATE` (`$PID`: uygulamanın süreç numarası)

  Beklenen: `SKIP_TASKBAR`, `SKIP_PAGER` ve `STICKY` görünür.
- [ ] **Adım 6:** Commit: `Sticky Notes: masaüstüne sabitleme ve oturumda başlatma`.

### Task 8: (Görev 8) Sticky Notes, GNOME eklentisi

**Dosyalar:**
- Oluştur:
  - `sticky-notes/gnome-extension/metadata.json`
    - `uuid`, `name` "Sticky Notes desktop helper"
    - `shell-version ["46","47","48","49"]`
    - `url` depo
  - `sticky-notes/gnome-extension/extension.js`
  - `sticky-notes/gnome-extension/README.md` (kısa, iki dilli)
- Test: `sticky-notes/gnome-extension/tests/check.sh`: `node --check` ile ESM sözdizimi denetimi ve `metadata.json` doğrulaması. Asıl davranış testi Görev 10'da.

**Davranış:**
- **enable():**
  - `launch.json` okunur. Dosya yoksa, `autostart` false ise ya da oturumda çoktan başlatıldıysa uygulama başlatılmaz.
  - D-Bus adı alınır ve `Launch(as args)` yöntemi açılır: uygulama çalışıyorsa argümanlar ona iletilir, çalışmıyorsa `argv + ["--gnome-managed"] + args` ile başlatılır.
  - Wayland'da başlatma `Meta.WaylandClient` ile yapılır: `new_subprocess` varsa o, yoksa `new` + `spawnv`. X11'de `Gio.Subprocess` kullanılır.
- **Pencere tanıma:** `global.display` `window-created` sinyaliyle. Wayland'da `client.owns_window(win)`, X11'de `win.get_pid() === pid`.
- **Yönetilen her pencere için:**
  - `win.stick()`.
  - Wayland'da `client.hide_from_window_list(win)`.
  - `win.lower()`; `raised` sinyalinde boşta yeniden `lower()`.
  - `notify::minimized` olursa `win.unminimize()`.
- **Uygulama çıkarsa:** Kod ≠ 0 ise 2 sn sonra yeniden başlatılır (en fazla 3 kez). Kod 0 ise yeniden başlatılmaz.
- **disable():** Tüm sinyaller kesilir, D-Bus adı bırakılır, uygulama sonlandırılmaz.
- **Test kipi:** `KARADAG_EXT_TEST=1` ortam değişkeni varsa iki yöntem daha açılır:
  - `WindowStates() -> s`: JSON listesi, her öğe `{"title","sticky","skipTaskbar","minimized","isLowest"}`.
  - `MinimizeAllNormal()`: yönetilenler dahil bütün normal pencereleri küçültür (Ubuntu'da Super+D'nin yaptığı).

- [ ] **Adım 1:** `check.sh`'yi yaz.

  Çalıştır: `bash sticky-notes/gnome-extension/tests/check.sh`

  Beklenen: FAIL (dosyalar yok).
- [ ] **Adım 2:** `metadata.json` ve `extension.js`'yi uygula. Sınıf `Extension`'dan türer (`resource:///org/gnome/shell/extensions/extension.js`).
- [ ] **Adım 3:** Çalıştır: `check.sh`. Beklenen: PASS.
- [ ] **Adım 4:** Commit: `Sticky Notes: GNOME yardımcı eklentisi`.

### Task 9: (Görev 9) Sticky Notes, paketleme

**Dosyalar:**
- Oluştur:
  - `sticky-notes/app/packaging/icon.svg`: sarı not kâğıdı, köşesi kıvrık. Bundan `icon.ico` (16–256 px) ve `icon.png` (256 px) üretilir; üretim betiği `packaging/make_icons.py` QtSvg ile.
  - `packaging/sticky-notes.spec`: PyInstaller, onedir.
    - `src/sticky_notes/qml` ve ikonlar dahil.
    - `console=False`, Windows'ta `icon.ico`.
  - `packaging/windows/installer.iss`: Inno Setup 6.
    - `PrivilegesRequired=lowest`
    - `DefaultDirName={localappdata}\Programs\StickyNotes`
    - Türkçe + İngilizce kurulum dili.
    - Başlat menüsü kısayolu ve kaldırıcı.
    - Varsayılan işaretli görev "Oturum açılınca başlat": `KaradagStickyNotes` Run değerini yazar.
    - Kaldırırken Run değerini siler.
    - Çıktı adı `StickyNotes-{#Version}-Setup`.
  - `packaging/linux/io.github.karadagabdi.StickyNotes.desktop` (`Name`, `Name[tr]`, `Exec=sticky-notes`, `Icon`, `Categories=Utility;`).
  - `packaging/linux/build-appimage.sh`
    - PyInstaller çıktısından `AppDir` kurar (`AppRun`, `.desktop`, ikon).
    - `appimagetool`'u sürüm sabitlenmiş adresten `build/tools/` altına indirir ve SHA256'sını denetler.
    - Çıktı: `dist/StickyNotes-$VERSION-x86_64.AppImage`.

- [ ] **Adım 1:** Bu makinede AppImage'ı derle.

  Çalıştır: `cd sticky-notes/app && .venv/bin/pip install pyinstaller && bash packaging/linux/build-appimage.sh`

  Beklenen: `dist/StickyNotes-1.0.0-x86_64.AppImage` oluşur.
- [ ] **Adım 2:** AppImage'ı çalıştır.

  Çalıştır: `XDG_CONFIG_HOME=$SCRATCH/c2 XDG_DATA_HOME=$SCRATCH/d2 dist/StickyNotes-1.0.0-x86_64.AppImage &`

  Sonra ekran görüntüsü al. Beklenen: not görünür; `$SCRATCH/c2/karadag-sticky-notes/launch.json` içinde `argv` AppImage yolunu taşır.
- [ ] **Adım 3:** Commit: `Sticky Notes: PyInstaller, Inno Setup ve AppImage paketleme`.

### Task 10: (Görev 10) Sticky Notes, CI, masaüstü testleri ve sürüm iş akışı

**Dosyalar:**
- Oluştur:
  - `.github/workflows/sticky-notes.yml`
  - `sticky-notes/app/tests_desktop/windows_pin_test.py`
  - `sticky-notes/app/tests_desktop/gnome_pin_test.sh`
  - `sticky-notes/app/tests_desktop/gnome_pin_test.py`

**İş akışı:**
- Tetikleyiciler: `sticky-notes/**` değişikliğinde `push` ve `pull_request`; `sticky-notes-v*` etiketi.
- İşler:
  1. `test`: matris `ubuntu-24.04` ve `windows-latest`, Python 3.12. `pip install -e .[dev]` sonra `pytest`; Linux'ta `QT_QPA_PLATFORM=offscreen`.
  2. `build-windows` (`windows-latest`): PyInstaller, `choco install innosetup`, `iscc`.
     - `windows_pin_test.py` paketlenmiş exe'yi geçici `APPDATA` ile çalıştırır.
     - Not penceresini `FindWindowW` / `EnumWindows` ile pid'den bulur ve şunları denetler:
       - `WS_EX_TOOLWINDOW` var ve sahip Progman,
       - `Shell.Application.ToggleDesktop()` (Win+D) ve ayrıca `MinimizeAll()` (Win+M) sonrası 1,5 sn içinde `IsWindowVisible` ve `not IsIconic`, dikdörtgen aynı,
       - Not Defteri'ni açınca notun z-sırası Not Defteri'nin altında.
     - Ekran görüntüsü artifact olarak yüklenir. Explorer çalışmıyorsa test **başarısız** olur, atlanmaz.
  3. `build-linux` (`ubuntu-22.04`): AppImage derlenir; `appimage --appimage-extract-and-run --version` çalışır.
  4. `gnome-test` (`ubuntu-24.04`):
     - `apt install gnome-shell xwayland dbus-x11`.
     - Eklenti `~/.local/share/gnome-shell/extensions/<uuid>` altına kopyalanır; `gsettings` ile etkinleştirilir; `launch.json` AppImage'ı göstersin.
     - `KARADAG_EXT_TEST=1 dbus-run-session -- gnome-shell --headless --wayland --virtual-monitor 1280x800` arka planda çalışır.
     - `gnome_pin_test.py` şunları denetler:
       - `WindowStates()` içinde notun `sticky`, `skipTaskbar` ve `isLowest` değerleri true,
       - `MinimizeAllNormal()` sonrası 1 sn içinde `minimized` false.
     - `gnome-screenshot` alınamıyorsa `org.gnome.Shell.Screenshot` kullanılır; görüntü artifact olarak yüklenir.
  5. `release`: yalnız etikette, diğer işler başarılıysa çalışır.
     - Eklenti zip'i `gnome-extensions pack` ile yapılır.
     - `gh release create $TAG --prerelease --title "Sticky Notes $VER (beta)"` exe, AppImage ve zip'i yükler.
     - Açıklama metni: indirme talimatları kısaca + README bağlantısı.

- [ ] **Adım 1:** İş akışını ve test betiklerini yaz.
- [ ] **Adım 2:** Yerelde biçim denetimi.

  Çalıştır: `python3 -c "import yaml,sys;yaml.safe_load(open('.github/workflows/sticky-notes.yml'))"` ve `bash -n tests_desktop/gnome_pin_test.sh`

  Beklenen: hata yok.
- [ ] **Adım 3:** Commit: `Sticky Notes: CI ve masaüstü testleri`.
- [ ] **Adım 4:** Dalı gönder ve CI'ı izle.

  Çalıştır: `git push -u origin apps` ve `gh run watch`

  Beklenen: `test`, `build-windows`, `build-linux` ve `gnome-test` yeşil. Kırmızı olanlar düzeltilir. Ekran görüntüsü artifact'larına bakılır; Windows görüntüsünde Win+D sonrası not görünür olmalı.

### Task 11: (Görev 11) Habit Tracker, iskelet ve alışkanlık dosyaları

**Dosyalar:**
- Kopyala ve kimlikleri değiştir: Görev 2, 3, 6 ve 7'deki şu modüller `habit-tracker/app/src/habit_tracker/` altına:
  - `paths.py`, `files.py` (yalnız `write_text`, `read_text`, `obsidian_vault`, `trash_file`)
  - `geometry.py`, `single_instance.py`, `tray.py`, `autostart.py`, `desktop/`
  - `pyproject.toml`: ad `karadag-habit-tracker`, komut `habit-tracker`.
- Oluştur: `src/habit_tracker/habits.py`. Bu, `habit-tracker/plasma-widget/contents/code/ht.py`'nin modül hâli; davranış aynı.
- Test: `tests/test_habits.py` ve kopyalanan modüllerin testleri (kimlikler değişmiş hâliyle).

**Arayüzler (üretir):**
- `@dataclass Habit(file: Path, title: str, entries: set[str])`
- `habits.list_habits(folder: Path) -> list[Habit]`
- `habits.toggle(path: Path, day: str) -> None`
- `habits.add(folder: Path, title: str) -> Path`
- `habits.rename(path: Path, title: str) -> Path`
- `habits.delete(path: Path) -> None`
- `habits.mirror(table: Path, folder: Path, first: str, last: str, color: str, title: str) -> bool`: dosya değiştiyse `True`.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_add_numbers_files(tmp_path): add(tmp_path, "Kitap"); assert add(tmp_path, "Spor").name == "02 Spor.md"
  def test_toggle_roundtrip(tmp_path): p = add(tmp_path, "K"); toggle(p, "2026-11-03"); assert list_habits(tmp_path)[0].entries == {"2026-11-03"}; toggle(p, "2026-11-03"); assert list_habits(tmp_path)[0].entries == set()
  def test_rename_keeps_number(tmp_path): p = add(tmp_path, "K"); assert rename(p, "Kitap Okuma").name == "01 Kitap Okuma.md"
  def test_crlf_and_bom(tmp_path): p = tmp_path/"01 A.md"; p.write_bytes("﻿---\r\ntitle: A\r\nentries:\r\n  - 2026-11-01\r\n---\r\n".encode()); assert list_habits(tmp_path)[0].entries == {"2026-11-01"}
  def test_mirror_canvas(tmp_path): ...  # .obsidian + Takvim/Alışkanlıklar + canvas; mirror → first/last/color/başlık güncellendi, True; ikinci çağrı False
  def test_mirror_rel_path_uses_slashes(tmp_path): ...  # rel yol "/" ile karşılaştırılır (Windows'ta "\\" olmamalı)
  def test_delete_into_vault_trash(tmp_path): ...
  ```
- [ ] **Adım 2:** Çalıştır: `.venv/bin/pytest -q tests/test_habits.py`. Beklenen: FAIL.
- [ ] **Adım 3:** `habits.py`'yi uygula. `ht.py` mantığı taşınır; `print`/`sys.exit` yerine değer döndürülür ve istisna atılır. CRLF ve BOM okunurken tanınır, yazarken korunur.
- [ ] **Adım 4:** Çalıştır: `.venv/bin/pytest -q`. Beklenen: hepsi PASS.
- [ ] **Adım 5:** Commit: `Habit Tracker: iskelet ve alışkanlık dosyaları`.

### Task 12: (Görev 12) Habit Tracker, tablo modeli ve tarihler

**Dosyalar:**
- Oluştur: `src/habit_tracker/state.py`, `src/habit_tracker/dates.py`, `src/habit_tracker/board.py`
- Test: `tests/test_dates.py`, `tests/test_board.py`

**Arayüzler (üretir):**
- `AppState` (state.json):
  - `version=1`
  - `habit_dir=""`, `start_date=""` (boş = bu hafta), `day_count=7`
  - `obsidian_table=""`, `color="#4CAF50"`
  - `autostart=True`, `gnome_notice_shown=False`
  - `x=120, y=120, w=520, h=260`

  `load`/`save` Görev 3'teki kurallarla çalışır.
- `dates.monday(d: date) -> date`
- `dates.days(start: date | None, count: int, today: date) -> list[date]`
- `dates.range_title(a: date, b: date, lang: str) -> str`: `ceviri.js`'deki `aralik` ile aynı kurallar. Örnekler:
  - TR: "1–30 Kasım", "29 Kasım – 5 Aralık"
  - EN: "November 1–7", "November 29 – December 5"
- `class Board(QObject)`:
  - Kurucu: `Board(state_path: Path, today: Callable[[], date] = date.today, poll_ms=5000, mirror_delay_ms=400)`
  - Özellikler: `habits` (list[dict]: file, title, done: list[bool]), `days` (list[str] ISO), `dayLabels`, `title`, `color`, `error`, `editing`.
  - Yuvalar: `toggle(file, iso)`, `addHabit(title)`, `renameHabit(file, title)`, `deleteHabit(file)`, `shift(n)`, `thisWeek()`, `addDay()`, `removeDay()` (en az 1 gün), `setSettings(habit_dir, table, color, day_count)`.
  - Tarih aralığı, renk ya da başlık değişince ve `obsidian_table` doluysa 400 ms sonra `habits.mirror` çağrılır.
  - Klasör okunamazsa `error` dolar; widget'taki `cantRead` mesajı.

- [ ] **Adım 1:** Başarısız testleri yaz.

  ```python
  def test_days_default_this_week(): assert days(None, 7, date(2026,12,3))[0] == date(2026,11,30)
  def test_title_tr_same_month(): assert range_title(date(2026,11,1), date(2026,11,30), "tr") == "1–30 Kasım"
  def test_title_en_cross_month(): assert range_title(date(2026,11,29), date(2026,12,5), "en") == "November 29 – December 5"
  def test_add_day_mirrors_table(qtbot, tmp_path): ...  # kasa + canvas; board.addDay() → canvas'ta lastDisplayedDate bir gün ileri
  def test_toggle_updates_habits(qtbot, tmp_path): ...
  def test_remove_day_keeps_one(qtbot, tmp_path): ...  # day_count=1; removeDay → hâlâ 1
  def test_unreadable_folder_sets_error(qtbot, tmp_path): ...
  ```
- [ ] **Adım 2:** Çalıştır: `.venv/bin/pytest -q tests/test_dates.py tests/test_board.py`. Beklenen: FAIL.
- [ ] **Adım 3:** Uygula. Ay adları sabit TR/EN listelerinden gelir; sistem yereline bağlı değildir, böylece test her makinede aynı sonucu verir.
- [ ] **Adım 4:** Çalıştır: `.venv/bin/pytest -q`. Beklenen: PASS.
- [ ] **Adım 5:** Commit: `Habit Tracker: tablo modeli ve tarihler`.

### Task 13: (Görev 13) Habit Tracker, arayüz ve giriş noktası

**Dosyalar:**
- Oluştur:
  - `src/habit_tracker/i18n.py`: widget `ceviri.js` anahtarlarının hepsi + Görev 6'daki `settings quit startAtLogin choose useDefault gnomeTitle gnomeBody`.
    - `folderHint`'teki widget yolu yerine uygulamanın varsayılan klasörü yazılır.
    - `gnomeBody`'de uygulama adı "Habit Tracker" olur.
  - `src/habit_tracker/__main__.py`: Görev 6 ile aynı yapı. İkinci kopya tabloyu öne getirmez, bir şey yapmaz.
  - `qml/Board.qml`, `qml/Settings.qml`, `qml/Button.qml`
- Test: `tests/test_i18n.py`, `tests/test_qml_smoke.py`

**Board.qml:**
- Görünüm ve etkileşim `habit-tracker/plasma-widget/contents/ui/main.qml` ile aynı:
  - başlıkta ‹ Bu hafta › ve düzenle kalemi,
  - düzenleme kipinde gün ekle/çıkar, satır ekle, yeniden adlandır, iki tıkla sil,
  - bugün vurgulu.
- Taşıma ve boyutlandırma Görev 6'daki gibi: başlık şeridinden `startSystemMove`, köşe ve kenarlardan `startSystemResize`.
- Ayarlar düğmesi başlıktadır.

**Settings.qml:** Alışkanlık klasörü (+ Varsayılan), Obsidian tablosu (`*.md *.canvas`, + Tabloyu bağlama), renk (ColorDialog), gün sayısı (1–60), oturum açılınca başlat, Çıkış. İpuçları widget'taki metinlerle aynı.

- [ ] **Adım 1:** Başarısız testleri yaz: TR/EN anahtar eşitliği; QML'ler uyarısız yükleniyor.
- [ ] **Adım 2:** Çalıştır: `QT_QPA_PLATFORM=offscreen .venv/bin/pytest -q`. Beklenen: FAIL.
- [ ] **Adım 3:** Uygula.
- [ ] **Adım 4:** Çalıştır: aynı komut. Beklenen: PASS.
- [ ] **Adım 5:** Bu makinede elle dene. Geçici XDG klasörleriyle aç, alışkanlık ekle, hücre işaretle, gün ekle; Wayland ve xcb'de ekran görüntüsü al.

  Beklenen:
  - `habits/01 ….md` dosyasında `entries` güncellenir,
  - tablo widget'takiyle aynı görünür.
- [ ] **Adım 6:** Commit: `Habit Tracker: QML arayüz`.

### Task 14: (Görev 14) Habit Tracker, eklenti, paketleme ve CI

**Dosyalar:**
- Kopyala ve kimlikleri değiştir:
  - Görev 8 → `habit-tracker/gnome-extension/`: UUID, D-Bus adı, `launch.json` yolu `karadag-habit-tracker`.
  - Görev 9 → `habit-tracker/app/packaging/`:
    - ikon: yeşil 3×3 ızgara, bazı kareler dolu,
    - adlar `HabitTracker`, Run değeri `KaradagHabitTracker`.
  - Görev 10 → `.github/workflows/habit-tracker.yml` ve `habit-tracker/app/tests_desktop/`: etiket `habit-tracker-v*`, sürüm başlığı "Habit Tracker $VER (beta)".

- [ ] **Adım 1:** Kopyala ve uyarla; `check.sh`'yi ve `pytest`'i çalıştır. Beklenen: PASS.
- [ ] **Adım 2:** AppImage'ı yerelde derle ve aç (Görev 9, Adım 1–2 gibi). Beklenen: tablo görünür.
- [ ] **Adım 3:** Commit: `Habit Tracker: GNOME eklentisi, paketleme ve CI`.
- [ ] **Adım 4:** Gönder ve CI'ı izle: `git push` ve `gh run watch`. Beklenen: dört iş yeşil, ekran görüntüleri doğru.

### Task 15: (Görev 15) README'ler ve sürümler

**Dosyalar:**
- Değiştir: `README.md`, `README.tr.md`, `sticky-notes/README.md`, `habit-tracker/README.md`

**İçerik (iki dilde):**
- Kök README'de iki uygulama + widget'lar tablosu ve her biri için sürüm sayfası bağlantısı.
- Her klasörün README'sinde:
  - Windows kurulumu ve SmartScreen "Ek bilgi → Yine de çalıştır" adımı.
  - Linux kurulumu: AppImage'a çalıştırma izni (`chmod +x` ya da dosya yöneticisinde Özellikler → Çalıştırılabilir).
  - GNOME kurulumu:
    1. AppImage'ı bir kez aç.
    2. `gnome-extensions install <zip>`.
    3. Oturumu kapatıp aç.
    4. Uzantılar uygulamasından eklentiyi aç.
  - Denenen ortamlar: CI'da GNOME 46 ve Windows Server ortamı. Gerçek Windows 10/11 ve daha yeni GNOME sürümleri için geri bildirim isteği. Sürümler beta.
  - Plasma kullanıcılarına widget önerisi.
  - Obsidian'la birlikte kullanım (isteğe bağlı).
  - Kaldırma adımları.

- [ ] **Adım 1:** README'leri yaz. Doğrula: `grep -c "AppImage" README.md README.tr.md` her biri ≥ 1; bağlantılar `https://github.com/karadagabdi/plasma-widgetlari/releases` biçiminde.
- [ ] **Adım 2:** Commit: `README: uygulamaların kurulumu`.
- [ ] **Adım 3:** `apps` dalını `main`'e birleştir ve gönder (`git checkout main && git merge --ff-only apps && git push`). Beklenen: CI yeşil.
- [ ] **Adım 4:** **Kullanıcı onayından sonra** etiketleri gönder.

  Çalıştır: `git tag sticky-notes-v1.0.0 && git tag habit-tracker-v1.0.0 && git push origin sticky-notes-v1.0.0 habit-tracker-v1.0.0`

  Sonra `gh run watch` ile izle. Beklenen: iki pre-release sayfası, her birinde üç dosya.
