"""CI (Windows): the packaged app's table window must stay on the desktop.

Usage: python windows_pin_test.py <HabitTracker.exe> <output dir>
"""
import ctypes
import os
import subprocess
import sys
import tempfile
import time
from ctypes import wintypes

EXE, OUT = sys.argv[1], sys.argv[2]
os.makedirs(OUT, exist_ok=True)
u = ctypes.WinDLL("user32", use_last_error=True)
u.GetWindowLongPtrW.restype = ctypes.c_ssize_t
u.GetWindowLongPtrW.argtypes = [wintypes.HWND, ctypes.c_int]
u.GetWindow.restype = wintypes.HWND
u.FindWindowW.restype = wintypes.HWND
GW_OWNER, GW_HWNDPREV, GWL_EXSTYLE, WS_EX_TOOLWINDOW, WS_EX_APPWINDOW = 4, 3, -20, 0x80, 0x40000


def windows_of(pid):
    found = []

    @ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    def cb(hwnd, _):
        p = wintypes.DWORD()
        u.GetWindowThreadProcessId(hwnd, ctypes.byref(p))
        if p.value == pid and u.IsWindowVisible(hwnd):
            found.append(hwnd)
        return True
    u.EnumWindows(cb, 0)
    return found


def title(hwnd):
    buf = ctypes.create_unicode_buffer(256)
    u.GetWindowTextW(hwnd, buf, 256)
    return buf.value


def rect(hwnd):
    r = wintypes.RECT()
    u.GetWindowRect(hwnd, ctypes.byref(r))
    return (r.left, r.top, r.right, r.bottom)


def shell(cmd):
    subprocess.run(["powershell", "-NoProfile", "-Command", cmd], check=True)


def shot(name):
    shell("Add-Type -AssemblyName System.Windows.Forms,System.Drawing;"
          "$b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds;"
          "$i=New-Object System.Drawing.Bitmap $b.Width,$b.Height;"
          "$g=[System.Drawing.Graphics]::FromImage($i);"
          "$g.CopyFromScreen($b.Location,[System.Drawing.Point]::Empty,$b.Size);"
          f"$i.Save('{os.path.join(OUT, name)}.png')")


def wait(pred, what, timeout=30):
    end = time.time() + timeout
    while time.time() < end:
        v = pred()
        if v:
            return v
        time.sleep(0.5)
    raise SystemExit(f"FAIL: {what}")


def check(cond, what):
    if not cond:
        shot("failure")
        raise SystemExit(f"FAIL: {what}")
    print("ok:", what)


check(u.FindWindowW("Shell_TrayWnd", None), "Explorer shell is running (needed for Win+D)")
env = dict(os.environ, APPDATA=tempfile.mkdtemp())
app = subprocess.Popen([EXE], env=env)
try:
    table = wait(lambda: next((h for h in windows_of(app.pid) if title(h) in ("Habit Tracker", "Alışkanlık Takibi")), None),
                "table window appears")
    time.sleep(1)
    ex = u.GetWindowLongPtrW(table, GWL_EXSTYLE)
    check(ex & WS_EX_TOOLWINDOW and not ex & WS_EX_APPWINDOW, "table is a tool window (no taskbar button)")
    check(u.GetWindow(table, GW_OWNER) == u.FindWindowW("Progman", None), "table is owned by the desktop (Progman)")
    before = rect(table)

    notepad = subprocess.Popen(["notepad.exe"])
    npw = wait(lambda: next(iter(windows_of(notepad.pid)), None), "notepad window appears")
    time.sleep(1)
    u.SetForegroundWindow(table)   # clicking the table must not bring it above other windows
    time.sleep(1)
    above, h = False, table
    for _ in range(500):
        h = u.GetWindow(h, GW_HWNDPREV)
        if not h:
            break
        if h == npw:
            above = True
            break
    check(above, "notepad stays above the table")
    shot("1-start")

    shell("(New-Object -ComObject Shell.Application).ToggleDesktop()")   # Win+D
    time.sleep(2)
    shot("2-show-desktop")
    check(u.IsWindowVisible(table) and not u.IsIconic(table), "table visible after Win+D")
    check(rect(table) == before, "table did not move after Win+D")
    shell("(New-Object -ComObject Shell.Application).ToggleDesktop()")
    time.sleep(1)

    shell("(New-Object -ComObject Shell.Application).MinimizeAll()")     # Win+M
    time.sleep(2)
    shot("3-minimize-all")
    check(u.IsWindowVisible(table) and not u.IsIconic(table), "table visible after Win+M")
    shell("(New-Object -ComObject Shell.Application).UndoMinimizeALL()")
    notepad.kill()
    print("Windows desktop behaviour: OK")
finally:
    app.kill()
