#!/usr/bin/env bash
# CI: start a headless GNOME Shell with the helper extension, run the app on
# XWayland next to a normal X11 window, and check the desktop behaviour.
# Usage: gnome_pin_test.sh <AppImage> <output dir>
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
APPIMAGE=$(readlink -f "$1")
OUT=$(mkdir -p "$2" && cd "$2" && pwd)
UUID=habit-tracker@karadagabdi.github.io
EXT_DIR="$HOME/.local/share/gnome-shell/extensions/$UUID"
mkdir -p "$EXT_DIR"
cp "$HERE/../../gnome-extension/metadata.json" "$HERE/../../gnome-extension/extension.js" "$EXT_DIR/"

export XDG_RUNTIME_DIR=$(mktemp -d)
chmod 700 "$XDG_RUNTIME_DIR"
exec dbus-run-session -- bash -c '
set -euo pipefail
APPIMAGE=$1; OUT=$2; UUID=$3; HERE=$4
gsettings set org.gnome.shell disable-user-extensions false
gsettings set org.gnome.shell enabled-extensions "[\"$UUID\"]"
before=$(ls /tmp/.X11-unix 2>/dev/null || true)
KARADAG_EXT_TEST=1 gnome-shell --headless --wayland --virtual-monitor 1280x800 > "$OUT/gnome-shell.log" 2>&1 &
SHELL_PID=$!
trap "kill $SHELL_PID 2>/dev/null || true" EXIT
for i in $(seq 60); do
  gdbus introspect --session --dest io.github.karadagabdi.HabitTracker.Shell \
     --object-path /io/github/karadagabdi/HabitTracker/Shell >/dev/null 2>&1 && break
  sleep 1
done
gdbus introspect --session --dest io.github.karadagabdi.HabitTracker.Shell \
   --object-path /io/github/karadagabdi/HabitTracker/Shell >/dev/null || { echo "extension did not start"; cat "$OUT/gnome-shell.log"; exit 1; }
sock=$(comm -13 <(echo "$before" | sort) <(ls /tmp/.X11-unix | sort) | head -1)
export DISPLAY=":${sock#X}" WAYLAND_DISPLAY=wayland-0
XAUTHORITY=$(ls -t "$XDG_RUNTIME_DIR"/.mutter-Xwaylandauth.* 2>/dev/null | head -1 || true)
export XAUTHORITY
echo "DISPLAY=$DISPLAY XAUTHORITY=$XAUTHORITY"
export XDG_CURRENT_DESKTOP=GNOME
CFG=$(mktemp -d)
XDG_CONFIG_HOME=$CFG/config XDG_DATA_HOME=$CFG/data "$APPIMAGE" --appimage-extract-and-run > "$OUT/app.log" 2>&1 &
xeyes > /dev/null 2>&1 &
python3 "$HERE/gnome_pin_test.py" "$OUT" || {
  echo "--- X11 window states"
  for w in $(xprop -root _NET_CLIENT_LIST | grep -o "0x[0-9a-f]*"); do
    xprop -id "$w" WM_CLASS _NET_WM_STATE _NET_WM_WINDOW_TYPE _NET_WM_DESKTOP 2>&1
  done
  exit 1
}
' bash "$APPIMAGE" "$OUT" "$UUID" "$HERE"
