from habit_tracker.geometry import fit_to_screens

SCREEN = (0, 0, 1920, 1080)


def test_fit_offscreen():
    assert fit_to_screens((5000, 5000, 260, 220), [SCREEN]) == (40, 40, 260, 220)


def test_fit_visible_unchanged():
    assert fit_to_screens((100, 100, 260, 220), [SCREEN]) == (100, 100, 260, 220)


def test_fit_second_screen():
    assert fit_to_screens((2000, 100, 260, 220), [SCREEN, (1920, 0, 1920, 1080)]) == (2000, 100, 260, 220)


def test_fit_barely_visible_is_moved():
    assert fit_to_screens((1900, 100, 260, 220), [SCREEN]) == (40, 40, 260, 220)


def test_fit_min_size():
    assert fit_to_screens((10, 10, 20, 20), [SCREEN])[2:] == (160, 120)


def test_fit_too_big():
    assert fit_to_screens((0, 0, 5000, 5000), [SCREEN]) == (0, 0, 1920, 1080)


def test_fit_no_screens_unchanged():
    assert fit_to_screens((5, 5, 200, 200), []) == (5, 5, 200, 200)
