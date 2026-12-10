#!/usr/bin/env python3
"""Tile the mad_sheet.gd pictures into one labelled contact sheet. usage: make_sheet.py <folder> <out.png> [--front] [--cols N] [--low]. Fiction: a video game.
--front uses the front three-quarter picture (<row>_front.png) for rows listed in FRONT (engine in the nose). v7: Amalgam rows, option rows (<row>@<option>.png), craft (craft_<id>.png)."""
import sys, os
from PIL import Image, ImageDraw, ImageFont
NAMES = {"warthog_lrv": "Coyote", "warthog_gauss": "Coywolf", "warthog_rocket": "Lobo", "warthog_troop": "Dingo", "mongoose": "Jackrabbit", "mongoose_r5": "Jackrabbit", "gungoose_r5": "Antelope (approved: middle)",
         "scorpion": "Bull", "grizzly": "Bison", "rhino": "Bighorn", "cobra": "Badger", "wolverine": "Porcupine", "elephant": "Tortoise", "siltback": "Beaver",
         "gungoose_r5@front": "Antelope (option: front cowl)",
         "ghost": "Flea", "wraith": "Bombardier", "aa_wraith": "Blister Beetle", "chopper": "Dung Beetle", "prowler": "Fire Ant", "revenant": "Silverfish", "shadow": "Millipede", "spectre": "Cockroach",
         "locust": "Tarantula", "scarab": "Titan Beetle",
         "craft_pelican": "Drawbridge (shot down)", "craft_falcon": "Crossbow (shot down)", "craft_hawk": "Ballista (shot down)", "craft_vulture": "Trebuchet (shot down)", "craft_longsword": "Bombard (shot down)",
         "craft_sabre": "Lance (shot down)", "craft_banshee": "Moth (shot down)", "craft_space_banshee": "Moth, space (shot down)", "craft_seraph": "Dragonfly (shot down)", "craft_gigas": "Hawkmoth (shot down)", "craft_lich": "Leech (shot down)"}
ORDER = ["scorpion", "grizzly", "rhino", "cobra", "wolverine", "siltback", "elephant", "warthog_lrv", "warthog_gauss", "warthog_rocket", "warthog_troop", "mongoose_r5", "mongoose",
         "ghost", "chopper", "revenant", "spectre", "prowler", "wraith", "aa_wraith", "shadow", "locust", "scarab", "gungoose_r5", "gungoose_r5@front",
         "craft_pelican", "craft_falcon", "craft_hawk", "craft_vulture", "craft_sabre", "craft_longsword", "craft_banshee", "craft_space_banshee", "craft_seraph", "craft_gigas", "craft_lich"]
FRONT = {"gungoose_r5", "gungoose_r5@front", "mongoose", "mongoose_r5", "siltback"}
src, out = sys.argv[1], sys.argv[2]
front = "--front" in sys.argv
low = "--low" in sys.argv   # v7 pictures sit lower in the frame
cols = int(sys.argv[sys.argv.index("--cols") + 1]) if "--cols" in sys.argv else 4
def pic(i):
    f = os.path.join(src, i + "_front.png")
    return f if front and i in FRONT and os.path.exists(f) else os.path.join(src, i + ".png")
ids = [i for i in ORDER if os.path.exists(pic(i))]
try: F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 24)
except Exception: F = ImageFont.load_default()
tw, th = 620, 400; rows = (len(ids) + cols - 1) // cols
sh = Image.new("RGB", (cols * (tw + 8) + 8, rows * (th + 8) + 8), (20, 18, 16)); d = ImageDraw.Draw(sh)
for k, i in enumerate(ids):
    im = Image.open(pic(i)).convert("RGB"); w, h = im.size
    im = im.crop((int(w * 0.14), int(h * (0.17 if low else 0.1)), int(w * 0.86), int(h * (0.83 if low else 0.76)))).resize((tw, th))
    x, y = 8 + (k % cols) * (tw + 8), 8 + (k // cols) * (th + 8); sh.paste(im, (x, y))
    name = NAMES.get(i, i); wtxt = int(d.textlength(name, font=F)) + 18
    d.rectangle((x, y + th - 36, x + wtxt, y + th), fill=(20, 18, 16)); d.text((x + 8, y + th - 32), name, fill=(240, 200, 120), font=F)
sh.save(out); print("sheet", out, len(ids))
