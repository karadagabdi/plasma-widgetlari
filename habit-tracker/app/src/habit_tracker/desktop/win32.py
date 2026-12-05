"""Windows: keep the table window on the desktop, below other windows,
out of the taskbar, and visible through Win+D / Win+M.

Same method as Rainmeter's "On desktop": the window is owned by the desktop
window (Progman), so "show desktop" does not hide it, and every z-order
change is turned into "to the bottom".
"""
import ctypes
import sys

GWL_EXSTYLE = -20
GWLP_HWNDPARENT = -8
WS_EX_TOOLWINDOW = 0x00000080
WS_EX_APPWINDOW = 0x00040000
HWND_BOTTOM = 1
SWP_NOSIZE = 0x0001
SWP_NOMOVE = 0x0002
SWP_NOZORDER = 0x0004
SWP_NOACTIVATE = 0x0010
WM_WINDOWPOSCHANGING = 0x0046

_managed: set[int] = set()
_filter = None


def desktop_exstyle(old: int) -> int:
    return (old | WS_EX_TOOLWINDOW) & ~WS_EX_APPWINDOW


def keep_bottom(insert_after: int, flags: int) -> tuple[int, int]:
    return HWND_BOTTOM, flags & ~SWP_NOZORDER


def _user32():
    from ctypes import wintypes
    u = ctypes.WinDLL("user32", use_last_error=True)
    u.FindWindowW.restype = wintypes.HWND
    u.FindWindowW.argtypes = [wintypes.LPCWSTR, wintypes.LPCWSTR]
    u.GetWindowLongPtrW.restype = ctypes.c_ssize_t
    u.GetWindowLongPtrW.argtypes = [wintypes.HWND, ctypes.c_int]
    u.SetWindowLongPtrW.restype = ctypes.c_ssize_t
    u.SetWindowLongPtrW.argtypes = [wintypes.HWND, ctypes.c_int, ctypes.c_ssize_t]
    u.SetWindowPos.argtypes = [wintypes.HWND, wintypes.HWND, ctypes.c_int, ctypes.c_int,
                               ctypes.c_int, ctypes.c_int, ctypes.c_uint]
    return u


def pin(hwnd: int) -> None:
    u = _user32()
    progman = u.FindWindowW("Progman", None)
    if progman:
        u.SetWindowLongPtrW(hwnd, GWLP_HWNDPARENT, progman)
    u.SetWindowLongPtrW(hwnd, GWL_EXSTYLE, desktop_exstyle(u.GetWindowLongPtrW(hwnd, GWL_EXSTYLE)))
    u.SetWindowPos(hwnd, HWND_BOTTOM, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE)
    _managed.add(int(hwnd))
    _install_filter()


def _install_filter() -> None:
    global _filter
    if _filter is not None:
        return
    from ctypes import wintypes

    from PySide6.QtCore import QAbstractNativeEventFilter, QCoreApplication

    class WINDOWPOS(ctypes.Structure):
        _fields_ = [("hwnd", wintypes.HWND), ("hwndInsertAfter", wintypes.HWND),
                    ("x", ctypes.c_int), ("y", ctypes.c_int), ("cx", ctypes.c_int),
                    ("cy", ctypes.c_int), ("flags", ctypes.c_uint)]

    class KeepBottomFilter(QAbstractNativeEventFilter):
        def nativeEventFilter(self, event_type, message):
            if event_type == b"windows_generic_MSG" or event_type == "windows_generic_MSG":
                msg = wintypes.MSG.from_address(int(message))
                if msg.message == WM_WINDOWPOSCHANGING and (msg.hWnd or 0) in _managed and msg.lParam:
                    wp = WINDOWPOS.from_address(msg.lParam)
                    after, flags = keep_bottom(wp.hwndInsertAfter or 0, wp.flags)
                    wp.hwndInsertAfter = after
                    wp.flags = flags
            return False, 0

    _filter = KeepBottomFilter()
    QCoreApplication.instance().installNativeEventFilter(_filter)


if sys.platform != "win32":  # importable everywhere for the pure helpers
    pass
