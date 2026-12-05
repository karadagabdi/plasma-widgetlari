"""Date columns and the localized range title (same rules as the widget)."""
from datetime import date, timedelta

MONTHS = {
    "tr": ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos",
           "Eylül", "Ekim", "Kasım", "Aralık"],
    "en": ["January", "February", "March", "April", "May", "June", "July", "August",
           "September", "October", "November", "December"],
}
WEEKDAYS = {
    "tr": ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"],
    "en": ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"],
}


def monday(d: date) -> date:
    return d - timedelta(days=d.weekday())


def days(start: date | None, count: int, today: date) -> list[date]:
    first = start or monday(today)
    return [first + timedelta(days=i) for i in range(count)]


def weekday_short(d: date, lang: str) -> str:
    return WEEKDAYS[lang][d.weekday()]


def range_title(a: date, b: date, lang: str) -> str:
    m = MONTHS[lang]
    same_month = (a.year, a.month) == (b.year, b.month)
    if lang == "tr":
        if a == b:
            return f"{a.day} {m[a.month - 1]}"
        if same_month:
            return f"{a.day}–{b.day} {m[a.month - 1]}"
        return f"{a.day} {m[a.month - 1]} – {b.day} {m[b.month - 1]}"
    if a == b:
        return f"{m[a.month - 1]} {a.day}"
    if same_month:
        return f"{m[a.month - 1]} {a.day}–{b.day}"
    return f"{m[a.month - 1]} {a.day} – {m[b.month - 1]} {b.day}"
