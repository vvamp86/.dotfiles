"""Minimal hex <-> OKLab/OKLCH, standard library only (constants rounded to 4 places)."""
from math import atan2, cos, hypot, sin


def to_lab(hexcode):
    r, g, b = (int(hexcode[i:i + 2], 16) / 255 for i in (1, 3, 5))
    r, g, b = (u / 12.92 if u <= 0.04045 else ((u + 0.055) / 1.055) ** 2.4 for u in (r, g, b))
    l = (0.4122 * r + 0.5363 * g + 0.0514 * b) ** (1 / 3)
    m = (0.2119 * r + 0.6807 * g + 0.1074 * b) ** (1 / 3)
    s = (0.0883 * r + 0.2817 * g + 0.6300 * b) ** (1 / 3)
    return (0.2105 * l + 0.7936 * m - 0.0041 * s,
            1.9780 * l - 2.4286 * m + 0.4506 * s,
            0.0259 * l + 0.7828 * m - 0.8087 * s)


def from_lab(L, a, b):
    l = (L + 0.3963 * a + 0.2158 * b) ** 3
    m = (L - 0.1056 * a - 0.0639 * b) ** 3
    s = (L - 0.0895 * a - 1.2915 * b) ** 3
    rgb = (4.0767 * l - 3.3077 * m + 0.2310 * s,
           -1.2684 * l + 2.6098 * m - 0.3413 * s,
           -0.0042 * l - 0.7034 * m + 1.7076 * s)
    out = "#"
    for u in rgb:
        u = min(max(u, 0), 1)  # out-of-range colors are simply clipped
        u = 12.92 * u if u <= 0.0031308 else 1.055 * u ** (1 / 2.4) - 0.055
        out += f"{round(u * 255):02x}"
    return out


def mix(a, b, t):
    return from_lab(*(x + (y - x) * t for x, y in zip(to_lab(a), to_lab(b))))


def shade(hexcode, lightness, chroma):
    L, a, b = to_lab(hexcode)
    C, h = hypot(a, b) * chroma, atan2(b, a)
    return from_lab(L + lightness, C * cos(h), C * sin(h))


def distance(a, b):
    return sum((x - y) ** 2 for x, y in zip(to_lab(a), to_lab(b))) ** 0.5
