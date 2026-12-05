import subprocess
import sys
import uuid

from habit_tracker.single_instance import SingleInstance

SECOND = """
import sys
from PySide6.QtCore import QCoreApplication
from habit_tracker.single_instance import SingleInstance
app = QCoreApplication([])
s = SingleInstance(sys.argv[1])
sys.exit(0 if (not s.is_primary() and s.send(["new"])) else 3)
"""


def test_second_instance_forwards(qtbot):
    key = "it-test-" + uuid.uuid4().hex[:8]
    a = SingleInstance(key)
    assert a.is_primary()
    with qtbot.waitSignal(a.received, timeout=10000) as s:
        proc = subprocess.Popen([sys.executable, "-c", SECOND, key])
    assert proc.wait(10) == 0
    assert s.args == [["new"]]
