# Plasma Widget'ları

[English](README.md) · **Türkçe**

KDE Plasma 6 için iki masaüstü widget'ı. İkisi de doğrudan masaüstünde durur: "Masaüstünü göster"e basınca kapanmaz, duvar kâğıdının bir parçası gibi pencerelerin arkasında kalır.

| Widget | Ne yapar |
|---|---|
| [**Yapışkan Not**](yapiskan-not/) | Plasma'nın düzenleme kipine girmeden anında taşınabilen, boyutlandırılabilen ve çoğaltılabilen not |
| [**Alışkanlık Takibi**](aliskanlik-takibi/) | Günlük alışkanlıklarını masaüstünde işaretle. Tek başına çalışır; istersen [Obsidian](https://obsidian.md) ile eşitlenir |

Widget'lar sistem dilini kullanır: sistem Türkçeyse Türkçe, değilse İngilizce görünür.

## Gereksinimler

- KDE Plasma 6 (6.3 ve Wayland üzerinde denendi)
- `kpackagetool6` (Plasma ile gelir)
- Alışkanlık Takibi için `python3`

## Kurulum

```bash
git clone https://github.com/karadagabdi/plasma-widgetlari.git
cd plasma-widgetlari
./install.sh
```

Sonra masaüstüne sağ tıkla → **Widget Ekle…** → "Yapışkan Not" ya da "Alışkanlık Takibi".

Yalnızca birini kurmak için: `./install.sh yapiskan-not` ya da `./install.sh aliskanlik-takibi`

Güncelledikten sonra yeni sürümün yüklenmesi için Plasma'yı yeniden başlat:

```bash
qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell
```

Kaldırmak için:

```bash
kpackagetool6 -t Plasma/Applet -r org.karadag.yapiskan
kpackagetool6 -t Plasma/Applet -r org.karadag.aliskanlik
```

---

## Yapışkan Not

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

Düğmeler fare notun üzerindeyken görünür. Notun yazısı Plasma'nın widget ayarlarında saklanır.

## Alışkanlık Takibi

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

## Lisans

[MIT](LICENSE)
