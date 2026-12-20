# Yapışkan Notlar ve Alışkanlık Takibi

[English](README.md) · **Türkçe**

Masaüstünde, pencerelerin arkasında, duvar kâğıdının bir parçası gibi duran küçük araçlar. "Masaüstünü göster"e bastığında da yerlerinde kalırlar.

| | Ne yapar | Windows ve Linux uygulaması | KDE Plasma 6 widget'ı |
|---|---|---|---|
| [**Yapışkan Notlar**](sticky-notes/) | Masaüstünde anında taşınabilen, boyutlandırılabilen ve çoğaltılabilen notlar | ✔ | ✔ |
| [**Alışkanlık Takibi**](habit-tracker/) | Günlük alışkanlıklarını işaretle; istersen [Obsidian](https://obsidian.md) ile eşitlenir | ✔ | ✔ |
| [**LSD Sistem İzleyici**](lsd-monitor/) | MX Conky'nin LSD teması masaüstünde: LSD molekülü üzerinde saat, işlemci, RAM, disk, pil ve sıcaklık; tıklayınca takvim | – | ✔ |
| [**Hızlı Ayarlar**](quick-settings/README.md#türkçe) | Panel için Windows 11 tarzı hızlı ayarlar: ağ listeli Wi-Fi, Bluetooth, uçak modu, gece ışığı, parlaklık, ses ve pil tek pencerede | – | ✔ |

Hepsi sistem dilini kullanır: sistem Türkçeyse Türkçe, değilse İngilizce görünür.

## Windows ve Linux uygulamaları (beta)

[**Releases sayfasından**](https://github.com/karadagabdi/plasma-widgetlari/releases) indir:

- **Windows 10/11:** `…-Setup.exe` kurulum dosyası
- **Linux:** `…-x86_64.AppImage` (GNOME/Ubuntu'da ayrıca küçük yardımcı eklenti `….zip`)

Adım adım kurulum ve kullanım: [Yapışkan Notlar](sticky-notes/README.md#türkçe) · [Alışkanlık Takibi](habit-tracker/README.md#türkçe)

KDE Plasma'da bunun yerine aşağıdaki widget'ları kullan: Plasma'nın "Masaüstünü göster"i uygulamaları gizler, widget'ları gizlemez.

<a id="plasma-widgetları"></a>

## Plasma widget'ları

### Gereksinimler

- KDE Plasma 6 (6.3 ve Wayland üzerinde denendi)
- `kpackagetool6` (Plasma ile gelir)
- Alışkanlık Takibi, LSD Sistem İzleyici ve Hızlı Ayarlar için `python3` (Hızlı Ayarlar ayrıca `python3-gi` ve `gir1.2-nm-1.0` ister)

### Kurulum

```bash
git clone https://github.com/karadagabdi/plasma-widgetlari.git
cd plasma-widgetlari
./install.sh
```

Sonra masaüstüne sağ tıkla → **Widget Ekle…** → "Yapışkan Not", "Alışkanlık Takibi" ya da "LSD Sistem İzleyici". Hızlı Ayarlar panele konur: panele sağ tıkla → **Widget Ekle…** → "Hızlı Ayarlar".

Yalnızca birini kurmak için: `./install.sh sticky-notes`, `./install.sh habit-tracker`, `./install.sh lsd-monitor` ya da `./install.sh quick-settings` (her biri `<klasör>/plasma-widget` içindeki widget'ı kurar)

Güncelledikten sonra yeni sürümün yüklenmesi için Plasma'yı yeniden başlat:

```bash
qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell
```

Kaldırmak için:

```bash
kpackagetool6 -t Plasma/Applet -r org.karadag.yapiskan
kpackagetool6 -t Plasma/Applet -r org.karadag.aliskanlik
kpackagetool6 -t Plasma/Applet -r org.karadag.lsd
kpackagetool6 -t Plasma/Applet -r org.karadag.hizliayarlar
```

---

## Yapışkan Not widget'ı

Her şey notun kendi üzerinden yapılır, düzenleme kipine gerek yok:

| İşlem | Nasıl |
|---|---|
| Taşı | Üstteki renkli çubuktan tutup sürükle |
| Boyutlandır | Sağ alt köşedeki tutamaçtan sürükle |
| Çoğalt | Çubuktaki ⧉ düğmesi (yazıyı ve rengi kopyalar) |
| Yeni boş not | Çubuktaki ＋ düğmesi |
| Renk | Renk düğmesi → 7 renkten birini seç |
| Sil | 🗑 düğmesi, ardından 3 saniye içinde ✔ ile onayla |
| Yazı boyutu | `Ctrl` + fare tekerleği ya da `Ctrl` + `+` / `-` |

Düğmeler fare notun üzerindeyken görünür.

### İsteğe bağlı: notları dosya olarak sakla (Obsidian)

Not varsayılan olarak Plasma'nın widget ayarlarında saklanır. Markdown dosyası olarak tutmak istersen nota sağ tıkla → **Yapılandır…** ve bir klasör seç, örneğin Obsidian kasandaki `Notlar` klasörü.

- Not oraya, ilk satırının adını taşıyan bir `.md` dosyası olarak kaydedilir.
- Eşitleme iki yönlüdür: masaüstünde yazdığın dosyaya kaydedilir, Obsidian'da yaptığın değişiklik 2 saniye içinde nota gelir.
- Çoğaltılan notlar aynı klasörü kullanır ve her biri kendi dosyasını alır.
- Notu silince dosyası kasanın `.trash` klasörüne (kasa dışındaysa sistem çöp kutusuna) gider.

## Alışkanlık Takibi widget'ı

### Kurar kurmaz çalışır

Widget'ı ekle ve başla. Ayar yapmana da Obsidian'a da gerek yok:

1. Sağ üstteki ✏️ simgesine basıp düzenleme kipine geç.
2. Alttaki kutuya bir alışkanlık adı yaz ve Enter'a bas.
3. ✔ ile düzenleme kipinden çık, sonra bir hücreye tıklayıp o günü işaretle.

Alışkanlıklar `~/.local/share/plasma-habit-tracker/` klasöründe küçük metin dosyaları olarak saklanır.

Düzenleme kipinde ayrıca şunları yapabilirsin:

- **Yeniden adlandır:** alışkanlığın adına tıkla
- **Sil:** 🗑 → "Sil?" → tekrar tıkla (dosya çöp kutusuna gider)
- **Gün (sütun) ekle / çıkar:** gün başlıklarının yanındaki ＋ / －
- **Tarihte gez:** ◀ önceki dönem · 📅 bu hafta · ▶ sonraki dönem

Bugünün sütunu vurgulu görünür.

### İsteğe bağlı: Obsidian ile eşitleme

Obsidian'da [Habit Tracker 21](https://github.com/zincplusplus/habit-tracker) eklentisini kullanıyorsan widget aynı tabloyu gösterebilir:

1. Widget'a sağ tıkla → **Yapılandır…**
2. Habit Tracker 21 kod bloğunun gösterdiği klasörü (`path`) seç.

Bundan sonra işaretler iki yönde eşitlenir: masaüstünde tıkladığın gün Obsidian'da da görünür, Obsidian'da tıkladığın gün 5 saniye içinde masaüstüne de gelir. Widget'tan silinen alışkanlıklar, Obsidian'daki gibi kasanın `.trash` klasörüne gider.

Satırlar (alışkanlıklar) dosya olduğu için Obsidian'da kendiliğinden görünür. Sütunlar (tarih aralığı) ise her Obsidian tablosunun içinde yazılıdır. Onların da widget'ı takip etmesi için:

3. Aynı ayar ekranında bir **Obsidian tablosu** seç: Habit Tracker 21 tablonun bulunduğu not (`.md`) ya da canvas (`.canvas`).

Bundan sonra widget'ta gün ekleyip çıkardığında ya da tarihte gezdiğinde o tablonun tarih aralığı da güncellenir. Tablonun hemen üstündeki başlık da yeni aralığı alır (ör. `## 1–30 Kasım`).

Widget'ın kendi klasörüne dönmek için klasör alanını temizle (yanındaki ✕ düğmesi).

### Dosya biçimi

Her alışkanlık bir Markdown dosyasıdır. Widget da Obsidian da bu biçimi kullanır:

```markdown
---
title: Kitap Okuma
entries:
  - 2026-11-01
  - 2026-11-02
---
```

## LSD Sistem İzleyici widget'ı

MX Conky'nin [MX-LSD](https://www.deviantart.com/charley166/art/LSD-conky-config-v2-0-392188352) teması, Plasma widget'ı olarak yeniden yapıldı. Conky Wayland'de pencere gibi çalışır ve pencere gibi kayar; widget ise masaüstüne gömülü kalır.

- Saat, işlemci halkası, RAM, kullanılan disk (`/home`), pil ve işlemci sıcaklığı (65 °C'den itibaren kırmızı); 2 saniyede bir yenilenir
- Tıklayınca Plasma'nın Dijital Saat'indeki takvimin aynısı açılır; 📌 raptiye açık tutar
- Her widget gibi boyutlandırılır, oranı korunur

Molekül görseli (charley166) ve Zekton yazı tipi (Ray Larabie) bu deponun lisansına dahil değildir, bu yüzden depoda yoktur. `./install.sh lsd-monitor` bunları MX Conky'nin MX-LSD temasından (`mx-conky-data-themes` paketi ya da `~/.conky/MX-LSD`) kopyalar. MX Conky yoksa `lsd.png`'yi yukarıdaki bağlantıdan indir ve kurmadan önce `./lsd-monitor/hazirla.sh <klasör>` çalıştır. Yazı tipi yoksa sistem yazı tipi kullanılır. Ayrıntılar: [lsd-monitor/README.md](lsd-monitor/README.md#türkçe)

## Hızlı Ayarlar widget'ı

<img src="quick-settings/docs/ana.png" width="280" align="right" alt="Hızlı Ayarlar">

Windows 11'in Hızlı Ayarlar'ı Plasma paneli için. Wi-Fi, ses ve pil simgeleri tek bir düğmede durur; düğme şunları açar:

- Wi-Fi, Bluetooth, uçak modu, enerji tasarrufu, gece ışığı ve rahatsız etmeyin kutucukları
- Sinyal çubuklu Wi-Fi sayfası: bağlan, parola gir, bağlantıyı kes ya da ağı unut
- Bluetooth cihazları, ses çıkışı, parlaklık ve ses kaydırıcıları, pil düzeyi

Ayrı ağ, Bluetooth, ses, pil ve parlaklık tepsi simgelerinin yerini alır; kurduktan sonra onları tepsiden gizle. Ayrıntılar: [quick-settings/README.md](quick-settings/README.md#türkçe)

<br clear="right">

## Lisans

[MIT](LICENSE), kod için. LSD görseli ve Zekton yazı tipi sahiplerine aittir (yukarıya bak).
