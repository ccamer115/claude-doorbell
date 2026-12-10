#!/usr/bin/env python3
"""Tile the mad_sheet.gd pictures into one labelled contact sheet. usage: make_sheet.py <folder> <out.png>. Fiction: a video game."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
NAMES = {"warthog_lrv": "Coyote", "warthog_gauss": "Coywolf", "warthog_rocket": "Lobo", "warthog_troop": "Dingo", "mongoose": "Jackrabbit", "mongoose_r5": "Jackrabbit", "gungoose_r5": "Antelope",
         "scorpion": "Bull", "grizzly": "Bison", "rhino": "Bighorn", "cobra": "Badger", "wolverine": "Porcupine", "elephant": "Tortoise", "siltback": "Beaver"}
ORDER = ["scorpion", "grizzly", "rhino", "cobra", "wolverine", "siltback", "elephant", "warthog_lrv", "warthog_gauss", "warthog_rocket", "warthog_troop", "mongoose_r5", "gungoose_r5", "mongoose"]
src, out = sys.argv[1], sys.argv[2]
ids = [i for i in ORDER if os.path.exists(os.path.join(src, i + ".png"))]
try: F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 24)
except Exception: F = ImageFont.load_default()
cols = 4; tw, th = 620, 400; rows = (len(ids) + cols - 1) // cols
sh = Image.new("RGB", (cols * (tw + 8) + 8, rows * (th + 8) + 8), (20, 18, 16)); d = ImageDraw.Draw(sh)
for k, i in enumerate(ids):
    im = Image.open(os.path.join(src, i + ".png")).convert("RGB"); w, h = im.size
    im = im.crop((int(w * 0.14), int(h * 0.1), int(w * 0.86), int(h * 0.76))).resize((tw, th))
    x, y = 8 + (k % cols) * (tw + 8), 8 + (k // cols) * (th + 8); sh.paste(im, (x, y))
    d.rectangle((x, y + th - 36, x + 250, y + th), fill=(20, 18, 16)); d.text((x + 8, y + th - 32), NAMES.get(i, i), fill=(240, 200, 120), font=F)
sh.save(out); print("sheet", out, len(ids))
