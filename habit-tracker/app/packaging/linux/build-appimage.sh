#!/usr/bin/env bash
# Builds dist/HabitTracker-<version>-x86_64.AppImage. Run from anywhere.
# Needs: python with the app + pyinstaller installed (PYTHON, default .venv/bin/python).
set -euo pipefail
cd "$(dirname "$0")/../.."
PY=${PYTHON:-.venv/bin/python}
VERSION=$("$PY" -c "import tomllib;print(tomllib.load(open('pyproject.toml','rb'))['project']['version'])")
ID=io.github.karadagabdi.HabitTracker
TOOL_URL=https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage
TOOL_SHA=ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0

"$PY" packaging/make_icons.py
"$PY" -m PyInstaller --noconfirm --clean --distpath build/pyinstaller --workpath build/work packaging/habit-tracker.spec

APPDIR=build/AppDir
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor/256x256/apps"
cp -a build/pyinstaller/HabitTracker/. "$APPDIR/usr/bin/"
cp packaging/linux/$ID.desktop "$APPDIR/$ID.desktop"
cp packaging/linux/$ID.desktop "$APPDIR/usr/share/applications/"
cp build/icons/icon-256.png "$APPDIR/$ID.png"
cp build/icons/icon-256.png "$APPDIR/usr/share/icons/hicolor/256x256/apps/$ID.png"
cat > "$APPDIR/AppRun" <<'RUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/usr/bin/HabitTracker" "$@"
RUN
chmod +x "$APPDIR/AppRun"

mkdir -p build/tools dist
TOOL=build/tools/appimagetool-1.9.1-x86_64.AppImage
if [ ! -f "$TOOL" ]; then
    curl -fsSL -o "$TOOL.part" "$TOOL_URL"
    mv "$TOOL.part" "$TOOL"
fi
echo "$TOOL_SHA  $TOOL" | sha256sum -c -
chmod +x "$TOOL"
ARCH=x86_64 "$TOOL" --appimage-extract-and-run --no-appstream "$APPDIR" "dist/HabitTracker-$VERSION-x86_64.AppImage"
echo "built dist/HabitTracker-$VERSION-x86_64.AppImage"
