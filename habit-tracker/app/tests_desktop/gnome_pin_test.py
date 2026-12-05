"""Checks the app's windows through the helper extension's test D-Bus interface."""
import ast
import json
import subprocess
import sys
import time

NAME = "io.github.karadagabdi.HabitTracker.Shell"
PATH = "/io/github/karadagabdi/HabitTracker/Shell"
OUT = sys.argv[1]


def call(method, *args):
    cmd = ["gdbus", "call", "--session", "--dest", NAME, "--object-path", PATH,
           "--method", f"{NAME}.{method}", *args]
    return subprocess.run(cmd, check=True, capture_output=True, text=True).stdout.strip()


def states():
    return json.loads(ast.literal_eval(call("WindowStates"))[0])


def wait_for(pred, what, timeout=30):
    end = time.time() + timeout
    while time.time() < end:
        s = states()
        if pred(s):
            return s
        time.sleep(0.5)
    print(json.dumps(states(), indent=1))
    raise SystemExit(f"FAIL: {what}")


def ours(s):
    return [w for w in s if w["ours"]]


def others(s):
    return [w for w in s if not w["ours"] and w["wmClass"] in ("XEyes", "xeyes")]


def shot(name):
    try:
        call("Screenshot", f"{OUT}/{name}.png")
        time.sleep(1)
    except subprocess.CalledProcessError as e:
        print("screenshot failed:", e.stderr)


s = wait_for(lambda s: ours(s) and others(s), "table window and xeyes appear")
s = wait_for(lambda s: all(w["sticky"] and w["skipTaskbar"] and w["below"] for w in ours(s)),
             "app window pinned (all workspaces, no taskbar, below)", 10)
print(json.dumps(s, indent=1))
for w in ours(s):
    assert w["sticky"], f"not on all workspaces: {w}"
    assert w["skipTaskbar"], f"shown in taskbar/alt-tab: {w}"
    assert w["below"], f"not kept below: {w}"
    assert not w["minimized"], w
assert not any("extension" in (w["title"] or "").lower() for w in s), "notice shown although extension is on"
shot("1-start")

call("ToggleShowDesktop")
time.sleep(1.5)
s = states()
assert all(not w["minimized"] and w["visible"] for w in ours(s)), f"table hidden by show desktop: {s}"
assert all(w["minimized"] for w in others(s)), f"other window not minimized: {s}"
shot("2-show-desktop")

call("ToggleShowDesktop")
time.sleep(1.5)
s = states()
assert all(not w["minimized"] for w in others(s)), f"other window not restored: {s}"

call("MinimizeAll")
s = wait_for(lambda s: all(not w["minimized"] for w in ours(s)), "table restored after minimize", 5)
shot("3-after-minimize-all")
print("GNOME desktop behaviour: OK")
