import json, sys
from PIL import Image, ImageDraw, ImageFont
F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 14)
FB = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
meta = json.load(open("/tmp/views/raw/meta.json"))
W, H = 1000, 700
def txt(d, xy, s, anchor="la", font=F):
    d.text(xy, s, font=font, fill="white", anchor=anchor, stroke_width=2, stroke_fill=(20, 20, 20))
def grid(img, m, kind, step, major):
    d = ImageDraw.Draw(img, "RGBA")
    cx, cy, cz = m["center"]
    size = m["top_size"] if kind == "top" else m["side_size"]
    sc = H / size
    if kind == "top":
        fx = lambda x: W/2 + (x-cx)*sc; fy = lambda z: H/2 + (z-cz)*sc
        ax = (cx - W/2/sc, cx + W/2/sc); ay = (cz - H/2/sc, cz + H/2/sc)
    else:
        fx = lambda z: W/2 - (z-cz)*sc; fy = lambda y: H/2 - (y-cy)*sc
        ax = (cz - W/2/sc, cz + W/2/sc); ay = (cy - H/2/sc, cy + H/2/sc)
    import math
    def lines(lo, hi, f, vert):
        k = math.ceil(lo/step)
        while k*step <= hi:
            v = k*step; p = f(v); mj = (k % (major//step) == 0)
            col = (255, 255, 255, 150 if mj else 70); w = 2 if mj else 1
            if vert: d.line([(p, 0), (p, H)], fill=col, width=w)
            else: d.line([(0, p), (W, p)], fill=col, width=w)
            if mj or hi-lo < 14*step or step >= 5:
                if vert: txt(d, (p+2, H-2), "%g" % v, "lb")
                else: txt(d, (2, p-1), "%g" % v, "lb")
            k += 1
    lines(*ax, fx, True); lines(*ay, fy, False)
    ox, oy = fx(0), fy(0)
    d.line([(ox-8, oy), (ox+8, oy)], fill=(255, 0, 0, 255), width=2)
    d.line([(ox, oy-8), (ox, oy+8)], fill=(255, 0, 0, 255), width=2)
    lab = {"top": "TOP: x across (+right), z down; front (-z) at top", "side": "SIDE: z across (+left), y up; front (-z) at right"}[kind]
    txt(d, (W-6, 4), lab, "ra")
for name, m in meta.items():
    step, major = (5, 10) if name == "scarab" else (1, 5)
    tiles = []
    for k in ("top", "side"):
        im = Image.open(f"/tmp/views/raw/{name}_{k}.png").convert("RGB")
        grid(im, m, k, step, major); tiles.append(im)
    rear = Image.open(f"/tmp/views/raw/{name}_rear.png").convert("RGB")
    out = Image.new("RGB", (2*W, 2*H), (40, 40, 40))
    out.paste(tiles[0], (0, 0)); out.paste(tiles[1], (W, 0)); out.paste(rear, (0, H))
    d = ImageDraw.Draw(out)
    txt(d, (W+20, H+20), f"{name}\ngrid {step} m (bold every {major} m)\nrear 3/4 view (+X,+Y,+Z), no grid", font=FB)
    out = out.resize((1800, 1260), Image.LANCZOS)
    out = out.resize((1800, 1260), Image.LANCZOS)
    out.save(f"/tmp/views/{name}.png")
