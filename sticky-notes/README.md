# Sticky Notes · Yapışkan Notlar

**English** · [Türkçe](#türkçe)

Notes that live on your desktop, behind your windows, like part of the wallpaper. Press "Show Desktop" and they are still there.

This folder holds two versions of the same note:

| | For | Folder |
|---|---|---|
| **App** | Windows 10/11 and Linux (GNOME, Ubuntu and others) | [`app/`](app/) + [`gnome-extension/`](gnome-extension/) |
| **Plasma widget** | KDE Plasma 6 | [`plasma-widget/`](plasma-widget/) |

> **Beta.** The app's desktop behaviour is tested automatically on Windows Server 2025 (the Windows 11 24H2 base) and on GNOME 46 (Ubuntu 24.04), not yet on many real computers. If something looks wrong, please [open an issue](https://github.com/karadagabdi/plasma-widgetlari/issues).

## Download

Get the files from the [**Releases page**](https://github.com/karadagabdi/plasma-widgetlari/releases) (the "Sticky Notes" release):

| System | File |
|---|---|
| Windows 10/11 | `StickyNotes-<version>-Setup.exe` |
| Linux (64-bit) | `StickyNotes-<version>-x86_64.AppImage` |
| GNOME helper | `sticky-notes@karadagabdi.github.io.zip` |

## Install on Windows

1. Run `StickyNotes-<version>-Setup.exe`. It installs for your user only, no admin rights needed.
2. Windows may say **"Windows protected your PC"**, because the app is not code-signed. Click **More info → Run anyway**.
3. Leave **Start at login** ticked if you want your notes back after every restart.

Uninstall: **Settings → Apps → Installed apps → Sticky Notes → Uninstall**. Your note files are kept.

## Install on Linux

1. Download the `.AppImage`.
2. Make it executable: right-click → **Properties → Permissions → Allow executing as program**, or in a terminal:
   ```bash
   chmod +x StickyNotes-*-x86_64.AppImage
   ```
3. Double-click it. A first note appears.

Keep the AppImage where it is (for example in `~/Applications`): "Start at login" runs that file. To uninstall, untick **Start at login** in the settings, quit, and delete the file.

### GNOME (Ubuntu, Fedora…): install the helper extension

GNOME's **Super+D** ("hide all windows") would hide the notes too. The small helper extension keeps them on the desktop and minimizes only your other windows.

1. Open the app once (step 3 above).
2. Download `sticky-notes@karadagabdi.github.io.zip` and run:
   ```bash
   gnome-extensions install --force sticky-notes@karadagabdi.github.io.zip
   ```
3. Log out and back in.
4. Turn it on:
   ```bash
   gnome-extensions enable sticky-notes@karadagabdi.github.io
   ```
   or with the **Extensions** app.

Until the extension is on, the app shows a short reminder once.

### KDE Plasma

On Plasma, use the [Plasma widget](plasma-widget/) instead: Plasma's "Show Desktop" hides apps, but not widgets. How to install it is in the [main README](../README.md#plasma-widgets).

## Using the app

Everything is on the note itself. The buttons appear when the mouse is over it.

| Action | How |
|---|---|
| Move | Drag the colored bar at the top |
| Resize | Drag any edge or the bottom-right corner |
| Duplicate | ⧉ (copies text and color) |
| New empty note | ＋, or the tray icon → **New empty note** |
| Color | Color button → one of 7 colors |
| Delete | 🗑, then ✔ within 3 seconds |
| Font size | `Ctrl` + mouse wheel, or `Ctrl` + `+` / `-` |
| Settings | ⚙ on the note, or the tray icon |

Opening the app again while it is running creates a new note. The app follows your system language (Turkish or English).

### Where notes are saved

Each note is a Markdown file named after its first line:

- Windows: `%APPDATA%\karadag\sticky-notes\notes`
- Linux: `~/.local/share/karadag-sticky-notes/notes`

In **Settings** you can pick another folder, for example a `Notes` folder in your [Obsidian](https://obsidian.md) vault. Changes made in another editor show up on the note within 2 seconds. Deleted notes go to the vault's `.trash` folder, or to the system trash outside a vault.

## For developers

```bash
cd sticky-notes/app
python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'
.venv/bin/pytest -q          # unit tests
.venv/bin/sticky-notes       # run from source
```

Builds and desktop tests run in [GitHub Actions](../.github/workflows/sticky-notes.yml). Pushing a tag `sticky-notes-vX.Y.Z` publishes a release.

---

<a id="türkçe"></a>

## Türkçe

Masaüstünde, pencerelerin arkasında, duvar kâğıdının bir parçası gibi duran notlar. "Masaüstünü göster"e bastığında da yerlerinde kalırlar.

Bu klasörde aynı notun iki sürümü var:

| | Nerede çalışır | Klasör |
|---|---|---|
| **Uygulama** | Windows 10/11 ve Linux (GNOME, Ubuntu ve diğerleri) | [`app/`](app/) + [`gnome-extension/`](gnome-extension/) |
| **Plasma widget'ı** | KDE Plasma 6 | [`plasma-widget/`](plasma-widget/) |

> **Beta.** Uygulamanın masaüstü davranışı Windows Server 2025 (Windows 11 24H2 tabanı) ve GNOME 46 (Ubuntu 24.04) üzerinde otomatik olarak test ediliyor; henüz çok sayıda gerçek bilgisayarda denenmedi. Bir sorun görürsen lütfen [bir issue aç](https://github.com/karadagabdi/plasma-widgetlari/issues).

### İndirme

Dosyaları [**Releases sayfasından**](https://github.com/karadagabdi/plasma-widgetlari/releases) al ("Sticky Notes" sürümü):

| Sistem | Dosya |
|---|---|
| Windows 10/11 | `StickyNotes-<sürüm>-Setup.exe` |
| Linux (64 bit) | `StickyNotes-<sürüm>-x86_64.AppImage` |
| GNOME yardımcısı | `sticky-notes@karadagabdi.github.io.zip` |

### Windows'a kurulum

1. `StickyNotes-<sürüm>-Setup.exe` dosyasını çalıştır. Yalnızca senin kullanıcına kurulur, yönetici izni gerekmez.
2. Uygulama kod imzalı olmadığı için Windows **"Windows bilgisayarınızı korudu"** diyebilir. **Ek bilgi → Yine de çalıştır**'a tıkla.
3. Her açılışta notların gelsin istiyorsan **Oturum açılınca başlat** seçili kalsın.

Kaldırmak için: **Ayarlar → Uygulamalar → Yüklü uygulamalar → Sticky Notes → Kaldır**. Not dosyaların silinmez.

### Linux'a kurulum

1. `.AppImage` dosyasını indir.
2. Çalıştırılabilir yap: sağ tık → **Özellikler → İzinler → Program olarak çalıştırmaya izin ver**, ya da terminalde:
   ```bash
   chmod +x StickyNotes-*-x86_64.AppImage
   ```
3. Çift tıkla. İlk not açılır.

AppImage dosyasını yerinde bırak (örneğin `~/Applications` içinde): "Oturum açılınca başlat" bu dosyayı çalıştırır. Kaldırmak için ayarlardan **Oturum açılınca başlat**'ı kapat, uygulamadan çık ve dosyayı sil.

#### GNOME (Ubuntu, Fedora…): yardımcı eklentiyi kur

GNOME'un **Super+D** kısayolu ("tüm pencereleri gizle") notları da gizler. Küçük yardımcı eklenti notları masaüstünde tutar, yalnızca diğer pencerelerini küçültür.

1. Uygulamayı bir kez aç (yukarıdaki 3. adım).
2. `sticky-notes@karadagabdi.github.io.zip` dosyasını indir ve çalıştır:
   ```bash
   gnome-extensions install --force sticky-notes@karadagabdi.github.io.zip
   ```
3. Oturumu kapatıp yeniden aç.
4. Eklentiyi aç:
   ```bash
   gnome-extensions enable sticky-notes@karadagabdi.github.io
   ```
   ya da **Eklentiler** uygulamasından.

Eklenti açılana kadar uygulama bir kez kısa bir hatırlatma gösterir.

#### KDE Plasma

Plasma'da bunun yerine [Plasma widget'ını](plasma-widget/) kullan: Plasma'nın "Masaüstünü göster"i uygulamaları gizler, widget'ları gizlemez. Kurulumu [ana README](../README.tr.md#plasma-widgetları) içinde.

### Kullanım

Her şey notun üzerinde. Fare notun üstüne gelince düğmeler görünür.

| İşlem | Nasıl |
|---|---|
| Taşı | Üstteki renkli çubuktan sürükle |
| Boyutlandır | Herhangi bir kenarı ya da sağ alt köşeyi sürükle |
| Çoğalt | ⧉ (yazıyı ve rengi kopyalar) |
| Yeni boş not | ＋, ya da tepsi simgesi → **Yeni boş not** |
| Renk | Renk düğmesi → 7 renkten biri |
| Sil | 🗑, sonra 3 saniye içinde ✔ |
| Yazı boyutu | `Ctrl` + fare tekerleği, ya da `Ctrl` + `+` / `-` |
| Ayarlar | Nottaki ⚙ ya da tepsi simgesi |

Uygulama çalışırken yeniden açarsan yeni bir not oluşur. Uygulama sistem dilini kullanır (Türkçe ya da İngilizce).

#### Notlar nereye kaydedilir

Her not, ilk satırının adını taşıyan bir Markdown dosyasıdır:

- Windows: `%APPDATA%\karadag\sticky-notes\notes`
- Linux: `~/.local/share/karadag-sticky-notes/notes`

**Ayarlar**'dan başka bir klasör seçebilirsin, örneğin [Obsidian](https://obsidian.md) kasandaki `Notlar` klasörü. Başka bir düzenleyicide yaptığın değişiklikler 2 saniye içinde nota yansır. Silinen notlar kasanın `.trash` klasörüne, kasa dışındaysa sistemin çöp kutusuna gider.

### Geliştiriciler için

```bash
cd sticky-notes/app
python3 -m venv .venv && .venv/bin/pip install -e '.[dev]'
.venv/bin/pytest -q          # birim testleri
.venv/bin/sticky-notes       # kaynaktan çalıştır
```

Paketleme ve masaüstü testleri [GitHub Actions](../.github/workflows/sticky-notes.yml) üzerinde çalışır. `sticky-notes-vX.Y.Z` etiketini göndermek bir sürüm yayınlar.
