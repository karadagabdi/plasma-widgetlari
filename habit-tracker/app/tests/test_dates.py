from datetime import date

from habit_tracker.dates import days, monday, range_title, weekday_short


def test_monday():
    assert monday(date(2026, 12, 3)) == date(2026, 11, 30)
    assert monday(date(2026, 11, 30)) == date(2026, 11, 30)


def test_days_default_this_week():
    d = days(None, 7, date(2026, 12, 3))
    assert d[0] == date(2026, 11, 30) and d[-1] == date(2026, 12, 6) and len(d) == 7


def test_days_from_start():
    assert days(date(2026, 11, 1), 30, date(2026, 12, 3))[-1] == date(2026, 11, 30)


def test_title_tr_same_month():
    assert range_title(date(2026, 11, 1), date(2026, 11, 30), "tr") == "1–30 Kasım"


def test_title_tr_cross_month():
    assert range_title(date(2026, 11, 29), date(2026, 12, 5), "tr") == "29 Kasım – 5 Aralık"


def test_title_en_same_month():
    assert range_title(date(2026, 11, 1), date(2026, 11, 7), "en") == "November 1–7"


def test_title_en_cross_month():
    assert range_title(date(2026, 11, 29), date(2026, 12, 5), "en") == "November 29 – December 5"


def test_title_single_day():
    assert range_title(date(2026, 8, 3), date(2026, 8, 3), "tr") == "3 Ağustos"
    assert range_title(date(2026, 8, 3), date(2026, 8, 3), "en") == "August 3"


def test_weekday_short():
    assert weekday_short(date(2026, 11, 29), "tr") == "Paz"
    assert weekday_short(date(2026, 12, 3), "en") == "Thu"
