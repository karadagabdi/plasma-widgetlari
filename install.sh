#!/usr/bin/env bash
# Widget'ları kurar ya da günceller / Installs or updates the widgets (KDE Plasma 6).
# Kullanım / Usage: ./install.sh                 -> hepsi / all
#                   ./install.sh sticky-notes    -> yalnızca biri / only one
set -euo pipefail
cd "$(dirname "$0")"
paketler=("${@:-habit-tracker sticky-notes lsd-monitor quick-settings}")
for p in ${paketler[@]}; do
    # Depoda tutulamayan dosyaları hazırla (lsd-monitor) / prepare files the repo can't hold (lsd-monitor)
    if [ -x "$p/hazirla.sh" ] && ! "$p/hazirla.sh"; then
        echo "$p atlandı / skipped" >&2
        continue
    fi
    id=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['KPlugin']['Id'])" "$p/plasma-widget/metadata.json")
    if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "$id"; then
        kpackagetool6 -t Plasma/Applet -u "$p/plasma-widget"
    else
        kpackagetool6 -t Plasma/Applet -i "$p/plasma-widget"
    fi
done
echo
echo "Kuruldu / Installed. Masaüstüne sağ tık → Widget Ekle… / Right-click the desktop → Add Widgets…"
echo "Güncellemeden sonra Plasma'yı yeniden başlat / After an update, restart Plasma:"
echo "  qdbus org.kde.plasmashell /MainApplication quit && kstart plasmashell"
