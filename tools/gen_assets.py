#!/usr/bin/env python3
"""Generate base64 assets for the HISANNO menu: logo, pill, glow, spark, icons."""
import base64
import io
import json
import math
import sys

from PIL import Image, ImageDraw, ImageFilter

S = 4  # supersample factor for antialiasing


def b64_png(img, optimize=True):
    buf = io.BytesIO()
    img.save(buf, "PNG", optimize=optimize)
    return base64.b64encode(buf.getvalue()).decode("ascii"), buf.tell()


def maybe_quantize(img, budget):
    """Quantize RGBA image with FASTOCTREE if PNG is over budget bytes."""
    data = b64_png(img)[1]
    if data <= budget:
        return img, data
    q = img.quantize(colors=256, method=Image.Quantize.FASTOCTREE)
    data2 = b64_png(q)[1]
    if data2 < data:
        return q, data2
    return img, data


# ---------------------------------------------------------------- source art
logo = Image.open("/tmp/arena-coding-uploads/logo.png").convert("RGBA")
pill = Image.open("/tmp/arena-coding-uploads/pill.png").convert("RGBA")

logo = logo.resize((256, 256), Image.LANCZOS)
logo, logo_n = maybe_quantize(logo, 70_000)

pill = pill.resize((900, 196), Image.LANCZOS)
pill, pill_n = maybe_quantize(pill, 80_000)

# ---------------------------------------------------------------- soft glow
def radial(size, power, core=0.0):
    img = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    px = img.load()
    c = (size - 1) / 2
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - c, y - c) / c
            if d >= 1:
                continue
            a = (1 - d) ** power
            if core and d < core:
                a = 1.0
            px[x, y] = (255, 255, 255, int(round(a * 255)))
    return img


shadow = radial(128, 2.6)
soft_dot = radial(64, 2.2)

# ---------------------------------------------------------------- spark star
def star(points=4, outer=0.47, inner=0.10, size=96):
    big = size * S
    img = Image.new("RGBA", (big, big), (255, 255, 255, 0))
    d = ImageDraw.Draw(img)
    c = big / 2
    R, r = big * outer, big * inner
    pts = []
    for i in range(points * 2):
        ang = math.pi * i / points - math.pi / 2
        rad = R if i % 2 == 0 else r
        pts.append((c + rad * math.cos(ang), c + rad * math.sin(ang)))
    d.polygon(pts, fill=(255, 255, 255, 255))
    return img.resize((size, size), Image.LANCZOS)


spark = star()

# ---------------------------------------------------------------- icons
W = (255, 255, 255, 255)


def canvas():
    img = Image.new("RGBA", (64 * S, 64 * S), (255, 255, 255, 0))
    return img, ImageDraw.Draw(img)


def finish(img):
    return img.resize((64, 64), Image.LANCZOS)


def line(d, pts, width):
    d.line([(x * S, y * S) for x, y in pts], fill=W, width=int(width * S), joint="curve")
    r = width * S / 2
    for x, y in [(pts[0][0] * S, pts[0][1] * S), (pts[-1][0] * S, pts[-1][1] * S)]:
        d.ellipse([x - r, y - r, x + r, y + r], fill=W)


def poly(d, pts, width=0):
    p = [(x * S, y * S) for x, y in pts]
    d.polygon(p, fill=W)
    if width:
        d.line(p + [p[0]], fill=W, width=int(width * S), joint="curve")


def ring(d, box, width):
    d.ellipse([box[0] * S, box[1] * S, box[2] * S, box[3] * S], outline=W, width=int(width * S))


def dot(d, cx, cy, r):
    d.ellipse([(cx - r) * S, (cy - r) * S, (cx + r) * S, (cy + r) * S], fill=W)


def rrect(d, box, rad, width=0, fill=False):
    b = [box[0] * S, box[1] * S, box[2] * S, box[3] * S]
    if fill:
        d.rounded_rectangle(b, radius=rad * S, fill=W)
    else:
        d.rounded_rectangle(b, radius=rad * S, outline=W, width=int(width * S))


