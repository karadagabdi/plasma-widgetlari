# Quick Settings · Hızlı Ayarlar

**English** · [Türkçe](#türkçe)

A Windows 11 style Quick Settings panel for the KDE Plasma 6 panel. The Wi-Fi, volume and battery icons sit together in one button; one click opens everything that used to be spread over separate tray icons and menus.

<p>
<img src="docs/ana.png" width="300" alt="Main page: tiles, brightness and volume">
<img src="docs/wifi.png" width="300" alt="Wi-Fi page with signal bars">
</p>

- **Tiles:** Wi-Fi, Bluetooth, airplane mode, energy saver, night light, do not disturb. The arrow on the Wi-Fi and Bluetooth tiles opens their page.
- **Sliders:** screen brightness and volume. The arrow next to volume picks the sound output.
- **Wi-Fi page:** nearby networks with signal bars and a lock for secured ones. Click a network to connect, type its password, disconnect or forget it. The list refreshes every few seconds while open.
- **Bluetooth page:** paired devices, connected first, with battery level when the device reports it.
- **Footer:** battery level (hover for time left, click for power settings) and a button for System Settings.
- **The panel button:** click to open, mouse wheel for volume, middle click to mute.

Pages slide in and out, tiles, switches and rows animate. It follows your Plasma colors and accent color, and your system language (Turkish or English).

<p>
<img src="docs/wifi-parola.png" width="300" alt="Entering a Wi-Fi password">
<img src="docs/bluetooth.png" width="300" alt="Bluetooth devices">
</p>

## Requirements

- KDE Plasma 6 (tested on 6.3, Wayland) with NetworkManager
- `python3` with `python3-gi` and `gir1.2-nm-1.0` (libnm, for Wi-Fi)
- Plasma's own audio, Bluetooth and power services: `plasma-pa`, `bluedevil`, `powerdevil` (installed with a normal Plasma desktop)
- Optional: `power-profiles-daemon` for the energy saver tile. The tile is hidden when it isn't running.

## Install

```bash
./install.sh quick-settings
```

Then right-click the panel → **Add Widgets…** → "Quick Settings", and drag it next to the clock.

**Tidy up the tray.** The network and Bluetooth icons from `nm-applet` and `blueman`, and Plasma's separate volume, battery, brightness and Bluetooth icons now repeat what this widget shows. Right-click the tray's ▲ arrow → **Configure System Tray…** → **Entries**, and set those to "Always hidden". They stay one click away under the arrow.

Keep `nm-applet` running: without `plasma-nm`, it is the program that supplies saved Wi-Fi passwords to NetworkManager.

**Keyboard shortcut.** Right-click the widget → **Configure…** → **Keyboard Shortcuts**. `Meta+A` matches Windows, but Plasma uses it for switching activities by default.

## Good to know

- When you connect to a new network, the password goes to the helper as a hexadecimal argument. While it connects (a few seconds), it is visible to local users in the process list. Saved networks don't pass a password.
- A new network that fails to connect is removed again, as Windows does. Enterprise (802.1X, e.g. eduroam) networks that aren't saved yet open the connection editor instead.
- Airplane mode turns off Wi-Fi, mobile broadband and Bluetooth, and turns Bluetooth back on afterwards only if it was on before.
- Without `systemd`, `power-profiles-daemon` can't be started over D-Bus, so the energy saver tile stays hidden.

## Files

| File | What it does |
|---|---|
| `contents/ui/main.qml` | Builds `arka`, the only layer that talks to the system: NetworkManager (through `ag.py`), BluezQt, PulseAudio, brightness, night light, power profiles, notifications, battery |
| `contents/ui/Panel.qml` | The popup: page stack and footer. Uses only QtQuick and Kirigami, so it can run with a fake `arka` |
| `contents/ui/AnaSayfa.qml`, `WifiSayfasi.qml`, `BtSayfasi.qml`, `SesSayfasi.qml` | The four pages |
| `contents/ui/TepsiDugmesi.qml` | The button in the panel |
| `contents/ui/Kutucuk.qml`, `Kaydirici.qml`, `Anahtar.qml`, `Dugme.qml`, … | Windows 11 style tile, slider, switch and button |
| `contents/ui/SinyalSimgesi.qml`, `HoparlorSimgesi.qml`, `PilSimgesi.qml` | Wi-Fi, speaker and battery icons drawn as vectors |
| `contents/code/ag.py` | Wi-Fi through libnm: status, scan, connect, disconnect, forget, radios. Prints JSON |

## Development

```bash
# ag.py helpers (no libnm needed)
python3 -m unittest discover -s quick-settings/plasma-widget/tests

# yardimci.js list syncing (needs the Qt 6 "qml" tool, package qml-qt6)
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/EsitleTesti.qml

# Page transitions: pages never stretch, never overlap each other or the footer while the window resizes
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/YukseklikTesti.qml

# Draw a page with fake data into a PNG: ana | wifi | wifi-parola | bluetooth | ses
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/Onizleme.qml -- wifi /tmp/wifi.png
```

---

## Türkçe

KDE Plasma 6 paneli için Windows 11 tarzı bir Hızlı Ayarlar paneli. Wi-Fi, ses ve pil simgeleri tek bir düğmede durur; ayrı tepsi simgelerine ve menülere dağılmış her şey tek tıkla açılır.

- **Kutucuklar:** Wi-Fi, Bluetooth, uçak modu, enerji tasarrufu, gece ışığı, rahatsız etmeyin. Wi-Fi ve Bluetooth kutucuklarındaki ok, kendi sayfalarını açar.
- **Kaydırıcılar:** ekran parlaklığı ve ses. Sesin yanındaki ok ses çıkışını seçtirir.
- **Wi-Fi sayfası:** sinyal çubuklu, güvenli ağlarda kilitli yakın ağlar. Bir ağa tıklayıp bağlanabilir, parolasını girebilir, bağlantıyı kesebilir ya da ağı unutabilirsin. Sayfa açıkken liste birkaç saniyede bir yenilenir.
- **Bluetooth sayfası:** eşleştirilmiş cihazlar; bağlı olanlar önce, cihaz bildiriyorsa pil düzeyiyle.
- **Alt çubuk:** pil düzeyi (üzerine gelince kalan süre, tıklayınca güç ayarları) ve Sistem Ayarları düğmesi.
- **Paneldeki düğme:** tıkla açılır, fare tekerleği sesi değiştirir, orta tık sesi kapatır.

Sayfalar kayarak geçer; kutucuklar, anahtarlar ve satırlar animasyonludur. Plasma renklerini ve vurgu rengini, sistem dilini (Türkçe ya da İngilizce) izler.

## Gereksinimler

- KDE Plasma 6 (6.3 ve Wayland üzerinde denendi) ve NetworkManager
- `python3`, `python3-gi` ve `gir1.2-nm-1.0` (Wi-Fi için libnm)
- Plasma'nın kendi ses, Bluetooth ve güç servisleri: `plasma-pa`, `bluedevil`, `powerdevil` (olağan Plasma masaüstüyle gelir)
- İsteğe bağlı: enerji tasarrufu kutucuğu için `power-profiles-daemon`. Çalışmıyorsa kutucuk gizlenir.

## Kurulum

```bash
./install.sh quick-settings
```

Sonra panele sağ tıkla → **Widget Ekle…** → "Hızlı Ayarlar" ve saatin yanına sürükle.

**Tepsiyi topla.** `nm-applet` ve `blueman`'ın ağ ve Bluetooth simgeleri ile Plasma'nın ayrı ses, pil, parlaklık ve Bluetooth simgeleri artık bu widget'ın gösterdiklerini tekrarlar. Tepsinin ▲ okuna sağ tıkla → **Sistem Tepsisini Yapılandır…** → **Girdiler** ve bunları "Her zaman gizli" yap. Okun altında bir tık uzakta kalırlar.

`nm-applet` çalışmaya devam etsin: `plasma-nm` yokken kayıtlı Wi-Fi parolalarını NetworkManager'a veren odur.

**Klavye kısayolu.** Widget'a sağ tıkla → **Yapılandır…** → **Klavye Kısayolları**. Windows'taki `Meta+A`'dır, ama Plasma onu varsayılan olarak etkinlikler arası geçiş için kullanır.

## Bilmen gerekenler

- Yeni bir ağa bağlanırken parola yardımcıya onaltılık bir argüman olarak gider. Bağlantı kurulurken (birkaç saniye) süreç listesinde yerel kullanıcılara görünür. Kayıtlı ağlarda parola gönderilmez.
- Bağlanamayan yeni bir ağ, Windows'taki gibi yeniden silinir. Henüz kayıtlı olmayan kurumsal (802.1X, ör. eduroam) ağlarda bunun yerine bağlantı düzenleyici açılır.
- Uçak modu Wi-Fi'yi, mobil geniş bandı ve Bluetooth'u kapatır; Bluetooth'u sonra yalnızca önceden açıksa yeniden açar.
- `systemd` olmayan sistemlerde `power-profiles-daemon` D-Bus üzerinden başlatılamaz, bu yüzden enerji tasarrufu kutucuğu gizli kalır.

## Geliştirme

```bash
# ag.py yardımcıları (libnm gerekmez)
python3 -m unittest discover -s quick-settings/plasma-widget/tests

# yardimci.js liste eşitleme (Qt 6 "qml" aracı gerekir, qml-qt6 paketi)
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/EsitleTesti.qml

# Sayfa geçişleri: pencere boyu değişirken sayfalar uzamaz, birbiriyle ve alt çubukla üst üste binmez
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/YukseklikTesti.qml

# Bir sayfayı sahte veriyle PNG'ye çiz: ana | wifi | wifi-parola | bluetooth | ses
/usr/lib/qt6/bin/qml quick-settings/plasma-widget/tests/harness/Onizleme.qml -- wifi /tmp/wifi.png
```
