#!/usr/bin/env python3
"""Gera as texturas procedurais do ETHERIA (v0.3.0).

Estilo fantasia anime estilizado, texturas pequenas (128-512px), tiling
sem emendas (ruido periodico + desenhos com wrap), leves para Android.
Uso: python3 tools/generate_textures.py  -> assets/textures/*.png
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "textures")
os.makedirs(OUT, exist_ok=True)
rng = random.Random(20261222)


def periodic_noise(size, cells, seed):
    """Ruido de valor periodico (tileavel) em [0,1]."""
    r = np.random.RandomState(seed)
    grid = r.rand(cells, cells)
    xs = np.linspace(0, cells, size, endpoint=False)
    x0 = np.floor(xs).astype(int) % cells
    x1 = (x0 + 1) % cells
    fx = xs - np.floor(xs)
    fx = fx * fx * (3 - 2 * fx)
    top = grid[np.ix_(x0, x0)] * (1 - fx)[None, :] + grid[np.ix_(x0, x1)] * fx[None, :]
    bot = grid[np.ix_(x1, x0)] * (1 - fx)[None, :] + grid[np.ix_(x1, x1)] * fx[None, :]
    return top * (1 - fx)[:, None] + bot * fx[:, None]


def fbm(size, seed, octaves=(4, 8, 16, 32)):
    total, amp, norm = np.zeros((size, size)), 1.0, 0.0
    for i, cells in enumerate(octaves):
        total += periodic_noise(size, cells, seed + i * 17) * amp
        norm += amp
        amp *= 0.55
    return total / norm


def blend(size, colors, seed, octaves=(4, 8, 16, 32)):
    """Mistura cores (lista de RGB) pelo fbm."""
    n = fbm(size, seed, octaves)
    stops = np.array(colors, dtype=float)
    pos = n * (len(colors) - 1)
    lo = np.clip(np.floor(pos).astype(int), 0, len(colors) - 2)
    frac = (pos - lo)[..., None]
    img = stops[lo] * (1 - frac) + stops[lo + 1] * frac
    return Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))


def wrap(draw_fn, size):
    """Desenha com wrap nos 9 deslocamentos (sem emendas)."""
    for dx in (-size, 0, size):
        for dy in (-size, 0, size):
            draw_fn(dx, dy)


def save(img, name):
    path = os.path.join(OUT, name)
    img.save(path, optimize=True)
    print(name, img.size, os.path.getsize(path), "bytes")


# ---------------------------------------------------------------- grama
def grass():
    s = 512
    img = blend(s, [(38, 96, 42), (62, 140, 58), (96, 176, 74), (140, 196, 92)], 11)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(5200):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        h, lean = rng.uniform(5, 13), rng.uniform(-3, 3)
        col = rng.choice([(46, 128, 52, 200), (86, 178, 80, 200),
                          (128, 205, 96, 190), (34, 96, 44, 200)])
        wrap(lambda dx, dy, x=x, y=y, h=h, lean=lean, col=col:
             d.line([x + dx, y + dy, x + lean + dx, y - h + dy], fill=col, width=2), s)
    for _ in range(46):  # florzinhas raras
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        col = rng.choice([(255, 190, 210, 230), (255, 240, 170, 230), (230, 220, 255, 230)])
        wrap(lambda dx, dy, x=x, y=y, col=col:
             d.ellipse([x - 2 + dx, y - 2 + dy, x + 2 + dx, y + 2 + dy], fill=col), s)
    save(img, "grass.png")


def dirt():
    s = 256
    img = blend(s, [(118, 86, 54), (150, 112, 70), (178, 138, 92), (196, 160, 110)], 23)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(260):
        x, y, r = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(2, 7)
        col = rng.choice([(140, 128, 112, 220), (105, 82, 58, 220), (190, 170, 140, 210)])
        wrap(lambda dx, dy, x=x, y=y, r=r, col=col:
             d.ellipse([x - r + dx, y - r * 0.7 + dy, x + r + dx, y + r * 0.7 + dy], fill=col), s)
    for _ in range(60):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        wrap(lambda dx, dy, x=x, y=y:
             d.line([x + dx, y + dy, x + rng.uniform(-14, 14) + dx, y + rng.uniform(-4, 4) + dy],
                    fill=(96, 70, 44, 120), width=2), s)
    save(img, "dirt_path.png")


def cobble():
    s = 256
    img = Image.new("RGB", (s, s), (84, 78, 70))
    d = ImageDraw.Draw(img, "RGBA")
    cell = 64
    for row in range(4):
        off = (row % 2) * cell // 2
        for col in range(-1, 5):
            x, y = col * cell + off, row * cell
            tone = rng.randint(-14, 16)
            base = (168 + tone, 158 + tone, 140 + tone)
            def stone(dx, dy, x=x, y=y, base=base):
                d.rounded_rectangle([x + 4 + dx, y + 4 + dy, x + cell - 4 + dx, y + cell - 4 + dy],
                                    radius=16, fill=base + (255,))
                d.rounded_rectangle([x + 10 + dx, y + 8 + dy, x + cell - 16 + dx, y + 22 + dy],
                                    radius=8, fill=(255, 250, 235, 70))
            wrap(stone, s)
    noise = blend(s, [(0, 0, 0), (255, 255, 255)], 31, (16, 32, 64)).convert("L")
    img = Image.composite(img, Image.blend(img, Image.new("RGB", (s, s), (90, 84, 72)), 0.5),
                          noise.point(lambda v: 70 if v > 140 else 0))
    save(img, "cobble.png")


def plaster():
    s = 256
    img = blend(s, [(226, 214, 192), (240, 230, 208), (250, 242, 224)], 41, (4, 8, 16))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(26):
        x, y, r = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(10, 34)
        wrap(lambda dx, dy, x=x, y=y, r=r:
             d.ellipse([x - r + dx, y - r + dy, x + r + dx, y + r + dy],
                       fill=(214, 196, 168, 46)), s)
    for _ in range(7):  # rachadurinhas
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        pts = [(x, y)]
        for _ in range(5):
            x += rng.uniform(-12, 12); y += rng.uniform(4, 16); pts.append((x, y))
        wrap(lambda dx, dy, pts=pts:
             d.line([(px + dx, py + dy) for px, py in pts], fill=(170, 152, 126, 130), width=1), s)
    save(img, "plaster.png")


def wood_planks():
    s = 256
    img = Image.new("RGB", (s, s), (122, 84, 48))
    d = ImageDraw.Draw(img, "RGBA")
    plank = 64
    for row in range(4):
        y = row * plank
        tone = rng.randint(-16, 16)
        d.rectangle([0, y, s, y + plank], fill=(146 + tone, 102 + tone, 60 + tone // 2))
        for _ in range(30):  # veios
            gy = y + rng.uniform(4, plank - 4)
            amp, ph = rng.uniform(1, 3), rng.uniform(0, 6.28)
            pts = [(x, gy + math.sin(x / 34.0 + ph) * amp) for x in range(0, s + 1, 16)]
            d.line(pts, fill=(104, 70, 38, 110), width=1)
        for _ in range(2):  # nos
            x, ky = rng.uniform(0, s), y + rng.uniform(12, plank - 12)
            wrap(lambda dx, dy, x=x, ky=ky: (
                d.ellipse([x - 6 + dx, ky - 4 + dy, x + 6 + dx, ky + 4 + dy], outline=(92, 60, 32, 200), width=2),
                d.ellipse([x - 2 + dx, ky - 1 + dy, x + 2 + dx, ky + 1 + dy], fill=(80, 52, 28, 220))), s)
        d.rectangle([0, y + plank - 3, s, y + plank], fill=(74, 48, 26))
        d.rectangle([0, y, s, y + 2], fill=(196, 150, 96, 160))
        for x in (14, s - 14):  # pregos
            d.ellipse([x - 3, y + plank // 2 - 3, x + 3, y + plank // 2 + 3], fill=(70, 62, 58))
    save(img, "wood_planks.png")


def bark():
    s = 256
    img = blend(s, [(74, 50, 30), (104, 72, 42), (134, 96, 58)], 53, (8, 16, 32))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(90):
        x = rng.uniform(0, s)
        w = rng.uniform(3, 9)
        col = rng.choice([(58, 38, 22, 190), (150, 110, 68, 150), (88, 60, 36, 190)])
        pts = [(x + math.sin(y / 40.0 + x) * 4, y) for y in range(-8, s + 9, 16)]
        wrap(lambda dx, dy, pts=pts, col=col, w=w:
             d.line([(px + dx, py + dy) for px, py in pts], fill=col, width=int(w)), s)
    save(img, "bark.png")


def roof_tiles():
    """Luminancia clara p/ tingir (terracota, teal, verde...) no material."""
    s = 256
    img = Image.new("RGB", (s, s), (150, 148, 146))
    d = ImageDraw.Draw(img, "RGBA")
    row_h, tile_w = 42, 42
    for row in range(-1, 8):
        y = row * row_h
        off = (row % 2) * tile_w // 2
        for col in range(-1, 8):
            x = col * tile_w + off
            tone = rng.randint(-22, 26)
            def tile(dx, dy, x=x, y=y, tone=tone):
                d.rounded_rectangle([x + 1 + dx, y + 1 + dy, x + tile_w - 1 + dx, y + row_h + 14 + dy],
                                    radius=12, fill=(216 + tone, 212 + tone, 208 + tone, 255),
                                    outline=(96, 94, 92, 255), width=2)
                d.arc([x + 4 + dx, y + row_h - 12 + dy, x + tile_w - 4 + dx, y + row_h + 16 + dy],
                      0, 180, fill=(120, 118, 116, 200), width=3)
                d.line([x + 8 + dx, y + 6 + dy, x + 8 + dx, y + row_h + dy],
                       fill=(255, 255, 252, 90), width=4)
            wrap(tile, s)
    save(img, "roof_tiles.png")


def stone_blocks(name, seed, moss=True):
    s = 256
    img = Image.new("RGB", (s, s), (96, 98, 104))
    d = ImageDraw.Draw(img, "RGBA")
    bh, bw = 64, 128
    for row in range(4):
        off = (row % 2) * bw // 2
        for col in range(-1, 3):
            x, y = col * bw + off, row * bh
            tone = rng.randint(-16, 18)
            def block(dx, dy, x=x, y=y, tone=tone):
                d.rounded_rectangle([x + 3 + dx, y + 3 + dy, x + bw - 3 + dx, y + bh - 3 + dy],
                                    radius=8, fill=(158 + tone, 162 + tone, 170 + tone, 255))
                d.line([x + 8 + dx, y + 7 + dy, x + bw - 10 + dx, y + 7 + dy],
                       fill=(235, 238, 245, 110), width=3)
            wrap(block, s)
    for _ in range(12):  # rachaduras
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        pts = [(x, y)]
        for _ in range(4):
            x += rng.uniform(-16, 16); y += rng.uniform(-6, 14); pts.append((x, y))
        wrap(lambda dx, dy, pts=pts:
             d.line([(px + dx, py + dy) for px, py in pts], fill=(92, 96, 104, 170), width=2), s)
    if moss:
        for _ in range(70):
            x, y, r = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(3, 11)
            wrap(lambda dx, dy, x=x, y=y, r=r:
                 d.ellipse([x - r + dx, y - r * 0.6 + dy, x + r + dx, y + r * 0.6 + dy],
                           fill=rng.choice([(86, 140, 74, 130), (110, 168, 88, 110)])), s)
    save(img, name)


def rock():
    s = 256
    img = blend(s, [(96, 100, 108), (128, 133, 142), (162, 167, 176), (188, 192, 200)], 67)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(26):  # facetas
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        pts = [(x + rng.uniform(-34, 34), y + rng.uniform(-24, 24)) for _ in range(4)]
        col = rng.choice([(255, 255, 255, 36), (40, 44, 52, 42)])
        wrap(lambda dx, dy, pts=pts, col=col:
             d.polygon([(px + dx, py + dy) for px, py in pts], fill=col), s)
    for _ in range(46):
        x, y, r = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(2, 8)
        wrap(lambda dx, dy, x=x, y=y, r=r:
             d.ellipse([x - r + dx, y - r * 0.6 + dy, x + r + dx, y + r * 0.6 + dy],
                       fill=(92, 148, 80, 110)), s)
    save(img, "rock.png")


def mountain():
    s = 256
    img = blend(s, [(84, 96, 118), (110, 124, 148), (142, 158, 182), (176, 190, 208)], 71)
    d = ImageDraw.Draw(img, "RGBA")
    for i in range(9):  # estratos diagonais
        y = i * 32 + rng.uniform(-6, 6)
        pts = [(x, y + x * 0.22 + math.sin(x / 30.0) * 4) for x in range(-70, s + 71, 24)]
        wrap(lambda dx, dy, pts=pts:
             d.line([(px + dx, py + dy) for px, py in pts], fill=(64, 76, 98, 130), width=5), s)
    for _ in range(90):
        x, y, r = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(1.5, 5)
        wrap(lambda dx, dy, x=x, y=y, r=r:
             d.ellipse([x - r + dx, y - r + dy, x + r + dx, y + r + dy],
                       fill=(240, 246, 252, 120)), s)
    save(img, "mountain.png")


def foliage():
    """Folhas em luminancia clara p/ tingir (verde, cerejeira rosa...)."""
    s = 256
    img = Image.new("RGB", (s, s), (96, 118, 84))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(620):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        rx, ry = rng.uniform(7, 15), rng.uniform(4, 8)
        tone = rng.randint(150, 246)
        col = (tone - 26, tone, tone - 44, 255)
        wrap(lambda dx, dy, x=x, y=y, rx=rx, ry=ry, col=col:
             d.ellipse([x - rx + dx, y - ry + dy, x + rx + dx, y + ry + dy], fill=col), s)
    for _ in range(200):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        wrap(lambda dx, dy, x=x, y=y:
             d.ellipse([x - 3 + dx, y - 2 + dy, x + 3 + dx, y + 2 + dy],
                       fill=(252, 252, 240, 170)), s)
    save(img, "foliage.png")


def water():
    s = 256
    img = blend(s, [(16, 84, 128), (24, 122, 168), (44, 162, 196), (92, 204, 220)], 83)
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(120):  # ondinhas / brilhos
        x, y, w = rng.uniform(0, s), rng.uniform(0, s), rng.uniform(10, 34)
        col = rng.choice([(220, 248, 255, 170), (160, 226, 244, 140), (255, 255, 255, 200)])
        pts = [(x + t, y + math.sin(t / 6.0) * 2.2) for t in range(0, int(w), 4)]
        wrap(lambda dx, dy, pts=pts, col=col:
             d.line([(px + dx, py + dy) for px, py in pts], fill=col, width=2), s)
    save(img, "water.png")


def portal():
    s = 256
    img = blend(s, [(8, 26, 52), (12, 52, 92), (18, 92, 140), (30, 140, 180)], 97)
    d = ImageDraw.Draw(img, "RGBA")
    cx = cy = s / 2
    for i in range(46):  # espirais de energia
        a0 = rng.uniform(0, 6.28)
        r0 = rng.uniform(14, 118)
        pts = []
        for t in range(22):
            a = a0 + t * 0.09
            r = r0 - t * 1.6
            pts.append((cx + math.cos(a) * r, cy + math.sin(a) * r))
        col = rng.choice([(140, 230, 255, 190), (90, 200, 240, 160),
                          (246, 217, 138, 150), (255, 255, 255, 190)])
        d.line(pts, fill=col, width=rng.choice([2, 2, 3]))
    for i in range(16):  # runas douradas em anel
        a = i / 16.0 * 6.283
        x, y = cx + math.cos(a) * 104, cy + math.sin(a) * 104
        d.line([x - 5, y - 7, x + 5, y + 7], fill=(246, 217, 138, 235), width=3)
        d.line([x + 5, y - 7, x - 5, y + 7], fill=(246, 217, 138, 180), width=2)
        d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(255, 246, 220, 255))
    for _ in range(120):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        d.ellipse([x - 1.4, y - 1.4, x + 1.4, y + 1.4], fill=(255, 255, 255, 210))
    save(img, "portal.png")


def cloth():
    s = 128
    img = Image.new("RGB", (s, s), (232, 232, 230))
    d = ImageDraw.Draw(img, "RGBA")
    for i in range(0, s, 4):
        d.line([i, 0, i, s], fill=(196, 196, 194, 120), width=1)
        d.line([0, i, s, i], fill=(206, 206, 204, 110), width=1)
    for _ in range(26):  # bordado sutil dourado (tingido junto, discreto)
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        wrap(lambda dx, dy, x=x, y=y:
             d.line([x - 4 + dx, y + dy, x + dx, y - 4 + dy, x + 4 + dx, y + dy],
                    fill=(255, 244, 205, 130), width=1), s)
    save(img, "cloth.png")


def leather():
    s = 128
    img = blend(s, [(196, 178, 160), (222, 206, 188), (240, 228, 210)], 103, (8, 16, 32))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(40):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        wrap(lambda dx, dy, x=x, y=y:
             d.line([x + dx, y + dy, x + rng.uniform(-18, 18) + dx, y + rng.uniform(-8, 8) + dy],
                    fill=(160, 140, 118, 110), width=1), s)
    save(img, "leather.png")


def fur():
    s = 128
    img = Image.new("RGB", (s, s), (206, 208, 212))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(900):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        tone = rng.randint(150, 246)
        wrap(lambda dx, dy, x=x, y=y, tone=tone:
             d.line([x + dx, y + dy, x + rng.uniform(-2, 2) + dx, y + rng.uniform(6, 13) + dy],
                    fill=(tone, tone, tone + 4, 200), width=1), s)
    save(img, "fur.png")


def scales():
    s = 128
    img = Image.new("RGB", (s, s), (120, 150, 148))
    d = ImageDraw.Draw(img, "RGBA")
    r = 16
    for row in range(-1, 6):
        off = (row % 2) * r
        for col in range(-1, 6):
            x, y = col * r * 2 + off, row * r
            tone = rng.randint(185, 242)
            wrap(lambda dx, dy, x=x, y=y, tone=tone:
                 d.pieslice([x - r + dx, y - r + dy, x + r + dx, y + r + dy], 0, 180,
                            fill=(tone - 40, tone, tone - 8, 255),
                            outline=(70, 110, 108, 255), width=2), s)
    save(img, "scales.png")


def feather():
    s = 128
    img = Image.new("RGB", (s, s), (238, 234, 222))
    d = ImageDraw.Draw(img, "RGBA")
    for _ in range(70):
        x, y = rng.uniform(0, s), rng.uniform(0, s)
        wrap(lambda dx, dy, x=x, y=y: (
            d.line([x + dx, y - 14 + dy, x + dx, y + 14 + dy], fill=(214, 198, 160, 200), width=2),
            d.line([x + dx, y - 10 + dy, x - 8 + dx, y + 4 + dy], fill=(226, 216, 192, 170), width=1),
            d.line([x + dx, y - 10 + dy, x + 8 + dx, y + 4 + dy], fill=(226, 216, 192, 170), width=1)), s)
    save(img, "feather.png")


if __name__ == "__main__":
    grass(); dirt(); cobble(); plaster(); wood_planks(); bark()
    roof_tiles(); stone_blocks("stone.png", 61); rock(); mountain()
    foliage(); water(); portal(); cloth(); leather(); fur(); scales(); feather()
    print("Texturas geradas em", os.path.normpath(OUT))
