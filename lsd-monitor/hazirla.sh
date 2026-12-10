#!/usr/bin/env bash
# Görseli ve yazı tipini widget'a kopyalar; bunlar MIT lisanslı değildir, depoda tutulmaz.
# Copies the artwork and font into the widget; they are not MIT-licensed, so they are not kept in the repo.
#   lsd.png — charley166, https://www.deviantart.com/charley166/art/LSD-conky-config-v2-0-392188352
#   Zekton  — Ray Larabie (Typodermic Fonts), freeware
# Kaynak / source: MX Conky'nin MX-LSD teması (mx-conky-data-themes paketi ya da ~/.conky/MX-LSD)
# Kullanım / Usage: ./hazirla.sh [MX-LSD klasörü / folder]
set -euo pipefail
hedef="$(dirname "$0")/plasma-widget/contents"

for kaynak in "${1:-}" /usr/share/mx-conky-data/themes/MX-LSD "$HOME/.conky/MX-LSD"; do
    if [ -n "$kaynak" ] && [ -f "$kaynak/lsd.png" ]; then
        mkdir -p "$hedef/images" "$hedef/fonts"
        cp "$kaynak/lsd.png" "$hedef/images/"
        cp "$kaynak"/fonts/Zekton.ttf "$kaynak"/fonts/Zekton_Bold.ttf "$hedef/fonts/" 2>/dev/null \
            || echo "Zekton yazı tipi bulunamadı, sistem yazı tipi kullanılacak / Zekton font not found, using the system font"
        echo "MX-LSD dosyaları kopyalandı / MX-LSD files copied: $kaynak"
        exit 0
    fi
done

cat >&2 <<'MSG'
MX-LSD teması bulunamadı / MX-LSD theme not found.
MX Linux'ta: sudo apt install mx-conky-data-themes
Ya da lsd.png'yi indirip klasörüyle çalıştır / Or download lsd.png and pass its folder:
  https://www.deviantart.com/charley166/art/LSD-conky-config-v2-0-392188352
  ./lsd-monitor/hazirla.sh <klasör/folder>   (lsd.png + isteğe bağlı/optional fonts/Zekton*.ttf)
MSG
exit 1
