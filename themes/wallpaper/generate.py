#!/usr/bin/env python3
"""NIGHTSHIFT wallpaper generator: a procedural neon city skyline at night.

Pure Python standard library (no Pillow). Deterministic: same seed, same image.

    python3 generate.py                       # nightcity.png, 1920x1080, seed 2077
    python3 generate.py out.png 2560 1440 7   # other size / seed
"""
import math
import random
import struct
import sys
import zlib

OUT = sys.argv[1] if len(sys.argv) > 1 else "nightcity.png"
W = int(sys.argv[2]) if len(sys.argv) > 2 else 1920
H = int(sys.argv[3]) if len(sys.argv) > 3 else 1080
SEED = int(sys.argv[4]) if len(sys.argv) > 4 else 2077
rnd = random.Random(SEED)


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


# NIGHTSHIFT palette
BG, BG2, SURFACE = hexrgb("080b12"), hexrgb("101522"), hexrgb("151b29")
PURPLE, GREEN, CYAN = hexrgb("a855f7"), hexrgb("39ff14"), hexrgb("00e5ff")
BORDER, ERROR, WARN = hexrgb("6d28d9"), hexrgb("ff4d6d"), hexrgb("facc15")

px = bytearray(W * H * 3)


def blend(x, y, c, a):
    if 0 <= x < W and 0 <= y < H and a > 0:
        i = (y * W + x) * 3
        for k in range(3):
            px[i + k] = int(px[i + k] + (c[k] - px[i + k]) * min(a, 1.0))


def add(x, y, c, a):  # additive light (glow, haze)
    if 0 <= x < W and 0 <= y < H and a > 0:
        i = (y * W + x) * 3
        for k in range(3):
            px[i + k] = min(255, int(px[i + k] + c[k] * a))


def rect(x0, y0, x1, y1, c, a=1.0, additive=False):
    x0, y0 = max(0, int(x0)), max(0, int(y0))
    x1, y1 = min(W, int(x1)), min(H, int(y1))
    f = add if additive else blend
    for y in range(y0, y1):
        for x in range(x0, x1):
            f(x, y, c, a)


def lerp(a, b, t):
    return tuple(int(a[k] + (b[k] - a[k]) * t) for k in range(3))


HORIZON = int(H * 0.80)   # street level
s = H / 1080              # scale factor for other resolutions

# 1. sky: deep black at the top -> navy -> violet haze at the horizon
for y in range(HORIZON):
    t = y / HORIZON
    c = lerp(hexrgb("05070d"), BG2, t ** 1.4) if t < 0.75 else lerp(BG2, hexrgb("2a1250"), ((t - 0.75) / 0.25) ** 2)
    row = bytes(c) * W
    px[y * W * 3:(y + 1) * W * 3] = row

# 2. a few stars in the upper sky
for _ in range(int(260 * s)):
    x, y = rnd.randrange(W), rnd.randrange(int(HORIZON * 0.55))
    add(x, y, (200, 210, 235), rnd.uniform(0.15, 0.55))

# 3. haze moon, low and dim, behind the skyline (soft edge, two cloud bands)
mx, my, mr = int(W * 0.70), int(H * 0.36), int(150 * s)
bands = [(my + int(mr * 0.30), int(5 * s)), (my + int(mr * 0.55), int(9 * s))]
for y in range(my - mr * 3, my + mr * 3):
    in_band = any(b <= y < b + bh for b, bh in bands)
    for x in range(mx - mr * 3, mx + mr * 3):
        d = math.hypot(x - mx, y - my) / mr
        if d < 1:
            edge = min(1.0, (1 - d) / 0.04)
            core = 0.18 + 0.20 * (1 - d) ** 0.6
            add(x, y, (150, 95, 225), core * edge * (0.25 if in_band else 1.0))
        if d < 3.2:
            add(x, y, PURPLE, 0.07 * max(0.0, (3.2 - d) / 2.2) ** 2)


