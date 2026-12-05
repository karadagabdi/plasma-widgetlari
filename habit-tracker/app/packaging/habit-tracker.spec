# PyInstaller spec: build/pyinstaller/HabitTracker/ (one folder)
# Run from habit-tracker/app:  pyinstaller packaging/habit-tracker.spec
import sys
from pathlib import Path

APP = Path(SPECPATH).parent
SRC = APP / "src" / "habit_tracker"
ICO = APP / "build" / "icons" / "icon.ico"

# Qt's xcb plugin needs libxcb-cursor, which many desktops don't install
extra_bins = []
if sys.platform.startswith("linux"):
    import glob
    extra_bins = [(p, ".") for p in glob.glob("/usr/lib/*/libxcb-cursor.so.0")][:1]
    if not extra_bins:
        raise SystemExit("libxcb-cursor.so.0 not found: install libxcb-cursor0")

a = Analysis(
    [str(APP / "packaging" / "launcher.py")],
    pathex=[str(APP / "src")],
    binaries=extra_bins,
    datas=[(str(SRC / "qml"), "habit_tracker/qml"), (str(SRC / "icons"), "habit_tracker/icons")],
    hiddenimports=["PySide6.QtSvg", "PySide6.QtDBus", "PySide6.QtNetwork", "PySide6.QtQuickControls2"],
    excludes=["tkinter", "PySide6.QtWebEngineCore", "PySide6.QtWebEngineWidgets", "PySide6.QtWebEngineQuick",
              "PySide6.Qt3DCore", "PySide6.QtMultimedia", "PySide6.QtCharts", "PySide6.QtDataVisualization",
              "PySide6.QtGraphs", "PySide6.QtPdf", "PySide6.QtLocation", "PySide6.QtPositioning",
              "PySide6.QtSql", "PySide6.QtTest", "PySide6.QtBluetooth", "PySide6.QtSerialPort"],
)
# ---- drop the parts of Qt this app never uses (keeps the download small) ----
import re

UNUSED = re.compile(
    r"WebEngine|WebChannel|WebSockets|WebView|Quick3D|Qt3D|3DCore|3DRender|3DInput|3DLogic|3DAnimation|3DExtras"
    r"|Pdf|Charts|DataVisualization|Graphs|Multimedia|SpatialAudio|Location|Positioning|Sensors"
    r"|TextToSpeech|RemoteObjects|Scxml|StateMachine|ShaderTools|Bluetooth|Nfc|SerialPort|SerialBus"
    r"|Qt6Sql|Qt6Test|QuickTest|Designer|Qt6Help|VirtualKeyboard|Qt5Compat|Lottie|HttpServer|Protobuf|Grpc"
    r"|Imagine|Material|Universal|FluentWinUI3|LabsStyleKit|WaylandCompositor|libgtk|libgdk|gtk3"
    r"|/translations/",
)
QML_KEEP = ("QtQml", "QtQuick", "QtCore", "QtNetwork")


def keep(entry):
    name = entry[0].replace("\\", "/")
    if "Qt/qml/" in name and name.split("Qt/qml/", 1)[1].split("/")[0] not in QML_KEEP:
        return False
    return not UNUSED.search(name)


a.binaries = [e for e in a.binaries if keep(e)]
a.datas = [e for e in a.datas if keep(e)]

pyz = PYZ(a.pure)
exe = EXE(
    pyz, a.scripts, [],
    exclude_binaries=True,
    name="HabitTracker",
    console=False,
    icon=str(ICO) if sys.platform == "win32" and ICO.exists() else None,
)
coll = COLLECT(exe, a.binaries, a.datas, name="HabitTracker")
