"""Hex color math (OKLab, OKLCH, WCAG contrast), standard library only.

preview.js mirrors these formulas; change both together.
"""
from math import atan2, cos, hypot, sin


def _linear(hexcode):
    channels = (int(hexcode[i:i + 2], 16) / 255 for i in (1, 3, 5))
    return [u / 12.92 if u <= 0.04045 else ((u + 0.055) / 1.055) ** 2.4 for u in channels]


def _encode(u):
    u = min(max(u, 0), 1)
    u = 12.92 * u if u <= 0.0031308 else 1.055 * u ** (1 / 2.4) - 0.055
    return f"{round(u * 255):02x}"


def to_lab(hexcode):
    r, g, b = _linear(hexcode)
    l = (0.4122 * r + 0.5363 * g + 0.0514 * b) ** (1 / 3)
    m = (0.2119 * r + 0.6807 * g + 0.1074 * b) ** (1 / 3)
    s = (0.0883 * r + 0.2817 * g + 0.6300 * b) ** (1 / 3)
    return (0.2105 * l + 0.7936 * m - 0.0041 * s,
            1.9780 * l - 2.4286 * m + 0.4506 * s,
            0.0259 * l + 0.7828 * m - 0.8087 * s)


def _lab_to_linear(L, a, b):
    l = (L + 0.3963 * a + 0.2158 * b) ** 3
    m = (L - 0.1056 * a - 0.0639 * b) ** 3
    s = (L - 0.0895 * a - 1.2915 * b) ** 3
    return (4.0767 * l - 3.3077 * m + 0.2310 * s,
            -1.2684 * l + 2.6098 * m - 0.3413 * s,
            -0.0042 * l - 0.7034 * m + 1.7076 * s)


def _fits(rgb):
    return all(-0.0005 <= u <= 1.0005 for u in rgb)


def from_lab(L, a, b):
    """Out-of-range colors lose chroma (keeping lightness and hue) until they fit."""
    L = min(max(L, 0), 1)
    rgb = _lab_to_linear(L, a, b)
    if not _fits(rgb):
        low, high = 0.0, 1.0
        for _ in range(20):  # binary search for the largest chroma that fits
            k = (low + high) / 2
            low, high = (k, high) if _fits(_lab_to_linear(L, a * k, b * k)) else (low, k)
        rgb = _lab_to_linear(L, a * low, b * low)
    return "#" + "".join(map(_encode, rgb))


def mix(a, b, t):
    return from_lab(*(x + (y - x) * t for x, y in zip(to_lab(a), to_lab(b))))


def shade(hexcode, lightness, chroma):
    L, a, b = to_lab(hexcode)
    C, h = hypot(a, b) * chroma, atan2(b, a)
    return from_lab(L + lightness, C * cos(h), C * sin(h))


def set_lightness(hexcode, lightness):
    _, a, b = to_lab(hexcode)
    return from_lab(lightness, a, b)


def distance(a, b):
    return sum((x - y) ** 2 for x, y in zip(to_lab(a), to_lab(b))) ** 0.5


def contrast(a, b):
    """WCAG contrast ratio, 1 to 21. Normal text needs 4.5, large text 3."""
    def luminance(hexcode):
        r, g, bl = _linear(hexcode)
        return 0.2126 * r + 0.7152 * g + 0.0722 * bl

    high, low = sorted((luminance(a), luminance(b)), reverse=True)
    return (high + 0.05) / (low + 0.05)


def readable(color, background, target=4.5):
    """Keep the hue; darken only as far as contrast with the background requires."""
    lightness, result = to_lab(color)[0], color
    while contrast(result, background) < target and lightness > 0:
        lightness -= 0.005
        result = set_lightness(color, lightness)
    return result