def i_close():
    img, d = canvas()
    line(d, [(12, 12), (52, 52)], 5.5)
    line(d, [(52, 12), (12, 52)], 5.5)
    return finish(img)


def i_minus():
    img, d = canvas()
    line(d, [(11, 32), (53, 32)], 5.5)
    return finish(img)


def i_plus():
    img, d = canvas()
    line(d, [(11, 32), (53, 32)], 5.5)
    line(d, [(32, 11), (32, 53)], 5.5)
    return finish(img)


def i_chevron_down():
    img, d = canvas()
    line(d, [(12, 22), (32, 42), (52, 22)], 5.5)
    return finish(img)


def i_chevron_up():
    img, d = canvas()
    line(d, [(12, 42), (32, 22), (52, 42)], 5.5)
    return finish(img)


def i_send():
    img, d = canvas()
    poly(d, [(9, 30), (55, 9), (37, 55), (30, 37)])
    return finish(img)


def i_bell():
    img, d = canvas()
    d.ellipse([19 * S, 11 * S, 45 * S, 37 * S], fill=W)          # dome
    poly(d, [(14, 34), (50, 34), (55, 47), (9, 47)])              # skirt
    d.rounded_rectangle([28 * S, 5 * S, 36 * S, 14 * S], radius=4 * S, fill=W)  # handle
    dot(d, 32, 54, 4.5)                                            # clapper
    return finish(img)


def i_home():
    img, d = canvas()
    poly(d, [(32, 7), (58, 30), (49, 30), (49, 55), (15, 55), (15, 30), (6, 30)])
    return finish(img)


def i_crown():
    img, d = canvas()
    poly(d, [(9, 50), (9, 16), (22, 30), (32, 10), (42, 30), (55, 16), (55, 50)])
    d.rounded_rectangle([9 * S, 48 * S, 55 * S, 56 * S], radius=3 * S, fill=W)
    return finish(img)


def i_sniper():
    img, d = canvas()
    ring(d, (10, 10, 54, 54), 3.5)
    line(d, [(32, 3), (32, 17)], 3.5)
    line(d, [(32, 47), (32, 61)], 3.5)
    line(d, [(3, 32), (17, 32)], 3.5)
    line(d, [(47, 32), (61, 32)], 3.5)
    dot(d, 32, 32, 4)
    return finish(img)


def i_dots():
    img, d = canvas()
    dot(d, 14, 32, 5.5)
    dot(d, 32, 32, 5.5)
    dot(d, 50, 32, 5.5)
    return finish(img)


def i_server():
    img, d = canvas()
    rrect(d, (7, 9, 57, 30), 6, 3.5)
    rrect(d, (7, 34, 57, 55), 6, 3.5)
    dot(d, 17, 19.5, 3.2)
    dot(d, 17, 44.5, 3.2)
    line(d, [(28, 19.5), (48, 19.5)], 3)
    line(d, [(28, 44.5), (48, 44.5)], 3)
    return finish(img)


def i_chat():
    img, d = canvas()
    rrect(d, (6, 9, 58, 45), 12, 3.5)
    poly(d, [(17, 43), (17, 57), (33, 44)])
    for cx in (21, 32, 43):
        dot(d, cx, 27, 3.4)
    return finish(img)


def i_sliders():
    img, d = canvas()
    line(d, [(7, 21), (57, 21)], 3.5)
    line(d, [(7, 43), (57, 43)], 3.5)
    dot(d, 24, 21, 6)
    dot(d, 41, 43, 6)
    return finish(img)


def i_disk():
    img, d = canvas()
    rrect(d, (9, 9, 55, 55), 5, 3.5)
    d.rounded_rectangle([33 * S, 9 * S, 49 * S, 26 * S], radius=2 * S, fill=W)
    d.rounded_rectangle([18 * S, 36 * S, 46 * S, 55 * S], radius=2 * S, fill=W)
    return finish(img)


def i_key():
    img, d = canvas()
    ring(d, (8, 8, 34, 34), 3.5)
    line(d, [(30, 30), (55, 55)], 3.5)
    line(d, [(44, 44), (52, 36)], 3.5)
    line(d, [(50, 50), (58, 42)], 3.5)
    return finish(img)


