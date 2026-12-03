#!/usr/bin/env bash
# Widget'ları kurar ya da günceller (KDE Plasma 6).
# Kullanım: ./install.sh            -> hepsini kur
#           ./install.sh yapiskan-not
set -euo pipefail
cd "$(dirname "$0")"
paketler=("${@:-aliskanlik-takibi yapiskan-not}")
for p in ${paketler[@]}; do
    id=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['KPlugin']['Id'])" "$p/package/metadata.json")
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "$id"; then
        kpackagetool6 -t Plasma/Applet -u "$p/package"
    else
        kpackagetool6 -t Plasma/Applet -i "$p/package"
    fi
done
echo
echo "Kuruldu. Masaüstüne sağ tık → 'Widget Ekle…' menüsünden ekleyebilirsin."
echo "Güncellemeden sonra değişiklikleri görmek için Plasma'yı yeniden başlat:"
echo "  qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell"
