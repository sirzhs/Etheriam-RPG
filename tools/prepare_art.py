#!/usr/bin/env python3
"""Prepara assets otimizados a partir da arte aprovada do Canva (v0.2.1).
Fontes em ~/workspace/etheria/art-canva/; saida em assets/art/."""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np, os

SRC = os.path.expanduser("~/workspace/etheria/art-canva")
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "art")
NAVY = (4, 24, 43)
RACES = ["humano","elfo","anao","draconiano","feral","etereo","umbrano","celestial"]
CLASSES = ["espadachim","cavaleiro","assassino","arqueiro","mago_elemental","mago_arcano","clerigo","invocador"]
# Caixas conferidas visualmente (icones cruzam as colunas da grade).
ICON_BOXES = [(30,315,525,935),(570,330,980,935),(1105,280,1365,970),(1490,285,2025,965),
              (35,1080,510,1640),(530,1080,1025,1640),(1030,1085,1530,1640),(1525,1080,2010,1675)]

def save_jpg(im, path, q=86):
    im.convert("RGB").save(path, quality=q, optimize=True, progressive=True)

def square_pad(im, bg=NAVY):
    side = max(im.size)
    canvas = Image.new("RGB", (side, side), bg)
    canvas.paste(im, ((side-im.width)//2, (side-im.height)//2))
    return canvas

def transparent_emblem(im):
    """Remove o fundo navy por distancia de cor, com borda suave."""
    arr = np.asarray(im.convert("RGB")).astype(np.int16)
    dist = np.abs(arr - np.array(NAVY)).sum(axis=2)
    alpha = np.clip((dist - 28) / 70.0, 0, 1) * 255
    out = np.dstack([arr.astype(np.uint8), alpha.astype(np.uint8)])
    return Image.fromarray(out, "RGBA")

os.makedirs(os.path.join(OUT, "portraits"), exist_ok=True)
os.makedirs(os.path.join(OUT, "icons"), exist_ok=True)

# Titulo 1920px
title = Image.open(f"{SRC}/etheria_title_art.png").convert("RGB")
save_jpg(title.resize((1920, 960), Image.LANCZOS), f"{OUT}/title_art.jpg", 84)

# Emblema: recorte centrado + transparencia
emblem_src = Image.open(f"{SRC}/etheria_logo_emblem.png").convert("RGB")
emblem_crop = emblem_src.crop((74, 62, 1974, 1962))
emblem_t = transparent_emblem(emblem_crop)
emblem_t.resize((512, 512), Image.LANCZOS).save(f"{OUT}/emblem.png", optimize=True)
# Icones do app
save_jpg(square_pad(emblem_crop).resize((192, 192), Image.LANCZOS), f"{OUT}/icon_192.png", 92) \
    if False else square_pad(emblem_crop).resize((192,192), Image.LANCZOS).save(f"{OUT}/icon_192.png", optimize=True)
fg = Image.new("RGBA", (432, 432), (0,0,0,0))
inner = emblem_t.resize((380, 380), Image.LANCZOS)
fg.paste(inner, (26, 26), inner)
fg.save(f"{OUT}/icon_adaptive_fg.png", optimize=True)
Image.new("RGB", (432, 432), (11, 29, 46)).save(f"{OUT}/icon_adaptive_bg.png", optimize=True)

# Retratos: grade 4x2 de celulas 680x768, aparando a moldura dourada
portraits = Image.open(f"{SRC}/etheria_race_portraits.png").convert("RGB")
for i, race in enumerate(RACES):
    cx, cy = (i % 4) * 680, (i // 4) * 768
    cell = portraits.crop((cx + 16, cy + 16, cx + 664, cy + 752))
    save_jpg(cell.resize((384, 436), Image.LANCZOS), f"{OUT}/portraits/{race}.jpg", 86)
    # Medalhao circular p/ HUD: recorte quadrado no rosto + anel dourado
    face = portraits.crop((cx + 70, cy + 8, cx + 610, cy + 548)).resize((256, 256), Image.LANCZOS)
    mask = Image.new("L", (256, 256), 0)
    ImageDraw.Draw(mask).ellipse((4, 4, 252, 252), fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.2))
    medallion = Image.new("RGBA", (256, 256), (0,0,0,0))
    medallion.paste(face, (0, 0), mask)
    d = ImageDraw.Draw(medallion)
    d.ellipse((3, 3, 253, 253), outline=(232, 184, 75, 255), width=7)
    d.ellipse((10, 10, 246, 246), outline=(20, 184, 166, 200), width=2)
    medallion.save(f"{OUT}/portraits/{race}_round.png", optimize=True)

# Icones de classe
icons = Image.open(f"{SRC}/etheria_class_icons.png").convert("RGB")
for cls, box in zip(CLASSES, ICON_BOXES):
    cell = square_pad(icons.crop(box)).resize((256, 256), Image.LANCZOS)
    save_jpg(cell, f"{OUT}/icons/{cls}.jpg", 88)

total = 0
for root, _, files in os.walk(OUT):
    for f in files:
        p = os.path.join(root, f); total += os.path.getsize(p)
        print(os.path.relpath(p, OUT), os.path.getsize(p))
print("TOTAL bytes:", total)