def i_eye():
    img, d = canvas()
    ring(d, (5, 16, 59, 48), 3.5)
    dot(d, 32, 32, 7.5)
    return finish(img)


def i_screen():
    img, d = canvas()
    rrect(d, (5, 9, 59, 43), 5, 3.5)
    line(d, [(32, 43), (32, 52)], 3.5)
    line(d, [(20, 55), (44, 55)], 3.5)
    return finish(img)


def i_bolt():
    img, d = canvas()
    poly(d, [(37, 5), (14, 35), (27, 35), (24, 59), (49, 28), (35, 28), (42, 5)])
    return finish(img)


def i_refresh():
    img, d = canvas()
    d.arc([9 * S, 9 * S, 55 * S, 55 * S], start=40, end=310, fill=W, width=int(3.5 * S))
    # arrowhead at arc start (40 degrees, clockwise from 3 o'clock)
    a = math.radians(40)
    cx = cy = 32
    px, py = cx + 23 * math.cos(a), cy + 23 * math.sin(a)
    tx, ty = -math.sin(a), math.cos(a)  # tangent (clockwise)
    nx, ny = math.cos(a), math.sin(a)   # outward normal
    tip = (px + tx * 9, py + ty * 9)
    b1 = (px - tx * 5 + nx * 7, py - ty * 5 + ny * 7)
    b2 = (px - tx * 5 - nx * 7, py - ty * 5 - ny * 7)
    poly(d, [tip, b1, b2])
    return finish(img)


def i_shuffle():
    img, d = canvas()
    line(d, [(5, 21), (30, 21)], 3.5)
    line(d, [(30, 21), (47, 42)], 3.5)
    poly(d, [(44, 35), (60, 44), (46, 53)])
    line(d, [(5, 43), (30, 43)], 3.5)
    line(d, [(30, 43), (47, 22)], 3.5)
    poly(d, [(44, 15), (60, 24), (46, 33)])
    return finish(img)


def i_bag():
    img, d = canvas()
    rrect(d, (11, 22, 53, 57), 5, 3.5)
    d.arc([21 * S, 6 * S, 43 * S, 34 * S], start=180, end=360, fill=W, width=int(3.5 * S))
    return finish(img)


def i_clock():
    img, d = canvas()
    ring(d, (7, 7, 57, 57), 3.5)
    line(d, [(32, 32), (32, 15)], 3.5)
    line(d, [(32, 32), (45, 39)], 3.5)
    return finish(img)


ICONS = {
    "close": i_close, "minus": i_minus, "plus": i_plus,
    "chevron_down": i_chevron_down, "chevron_up": i_chevron_up,
    "send": i_send, "bell": i_bell, "home": i_home, "crown": i_crown,
    "sniper": i_sniper, "dots": i_dots, "server": i_server, "chat": i_chat,
    "sliders": i_sliders, "disk": i_disk, "key": i_key, "eye": i_eye,
    "screen": i_screen, "bolt": i_bolt, "refresh": i_refresh,
    "shuffle": i_shuffle, "bag": i_bag, "clock": i_clock,
}

assets = {}
report = []

data, n = b64_png(logo)
assets["logo"] = data
report.append(("logo", logo.size, n, len(data)))
data, n = b64_png(pill)
assets["pill"] = data
report.append(("pill", pill.size, n, len(data)))
for name, img in (("shadow", shadow), ("dot", soft_dot), ("spark", spark)):
    data, n = b64_png(img)
    assets[name] = data
    report.append((name, img.size, n, len(data)))
for name, fn in ICONS.items():
    data, n = b64_png(fn())
    assets["i_" + name] = data
    report.append(("i_" + name, (64, 64), n, len(data)))

total_png = sum(r[2] for r in report)
total_b64 = sum(r[3] for r in report)
for r in report:
    print(f"{r[0]:16} {str(r[1]):12} png={r[2]:7} b64={r[3]:7}")
print(f"TOTAL png={total_png} b64={total_b64}")

with open("/tmp/assets.json", "w") as f:
    json.dump(assets, f)
print("written /tmp/assets.json", len(assets), "entries")
