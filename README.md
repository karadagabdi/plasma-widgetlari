# Plasma Widget'ları

KDE Plasma 6 masaüstü için iki widget. İkisi de masaüstüne gömülüdür: "Masaüstünü göster" ile kapanmaz, pencerelerin arkasında masaüstünde kalır.

| Widget | Ne yapar |
|---|---|
| [**Yapışkan Not**](yapiskan-not/) | Düzenleme kipine girmeden taşınabilen, boyutlandırılabilen, çoğaltılabilen not |
| [**Alışkanlık Takibi**](aliskanlik-takibi/) | Obsidian [Habit Tracker 21](https://github.com/zincplusplus/habit-tracker) alışkanlıklarını masaüstünde gösterir, tıklayarak işaretletir |

## Gereksinimler

- KDE Plasma 6 (6.3 üzerinde denendi, Wayland)
- `kpackagetool6` (Plasma ile gelir)
- Alışkanlık Takibi için: `python3`

## Kurulum

```bash
git clone https://github.com/karadagabdi/plasma-widgetlari.git
cd plasma-widgetlari
./install.sh
```

Sonra masaüstüne sağ tık → **Widget Ekle…** → "Yapışkan Not" ya da "Alışkanlık Takibi".

Yalnızca birini kurmak için: `./install.sh yapiskan-not`

Kaldırmak için:

```bash
kpackagetool6 -t Plasma/Applet -r org.karadag.yapiskan
kpackagetool6 -t Plasma/Applet -r org.karadag.aliskanlik
```

---

## Yapışkan Not

Plasma'nın düzenleme kipine girmeden her şey notun kendi üzerinden yapılır:

| İşlem | Nasıl |
|---|---|
| Taşı | Üstteki renkli çubuktan tutup sürükle |
| Boyutlandır | Sağ alt köşedeki tutamaçtan sürükle |
| Çoğalt | Çubuktaki ⧉ düğmesi (yazı ve renkle birlikte kopyalar) |
| Yeni boş not | Çubuktaki ＋ düğmesi |
| Renk | Çubuktaki renk düğmesi → 7 renkten birini seç |
| Sil | 🗑 düğmesi, ardından 3 saniye içinde ✔ ile onayla |
| Yazı boyutu | `Ctrl` + fare tekerleği ya da `Ctrl` + `+` / `-` |

Düğmeler fare notun üzerindeyken görünür. Notun içeriği Plasma'nın widget ayarlarında saklanır.

## Alışkanlık Takibi

Obsidian'daki Habit Tracker 21 eklentisiyle aynı dosyaları kullanır: her alışkanlık, bir klasörde `entries:` listesi olan bir `.md` notudur. Masaüstünde bir hücreye tıklamak o tarihi nota ekler ya da çıkarır; Obsidian'daki tablo da aynı anda güncellenir (ve tersi, 5 sn içinde).

**İlk ayar:** widget'a sağ tık → **Yapılandır…** → alışkanlık klasörünü seç.

Sağ üstteki ✏️ ile düzenleme kipine geçince:

- **Satır ekle:** alttaki kutuya alışkanlık adını yaz → Enter
- **Yeniden adlandır:** alışkanlık adına tıkla
- **Satır sil:** 🗑 → "Sil?" → tekrar tıkla (not Obsidian'ın `.trash` klasörüne taşınır)
- **Sütun ekle/çıkar:** gün başlıklarının sağındaki ＋ / －
- **Tarihte gez:** ◀ önceki dönem · 📅 bu hafta · ▶ sonraki dönem

Alışkanlık notu örneği:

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
