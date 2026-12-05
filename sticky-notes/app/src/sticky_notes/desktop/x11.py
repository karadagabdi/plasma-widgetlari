"""X11 / XWayland: ask the window manager to keep a window below the others,
on every workspace, and out of the taskbar and pager (EWMH)."""
import ctypes
import ctypes.util

_lib = None
_display = None

STATES = ("_NET_WM_STATE_BELOW", "_NET_WM_STATE_SKIP_TASKBAR",
          "_NET_WM_STATE_SKIP_PAGER", "_NET_WM_STATE_STICKY")


class _XClientMessageEvent(ctypes.Structure):
    _fields_ = [("type", ctypes.c_int), ("serial", ctypes.c_ulong),
                ("send_event", ctypes.c_int), ("display", ctypes.c_void_p),
                ("window", ctypes.c_ulong), ("message_type", ctypes.c_ulong),
                ("format", ctypes.c_int), ("data", ctypes.c_long * 5)]


class _XEvent(ctypes.Union):
    _fields_ = [("xclient", _XClientMessageEvent), ("pad", ctypes.c_long * 24)]


def _x():
    global _lib, _display
    if _lib is None:
        name = ctypes.util.find_library("X11")
        if not name:
            return None, None
        _lib = ctypes.CDLL(name)
        _lib.XOpenDisplay.restype = ctypes.c_void_p
        _lib.XOpenDisplay.argtypes = [ctypes.c_char_p]
        _lib.XInternAtom.restype = ctypes.c_ulong
        _lib.XInternAtom.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
        _lib.XDefaultRootWindow.restype = ctypes.c_ulong
        _lib.XDefaultRootWindow.argtypes = [ctypes.c_void_p]
        _lib.XSendEvent.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_int,
                                    ctypes.c_long, ctypes.POINTER(_XEvent)]
        _lib.XFlush.argtypes = [ctypes.c_void_p]
        _lib.XChangeProperty.argtypes = [ctypes.c_void_p, ctypes.c_ulong, ctypes.c_ulong,
                                         ctypes.c_ulong, ctypes.c_int, ctypes.c_int,
                                         ctypes.c_void_p, ctypes.c_int]
        _display = _lib.XOpenDisplay(None)
    return _lib, _display


def pin(window_id: int) -> bool:
    lib, dpy = _x()
    if not lib or not dpy:
        return False
    atom = lambda n: lib.XInternAtom(dpy, n.encode(), 0)  # noqa: E731
    root = lib.XDefaultRootWindow(dpy)
    wm_state = atom("_NET_WM_STATE")
    for i in range(0, len(STATES), 2):       # two states per message
        ev = _XEvent()
        ev.xclient.type = 33                 # ClientMessage
        ev.xclient.send_event = 1
        ev.xclient.window = window_id
        ev.xclient.message_type = wm_state
        ev.xclient.format = 32
        ev.xclient.data[0] = 1               # _NET_WM_STATE_ADD
        ev.xclient.data[1] = atom(STATES[i])
        ev.xclient.data[2] = atom(STATES[i + 1])
        ev.xclient.data[3] = 1               # normal application
        lib.XSendEvent(dpy, root, 0, (1 << 19) | (1 << 20), ctypes.byref(ev))
    all_desktops = ctypes.c_ulong(0xFFFFFFFF)
    lib.XChangeProperty(dpy, window_id, atom("_NET_WM_DESKTOP"), 6, 32, 0,  # XA_CARDINAL, replace
                        ctypes.byref(all_desktops), 1)
    lib.XFlush(dpy)
    return True
