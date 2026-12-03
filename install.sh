#!/usr/bin/env bash
# Widget'ları kurar ya da günceller / Installs or updates the widgets (KDE Plasma 6).
# Kullanım / Usage: ./install.sh                 -> hepsi / all
#                   ./install.sh yapiskan-not    -> yalnızca biri / only one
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
echo "Kuruldu / Installed. Masaüstüne sağ tık → Widget Ekle… / Right-click the desktop → Add Widgets…"
echo "Güncellemeden sonra Plasma'yı yeniden başlat / After an update, restart Plasma:"
echo "  qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell"
