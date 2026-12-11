"""TOWERCOLL_V68 fit (10 Dec 2026). Fiction: a video game.
Anvil art collision (data/v66/desert/anvil_collision_art.json) boxes whose TOP has empty corners over the drawn art (round antenna/emitter
heads, the supply-depot crane boom) are replaced by the art's own triangles inside that box (a static concave shape). Only boxes with > MIN_SLACK m2 of top
standing > 0.5 m over their own art are changed. Writes data/v68/towercoll/towercoll.json and prints before/after per piece.
Usage: python -I towercoll_fit.py <source root>   (needs trimesh, numpy, rtree)"""
import json, os, sys
import numpy as np, trimesh

ROOT = sys.argv[1]
PIECES = ["unsc_fb_sensor_tower_R1.glb", "unsc_fb_shield_tower_R2.glb", "unsc_fb_supply_depot_R3.glb"]
MIN_SLACK = 0.10   # m2
DY = 0.5
coll = json.load(open(os.path.join(ROOT, "data/v66/desert/anvil_collision_art.json")))["pieces"]


def box_mesh(r):
    X = np.array(r["x"], float).reshape(3, 3); c = np.array(r["c"], float); s = np.array(r["s"], float)
    m = trimesh.creation.box(extents=s)
    T = np.eye(4); T[:3, :3] = X.T; T[:3, 3] = c   # rows of x = local axes (as anvil_layout's Basis(x0..2, x3..5, x6..8) columns)
    m.apply_transform(T)
    return m, X, c, s


def clip_to_box(art, X, c, s, pad=0.02):
    m = art
    for ax in range(3):
        n = X[ax] / np.linalg.norm(X[ax])
        for sg in (1, -1):
            o = c + sg * n * (s[ax] * 0.5 + pad)
            m = m.slice_plane(o, -sg * n, cap=False)
            if m is None or len(m.faces) == 0:
                return None
    return m


def tops(mesh, pts, y0):
    org = np.c_[pts[:, 0], np.full(len(pts), y0), pts[:, 1]]
    loc, ri, _ = mesh.ray.intersects_location(org, np.tile([0, -1, 0], (len(pts), 1)), multiple_hits=True)
    t = np.full(len(pts), -50.0)
    for p, i in zip(loc, ri):
        t[i] = max(t[i], p[1])
    return t


def slack(colmeshes, art, lo, hi, step=0.1):
    """m2 of collision top > DY over the art top, and the worst gap, over the xz box lo..hi (all collision meshes together)."""
    xs = np.arange(lo[0], hi[0], step); zs = np.arange(lo[2], hi[2], step)
    pts = np.array([(x, z) for x in xs for z in zs])
    cm = trimesh.util.concatenate(colmeshes)
    ct = tops(cm, pts, hi[1] + 5); at = tops(art, pts, hi[1] + 5)
    has = ct > -50
    gap = np.where(has, ct - np.maximum(at, 0.0), 0.0)
    return float((gap > DY).sum() * step * step), float(gap.max()), int(has.sum())


out = {"_comment": "TOWERCOLL_V68 (Costa NO INVISIBLE WALLS; GROUNDSWEEP v1.3 tower check). Rows here replace anvil_collision_art.json rows (same piece, same index) when towercoll_v68 is on: the convex hull of the drawn art inside the old box. Made by tools/v68/towercoll/towercoll_fit.py.",
       "flags": {"towercoll_v68": True}, "pieces": {}}
for name in PIECES:
    art = trimesh.load(os.path.join(ROOT, "assets/c2/anvil_v66/buildings", name), force="scene").to_geometry()
    rows = coll[name]
    before, after, repl = [], [], {}
    for i, r in enumerate(rows):
        if "p" in r:
            continue
        bm, X, c, s = box_mesh(r)
        lo, hi = bm.bounds
        if hi[1] < 3.0:
            before.append(bm); after.append(bm); continue
        a, w, n = slack([bm], art, lo, hi)
        before.append(bm)
        if a <= MIN_SLACK:
            after.append(bm); continue
        part = clip_to_box(art, X, c, s)
        if part is None or len(part.vertices) < 4:
            repl[str(i)] = {"drop": True, "was_slack_m2": round(a, 2)}   # no art at all inside: nothing to stand for
            print("  %s #%d: no art inside, dropped (slack %.2f m2)" % (name, i, a))
            continue
        hv = np.asarray(part.vertices)
        if len(hv) > 200:
            hv = hv[np.linspace(0, len(hv) - 1, 200).astype(int)]
        hull = trimesh.convex.convex_hull(hv)
        ah, wh, _ = slack([hull], art, lo, hi)
        if ah <= 0.10:     # the hull already sits on the art: keep the cheap convex shape
            repl[str(i)] = {"p": [round(float(v), 4) for v in np.asarray(hull.vertices).ravel()], "was_slack_m2": round(a, 2), "now_slack_m2": round(ah, 2)}
            after.append(hull)
            print("  %s #%d: box slack %.2f m2 worst %.2f -> hull %d pts slack %.2f m2 worst %.2f" % (name, i, a, w, len(hull.vertices), ah, wh))
            continue
        # v1.4: the art's own triangles inside the old box (a hull still bridged truss gaps and tall spikes): exact, a static concave shape
        part.remove_unreferenced_vertices()
        tri = np.asarray(part.triangles).reshape(-1, 3)
        a2, w2, _ = slack([part], art, lo, hi)
        repl[str(i)] = {"t": [round(float(v), 4) for v in tri.ravel()], "was_slack_m2": round(a, 2), "now_slack_m2": round(a2, 2)}
        print("  %s #%d: box slack %.2f m2 worst %.2f -> art faces %d tris slack %.2f m2 worst %.2f" % (name, i, a, w, len(part.faces), a2, w2))
        after.append(part)
    lo = np.min([m.bounds[0] for m in before], 0); hi = np.max([m.bounds[1] for m in before], 0)
    b = slack(before, art, lo, hi, 0.25); a = slack(after, art, lo, hi, 0.25)
    print("TOWERFIT %s: %d rows replaced; whole piece over %.1f m2 worst %.2f m -> %.1f m2 worst %.2f m" % (name, len(repl), b[0], b[1], a[0], a[1]))
    out["pieces"][name] = repl
dst = os.path.join(ROOT, "data/v68/towercoll/towercoll.json")
os.makedirs(os.path.dirname(dst), exist_ok=True)
json.dump(out, open(dst, "w"), indent=0)
print("TOWERFIT wrote", dst)
