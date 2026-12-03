"""Keep restored windows on a screen that is actually there."""
Rect = tuple[int, int, int, int]  # x, y, w, h

MIN_W, MIN_H, VISIBLE, MARGIN = 160, 120, 40, 40


def _overlap(a: Rect, b: Rect) -> tuple[int, int]:
    w = min(a[0] + a[2], b[0] + b[2]) - max(a[0], b[0])
    h = min(a[1] + a[3], b[1] + b[3]) - max(a[1], b[1])
    return max(w, 0), max(h, 0)


def fit_to_screens(rect: Rect, screens: list[Rect]) -> Rect:
    if not screens:
        return rect
    x, y = rect[0], rect[1]
    w, h = max(rect[2], MIN_W), max(rect[3], MIN_H)
    screen = next((s for s in screens
                   if min(_overlap((x, y, w, h), s)) >= VISIBLE), None)
    if screen is None:
        screen = screens[0]
        x, y = screen[0] + MARGIN, screen[1] + MARGIN
    sx, sy, sw, sh = screen
    if w > sw or h > sh:
        w, h = min(w, sw), min(h, sh)
        x = min(max(x, sx), sx + sw - w)
        y = min(max(y, sy), sy + sh - h)
    return x, y, w, h