def skyline(base_color, hmin, hmax, wmin, wmax, windows, neon, gap=(0, 6)):
    """Draw one row of buildings standing on the horizon. Returns building rects."""
    out, x = [], -rnd.randint(0, 40)
    while x < W:
        w = int(rnd.randint(wmin, wmax) * s)
        h = int(rnd.uniform(hmin, hmax) * H)
        top = HORIZON - h
        rect(x, top, x + w, HORIZON, base_color)
        # stepped roof / tower on some buildings
        if rnd.random() < 0.35:
            tw = max(6, w // rnd.randint(2, 4))
            tx = x + rnd.randint(0, max(1, w - tw))
            th = int(rnd.uniform(0.03, 0.09) * H)
            rect(tx, top - th, tx + tw, top, base_color)
            if rnd.random() < 0.5:  # antenna with a red light
                ax = tx + tw // 2
                rect(ax, top - th - int(40 * s), ax + 2, top - th, base_color)
                add(ax, top - th - int(40 * s), ERROR, 1.0)
                for r in range(1, 6):
                    for dx in range(-r, r + 1):
                        add(ax + dx, top - th - int(40 * s), ERROR, 0.08)
        if windows:
            cw, ch, gx, gy = int(4 * s) or 1, int(6 * s) or 1, int(9 * s), int(13 * s)
            for wy in range(top + gy, HORIZON - gy, gy):
                for wx in range(x + int(6 * s), x + w - int(6 * s), gx):
                    p = rnd.random()
                    if p < windows:
                        col = rnd.choices([CYAN, PURPLE, (255, 214, 150), GREEN], [5, 4, 3, 1])[0]
                        rect(wx, wy, wx + cw, wy + ch, col, rnd.uniform(0.25, 0.75))
        out.append((x, top, w, h))
        x += w + int(rnd.randint(*gap) * s)
    return out


# 4. three depth layers: far (lighter, hazy) -> near (darkest, most lights)
skyline(hexrgb("141c33"), 0.22, 0.48, 40, 110, 0.04, False)
mid = skyline(hexrgb("0d1324"), 0.15, 0.40, 50, 130, 0.08, False, gap=(2, 14))
near = skyline(hexrgb("06080f"), 0.08, 0.30, 70, 170, 0.11, True, gap=(4, 30))

# 5. vertical neon signs with glow on some near buildings
signs = []
for (x, top, w, h) in near:
    if h > H * 0.12 and rnd.random() < 0.6:
        col = rnd.choices([PURPLE, CYAN, GREEN, ERROR], [5, 5, 2, 1])[0]
        sx = x + rnd.randint(int(8 * s), max(int(9 * s), w - int(14 * s)))
        sy = top + rnd.randint(int(10 * s), int(h * 0.3) + int(11 * s))
        sh = int(rnd.uniform(0.25, 0.55) * h)
        sw = int(5 * s) or 1
        for g, a in ((14, 0.05), (9, 0.07), (5, 0.10), (2, 0.18)):   # glow halo
            rect(sx - g * s, sy - g * s, sx + sw + g * s, sy + sh + g * s, col, a, additive=True)
        rect(sx, sy, sx + sw, sy + sh, col, 0.95)
        rect(sx + 1, sy, sx + sw - 1, sy + sh, (255, 255, 255), 0.35)  # hot core
        signs.append((sx, sw, sh, col))

# 6. horizontal billboard strips on a few mid buildings
for (x, top, w, h) in rnd.sample(mid, k=min(5, len(mid))):
    col = rnd.choice([CYAN, PURPLE])
    by = top + int(h * rnd.uniform(0.2, 0.5))
    rect(x + 4 * s, by, x + w - 4 * s, by + 3 * s, col, 0.55)
    rect(x + 4 * s, by - 6 * s, x + w - 4 * s, by + 9 * s, col, 0.05, additive=True)

# 7. horizon light band
for y in range(HORIZON - int(60 * s), HORIZON):
    a = ((y - (HORIZON - 60 * s)) / (60 * s)) ** 3 * 0.25
    for x in range(W):
        add(x, y, PURPLE, a)

# 8. wet street: dark gradient, neon reflections, perspective grid
for y in range(HORIZON, H):
    t = (y - HORIZON) / (H - HORIZON)
    c = lerp(hexrgb("0b0e1a"), hexrgb("04050a"), t)
    px[y * W * 3:(y + 1) * W * 3] = bytes(c) * W
for sx, sw, sh, col in signs:                       # blurred reflections
    for y in range(HORIZON, min(H, HORIZON + int(sh * 0.9))):
        fade = 1 - (y - HORIZON) / (sh * 0.9)
        wob = int(1.5 * s * math.sin(y * 0.18))
        rect(sx - 2 * s + wob, y, sx + sw + 2 * s + wob, y + 1, col, 0.22 * fade, additive=True)
vx, vy = W // 2, HORIZON - int(H * 0.08)            # vanishing point
for k in range(1, 18):                              # horizontal grid lines
    y = HORIZON + int((k / 17) ** 2.2 * (H - HORIZON))
    a = 0.05 + 0.20 * (y - HORIZON) / (H - HORIZON)
    rect(0, y, W, y + 1, CYAN, a, additive=True)
for k in range(-16, 17):                            # lines to the vanishing point
    bx = vx + k * W / 12
    for y in range(HORIZON, H):
        t = (y - vy) / (H - vy)
        x = int(vx + (bx - vx) * t)
        add(x, y, CYAN, 0.04 + 0.16 * (y - HORIZON) / (H - HORIZON))

# 9. rain: faint diagonal streaks
for _ in range(int(900 * s)):
    x, y, ln = rnd.randrange(W), rnd.randrange(H), rnd.randint(int(8 * s), int(22 * s))
    for i in range(ln):
        add(x + i // 4, y + i, (150, 170, 220), 0.05)

# 10. scanlines + vignette, then PNG encode
raw = bytearray()
cx, cy = W / 2, H / 2
maxd = math.hypot(cx, cy)
for y in range(H):
    raw.append(0)  # PNG filter: none
    scan = 0.93 if y % 3 == 0 else 1.0
    row = px[y * W * 3:(y + 1) * W * 3]
    dy2 = (y - cy) ** 2
    for x in range(W):
        v = scan * (1 - 0.45 * (math.sqrt((x - cx) ** 2 + dy2) / maxd) ** 2.2)
        i = x * 3
        raw += bytes((int(row[i] * v), int(row[i + 1] * v), int(row[i + 2] * v)))


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)


with open(OUT, "wb") as f:
    f.write(b"\x89PNG\r\n\x1a\n")
    f.write(chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 2, 0, 0, 0)))
    f.write(chunk(b"IDAT", zlib.compress(bytes(raw), 9)))
    f.write(chunk(b"IEND", b""))
print(f"wrote {OUT} ({W}x{H}, seed {SEED})")
