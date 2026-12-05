# Habit Tracker · Alışkanlık Takibi

**English** · [Türkçe](#türkçe)

Tick off daily habits on a small table that lives on your desktop, behind your windows. It works on its own; it can also sync with the [Habit Tracker 21](https://github.com/zincplusplus/habit-tracker) plugin of [Obsidian](https://obsidian.md).

This folder holds two versions of the same tracker:

| | For | Folder |
|---|---|---|
| **App** | Windows 10/11 and Linux (GNOME, Ubuntu and others) | [`app/`](app/) + [`gnome-extension/`](gnome-extension/) |
| **Plasma widget** | KDE Plasma 6 | [`plasma-widget/`](plasma-widget/) |

> **Beta.** The app's desktop behaviour is tested automatically on Windows Server 2025 (the Windows 11 24H2 base) and on GNOME 46 (Ubuntu 24.04), not yet on many real computers. If something looks wrong, please [open an issue](https://github.com/karadagabdi/plasma-widgetlari/issues).

## Download

Get the files from the [**Releases page**](https://github.com/karadagabdi/plasma-widgetlari/releases) (the "Habit Tracker" release):

| System | File |
|---|---|
| Windows 10/11 | `HabitTracker-<version>-Setup.exe` |
| Linux (64-bit) | `HabitTracker-<version>-x86_64.AppImage` |
| GNOME helper | `habit-tracker@karadagabdi.github.io.zip` |

## Install on Windows

1. Run `HabitTracker-<version>-Setup.exe`. It installs for your user only, no admin rights needed.
2. Windows may say **"Windows protected your PC"**, because the app is not code-signed. Click **More info → Run anyway**.
3. Leave **Start at login** ticked if you want the table back after every restart.

Uninstall: **Settings → Apps → Installed apps → Habit Tracker → Uninstall**. Your habit files are kept.

## Install on Linux

1. Download the `.AppImage`.
2. Make it executable: right-click → **Properties → Permissions → Allow executing as program**, or in a terminal:
   ```bash
   chmod +x HabitTracker-*-x86_64.AppImage
   ```
3. Double-click it.

Keep the AppImage where it is (for example in `~/Applications`): "Start at login" runs that file. To uninstall, untick **Start at login** in the settings, quit, and delete the file.

### GNOME (Ubuntu, Fedora…): install the helper extension

GNOME's **Super+D** ("hide all windows") would hide the table too. The small helper extension keeps it on the desktop and minimizes only your other windows.

1. Open the app once (step 3 above).
2. Download `habit-tracker@karadagabdi.github.io.zip` and run:
   ```bash
   gnome-extensions install --force habit-tracker@karadagabdi.github.io.zip
   ```
3. Log out and back in.
4. Turn it on:
   ```bash
   gnome-extensions enable habit-tracker@karadagabdi.github.io
   ```
   or with the **Extensions** app.

Until the extension is on, the app shows a short reminder once.

### KDE Plasma

On Plasma, use the [Plasma widget](plasma-widget/) instead: Plasma's "Show Desktop" hides apps, but not widgets. How to install it is in the [main README](../README.md#plasma-widgets).

## Using the app

1. Click ✏️ (top right) to enter edit mode.
2. Type a habit name in the box at the bottom and press Enter.
3. Click ✔ to leave edit mode, then click a cell to mark a day.

Today's column is highlighted. Drag the title row to move the table; drag any edge to resize it.

In edit mode you can also:

- **Rename** a habit: click its name
- **Delete** a habit: 🗑, then click again to confirm (the file goes to the trash)
- **Add / remove days (columns):** ＋ / － next to the day headers (1 to 31 days)
- **Move through dates:** ◀ previous period · 📅 this week · ▶ next period
- **Settings:** ⚙ (also in the tray icon menu): habit folder, Obsidian table, mark color, start at login

The app follows your system language (Turkish or English).

### Where habits are saved

Each habit is a small Markdown file:

- Windows: `%APPDATA%\karadag\habit-tracker\habits`
- Linux: `~/.local/share/karadag-habit-tracker/habits`

```markdown
---
title: Reading
entries:
  - 2026-11-01
  - 2026-11-02
---
```

### Optional: Obsidian

This is the format of Obsidian's Habit Tracker 21 plugin, so the app can show the same table:

1. **Settings → Habit folder:** pick the folder your Habit Tracker 21 code block points to (its `path`). Marks then sync both ways; changes made in Obsidian show up within 5 seconds.
2. **Settings → Obsidian table** (optional): pick the note (`.md`) or canvas (`.canvas`) that holds the table. Changing days or dates in the app then updates that table's date range, and the heading right above it gets the new title (e.g. `## November 1–30`).

Deleted habits go to the vault's `.trash` folder, as in Obsidian.

## For developers

```bash
cd habit-tracker/app
python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'
.venv/bin/pytest -q          # unit tests
.venv/bin/habit-tracker      # run from source
```

Builds and desktop tests run in [GitHub Actions](../.github/workflows/habit-tracker.yml). Pushing a tag `habit-tracker-vX.Y.Z` publishes a release.

---

<a id="türkçe"></a>

## Türkçe

Masaüstünde, pencerelerin arkasında duran küçük bir tabloda günlük alışkanlıklarını işaretle. Tek başına çalışır; istersen [Obsidian](https://obsidian.md)'ın [Habit Tracker 21](https://github.com/zincplusplus/habit-tracker) eklentisiyle de eşitlenir.

Bu klasörde aynı takipçinin iki sürümü var:

| | Nerede çalışır | Klasör |
|---|---|---|
| **Uygulama** | Windows 10/11 ve Linux (GNOME, Ubuntu ve diğerleri) | [`app/`](app/) + [`gnome-extension/`](gnome-extension/) |
| **Plasma widget'ı** | KDE Plasma 6 | [`plasma-widget/`](plasma-widget/) |

> **Beta.** Uygulamanın masaüstü davranışı Windows Server 2025 (Windows 11 24H2 tabanı) ve GNOME 46 (Ubuntu 24.04) üzerinde otomatik olarak test ediliyor; henüz çok sayıda gerçek bilgisayarda denenmedi. Bir sorun görürsen lütfen [bir issue aç](https://github.com/karadagabdi/plasma-widgetlari/issues).

### İndirme

Dosyaları [**Releases sayfasından**](https://github.com/karadagabdi/plasma-widgetlari/releases) al ("Habit Tracker" sürümü):

| Sistem | Dosya |
|---|---|
| Windows 10/11 | `HabitTracker-<sürüm>-Setup.exe` |
| Linux (64 bit) | `HabitTracker-<sürüm>-x86_64.AppImage` |
| GNOME yardımcısı | `habit-tracker@karadagabdi.github.io.zip` |

### Windows'a kurulum

1. `HabitTracker-<sürüm>-Setup.exe` dosyasını çalıştır. Yalnızca senin kullanıcına kurulur, yönetici izni gerekmez.
2. Uygulama kod imzalı olmadığı için Windows **"Windows bilgisayarınızı korudu"** diyebilir. **Ek bilgi → Yine de çalıştır**'a tıkla.
3. Her açılışta tablo gelsin istiyorsan **Oturum açılınca başlat** seçili kalsın.

Kaldırmak için: **Ayarlar → Uygulamalar → Yüklü uygulamalar → Habit Tracker → Kaldır**. Alışkanlık dosyaların silinmez.

### Linux'a kurulum

1. `.AppImage` dosyasını indir.
2. Çalıştırılabilir yap: sağ tık → **Özellikler → İzinler → Program olarak çalıştırmaya izin ver**, ya da terminalde:
   ```bash
   chmod +x HabitTracker-*-x86_64.AppImage
   ```
3. Çift tıkla.

AppImage dosyasını yerinde bırak (örneğin `~/Applications` içinde): "Oturum açılınca başlat" bu dosyayı çalıştırır. Kaldırmak için ayarlardan **Oturum açılınca başlat**'ı kapat, uygulamadan çık ve dosyayı sil.

#### GNOME (Ubuntu, Fedora…): yardımcı eklentiyi kur

GNOME'un **Super+D** kısayolu ("tüm pencereleri gizle") tabloyu da gizler. Küçük yardımcı eklenti tabloyu masaüstünde tutar, yalnızca diğer pencerelerini küçültür.

1. Uygulamayı bir kez aç (yukarıdaki 3. adım).
2. `habit-tracker@karadagabdi.github.io.zip` dosyasını indir ve çalıştır:
   ```bash
   gnome-extensions install --force habit-tracker@karadagabdi.github.io.zip
   ```
3. Oturumu kapatıp yeniden aç.
4. Eklentiyi aç:
   ```bash
   gnome-extensions enable habit-tracker@karadagabdi.github.io
   ```
   ya da **Eklentiler** uygulamasından.

Eklenti açılana kadar uygulama bir kez kısa bir hatırlatma gösterir.

#### KDE Plasma

Plasma'da bunun yerine [Plasma widget'ını](plasma-widget/) kullan: Plasma'nın "Masaüstünü göster"i uygulamaları gizler, widget'ları gizlemez. Kurulumu [ana README](../README.tr.md#plasma-widgetları) içinde.

### Kullanım

1. Sağ üstteki ✏️ simgesine basıp düzenleme kipine geç.
2. Alttaki kutuya bir alışkanlık adı yaz ve Enter'a bas.
3. ✔ ile düzenleme kipinden çık, sonra bir hücreye tıklayıp o günü işaretle.

Bugünün sütunu vurgulu görünür. Tabloyu taşımak için başlık satırından sürükle; boyutlandırmak için herhangi bir kenarından sürükle.

Düzenleme kipinde ayrıca şunları yapabilirsin:

- **Yeniden adlandır:** alışkanlığın adına tıkla
- **Sil:** 🗑, sonra onaylamak için tekrar tıkla (dosya çöp kutusuna gider)
- **Gün (sütun) ekle / çıkar:** gün başlıklarının yanındaki ＋ / － (1 ile 31 gün arası)
- **Tarihte gez:** ◀ önceki dönem · 📅 bu hafta · ▶ sonraki dönem
- **Ayarlar:** ⚙ (tepsi simgesinin menüsünde de var): alışkanlık klasörü, Obsidian tablosu, işaret rengi, oturum açılınca başlat

Uygulama sistem dilini kullanır (Türkçe ya da İngilizce).

#### Alışkanlıklar nereye kaydedilir

Her alışkanlık küçük bir Markdown dosyasıdır:

- Windows: `%APPDATA%\karadag\habit-tracker\habits`
- Linux: `~/.local/share/karadag-habit-tracker/habits`

```markdown
---
title: Kitap Okuma
entries:
  - 2026-11-01
  - 2026-11-02
---
```

#### İsteğe bağlı: Obsidian

Bu, Obsidian'ın Habit Tracker 21 eklentisinin biçimidir; bu yüzden uygulama aynı tabloyu gösterebilir:

1. **Ayarlar → Alışkanlık klasörü:** Habit Tracker 21 kod bloğunun gösterdiği klasörü (`path`) seç. İşaretler iki yönde eşitlenir; Obsidian'da yaptığın değişiklik 5 saniye içinde gelir.
2. **Ayarlar → Obsidian tablosu** (isteğe bağlı): tablonun bulunduğu notu (`.md`) ya da canvas'ı (`.canvas`) seç. Uygulamada gün ekleyip çıkardığında ya da tarihte gezdiğinde o tablonun tarih aralığı güncellenir, hemen üstündeki başlık da yeni aralığı alır (ör. `## 1–30 Kasım`).

Silinen alışkanlıklar, Obsidian'daki gibi kasanın `.trash` klasörüne gider.

### Geliştiriciler için

```bash
cd habit-tracker/app
python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'
.venv/bin/pytest -q          # birim testleri
.venv/bin/habit-tracker      # kaynaktan çalıştır
```

Paketleme ve masaüstü testleri [GitHub Actions](../.github/workflows/habit-tracker.yml) üzerinde çalışır. `habit-tracker-vX.Y.Z` etiketini göndermek bir sürüm yayınlar.
