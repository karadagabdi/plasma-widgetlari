# LSD System Monitor · LSD Sistem İzleyici

**English** · [Türkçe](#türkçe)

The [MX-LSD](https://www.deviantart.com/charley166/art/LSD-conky-config-v2-0-392188352) theme of MX Conky as a KDE Plasma 6 widget. Under Wayland, conky runs as an ordinary window and slides around like one; this widget stays embedded in the desktop like the clock.

On an LSD molecule it shows:

- the time (12- or 24-hour, following your system)
- a CPU ring, with the value travelling around it as in the original
- RAM use, disk used on `/home`, battery level
- CPU temperature, red from 65 °C (read from `k10temp`/`coretemp`, so it also works where conky showed 0 °C)

Click it to open the same calendar as Plasma's Digital Clock. The 📌 pin in its header keeps it open.

## Install

```bash
./install.sh lsd-monitor
```

Then right-click the desktop → **Add Widgets…** → "LSD System Monitor". Needs `python3`.

### Artwork and font

The molecule image (© charley166) and the Zekton font (© Ray Larabie, Typodermic, freeware) are not under this repository's MIT license, so they are not in the repository. `install.sh` runs [`hazirla.sh`](hazirla.sh), which copies them from MX Conky's MX-LSD theme:

1. `/usr/share/mx-conky-data/themes/MX-LSD` (package `mx-conky-data-themes`, MX Linux)
2. `~/.conky/MX-LSD` (the copy MX Conky makes)

Without MX Conky, download `lsd.png` from the DeviantArt link above, put it in a folder (optionally with `fonts/Zekton.ttf` and `fonts/Zekton_Bold.ttf`) and run:

```bash
./lsd-monitor/hazirla.sh <folder>
./install.sh lsd-monitor
```

Without the font, the system font is used.

## Files

| File | What it does |
|---|---|
| `contents/ui/Yuz.qml` | The face: molecule, texts and CPU ring (Plasma-free QtQuick) |
| `contents/ui/main.qml` | Reads the values every 2 s, opens the calendar on click |
| `contents/ui/Takvim.qml` | The calendar popup |
| `contents/code/durum.py` | Reads CPU, RAM, disk, battery and temperature from `/proc` and `/sys`, prints JSON |

---

## Türkçe

MX Conky'nin [MX-LSD](https://www.deviantart.com/charley166/art/LSD-conky-config-v2-0-392188352) teması, KDE Plasma 6 widget'ı olarak. Wayland'de conky sıradan bir pencere gibi çalışır ve pencere gibi kayar; bu widget ise saat gibi masaüstüne gömülü kalır.

LSD molekülünün üzerinde gösterdikleri:

- saat (sistemine göre 12 ya da 24 saat)
- işlemci halkası; değer, orijinaldeki gibi halkanın etrafında döner
- RAM kullanımı, `/home` üzerindeki kullanılan disk, pil seviyesi
- işlemci sıcaklığı, 65 °C'den itibaren kırmızı (`k10temp`/`coretemp`'ten okunur, conky'nin 0 °C gösterdiği makinelerde de çalışır)

Tıklayınca Plasma'nın Dijital Saat'indeki takvimin aynısı açılır. Başlıktaki 📌 raptiye takvimi açık tutar.

## Kurulum

```bash
./install.sh lsd-monitor
```

Sonra masaüstüne sağ tıkla → **Widget Ekle…** → "LSD Sistem İzleyici". `python3` gerekir.

### Görsel ve yazı tipi

Molekül görseli (© charley166) ve Zekton yazı tipi (© Ray Larabie, Typodermic, ücretsiz) bu deponun MIT lisansına dahil değildir, bu yüzden depoda yoktur. `install.sh`, bunları MX Conky'nin MX-LSD temasından kopyalayan [`hazirla.sh`](hazirla.sh)'yi çalıştırır:

1. `/usr/share/mx-conky-data/themes/MX-LSD` (`mx-conky-data-themes` paketi, MX Linux)
2. `~/.conky/MX-LSD` (MX Conky'nin oluşturduğu kopya)

MX Conky yoksa `lsd.png`'yi yukarıdaki DeviantArt bağlantısından indir, bir klasöre koy (istersen `fonts/Zekton.ttf` ve `fonts/Zekton_Bold.ttf` ile birlikte) ve çalıştır:

```bash
./lsd-monitor/hazirla.sh <klasör>
./install.sh lsd-monitor
```

Yazı tipi yoksa sistem yazı tipi kullanılır.
