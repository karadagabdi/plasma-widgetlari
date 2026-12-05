#!/usr/bin/env bash
# Static checks for the GNOME extension: JS syntax (as an ES module) and metadata.
set -euo pipefail
cd "$(dirname "$0")/.."
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cp extension.js "$tmp/extension.mjs"
node --check "$tmp/extension.mjs"
python3 - <<'PY'
import json
m = json.load(open("metadata.json"))
assert m["uuid"].endswith("@karadagabdi.github.io"), m["uuid"]
assert m["shell-version"] and all(v.isdigit() and int(v) >= 46 for v in m["shell-version"])
for k in ("name", "description", "url"):
    assert m.get(k), k
src = open("extension.js").read()
assert "export default class" in src
assert "setCustomKeybindingHandler('show-desktop'" in src
print("ok:", m["uuid"])
PY
