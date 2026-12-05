import uuid

from habit_tracker.single_instance import SingleInstance


def test_second_instance_forwards(qtbot):
    key = "sn-test-" + uuid.uuid4().hex[:8]
    a = SingleInstance(key)
    assert a.is_primary()
    b = SingleInstance(key)
    assert not b.is_primary()
    with qtbot.waitSignal(a.received, timeout=3000) as s:
        assert b.send(["new"])
    assert s.args == [["new"]]
